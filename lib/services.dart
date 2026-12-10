import 'dart:math';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'models.dart';

SupabaseClient get db => Supabase.instance.client;

/// L'identifiant saisi (ex: "kouame") est transformé en adresse technique.
String emailFor(String identifiant) =>
    '${identifiant.trim().toLowerCase()}@eurd-pk18.app';

String errText(Object e) {
  if (e is AuthException) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login')) return 'Identifiant ou mot de passe incorrect.';
    if (m.contains('already')) return 'Cet identifiant existe déjà.';
    if (m.contains('database error')) {
      return 'Code incorrect ou identifiant déjà utilisé.';
    }
    if (m.contains('password')) return 'Mot de passe trop court (6 caractères minimum).';
    return e.message;
  }
  if (e is PostgrestException) {
    if (e.code == '42501') return 'Action non autorisée pour votre compte.';
    return e.message;
  }
  if (e is StorageException) {
    return 'Photo : ${e.message}';
  }
  final t = e.toString();
  return 'Erreur (${e.runtimeType}) : ${t.length > 160 ? t.substring(0, 160) : t}';
}

Future<void> signIn(String identifiant, String password) async {
  await db.auth.signInWithPassword(
    email: emailFor(identifiant),
    password: password,
  );
}

Future<void> signOut() => db.auth.signOut();

/// Nombre de postes de secrétaire encore libres (3 au maximum).
Future<int> secretairesRestants() async {
  try {
    final r = await db.rpc('places_secretaires');
    return (r as num).toInt();
  } catch (_) {
    return 0;
  }
}

/// Inscription par le responsable lui-même (validée ensuite par l'administrateur).
Future<void> signUpSelf({
  required String identifiant,
  required String nomComplet,
  required String password,
  required String profession, // 'responsable' ou 'secretaire'
  String? secteur,
  required String code,
}) async {
  await db.auth.signUp(
    email: emailFor(identifiant),
    password: password,
    data: {
      'identifiant': identifiant.trim().toLowerCase(),
      'nom_complet': nomComplet.trim(),
      'profession': profession,
      if (secteur != null) 'secteur': secteur,
      'code': code.trim(),
    },
  );
}

Future<Profile?> loadMyProfile() async {
  final uid = db.auth.currentUser?.id;
  if (uid == null) return null;
  final p = await db.from('profiles').select().eq('id', uid).maybeSingle();
  if (p == null) return null;
  final a = await db.from('sector_assignments').select('secteur').eq('user_id', uid);
  return Profile.fromMap(
    Map<String, dynamic>.from(p),
    (a as List).map((e) => e['secteur'] as String).toList(),
  );
}

// ---------------- Membres ----------------

Future<List<Member>> loadMembers() async {
  final rows = await db.from('members').select().order('nom');
  return (rows as List)
      .map((e) => Member.fromMap(Map<String, dynamic>.from(e as Map)))
      .toList();
}

Future<void> insertMember(Member m) async {
  await db.from('members').insert({
    ...m.toMap(),
    'created_by': db.auth.currentUser!.id,
  });
}

Future<void> updateMember(String id, Member m) async {
  await db.from('members').update(m.toMap()).eq('id', id);
}

Future<void> deleteMember(String id) async {
  await db.from('members').delete().eq('id', id);
}

// ---------------- Photos ----------------

Future<String> uploadPhoto(Uint8List bytes) async {
  final path =
      '${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(99999)}.jpg';
  await db.storage.from('photos').uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );
  return path;
}

final Map<String, String> _urlCache = {};

Future<String?> photoUrl(String path) async {
  final cached = _urlCache[path];
  if (cached != null) return cached;
  try {
    final url = await db.storage.from('photos').createSignedUrl(path, 86400);
    _urlCache[path] = url;
    return url;
  } catch (_) {
    return null;
  }
}

// ---------------- Responsables (admin) ----------------

Future<List<Profile>> loadProfiles() async {
  final ps = await db.from('profiles').select().order('nom_complet');
  final as = await db.from('sector_assignments').select();
  final byUser = <String, List<String>>{};
  for (final a in (as as List)) {
    byUser.putIfAbsent(a['user_id'] as String, () => []).add(a['secteur'] as String);
  }
  return (ps as List).map((p) {
    final m = Map<String, dynamic>.from(p as Map);
    return Profile.fromMap(m, byUser[m['id']] ?? []);
  }).toList();
}

Future<void> saveAssignments(String uid, List<String> sectors, bool voitTout) async {
  await db.from('profiles').update({'voit_tout': voitTout}).eq('id', uid);
  await db.from('sector_assignments').delete().eq('user_id', uid);
  if (sectors.isNotEmpty) {
    await db
        .from('sector_assignments')
        .insert(sectors.map((s) => {'user_id': uid, 'secteur': s}).toList());
  }
}

/// Crée le compte d'un responsable sans déconnecter l'administrateur
/// (on utilise un second client temporaire uniquement pour l'inscription).
Future<void> createResponsable({
  required String identifiant,
  required String nomComplet,
  required String password,
  required List<String> sectors,
  required bool voitTout,
  String role = 'responsable',
}) async {
  final temp = SupabaseClient(supabaseUrl, supabaseAnonKey);
  try {
    final res = await temp.auth.signUp(
      email: emailFor(identifiant),
      password: password,
    );
    final user = res.user;
    if (user == null) throw Exception('Création impossible');
    await db.from('profiles').insert({
      'id': user.id,
      'identifiant': identifiant.trim().toLowerCase(),
      'nom_complet': nomComplet.trim(),
      'role': role,
      'voit_tout': voitTout,
    });
    await saveAssignments(user.id, sectors, voitTout);
  } finally {
    try {
      await temp.dispose();
    } catch (_) {}
  }
}

/// Retire l'accès : sans profil, le compte ne peut plus entrer dans l'application.
Future<void> removeProfile(String uid) async {
  await db.from('profiles').delete().eq('id', uid);
}

/// Échange complet des secteurs entre deux responsables.
Future<void> swapSectors(Profile a, Profile b) async {
  await saveAssignments(a.id, b.assignes, a.voitTout);
  await saveAssignments(b.id, a.assignes, b.voitTout);
}

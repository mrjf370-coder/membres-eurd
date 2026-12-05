import 'constants.dart';

String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class Member {
  final String? id;
  final String nom;
  final String prenoms;
  final String telephone;
  final String quartier;
  final String adresse;
  final String secteur;
  final DateTime dateArrivee;
  final String? photoPath;

  Member({
    this.id,
    required this.nom,
    required this.prenoms,
    required this.telephone,
    required this.quartier,
    required this.adresse,
    required this.secteur,
    required this.dateArrivee,
    this.photoPath,
  });

  factory Member.fromMap(Map<String, dynamic> m) => Member(
        id: m['id'] as String?,
        nom: m['nom'] as String? ?? '',
        prenoms: m['prenoms'] as String? ?? '',
        telephone: m['telephone'] as String? ?? '',
        quartier: m['quartier'] as String? ?? '',
        adresse: m['adresse'] as String? ?? '',
        secteur: m['secteur'] as String? ?? '',
        dateArrivee:
            DateTime.tryParse(m['date_arrivee'] as String? ?? '') ?? DateTime.now(),
        photoPath: m['photo_path'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'nom': nom,
        'prenoms': prenoms,
        'telephone': telephone,
        'quartier': quartier,
        'adresse': adresse,
        'secteur': secteur,
        'date_arrivee': isoDate(dateArrivee),
        'photo_path': photoPath,
      };
}

class Profile {
  final String id;
  final String identifiant;
  final String nomComplet;
  final String role; // 'admin' ou 'responsable'
  final bool voitTout; // lecture seule sur tous les secteurs
  final List<String> assignes; // secteurs attribués (lecture + écriture)

  Profile({
    required this.id,
    required this.identifiant,
    required this.nomComplet,
    required this.role,
    required this.voitTout,
    required this.assignes,
  });

  factory Profile.fromMap(Map<String, dynamic> m, List<String> assignes) =>
      Profile(
        id: m['id'] as String,
        identifiant: m['identifiant'] as String? ?? '',
        nomComplet: m['nom_complet'] as String? ?? '',
        role: m['role'] as String? ?? 'responsable',
        voitTout: m['voit_tout'] as bool? ?? false,
        assignes: assignes,
      );

  bool get isAdmin => role == 'admin';
  bool canEdit(String secteur) => isAdmin || assignes.contains(secteur);
  List<String> get secteursModifiables => isAdmin ? secteurs : assignes;
  bool get peutAjouter => secteursModifiables.isNotEmpty;
}

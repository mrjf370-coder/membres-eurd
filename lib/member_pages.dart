import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'constants.dart';
import 'models.dart';
import 'services.dart';
import 'widgets.dart';

// =====================================================================
//  LISTE DES MEMBRES
// =====================================================================
class MembersPage extends StatefulWidget {
  final Profile profile;
  final List<Member> members;
  final VoidCallback onAddMember;
  final Future<void> Function() onRefresh;

  const MembersPage({
    super.key,
    required this.profile,
    required this.members,
    required this.onAddMember,
    required this.onRefresh,
  });

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  String query = '';
  String? secteurFilter;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final list = widget.members.where((m) {
      if (secteurFilter != null && m.secteur != secteurFilter) return false;
      if (q.isEmpty) return true;
      return '${m.nom} ${m.prenoms} ${m.telephone} ${m.quartier}'
          .toLowerCase()
          .contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text('LISTE DES MEMBRES (${widget.members.length})')),
      floatingActionButton: widget.profile.peutAjouter
          ? FloatingActionButton(
              onPressed: widget.onAddMember,
              backgroundColor: gold,
              foregroundColor: navy,
              child: const Icon(Icons.person_add),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => query = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher (nom, téléphone, quartier)',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  value: secteurFilter,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.filter_list),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Tous les secteurs'),
                    ),
                    ...secteurs.map(
                      (s) => DropdownMenuItem<String?>(value: s, child: Text(s)),
                    ),
                  ],
                  onChanged: (v) => setState(() => secteurFilter = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: widget.onRefresh,
              child: list.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 80),
                        Icon(Icons.people_outline, size: 55, color: gold),
                        SizedBox(height: 12),
                        Center(
                          child: Text(
                            'Aucun membre à afficher',
                            style: TextStyle(color: navy, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final m = list[i];
                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: MemberAvatar(path: m.photoPath, initial: m.nom),
                            title: Text(
                              '${m.nom} ${m.prenoms}',
                              style: const TextStyle(
                                color: navy,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text('${m.telephone}\n${m.secteur} • ${m.quartier}'),
                            isThreeLine: true,
                            onTap: () async {
                              final changed = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MemberDetailPage(
                                    member: m,
                                    profile: widget.profile,
                                  ),
                                ),
                              );
                              if (changed == true) await widget.onRefresh();
                            },
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  FICHE D'UN MEMBRE
// =====================================================================
class MemberDetailPage extends StatelessWidget {
  final Member member;
  final Profile profile;

  const MemberDetailPage({super.key, required this.member, required this.profile});

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF9A7A3E), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                  const SizedBox(height: 2),
                  Text(
                    value.isEmpty ? '—' : value,
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final canEdit = profile.canEdit(member.secteur);
    return Scaffold(
      appBar: AppBar(title: const Text('FICHE MEMBRE')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: MemberAvatar(path: member.photoPath, initial: member.nom, radius: 64),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              '${member.nom} ${member.prenoms}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: navy,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Chip(
              label: Text(member.secteur),
              backgroundColor: const Color(0xFFF5F0E5),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _row(Icons.phone_outlined, 'Téléphone', member.telephone),
                _row(Icons.location_on_outlined, 'Quartier', member.quartier),
                _row(Icons.map_outlined, 'Adresse détaillée', member.adresse),
                _row(Icons.calendar_month, 'Date d’arrivée', fmtDate(member.dateArrivee)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: member.telephone)),
              icon: const Icon(Icons.call),
              label: const Text('APPELER'),
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          if (canEdit) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final ok = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MemberFormPage(profile: profile, member: member),
                    ),
                  );
                  if (ok == true && context.mounted) Navigator.pop(context, true);
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('MODIFIER'),
              ),
            ),
          ],
          if (profile.isAdmin) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: TextButton.icon(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Supprimer ce membre ?'),
                      content: const Text('Cette action est définitive.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Annuler'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Supprimer'),
                        ),
                      ],
                    ),
                  );
                  if (yes != true) return;
                  try {
                    await deleteMember(member.id!);
                    if (context.mounted) Navigator.pop(context, true);
                  } catch (e) {
                    if (context.mounted) showMsg(context, errText(e), error: true);
                  }
                },
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                label: const Text('SUPPRIMER', style: TextStyle(color: Colors.redAccent)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// =====================================================================
//  FORMULAIRE : AJOUT / MODIFICATION
// =====================================================================
class MemberFormPage extends StatefulWidget {
  final Profile profile;
  final Member? member;

  const MemberFormPage({super.key, required this.profile, this.member});

  @override
  State<MemberFormPage> createState() => _MemberFormPageState();
}

class _MemberFormPageState extends State<MemberFormPage> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nom;
  late final TextEditingController prenoms;
  late final TextEditingController telephone;
  late final TextEditingController quartier;
  late final TextEditingController adresse;
  String? selectedSector;
  DateTime? arrivalDate;
  Uint8List? newPhoto;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    nom = TextEditingController(text: m?.nom ?? '');
    prenoms = TextEditingController(text: m?.prenoms ?? '');
    telephone = TextEditingController(text: m?.telephone ?? '');
    quartier = TextEditingController(text: m?.quartier ?? '');
    adresse = TextEditingController(text: m?.adresse ?? '');
    selectedSector = m?.secteur;
    arrivalDate = m?.dateArrivee;
  }

  @override
  void dispose() {
    nom.dispose();
    prenoms.dispose();
    telephone.dispose();
    quartier.dispose();
    adresse.dispose();
    super.dispose();
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final x = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 70,
      );
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (mounted) setState(() => newPhoto = bytes);
    } catch (_) {
      if (mounted) showMsg(context, 'Impossible d’accéder à la photo.', error: true);
    }
  }

  void choosePhotoSource() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(ctx);
                pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choisir dans la galerie'),
              onTap: () {
                Navigator.pop(ctx);
                pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: arrivalDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      helpText: 'Date d’arrivée dans l’église',
      cancelText: 'ANNULER',
      confirmText: 'VALIDER',
    );
    if (picked != null) setState(() => arrivalDate = picked);
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    if (selectedSector == null || arrivalDate == null) {
      showMsg(context, 'Veuillez choisir le secteur et la date d’arrivée.', error: true);
      return;
    }
    setState(() => saving = true);
    try {
      var path = widget.member?.photoPath;
      if (newPhoto != null) path = await uploadPhoto(newPhoto!);
      final m = Member(
        nom: nom.text.trim(),
        prenoms: prenoms.text.trim(),
        telephone: telephone.text.trim(),
        quartier: quartier.text.trim(),
        adresse: adresse.text.trim(),
        secteur: selectedSector!,
        dateArrivee: arrivalDate!,
        photoPath: path,
      );
      if (widget.member == null) {
        await insertMember(m);
      } else {
        await updateMember(widget.member!.id!, m);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        showMsg(context, 'Échec de l’enregistrement : ${errText(e)}', error: true);
      }
    }
  }

  Widget field(
    String label,
    TextEditingController c,
    IconData icon, {
    TextInputType type = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: navy, fontWeight: FontWeight.w700, fontSize: 12),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: c,
          keyboardType: type,
          maxLines: maxLines,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Ce champ est obligatoire' : null,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF9A7A3E)),
            hintText: label,
          ),
        ),
      ],
    );
  }

  Widget sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(top: 25, bottom: 15),
        child: Text(
          t,
          style: const TextStyle(
            color: Color(0xFF9A7A3E),
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final editing = widget.member != null;
    final allowed = widget.profile.secteursModifiables;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          editing ? 'MODIFIER LE MEMBRE' : 'NOUVEAU MEMBRE',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 1),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: GestureDetector(
                onTap: choosePhotoSource,
                child: Stack(
                  children: [
                    newPhoto != null
                        ? CircleAvatar(
                            radius: 56,
                            backgroundImage: MemoryImage(newPhoto!),
                          )
                        : MemberAvatar(
                            path: widget.member?.photoPath,
                            initial: '+',
                            radius: 56,
                          ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: gold,
                        child: const Icon(Icons.photo_camera, size: 18, color: navy),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text('Photo du membre (facultative)',
                  style: TextStyle(fontSize: 11, color: Colors.black54)),
            ),
            sectionTitle('INFORMATIONS PERSONNELLES'),
            field('Nom', nom, Icons.person_outline),
            const SizedBox(height: 15),
            field('Prénoms', prenoms, Icons.badge_outlined),
            const SizedBox(height: 15),
            field('Numéro de téléphone', telephone, Icons.phone_outlined,
                type: TextInputType.phone),
            sectionTitle('LOCALISATION'),
            field('Quartier', quartier, Icons.location_on_outlined),
            const SizedBox(height: 15),
            field('Adresse détaillée (précisions du domicile)', adresse,
                Icons.map_outlined,
                maxLines: 2),
            const SizedBox(height: 15),
            const Text('Secteur',
                style: TextStyle(color: navy, fontWeight: FontWeight.w700, fontSize: 12)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: allowed.contains(selectedSector) ? selectedSector : null,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.groups_outlined, color: gold),
                hintText: 'Sélectionner un secteur',
              ),
              items: allowed
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => selectedSector = v),
            ),
            sectionTitle('INFORMATIONS ECCLÉSIASTIQUES'),
            const Text('Date d’arrivée dans l’église',
                style: TextStyle(color: navy, fontWeight: FontWeight.w700, fontSize: 12)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: chooseDate,
              icon: const Icon(Icons.calendar_month, color: navy),
              label: Text(
                arrivalDate == null ? 'Choisir la date d’arrivée' : fmtDate(arrivalDate!),
                style: const TextStyle(color: navy),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 17),
                side: const BorderSide(color: Color(0xFFE0E3E8)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: saving ? null : save,
                icon: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: gold),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  editing ? 'ENREGISTRER LES MODIFICATIONS' : 'ENREGISTRER LE MEMBRE',
                  style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

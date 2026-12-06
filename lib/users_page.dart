import 'package:flutter/material.dart';

import 'constants.dart';
import 'models.dart';
import 'services.dart';
import 'widgets.dart';

class _AccessResult {
  final String identifiant;
  final String nomComplet;
  final String password;
  final List<String> sectors;
  final bool voitTout;
  final bool secretaire;
  _AccessResult(this.identifiant, this.nomComplet, this.password, this.sectors, this.voitTout, this.secretaire);
}

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  List<Profile> profiles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    try {
      final p = await loadProfiles();
      if (!mounted) return;
      setState(() {
        profiles = p;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      showMsg(context, errText(e), error: true);
    }
  }

  Future<void> addResponsable() async {
    final r = await showDialog<_AccessResult>(
      context: context,
      builder: (_) => const _AccessDialog(),
    );
    if (r == null) return;
    try {
      await createResponsable(
        identifiant: r.identifiant,
        nomComplet: r.nomComplet,
        password: r.password,
        sectors: r.sectors,
        voitTout: r.voitTout,
        role: r.secretaire ? 'admin' : 'responsable',
      );
      if (mounted) showMsg(context, 'Compte créé pour ${r.nomComplet}.');
      await reload();
    } catch (e) {
      if (mounted) showMsg(context, errText(e), error: true);
    }
  }

  Future<void> editAccess(Profile p) async {
    final r = await showDialog<_AccessResult>(
      context: context,
      builder: (_) => _AccessDialog(existing: p),
    );
    if (r == null) return;
    try {
      await saveAssignments(p.id, r.sectors, r.voitTout);
      await reload();
    } catch (e) {
      if (mounted) showMsg(context, errText(e), error: true);
    }
  }

  Future<void> remove(Profile p) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Retirer l’accès de ${p.nomComplet} ?'),
        content: const Text(
          'Il ne pourra plus utiliser l’application. Les fiches des membres ne sont pas supprimées.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Retirer')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await removeProfile(p.id);
      await reload();
    } catch (e) {
      if (mounted) showMsg(context, errText(e), error: true);
    }
  }

  Future<void> swap() async {
    final resp = profiles.where((p) => !p.isAdmin).toList();
    if (resp.length < 2) {
      showMsg(context, 'Il faut au moins deux responsables pour échanger.', error: true);
      return;
    }
    Profile? a;
    Profile? b;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Échanger les secteurs'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Profile>(
                value: a,
                isExpanded: true,
                decoration: const InputDecoration(hintText: 'Premier responsable'),
                items: resp
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.nomComplet)))
                    .toList(),
                onChanged: (v) => setS(() => a = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Profile>(
                value: b,
                isExpanded: true,
                decoration: const InputDecoration(hintText: 'Second responsable'),
                items: resp
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.nomComplet)))
                    .toList(),
                onChanged: (v) => setS(() => b = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
            TextButton(
              onPressed: (a != null && b != null && a!.id != b!.id)
                  ? () => Navigator.pop(ctx, true)
                  : null,
              child: const Text('Échanger'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || a == null || b == null) return;
    try {
      await swapSectors(a!, b!);
      if (mounted) showMsg(context, 'Secteurs échangés.');
      await reload();
    } catch (e) {
      if (mounted) showMsg(context, errText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = db.auth.currentUser?.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('UTILISATEURS'),
        actions: [
          IconButton(
            tooltip: 'Échanger les secteurs',
            icon: const Icon(Icons.swap_horiz),
            onPressed: swap,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addResponsable,
        backgroundColor: gold,
        foregroundColor: navy,
        icon: const Icon(Icons.person_add),
        label: const Text('Responsable'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: gold))
          : RefreshIndicator(
              onRefresh: reload,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                itemCount: profiles.length,
                itemBuilder: (context, i) {
                  final p = profiles[i];
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.nomComplet,
                                      style: const TextStyle(
                                        color: navy,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      '@${p.identifiant} • ${p.isAdmin ? 'Administrateur' : 'Responsable'}',
                                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                                    ),
                                  ],
                                ),
                              ),
                              if (!p.isAdmin)
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: navy),
                                  onPressed: () => editAccess(p),
                                ),
                              if (p.id != me)
                                IconButton(
                                  icon: const Icon(Icons.person_off_outlined,
                                      color: Colors.redAccent),
                                  onPressed: () => remove(p),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (p.isAdmin)
                            const Text('Accès complet à tous les secteurs',
                                style: TextStyle(fontSize: 12))
                          else ...[
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: p.assignes.isEmpty
                                  ? [const Text('Aucun secteur attribué',
                                      style: TextStyle(fontSize: 12, color: Colors.black54))]
                                  : p.assignes
                                      .map((s) => Chip(
                                            label: Text(s, style: const TextStyle(fontSize: 11)),
                                            backgroundColor: const Color(0xFFF5F0E5),
                                            visualDensity: VisualDensity.compact,
                                          ))
                                      .toList(),
                            ),
                            if (p.voitTout)
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Text('+ peut consulter les autres secteurs (lecture seule)',
                                    style: TextStyle(fontSize: 11, color: Colors.black54)),
                              ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _AccessDialog extends StatefulWidget {
  final Profile? existing;
  const _AccessDialog({this.existing});

  @override
  State<_AccessDialog> createState() => _AccessDialogState();
}

class _AccessDialogState extends State<_AccessDialog> {
  final idCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final pwdCtrl = TextEditingController();
  late final Set<String> selected;
  late bool voitTout;
  bool secretaire = false;
  String? error;

  bool get creating => widget.existing == null;

  @override
  void initState() {
    super.initState();
    selected = {...?widget.existing?.assignes};
    voitTout = widget.existing?.voitTout ?? false;
  }

  @override
  void dispose() {
    idCtrl.dispose();
    nameCtrl.dispose();
    pwdCtrl.dispose();
    super.dispose();
  }

  void submit() {
    if (creating) {
      final id = idCtrl.text.trim().toLowerCase();
      if (!RegExp(r'^[a-z0-9._-]{3,}$').hasMatch(id)) {
        setState(() => error =
            'Identifiant : 3 caractères minimum, sans espace ni accent (ex: kouame.m).');
        return;
      }
      if (nameCtrl.text.trim().isEmpty) {
        setState(() => error = 'Saisissez le nom du responsable.');
        return;
      }
      if (pwdCtrl.text.length < 6) {
        setState(() => error = 'Le mot de passe doit contenir au moins 6 caractères.');
        return;
      }
    }
    Navigator.pop(
      context,
      _AccessResult(
        idCtrl.text.trim().toLowerCase(),
        nameCtrl.text.trim(),
        pwdCtrl.text,
        selected.toList(),
        voitTout,
        secretaire,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(creating ? 'Nouveau responsable' : 'Secteurs de ${widget.existing!.nomComplet}'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (creating) ...[
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(hintText: 'Nom complet'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: idCtrl,
                  autocorrect: false,
                  decoration: const InputDecoration(hintText: 'Identifiant de connexion'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pwdCtrl,
                  decoration: const InputDecoration(hintText: 'Mot de passe (6 caractères min.)'),
                ),
                const SizedBox(height: 14),
              ],
              if (creating)
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Compte secrétaire (accès à tous les secteurs)'),
                  value: secretaire,
                  onChanged: (v) => setState(() => secretaire = v),
                ),
              const Text('Secteurs attribués (lecture + modification)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              ...secteurs.map(
                (s) => CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(s),
                  value: selected.contains(s),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      selected.add(s);
                    } else {
                      selected.remove(s);
                    }
                  }),
                ),
              ),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: const Text('Peut consulter tous les secteurs (lecture seule)'),
                value: voitTout,
                onChanged: (v) => setState(() => voitTout = v),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        TextButton(onPressed: submit, child: Text(creating ? 'Créer' : 'Enregistrer')),
      ],
    );
  }
}

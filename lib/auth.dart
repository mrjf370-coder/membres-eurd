import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'constants.dart';
import 'home_shell.dart';
import 'models.dart';
import 'services.dart';
import 'widgets.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Profile? profile;
  bool loading = true;
  bool noProfile = false;
  StreamSubscription<AuthState>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = db.auth.onAuthStateChange.listen((state) {
      if (state.event == AuthChangeEvent.signedIn ||
          state.event == AuthChangeEvent.signedOut) {
        _load();
      }
    });
    _load();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    Profile? p;
    var missing = false;
    if (db.auth.currentSession != null) {
      try {
        p = await loadMyProfile();
        missing = p == null;
      } catch (_) {
        p = null;
      }
    }
    if (!mounted) return;
    setState(() {
      profile = p;
      noProfile = missing;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: gold)),
      );
    }
    if (profile != null) {
      final p = profile!;
      if (!p.isAdmin && p.assignes.isEmpty && !p.voitTout) {
        return PendingPage(name: p.nomComplet, onRefresh: _load);
      }
      return HomeShell(key: ValueKey(p.id), profile: p);
    }
    if (db.auth.currentSession != null) {
      // Connecté mais sans profil (accès retiré) ou erreur réseau
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 54, color: gold),
                const SizedBox(height: 14),
                Text(
                  noProfile
                      ? 'Votre accès a été retiré ou n’est pas encore activé. Contactez l’administrateur.'
                      : 'Impossible de charger votre profil. Vérifiez votre connexion.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: navy, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: noProfile ? signOut : _load,
                  child: Text(noProfile ? 'Se déconnecter' : 'Réessayer'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return const LoginPage();
  }
}

class PendingPage extends StatelessWidget {
  final String name;
  final Future<void> Function() onRefresh;
  const PendingPage({super.key, required this.name, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.hourglass_top, size: 56, color: gold),
              const SizedBox(height: 14),
              Text(
                'Bienvenue $name',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: navy,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Votre compte est créé. L’administrateur doit maintenant vous attribuer vos secteurs. Revenez dans un moment et appuyez sur « Actualiser ».',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Actualiser'),
              ),
              TextButton(onPressed: signOut, child: const Text('Se déconnecter')),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final idCtrl = TextEditingController();
  final pwdCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final codeCtrl = TextEditingController();
  String? secteur;
  String profession = 'responsable';
  int places = 0;
  bool busy = false;
  bool hide = true;
  bool register = false;

  @override
  void dispose() {
    idCtrl.dispose();
    pwdCtrl.dispose();
    nameCtrl.dispose();
    codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    setState(() => register = !register);
    if (register) {
      final n = await secretairesRestants();
      if (!mounted) return;
      setState(() {
        places = n;
        if (n <= 0 && profession == 'secretaire') profession = 'responsable';
      });
    }
  }

  Future<void> _submit() async {
    final id = idCtrl.text.trim().toLowerCase();
    if (id.isEmpty || pwdCtrl.text.isEmpty) {
      showMsg(context, 'Saisissez votre identifiant et votre mot de passe.', error: true);
      return;
    }
    if (register) {
      if (nameCtrl.text.trim().isEmpty) {
        showMsg(context, 'Saisissez votre nom et prénoms.', error: true);
        return;
      }
      if (!RegExp(r'^[a-z0-9._-]{3,}$').hasMatch(id)) {
        showMsg(context,
            'Identifiant : 3 caractères minimum, sans espace ni accent (ex: kouame.m).',
            error: true);
        return;
      }
      if (pwdCtrl.text.length < 6) {
        showMsg(context, 'Le mot de passe doit contenir au moins 6 caractères.', error: true);
        return;
      }
      if (profession == 'responsable' && secteur == null) {
        showMsg(context, 'Choisissez votre secteur.', error: true);
        return;
      }
      if (codeCtrl.text.trim().isEmpty) {
        showMsg(context, 'Saisissez le code donné par le secrétariat.', error: true);
        return;
      }
    }
    setState(() => busy = true);
    try {
      if (register) {
        await signUpSelf(
          identifiant: id,
          nomComplet: nameCtrl.text,
          password: pwdCtrl.text,
          profession: profession,
          secteur: profession == 'responsable' ? secteur : null,
          code: codeCtrl.text,
        );
        if (db.auth.currentSession == null) {
          // Connexion explicite si l'inscription ne connecte pas automatiquement
          await signIn(id, pwdCtrl.text);
        }
      } else {
        await signIn(id, pwdCtrl.text);
      }
    } catch (e) {
      if (mounted) showMsg(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: gold, width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/Logos Eurd.jpg',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.church, color: navy, size: 48),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'MEMBRES EURD PK18',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    register ? 'Créer mon compte responsable' : 'Espace réservé aux responsables',
                    style: const TextStyle(color: gold, fontSize: 12, letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        if (register) ...[
                          TextField(
                            controller: nameCtrl,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.badge_outlined),
                              hintText: 'Nom et prénoms',
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextField(
                          controller: idCtrl,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.person_outline),
                            hintText: register ? 'Choisir un identifiant' : 'Identifiant',
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: pwdCtrl,
                          obscureText: hide,
                          onSubmitted: (_) => register ? null : _submit(),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline),
                            hintText: register ? 'Choisir un mot de passe' : 'Mot de passe',
                            suffixIcon: IconButton(
                              icon: Icon(hide ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => hide = !hide),
                            ),
                          ),
                        ),
                        if (register) ...[
                          const SizedBox(height: 14),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Ma profession',
                              style: TextStyle(
                                color: navy,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ChoiceChip(
                                label: const Text('Responsable de secteur'),
                                selected: profession == 'responsable',
                                onSelected: (_) =>
                                    setState(() => profession = 'responsable'),
                              ),
                              if (places > 0)
                                ChoiceChip(
                                  label: Text('Secrétaire ($places place${places > 1 ? 's' : ''})'),
                                  selected: profession == 'secretaire',
                                  onSelected: (_) =>
                                      setState(() => profession = 'secretaire'),
                                ),
                            ],
                          ),
                          if (profession == 'responsable') ...[
                            const SizedBox(height: 14),
                            DropdownButtonFormField<String>(
                              value: secteur,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.groups_outlined),
                                hintText: 'Mon secteur',
                              ),
                              items: secteurs
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                  .toList(),
                              onChanged: (v) => setState(() => secteur = v),
                            ),
                          ],
                          const SizedBox(height: 14),
                          TextField(
                            controller: codeCtrl,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.vpn_key_outlined),
                              hintText: 'Code d’accès (donné par le secrétariat)',
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: busy ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: navy,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: busy
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: gold,
                                    ),
                                  )
                                : Text(
                                    register ? 'CRÉER MON COMPTE' : 'SE CONNECTER',
                                    style: const TextStyle(fontWeight: FontWeight.w800),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: busy ? null : _toggle,
                          child: Text(
                            register
                                ? 'J’ai déjà un compte : me connecter'
                                : 'Première fois ? Créer mon compte',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

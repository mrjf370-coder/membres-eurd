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
      return HomeShell(key: ValueKey(profile!.id), profile: profile!);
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

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final idCtrl = TextEditingController();
  final pwdCtrl = TextEditingController();
  bool busy = false;
  bool hide = true;

  @override
  void dispose() {
    idCtrl.dispose();
    pwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (idCtrl.text.trim().isEmpty || pwdCtrl.text.isEmpty) {
      showMsg(context, 'Saisissez votre identifiant et votre mot de passe.', error: true);
      return;
    }
    setState(() => busy = true);
    try {
      await signIn(idCtrl.text, pwdCtrl.text);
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
                  const Text(
                    'Espace réservé aux responsables',
                    style: TextStyle(color: gold, fontSize: 12, letterSpacing: 1.2),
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
                        TextField(
                          controller: idCtrl,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.person_outline),
                            hintText: 'Identifiant',
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: pwdCtrl,
                          obscureText: hide,
                          onSubmitted: (_) => _login(),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline),
                            hintText: 'Mot de passe',
                            suffixIcon: IconButton(
                              icon: Icon(hide ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => hide = !hide),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: busy ? null : _login,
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
                                : const Text(
                                    'SE CONNECTER',
                                    style: TextStyle(fontWeight: FontWeight.w800),
                                  ),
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

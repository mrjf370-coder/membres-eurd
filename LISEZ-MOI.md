# MEMBRES EURD PK18 – Mise en service (APK Android + iPhone)

## A. Base de données gratuite (Supabase) – 10 min
1. Compte sur https://supabase.com > **New project**.
2. **Authentication > Providers > Email** : désactiver **Confirm email** > Save.
3. **SQL Editor > New query** : coller `supabase_setup.sql` (sans le bloc commenté du point 5) > **Run**.
4. **Authentication > Users > Add user > Create new user** : email `admin@eurd-pk18.app`, mot de passe, cocher **Auto Confirm User**.
5. SQL Editor : exécuter le bloc `insert into public.profiles ...` du point 5 (retirer les `--`).
6. **Project Settings > API** : noter **Project URL** et clé **anon public**.

## B. Obtenir l'APK ET la version iPhone (sans installer Flutter)
1. Créez un compte gratuit sur https://github.com puis un nouveau dépôt **public** (ex: `membres-eurd`).
2. Déposez-y tout le contenu du projet (bouton **Add file > Upload files**, glisser le dossier décompressé, y compris le dossier `.github`).
3. (Facultatif) Les clés de votre projet sont déjà dans `lib/config.dart`, rien à ajouter.
4. Dépôt > **Settings > Pages > Source : GitHub Actions**.
5. Onglet **Actions** > « Compiler APK + iPhone (web) » > **Run workflow** (ou à chaque dépôt de fichiers). Attendre 5 à 10 min.
6. Résultats :
   - **APK** : dans la page du run, section *Artifacts* > `Membres-EURD-PK18-APK` (zip contenant app-release.apk) à envoyer aux responsables Android.
   - **Lien web** (iPhone + Android) : `https://VOTRE-NOM.github.io/membres-eurd/`

## C. Installer
- **Android** : ouvrir l'APK (autoriser « sources inconnues »).
- **iPhone** : ouvrir le lien dans **Safari > Partager > Sur l'écran d'accueil**.

## D. Utilisation
Onglet **Utilisateurs** (admin) : bouton **Responsable** (identifiant + mot de passe + secteurs), icône **⇄** pour échanger des secteurs, interrupteur « consulter tous les secteurs » (lecture seule), icône rouge pour retirer l'accès. Mot de passe oublié : Supabase > Authentication > Users.

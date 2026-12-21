# VPN TI MBI

**Dernière mise à jour : 21 décembre 2026**

VPN TI MBI est une application Android Flutter destinée à vendre des forfaits de données VPN en Go en Centrafrique et au Cameroun. Le système final comporte trois rôles : User, Revendeur et Admin.

## Technologies validées

- Android : Flutter, Kotlin natif si nécessaire.
- Authentification : Firebase Authentication.
- Base de données : Firestore.
- Logique sécurisée : Cloud Functions ou backend privé équivalent.
- Panneaux : React + Vite, hébergement Firebase Hosting.
- VPN : Xray + VLESS/REALITY.
- APK : GitHub Actions.
- Code : dépôt GitHub privé.

Ne pas changer ces choix sans accord. Aucun achat ni service payant sans prix et accord explicite.

## Projet Firebase réel

- Nom : VPN TI MBI.
- Project ID : `vpn-ti-mbi-facf5`.
- Numéro : `819124874646`.
- Application Android : `com.vpntimbi.vpn_ti_mbi`.
- Plan : Spark gratuit, sans carte bancaire.
- Firestore : base `(default)`, région `eur3`, mode Production.
- Authentication anonyme User et e-mail/mot de passe activés.

Le fichier source `firebase/google-services.json` a été reçu et contrôlé. Le workflow le copie vers `android/app/google-services.json` après génération des fichiers Android, puis configure le plugin Google Services Gradle. Ce fichier est une configuration client Firebase ; il ne contient pas de compte de service ni de clé privée serveur.

## Phase 1 — première partie

- Initialisation Firebase au démarrage.
- Connexion automatique User anonyme.
- HWID aléatoire stable par installation, protégé par le stockage sécurisé Android.
- Copier et Partager le HWID.
- Onboarding User en quatre étapes.
- Nom et code promo facultatif conservés localement pour l'instant.
- Cinq onglets User conservés : Accueil, Compte, Partage, Logs, Réglages.

**Limites :** aucun profil n'est encore écrit dans Firestore ; aucune preuve cryptographique n'est encore vérifiée par un serveur ; aucun quota, stock, code, recharge ou transfert réel ; aucun tunnel VPN. L'accueil affiche 0 Go et activation en attente. Cloud Functions nécessite Blaze, qui n'est pas activé.

## Fabrication de l'APK

GitHub Actions génère les fichiers Android, configure Firebase, télécharge les dépendances, lance `flutter analyze` et `flutter test`, construit l'APK Release et publie l'artefact `vpn-ti-mbi-test-apk`.

Ne déclarer l'APK prêt qu'après confirmation du build vert et de la présence de l'artefact.

## Documents à lire

1. `AGENTS.md`
2. `docs/01-CAHIER-USER.md`
3. `docs/02-CAHIER-REVENDEUR.md`
4. `docs/03-CAHIER-ADMIN.md`
5. `docs/04-ARCHITECTURE.md`
6. `docs/05-REGLES-METIER.md`
7. `docs/06-DECISIONS.md`
8. `docs/07-ETAT-DU-PROJET.md`
9. `docs/08-PLAN-ET-TESTS.md`
10. `docs/09-MODE-DE-TRAVAIL.md`
11. `docs/10-COUTS.md`
12. `docs/11-GARDIEN-ANTI-TORRENT.md`

Les Go représentent de l'argent. Les opérations sensibles doivent toujours passer par un backend de confiance et des transactions. Ne jamais modifier les quotas directement depuis l'application.

# VPN TI MBI

**But du fichier :** présenter le projet et guider toute personne ou IA qui reprend le travail.
**Dernière mise à jour : 17 décembre 2026**

## But du projet

VPN TI MBI est une application VPN Android destinée à vendre des forfaits de données en Go en Centrafrique et au Cameroun. Les Go représentent de l'argent et chaque mouvement doit être contrôlé.

Le système possède trois rôles : User (client VPN), Revendeur (stock, recharges et codes) et Admin (contrôle global). Les trois rôles partagent les mêmes comptes, quotas, codes et serveurs.

## Technologies validées

- Android : Flutter, avec Kotlin natif si nécessaire pour les fonctions VPN et proxy.
- Authentification : Firebase Authentication.
- Base de données : Firebase Firestore.
- Logique sécurisée : Firebase Cloud Functions.
- Panneaux Revendeur et Admin : React + Vite, mobile-first.
- Hébergement web : Firebase Hosting.
- VPN : Xray avec VLESS.
- Premier serveur : Ubuntu sur OVH France VPS-2.
- APK : GitHub Actions.
- Code source : dépôt GitHub privé.

Ne pas changer ces choix sans accord explicite.

## Budget de départ validé

- OVH France VPS-2 : 8,65 € TTC/mois, environ 5 675 FCFA.
- Firebase : quotas gratuits selon l'usage, puis formule Blaze à l'usage. Le coût réel est variable.
- Firebase Hosting : gratuit dans les limites prévues.
- GitHub Actions : allocation incluse selon les limites du compte.
- Domaine : facultatif au début.

Aucun achat ni activation payante sans prix préalable et accord explicite. Le VPS n'est pas acheté.

## Première version de test

La première étape contient uniquement un écran d'accueil Flutter. Elle ne contient pas encore Firebase, de compte utilisateur, de serveur VPN ou de connexion VLESS.

Fichiers principaux :
- `pubspec.yaml` : configuration Flutter.
- `lib/main.dart` : écran d'accueil.
- `test/widget_test.dart` : test automatique de l'écran.
- `.github/workflows/android-apk.yml` : workflow de fabrication de l'APK.

Le workflow génère les fichiers Android standards pendant la compilation, lance l'analyse et le test Flutter, construit l'APK Release et publie l'artefact `vpn-ti-mbi-test-apk`. Le résultat doit être vérifié dans GitHub Actions avant de déclarer l'APK disponible.

## Fabrication de l'APK

Dans GitHub, ouvrir l'onglet **Actions**, puis le workflow **Construire APK Android**. Le fichier APK ne doit être annoncé comme prêt que si une exécution est réussie et que l'artefact est visible.

## Ordre obligatoire de lecture pour une nouvelle IA

1. AGENTS.md
2. docs/01-CAHIER-USER.md
3. docs/02-CAHIER-REVENDEUR.md
4. docs/03-CAHIER-ADMIN.md
5. docs/04-ARCHITECTURE.md
6. docs/05-REGLES-METIER.md
7. docs/06-DECISIONS.md
8. docs/07-ETAT-DU-PROJET.md
9. docs/08-PLAN-ET-TESTS.md
10. docs/09-MODE-DE-TRAVAIL.md
11. docs/10-COUTS.md

La mémoire écrite est la référence de reprise. L'IA doit aussi vérifier le dépôt réel avant toute modification. Une fonction non testée doit rester indiquée comme non terminée.

## Règle essentielle

Aucun téléphone ni panneau ne modifie directement les quotas ou les stocks. Les opérations sensibles passent par Cloud Functions, sont vérifiées avec des transactions Firestore et produisent un historique conservé.

## Prochaine étape

Vérifier que GitHub Actions construit correctement l'APK de test, puis le faire installer et tester sur Android.


## État et architecture validée — Phase 1 réelle (21/12/2026)

Le dépôt est en transition de la maquette vers la Phase 1 réelle. Le code actuellement présent reste une maquette Flutter : Firebase n'est pas connecté et les données d'exemple ne sont pas réelles.

- User : HWID aléatoire stable + Firebase Authentication anonyme + preuve par clé privée Android Keystore.
- Revendeur/Admin : Firebase Authentication e-mail + mot de passe au départ. TOTP sera obligatoire avant les stocks d'argent et le lancement commercial.
- Firestore : comptes liés au HWID, quotas, dates, statuts, origine Revendeur et historique.
- Démarrage Firebase sur Spark sans carte bancaire. Cloud Functions et opérations sensibles attendent Blaze ou un backend privé sécurisé. Aucune recharge réelle sans backend de confiance.
- App Check préparé sans blocage dur au départ pour APK hors Play Store.
- Nom de paquet Android vérifié : com.vpntimbi.vpn_ti_mbi.

Voir AGENTS.md et docs/04-ARCHITECTURE.md. Le vrai tunnel VLESS/REALITY, la configuration signée et le comptage réel des Go ne sont pas implémentés.

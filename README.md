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

## Fabrication de l'APK

GitHub Actions doit construire l'application Android à partir du dépôt et publier l'APK comme artefact. Le nom exact du workflow et de l'artefact doit être vérifié dans le dépôt avant de donner une procédure définitive. Ne jamais affirmer qu'un APK est prêt sans vérifier la réussite du workflow et la présence de l'artefact.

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

Lire AGENTS.md, puis tous les cahiers des charges avant toute ligne de code.

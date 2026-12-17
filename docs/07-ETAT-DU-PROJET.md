# État du projet VPN TI MBI

**But du fichier :** permettre de reprendre le travail au dernier point réellement vérifié.
**Dernière mise à jour : 17 décembre 2026**

## FAIT

- Les cahiers des charges User, Revendeur et Admin sont disponibles dans le dépôt.
- L'architecture technique de départ et le budget estimatif ont été validés.
- Le dépôt privé Oyono-Mathias/VPN-TI-MBI est accessible en écriture ; branche principale : `main`.
- Les documents de référence et les règles métier ont été créés.
- Le projet Flutter et le workflow GitHub Actions de fabrication APK sont en place.
- **Premier APK minimal testé sur le téléphone du propriétaire : RÉUSSI.** Le propriétaire confirme que l'application s'ouvre et affiche « VPN TI MBI », « Application installée » et « Version de test 0.1.0 ».
- Le nouvel écran Accueil User est développé en maquette : fond bleu nuit, menu bas à cinq entrées, bouton Connecter en simulation, quota illustratif et serveur Auto.
- Les cinq entrées du menu sont visibles et navigables ; Compte, Partage, Logs et Réglages affichent pour l'instant un message « écran en préparation ».
- Les valeurs de quota, expiration et état du compte sont fictives et identifiées comme données de démonstration.
- Aucun Firebase, aucune donnée réelle, aucun tunnel VPN ni serveur VPN n'est connecté.
- Aucun VPS acheté et aucun service payant activé.

## EN COURS

- Vérifier automatiquement le nouvel écran avec `flutter analyze` et `flutter test`.
- Construire et publier l'APK Release de la maquette Accueil User.
- Faire installer ce nouvel APK et vérifier son affichage sur le téléphone du propriétaire.

## RESTE À FAIRE

- Corriger toute erreur trouvée pendant la compilation ou le test sur téléphone.
- Recueillir les retours du propriétaire sur le design avant de construire les autres écrans.
- Définir le nom commercial, le logo et les couleurs finales avant le design définitif.
- Décider les points ouverts de `docs/06-DECISIONS.md`.
- Préparer Firebase uniquement après validation de l'étape de maquette et sans dépense non autorisée.
- Développer les fonctions réelles User, puis les espaces Revendeur et Admin selon le plan validé.
- Ne pas acheter le VPS avant un nouvel accord explicite.

## Détails de la maquette Accueil User

Fichiers :
- `lib/main.dart` : interface Accueil User, navigation inférieure et interactions visuelles simulées.
- `test/widget_test.dart` : tests de l'accueil, du menu et du bouton de simulation.
- `pubspec.yaml` : version de maquette 0.2.0+2.
- `.github/workflows/android-apk.yml` : analyse, tests, compilation et publication de l'APK.

Éléments visibles :
- En-tête VPN TI MBI et état hors ligne.
- Carte centrale avec bouton Connecter / Arrêter la simulation.
- Quota fictif : 12,5 Go restants sur 20 Go.
- Serveur Auto par défaut, avec choix France/Allemagne uniquement en mode démo.
- Informations illustratives d'expiration et d'état du compte.
- Menu bas : Accueil, Compte, Partage, Logs, Réglages.

**Attention :** le bouton Connecter ne démarre aucun VPN. Il change uniquement l'apparence du bouton et affiche « Simulation activée ». Les autres chiffres sont fictifs.

## Résultats de tests

- Premier APK : compilation GitHub Actions réussie.
- Premier APK : installation et ouverture sur le téléphone du propriétaire confirmées.
- Nouvelle maquette : tests GitHub Actions en attente de résultat.
- Test du nouvel APK sur téléphone : en attente.
- Test VPN réel : NON EFFECTUÉ.
- Test Firebase/Cloud Functions : NON EFFECTUÉ.

## Historique documentaire

Les cahiers docs/01 à docs/03 sont des reconstitutions structurées des exigences disponibles dans le contexte du projet. Ils ne sont pas certifiés comme copies intégrales mot pour mot des textes sources originaux.

## Règle de mise à jour

Après chaque étape, mettre à jour ce fichier directement dans GitHub. Mettre aussi à jour `docs/06-DECISIONS.md` si une décision change. Ne cocher un test que s'il a réellement réussi.

## Prochaine étape exacte

Vérifier le résultat de GitHub Actions pour la maquette 0.2.0+2, récupérer l'APK si la compilation réussit, puis le faire tester sur le téléphone Android du propriétaire.

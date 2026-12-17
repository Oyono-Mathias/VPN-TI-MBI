# État du projet VPN TI MBI

**But du fichier :** permettre à une nouvelle IA de reprendre le travail au dernier point vérifié sans recommencer.
**Dernière mise à jour : 17 décembre 2026**

## FAIT

- Les cahiers des charges User, Revendeur et Admin ont été fournis dans les échanges du projet.
- L'architecture technique de départ et le budget estimatif ont été validés.
- Le dépôt privé Oyono-Mathias/VPN-TI-MBI est accessible en écriture à l'IA.
- Les 12 fichiers de mémoire documentaire ont été créés et vérifiés.
- La branche principale est `main`.
- Le projet Flutter minimal est créé : `pubspec.yaml`, `lib/main.dart`, `test/widget_test.dart`, `.gitignore`.
- L'écran d'accueil sombre VPN TI MBI est créé. Cette version ne contient ni Firebase, ni compte, ni fonction VPN.
- Le workflow GitHub Actions est créé : `.github/workflows/android-apk.yml`.
- Une première erreur d'analyse Flutter concernant l'import Material a été corrigée.
- Une règle de concurrence a été ajoutée au workflow.
- **GitHub Actions run #8 : SUCCÈS.** Analyse du code, test Flutter, compilation APK Release et publication de l'artefact sont tous réussis.
- Artefact publié : `vpn-ti-mbi-test-apk`, taille 20 629 884 octets (environ 19,7 Mio).
- Artefact GitHub : ID `17149088000`, disponible jusqu'au 24 décembre 2026 à 18:29 UTC.
- L'APK est disponible dans l'onglet Actions du dépôt privé, dans l'exécution #8.
- Aucun VPS acheté et aucun service payant activé.

## EN COURS

- Faire télécharger et installer l'APK par le propriétaire sur son téléphone Android.
- Faire confirmer que l'écran d'accueil s'affiche correctement.

## RESTE À FAIRE

- Corriger tout problème rencontré à l'installation ou à l'ouverture sur le téléphone.
- Définir le nom commercial, le logo et les couleurs finales avant le design définitif.
- Décider les points ouverts listés dans docs/06-DECISIONS.md.
- Préparer Firebase seulement après les étapes prévues, sans activer de dépense sans accord.
- Ne pas acheter le VPS avant un nouvel accord explicite.
- Développer ensuite les fonctions par petites étapes validées.

## Détails de la première étape Flutter

Fichiers :
- `pubspec.yaml` : configuration Flutter.
- `lib/main.dart` : écran d'accueil.
- `test/widget_test.dart` : test automatique de l'accueil.
- `.gitignore` : fichiers temporaires et secrets à ne pas envoyer dans Git.
- `.github/workflows/android-apk.yml` : fabrication automatique de l'APK.

Le workflow génère les fichiers Android standards pendant la compilation dans GitHub Actions. Ces fichiers générés ne sont pas encore enregistrés dans le dépôt. Le projet reste volontairement minimal.

## Résultats des tests vérifiés

- Lecture des documents obligatoires : RÉUSSIE.
- Inspection de l'arbre GitHub : RÉUSSIE.
- Vérification du dépôt : privé, branche `main`.
- Workflow GitHub Actions : RÉUSSI, exécution #8.
- Installation Java : RÉUSSIE.
- Installation Flutter stable : RÉUSSIE.
- Génération des fichiers Android : RÉUSSIE.
- Téléchargement des dépendances : RÉUSSI.
- `flutter analyze` : RÉUSSI.
- `flutter test` : RÉUSSI.
- `flutter build apk --release` : RÉUSSI.
- Publication de l'artefact : RÉUSSIE.
- Test sur téléphone Android : EN ATTENTE.
- Test VPN réel : NON EFFECTUÉ.
- Test Firestore/Cloud Functions : NON EFFECTUÉ.

L'APK de test est bien construit et publié. Cela ne prouve pas encore son installation ou son fonctionnement sur le téléphone du propriétaire.

## Historique documentaire

Les cahiers docs/01 à docs/03 sont des reconstitutions structurées des exigences disponibles dans le contexte du projet. Ils ne sont pas certifiés comme copies intégrales mot pour mot des textes sources originaux. Si les textes complets sont fournis ultérieurement, comparer et compléter ces documents.

## Règle de mise à jour

Après chaque étape de travail, mettre à jour ce fichier directement dans GitHub. Mettre aussi à jour docs/06-DECISIONS.md si une décision change. Une étape n'est pas terminée sans cette mise à jour.

## Prochaine étape exacte

Le propriétaire télécharge l'artefact `vpn-ti-mbi-test-apk` depuis GitHub Actions, installe l'APK sur Android et confirme si l'écran d'accueil s'ouvre.

# État du projet VPN TI MBI

**But du fichier :** permettre à une nouvelle IA de reprendre le travail au dernier point vérifié sans recommencer.
**Dernière mise à jour : 17 décembre 2026**

## FAIT

- Les cahiers des charges User, Revendeur et Admin ont été fournis dans les échanges du projet.
- L'architecture technique de départ et le budget estimatif ont été validés.
- Le dépôt privé Oyono-Mathias/VPN-TI-MBI est accessible en écriture à l'IA.
- Les 12 fichiers de mémoire documentaire ont été créés et vérifiés.
- Le propriétaire a confirmé que l'IA écrit directement dans GitHub ; il ne fait pas de copier-coller de fichiers.
- La branche principale est `main`.
- Première structure Flutter créée : `pubspec.yaml`, `lib/main.dart`, `test/widget_test.dart`, `.gitignore`.
- Premier écran d'accueil sombre VPN TI MBI créé, sans Firebase ni fonction VPN.
- Workflow GitHub Actions créé : `.github/workflows/android-apk.yml`.
- Le workflow apparaît comme actif dans GitHub Actions.
- Une première exécution a bien généré les fichiers Android et téléchargé les dépendances ; l'analyse a échoué uniquement sur l'avertissement de dépréciation de material.dart. Correction appliquée dans lib/main.dart.
- Une règle de concurrence a été ajoutée au workflow pour éviter de lancer plusieurs compilations simultanément.
- Le workflow prévoit : installation Java/Flutter, génération des fichiers Android standards, récupération des dépendances, analyse, test Flutter, construction APK Release et publication de l'artefact `vpn-ti-mbi-test-apk`.
- Les fichiers créés ont été relus sur GitHub.
- Aucun VPS acheté et aucun service payant activé.

## EN COURS

- Corriger le premier échec de l'analyse Flutter : Flutter 3.50 signale l'import material.dart comme ancien ; un commentaire de compatibilité ciblé a été ajouté.
- Vérifier la nouvelle exécution du workflow après cette correction.
- Vérifier que l'analyse et le test Flutter passent.
- Vérifier que l'APK Release est construit et que l'artefact est disponible.
- Faire installer et tester l'APK sur le téléphone Android du propriétaire.

## RESTE À FAIRE

- Corriger toute erreur de compilation ou de test avant de poursuivre.
- Faire confirmer l'affichage de l'écran d'accueil sur le téléphone.
- Définir le nom commercial, le logo et les couleurs finales avant le design définitif.
- Décider les points ouverts listés dans docs/06-DECISIONS.md.
- Préparer Firebase seulement après les étapes de test prévues, sans activer de dépense sans accord.
- Ne pas acheter le VPS avant un nouvel accord explicite.
- Développer ensuite les fonctions par petites étapes validées.

## Détails de la première étape Flutter

Fichiers créés :
- `pubspec.yaml` : configuration du projet Flutter.
- `lib/main.dart` : écran d'accueil de test.
- `test/widget_test.dart` : test automatique des textes de l'accueil.
- `.gitignore` : fichiers temporaires et secrets à ne pas envoyer dans Git.
- `.github/workflows/android-apk.yml` : fabrication automatique de l'APK.

Le workflow génère les fichiers Android standards pendant la compilation dans GitHub Actions. Ces fichiers générés ne sont pas encore enregistrés dans le dépôt. Le projet reste volontairement minimal.

## Derniers tests et résultats

- Lecture des documents obligatoires : RÉUSSIE.
- Inspection de l'arbre GitHub complet : RÉUSSIE.
- Vérification du dépôt : privé, branche `main`.
- Vérification du workflow : PRÉSENT et ACTIF.
- Vérification des fichiers Flutter : RÉUSSIE par relecture GitHub.
- Exécution réelle de `flutter analyze` : PREMIÈRE TENTATIVE ÉCHOUÉE sur l'avertissement de dépréciation de material.dart ; correction appliquée, nouvelle tentative en attente.
- Exécution réelle de `flutter test` : EN ATTENTE du workflow.
- Compilation APK : NON CONFIRMÉE.
- Artefact APK : NON DISPONIBLE / NON VÉRIFIÉ à cette date.
- Test sur téléphone Android : NON EFFECTUÉ.
- Test VPN réel : NON EFFECTUÉ.
- Test Firestore/Cloud Functions : NON EFFECTUÉ.

Aucun APK ne doit être annoncé comme prêt avant vérification d'un workflow réussi et de la présence de l'artefact.

## Historique documentaire

Les cahiers docs/01 à docs/03 sont des reconstitutions structurées des exigences disponibles dans le contexte du projet. Ils ne sont pas certifiés comme copies intégrales mot pour mot des textes sources originaux. Si les textes complets sont fournis ultérieurement, comparer et compléter ces documents.

## Règle de mise à jour

Après chaque étape de travail, mettre à jour ce fichier directement dans GitHub. Mettre aussi à jour docs/06-DECISIONS.md si une décision change. Une étape n'est pas terminée sans cette mise à jour.

## Prochaine étape exacte

Obtenir un lancement GitHub Actions réussi, vérifier l'APK et son artefact, puis demander au propriétaire de l'installer et de tester uniquement l'écran d'accueil.

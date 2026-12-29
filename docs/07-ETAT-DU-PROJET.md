# État du projet VPN TI MBI

**Dernière mise à jour : 27 décembre 2026**

## FAIT
- Test physique du premier APK signé run 74, version 0.8.0+9 : quatre lectures HWID identiques `TI-30E9-CFEC-D4CB-4FA7` (installation, effacement des données, désinstallation/réinstallation du même APK, deuxième effacement des données).
- Signature permanente validée sur téléphone : empreintes SHA-1 et SHA-256 de l'APK conformes au certificat.
- Parcours client version 0.9.7+17 testé et validé physiquement le 24/12/2026 : HWID stable, activation « En attente » correcte, accueil direct après réouverture.
- Session anonyme Firebase confirmée fonctionnelle sur le téléphone de test ; aucun e-mail ni mot de passe demandé au client.
- Architecture HWID validée.
- Projet Firebase créé par le propriétaire : `vpn-ti-mbi-facf5`, numéro `819124874646`.
- Application Android Firebase enregistrée avec le package exact `com.vpntimbi.vpn_ti_mbi`.
- Firestore créé en Production dans la région `eur3`.
- Authentification anonyme User activée dans Firebase.
- Le fichier `google-services.json` reçu a été vérifié : projet et package correspondent.
- Code Phase 1 préparé : Firebase Core/Auth, connexion anonyme au démarrage, création HWID aléatoire protégé, Copier/Partager et onboarding en quatre étapes.
- Les cinq onglets User sont conservés avec un état honnête : 0 Go, activation en attente, aucun serveur connecté.
- Les données de démonstration Revendeur/Admin et les faux quotas ne sont plus affichés dans le parcours User.

## EN COURS
- Vérification GitHub Actions de l'interface 0.9.7+17 et test écran par écran sur le téléphone.
- Intégration dans GitHub et vérification par GitHub Actions : analyse, tests, génération APK.
- Validation sur le téléphone : connexion Firebase anonyme et stabilité du HWID à vérifier.

## RESTE À FAIRE
- Relier l'état actif/suspendu à une réponse réelle et vérifiée du backend ; l'état en attente est le seul état réel dans cette version.
- Développer le tunnel Xray/VLESS, les mesures réelles de débit/Go et l'activation serveur avant d'autoriser Connecter.
- Vérifier sur téléphone que la session anonyme Firebase se crée réellement.
- Vérifier que le HWID reste identique après fermeture et redémarrage.
- Tester Copier et Partager.
- Vérifier le comportement après effacement des données/réinstallation ; une récupération Admin sera nécessaire.
- Écrire et tester les règles Firestore avant toute lecture/écriture de données.
- Ajouter plus tard la preuve cryptographique avec clé Android Keystore et l'association HWID/UID côté serveur.
- Ajouter le profil Firestore et la validation Revendeur seulement avec backend de confiance.
- Construire les panneaux Revendeur/Admin authentifiés.
- Développer Xray/VLESS, comptage octets, quota et coupure réelle après validation des coûts.

## Limites actuelles — importantes
- Firebase Authentication anonyme est codé ; sa réussite sur le téléphone doit encore être testée.
- Le HWID est conservé localement dans le stockage sécurisé Android. Il n'est pas encore prouvé au serveur.
- Le nom et le code promo sont conservés localement sur le téléphone, pas envoyés dans Firestore.
- Firestore existe mais cette étape ne crée aucun document User et ne modifie aucun quota.
- Cloud Functions ne sont pas disponibles sur Spark. Aucun Blaze n'est activé.
- Aucune recharge, aucun code, aucun transfert, aucun stock et aucun quota réel.
- Aucun tunnel VPN, aucune connexion Xray, aucun comptage de trafic, aucun proxy HTTP/SOCKS.
- La clé de preuve signée, les panneaux Revendeur/Admin et le Gardien restent à développer.
- Le fichier Firebase dans GitHub est une configuration client publique, pas un secret serveur. Aucun compte de service ni clé privée n'a été ajouté.

## Fichiers principaux
- `firebase/google-services.json` : configuration Firebase Android fournie.
- `tool/configure_android_firebase.py` : copie la configuration vers `android/app` et ajoute le plugin Gradle.
- `lib/services/app_startup.dart` : Firebase et connexion anonyme.
- `lib/services/hwid_service.dart` : création et conservation sécurisée du HWID.
- `lib/main.dart` : règles User, onboarding quatre étapes et cinq onglets.
- `test/widget_test.dart` : tests de l'onboarding et de l'absence de faux quotas.
- `.github/workflows/android-apk.yml` : analyse, tests, APK et artefact.

## Diagnostic du run GitHub Actions n° 54 — résolution des dépendances

- Commit : `69e1b44c1160e6e76e23704186e45d61e954f524`.
- L'installation Flutter stable a réussi : Flutter 3.50.3.
- Échec à l'étape `flutter create`, pendant la résolution automatique des dépendances.
- Première erreur réelle :
  `Because share_plus >=10.0.3 <13.0.0 depends on win32 ^5.5.3 and flutter_secure_storage_windows >=4.2.0 depends on win32 ^6.0.1, share_plus >=10.0.3 <13.0.0 is incompatible with flutter_secure_storage >=11.0.0-beta.1.`
- Le résolveur confirme que `vpn_ti_mbi` dépendait de `flutter_secure_storage ^11.2.0` et `share_plus ^11.1.0`, puis termine par `version solving failed`.
- Aucun test ni compilation n'a été lancé. Aucun APK du run 54.
- Cause : versions incompatibles de la dépendance transitive `win32`.
- Correction ciblée : passer `share_plus` à `^13.3.1`, version compatible avec `win32 ^6`. Flutter 3.50.3 fournit les outils Android requis par cette version.
- Mise à jour du plugin Google Services Gradle à la version officielle actuelle `4.6.0`.
- Aucun test supprimé, désactivé ou affaibli.

## Diagnostic du run GitHub Actions n° 55 — analyse Flutter

- Commit : `59c97cf437f6131a655bef93c4792bb0cf69e566`.
- Flutter stable installé : `3.50.3`.
- La génération Android, le script Firebase et `flutter pub get` ont réussi.
- Échec à l'étape `flutter analyze`. Première erreur exacte : `This expression has a type of 'void' so its value can't be used` dans `lib/main.dart:338:13`.
- Deuxième erreur exacte : même message dans `lib/main.dart:510:33`.
- Les deux lignes attendaient (`await`) une fonction déclarée comme `ValueChanged<int>`, qui renvoie `void`, alors que la fonction réelle `_saveStep` est asynchrone.
- Troisième erreur exacte : `The name 'ValueKey' isn't a class` dans `test/widget_test.dart:29:43`, car l'import Widgets ne sélectionnait que `SizedBox`.
- Deux informations non bloquantes : l'ancien import `package:flutter/material.dart` est déprécié depuis Flutter 3.50.
- Correction : typer le rappel d'étape en `Future<void> Function(int)`, importer `ValueKey` explicitement et migrer vers le package officiel `material_ui`.
- Aucun test supprimé ou affaibli. Les tests et la compilation doivent être rejoués.

## Diagnostic du run GitHub Actions n° 56 — bouton final hors écran dans les tests

- Commit : `f51ed32b7ebab4a3ad1411ccfb60a8a4d8a4088d`.
- Configuration Firebase Android : réussie ; le JSON a été installé dans `android/app/google-services.json`.
- Dépendances : résolution réussie.
- Analyse Flutter : réussie, résultat exact `No issues found!`.
- Tests : 2 réussis, 3 échoués ; aucun test n'a été ignoré.
- Première erreur exacte : `Expected: exactly one matching candidate / Actual: Found 0 widgets with text "Activation en attente"`, dans `test/widget_test.dart:67`.
- Même symptôme dans les deux tests suivants : aucun onglet User trouvé, puis aucune page Accueil après la fin de l'onboarding.
- Les étapes précédentes du parcours étaient bien détectées. Le helper de test saisissait le nom puis touchait directement « Terminer » sans s'assurer que ce bouton était visible dans la liste déroulante.
- Cause : le bouton final pouvait rester sous la zone visible du téléphone simulé ; `tester.tap` ne fait pas défiler automatiquement la page.
- Correction ciblée : appeler `tester.ensureVisible` sur le bouton « Terminer », attendre le défilement, puis le toucher.
- Les cinq assertions de fin d'onboarding et les tests des cinq onglets restent présents. Aucun test n'est supprimé ni affaibli.
- Aucun APK du run 56 : la fabrication a été ignorée après l'échec des tests.



## Diagnostic du run GitHub Actions n° 57 — incompatibilité Java / Android Lint

- Commit : `d946df837934b1c2d9f2499889da3829d10b2abc`.
- Étapes Firebase, téléchargement des dépendances, `flutter analyze` et tests Flutter : réussies.
- Résultat des tests : `5 tests passed`.
- Échec pendant `flutter build apk --release`, à la tâche Gradle `:firebase_core:lintVitalAnalyzeRelease`.
- Première erreur exacte : `Unexpected failure during lint analysis of FlutterFirebaseCorePlugin.kt`.
- Cause technique observée dans la pile : `NoSuchMethodError: 'java.lang.Object java.util.List.removeLast()'`. Cette méthode de la bibliothèque Java standard est disponible à partir de Java 21, alors que le workflow lançait Gradle avec Java 17. L'analyseur Android Lint chargé pendant la compilation Release appelle cette méthode et s'arrête.
- Ce n'est pas une erreur Dart, Firebase de configuration, ni un échec des tests fonctionnels. Aucun APK ni artefact n'a été publié par le run 57.
- Correction ciblée : utiliser Temurin Java 21 dans GitHub Actions pour exécuter Gradle et Android Lint. Ne pas désactiver Lint, ne pas retirer `lintVitalAnalyzeRelease`, ne pas changer les tests.
- Le prochain run doit refaire analyse, les cinq tests, compilation Release et publication de l'APK.

## Résultats
- Build 53 : succès confirmé sur le commit précédent, APK d'architecture disponible.
- Run 54 : échec à la résolution des dépendances ; correction ciblée préparée dans le commit suivant.
- Run 55 : dépendances et configuration Firebase réussies ; échec de flutter analyze sur les deux rappels asynchrones et l'import ValueKey.
- Run 56 : analyse réussie ; 2 tests réussis et 3 tests bloqués par le bouton final hors écran.
- Nouveau build après correction du défilement : EN ATTENTE.
- Essai sur le téléphone de cette nouvelle version : À FAIRE.

## Dernière vérification automatisée
- Le run GitHub Actions n° 38 a échoué pendant les tests Flutter : l'écran des règles n'était pas encore affiché lorsque le test cherchait le bouton « J’accepte ».
- Correction des tests : attente du chargement asynchrone de SharedPreferences avant les vérifications.
- Nouveau lancement automatique après le commit de correction. APK non disponible tant que les tests et la compilation ne réussissent pas.


## Analyse précise du run GitHub Actions n° 43
- Étape en échec : « Vérifier le code » (`flutter analyze`), avant le lancement des tests et la construction de l'APK.
- Première erreur réelle : `Undefined name 'Scrollable'` dans `test/widget_test.dart`, aux lignes 12, 36 et 37 du commit `4e1a06e`.
- Cause : le test utilisait `Scrollable` sans importer ce nom depuis Flutter Widgets.
- Correction ciblée : ajout de `import 'package:flutter/widgets.dart' show Scrollable;` dans `test/widget_test.dart` (commit `3d63eb3`).
- Les avertissements Node.js 20 et `setup-java@v4` deprecated ne sont pas la cause de cet échec.
- Le résultat de la nouvelle exécution doit être vérifié dans ses logs avant toute autre correction. APK non disponible à ce stade.


## Analyse précise du run GitHub Actions n° 46
- Étape « Vérifier le code » (`flutter analyze`) réussie : `No issues found!`.
- Étape en échec : « Lancer le test de l'écran d'accueil » (`flutter test`).
- Test échoué n° 1 : « le Revendeur accepte ses règles avant accès » (`test/widget_test.dart:91`). Message exact : `Bad state: No element`. Pile : `WidgetController.ensureVisible` puis `openRolePicker` à la ligne 21.
- Test échoué n° 2 : « le panneau Admin affiche le créateur et les alertes du Gardien » (`test/widget_test.dart:106`). Même message et même pile, dans `openRolePicker` ligne 21.
- Cause confirmée dans le code : après acceptation des règles User, l'écran Réglages ne proposait aucun bouton pour changer d'espace. Le test cherchait donc une commande qui manquait réellement à l'application.
- Correction de l'application : ajout dans les Réglages User d'une section « ESPACE DE DÉMONSTRATION » avec une ligne « Changer d’espace », qui ouvre le sélecteur User / Revendeur / Admin.
- Aucun test supprimé ni affaibli. Les deux tests conservent leurs vérifications d'accès aux espaces Revendeur et Admin.
- `flutter analyze` a réussi; les étapes de fabrication et publication de l'APK ont été ignorées car les tests ont échoué. Aucun APK du run 46.
- Correction poussée dans `lib/main.dart` au commit `a7ccb47`. Le nouveau run doit confirmer que les deux parcours passent avant de considérer la correction validée.


## Diagnostic du run 49 et correction du défilement
- Run 49 : échec à l'étape des tests Flutter; `flutter analyze` a réussi (`No issues found!`).
- Les deux tests échoués : « le Revendeur accepte ses règles avant accès » (`test/widget_test.dart:91`) et « le panneau Admin affiche le créateur et les alertes du Gardien » (`test/widget_test.dart:106`).
- Message exact pour chacun : `Bad state: No element`; pile : `WidgetController.ensureVisible` puis `openRolePicker` (`test/widget_test.dart:21:16`).
- Cause vérifiée dans `lib/main.dart` : Réglages est une page `CustomScrollView` contenant une `SliverList`. Le bouton « Changer d’espace » se trouve après Apparence, Réseau et sécurité et Assistance. La liste construit progressivement les éléments pendant le défilement; le bouton n'est donc pas encore présent dans l'arbre des widgets au départ.
- La correction précédente avait ajouté le bouton, mais le test appelait `ensureVisible`, qui cherche d'abord le widget et échoue avant de faire défiler la page.
- Correction du test : utiliser `scrollUntilVisible` sur le dernier `Scrollable` de l'`IndexedStack` (page Réglages), puis toucher le bouton. Les deux tests et leurs assertions restent présents et inchangés dans leur objectif; aucun test n'est supprimé ou affaibli.
- Le code et les deux documents sont regroupés dans un seul commit GitHub atomique pour déclencher un seul nouveau workflow.
- Aucun APK du run 49 : fabrication et publication ignorées après l'échec des tests.

## Diagnostic du run GitHub Actions n° 50

- Run 50, commit `2eb1e04761004bc71eeaf9c0f17fc499a8dbc845` : `flutter analyze` réussi (`No issues found!`), puis tests Flutter échoués (5 réussis, 2 échoués). La fabrication et la publication de l'APK ont donc été ignorées.
- Test Revendeur : `test/widget_test.dart:101`, erreur exacte : `Expected: exactly one matching candidate` / `Found 0 widgets with text containing illimité`. Le texte « illimité » est dans la dernière partie des règles Revendeur, mais la page utilise une liste déroulante qui ne construit pas les éléments hors écran tant qu'on ne les a pas atteints. Le test cherchait le texte avant de faire défiler l'écran.
- Débordement d'affichage observé dans les deux parcours de changement de rôle : `A RenderFlex overflowed by 3.0 pixels on the bottom`. Les contraintes des logs sont `BoxConstraints(0.0<=w<=756.0, 0.0<=h<=556.0)`. La cause est le sélecteur de rôle : sa colonne fixe utilisait un espaceur (`Spacer`) et dépassait légèrement la hauteur disponible.
- Correction de l'application : rendre le sélecteur de rôle défilable avec `SingleChildScrollView`, remplacer `Spacer` par un espacement normal. Le contenu reste entier et accessible sur les petits écrans.
- Correction du test Revendeur : faire défiler la page des règles jusqu'au texte « illimité » avant de vérifier sa présence. L'assertion est conservée; aucun test ni contrôle n'est supprimé ou affaibli.
- La règle permanente de diagnostic, correction autonome, commit unique code + documentation et répétition jusqu'à l'APK vérifié est ajoutée dans `AGENTS.md`.
- La nouvelle exécution doit confirmer tous les tests, la fabrication et la présence de l'artefact APK avant toute annonce de réussite.

## Diagnostic du run GitHub Actions n° 51

- Run 51, commit `c7c50a0b7fe2f8db1d699578e5d6b8f0526ca9a4` : `flutter analyze` réussi; 6 tests réussis et 1 échoué. Le test Admin passe maintenant et le débordement de 3 pixels a disparu.
- Erreur exacte du test Revendeur : `The finder "Found 0 widgets with text "J’accepte": []" (used in a call to "tap()") could not find any matching widgets.` dans `test/widget_test.dart:108`.
- Cause : le test fait maintenant défiler les règles jusqu'au mot « illimité » pour vérifier cette règle. Le bouton « J’accepte », situé plus bas, sort alors de la zone construite/visible.
- Correction : faire défiler une deuxième fois jusqu'au bouton « J’accepte » avant de le toucher. Les vérifications des règles et de l'accès après acceptation restent intactes.
- Aucun test supprimé ou affaibli. L'APK du run 51 n'a pas été fabriqué, car le test Revendeur a échoué.




## Phase 1 réelle — état mis à jour après réception Firebase
- Projet confirmé : vpn-ti-mbi-facf5.
- Région Firestore confirmée : eur3 (et non europe-west1).
- Code Flutter Firebase/HWID intégré dans le changement en cours.
- Le code n'est déclaré validé qu'après build vert et essai sur le téléphone.
- Le VPN, la preuve signée, les opérations financières et les écritures Firestore restent désactivés.


## Diagnostic du run GitHub Actions n° 58 — régression du test d'onboarding
- Commit testé : `52aaf91a31116544e8f41c6fef8230d656079bc6`.
- Java 21, génération Android, configuration Firebase et `flutter analyze` : réussis (`No issues found!`).
- Les tests Flutter ont donné 2 réussites et 3 échecs. La compilation et la publication APK ont été ignorées.
- Première erreur exacte : `Expected: exactly one matching candidate` / `Actual: Found 0 widgets with text "Activation en attente"` dans `test/widget_test.dart:67`. Les deux autres tests échouent ensuite car l'onboarding n'a pas été terminé.
- Cause vérifiée dans le diff du commit 52aaf91 : ce commit a supprimé par erreur `tester.ensureVisible(finishButton)` et `tester.pumpAndSettle()` ajoutés dans le commit précédent. Le test appuyait donc sur « Terminer » sans faire défiler la page jusqu'au bouton; l'onboarding restait ouvert. Java 21 n'est pas la cause.
- Correction : restaurer le défilement du test avant le clic sur « Terminer ». Aucun test ni aucune assertion n'est supprimé ou affaibli.
- Aucun APK ni artefact n'a été publié par le run 58.


## Résultat du run 59 — 22 décembre 2026
- Commit testé : `31e6ad806be142df0c7dd8feaa06c1ecd6b4162d`.
- Résultat GitHub Actions : `success`.
- Java 21, Firebase Android, dépendances, analyse Flutter, cinq tests Flutter, compilation APK Release et publication : toutes les étapes réussies.
- Artefact confirmé : `vpn-ti-mbi-test-apk`, environ 24 Mo, disponible jusqu'au 29 décembre 2026.
- L'APK est un APK de test; son succès de compilation ne remplace pas le test d'installation et de fonctionnement sur téléphone.


## Correction du HWID après le test réel du run 59 — 23 décembre 2026

### FAIT dans le code de cette livraison
- Cause confirmée : l'ancien HWID était un UUID aléatoire rangé dans le stockage de l'application ; « Effacer les données » le supprimait.
- Nouveau calcul natif Kotlin : lecture de `Settings.Secure.ANDROID_ID`, ajout du préfixe de domaine `VPN_TI_MBI_HWID_V1|`, calcul SHA-256, puis format `TI-XXXX-XXXX-XXXX-XXXX`.
- ANDROID_ID brut reste dans le code Android natif ; seul le résultat haché arrive dans Flutter. Affichage, Copier et Partager utilisent la même chaîne.
- Le script de préparation Android écrit l'activité Kotlin à chaque build, car le dossier Android est généré par `flutter create` dans GitHub Actions.
- Tests Flutter ajoutés pour le format accepté et le rejet d'un ancien format aléatoire.
- Aucun secret n'est ajouté au dépôt. Le préfixe SHA-256 est public et n'est pas une clé secrète.

### Limites et sécurité
- Sur Android 8+, ANDROID_ID est lié à l'application/signature, au profil utilisateur Android et à l'appareil. Même signature et même profil : valeur normalement stable après effacement des données et réinstallation.
- Réinitialisation usine, changement de téléphone, changement de profil ou de certificat : nouveau HWID possible/attendu. Transfert Admin ou Revendeur contrôlé et historisé.
- Un HWID peut être copié. Il ne prouve pas la possession du téléphone et ne donne jamais seul accès aux Go.
- La clé de preuve privée Android Keystore n'était pas encore présente dans le code précédent ; elle n'est donc pas prétendue « conservée » ou « opérationnelle » par cette correction. Sa création, la signature de défi et la vérification serveur restent à développer.
- Effacer les données peut supprimer la clé de preuve et la session Firebase anonyme. Le HWID identique ne restaure ni l'ancien UID ni l'ancienne preuve. Le serveur devra exiger une récupération contrôlée, révoquer l'ancienne clé et historiser le rattachement avant toute restauration d'accès.
- Firebase Spark ne fournit pas Cloud Functions. Aucun rattachement serveur, transfert de compte ni mouvement de Go n'est activé dans cette livraison.

### EN COURS
- Build GitHub Actions de cette correction et vérification de l'artefact.
- Test physique de stabilité après effacement et réinstallation.

### RESTE À FAIRE
- Implémenter la clé de preuve Android Keystore et le défi signé.
- Construire le backend de récupération sécurisé, avec vérification et historique.
- Tester reset usine et changement de téléphone dans la procédure de transfert ; ne pas demander au propriétaire de réinitialiser son téléphone pour le test courant.


## Mise à jour — dépôt public temporaire et run 64 — 23 décembre 2026

### Visibilité GitHub et cause des runs 61 à 63
- Le propriétaire confirme avoir temporairement rendu le dépôt `Oyono-Mathias/VPN-TI-MBI` public pour pouvoir continuer les builds.
- Les runs 61, 62 et 63 ont échoué en environ 10 secondes lorsque le dépôt était privé. Les métadonnées des tentatives du run 61 montraient `runner_id=0`, aucun nom de runner et aucune étape exécutée : le travail n'avait jamais démarré.
- Le propriétaire confirme que le quota de minutes GitHub Actions disponible pour le dépôt privé était épuisé. Le passage temporaire en public a permis de lancer le run 64. Cette cause est consignée selon la confirmation du propriétaire et concorde avec les symptômes observés.
- Le dépôt est public au moment de cette mise à jour. Il doit être considéré comme entièrement visible par tout internaute. Ne jamais y déposer mot de passe, jeton, clé privée, fichier de compte de service ou donnée personnelle.
- Avant de repasser le dépôt en privé, vérifier les limites et la facturation GitHub Actions du compte. Ne pas supposer que le quota privé sera rétabli automatiquement.

### Run GitHub Actions n° 64 — succès complet
- URL : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51444596764
- Déclenchement manuel (`workflow_dispatch`), branche `main`, commit testé `6e6da61b670cbba7d24640279e981e8d1b96105e`.
- Résultat : `success`; durée observée environ 6 min 30 s; job `158970432032`.
- Les 11 étapes principales sont réussies : récupération du code, Java 21, Flutter stable 3.50.4, génération Android, configuration Firebase, dépendances, analyse, tests, compilation Release et publication.
- `flutter analyze` : `No issues found!`.
- `flutter test` : 7 tests réussis, dont 2 tests du service HWID et 5 tests de parcours User.
- Compilation confirmée dans les logs : `Built build/app/outputs/flutter-apk/app-release.apk (50.3MB)`.
- Artefact confirmé : `vpn-ti-mbi-test-apk`, ID `17708989504`, archive 24 089 496 octets, SHA-256 `3cfad25fe870af5b5a52a09b3ac3616f0d8584f7c04330dfebdf9261a8cc056d`, expiration le 30 décembre 2026.
- Téléchargement : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51444596764/artifacts/17708989504
- La réussite de compilation ne remplace pas le test sur le téléphone. La stabilité après effacement des données et réinstallation reste à confirmer physiquement.

### Contrôle de sécurité du dépôt public
- Inspection des fichiers source principaux, du workflow et de `firebase/google-services.json` : aucun mot de passe utilisateur, jeton d'accès GitHub, compte de service Firebase ou clé privée serveur n'a été identifié dans les fichiers examinés.
- `firebase/google-services.json` contient une clé API Firebase de configuration client Android. Cette clé n'est pas une clé privée serveur et sa présence dans l'application est normale, mais elle est visible publiquement. Restreindre son utilisation aux API nécessaires et à l'application Android dans Google Cloud Console; ne pas la confondre avec un secret.
- Ce contrôle ciblé ne constitue pas un audit exhaustif de tout l'historique Git. Si un vrai secret a déjà été publié dans un commit passé, le révoquer/renouveler immédiatement; supprimer le fichier dans le commit courant ne suffit pas à effacer l'historique.
- Ne jamais ajouter de service-account JSON, clé privée Xray/REALITY, mot de passe, jeton personnel ou clé backend au dépôt public.
- Le code HWID n'utilise aucun secret : le préfixe `VPN_TI_MBI_HWID_V1|` est public et sert seulement à séparer le calcul de cette application. Il ne prouve pas l'identité du téléphone.
- La clé de preuve Android Keystore et sa vérification serveur ne sont toujours pas implémentées.

### État après le run 64
- FAIT : analyse Flutter, 7 tests, compilation APK Release et publication de l'artefact confirmées.
- EN COURS : installation et test physique de l'APK 0.6.0+6, notamment effacement des données et réinstallation.
- RESTE À FAIRE : test réel HWID, restrictions de la clé API Firebase, audit de l'historique Git avant toute diffusion durable en public, puis backend sécurisé et fonctions VPN selon l'architecture approuvée.


## Résultat du test HWID réel — 23 décembre 2026
- Première installation : `TI-3CB2-468D-14BE-BF93`.
- Après effacement des données : `TI-3CB2-468D-14BE-BF93` (identique, test réussi).
- Après désinstallation/réinstallation : `TMBI-17553E3B-772A-4614-96AD-2211C6E295F5` (différent, format ancien).
- Diagnostic du code du commit run 64 : le service Flutter ne génère aucun identifiant aléatoire; il appelle le pont Android et rejette tout format autre que `TI-...`. L'activité Kotlin générée par `tool/configure_android_firebase.py` ne génère pas `TMBI-`. Le seul `TMBI-` repéré côté tests était une valeur factice de `testStartup`, désormais supprimée du test.
- Conclusion prudente : le HWID `TMBI-` observé ne peut pas venir du code de production du run 64 tel qu'il est dans GitHub; l'hypothèse la plus probable est l'installation d'un APK ancien ou différent. Le profil affichait en outre une version codée en dur `0.5.0`, alors que le package était `0.6.0+6`, ce qui empêchait de vérifier la version réelle.
- Correction engagée dans le commit de cette étape : version `0.7.0+7`; affichage dans Compte/Profil et Réglages; tests pour le HWID unique sur les deux écrans; test explicite confirmant qu'une erreur Android ne déclenche aucun HWID aléatoire.
- Aucun changement des autres fonctions. Aucun secret serveur ajouté.
- La stabilité du HWID après réinstallation doit être retestée avec le nouvel APK exact et sa version affichée. La signature de l'APK fait partie du contexte Android ID; une signature différente peut donner un autre identifiant.


## Diagnostic du run GitHub Actions n° 66 — assertion de version incorrecte — 23 décembre 2026
- Commit testé : `73b4e7e8c41c55b0d992f76e7ebfbe74bf03914f`.
- `flutter analyze` a réussi : `No issues found!`.
- Tests : 7 réussis, 1 échoué. Aucun APK n'a été construit ni publié.
- Première erreur exacte : `Expected: exactly one matching candidate / Actual: Found 0 widgets with text "Version 0.7.0+7"` dans `test/widget_test.dart:90`.
- Cause vérifiée dans `lib/main.dart` : la carte Compte affiche le libellé `Version application` et la valeur de version dans deux widgets de texte séparés. Le test cherchait à tort une phrase fusionnée.
- Correction ciblée : tester séparément le libellé et la valeur réellement affichés. Aucun test ni aucune assertion fonctionnelle n'est supprimé.
- Version augmentée à `0.7.1+8` pour identifier sans ambiguïté le prochain APK de correction.
- Le prochain run doit confirmer analyse, totalité des tests, APK Release et artefact avant tout téléchargement.


## Test téléphone run 67 et correction démarrage Firebase — 24 décembre 2026

- Test utilisateur APK 0.7.1+8 : première installation HWID `TI-8440-8A97-86BC-478C`, différent du run 64 (`TI-3CB2-468D-14BE-BF93`). Après effacement des données, l'application reste sur « Connexion sécurisée à Firebase… ». Après réinstallation du même APK, même blocage.
- Code réellement exécuté au démarrage : `Firebase.initializeApp()`, puis session Firebase Authentication anonyme (session existante ou `signInAnonymously()`), puis lecture du HWID. Aucun appel Firestore et aucun appel App Check dans ce parcours. Les règles Firestore ne sont donc pas la cause du blocage observé.
- Le chargement de `lib/main.dart` attendait la fin du Future sans délai maximal. Après effacement des données, la session anonyme locale est perdue et une nouvelle connexion doit être ouverte ; si cette requête ne termine pas, l'écran restait bloqué.
- Le fichier de configuration confirme le projet `vpn-ti-mbi-facf5` et le package `com.vpntimbi.vpn_ti_mbi`. Le script de configuration vérifie aussi ces valeurs. L'état de la console précédemment vérifié le 21/12/2026 indique que l'authentification anonyme est activée ; la connexion GitHub ne donne pas accès à une lecture directe de la console Firebase pendant cette vérification.
- Le calcul HWID Kotlin n'a pas changé entre run 64 et run 67 : ANDROID_ID + préfixe `VPN_TI_MBI_HWID_V1|` + SHA-256. ANDROID_ID dépend aussi du certificat de signature. Le workflow ne configure pas de certificat persistant et recrée le projet Android à chaque build ; une signature CI différente est la cause la plus probable du HWID différent entre ces deux versions. Même APK signé doit garder son HWID lors de la réinstallation sur le même profil Android.
- Correction 0.8.0+9 : HWID lu avant Firebase ; délai Firebase de 15 secondes ; écran d'erreur clair avec HWID visible, bouton Réessayer et bouton Continuer hors ligne. Le mode hors ligne ne crée aucun UID, quota, recharge, stock, code ni accès VPN. Échec de lecture HWID reste une erreur réelle, sans identifiant aléatoire de secours.
- Tests ajoutés : Firebase qui ne répond pas, erreur Firebase, session valide, affichage HWID et poursuite hors ligne, répétition du même HWID retourné par Android. Les tests physiques restent obligatoires pour prouver le comportement du téléphone et la stabilité avec le certificat de signature.
- Aucun secret serveur ajouté. La configuration Firebase cliente ne constitue pas une clé privée serveur.


## Diagnostic run 68 — assertion de version obsolète — 24 décembre 2026
- Commit testé : `326314d40cb8daef23b765fb6ef3610ff98b9dff`.
- `flutter analyze` : réussi, `No issues found!`.
- Tests : 12 réussis, 1 échoué. Aucun APK construit.
- Première erreur exacte : `Expected: exactly one matching candidate / Actual: Found 0 widgets with text "0.7.1+8"` dans `test/widget_test.dart:89`.
- Cause : le test de l'onglet Compte vérifiait encore la version précédente après le passage à `0.8.0+9`.
- Correction ciblée : mettre à jour uniquement l'attente de version vers `0.8.0+9`. Le test conserve toutes ses autres vérifications.
- Les nouveaux tests du délai Firebase, de l'erreur Firebase, de la session valide et du parcours hors ligne ont réussi dans ce run.
- Aucun test supprimé ou affaibli. Le prochain run doit refaire analyse, tous les tests, APK Release et publication.


## Run 69 — démarrage Firebase et parcours client à venir

- Run 69 : succès, commit `a6342f876970a1d93219b6950c68a220817ef0de`, analyse Flutter réussie, 13 tests réussis, APK Release construit et publié.
- Version de l'APK : `0.8.0+9`. Artefact : `17718195803`, taille 24 107 128 octets, SHA256 `3f9e1c05edd89465327cd72e3b769630b4df6b53f24a756cb488297123b9794e`, expiration 30/12/2026.
- Le parcours Firebase ne doit plus retenir l'écran d'accueil indéfiniment : délai de 15 secondes, écran de reprise et mode hors ligne sont ajoutés et testés automatiquement.
- Test physique du run 69 encore attendu : démarrage normal, coupure Internet, délai, affichage HWID, Réessayer, Continuer hors ligne.
- La stabilité du HWID entre builds n'est pas encore garantie : le workflow ne possède pas encore de signature Android permanente. Le calcul du HWID n'a pas été changé ; il utilise Android ID haché. La continuité après réinstallation du même APK doit être testée sur téléphone.
- Le nouveau parcours client en quatre écrans, activation et accueil est consigné dans `docs/12-PARCOURS-CLIENT.md`. Il ne doit pas être codé avant validation physique de la correction Firebase et de la stabilité HWID.

## Mise à jour — validation physique Firebase/HWID et certificat permanent — 24 décembre 2026

### Mission 1 : démarrage Firebase et HWID avec le même APK
Le propriétaire a confirmé le test physique de l'APK run 69, version `0.8.0+9` :
- Installation : démarrage sans blocage ; HWID affiché.
- Mode avion : message « Connexion impossible », HWID visible, boutons « Réessayer » et « Continuer hors ligne » présents.
- Retour d'Internet puis « Réessayer » : connexion Firebase reprise.
- Deux effacements des données : HWID inchangé.
- Désinstallation puis réinstallation du même APK : HWID inchangé.
- Mission 1 validée sur le téléphone du propriétaire.

### Certificat permanent fourni par le propriétaire
- Certificat JKS créé sur Android avec Termux et Java 25 ; alias `vpn-ti-mbi-release`, validité déclarée jusqu'en 2054.
- Sauvegarde chiffrée créée, déchiffrée/testée, conservée dans Téléchargements et Drive privé.
- Les quatre secrets GitHub Actions sont déclarés par le propriétaire. Aucun secret ni fichier privé n'a été communiqué dans le chat ou ajouté au dépôt.
- SHA-1 : `26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3`.
- SHA-256 : `BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16`.

### EN COURS
- Intégrer la signature obligatoire au workflow CI.
- Construire l'APK `0.8.0+9` signé, vérifier sa signature depuis le fichier APK et publier uniquement l'APK.

### RESTE À FAIRE
- Confirmer un run vert avec les empreintes attendues et l'artefact.
- Tester l'APK signé sur le téléphone ; le HWID peut changer une dernière fois au passage au nouveau certificat.
- Comparer le HWID après installation initiale, effacement des données, puis désinstallation/réinstallation du même APK signé.
- Seulement après validation physique : commencer l'interface du parcours client décrit dans `docs/12-PARCOURS-CLIENT.md`.

### Règle commerciale
Aucun vrai client et aucun vrai Go avant que l'APK signé soit testé sur le téléphone et que le HWID soit identique après les trois contrôles physiques demandés.

## Diagnostic du run 71 — valeur du secret alias — 24 décembre 2026

- Run 71, commit `e75cd4c24af9ecad7a2811247669c9ae397edf89`.
- Génération Android, configuration Firebase/signature, dépendances, `flutter analyze` et les 13 tests : réussis.
- Échec pendant l'étape « Construire et vérifier l'APK signé », avant la compilation Release.
- Première erreur exacte : `Le secret ANDROID_KEY_ALIAS ne correspond pas à l'alias permanent attendu.`
- Le secret est présent (sinon l'erreur aurait été « Secret GitHub manquant »). Sa valeur contient probablement des espaces ou retours à la ligne ajoutés au collage ; la valeur réelle n'est jamais affichée.
- Correction ciblée : retirer les espaces et retours à la ligne de la valeur en mémoire avant de comparer à l'alias confirmé `vpn-ti-mbi-release`. Le contrôle strict reste actif. Aucun secret n'est affiché.
- Aucun APK ni artefact signé n'a été publié par le run 71. Aucun test n'a été supprimé ou affaibli.

## Diagnostic du run 72 — alias public mal renseigné — 24 décembre 2026

- Run 72, commit `cf1255bcc90fbff97d20ed24275d40ed09d34800`.
- Analyse Flutter : réussie ; 13 tests réussis.
- Échec exact à la préparation de la signature : `Le secret ANDROID_KEY_ALIAS ne correspond pas à l'alias permanent attendu.` Le nettoyage des espaces n'a pas suffi.
- L'alias n'est pas une donnée secrète : le propriétaire a confirmé sa valeur officielle `vpn-ti-mbi-release`. La présence du quatrième secret reste obligatoire, mais le workflow utilise désormais la valeur publique confirmée fixée dans le fichier, au lieu de dépendre d'une saisie de secret qui n'est pas sensible.
- Les trois autres secrets restent utilisés directement depuis GitHub Actions et ne sont jamais affichés.
- Aucun APK ni artefact signé n'a été publié par le run 72. Aucun test n'a été supprimé ou affaibli.

## Résultat du run 73 — première compilation signée vérifiée — 24 décembre 2026

<badge>Le run 73 est terminé avec succès.</badge>

- Run : [73](https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51531585264), ID `51531585264`.
- Commit : `da1c58aeea7d4d20ff3a89e2e1101c7ec5820b95`.
- Version APK : `0.8.0+9`.
- Analyse Flutter : aucune erreur.
- Tests Flutter : 13 réussis.
- APK Release signé construit et artefact publié.
- SHA-1 lu depuis l'APK : `26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3`.
- SHA-256 lu depuis l'APK : `BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16`.
- Les deux empreintes correspondent exactement au certificat fourni par le propriétaire.
- Artefact : `vpn-ti-mbi-signed-apk`, ID `17745433818`, 24 107 203 octets, disponible jusqu'au 31 décembre 2026.

### État
La signature permanente est configurée et la signature du fichier APK est vérifiée par le workflow. La validation physique sur le téléphone reste obligatoire. Aucun vrai client et aucun vrai Go avant ce test.

## Test physique du HWID signé — run 74 — 24 décembre 2026
- APK testé : version `0.8.0+9`, artefact du run GitHub Actions 74.
- HWID à la première installation : `TI-30E9-CFEC-D4CB-4FA7`.
- Après effacement des données : `TI-30E9-CFEC-D4CB-4FA7`.
- Après désinstallation puis réinstallation du même APK : `TI-30E9-CFEC-D4CB-4FA7`.
- Après un deuxième effacement des données : `TI-30E9-CFEC-D4CB-4FA7`.
- Conclusion : les quatre valeurs sont identiques. C'est le premier HWID définitif confirmé sur le téléphone de test avec le certificat permanent.
- Le propriétaire confirme que les empreintes SHA-1 et SHA-256 lues sur l'APK correspondent exactement au certificat permanent.

## Règle de version des APK — 24 décembre 2026
- Chaque nouveau fichier APK doit porter un numéro de version jamais utilisé auparavant.
- Augmenter `version` dans `pubspec.yaml` pour chaque livraison, même pour une petite correction. Le numéro affiché dans l'application doit être identique.
- Ne jamais publier deux APK différents sous la même version. Exemple : les runs 69 et 74 portaient tous deux `0.8.0+9` ; cette ambiguïté ne doit plus se reproduire.

## Mission interface client — version candidate 0.9.7+17
- Code prévu : quatre écrans de bienvenue, HWID sur l'écran 2, activation avec trois rendus, accueil avec cinq onglets et affichage honnête des données indisponibles.
- Le HWID est lu avant Firebase ; Firebase est contrôlé en arrière-plan. Après 15 secondes, l'utilisateur garde l'accès au parcours avec un message et une action Réessayer ; une nouvelle tentative automatique est espacée de 30 secondes.
- Le bouton VPN et le changement de serveur restent désactivés car le tunnel réel et son backend ne sont pas développés. Aucun Go n'est inventé.
- Résultat CI et artefact : à confirmer après le run déclenché par le commit de cette mission.


## Diagnostic du run GitHub Actions 75 — correction ciblée
- Commit testé : `2a337a4f584d1185ce5056709987e609600b702e`.
- Configuration Android, Firebase et dépendances : réussies.
- Échec à `flutter analyze`, avant les tests et la compilation.
- Première erreur bloquante exacte : `Undefined name 'AnimatedContainer'` dans `test/widget_test.dart:67:24`. Le test vérifiait les quatre points mais n'importait pas le widget utilisé dans cette assertion.
- Corrections associées : importer `AnimatedContainer` depuis Flutter Widgets et `MaterialApp` depuis `material_ui` au lieu de l'ancien import Flutter déprécié. Corriger aussi les trois remarques de style signalées par l'analyseur (accolades et interpolation de chaînes).
- Aucun test retiré ni affaibli. La vérification des quatre points est conservée.
- Nouvelle version attribuée pour éviter de réutiliser un numéro : `0.9.7+17`.
- Le run 75 n'a produit aucun APK ; les tests, la compilation et la publication ont été ignorés après l'échec de l'analyse.


## Diagnostic du run GitHub Actions 76 — correction de l'écran Activation
- `flutter analyze` : réussi (`No issues found!`).
- Tests : 12 réussis, 4 échoués. Aucun APK produit.
- Première erreur exacte : `Expected: exactly one matching candidate / Actual: Found 0 widgets with text "Aller à l’accueil"` dans `test/widget_test.dart:112`.
- Cause : le bouton principal était le dernier élément d'une liste déroulante. Sur la hauteur de test, Flutter ne construisait pas encore cet élément. Il fallait faire défiler pour le voir ; l'action principale ne devait pas être cachée ainsi.
- Correction : placer « Aller à l’accueil » dans une barre fixe en bas de l'écran Activation. Le bloc d'aide et le bouton Réessayer restent défilables.
- Deuxième correction du test hors ligne : vérifier le HWID sur l'écran 2, puis passer à l'écran 3. L'ancienne séquence avançait deux fois avant de chercher le HWID.
- Aucun test supprimé ni affaibli. La nouvelle version est `0.9.7+17`, différente des APK précédents.


## Diagnostic du run GitHub Actions 77 — dernier contrôle du tableau Accueil
- `flutter analyze` : réussi (`No issues found!`).
- Tests : 15 réussis, 1 échoué. Aucun APK produit.
- Première erreur exacte : `Expected: at least one matching candidate / Actual: Found 0 widgets with text "Indisponible"` dans `test/widget_test.dart:138`.
- Cause : la carte Débit est plus bas dans la liste Accueil ; le test cherchait sa valeur avant de faire défiler l'écran. L'interface est bien défilable et les cartes sont conservées.
- Correction : faire défiler le contenu Accueil jusqu'à la première valeur « Indisponible » avant de vérifier les trois mesures. L'assertion est conservée.
- Nouvelle version attribuée : `0.9.7+17`. Aucun APK n'a été publié par le run 77.


## Diagnostic du run GitHub Actions 78 — défilement du tableau Accueil
- `flutter analyze` : réussi.
- Tests : 15 réussis, 1 échoué. Aucun APK produit.
- Première erreur exacte : `Bad state: No element` dans `WidgetController.scrollUntilVisible`, au test `test/widget_test.dart:138`.
- Cause : le sélecteur `find.byType(Scrollable).first` ne trouvait pas d'élément dans l'arbre de test, avant même le défilement.
- Correction : cibler directement le premier `ListView` de l'accueil et effectuer un glissement vertical, puis conserver l'assertion des mesures « Indisponible ».
- Nouvelle version attribuée : `0.9.7+17`.


## Diagnostic du run GitHub Actions 79 — version de test obsolète
- `flutter analyze` : réussi.
- Tests : 15 réussis, 1 échoué. Aucun APK produit.
- Première erreur exacte : `Expected: exactly one matching candidate / Actual: Found 0 widgets with text "0.9.2+12"` dans `test/widget_test.dart:150`.
- Cause : après les changements de version, une assertion de test affichait encore l'ancien numéro `0.9.2+12`.
- Correction : mettre à jour l'assertion vers la version actuelle et attribuer un nouveau numéro à l'APK suivant : `0.9.7+17`.
- Aucun test supprimé ni affaibli. Le glissement direct sur la liste a corrigé le problème précédent.


## Diagnostic du run GitHub Actions 80 — texte de version dans Réglages
- `flutter analyze` : réussi.
- Tests : 15 réussis, 1 échoué. Aucun APK produit.
- Première erreur exacte : `Expected: exactly one matching candidate / Actual: Found 0 widgets with text "Version 0.9.5+15"` dans `test/widget_test.dart:159`.
- Cause : l'application affiche volontairement `Version [numéro] • Phase 1` dans Réglages ; le test cherchait une égalité exacte sans la mention Phase 1.
- Correction : vérifier que le texte contient le numéro de version, sans supprimer la mention d'étape ni réduire la vérification.
- Nouvelle version attribuée : `0.9.7+17`.


## Run 81 — premier build vert du parcours client — 24 décembre 2026
- Commit testé : `21731fb4c4e3eb1ed46807b84a1101c588de4ac3`.
- Résultat : `completed / success`.
- Analyse Flutter : `No issues found!`.
- Tests : `16 tests passed`.
- APK Release signé construit : `build/app/outputs/flutter-apk/app-release.apk`, taille 50,3 Mo.
- SHA-1 du certificat lu dans l'APK : `26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3`.
- SHA-256 du certificat lu dans l'APK : `BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16`.
- Les deux empreintes correspondent au certificat permanent. Artefact : `17753735140`, `vpn-ti-mbi-signed-apk`, expire le 31/12/2026.
- L'artefact du run 81 a été construit avec `0.9.6+16`. Pour que la livraison finale issue du commit de documentation ait elle aussi une version inédite, le numéro suivant est `0.9.7+17`.


## Corrections d'interface demandées après validation physique — 24/12/2026
- Nouvelle version attribuée : `0.9.8+18` (la version `0.9.7+17` ne sera jamais réutilisée).
- Textes client simplifiés : compte prêt, envoi du HWID au revendeur et attente d'activation.
- Retrait des termes Firebase, backend, quota et tunnel dans les textes visibles au client ; retrait de l'identifiant de projet Firebase dans Réglages.
- Boutons principaux violet `#6c5ce7`, texte blanc.
- Bouton « Passer » supprimé ; le nom reste obligatoire avant « Commencer ».
- Boutons d'action du parcours fixés en bas ; marges des pages compactées, notamment Compte.
- HWID, démarrage Firebase, stockage local, signature et données existantes conservés. Aucun Go, débit ou trafic fictif ajouté.
- Test physique de la version corrigée à effectuer après publication de l'APK signé.


## Diagnostic run 83 — doublon de titre dans les tests — 24/12/2026
- Analyse Flutter réussie.
- Les tests ont échoué parce que le titre « Connexion protégée » était présent deux fois à l'écran 3 : comme titre de l'étape et comme titre de la carte.
- Correction ciblée : le titre de la carte devient « Protection de ta connexion » ; le titre de l'étape reste « Connexion protégée ».
- Aucun test supprimé ou affaibli. La version reste `0.9.8+18` car le run 83 n'a produit aucun APK.


## Diagnostic run 84 — bouton d'action après saisie du nom — 24/12/2026
- Analyse Flutter réussie et 15 tests sur 16 réussis.
- Le test du nom obligatoire saisissait le nom puis tapait le bouton alors que le clavier virtuel était encore ouvert dans le test. Le parcours réel n'a pas révélé d'erreur ; le test doit fermer le clavier avant de toucher le bouton fixe en bas.
- Correction du test : masquer le clavier puis vérifier le passage à l'activation.
- Le bouton rond Connecter désactivé adopte aussi le violet principal et le texte blanc, comme les autres boutons principaux.
- Aucun test retiré ni assoupli. Version maintenue `0.9.8+18` car aucun APK n'a été publié.


## Diagnostic run 85 — appel de fermeture du clavier dans le test — 24/12/2026
- Première erreur réelle dans `flutter analyze` : `This expression has a type of 'void' so its value can't be used` à `test/widget_test.dart:110:32` (`use_of_void_result`).
- `tester.testTextInput.hide()` renvoie `void` ; l'appel ne doit pas être précédé de `await`.
- Correction limitée au test, aucune assertion supprimée. Version toujours `0.9.8+18`, aucun APK produit par le run 85.


## Maquette Accueil validée et implémentée — 24/12/2026
- Maquette Accueil approuvée par le propriétaire le 24/12/2026 : avatar avec initiale et nom, badge Go restant, cloche, état et Serveur · Auto, grand bouton violet/bleu, quatre cartes, carte Débit, communauté, trois accès rapides et navigation flottante à cinq onglets.
- Palette originale : fond #0a0e27, cartes #141a3d, violet #6c5ce7, bleu #00b4d8, vert #00d68f. Aucun logo ni éclair de MX2RAY copié.
- Règle Go : une seule valeur « Go restant » doit être partagée entre l'en-tête et la carte ; actuellement les deux affichent « En attente » car aucun stock client réel n'est disponible.
- Sans mesure réelle : Reçu, Envoyé, Durée et Débit affichent « Indisponible ». Aucun graphique ne dessine de courbe inventée ; légendes Reçu/Envoyé visibles en attendant les mesures.
- État réel actuel : En attente (orange). « Non connecté » et « Protégé » restent des états futurs non activés. Le contrôle Glisser pour connecter reste bloqué avec un message simple.
- Actions sans service relié : Recharger désactivé ; Telegram signalé « Bientôt » sans URL inventée ; Partager mon HWID utilise la valeur réelle du téléphone ; Aide affiche une consigne simple.
- Nouvelle version attribuée : 0.9.9+19 (après 0.9.8+18). HWID, Firebase et signature Android permanente non modifiés.
- Prochaine vérification : analyse, tests, APK Release signé, empreintes puis test physique.


## Diagnostic du run 87 — tests de la nouvelle maquette Accueil — 24/12/2026
- [x] Analyse Flutter réussie : `No issues found!`.
- [x] Lire le log complet du job 87.
- [x] 14 tests réussis, 2 tests échoués ; aucun APK fabriqué.
- [x] Première erreur : le test des cinq onglets cherchait « Rejoignez notre communauté » avant d'avoir fait défiler assez loin la nouvelle page Accueil (ligne 156 de `test/widget_test.dart`). Correction : faire défiler jusqu'à cette carte avec `scrollUntilVisible`, assertion conservée.
- [x] Deuxième erreur : le test de redémarrage attendait l'ancien libellé « Activation en attente », remplacé dans la nouvelle maquette. Correction : vérifier le nouvel état d'accueil « Go restant · En attente » et le contrôle « Glisser pour connecter », puis continuer à vérifier le nom dans Compte.
- [x] Aucun test supprimé ni assoupli. Version conservée à 0.9.9+19 car aucun APK n'a été publié.
- [ ] Confirmer tous les tests, l'APK signé, les empreintes et l'artefact du prochain run.


## Diagnostic du run 88 — carte communauté hors zone construite — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] 15 tests réussis, 1 échoué ; aucun APK produit.
- [x] Erreur exacte : `Expected: exactly one matching candidate / Found 0 widgets with text "Rejoignez notre communauté"` à `test/widget_test.dart:156`.
- [x] La première correction utilisait `scrollUntilVisible` avec un sélecteur de défilement qui ne faisait pas défiler la liste principale de l'Accueil. Le widget en bas de page n'était donc pas construit.
- [x] Correction : déplacer directement la liste principale Accueil vers le bas avant de vérifier la carte communauté. L'assertion de présence est conservée.
- [x] Le test de redémarrage passe maintenant avec les libellés de la nouvelle maquette.
- [ ] Relancer les 16 tests, construire l'APK signé et vérifier les empreintes.


## Diagnostic du run 89 — liste Accueil et zone communauté — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] 15 tests réussis, 1 échoué ; aucun APK produit.
- [x] Erreur exacte : la carte « Rejoignez notre communauté » restait absente de l'arbre des widgets après un geste de défilement synthétique sur une page contenant une grille imbriquée.
- [x] Cause : le test glissait sur un élément de la grille interne, pas sur la liste principale ; les tentatives de défilement ne construisaient donc pas la fin de la page.
- [x] Correction de l'interface : Accueil utilise maintenant un seul défilement vertical autour de sa colonne de contenu. La grille interne reste ajustée à son contenu et non défilable.
- [x] Correction du test : il vérifie les cartes de l'Accueil sans geste artificiel de défilement. Les assertions sont conservées.
- [ ] Relancer les tests, construire l'APK signé et vérifier les empreintes.


## Diagnostic du run 90 — import de test inutilisé — 24/12/2026
- [x] Lire le log complet du job.
- [x] Première erreur exacte : `warning • The name ListView is shown, but isn't used` dans `test/widget_test.dart:3:63`. L'analyse traite cet avertissement comme un échec.
- [x] Retirer uniquement le nom `ListView` de la liste d'import, devenu inutile après le passage de l'Accueil à un défilement unique.
- [x] Aucun test ni contrôle modifié.
- [ ] Relancer analyse, tous les tests, APK signé et vérification des empreintes.


## Diagnostic du run 91 — libellé Serveur · Auto — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] 15 tests réussis, 1 échoué ; aucun APK produit.
- [x] Erreur exacte : `Expected: exactly one matching candidate / Found 0 widgets with text "Auto"` à `test/widget_test.dart:165`.
- [x] La nouvelle maquette affiche le libellé complet « Serveur · Auto » dans un seul texte, contrairement à l'ancien widget qui séparait « Serveur » et « Auto ».
- [x] Corriger l'assertion pour vérifier le libellé exact de la nouvelle maquette ; contrôle conservé.
- [ ] Relancer les 16 tests, construire l'APK signé et vérifier les empreintes.


## Livraison Accueil User — run 92 — 24/12/2026
- [x] Run 92 terminé avec succès sur le commit 8df8cba3cdad9d7b0978918a1d29f86026ad699c.
- [x] Version publiée : 0.9.9+19.
- [x] Analyse Flutter réussie ; 16 tests sur 16 réussis.
- [x] APK Release construit : 50,6 Mo.
- [x] Signature permanente vérifiée sur l'APK.
- [x] SHA-1 : 26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3.
- [x] SHA-256 : BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16.
- [x] Artefact signé : vpn-ti-mbi-signed-apk, ID 17769201201, 24 224 940 octets, expiration 31/12/2026.
- Téléchargement : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51587238873/artifacts/17769201201
- Run : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51587238873
- [x] Les corrections de tests des runs 87 à 91 ont été ciblées ; aucun test fonctionnel supprimé.
- [x] Aucun changement volontaire au HWID, à Firebase ou au certificat de signature.

### État après run 92
- FAIT : maquette Accueil intégrée ; version 0.9.9+19 signée ; analyse et 16 tests verts.
- EN COURS : test physique de cette version sur téléphone.
- RESTE À FAIRE : vérifier l'affichage sur téléphone, puis raccorder ultérieurement les mesures réelles, les Go réels et l'activation serveur. Aucune vraie connexion VPN n'est activée par cette version.


## Finition visuelle Accueil — version 0.9.10+20 — 24/12/2026
- [x] Cartes Reçu, Envoyé, Durée et Go restant compactées ; icônes plus grandes dans des carrés colorés ; contenu centré.
- [x] Valeur « Indisponible » mise en évidence au centre des trois mesures sans données.
- [x] Carte et badge Go restant restent sur la même valeur « En attente » ; retrait de « Sur En attente » et de tout pourcentage fictif.
- [x] Bouton d'attente assombri ; cercle d'alimentation gris avec symbole orange. Le vert est réservé à l'état réellement protégé.
- [x] Onglet inférieur actif en violet plein, icône et texte blancs.
- [x] Titres « Débit » et « Accès rapide » en casse normale.
- [x] Logo Telegram bleu dessiné en vecteur ; suppression du mot « Bientôt ». Aucun lien Telegram inventé.
- [ ] Résultat du run CI et validation physique à compléter.
- Version unique prévue : 0.9.10+20 (0.9.9+19 est déjà publiée au run 92).


## Finition complémentaire Accueil — version 0.9.11+21 — 24/12/2026
- [x] Badge du haut corrigé : texte simple « En attente », couleur orange cohérente avec l'état réel.
- [x] Retrait de « Go restant · En attente » dans le badge supérieur ; la carte Go restant garde uniquement « En attente » tant qu'aucun solde réel n'existe.
- [x] Cartes Reçu, Envoyé, Durée et Go restant rendues moins hautes avec une grille plus large, contenu centré et espacements réduits.
- [x] Icônes des cartes agrandies dans leurs carrés colorés ; « Indisponible » agrandi et centré.
- [x] Menu actif violet plein, icône et texte blancs : conservé et vérifié dans le code.
- [x] Icône Telegram bleue, sans « Bientôt » : conservée.
- [x] Titres « Débit » et « Accès rapide » en casse normale : conservés.
- [x] Tests mis à jour pour vérifier le badge simple et l'absence de l'ancien texte.
- [x] Version 0.9.11+21 attribuée ; versions 0.9.9+19 et 0.9.10+20 non réutilisées.
- [x] Aucun changement volontaire à la signature, au HWID, à Firebase ou aux données existantes.
- [ ] Résultat du run CI, empreintes et artefact à confirmer.


## Diagnostic du run 94 — paramètre key inutilisé — 24/12/2026
- [x] Lire le log complet du job 159463543593.
- [x] Première erreur exacte : "A value for optional parameter 'key' isn't ever given" dans lib/main.dart:1144:94.
- [x] Cause : le constructeur privé des cartes métriques avait reçu un paramètre key facultatif, mais aucune carte ne lui transmettait de clé.
- [x] Correction ciblée : retirer ce paramètre inutilisé. Aucun widget, test ou comportement retiré.
- [x] Version conservée à 0.9.11+21, car aucun APK n'a été publié par le run 94.
- [ ] Relancer analyse, tests, APK signé, empreintes et artefact.


## Livraison confirmée — run 95 — 24/12/2026
- [x] Run 95 terminé avec succès sur le commit 7e68b00eb62d3e8b90f97ded38209b89c5346778.
- [x] Version publiée : 0.9.11+21. Les versions 0.9.9+19 et 0.9.10+20 n'ont pas été réutilisées.
- [x] Analyse Flutter : `No issues found!`.
- [x] Tests Flutter : 16 réussis.
- [x] APK Release construit : 50,6 Mo.
- [x] Signature permanente vérifiée cryptographiquement sur l'APK.
- [x] SHA-1 : 26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3.
- [x] SHA-256 : BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16.
- [x] Artefact signé : `vpn-ti-mbi-signed-apk`, ID 17771266697, 24 223 390 octets, expiration 31/12/2026.
- Téléchargement : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51593448359/artifacts/17771266697
- Run : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51593448359
- [x] Correction du run 94 : retrait du paramètre facultatif `super.key` inutilisé dans `_HomeMetricCard`. Aucun test supprimé ou affaibli.
- [ ] Test physique de la version 0.9.11+21 sur téléphone.


## Nouvelle maquette Accueil — version 0.9.12+22 — 24/12/2026
- [x] Reprise de la maquette fournie : fond dégradé bleu nuit/violet, en-tête agrandi, état et serveur alignés, commande horizontale, cartes 2x2, panneau Débit, communauté et barre inférieure.
- [x] État actuellement affiché : « Non protégé » gris. Aucun état « Protégé » vert sans connexion VPN réellement établie.
- [x] Commande de connexion reste visuelle et inactive : aucune connexion VPN réelle n'est encore intégrée.
- [x] Mesures Reçu/Envoyé/Durée et Débit restent indisponibles ; aucun chiffre ni graphique fictif.
- [x] Go restant reste « En attente » tant qu'aucun solde réel n'est fourni.
- [x] HWID, Firebase, certificat et configuration de signature laissés intacts.
- [x] Version attribuée : 0.9.12+22 (0.9.11+21 déjà publiée).
- [ ] Analyse Flutter, tests complets, APK signé, empreintes et artefact à confirmer.
- [ ] Test physique de la nouvelle maquette sur téléphone.


## Diagnostic run 96 — analyse Flutter — 24/12/2026
- [x] Run 96 échoué pendant `flutter analyze`, avant les tests et la fabrication APK.
- [x] Première erreur : `The declaration '_ChartLegend' isn't referenced` dans lib/main.dart.
- [x] Deuxième erreur : `The declaration '_Metric' isn't referenced` dans lib/main.dart.
- [x] Cause : le nouveau dessin du panneau Débit n'utilise plus ces deux anciens composants.
- [x] Correction ciblée : retrait des deux classes mortes uniquement. Aucun test supprimé, désactivé ou affaibli.
- [ ] Relancer analyse, totalité des tests, fabrication APK signé, vérification des empreintes et artefact.


## Diagnostic run 97 — test Accueil — 24/12/2026
- [x] Analyse Flutter réussie : `No issues found!`.
- [x] Échec du test unique : l'ancien texte « En attente d’activation par ton revendeur » n'est plus présent dans la nouvelle commande horizontale.
- [x] Première erreur exacte : `Expected: exactly one matching candidate; Actual: Found 0 widgets with text "En attente d’activation par ton revendeur"`, test/widget_test.dart:171.
- [x] Correction ciblée : le test vérifie maintenant le nouveau libellé de commande « Glisser pour se connecter » et l'absence de l'ancien texte. Le test et ses contrôles sont conservés.
- [ ] Relancer tous les tests, construire l'APK signé et confirmer les empreintes.


## Diagnostic run 98 — libellé du serveur — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] Échec du test unique : le texte visible inclut maintenant l'icône éclair textuelle « Serveur · Auto ⚡ ».
- [x] Première erreur exacte : `Expected: exactly one matching candidate; Actual: Found 0 widgets with text "Serveur · Auto"`, test/widget_test.dart:177.
- [x] Assertion alignée sur le libellé réellement affiché, sans supprimer le contrôle du serveur Auto.
- [ ] Relancer les tests complets, APK signé, empreintes et artefact.


## Livraison confirmée — run 99 — 24/12/2026
- [x] Run 99 terminé avec succès sur le commit 6b40cd95fadd9b48656e12dce29c6cdbb586c516.
- [x] Version publiée : 0.9.12+22.
- [x] Analyse Flutter : `No issues found!`.
- [x] Tests Flutter : 16 réussis.
- [x] APK Release construit : 50,6 Mo.
- [x] Signature permanente vérifiée sur l'APK.
- [x] SHA-1 : 26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3.
- [x] SHA-256 : BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16.
- [x] Artefact signé : `vpn-ti-mbi-signed-apk`, ID 17786177666, 24 223 975 octets, expiration 31/12/2026.
- Téléchargement : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51630273691/artifacts/17786177666
- Run : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51630273691
- [x] Les échecs précédents ont été corrigés de façon ciblée ; aucun test supprimé, désactivé ou affaibli.
- [ ] Test physique de la version 0.9.12+22 sur téléphone.


## Diagnostic run 100 — 24/12/2026
- [x] Première erreur exacte : `The value of the field '_vpnConnected' isn't used`, lib/main.dart:821.
- [x] Cause : la variable d'état préparatoire était présente mais la version de l'écran Accueil ne lisait pas encore cet état.
- [x] Correction : l'état est maintenant utilisé pour afficher « Non protégé » gris ou préparer « Protégé » vert ; il reste strictement faux tant que le vrai service VPN n'existe pas.
- [ ] Relancer analyse, tests, APK signé et empreintes.


## Diagnostic run 101 — 24/12/2026
- [x] Première erreur : import manquant pour `launchUrl` et `LaunchMode` après ajout des raccourcis d’applications.
- [x] Deux avertissements : ancien partage HWID d’Accueil et ancien composant `_QuickAction` devenus inutilisés.
- [x] Correction ciblée : ajout de l’import `url_launcher`, retrait du seul ancien partage d’Accueil remplacé par les nouveaux raccourcis, retrait du composant visuel inutilisé. Les autres fonctions de partage restent présentes.
- [ ] Relancer analyse, tests, APK signé et vérification de signature.


## Diagnostic run 102 — dépendance Android — 24/12/2026
- [x] Première erreur : le code importe url_launcher mais pubspec.yaml ne déclarait pas la dépendance ; version affichée restait 0.9.12+22.
- [x] Correction : ajout de url_launcher ^6.3.2 et passage à 0.9.13+23.
- [ ] Relancer analyse, tests, APK signé et empreintes.


## Diagnostic run 103 — assertions Accueil — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] 15 tests réussis, 1 test échoué car il attendait encore l'ancien libellé « En attente » et les anciens raccourcis.
- [x] Assertion adaptée au badge « Activation en attente », aux zéros, à la durée 00:00:00, au débit total 0 Ko/s et aux 5 raccourcis. Aucun test retiré.
- [ ] Relancer les 16 tests, APK signé et contrôle des empreintes.


## Diagnostic run 104 — version affichée — 24/12/2026
- [x] Analyse Flutter réussie ; 15 tests réussis, 1 test échoué car l'écran Réglages affichait encore la constante 0.9.12+22.
- [x] Correction ciblée : constante interne `_appVersion` alignée sur pubspec.yaml : 0.9.13+23.
- [ ] Relancer les 16 tests et construire l'APK signé.


## Parcours User — écrans complétés — version 0.9.14+24 — 26/12/2026
- [x] Conservation du démarrage, du HWID, de Firebase et de la signature Android.
- [x] Bienvenue 1 à 4 : présentation, HWID, protection expliquée en mots simples, nom obligatoire et code promo facultatif.
- [x] Bienvenue 2 : carte HWID, Copier, Partager et avertissement de ne pas publier dans un groupe public.
- [x] Suppression de toute promesse de bonus lié au code promo.
- [x] Activation : état En attente orange, possibilité de Réessayer et d'aller à l'accueil ; aucun passage automatique au statut actif.
- [x] Écrans Accueil avec états visuels En attente, Protégé et Non protégé ; Protégé ne doit jamais être simulé sans connexion réelle.
- [x] Compte, Partage, Logs et Réglages gardent le menu inférieur validé.
- [x] Ajout des écrans Recharger et Aide, accessibles depuis Compte et Réglages.
- [x] Partage et Recharger restent informatifs : aucun mouvement de Go ni paiement réel.
- [x] Textes simplifiés ; aucun terme technique interdit dans les textes client concernés.
- [x] Version attribuée : 0.9.14+24. Aucun changement de HWID, Firebase, certificat ou secret.
- [ ] Analyse Flutter, tests complets, APK signé et contrôle des empreintes.
- [x] Vérification physique des 14 écrans/parcours sur téléphone — propriétaire : validés.


## Diagnostic run 108 — tests parcours User — 26/12/2026
- [x] Analyse Flutter réussie après déplacement des écrans Aide et Recharger au niveau principal.
- [x] Échec des tests dû aux attentes historiques sur la promesse de bonus et à la position de la version dans l’écran Compte.
- [x] Promesse de bonus supprimée comme demandé ; version application replacée avant les nouveaux raccourcis pour rester visible.
- [x] Texte de statut actif conservé uniquement pour les cas où le statut actif est explicitement fourni ; le parcours normal reste En attente.
- [ ] Relancer tous les tests et produire l’APK signé.


## Livraison validée — run 111 — 26/12/2026
- [x] Version 0.9.14+24 : analyse Flutter `No issues found!`.
- [x] 16 tests automatisés réussis.
- [x] APK Release construit : `build/app/outputs/flutter-apk/app-release.apk` (50,6 Mo).
- [x] Signature Android permanente vérifiée : SHA-1 `26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3` ; SHA-256 `BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16`.
- [x] Artefact signé `17904026578`, run `51926574914`, expiration 02/01/2027.
- [x] Test physique des 14 écrans effectué et validé par le propriétaire.


## Livraison validée — version 0.9.14+24 — run 112 — 26/12/2026
- [x] Analyse Flutter réussie.
- [x] 16 tests automatisés réussis.
- [x] APK Release signé construit (50,6 Mo).
- [x] Signature vérifiée : SHA-1 `26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3` ; SHA-256 `BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16`.
- [x] Artefact GitHub Actions ID `17904566453`, run `51927422541`.
- [x] Test physique des 14 écrans effectué et validé par le propriétaire.


## Audit complet du projet — 26/12/2026

- [x] Audit du dépôt et du dernier run 112 : version 0.9.14+24, 16 tests réussis, APK Release signé construit.
- [x] Conclusion prudente : environ 20 % vers un lancement commercial réel.
- [x] Fonctions non réalisées identifiées : tunnel Xray/VLESS, configuration signée, activation et comptabilité des Go, panneaux Revendeur/Admin, partage et sécurité de production.
- [x] Dépôt GitHub public volontaire pour conserver les builds GitHub Actions gratuits ; passage en privé prévu avant le code serveur sensible.
- [x] Audit détaillé et plan de finalisation ajoutés dans docs/14-AUDIT-TECHNIQUE.md.
- [x] Le propriétaire confirme que les 14 écrans User de la version 0.9.14+24 sont testés et validés ; design fermé.
- [ ] Aucune dépense serveur autorisée par cet audit.


## Corrections et nouvelle priorité — 26/12/2026

- [x] Le propriétaire confirme que les 14 écrans User de la version 0.9.14+24 ont été testés sur téléphone et validés.
- [x] Le design User est fermé. Ne plus demander de test design et ne modifier aucun écran User sans demande explicite.
- [x] Le dépôt GitHub reste public volontairement pour les builds GitHub Actions gratuits. Ce n'est pas un blocage urgent. Passage en privé prévu avant l'ajout du code serveur sensible.
- [x] Aucun secret serveur ne doit être ajouté au dépôt public.
- [x] Fondations comptables : modèles Firestore, règles restrictives et tests automatiques. Run 52017956175 vert : 29 tests Flutter et 8 tests Firestore Rules. Aucune vraie recharge ni aucun vrai Go.
- [ ] Backend sécurisé et exécution réelle des opérations : étape ultérieure après décision de financement (Firebase Blaze ou backend privé/VPS).


## Fondations financières — workflow réussi — 26/12/2026

- [x] Commit de code : `5b57f8ea50b10f08c1b1ea8f975a7e840689ed7e`.
- [x] Workflow fondations financières : run 52017956175, succès complet.
- [x] Analyse Flutter : `No issues found!`.
- [x] Tests Flutter : **29/29 réussis**, dont 12 tests de simulation comptable.
- [x] Tests des règles Firestore dans l'émulateur : **8/8 réussis**, 0 échec.
- [x] Aucun workflow de fabrication APK déclenché pour cette étape ; version conservée à 0.9.14+24.
- [x] Aucun changement dans les écrans User, HWID, Firebase Authentication ou la signature Android.
- [x] Les 14 écrans User sont confirmés testés et validés par le propriétaire.
- [ ] Les opérations restent simulées : aucun backend de confiance, aucune vraie recharge et aucun vrai Go.


## Préparation du tunnel Android — version 0.9.15+25

- Service Android VpnTunnelService et canal Flutter vpn_ti_mbi/vpn préparés.
- Le geste Glisser demande l'autorisation officielle Android. Sans profil serveur signé, le service s'arrête avec « En attente d’activation par ton revendeur ».
- Aucun TUN n'est établi sans configuration valide. Aucun chemin actuel ne peut déclarer Protégé.
- Reçu, Envoyé, Durée et Débit affichent Indisponible jusqu'à des mesures réelles.
- Moteur retenu : Xray-core via libXray officiel XTLS, compilé depuis les sources dans GitHub Actions. Licences MIT (libXray) et MPL-2.0 (Xray-core).
- La taille exacte de l'AAR et de l'APK après intégration sera ajoutée après le build réussi.
- Aucun VPS ni profil réel n'est utilisé.


## Diagnostic run 113 — préparation du SDK Android

- Run : 52018986837, commit : 5495c7b8d8285aa14290367fb2eaf03c42688052.
- Échec avant compilation Xray et avant les tests : sdkmanager: command not found.
- Cause : le runner GitHub ne préparait pas le SDK Android ni le chemin de son gestionnaire de paquets.
- Correction : ajouter l'action officielle android-actions/setup-android avant l'installation du NDK.
- Aucun test n'a été supprimé ou affaibli. Aucun APK n'a été produit.


## Diagnostic run 114 — action SDK Android

- Run : 52019119133, commit : 7307669ebcd364040c18cf706738aa77c6ca28c2.
- L'action android-actions/setup-android a échoué car elle a demandé le paquet Android obsolète « tools » : « Failed to find package 'tools' ».
- Le SDK et sdkmanager sont présents sous /usr/local/lib/android/sdk/cmdline-tools/16.0/bin ; seul le chemin n'était pas correctement préparé.
- Correction : retirer l'action qui demandait le paquet obsolète, détecter sdkmanager directement, accepter les licences et installer le NDK avec son chemin complet.
- Aucun APK ni test Flutter n'a été produit pendant ce run.


## Diagnostic tunnel VPN — run 115

- Run GitHub Actions : 52019225412, commit testé : a208be651aa2be70340a221677051296a0aef879.
- Compilation du moteur officiel libXray : réussie.
- Génération des fichiers Android et copie du fichier AAR : réussies.
- Échec dans `tool/configure_android_firebase.py`, fonction `add_xray_dependency` : le modèle Android généré par Flutter ne contient pas toujours de bloc Gradle `dependencies`.
- Correction : si le bloc existe, ajouter la dépendance locale dedans ; sinon, créer le bloc Gradle avec `implementation(files("libs/libXray.aar"))`.
- Analyse Flutter, tests, APK et vérification de signature non exécutés pendant ce run.
- Aucun APK tunnel n'est disponible. Le service reste sans profil réel et ne doit jamais annoncer Protégé sans tunnel ouvert.


## Diagnostic et correction du run 116 — analyse Flutter

- Run : 52019979858 ; commit testé : bba6b0b5b1c8e649bcb7cd0b09cea139de9d74ae.
- La compilation du moteur officiel libXray a réussi ; l'AAR a été créé (53 749 672 octets) puis intégré au projet Android généré.
- Échec à l'étape « Vérifier le code » (flutter analyze), avant les tests Flutter et la fabrication de l'APK.
- Deux problèmes exacts dans lib/domain/ledger/ledger_sandbox.dart : commentaire de bibliothèque sans directive library; et retour de operation() sans await dans un bloc try.
- Correction ciblée : ajout de la directive library; après le commentaire documentaire et remplacement par return await operation(). La simulation comptable et ses règles ne changent pas.
- Les tests et la compilation n'ont pas été lancés par le run 116 ; aucun APK n'a été construit ni publié.
- La taille de l'AAR (environ 51,3 Mio) n'est pas la taille ajoutée à l'APK. La taille finale et l'écart APK seront mesurés après un build Release réussi.
- Aucun profil VLESS/REALITY signé ni VPS n'est disponible : l'application ne doit toujours pas afficher « Protégé ».


## Déclenchement CI Android — correction du filtre de fichiers

- Le code comptable est analysé par Flutter dans le workflow Android, mais le filtre de chemins Android ne surveillait que lib/main.dart et lib/services/**.
- Ajout de lib/domain/** au filtre pour qu'une correction ou régression dans les modèles et services métier relance aussi l'analyse, les tests Flutter et le build Android.
- Cette modification ne change ni l'application ni ses règles ; elle évite qu'un changement Dart pertinent échappe au contrôle Android.


## Relance du workflow Android après correction du domaine

- Le filtre du workflow Android couvre maintenant lib/domain/**.
- Un commentaire de documentation a été ajouté dans le simulateur comptable pour faire entrer le fichier Dart du domaine dans les chemins surveillés et déclencher la vérification Android complète après la correction de l'analyse.
- Aucun comportement ni test n'est modifié par ce commentaire.


## Diagnostic des runs 117 et fondations 5 — correction du texte des mesures

- Analyse Dart réussie dans les deux workflows.
- Les tests échouaient sur une seule attente de test d'interface : le texte visible « Aucune mesure disponible sans tunnel VPN actif. » contenait le mot technique « tunnel », interdit par le contrôle de vocabulaire client.
- Correction du texte affiché en français simple : « Aucune mesure disponible pour le moment. » Les compteurs restent indisponibles tant qu'aucune mesure réelle n'est disponible ; aucune donnée fictive n'est ajoutée.
- Aucun test n'est supprimé ou affaibli. Le test existant continue de vérifier l'absence du mot technique.
- Le build Android et les tests Firestore n'ont pas été atteints après l'échec des tests Flutter. Aucun nouvel APK n'est disponible à ce stade.


## Diagnostic du run 118 — test d'accueil contradictoire

- Run : 52024791195 ; commit testé : 36bc3edfc2070fb4bf2299e9c6a2cd4d79e3fa39.
- Compilation de libXray, préparation Android, intégration AAR et analyse Flutter réussies.
- Échec de la suite Flutter : 34 tests réussis, 1 échec dans test/widget_test.dart.
- Cause exacte : le même test exigeait successivement zéro puis trois widgets « Indisponible » sur le même écran, après la même stabilisation. La deuxième attente correspond au comportement attendu : les trois compteurs sans mesure réelle restent indisponibles.
- Le test est corrigé en retirant uniquement l'attente impossible et en conservant l'exigence des trois compteurs indisponibles. Les attentes de version sont alignées sur 0.9.15+25.
- Aucun test n'est supprimé ou affaibli. Le build APK n'a pas été lancé après l'échec des tests.
- Xray n'est pas encore livré dans un APK validé ; aucun serveur ni profil VLESS/REALITY signé n'existe. Aucun état Protégé ne doit être annoncé.

- Le filtre de déclenchement du workflow Android a été étendu à `test/**` : toute modification d'un test Flutter relance désormais automatiquement la suite complète et le build si les tests passent.


## Run 119 — premier APK Android avec libXray intégré

- Run : 52026761597 ; commit : c40005e0b51c659c9272852c17091340d1d05fd0 ; résultat : succès.
- Analyse Flutter : « No issues found! » ; tests Flutter : 35 réussis.
- Moteur officiel libXray compilé pour Android et intégré dans l'APK Release.
- APK Release signé construit : 151 038 386 octets (145M affichés par le build). Artefact GitHub : 17943018353, disponible jusqu'au 2 janvier 2027 : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/52026761597/artifacts/17943018353.
- Empreintes contrôlées et conformes au certificat permanent : SHA-1 26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3 ; SHA-256 BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16.
- Version du projet : 0.9.15+25.
- Taille AAR libXray : 53 749 672 octets. L'APK est nettement plus gros que l'ancien APK 0.9.14+24 (50,6 MB) ; l'écart exact ne peut pas être attribué uniquement à l'AAR. Réduire la taille en produisant des APK par architecture Android est une tâche restante.
- Build réussi ne signifie pas tunnel VPN réellement connecté : aucun VPS ni profil VLESS/REALITY signé n'est configuré. Le test sur téléphone reste obligatoire.


## Version 0.9.16+26 — APK par architecture et état sans activation

- Le propriétaire confirme le test physique 0.9.15+25 : HWID inchangé, activation en attente, compteurs indisponibles, aucun faux état Protégé.
- Sans profil/activation, le service natif renvoie désormais Non connecté avec un message d'attente ; Erreur reste réservé aux problèmes techniques réels. Le refus d'autorisation n'est pas une panne technique.
- Le workflow construit des APK séparés : arm64-v8a obligatoire, armeabi-v7a et x86_64 selon les bibliothèques natives disponibles.
- Chaque APK sera contrôlé séparément avec le certificat permanent. Les tailles exactes seront renseignées après le build.
- Version préparée : 0.9.16+26. Résultat CI et artefacts en attente.
- Conception backend ajoutée dans docs/17-BACKEND-SECURISE.md. Aucun achat et aucune activation Blaze.


## Correction du statut après glissement et backend local — 27/12/2026

- Version préparée : 0.9.17+27. Les réponses Android indiquant un refus d'autorisation ou une activation en attente sont normalisées en « Non connecté » ; les pannes techniques réelles restent « Erreur ».
- Le fichier Kotlin source du projet est aligné sur cette règle.
- Un test d'interface couvre le glissement réel dans Flutter, la réponse du canal Android et le texte visible : « Non connecté », sans « Erreur » ni « Protégé ».
- Le workflow est préparé pour fabriquer et publier uniquement l'APK arm64-v8a, avec vérification de la signature permanente.
- Le backend privé transactionnel est en cours de préparation dans backend/ et sera vérifié dans l'émulateur Firestore local. Aucun VPS, déploiement, vrai Go ni secret de production n'est utilisé.
- Ces changements ne sont pas déclarés validés avant le résultat GitHub Actions.


## Diagnostic installation APK 0.9.17+27 — 27/12/2026
- [x] APK 0.9.16 arm64 comparé directement à l'APK 0.9.17.
- [x] 0.9.16 : un seul dossier natif lib/arm64-v8a, taille 50 560 007 octets.
- [x] 0.9.17 : trois dossiers natifs arm64-v8a, armeabi-v7a et x86_64, taille 118 974 616 octets.
- [x] Cause de la hausse : l'AAR libXray contient les bibliothèques Go des trois architectures et Gradle les a toutes embarquées malgré la cible Flutter arm64.
- [x] Les bibliothèques arm64 libgojni.so, libflutter.so et libdartjni.so sont identiques entre les deux APK ; libapp.so change avec le code de l'application.
- [x] Aucun fichier de symboles de débogage séparé repéré dans les APK.
- [x] La signature 0.9.17 a été contrôlée par apksigner selon les empreintes permanentes ; versionCode 27 supérieur à 26.
- [x] Correction : abiFilters force arm64-v8a dans le projet Android généré à chaque build.
- [x] Contrôles automatiques ajoutés : taille maximale 70 000 000 octets, architecture unique arm64, bibliothèques indispensables, absence de symboles séparés, zipalign, package/version/minSdk.
- [x] Cause probable du refus de mise à jour confirmée dans le manifeste : versionCode 2026 pour 0.9.16, mais 27 pour 0.9.17 ; Android refuse un downgrade.
- [x] minSdk et targetSdk identiques entre les deux APK : 24 et 36.
- [x] Package identique : com.vpntimbi.vpn_ti_mbi.
- [x] Version corrigée pour la prochaine livraison : 0.9.18+2027, versionCode 2027, supérieur à 2026.
- [x] Le contrôle automatique vérifie désormais minSdk 24 et versionCode 2027.
- [ ] Construire 0.9.18+2027 et vérifier taille, manifeste, alignement et empreintes.
- [ ] Installer par-dessus 0.9.16 sur téléphone réel ; ne pas désinstaller l'ancienne version.
- Note : la cause de la taille anormale est confirmée. Sans journal PackageInstaller du téléphone, le code exact du refus Android ne peut pas être affirmé ; signature et version sont conformes aux contrôles CI.


## Vérification build 0.9.18+2027 — 27/12/2026
- [x] Build 52101455507 terminé en échec, sans APK publié.
- [x] Analyse Flutter et tests Flutter réussis.
- [x] Compilation Xray réussie.
- [x] APK assemblé à 119 Mo, rejeté par le contrôle de taille (seuil 70 000 000 octets).
- [x] Diagnostic approfondi : le script officiel gomobile de libXray utilise la cible générique android, qui fabrique plusieurs ABI dans libXray.aar. Le filtrage NDK Gradle seul ne suffit pas à éliminer ces bibliothèques précompilées.
- [x] Correction du workflow : demander explicitement gomobile android/arm64.
- [x] Contrôle de l'AAR : refuser le moteur si ses bibliothèques natives ne sont pas arm64-v8a uniquement.
- [x] Contrôle APK : inspecter réellement les dossiers lib/*.so avant le contrôle de taille.
- [ ] Refaire le build et vérifier taille, versionCode 2027, minSdk 24, targetSdk 36, alignement, signature et empreintes.
- [ ] Installation physique par-dessus 0.9.16 sans désinstallation.


## Diagnostic build 0.9.18+2027 — seconde tentative
- [x] Build 52107457298 : tests Flutter et compilation Xray réussis.
- [x] APK assemblé à 50,8 Mo, mais rejeté : trois ABI natives présentes dans l'APK.
- [x] Cause exacte : le script de configuration ne remplaçait pas le bloc Gradle `ndk { abiFilters ... }` préexistant, car il sautait toute modification dès que le mot abiFilters était déjà présent.
- [x] Correction : remplacer explicitement le bloc NDK existant par arm64-v8a uniquement, ou le créer s'il est absent.
- [x] Garde-fou : arrêter la configuration si armeabi-v7a ou x86_64 reste dans le filtrage Gradle.
- [ ] Nouveau build requis ; aucun APK précédent n'a été publié.


## Build 52111231216 — diagnostic et correction
- [x] Build échoué pendant résolution Gradle, avant assemblage APK.
- [x] Cause exacte : Maven Central a répondu HTTP 429 (trop de requêtes) lors du téléchargement Kotlin stdlib / BOM.
- [x] Ce run ne démontre aucun défaut du filtrage arm64 : il n'a pas atteint la fabrication APK.
- [x] Workflow modifié : jusqu'à 4 tentatives de compilation, avec pauses croissantes 30, 60 et 90 secondes.
- [x] Aucun contrôle ABI, version, taille, signature ou test n'est retiré.
- [ ] Nouveau build doit réussir avant toute livraison.


## Diagnostic run 130 — APK encore multi-architectures — 27/12/2026
- [x] Analyse Flutter réussie et suite de tests Flutter réussie (étape terminée avec succès dans le job).
- [x] Compilation Xray/libXray réussie ; l'AAR arm64 a passé son contrôle.
- [x] APK fabriqué (50,8 Mo), mais il contenait encore arm64-v8a, armeabi-v7a et x86_64.
- [x] Cause : la commande --target-platform android-arm64 combinée au réglage Gradle n'a pas limité les bibliothèques natives dans l'APK final.
- [x] Correction choisie : utiliser --split-per-abi, exiger le fichier app-arm64-v8a-release.apk, puis le copier sous le nom contrôlé app-release.apk pour les vérifications communes et la publication.
- [x] Le contrôle strict des architectures, la limite de taille, la version 0.9.18+2027, l'alignement et la signature restent obligatoires.
- [ ] Le nouveau run doit confirmer que le fichier séparé ne contient que arm64-v8a et que l'installation par-dessus 0.9.16 est possible.


## Run 131 — conflit Gradle ABI — 27/12/2026
- [x] Analyse et tests Flutter terminés avec succès dans le job.
- [x] Cause exacte du build : Gradle refuse la combinaison de ndk.abiFilters et splits.abi.filters, même si les deux demandent arm64-v8a.
- [x] Les 4 tentatives n'étaient pas utiles : il s'agit d'un conflit de configuration, pas d'une panne réseau.
- [x] Correction : ne plus écrire ndk.abiFilters dans le script de configuration ; laisser Flutter --split-per-abi gérer les filtres Gradle et garder l'AAR Xray compilé en arm64 uniquement.
- [ ] Nouveau build : vérifier que le script supprime le bloc NDK, que l'APK arm64 est généré, puis contrôler ABI, taille, version, alignement et certificat.


## Run 133 — correction du chemin Android Build Tools — 27/12/2026
- [x] Analyse Flutter et tests Flutter terminés avec succès avant la fabrication APK.
- [x] APK arm64-v8a séparé construit ; contrôle ABI réussi : arm64-v8a uniquement.
- [x] Cause exacte de l'échec : une barre oblique inverse empêchait Bash d'interpréter ${ANDROID_HOME...} dans la recherche de zipalign ; le chemin littéral était recherché et zipalign était déclaré absent.
- [x] Correction du chemin Build Tools pour utiliser l'expansion réelle de la variable SDK Android.
- [ ] Refaire le build et vérifier taille exacte, package/version/SDK, zipalign, signature SHA-1/SHA-256 et artefact avant livraison.


## Run 134 — diagnostic des métadonnées APK — 28/12/2026
- [x] APK séparé construit et architecture arm64-v8a confirmée.
- [x] Alignement ZIP confirmé par zipalign (`Verification successful`).
- [x] Analyse Flutter et tests Flutter réussis.
- [x] L'arrêt se produit immédiatement après zipalign, pendant le contrôle `aapt dump badging` ou une comparaison exacte de ses champs ; le journal ne montrait pas la sortie utile.
- [x] Contrôle remplacé par une lecture qui affiche la sortie réelle de aapt et identifie explicitement package/version/minSdk/targetSdk en échec. Tous les contrôles restent obligatoires.
- [ ] Relancer le workflow et confirmer les métadonnées réelles, puis signature, empreintes, taille et artefact.


## Diagnostic du run GitHub Actions n° 136 — numéro de version ABI

- Run 136 : échec après analyse Flutter et tests, pendant le contrôle des métadonnées APK.
- Les logs réels de `aapt dump badging` confirment : package `com.vpntimbi.vpn_ti_mbi`, versionName `0.9.18`, minSdk `24`, targetSdk `36`, architecture native `arm64-v8a`.
- Le numéro interne réel de l'APK arm64 est `4027`, et non `2027`. Le projet conserve `0.9.18+2027` comme version de base ; la fabrication Flutter avec `--split-per-abi` applique un décalage propre à l'ABI au numéro Android final.
- Cause exacte : le contrôle CI attendait à tort `2027` au lieu du numéro réellement produit pour l'APK arm64, `4027`. L'APK n'est pas publié parce que le contrôle strict a correctement arrêté la livraison.
- Correction : le contrôle attend maintenant le numéro arm64 observé `4027`, sans changer la version de base `0.9.18+2027`, sans retirer de contrôle et sans toucher aux tests.
- Le nouveau run doit encore confirmer signature, empreintes, taille, tests et publication. Aucun APK n'est disponible au run 136.


## Rapport utilisateur — test physique 0.9.17+27 et taille APK

- Le propriétaire confirme le test physique réussi de 0.9.17+27 : état « Non connecté » affiché au lieu de « Erreur », HWID inchangé. Captures confirmées par le propriétaire.
- Cause de la taille 119 Mo : l'ancien APK distribué était un paquet multi-architectures (bibliothèques natives de plusieurs ABI réunies dans un seul APK), alors que la référence 0.9.16 était un APK arm64 séparé d'environ 50,6 Mo. Les architectures inutiles pour le téléphone gonflaient le paquet ; Xray n'est pas la seule cause et ne doit pas être supprimé.
- La fabrication actuelle impose déjà `--split-per-abi --target-platform android-arm64`, vérifie qu'il n'existe que `arm64-v8a` et refuse les architectures supplémentaires.
- Optimisation supplémentaire préparée : obfuscation Flutter et séparation des symboles de débogage avec conservation des symboles dans un artefact distinct. Aucun moteur Xray ni bibliothèque native nécessaire n'est retiré.
- Nouvelle limite CI stricte : 50 000 000 octets. Un build dépassant cette limite échoue et ne publie pas l'APK.
- Version applicative inchangée : aucune nouvelle version n'est déclarée tant que le build optimisé, les tests, la signature et les empreintes ne sont pas vérifiés.


## Préparation VPS gratuite — 28 décembre 2026

- Test physique confirmé par le propriétaire sur 0.9.17+27 : état « Non connecté » affiché correctement, HWID inchangé.
- Paquet de préparation ajouté dans `ops/vps/` et guide `docs/18-PREPARATION-VPS.md`.
- Préparés : durcissement Ubuntu, pare-feu, mises à jour, utilisateur système limité, service backend systemd, liaison Firebase par fichier secret uniquement sur le serveur, génération REALITY sur le VPS, statistiques Xray et surveillance basique.
- Pas de VPS acheté, pas de secret commité, pas de Go réel.
- Non terminés : collecte et débit des octets Firestore, coupure automatique à quota zéro/expiration, provisionnement multi-clients, signature et validation Android des profils, sauvegardes/restauration. Le paquet est une base de préparation et ne constitue pas encore un VPN commercial opérationnel.

- Première simulation VPS : échec du test statique auto-détectant son propre marqueur de clé privée ; aucun secret réel détecté. Correction du test et du port API Xray, nouveau contrôle en attente.


## APK optimisé confirmé — run 138

- Objectif de taille atteint sans retirer Xray : 49 708 043 octets (limite 50 000 000).
- Un seul APK arm64-v8a ; libgojni.so présente ; AAR libXray conservé.
- 32 tests Flutter réussis, alignement réussi, métadonnées vérifiées et certificat permanent conforme.
- Artefact : 18009751450. Aucun changement de design.


## Diagnostic version 0.9.18 — build 138

- Le propriétaire a installé l'artefact 18009751450 et a constaté « 0.9.17+27 » dans Compte.
- Contrôle réel du APK dans les logs aapt : versionName 0.9.18, versionCode Android 4027. Le paquet était bien 0.9.18, mais l'écran Flutter utilisait la constante écrite en dur _appVersion = '0.9.17+27'.
- Deuxième incohérence : pubspec indiquait 0.9.18+2027, tandis que le script de préparation Gradle forçait versionCode 2027 et versionName 0.9.18 ; la génération ABI ajoutait ensuite un code supplémentaire, d'où 4027.
- Correction préparée : pubspec devient la source unique 0.9.18+28 ; Gradle lit les champs Flutter issus de pubspec, versionName Android inclut le suffixe +28 ; compilation arm64 ciblée sans split ABI afin de garder versionCode 28.
- L'écran Compte et Réglages lisent désormais versionName depuis PackageManager Android via le canal natif, et non une constante Flutter.
- Le test Flutter vérifie l'affichage de 0.9.18+28 ; le workflow compare versionName et versionCode du APK à pubspec et bloque toute version codée en dur dans l'écran.
- Le build correctif doit encore réussir avant livraison. L'artefact 138 ne doit plus être utilisé comme référence d'affichage.


## Décision propriétaire — dépôt public et version automatique — 28/12/2026

- Le dépôt GitHub reste public volontairement pour permettre les builds gratuits GitHub Actions. Décision confirmée par le propriétaire ; ne pas reproposer de le rendre privé.
- `pubspec.yaml` contient uniquement la version de base `0.9.18`.
- Pour chaque exécution GitHub Actions, la version affichée est `0.9.18+N`, N étant le numéro réel du build.
- Le versionCode Android est `4000 + N`. Le workflow bloque tout code inférieur ou égal à 4027.
- L'écran Compte/Réglages lit la version réelle depuis Android PackageManager ; aucune version de production n'est écrite en dur dans Flutter.


## Correction build 143 — APK arm64 séparé

- Build 143 : analyse Dart et tests Flutter réussis ; APK compilé mais contrôle refusé car le fichier universel contenait trois architectures.
- Cause : `--target-platform android-arm64` seul n'a pas séparé les bibliothèques natives.
- Correction : utiliser `--split-per-abi`, sélectionner uniquement `app-arm64-v8a-release.apk`, puis le copier sous le nom contrôlé `app-release.apk`. Les contrôles stricts restent actifs.


## Correction build 144 — versionCode et architecture arm64

- Build 144 : `flutter analyze` et les tests Flutter réussissent. APK arm64 uniquement généré, mais le contrôle a détecté versionCode 6144 au lieu de 4144 : `--split-per-abi` ajoute un décalage ABI.
- Correction : abandonner `--split-per-abi`, imposer `ndk.abiFilters` à `arm64-v8a` dans `defaultConfig`, et produire un APK unique. Le contrôle exige toujours versionCode = 4000 + numéro de build et une seule architecture arm64.


## Correction build 145 — filtrage ABI réel et versionCode monotone

- Build 145 : analyse Flutter et suite de tests réussies ; compilation APK réussie, mais l'APK universel contenait encore arm64-v8a, armeabi-v7a et x86_64.
- Cause : `--target-platform android-arm64` ne suffit pas à exclure toutes les bibliothèques natives précompilées des dépendances Flutter.
- Correction : revenir à `--split-per-abi` et sélectionner exclusivement `app-arm64-v8a-release.apk`.
- Pour compenser le décalage de +2000 appliqué par Flutter à l'ABI arm64, la compilation reçoit `--build-number=2000+N`. Le versionCode final de l'APK reste donc strictement `4000+N`, et le versionName reste `0.9.18+N`.
- Suppression de `ndk.abiFilters` du script de configuration : ce filtre ne garantissait pas l'exclusion des bibliothèques précompilées et provoquait un conflit avec le mode split.
- Les contrôles versionCode > 4027, versionName, architecture unique, taille <= 50 000 000 octets, Xray, zipalign et certificat permanent restent obligatoires.
- Aucune livraison avant un build vert et vérification complète de l'APK arm64.


## Validation physique du build 146 — 29/12/2026

Le propriétaire confirme l'installation et le test réel du build 146 sur son téléphone :
- Version affichée dans Compte : `0.9.18+146`.
- HWID strictement inchangé.
- État affiché : « Non connecté ».
- Aucun état « Erreur » injustifié.
- Système de version automatique validé sur téléphone : versionName = version de base + numéro GitHub Actions ; versionCode = 4000 + numéro du build (4146 pour le build 146).
- Le propriétaire demande de conserver le design fermé.

Cette validation confirme l'installation et le comportement d'attente sans serveur. Elle ne confirme pas encore un tunnel VPN réel.

## Fondations gratuites — configuration signée et compteurs simulés

- Backend : ajout d'une signature Ed25519 des profils VPN. La clé privée est lue depuis l'environnement du serveur (`VPN_CONFIG_SIGNING_PRIVATE_KEY`) ; aucune clé privée n'est dans le dépôt.
- La vérification cryptographique, la détection d'une configuration modifiée et le contrôle de dates sont codés côté backend et testés. La vérification native dans l'application avant lancement Xray reste à terminer avant toute connexion.
- Backend : ajout d'une opération transactionnelle de réception des compteurs cumulés Xray. Elle calcule seulement la différence depuis la dernière lecture, refuse une baisse de compteur dans la même session, enregistre un événement unique et met à jour quota restant/consommé en octets.
- La même opération répartit la consommation sur les recharges actives les plus anciennes pour que l'annulation 24 h ne restitue pas les octets déjà consommés.
- À quota nul, expiration ou blocage/non-activation, le registre `vpn_access` est écrit avec accès refusé. L'agent Xray réel qui lira cet état et coupera le client n'est pas encore installé.
- Route agent protégée par `VPN_AGENT_TOKEN`, variable d'environnement serveur. Aucun jeton ni secret réel n'est présent dans GitHub.
- Les données utilisées par ces tests sont des données de test isolées. Aucun vrai Go n'est créé et aucun état « Protégé » n'est activé.
- Le code doit encore passer le workflow d'émulateur et les tests automatisés avant d'être considéré validé.

## Analyse MX2RAY — périmètre et limites

Une première observation statique antérieure de l'APK a relevé les bibliothèques `libbox.so` et `libhev-socks5-tunnel.so`, ainsi que des références à VLESS et WRG. Ces noms indiquent des composants possibles, mais ne prouvent pas à eux seuls le chemin du trafic, la source des compteurs ni le mécanisme de mise à jour des profils.
Le fichier APK n'est pas présent dans l'espace de travail de cette session ; l'analyse dynamique/statique approfondie des trois points est donc encore en attente du fichier. Aucun code, texte, logo, secret ou clé de MX2RAY n'est copié ou extrait.


## 2026-12-29 — Vérification Android Ed25519 et agent Xray simulé

- Build précédent confirmé vert : run 147, versionName 0.9.18+147, versionCode 4147, APK arm64-v8a 49 708 047 octets, certificat permanent conforme.
- Backend du commit précédent : 18 tests Node réussis, 8 tests de règles Firestore réussis ; Flutter 32 tests réussis.
- Vérificateur Ed25519 Flutter ajouté : contrôle algorithme, identifiant de clé, dates, UID, HWID et signature du JSON canonique avant l'appel au canal Android.
- Sans clé publique de production ou profil signé valide, l'application reste Non connecté et refuse la connexion.
- Le service Android exige une configuration vérifiée transmise par Flutter. Aucun tunnel réel n'est démarré à ce stade.
- Agent Xray Python préparé : lecture des compteurs user UID upload/download, envoi idempotent au backend, état local protégé, retrait d'un client via xray api rmu en cas de quota zéro, expiration ou blocage.
- Route backend d'état d'accès ajoutée pour détecter aussi les expirations sans trafic, si le client est provisionné avec vpnClientEmail.
- Tests agent en simulation uniquement ; aucune clé ni aucun jeton dans GitHub.
- À vérifier après CI : tests Flutter, compilation Kotlin, tests agent, backend et build APK.
- Restent impossibles sans VPS : confirmer les compteurs réels, le retrait effectif du client, la coupure réseau et le parcours complet de récupération du profil signé.
- Aucune dépense VPS, aucune activation Firebase Blaze, aucun vrai Go.


## 29/12/2026 — Résultats CI finaux

- Vérification Flutter Ed25519 intégrée avant l'appel au service Android. Sans clé publique de production ou profil signé valide : refus, état Non connecté.
- Tests Flutter : 40 réussis, 0 échec. Analyse Dart : aucune erreur.
- Backend Node.js : 20 réussis, 0 échec.
- Règles Firestore : 8 réussis, 0 échec.
- Agent Xray : 6 tests Python en simulation réussis, 0 échec.
- Build Android run 151 : vert. Version 0.9.18+151, versionCode 4151, arm64-v8a seul.
- APK : 49 707 975 octets (sous la limite de 50 000 000).
- Certificat : SHA-1 26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3 ; SHA-256 BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16.
- APK artefact run 151 : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/52565508219/artifacts/18164076360.
- Aucun VPS acheté, Firebase Blaze non activé, aucun jeton ni aucune clé privée dans GitHub.
- Aucun tunnel réel, aucun vrai quota débité, aucune coupure réseau réelle et aucun état Protégé.
- Le build 151 n'a pas encore été installé physiquement sur le téléphone ; le dernier test physique confirmé reste le build 146.


## Confirmation physique du build 151 — 29/12/2026

Le propriétaire a installé et testé le build 151 sur son téléphone Android.

- Version affichée : \`0.9.18+151\`.
- HWID : inchangé après installation.
- État après ouverture : « Non connecté ».
- Résultat : test physique réussi.
- Ce test confirme l'installation et la conservation de l'identité ; il ne valide pas encore un tunnel VPN réel.

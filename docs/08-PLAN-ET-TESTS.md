# Plan de construction et tests obligatoires

**Dernière mise à jour : 24 décembre 2026**

## 1. Phase 1 — Firebase et identité User

- [x] Créer le projet Firebase sur Spark, sans carte bancaire.
- [x] Enregistrer l'application Android avec le package `com.vpntimbi.vpn_ti_mbi`.
- [x] Créer Firestore Production en région `eur3`.
- [x] Activer Firebase Authentication anonyme et e-mail/mot de passe.
- [x] Recevoir et contrôler `google-services.json` : project_id et package exacts.
- [x] Ajouter le fichier source `firebase/google-services.json` au dépôt.
- [x] Préparer le workflow pour copier le JSON vers `android/app/google-services.json` et ajouter le plugin Google Services Gradle.
- [x] Ajouter Firebase Core et Firebase Authentication dans Flutter.
- [x] Ajouter la création automatique d'une session anonyme au démarrage.
- [x] Ajouter la création d'un HWID aléatoire `TMBI-...` conservé dans le stockage sécurisé Android.
- [x] Ajouter les actions Copier et Partager dans l'onboarding.
- [x] Ajouter l'onboarding en quatre étapes.
- [x] Garder le nom et le code promo localement sans les écrire dans Firestore.
- [x] Retirer les faux quotas du parcours User ; afficher 0 Go et activation en attente.
- [ ] Vérifier `flutter analyze` dans GitHub Actions.
- [ ] Vérifier tous les tests `flutter test`.
- [ ] Construire l'APK Release et confirmer l'artefact.
- [ ] Installer l'APK sur le téléphone et confirmer la session anonyme.
- [ ] Fermer/réouvrir l'application et vérifier que le HWID ne change pas.
- [ ] Tester Copier et Partager sur le téléphone.

## 2. Limites explicites de cette livraison

- [ ] Associer HWID et UID avec preuve signée vérifiée par backend.
- [ ] Créer la paire de clés dans Android Keystore et signer un défi serveur.
- [ ] Écrire le profil User dans Firestore avec règles strictes.
- [ ] Enregistrer les règles acceptées côté serveur.
- [ ] Réserver le HWID dans une transaction backend anti-double attribution.
- [ ] Déployer les fonctions de sécurité (Cloud Functions sur Blaze ou backend privé approuvé).
- [ ] Aucun quota, code, recharge, transfert ou stock ne doit être activé avant backend de confiance.
- [ ] Aucun tunnel Xray/VLESS, comptage d'octets ou coupure automatique n'est encore présent.

## 3. Tests automatisés attendus

- [ ] Les règles User apparaissent avant l'onboarding.
- [ ] L'onboarding affiche le HWID et les actions Copier/Partager.
- [ ] Les quatre étapes s'enchaînent dans le bon ordre.
- [x] Le nom est obligatoire et le code promo facultatif.
- [x] Le bouton « Passer » est absent ; le nom ne peut pas être contourné.
- [x] Les textes visibles sont simples, sans Firebase, backend, quota ni tunnel.
- [x] Les boutons principaux sont violets `#6c5ce7` avec texte blanc.
- [x] Version inédite attribuée : `0.9.8+18` après `0.9.7+17`.
- [ ] Après l'onboarding, les cinq onglets sont accessibles.
- [ ] L'accueil affiche 0 Go et activation en attente.
- [ ] Aucun bouton Connecter ni faux quota n'est affiché.
- [ ] Le profil local est conservé après redémarrage.
- [ ] Le test n'a pas besoin d'un accès Internet Firebase : il injecte des données de démarrage contrôlées.

## 4. Tests obligatoires avant production

- [ ] Règles Firestore strictes et tests d'accès entre User.
- [ ] Revendeur A ne lit jamais les clients de B.
- [ ] User ne lit jamais les données d'un autre User.
- [ ] Toutes les mutations de Go/stock passent par transactions backend.
- [ ] Idempotence : répétition d'une requête ne double jamais une opération.
- [ ] Un code ne fonctionne qu'une fois ; stock gelé/restauré correctement.
- [ ] Quota nul, expiration ou blocage coupe réellement le VPN.
- [ ] Test anti-Torrent et Gardien côté serveur.
- [ ] Partage HTTP 44355 et SOCKS 10808.
- [ ] Test du VPS indisponible et mode Auto.
- [ ] TOTP activé avant les stocks d'argent et ventes réelles.
- [ ] Aucun secret serveur dans l'application ou GitHub.

## Dernière vérification automatisée
- Le run GitHub Actions n° 38 a échoué pendant les tests Flutter : l'écran des règles n'était pas encore affiché lorsque le test cherchait le bouton « J’accepte ».
- Correction des tests : attente du chargement asynchrone de SharedPreferences avant les vérifications.
- Nouveau lancement automatique après le commit de correction. APK non disponible tant que les tests et la compilation ne réussissent pas.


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

## Historique du diagnostic GitHub Actions — run n° 43
- Échec à l'étape `flutter analyze` (« Vérifier le code »), avant les tests Flutter.
- Erreurs exactes dans `test/widget_test.dart` : `Undefined name 'Scrollable'` aux lignes 12, 36 et 37 du commit `4e1a06e`.
- Cause : le symbole Flutter `Scrollable` était utilisé sans import explicite.
- Correction unique : importer `Scrollable` avec `import 'package:flutter/widgets.dart' show Scrollable;` (commit `3d63eb3`).
- Ne pas traiter les avertissements Node.js 20 / `setup-java@v4` deprecated comme cause de cet échec.
- Attendre et lire le résultat du build déclenché par la correction avant toute nouvelle modification.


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

- `flutter analyze` est passé. Les tests ont donné 5 réussites et 2 échecs; l'APK n'a pas été fabriqué.
- Cause du test Revendeur : la phrase « illimité » était dans la partie basse d'une liste déroulante et n'était pas encore construite. Le test doit faire défiler cette liste jusqu'à la phrase avant de vérifier qu'elle est présente.
- Cause du débordement de 3 pixels : le sélecteur User / Revendeur / Admin avait une colonne fixe avec `Spacer`; elle dépassait la hauteur disponible. Le sélecteur est maintenant défilable et conserve tous ses éléments.
- Aucun test n'est supprimé ni affaibli.
- Règle permanente : à chaque échec, lire les logs complets, corriger la cause, regrouper code et documentation dans un seul commit, puis répéter jusqu'à la réussite complète et à la présence de l'APK. Cette règle est également inscrite dans `AGENTS.md`.

## Diagnostic du run GitHub Actions n° 51

- Analyse Flutter réussie. Six tests passent, dont le test complet Admin; le débordement du sélecteur de rôle a disparu.
- Le seul échec est dans le test Revendeur : après avoir fait défiler la page jusqu'à la règle contenant « illimité », le test appuie sur « J’accepte » alors que ce bouton est plus bas et n'est plus visible.
- Correction du test : faire défiler jusqu'à « J’accepte » avant le clic. Les assertions métier sont conservées et le test n'est pas affaibli.
- APK non fabriqué sur le run 51. Refaire le cycle complet jusqu'à la réussite des tests et à la publication de l'APK.




## 5. Test sur téléphone — Phase 1
1. Installer l'APK obtenu après le build vert.
2. Ouvrir l'application avec Internet actif.
3. Accepter les règles User.
4. Vérifier l'identifiant qui commence par `TMBI-`.
5. Copier le HWID puis le coller dans une note pour vérifier qu'il est complet.
6. Utiliser Partager et vérifier que le texte contient le même HWID.
7. Avancer dans les quatre étapes et saisir un nom ; le code promo peut rester vide.
8. Fermer complètement l'application et la rouvrir.
9. Vérifier que le HWID et le nom sont identiques.
10. Vérifier que l'accueil affiche toujours 0 Go et Activation en attente.

Ne pas confondre cette étape avec une activation VPN : aucun quota et aucun tunnel ne sont encore attribués.


## Diagnostic du run GitHub Actions n° 58
- `flutter analyze` réussi; tests : 2 réussites, 3 échecs.
- Première erreur : le texte « Activation en attente » est absent après le parcours, car le test n'a pas atteint le bouton « Terminer ».
- Le diff du commit testé montre que `tester.ensureVisible` et `pumpAndSettle` avaient été retirés par erreur du helper `finishOnboarding`.
- Correction : rétablir le défilement avant de cliquer sur « Terminer ». Les cinq tests et leurs assertions restent intacts.
- La compilation APK a été ignorée; aucun APK du run 58.


## Vérification run 59 — 22 décembre 2026
- Cinq tests Flutter sur cinq réussis.
- Analyse Flutter réussie.
- Compilation APK Release réussie.
- Publication de l'artefact `vpn-ti-mbi-test-apk` réussie (environ 24 Mo; expiration le 29 décembre 2026).
- Étape suivante : installer cet APK sur le téléphone Android et vérifier le parcours User/HWID.


## 6. Tests spécifiques au HWID stable — 23 décembre 2026

### Automatisés dans GitHub Actions
- [x] Le service Flutter accepte uniquement le format `TI-XXXX-XXXX-XXXX-XXXX`.
- [x] Le service Flutter rejette un ancien HWID aléatoire `TMBI-...`.
- [ ] Confirmer que le code Kotlin est compilé dans l'APK Release.
- [ ] Vérifier les logs complets si analyse, test ou compilation échoue ; corriger et relancer sans supprimer de test.

### Obligatoirement sur un vrai téléphone Android
1. Installer le nouvel APK et noter le HWID exact.
2. Android > Paramètres > Applications > VPN TI MBI > Stockage > Effacer les données.
3. Rouvrir l'application et refaire l'accueil ; comparer le HWID caractère par caractère. Il doit être identique.
4. Désinstaller puis réinstaller le même APK signé ; refaire l'accueil et comparer encore.
5. Utiliser Copier et Partager ; les deux doivent contenir exactement le HWID affiché.

### Limites à ne pas masquer
- Un test Flutter simulé ne peut pas valider le véritable ANDROID_ID d'un constructeur Android ni la stabilité entre effacement et réinstallation.
- Un reset usine ou un changement de téléphone produit normalement un autre ANDROID_ID, donc un nouveau HWID. Le transfert doit être validé par Admin ou Revendeur avec contrôle et historique.
- Effacer les données peut perdre la clé de preuve Android Keystore et la session Firebase anonyme. Cette livraison ne contient pas encore le système serveur de récupération. Le HWID seul ne doit jamais suffire à restaurer le compte ou les Go.
- La clé de preuve Android Keystore, la signature de défi et le rattachement serveur restent à développer avant toute activation réelle.


## Run 64 — tests automatisés et test téléphone HWID — 23 décembre 2026

### Résultats automatisés confirmés
- [x] `flutter analyze` : `No issues found!`.
- [x] Test `retourne le HWID stable fourni par Android`.
- [x] Test `refuse un HWID qui ne respecte pas le format officiel`.
- [x] Test des règles User avant le parcours HWID.
- [x] Test d'affichage du HWID dès la première étape.
- [x] Test des quatre étapes sans attribution de Go.
- [x] Test des cinq onglets User.
- [x] Test de conservation locale du profil après redémarrage.
- [x] APK Release construit : `app-release.apk`, environ 50,3 Mo.
- [x] Artefact `vpn-ti-mbi-test-apk` publié, ID `17708989504`, run 64, expiration le 30 décembre 2026.
- [ ] Test de stabilité du HWID sur le vrai téléphone après effacement des données.
- [ ] Test de stabilité après désinstallation et réinstallation du même APK signé.
- [ ] Vérifier Copier et Partager sur le vrai téléphone.

### Procédure téléphone à exécuter
1. Ouvrir le run 64 : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51444596764
2. Télécharger l'artefact `vpn-ti-mbi-test-apk`, puis extraire le fichier ZIP sur le téléphone.
3. Installer `app-release.apk`. Si Android demande l'autorisation d'installer depuis cette source, l'autoriser uniquement pour l'application utilisée pour ouvrir le fichier.
4. Ouvrir VPN TI MBI avec Internet actif et accepter les règles.
5. Noter le HWID complet affiché à l'étape 1. Il doit respecter `TI-XXXX-XXXX-XXXX-XXXX`.
6. Appuyer sur Copier, coller le résultat dans une note privée et vérifier qu'il est identique. Appuyer sur Partager et vérifier le même texte.
7. Terminer l'onboarding avec un nom. Le code promo peut rester vide. Vérifier l'écran Accueil : 0 Go et activation en attente.
8. Fermer l'application. La rouvrir : le HWID doit être identique.
9. Android > Paramètres > Applications > VPN TI MBI > Stockage > Effacer les données. Rouvrir l'application, refaire l'accueil et comparer le HWID caractère par caractère.
10. Désinstaller l'application, réinstaller le même APK du run 64, refaire l'accueil et comparer encore le HWID.
11. Envoyer le résultat : HWID avant, après effacement, après réinstallation (ne pas publier ces identifiants dans un espace public), et préciser si Copier/Partager fonctionnent.

### Sécurité et limites
- Le run 64 valide la compilation du code Kotlin, mais les tests automatisés n'émulent pas le véritable ANDROID_ID d'un téléphone physique.
- Effacer les données peut réinitialiser la session Firebase anonyme et supprimer toute future clé de preuve locale. Un HWID identique ne restaure pas l'UID ni un droit d'accès.
- Ne pas acheter de Go, ne pas demander d'activation réelle et ne pas considérer le VPN comme opérationnel : aucun backend de validation, quota ni tunnel VPN n'est encore actif.
- La clé API présente dans `firebase/google-services.json` est une configuration cliente publique, pas une clé privée serveur. Elle doit néanmoins être restreinte aux API Firebase nécessaires et à l'application Android.
- Le dépôt étant temporairement public, aucun secret ou donnée personnelle ne doit être ajouté. Audit complet de l'historique Git à effectuer avant diffusion durable.


## Régression HWID après réinstallation et version visible — 23 décembre 2026
- [x] Résultat réel enregistré : HWID `TI-3CB2-468D-14BE-BF93` stable après effacement des données.
- [x] Résultat réel enregistré : après réinstallation, l'utilisateur a observé un ancien format `TMBI-...`.
- [x] Vérification du code de production : aucun générateur aléatoire ni fallback dans `HwidService` ou l'activité Kotlin injectée par le script CI.
- [x] Ancienne donnée de test `TMBI-TEST-0001` remplacée par un HWID `TI-` de test.
- [x] Test ajouté : erreur du lecteur Android propagée, aucun HWID de secours fabriqué.
- [x] Test maintenu : tout format `TMBI-` est refusé.
- [x] Version portée à `0.7.0+7`, affichée dans Compte/Profil et Réglages.
- [ ] Build GitHub Actions de la version 0.7.0+7 : vérifier analyse, tous les tests, APK et artefact.
- [ ] Installer uniquement l'APK du nouveau run et confirmer que l'écran Compte affiche `0.7.0+7`.
- [ ] Vérifier que le HWID commence par `TI-` sur onboarding et Compte.
- [ ] Avec ce même APK, effacer les données puis comparer le HWID.
- [ ] Avec exactement le même fichier APK, désinstaller puis réinstaller, puis comparer le HWID.

### Précision sur la signature Android
ANDROID_ID est lié au contexte de signature de l'application, au profil Android et à l'appareil. Le test de réinstallation doit utiliser exactement le même fichier APK signé. Un autre APK signé avec un autre certificat peut produire un identifiant différent. Ne jamais présenter le test d'un ancien APK comme validation du nouveau.


## Correction du test de version après run 66 — 23 décembre 2026
- [x] Lire le log complet du job 66 et identifier le test fautif.
- [x] Vérifier dans `lib/main.dart` que le libellé et la valeur de version sont deux widgets distincts.
- [x] Conserver le test de version dans l'onglet Compte, en vérifiant séparément `Version application` et `0.7.1+8`.
- [x] Augmenter la version de l'application à `0.7.1+8` pour distinguer le nouvel APK.
- [ ] Confirmer que le nouveau workflow passe l'analyse et tous les tests.
- [ ] Confirmer la compilation Release et la présence de l'artefact APK.
- [ ] Installer le nouvel APK exact et vérifier version + HWID sur téléphone.


## Vérification démarrage hors ligne — version 0.8.0+9
- [ ] Délai Firebase limité à 15 secondes.
- [ ] HWID visible après délai ou erreur Firebase.
- [ ] Bouton Réessayer relance la connexion.
- [ ] Bouton Continuer hors ligne ouvre le parcours User local.
- [ ] Aucun quota, recharge, stock, code ni accès VPN n'est créé hors ligne.
- [ ] Session anonyme valide : parcours normal.
- [ ] HWID identique après effacement des données sur téléphone réel.
- [ ] HWID identique après désinstallation/réinstallation du même APK signé.
- [ ] Vérifier la stabilité entre versions uniquement après configuration d'un certificat de signature persistant.


## Correction run 68
- [x] Analyse Flutter réussie.
- [x] Tests ajoutés au démarrage Firebase et au mode hors ligne exécutés avec succès.
- [x] Identifier l'ancienne version `0.7.1+8` dans l'assertion de version.
- [x] Corriger l'attente vers `0.8.0+9` sans retirer le test.
- [ ] Confirmer le nouveau run complet, l'APK et l'artefact.


## Run 69 et prochaine validation physique
- [x] Analyse Flutter réussie.
- [x] 13 tests automatisés réussis.
- [x] APK Release 0.8.0+9 publié.
- [ ] Installer le run 69 et vérifier la version affichée.
- [ ] Vérifier que le HWID s'affiche après ouverture normale.
- [ ] Couper Internet au démarrage et vérifier que l'application ne reste pas bloquée au-delà de 15 secondes.
- [ ] Vérifier le message clair, le bouton Réessayer et l'accès hors ligne avec HWID visible.
- [ ] Effacer les données, relancer et comparer le HWID.
- [ ] Désinstaller puis réinstaller exactement le même APK et comparer le HWID.
- [ ] Préparer une signature Android permanente pour stabiliser le HWID entre versions avant distribution commerciale.
- [ ] Après ces validations seulement, développer le parcours détaillé dans `docs/12-PARCOURS-CLIENT.md`.

## Vérification de la signature Android permanente — 24 décembre 2026

- [x] Propriétaire : certificat JKS créé et alias confirmé.
- [x] Propriétaire : sauvegarde chiffrée créée et testée sur téléphone.
- [x] Propriétaire : quatre secrets GitHub Actions créés.
- [x] Propriétaire : empreintes publiques SHA-1 et SHA-256 communiquées.
- [ ] Workflow : refuser chaque secret absent et interdire tout fallback de signature.
- [ ] Workflow : décoder le JKS uniquement dans le dossier temporaire du runner et le supprimer après compilation.
- [ ] Workflow : signer l'APK Release avec l'alias permanent.
- [ ] Workflow : vérifier les empreintes lues depuis l'APK et les comparer exactement aux empreintes documentées.
- [ ] Run : analyse, tous les tests, compilation signée et artefact confirmés verts.
- [ ] Téléphone : installer l'APK signé et noter le nouveau HWID.
- [ ] Téléphone : effacer les données, relancer et comparer le HWID.
- [ ] Téléphone : désinstaller, réinstaller exactement le même APK signé et comparer le HWID.
- [ ] Bloquer toute vente, tout vrai client et tout Go jusqu'à validation des trois comparaisons.

### Test physique après le premier APK signé
1. Télécharger l'artefact `vpn-ti-mbi-signed-apk` du run vert et extraire l'APK.
2. Désinstaller l'ancienne application de test si Android refuse l'installation à cause du certificat différent.
3. Installer l'APK signé, ouvrir l'application et noter le HWID initial.
4. Effacer les données de l'application, la rouvrir et comparer le HWID caractère par caractère.
5. Désinstaller l'application, réinstaller exactement le même APK signé et comparer encore le HWID.
6. Les trois valeurs doivent être identiques entre elles. Envoyer seulement le résultat et les HWID si nécessaire, jamais le certificat ni ses mots de passe.

Le reset usine, un autre téléphone ou un autre profil Android peuvent modifier ANDROID_ID ; ces cas sont hors de ce test de continuité.

## Correction run 71 — secret d'alias — 24 décembre 2026

- [x] Lire le log complet du run 71.
- [x] Identifier l'échec exact : valeur du secret `ANDROID_KEY_ALIAS` différente de l'alias attendu.
- [x] Conserver les quatre contrôles de présence des secrets.
- [x] Nettoyer uniquement les espaces et retours à la ligne accidentels, puis comparer strictement l'alias.
- [ ] Relancer analyse, tous les tests, compilation signée, vérification SHA-1/SHA-256 et publication.

## Correction run 72 — alias Android — 24 décembre 2026

- [x] Lire le log complet du run 72.
- [x] Confirmer que le secret alias est présent mais sa valeur ne correspond pas à l'alias communiqué.
- [x] Garder le contrôle de présence des quatre secrets.
- [x] Utiliser l'alias public confirmé `vpn-ti-mbi-release` comme constante de configuration ; ne pas le traiter comme un mot de passe.
- [ ] Confirmer compilation, lecture des deux empreintes depuis l'APK, puis publication.

## Résultat CI du run 73 — 24 décembre 2026

- [x] Analyse Flutter réussie.
- [x] 13 tests Flutter réussis.
- [x] APK Release signé construit.
- [x] Signature APK cryptographiquement vérifiée.
- [x] SHA-1 et SHA-256 de l'APK conformes au certificat permanent.
- [x] Artefact `vpn-ti-mbi-signed-apk` publié.
- [ ] Installation sur le téléphone du propriétaire.
- [ ] Noter le HWID après première installation signée.
- [ ] Effacer les données et confirmer que le HWID reste identique.
- [ ] Désinstaller/réinstaller exactement le même APK signé et confirmer le HWID identique.
- [ ] Garder ventes, vrais clients et vrais Go désactivés avant validation physique.


## Test physique signé — run 74 — 24 décembre 2026
- [x] Première installation : HWID `TI-30E9-CFEC-D4CB-4FA7`.
- [x] Après effacement des données : même HWID.
- [x] Après désinstallation/réinstallation du même APK : même HWID.
- [x] Après un deuxième effacement des données : même HWID.
- [x] Empreintes SHA-1 et SHA-256 conformes au certificat permanent, confirmation du propriétaire.
- [x] HWID définitif confirmé sur le téléphone de test.

## Tests du parcours client — version 0.9.7+17
- [ ] Règles User avant bienvenue.
- [ ] Quatre écrans, bouton Passer, quatre points et Suivant.
- [ ] HWID visible seulement à partir de l'écran 2, Copier et Partager.
- [ ] Nom obligatoire et code promo facultatif uniquement à l'écran 4 ; aucun e-mail/mot de passe.
- [ ] Écran Activation : attente orange, actif vert et suspendu rouge ; bloc « Si l'activation tarde ».
- [ ] HWID conservé et interface accessible même si Firebase ne répond pas ; délai maximal 15 secondes puis Réessayer.
- [ ] Accueil : gros bouton Connecter désactivé tant que le VPN réel n'existe pas ; serveur Auto ; débit, trafic et durée sans fausses valeurs.
- [ ] Cinq onglets Accueil, Compte, Partage, Logs et Réglages.
- [ ] Profil local conservé après redémarrage.
- [ ] APK signé avec certificat permanent et empreintes exactes.
- [ ] Test physique écran par écran sur le téléphone du propriétaire.


## Diagnostic run 75 et correction — 24 décembre 2026
- [x] Lire le log complet du job 75.
- [x] Identifier l'erreur bloquante : `Undefined name 'AnimatedContainer'` dans `test/widget_test.dart:67:24`.
- [x] Corriger l'import manquant sans retirer l'assertion des quatre points.
- [x] Remplacer l'import Flutter Material déprécié dans le test par `material_ui`.
- [x] Corriger les remarques de style de l'analyseur.
- [x] Augmenter la version APK de `0.9.0+10` à `0.9.7+17`.
- [ ] Confirmer l'analyse, tous les tests, la compilation signée, les empreintes et l'artefact du nouveau run.


## Diagnostic run 76 — bouton Activation et séquence hors ligne
- [x] Analyse Flutter : `No issues found!`.
- [x] Lire le log complet des tests.
- [x] Première erreur : le bouton « Aller à l’accueil » n'était pas construit car placé trop bas dans la liste déroulante.
- [x] Déplacer le bouton principal dans la barre fixe inférieure de l'écran Activation.
- [x] Corriger la séquence du test hors ligne pour contrôler le HWID sur l'écran 2 avant d'avancer à l'écran 3.
- [x] Conserver les assertions et les parcours testés.
- [x] Attribuer une nouvelle version : `0.9.7+17`.
- [ ] Confirmer tous les tests, l'APK signé, les empreintes et l'artefact du nouveau run.


## Diagnostic run 77 — défilement de la carte Débit
- [x] Analyse Flutter : `No issues found!`.
- [x] Lire le log complet du job 77.
- [x] Première erreur : le test cherchait « Indisponible » avant que la carte Débit située plus bas soit construite par la liste déroulante.
- [x] Ajouter le défilement du test jusqu'à la première valeur sans retirer l'assertion.
- [x] Version APK augmentée à `0.9.7+17`.
- [ ] Confirmer tous les tests, compilation signée, empreintes et artefact du prochain run.


## Diagnostic run 78 — correction du sélecteur de défilement
- [x] Analyse Flutter réussie.
- [x] Lire le log complet du job 78.
- [x] Erreur exacte : `Bad state: No element` avec le sélecteur `Scrollable.first`.
- [x] Remplacer ce sélecteur par un glissement direct sur le premier `ListView` de l'accueil.
- [x] Conserver la vérification des valeurs de débit/traffic sans retirer d'assertion.
- [x] Version APK augmentée à `0.9.7+17`.
- [ ] Confirmer tests complets, APK signé, empreintes et artefact du prochain run.


## Diagnostic run 79 — assertion de version
- [x] Analyse Flutter réussie.
- [x] Lire le log complet du job 79.
- [x] Erreur exacte : l'assertion attendait encore `0.9.2+12` dans le tableau de bord.
- [x] Mettre l'assertion à jour sans modifier les contrôles fonctionnels.
- [x] Attribuer une nouvelle version APK `0.9.7+17`.
- [ ] Confirmer tous les tests, compilation signée, empreintes et artefact du prochain run.


## Diagnostic run 80 — libellé complet de version
- [x] Analyse Flutter réussie.
- [x] Lire le log complet du job 80.
- [x] Erreur exacte : le test cherchait `Version 0.9.5+15` alors que l'écran affiche `Version 0.9.5+15 • Phase 1`.
- [x] Ajuster l'assertion pour vérifier la présence du numéro dans le libellé complet.
- [x] Nouvelle version APK : `0.9.7+17`.
- [ ] Confirmer tous les tests, compilation signée, empreintes et artefact du prochain run.


## Résultat CI run 81 — 24 décembre 2026
- [x] Analyse Flutter : `No issues found!`.
- [x] 16 tests passés.
- [x] APK Release construit (50,3 Mo).
- [x] APK signé avec le certificat permanent.
- [x] SHA-1 vérifiée : `26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3`.
- [x] SHA-256 vérifiée : `BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16`.
- [x] Artefact publié : `17753735140`.
- [ ] Test physique écran par écran de la nouvelle version sur le téléphone.


## Validation physique et retouches demandées — 24/12/2026
- [x] Parcours 0.9.7+17 validé sur téléphone : HWID stable, activation En attente correcte, accueil direct après réouverture.
- [x] Session anonyme Firebase confirmée sur le téléphone.
- [x] Corrections de textes client, boutons violets, retrait de Passer, nom obligatoire et compactage codés dans `0.9.8+18`.
- [ ] Analyse Flutter, tests automatisés, APK Release signé et empreintes vérifiées pour `0.9.8+18`.
- [ ] Test physique de `0.9.8+18` après publication.


## Correction du run 83 — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] Cause des tests rouges identifiée : doublon du texte « Connexion protégée » entre le titre de l'étape et la carte.
- [x] Libellé de la carte distingué en « Protection de ta connexion » ; assertion dédiée conservée.
- [ ] Relancer tous les tests, construire l'APK signé et vérifier les empreintes.


## Correction du run 84 — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] 15 tests sur 16 réussis ; le dernier test a laissé le clavier virtuel ouvert avant d'appuyer sur le bouton fixe « Commencer ».
- [x] Le test ferme désormais le clavier avant de vérifier l'activation ; aucune assertion retirée.
- [x] Le bouton Connecter désactivé respecte le violet principal `#6c5ce7` et le texte blanc.
- [ ] Relancer les 16 tests, construire l'APK signé et vérifier les empreintes.


## Correction du run 85 — 24/12/2026
- [x] Cause de l'analyse rouge identifiée : `await` utilisé devant `tester.testTextInput.hide()`, méthode qui renvoie `void`.
- [x] Retrait de `await` uniquement ; le test continue de fermer le clavier et de vérifier le nom obligatoire.
- [ ] Relancer analyse et tests, construire l'APK signé et vérifier les empreintes.


## Maquette Accueil — version 0.9.9+19 — 24/12/2026
- [x] En-tête avec initiale, nom, notification et valeur Go restant unique.
- [x] Ligne d'état En attente et Serveur · Auto.
- [x] Grand contrôle visuel Glisser pour connecter, bloqué tant que le revendeur n'a pas activé le compte.
- [x] Quatre cartes Reçu, Envoyé, Durée et Go restant.
- [x] Valeurs sans données réelles : Indisponible / En attente, sans chiffre inventé.
- [x] Carte Débit avec légendes Reçu/Envoyé et emplacement du graphique ; aucune courbe fictive.
- [x] Carte communauté sans URL Telegram inventée.
- [x] Accès rapide Partager mon HWID, Recharger mes Go (désactivé), Aide.
- [x] Navigation inférieure flottante à cinq onglets, Accueil sélectionné en violet.
- [ ] Analyse Flutter et totalité des tests.
- [ ] APK signé, empreintes vérifiées et artefact publié.
- [ ] Test physique de la nouvelle version.


## Diagnostic run 87 — corrections de tests — 24/12/2026
- [x] Analyse réussie.
- [x] Test de la carte communauté : défilement jusqu'au widget réellement présent plus bas dans la page.
- [x] Test de redémarrage : assertions alignées sur le nouvel Accueil, tout en vérifiant que le profil local reste présent dans Compte.
- [x] Les contrôles fonctionnels restent présents ; aucun test supprimé ou affaibli.
- [ ] Relancer tous les tests, construire l'APK signé et vérifier les empreintes.


## Diagnostic run 88 — carte communauté — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] 15 tests réussis, 1 échec lié au défilement du test.
- [x] Le test déplace maintenant explicitement la liste principale Accueil jusqu'à la zone communauté ; il conserve la vérification de cette carte.
- [x] Le test de redémarrage du profil local passe avec la nouvelle page.
- [ ] Relancer les tests et confirmer l'APK signé.


## Diagnostic run 89 — défilement Accueil — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] Cause identifiée : geste de test dirigé vers la grille imbriquée au lieu du défilement principal.
- [x] Accueil converti en défilement vertical unique ; grille 2x2 conservée.
- [x] Vérification de la carte communauté conservée, sans dépendre d'un geste artificiel.
- [ ] Relancer tous les tests et confirmer l'APK signé.


## Diagnostic run 90 — import inutilisé — 24/12/2026
- [x] Analyse bloquée uniquement par l'import Flutter `ListView` devenu inutilisé dans le test.
- [x] Import nettoyé sans toucher aux tests.
- [ ] Relancer l'ensemble de la chaîne.


## Diagnostic run 91 — libellé du serveur — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] Assertion de test alignée sur le libellé exact « Serveur · Auto » ; aucune assertion retirée.
- [ ] Relancer les tests et la fabrication signée.


## Résultat final Accueil — run 92 — 24/12/2026
- [x] Analyse Flutter : réussie.
- [x] Tests automatiques : 16/16 réussis.
- [x] Parcours d'accueil, nom obligatoire, HWID, activation et navigation cinq onglets conservés et testés.
- [x] Accueil : état En attente, Serveur · Auto, bouton bloqué, cartes Reçu/Envoyé/Durée/Go restant, Débit sans fausses courbes, communauté et accès rapides.
- [x] Sans mesures réelles : Reçu, Envoyé, Durée et Débit affichent Indisponible ; Go restant affiche En attente ; aucune quantité ou courbe fictive.
- [x] APK Release signé construit et certificat permanent vérifié.
- [x] SHA-1 et SHA-256 identiques au certificat permanent, voir docs/07-ETAT-DU-PROJET.md.
- [x] Artefact 17769201201 publié dans le run 92.
- [ ] Test physique de la version 0.9.9+19 sur le téléphone.


## Finition Accueil — version 0.9.10+20 — 24/12/2026
- [x] Cartes compactes et contenu centré.
- [x] Valeurs « Indisponible » plus visibles.
- [x] Aucune mention « Sur En attente » ; le solde reste « En attente » sans total fictif.
- [x] Bouton non actif assombri ; bouton power gris/orange.
- [x] Onglet sélectionné violet plein avec texte et icône blancs.
- [x] Titres en casse normale.
- [x] Icône Telegram vectorielle bleue, sans faux lien.
- [x] Tests ajoutés pour absence de « Sur En attente », absence de « Bientôt », titres et version.
- [ ] Analyse, tests, APK signé et empreintes à confirmer par le run CI.


## Finition complémentaire Accueil — 0.9.11+21
- [x] Vérifier que le badge supérieur affiche « En attente » seul et en orange.
- [x] Vérifier l'absence de « Go restant · En attente ».
- [x] Vérifier que la carte Go restant conserve « En attente » sans chiffre ou pourcentage inventé.
- [x] Vérifier le format compact des quatre cartes, le centrage et la taille de « Indisponible ».
- [x] Vérifier que le menu actif reste violet plein, Telegram bleu, et titres en casse normale.
- [ ] Analyse Flutter, tests complets, APK signé et empreintes à confirmer.
- [ ] Test physique sur téléphone.


## Diagnostic run 94 — analyse bloquée — 24/12/2026
- [x] Erreur identifiée dans le log : paramètre facultatif key inutilisé dans le constructeur privé de la carte métrique.
- [x] Retrait du paramètre non utilisé, sans supprimer ni affaiblir les tests.
- [x] Version conservée à 0.9.11+21.
- [ ] Relancer l'analyse, les tests complets et la fabrication APK signée.


## Livraison et validation CI — run 95 — 24/12/2026
- [x] Analyse Flutter : aucune erreur ni avertissement.
- [x] Tests : 16/16 réussis.
- [x] APK Release signé construit.
- [x] Empreintes SHA-1 et SHA-256 conformes au certificat permanent.
- [x] Artefact publié : 17771266697.
- [x] Correction ciblée de l'erreur run 94 ; aucun test supprimé, désactivé ou affaibli.
- [ ] Test physique sur le téléphone de la version 0.9.11+21.


## Nouvelle maquette Accueil — version 0.9.12+22
- [x] Vérifier la disposition générale selon les captures de référence.
- [x] Vérifier l'état non protégé gris ; aucun faux état protégé.
- [x] Vérifier que le contrôle reste inactif en l'absence de moteur VPN.
- [x] Vérifier l'absence de faux chiffres, de fausses courbes et de faux Go.
- [ ] Analyse Flutter et tous les tests sans suppression ni affaiblissement.
- [ ] Construire l'APK signé et vérifier les empreintes permanentes.
- [ ] Installer sur téléphone et comparer visuellement aux captures.


## Diagnostic run 96 — 24/12/2026
- [x] Échec limité à deux avertissements devenus bloquants : composants internes non utilisés `_ChartLegend` et `_Metric`.
- [x] Retrait des deux déclarations inutilisées ; les tests restent inchangés.
- [ ] Relancer la chaîne complète : analyse, tests, APK signé et empreintes.


## Diagnostic run 97 — 24/12/2026
- [x] Analyse Flutter sans erreur.
- [x] 15 tests réussis, 1 test échoué sur un ancien libellé d'activation retiré du nouveau design.
- [x] Assertion adaptée au nouveau libellé ; vérification positive du nouveau contrôle et négative de l'ancien texte.
- [ ] Relancer l'ensemble des tests et la fabrication APK signée.


## Diagnostic run 98 — 24/12/2026
- [x] Analyse Flutter réussie.
- [x] 15 tests réussis, 1 assertion de texte serveur devenue obsolète.
- [x] Test ajusté pour vérifier exactement « Serveur · Auto ⚡ ».
- [ ] Relancer les 16 tests et la fabrication APK signée.


## Livraison confirmée — run 99 — 24/12/2026
- [x] Analyse Flutter sans erreur.
- [x] Tests : 16/16 réussis.
- [x] APK Release signé construit.
- [x] Empreintes du certificat permanent vérifiées.
- [x] Artefact signé publié : 17786177666.
- [x] Aucun test supprimé, désactivé ou affaibli pendant les corrections.
- [ ] Test physique de la nouvelle maquette sur téléphone.


## Diagnostic run 100 — 24/12/2026
- [x] Analyse bloquée par un champ d'état VPN non utilisé.
- [x] Correction de l'écran pour lire l'état VPN, toujours verrouillé sur déconnecté avant intégration réelle.
- [ ] Relancer tous les contrôles sans retirer ni affaiblir de test.


## Diagnostic run 101 — 24/12/2026
- [x] Analyse : import url_launcher manquant ; anciens éléments _shareHomeHwid et _QuickAction inutilisés.
- [x] Correction des références sans toucher aux autres fonctions de partage ni retirer de tests.
- [ ] Relancer analyse complète et les 16 tests existants.


## Diagnostic run 102 — dépendance Android — 24/12/2026
- [x] Erreur identifiée : url_launcher absent de pubspec.yaml.
- [x] Dépendance ajoutée ; version APK fixée à 0.9.13+23.
- [ ] Vérifier la chaîne complète et les tests existants.


## Diagnostic run 103 — assertions Accueil — 24/12/2026
- [x] 15 tests réussis, 1 ancien test attendait le texte et les actions précédentes.
- [x] Le test vérifie maintenant le nouveau texte, les valeurs zéro, la durée et les cinq raccourcis.
- [ ] Relancer la totalité des tests et la construction signée.


## Diagnostic run 104 — version affichée — 24/12/2026
- [x] 15 tests réussis ; 1 test a repéré la constante de version obsolète dans l'application.
- [x] Constante alignée sur 0.9.13+23.
- [ ] Relancer tous les tests et la compilation signée.


## Parcours User — version 0.9.14+24 — 26/12/2026
- [x] Écrans Bienvenue 1 à 4, activation, Accueil, Compte, Partage, Logs, Réglages, Recharger et Aide présents.
- [x] Vérifier que le nom est obligatoire et que le code promo peut rester vide.
- [x] Vérifier qu'aucun bonus n'est promis.
- [x] Vérifier que l'état En attente ne devient jamais actif automatiquement.
- [x] Vérifier que les actions Partage/Recharger n'effectuent aucune mutation réelle.
- [ ] Ajouter/adapter les tests automatisés de navigation et de textes sans retirer de tests existants.
- [ ] Exécuter analyse et tests complets, puis construire et vérifier l'APK signé.
- [ ] Tester sur téléphone les 14 écrans/parcours.


## Diagnostic run 108 — 26/12/2026
- [x] Analyse Flutter sans erreur.
- [x] Tests ont repéré une assertion de bonus obsolète et la version application déplacée sous la ligne de flottaison.
- [x] Aucun test supprimé ; correction du contenu attendu et ordre des cartes.
- [ ] Rejouer tous les tests et construire l’APK signé.


## Résultat final run 111 — 26/12/2026
- [x] Analyse Flutter sans erreur.
- [x] 16 tests réussis, aucun test supprimé.
- [x] APK Release signé construit et empreintes permanentes conformes.
- [ ] Installer la version 0.9.14+24 sur le téléphone et vérifier les 14 écrans.


## Résultat final run 112 — version 0.9.14+24 — 26/12/2026
- [x] Analyse Flutter : succès.
- [x] Tests Flutter : 16/16 réussis.
- [x] APK Release : succès, 50,6 Mo.
- [x] Empreintes du certificat permanent contrôlées et identiques à celles attendues.
- [x] Artefact signé publié : `17904566453`.
- [ ] Test manuel sur téléphone : vérifier bienvenue, activation, 5 onglets, Recharger et Aide.


## Audit de lancement — 26/12/2026

- [x] État réel distingué entre décrit, codé, construit et testé.
- [x] Run 112 contrôlé : analyse, 16 tests, APK signé et artefact présents.
- [x] Test physique complet des 14 écrans User de la version 0.9.14+24 confirmé par le propriétaire.
- [x] Ajouter et exécuter les tests des règles Firestore : 8/8 réussis. Les tests de transactions backend, anti-doublons réels et permissions serveur restent à faire après construction du backend.
- [ ] Aucun test tunnel VPN réel : le service Android VpnService, le moteur Xray et le VPS ne sont pas encore présents.
- [ ] Aucun test de comptage réel, coupure quota, partage HTTP/SOCKS, panneau Revendeur ou Admin.
- [ ] Ne pas lancer de vente avant réussite des tests de bout en bout définis dans docs/14-AUDIT-TECHNIQUE.md.


## Fondations financières — périmètre et tests préparés

- [x] Modèles typés préparés pour clients, revendeurs, admins, codes, recharges, historique et serveurs dans `lib/domain/ledger/ledger_models.dart`.
- [x] Montants représentés en octets entiers ; aucun calcul de Go décimal.
- [x] Simulateur comptable isolé pour les tests uniquement dans `lib/domain/ledger/ledger_sandbox.dart`. Il n'est connecté ni à Firebase ni à l'application.
- [x] Règles Firestore initiales : lecture du seul document User correspondant à l'UID connecté ; toutes les écritures client et les autres lectures sont refusées par défaut.
- [x] Tests automatisés Dart exécutés : 12 tests de simulation comptable réussis (soldes, codes, stock, annulation 24 h, refus et concurrence).
- [x] Tests des règles Firestore prévus dans l'émulateur pour les lectures croisées et les tentatives de modification de solde, statut et revendeur.
- [x] Workflow 52017956175 terminé avec succès : 29 tests Flutter et 8 tests Firestore Rules réussis.
- [ ] Ces tests ne remplacent pas les transactions Firestore exécutées par un backend de confiance.
- [ ] Aucune recharge réelle, aucun code commercial réel et aucun quota réel n'est activé dans cette étape.


## Résultat du workflow fondations financières — 26/12/2026

- [x] Analyse Dart : succès, aucun problème.
- [x] Suite Flutter : 29 tests réussis, dont 12 tests comptables isolés.
- [x] Suite Firestore Rules Emulator : 8 tests réussis, 0 échec.
- [x] Cas vérifiés : solde avant/après, stock insuffisant, code à usage unique, code annulé, annulation 24 h avec retour de la seule partie non consommée, zéro Go, expiration, blocage client, blocage revendeur, idempotence et concurrence.
- [x] Aucun APK fabriqué ; version inchangée 0.9.14+24.
- [ ] Traduire les mêmes règles en transactions du backend sécurisé et refaire les tests contre un vrai environnement de test avant toute opération réelle.


## Tunnel Android — tests ajoutés

- [ ] Premier glissement : demande officielle d'autorisation Android.
- [ ] Refus : état Erreur, aucun tunnel ouvert.
- [ ] Autorisation acceptée sans profil signé : erreur et message d'attente revendeur.
- [ ] Aucun appel à VpnService.Builder.establish() sans profil vérifié.
- [ ] Aucun faux état Protégé.
- [ ] Reçu, Envoyé, Durée et Débit restent Indisponible sans mesures réelles.
- [ ] Arrêt : état Non connecté.
- [ ] HWID, signature et fondations financières inchangés.
- [ ] Vérifier taille APK, empreintes SHA-1/SHA-256 et artefact après build.


## Correction run 113
- [x] Cause relevée dans les logs : sdkmanager absent du PATH.
- [x] Préparation explicite du SDK Android ajoutée avant l'installation du NDK.
- [ ] Relancer analyse, tests, compilation du moteur et APK signé.


## Correction run 114
- [x] Cause relevée : l'action Android demandait un paquet SDK supprimé nommé tools.
- [x] Le workflow utilise maintenant le sdkmanager déjà installé et son chemin exact.
- [ ] Relancer compilation, analyse, tests et signature APK.


## Diagnostic et correction du run 115 — intégration libXray

- [x] Compilation de libXray pour Android réussie.
- [x] Copie de `libXray.aar` dans le projet Android généré réussie.
- [x] Cause exacte identifiée : absence possible du bloc Gradle `dependencies` dans le modèle Flutter.
- [x] Script corrigé pour créer le bloc si nécessaire, sans changer les tests.
- [ ] Relancer l'analyse Flutter.
- [ ] Exécuter tous les tests Flutter.
- [ ] Construire l'APK signé et vérifier les empreintes du certificat permanent.
- [ ] Vérifier la taille de l'APK et la taille ajoutée par libXray.
- [ ] Installer et tester sur téléphone : autorisation Android, refus, état sans profil, arrêt propre.


## Run 116 — correction de l'analyse Flutter

- [x] Lecture des logs complets du job 160841839373.
- [x] Cause exacte : deux diagnostics dans lib/domain/ledger/ledger_sandbox.dart : directive de bibliothèque manquante et Future retournée sans await dans un bloc try.
- [x] Correction ciblée du fichier ; aucun test supprimé, désactivé ou affaibli.
- [x] Compilation libXray et création de l'AAR déjà réussies dans ce run.
- [ ] Relancer flutter analyze, tous les tests Flutter, APK Release et contrôle de signature.
- [ ] Mesurer la taille réelle de l'APK final et la comparer à l'APK précédent.
- [ ] Tester sur téléphone le service Android sans profil serveur : autorisation, attente d'activation, arrêt et absence de faux état Protégé.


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


## Run 118 — correction du test d'accueil

- [x] Analyse Flutter réussie ; moteur libXray compilé et AAR intégré au projet Android temporaire.
- [x] Cause exacte identifiée : deux attentes incompatibles sur le nombre de widgets « Indisponible » dans test/widget_test.dart.
- [x] Attente contradictoire retirée ; vérification des trois compteurs indisponibles conservée.
- [x] Numéro de version attendu dans les tests aligné sur 0.9.15+25.
- [ ] Relancer toute la suite Flutter.
- [ ] Si tous les tests passent, construire l'APK signé, vérifier SHA-1/SHA-256 et mesurer sa taille.
- [ ] Installer sur téléphone et vérifier autorisation Android, absence de faux état Protégé et arrêt propre.

- Le filtre de déclenchement du workflow Android a été étendu à `test/**` : toute modification d'un test Flutter relance désormais automatiquement la suite complète et le build si les tests passent.


## Run 119 — résultat de fabrication Android

- [x] Analyse Flutter sans erreur.
- [x] 35 tests Flutter réussis.
- [x] Compilation et intégration libXray Android réussies.
- [x] APK Release construit et signé ; empreintes SHA-1/SHA-256 conformes au certificat permanent.
- [x] Version 0.9.15+25 ; APK de 151 038 386 octets.
- [ ] Installer l'APK sur le téléphone et vérifier l'autorisation Android, les états sans profil, l'arrêt propre et l'absence de faux état Protégé.
- [ ] Réduire la taille du téléchargement en préparant des APK adaptés aux architectures Android, puis refaire les tests et la signature.
- [ ] Configurer un VPS et un profil VLESS/REALITY signé avant tout essai de connexion VPN réelle.


## Version 0.9.16+26 — APK par architecture et état d'attente

- [x] Test physique 0.9.15+25 confirmé : HWID stable, attente d'activation, compteurs indisponibles, pas de faux Protégé.
- [x] Sans activation/profil : état attendu Non connecté avec message d'attente.
- [x] Test unitaire : absence d'activation = Non connecté ; erreur technique = Erreur.
- [x] Workflow configuré pour APK séparés par ABI avec arm64-v8a obligatoire.
- [x] Vérification de la signature permanente pour chaque APK produit.
- [ ] Confirmer les architectures réellement produites et mesurer la taille exacte de chaque APK.
- [ ] Confirmer les tests Flutter complets.
- [ ] Installer le nouvel APK arm64-v8a et vérifier HWID, attente, état Non connecté et compteurs Indisponible.
- [ ] Vérifier mise à jour par-dessus 0.9.15+25.


## Vérification glisser et backend — 27/12/2026
- [ ] Test interface glisser → réponse Android sans activation → Non connecté, sans Erreur/Protégé.
- [ ] Vérifier refus d'autorisation VPN = Non connecté et panne technique = Erreur.
- [ ] Exécuter les transactions backend dans l'émulateur Firestore local.
- [ ] Vérifier APK arm64-v8a seul, taille exacte, SHA-1/SHA-256 et artefact après build vert.
- [ ] Installer 0.9.17+27 sur téléphone et confirmer l'état après glissement.


## Contrôle obligatoire des APK avant livraison — 27/12/2026
- [x] Comparaison réelle des APK 0.9.16 et 0.9.17 : versionCode 2026 contre 27.
- [x] Version de remplacement fixée à 0.9.18+2027 pour empêcher un downgrade.
- [x] Filtrage Gradle natif arm64-v8a uniquement, y compris les bibliothèques contenues dans libXray.aar.
- [x] minSdk 24 et targetSdk 36 conservés.
- [x] Le workflow refuse tout APK supérieur à 70 000 000 octets.
- [x] Le workflow vérifie package, versionCode, versionName, minSdk, targetSdk, architecture native unique, bibliothèques obligatoires, absence de symboles séparés et alignement zipalign.
- [ ] Le build 0.9.18+2027 doit réussir tous ces contrôles avant publication.
- [ ] Installation de mise à jour sur téléphone réel sans désinstaller 0.9.16.


## Correction du build 0.9.18 après échec
- [x] Échec 52101455507 diagnostiqué : AAR Xray produit en cible générique Android multi-ABI.
- [x] Le workflow modifie la commande gomobile en cible android/arm64 uniquement.
- [x] Vérification stricte des ABI à l'intérieur de libXray.aar.
- [x] Vérification stricte des ABI à l'intérieur de l'APK avant taille et publication.
- [ ] Build vert requis avant toute livraison.


## ABI Gradle : correction après run 52107457298
- [x] Diagnostic : bloc ndk/abiFilters préexistant non remplacé.
- [x] Configuration Android met désormais à jour le bloc existant au lieu de simplement vérifier sa présence.
- [x] Vérification que le bloc Gradle ne contient plus armeabi-v7a ni x86_64.
- [ ] Nouveau build doit prouver que l'APK ne contient que arm64-v8a.


## Résilience téléchargements Gradle
- [x] Réessayer jusqu'à 4 fois l'assemblage APK en cas d'erreur réseau temporaire.
- [x] Attentes croissantes entre tentatives (30, 60, 90 secondes).
- [x] Publication bloquée si toutes les tentatives échouent.
- [x] Les contrôles ABI, versionCode, taille, alignement et signature restent obligatoires.


## Run 130 — correction de la sélection APK arm64 — 27/12/2026
- [x] Diagnostic basé sur le log complet : APK universel contenant trois ABI malgré --target-platform android-arm64.
- [x] Le workflow utilise maintenant --split-per-abi et sélectionne explicitement app-arm64-v8a-release.apk.
- [x] Si le fichier séparé arm64 n'existe pas, le workflow s'arrête sans publier.
- [x] Les contrôles ABI exactes, taille maximale, package, version, SDK, bibliothèques natives, zipalign et certificat restent actifs.
- [ ] Confirmer par un nouveau build que l'APK séparé contient uniquement arm64-v8a.
- [ ] Confirmer taille, SHA-1, SHA-256, nombre de tests et artefact avant livraison.
- [ ] Installer sur le téléphone par-dessus 0.9.16 sans désinstaller.


## Run 131 — diagnostic et correction du conflit ABI — 27/12/2026
- [x] Log complet consulté : erreur Gradle explicite de conflit entre ndk abiFilters et splits abi filters.
- [x] Ne pas répéter les tentatives en cas d'erreur de configuration déterministe.
- [x] Script configure_android_firebase.py modifié pour retirer le bloc ndk et refuser tout abiFilters restant.
- [x] --split-per-abi reste la méthode de génération ; AAR Xray reste arm64 uniquement ; contrôle APK reste strict.
- [ ] Confirmer build vert, taille, empreintes, nombre exact de tests et artefact.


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


## Contrôle APK arm64 — version 0.9.18

- Version de base Flutter : `0.9.18+2027` dans `pubspec.yaml`.
- Avec la compilation séparée `--split-per-abi`, l'APK arm64 produit porte le versionCode Android effectif `4027`. Le contrôle CI doit vérifier ce numéro effectif, tout en conservant versionName `0.9.18`.
- Contrôles obligatoires inchangés : package exact, minSdk 24, targetSdk 36, arm64-v8a seul, taille maximale 70 000 000 octets, alignement, signature et empreintes du certificat permanent.
- Le run 136 a révélé ce décalage dans les métadonnées ; correction du numéro attendu dans le workflow. Les tests ne sont ni supprimés ni affaiblis.


## Vérification taille APK — seuil 50 Mo

- Cible : un seul APK arm64-v8a, compilé avec `--split-per-abi --target-platform android-arm64`.
- Optimisation Flutter : `--obfuscate --split-debug-info`; les symboles sont conservés séparément dans un artefact de diagnostic, pas intégrés à l'APK.
- Xray/libXray est conservé et doit toujours être présent dans `lib/arm64-v8a/libgojni.so`.
- Seuil obligatoire : 50 000 000 octets. Dépassement = échec du workflow et aucun APK livré.
- Les empreintes de signature doivent correspondre au certificat permanent déjà enregistré. Ne jamais installer un build non vérifié.


## Préparation VPS — tests gratuits en simulation

- [x] Contrôle de syntaxe Bash des scripts ops/vps.
- [x] Contrôle de présence des fichiers nécessaires.
- [x] Contrôle statique de l'absence de marqueurs de clés privées dans le dépôt.
- [ ] Installation réelle sur Ubuntu 24.04 après location du VPS.
- [ ] Test du démarrage/redémarrage systemd du backend et de Xray sur le serveur.
- [ ] Test réel de la connexion Firebase Admin avec secret local au serveur.
- [ ] Test des statistiques Xray, débits Firestore transactionnels et coupure quota/expiration.
- [ ] Test signature du profil serveur et vérification Android.
- [ ] Test de sauvegarde chiffrée et restauration complète.
- [ ] Test alertes de panne sur Telegram configuré directement sur le serveur.


## Résultat de taille APK — run 138

- [x] APK arm64-v8a inférieur ou égal à 50 000 000 octets : 49 708 043.
- [x] Xray/libgojni présent ; AAR libXray conservé.
- [x] 32 tests Flutter passés.
- [x] Métadonnées Android, zipalign, signature et empreintes vérifiés.
- [ ] Installation et test physique de la version 0.9.18 par le propriétaire.


## Contrôle version APK / écran

- [x] Cause du décalage identifiée : constante Flutter en dur et Gradle version forcée séparément.
- [x] Source unique prévue dans pubspec.yaml : 0.9.18+28.
- [x] Test écran Compte/Réglages prévu sur la valeur retournée par Android PackageManager.
- [x] Workflow compare versionName et versionCode du APK aux champs pubspec et refuse une constante de version dans lib/main.dart.
- [ ] Build arm64 0.9.18+28 réussi, APK ≤ 50 000 000 octets, Xray et empreintes confirmés.
- [ ] Installation physique et vérification Compte par le propriétaire.


## Règle définitive de version automatique — 28/12/2026

- `pubspec.yaml` : version de base seule, actuellement `0.9.18`.
- GitHub Actions fournit le numéro du build N.
- Android versionName : `0.9.18+N`.
- Android versionCode : `4000+N`, avec blocage obligatoire si le résultat est inférieur ou égal à 4027.
- La compilation reçoit explicitement `--build-name` et `--build-number`. Gradle reprend ces valeurs sans ajouter de suffixe.
- L'écran affiche la valeur réelle de PackageManager via le canal natif.
- Le test Flutter utilise une valeur fictive de canal uniquement pour vérifier l'affichage ; la valeur réelle vient toujours de l'APK.
- Dépôt public conservé volontairement pour les builds gratuits, selon décision du propriétaire.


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


## Plan de test ajouté — signature et comptage

- [ ] Signature Ed25519 : profil intact accepté par la vérification.
- [ ] Signature Ed25519 : toute modification du profil est refusée.
- [ ] Profil expiré ou dates incohérentes : refusé.
- [ ] Configuration indisponible, compte sans quota, expiré ou non activé : aucune configuration délivrée.
- [ ] Compteurs cumulés : seule la différence entre deux lectures est débitée.
- [ ] Même identifiant d'événement envoyé deux fois : un seul débit.
- [ ] Compteur qui recule dans la même session : refus et alerte, pas de calcul négatif.
- [ ] Nouvelle session Xray : compteur de session repart de zéro sans effacer le cumul User.
- [ ] Quota atteint : solde jamais négatif et `vpn_access.allowed=false`.
- [ ] Expiration atteinte : `vpn_access.allowed=false`, même sans nouveau trafic.
- [ ] Consommation répartie sur les recharges actives anciennes en premier ; annulation 24 h ne restitue jamais la part consommée.
- [ ] Vérifier ensuite sur VPS que l'agent lit les compteurs Xray authentiques et applique réellement la coupure.

Le code actuel couvre la signature côté backend et l'enregistrement transactionnel des instantanés reçus. La vérification Android, le lecteur de statistiques Xray et la coupure effective par l'agent serveur restent des étapes obligatoires avant production.


## Contrôles ajoutés — 29 décembre 2026

1. Vérification Ed25519 Flutter : signature valide acceptée.
2. Configuration modifiée refusée.
3. Configuration expirée refusée.
4. Mauvaise clé publique refusée.
5. Identifiant de clé incorrect refusé.
6. HWID ou UID différent refusé.
7. Clé publique de production absente : connexion refusée, état Non connecté.
8. Agent Xray : analyse des compteurs par client, événement stable et idempotent.
9. Agent Xray : quota nul => commande de retrait client simulée.
10. Agent Xray : expiration sans nouveau trafic => retrait simulé.
11. Agent Xray : compteurs négatifs refusés.
12. Aucun contrôle réel avant essai sur VPS.


## 29/12/2026 — Résultats des tests

| Contrôle | Réussi | Échec |
|---|---:|---:|
| Tests Flutter | 40 | 0 |
| Backend Node.js | 20 | 0 |
| Règles Firestore | 8 | 0 |
| Agent Xray en simulation | 6 | 0 |

Tests de signature Android inclus : profil valide accepté ; profil modifié, expiré, mauvaise clé, mauvais identifiant de clé, mauvais UID/HWID et clé publique absente refusés.


## Test physique du build 151 — 29/12/2026

- [x] Installer le build 151 sans désinstaller l'application précédente.
- [x] Vérifier la version affichée : \`0.9.18+151\`.
- [x] Vérifier que le HWID reste inchangé.
- [x] Vérifier l'état « Non connecté » en l'absence de tunnel réel.
- [x] Confirmer le résultat avec le propriétaire : RÉUSSI.

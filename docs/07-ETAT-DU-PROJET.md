# État du projet VPN TI MBI

**Dernière mise à jour : 21 décembre 2026**

## FAIT
- Les cinq écrans User restent présents : Accueil, Compte, Partage, Logs et Réglages.
- L'application affiche maintenant les règles User au premier lancement. Sans appuyer sur « J’accepte », l'espace client reste inaccessible.
- L'acceptation User est mémorisée localement sur le téléphone avec SharedPreferences.
- Un espace Revendeur de démonstration affiche ses propres règles avant l'accès. L'acceptation est également mémorisée localement.
- Les règles Revendeur affichent la vente privée seulement, l'interdiction de publicité publique, de publication boostée, de noms d'opérateurs et des mots « illimité », « gratuit », « faille ».
- Un sélecteur permet de passer entre les espaces User, Revendeur et Admin pour tester la maquette.
- Le panneau Admin de démonstration contient une liste de clients avec leur Revendeur créateur (ou « Créé par Admin »).
- L'Admin possède un onglet « Alertes du Gardien » avec quatre exemples : compte suspect Torrent, compte ralenti, compte suspendu et Revendeur sanctionné avec stock gelé.
- Le thème sombre bleu nuit et les cartes arrondies sont conservés.
- Les exemples Revendeur/Admin sont des données fictives et sont clairement présentés comme une maquette.
- Aucun secret n'a été ajouté au dépôt.

## EN COURS
- Vérification automatique Flutter (analyse, tests et fabrication de l'APK) par GitHub Actions pour la version 0.4.0+4.

## RESTE À FAIRE
- Installer le nouvel APK et tester les écrans sur téléphone.
- Relier l'acceptation des règles à Firebase pour qu'elle soit enregistrée sur le compte et non seulement sur ce téléphone.
- Construire les vrais panneaux Revendeur/Admin et relier les alertes aux données réelles du Gardien.
- Développer les protections Xray, le filtrage Torrent et les suspensions réelles sur VPS après validation des coûts.
- Aucun VPS ni service payant ne doit être acheté sans accord explicite.

## Limites importantes
- L'acceptation actuelle est locale à l'application et au téléphone. Elle ne constitue pas une preuve serveur.
- Le tableau clients, les Revendeurs et les alertes du Gardien sont des exemples fictifs.
- Aucun blocage Torrent, ralentissement, suspension ou gel de stock réel n'est exécuté.
- Le VPN, Firebase et les transactions de Go ne sont pas connectés.
- Les règles de remboursement devront être conformes au droit applicable.

## Fichiers principaux
- `lib/main.dart` : écrans User, règles, sélection des rôles, maquette Revendeur et panneau Admin.
- `test/widget_test.dart` : tests de l'acceptation, des cinq onglets et des vues Revendeur/Admin.
- `pubspec.yaml` : dépendance SharedPreferences pour mémoriser l'acceptation sur le téléphone.
- `.github/workflows/android-apk.yml` : analyse, tests et fabrication de l'APK Android.

## Résultats
- Ancienne APK 0.4.0+4 : compilation et tests GitHub Actions réussis.
- Nouvelle version avec règles et Gardien : en attente du résultat GitHub Actions.
- Test sur téléphone de la nouvelle version : à faire.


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


## Transition vers la Phase 1 réelle — décision validée le 21 décembre 2026

Le propriétaire a validé l'architecture HWID et le démarrage Firebase sur Spark sans carte bancaire. Cette validation ne signifie pas que Firebase est créé, connecté ou que les fonctions sont déjà réelles. Le dépôt contient toujours la maquette Flutter.

### Architecture validée
- User : HWID aléatoire stable, Firebase Authentication anonyme, clé privée de preuve dans Android Keystore ; accueil en quatre étapes.
- Revendeur/Admin : e-mail + mot de passe Firebase Authentication au départ.
- TOTP/Google Authenticator obligatoire avant vrais stocks d'argent et lancement commercial ; non implémenté maintenant.
- App Check / Play Integrity préparé sans enforcement jusqu'aux essais de l'APK distribué hors Play Store.
- Firestore Production, région souhaitée europe-west1 si proposée.
- Android applicationId vérifié : com.vpntimbi.vpn_ti_mbi.

### Limite Spark
- Authentification anonyme et e-mail/mot de passe disponibles sans Blaze.
- Firestore disponible dans les quotas gratuits ; règles de sécurité possibles.
- Cloud Functions non déployables sur Spark ; nécessite Blaze.
- Aucun mouvement réel de stock ou quota sans Cloud Functions ou backend privé équivalent. Aucune carte à fournir maintenant.

### État honnête au début de Phase 1
- FAIT : architecture HWID validée ; nom de paquet vérifié ; règles de travail conservées.
- EN COURS : création du projet Firebase par le propriétaire ; préparation de la Phase 1.
- PAS ENCORE RÉEL : code Flutter toujours maquette ; Firebase non connecté ; aucun compte ou document Firestore réel ; aucun panneau connecté ; aucune opération de stock ; aucune preuve cryptographique serveur ; App Check non bloquant/non validé.
- HORS PHASE 1 : tunnel Xray/VLESS/REALITY, configuration signée, comptage octets, coupure automatique, partage HTTP/SOCKS et Gardien anti-Torrent.

La Phase 1 sera terminée uniquement après implémentation, tests automatisés, connexion à un vrai projet Firebase et essais sur le téléphone.

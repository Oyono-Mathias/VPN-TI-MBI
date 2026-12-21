# Plan de construction et tests obligatoires

**Dernière mise à jour : 21 décembre 2026**

## 1. Maquette User, Revendeur et Admin

- [x] Conserver les cinq onglets User : Accueil, Compte, Partage, Logs, Réglages.
- [x] Afficher les règles User au premier lancement.
- [x] Bloquer l'accès User tant que « J’accepte » n'a pas été appuyé.
- [x] Mémoriser localement l'acceptation User.
- [x] Afficher les règles Revendeur avant l'accès au panneau de démonstration.
- [x] Mémoriser localement l'acceptation Revendeur.
- [x] Afficher les interdictions Revendeur : annonces publiques, boost, noms des opérateurs, « illimité », « gratuit », « faille » ; vente privée uniquement.
- [x] Ajouter le sélecteur des espaces User, Revendeur et Admin.
- [x] Ajouter une liste Admin avec l'origine du client et le Revendeur créateur.
- [x] Ajouter les quatre exemples d'alertes du Gardien.
- [x] Conserver le design sombre bleu nuit et mobile-first.
- [ ] Vérifier `flutter analyze` dans GitHub Actions.
- [ ] Vérifier `flutter test` dans GitHub Actions.
- [ ] Construire et publier le nouvel APK.
- [ ] Installer le nouvel APK sur Android et tester les trois espaces.

## 2. Tests sur téléphone à effectuer

- [ ] Au premier lancement, seul l'écran Règles User apparaît avant l'espace client.
- [ ] Sans accepter, impossible d'ouvrir Accueil ou les autres fonctions User.
- [ ] Après acceptation, les cinq onglets User fonctionnent.
- [ ] Fermer et rouvrir l'application : l'acceptation locale est conservée.
- [ ] Depuis Réglages, choisir Revendeur : ses règles apparaissent avant son panneau.
- [ ] Sans accepter, le panneau Revendeur reste inaccessible.
- [ ] Après acceptation, le panneau Revendeur de démonstration s'affiche.
- [ ] Dans Admin > Clients, chaque ligne indique le créateur.
- [ ] Dans Admin > Alertes du Gardien, les quatre exemples s'affichent.
- [ ] Vérifier l'affichage sur petit écran Android et le défilement.

## 3. Limites de la maquette

Les acceptations sont enregistrées uniquement sur le téléphone avec SharedPreferences. Les clients, revendeurs et alertes sont fictifs. Les règles ne sont pas encore enregistrées dans Firestore et les alertes ne viennent pas du Gardien réel. Aucun blocage Torrent, ralentissement, suspension ou gel de stock réel n'est effectué.

## 4. Tests métier et sécurité avant production

- [ ] BitTorrent de test bloqué côté serveur et trafic normal fonctionnel.
- [ ] Liste trackers actualisée, vérifiée et retour arrière fonctionnel.
- [ ] Gardien : observation, ralentissement, suspension et alerte Admin.
- [ ] Quota nul, compte expiré ou bloqué : VPN réellement coupé.
- [ ] Transactions Firestore pour toutes les opérations de Go et de stock.
- [ ] Règles Firestore strictes et tests d'accès entre comptes.
- [ ] Acceptations des règles stockées côté serveur avec version, compte et date.
- [ ] Origine du client conservée dans le backend.
- [ ] Sanctions Revendeur historisées ; stock gelé sans suppression du solde.
- [ ] Aucun secret dans GitHub ou dans l'application.


## Dernière vérification automatisée
- Le run GitHub Actions n° 38 a échoué pendant les tests Flutter : l'écran des règles n'était pas encore affiché lorsque le test cherchait le bouton « J’accepte ».
- Correction des tests : attente du chargement asynchrone de SharedPreferences avant les vérifications.
- Nouveau lancement automatique après le commit de correction. APK non disponible tant que les tests et la compilation ne réussissent pas.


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


## 5. Phase 1 réelle — ordre et tests obligatoires

### Préparation Firebase sur Spark
- [ ] Créer le projet Firebase sans carte bancaire.
- [ ] Enregistrer Android avec le nom de paquet exact com.vpntimbi.vpn_ti_mbi.
- [ ] Choisir Firestore Production et europe-west1 si proposé.
- [ ] Activer Authentication anonyme pour User et e-mail/mot de passe pour Revendeur/Admin.
- [ ] Ajouter la configuration Firebase sans publier de clé privée ni de secret serveur.

### User / HWID
- [ ] Générer un HWID aléatoire fort une fois par installation ; vérifier sa stabilité après redémarrage.
- [ ] Tester Copier et Partager.
- [ ] Créer la clé Android Keystore et vérifier que la clé privée n'est pas exportable.
- [ ] Associer Firebase Auth anonyme, HWID et clé publique via backend de confiance.
- [ ] Tester l'accueil quatre étapes, nom et code promo facultatif.
- [ ] Tester perte de données/réinstallation et transfert Admin ; aucun compte doublé.

### Revendeur / Admin
- [ ] Connexion e-mail/mot de passe.
- [ ] Rôle attribué uniquement côté serveur, pas par auto-inscription.
- [ ] Vérifier que Revendeur A ne lit pas les clients de B et que User ne lit pas les autres.
- [ ] Préparer TOTP ; activation obligatoire avant stock d'argent et lancement commercial.

### Stock et anti-double attribution
- [ ] Refuser écritures directes User/Revendeur sur quota, stock, statut et historique.
- [ ] Réserver HWID dans une transaction backend.
- [ ] Deux Revendeurs chargent le même HWID simultanément : une seule demande réussit.
- [ ] Répéter une requête : aucune double attribution/déduction.
- [ ] Tester stock insuffisant, Revendeur gelé et suspendu.

### Limites Spark
- [ ] Tester Auth, Firestore et règles dans les quotas gratuits.
- [ ] Ne pas déployer Cloud Functions ni activer Blaze sans prix et accord.
- [ ] Sans backend de confiance, bloquer les opérations financières ; aucune simulation présentée comme réelle.

### App Check
- [ ] Préparer App Check / Play Integrity sans enforcement.
- [ ] Tester APK hors Play Store sur téléphone réel.
- [ ] Activer enforcement uniquement après résultat concluant et accord.

### Hors Phase 1
- [ ] Tunnel Xray/VLESS/REALITY réel.
- [ ] Configuration serveur signée et vérification côté application.
- [ ] Comptage trafic réel et coupure à quota nul.
- [ ] Partage HTTP 44355 / SOCKS 10808.
- [ ] Gardien anti-Torrent opérationnel.

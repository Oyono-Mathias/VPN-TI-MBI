# Audit technique complet — VPN TI MBI

**Date : 26 décembre 2026**  
**Version auditée : 0.9.14+24**  
**Branche : main**  
**Dernier commit documentaire avant cet audit : ef3b6fe37434f353f47659aa81b0cf604d8fddb3**

> Cet audit décrit l'état réellement observé dans le dépôt et les validations connues. « Prévu » ne signifie pas « codé ». « Build vert » ne signifie pas « testé sur téléphone » ni « prêt à vendre ».

## 1. Conclusion et avancement

Estimation prudente vers un lancement commercial réel : **environ 20 %**.

Cette estimation n'est pas une mesure automatique. La base Android, le HWID, Firebase au démarrage, le parcours User et la signature sont bien avancés. Les fonctions qui font réellement le service commercial restent à construire : tunnel VPN, serveur, configuration signée, activation, comptabilité des Go, panneaux Revendeur/Admin, partage et sécurité de production.

### État de livraison

- Version pubspec.yaml : 0.9.14+24.
- Dernier run Android : run 112, ID 51927422541, terminé avec succès le 26/12/2026.
- Commit construit : fe576fa5e48b2d56d68564623f9c198d2a0ec5de.
- Analyse Flutter : réussie.
- Tests Flutter : 16 réussis.
- APK Release : construit, environ 50,6 Mo.
- Signature : vérifiée dans le workflow par comparaison SHA-1 et SHA-256 avec le certificat permanent.
- Artefact : vpn-ti-mbi-signed-apk, ID 17904566453, archive 24 208 142 octets, expiration 02/01/2027.
- Dernier commit documentaire avant audit : ef3b6fe37434f353f47659aa81b0cf604d8fddb3.

Liens :
- Run 112 : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51927422541
- Artefact : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51927422541/artifacts/17904566453

## 2. Fait, codé et testé

### Validé physiquement sur téléphone lors des versions précédentes

- Lecture du HWID Android basé sur Settings.Secure.ANDROID_ID puis SHA-256.
- Stabilité du HWID sur le même téléphone et profil Android après effacement des données et réinstallation du même APK signé : le propriétaire a confirmé TI-30E9-CFEC-D4CB-4FA7 lors du test du run 74.
- Firebase Authentication anonyme : session ouverte sur le téléphone lors du test antérieur.
- Parcours client 0.9.7+17 : HWID, activation En attente et retour direct à l'accueil après réouverture.
- Certificat permanent : empreintes SHA-1 et SHA-256 vérifiées sur l'APK et confirmées par le propriétaire sur son téléphone.

### Présent dans le code actuel

- Application Flutter et démarrage Firebase Authentication anonyme.
- Lecture native du HWID dans MainActivity.kt.
- Écrans User : bienvenue 1 à 4, activation, accueil, compte, partage, logs, réglages, recharger et aide ; plusieurs états visuels de l'accueil.
- Partage du HWID et navigation vers les pages.
- Écrans Partage et Recharger informatifs uniquement ; aucun mouvement de Go ni paiement réel.
- Workflow GitHub Actions : analyse, tests, APK Release, signature et vérification des empreintes.

### Build vert, mais test physique de la version actuelle à faire

Les 14 écrans User de 0.9.14+24 doivent encore être parcourus sur le téléphone. Le run 112 prouve la compilation, les 16 tests automatisés et la signature, pas le contrôle visuel et tactile de chaque écran sur l'appareil.

## 3. Fonctions non réalisées

Les éléments suivants sont **non réalisés dans le code observé** et ne doivent pas être présentés comme opérationnels :

1. Service Android VpnService et moteur Xray intégré à l'application.
2. Connexion réelle VLESS/REALITY à un serveur.
3. Réception d'une configuration individuelle signée et vérification cryptographique par l'application.
4. Association serveur du HWID, preuve cryptographique de possession et réservation anti-double chargement.
5. Backend transactionnel pour activation, stock, recharge, codes, transferts, annulations et historiques.
6. Comptage réel des octets par utilisateur, synchronisation et coupure à quota nul ou expiration.
7. Panneau web Revendeur React/Vite.
8. Panneau web Admin React/Vite.
9. Proxy de partage HTTP 44355 et SOCKS 10808 ; compatibilité hotspot et SOCKS5 UDP.
10. Gardien anti-Torrent et supervision serveur opérationnels.
11. Règles Firestore de production et tests de sécurité. Aucun fichier firestore.rules n'a été trouvé à la racine du dépôt.
12. Tests de charge, sauvegarde/restauration, supervision, alertes et procédure d'incident.

## 4. Architecture et blocage financier

Le projet Firebase documenté est sur Spark. Authentication et Firestore peuvent fonctionner dans les limites gratuites. Cloud Functions Firebase ne se déploie pas sur Spark : il faut passer à Blaze avec facturation, ou développer un backend privé équivalent sur le VPS.

Les opérations financières restent interdites tant qu'un backend de confiance n'est pas déployé et testé. Ne jamais remplacer les transactions backend par des écritures directes depuis l'application.

Le dépôt observé contient actuellement :
- Flutter/Dart, un fichier principal lib/main.dart, services de démarrage et HWID, tests Flutter.
- Un fichier Kotlin MainActivity.kt qui expose la lecture HWID.
- Un workflow Android.
- Des documents de spécification.

Le dépôt observé ne contient pas actuellement de dossier Functions/Cloud Functions, de projet web React/Vite, de règles Firestore, de service Android VPN ni de code serveur Xray.

## 5. Ce qui peut avancer sans louer de VPS

Ordre recommandé :
1. Test physique des 14 écrans 0.9.14+24.
2. Réorganisation progressive du code Flutter, sans modifier le comportement validé.
3. Définition finale des champs Firestore et création des modèles de données.
4. Écriture et tests locaux des règles Firestore, avec refus par défaut des écritures financières côté client.
5. Tests automatisés des règles de comptabilité en octets : allocation, gel, distribution, code unique, annulation 24 h et part consommée.
6. Préparation des contrats d'API et des modèles d'échange entre application, backend et serveur.
7. Préparation des écrans web de démonstration, clairement étiquetés comme tels, sans action financière réelle.
8. Préparation de la structure Android VpnService et des tests de cycle de vie, sans déclarer de connexion VPN réelle.

Ces tâches ne nécessitent pas l'achat immédiat d'un VPS. Les quotas Firebase gratuits et les limites des émulateurs restent applicables.

## 6. Moment où le VPS devient obligatoire

On peut préparer et tester du code sans serveur loué. Le premier test de bout en bout d'une vraie connexion Internet par Xray/VLESS/REALITY exige un VPS public : il faut installer Xray, ouvrir et sécuriser le port VPN, générer une configuration, connecter un téléphone depuis un réseau mobile et mesurer le trafic réel.

Pour le backend financier, deux voies sont possibles :
- Cloud Functions Firebase : passage à Blaze et coûts à surveiller.
- Backend privé sur VPS : coût mensuel du serveur et responsabilité de maintenance.

Le VPS VPN est nécessaire dans les deux cas pour fournir le tunnel réel.

### Base matérielle de départ déjà documentée

L'offre de référence choisie dans le projet est OVH France VPS-2 :
- France, pas États-Unis.
- 4 vCores, 8 Go RAM, 75 Go NVMe.
- Réseau annoncé jusqu'à 1 Gbit/s et trafic annoncé illimité selon l'offre à revérifier.
- Prix historique documenté : 8,65 € TTC/mois, environ 5 675 FCFA ; prix à revérifier avant achat.
- Ubuntu LTS à installer.

Le débit annoncé est une capacité réseau maximale, pas une garantie de débit par client ni une preuve que le serveur supportera un nombre donné d'utilisateurs. Le nombre de clients simultanés doit être mesuré en test. Vérifier les conditions de trafic, les frais, le moyen de paiement et l'éventuelle vérification d'identité avant tout achat.

Services prévus sur l'infrastructure :
- Xray avec VLESS/REALITY.
- Agent local de lecture des compteurs et de gestion des clients Xray.
- Backend HTTPS authentifié ou Cloud Functions pour les décisions sensibles.
- Pare-feu, mises à jour de sécurité, supervision, journaux et sauvegardes.
- Aucun port de gestion Xray ouvert librement sur Internet.

## 7. Risques et points fragiles

### Visibilité du dépôt GitHub — choix volontaire du propriétaire

Le dépôt est public volontairement pour conserver les builds GitHub Actions gratuits. Le propriétaire prévoit de le rendre privé avant l'ajout du code serveur sensible. Ce choix n'est pas un blocage urgent. Pendant cette période, aucun secret serveur, mot de passe, clé privée, compte de service ou jeton ne doit être ajouté au dépôt.

### Configuration Firebase

Le fichier firebase/google-services.json est présent dans le dépôt public. Il contient l'identifiant du projet, l'identifiant de l'application et une clé API Firebase de client. Cette clé n'est pas un mot de passe serveur et sa présence dans une application Android est habituelle. Cependant, le dépôt public expose ces informations et il faut :
- restreindre la clé API aux applications Android et aux API strictement nécessaires dans Google Cloud ;
- vérifier les règles Firestore avant toute donnée réelle ;
- activer App Check progressivement après tests ;
- surveiller les usages et la facturation ;
- ne jamais ajouter de clé de compte de service, clé privée ou mot de passe dans le dépôt.

Aucun compte de service ni certificat JKS n'a été vu dans l'arborescence actuelle inspectée. Cet examen de l'état actuel ne garantit pas qu'aucun secret n'a jamais été committé dans l'historique Git : une vérification dédiée de l'historique est nécessaire.

### Taille APK

L'APK Release annoncé est d'environ 50,6 Mo. C'est relativement volumineux, mais pas un blocage de fonctionnement. Il faudra surveiller l'augmentation quand le moteur VPN natif sera ajouté et envisager de réduire la taille seulement après avoir mesuré le besoin.

### HWID et documentation contradictoire

Le code actuel calcule le HWID à partir de ANDROID_ID et SHA-256. Certains anciens passages de README et d'architecture décrivent encore un HWID aléatoire. La documentation doit être harmonisée avec le code validé. Le HWID dépend du contexte Android, du profil et de la signature ; ce n'est pas un identifiant matériel universel et inchangeable.

### Autres risques

- Le fichier lib/main.dart est très grand et concentre encore beaucoup d'écrans : risque de régression lors des évolutions.
- Le bouton « Protégé » et les mesures de trafic ne doivent jamais être activés par une simple animation ou une valeur locale.
- Une coupure de quota à intervalle de synchronisation peut entraîner un petit dépassement ; il faut mesurer et limiter ce dépassement.
- Le partage hotspot Android est particulièrement délicat.
- La signature dépend de la conservation du certificat et de ses sauvegardes. Une perte de la clé de signature peut empêcher les mises à jour par-dessus l'application installée.
- La capacité réelle du VPS et la qualité du réseau vers le Cameroun et la Centrafrique ne sont pas encore mesurées.

## 8. Plan de finalisation jusqu'au premier client payant

1. **Sécuriser le dépôt** — Propriétaire : rendre le dépôt privé et vérifier les accès. Développeur : contrôler ensuite les réglages et l'historique des fichiers. Aucun code VPN avant cette protection.
2. **Valider la version User actuelle** — Propriétaire : installer 0.9.14+24 et parcourir les 14 écrans. Développeur : corriger uniquement les problèmes reproduits et documenter.
3. **Verrouiller les règles de données** — Développeur : modèles Firestore, règles de sécurité, tests automatisés et tests de refus. Propriétaire : valider les champs et les règles métier.
4. **Préparer le backend sécurisé** — Décision propriétaire : Blaze ou backend privé sur VPS après présentation du coût. Développeur : authentification, rôles, transactions, journal comptable et tests anti-doublons.
5. **Acheter et préparer le premier VPS** — Propriétaire : approuver le fournisseur, le prix et payer lui-même. Développeur : installer Ubuntu, pare-feu, mises à jour, Xray et supervision.
6. **Construire le tunnel Android** — Développeur : VpnService, moteur Xray, configuration signée, démarrage/arrêt, reconnexion et protection des secrets. Propriétaire : tester sur téléphone et réseaux mobile/Wi-Fi.
7. **Construire la comptabilité réelle des Go** — Développeur : activation HWID, stock, codes, recharges, transferts, annulation 24 h, consommation et coupure. Propriétaire : exécuter les scénarios de test et vérifier les soldes.
8. **Construire les panneaux Revendeur et Admin** — Développeur : React/Vite, authentification, permissions, actions et historique. Propriétaire : valider les parcours et les limites de chaque rôle.
9. **Construire le partage et le Gardien** — Développeur : HTTP/SOCKS, hotspot, UDP, limites et protections. Propriétaire : tests avec un second appareil et cas d'abus contrôlés.
10. **Audit sécurité et tests de charge** — Développeur : corriger les failles, tester les pannes, sauvegardes, restauration, coupure quota et charge. Propriétaire : valider les résultats et le budget récurrent.
11. **Pilote fermé** — Propriétaire : choisir un petit groupe de testeurs, sans vente publique. Développeur : surveiller erreurs, consommation, latence et journaux.
12. **Premier client payant** — Seulement après validation des étapes précédentes, des prix, des conditions d'utilisation, du support et du processus de remboursement. Propriétaire : autoriser le lancement. Développeur : livrer la version de production et surveiller les premières opérations.

## 9. Règles de reprise pour un nouveau développeur

- Lire AGENTS.md puis les cahiers User, Revendeur et Admin, puis architecture, règles métier, décisions et cet audit.
- Vérifier le code réellement présent avant de considérer une fonction comme terminée.
- Ne pas modifier le HWID, Firebase ou la signature sans raison et sans tests de non-régression.
- Ne jamais écrire les quotas ou stocks directement depuis le client.
- Ne jamais mettre de secret serveur dans l'application ou GitHub.
- Toute opération de Go doit être transactionnelle, idempotente et historisée.
- Ne jamais annoncer une fonction réelle avant test de bout en bout.
- En cas d'échec GitHub Actions, lire les logs complets, corriger la cause et conserver tous les tests.
- Un seul changement à la fois ; mettre à jour l'état du projet et le plan de tests dans le même commit.
- Ne rien acheter ni activer de service payant sans prix détaillé et accord explicite du propriétaire.

## 10. État de travail après cet audit

**FAIT**
- Base Android, HWID, Firebase au démarrage, parcours antérieur, signature permanente et workflow APK.
- Version 0.9.14+24 construite avec 16 tests réussis.
- Audit écrit et risques principaux identifiés.

**FAIT**
- Les 14 écrans User 0.9.14+24 sont testés et validés sur téléphone.
- Le dépôt reste public volontairement pour les builds gratuits ; il passera en privé avant le code serveur sensible.
- Les fondations de données et de comptabilité simulée sont préparées ; 29 tests Flutter et 8 tests Firestore Rules réussis.

**EN COURS**
- Traduction de la simulation en backend sécurisé, après décision de financement.

**RESTE À FAIRE**
- Toutes les fonctions VPN réelles, backend financier, panneaux Revendeur/Admin, partage, Gardien et audit de sécurité de production.
- Aucun VPS acheté ; aucun client payant à accepter pour le moment.


## Corrections du propriétaire — 26/12/2026

- Les 14 écrans User de la version 0.9.14+24 ont été testés sur le téléphone par le propriétaire et sont VALIDÉS. Le design est fermé : aucun nouveau test de design ni changement d'écran ne doit être demandé ou entrepris, sauf demande explicite du propriétaire.
- Le dépôt GitHub reste PUBLIC volontairement pour profiter du fonctionnement gratuit des builds GitHub Actions. Ce n'est pas un incident à signaler comme urgent. Le propriétaire prévoit de passer le dépôt en privé avant l'ajout du code serveur sensible.
- Règle de prudence maintenue : aucun secret serveur, mot de passe, certificat privé, compte de service ou jeton ne doit être ajouté au dépôt public. La configuration cliente Firebase n'est pas une clé privée serveur.
- La priorité validée après l'audit est la fondation comptable : modèles Firestore, règles en refus par défaut et tests automatisés locaux/émulateur. Aucun backend qui exécute les opérations réelles n'est ajouté dans cette étape.


## Résultat des fondations financières — 26/12/2026

- [x] Les 14 écrans User sont confirmés testés et validés sur téléphone par le propriétaire ; design fermé.
- [x] Le dépôt reste public volontairement pour les builds gratuits ; passage en privé avant le code serveur sensible.
- [x] Modèles Firestore préparés pour 7 types de documents, montants en octets entiers.
- [x] Règles Firestore ajoutées : chaque User authentifié lit uniquement son document ; toutes les écritures depuis l'application sont refusées ; les autres collections restent fermées.
- [x] Simulateur comptable isolé des données réelles.
- [x] Run 52017956175 réussi : analyse Flutter sans erreur, 29 tests Flutter réussis et 8 tests Firestore Rules réussis.
- [x] Aucun APK produit, version toujours 0.9.14+24, signature et HWID inchangés.
- [ ] Backend sécurisé non construit : les vrais mouvements de stock et de Go restent bloqués.


## Préparation du tunnel Android — 26/12/2026

Le service Android est préparé sans serveur. Le moteur retenu est Xray-core via libXray officiel XTLS, compilé depuis les sources en CI. libXray est MIT et Xray-core est MPL-2.0. Le moteur est embarqué dans l'APK, mais l'exécution Xray et la création du TUN restent bloquées en l'absence de profil VLESS/REALITY signé. L'état Protégé est interdit tant que le moteur et le TUN ne sont pas réellement actifs. Les compteurs restent Indisponible. Voir docs/16-TUNNEL-ANDROID.md.


### Run 113 — blocage SDK Android
Le premier build du tunnel s'est arrêté sur sdkmanager: command not found. Le SDK Android n'était pas initialisé sur le runner GitHub. L'action officielle de préparation du SDK Android a été ajoutée avant l'installation du NDK. Aucun code applicatif n'a été compilé pendant ce run.


### Run 114 — paquet Android obsolète
L'action android-actions/setup-android a échoué avec « Failed to find package 'tools' ». Le runner possède déjà le SDK sous /usr/local/lib/android/sdk/cmdline-tools/16.0. Le workflow a été simplifié pour appeler directement sdkmanager, accepter les licences et installer le NDK sans installer le paquet obsolète.


## Audit tunnel VPN — run 115

Le build 115 a réussi à compiler libXray depuis les sources officielles et à créer son archive Android AAR. L'échec est survenu ensuite dans le script qui prépare Gradle : le modèle Android Flutter généré ne contenait pas de bloc `dependencies`, et le script supposait qu'il existait toujours. Le script est corrigé pour ajouter la dépendance dans le bloc existant ou créer un nouveau bloc si nécessaire.

À cette étape, aucun APK contenant Xray n'a encore été construit. La taille finale ajoutée à l'APK reste à mesurer après compilation Release. Le tunnel ne dispose d'aucune configuration serveur signée ; aucune connexion ne doit être déclarée Protégé.


## Audit du run 116 — échec de l'analyse Flutter

Le run 116 (ID 52019979858, commit bba6b0b5b1c8e649bcb7cd0b09cea139de9d74ae) a compilé libXray et créé son AAR (53 749 672 octets). L'étape d'analyse Flutter a ensuite échoué sur deux diagnostics dans ledger_sandbox.dart : absence de directive library; après le commentaire documentaire et Future retournée sans await dans un bloc try. Le fichier est corrigé sans modifier la logique métier ni les tests. Les tests Flutter et la construction APK ont été ignorés après cet échec ; aucun APK n'est disponible pour cette version. L'AAR ne permet pas de déduire la taille ajoutée à l'APK. La mesure attend le build Release. Aucun profil serveur signé n'existe ; aucun état Protégé ne doit être affiché.


## Diagnostic des runs 117 et fondations 5 — correction du texte des mesures

- Analyse Dart réussie dans les deux workflows.
- Les tests échouaient sur une seule attente de test d'interface : le texte visible « Aucune mesure disponible sans tunnel VPN actif. » contenait le mot technique « tunnel », interdit par le contrôle de vocabulaire client.
- Correction du texte affiché en français simple : « Aucune mesure disponible pour le moment. » Les compteurs restent indisponibles tant qu'aucune mesure réelle n'est disponible ; aucune donnée fictive n'est ajoutée.
- Aucun test n'est supprimé ou affaibli. Le test existant continue de vérifier l'absence du mot technique.
- Le build Android et les tests Firestore n'ont pas été atteints après l'échec des tests Flutter. Aucun nouvel APK n'est disponible à ce stade.


## Audit du run 118 — test d'accueil

Le run 118 (52024791195) a correctement compilé libXray et intégré son AAR au projet Android généré. L'analyse Flutter est passée. Les tests se sont arrêtés à 34 réussites et 1 échec : test/widget_test.dart exigeait d'abord zéro widget « Indisponible », puis trois widgets du même texte, sans changement d'écran entre les deux attentes. La règle fonctionnelle attendue est bien trois compteurs indisponibles lorsque les mesures réelles ne sont pas disponibles. Le test conserve cette vérification et l'attente impossible a été retirée. Les vérifications de version ont été mises à jour vers 0.9.15+25. Aucun APK n'a été construit dans le run 118. La relance doit encore prouver tests verts, signature et taille APK. Le tunnel réel reste impossible sans VPS et profil VLESS/REALITY signé.


## Audit du run 119 — APK signé avec libXray

Run 52026761597, commit c40005e0b51c659c9272852c17091340d1d05fd0 : toutes les étapes sont réussies. Flutter analyze ne rapporte aucun problème et 35 tests Flutter passent. libXray est compilé et intégré ; l'APK Release est produit à 151 038 386 octets. Le certificat APK correspond exactement aux empreintes SHA-1 et SHA-256 permanentes attendues. L'artefact signé porte l'ID 17943018353 et expire le 2 janvier 2027. La version déclarée dans pubspec.yaml est 0.9.15+25. La taille est élevée par rapport à l'ancien APK de 50,6 MB ; le AAR libXray fait 53 749 672 octets, mais cela ne permet pas d'attribuer tout l'écart au moteur. Une optimisation par architecture est à faire. Le build ne prouve pas une connexion VPN réelle : aucun VPS ni profil VLESS/REALITY signé n'est disponible. Le test d'installation et du comportement sur téléphone reste à faire.


## 11. Mise à jour du 27 décembre 2026 — validation téléphone et version 0.9.16+26

Le propriétaire confirme le test physique 0.9.15+25 : HWID inchangé, attente d'activation, compteurs Indisponible et aucun faux état Protégé. Il demande que l'absence d'activation soit représentée par Non connecté, pas Erreur. Le code natif renvoie maintenant cet état tant qu'aucun profil signé n'existe ; Erreur reste réservé aux exceptions techniques. Un test unitaire distingue les deux cas.

La version 0.9.16+26 prépare la génération d'APK par architecture (arm64-v8a obligatoire, armeabi-v7a et x86_64 selon les bibliothèques natives disponibles). Chaque fichier sera signé et vérifié séparément. Les tailles exactes et les liens ne seront confirmés qu'après succès du workflow.

La conception du backend est ajoutée dans docs/17-BACKEND-SECURISE.md. Elle décrit les transactions recharge, code unique, activation HWID, comptage des octets, coupure à zéro, rôles, idempotence et audit. Aucune opération réelle, activation Blaze ou commande VPS n'est effectuée.

## Run 121 et décision backend — 27 décembre 2026

Run 121 (commit 976cb62300e038c3b9c33c7273b6d8965026e30b) terminé avec succès. Flutter analyze sans problème ; 31 tests réussis. Trois APK séparés ont été produits : arm64-v8a 50 560 007 octets, armeabi-v7a 49 436 989 octets, x86_64 54 306 488 octets. Signature permanente vérifiée séparément sur chacun. Voir docs/08-PLAN-ET-TESTS.md pour empreintes et archive.

Le service Android sans profil signé renvoie l'état `disconnected` et le message d'attente ; il ne crée pas de tunnel et ne signale pas Protégé. L'installation physique 0.9.16+26 reste à confirmer.

Décision propriétaire : backend API et VPN/Xray sur le même VPS au démarrage, Firestore registre officiel. Risque de panne commune à contrôler. Aucun achat VPS, aucune activation Firebase Blaze.

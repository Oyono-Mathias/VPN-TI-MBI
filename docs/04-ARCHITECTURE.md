# Architecture technique validée

**But du fichier :** décrire les composants techniques, leurs échanges et les données de VPN TI MBI.
**Dernière mise à jour : 21 décembre 2026**

## 1. Schéma général

```text
Application Android Flutter
  |-- Firebase Authentication
  |-- Firestore : lectures autorisées
  `-- Cloud Functions : opérations sensibles
                 |
                 v
              Firestore
                 |
       Agent sécurisé sur le VPS
                 |
                 v
       OVH France VPS-2 / Ubuntu
                 |
              Xray + VLESS

Panneaux React + Vite (Revendeur / Admin)
  |-- Firebase Authentication
  |-- Firestore : lectures autorisées
  `-- Cloud Functions : écritures contrôlées

GitHub privé -> GitHub Actions -> APK Android
```

## 2. Rôle des technologies

- Flutter : application Android avec le package Material UI autonome.
- Kotlin natif : pont pour les fonctions Android VPN et proxy qui exigent des API natives.
- Firebase Authentication : identification des trois rôles.
- Firestore : comptes, quotas, stocks, codes et historiques.
- Cloud Functions : vérification et application des règles métier.
- Firebase App Check : aide à limiter les appels provenant d'applications non autorisées.
- React + Vite : panneaux web Revendeur et Admin.
- Firebase Hosting : hébergement HTTPS des panneaux.
- Xray + VLESS : tunnel VPN et compteurs par client.
- OVH VPS-2 France : premier serveur VPN.
- GitHub Actions : construction de l'APK.

## 3. VPN et serveur

Choix validé : VLESS avec Xray sur Ubuntu, hébergé en France. Chaque User autorisé possède un identifiant client Xray individuel. Xray mesure les octets entrants et sortants par identifiant.

L'API de statistiques et l'agent de contrôle restent locaux au serveur ou accessibles par un canal strictement authentifié. Aucun port de gestion ne doit être ouvert publiquement sans protection.

Les clés privées du serveur restent sur le VPS. Le téléphone reçoit uniquement les paramètres et l'identifiant client nécessaires. Un identifiant sur un téléphone compromis peut être extrait : le protéger et pouvoir le révoquer, sans promettre une impossibilité absolue.

## 4. Comptage du trafic toutes les cinq secondes

1. Xray compte les octets par identifiant client.
2. Un agent local lit les compteurs environ toutes les cinq secondes.
3. L'agent transmet les deltas à un endpoint HTTPS authentifié ou à un composant backend sécurisé.
4. Cloud Functions vérifie l'identité du serveur et le relevé.
5. Firestore enregistre les deltas et met à jour les quotas avec transactions et identifiants de lot anti-doublon.
6. Si le quota est épuisé, le backend demande à l'agent de désactiver le client Xray.
7. L'application reçoit le statut actualisé.

Cinq secondes est une cible de conception, pas une garantie de coupure au dernier octet. Une petite consommation supplémentaire peut survenir pendant l'intervalle et la désactivation. Il faut mesurer ce dépassement en test. Les compteurs cumulatifs ou identifiants de relevé empêchent les doubles déductions après répétition ou redémarrage.

## 5. HWID logique

Android limite l'accès aux identifiants matériels permanents. Le système crée donc un UUID aléatoire à la première installation, conservé dans le stockage sécurisé Android et lié à Firebase Authentication. Il s'agit d'un identifiant d'installation, pas d'un numéro matériel physique inaltérable. La procédure de récupération après réinstallation ou changement de téléphone doit être un transfert Admin contrôlé et historisé.

## 6. Collections Firestore et champs

Toutes les quantités sont des nombres entiers d'octets. Les dates sont des horodatages. Les historiques sont des documents séparés. Garder chaque document sous la limite de taille Firestore.

### users
- auth_uid, hwid_installation_id, name.
- quota_total_bytes, quota_remaining_bytes, consumed_bytes.
- expires_at, status, reseller_id, promo_id.
- online_status, last_seen_at, app_version, device_model, created_at.

### resellers
- display_name, login_id, auth_uid, status.
- stock_allocated_bytes, stock_available_bytes, stock_frozen_bytes.
- distributed_total_bytes, clients_count, created_at, updated_at.

### codes
- code_hash, encrypted_code si export Admin nécessaire.
- amount_bytes, duration_days, created_by, reseller_id, status.
- used_by_user_id, used_by_hwid, created_at, used_at, cancelled_at.
- Ne jamais enregistrer un code en clair dans les logs.

### recharges
- actor_id, target_user_id, reseller_id.
- amount_bytes, duration_days, type, status.
- created_at, modifiable_until, valeurs avant/après, motif.

### quota_grants
- user_id, source_type, source_id.
- granted_bytes, consumed_bytes, remaining_bytes.
- created_at, expires_at.
- Permet de calculer la part consommée de chaque recharge.

### wallet_ledger
Registre des mouvements de stock : acteur, revendeur, type, montant octets, solde avant/après, date et référence.

### usage_daily
Consommation quotidienne : user_id, date, octets entrants, sortants, total et dernière synchronisation.

### vpn_servers
Nom, pays, adresse publique, statut, charge, visibilité, disponibilité Auto et dernier contrôle. Aucun secret privé.

### settings
DNS, support, Telegram, durée automatique, bonus, version minimale/actuelle et maintenance.

### notifications
Auteur, public ciblé, contenu, date, état et résultat d'envoi.

### promo_codes et promo_uses
Règles des promotions, limites, périodes et utilisations.

### audit_logs
Acteur, rôle, action, cible, date, quantité, avant/après, motif, résultat et identifiant de requête.

### vpn_sessions
User, identifiant Xray, serveur, début, fin, statut et derniers compteurs.

### admin_users
Comptes Admin, rôles et permissions.

## 7. Transactions et règles Firestore

Cloud Functions et transactions Firestore obligatoires pour allocation/retrait de stock, recharge, création/utilisation/annulation de code, transfert, correction sous 24 heures, changement de quota et expiration, blocage/déblocage avec effet VPN.

Les clients ne modifient jamais directement les champs financiers. Les règles Firestore refusent par défaut, puis autorisent uniquement les lectures nécessaires au rôle. Utiliser des identifiants de requête contre les doubles soumissions.

## 8. Authentification

- User : Firebase Authentication anonyme au départ, lié à l'UUID d'installation ; récupération à définir.
- Revendeur : compte Firebase Authentication ; identifiant de connexion exact à décider.
- Admin : Firebase Authentication et permissions contrôlées côté serveur.
- Un rôle ne peut jamais être fixé par une valeur modifiable depuis le téléphone.

## 9. Panneaux web

Un projet React + Vite peut héberger les vues Revendeur et Admin, avec contrôle strict des rôles. Firebase Hosting fournit HTTPS. Les opérations sensibles appellent Cloud Functions.

## 10. Partage Android

HTTP proxy : port 44355. SOCKS : port 10808. Android peut demander à l'utilisateur d'activer le hotspot dans les réglages système. VpnService ne redirige pas automatiquement le trafic du hotspot. Un proxy local doit être développé et testé. SOCKS5 UDP doit être testé séparément.

## 11. Serveurs

Un seul VPS en France au démarrage. Auto sélectionne ce serveur tant qu'il est le seul actif. Il n'existe aucune bascule si ce VPS tombe en panne. Un second VPS sera étudié après validation et accord sur son coût.

## Prochaine étape

Détailler les transactions et règles métier, puis préparer le premier APK minimal seulement après validation de cette documentation.


## 12. Gardien et protection anti-Torrent

La spécification complète est dans [docs/11-GARDIEN-ANTI-TORRENT.md](11-GARDIEN-ANTI-TORRENT.md).

- Xray/serveur bloque le protocole BitTorrent reconnu ; le filtrage ne doit pas casser TCP, UDP, HTTPS ou QUIC en général.
- Une liste versionnée de domaines trackers est actualisée depuis des sources contrôlées, vérifiée avant activation et réversible.
- Le Gardien analyse les sessions simultanées, les IP distinctes, les octets envoyés/reçus, les tentatives interdites et le quota.
- Réaction progressive : observer, ralentir, suspendre le client Xray, notifier l'Admin.
- Les seuils sont configurables et calibrés par tests pour éviter de bloquer un client simplement parce que son IP mobile change.
- Le quota reste mesuré en octets ; quota nul, expiration ou blocage entraîne la désactivation du client VPN.
- Les événements, acceptations des règles et sanctions sont historisés dans Firestore. Les actions sensibles passent par Cloud Functions.

Le filtrage de protocole et de domaines n'est pas infaillible. La surveillance et le traitement des plaintes restent nécessaires. Aucun secret ne doit être placé dans GitHub.


## 13. Architecture HWID validée — Phase 1 (21 décembre 2026)

### 13.1 User sans mot de passe
1. Flutter génère un identifiant aléatoire fort pour l'installation, affiché comme HWID avec Copier et Partager.
2. Le HWID est conservé dans le stockage protégé Android. Ce n'est pas un IMEI ni un numéro matériel permanent.
3. Firebase Authentication anonyme fournit l'identité du téléphone ; l'UID est associé au HWID par le backend.
4. Android Keystore crée une paire de clés. La clé privée n'est pas exportée. Le serveur vérifie la clé publique et exige une preuve signée.
5. Accueil en quatre étapes : génération HWID ; envoi au Revendeur ; connexion sécurisée ; nom et code promo facultatif.
6. Une réinstallation ou un effacement peut faire perdre HWID/clé. Prévoir transfert Admin contrôlé et historisé.

### 13.2 Revendeur et Admin
- Connexion initiale Firebase Authentication e-mail + mot de passe.
- Rôles attribués par processus de confiance côté serveur, jamais par auto-inscription.
- TOTP/Google Authenticator obligatoire avant tout stock d'argent, vente réelle ou lancement commercial ; pas activé pendant la préparation initiale.

### 13.3 Anti-double attribution HWID
- Une transaction backend vérifie l'absence d'attribution concurrente, réserve le HWID, contrôle le stock, crée le compte et écrit l'audit.
- Deux Revendeurs ne peuvent pas réussir simultanément pour le même HWID.
- Les requêtes répétées utilisent une clé d'idempotence.
- Cette opération reste désactivée tant qu'aucun backend de confiance n'est déployé.

### 13.4 App Check / Play Integrity
Préparer App Check sans enforcement. L'APK est distribué hors Play Store : tester le fournisseur et les réglages sur le téléphone réel avant tout blocage. Activation seulement après accord du propriétaire et avec retour arrière prévu.

### 13.5 Configuration VPN signée
Le serveur prépare la configuration liée au compte, la signe avec une clé privée conservée côté serveur et la transmet par HTTPS. L'application vérifie avec une clé publique. Signature personnalisée et authentification VLESS/REALITY sont deux mécanismes distincts. Rien de cela n'est encore codé ; tunnel hors Phase 1.

## 14. Limites Spark / Blaze

Sur Spark sans carte bancaire : Authentication anonyme et e-mail/mot de passe, Firestore dans les quotas gratuits, règles Firestore, lectures autorisées et préparation App Check non bloquante.

Cloud Functions ne peut pas être déployé sur Spark. Donc aucune recharge/gestion de stock réelle, réservation anti-concurrence HWID, attribution de rôle privilégié, suspension financière ou signature serveur tant qu'aucun autre backend de confiance n'existe. Les règles Firestore bloquent les écritures sensibles côté client.

Firestore Spark comprend notamment 1 Gio de stockage, 20 000 écritures/jour et 50 000 lectures/jour selon les quotas publiés ; revérifier avant usage.

Un backend sur VPS est une alternative, mais exige un serveur payant et sa maintenance. Aucun achat sans prix et accord.

## 15. État réel au début de Phase 1
- Flutter : code Phase 1 en cours d'intégration ; build et essai téléphone à confirmer.
- Projet Firebase : vpn-ti-mbi-facf5, numéro 819124874646.
- Android : applicationId com.vpntimbi.vpn_ti_mbi ; configuration reçue et vérifiée.
- Firestore : base (default), région eur3, Production ; aucune écriture client ajoutée dans cette étape.
- Authentication : session anonyme intégrée au démarrage ; activation réelle à confirmer sur téléphone.
- Cloud Functions : non déployées ; Blaze non autorisé.
- VPS/Xray/VLESS, configuration signée, preuve cryptographique, comptage et coupure quota : non implémentés.

## 16. Phase 1 — première livraison technique
- `firebase/google-services.json` est la copie source de configuration Firebase. Le workflow l'installe dans `android/app/google-services.json` après génération du dossier Android.
- `tool/configure_android_firebase.py` ajoute Google Services Gradle 4.6.0, règle le minimum Android à API 23 pour le stockage sécurisé et vérifie projet/package.
- `lib/services/app_startup.dart` initialise Firebase puis ouvre Firebase Authentication anonyme.
- `lib/services/hwid_service.dart` crée et conserve le HWID dans le stockage sécurisé Android.
- L'onboarding affiche le HWID, permet Copier/Partager, explique l'envoi au Revendeur et recueille nom/code promo facultatif.
- Nom et promo restent locaux à ce stade. Pas de document Firestore, pas de quota, pas d'activation VPN.
- Le résultat reste EN COURS jusqu'au build vert, à l'artefact APK et à l'essai sur le téléphone.


## 17. Test de stabilité HWID et limites de récupération — 23 décembre 2026

Le HWID est lu depuis `Settings.Secure.ANDROID_ID` en Kotlin natif. L'application calcule SHA-256 sur la valeur préfixée par `VPN_TI_MBI_HWID_V1|`. Seul le résultat haché est renvoyé à Flutter et affiché sous la forme `TI-XXXX-XXXX-XXXX-XXXX`. L'ANDROID_ID brut n'est jamais envoyé au serveur.

Ce préfixe est un sel de séparation propre à l'application, mais il est intégré à l'APK : ce n'est pas un secret. Le hachage donne un identifiant stable, pas une authentification. Android 8+ définit ANDROID_ID pour la combinaison application/signature, utilisateur Android et appareil. Avec la même application et la même signature, il reste normalement identique après effacement des données et réinstallation. Une réinitialisation usine, un changement de téléphone, de profil Android ou de signature peut produire un nouveau HWID.

Le serveur ne doit jamais autoriser une connexion, un changement de compte ou un mouvement de Go sur le seul HWID, qui peut être copié. Une clé de preuve privée distincte doit être créée dans Android Keystore et vérifiée par défi signé côté serveur. Si l'effacement des données détruit cette clé, le client doit suivre une récupération contrôlée avant qu'une nouvelle clé soit liée au même HWID. Cette livraison ne met pas encore en œuvre la clé de preuve ni le backend de récupération. Firebase Authentication anonyme peut également recevoir un nouvel UID après effacement des données.

Tests : les tests Flutter valident le format et le rejet d'une valeur invalide ; le workflow compile l'activité Kotlin. Seul un vrai téléphone peut valider ANDROID_ID après effacement des données et réinstallation. Après reset usine ou changement de téléphone, nouveau HWID attendu ; transfert Admin ou Revendeur contrôlé et historisé.


## Décision propriétaire — backend sur le même VPS que le VPN (27 décembre 2026)

**Décision validée :** au démarrage, l'API privée du backend et Xray/VPN utiliseront le même VPS. Firestore reste le registre officiel des comptes, soldes, codes et historiques. Les deux services devront tourner séparément avec des droits minimaux, des ports non publics inutiles fermés, des sauvegardes et une surveillance.

**Limite connue :** une panne ou saturation du VPS peut arrêter à la fois le VPN et le backend. Avant ouverture commerciale, un test de charge et un audit de sécurité devront décider si le serveur suffit ou s'il faut séparer les services.

**Aucune dépense autorisée par cette décision.** Aucun VPS commandé, aucun service Firebase Blaze activé, aucune opération réelle.


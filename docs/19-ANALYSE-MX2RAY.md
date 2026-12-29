# Analyse ciblée MX2RAY — observation uniquement

**État : analyse statique de l’APK fournie le 29/12/2026.**  
**Règle : aucun code, texte, logo, certificat, secret ou clé de MX2RAY ne doit être copié ou extrait.**

## 1. Partage HTTP et SOCKS

### Observations confirmées dans l'APK
- Le paquet contient `libhev-socks5-tunnel.so` pour ARM64 et ARM 32 bits.
- Les données de l'application distinguent HTTP et SOCKS : activation, port et compteurs d'entrée/sortie séparés.
- On trouve des références à un fichier PAC, à un proxy HTTP et à un proxy SOCKS5.
- Une adresse locale `127.0.0.1:9191` apparaît dans un message lié à un tunnel SOCKS5 SSH. Ce port n'est pas prouvé comme étant le port par défaut du partage HTTP/SOCKS.
- Les noms de ports sont présents, mais aucun port par défaut fiable n'a pu être confirmé dans cette lecture.

### Ce qu'il faut encore vérifier dans l'APK
- Ports réellement utilisés au démarrage et interface d'écoute (boucle locale ou réseau local).
- Si un deuxième téléphone peut se connecter ou si le proxy sert seulement aux applications du même téléphone.
- Comment les compteurs HTTP/SOCKS sont rapprochés du compteur global.
- Gestion des connexions simultanées, DNS, UDP et arrêt du partage.
- Protection du proxy contre les appareils non autorisés.

### Ce que VPN TI MBI fera
Nous conserverons Xray + VLESS + REALITY comme connexion principale. Le partage HTTP/SOCKS sera un composant séparé, activé seulement après connexion réelle. Les ports prévus dans le cahier des charges restent HTTP 44355 et SOCKS 10808. Les tests devront confirmer qu'un second appareil passe bien par le même quota du propriétaire, sans double comptage. Aucun partage ne sera déclaré fonctionnel avant ce test.

## 2. Compteurs et quota

### Observations confirmées dans l'APK
- Le paquet contient des éléments nommés `TrafficSampler`, `TrafficStats` et `EngineTraffic`, avec des valeurs en octets et des deltas upload/download.
- Des compteurs distincts existent pour HTTP et SOCKS, ainsi que des totaux de consommation et des périodes récentes.
- Des objets de données d'usage et de quota sont présents, avec une route d'usage distante `/pro/usage`, des routes de statut/historique et une révision de quota.
- Un message interne indique qu'un quota local atteint provoque une coupure du tunnel avant la synchronisation suivante.
- Cela montre une combinaison de suivi local et de synchronisation distante. La source exacte de chaque compteur et le traitement anti-doublon ne sont pas prouvés par les seules chaînes.

### Ce qu'il faut encore vérifier dans l'APK
- Classe qui lit réellement les compteurs du moteur et fréquence d'échantillonnage.
- Règle exacte de cumul entre HTTP, SOCKS et tunnel principal.
- Format des événements envoyés au serveur et protection contre les doublons.
- Gestion d'un redémarrage du moteur et remise à zéro des compteurs.
- Règle de priorité entre quota local et quota serveur.

### Ce que VPN TI MBI fera
Le serveur Xray sera la source de vérité. L'agent serveur lira les compteurs par client, puis transmettra des instantanés cumulatifs authentifiés au backend. Le backend calculera la différence, empêchera les doublons, mettra à jour le solde en octets dans une transaction et refusera l'accès à zéro ou à expiration. Le téléphone affichera les valeurs confirmées par le backend ; il ne pourra jamais s'ajouter des Go lui-même.

## 3. Mise à jour des configurations

### Observations confirmées dans l'APK
- Deux modèles de configuration sont présents dans les ressources : un modèle Xray VLESS/WebSocket/TLS et un modèle WRG VLESS/WebSocket sans TLS.
- Le paquet contient `libbox.so`, `libhev-socks5-tunnel.so`, ainsi que des classes liées aux moteurs Xray et sing-box.
- Des réponses de version de configuration et de profil VPN contiennent un numéro de version.
- Des champs de configuration incluent un identifiant de clé de signature et une version. Des erreurs dédiées existent pour signature invalide, version incompatible et déchiffrement impossible.
- Des champs de mise à jour d'application sont également présents ; ils ne doivent pas être confondus avec la mise à jour des profils VPN.
- Ces éléments montrent qu'un contrôle de version et de validité est prévu. Ils ne permettent pas de confirmer l'algorithme de signature ni le protocole réseau complet.

### Ce qu'il faut encore vérifier dans l'APK
- URL exacte et séquence des appels de récupération.
- Fréquence de contrôle de version et politique de cache hors ligne.
- Algorithme exact de signature/chiffrement et manière dont la clé publique est protégée.
- Règle de remplacement du profil actif et retour arrière en cas d'échec.
- Réaction à un profil périmé, invalide ou modifié.

### Ce que VPN TI MBI fera
Le backend préparera un profil VLESS + REALITY par client et le signera avec Ed25519. L'application vérifiera cette signature avec une clé publique intégrée à l'application avant d'autoriser Xray à démarrer. La clé privée restera uniquement sur le serveur. Une signature invalide, une date dépassée ou un profil modifié entraînera un refus de connexion. La clé publique de production et le vérificateur Android doivent être intégrés et testés avant d'activer cette fonction.

## 4. Limites de cette analyse

Cette analyse est statique : elle lit les ressources, les noms de classes et les chaînes de l'APK. Elle n'exécute pas MX2RAY, ne capture pas son trafic et ne contacte aucun de ses serveurs. Aucun code source, logo, texte d'interface, certificat ou secret n'a été copié ou extrait. Les points de comportement qui ne sont pas confirmés sont laissés comme inconnus.

## 5. État de VPN TI MBI au 29/12/2026

- Build 146 installé et testé physiquement : version 0.9.18+146, HWID inchangé, état Non connecté, sans erreur injustifiée.
- Version automatique Android conservée : versionName 0.9.18+N et versionCode 4000+N.
- Backend : signature Ed25519, réception transactionnelle de compteurs, calcul de différences et déduplication des événements.
- Android : vérification Ed25519 intégrée avant l'appel au service natif. Sans clé publique de production ou profil signé valide, la connexion est refusée.
- Agent Xray : code et six tests de simulation prêts. Il lit les compteurs, envoie des événements idempotents et demande le retrait des clients non autorisés.
- Pas de clé privée de signature configurée, pas de jeton agent configuré, pas de VPS acheté, pas de trafic Xray réel.
- Le téléchargement du profil signé, l'installation de la clé publique de production et le démarrage du moteur Xray restent à brancher.
- La coupure réseau réelle, le comptage réel et le partage HTTP/SOCKS ne sont pas encore validés.
- Aucun vrai Go, aucune vente et aucun état Protégé ne sont autorisés à cette étape.


## 6. Résultat de l'analyse statique du 29/12/2026

- Taille exacte du fichier reçu : 42 387 571 octets.
- Architectures présentes : ARM64 et ARM 32 bits.
- Moteurs et bibliothèques observés : libbox, tunnel HEV SOCKS5, références Xray et sing-box.
- Partage : paramètres HTTP/SOCKS séparés, ports configurables et compteurs dédiés. Les ports par défaut et le partage avec un second téléphone ne sont pas confirmés.
- Trafic : présence de compteurs en octets, deltas upload/download, statistiques locales et route distante d'usage. La formule exacte de comptage reste inconnue.
- Quota : présence de données de quota et de révision, avec un mécanisme local de coupure évoqué par les chaînes de l'application. La coupure réelle n'a pas été exécutée.
- Configurations : modèles Xray et WRG, numéros de version, identifiant de clé et contrôles d'erreur de signature/déchiffrement. Algorithme et échanges exacts non confirmés.
- Aucun code, texte, logo, certificat ou secret MX2RAY n'a été réutilisé.

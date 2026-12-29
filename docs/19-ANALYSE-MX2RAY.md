# Analyse ciblée MX2RAY — observation uniquement

**État : pré-analyse documentaire ; fichier APK nécessaire pour terminer les vérifications.**  
**Règle : aucun code, texte, logo, certificat, secret ou clé de MX2RAY ne doit être copié ou extrait.**

## 1. Partage HTTP et SOCKS

### Observation disponible
Une première lecture de l'APK a relevé une bibliothèque native nommée `libhev-socks5-tunnel.so`. Cela indique la présence d'un composant de tunnel SOCKS5, mais ne prouve pas encore comment MX2RAY relie les appareils, quels ports il ouvre réellement, ni si HTTP et SOCKS passent par le même processus.

### Ce qu'il faut encore vérifier dans l'APK
- Présence et rôle des points d'écoute HTTP et SOCKS.
- Si le partage expose un proxy local sur le téléphone ou un accès depuis le réseau local.
- Comment le trafic d'un deuxième appareil rejoint le tunnel principal.
- Gestion des connexions simultanées, DNS, UDP et arrêt du partage.
- Mesures empêchant l'accès au proxy depuis des appareils non autorisés.

### Ce que VPN TI MBI fera
Nous conserverons Xray + VLESS + REALITY comme connexion principale. Le partage HTTP/SOCKS sera un composant séparé, activé seulement après connexion réelle. Les ports prévus dans le cahier des charges restent HTTP 44355 et SOCKS 10808. Les tests devront confirmer qu'un second appareil passe bien par le même quota du propriétaire, sans double comptage. Aucun partage ne sera déclaré fonctionnel avant ce test.

## 2. Compteurs et quota

### Observation disponible
La présence de bibliothèques de tunnel ne révèle pas l'origine des nombres affichés. À ce stade, aucune preuve ne permet d'affirmer que MX2RAY compte les octets sur le téléphone, dans le moteur VPN ou sur un serveur distant. Le fichier APK doit être réexaminé pour retrouver les appels de statistiques et le chemin de mise à jour de l'interface.

### Ce qu'il faut encore vérifier dans l'APK
- Source des compteurs upload et download.
- Compteurs cumulatifs ou mesures instantanées.
- Moment de synchronisation et comportement hors ligne.
- Gestion d'un redémarrage du moteur et remise à zéro des compteurs.
- Si le quota est contrôlé localement, par le serveur ou par les deux.

### Ce que VPN TI MBI fera
Le serveur Xray sera la source de vérité. L'agent serveur lira les compteurs par client, puis transmettra des instantanés cumulatifs authentifiés au backend. Le backend calculera la différence, empêchera les doublons, mettra à jour le solde en octets dans une transaction et refusera l'accès à zéro ou à expiration. Le téléphone affichera les valeurs confirmées par le backend ; il ne pourra jamais s'ajouter des Go lui-même.

## 3. Mise à jour des configurations

### Observation disponible
La première observation a relevé des références à VLESS, WebSocket avec/sans TLS et WRG, ainsi que le moteur `libbox.so`. Cela montre plusieurs types de profils ou composants présents dans le paquet, mais ne permet pas de confirmer comment MX2RAY télécharge, vérifie, remplace ou expire ses configurations.

### Ce qu'il faut encore vérifier dans l'APK
- URL ou mécanisme de récupération des profils.
- Format des profils et séparation entre liste de serveurs et paramètres de connexion.
- Fréquence de rafraîchissement et cache hors ligne.
- Vérification d'intégrité ou signature avant utilisation.
- Réaction à un profil périmé, invalide ou modifié.

### Ce que VPN TI MBI fera
Le backend préparera un profil VLESS + REALITY par client et le signera avec Ed25519. L'application vérifiera cette signature avec une clé publique intégrée à l'application avant d'autoriser Xray à démarrer. La clé privée restera uniquement sur le serveur. Une signature invalide, une date dépassée ou un profil modifié entraînera un refus de connexion. La clé publique de production et le vérificateur Android doivent être intégrés et testés avant d'activer cette fonction.

## 4. Limites et prochaine vérification

Le fichier APK MX2RAY n'est pas présent dans l'espace de travail de cette session. Les éléments ci-dessus distinguent donc les observations antérieures des points qui ne sont pas prouvés. Pour terminer l'analyse de son comportement réel, il faut joindre à nouveau l'APK original. L'analyse restera en lecture seule et ne cherchera ni à extraire ni à réutiliser des secrets.

## 5. État de VPN TI MBI au 29/12/2026

- Build 146 installé et testé physiquement par le propriétaire : version 0.9.18+146, HWID inchangé, « Non connecté », pas d'erreur injustifiée.
- Version automatique Android validée sur téléphone.
- Backend : signature Ed25519 et vérificateur de signature en fonctions serveur ; aucun secret privé dans le dépôt.
- Backend : réception transactionnelle de compteurs cumulés, calcul de différences, idempotence, consommation des recharges actives et drapeau d'accès.
- Pas de clé privée de signature configurée, pas de jeton agent configuré, pas de VPS acheté, pas de trafic Xray réel.
- Vérification de signature dans Android, lecture effective des compteurs Xray et coupure réseau effective restent à réaliser.
- Aucun vrai Go, aucune vente et aucun état « Protégé » ne sont autorisés à cette étape.

# Préparation VPS VPN TI MBI

Aucun serveur n'est acheté ni contacté par ces fichiers. Ubuntu 24.04 LTS est la cible prévue.

## Sécurité avant tout
- Le script de base exige une clé SSH administrateur déjà installée et vérifiée.
- Il active les mises à jour automatiques, UFW et Fail2ban, crée l'utilisateur de service limité `vpn-timbi`, et interdit l'accès SSH par mot de passe.
- Garde la session SSH actuelle ouverte et teste une deuxième connexion avant de la fermer.
- Ne mets jamais de clé privée Xray, de compte de service Firebase, de mot de passe ou de jeton Telegram dans GitHub.

## Préparer le jour du VPS
1. Le propriétaire loue et paie le VPS Ubuntu 24.04 (aucun achat ici).
2. Depuis le téléphone, ajoute sa clé SSH publique au serveur et vérifie la connexion.
3. Transfère le dossier `ops/vps` et le dossier `backend` par SFTP dans `/opt/vpn-ti-mbi`.
4. Lance `sudo bash /opt/vpn-ti-mbi/ops/vps/install-base.sh`.
5. Téléverse directement sur le VPS le fichier JSON de compte de service Firebase dans `/etc/vpn-ti-mbi/secrets/firebase-service-account.json`, puis applique `sudo chown root:vpn-timbi ...` et `sudo chmod 640 ...`.
6. Lance `sudo bash /opt/vpn-ti-mbi/ops/vps/install-backend.sh`.
7. Installe le binaire Xray depuis une publication officielle vérifiée, puis lance `sudo bash /opt/vpn-ti-mbi/ops/vps/configure-xray.sh`.
8. Active la surveillance : `sudo cp /opt/vpn-ti-mbi/ops/vps/vpn-ti-mbi-monitor.{service,timer} /etc/systemd/system/`, puis `sudo systemctl daemon-reload && sudo systemctl enable --now vpn-ti-mbi-monitor.timer`.

## Secrets
- `/etc/xray/config.json` : clé privée REALITY, root uniquement (0600).
- `/etc/vpn-ti-mbi/secrets/firebase-service-account.json` : compte de service Firebase, root et groupe du service (0640).
- `/etc/vpn-ti-mbi/alerts.env` : jeton Telegram et identifiant de chat, à créer manuellement sur le VPS (0600). Modèle : `TELEGRAM_BOT_TOKEN=...` et `TELEGRAM_CHAT_ID=...`.
- La génération de clés REALITY se fait sur le serveur par `xray x25519`. Les clés ne sont jamais affichées intégralement dans les logs ni commitées.

## Ce qui est préparé
- Installation de base Ubuntu, pare-feu, mises à jour, utilisateur système non connectable, protection Fail2ban.
- Unité systemd backend avec redémarrage automatique et compte de service Firebase lu uniquement sur le VPS.
- Configuration Xray VLESS/REALITY générée sur le VPS, avec statistiques Xray activées.
- Surveillance systemd chaque minute et tentative de redémarrage ; alerte Telegram possible si les deux variables sont ajoutées sur le VPS.
- Tests de syntaxe et contrôles statiques gratuits en CI.

## Ce qui n'est PAS encore prêt pour la vente
- Aucun installateur automatique vérifié du binaire Xray : son téléchargement doit être vérifié contre les empreintes officielles au moment de l'installation.
- Le backend existant ne collecte pas encore les statistiques Xray, ne débite pas les octets Firestore et ne désactive pas un client à quota zéro ou expiration.
- Le générateur REALITY crée un client de démarrage seulement ; il ne provisionne pas chaque client commercial.
- La signature Ed25519 des profils, la vérification dans Android et l'envoi sécurisé du profil ne sont pas encore implémentés.
- Les sauvegardes Firestore et la sauvegarde/restauration des fichiers de configuration ne sont pas encore automatisées.
- L'alerte nécessite un jeton Telegram ajouté directement sur le VPS.
- Aucun vrai Go, aucune connexion réelle et aucune opération financière ne sont activés.

Ne pas annoncer le service VPN comme opérationnel avant d'avoir développé et testé ces fonctions sur un vrai VPS, avec Firestore et l'application Android.

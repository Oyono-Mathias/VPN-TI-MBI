# Cahier des charges — Rôle User

**But du fichier :** décrire les fonctions attendues dans l'application Android pour le client User.
**Dernière mise à jour : 17 décembre 2026**

## 1. Présentation

Le User est le client final qui utilise le VPN et achète ou reçoit des forfaits en Go. Les trois rôles partagent les mêmes comptes, quotas, codes et serveurs.

## 2. Identification du téléphone

- L'application identifie l'installation sans demander un mot de passe compliqué.
- Android limite l'accès aux numéros matériels permanents. Le système utilise donc un UUID aléatoire généré à la première installation et conservé de manière protégée. Cet identifiant est le HWID logique du projet, pas un numéro matériel physique garanti.
- L'UUID est lié au compte Firebase Authentication.
- En cas de réinstallation ou changement de téléphone, une procédure de récupération ou de rattachement contrôlée par Admin sera nécessaire. Détails exacts : À DÉCIDER.

## 3. Navigation

Menu inférieur à cinq entrées :
1. Accueil
2. Compte
3. Partage
4. Logs
5. Réglages

### Accueil
Afficher l'état VPN, le quota restant, les informations utiles du forfait et les actions de connexion. Les données de production doivent être réelles, jamais des valeurs de démonstration présentées comme réelles.

### Compte
Afficher identité, HWID logique, quota total et restant, consommation, expiration, statut et Revendeur lié si autorisé. Prévoir recharge par code et transfert de Go selon les règles métier.

### Partage
Prévoir les fonctions et l'aide de partage : proxy HTTP sur le port 44355 et SOCKS sur le port 10808. Indiquer clairement les limites Android et ne pas déclarer le partage opérationnel avant des tests réels.

### Logs
Afficher les événements accessibles au User : connexions, déconnexions, consommation et changements pertinents. Ne jamais exposer les journaux internes ni les secrets serveur.

### Réglages
Prévoir thèmes sombre, clair et système ; français et anglais ; réglages DNS/support/notifications autorisés ; version et mise à jour. Les réglages administratifs restent réservés à l'Admin.

## 4. Recharge et transfert

- Le User peut utiliser un code valide, non expiré et jamais utilisé.
- Un code ne fonctionne qu'une seule fois.
- Le User peut transférer des Go à un autre User selon les règles autorisées et uniquement si son quota transférable est suffisant.
- Le transfert est validé côté serveur et historisé.
- L'application ne modifie jamais directement les quotas.

## 5. VPN

- Protocole prévu : VLESS avec Xray.
- Chaque client autorisé possède un identifiant VPN individuel.
- Le User peut choisir un serveur ou Auto parmi les serveurs actifs visibles par l'Admin.
- Le VPN refuse ou coupe l'accès si quota nul, date expirée ou compte bloqué.
- Les clés privées du serveur ne sont jamais envoyées au téléphone.
- L'identifiant client nécessaire à la connexion doit être protégé sur Android ; aucun secret présent sur un téléphone ne peut être garanti impossible à extraire en cas de compromission.
- Afficher clairement les erreurs, serveur hors ligne et quota épuisé.

## 6. Consommation et quota

- Mesurer le trafic par identifiant Xray individuel, en octets.
- Synchroniser les compteurs avec le système central environ toutes les cinq secondes.
- Couper l'accès lorsque le quota est épuisé.
- Une petite consommation supplémentaire peut survenir entre deux relevés et la désactivation ; ne pas promettre une coupure au dernier octet exact.
- Afficher Go/Mo/Ko depuis les octets entiers stockés côté serveur.

## 7. Partage Android

- HTTP proxy : port 44355.
- SOCKS : port 10808.
- Android peut demander à l'utilisateur d'activer le point d'accès dans les réglages système.
- Le trafic des appareils connectés au hotspot ne passe pas automatiquement dans le VPN du téléphone via le seul VpnService.
- Un proxy local spécifique doit être développé et testé.
- Le relais UDP SOCKS5 doit être testé séparément sur de vrais appareils et réseaux.

## 8. Langues, apparence et notifications

- Français par défaut, anglais en option.
- Thèmes sombre, clair et selon le système.
- Notifications utiles : compte, recharge, expiration, maintenance et informations autorisées.
- Interface mobile-first et lisible sur petits écrans.
- Les HWID longs ne doivent pas casser l'écran ; prévoir affichage adapté et copie si autorisée.

## 9. Sécurité et confidentialité

- Un User ne voit que ses propres données.
- Les règles Firestore interdisent l'accès aux données d'autres clients.
- Les opérations sensibles passent par Cloud Functions.
- Aucun secret serveur, mot de passe ou clé privée n'est affiché.
- Un compte bloqué ou expiré ne peut pas utiliser le VPN.

## 10. Points à confirmer

- Détails exacts de tous les champs et textes des écrans : À CONFIRMER depuis le cahier source complet.
- Limites et frais éventuels des transferts : À DÉCIDER.
- Procédure de récupération après réinstallation/changement d'appareil : À DÉCIDER.
- Contact support/Telegram : À DÉCIDER.

## Prochaine étape

Vérifier ce cahier avec le document source User avant de commencer les écrans définitifs.


## 11. Règles obligatoires avant l'accès

À la première utilisation et à chaque nouvelle version obligatoire, le User doit lire et accepter les règles avant d'entrer dans l'application.

- Torrent/BitTorrent et partage de contenus protégés sans autorisation sont interdits.
- En cas de violation confirmée, le compte peut être ralenti, suspendu ou fermé.
- Les conditions de remboursement sont celles annoncées avant paiement et restent conformes aux lois applicables.
- Enregistrer la version acceptée et la date/heure dans Firestore. Sans acceptation valide, bloquer l'accès aux fonctions VPN.
- Afficher une explication simple en cas de refus ou de nouvelle version à accepter.

Le serveur applique aussi le blocage technique ; une simple case à cocher dans l'application ne suffit pas.


## 12. Architecture HWID validée — Phase 1 (21/12/2026)

- Aucun mail ni mot de passe pour User.
- À la première ouverture, générer un identifiant aléatoire fort pour l'installation (HWID), stable tant que les données sécurisées de l'application sont conservées. Afficher Copier et Partager.
- Créer une identité Firebase Authentication anonyme et l'associer au HWID.
- Créer une paire de clés dans Android Keystore ; la clé privée reste sur le téléphone. Envoyer une preuve signée au serveur.
- Parcours d'accueil en quatre étapes : génération HWID ; envoi au Revendeur ; connexion sécurisée ; nom du client et code promo facultatif.
- Le compte est activé par le serveur après vérification du HWID, de son attribution, du statut, de la période et du quota.
- Une réinstallation ou perte de clé peut nécessiter un nouveau HWID et un transfert Admin historisé.
- L'application ne crée ni ne signe elle-même la configuration VLESS/REALITY. Elle vérifiera la signature d'une configuration fournie par le serveur lorsque le tunnel sera développé.

Ces exigences sont validées mais pas encore implémentées ni connectées à Firebase. Le tunnel VPN reste hors Phase 1.


## Parcours client visuel

La spécification détaillée du parcours de bienvenue, de l'activation et de l'écran Accueil est dans [docs/12-PARCOURS-CLIENT.md](12-PARCOURS-CLIENT.md). Ce parcours sera développé seulement après validation physique de la correction Firebase et du HWID.

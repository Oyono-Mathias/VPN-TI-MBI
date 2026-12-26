# Règles métier et comptabilité des Go

**But du fichier :** empêcher la création, la perte ou la duplication de Go et garantir un historique vérifiable.
**Dernière mise à jour : 17 décembre 2026**

## 1. Principe absolu

Les Go représentent de l'argent. Le système doit toujours expliquer leur origine, leur destination et le solde exact. Aucun téléphone ni panneau ne décide seul d'ajouter ou de retirer des Go. Cloud Functions vérifie et Firestore enregistre.

## 2. Unité de stockage

Les quotas sont stockés en nombres entiers d'octets. Aucun calcul comptable en nombres décimaux de Go. La convention d'affichage (Go décimal ou Gio binaire) est À DÉCIDER avant les calculs finaux et doit être identique partout.

## 3. Stock Revendeur

- Alloué : total confié par l'Admin.
- Distribué : total déjà remis aux clients.
- Gelé : quantité réservée par les codes créés non utilisés.
- Disponible/restant : quantité encore distribuable.

Formule de contrôle : disponible = alloué - distribué - gelé, avec les retours et corrections consignés dans le registre. Ne jamais modifier silencieusement un solde.

### Exemple : allocation de 65 Go

L'Admin alloue 65 Go : alloué 65, distribué 0, gelé 0, disponible 65 Go.

Le Revendeur crée un code de 5 Go : alloué 65, distribué 0, gelé 5, disponible 60 Go.

Le code est utilisé : alloué 65, distribué 5, gelé 0, disponible 60 Go.

Le code est annulé avant utilisation : alloué 65, distribué 0, gelé 0, disponible 65 Go.

## 4. Codes à usage unique

- Chaque code est unique et vérifié avec une empreinte sécurisée.
- Sa création réserve immédiatement les Go dans le stock disponible.
- Un code ne peut être utilisé qu'une seule fois, même avec deux demandes simultanées.
- Son utilisation attribue le quota au client dans une transaction et change son statut.
- Un code non utilisé peut être annulé selon les permissions ; le stock gelé revient au disponible.
- Un code utilisé ne peut pas être réutilisé, réactivé ou annulé pour restituer les Go.
- Code expiré ou invalide : refus.
- Toutes les opérations sont historisées.

## 5. Recharges et délai de 24 heures

Une recharge du Revendeur peut être modifiée ou annulée pendant les 24 heures prévues. Après ce délai, le Revendeur est refusé. Une intervention Admin exceptionnelle, si elle est autorisée plus tard, doit être tracée.

Chaque lot de quota conserve montant accordé, montant consommé, montant restant, source, date et expiration.

Exemple : recharge de 5 Go, le client consomme 2 Go avant annulation. Montant initial 5 Go, consommé 2 Go, restant 3 Go. Au maximum 3 Go reviennent au stock. Les 2 Go consommés ne reviennent jamais.

## 6. Transfert User vers User

- Refuser si l'expéditeur n'a pas assez de quota transférable.
- Débiter et créditer dans une seule transaction.
- Interdire un solde négatif.
- Historiser expéditeur, destinataire, montant, date et soldes avant/après.
- Limites, frais et conditions exactes : À DÉCIDER.

## 7. Quota, expiration et blocage

Le VPN refuse ou coupe l'accès si quota restant nul, date expirée, compte bloqué ou désactivé. Un Revendeur bloqué ne peut plus recharger ni créer de codes. L'effet du blocage du Revendeur sur les quotas déjà remis à ses clients est À DÉCIDER ; le blocage ne doit jamais effacer leurs quotas.

## 8. Historique obligatoire

Pour chaque action : acteur, rôle, date/heure, cible, montant, durée, valeur avant, valeur après, type, statut/résultat et motif si nécessaire. Aucun historique important n'est effacé définitivement. Utiliser annulation, désactivation ou blocage.

## 9. Transactions obligatoires

Transactions Firestore via Cloud Functions pour recharge, création/utilisation/annulation de code, transfert, modification/annulation sous 24 heures, allocation/retrait de stock, correction de quota et expiration.

La transaction revérifie les soldes au moment de l'écriture, pas seulement avant l'appel.

## 10. Sécurité

User lit ses données seulement. Revendeur lit son périmètre seulement. Admin accède selon ses permissions. Les champs de quota et stock ne sont jamais modifiables directement par un client. Secrets VPN côté serveur. HTTPS partout. Mots de passe jamais en clair. Logs sans secrets ni codes complets. Les doubles appels ne doivent pas doubler une opération.

## 11. Rapprochement

Les soldes affichés doivent pouvoir être recalculés depuis les registres de mouvements et lots de quota. Un contrôle périodique signale les écarts. Aucun écart n'est corrigé silencieusement : créer une anomalie et une correction tracée.

## Prochaine étape

Implémenter les transactions une par une et tester les scénarios de stock, code et annulation avant toute vente réelle.


## 12. Protection anti-Torrent et Gardien

- BitTorrent/Torrent est interdit par les conditions d'utilisation.
- Le serveur doit refuser le trafic BitTorrent reconnu et filtrer les domaines de trackers connus avec une liste actualisée, validée et réversible.
- Le filtrage ne doit pas bloquer globalement les protocoles nécessaires à la navigation normale.
- Le Gardien observe les sessions simultanées, les adresses IP distinctes, le volume envoyé/reçu, les événements interdits et le quota.
- Réaction progressive : observation, ralentissement temporaire, suspension du compte et alerte Admin. Un seul changement d'IP ne suffit jamais à suspendre un compte.
- Les seuils sont définis par l'Admin après tests. Chaque action est historisée.
- Le quota est débité en octets par compte ; à zéro, le compte est désactivé sur Xray. Expiration et blocage coupent également le VPN.
- Une plainte ou un signalement doit déclencher une procédure de vérification et de conservation des journaux utiles, sans suppression de preuves.

## 13. Acceptation des règles et sanctions

- User et Revendeur doivent accepter la version active des règles avant d'utiliser leur espace. La version et la date d'acceptation sont enregistrées.
- Le User s'interdit le Torrent et le partage de contenus sans autorisation. Une violation confirmée peut entraîner ralentissement, suspension ou fermeture.
- Toute clause de non-remboursement doit respecter le droit applicable et les exceptions légales ; ne pas promettre une absence absolue de remboursement.
- Le Revendeur vend en privé uniquement : pas de publication publique Facebook/autres réseaux, pas de publication boostée, pas de nom d'opérateur dans les publicités, pas des termes « illimité », « gratuit » ou « faille ».
- En cas de violation confirmée, l'Admin peut suspendre le panneau Revendeur et geler le stock disponible/non distribué. Le gel bloque son utilisation mais ne supprime pas le solde.
- Les quotas déjà remis aux clients ne sont pas effacés automatiquement. Chaque sanction et décision financière est tracée.

Voir la procédure et les tests dans [docs/11-GARDIEN-ANTI-TORRENT.md](11-GARDIEN-ANTI-TORRENT.md).


## 14. Identification HWID et anti-double chargement — décision validée (21/12/2026)

- User est identifié par un HWID aléatoire stable d'installation, associé à Firebase Authentication anonyme et à une clé de preuve protégée dans Android Keystore. Pas de mail ni mot de passe User.
- Revendeur et Admin se connectent par e-mail et mot de passe au démarrage. TOTP devient obligatoire avant les vrais stocks d'argent et le lancement commercial.
- Un HWID ne peut avoir qu'une seule attribution active. Vérification, réservation, recharge et historique doivent être exécutés dans une transaction backend de confiance.
- Deux Revendeurs ne peuvent pas charger simultanément le même HWID. Les demandes répétées doivent être idempotentes.
- Un changement de HWID par Admin révoque l'ancienne association, crée la nouvelle et conserve l'historique sans créer/perdre de Go.
- L'application ne fabrique jamais les paramètres ou signatures VLESS/REALITY ; seule une configuration signée par le serveur pourra être acceptée.

## 15. Limite avant backend

Sur Firebase Spark, les authentifications et Firestore dans les quotas gratuits peuvent être utilisés, mais Cloud Functions ne peut pas être déployé. Sans Cloud Functions sous Blaze ou backend privé équivalent, les opérations de stock et de quota restent interdites. Les règles Firestore bloquent les écritures sensibles venant des applications. Ne jamais remplacer cette protection par une transaction exécutée directement par le client.


## 16. Fondations Firestore — première version restrictive

Les modèles de documents sont préparés dans `lib/domain/ledger/ledger_models.dart`. Les montants sont des nombres entiers d'octets.

Collections prévues :
- `users/{uid}` : HWID, revendeur lié, total, restant, consommé, expiration, état et dates.
- `resellers/{uid}` : nom, état, stock disponible, alloué, gelé, distribué et dates.
- `admins/{uid}` : identité de connexion, état et date de création. Les droits Admin devront venir de l'authentification de confiance, jamais d'un champ modifiable par le client.
- `recharge_codes/{codeId}` : revendeur créateur, montant en octets, durée, état, utilisateur et dates d'utilisation.
- `recharges/{rechargeId}` : émetteur, client, montant, part consommée, état, création et limite de modification de 24 h.
- `audit_logs/{eventId}` : acteur, action, cible, montant, valeurs avant/après et date.
- `vpn_servers/{serverId}` : nom, pays, adresse publique, état, charge, visibilité et dates. Aucun secret de connexion dans ce document public au client.

Tailles indicatives à surveiller : HWID 20 à 40 octets en UTF-8 ; UID 20 à 128 octets ; noms 1 à 100 octets ; état 5 à 20 octets ; un entier de quota Firestore est stocké comme nombre (8 octets logiques) ; une date Firestore comme Timestamp ; journaux avant/après limités et sans secrets. Un document Firestore est limité à 1 Mio : les historiques détaillés doivent être des documents séparés, pas un tableau qui grossit dans le document client.

### Règles Firestore initiales

- Un utilisateur connecté peut lire uniquement `users/{son UID Firebase}`.
- Un utilisateur ne peut créer, modifier ou supprimer aucun document.
- Les sous-collections, revendeurs, admins, codes, recharges, historiques et serveurs sont fermés par défaut à ce stade.
- Les droits Revendeur/Admin ne sont pas encore ouverts depuis le client.
- Le backend Admin SDK, lorsqu'il sera créé, contournera les règles Firestore : il devra donc vérifier les rôles, valider chaque champ et exécuter les transactions lui-même.
- Les règles ne constituent pas le backend et ne peuvent pas distribuer les Go.

### Simulateur et limite

`ledger_sandbox.dart` est une simulation en mémoire réservée aux tests automatiques. Ses valeurs ne sont pas écrites dans Firestore, affichées dans l'application ou utilisables par un client. Il vérifie la logique attendue avant de la reproduire plus tard dans des transactions backend.


## 17. Résultats des tests de fondation — 26/12/2026

Le workflow 52017956175 valide :
- 29 tests Flutter réussis, dont 12 tests de simulation comptable.
- 8 tests des règles Firestore réussis dans l'émulateur, aucun échec.
- Le User lit son propre document et ne lit pas celui d'un autre.
- Les écritures du User sur solde, statut, revendeur, codes et recharges sont refusées.
- Les accès aux collections revendeurs et serveurs restent fermés depuis l'application.
- Même un client présentant une revendication de rôle Admin ou Revendeur ne peut pas écrire.

Ces règles sont volontairement restrictives. Le backend de confiance devra effectuer les opérations autorisées via Admin SDK, vérifier chaque rôle et utiliser des transactions Firestore. À ce stade, aucune écriture sensible n'est ouverte au client.

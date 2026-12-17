# Plan de construction et tests obligatoires

**Dernière mise à jour : 17 décembre 2026**

Les cases [x] signifient que le test ou le travail a réellement été effectué et vérifié.

## 1. Plan de construction

- [x] Recevoir les cahiers User, Revendeur et Admin.
- [x] Proposer et faire valider l'architecture technique.
- [x] Faire valider le budget de départ.
- [x] Préparer la structure Flutter sans achat VPS.
- [x] Construire le premier APK minimal.
- [x] Installer et ouvrir le premier APK sur le téléphone du propriétaire.
- [x] Développer la maquette visuelle de l'écran Accueil User.
- [ ] Vérifier la compilation et les tests automatiques de la maquette 0.2.0+2.
- [ ] Installer et tester la maquette 0.2.0+2 sur le téléphone du propriétaire.
- [ ] Recueillir la validation du design avant de poursuivre les écrans.
- [ ] Préparer Firebase et ses environnements après validation.
- [ ] Définir et tester les règles Firestore strictes.
- [ ] Développer l'identification User et l'UUID d'installation.
- [ ] Développer les cinq écrans User.
- [ ] Développer les Cloud Functions et transactions métier.
- [ ] Préparer Xray/VLESS après validation et achat VPS séparés.
- [ ] Développer le comptage des octets et la coupure de quota.
- [ ] Développer le panneau Revendeur.
- [ ] Développer le panneau Admin.
- [ ] Développer notifications, promotions, réglages et mises à jour.
- [ ] Développer et tester le proxy HTTP/SOCKS Android.
- [ ] Exécuter les tests métier, sécurité et reprise.
- [ ] Vérifier sauvegarde et restauration.
- [ ] Faire valider la version finale par le propriétaire.

## 2. APK minimal — version 0.1.0

- [x] Créer le projet Flutter et le workflow GitHub Actions.
- [x] Vérifier `flutter analyze`.
- [x] Vérifier `flutter test`.
- [x] Vérifier la création de l'APK Release.
- [x] Vérifier la publication de l'artefact.
- [x] Installer l'APK sur Android.
- [x] Confirmer sur le téléphone que l'application s'ouvre et affiche VPN TI MBI, Application installée et Version de test 0.1.0.

## 3. Maquette Accueil User — version 0.2.0+2

- [x] Fond bleu nuit et cartes bleu foncé arrondies.
- [x] En-tête VPN TI MBI et état hors ligne.
- [x] Bouton Connecter avec simulation visuelle uniquement.
- [x] Carte quota avec données fictives clairement signalées.
- [x] Sélection du serveur Auto par défaut et choix de démonstration.
- [x] Informations d'expiration et d'état du compte illustratives.
- [x] Menu inférieur à cinq entrées : Accueil, Compte, Partage, Logs, Réglages.
- [x] Écrans temporaires pour les quatre entrées non encore développées.
- [x] Tests Flutter écrits pour l'accueil, le menu et la simulation.
- [ ] `flutter analyze` réussi dans GitHub Actions.
- [ ] `flutter test` réussi dans GitHub Actions.
- [ ] APK Release construit et artefact publié.
- [ ] Nouvelle maquette installée et vérifiée sur le téléphone du propriétaire.
- [ ] Design validé par le propriétaire.

## 4. Tests métier des quotas et stocks

- [ ] Admin alloue 65 Go : stock alloué = 65 Go, disponible = 65 Go.
- [ ] Revendeur recharge un client de 5 Go pour 7 jours : stock disponible baisse de 5 Go et quota client monte de 5 Go.
- [ ] Historique conserve auteur, client, montant, durée et soldes avant/après.
- [ ] Revendeur ne peut pas distribuer plus que son stock disponible.
- [ ] Code de 5 Go créé : 5 Go passent en stock gelé.
- [ ] Code utilisé : client reçoit les Go une seule fois et stock gelé baisse.
- [ ] Deuxième utilisation du même code : refusée.
- [ ] Code non utilisé annulé : Go gelés rendus au disponible.
- [ ] Code utilisé annulé : refusé.
- [ ] Opérations simultanées : aucune duplication de code ou de stock.

## 5. Tests de transfert et annulation

- [ ] Transfert User vers User refusé si expéditeur insuffisamment approvisionné.
- [ ] Transfert valide débite et crédite dans une seule transaction.
- [ ] Modification d'une recharge sous 24 heures : calcul correct.
- [ ] Annulation sous 24 heures : seule la part non consommée revient.
- [ ] Exemple : 5 Go accordés, 2 Go consommés, maximum 3 Go récupérables.
- [ ] Modification/annulation après 24 heures par Revendeur : refusée.
- [ ] Chaque correction conserve l'historique avant/après.

## 6. Tests de durée

- [ ] Expiration dans le passé de 7 jours et 1 jour.
- [ ] Expiration dans le futur de 1 jour, 7 jours et 30 jours.
- [ ] Fuseau horaire et heure de fin de validité vérifiés.

## 7. Tests d'accès VPN

- [ ] Nouveau User avec quota 0 : VPN refuse avec message clair.
- [ ] Quota épuisé : VPN coupé.
- [ ] Date expirée : VPN coupé.
- [ ] User bloqué : VPN coupé.
- [ ] Revendeur bloqué : impossible de recharger ou créer un code.
- [ ] Serveur hors ligne : Auto ou message clair.
- [ ] Trafic entrant et sortant compté par identifiant client.
- [ ] Synchronisation cible de cinq secondes testée et dépassement mesuré.

## 8. Tests de partage Android

- [ ] Proxy HTTP port 44355 testé.
- [ ] Proxy SOCKS port 10808 testé.
- [ ] Un second appareil utilise les proxys et le trafic passe réellement dans le VPN.
- [ ] Trafic partagé compté sur le bon quota.
- [ ] SOCKS5 UDP testé séparément.
- [ ] Arrêt du VPN bloque correctement le partage.

## 9. Tests de sécurité et confidentialité

- [ ] Un User ne lit pas les données d'un autre User.
- [ ] Un Revendeur ne lit pas les données d'un autre Revendeur.
- [ ] Les utilisateurs ne modifient pas directement quota ou stock.
- [ ] Aucun secret serveur n'est visible par User.
- [ ] Fonctions sensibles refusent les appels non authentifiés.
- [ ] Les doubles appels ne doublent aucune opération.
- [ ] Mots de passe jamais stockés en clair, HTTPS partout.
- [ ] Comptes et historiques bloqués/annulés, jamais supprimés définitivement.

## 10. Tests Admin et reprise

- [ ] Permissions Admin appliquées côté serveur.
- [ ] Notifications ciblées envoyées au bon public.
- [ ] Mode maintenance et mises à jour testés.
- [ ] Sauvegarde Firestore vérifiée et restauration testée.
- [ ] Registres permettent de recalculer les stocks.
- [ ] Une nouvelle IA peut reprendre avec docs et état réel du dépôt.

## Prochaine étape

Vérifier la compilation de la maquette Accueil User 0.2.0+2, puis la tester sur le téléphone. Ne pas démarrer Firebase ou le VPN avant validation de cette maquette.

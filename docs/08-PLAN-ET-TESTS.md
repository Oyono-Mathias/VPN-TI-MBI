# Plan de construction et tests obligatoires

**But du fichier :** donner l'ordre de réalisation et la liste des tests à réussir avant de déclarer le projet terminé.
**Dernière mise à jour : 17 décembre 2026**

Les cases [ ] signifient pas encore fait. Une case [x] ne peut être cochée qu'après un test réellement exécuté et réussi.

## 1. Plan de construction

- [x] Recevoir les cahiers User, Revendeur et Admin.
- [x] Proposer l'architecture technique.
- [x] Faire valider l'architecture et le budget de départ.
- [x] Faire valider la mémoire documentaire initiale.
- [x] Inspecter le dépôt et les workflows GitHub Actions.
- [x] Préparer la structure Flutter sans achat VPS.
- [ ] Construire le premier APK minimal avec écran Accueil seulement.
- [ ] Faire installer et tester cet APK sur le téléphone du propriétaire.
- [ ] Préparer Firebase et ses environnements.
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

## 2. Première étape Flutter — écran d'accueil

- [x] Créer pubspec.yaml.
- [x] Créer lib/main.dart avec l'écran d'accueil de test.
- [x] Créer test/widget_test.dart.
- [x] Créer .gitignore.
- [x] Ajouter le workflow .github/workflows/android-apk.yml.
- [x] Vérifier que le workflow est reconnu comme actif par GitHub.
- [x] Vérifier que le workflow est déclenché par GitHub Actions.
- [ ] Vérifier flutter analyze et flutter test après correction du premier avertissement bloquant.
- [ ] Vérifier la création de l'APK Release.
- [ ] Vérifier l'artefact vpn-ti-mbi-test-apk.
- [ ] Installer l'APK sur Android et confirmer l'écran affiché.

## 3. Tests de quotas et stocks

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

## 4. Tests de transfert et annulation

- [ ] Transfert User vers User refusé si expéditeur insuffisamment approvisionné.
- [ ] Transfert valide débite et crédite dans une seule transaction.
- [ ] Modification d'une recharge sous 24 heures : calcul correct.
- [ ] Annulation sous 24 heures : seule la part non consommée revient.
- [ ] Exemple : 5 Go accordés, 2 Go consommés, maximum 3 Go récupérables.
- [ ] Modification/annulation après 24 heures par Revendeur : refusée.
- [ ] Chaque correction conserve l'historique avant/après.

## 5. Tests de durée

- [ ] Expiration dans le passé de 7 jours.
- [ ] Expiration dans le passé de 1 jour.
- [ ] Expiration dans le futur de 1 jour.
- [ ] Expiration dans le futur de 7 jours.
- [ ] Expiration dans le futur de 30 jours.
- [ ] Fuseau horaire et heure de fin de validité vérifiés.

## 6. Tests d'accès VPN

- [ ] Nouveau User avec quota 0 : VPN refuse avec message clair.
- [ ] Quota épuisé : VPN coupé.
- [ ] Date expirée : VPN coupé.
- [ ] User bloqué : VPN coupé.
- [ ] Revendeur bloqué : impossible de recharger ou créer un code.
- [ ] Serveur hors ligne : Auto ou message clair.
- [ ] Serveur unique : aucune promesse de redondance.
- [ ] Trafic entrant et sortant compté par identifiant client.
- [ ] Synchronisation cible de cinq secondes testée.
- [ ] Dépassement entre synchronisations mesuré et documenté.

## 7. Tests de partage Android

- [ ] Proxy HTTP port 44355 testé.
- [ ] Proxy SOCKS port 10808 testé.
- [ ] Point d'accès Android activé selon les étapes système.
- [ ] Un second appareil utilise le proxy HTTP.
- [ ] Un second appareil utilise le proxy SOCKS.
- [ ] Le trafic partagé passe réellement dans le VPN.
- [ ] Le trafic partagé est compté sur le bon quota.
- [ ] SOCKS5 UDP testé séparément.
- [ ] Arrêt du VPN bloque correctement le partage.

## 8. Tests de sécurité et confidentialité

- [ ] Un User ne lit pas les données d'un autre User.
- [ ] Un Revendeur ne lit pas les données d'un autre Revendeur.
- [ ] Un Revendeur ne modifie pas directement quota ou stock.
- [ ] Un User ne modifie pas directement son quota.
- [ ] Aucun secret serveur n'est visible par User.
- [ ] Les fonctions sensibles refusent les appels non authentifiés.
- [ ] Les doubles appels ne doublent aucune opération.
- [ ] Mots de passe jamais stockés en clair.
- [ ] HTTPS utilisé.
- [ ] Logs sans secrets ni codes complets.
- [ ] Comptes et historiques bloqués/annulés, jamais supprimés définitivement.

## 9. Tests Admin et reprise

- [ ] Admin consulte les données globales autorisées.
- [ ] Permissions sous-admin appliquées côté serveur.
- [ ] Notifications ciblées envoyées au bon public.
- [ ] Mode maintenance testé.
- [ ] Version minimale et mise à jour obligatoire testées.
- [ ] Sauvegarde Firestore vérifiée.
- [ ] Restauration testée sur environnement contrôlé.
- [ ] Registres permettent de recalculer les stocks.
- [ ] Une nouvelle IA peut reprendre avec docs et état réel du dépôt.

## Prochaine étape

Vérifier le résultat du workflow GitHub Actions, puis faire tester l'APK sur le téléphone avant d'ajouter une autre fonction.

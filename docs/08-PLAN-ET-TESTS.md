# Plan de construction et tests obligatoires

**Dernière mise à jour : 17 décembre 2026**

Les cases [x] indiquent uniquement un travail effectué ; elles ne signifient pas que l'APK a déjà été validé sur téléphone.

## 1. Maquette Flutter User — version 0.3.0+3
- [x] Convertir l'interface en Flutter.
- [x] Construire les cinq onglets : Accueil, Compte, Partage, Logs, Réglages.
- [x] Ajouter le choix visuel des serveurs.
- [x] Ajouter les informations de compte et le formulaire de recharge de démonstration.
- [x] Afficher les ports HTTP 44355 et SOCKS 10808.
- [x] Ajouter le journal d'événements.
- [x] Ajouter les réglages de thème et les options réseau visuelles.
- [x] Empêcher toute modification locale des Go par recharge, promo ou transfert.
- [x] Indiquer clairement que connexion VPN, proxys et données sont simulés.
- [ ] `flutter analyze` réussi dans GitHub Actions.
- [ ] `flutter test` réussi dans GitHub Actions.
- [ ] APK Release construit et artefact publié.
- [ ] Installer la version 0.3.0+3 sur le téléphone Android.
- [ ] Faire valider le design et les cinq écrans.

## 2. Étapes suivantes
- [ ] Corriger les erreurs de compilation et les retours du test téléphone.
- [ ] Préparer Firebase Authentication, Firestore et Cloud Functions après validation.
- [ ] Définir et tester les règles Firestore strictes.
- [ ] Développer les transactions de stock, codes, recharges, transferts et annulations.
- [ ] Développer l'authentification User et l'identifiant d'installation.
- [ ] Préparer Xray/VLESS après validation et achat VPS séparés.
- [ ] Développer le comptage réel des octets et la coupure du quota.
- [ ] Développer les proxys HTTP 44355 et SOCKS 10808 sur Android.
- [ ] Construire les panneaux Revendeur et Admin.
- [ ] Exécuter les tests métier, sécurité, reprise et sauvegarde.

## 3. Tests métier obligatoires
- [ ] Nouveau User avec quota 0 : connexion VPN refusée.
- [ ] Admin alloue 65 Go : stock exact.
- [ ] Revendeur recharge 5 Go / 7 jours : stock et quota exacts.
- [ ] Code créé : Go gelés ; code utilisé une seule fois ; deuxième usage refusé.
- [ ] Code inutilisé annulé : Go restitués.
- [ ] Transfert refusé si quota insuffisant.
- [ ] Modification/annulation sous 24 h : seule la partie non consommée revient.
- [ ] Expiration passée ou future vérifiée.
- [ ] Quota épuisé, compte expiré ou bloqué : VPN coupé.
- [ ] Revendeur bloqué : aucune recharge possible.
- [ ] Serveur indisponible : sélection Auto ou message clair.
- [ ] Proxy HTTP et SOCKS testés avec un second appareil.
- [ ] Un User ne peut pas lire les données d'un autre.
- [ ] Aucun secret serveur visible dans l'application.

## Règle de sécurité
Les chiffres et interactions de la maquette ne sont pas des données réelles. Les opérations d'argent/Go devront être vérifiées par Cloud Functions et enregistrées dans Firestore avec transactions. Aucun test métier n'est considéré réussi avant son exécution réelle.

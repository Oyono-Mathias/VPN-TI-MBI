# État du projet VPN TI MBI

**Dernière mise à jour : 17 décembre 2026**

## FAIT
- Les cahiers User, Revendeur et Admin et les documents d'architecture sont présents.
- Le dépôt privé Oyono-Mathias/VPN-TI-MBI est accessible en écriture ; branche principale : `main`.
- Le premier APK minimal 0.1.0 a été installé et ouvert avec succès sur le téléphone du propriétaire.
- La maquette initiale 0.2.0+2 avait l'accueil et les cinq entrées de navigation.
- **La conversion de la maquette HTML CentraVPN vers Flutter est intégrée en version 0.3.0+3.**
- Les cinq onglets User sont maintenant construits : Accueil, Compte, Partage, Logs et Réglages.
- L'accueil contient le bouton de simulation, le quota illustratif, le choix de serveur, l'expiration et l'état du compte.
- Compte contient les informations fictives, le formulaire de code, le parrainage et le transfert en aperçu.
- Partage affiche les ports HTTP 44355 et SOCKS 10808 ; aucun proxy Android réel n'est démarré.
- Logs affiche les événements de démonstration ; Réglages propose le thème et des options réseau visuelles.
- Les fonctions qui pourraient ajouter/enlever des Go ne modifient aucune valeur locale. Elles affichent qu'une validation serveur sera nécessaire.
- Aucun Firebase, aucun tunnel VPN, aucun serveur VPN et aucun VPS payant n'est connecté ou acheté.

## EN COURS
- Le workflow GitHub Actions 50138418767 a réussi : analyse, tests, construction et publication de l'APK 0.3.0+3.
- Installer et vérifier cette version sur le téléphone Android du propriétaire.

## RESTE À FAIRE
- Faire tester les cinq écrans de la version 0.3.0+3 sur le téléphone et recueillir les retours.
- Finaliser le nom commercial, le logo et les couleurs après validation.
- Brancher Firebase Authentication, Firestore et Cloud Functions après validation de la maquette.
- Développer ensuite le vrai service VPN Xray/VLESS et le partage proxy Android.
- Construire les panneaux Revendeur et Admin.
- Aucun VPS ne doit être acheté sans nouvel accord explicite.

## Limites importantes de cette version
- Les données de quota, expiration, HWID et historique sont fictives.
- Le bouton Connecter ne démarre qu'un aperçu visuel ; il ne protège pas le trafic.
- Les serveurs affichés sont des choix visuels, pas des serveurs disponibles.
- Les codes, promotions et transferts ne créditent ni ne débitent aucun Go.
- Les commutateurs de partage, DNS et blocage hors VPN sont des aperçus d'interface, sans effet réseau réel.
- Le code ne contient pas de clé secrète de serveur.

## Fichiers principaux
- `lib/main.dart` : interface complète des cinq onglets User.
- `test/widget_test.dart` : tests des onglets, de l'accueil, de la simulation et du thème.
- `pubspec.yaml` : version 0.3.0+3.
- `.github/workflows/android-apk.yml` : analyse, tests et fabrication de l'APK.

## Résultats vérifiés
- APK minimal 0.1.0 : installé et ouvert sur téléphone, confirmé par le propriétaire.
- Maquette Flutter 0.3.0+3 : analyse, tests, compilation et artefact GitHub Actions réussis (run 50138418767).
- Test de la version 0.3.0+3 sur téléphone : en attente.
- VPN réel et Firebase : non testés, non intégrés.

## Prochaine étape
Attendre le résultat GitHub Actions pour la version 0.3.0+3. Si tout réussit, installer l'APK et vérifier les cinq onglets avant de passer à une autre étape.


## Mise à jour du 21 décembre 2026 — spécification Gardien

- Cahier ajouté : `docs/11-GARDIEN-ANTI-TORRENT.md`.
- Les documents User, Revendeur, Admin, architecture, règles métier et décisions décrivent maintenant l'interdiction Torrent, le filtrage des trackers, la surveillance Gardien, l'acceptation des règles et les sanctions.
- Le panneau Admin devra afficher le Revendeur créateur initial de chaque client.
- **Ce travail est documentaire uniquement.** Aucun filtre Torrent, Gardien, suivi réel des IP, alerte, page d'acceptation ou suspension automatique n'est encore actif.
- Le VPS n'est pas acheté et la version Flutter actuelle reste une maquette. Aucun secret n'a été ajouté au dépôt.

## État des protections

- FAIT : règles et architecture de protection décrites dans la documentation.
- EN COURS : développement futur du Gardien, du filtrage Xray/DNS, du backend et des pages d'acceptation.
- RESTE À FAIRE : implémenter, tester sur VPS, tester les faux positifs, vérifier les règles de confidentialité et faire valider les conditions d'utilisation avant production.

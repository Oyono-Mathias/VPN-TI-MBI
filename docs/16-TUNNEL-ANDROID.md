# Préparation du tunnel VPN Android

Mise à jour : 26 décembre 2026.

## Moteur retenu
- Xray-core via la bibliothèque officielle libXray du projet XTLS.
- Protocoles prévus : VLESS + REALITY.
- Sources libXray épinglées : commit 8c213f5d626af7df39b0878773c4fc960dbf28e4.
- Licence libXray : MIT. Licence Xray-core : MPL-2.0.
- L'AAR est compilé depuis les sources pendant GitHub Actions, pas committé.
- L'API officielle libXray expose Invoke avec runXray et stopXray. Le démarrage réel sera relié au TUN quand un profil serveur signé sera disponible.

## Fonctionnement sans serveur
1. Le geste Glisser appelle le service Flutter/Android.
2. Android affiche sa demande officielle d'autorisation VPN au premier essai.
3. En cas de refus, l'état devient Erreur.
4. Si l'autorisation est acceptée, Android démarre le service.
5. Le service constate qu'aucun profil serveur signé n'existe et arrête la tentative.
6. Il ne crée pas de TUN, n'envoie aucun paquet et n'affiche jamais Protégé.
7. Le message est « En attente d’activation par ton revendeur ».

Ne jamais appeler VpnService.Builder.establish() avec un profil absent, vide ou non vérifié.

## États
- disconnected : aucun tunnel ouvert.
- connecting : demande d'autorisation ou démarrage.
- protected : réservé à un TUN réellement établi et à Xray réellement démarré. Aucun chemin actuel ne produit cet état.
- error : autorisation refusée, profil absent ou démarrage impossible.

## Compteurs
- Reçu : Indisponible.
- Envoyé : Indisponible.
- Durée : Indisponible.
- Débit : Indisponible.
- Les statistiques réelles Xray et les octets TUN restent à développer.

## Taille APK
- Référence avant moteur : environ 50,6 Mo (run 112, version 0.9.14+24).
- Le build affiche la taille exacte de l'AAR et de l'APK après intégration.
- Les valeurs exactes seront consignées après le premier build vert. Elles ne doivent pas être déduites de la taille AAR.

## Reste à faire pour le vrai tunnel
- Vérifier le profil serveur et sa signature avec une clé publique.
- Créer TUN avec routes, adresses et DNS validés.
- Passer le descripteur TUN à Xray via xray.tun.fd.
- Enregistrer ProtectFd pour que les connexions Xray ne repassent pas dans le tunnel.
- Configurer le DNS protégé avant runXray et le réinitialiser après stopXray.
- N'afficher Protégé qu'après démarrage Xray et établissement TUN confirmés.
- Lire les vrais compteurs et appliquer quota, expiration et blocage depuis le backend.
- Tester Wi-Fi, données mobiles, changement réseau, redémarrage, refus permission et panne serveur.

## Limites
Aucun VPS, profil VLESS/REALITY, secret, configuration signée ni consommation réelle n'est ajouté. Le moteur natif est inclus dans la fabrication, mais le vrai tunnel n'est pas encore opérationnel.


## Taille et réduction

- La taille 119 Mo observée sur 0.9.17+27 correspond à un APK multi-ABI, qui embarquait les bibliothèques de plusieurs architectures. La référence 0.9.16 arm64 était proche de 50,6 Mo.
- Le workflow actuel sélectionne explicitement l'APK arm64 séparé et contrôle les ABI natives.
- L'optimisation supplémentaire utilise l'obfuscation Flutter et sort les symboles de débogage de l'APK. Les symboles restent téléchargeables séparément pour diagnostiquer les crashs.
- Aucun fichier libXray requis n'est supprimé. Le nouveau seuil CI est 50 000 000 octets.
- La réduction ne sera considérée réussie qu'après build réel, contrôle de présence de libgojni, signature et empreintes.

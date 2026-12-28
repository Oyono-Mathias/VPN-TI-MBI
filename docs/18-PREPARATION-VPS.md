# Préparation gratuite du VPS — VPN TI MBI

Mise à jour : 28 décembre 2026.

## Objectif
Préparer les fichiers avant la location du VPS. Aucun serveur n'est acheté, aucune clé réelle n'est créée depuis GitHub, aucun Go commercial n'est attribué.

## Fichiers
Le dossier `ops/vps/` contient les scripts de sécurisation Ubuntu, de mise en place du backend, de génération de clés REALITY sur le serveur, de surveillance et les unités systemd. Le guide pas à pas est dans `ops/vps/README.md`.

## État exact
- [x] Script de base Ubuntu : mises à jour, UFW, Fail2ban, utilisateur de service limité, SSH par clé.
- [x] Préparation systemd du backend existant, démarrage automatique et redémarrage après panne.
- [x] Liaison Firebase Admin prévue par fichier de compte de service déposé directement sur le VPS, jamais dans Git.
- [x] Génération REALITY sur le VPS avec contrôle de la configuration avant redémarrage.
- [x] Statistiques Xray activées dans la configuration générée.
- [x] Surveillance des services et tentative de redémarrage ; alerte Telegram facultative via secrets locaux au serveur.
- [x] Simulation statique CI : syntaxe Bash, fichiers requis, absence de marqueurs de clé privée.
- [ ] Téléchargement et vérification automatique du binaire Xray.
- [ ] Collecte réelle des compteurs Xray par utilisateur et transaction de débit des octets Firestore.
- [ ] Coupure effective du client à quota nul, expiration ou blocage.
- [ ] Provisionnement des clients commerciaux à partir du registre Firestore.
- [ ] Signature Ed25519 des profils et vérification de signature dans Android.
- [ ] Envoi du profil signé à l'application.
- [ ] Sauvegardes automatiques chiffrées et restauration testée.
- [ ] Tests de panne sur vrai VPS et vérification réseau depuis un téléphone.

## Limites de la simulation
Les tests CI ne démarrent pas Ubuntu réel, ne contactent pas Xray ni Firebase et ne valident pas les performances réseau. Ils vérifient seulement la cohérence et la syntaxe des fichiers préparés. Le VPN ne doit pas être vendu ni présenté comme fonctionnel.


## Correction après première simulation

- Run de simulation n° 1 : échec du contrôle statique, car le script de test contenait lui-même le texte utilisé pour repérer une clé privée. Aucun secret réel n'était présent.
- Correction : le marqueur de détection est maintenant construit en deux morceaux dans le test, afin que le test ne se détecte pas lui-même.
- Correction complémentaire : port local 10085 explicitement défini pour l'API Stats/Handler de Xray ; l'unité de surveillance lance le script avec Bash.
- Le nouveau run doit confirmer la simulation corrigée.


## Résultat APK optimisé — run 138

- Build n° 138 réussi.
- APK arm64-v8a exact : 49 708 043 octets, soit sous la limite de 50 000 000 octets.
- Xray conservé : `lib/arm64-v8a/libgojni.so` présent (16 941 056 octets dans l'APK) ; AAR libXray 12 586 708 octets.
- 32 tests Flutter réussis ; `zipalign` réussi ; package `com.vpntimbi.vpn_ti_mbi`, versionName `0.9.18`, versionCode Android effectif `4027`, minSdk 24, targetSdk 36.
- Signature et empreintes SHA-1/SHA-256 conformes au certificat permanent.
- Artefact APK n° 18009751450. Cette validation de build ne remplace pas le test d'installation physique.


## Simulation VPS n° 3

- Résultat : RÉUSSI. Les scripts Bash passent le contrôle de syntaxe ; les fichiers requis existent ; le contrôle statique ne trouve pas de marqueur de clé privée ni de clé API.
- Cette simulation ne démarre pas un VPS, Xray ou Firebase réel et ne valide pas encore le comptage des Go ni les sauvegardes.

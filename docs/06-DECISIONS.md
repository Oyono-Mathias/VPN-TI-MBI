# Décisions du projet

**But du fichier :** conserver les choix validés, les choix non retenus et les questions encore ouvertes.
**Dernière mise à jour : 21 décembre 2026**

## 1. Décisions validées

| Date | Sujet | Décision | Motif |
|---|---|---|---|
| 17/12/2026 | Nom de travail | VPN TI MBI | Nom du projet et du dépôt ; nom commercial à confirmer |
| 17/12/2026 | Android | Flutter | Base mobile structurée |
| 17/12/2026 | Authentification | Firebase Authentication | Identités centralisées |
| 17/12/2026 | Base de données | Firestore | Base commune aux trois rôles |
| 17/12/2026 | Logique métier | Cloud Functions | Contrôles côté serveur |
| 17/12/2026 | Panneaux | React + Vite | Web mobile-first |
| 17/12/2026 | Hébergement web | Firebase Hosting | Hébergement HTTPS |
| 17/12/2026 | VPN | Xray + VLESS | Choix proche du besoin et compteurs par client |
| 17/12/2026 | Premier VPS | OVH France VPS-2 | Offre retenue pour le départ |
| 17/12/2026 | Budget VPS | 8,65 € TTC/mois, environ 5 675 FCFA | Budget accepté comme estimation |
| 17/12/2026 | Nombre de serveurs | Un seul au début | Réduire le coût initial |
| 17/12/2026 | APK | GitHub Actions | Construire depuis le dépôt privé |
| 17/12/2026 | Mode de travail | L'IA écrit directement dans GitHub | Le propriétaire utilise Android et ne copie pas les fichiers |
| 17/12/2026 | Dépenses | Accord préalable obligatoire | Aucun achat sans validation |

## 2. Décisions techniques complémentaires

- HWID : UUID aléatoire généré à l'installation, pas numéro matériel Android permanent.
- Quotas : nombres entiers d'octets.
- Compteurs : lecture Xray environ toutes les cinq secondes ; petit dépassement possible avant coupure.
- Partage : proxy HTTP 44355 et SOCKS 10808 ; tests réels obligatoires.
- Premier serveur en France ; Allemagne pourra être étudiée plus tard. Pas de serveur aux États-Unis.
- Secrets privés du serveur jamais intégrés dans l'APK.

## 3. Choix non retenus au démarrage

- Aucun serveur aux États-Unis.
- Aucun deuxième VPS au lancement.
- Aucun achat OVH maintenant.
- Aucun changement de Flutter/Firebase/Xray sans accord.
- Aucun quota stocké en décimal.
- Aucune modification directe des quotas par l'application.
- Aucune suppression définitive des clients, codes utilisés, recharges ou historiques.

## 4. Questions ouvertes — À DÉCIDER

- Nom commercial final.
- Logo et couleurs finales (palette de travail : bleu nuit, bleu foncé, bleu/violet, vert, rouge, orange).
- Convention d'affichage Go : décimale ou binaire.
- Limites et éventuels frais de transfert User vers User.
- Récupération de compte après réinstallation ou changement d'appareil.
- Identifiant de connexion Revendeur : nom d'utilisateur ou email.
- Règles précises des promotions et bonus.
- Telegram, support et DNS.
- Montants et durées initiales autorisés.
- Effet du blocage d'un Revendeur sur ses clients existants.
- Région Firebase : eur3 (projet réel créé).
- Moyens de paiement OVH et vérification d'identité disponibles depuis le pays du propriétaire.
- Fréquence et rétention des sauvegardes.
- Nom exact du workflow GitHub Actions et de l'artefact APK.

## 5. État des validations et achats

- Architecture de départ : VALIDÉE le 17/12/2026.
- Budget de départ : VALIDÉ comme estimation le 17/12/2026.
- VPS : NON ACHETÉ.
- Services Firebase payants : NON ACTIVÉS volontairement à ce stade.
- Phase 1 : INTÉGRATION EN COURS ; build et test téléphone à confirmer.

## Prochaine étape

Mettre ce journal à jour dès qu'une décision change. Ne jamais convertir un point À DÉCIDER en décision sans accord.


## 6. Nouvelles règles de sécurité demandées — 21/12/2026

Les points suivants sont ajoutés à la spécification et devront être développés avant la vente réelle :

- Interdire BitTorrent/Torrent dans les conditions User et bloquer le trafic reconnu côté serveur.
- Maintenir une liste de trackers actualisée, vérifiée et réversible.
- Ajouter le Gardien : surveillance des sessions simultanées, IP distinctes, volume envoyé/reçu, quota et événements interdits.
- Réaction progressive : observer, ralentir, suspendre et avertir l'Admin. Un seul changement d'IP n'est pas une preuve suffisante.
- Ajouter l'acceptation versionnée des règles avant accès User et Revendeur.
- Interdire au Revendeur les annonces publiques, publications boostées, noms d'opérateurs et les termes « illimité », « gratuit », « faille » ; vente privée seulement.
- Permettre à l'Admin de suspendre un panneau Revendeur et de geler le stock non distribué. Le gel ne supprime pas le solde ; les quotas clients déjà distribués restent intacts.
- Afficher et conserver le Revendeur créateur initial de chaque client.

Ces règles sont une spécification, pas une protection déjà déployée. Les seuils du Gardien et la durée de conservation des données restent à calibrer et valider avant production. Une clause de non-remboursement ne s'applique que dans les limites autorisées par la loi.

Voir [docs/11-GARDIEN-ANTI-TORRENT.md](11-GARDIEN-ANTI-TORRENT.md).


## 7. Architecture Phase 1 réelle validée — 21/12/2026

| Sujet | Décision |
|---|---|
| User | HWID aléatoire stable, sans e-mail ni mot de passe |
| Identité User | Firebase Authentication anonyme, liée au HWID |
| Preuve téléphone | Clé privée Android Keystore ; preuve signée vérifiée serveur |
| Parcours User | 4 étapes : HWID, partage au Revendeur, connexion, nom + code promo facultatif |
| Revendeur/Admin | Firebase Authentication e-mail + mot de passe au départ |
| TOTP | Obligatoire avant stocks d'argent et lancement commercial ; pas maintenant |
| Firebase | Spark, sans carte bancaire ni Blaze |
| Cloud Functions | Attendent accord Blaze ou backend privé approuvé |
| App Check | Préparation sans enforcement ; tester APK hors Play Store avant blocage |
| Android applicationId | com.vpntimbi.vpn_ti_mbi, vérifié dans le workflow Flutter |
| Anti-double HWID | Réservation atomique backend, aucune écriture client directe |
| VPN | VLESS/REALITY signée côté serveur ; hors Phase 1 |

Sans backend de confiance, les recharges, stocks, changements de quotas, réservations HWID et suspensions financières restent désactivés. Ne jamais afficher une opération comme réussie sans exécution serveur.


## 8. Configuration Firebase fournie et vérifiée — 21/12/2026

| Sujet | Valeur |
|---|---|
| Projet Firebase | vpn-ti-mbi-facf5 |
| Numéro de projet | 819124874646 |
| Application Android | VPN TI MBI Android |
| Package Android | com.vpntimbi.vpn_ti_mbi |
| Plan | Spark gratuit, sans carte bancaire |
| Firestore | (default), eur3, Production |
| Auth User | Anonyme activée |
| Auth Revendeur/Admin | E-mail + mot de passe activés |
| Configuration source dans GitHub | firebase/google-services.json |

Le fichier de configuration a été contrôlé : le project_id et le package correspondent. Il est copié par GitHub Actions vers android/app/google-services.json après génération des fichiers Android, et le plugin Google Services est appliqué par le script de configuration.

Cette configuration client Firebase n'est pas une clé privée serveur. Aucun compte de service, mot de passe, jeton privé ou clé de signature serveur n'est stocké dans le dépôt.

## 9. Phase 1 — état du code en cours
- Firebase Core et Firebase Authentication sont branchés dans l'application Flutter.
- L'application doit ouvrir automatiquement une session anonyme User.
- Le HWID est un UUID aléatoire stable par installation, protégé par flutter_secure_storage / Android Keystore.
- Copier et Partager le HWID sont prévus dans l'onboarding.
- Le nom et le code promo facultatif sont enregistrés localement, pas dans Firestore.
- Les opérations de stock, quotas, codes, recharges et VPN restent bloquées sans backend sécurisé.
- La preuve signée par clé privée Android, l'association HWID/UID côté serveur et l'écriture Firestore sont des étapes distinctes qui restent à faire.
- Aucun achat ni passage à Blaze n'est autorisé sans prix et accord explicite.


## 10. Correction de compatibilité des dépendances — 21/12/2026
- Le run 54 a révélé un conflit de résolution entre `share_plus 11.1.0` (win32 5.x) et `flutter_secure_storage 11.2.0` (win32 6.x via le sous-package Windows).
- Décision technique sans changement fonctionnel : utiliser `share_plus 13.3.1`, qui accepte win32 6.x et reste compatible avec le Flutter stable du workflow.
- Le plugin Google Services Gradle est porté à 4.6.0 selon la documentation Firebase Android actuelle.
- Aucun test n'est supprimé ou réduit. Le build complet doit être relancé.


## 11. Migration Flutter 3.50 — interface Material
- Flutter 3.50 déprécie `package:flutter/material.dart` au profit du package officiel autonome `material_ui`.
- La Phase 1 migre l'import de l'application vers `package:material_ui/material_ui.dart` et ajoute `material_ui ^1.0.0`.
- Cette migration conserve les composants Material et évite de laisser une dépendance sur l'ancienne bibliothèque intégrée au SDK.


## 8. Correction HWID stable — 23/12/2026

- Le test réel de l'APK run 59 a montré qu'effacer les données générait un nouvel UUID. La cause était le HWID aléatoire rangé dans le stockage de l'application.
- Décision corrigée : calculer le HWID depuis ANDROID_ID dans Kotlin natif, SHA-256 avec le préfixe applicatif `VPN_TI_MBI_HWID_V1|`. Ne jamais transmettre ANDROID_ID brut.
- Même valeur attendue après effacement des données et réinstallation de la même application signée avec le même certificat, sous réserve du comportement Android/OEM.
- Reset usine, changement d'appareil, changement de profil Android ou de certificat : nouveau HWID possible/attendu ; transfert contrôlé Admin ou Revendeur.
- Le préfixe SHA-256 est un sel de séparation public, pas un secret. HWID copiable, ne vaut pas preuve.
- La clé de preuve Android Keystore n'est pas encore implémentée dans le code actuel. Après perte de cette clé, récupération serveur obligatoire avant rattachement d'une nouvelle clé. Le seul HWID ne donne jamais accès aux Go.
- L'UID Firebase anonyme peut lui aussi changer après effacement des données. Le rattachement au compte antérieur attend le backend sécurisé ; aucune opération Go n'est activée.

## 12. Signature Android permanente — 24 décembre 2026

- Certificat de publication créé par le propriétaire sur Android : fichier privé `vpn-ti-mbi-release.jks`, alias `vpn-ti-mbi-release`, validité déclarée jusqu'en 2054.
- Le fichier et ses mots de passe restent hors du dépôt. Les secrets GitHub Actions sont `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD` et `ANDROID_KEY_ALIAS`.
- Empreinte SHA-1 : `26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3`.
- Empreinte SHA-256 : `BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16`.
- Le workflow doit obligatoirement signer chaque APK Release avec ce certificat, vérifier les empreintes du fichier APK et échouer si un secret manque ou si une empreinte diffère. Aucun fallback de signature de test.
- Le HWID pourra changer lors de la première installation de l'APK portant ce nouveau certificat. Après cela, les builds futurs doivent conserver le même certificat. Android peut toujours modifier ANDROID_ID après reset usine ou changement d'appareil/profil.
- Aucun vrai client ni vrai Go avant le test physique de l'APK signé et la stabilité du HWID après effacement des données et réinstallation.
- Détails techniques et procédure : [docs/13-SIGNATURE-ANDROID.md](13-SIGNATURE-ANDROID.md).


## 13. Décisions du propriétaire — écrans et dépôt public — 26/12/2026

- Les 14 écrans User de la version 0.9.14+24 ont été testés sur téléphone et validés par le propriétaire.
- Le design est fermé. Ne plus demander de test visuel et ne modifier aucun écran sans demande explicite.
- Le dépôt reste public volontairement afin de conserver les builds GitHub Actions gratuits.
- Le dépôt sera rendu privé avant l'ajout de code serveur sensible. Aucun secret serveur ne doit être committé entre-temps.
- Prochaine priorité : modèles de données Firestore, règles restrictives et tests automatiques de comptabilité sans vraies opérations.
- Les opérations réelles restent bloquées jusqu'à la mise en place d'un backend de confiance et au choix du financement Blaze ou VPS.


## Décision — moteur VPN Android

- Retenir Xray-core via libXray officiel XTLS.
- VLESS + REALITY reste le protocole prévu.
- Construire le moteur depuis les sources épinglées dans GitHub Actions, sans committer l'AAR.
- Respecter MIT pour libXray et MPL-2.0 pour Xray-core.
- Aucun tunnel réel avant profil signé et serveur. Aucun faux état Protégé ou compteur.

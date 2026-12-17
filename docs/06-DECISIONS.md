# Décisions du projet

**But du fichier :** conserver les choix validés, les choix non retenus et les questions encore ouvertes.
**Dernière mise à jour : 17 décembre 2026**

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
- Région Firebase.
- Moyens de paiement OVH et vérification d'identité disponibles depuis le pays du propriétaire.
- Fréquence et rétention des sauvegardes.
- Nom exact du workflow GitHub Actions et de l'artefact APK.

## 5. État des validations et achats

- Architecture de départ : VALIDÉE le 17/12/2026.
- Budget de départ : VALIDÉ comme estimation le 17/12/2026.
- VPS : NON ACHETÉ.
- Services Firebase payants : NON ACTIVÉS volontairement à ce stade.
- Développement de l'application : NON COMMENCÉ.

## Prochaine étape

Mettre ce journal à jour dès qu'une décision change. Ne jamais convertir un point À DÉCIDER en décision sans accord.

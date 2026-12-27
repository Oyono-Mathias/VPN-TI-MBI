# Conception du backend sécurisé — VPN TI MBI

**Conception uniquement : aucun VPS acheté, aucune facturation Blaze activée, aucune opération réelle autorisée.**

## 1. Conseil provisoire

Garder Firestore comme registre officiel des soldes et préparer une API privée sur le VPS VPN existant, si les tests de charge et l'audit de sécurité confirment qu'il a assez de ressources. Cela évite de payer un deuxième serveur. L'API et Xray devront rester dans des processus séparés, avec droits minimaux, pare-feu, sauvegardes et surveillance.

Firebase Blaze + Cloud Functions est plus simple à exploiter car Google gère l'exécution, mais il faut activer la facturation Google et accepter une facture variable. Aucun choix n'est fait sans ton accord.

## 2. Comparaison et prix

| Sujet | Firebase Blaze + Cloud Functions | API privée sur VPS |
|---|---|---|
| Prix | Pas de forfait fixe Cloud Functions ; facturation selon appels, calcul et réseau. Quotas gratuits mensuels puis dépassement payant. | OVH VPS-2 France : 8,65 €/mois TTC, environ 5 675 FCFA, si serveur dédié. Si API et VPN partagent le VPS déjà payé : pas de deuxième loyer, mais ressources partagées. |
| Paiement | Compte Google Cloud avec facturation et moyen de paiement accepté. | Paiement mensuel du fournisseur ; moyen accepté et vérification d'identité à confirmer au panier. |
| Facilité | Google gère les serveurs et la montée en charge. | Il faut installer et maintenir Ubuntu, API, pare-feu, mises à jour, sauvegardes et alertes. |
| Risque de facture | Usage au-delà des quotas, stockage, réseau ou services associés. Une alerte budget ne bloque pas automatiquement la facture. | Loyer plus prévisible, mais options, sauvegardes et incidents peuvent coûter plus. |
| Panne | Dépend de Google et de la région. | Si l'API et Xray sont sur le même VPS, une panne coupe les deux. |
| Sécurité | IAM, identité de service et règles d'accès à configurer. | Contrôle direct, mais toute erreur système est à notre charge. |

### Repères officiels consultés le 27/12/2026

- Cloud Functions Blaze : premiers 2 millions d'appels/mois, 400 000 Go-secondes, 200 000 secondes CPU et 5 Go de sortie Internet indiqués gratuits chaque mois. Au-delà, facturation selon région et usage. Les appels supplémentaires sont indiqués à 0,40 $ par million et la sortie réseau à 0,12 $/Go dans la grille consultée. Firestore possède ses propres quotas et tarifs.
- OVHcloud VPS-2 : 4 vCores, 8 Go RAM, 75 Go NVMe, trafic annoncé illimité, jusqu'à 1 Gbit/s, sauvegarde hebdomadaire incluse ; 8,65 € TTC/mois affichés.
- Conversion indicative : 1 € ≈ 656 FCFA. Le prix exact, le pays de datacenter, les taxes et les moyens de paiement sont à confirmer avant achat.

Sources :
- https://firebase.google.com/docs/functions/faq-and-troubleshooting
- https://firebase.google.com/pricing
- https://www.ovhcloud.com/fr/vps/

## 3. Ce que tu devras payer et faire

**Avec Blaze :** tu devras toi-même lier le projet à un compte de facturation Google, confirmer le moyen de paiement accepté, configurer les alertes et surveiller chaque facture. Cloud Functions peut coûter 0 € si l'usage reste dans les quotas gratuits ; dépassement et autres produits peuvent être facturés.

**Avec VPS :** tu devras toi-même commander et payer le serveur en France ou Allemagne. Le prix de référence dédié est 8,65 €/mois TTC (environ 5 675 FCFA). Si on partage le VPS VPN, le supplément d'hébergement peut être nul, mais le risque de panne commune et la charge augmentent. Je préparerai l'installation et les mises à jour ; tu ne dois jamais envoyer ton mot de passe dans le chat.

## 4. Architecture

- Application Flutter : envoie des demandes HTTPS, ne change jamais les soldes.
- Firebase Authentication : User anonyme ; Revendeur/Admin avec connexion protégée et TOTP.
- API privée : vérifie le jeton Firebase, le rôle, l'état, les limites et l'identifiant unique de requête.
- Firestore : registre officiel des utilisateurs, stocks, codes, recharges et historiques.
- Xray : exécute les profils ; seul l'agent serveur autorisé peut ajouter, suspendre ou retirer un client.
- Secrets et clés privées : serveur uniquement, jamais dans l'APK, Firestore public ou GitHub.

Les règles Firestore refusent les écritures directes des applications. Le backend utilise un compte de service avec permissions minimales.

## 5. Opérations obligatoirement transactionnelles

Chaque opération est atomique : toutes les écritures réussissent ensemble ou aucune ne passe.

1. **Recharge revendeur :** vérifier Admin actif, montant positif en octets, mettre à jour le stock et historiser avant/après.
2. **Créer un code :** vérifier stock disponible, déplacer le montant vers gelé, créer un code aléatoire unique, enregistrer auteur, montant, durée et dates.
3. **Utiliser un code :** vérifier actif, non expiré, non utilisé, associer le HWID et transférer le montant gelé au User. Une seconde utilisation est refusée.
4. **Activer HWID :** réserver le HWID une seule fois, vérifier le revendeur, éviter deux attributions concurrentes et vérifier la preuve de possession de la clé Android.
5. **Compter les Go :** accepter les compteurs du serveur authentifié, pas les chiffres déclarés par le téléphone. Stocker les octets cumulés.
6. **Couper à zéro :** si quota restant = 0, date dépassée ou compte bloqué, désactiver le client Xray, confirmer et historiser.
7. **Modifier/annuler sous 24 h :** vérifier auteur, heure et part consommée ; rendre seulement la partie non consommée. La part consommée ne revient jamais.
8. **Transférer :** vérifier le solde, débiter et créditer dans la même transaction, écrire l'historique.
9. **Bloquer :** vérifier le rôle Admin, empêcher toute nouvelle opération et garder l'historique.

Chaque demande porte un identifiant unique. Une demande renvoyée après une coupure réseau retrouve son résultat initial et ne crédite pas deux fois.

## 6. Collections Firestore

- `users` : HWID, UID, nom, quota total/restant/consommé en octets, expiration, état, revendeur.
- `revendeurs` : identité, état, stock restant/alloué/gelé/distribué en octets, nombre de clients.
- `codes` : empreinte du code, montant en octets, durée, auteur, état, utilisateur/HWID et dates.
- `recharges` : auteur, destinataire, montant en octets, durée, part consommée, état et limite de 24 h.
- `serveurs_vpn` : nom, pays, adresse, état, charge et visibilité ; aucun secret.
- `reglages` : paramètres non secrets.
- `notifications` : messages à afficher.
- `logs_admin` : acteur, action, cible, date, raison, valeurs avant/après et identifiant d'opération.

Les quotas sont des nombres entiers d'octets. Un Go commercial doit suivre une seule convention de conversion documentée. Un document Firestore est limité à 1 Mio ; l'historique doit être séparé en documents.

## 7. Sécurité et tests obligatoires

- Deux utilisations simultanées d'un code ne donnent qu'un crédit.
- Une même requête répétée ne double jamais une recharge.
- Aucun stock ou quota ne peut être modifié partiellement.
- User voit seulement ses données ; Revendeur ses clients et codes ; Admin selon son rôle attribué côté serveur.
- Les écritures directes du client restent refusées.
- Chaque changement garde acteur, date, cible, montant et soldes avant/après.
- Les compteurs sont vérifiés côté serveur ; remise à zéro et incohérences détectées.
- Coupure réelle à zéro, expiration ou blocage, puis test réseau.
- Sauvegarde/restauration, panne, alertes et limites de dépenses testées.

## 8. Décisions en attente

Le choix Blaze/VPS, le partage du VPS, le moyen de paiement, la convention exacte Go/octets et la politique de sauvegarde restent à valider. Aucun achat ni changement de forfait n'est autorisé par cette conception.

**Pas de recharge réelle, pas de code commercial, pas d'activation User, pas de VPN réel.**

## Décision propriétaire — hébergement initial

Le propriétaire valide que l'API privée et le serveur VPN/Xray partagent le même VPS au démarrage. Firestore demeure le registre officiel. L'API et Xray doivent être isolés en processus, droits et ports. Un test de charge et un audit précèdent toute ouverture commerciale. Risque accepté à ce stade : une panne ou saturation du VPS peut affecter simultanément API et VPN.

Aucun VPS n'a été acheté et Firebase Blaze n'a pas été activé. Cette décision ne constitue pas une autorisation de dépense.

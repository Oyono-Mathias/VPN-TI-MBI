# Budget et coûts du projet

**But du fichier :** conserver les coûts de référence, limites gratuites et règles d'autorisation des dépenses.
**Dernière mise à jour : 17 décembre 2026**

## 1. Budget de départ validé

| Service | Budget de référence | État |
|---|---:|---|
| OVH France VPS-2 | 8,65 € TTC/mois, environ 5 675 FCFA | Choisi, non acheté |
| Firebase | Gratuit dans les quotas disponibles ; Blaze à l'usage pour les services concernés | Payant non activé |
| Firebase Hosting | Gratuit dans les limites prévues | À configurer |
| GitHub Actions | Allocation incluse selon les limites du compte | Dépôt existant |
| Nom de domaine | Facultatif, prix à décider | Non acheté |

Le budget de départ visé est donc environ 8,65 €/mois (5 675 FCFA) pour le VPS, plus toute consommation Firebase éventuelle. Ce n'est pas une garantie que Firebase restera gratuit.

## 2. OVH France VPS-2

Offre de référence au moment de la validation :
- 4 vCores ;
- 8 Go RAM ;
- 75 Go NVMe ;
- bande passante publique annoncée à 1 Gbit/s ;
- trafic annoncé illimité ;
- sauvegarde hebdomadaire ;
- prix de référence : 7,21 € HT, soit 8,65 € TTC par mois.

La conversion FCFA est approximative. Le prix final doit être revérifié au paiement. Les performances et la latence vers le Cameroun et la Centrafrique doivent être testées ; le débit annoncé n'est pas une garantie de débit réel depuis chaque opérateur mobile.

## 3. Firebase

Les quotas gratuits sont limités et peuvent évoluer. Références de départ à revérifier avant production :
- Firestore : 1 Gio de stockage, 10 Gio de sortie réseau par mois, 20 000 écritures par jour et 50 000 lectures par jour dans le palier gratuit indiqué.
- Cloud Functions : palier gratuit indiqué de 2 millions d'invocations par mois, avec limites de calcul et de réseau.
- Firebase Hosting : palier gratuit indiqué de 10 Go de stockage et 10 Go de transfert par mois.

Le plan Blaze facture selon l'usage. Une alerte de budget avertit mais ne bloque pas automatiquement la facture. Surveiller les coûts, limiter les opérations inutiles et prévoir des protections applicatives.

## 4. GitHub Actions

Le dépôt est privé. GitHub fournit une allocation incluse selon le compte et les règles applicables. Un dépassement peut générer des coûts selon le type de compte et de runner. Le temps de build dépend du workflow et de la fréquence des constructions. Vérifier les limites actuelles avant d'augmenter les builds.

## 5. Domaine

Un domaine personnalisé n'est pas nécessaire au début. Firebase Hosting fournit une adresse d'hébergement et HTTPS. Le domaine pourra être acheté plus tard après validation.

## 6. Paiement et vérification d'identité

Ne pas supposer qu'un moyen de paiement particulier est accepté depuis le pays du propriétaire. Vérifier les moyens de paiement, taxes et éventuelles vérifications d'identité directement chez le fournisseur avant achat. Ne jamais placer de carte, pièce d'identité ou donnée de paiement dans les documents GitHub.

## 7. Règle avant toute dépense

Avant un achat ou une activation payante, présenter le service exact, le fournisseur et pays, prix mensuel/annuel, équivalent FCFA, trafic inclus et limites, moyens de paiement et vérifications à confirmer. Attendre ensuite l'accord explicite du propriétaire.

Le VPS n'est pas acheté. Ne pas l'acheter sans nouvelle autorisation. Aucun service payant ne doit être activé sans accord.

## Prochaine étape

Revérifier les tarifs officiels au moment où le propriétaire décidera de lancer les services payants.


## 8. Démarrage Firebase sans carte — forfait Spark (vérifié le 21/12/2026)

Le projet commence sur Spark, sans liaison à un compte de facturation.

### Fonctions utilisables sans Blaze
- Firebase Authentication : connexion anonyme et e-mail/mot de passe, dans les limites applicables.
- Firestore : quotas gratuits, notamment 1 Gio de stockage, 20 000 écritures/jour et 50 000 lectures/jour selon les limites publiées ; vérifier les tarifs officiels avant usage.
- Règles Firestore : écriture, déploiement et tests possibles.
- App Check : préparation possible, enforcement désactivé.
- Firebase Hosting : usage gratuit dans les limites Spark applicables.

### Fonctions bloquées sans Blaze
- Déploiement Cloud Functions Firebase : nécessite Blaze.
- Services Google Cloud payants associés : non disponibles sur Spark.
- Pour utiliser Cloud Functions, présenter les coûts et obtenir l'accord avant de lier un compte de facturation.

### Conséquence sécurité
Sur Spark, nous pouvons développer les connexions, la structure Firestore, les règles et les écrans de lecture autorisée. Une recharge, un mouvement de stock, une réservation anti-double HWID, un changement de rôle privilégié ou une suspension financière exige un backend de confiance. Sans Cloud Functions ou serveur privé équivalent, ces opérations restent désactivées. Ne jamais les remplacer par des écritures client directes.

Un backend sur VPS est une alternative, mais implique un serveur payant et sa maintenance. Ne pas l'acheter sans prix détaillé et accord.

Références officielles à revérifier :
- https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- https://firebase.google.com/docs/auth
- https://firebase.google.com/docs/firestore/pricing

Les quotas et tarifs peuvent changer. Aucun achat ni carte demandés dans la Phase 1 initiale.


## 9. Comparaison backend Firebase Blaze / VPS — 27 décembre 2026

Voir [docs/17-BACKEND-SECURISE.md](17-BACKEND-SECURISE.md).

- Blaze : quotas gratuits Cloud Functions indiqués à 2 millions d'appels, 400 000 Go-secondes, 200 000 secondes CPU et 5 Go de sortie Internet par mois ; dépassement facturé. Le compte de facturation doit être lié ; une alerte ne bloque pas automatiquement une facture.
- OVH VPS-2 : 8,65 € TTC/mois (environ 5 675 FCFA), 4 vCores, 8 Go RAM, 75 Go NVMe, trafic annoncé illimité et jusqu'à 1 Gbit/s. Prix affiché sur la page officielle consultée le 27/12/2026 ; vérifier pays et total au panier.
- Si l'API partage le VPS VPN, le coût de location supplémentaire peut être nul, mais ressources et risques de panne sont partagés.
- Aucun Blaze activé et aucun VPS acheté. Ces prix ne sont pas une autorisation de dépense.

## Décision d'hébergement du backend — 27 décembre 2026

Le propriétaire a choisi le même VPS que le VPN au démarrage pour héberger aussi l'API privée. Pas de deuxième serveur initialement, sous réserve de capacité suffisante, isolation et tests de charge. Risque : panne commune VPN/backend. Aucun VPS acheté, aucune activation Blaze.

# Cahier des charges — Rôle Admin

**But du fichier :** définir le panneau d'administration qui contrôle le système VPN TI MBI.
**Dernière mise à jour : 17 décembre 2026**

## 1. Présentation générale

L'Admin contrôle l'ensemble du système. User, Revendeur et Admin utilisent le même serveur, la même base de données, les mêmes HWID logiques, quotas et codes. Le panneau est un site web mobile-first, utilisable sur téléphone et ordinateur, avec un thème sombre.

## 2. Connexion et sécurité

- Connexion Admin sécurisée via Firebase Authentication.
- Rôles et permissions contrôlés côté serveur.
- Prévoir des sous-administrateurs avec permissions limitées si cette fonction est activée.
- Aucun mot de passe en clair.
- Toute action importante est enregistrée dans les logs.
- Les actions destructrices sont remplacées par blocage, désactivation ou annulation historisée.
- Les secrets des serveurs ne sont jamais exposés dans le navigateur.

## 3. Tableau de bord

Afficher les indicateurs utiles : nombre de Users et Revendeurs, comptes actifs/bloqués/expirés, quotas distribués et consommés, stocks alloués/disponibles/gelés/distribués, codes créés/utilisés/annulés/disponibles, état et charge des serveurs, activité récente et alertes. Tous les chiffres doivent venir des données réelles et correspondre aux registres.

## 4. Menu Admin

1. Tableau de bord
2. Revendeurs
3. Clients
4. Codes
5. Historique
6. Serveurs VPN
7. Règles
8. Promo
9. Notifications
10. Réglages
11. Mises à jour
12. Logs

## 5. Gestion des Revendeurs

L'Admin peut créer et consulter les comptes, activer/bloquer/désactiver, allouer ou retirer du stock selon les règles, consulter les quantités allouées/restantes/gelées/distribuées, voir les clients, codes, historiques et nombre de clients. Toute modification de stock passe par transaction et registre de mouvements.

## 6. Gestion des Users / clients

L'Admin peut consulter les comptes et HWID logique, quota total/restant, consommation, expiration, statut, Revendeur lié, version et activité. Il peut bloquer/réactiver un compte et réassocier un appareil selon une procédure sécurisée. Un client n'est jamais supprimé définitivement.

## 7. Gestion des codes

Consulter le code, montant, durée, créateur, statut, dates et utilisation. Distinguer au minimum les états créé/réservé, utilisé, annulé et expiré/invalide selon la logique finale. Un code utilisé ne peut pas être réactivé ni effacé. Un code non utilisé annulé restitue le stock gelé si la transaction est valide.

## 8. Historique global

Consulter et filtrer recharges, création/utilisation/annulation de codes, transferts, allocations/retraits de stock, modifications/annulations sous 24 heures, blocages/réactivations, changements de paramètres et événements de sécurité.

Chaque entrée conserve acteur, date, cible, montant, valeurs avant/après, résultat et motif si nécessaire. Aucun historique n'est supprimé définitivement.

## 9. Serveurs VPN

Gérer les informations : nom, pays, adresse publique, statut, charge, visibilité et disponibilité Auto. Le premier serveur prévu est en France. Aucun second VPS n'est prévu au démarrage.

Les clés privées, identifiants d'administration et secrets Xray restent dans l'environnement serveur sécurisé. Les documents Firestore visibles par les clients et le panneau ne contiennent aucun secret. Auto sélectionne uniquement les serveurs actifs. Avec un seul serveur, aucune redondance n'existe.

## 10. Règles et durées

L'Admin gère les durées autorisées, durée automatique et règles de forfait. Les valeurs initiales restent À DÉCIDER. Les règles sont appliquées côté Cloud Functions, pas seulement dans l'interface.

## 11. Promotions

Prévoir les codes promo et bonus : activation, montant/avantage, période, limites d'utilisation et historique. Les règles exactes sont À DÉCIDER avant implémentation.

## 12. Notifications

L'Admin peut envoyer des notifications aux Users, Revendeurs ou groupes ciblés. Conserver auteur, date, contenu, public ciblé et résultat d'envoi.

## 13. Réglages

Prévoir Telegram, support, durée automatique, bonus promotionnels, DNS, version minimale/actuelle de l'application et mode maintenance. Les valeurs non confirmées sont À DÉCIDER.

## 14. Mises à jour

Informer les utilisateurs d'une nouvelle version, rendre une version obligatoire si nécessaire et afficher les informations de mise à jour. La signature et la distribution APK doivent être sécurisées. Aucune clé de signature dans le dépôt ou les documents.

## 15. Logs, sécurité et sauvegardes

Enregistrer connexions, opérations sensibles, refus, changements de permissions et erreurs importantes. Prévoir sauvegardes et procédure de restauration. Fréquence, rétention et coût : À DÉCIDER.

## 16. Sous-administrateurs

Prévoir des rôles Admin limités si activés. Les permissions sont vérifiées côté serveur. Les droits délégués restent À DÉCIDER.

## Prochaine étape

Vérifier ce cahier avec le cahier Admin source avant de construire le panneau.


## 17. Gardien et alertes de sécurité

Le panneau Admin comprend une vue Gardien avec les alertes de sécurité :
- sessions simultanées par compte ;
- nombre d'adresses IP distinctes sur une période ;
- octets envoyés/reçus et vitesse d'envoi ;
- tentatives BitTorrent reconnues et domaines bloqués ;
- quota et expiration.

Afficher le compte, son HWID, le Revendeur créateur, le serveur, les mesures, le motif, la réaction automatique et l'heure. L'Admin peut ouvrir le dossier, confirmer une suspension ou lever une sanction. Chaque décision est historisée.

Le Gardien applique une réaction progressive : observer, ralentir, suspendre le client Xray, avertir l'Admin. Les seuils sont configurables et testés ; une simple modification d'IP ne doit pas suffire à bloquer.

## 18. Origine du client

Dans la liste et la fiche de chaque client, afficher clairement :
- nom/identifiant du Revendeur créateur ;
- identifiant interne du Revendeur ;
- date de création ;
- historique des changements d'association, s'il y en a.

Le champ d'origine initiale `created_by_reseller_id` est conservé et ne doit pas être remplacé lors d'une réassociation. Si le client a été créé par l'Admin, afficher « Créé par Admin ».

## 19. Règles acceptées et sanctions Revendeur

- Consulter les versions des règles User et Revendeur et les dates d'acceptation.
- Voir les Revendeurs n'ayant pas accepté la version obligatoire.
- En cas de violation confirmée, suspendre le panneau et les opérations du Revendeur, puis geler le stock disponible/non distribué.
- Le gel conserve le montant et le registre ; il ne supprime ni Go ni historique.
- Les quotas déjà distribués aux clients restent enregistrés.
- Toute décision, motif, durée, auteur Admin et éventuelle levée de sanction est historisé.

La définition détaillée du Gardien, du filtrage Torrent et des tests est dans [docs/11-GARDIEN-ANTI-TORRENT.md](11-GARDIEN-ANTI-TORRENT.md).


## 20. Maquette mobile de consultation Admin

La maquette Android comporte un espace Admin de démonstration avec deux onglets :
- **Clients :** afficher le nom du client et le Revendeur créateur initial ; afficher « Créé par Admin » pour les clients créés par l'administration.
- **Alertes du Gardien :** présenter des exemples de compte suspect Torrent, compte ralenti, compte suspendu et Revendeur sanctionné avec stock gelé.

Ces éléments sont des exemples visuels uniquement. Le futur panneau Admin réel sera un site mobile-first et devra lire les données sécurisées du backend. Aucun faux exemple ne doit être présenté comme une alerte réelle.


## 21. Connexion Admin et contrôle HWID — architecture validée (21/12/2026)

- Connexion Admin par e-mail et mot de passe Firebase Authentication pour commencer.
- TOTP/Google Authenticator obligatoire avant les stocks d'argent et le lancement commercial ; à développer avant cette étape.
- L'Admin voit tous les HWID et les associations client/Revendeur, peut suspendre un compte, recharger, geler le stock d'un Revendeur et transférer un compte vers un nouveau HWID. Chaque opération doit être exécutée côté serveur et historisée.
- Le transfert HWID invalide l'ancienne association après vérification et conserve l'historique complet ; pas de double accès concurrent.
- Les rôles Admin sont attribués uniquement par un processus de confiance, jamais par auto-inscription ou champ modifiable côté navigateur.
- Sans backend de confiance, les opérations de stock, rechargement, suspension financière et transfert restent désactivées.

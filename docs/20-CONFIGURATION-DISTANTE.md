# Configuration distante VPN TI MBI — étape 1 corrigée

**État : règles corrigées dans le dépôt ; aucun déploiement Firebase et aucune étape 2.**
**Date : 29 décembre 2026**

## 1. Identifiants obligatoirement versionnés

Chaque document de configuration porte sa version dans son identifiant Firestore. Une version nouvelle crée de nouveaux documents et ne remplace jamais les anciens.

| Collection | Version 68 | Version 69 |
|---|---|---|
| modes_connexion | `mtn_cm_01_v68` | `mtn_cm_01_v69` |
| serveurs_vpn | `fr_paris_v68` | `fr_paris_v69` |

Le champ `config_version` est un entier et doit correspondre au suffixe de l'identifiant. Les règles vérifient cette correspondance. Les documents v68 restent conservés après publication de v69.

## 2. Champs de `modes_connexion`

Tous les champs sont obligatoires. Aucun champ supplémentaire n'est accepté.

| Champ | Type | Valeurs / limite |
|---|---|---|
| nom_affiche | texte | 1 à 60 caractères |
| pays | texte | 1 à 40 caractères |
| code_pays | texte | CM, CF, FR, DE, TOUS |
| operateur | texte | MTN, Orange, Tous |
| protocole | texte | VLESS, WireGuard, Direct, Xray |
| sous_titre | texte | Request Tunnel, Direct, À étudier, Bientôt disponible, Disponible |
| ordre | entier | 0 ou plus |
| visible | booléen | true / false |
| actif | booléen | true / false |
| recommande | booléen | true / false |
| config_version | entier | 1 ou plus, égal à la version dans l'identifiant |

## 3. Champs de `serveurs_vpn`

Tous les champs sont obligatoires. Aucun champ supplémentaire n'est accepté.

| Champ | Type | Valeurs / limite |
|---|---|---|
| nom | texte | 1 à 40 caractères |
| pays | texte | 1 à 40 caractères |
| ville | texte | 0 à 40 caractères |
| statut | texte | en_ligne, hors_ligne, indisponible |
| ordre | entier | 0 ou plus |
| auto | booléen | true / false |
| visible | booléen | true / false |
| actif | booléen | true / false |
| config_version | entier | 1 ou plus, égal à la version dans l'identifiant |
| charge_niveau | texte | faible, moyen, plein |

Aucune adresse IP, aucun nom d'hôte, port, clé, token, mot de passe ou champ secret n'est prévu. Les règles refusent tout champ supplémentaire.

## 4. Publications : `current` et `draft`

La collection `config_publications` contient deux documents fixes :

- `current` reste toujours avec `statut = publiee`. Il indique la version utilisée par les téléphones.
- `draft` sert à préparer une version avec `statut = brouillon`. Seul l'Admin peut le lire.

| Champ | Type | Règle |
|---|---|---|
| version | entier | 1 ou plus |
| statut | texte | publiee pour current ; brouillon pour draft |
| publiee_at | timestamp ou null | timestamp obligatoire pour current ; null ou timestamp pour draft |
| message | texte | 0 à 160 caractères |
| min_app_version | entier | Exemple : 66 |

Il est interdit de mettre `current` en brouillon. Les téléphones continuent donc à lire la version publiée pendant la préparation.

### Publication de la version 69

1. Créer les documents `*_v69` de `modes_connexion`.
2. Créer les documents `*_v69` de `serveurs_vpn`.
3. Préparer `config_publications/draft` avec version 69 et statut brouillon.
4. Vérifier que les deux ensembles v69 sont complets et cohérents.
5. En dernier, modifier en une seule écriture `config_publications/current` : version 69, statut publiee, date de publication et version minimale entière.
6. Ne jamais supprimer les documents v68.

Le changement de current de 68 à 69 rend v69 visible aux téléphones. Pour revenir en arrière, remettre current à 68 en une seule écriture, après vérification des documents v68.

## 5. Création du premier Admin sans Blaze

Les règles reconnaissent l'Admin si `admins/{uid}` existe, si son champ `role` vaut `admin` et si `active` vaut `true`.

Le document est créé manuellement dans Firebase Console. L'application ne peut ni lire, ni créer, ni modifier, ni supprimer un document Admin, même utilisée par un Admin.

Champs du document :

| Champ | Type | Valeur |
|---|---|---|
| role | texte | admin |
| active | booléen | true |

### Étapes dans Firebase Console

1. Ouvrir https://console.firebase.google.com et choisir le projet VPN TI MBI.
2. Ouvrir **Authentication**, puis **Users**.
3. Repérer le compte qui servira de compte Admin et copier son UID. C'est l'identifiant du compte, pas son mot de passe.
4. Ouvrir **Firestore Database**, puis **Data**.
5. Créer la collection `admins`.
6. Comme ID du document, coller exactement l'UID.
7. Ajouter `role`, type **string/texte**, valeur `admin`.
8. Ajouter `active`, type **boolean/booléen**, valeur `true`.
9. Enregistrer.

Cela ne nécessite ni Blaze ni Cloud Functions. Il faut toutefois que le compte Google connecté à Firebase Console ait les droits de propriétaire ou d'éditeur du projet. Ne partage aucun mot de passe ni clé secrète.

## 6. Droits d'accès

- User connecté : lit les modes et serveurs visibles de la version publiée, ainsi que current publié.
- Revendeur connecté : mêmes droits de lecture que User ; toute écriture est refusée.
- User ou Revendeur non connecté : aucune lecture des modes, serveurs ou publications.
- Admin actif : peut lire les brouillons et écrire des modes, serveurs et publications, avec les champs, types et valeurs autorisés.
- Admin inactif ou document Admin absent : aucun droit Admin.
- Collection admins : personne ne la lit ou ne l'écrit depuis l'application, même Admin.
- Collection users : un utilisateur connecté peut lire uniquement son document précis avec get ; aucune liste n'est autorisée. Cela empêche un client de récupérer les documents de tous les utilisateurs.
- Les suppressions de modes, serveurs et publications sont refusées ; les versions précédentes sont conservées.

Les règles refusent les champs supplémentaires. Elles ne peuvent toutefois pas reconnaître toutes les formes possibles d'un secret caché dans un texte autorisé : les champs texte sont donc limités et aucun champ secret n'est prévu.

## 7. Requêtes du téléphone

1. Lire `config_publications/current`.
2. Récupérer son numéro de version.
3. Lire les modes et serveurs avec `visible == true` et `config_version == version publiée`.
4. Ne pas filtrer `actif`, car un élément inactif doit apparaître grisé.
5. Valider les deux ensembles avant de remplacer la dernière configuration locale.

Les règles Firestore ne sont pas des filtres : une requête sans les filtres requis est refusée en entier, pas partiellement exécutée.

## 8. Résultats attendus des 22 tests du simulateur

Ces résultats sont attendus, pas encore exécutés.

| N° | Cas | Résultat attendu |
|---:|---|---|
| 1 | User connecté lit un mode visible v68 lorsque current publie v68 | AUTORISÉ |
| 2 | User connecté lit un mode invisible v68 | REFUSÉ |
| 3 | User connecté lit un mode v69 alors que current publie v68 | REFUSÉ |
| 4 | User crée ou modifie un mode | REFUSÉ |
| 5 | Revendeur crée ou modifie un serveur | REFUSÉ |
| 6 | Admin actif écrit un mode avec champs autorisés et bons types | AUTORISÉ |
| 7 | Utilisateur non connecté lit un mode | REFUSÉ |
| 8 | User lit un mode visible publié mais actif=false | AUTORISÉ |
| 9 | User lit un serveur invisible | REFUSÉ |
| 10 | User lit un serveur visible publié mais actif=false | AUTORISÉ |
| 11 | User lit current lorsque son statut est brouillon | REFUSÉ |
| 12 | User lit current lorsque son statut est publiee | AUTORISÉ |
| 13 | User modifie current | REFUSÉ |
| 14 | Revendeur supprime un mode | REFUSÉ |
| 15 | Admin actif lit un document de configuration brouillon/non publié | AUTORISÉ |
| 16 | Compte connecté sans document Admin actif tente une écriture Admin | REFUSÉ |
| 17 | User demande la liste des modes sans filtre visible/version publiée | REFUSÉ |
| 18 | User demande les modes avec visible=true et config_version=version publiée | AUTORISÉ |
| 19 | Document admins/{uid} existe avec active=false ; ce compte tente d'écrire un mode | REFUSÉ |
| 20 | User tente de lire un document de la collection admins | REFUSÉ |
| 21 | User tente de lire config_publications/draft | REFUSÉ |
| 22 | Admin actif écrit un mode avec un champ secret supplémentaire | REFUSÉ |

## 9. Limites et état

- Règles Firestore corrigées dans le dépôt.
- Aucun déploiement Firebase.
- Les 22 cas sont des résultats attendus, pas des tests déjà exécutés dans le simulateur.
- Aucun document réel créé.
- Aucun écran NETWORK/SERVER ni étape 2 codé.
- Aucun VPS, Blaze, secret ou tunnel VPN réel utilisé.

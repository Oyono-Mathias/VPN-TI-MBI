# Configuration distante VPN TI MBI — étape 1 corrigée

**État : règles et documentation corrigées dans GitHub ; aucun déploiement Firebase et aucune étape 2.**
**Date : 30 décembre 2026**

## 1. Identifiants obligatoirement versionnés

Chaque document de configuration porte sa version dans son identifiant Firestore. Une nouvelle version crée de nouveaux documents et ne remplace jamais les anciens.

| Collection | Version 68 | Version 69 |
|---|---|---|
| modes_connexion | `mtn_cm_01_v68` | `mtn_cm_01_v69` |
| serveurs_vpn | `fr_paris_v68` | `fr_paris_v69` |

Le champ `config_version` est un entier et doit correspondre au suffixe `_vN` de l'identifiant. Les règles vérifient cette correspondance et lient chaque préfixe au nom exact du mode : par exemple `mtn_cm_01_v68` ne peut contenir que MTN Cameroun 01. Les documents v68 restent conservés après publication de v69. Il est interdit de réutiliser un identifiant d'une ancienne version pour écrire une nouvelle version.

## 2. Champs de `modes_connexion`

Tous les champs sont obligatoires. Aucun champ supplémentaire n'est accepté.

| Champ | Type | Valeurs autorisées |
|---|---|---|
| nom_affiche | texte | MTN Cameroun 01, MTN Cameroun 02, Orange Cameroun 01, Orange Cameroun 02, Centrafrique Mode 01, Centrafrique Mode 02, Direct |
| pays | texte | Cameroun, Centrafrique, Tous |
| code_pays | texte | CM, CF, TOUS |
| operateur | texte | MTN, Orange, Non confirmé, Tous |
| protocole | texte | Request Tunnel, Xray, VLESS, Direct, À étudier |
| sous_titre | texte | Request Tunnel, Direct, À étudier, Bientôt disponible, Disponible |
| ordre | entier | 0 ou plus |
| visible | booléen | true / false |
| actif | booléen | true / false |
| recommande | booléen | true / false |
| config_version | entier | 1 ou plus, égal à la version dans l'identifiant |

Les règles vérifient les combinaisons exactes suivantes :
- MTN Cameroun 01/02 : pays Cameroun, code CM, opérateur MTN.
- Orange Cameroun 01/02 : pays Cameroun, code CM, opérateur Orange.
- Centrafrique Mode 01/02 : pays Centrafrique, code CF, opérateur « Non confirmé ». Cela indique que l'opérateur réel n'est pas encore renseigné.
- Direct : pays Tous, code TOUS, opérateur Tous et protocole Direct.

Pour les modes autres que Direct, les protocoles autorisés sont Request Tunnel, Xray, VLESS ou À étudier ; le protocole Direct est réservé au mode Direct. Xray est le logiciel qui fait fonctionner le tunnel ; VLESS est un protocole que ce logiciel peut utiliser. Ce sont donc deux choses différentes.

## 3. Champs de `serveurs_vpn`

Pour ce test, seuls les serveurs France et Allemagne sont des documents. « Auto » n'est pas un document ni un nom de serveur : c'est un choix dans l'application.

| Champ | Type | Valeurs autorisées |
|---|---|---|
| nom | texte | France, Allemagne |
| pays | texte | France, Allemagne |
| ville | texte | Paris, Francfort |
| statut | texte | en_ligne, hors_ligne, indisponible |
| ordre | entier | 0 ou plus |
| visible | booléen | true / false |
| actif | booléen | true / false |
| config_version | entier | 1 ou plus, égal à la version dans l'identifiant |
| charge_niveau | texte | faible, moyen, plein |

Les combinaisons autorisées sont France / France / Paris avec un identifiant `fr_paris_vN`, ou Allemagne / Allemagne / Francfort avec un identifiant `de_francfort_vN`. Aucun champ `auto` n'est enregistré.

Dans l'application, Auto choisit parmi les serveurs visibles, actifs et en ligne celui qui a le plus petit `ordre`. Si aucun serveur ne répond à ces conditions, aucun serveur n'est choisi.

## 4. Publications : `current` et `draft`

La collection `config_publications` utilise deux documents fixes :

- `current` reste toujours avec `statut = publiee`. Il indique la version utilisée par les téléphones.
- `draft` sert à préparer une version avec `statut = brouillon`. Seul l'Admin actif peut le lire.

| Champ | Type | Valeurs / règle |
|---|---|---|
| version | entier | 1 ou plus |
| statut | texte | publiee pour current ; brouillon pour draft |
| publiee_at | timestamp | obligatoire pour current ; null ou timestamp pour draft |
| message | texte | vide, Configuration mise à jour, Nouvelle configuration disponible |
| min_app_version | entier | Exemple : 66, jamais du texte |

Les règles refusent toute tentative de mettre `current` en brouillon. Elles refusent aussi de publier une version si `draft` n'existe pas ou si sa version ne correspond pas à celle envoyée dans `current`. Les utilisateurs et revendeurs ne peuvent pas lire `draft`.

### Publication de la version 69

1. Créer les documents `*_v69` de `modes_connexion`.
2. Créer les documents `*_v69` de `serveurs_vpn`.
3. Préparer `config_publications/draft` avec version 69 et statut brouillon.
4. L'Admin vérifie que les deux ensembles v69 sont complets et cohérents.
5. En dernier, modifier `config_publications/current` en une seule écriture : version 69, statut publiee, date de publication et version minimale entière. Les règles vérifient que `draft` existe encore, porte le statut brouillon et annonce exactement la version 69.
6. Ne jamais supprimer les documents v68.

Pendant toute la préparation, `current` reste publié en version 68 : les téléphones continuent donc à utiliser v68. Pour revenir en arrière, remettre `current.version` à 68 en une seule écriture, sans recréer ni écraser les documents v68.

## 5. Création du premier Admin sans Blaze

Les règles reconnaissent l'Admin uniquement si `admins/{uid}` existe, si son champ `role` vaut `admin` et si son champ `active` vaut `true`.

Le document est créé manuellement dans Firebase Console. L'application ne peut ni lire, ni créer, ni modifier, ni supprimer un document Admin, même utilisée par un Admin.

Champs du document :

| Champ | Type | Valeur |
|---|---|---|
| role | texte | admin |
| active | booléen | true |

### Étapes dans Firebase Console sur Android

1. Ouvrir le navigateur du téléphone et aller sur https://console.firebase.google.com.
2. Se connecter avec le compte Google qui possède les droits sur le projet Firebase. Ne communiquer ce mot de passe à personne.
3. Choisir le projet VPN TI MBI.
4. Ouvrir **Authentication**, puis **Users**.
5. Repérer le compte qui servira de compte Admin. Si aucun compte n'existe encore, créer d'abord le compte depuis le parcours normal de connexion de l'application, puis revenir ici.
6. Copier son **UID**. C'est un identifiant, pas un mot de passe.
7. Ouvrir **Firestore Database**, puis **Data**.
8. Créer la collection `admins`.
9. Dans **Document ID**, coller exactement l'UID copié.
10. Ajouter le champ `role`, type **string**, valeur `admin`.
11. Ajouter le champ `active`, type **boolean**, valeur `true`.
12. Enregistrer le document.

Cela ne nécessite ni Blaze ni Cloud Functions. Il faut toutefois que le compte Google connecté à Firebase Console ait les droits de propriétaire ou d'éditeur du projet. Si tu ne vois pas les commandes de création, ton compte Google n'a pas les droits suffisants : ne tente pas de contourner cette protection.

## 6. Droits d'accès

- User connecté : lit les modes et serveurs visibles de la version publiée, ainsi que `current` publié.
- Revendeur connecté : mêmes droits de lecture que User ; toute écriture est refusée.
- User ou Revendeur non connecté : aucune lecture des modes, serveurs ou publications.
- Admin actif : peut lire les brouillons et écrire des modes, serveurs et publications, uniquement avec les champs, types et valeurs autorisés.
- Admin inactif ou document Admin absent : aucun droit Admin.
- Collection `admins` : personne ne la lit ou ne l'écrit depuis l'application, même Admin. Le contrôle Admin est fait directement par les règles avec `exists()` et `get()`.
- Collection `users` : un utilisateur connecté peut lire uniquement son propre document précis avec `get`. La lecture de liste (`list`) est interdite pour empêcher un client de parcourir ou récupérer les documents des autres utilisateurs.
- Les suppressions de modes, serveurs et publications sont refusées ; les versions précédentes sont conservées.

## 7. Requêtes du téléphone

1. Lire `config_publications/current`.
2. Récupérer son numéro de version.
3. Lire les modes et serveurs avec `visible == true` et `config_version == version publiée`.
4. Ne pas filtrer `actif`, car un élément inactif doit apparaître grisé.
5. Valider les deux ensembles avant de remplacer la dernière configuration locale.

Les règles Firestore ne sont pas des filtres : une requête sans les filtres requis est refusée en entier, pas partiellement exécutée.

## 8. Résultats attendus des 23 tests du simulateur

Ces résultats sont les résultats attendus à comparer au simulateur. Ils ne sont pas encore exécutés.

| N° | Cas | Résultat attendu |
|---:|---|---|
| 1 | User connecté lit un mode visible v68 lorsque current publie v68 | Autorisé |
| 2 | User connecté lit un mode invisible v68 | Refusé |
| 3 | User connecté lit un mode v69 alors que current publie v68 | Refusé |
| 4 | User crée ou modifie un mode | Refusé |
| 5 | Revendeur crée ou modifie un serveur | Refusé |
| 6 | Admin actif écrit un mode valide, par exemple MTN Cameroun 01 avec pays Cameroun, code CM, opérateur MTN | Autorisé |
| 7 | Utilisateur non connecté lit un mode | Refusé |
| 8 | User lit un mode visible publié mais actif=false | Autorisé |
| 9 | User lit un serveur invisible | Refusé |
| 10 | User lit un serveur visible publié mais actif=false | Autorisé |
| 11 | User lit current lorsque son statut est brouillon | Refusé |
| 12 | User lit current lorsque son statut est publiee | Autorisé |
| 13 | User modifie current | Refusé |
| 14 | Revendeur supprime un mode | Refusé |
| 15 | Admin actif lit un document de configuration brouillon/non publié | Autorisé |
| 16 | Compte connecté sans document Admin actif tente une écriture Admin | Refusé |
| 17 | User demande la liste des modes sans filtre visible et version publiée | Refusé |
| 18 | User demande les modes avec visible=true et config_version=version publiée | Autorisé |
| 19 | Document admins/{uid} existe avec active=false ; ce compte tente d'écrire un mode | Refusé |
| 20 | User tente de lire un document de la collection admins | Refusé |
| 21 | User tente de lire config_publications/draft | Refusé |
| 22 | Admin actif écrit un mode avec un champ secret supplémentaire | Refusé |
| 23 | Admin tente de publier current en version 69 alors que draft est en version 68 | Refusé |

## 9. Limites et état

- Règles et documentation corrigées dans le dépôt GitHub.
- Aucun déploiement Firebase.
- Les 22 cas ci-dessus sont des résultats attendus, pas des tests déjà exécutés dans le simulateur. Il reste à ajouter un test spécifique : publication refusée si la version de `draft` ne correspond pas à celle demandée dans `current`.
- Aucun document réel créé dans Firestore.
- Aucun écran NETWORK/SERVER ni étape 2 codé.
- Aucun VPS, Blaze, secret ou tunnel VPN réel utilisé.
- Les listes autorisées de noms, pays, villes, opérateurs et messages sont volontairement fermées. Si une nouvelle valeur doit être ajoutée plus tard, il faudra d'abord modifier les règles et faire valider cette modification.

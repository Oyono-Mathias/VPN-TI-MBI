# Configuration distante VPN TI MBI — étape 1 corrigée

**État : règles et documentation corrigées dans GitHub ; aucun déploiement Firebase et aucune étape 2.**
**Date : 30 décembre 2026**

## 1. Identifiants obligatoirement versionnés

Chaque document de configuration porte sa version dans son identifiant Firestore. Une nouvelle version crée de nouveaux documents et ne remplace jamais les anciens.

| Collection | Version 68 | Version 69 |
|---|---|---|
| modes_connexion | `mtn_cm_01_v68` | `mtn_cm_01_v69` |
| serveurs_vpn | `fr_paris_v68` | `fr_paris_v69` |

Le champ `config_version` est un entier et doit correspondre au suffixe `_vN` de l'identifiant. Les règles vérifient cette correspondance. Les documents v68 restent conservés après publication de v69. Il est interdit de réutiliser un identifiant d'une ancienne version pour écrire une nouvelle version.

## 2. Champs de `modes_connexion`

Tous les champs sont obligatoires. Aucun champ supplémentaire n'est accepté. Les champs texte sont limités à des valeurs autorisées pour éviter qu'une adresse, une clé ou un secret soit ajouté par erreur.

| Champ | Type | Valeurs autorisées |
|---|---|---|
| nom_affiche | texte | MTN Cameroun 01, MTN Cameroun 02, Orange Cameroun 01, Orange Cameroun 02, MTN Centrafrique 01, MTN Centrafrique 02, Orange Centrafrique 01, Orange Centrafrique 02, Direct |
| pays | texte | Cameroun, Centrafrique, France, Allemagne, Tous |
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

| Champ | Type | Valeurs autorisées |
|---|---|---|
| nom | texte | Auto, France, Allemagne, Paris, Francfort |
| pays | texte | France, Allemagne |
| ville | texte | vide, Paris, Francfort |
| statut | texte | en_ligne, hors_ligne, indisponible |
| ordre | entier | 0 ou plus |
| auto | booléen | true / false |
| visible | booléen | true / false |
| actif | booléen | true / false |
| config_version | entier | 1 ou plus, égal à la version dans l'identifiant |
| charge_niveau | texte | faible, moyen, plein |

Aucune adresse IP, aucun nom d'hôte, port, clé, token, mot de passe ou champ secret n'est prévu. Les règles refusent tout champ supplémentaire et les valeurs texte non autorisées.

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

## 8. Résultats attendus des 22 tests du simulateur

Ces résultats sont les résultats attendus. Ils ne sont pas encore exécutés dans le simulateur Firestore.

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

- Règles et documentation corrigées dans le dépôt GitHub.
- Aucun déploiement Firebase.
- Les 22 cas ci-dessus sont des résultats attendus, pas des tests déjà exécutés dans le simulateur. Il reste à ajouter un test spécifique : publication refusée si la version de `draft` ne correspond pas à celle demandée dans `current`.
- Aucun document réel créé dans Firestore.
- Aucun écran NETWORK/SERVER ni étape 2 codé.
- Aucun VPS, Blaze, secret ou tunnel VPN réel utilisé.
- Les listes autorisées de noms, pays, villes et messages sont volontairement fermées. Si une nouvelle valeur doit être ajoutée plus tard, il faudra d'abord modifier les règles et faire valider cette modification.

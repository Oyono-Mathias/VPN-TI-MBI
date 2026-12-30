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
| protocole | texte | VLESS, Request Tunnel, Direct, À étudier |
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

Pour les modes autres que Direct, les protocoles autorisés sont VLESS, Request Tunnel ou À étudier. Le protocole Direct est réservé au mode Direct. Xray est le moteur logiciel qui fait fonctionner le tunnel ; il n'est pas une valeur du champ `protocole`. VLESS est la méthode de connexion utilisée par ce moteur.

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
| min_app_version | entier | Numéro de build Android minimal, exemple : 151 |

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

## 8. Résultats vérifiés des 29 tests du simulateur

Les 29 tests ont été exécutés dans Firestore Emulator après la correction du test 26. Ils sont tous réussis : 29 réussis, 0 échoué.

| N° | Test | Attendu | Obtenu |
|---:|---|---|---|
| 1 | User lit un mode visible de la version publiée | Autorisé | Autorisé — réussi |
| 2 | User ne lit pas un mode invisible | Refusé | Refusé — réussi |
| 3 | User ne lit pas un mode d’une version non publiée | Refusé | Refusé — réussi |
| 4 | User ne crée ni ne modifie un mode | Refusé | Refusé — réussi |
| 5 | Revendeur ne crée ni ne modifie un serveur | Refusé | Refusé — réussi |
| 6 | Admin actif écrit un mode valide | Autorisé | Autorisé — réussi |
| 7 | Non connecté ne lit pas un mode | Refusé | Refusé — réussi |
| 8 | User lit un mode visible publié même si inactif | Autorisé | Autorisé — réussi |
| 9 | User ne lit pas un serveur invisible | Refusé | Refusé — réussi |
| 10 | User lit un serveur visible publié même si inactif | Autorisé | Autorisé — réussi |
| 11 | User ne lit pas current si son statut est brouillon | Refusé | Refusé — réussi |
| 12 | User lit current publié | Autorisé | Autorisé — réussi |
| 13 | User ne modifie pas current | Refusé | Refusé — réussi |
| 14 | Revendeur ne supprime pas un mode | Refusé | Refusé — réussi |
| 15 | Admin actif lit un document de configuration non publié | Autorisé | Autorisé — réussi |
| 16 | Compte connecté sans droit Admin ne peut pas écrire un mode | Refusé | Refusé — réussi |
| 17 | Vraie requête liste sans filtres visibles/version | Refusé | Refusé — réussi |
| 18 | Vraie requête liste visible=true et config_version=68 | Autorisé | Autorisé — réussi |
| 19 | Admin inactif ne peut pas écrire un mode | Refusé | Refusé — réussi |
| 20 | User ne lit aucun document de admins | Refusé | Refusé — réussi |
| 21 | User ne lit pas config_publications/draft | Refusé | Refusé — réussi |
| 22 | Admin ne peut pas écrire un mode avec un champ supplémentaire | Refusé | Refusé — réussi |
| 23 | Admin ne publie pas v69 si draft reste en v68 | Refusé | Refusé — réussi |
| 24 | User ne crée ni ne modifie son document dans admins | Refusé | Refusé — réussi |
| 25 | Admin actif écrit un serveur valide | Autorisé | Autorisé — réussi |
| 26 | Admin ne peut pas écrire un mode avec un mauvais identifiant | Refusé | Refusé — réussi |
| 27 | Admin ne peut pas écrire un mode avec une mauvaise combinaison pays/opérateur | Refusé | Refusé — réussi |
| 28 | User ne lit pas un serveur visible d’une mauvaise version | Refusé | Refusé — réussi |
| 29 | Non connecté ne lit pas un serveur visible publié | Refusé | Refusé — réussi |

## 9. Les quatre tests ajoutés après les 25 premiers

| Test | Pourquoi il a été ajouté |
|---:|---|
| 26 | Vérifier qu'un Admin ne peut pas choisir un identifiant de document qui ne correspond à aucun mode connu. Cela évite les documents mal nommés. |
| 27 | Vérifier qu'un Admin ne peut pas enregistrer un pays, un code pays et un opérateur qui ne correspondent pas. Cela évite une configuration incohérente. |
| 28 | Vérifier qu'un téléphone ne peut pas lire un serveur d'une version future qui n'est pas encore publiée. |
| 29 | Vérifier qu'un téléphone non connecté ne peut pas lire les serveurs, même s'ils sont visibles et publiés. |

Ces tests renforcent les contrôles d'identifiant, de cohérence des données, de version et de connexion.

## 10. Retour arrière — sauvegarde exacte de l'ancienne règle

La règle ci-dessous est la copie intégrale de l'ancien fichier `firestore.rules`, récupérée dans le commit GitHub `60c262ea545d988ff9803c30a928da28ad71166a`. Elle constitue la sauvegarde de retour arrière. Elle ferme les accès aux collections autres que le document personnel de l'utilisateur connecté ; elle autorise seulement la lecture de son propre document `users/{uid}`. Toutes les écritures directes du téléphone sont refusées.

**Ancien fichier — copie intégrale :**

```text
rules_version = '2';
service cloud.firestore {
  match /databases/$(database)/documents {
    function signedIn() {
      return request.auth != null;
    }

    // Le client ne peut lire que son propre document, identifié par UID Firebase.
    match /users/{userId} {
      allow get, list: if signedIn() && request.auth.uid == userId;
      // Toutes les écritures client sont interdites, y compris quota, statut et revendeur.
      allow create, update, delete: if false;

      // Aucune sous-collection n'est accessible tant que les droits précis
      // n'ont pas été ajoutés et testés avec le backend.
      match /{nested=**} {
        allow read, write: if false;
      }
    }

    // Codes, revendeurs, admins, recharges, historique et serveurs :
    // accès fermé par défaut. Le backend de confiance sera ajouté ensuite.
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

Pour revenir en arrière après une publication qui pose problème : ouvrir Firebase Console > Firestore Database > Rules, remplacer tout le contenu par le bloc ci-dessus, puis publier. Ne faire ce retour arrière que si un test important échoue et après avoir confirmé avec l'architecte. Cette sauvegarde ne contient aucune donnée Firestore.

## 11. Plan de déploiement — aucune action à faire maintenant

Le déploiement n'est pas autorisé à ce stade. Voici le plan qui sera suivi uniquement après ton accord séparé.

1. **Sauvegarde :** dans GitHub, ouvrir le dépôt VPN TI MBI, branche `main`, puis ouvrir `firestore.rules`. Copier tout le fichier dans une note privée du téléphone. Faire la même chose pour `docs/20-CONFIGURATION-DISTANTE.md`. Garder aussi les SHA des anciennes versions.
2. **Vérification :** contrôler que les deux fichiers modifiés sont bien ceux validés et que le test automatique est vert. Ne pas toucher à Firebase Console à cette étape.
3. **Déploiement des règles :** ce sera une action distincte. Sur téléphone, ouvrir Firebase Console, choisir le projet VPN TI MBI, ouvrir Firestore Database puis Rules. Sauvegarder le contenu affiché avant toute modification. Coller le contenu complet validé de `firestore.rules`, puis cliquer sur Publish uniquement après accord explicite.
4. **Contrôle :** vérifier que Firebase confirme la publication sans erreur. Tester ensuite les lectures autorisées et les refus attendus. Ne pas créer de documents avant cette vérification.
5. **Retour arrière :** si un test essentiel échoue, retourner dans Firestore Database > Rules, remettre le contenu de sauvegarde exact, puis cliquer sur Publish. Cela restaure les anciennes règles. Ne pas supprimer de données.
6. **Données :** les documents v68 seront créés seulement après validation des règles et avec les valeurs indiquées ci-dessous. La publication de `current` sera faite en dernier.

Important : ne clique pas sur Publish maintenant. Le dépôt GitHub et Firebase Console sont deux endroits différents. Modifier GitHub ne déploie pas automatiquement les règles Firestore.

## 12. Données v68 — création manuelle autorisée après publication et test de l’APK 151

Aucune adresse IP, aucun nom de domaine et aucun secret serveur ne sont inclus. Les documents ci-dessous sont une base prudente : les modes et serveurs restent inactifs tant que leur fonctionnement réel n'a pas été vérifié.

### Collection `modes_connexion`

Chaque document contient exactement ces 11 champs : `nom_affiche` (texte), `pays` (texte), `code_pays` (texte), `operateur` (texte), `protocole` (texte), `sous_titre` (texte), `ordre` (nombre entier), `visible` (vrai/faux), `actif` (vrai/faux), `recommande` (vrai/faux), `config_version` (nombre entier).

| ID du document | nom_affiche | pays | code_pays | operateur | protocole | sous_titre | ordre | visible | actif | recommande | config_version |
|---|---|---|---|---|---|---|---:|---|---|---|---:|
| `mtn_cm_01_v68` | MTN Cameroun 01 | Cameroun | CM | MTN | À étudier | À étudier | 1 | true | false | false | 68 |
| `mtn_cm_02_v68` | MTN Cameroun 02 | Cameroun | CM | MTN | À étudier | À étudier | 2 | true | false | false | 68 |
| `orange_cm_01_v68` | Orange Cameroun 01 | Cameroun | CM | Orange | À étudier | À étudier | 3 | true | false | false | 68 |
| `orange_cm_02_v68` | Orange Cameroun 02 | Cameroun | CM | Orange | À étudier | À étudier | 4 | true | false | false | 68 |
| `cf_mode_01_v68` | Centrafrique Mode 01 | Centrafrique | CF | Non confirmé | À étudier | À étudier | 5 | true | false | false | 68 |
| `cf_mode_02_v68` | Centrafrique Mode 02 | Centrafrique | CF | Non confirmé | À étudier | À étudier | 6 | true | false | false | 68 |
| `direct_v68` | Direct | Tous | TOUS | Tous | Direct | Direct | 7 | true | true | false | 68 |

Les deux modes Centrafrique restent inactifs et non recommandés parce que l'opérateur réel n'est pas confirmé. Tous les modes restent inactifs : choisir VLESS dans une future version ne prouvera pas à lui seul que le tunnel fonctionne.

### Collection `serveurs_vpn`

Chaque document contient exactement ces 9 champs : `nom`, `pays`, `ville`, `statut`, `ordre`, `visible`, `actif`, `config_version`, `charge_niveau`.

| ID du document | nom | pays | ville | statut | ordre | visible | actif | config_version | charge_niveau |
|---|---|---|---|---|---:|---|---|---:|---|
| `fr_paris_v68` | France | France | Paris | indisponible | 1 | true | false | 68 | faible |
| `de_francfort_v68` | Allemagne | Allemagne | Francfort | indisponible | 2 | true | false | 68 | faible |

Ces deux documents sont des emplacements de configuration, pas la preuve que des VPS existent ou sont joignables. Aucun champ d'adresse n'est ajouté.

**Cas Direct :** `actif=true` est retenu pour le test, car Direct signifie utiliser la connexion normale du téléphone sans tunnel VPN ni serveur. Cela n'active aucun serveur. L'application actuelle ne lit pas encore ces documents Firestore ; cette valeur ne change donc pas le comportement de l'APK actuel.

### Collection `config_publications`

Créer deux documents avec exactement les cinq champs : `version` (entier), `statut` (texte), `publiee_at` (date/heure), `message` (texte), `min_app_version` (entier).

`min_app_version=151` correspond au numéro de build Android de la dernière version VPN TI MBI confirmée installée : `0.9.18+151`. C'est le numéro après le signe `+`, pas une version d'Ursa. Le build Android plus récent n'a pas encore été validé. Le contrôle automatique de ce champ n'est pas encore branché dans l'application.

| ID | version | statut | publiee_at | message | min_app_version |
|---|---:|---|---|---|---:|
| `draft` | 68 | brouillon | null | Configuration mise à jour | 151 |
| `current` | 68 | publiee | date/heure réelle de publication | Configuration mise à jour | 151 |

Créer d'abord `draft`. Créer ou mettre à jour `current` en dernier, avec une vraie valeur date/heure au moment de la publication. Ne jamais publier `current` avant que les 7 modes et les 2 serveurs v68 soient présents et vérifiés.

## 13. État du projet

- FAIT : ancienne règle complète sauvegardée dans la section 10, avec son commit source exact ; règles Firestore publiées manuellement par le propriétaire du projet ; fichier `firestore.rules` vérifié ; les 29 tests Firestore Emulator sont réussis sur un commit contenant exactement le même fichier de règles ; test de l’APK `0.9.18+151` réussi sans problème ; accès direct des collections backend refusé par défaut.
- EN COURS : création manuelle des 11 documents v68 par le propriétaire, un document à la fois et dans l’ordre indiqué à la section 12. Le document 1 `modes_connexion/mtn_cm_01_v68` est en cours de création ; il doit être vérifié avant de passer au document 2.
- RESTE À FAIRE : vérifier les 11 documents ; créer `config_publications/current` en dernier avec `statut = publiee` et un vrai Timestamp ; ne pas commencer l’étape 2.
- BUILD 169 : échec du contrôle du code Flutter ; tests Flutter et APK non exécutés. À traiter après le contrôle des données v68, sans mélanger les deux sujets.

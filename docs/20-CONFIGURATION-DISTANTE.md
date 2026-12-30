# Configuration distante VPN TI MBI — schéma réel v68

**État : étape 1 terminée. Les règles de main ont été publiées manuellement dans Firebase par le propriétaire. La publication v68 est ouverte (`publier = true` dans `pub_v68` et `pub_v68_cm`). Le champ `actif` reste `false` et n'intervient pas dans l'autorisation.**
**Périmètre : Cameroun uniquement.**
**Version : 68.**

## 1. État réel confirmé

Les 11 documents v68 existent déjà dans le projet Firebase VPN TI MBI. Ils ont été créés manuellement. Ils doivent être conservés. Il ne faut ni les recréer ni les supprimer.

| Collection | Documents existants | Nombre |
|---|---|---:|
| `modes_connexion` | `mtn_cm_01_v68`, `mtn_cm_02_v68`, `orange_cm_01_v68`, `orange_cm_02_v68`, `orange_cm_03_v68`, `orange_cm_04_v68`, `orange_cm_05_v68` | 7 |
| `serveurs_vpn` | `srv_01_v68`, `srv_02_v68` | 2 |
| `config_publications` | `pub_v68`, `pub_v68_cm` | 2 |
| **Total** | | **11** |

Aucun document `current` ou `draft` n'est requis dans ce schéma. Les noms `orange_cm_03_v68`, `orange_cm_04_v68`, `orange_cm_05_v68`, `srv_01_v68`, `srv_02_v68`, `pub_v68` et `pub_v68_cm` sont les identifiants de référence. Les anciens identifiants de serveur et de publication ne doivent pas être utilisés.

## 2. Schéma exact de `modes_connexion`

Chaque document doit avoir exactement ces 11 champs. Les entiers Firestore sont des nombres entiers, pas des chaînes.

| Champ | Type Firestore | Règle |
|---|---|---|
| `nom_affiche` | string | Nom exact du mode |
| `pays` | string | `Cameroun` |
| `code_pays` | string | `CM` |
| `operateur` | string | `MTN` ou `Orange` |
| `protocole` | string | `VLESS`, `Request Tunnel` ou `À étudier` |
| `sous_titre` | string | `Request Tunnel`, `À étudier`, `Bientôt disponible` ou `Disponible` |
| `ordre` | int64 | De 1 à 7 |
| `visible` | boolean | true / false |
| `actif` | boolean | true / false |
| `recommande` | boolean | true / false |
| `config_version` | int64 | 68 pour ce lot |

| ID | Nom attendu | Opérateur | Ordre |
|---|---|---|---:|
| `mtn_cm_01_v68` | MTN Cameroun 01 | MTN | 1 |
| `mtn_cm_02_v68` | MTN Cameroun 02 | MTN | 2 |
| `orange_cm_01_v68` | Orange Cameroun 01 | Orange | 3 |
| `orange_cm_02_v68` | Orange Cameroun 02 | Orange | 4 |
| `orange_cm_03_v68` | Orange Cameroun 03 | Orange | 5 |
| `orange_cm_04_v68` | Orange Cameroun 04 | Orange | 6 |
| `orange_cm_05_v68` | Orange Cameroun 05 | Orange | 7 |

Les valeurs détaillées déjà confirmées pour Orange 03, 04 et 05 sont : pays Cameroun, code CM, protocole À étudier, sous-titre À étudier, visible true, actif false, recommande false et config_version 68. Pour MTN 01/02 et Orange 01/02, les types et identifiants sont connus ; les valeurs déjà présentes dans Firebase doivent être conservées et comparées avant toute mise à jour. Les règles ne doivent pas inventer ni réécrire ces valeurs.

Les modes Centrafrique et Direct ne font pas partie du lot v68 actuel. Ils seront ajoutés dans une évolution distincte, avec adaptation et tests séparés.

## 3. Schéma exact de `serveurs_vpn`

Les deux documents existants utilisent exactement ces sept champs. Aucun champ `ville`, `statut`, `charge_niveau`, adresse IP ou champ secret ne doit être ajouté par les règles.

| Champ | Type Firestore | Règle |
|---|---|---|
| `nom_affiche` | string | Serveur VPN 01 ou Serveur VPN 02 |
| `pays` | string | Cameroun |
| `code_pays` | string | CM |
| `ordre` | int64 | 1 ou 2 |
| `visible` | boolean | true / false |
| `actif` | boolean | true / false |
| `config_version` | int64 | 68 pour ce lot |

| ID | nom_affiche | pays | code_pays | ordre |
|---|---|---|---|---:|
| `srv_01_v68` | Serveur VPN 01 | Cameroun | CM | 1 |
| `srv_02_v68` | Serveur VPN 02 | Cameroun | CM | 2 |

Les deux serveurs sont des entrées de configuration. Leur présence ne prouve pas qu'un VPS est acheté, installé ou joignable.

## 4. Schéma exact de `config_publications`

Les deux documents existants utilisent exactement ces six champs :

| Champ | Type Firestore | Règle |
|---|---|---|
| `version` | int64 | 68 |
| `pays` | string | Cameroun |
| `code_pays` | string | CM |
| `publier` | boolean | false actuellement |
| `actif` | boolean | false actuellement |
| `config_version` | int64 | 68 |

Documents : `pub_v68` et `pub_v68_cm`.

### Sens des deux documents

- `pub_v68` : autorisation générale de publication de la version 68.
- `pub_v68_cm` : autorisation de publication pour le Cameroun.

**Règle de sécurité :** un User ou un Revendeur ne lit aucun mode ni serveur tant que les deux documents existent, portent la même version que les données, indiquent Cameroun / CM et ont tous les deux `publier = true`. Le champ `actif` est conservé pour le schéma, mais il n'a aucun effet sur l'autorisation de publication ni sur la lecture.

État initial avant publication : `publier = false` et `actif = false`. **État confirmé par le propriétaire le 30/12/2026 :** `publier = true` dans `pub_v68` et `pub_v68_cm`, tandis que `actif = false` dans les deux documents. Les deux conditions de publication sont donc remplies. Le champ `actif` peut rester `false` : il n'est pas utilisé pour décider si la publication est ouverte.

Pour publier, il suffit de passer `publier` à `true` dans chacun des deux documents : `pub_v68` et `pub_v68_cm`. Cela représente deux changements manuels au total. Le champ `actif` reste inchangé et n'a aucun effet sur cette décision. Si un seul des deux champs `publier` est à `true`, l'accès reste refusé. Il n'y a pas besoin d'un document `current` supplémentaire dans ce modèle.

Pour une version future, les identifiants suivront le même principe : `pub_v69` et `pub_v69_cm`, avec `version = 69` et `config_version = 69`. Les documents v68 restent conservés.

## 5. Règles de sécurité appliquées

- User connecté : lecture uniquement des documents visibles de la version dont les deux publications sont actives et publiées.
- Revendeur connecté : mêmes droits de lecture que User.
- User et Revendeur : aucune création, modification ou suppression dans les collections de configuration.
- Utilisateur non connecté : aucune lecture.
- Admin : lecture et écriture uniquement si `admins/{uid}` existe avec `role = admin` et `active = true`.
- Admin inactif ou compte sans document Admin : aucune permission Admin.
- Collection `admins` : lecture et écriture depuis le client toujours refusées, même pour Admin.
- Suppression de modes, serveurs et publications : refusée.
- Champs supplémentaires : refusés.
- Types incorrects, identifiants incohérents, pays ou opérateur incorrects : refusés.
- Tout chemin non prévu : refusé par défaut.

Les règles ne sont pas des filtres. Les requêtes User/Revendeur doivent contenir au minimum `visible == true` et `config_version == 68` pour le lot actuel. Une requête sans ces filtres est refusée.

## 6. Publication et retour arrière

1. Les 7 modes et les 2 serveurs v68 sont conservés.
2. Les deux documents `pub_v68` et `pub_v68_cm` sont conservés.
3. Le propriétaire a publié les nouvelles règles depuis `main` dans Firebase Console.
4. Le propriétaire a mis `publier = true` dans les deux documents.
5. Le champ `actif` reste `false` dans les deux documents.
6. Étape 1 configuration distante : **terminée selon confirmation du propriétaire**.

Aucune autre écriture Firestore n'est effectuée par cette modification GitHub.

## 7. Tests Firestore Emulator

Le fichier `test/configuration_rules.test.mjs` contient 29 tests adaptés aux identifiants et aux champs v68 réels. Les données de test sont créées dans l'émulateur uniquement ; elles ne touchent pas au projet Firebase réel.

| N° | Contrôle | Attendu |
|---:|---|---|
| 01 | User lit un mode visible avec les deux champs publier=true | Autorisé |
| 02 | User lit un mode invisible | Refusé |
| 03 | User lit un mode v69 alors que la publication v69 n'existe pas | Refusé |
| 04 | User crée ou modifie un mode | Refusé |
| 05 | Revendeur crée ou modifie un serveur | Refusé |
| 06 | Admin actif écrit un mode avec le schéma existant | Autorisé |
| 07 | Non connecté lit un mode | Refusé |
| 08 | User lit un mode visible mais inactif | Autorisé |
| 09 | User lit un serveur invisible | Refusé |
| 10 | User lit un serveur visible mais inactif | Autorisé |
| 11 | Publication CM non publiée | Lecture des modes refusée |
| 12 | User lit les deux documents de publication avec publier=true, même si actif=false | Autorisé |
| 13 | User modifie une publication | Refusé |
| 14 | Revendeur supprime un mode | Refusé |
| 15 | Admin actif lit un document de préparation v69 | Autorisé |
| 16 | Compte sans rôle Admin écrit un mode | Refusé |
| 17 | User liste les modes sans filtres | Refusé |
| 18 | User liste les modes avec visible=true et config_version=68 | Autorisé |
| 19 | Admin inactif écrit un mode | Refusé |
| 20 | User lit un document de admins | Refusé |
| 21 | actif=false sur la publication CM | Lecture publication autorisée si publier=true |
| 22 | Admin ajoute un champ secret non prévu à un mode | Refusé |
| 23 | ID de publication v68 avec version 69 | Refusé |
| 24 | User crée ou modifie un document Admin | Refusé |
| 25 | Admin actif écrit un serveur avec le schéma existant | Autorisé |
| 26 | Admin écrit un mode avec mauvais identifiant | Refusé |
| 27 | Admin écrit un mode avec mauvais pays/opérateur | Refusé |
| 28 | User lit un serveur v69 non publié | Refusé |
| 29 | Non connecté lit un serveur visible publié | Refusé |

Le test 21 vérifie explicitement que `actif=false` ne bloque pas la lecture. Le tableau « obtenu » sera rempli seulement après exécution réelle du workflow GitHub Actions. Aucun résultat ne sera déclaré réussi avant que GitHub confirme le résultat.

## 8. Sauvegarde historique de l'ancienne règle

La règle ci-dessous est la copie intégrale de l'ancien fichier `firestore.rules`, récupérée dans le commit GitHub `60c262ea545d988ff9803c30a928da28ad71166a`. Elle est conservée pour un éventuel retour arrière.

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

## 9. État du projet

- FAIT : étape 1 configuration distante terminée ; règles de `main` publiées manuellement par le propriétaire dans Firebase ; `pub_v68.publier = true` et `pub_v68_cm.publier = true` ; `actif = false` dans les deux documents ; 29 tests Firestore réussis ; APK `0.9.18+151` testée sans problème ; 11 documents v68 conservés.
- EN COURS : réparation du build Android 169. L'analyse Flutter a identifié un constructeur incomplet dans `lib/main.dart` : le champ `connectionHandler` était déclaré sans être initialisé dans le constructeur `VpnTiMbiApp`.
- RESTE À FAIRE : valider le correctif par Flutter analyze, tests Flutter et nouveau build APK ; ensuite seulement, passer à l'étape 2 après accord séparé. Centrafrique et Direct restent hors périmètre v68.

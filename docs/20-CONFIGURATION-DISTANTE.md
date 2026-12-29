# Configuration distante VPN TI MBI — étape 1

**État : structure et règles proposées, sans données réelles et sans déploiement Firebase.**
**Date : 29 décembre 2026**

Cette étape définit les documents Firestore et les règles d'accès. Elle ne crée aucun mode, serveur ou publication dans la base réelle. Elle ne modifie pas l'application Android.

## 1. Collection `modes_connexion`

Un document représente une ligne de la liste NETWORK. L'identifiant est le nom du document Firestore : il n'est pas répété dans les champs.

Exemple de document : `modes_connexion/mtn_cm_01`.

| Champ | Type | Rôle |
|---|---|---|
| `nom_affiche` | texte | Nom montré au client, par exemple « MTN Cameroun 01 ». |
| `pays` | texte | Nom du pays concerné. |
| `code_pays` | texte | Code court du pays, par exemple `CM` ou `CF`. |
| `operateur` | texte | Opérateur concerné : `MTN`, `Orange` ou `Tous`. |
| `protocole` | texte | Famille de connexion affichée ou prévue, sans paramètres secrets. |
| `sous_titre` | texte | Petite précision, par exemple « Request Tunnel » ou « À étudier ». |
| `ordre` | nombre entier | Position du mode dans la liste. |
| `visible` | booléen | Si vrai, le mode peut être montré au client. |
| `actif` | booléen | Si vrai, le client peut le sélectionner ; sinon il reste visible mais grisé. |
| `recommande` | booléen | Indique si ce mode est recommandé dans l'interface. |
| `config_version` | nombre entier | Version commune de la publication à laquelle appartient ce mode. |

Aucune adresse de serveur, aucun port réel, aucune clé, aucun token et aucun mot de passe ne sont autorisés dans cette collection.

## 2. Collection `serveurs_vpn`

Un document représente une destination proposée dans la liste SERVER. L'identifiant est le nom du document Firestore et n'est pas répété dans les champs.

Exemple de document : `serveurs_vpn/fr_paris`.

| Champ | Type | Rôle |
|---|---|---|
| `nom` | texte | Nom affiché, par exemple « France ». |
| `pays` | texte | Pays où se trouve le serveur. |
| `ville` | texte | Ville affichée, si elle est connue. |
| `statut` | texte | État affiché : `en_ligne`, `hors_ligne` ou `indisponible`. |
| `ordre` | nombre entier | Position du serveur dans la liste. |
| `auto` | booléen | Indique si le serveur peut être choisi par le mode Auto. |
| `visible` | booléen | Si vrai, le serveur peut être montré au client. |
| `actif` | booléen | Si vrai, le serveur peut être sélectionné manuellement ou par Auto. |
| `config_version` | nombre entier | Version commune de la publication à laquelle appartient ce serveur. |
| `charge_niveau` | texte | Charge affichée : `faible`, `moyen` ou `plein`. |

Aucune adresse IP, aucun nom d'hôte privé, aucun port réel, aucune clé et aucun secret ne sont stockés ici.

## 3. Document `config_publications/current`

Ce document est le pointeur unique vers la version complète que les téléphones ont le droit d'utiliser. Son identifiant Firestore est `current`.

| Champ | Type | Rôle |
|---|---|---|
| `version` | nombre entier | Numéro de la configuration publiée, par exemple 68 ou 69. |
| `statut` | texte | `brouillon` ou `publiee`. |
| `publiee_at` | date/heure ou null | Date de publication ; null tant que le document est en brouillon. |
| `message` | texte | Message simple affiché après UPDATE. |
| `min_app_version` | texte | Version minimale de l'application autorisée à lire cette configuration. |

Un téléphone ordinaire ne lit que `config_publications/current` lorsque son statut vaut `publiee`. Il ne lit jamais une publication brouillon.

## 4. Ordre obligatoire de publication

Pour publier la version 69 sans exposer une configuration incomplète :

A. Écrire tous les documents de `modes_connexion` avec `config_version = 69`.

B. Écrire tous les documents de `serveurs_vpn` avec `config_version = 69`.

C. Vérifier côté outil Admin que les deux ensembles sont complets, que les champs requis sont présents et que tous les documents portent la version 69.

D. En dernier seulement, mettre `config_publications/current` à `version = 69` et `statut = publiee`.

Avant l'étape D, le téléphone reste sur la version 68. Les documents de la version 68 sont conservés pour le retour arrière. Ne pas les supprimer après la publication de 69.

## 5. Règles d'accès

- User authentifié : lecture des modes et serveurs dont `visible == true` et dont `config_version` correspond à la publication courante publiée.
- User peut lire un document `actif == false` afin de l'afficher grisé ; l'application interdit sa sélection.
- User ne peut créer, modifier ou supprimer aucun document.
- Revendeur ne peut ni lire les configurations d'administration, ni écrire dans ces trois collections.
- Admin peut lire les brouillons et les documents publiés, puis créer, modifier et supprimer les documents de configuration.
- Le rôle Admin est une revendication Firebase personnalisée `admin == true`, attribuée uniquement par un serveur de confiance avec Firebase Admin SDK. L'application Android ne peut pas se donner ce rôle.
- Toutes les autres collections restent fermées par défaut, sauf les droits User déjà définis pour son propre document.

Les règles Firestore ne remplacent pas les contrôles de publication : l'outil Admin devra vérifier les ensembles complets avant de déplacer le pointeur `current`.

## 6. Requête de lecture du téléphone

1. Le téléphone lit `config_publications/current` et récupère la version publiée.
2. Il demande les documents de chaque collection avec `visible == true` et `config_version == version publiée`.
3. Il ne filtre pas sur `actif`, car les éléments inactifs doivent apparaître grisés.
4. Il vérifie que les deux ensembles sont complets et de la même version.
5. Il ne remplace la dernière bonne configuration locale qu'après validation complète.

Les requêtes doivent inclure les filtres requis par les règles Firestore ; les règles ne filtrent pas les résultats à la place de l'application.

## 7. Auto en simulation

Pour le test, Auto choisit de façon déterministe le serveur qui remplit toutes ces conditions : `visible == true`, `actif == true`, `auto == true`, `statut == en_ligne`, puis le plus petit `ordre`. Aucun tirage au hasard. Si aucun serveur ne correspond, l'application affiche un message d'indisponibilité.

Ce choix est une simulation de sélection. Il ne prouve pas qu'un serveur VPN réel est joignable.

## 8. Tests à exécuter lors des étapes suivantes

- User lit uniquement les documents visibles de la version publiée.
- Écriture User refusée ; écriture Revendeur refusée ; écriture Admin autorisée avec revendication Admin vérifiée.
- Mode invisible absent ; mode inactif visible et grisé.
- Serveur invisible absent ; serveur inactif visible et grisé et jamais choisi par Auto.
- Publication brouillon 69 : téléphone reste en 68.
- Modes 69 et serveurs 68 : publication refusée.
- Configuration 69 incomplète : publication refusée et version 68 conservée.
- Auto choisit le serveur en ligne, actif, visible et admissible avec le plus petit ordre.
- Serveur hors ligne non choisi ; aucun serveur admissible donne un message clair.
- Si UPDATE échoue, la dernière bonne configuration et sa version restent conservées.

## 9. Limites de cette étape

- Aucun document réel n'est créé dans Firestore.
- Aucun écran NETWORK/SERVER n'est ajouté.
- Aucun téléchargement UPDATE n'est branché à l'application.
- Aucun VPS, Blaze, secret, adresse serveur réelle ou tunnel VPN n'est utilisé.
- Les règles écrites dans le dépôt ne sont pas encore déployées sur le projet Firebase.

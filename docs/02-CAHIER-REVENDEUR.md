# Cahier des charges — Rôle Revendeur

**But du fichier :** définir l'espace Revendeur et ses opérations de stock, recharge, codes et suivi client.
**Dernière mise à jour : 17 décembre 2026**

## 1. Présentation

Le Revendeur vend des forfaits aux Users. Il utilise un compte sécurisé et ne voit que son stock, ses clients, ses codes et ses opérations. Chaque mouvement est validé côté serveur et enregistré.

## 2. Connexion et permissions

- Connexion avec identifiant et mot de passe via Firebase Authentication ou mécanisme sécurisé compatible.
- Aucun mot de passe en clair.
- Un Revendeur bloqué ne peut plus recharger, créer des codes ou effectuer des opérations de stock.
- Il ne consulte pas les données d'un autre Revendeur.
- Les actions autorisées dépendent de son statut et de ses permissions.

## 3. Tableau de bord

Quatre blocs principaux :
1. Mon stock restant.
2. Recharger un client.
3. Mes codes.
4. Mes clients et recharges.

Afficher séparément stock alloué, disponible/restant, gelé et distribué.

## 4. Gestion du stock

- L'Admin alloue les Go au Revendeur.
- Le Revendeur ne distribue jamais plus que son stock disponible.
- Les Go réservés par un code non utilisé sont gelés et indisponibles pour une autre distribution.
- Les mouvements passent par Cloud Functions et transaction Firestore.
- Les soldes restent cohérents après recharge, création/utilisation/annulation de code, transfert ou correction.

Formule de contrôle : disponible = alloué - distribué - gelé, avec les retours et corrections enregistrés dans le registre des mouvements.

## 5. Recharge client

Le Revendeur identifie le client, indique le montant en Go et la durée, puis confirme. Le serveur vérifie le statut du Revendeur, l'autorisation du client, le stock disponible et les règles Admin. Une transaction met à jour le stock, le quota client et l'historique ensemble.

## 6. Codes

- Le Revendeur crée un code avec montant et durée autorisés.
- La création gèle immédiatement les Go correspondants.
- Le code ne peut être utilisé qu'une fois.
- Après utilisation, les Go sont attribués au client et le code passe à utilisé.
- Un code non utilisé peut être annulé selon les permissions ; les Go reviennent au disponible.
- Un code utilisé ne peut pas être réutilisé, réactivé ou effacé.
- Les codes et statuts restent historisés.

## 7. Modification et annulation sous 24 heures

- Une recharge du Revendeur peut être modifiée ou annulée pendant 24 heures.
- Après 24 heures, le Revendeur ne peut plus la modifier ou l'annuler.
- La part déjà consommée par le client ne revient jamais au stock.
- Chaque lot de quota doit être suivi pour calculer la part non consommée.
- Toute correction est une opération nouvelle avec valeurs avant/après et motif.

Exemple : 5 Go accordés, 2 Go consommés, au maximum 3 Go peuvent revenir au stock.

## 8. Clients et historiques

Le Revendeur voit ses clients et les informations nécessaires à son activité, ainsi que les recharges, codes et opérations qui lui sont liés. Il ne voit aucune donnée d'un autre Revendeur.

Chaque action conserve au minimum l'auteur, date/heure, destinataire, quantité, durée, valeurs avant/après et résultat.

## 9. Sécurité

- Les quantités et statuts ne sont jamais modifiés directement depuis le navigateur.
- Toutes les opérations passent par Cloud Functions et transactions Firestore.
- Les règles Firestore limitent l'accès au périmètre du Revendeur.
- Les historiques importants ne sont jamais supprimés définitivement.
- Un Revendeur bloqué ne peut plus distribuer.

## 10. Points à confirmer

- Identifiant de connexion (nom d'utilisateur ou email) : À DÉCIDER.
- Format d'export des codes : À DÉCIDER selon les droits Admin.
- Montants et durées autorisés : paramètres Admin, valeurs initiales À DÉCIDER.
- Transfert de stock entre Revendeurs : À DÉCIDER ; aucune autorisation ne doit être supposée.

## Prochaine étape

Vérifier ce cahier avec le document source Revendeur et confronter les règles de stock avec celles des deux autres rôles.


## 11. Règles obligatoires du Revendeur

Avant d'ouvrir son panneau, le Revendeur doit lire et accepter la version active des règles. Enregistrer son identifiant, son rôle, la version et la date/heure.

- Vente et communication en privé uniquement.
- Pas de publication publique d'offres VPN sur Facebook ou d'autres réseaux.
- Pas de publication boostée ou sponsorisée.
- Ne pas citer publiquement les noms des opérateurs téléphoniques.
- Ne pas employer les mots « illimité », « gratuit » ou « faille » dans les publicités et offres.
- Ne pas encourager le Torrent et respecter les règles User.
- Une nouvelle version obligatoire doit être acceptée avant de continuer à utiliser le panneau.

## 12. Sanction en cas de non-respect

Après vérification, l'Admin peut suspendre le panneau Revendeur, bloquer les nouvelles ventes et geler le stock disponible/non distribué. Le solde reste conservé et visible dans l'historique : le gel n'est pas une suppression. Les codes non utilisés sont traités selon une procédure tracée. Les quotas déjà attribués aux clients ne sont pas effacés automatiquement.


## 13. Connexion et recharge par HWID — architecture validée (21/12/2026)

- Connexion Revendeur par e-mail et mot de passe Firebase Authentication au démarrage.
- Authentification à deux facteurs TOTP (ex. Google Authenticator) obligatoire avant les vrais stocks d'argent et les ventes commerciales. Pas activée pendant la préparation initiale.
- Pour créer/activer un client, le Revendeur colle le HWID communiqué par le client, choisit les Go et la durée, puis demande l'opération au backend.
- Le serveur vérifie le rôle, le statut du Revendeur, son stock disponible, le HWID et l'absence d'une attribution concurrente. Il enregistre recharge et lien Revendeur/client dans une transaction atomique.
- Le Revendeur ne voit que ses propres clients via des règles Firestore strictes.
- Sur Spark sans Cloud Functions ni autre backend de confiance, la recharge réelle et la mutation du stock restent désactivées. Aucun faux solde ne doit être présenté comme réel.

# Parcours client VPN TI MBI

> Parcours client implémenté en version 0.9.7+17 et validé physiquement sur téléphone le 24/12/2026. Les retouches suivantes s'appliquent à la version 0.9.8+18.

## 1. Identité visuelle

- Fond : `#0a0e27`
- Cartes : `#141a3d`
- Violet principal : `#6c5ce7`
- Bleu : `#00b4d8`
- Vert : `#00d68f`
- Texte clair, contrastes lisibles, boutons adaptés au toucher.
- Android-first et mobile-first.
- S'inspirer de l'enchaînement du parcours MX2RAY uniquement. Ne copier ni logo, ni couleurs, ni images, ni textes de MX2RAY.

## 2. Bienvenue : quatre écrans

Règles communes :
- Aucun bouton « Passer » : le client suit les quatre étapes dans l'ordre.
- Quatre petits points en bas, l'étape courante mise en évidence.
- Grand bouton « Suivant ».
- Navigation simple avec « Suivant » et « Retour ».
- Aucun e-mail et aucun mot de passe demandé au client.

### Écran 1 — Bienvenue sur VPN TI MBI

- Étape 1 sur 4.
- Expliquer simplement que le téléphone reçoit son numéro unique appelé HWID.
- Le HWID doit être celui fourni par le service Android stable, jamais un identifiant aléatoire de secours.

### Écran 2 — Activer ton compte

- Étape 2 sur 4.
- Expliquer : « Copie ton HWID et envoie-le à ton revendeur pour charger tes Go. »
- Afficher le HWID complet sur cet écran, en grand, format `TI-XXXX-XXXX-XXXX-XXXX`.
- Boutons « Copier » et « Partager ».
- Ne pas cacher le HWID derrière une action de copie.

### Écran 3 — Connexion sécurisée

- Étape 3 sur 4.
- Expliquer en français simple que la connexion passe dans un tunnel protégé VLESS/REALITY.
- La connexion ne peut être lancée qu'avec une configuration créée côté serveur, signée et vérifiée par l'application.
- Aucune clé privée ou information secrète de serveur dans l'application.

### Écran 4 — Ton nom

- Étape 4 sur 4.
- Champ « Votre nom ».
- Champ « Code promo » facultatif.
- Texte : « Le code d'un ami, vous recevez tous les deux un bonus. »
- Bouton « Commencer ».
- Le nom et le code promo sont demandés uniquement sur cet écran, jamais au début.
- Aucun e-mail et aucun mot de passe pour le client.
- Le code promo est vérifié avant tout bonus ; l'application ne crédite jamais de Go.

## 3. Écran Activation de ton compte

Après « Commencer », afficher un écran d'activation.

- Titre : « Activation de ton compte ».
- Afficher le HWID complet en grand, format `TI-XXXX-XXXX-XXXX-XXXX`.
- Boutons « Copier » et « Partager ».

États d'activation :
1. **En attente** — orange : « Ton revendeur n'a pas encore chargé tes Go. »
2. **Compte actif** — vert : afficher que le compte est actif. L'accès VPN dépend aussi du quota, de la date et de l'état du compte vérifiés côté serveur.
3. **Compte suspendu** — rouge : afficher un message clair demandant de contacter le revendeur.

Bloc « Si l'activation tarde » :
1. « Active tes données mobiles ou connecte-toi au Wi-Fi. »
2. « L'application réessaie toute seule dès que la connexion revient. »
3. « Besoin d'aide ? Copie ton HWID et envoie-le à ton revendeur. »

### Règle absolue : aucun écran de chargement bloquant

- Lire et afficher le HWID localement avant de contacter Firebase.
- La vérification Firebase/backend se fait en arrière-plan.
- Délai maximal de 15 secondes par tentative.
- Si le service ne répond pas : afficher un message simple, conserver le HWID visible, proposer « Réessayer » et laisser entrer dans l'application en mode hors ligne/en attente.
- Les nouvelles tentatives automatiques doivent être espacées (30 secondes après un échec) et ne pas bloquer l'interface.
- Hors ligne, aucune opération financière ou sensible ne doit être simulée : aucun Go ajouté/retiré, aucun code créé/utilisé, aucun stock modifié, aucun compte serveur créé, aucun accès VPN autorisé sur la base d'une réponse locale.
- Une réponse tardive du serveur doit actualiser l'état sans perdre le HWID ni le nom saisi.
- Si le HWID ne peut pas être lu depuis Android, afficher une vraie erreur ; ne jamais fabriquer un HWID aléatoire.

## 4. Écran Accueil

- Nom du client en haut.
- Cloche de notifications à droite.
- Grand bouton rond central : « Appuyer pour connecter ».
- Carte « Serveur » : choix « Auto » par défaut, bouton « Changer ».
- Carte « Débit » : entrant, sortant, total et petit graphique.
- Carte « Trafic depuis la connexion ».
- Carte « Durée de connexion ».
- Menu bas avec cinq onglets : « Accueil », « Compte », « Partage », « Logs », « Réglages ».

Les valeurs de quota, trafic et état de connexion doivent provenir de données réelles ou être explicitement indiquées comme indisponibles. Ne pas présenter de fausses valeurs comme réelles.

## 5. Sécurité et règles métier

- Le HWID doit rester identique après effacement des données et après désinstallation/réinstallation sur le même téléphone et le même profil Android, dans les limites du mécanisme Android et de la signature de l'application.
- Pour garantir la continuité entre versions, utiliser une signature de publication permanente et protégée. Ne jamais committer le fichier de signature ni son mot de passe ; utiliser les secrets sécurisés du système de build.
- Ne pas stocker de clé privée VPN dans l'application ou dans GitHub.
- Toute création/attribution de Go, recharge, code, transfert, suspension ou activation financière est décidée par le backend de confiance et enregistrée par transaction.
- Les règles de sécurité Firestore doivent limiter chaque rôle à ses données.
- Les données existantes et l'historique ne doivent pas être effacés pendant l'implémentation.

## 6. Ordre de réalisation

Ne pas commencer ces écrans tant que le test physique du démarrage Firebase et le test HWID ne sont pas validés.

Après validation :
1. Définir les maquettes et le parcours complet.
2. Implémenter les quatre écrans de bienvenue et leurs tests.
3. Implémenter Activation, ses trois états et les tentatives en arrière-plan.
4. Implémenter l'Accueil et les cinq onglets.
5. Tester chaque étape sur téléphone avant de passer à la suivante.

Chaque modification de code doit être livrée avec les tests et la documentation correspondante dans un seul commit atomique. Ne supprimer ni affaiblir aucun test.


## Réalisation de l'interface — version 0.9.7+17
- Le bouton « Passer » conduit directement à l'écran 4 afin de demander le nom une seule fois ; les quatre points restent visibles.
- Le HWID est affiché sur l'écran 2, avec Copier et Partager.
- Après « Commencer », l'écran Activation présente les trois états graphiques prévus. Tant que le backend n'existe pas, seul l'état « En attente » est utilisé en production ; les états actif et suspendu sont des vues prêtes à être reliées à une réponse vérifiée du serveur.
- Le démarrage lit d'abord le HWID local. Firebase est contrôlé en arrière-plan ; après 15 secondes, l'utilisateur garde l'accès au parcours avec un message et une action Réessayer.
- L'accueil affiche le serveur Auto et les cartes Débit, Trafic et Durée. Les valeurs non mesurées portent « Indisponible » ; le bouton Connecter et le changement de serveur restent désactivés tant que le vrai tunnel n'est pas développé.
- Palette appliquée : fond #0a0e27, cartes #141a3d, violet #6c5ce7, bleu #00b4d8, vert #00d68f. Aucun logo ni élément MX2RAY copié.


## Résultat du test physique — 24/12/2026
- Version testée : `0.9.7+17`.
- HWID affiché stable après installation, effacement des données, désinstallation/réinstallation et réouverture.
- Écran Activation : état « En attente » correct.
- Après fermeture et réouverture, l'application arrive directement à l'Accueil.
- Session anonyme Firebase confirmée fonctionnelle. Le client n'utilise ni e-mail ni mot de passe.

## Retouches de la version 0.9.8+18
- Textes simples : « Ton compte est prêt. Envoie ton HWID à ton revendeur pour recevoir tes Go. », « Ton compte est prêt. Pas besoin d'e-mail ni de mot de passe. », « Ton revendeur doit encore activer ton compte. » et « En attente d'activation par ton revendeur. »
- Aucun libellé Firebase, backend, tunnel, quota ou serveur sécurisé dans l'interface client.
- Boutons principaux violet `#6c5ce7` avec texte blanc.
- Pas de bouton Passer. Nom obligatoire, code promo facultatif.
- Actions principales fixées en bas de l'écran Bienvenue ; espaces réduits, notamment dans Compte.
- Connexion VPN, débit et consommation restent indisponibles tant qu'ils ne sont pas réellement implémentés. Aucun faux Go ou débit.
- Signature permanente et HWID inchangés.


## Maquette Accueil validée par le propriétaire — 24/12/2026
Palette : fond #0a0e27, cartes #141a3d, violet #6c5ce7, bleu #00b4d8, vert #00d68f. Design original VPN TI MBI, sans logo, couleurs copiées ni éclair électrique de MX2RAY.
- En-tête : avatar rond avec première lettre du nom, nom du client, badge vert « Go restant » et cloche.
- Ligne d'état : point et libellé à gauche ; badge « Serveur · Auto » à droite.
- Grand contrôle arrondi dégradé violet/bleu : « Glisser pour connecter » / « Glisser pour déconnecter », pastille verte avec icône power. Tant que le compte est en attente, il est bloqué et affiche « En attente d’activation par ton revendeur ».
- Grille 2x2 : Reçu, Envoyé, Durée, Go restant. La carte Go restant comporte un cercle de progression et « Sur … Go ».
- Règle de cohérence : la valeur Go restant est calculée une seule fois depuis la même donnée et affichée identiquement dans l'en-tête et la carte. Pas de valeur chiffrée tant qu'aucun solde réel n'est fourni ; afficher « En attente » aux deux endroits.
- Carte Débit avec deux séries prévues Reçu/Envoyé et badge En direct uniquement lorsque les mesures sont réellement reçues. Sans mesures, afficher « Indisponible » et ne pas dessiner de courbes fictives.
- Carte « Rejoignez notre communauté » (ne pas inventer d'adresse Telegram).
- Trois accès rapides : Partager mon HWID, Recharger mes Go, Aide.
- Barre de navigation inférieure flottante et arrondie : Accueil, Compte, Partage, Logs, Réglages ; Accueil sélectionné en violet.
- États : En attente orange (seul état réel à ce jour), Non connecté gris et Protégé vert (futurs états, uniquement après preuve réelle).
- Aucun mot technique côté client : Firebase, backend, quota, tunnel et serveur sécurisé interdits.
- Sans serveur réel : Reçu, Envoyé, Durée et Débit = « Indisponible » ; Go restant = « En attente ». Aucun faux chiffre, Go, durée, débit ou courbe.
- Version de cette réalisation : 0.9.9+19. HWID, Firebase et signature permanente inchangés.


## Livraison confirmée — run 92 — 24/12/2026
- Version de l'application : 0.9.9+19.
- Analyse et 16 tests automatiques réussis.
- APK Release signé avec le certificat permanent ; empreintes confirmées dans docs/07-ETAT-DU-PROJET.md.
- Le badge et la carte affichent le même état Go restant : « En attente ». Aucune quantité n'est inventée.
- Reçu, Envoyé, Durée et Débit restent « Indisponible » sans données réelles ; les courbes n'apparaissent pas avant réception de mesures.
- L'état En attente reste le seul état réel. Le bouton de connexion ne démarre pas de VPN.
- La carte communauté indique « Bientôt » ; aucun lien Telegram n'a été inventé.


## Finition de la maquette Accueil — 24/12/2026
- Cartes Reçu, Envoyé, Durée et Go restant plus basses, avec contenu centré et icônes agrandies dans des carrés colorés.
- « Indisponible » apparaît comme valeur principale pour les mesures qui ne sont pas encore fournies par un serveur réel.
- Go restant : tant qu'aucune donnée réelle n'est disponible, afficher seulement « En attente » ; ne jamais afficher « Sur En attente » ni un pourcentage inventé.
- En attente : bouton visuellement sombre et inactif, power gris/orange. Vert réservé à l'état Protégé réellement confirmé.
- Menu inférieur : onglet actif sur fond violet plein #6c5ce7, texte et icône blancs.
- Titres « Débit » et « Accès rapide » en casse normale.
- Communauté : symbole Telegram bleu en vecteur, sans mention « Bientôt » ni adresse inventée.
- Version corrigée : 0.9.10+20, car 0.9.9+19 a déjà été publiée au run 92.


## Ajustement visuel complémentaire — 24/12/2026 — version 0.9.11+21
- Badge supérieur : afficher « En attente » seul, en orange. Ne pas répéter « Go restant » dans ce badge.
- Carte Go restant : afficher seulement « En attente » en l'absence de solde réel. N'afficher « Sur X Go » que si le total réel est disponible.
- Les quatre cartes sont compactes, leur contenu centré ; les icônes sont grandes dans des carrés colorés et « Indisponible » est la valeur principale bien visible.
- La barre de navigation reste flottante ; onglet sélectionné violet plein #6c5ce7, icône et texte blancs.
- Telegram reste représenté par une icône bleue ; aucun lien ni disponibilité fictifs.


## Livraison CI de la finition — 24/12/2026
- Version 0.9.11+21 construite et signée au run 95.
- Analyse Flutter sans erreur ; 16 tests réussis.
- Signature permanente vérifiée ; empreintes consignées dans docs/07-ETAT-DU-PROJET.md.
- L'état Go restant sans solde réel est « En attente » seul, dans le badge supérieur et la carte.
- Le badge d'attente est orange ; les mesures restent « Indisponible » sans données réelles.
- La correction de l'analyse du run 94 n'a supprimé aucun test.
- Test physique de cette version encore nécessaire.


## Référence visuelle Accueil fournie par le propriétaire — 24/12/2026
- Les deux captures définissent le rendu cible des états Non protégé et Protégé.
- Fond dégradé bleu nuit/violet ; en-tête avec avatar rond violet, nom, badge de solde et cloche.
- Ligne d'état avec indicateur à gauche et serveur Auto à droite.
- Grand contrôle horizontal arrondi avec bouton power circulaire ; violet/gris en état non protégé, turquoise/vert uniquement lorsque la connexion est réellement établie.
- Cartes Reçu, Envoyé, Durée et Go restant en grille 2x2 ; icône colorée et valeur principale visible.
- Panneau Débit large, carte communauté Telegram, accès rapides et barre inférieure flottante.
- Sans moteur VPN ni mesures réseau : afficher « Non protégé », « En attente » et « Indisponible » selon les données réelles. Ne jamais dessiner de courbe ni afficher un débit inventé.
- Le bouton reste visuel et inactif tant que la connexion VPN réelle n'est pas implémentée.
- Implémentation visuelle : version 0.9.12+22. Aucun changement à la signature, au HWID ou à Firebase.


## Livraison maquette Accueil — run 99 — 24/12/2026
- Version 0.9.12+22 construite et signée.
- Analyse Flutter réussie et 16 tests réussis.
- Signature permanente vérifiée ; HWID et Firebase inchangés.
- Le visuel actuellement livré représente l'état « Non protégé ». Le vert « Protégé » reste réservé à une connexion réelle.
- Aucune mesure, courbe, consommation ou quantité de Go n'est inventée.
- Test physique de l'affichage sur téléphone encore nécessaire.


## Liste officielle des 14 écrans User — version 0.9.14+24 — 26/12/2026
1. Bienvenue 1 — présentation de VPN TI MBI et de l'identifiant du téléphone.
2. Bienvenue 2 — HWID au format TI-XXXX-XXXX-XXXX-XXXX, Copier, Partager, avertissement de confidentialité.
3. Bienvenue 3 — explication simple de la protection, sans mots techniques côté client.
4. Bienvenue 4 — nom obligatoire, code promo facultatif, aucun bonus promis.
5. Activation — statut En attente orange, Réessayer et Aller à l'accueil ; pas d'activation automatique.
6. Accueil — état En attente.
7. Accueil — état Protégé, réservé à une connexion VPN réellement établie.
8. Accueil — état Non connecté.
9. Compte — identité, HWID, version et informations du profil.
10. Partage — présentation visuelle uniquement tant que le service n'est pas prêt.
11. Logs — événements compréhensibles du client.
12. Réglages — informations et réglages disponibles.
13. Recharger — présentation visuelle uniquement, aucun paiement ni ajout de Go.
14. Aide — étapes simples pour contacter son revendeur et protéger son HWID.

### Règles de contenu et de design
- Couleurs : fond #0a0e27, cartes #141a3d, violet #6c5ce7, bleu #00b4d8, vert #00d68f.
- Boutons pill, cartes arrondies, menu flottant, illustrations simples.
- Employer « ton revendeur » ; ne pas afficher « administrateur » au client.
- Ne pas afficher les termes VLESS, REALITY, tunnel ou Firebase au client.
- Bienvenue 2 avertit de ne pas publier le HWID dans un groupe public.
- Aucun chiffre, prix, ville ou disponibilité inventés.
- Un statut « Protégé » vert est interdit tant que le système VPN ne confirme pas une connexion réelle.
- Aucune opération de partage, recharge, transfert ou paiement avant serveur sécurisé et transactions validées.


## Livraison version 0.9.14+24
- Tests automatisés : 16 réussis au run 111.
- APK signé permanent : construit et empreintes SHA-1/SHA-256 vérifiées.
- Validation physique des écrans sur le téléphone : en attente du retour utilisateur.


## Contrôle de livraison 0.9.14+24 — 26/12/2026
- Run 112 : analyse Flutter réussie, 16 tests réussis, APK Release signé et empreintes permanentes conformes.
- Les 14 écrans sont documentés et le parcours est couvert par les tests automatisés existants.
- La validation visuelle finale sur téléphone reste à faire.

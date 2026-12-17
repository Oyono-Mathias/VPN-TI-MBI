# État du projet VPN TI MBI

**But du fichier :** permettre à une nouvelle IA de reprendre le travail au dernier point vérifié sans recommencer.
**Dernière mise à jour : 17 décembre 2026**

## FAIT

- Les cahiers des charges User, Revendeur et Admin ont été fournis dans les échanges du projet.
- L'architecture technique de départ a été proposée et validée par le propriétaire.
- Le budget de départ a été accepté comme estimation.
- Le dépôt GitHub privé Oyono-Mathias/VPN-TI-MBI est accessible en écriture à l'IA.
- Le propriétaire a confirmé que l'IA écrit directement dans GitHub ; il ne fait pas de copier-coller de fichiers.
- Les 12 fichiers de mémoire documentaire demandés ont été créés dans le dépôt.
- Le README initial a été remplacé par une présentation complète du projet.
- Commit précédant la création de ce fichier : 715833027a2e425d9019b99b7770de6fd88c0d6e.

## EN COURS

- Faire vérifier par le propriétaire que la mémoire documentaire correspond bien aux cahiers sources.
- Les détails non confirmés sont marqués À DÉCIDER ou À CONFIRMER.
- Les cahiers ont été reconstitués à partir des exigences disponibles dans le contexte du projet. Si un détail figure dans le texte source original mais n'est pas repris ici, il devra être ajouté après comparaison avec ce texte.

## RESTE À FAIRE

- Obtenir la validation du propriétaire sur la mémoire documentaire.
- Compléter les éventuels détails manquants en comparant les cahiers avec les textes originaux.
- Définir le nom commercial, le logo et les couleurs finales.
- Décider les points ouverts listés dans docs/06-DECISIONS.md.
- Inspecter le workflow GitHub Actions réellement présent et son résultat.
- Préparer Firebase sans activer de dépense sans accord.
- Ne pas acheter le VPS avant un nouvel accord explicite.
- Après validation de la mémoire, inspecter le dépôt et proposer le premier test APK Flutter avec écran Accueil seulement.

## Dernier travail effectué

Création et mise à jour des fichiers de mémoire du projet :
- README.md
- AGENTS.md
- docs/01-CAHIER-USER.md
- docs/02-CAHIER-REVENDEUR.md
- docs/03-CAHIER-ADMIN.md
- docs/04-ARCHITECTURE.md
- docs/05-REGLES-METIER.md
- docs/06-DECISIONS.md
- docs/07-ETAT-DU-PROJET.md
- docs/08-PLAN-ET-TESTS.md
- docs/09-MODE-DE-TRAVAIL.md
- docs/10-COUTS.md

## Derniers tests et résultats

- Lecture du dépôt GitHub : RÉUSSIE.
- Vérification du README initial : RÉUSSIE.
- Vérification GitHub des 12 fichiers demandés : RÉUSSIE (lecture de chaque fichier après écriture).
- Compilation APK : NON EFFECTUÉE.
- Test sur téléphone Android : NON EFFECTUÉ.
- Test VPN réel : NON EFFECTUÉ.
- Test Firestore/Cloud Functions : NON EFFECTUÉ.

Aucun code de l'application n'a été modifié. Aucun VPS n'a été acheté. Aucun service payant n'a été activé.


## Vérification après validation de la mémoire — 17 décembre 2026

- Le propriétaire a validé la mémoire documentaire.
- Dépôt confirmé : privé, branche principale `main`.
- Aucun fichier de projet Flutter n'a été trouvé dans les chemins vérifiés.
- Aucun workflow GitHub Actions n'a été trouvé dans les chemins standards vérifiés : `.github/workflows/android.yml`, `build.yml`, `flutter.yml`, `main.yml` et `ci.yml`.
- Aucun lancement GitHub Actions associé au dernier commit documentaire n'a été retourné.
- Aucun APK ni artefact de compilation n'a donc été vérifié.
- Les textes sources complets des trois cahiers ne sont pas disponibles comme fichiers dans le dépôt ni dans les fichiers du projet consultables à cette étape. Les cahiers docs/01 à docs/03 sont des reconstitutions structurées des exigences présentes dans le contexte, et ne peuvent pas être certifiés comme une copie intégrale mot pour mot des textes originaux.

## Prochaine étape exacte mise à jour

Préparer, après accord du propriétaire, le premier projet Flutter minimal avec un seul écran Accueil et un workflow GitHub Actions de construction APK. Ne pas acheter le VPS et ne pas activer de service payant. Si le propriétaire souhaite une fidélité exhaustive aux cahiers originaux, récupérer les textes sources complets avant d'élargir les fonctions.

## Règle de mise à jour

Après chaque étape de travail, mettre à jour ce fichier directement dans GitHub. Mettre aussi à jour docs/06-DECISIONS.md si une décision change. Une étape n'est pas terminée sans cette mise à jour.

## Prochaine étape

Attendre la validation du propriétaire sur cette mémoire documentaire.

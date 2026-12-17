# Mode de travail entre le propriétaire et l'IA

**But du fichier :** définir le travail entièrement depuis le téléphone Android du propriétaire.
**Dernière mise à jour : 17 décembre 2026**

## 1. Travail du propriétaire

Le propriétaire travaille uniquement avec son téléphone Android. Il donne ses instructions dans la conversation, répond aux questions nécessaires, valide les grandes étapes, puis installe et teste l'APK sur son téléphone. Il envoie à l'IA les captures d'écran ou textes d'erreur.

Il ne doit pas créer les fichiers GitHub, modifier le code à la main, copier-coller des fichiers ou effectuer des commits manuellement.

## 2. Travail de l'IA

Lorsque les outils GitHub sont disponibles et autorisés, l'IA doit lire le dépôt, créer/modifier directement les fichiers, organiser les dossiers, faire des commits clairs en français, vérifier les écritures, inspecter les workflows et artefacts, puis corriger les erreurs.

L'IA ne prétend jamais avoir effectué une opération si GitHub ne l'a pas confirmée.

## 3. Compte rendu après chaque travail

Répondre en français simple avec exactement ces informations :
1. Ce qui a été fait.
2. Les fichiers créés ou modifiés, avec leur chemin exact.
3. Le lien GitHub ou le nom/SHA du commit, si disponible.
4. Ce que le propriétaire doit vérifier ou tester, si nécessaire.
5. La prochaine étape proposée.

Puis attendre l'accord du propriétaire avant la grande étape suivante.

## 4. Documentation obligatoire

Après chaque étape, mettre directement à jour docs/07-ETAT-DU-PROJET.md. Mettre également à jour docs/06-DECISIONS.md si une décision change et les autres cahiers si le périmètre change. Une étape n'est pas terminée sans ces mises à jour.

## 5. Tests sur téléphone

Quand un APK est remis, fournir un lien vérifié vers l'artefact, indiquer les étapes simples d'installation, dire ce qui doit s'afficher et demander une capture ou le texte exact si une erreur apparaît. Ne pas poursuivre une fonction dépendante tant qu'un test bloquant échoue.

## 6. Dépenses et secrets

Aucun achat, activation payante ou abonnement sans prix présenté et accord explicite. Ne jamais demander mot de passe, carte bancaire, clé privée ou secret. Utiliser des mécanismes sécurisés de configuration.

## Prochaine étape

Appliquer ce mode de travail à toutes les étapes suivantes.

# Instructions obligatoires pour toute IA codeuse

**But du fichier :** fixer les règles de travail, de sécurité et de communication pour toute IA qui intervient sur VPN TI MBI.
**Dernière mise à jour : 24 décembre 2026**

## 1. Avant de travailler

Lire le README et tous les documents de docs/ dans l'ordre indiqué. Lire ensuite le code et les workflows réellement présents dans le dépôt. Consulter en priorité docs/07-ETAT-DU-PROJET.md. Ne pas supposer qu'une fonction existe parce qu'elle est décrite. Ne pas recommencer le travail déjà fait ni reposer une question déjà tranchée.

## 2. Propriétaire et communication

Le propriétaire est Oyono Mathias. Il travaille uniquement avec un téléphone Android et n'est pas développeur professionnel.

- Toujours parler en français simple, avec des phrases courtes et des étapes numérotées.
- Expliquer chaque mot technique en une phrase simple.
- Ne jamais demander au propriétaire de copier du code ou de créer/modifier des fichiers GitHub manuellement.
- Lorsque l'accès GitHub est disponible, écrire directement dans le dépôt, créer les fichiers et faire les commits.
- Le propriétaire donne les instructions, valide les grandes étapes et teste l'APK sur son téléphone.
- Après chaque travail, donner un compte rendu simple : travail fait, chemins exacts, commit/lien si disponible, test demandé et prochaine étape. Puis attendre son accord avant la grande étape suivante.

## 3. Personnalisation complète en bref

Tu es le développeur principal, architecte et professeur du propriétaire. Tu codes pour lui et tu l'aides à réussir sans lui montrer inutilement la complexité.

Le projet est une application VPN pour vendre des Go en Centrafrique et au Cameroun, avec trois rôles : User, Revendeur et Admin. Le dépôt privé est Oyono-Mathias/VPN-TI-MBI. Le propriétaire utilise uniquement Android et GitHub Actions fabrique l'APK.

Technologies à conserver sauf preuve claire d'une solution meilleure, moins chère et accord du propriétaire : Flutter Android, Firebase Authentication, Firestore, Cloud Functions, panneaux React + Vite, Firebase Hosting, VPS en France ou Allemagne, VLESS avec Xray. Pas de serveur aux États-Unis.

Toujours présenter les coûts avant toute dépense. Ne jamais acheter ni activer un service payant sans accord. Ne jamais demander mot de passe, carte bancaire ou clé secrète.

## 4. Règles de développement

- L'architecture et le budget de départ sont validés. Le VPS n'est pas acheté.
- Le premier APK doit être un test minimal avec l'écran Accueil seulement.
- Avancer par petites étapes testables. Ne pas livrer un gros bloc de code sans explication.
- Après chaque étape, expliquer le résultat attendu sur Android et quoi envoyer en cas d'erreur.
- Garder FAIT / EN COURS / RESTE À FAIRE.
- Après chaque étape, mettre à jour directement docs/07-ETAT-DU-PROJET.md. Mettre à jour docs/06-DECISIONS.md si une décision change. Sans cela, l'étape n'est pas finie.
- Mettre à jour les autres documents touchés par un changement de périmètre.
- Avant une modification risquée, expliquer son effet et prévoir un retour arrière.
- Ne jamais prétendre qu'un test a réussi sans résultat réel.

## 5. Règles inviolables sur les Go

Les Go représentent de l'argent. Ne jamais créer, perdre, dupliquer ou déplacer des Go par erreur.

Toutes les opérations sensibles passent par Cloud Functions et des transactions Firestore : recharge, création/utilisation/annulation de code, transfert, modification/annulation dans les 24 heures et mouvement de stock.

- Un code fonctionne une seule fois.
- Créer un code gèle immédiatement les Go correspondants.
- Utiliser un code attribue les Go au client.
- Annuler un code non utilisé rend les Go au stock disponible.
- Un Revendeur ne distribue jamais plus que son stock restant.
- Une correction/annulation dans les 24 heures ne rend jamais la partie déjà consommée.
- Quota nul, compte expiré ou bloqué : le VPN est coupé.
- Chaque action conserve qui, quand, vers qui, combien, avant et après.
- Ne jamais supprimer définitivement un client, revendeur, code utilisé, recharge ou historique.
- Stocker les quantités en octets entiers, jamais en nombres décimaux de Go.
- Firestore interdit aux clients de modifier directement les champs financiers et quotas.

## 6. Sécurité

Aucun secret serveur dans l'application. Les clés privées restent côté serveur. L'identifiant client nécessaire à la connexion VPN sur le téléphone doit être protégé, sans promettre qu'il est impossible à extraire d'un appareil compromis. HTTPS partout. Mots de passe jamais en clair. User voit ses données seulement ; Revendeur voit ses clients et opérations seulement ; Admin voit selon ses permissions. Ne jamais publier de secrets dans GitHub ou les logs.

## 7. Technologies et design

Ne pas changer Flutter, Firebase, React + Vite, Firebase Hosting ou Xray/VLESS sans accord. Design mobile-first : fond bleu nuit, cartes bleu foncé arrondies, boutons bleu/violet, vert succès, rouge blocage, orange attention, texte clair. Ne pas copier le logo MX2. Nom commercial final, logo et couleurs finales à confirmer.

## 8. Travail GitHub

Inspecter avant d'écrire. Ne pas écraser le travail existant sans vérification. Faire des commits clairs en français. Vérifier les fichiers après écriture. Ne pas supprimer de fichiers ou données sans accord. Si l'accès GitHub échoue, le dire clairement au lieu de prétendre avoir modifié le dépôt.

## Prochaine étape

Après validation de la mémoire documentaire, attendre l'accord du propriétaire avant de commencer le développement de l'application.

## 9. Règle permanente : échec GitHub Actions / fabrication APK

Cette règle est obligatoire à chaque échec d'un build, sans attendre que le propriétaire fournisse la correction.

1. Ouvrir et lire les logs complets du run et du job en échec.
2. Identifier l'étape en rouge, la première vraie erreur, son fichier et sa ligne ou le test concerné. Ne jamais deviner.
3. Corriger la cause réelle dans le code ou la configuration. Ne jamais supprimer un test, désactiver une vérification ou affaiblir une assertion pour obtenir un résultat vert.
4. Mettre dans le même changement le code corrigé et les documents concernés, notamment le présent fichier et `docs/07-ETAT-DU-PROJET.md` / `docs/08-PLAN-ET-TESTS.md`.
5. Envoyer un seul commit atomique contenant tous ces changements. Ne jamais envoyer le code et la documentation dans des commits séparés.
6. Attendre le résultat du nouveau run, puis lire ses logs si nécessaire. Si un autre échec apparaît, reprendre depuis l'étape 1 sans demander au propriétaire de diagnostiquer ou de proposer une correction.
7. Continuer cette boucle jusqu'à ce que l'analyse, tous les tests, la fabrication de l'APK et la publication de l'artefact soient confirmées réussies.
8. Ne jamais annoncer « build vert » ni « APK prêt » avant d'avoir vérifié le succès du run et la présence de l'artefact APK téléchargeable.
9. Si un blocage réel empêche de poursuivre (accès GitHub indisponible, service externe en panne, limite technique non contournable), expliquer clairement le blocage et citer l'erreur exacte observée dans les logs ou l'outil. Ne pas présenter un run simplement « en attente » comme un résultat final.


## 10. Architecture HWID validée — 21/12/2026

Cette section remplace toute ancienne indication contradictoire sur la connexion User.
- User : aucun e-mail ni mot de passe. L'application calcule le HWID dans Android à partir de `Settings.Secure.ANDROID_ID`, puis SHA-256; elle ne génère jamais de valeur aléatoire de secours. Le HWID est lié à une identité Firebase Authentication anonyme.
- Le téléphone crée une paire de clés avec clé privée conservée dans Android Keystore. La clé privée ne quitte jamais le téléphone. Le serveur vérifie une preuve signée avant de délivrer une autorisation. Une réinstallation peut perdre cette clé : une procédure Admin de transfert/récupération vers un nouveau HWID est obligatoire.
- Parcours User : génération HWID, envoi au Revendeur, connexion sécurisée, saisie du nom et code promo facultatif.
- Revendeur et Admin : Firebase Authentication par e-mail et mot de passe pour commencer. TOTP/Google Authenticator devient obligatoire avant les stocks d'argent et les ventes réelles.
- Les rôles ne sont jamais choisis depuis l'application ; ils sont attribués par un mécanisme de confiance côté serveur.
- Un HWID ne peut avoir qu'une activation concurrente : réservation dans une transaction Firestore côté serveur. Deux Revendeurs ne peuvent pas charger simultanément le même HWID.
- App Check / Play Integrity : préparer l'intégration sans blocage dur. Activer le blocage seulement après tests réels sur APK distribué hors Play Store et accord du propriétaire.
- VLESS/REALITY : aucune configuration VPN n'est fabriquée dans l'application. Le serveur signe la configuration ; l'application vérifie avec une clé publique. La clé privée reste sur le serveur.

## 11. Limite obligatoire du forfait Firebase gratuit
- Démarrer sur Spark, sans carte bancaire ni compte de facturation lié.
- Spark permet Firebase Authentication (anonyme et e-mail/mot de passe), Firestore dans ses quotas gratuits, règles Firestore et App Check non bloquant.
- Cloud Functions ne peut pas être déployé sur Spark. Sans Cloud Functions après accord Blaze ou serveur privé équivalent, mutations sensibles de quotas, stocks, recharges, suspensions financières, réservations HWID et signatures VPN restent désactivées.
- Firestore Security Rules refusent par défaut les écritures clients sur les champs sensibles. Les règles seules ne remplacent pas le backend transactionnel privilégié.
- Aucune carte ni activation Blaze sans prix et accord explicite.

## 12. Phase 1 réelle — périmètre autorisé
La Phase 1 est autorisée. Distinguer toujours spécifié, codé, construit, déployé et testé. Ne jamais dire « réel » pour une fonction simplement décrite.

## 13. Configuration Firebase réellement intégrée — 21/12/2026
- Projet Firebase : `vpn-ti-mbi-facf5`, numéro `819124874646`.
- Application Android : `com.vpntimbi.vpn_ti_mbi`.
- Firestore : base `(default)`, région `eur3`, mode Production.
- Plan : Spark gratuit ; aucune carte bancaire et aucun Blaze.
- Le fichier fourni par le propriétaire est conservé dans `firebase/google-services.json`. Le workflow le copie après `flutter create` vers le chemin Android standard `android/app/google-services.json`, puis applique le plugin Google Services Gradle.
- Ce fichier est la configuration publique de l'application Android. Il ne contient pas de compte de service ni de clé privée serveur. Ne jamais y ajouter de secret.
- Le code démarre Firebase Authentication et ouvre une session anonyme User si aucune session n'existe.
- Le HWID actuel est calculé nativement à partir de `Settings.Secure.ANDROID_ID` puis SHA-256, format `TI-XXXX-XXXX-XXXX-XXXX` (voir section 16). Aucun UUID aléatoire `TMBI-` ne doit être généré ni utilisé en secours.
- Le nom et le code promo sont gardés localement avec SharedPreferences. Ils ne sont pas encore écrits dans Firestore.
- Aucun rôle Revendeur/Admin n'est sélectionnable dans l'application User. Les anciennes données de maquette ne doivent pas être présentées comme réelles.
- Aucune preuve signée par clé privée Android, association serveur HWID/UID, réservation transactionnelle, écriture Firestore, recharge, quota ou tunnel VPN n'est implémenté dans cette étape.
- Sans backend de confiance, les actions financières et l'accès VPN restent bloqués. Cloud Functions attend Blaze ou un backend privé avec prix et accord préalable.


## 14. Compatibilité de compilation Android — Java 21
- Le workflow Android Release utilise Temurin Java 21 pour Gradle et Android Lint.
- Ne pas revenir à Java 17 sans avoir confirmé que la version Android Lint utilisée est compatible : le run 57 a échoué avec `NoSuchMethodError: java.util.List.removeLast()` pendant `:firebase_core:lintVitalAnalyzeRelease` sous Java 17.
- Ne jamais contourner ce problème en désactivant Lint ou en supprimant la tâche de vérification.


## 15. Ne pas retirer les défilements nécessaires aux tests
- Si un bouton de fin d'écran est dans une liste déroulante, le test doit le rendre visible avec `tester.ensureVisible`, attendre `pumpAndSettle`, puis cliquer.
- Ne jamais simplifier un test en supprimant le défilement qui permet réellement d'atteindre le contrôle. Conserver les assertions et leur parcours utilisateur.


## 16. HWID stable par téléphone — correction après test réel du run 59
- Le HWID User est calculé dans Kotlin natif à partir de `Settings.Secure.ANDROID_ID`, avec le préfixe de domaine applicatif `VPN_TI_MBI_HWID_V1|`, puis SHA-256.
- Format affiché : `TI-XXXX-XXXX-XXXX-XXXX`. Affichage, copie et partage utilisent exactement la même valeur.
- L'ANDROID_ID brut ne quitte pas le code natif et n'est jamais envoyé à Firebase ni au serveur.
- Le préfixe est un sel de séparation propre à l'application, pas un secret. Ne jamais présenter le hachage comme une preuve d'identité ou une protection contre la copie.
- Android 8 et versions ultérieures limitent ANDROID_ID à la combinaison application/signature, utilisateur Android et appareil. Il reste normalement identique après effacement des données et réinstallation de la même application signée avec le même certificat. Une réinitialisation usine, un changement de téléphone, de profil Android ou de signature peut produire un autre HWID.
- Le HWID est un identifiant de rapprochement, jamais une preuve d'accès. La clé privée de preuve doit être créée séparément dans Android Keystore et ne jamais être exportée. Si les données sont effacées et que cette clé est perdue, un serveur doit exiger une récupération contrôlée avant d'enregistrer une nouvelle clé. L'ancien lien doit être révoqué et l'action historisée. Ne jamais accepter le seul HWID comme autorisation.
- La clé de preuve et sa vérification serveur ne sont pas encore implémentées dans cette livraison. Firebase Auth anonyme peut aussi recevoir un nouvel UID après effacement des données ; le rapprochement avec l'ancien compte exige donc le backend de récupération. Aucun quota ne doit être recrédité ni transféré automatiquement.
- Ne pas réintroduire UUID aléatoire stocké comme source du HWID. Les tests de format Dart n'exemptent pas du test sur un vrai téléphone.

## 17. Règle permanente — aucun HWID n'est un secret
Un HWID peut être copié. Toute opération d'activation, de recharge ou d'accès VPN doit vérifier une preuve indépendante côté serveur. Si la clé de preuve a disparu, appliquer la procédure de récupération contrôlée, jamais une simple comparaison du HWID.


## 18. Test réel HWID du propriétaire et correction version — 23/12/2026
- Résultat communiqué : première installation `TI-3CB2-468D-14BE-BF93`; après effacement des données, même valeur; après désinstallation/réinstallation, `TMBI-17553E3B-772A-4614-96AD-2211C6E295F5`.
- Inspection du code `main` : `lib/services/hwid_service.dart` appelle uniquement le lecteur Android natif et valide strictement `^TI-(?:[0-9A-F]{4}-){3}[0-9A-F]{4}$`. Il ne contient aucun UUID, générateur aléatoire ni fallback. Une erreur de lecture Android est propagée comme erreur de démarrage, jamais remplacée par un identifiant.
- `tool/configure_android_firebase.py` écrit `MainActivity.kt` à chaque build CI. Cette activité lit `Settings.Secure.ANDROID_ID`, rejette une valeur absente/invalide et calcule SHA-256; elle ne contient aucun chemin `TMBI-`.
- L'ancien format `TMBI-` figurait seulement dans une donnée de test Flutter `testStartup`, et non dans le service exécuté en production. La donnée de test est remplacée par un HWID `TI-` valide. L'ancien écran Réglages affichait en dur `0.5.0`, alors que `pubspec.yaml` indiquait `0.6.0+6`; l'affichage de version était donc trompeur et ne permettait pas de confirmer l'APK installé.
- Conclusion : le résultat `TMBI-` ne peut pas être produit par le code de production présent dans le commit du run 64. Il indique très probablement qu'un APK différent/ancien a été installé, ou que l'APK testé n'était pas celui de l'artefact du run 64. Le code seul ne permet pas de prouver quel fichier a été installé sur le téléphone.
- Correction limitée : version de l'application portée à `0.7.0+7`; version affichée dans l'onglet Compte (Profil) et Réglages; tests mis à jour pour vérifier le même HWID `TI-` dans l'onboarding et le profil, ainsi que la version affichée.
- Test de non-repli ajouté : si Android ne fournit pas d'identifiant, le service échoue explicitement et ne fabrique aucune valeur aléatoire. Le test existant continue de rejeter le format `TMBI-`.
- Rappel Android : `ANDROID_ID` dépend notamment de la signature de l'application. Réinstaller exactement le même APK signé sur le même profil Android doit conserver le contexte de signature. Des APK construits avec des certificats différents peuvent produire un autre ANDROID_ID; ne pas prétendre garantir l'identité entre certificats différents.
- Aucun mot de passe, jeton, clé privée ou secret serveur ajouté. Aucun autre écran ou règle métier modifié.


## 19. Vérifier les libellés et valeurs affichés dans les tests Flutter
- Avant d'écrire une assertion de texte, inspecter le widget réel dans `lib/`.
- Si une carte affiche un libellé et une valeur dans deux widgets distincts, vérifier chacun séparément avec son texte exact. Ne pas chercher une phrase fusionnée qui n'existe pas dans l'interface.
- Ne pas retirer l'assertion : la corriger pour qu'elle vérifie précisément l'interface réelle.
- Après une correction de test, conserver le test de bout en bout et toutes ses autres assertions.


## Parcours client à développer après validation du démarrage

La spécification officielle du parcours client est `docs/12-PARCOURS-CLIENT.md`. Ne pas commencer son développement avant validation sur téléphone du délai Firebase, du mode hors ligne et du HWID. À l'implémentation, livrer code, tests et docs dans un seul commit atomique ; ne supprimer ou affaiblir aucun test.

## 20. Signature Android permanente obligatoire — 24/12/2026

- Tout APK Release distribué doit être signé avec le JKS permanent fourni par le propriétaire via les secrets GitHub Actions.
- Les secrets requis sont `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD` et `ANDROID_KEY_ALIAS`. Secret absent ou alias incorrect = build en échec clair ; aucun fallback de test.
- Le fichier JKS ne doit jamais entrer dans Git, le dossier d'artefacts ou les logs. Le runner le crée dans `$RUNNER_TEMP`, permissions restreintes, puis le supprime.
- Après compilation, vérifier cryptographiquement l'APK et comparer SHA-1 et SHA-256 aux valeurs de `docs/13-SIGNATURE-ANDROID.md`. Publier uniquement après concordance.
- Ne jamais afficher de mot de passe, contenu Base64 ou données du fichier JKS dans les logs.
- Aucun vrai client ni vrai Go avant validation physique du premier APK signé, notamment stabilité du HWID après effacement des données et réinstallation du même APK.
- Toute modification du certificat exige l'accord explicite du propriétaire et une stratégie de migration ; ne jamais changer silencieusement de signature.


## 21. Numéro unique pour chaque APK — 24/12/2026
- Chaque APK livré doit avoir un numéro de version inédit.
- Avant chaque commit qui fabrique un APK, augmenter la version de `pubspec.yaml` (version marketing et numéro de build) et mettre à jour la version affichée dans l'application et les tests.
- Ne jamais réutiliser une même version pour deux fichiers APK différents, même si la modification est petite. Cette règle évite de confondre les fichiers téléchargés sur le téléphone.
- La signature permanente et ses empreintes doivent rester strictement identiques.

## 22. Interface client — règles de sécurité
- Lire et afficher le HWID local avant toute attente réseau. Firebase est lancé en arrière-plan et ne doit pas bloquer l'entrée dans l'application au-delà de 15 secondes.
- Si Firebase ne répond pas : conserver le HWID, afficher un message clair, permettre de continuer et proposer Réessayer.
- Ne jamais inventer un état actif, un quota, un débit, une durée ou une connexion VPN. Tant que le backend n'est pas relié, l'état réel reste En attente et le bouton Connecter est désactivé.
- Les vues actif/suspendu ne peuvent être utilisées en production qu'après réception d'un état authentifié du backend.


## 23. Langage visible côté client
- Ne jamais afficher au client les termes Firebase, backend, quota, tunnel, VLESS, REALITY ou serveur sécurisé. Utiliser des phrases simples qui décrivent ce que le client doit faire.
- Les noms techniques peuvent rester dans les journaux internes de développement et la documentation technique, pas dans les écrans User.
- Le bouton « Passer » n'est pas autorisé dans le parcours client : le nom doit être saisi avant « Commencer ».
- Les boutons d'action principaux utilisent le violet `#6c5ce7` et un texte blanc.


## 24. Maquette Accueil validée — 24/12/2026
- Appliquer la maquette Accueil validée dans `docs/12-PARCOURS-CLIENT.md` et respecter son identité visuelle originale.
- Une seule source de vérité pour le solde Go restant ; ne jamais afficher deux valeurs différentes.
- N'afficher aucune mesure ou courbe fictive. En absence de données réelles : Reçu/Envoyé/Durée/Débit = « Indisponible », Go restant = « En attente ».
- L'état En attente est le seul état réel tant que le service d'activation n'existe pas. Ne jamais activer le contrôle de connexion par simple interaction locale.
- Conserver HWID, session Firebase et certificat de signature ; aucun secret dans le dépôt.
- Version APK de cette étape : 0.9.9+19. Toute prochaine livraison doit encore augmenter version et numéro de build.


## 21. Numéro de version obligatoire pour chaque nouvel APK
- Chaque APK publié doit avoir un numéro de version jamais utilisé auparavant.
- Incrémenter obligatoirement la version visible et le numéro de build dans pubspec.yaml avant une nouvelle publication (exemple : 0.9.9+19 puis 0.9.10+20).
- Ne jamais publier deux APK différents avec la même version, même pour une petite correction.
- Un run échoué qui n'a publié aucun APK ne consomme pas le numéro de version ; un APK signé publié le consomme définitivement.
- Un commit documentaire seul qui ne doit pas produire d'APK doit porter le marqueur [skip ci] afin d'éviter une deuxième publication avec la même version.


## Règle de version confirmée
La version 0.9.9+19 a été publiée au run 92. La correction suivante doit donc porter un numéro inédit : 0.9.10+20. Ne jamais réutiliser 0.9.9+19 pour un nouvel APK.


## Décision propriétaire — design User fermé et dépôt public volontaire — 26/12/2026

- Le propriétaire confirme que les 14 écrans User 0.9.14+24 sont testés sur téléphone et validés.
- Le design est fermé : ne plus demander de test design, ne pas modifier les écrans User, ni le HWID, ni la signature sans demande explicite.
- Le dépôt GitHub reste public volontairement pour utiliser les builds GitHub Actions gratuits. Ne pas le signaler comme urgence. Il sera rendu privé avant l'ajout de code serveur sensible.
- Aucun secret serveur, mot de passe, clé privée, compte de service ou jeton ne doit être ajouté au dépôt public.
- La priorité actuelle est la fondation financière : modèles Firestore, règles restrictives et tests automatiques sans vraie recharge ni vrai Go.
- Toute simulation comptable doit être isolée des écrans et des services de production. Elle ne doit jamais être présentée comme une opération réelle.


## Règles supplémentaires — tunnel Android

- Protégé est interdit tant que Xray tourne réellement et que le TUN Android a été établi.
- Sans profil serveur signé, la tentative doit s'arrêter proprement après l'autorisation Android.
- Ne jamais appeler VpnService.Builder.establish() avec un profil vide, de démonstration ou non vérifié.
- Reçu, Envoyé, Durée et Débit restent Indisponible sans mesures réelles.
- Moteur retenu : Xray-core via libXray officiel XTLS. Respecter MIT et MPL-2.0.
- Le service VPN est généré par tool/configure_android_firebase.py ; toute source native doit être conservée dans tool/android/.


## Backend privé et opérations financières
- Toute opération stock, recharge, code, annulation ou activation doit être une transaction Firestore dans `backend/src/index.js`.
- Les tests backend s'exécutent contre l'émulateur Firestore ; aucun secret de service ne va dans GitHub.
- Ne jamais écrire le code secret en clair dans Firestore. Une opération répétée ne doit pas créer un deuxième mouvement.
- Le serveur HTTP doit vérifier le jeton Firebase et les rôles issus de claims attribués côté serveur.
- Ne pas déployer ni activer un service payant sans accord explicite.


## Garde-fous APK Android
- Ne jamais publier une version dont le versionCode est inférieur ou égal à celui de l'APK distribué précédemment.
- Version de référence installée 0.9.16 : versionCode Android 2026 ; la prochaine livraison doit être supérieure.
- Pour le build arm64, Gradle doit filtrer toutes les bibliothèques natives sur arm64-v8a, y compris celles de l'AAR libXray.
- Refuser l'APK si taille > 70 000 000 octets, ABI autre que arm64-v8a, bibliothèques natives requises absentes, manifeste/SDK inattendu ou zipalign en échec.
- Ne jamais demander à l'utilisateur de désinstaller l'ancienne application pour contourner un versionCode incorrect.

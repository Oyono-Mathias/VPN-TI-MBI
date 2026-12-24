# Signature Android permanente — 24 décembre 2026

## Certificat officiel de publication

Le propriétaire a créé sur son téléphone Android, avec Termux et Java 25, le fichier privé `vpn-ti-mbi-release.jks`.

- Alias : `vpn-ti-mbi-release`.
- Validité déclarée : jusqu'en 2054.
- Sauvegarde chiffrée : créée, testée et conservée dans Téléchargements et dans son Drive privé.
- Les mots de passe et le fichier du certificat ne sont pas dans le dépôt.
- Les quatre secrets GitHub Actions sont déclarés par le propriétaire :
  - `ANDROID_KEYSTORE_BASE64`
  - `ANDROID_KEYSTORE_PASSWORD`
  - `ANDROID_KEY_PASSWORD`
  - `ANDROID_KEY_ALIAS`

## Empreintes publiques attendues

SHA-1 :

`26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3`

SHA-256 :

`BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16`

Le workflow doit lire ces deux empreintes sur le certificat réellement intégré à l'APK Release et refuser la publication si l'une diffère.

## Règles de sécurité du workflow

- Le fichier JKS est décodé uniquement dans `$RUNNER_TEMP`, hors du dépôt.
- Le fichier est supprimé à la fin de l'étape, même si la compilation échoue.
- Aucun mot de passe n'est écrit dans les fichiers du dépôt, dans les logs ou dans l'artefact.
- Le workflow échoue explicitement si l'un des quatre secrets manque, si l'alias n'est pas celui attendu, si le fichier est vide, si l'outil de vérification est absent ou si les empreintes ne correspondent pas.
- La signature Release est obligatoire. Aucun retour silencieux à la signature de test n'est permis.
- Seul l'APK est publié dans l'artefact `vpn-ti-mbi-signed-apk`.

## HWID et première installation signée

Le premier APK portant ce certificat peut produire un nouveau HWID, car Android associe `ANDROID_ID` au certificat de signature, à l'appareil et au profil Android. Le propriétaire devra noter ce nouveau HWID lors du premier lancement signé.

Après cette transition, les futures versions doivent toujours être signées avec exactement ce même certificat. Sur le même téléphone et le même profil Android, le HWID doit rester stable après mise à jour, effacement des données et réinstallation du même APK signé. Une réinitialisation usine, un changement d'appareil/profil ou une modification de certificat peut toutefois changer l'ANDROID_ID ; aucune promesse absolue ne doit masquer ces limites Android.

## Conditions avant les vrais clients et les vrais Go

Aucun vrai client, aucune vente et aucun Go réel avant :
1. le succès du workflow avec analyse et tous les tests ;
2. la vérification des empreintes SHA-1 et SHA-256 de l'APK ;
3. l'installation sur le téléphone du propriétaire ;
4. la comparaison du HWID après installation initiale, effacement des données, désinstallation et réinstallation du même APK ;
5. la confirmation que les trois valeurs de contrôle sont identiques au HWID initial.

La signature de l'APK ne signifie pas que les opérations de quota, stock, recharge ou tunnel VPN sont déjà implémentées.

## Premier contrôle CI — run 71

Le run 71 a réussi l'analyse et les 13 tests, puis a arrêté la signature avant compilation car la valeur du secret d'alias ne correspondait pas strictement à l'alias attendu. Le workflow a été ajusté pour enlever les espaces/retours à la ligne accidentels avant le contrôle. Le secret n'a pas été affiché et aucun APK non signé ou signé par une clé de test n'a été publié.

## Ajustement de configuration après le run 72

Le nom d'alias `vpn-ti-mbi-release` est une information publique, non un secret. Le workflow exige toujours que le secret `ANDROID_KEY_ALIAS` existe, mais il utilise la valeur confirmée fixée dans la configuration Gradle. Les mots de passe et le JKS restent exclusivement dans les trois secrets privés et le fichier temporaire du runner.

## Première signature vérifiée sur l'APK — run 73

Le 24 décembre 2026, le workflow a construit et vérifié l'APK Release `0.8.0+9`. Les empreintes lues depuis le fichier APK correspondent exactement à celles du certificat documenté ci-dessus. L'artefact publié porte le nom `vpn-ti-mbi-signed-apk`, ID `17745433818`. La vérification physique sur le téléphone reste à faire.


## Validation physique définitive du HWID — run 74 — 24 décembre 2026
- Version APK testée : `0.8.0+9`.
- Installation initiale : `TI-30E9-CFEC-D4CB-4FA7`.
- Après effacement des données : `TI-30E9-CFEC-D4CB-4FA7`.
- Après désinstallation et réinstallation du même APK : `TI-30E9-CFEC-D4CB-4FA7`.
- Après un deuxième effacement des données : `TI-30E9-CFEC-D4CB-4FA7`.
- Les quatre valeurs sont identiques. Le propriétaire confirme que SHA-1 et SHA-256 lues sur l'APK correspondent au certificat permanent.
- Ce HWID est le premier identifiant définitif confirmé sur le téléphone de test. Il ne doit pas être remplacé par un UUID ou une valeur aléatoire.


## Vérification de signature — run 81 — 24 décembre 2026
- APK : version `0.9.6+16`, artefact `17753735140`.
- SHA-1 lue sur l'APK : `26:84:D4:15:B8:EB:99:1A:CA:8B:4D:99:3E:A9:3A:22:79:05:35:E3`.
- SHA-256 lue sur l'APK : `BD:6B:16:29:DC:AA:99:B4:EA:1F:E1:4D:7E:E9:BA:B4:22:2A:A9:86:E1:02:C9:11:88:9A:1B:75:BB:42:D3:16`.
- Le workflow a comparé les deux empreintes à celles du certificat permanent ; résultat réussi.
- Run : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51548791783
- Artefact : https://github.com/Oyono-Mathias/VPN-TI-MBI/actions/runs/51548791783/artifacts/17753735140
- La prochaine version attribuée pour la livraison après mise à jour des documents est `0.9.7+17`.

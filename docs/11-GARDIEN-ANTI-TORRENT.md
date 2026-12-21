# Gardien — Protection anti-Torrent et prévention des abus

**But :** décrire les protections serveur et le système Gardien qui surveille les usages anormaux, protège les comptes et avertit l'Admin.
**Dernière mise à jour : 21 décembre 2026**

> Important : ce document définit le comportement à construire. Il ne signifie pas que le blocage est déjà actif. La version Flutter 0.3.0+3 est une maquette ; aucun VPS VPN n'est encore acheté ou configuré. Aucune protection réseau réelle ne doit être annoncée avant les tests sur serveur.

## 1. Objectif et limites

VPN TI MBI interdit l'utilisation du service pour le partage ou le téléchargement de contenus protégés sans autorisation, notamment par BitTorrent. Le but est de réduire les abus, les plaintes et le risque de suspension par l'hébergeur, tout en laissant fonctionner la navigation et les applications normales.

Aucune technique ne garantit zéro plainte ou zéro faux négatif. Un hébergeur peut toujours recevoir une plainte ou suspendre un service. Il faut aussi publier des conditions d'utilisation exactes, traiter les signalements rapidement et respecter les lois applicables.

## 2. Blocage BitTorrent sur le serveur

- Le serveur Xray doit appliquer une règle de refus du trafic reconnu comme BitTorrent avant la sortie Internet.
- La règle doit être appliquée côté VPS, jamais seulement dans l'application Android.
- Les règles doivent être testées avec des essais BitTorrent contrôlés et des essais de navigation normale.
- Ne pas bloquer globalement TCP, UDP, HTTPS ou QUIC : cela casserait des usages normaux.
- Si le protocole est chiffré, déguisé ou non reconnu, le filtrage par signature peut ne pas le détecter. Compléter par les limites de débit, la surveillance Gardien et le filtrage des domaines connus.
- Toute règle Xray ou pare-feu doit être validée avec la version réellement installée. Ne pas copier une directive supposée compatible sans test.

**Résultat attendu :** les connexions BitTorrent détectées sont refusées ; les sites HTTPS, messageries, appels et autres usages normaux continuent de fonctionner.

## 3. Domaines de trackers et listes actualisées

- Maintenir une liste de domaines de trackers et services d'indexation BitTorrent connus.
- Mettre à jour cette liste automatiquement selon une fréquence définie par l'Admin.
- Utiliser des sources publiques fiables et autorisées, enregistrer leur origine, leur date, leur version et une empreinte de contrôle.
- Valider chaque mise à jour avant activation ; rejeter un fichier invalide ou trop volumineux.
- Garder la dernière version valide et permettre un retour arrière.
- Ajouter une liste d'autorisation contrôlée pour éviter de bloquer un domaine légitime par erreur.
- Appliquer le filtrage au DNS utilisé par le VPS et, si nécessaire, aux connexions sortantes par nom de domaine.
- Empêcher les clients de contourner simplement le filtrage DNS en utilisant un DNS externe non autorisé, sans bloquer le DNS chiffré utilisé par les usages autorisés sans stratégie testée.
- Ne jamais considérer la liste de domaines comme une protection suffisante : les adresses changent et certains clients utilisent des connexions directes.

Le dépôt contient la configuration et le mécanisme de mise à jour, pas des secrets ni une copie figée présentée comme complète. Chaque mise à jour est journalisée.

## 4. Le Gardien — surveillance des comptes

Le Gardien reçoit des statistiques par identifiant client VPN. Il examine au minimum :

1. **Connexions simultanées :** nombre de sessions actives pour un même compte.
2. **Adresses sources :** nombre d'adresses IP distinctes observées dans une fenêtre de temps.
3. **Envoi de données :** octets envoyés, vitesse d'envoi et rapport envoi/réception sur une période.
4. **Événements réseau :** tentatives BitTorrent reconnues, domaines bloqués et répétition des refus.
5. **Quota :** volume restant, consommation récente et date d'expiration.

Les seuils sont des réglages Admin, pas des nombres inventés dans le code. Ils doivent être calibrés avec des usages réels : plusieurs appareils d'une famille, changement de réseau mobile/Wi-Fi et déplacement peuvent produire plusieurs adresses IP sans fraude.

## 5. Réaction progressive du Gardien

Ordre obligatoire :

1. **Observer :** enregistrer le signal, l'heure, le compte et les mesures utiles.
2. **Avertir / ralentir :** en cas de dépassements répétés ou de signaux concordants, réduire temporairement le débit du compte et afficher un avertissement.
3. **Suspendre :** si le comportement continue ou si une règle interdite est clairement détectée, désactiver l'identifiant Xray du compte et couper ses sessions.
4. **Alerter l'Admin :** créer une alerte visible dans le panneau Admin et une notification.
5. **Décision Admin :** l'Admin peut confirmer le blocage, lever la sanction ou demander une vérification. Chaque décision est historisée.

Un seul changement d'adresse IP ne doit pas suffire à bloquer un client. Prévoir une période de grâce, des seuils configurables et une protection contre les faux positifs. Les actions automatiques doivent pouvoir être examinées par l'Admin.

## 6. Quota et coupure automatique

- Chaque compte possède un quota total, restant et consommé en octets.
- Xray mesure le trafic par identifiant client individuel.
- L'agent serveur envoie des relevés avec compteur cumulatif ou identifiant de lot anti-doublon.
- Le backend déduit uniquement les nouveaux octets, avec transactions Firestore.
- Lorsque le quota restant atteint zéro, le backend désactive l'identifiant Xray et ferme les sessions.
- La cible de synchronisation est environ cinq secondes ; un petit dépassement avant coupure reste possible et doit être mesuré.
- Un compte expiré, bloqué ou désactivé est également coupé, même s'il reste du quota.

## 7. Alertes dans le panneau Admin

Chaque alerte doit afficher :
- User concerné et HWID logique ;
- Revendeur qui a créé le compte ;
- serveur et période concernés ;
- motif et indicateurs mesurés ;
- nombre de connexions et d'adresses distinctes ;
- volume envoyé/reçu ;
- action du Gardien : observation, ralentissement ou suspension ;
- date, statut de traitement et décision Admin.

L'Admin peut filtrer, ouvrir le compte, consulter son historique et prendre une décision. Aucun bouton ne doit effacer les preuves ou l'historique.

## 8. Règles à accepter avant l'accès

L'application User et le panneau Revendeur affichent les règles avant de donner accès aux fonctions. L'utilisateur doit accepter la version en vigueur. En cas de nouvelle version obligatoire, l'accès est suspendu jusqu'à acceptation.

### User
- Le partage ou téléchargement BitTorrent/Torrent est interdit.
- Les activités illégales et le partage de contenus sans autorisation sont interdits.
- En cas de violation confirmée, le compte peut être ralenti, suspendu ou fermé.
- La politique de remboursement doit respecter les lois applicables et les conditions de vente communiquées avant paiement. Ne pas afficher une clause « aucun remboursement » comme absolue si la loi impose une exception.

### Revendeur
- Vente et communication en privé uniquement.
- Interdiction de publier publiquement les offres VPN sur Facebook ou d'autres réseaux publics.
- Interdiction de booster ou sponsoriser une publication.
- Interdiction de citer publiquement les noms des opérateurs téléphoniques.
- Interdiction d'utiliser les mots « illimité », « gratuit » ou « faille » dans les publicités et offres.
- Interdiction de promettre un accès ou un avantage non validé par l'Admin.
- Le Revendeur doit respecter les règles User et ne pas encourager le Torrent.

L'acceptation est enregistrée avec l'identifiant du compte, le rôle, la version des règles et la date/heure. Conserver l'historique des versions acceptées.

## 9. Sanctions Revendeur

Si une violation est confirmée, l'Admin peut :
- suspendre immédiatement l'accès au panneau Revendeur ;
- empêcher les nouvelles recharges, créations de codes et distributions ;
- geler le stock disponible et les montants non distribués, le temps de l'examen ;
- désactiver les codes non utilisés selon une procédure historisée ;
- envoyer une notification et enregistrer le motif.

**Geler ne signifie pas supprimer l'argent ou les Go.** Le solde et tous les mouvements restent visibles dans le registre. Les quotas déjà attribués aux clients ne sont pas effacés automatiquement. Toute restitution, retenue ou décision financière doit respecter les conditions de vente et la loi applicable.

## 10. Traçabilité et confidentialité

- Conserver les événements nécessaires à la sécurité : compte, heure, serveur, mesure, décision et résultat.
- Protéger les journaux Admin ; ne pas exposer les adresses IP à d'autres Users ou Revendeurs.
- Limiter l'accès aux données aux Admins autorisés.
- Définir une durée de conservation et une procédure de suppression conforme aux lois applicables avant la mise en production.
- Ne jamais enregistrer de mots de passe, clés privées VPN ou secrets dans les logs.
- Ne pas collecter le contenu des communications : la surveillance porte sur les métadonnées techniques nécessaires à la sécurité.

## 11. Données Firestore à prévoir

- `security_events` : signal détecté, compte, type, mesures, date, résultat et identifiant de lot.
- `gardien_state` : niveau courant par compte, débit appliqué, début/fin de limitation et état de suspension.
- `blocked_domains_versions` : version, source, empreinte, date de mise à jour et statut de validation.
- `rule_versions` : texte/version des règles User et Revendeur, date d'entrée en vigueur.
- `rule_acceptances` : compte, rôle, version acceptée, date/heure et version de l'application.
- `reseller_sanctions` : Revendeur, motif, panneau suspendu, stock gelé, auteur Admin, dates et décision.
- `audit_logs` : conserver aussi les actions et décisions du Gardien.

Les écritures de statut, quota, sanctions et stock passent par Cloud Functions. Les événements sont ajoutés sans écraser l'historique. Les adresses IP et volumes sont des métadonnées sensibles : accès limité et conservation minimale.

## 12. Tests obligatoires avant activation

- [ ] Un client BitTorrent de test est bloqué côté serveur.
- [ ] Navigation HTTPS normale, messagerie et appels continuent.
- [ ] Les trackers de test présents dans la liste sont bloqués.
- [ ] Une mise à jour valide de la liste est appliquée.
- [ ] Une liste invalide est rejetée et la version précédente reste active.
- [ ] Un changement d'IP mobile normal ne bloque pas seul le compte.
- [ ] Trop de sessions simultanées déclenche l'observation ou le ralentissement selon les seuils.
- [ ] Plusieurs IP inhabituelles et signaux concordants déclenchent une alerte.
- [ ] Un envoi anormal répété déclenche ralentissement puis suspension selon les seuils.
- [ ] L'Admin reçoit et traite l'alerte.
- [ ] La suspension coupe réellement les sessions Xray.
- [ ] Le quota épuisé coupe le VPN et ne peut pas devenir négatif.
- [ ] L'acceptation des règles est obligatoire et versionnée.
- [ ] Le panneau Admin montre le Revendeur créateur du client.
- [ ] La sanction Revendeur bloque le panneau et gèle le stock sans supprimer les soldes ni les historiques.
- [ ] Les quotas déjà attribués aux clients ne disparaissent pas.
- [ ] Les faux positifs, redémarrages VPS et pertes de connexion de l'agent sont testés.

## 13. État d'implémentation

**Spécification écrite — non implémentée.** Aucun blocage Torrent, Gardien, filtrage DNS, système d'acceptation ou sanction automatique n'est actif dans la maquette Flutter 0.3.0+3. La mise en service exige le développement serveur, le backend, les panneaux et des tests sur VPS après accord sur le coût d'hébergement.

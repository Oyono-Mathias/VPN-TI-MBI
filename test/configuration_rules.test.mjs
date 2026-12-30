import { readFileSync } from 'node:fs';
import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';
import {
  initializeTestEnvironment, assertSucceeds, assertFails
} from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, query, setDoc, updateDoc, where
} from 'firebase/firestore';

let env;
const projectId = 'demo-vpn-ti-mbi';

const mode = (overrides = {}) => ({
  nom_affiche: 'MTN Cameroun 01',
  pays: 'Cameroun',
  code_pays: 'CM',
  operateur: 'MTN',
  protocole: 'VLESS',
  sous_titre: 'Disponible',
  ordre: 1,
  visible: true,
  actif: true,
  recommande: false,
  config_version: 68,
  ...overrides,
});

const server = (overrides = {}) => ({
  nom: 'France',
  pays: 'France',
  ville: 'Paris',
  statut: 'en_ligne',
  ordre: 1,
  visible: true,
  actif: true,
  config_version: 68,
  charge_niveau: 'faible',
  ...overrides,
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId,
    firestore: { rules: readFileSync('firestore.rules', 'utf8') },
  });

  await env.withSecurityRulesDisabled(async context => {
    const db = context.firestore();
    await setDoc(doc(db, 'admins/admin-active'), { role: 'admin', active: true });
    await setDoc(doc(db, 'admins/admin-inactive'), { role: 'admin', active: false });
    await setDoc(doc(db, 'admins/user-a'), { role: 'user', active: false });
    await setDoc(doc(db, 'config_publications/current'), {
      version: 68, statut: 'publiee', publiee_at: new Date(),
      message: 'Configuration mise à jour', min_app_version: 66,
    });
    await setDoc(doc(db, 'config_publications/draft'), {
      version: 68, statut: 'brouillon', publiee_at: null,
      message: 'Configuration mise à jour', min_app_version: 66,
    });

    await setDoc(doc(db, 'modes_connexion/mtn_cm_01_v68'), mode());
    await setDoc(doc(db, 'modes_connexion/mtn_cm_02_v68'), mode({
      nom_affiche: 'MTN Cameroun 02', ordre: 2, visible: false,
    }));
    await setDoc(doc(db, 'modes_connexion/mtn_cm_01_v69'), mode({ config_version: 69 }));
    await setDoc(doc(db, 'serveurs_vpn/fr_paris_v68'), server());
    await setDoc(doc(db, 'serveurs_vpn/de_francfort_v68'), server({
      nom: 'Allemagne', pays: 'Allemagne', ville: 'Francfort',
      ordre: 2, visible: false, actif: false,
    }));
    await setDoc(doc(db, 'serveurs_vpn/fr_paris_v69'), server({ config_version: 69 }));
  });
});

after(async () => { await env?.cleanup(); });

const userDb = () => env.authenticatedContext('user-a').firestore();
const resellerDb = () => env.authenticatedContext('reseller-a').firestore();
const adminDb = () => env.authenticatedContext('admin-active').firestore();
const inactiveAdminDb = () => env.authenticatedContext('admin-inactive').firestore();
const anonDb = () => env.unauthenticatedContext().firestore();

test('01 — User lit un mode visible de la version publiée', async () => {
  await assertSucceeds(getDoc(doc(userDb(), 'modes_connexion/mtn_cm_01_v68')));
});
test('02 — User ne lit pas un mode invisible', async () => {
  await assertFails(getDoc(doc(userDb(), 'modes_connexion/mtn_cm_02_v68')));
});
test('03 — User ne lit pas un mode d’une version non publiée', async () => {
  await assertFails(getDoc(doc(userDb(), 'modes_connexion/mtn_cm_01_v69')));
});
test('04 — User ne crée ni ne modifie un mode', async () => {
  const db = userDb();
  await assertFails(setDoc(doc(db, 'modes_connexion/mtn_cm_02_v69'), mode({
    nom_affiche: 'MTN Cameroun 02', config_version: 69,
  })));
  await assertFails(updateDoc(doc(db, 'modes_connexion/mtn_cm_01_v68'), { ordre: 9 }));
});
test('05 — Revendeur ne crée ni ne modifie un serveur', async () => {
  const db = resellerDb();
  await assertFails(setDoc(doc(db, 'serveurs_vpn/fr_paris_v69'), server({ config_version: 69 })));
  await assertFails(updateDoc(doc(db, 'serveurs_vpn/fr_paris_v68'), { ordre: 9 }));
});
test('06 — Admin actif écrit un mode valide', async () => {
  await assertSucceeds(setDoc(doc(adminDb(), 'modes_connexion/mtn_cm_01_v69'), mode({ config_version: 69 })));
});
test('07 — Non connecté ne lit pas un mode', async () => {
  await assertFails(getDoc(doc(anonDb(), 'modes_connexion/mtn_cm_01_v68')));
});
test('08 — User lit un mode visible publié même si inactif', async () => {
  await env.withSecurityRulesDisabled(async c => {
    await setDoc(doc(c.firestore(), 'modes_connexion/mtn_cm_02_v68'), mode({
      nom_affiche: 'MTN Cameroun 02', actif: false, visible: true,
    }));
  });
  await assertSucceeds(getDoc(doc(userDb(), 'modes_connexion/mtn_cm_02_v68')));
});
test('09 — User ne lit pas un serveur invisible', async () => {
  await assertFails(getDoc(doc(userDb(), 'serveurs_vpn/de_francfort_v68')));
});
test('10 — User lit un serveur visible publié même si inactif', async () => {
  await env.withSecurityRulesDisabled(async c => {
    await setDoc(doc(c.firestore(), 'serveurs_vpn/de_francfort_v68'), server({
      nom: 'Allemagne', pays: 'Allemagne', ville: 'Francfort',
      visible: true, actif: false, ordre: 2,
    }));
  });
  await assertSucceeds(getDoc(doc(userDb(), 'serveurs_vpn/de_francfort_v68')));
});
test('11 — User ne lit pas current si son statut est brouillon', async () => {
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'config_publications/current'), { statut: 'brouillon' });
  });
  await assertFails(getDoc(doc(userDb(), 'config_publications/current')));
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'config_publications/current'), { statut: 'publiee' });
  });
});
test('12 — User lit current publié', async () => {
  await assertSucceeds(getDoc(doc(userDb(), 'config_publications/current')));
});
test('13 — User ne modifie pas current', async () => {
  await assertFails(updateDoc(doc(userDb(), 'config_publications/current'), { version: 69 }));
});
test('14 — Revendeur ne supprime pas un mode', async () => {
  await assertFails(deleteDoc(doc(resellerDb(), 'modes_connexion/mtn_cm_01_v68')));
});
test('15 — Admin actif lit un document de configuration non publié', async () => {
  await assertSucceeds(getDoc(doc(adminDb(), 'modes_connexion/mtn_cm_01_v69')));
});
test('16 — Compte connecté sans droit Admin ne peut pas écrire un mode', async () => {
  await assertFails(setDoc(doc(userDb(), 'modes_connexion/mtn_cm_02_v69'), mode({
    nom_affiche: 'MTN Cameroun 02', config_version: 69,
  })));
});
test('17 — Vraie requête liste sans filtres visibles/version : refusée', async () => {
  await assertFails(getDocs(collection(userDb(), 'modes_connexion')));
});
test('18 — Vraie requête liste visible=true et config_version=68 : autorisée', async () => {
  const q = query(
    collection(userDb(), 'modes_connexion'),
    where('visible', '==', true),
    where('config_version', '==', 68),
  );
  await assertSucceeds(getDocs(q));
});
test('19 — Admin inactif ne peut pas écrire un mode', async () => {
  await assertFails(setDoc(doc(inactiveAdminDb(), 'modes_connexion/mtn_cm_02_v69'), mode({
    nom_affiche: 'MTN Cameroun 02', config_version: 69,
  })));
});
test('20 — User ne lit aucun document de admins', async () => {
  await assertFails(getDoc(doc(userDb(), 'admins/user-a')));
});
test('21 — User ne lit pas config_publications/draft', async () => {
  await assertFails(getDoc(doc(userDb(), 'config_publications/draft')));
});
test('22 — Admin ne peut pas écrire un mode avec un champ supplémentaire', async () => {
  await assertFails(setDoc(doc(adminDb(), 'modes_connexion/mtn_cm_02_v69'), mode({
    nom_affiche: 'MTN Cameroun 02', config_version: 69, server_secret: 'interdit',
  })));
});
test('23 — Admin ne publie pas v69 si draft reste en v68', async () => {
  await assertFails(updateDoc(doc(adminDb(), 'config_publications/current'), {
    version: 69, statut: 'publiee', publiee_at: new Date(),
    message: 'Configuration mise à jour', min_app_version: 66,
  }));
});
test('24 — User ne crée ni ne modifie son document dans admins', async () => {
  const db = userDb();
  await assertFails(setDoc(doc(db, 'admins/user-new'), { role: 'admin', active: true }));
  await assertFails(updateDoc(doc(db, 'admins/user-a'), { active: true }));
});
test('25 — Admin actif écrit un serveur valide', async () => {
  await assertSucceeds(setDoc(doc(adminDb(), 'serveurs_vpn/de_francfort_v69'), server({
    nom: 'Allemagne', pays: 'Allemagne', ville: 'Francfort', config_version: 69,
  })));
});
test('26 — Admin ne peut pas écrire un mode avec un mauvais identifiant', async () => {
  await assertFails(setDoc(doc(adminDb(), 'modes_connexion/mauvais_v69'), mode({ config_version: 69 })));
});
test('27 — Admin ne peut pas écrire un mode avec une mauvaise combinaison pays/opérateur', async () => {
  await assertFails(setDoc(doc(adminDb(), 'modes_connexion/mtn_cm_01_v69'), mode({
    pays: 'Centrafrique', code_pays: 'CF', operateur: 'Orange', config_version: 69,
  })));
});
test('28 — User ne lit pas un serveur visible d’une mauvaise version', async () => {
  await assertFails(getDoc(doc(userDb(), 'serveurs_vpn/fr_paris_v69')));
});
test('29 — Non connecté ne lit pas un serveur visible publié', async () => {
  await assertFails(getDoc(doc(anonDb(), 'serveurs_vpn/fr_paris_v68')));
});


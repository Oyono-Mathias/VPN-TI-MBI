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

const mode = (name = 'MTN Cameroun 01', overrides = {}) => {
  const isMtn = name.startsWith('MTN');
  return {
    nom_affiche: name,
    pays: 'Cameroun',
    code_pays: 'CM',
    operateur: isMtn ? 'MTN' : 'Orange',
    protocole: 'À étudier',
    sous_titre: 'À étudier',
    ordre: 1,
    visible: true,
    actif: false,
    recommande: false,
    config_version: 68,
    ...overrides,
  };
};

const server = (name = 'Serveur VPN 01', overrides = {}) => ({
  nom_affiche: name,
  pays: 'Cameroun',
  code_pays: 'CM',
  ordre: name.endsWith('01') ? 1 : 2,
  visible: true,
  actif: false,
  config_version: 68,
  ...overrides,
});

const publication = (overrides = {}) => ({
  version: 68,
  pays: 'Cameroun',
  code_pays: 'CM',
  publier: true,
  actif: false,
  config_version: 68,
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
    await setDoc(doc(db, 'users/user-a'), { profile: 'private-a' });
    await setDoc(doc(db, 'users/user-b'), { profile: 'private-b' });

    await setDoc(doc(db, 'config_publications/pub_v68'), publication());
    await setDoc(doc(db, 'config_publications/pub_v68_cm'), publication());

    await setDoc(doc(db, 'modes_connexion/mtn_cm_01_v68'), mode('MTN Cameroun 01', { ordre: 1 }));
    await setDoc(doc(db, 'modes_connexion/mtn_cm_02_v68'), mode('MTN Cameroun 02', { ordre: 2 }));
    await setDoc(doc(db, 'modes_connexion/orange_cm_01_v68'), mode('Orange Cameroun 01', { ordre: 3 }));
    await setDoc(doc(db, 'modes_connexion/orange_cm_02_v68'), mode('Orange Cameroun 02', { ordre: 4 }));
    await setDoc(doc(db, 'modes_connexion/orange_cm_03_v68'), mode('Orange Cameroun 03', { ordre: 5 }));
    await setDoc(doc(db, 'modes_connexion/orange_cm_04_v68'), mode('Orange Cameroun 04', { ordre: 6 }));
    await setDoc(doc(db, 'modes_connexion/orange_cm_05_v68'), mode('Orange Cameroun 05', { ordre: 7 }));
    await setDoc(doc(db, 'modes_connexion/mtn_cm_01_v69'), mode('MTN Cameroun 01', { config_version: 69 }));

    await setDoc(doc(db, 'serveurs_vpn/srv_01_v68'), server('Serveur VPN 01'));
    await setDoc(doc(db, 'serveurs_vpn/srv_02_v68'), server('Serveur VPN 02'));
    await setDoc(doc(db, 'serveurs_vpn/srv_01_v69'), server('Serveur VPN 01', { config_version: 69 }));
  });
});

after(async () => { await env?.cleanup(); });

const userDb = () => env.authenticatedContext('user-a').firestore();
const resellerDb = () => env.authenticatedContext('reseller-a').firestore();
const adminDb = () => env.authenticatedContext('admin-active').firestore();
const inactiveAdminDb = () => env.authenticatedContext('admin-inactive').firestore();
const anonDb = () => env.unauthenticatedContext().firestore();

test('01 — User lit un mode visible si les deux publications ont publier=true', async () => {
  await assertSucceeds(getDoc(doc(userDb(), 'modes_connexion/mtn_cm_01_v68')));
});
test('02 — User ne lit pas un mode invisible', async () => {
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'modes_connexion/mtn_cm_02_v68'), { visible: false });
  });
  await assertFails(getDoc(doc(userDb(), 'modes_connexion/mtn_cm_02_v68')));
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'modes_connexion/mtn_cm_02_v68'), { visible: true });
  });
});
test('03 — User ne lit pas un mode d’une version non publiée', async () => {
  await assertFails(getDoc(doc(userDb(), 'modes_connexion/mtn_cm_01_v69')));
});
test('04 — User ne crée ni ne modifie un mode', async () => {
  const db = userDb();
  await assertFails(setDoc(doc(db, 'modes_connexion/orange_cm_01_v69'), mode('Orange Cameroun 01', { config_version: 69 })));
  await assertFails(updateDoc(doc(db, 'modes_connexion/mtn_cm_01_v68'), { ordre: 9 }));
});
test('05 — Revendeur ne crée ni ne modifie un serveur', async () => {
  const db = resellerDb();
  await assertFails(setDoc(doc(db, 'serveurs_vpn/srv_01_v69'), server('Serveur VPN 01', { config_version: 69 })));
  await assertFails(updateDoc(doc(db, 'serveurs_vpn/srv_01_v68'), { ordre: 9 }));
});
test('06 — Admin actif écrit un mode valide avec le schéma existant', async () => {
  await assertSucceeds(setDoc(doc(adminDb(), 'modes_connexion/mtn_cm_01_v69'), mode('MTN Cameroun 01', { config_version: 69 })));
});
test('07 — Non connecté ne lit pas un mode', async () => {
  await assertFails(getDoc(doc(anonDb(), 'modes_connexion/mtn_cm_01_v68')));
});
test('08 — User lit un mode visible même si le mode est inactif', async () => {
  await assertSucceeds(getDoc(doc(userDb(), 'modes_connexion/orange_cm_05_v68')));
});
test('09 — User ne lit pas un serveur invisible', async () => {
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'serveurs_vpn/srv_02_v68'), { visible: false });
  });
  await assertFails(getDoc(doc(userDb(), 'serveurs_vpn/srv_02_v68')));
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'serveurs_vpn/srv_02_v68'), { visible: true });
  });
});
test('10 — User lit un serveur visible même si le serveur est inactif', async () => {
  await assertSucceeds(getDoc(doc(userDb(), 'serveurs_vpn/srv_01_v68')));
});
test('11 — User ne lit pas si publication CM non publiée', async () => {
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'config_publications/pub_v68_cm'), { publier: false });
  });
  await assertFails(getDoc(doc(userDb(), 'modes_connexion/mtn_cm_01_v68')));
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'config_publications/pub_v68_cm'), { publier: true });
  });
});
test('12 — User lit les publications quand les deux ont publier=true, même si actif=false', async () => {
  await assertSucceeds(getDoc(doc(userDb(), 'config_publications/pub_v68')));
  await assertSucceeds(getDoc(doc(userDb(), 'config_publications/pub_v68_cm')));
});
test('13 — User ne modifie pas une publication', async () => {
  await assertFails(updateDoc(doc(userDb(), 'config_publications/pub_v68_cm'), { version: 69 }));
});
test('14 — Revendeur ne supprime pas un mode', async () => {
  await assertFails(deleteDoc(doc(resellerDb(), 'modes_connexion/mtn_cm_01_v68')));
});
test('15 — Admin actif lit un document de configuration non publié', async () => {
  await assertSucceeds(getDoc(doc(adminDb(), 'modes_connexion/mtn_cm_01_v69')));
});
test('16 — Compte connecté sans droit Admin ne peut pas écrire un mode', async () => {
  await assertFails(setDoc(doc(userDb(), 'modes_connexion/mtn_cm_02_v69'), mode('MTN Cameroun 02', { config_version: 69 })));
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
  await assertFails(setDoc(doc(inactiveAdminDb(), 'modes_connexion/mtn_cm_02_v69'), mode('MTN Cameroun 02', { config_version: 69 })));
});
test('20 — User ne lit aucun document de admins', async () => {
  await assertFails(getDoc(doc(userDb(), 'admins/user-a')));
});
test('21 — Le champ actif=false ne bloque pas la lecture d'une publication', async () => {
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'config_publications/pub_v68_cm'), { actif: false });
  });
  await assertSucceeds(getDoc(doc(userDb(), 'config_publications/pub_v68_cm')));
  await env.withSecurityRulesDisabled(async c => {
    await updateDoc(doc(c.firestore(), 'config_publications/pub_v68_cm'), { actif: true });
  });
});
test('22 — Admin ne peut pas écrire un mode avec un champ supplémentaire', async () => {
  await assertFails(setDoc(doc(adminDb(), 'modes_connexion/mtn_cm_02_v69'), mode('MTN Cameroun 02', {
    config_version: 69, server_secret: 'interdit',
  })));
});
test('23 — Admin ne peut pas publier une version si ID et version ne correspondent pas', async () => {
  await assertFails(setDoc(doc(adminDb(), 'config_publications/pub_v68'), publication({ version: 69, config_version: 69 })));
});
test('24 — User ne crée ni ne modifie son document dans admins', async () => {
  const db = userDb();
  await assertFails(setDoc(doc(db, 'admins/user-new'), { role: 'admin', active: true }));
  await assertFails(updateDoc(doc(db, 'admins/user-a'), { active: true }));
});
test('25 — Admin actif écrit un serveur valide avec les champs existants', async () => {
  await assertSucceeds(setDoc(doc(adminDb(), 'serveurs_vpn/srv_02_v69'), server('Serveur VPN 02', { config_version: 69 })));
});
test('26 — Admin ne peut pas écrire un mode avec un mauvais identifiant', async () => {
  await assertFails(setDoc(doc(adminDb(), 'modes_connexion/mauvais_v69'), mode('MTN Cameroun 01', { config_version: 69 })));
});
test('27 — Admin ne peut pas écrire un mode avec une mauvaise combinaison pays/opérateur', async () => {
  await assertFails(setDoc(doc(adminDb(), 'modes_connexion/mtn_cm_01_v69'), mode('MTN Cameroun 01', {
    pays: 'Centrafrique', code_pays: 'CF', operateur: 'Orange', config_version: 69,
  })));
});
test('28 — User ne lit pas un serveur visible d’une version non publiée', async () => {
  await assertFails(getDoc(doc(userDb(), 'serveurs_vpn/srv_01_v69')));
});
test('29 — Non connecté ne lit pas un serveur visible publié', async () => {
  await assertFails(getDoc(doc(anonDb(), 'serveurs_vpn/srv_01_v68')));
});

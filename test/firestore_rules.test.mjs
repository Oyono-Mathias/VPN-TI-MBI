import { readFileSync } from 'node:fs';
import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';
import {
  initializeTestEnvironment, assertSucceeds, assertFails
} from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';

let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-vpn-ti-mbi',
    firestore: { rules: readFileSync('firestore.rules', 'utf8') },
  });
  await env.withSecurityRulesDisabled(async context => {
    const db = context.firestore();
    await setDoc(doc(db, 'users/user-a'), {
      hwid: 'TI-AAAA-BBBB-CCCC-DDDD',
      remainingBytes: 10,
      status: 'active',
      resellerUid: 'reseller-a',
    });
    await setDoc(doc(db, 'users/user-b'), { remainingBytes: 20 });
    await setDoc(doc(db, 'resellers/reseller-a'), { availableBytes: 100 });
    await setDoc(doc(db, 'codes/code-a'), { amountBytes: 10 });
  });
});
after(async () => { await env?.cleanup(); });

test('un client connecté lit son propre document', async () => {
  const db = env.authenticatedContext('user-a').firestore();
  await assertSucceeds(getDoc(doc(db, 'users/user-a')));
});

test('un client ne lit pas le document d’un autre client', async () => {
  const db = env.authenticatedContext('user-a').firestore();
  await assertFails(getDoc(doc(db, 'users/user-b')));
});

test('un client ne peut pas modifier son solde de Go', async () => {
  const db = env.authenticatedContext('user-a').firestore();
  await assertFails(updateDoc(doc(db, 'users/user-a'), { remainingBytes: 999999 }));
});

test('un client ne peut pas modifier son statut', async () => {
  const db = env.authenticatedContext('user-a').firestore();
  await assertFails(updateDoc(doc(db, 'users/user-a'), { status: 'active' }));
});

test('un client ne peut pas modifier son revendeur lié', async () => {
  const db = env.authenticatedContext('user-a').firestore();
  await assertFails(updateDoc(doc(db, 'users/user-a'), { resellerUid: 'reseller-b' }));
});

test('un client ne peut créer ni recharge ni code', async () => {
  const db = env.authenticatedContext('user-a').firestore();
  await assertFails(setDoc(doc(db, 'codes/new-code'), { amountBytes: 100 }));
  await assertFails(setDoc(doc(db, 'recharges/new-recharge'), { amountBytes: 100 }));
});

test('les documents revendeur et serveur restent fermés au client', async () => {
  const db = env.authenticatedContext('user-a').firestore();
  await assertFails(getDoc(doc(db, 'resellers/reseller-a')));
  await assertFails(getDoc(doc(db, 'vpn_servers/server-a')));
});

test('même un compte portant un rôle revendiqué ne peut pas écrire depuis le client', async () => {
  const db = env.authenticatedContext('admin-a', { role: 'admin' }).firestore();
  await assertFails(updateDoc(doc(db, 'users/user-a'), { remainingBytes: 1 }));
  const resellerDb = env.authenticatedContext('reseller-a', { role: 'reseller' }).firestore();
  await assertFails(updateDoc(doc(resellerDb, 'users/user-a'), { remainingBytes: 1 }));
});

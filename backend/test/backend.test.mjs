import { before, after, test } from 'node:test';
import { generateKeyPairSync } from 'node:crypto';
import assert from 'node:assert/strict';
import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { grantResellerStock, createCode, redeemCode, rechargeClient, cancelRecharge, activateHwid, getClientState, signVpnConfiguration, verifyVpnConfiguration, getSignedVpnConfiguration, recordTrafficSnapshot, getRevokedVpnClients } from '../src/index.js';

const admin = { uid: 'admin-test', role: 'admin' };
const reseller = { uid: 'reseller-test', role: 'reseller' };
const user = { uid: 'user-test', role: 'user' };
const hwid = 'TI-AAAA-BBBB-CCCC-DDDD';
const HOUR = 3600000, now = 1800000000000;
const req = n => 'request_key_' + String(n).padStart(12, '0');
let app, db;
async function reset() {
  for (const c of await db.listCollections()) await db.recursiveDelete(c);
  await db.collection('resellers').doc(reseller.uid).set({ status: 'active', availableBytes: 0, frozenBytes: 0, distributedBytes: 0, allocatedBytes: 0 });
  await db.collection('users').doc(user.uid).set({ hwid, status: 'pending', remainingBytes: 0, totalBytes: 0, resellerUid: reseller.uid });
}
before(async () => { app = initializeApp({ projectId: 'demo-vpn-ti-mbi' }, 'backend-emulator-tests'); db = getFirestore(app); await reset(); });
after(async () => { await app?.delete(); });

test('01 stock admin et idempotence', async () => {
  await reset();
  const a = await grantResellerStock({ db, actor: admin, resellerUid: reseller.uid, amountBytes: 10000, requestId: req(1), now });
  const b = await grantResellerStock({ db, actor: admin, resellerUid: reseller.uid, amountBytes: 10000, requestId: req(1), now });
  assert.equal(a.availableBytes, 10000); assert.deepEqual(a, b);
  assert.equal((await db.collection('resellers').doc(reseller.uid).get()).data().availableBytes, 10000);
});
test('02 stock insuffisant sans mouvement', async () => {
  await reset();
  await assert.rejects(createCode({ db, actor: reseller, amountBytes: 1, durationDays: 7, requestId: req(2), now }), { code: 'INSUFFICIENT_STOCK' });
  assert.equal((await db.collection('resellers').doc(reseller.uid).get()).data().availableBytes, 0);
});
test('03 création code gèle le stock et conserve seulement son empreinte', async () => {
  await reset(); await grantResellerStock({ db, actor: admin, resellerUid: reseller.uid, amountBytes: 10000, requestId: req(3), now });
  const made = await createCode({ db, actor: reseller, amountBytes: 5000, durationDays: 7, requestId: req(4), now });
  const stock = (await db.collection('resellers').doc(reseller.uid).get()).data();
  assert.equal(stock.availableBytes, 5000); assert.equal(stock.frozenBytes, 5000);
  const docs = await db.collection('codes').get(); assert.equal(docs.size, 1);
  assert.equal(docs.docs[0].data().code, undefined); assert.ok(made.code);
  globalThis.lastTestCode = made.code;
});
test('04 activation HWID lie le client et bloque les doublons', async () => {
  await reset();
  const a = await activateHwid({ db, actor: reseller, userUid: user.uid, hwid, requestId: req(5), now });
  assert.equal(a.activationStatus, 'active');
  await db.collection('users').doc('other-user').set({ status: 'pending' });
  await assert.rejects(activateHwid({ db, actor: reseller, userUid: 'other-user', hwid, requestId: req(6), now }), { code: 'HWID_ALREADY_LINKED' });
});
test('05 état client refuse la lecture croisée', async () => {
  await reset();
  assert.equal((await getClientState({ db, actor: user, userUid: user.uid })).remainingBytes, 0);
  await assert.rejects(getClientState({ db, actor: user, userUid: 'other-user' }), { code: 'FORBIDDEN' });
});
test('06 recharge atomique stock et solde', async () => {
  await reset(); await grantResellerStock({ db, actor: admin, resellerUid: reseller.uid, amountBytes: 9000, requestId: req(7), now });
  const a = await rechargeClient({ db, actor: reseller, userUid: user.uid, amountBytes: 4000, durationDays: 7, requestId: req(8), now });
  assert.equal(a.remainingBytes, 4000);
  assert.equal((await db.collection('resellers').doc(reseller.uid).get()).data().availableBytes, 5000);
  assert.equal((await db.collection('users').doc(user.uid).get()).data().remainingBytes, 4000);
});
test('07 annulation sous 24h restitue seulement la partie non consommée', async () => {
  await reset(); await grantResellerStock({ db, actor: admin, resellerUid: reseller.uid, amountBytes: 10000, requestId: req(9), now });
  await rechargeClient({ db, actor: reseller, userUid: user.uid, amountBytes: 8000, durationDays: 7, requestId: req(10), now });
  await db.collection('recharges').doc(req(10)).update({ consumedBytes: 3000 });
  await db.collection('users').doc(user.uid).update({ remainingBytes: 5000 });
  const a = await cancelRecharge({ db, actor: reseller, rechargeId: req(10), requestId: req(11), now: now + 2 * HOUR });
  assert.equal(a.refundedBytes, 5000); assert.equal(a.consumedBytes, 3000);
  assert.equal((await db.collection('resellers').doc(reseller.uid).get()).data().availableBytes, 7000);
});
test('08 annulation après 24h refusée', async () => {
  await reset(); await grantResellerStock({ db, actor: admin, resellerUid: reseller.uid, amountBytes: 5000, requestId: req(12), now });
  await rechargeClient({ db, actor: reseller, userUid: user.uid, amountBytes: 1000, durationDays: 1, requestId: req(13), now });
  await assert.rejects(cancelRecharge({ db, actor: reseller, rechargeId: req(13), requestId: req(14), now: now + 24 * HOUR + 1 }), { code: 'CANCEL_WINDOW_CLOSED' });
});
test('09 code utilisable une seule fois', async () => {
  await reset(); await grantResellerStock({ db, actor: admin, resellerUid: reseller.uid, amountBytes: 5000, requestId: req(15), now });
  const made = await createCode({ db, actor: reseller, amountBytes: 2000, durationDays: 7, requestId: req(16), now });
  assert.equal((await redeemCode({ db, actor: user, code: made.code, hwid, requestId: req(17), now })).remainingBytes, 2000);
  await assert.rejects(redeemCode({ db, actor: user, code: made.code, hwid, requestId: req(18), now }), { code: 'CODE_UNAVAILABLE' });
});
test('10 utilisations simultanées ne doublent pas le crédit', async () => {
  await reset(); await grantResellerStock({ db, actor: admin, resellerUid: reseller.uid, amountBytes: 5000, requestId: req(19), now });
  const made = await createCode({ db, actor: reseller, amountBytes: 2000, durationDays: 7, requestId: req(20), now });
  const r = await Promise.allSettled([
    redeemCode({ db, actor: user, code: made.code, hwid, requestId: req(21), now }),
    redeemCode({ db, actor: user, code: made.code, hwid, requestId: req(22), now }),
  ]);
  assert.equal(r.filter(x => x.status === 'fulfilled').length, 1);
  assert.equal((await db.collection('users').doc(user.uid).get()).data().remainingBytes, 2000);
});
test('11 revendeur bloqué ne recharge plus', async () => {
  await reset(); await db.collection('resellers').doc(reseller.uid).update({ status: 'blocked', availableBytes: 5000 });
  await assert.rejects(rechargeClient({ db, actor: reseller, userUid: user.uid, amountBytes: 1000, durationDays: 1, requestId: req(23), now }), { code: 'RESELLER_UNAVAILABLE' });
});
test('12 client bloqué ne reçoit plus de recharge', async () => {
  await reset(); await db.collection('resellers').doc(reseller.uid).update({ availableBytes: 5000 });
  await db.collection('users').doc(user.uid).update({ status: 'blocked' });
  await assert.rejects(rechargeClient({ db, actor: reseller, userUid: user.uid, amountBytes: 1000, durationDays: 1, requestId: req(24), now }), { code: 'USER_UNAVAILABLE' });
});


test('13 signature Ed25519 valide et configuration modifiée refusée', async () => {
  const keys = generateKeyPairSync('ed25519');
  const privatePem = keys.privateKey.export({ type: 'pkcs8', format: 'pem' });
  const publicPem = keys.publicKey.export({ type: 'spki', format: 'pem' });
  const payload = { schemaVersion: 1, userUid: 'user-test', issuedAtMs: now, expiresAtMs: now + 60000, config: { protocol: 'vless', security: 'reality' } };
  const signed = signVpnConfiguration(payload, privatePem, 'test-key');
  assert.deepEqual(verifyVpnConfiguration(signed, publicPem, now), payload);
  const tampered = { ...signed, payload: { ...payload, config: { protocol: 'fake' } } };
  assert.throws(() => verifyVpnConfiguration(tampered, publicPem, now), { code: 'INVALID_CONFIGURATION_SIGNATURE' });
});

test('14 configuration absente, expirée ou sans quota refusée', async () => {
  await reset();
  const keys = generateKeyPairSync('ed25519');
  const privatePem = keys.privateKey.export({ type: 'pkcs8', format: 'pem' });
  await db.collection('users').doc(user.uid).update({ status: 'active', activationStatus: 'active', remainingBytes: 500, expiresAtMs: now + 60000 });
  await db.collection('vpn_profiles').doc(user.uid).set({ config: { protocol: 'vless', security: 'reality' } });
  const signed = await getSignedVpnConfiguration({ db, actor: user, userUid: user.uid, privateKeyPem: privatePem, now });
  assert.equal(signed.algorithm, 'Ed25519');
  await db.collection('users').doc(user.uid).update({ remainingBytes: 0 });
  await assert.rejects(getSignedVpnConfiguration({ db, actor: user, userUid: user.uid, privateKeyPem: privatePem, now }), { code: 'VPN_ACCESS_DENIED' });
  await assert.rejects(getSignedVpnConfiguration({ db, actor: user, userUid: 'other-user', privateKeyPem: privatePem, now }), { code: 'FORBIDDEN' });
});

test('15 compteurs Xray cumulés enregistrés une seule fois et débités en octets', async () => {
  await reset();
  await db.collection('users').doc(user.uid).update({
    status: 'active', activationStatus: 'active', remainingBytes: 1000, totalBytes: 1000,
    consumedBytes: 0, expiresAtMs: now + 86400000,
  });
  await db.collection('recharges').doc('traffic-recharge-0001').set({
    userUid: user.uid, amountBytes: 1000, consumedBytes: 0, status: 'active', createdAtMs: now,
  });
  const input = { db, userUid: user.uid, sessionId: 'xray-session-1', eventId: req(31), uploadBytes: 200, downloadBytes: 300, now };
  const first = await recordTrafficSnapshot(input);
  const duplicate = await recordTrafficSnapshot({ ...input, uploadBytes: 900, downloadBytes: 900 });
  assert.deepEqual(duplicate, first);
  assert.equal(first.deltaBytes, 500);
  assert.equal((await db.collection('users').doc(user.uid).get()).data().remainingBytes, 500);
  assert.equal((await db.collection('recharges').doc('traffic-recharge-0001').get()).data().consumedBytes, 500);
  assert.equal((await db.collection('traffic_events').get()).size, 1);
});

test('16 quota à zéro coupe l’accès et le solde ne devient jamais négatif', async () => {
  await reset();
  await db.collection('users').doc(user.uid).update({
    status: 'active', activationStatus: 'active', remainingBytes: 100, consumedBytes: 0, expiresAtMs: now + 86400000,
  });
  await recordTrafficSnapshot({ db, userUid: user.uid, sessionId: 'session-zero', eventId: req(32), uploadBytes: 70, downloadBytes: 30, now });
  const userDoc = (await db.collection('users').doc(user.uid).get()).data();
  assert.equal(userDoc.remainingBytes, 0);
  assert.equal(userDoc.vpnAccessEnabled, false);
  assert.equal((await db.collection('vpn_access').doc(user.uid).get()).data().allowed, false);
});

test('17 expiration coupe l’accès même sans consommation supplémentaire', async () => {
  await reset();
  await db.collection('users').doc(user.uid).update({
    status: 'active', activationStatus: 'active', remainingBytes: 900, consumedBytes: 0, expiresAtMs: now + 1000,
  });
  const result = await recordTrafficSnapshot({ db, userUid: user.uid, sessionId: 'session-expiry', eventId: req(33), uploadBytes: 0, downloadBytes: 0, now: now + 1001 });
  assert.equal(result.accessAllowed, false);
  assert.equal((await db.collection('vpn_access').doc(user.uid).get()).data().reason, 'expired');
});

test('18 baisse anormale compteur refusée sans nouvelle session', async () => {
  await reset();
  await db.collection('users').doc(user.uid).update({ status: 'active', activationStatus: 'active', remainingBytes: 1000, expiresAtMs: now + 86400000 });
  await recordTrafficSnapshot({ db, userUid: user.uid, sessionId: 'same-session', eventId: req(34), uploadBytes: 300, downloadBytes: 400, now });
  await assert.rejects(recordTrafficSnapshot({ db, userUid: user.uid, sessionId: 'same-session', eventId: req(35), uploadBytes: 1, downloadBytes: 1, now: now + 1 }), { code: 'COUNTER_RESET' });
});


test('19 agent : comptes bloqués, expirés ou à zéro à retirer de Xray', async () => {
  await reset();
  await db.collection('users').doc('blocked-xray').set({
    status: 'blocked', activationStatus: 'active', remainingBytes: 500,
    expiresAtMs: now + 60000, vpnClientEmail: 'blocked-xray',
  });
  await db.collection('users').doc('expired-xray').set({
    status: 'active', activationStatus: 'active', remainingBytes: 500,
    expiresAtMs: now - 1, vpnClientEmail: 'expired-xray',
  });
  await db.collection('users').doc('zero-xray').set({
    status: 'active', activationStatus: 'active', remainingBytes: 0,
    expiresAtMs: now + 60000, vpnClientEmail: 'zero-xray',
  });
  await db.collection('users').doc('healthy-xray').set({
    status: 'active', activationStatus: 'active', remainingBytes: 500,
    expiresAtMs: now + 60000, vpnClientEmail: 'healthy-xray',
  });
  const result = await getRevokedVpnClients({ db, now });
  assert.deepEqual(result.revoked.map(item => item.email).sort(),
    ['blocked-xray', 'expired-xray', 'zero-xray']);
});


test('20 agent : un compte non provisionné dans Xray ne déclenche aucune révocation', async () => {
  await reset();
  await db.collection('users').doc('unprovisioned').set({
    status: 'blocked', activationStatus: 'active', remainingBytes: 0,
    expiresAtMs: now - 1,
  });
  const result = await getRevokedVpnClients({ db, now });
  assert.deepEqual(result, { revoked: [] });
});

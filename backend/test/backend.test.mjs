import { before, after, test } from 'node:test';
import assert from 'node:assert/strict';
import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { grantResellerStock, createCode, redeemCode, rechargeClient, cancelRecharge, activateHwid, getClientState } from '../src/index.js';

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

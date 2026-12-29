import { createHash, randomBytes, createPrivateKey, createPublicKey, sign as cryptoSign, verify as cryptoVerify, timingSafeEqual } from 'node:crypto';
import express from 'express';
import { getApps, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;
const codeHash = code => createHash('sha256').update(String(code).trim().toUpperCase()).digest('hex');
const invalid = (code, message, status = 400) => Object.assign(new Error(message), { code, status });
const amountOk = n => Number.isSafeInteger(n) && n > 0;
function requireRole(actor, roles) {
  if (!actor?.uid || !roles.includes(actor.role)) throw invalid('FORBIDDEN', 'Action non autorisée.', 403);
}
function requestKey(id) {
  if (typeof id !== 'string' || !/^[A-Za-z0-9_-]{12,100}$/.test(id)) throw invalid('INVALID_REQUEST_ID', 'Identifiant de demande invalide.');
  return id;
}
async function once(db, tx, id) {
  const ref = db.collection('operations').doc(requestKey(id));
  const snap = await tx.get(ref);
  return { ref, previous: snap.exists ? snap.data().result : null };
}
function audit(tx, db, id, actor, action, target, amountBytes, before, after, now) {
  tx.create(db.collection('logs_admin').doc(id), {
    actorUid: actor.uid, actorRole: actor.role, action, target, amountBytes,
    before, after, operationId: id, createdAtMs: now,
  });
}
function resultOrPrevious(previous) { return previous; }

export async function grantResellerStock({ db, actor, resellerUid, amountBytes, requestId, now = Date.now() }) {
  requireRole(actor, ['admin']);
  if (!amountOk(amountBytes)) throw invalid('INVALID_AMOUNT', 'Montant en octets invalide.');
  return db.runTransaction(async tx => {
    const idem = await once(db, tx, requestId);
    if (idem.previous) return resultOrPrevious(idem.previous);
    const ref = db.collection('resellers').doc(resellerUid), snap = await tx.get(ref);
    if (!snap.exists || snap.data().status !== 'active') throw invalid('RESELLER_UNAVAILABLE', 'Revendeur absent ou bloqué.');
    const old = snap.data(), before = Number(old.availableBytes || 0), after = before + amountBytes;
    tx.update(ref, { availableBytes: after, allocatedBytes: Number(old.allocatedBytes || 0) + amountBytes, updatedAtMs: now });
    const result = { resellerUid, availableBytes: after, amountBytes };
    tx.create(idem.ref, { result, action: 'grant_stock', createdAtMs: now });
    audit(tx, db, requestId, actor, 'grant_stock', resellerUid, amountBytes, { availableBytes: before }, { availableBytes: after }, now);
    return result;
  });
}

export async function createCode({ db, actor, amountBytes, durationDays, requestId, now = Date.now() }) {
  requireRole(actor, ['reseller']);
  if (!amountOk(amountBytes) || !Number.isInteger(durationDays) || durationDays < 1 || durationDays > 365) throw invalid('INVALID_AMOUNT', 'Montant ou durée invalide.');
  const code = randomBytes(10).toString('hex').toUpperCase(), digest = codeHash(code);
  return db.runTransaction(async tx => {
    const idem = await once(db, tx, requestId);
    if (idem.previous) return idem.previous;
    const resellerRef = db.collection('resellers').doc(actor.uid), rs = await tx.get(resellerRef);
    if (!rs.exists || rs.data().status !== 'active') throw invalid('RESELLER_UNAVAILABLE', 'Revendeur absent ou bloqué.');
    const r = rs.data(), available = Number(r.availableBytes || 0);
    if (available < amountBytes) throw invalid('INSUFFICIENT_STOCK', 'Stock disponible insuffisant.');
    const codeRef = db.collection('codes').doc(digest), frozen = Number(r.frozenBytes || 0) + amountBytes;
    tx.update(resellerRef, { availableBytes: available - amountBytes, frozenBytes: frozen, updatedAtMs: now });
    tx.create(codeRef, { codeHash: digest, resellerUid: actor.uid, amountBytes, durationDays, status: 'active', createdAtMs: now, expiresAtMs: now + 30 * DAY });
    const result = { code, amountBytes, durationDays, status: 'active' };
    tx.create(idem.ref, { result: { amountBytes, durationDays, status: 'active' }, action: 'create_code', createdAtMs: now });
    audit(tx, db, requestId, actor, 'create_code', digest, amountBytes, { availableBytes: available }, { availableBytes: available - amountBytes, frozenBytes: frozen }, now);
    return result;
  });
}

export async function redeemCode({ db, actor, code, hwid, requestId, now = Date.now() }) {
  requireRole(actor, ['user']);
  if (!/^TI-(?:[0-9A-F]{4}-){3}[0-9A-F]{4}$/.test(hwid || '')) throw invalid('INVALID_HWID', 'Identifiant du téléphone invalide.');
  return db.runTransaction(async tx => {
    const idem = await once(db, tx, requestId);
    if (idem.previous) return idem.previous;
    const cRef = db.collection('codes').doc(codeHash(code)), uRef = db.collection('users').doc(actor.uid);
    const [cs, us] = await Promise.all([tx.get(cRef), tx.get(uRef)]);
    if (!cs.exists || cs.data().status !== 'active' || cs.data().expiresAtMs <= now) throw invalid('CODE_UNAVAILABLE', 'Code invalide, expiré ou déjà utilisé.');
    if (!us.exists || us.data().hwid !== hwid || us.data().status === 'blocked') throw invalid('USER_UNAVAILABLE', 'Compte absent, bloqué ou identifiant différent.');
    const c = cs.data(), rRef = db.collection('resellers').doc(c.resellerUid), rs = await tx.get(rRef);
    if (!rs.exists) throw invalid('RESELLER_UNAVAILABLE', 'Revendeur introuvable.');
    const u = us.data(), r = rs.data(), remaining = Number(u.remainingBytes || 0) + c.amountBytes;
    const total = Number(u.totalBytes || 0) + c.amountBytes;
    tx.update(uRef, { remainingBytes: remaining, totalBytes: total, expiresAtMs: Math.max(Number(u.expiresAtMs || 0), now) + c.durationDays * DAY, resellerUid: c.resellerUid, status: 'active', updatedAtMs: now });
    tx.update(cRef, { status: 'used', usedByUid: actor.uid, usedHwid: hwid, usedAtMs: now });
    tx.update(rRef, { frozenBytes: Math.max(0, Number(r.frozenBytes || 0) - c.amountBytes), distributedBytes: Number(r.distributedBytes || 0) + c.amountBytes, updatedAtMs: now });
    const result = { uid: actor.uid, remainingBytes: remaining, amountBytes: c.amountBytes };
    tx.create(idem.ref, { result, action: 'redeem_code', createdAtMs: now });
    audit(tx, db, requestId, actor, 'redeem_code', actor.uid, c.amountBytes, { remainingBytes: Number(u.remainingBytes || 0) }, { remainingBytes: remaining }, now);
    return result;
  });
}

export async function rechargeClient({ db, actor, userUid, amountBytes, durationDays, requestId, now = Date.now() }) {
  requireRole(actor, ['reseller', 'admin']);
  if (!amountOk(amountBytes) || !Number.isInteger(durationDays) || durationDays < 1 || durationDays > 365) throw invalid('INVALID_AMOUNT', 'Montant ou durée invalide.');
  return db.runTransaction(async tx => {
    const idem = await once(db, tx, requestId);
    if (idem.previous) return idem.previous;
    const rRef = db.collection('resellers').doc(actor.uid), uRef = db.collection('users').doc(userUid);
    const [rs, us] = await Promise.all([tx.get(rRef), tx.get(uRef)]);
    if (!rs.exists || rs.data().status !== 'active') throw invalid('RESELLER_UNAVAILABLE', 'Revendeur absent ou bloqué.');
    if (!us.exists || us.data().status === 'blocked') throw invalid('USER_UNAVAILABLE', 'Client absent ou bloqué.');
    const r = rs.data(), u = us.data(), available = Number(r.availableBytes || 0);
    if (available < amountBytes) throw invalid('INSUFFICIENT_STOCK', 'Stock disponible insuffisant.');
    if (u.resellerUid && u.resellerUid !== actor.uid && actor.role !== 'admin') throw invalid('WRONG_RESELLER', 'Ce client dépend d’un autre revendeur.');
    const remaining = Number(u.remainingBytes || 0) + amountBytes, rechargeRef = db.collection('recharges').doc(requestId);
    tx.update(rRef, { availableBytes: available - amountBytes, distributedBytes: Number(r.distributedBytes || 0) + amountBytes, updatedAtMs: now });
    tx.update(uRef, { resellerUid: actor.uid, remainingBytes: remaining, totalBytes: Number(u.totalBytes || 0) + amountBytes, expiresAtMs: Math.max(Number(u.expiresAtMs || 0), now) + durationDays * DAY, status: 'active', updatedAtMs: now });
    tx.create(rechargeRef, { resellerUid: actor.uid, userUid, amountBytes, consumedBytes: 0, durationDays, status: 'active', createdAtMs: now, expiresAtMs: now + durationDays * DAY, modifiableUntilMs: now + DAY });
    const result = { rechargeId: requestId, userUid, remainingBytes: remaining, amountBytes };
    tx.create(idem.ref, { result, action: 'recharge_client', createdAtMs: now });
    audit(tx, db, requestId, actor, 'recharge_client', userUid, amountBytes, { availableBytes: available, remainingBytes: Number(u.remainingBytes || 0) }, { availableBytes: available - amountBytes, remainingBytes: remaining }, now);
    return result;
  });
}

export async function cancelRecharge({ db, actor, rechargeId, requestId, now = Date.now() }) {
  requireRole(actor, ['reseller', 'admin']);
  return db.runTransaction(async tx => {
    const idem = await once(db, tx, requestId);
    if (idem.previous) return idem.previous;
    const qRef = db.collection('recharges').doc(rechargeId), qs = await tx.get(qRef);
    if (!qs.exists) throw invalid('RECHARGE_NOT_FOUND', 'Recharge introuvable.');
    const q = qs.data();
    if (actor.role !== 'admin' && q.resellerUid !== actor.uid) throw invalid('FORBIDDEN', 'Cette recharge ne dépend pas de toi.', 403);
    if (q.status !== 'active' || now > q.modifiableUntilMs) throw invalid('CANCEL_WINDOW_CLOSED', 'Le délai de modification de 24 heures est terminé.');
    const uRef = db.collection('users').doc(q.userUid), rRef = db.collection('resellers').doc(q.resellerUid);
    const [us, rs] = await Promise.all([tx.get(uRef), tx.get(rRef)]);
    if (!us.exists || !rs.exists) throw invalid('LEDGER_DOCUMENT_MISSING', 'Document comptable introuvable.');
    const u = us.data(), r = rs.data(), consumed = Math.min(q.amountBytes, Math.max(0, Number(q.consumedBytes || 0)));
    const refundable = q.amountBytes - consumed, remaining = Number(u.remainingBytes || 0);
    if (remaining < refundable) throw invalid('BALANCE_ALREADY_USED', 'Une partie du solde a déjà été utilisée ou transférée.');
    const newRemaining = remaining - refundable, available = Number(r.availableBytes || 0) + refundable;
    tx.update(uRef, { remainingBytes: newRemaining, totalBytes: Math.max(0, Number(u.totalBytes || 0) - refundable), updatedAtMs: now });
    tx.update(rRef, { availableBytes: available, distributedBytes: Math.max(0, Number(r.distributedBytes || 0) - refundable), updatedAtMs: now });
    tx.update(qRef, { status: 'cancelled', cancelledAtMs: now, refundedBytes: refundable, consumedBytes: consumed });
    const result = { rechargeId, refundedBytes: refundable, consumedBytes: consumed, remainingBytes: newRemaining };
    tx.create(idem.ref, { result, action: 'cancel_recharge', createdAtMs: now });
    audit(tx, db, requestId, actor, 'cancel_recharge', q.userUid, refundable, { remainingBytes: remaining, availableBytes: Number(r.availableBytes || 0) }, { remainingBytes: newRemaining, availableBytes: available }, now);
    return result;
  });
}

export async function activateHwid({ db, actor, userUid, hwid, requestId, now = Date.now() }) {
  requireRole(actor, ['reseller', 'admin']);
  if (!/^TI-(?:[0-9A-F]{4}-){3}[0-9A-F]{4}$/.test(hwid || '')) throw invalid('INVALID_HWID', 'Identifiant du téléphone invalide.');
  return db.runTransaction(async tx => {
    const idem = await once(db, tx, requestId);
    if (idem.previous) return idem.previous;
    const uRef = db.collection('users').doc(userUid), iRef = db.collection('hwid_index').doc(hwid);
    const [us, is] = await Promise.all([tx.get(uRef), tx.get(iRef)]);
    if (!us.exists || us.data().status === 'blocked') throw invalid('USER_UNAVAILABLE', 'Client absent ou bloqué.');
    if (is.exists && is.data().userUid !== userUid) throw invalid('HWID_ALREADY_LINKED', 'Cet identifiant est déjà lié à un autre compte.');
    const u = us.data();
    if (actor.role !== 'admin' && u.resellerUid && u.resellerUid !== actor.uid) throw invalid('WRONG_RESELLER', 'Ce client dépend d’un autre revendeur.');
    tx.set(iRef, { userUid, resellerUid: actor.uid, updatedAtMs: now });
    tx.update(uRef, { hwid, resellerUid: actor.uid, activationStatus: 'active', updatedAtMs: now });
    const result = { userUid, hwid, activationStatus: 'active' };
    tx.create(idem.ref, { result, action: 'activate_hwid', createdAtMs: now });
    audit(tx, db, requestId, actor, 'activate_hwid', userUid, 0, { activationStatus: u.activationStatus || 'pending' }, { activationStatus: 'active', hwid }, now);
    return result;
  });
}

export async function getClientState({ db, actor, userUid }) {
  requireRole(actor, ['user', 'reseller', 'admin']);
  if (actor.role === 'user' && actor.uid !== userUid) throw invalid('FORBIDDEN', 'Accès refusé.', 403);
  const snap = await db.collection('users').doc(userUid).get();
  if (!snap.exists) throw invalid('USER_NOT_FOUND', 'Client introuvable.');
  const u = snap.data();
  if (actor.role === 'reseller' && u.resellerUid !== actor.uid) throw invalid('FORBIDDEN', 'Accès refusé.', 403);
  return { uid: userUid, hwid: u.hwid || null, status: u.status || 'pending', remainingBytes: Number(u.remainingBytes || 0), totalBytes: Number(u.totalBytes || 0), expiresAtMs: Number(u.expiresAtMs || 0), activationStatus: u.activationStatus || 'pending' };
}


function canonicalJson(value) {
  if (Array.isArray(value)) return '[' + value.map(canonicalJson).join(',') + ']';
  if (value && typeof value === 'object') {
    return '{' + Object.keys(value).sort().map(key => JSON.stringify(key) + ':' + canonicalJson(value[key])).join(',') + '}';
  }
  return JSON.stringify(value);
}

export function signVpnConfiguration(payload, privateKeyPem, keyId = 'vpn-ti-mbi-ed25519-v1') {
  if (!privateKeyPem || typeof privateKeyPem !== 'string') throw invalid('SIGNING_KEY_UNAVAILABLE', 'Signature serveur indisponible.', 503);
  const bytes = Buffer.from(canonicalJson(payload), 'utf8');
  const signature = cryptoSign(null, bytes, createPrivateKey(privateKeyPem)).toString('base64');
  return { algorithm: 'Ed25519', keyId, payload, signature };
}

export function verifyVpnConfiguration(envelope, publicKeyPem, now = Date.now()) {
  if (!envelope || envelope.algorithm !== 'Ed25519' || !envelope.payload || typeof envelope.signature !== 'string') {
    throw invalid('INVALID_CONFIGURATION_SIGNATURE', 'Configuration signée invalide.');
  }
  const payload = envelope.payload;
  if (!Number.isSafeInteger(payload.issuedAtMs) || !Number.isSafeInteger(payload.expiresAtMs) ||
      payload.issuedAtMs > now + 30000 || payload.expiresAtMs <= now || payload.expiresAtMs <= payload.issuedAtMs) {
    throw invalid('CONFIGURATION_EXPIRED', 'Configuration expirée ou dates incorrectes.');
  }
  let valid = false;
  try {
    valid = cryptoVerify(null, Buffer.from(canonicalJson(payload), 'utf8'), createPublicKey(publicKeyPem), Buffer.from(envelope.signature, 'base64'));
  } catch { valid = false; }
  if (!valid) throw invalid('INVALID_CONFIGURATION_SIGNATURE', 'Configuration modifiée ou signature incorrecte.');
  return payload;
}

export async function getSignedVpnConfiguration({ db, actor, userUid, privateKeyPem, keyId, now = Date.now() }) {
  requireRole(actor, ['user']);
  if (actor.uid !== userUid) throw invalid('FORBIDDEN', 'Accès refusé.', 403);
  const [userSnap, profileSnap] = await Promise.all([
    db.collection('users').doc(userUid).get(),
    db.collection('vpn_profiles').doc(userUid).get(),
  ]);
  if (!userSnap.exists || !profileSnap.exists) throw invalid('CONFIGURATION_UNAVAILABLE', 'Configuration indisponible.');
  const user = userSnap.data(), profile = profileSnap.data();
  if (user.status !== 'active' || user.activationStatus !== 'active' ||
      Number(user.remainingBytes || 0) <= 0 || Number(user.expiresAtMs || 0) <= now) {
    throw invalid('VPN_ACCESS_DENIED', 'Compte sans Go, expiré ou non activé.', 403);
  }
  if (!profile.config || typeof profile.config !== 'object' || Array.isArray(profile.config)) {
    throw invalid('CONFIGURATION_UNAVAILABLE', 'Configuration serveur indisponible.');
  }
  const payload = {
    schemaVersion: 1, userUid, hwid: user.hwid,
    issuedAtMs: now, expiresAtMs: Math.min(now + 5 * 60 * 1000, Number(user.expiresAtMs)),
    config: profile.config,
  };
  return signVpnConfiguration(payload, privateKeyPem, keyId);
}

export async function getRevokedVpnClients({ db, now = Date.now() }) {
  // Seuls les comptes explicitement provisionnés dans Xray sont concernés.
  const users = await db.collection('users').get();
  const revoked = [];
  for (const doc of users.docs) {
    const user = doc.data();
    if (typeof user.vpnClientEmail !== 'string' || !user.vpnClientEmail) continue;
    const reason = user.status === 'blocked' ? 'blocked'
      : user.activationStatus !== 'active' ? 'inactive'
      : Number(user.remainingBytes || 0) <= 0 ? 'quota_zero'
      : Number(user.expiresAtMs || 0) <= now ? 'expired'
      : null;
    if (reason) revoked.push({ userUid: doc.id, email: user.vpnClientEmail, reason });
  }
  return { revoked };
}

export async function recordTrafficSnapshot({ db, userUid, sessionId, eventId, uploadBytes, downloadBytes, now = Date.now() }) {
  requestKey(eventId);
  if (typeof userUid !== 'string' || !userUid || typeof sessionId !== 'string' || !sessionId ||
      !amountOk(uploadBytes + downloadBytes) && uploadBytes + downloadBytes !== 0 ||
      !Number.isSafeInteger(uploadBytes) || uploadBytes < 0 ||
      !Number.isSafeInteger(downloadBytes) || downloadBytes < 0) {
    throw invalid('INVALID_TRAFFIC_COUNTER', 'Compteur de trafic invalide.');
  }
  const eventRef = db.collection('traffic_events').doc(eventId);
  const userRef = db.collection('users').doc(userUid);
  const counterRef = db.collection('traffic_counters').doc(userUid);
  const accessRef = db.collection('vpn_access').doc(userUid);
  return db.runTransaction(async tx => {
    const [eventSnap, userSnap, counterSnap, rechargeQuery] = await Promise.all([
      tx.get(eventRef), tx.get(userRef), tx.get(counterRef),
      tx.get(db.collection('recharges').where('userUid', '==', userUid)),
    ]);
    if (eventSnap.exists) return eventSnap.data().result;
    if (!userSnap.exists) throw invalid('USER_NOT_FOUND', 'Client introuvable.');
    const user = userSnap.data(), previous = counterSnap.exists ? counterSnap.data() : {};
    const sameSession = previous.sessionId === sessionId;
    if (sameSession && (uploadBytes < Number(previous.uploadBytes || 0) || downloadBytes < Number(previous.downloadBytes || 0))) {
      throw invalid('COUNTER_RESET', 'Compteur réinitialisé : une nouvelle session serveur est nécessaire.');
    }
    const deltaUpload = sameSession ? uploadBytes - Number(previous.uploadBytes || 0) : uploadBytes;
    const deltaDownload = sameSession ? downloadBytes - Number(previous.downloadBytes || 0) : downloadBytes;
    const deltaBytes = deltaUpload + deltaDownload;
    const before = Math.max(0, Number(user.remainingBytes || 0));
    const remainingBytes = Math.max(0, before - deltaBytes);
    const consumedBytes = Math.max(0, Number(user.consumedBytes || 0)) + deltaBytes;
    const expiresAtMs = Number(user.expiresAtMs || 0);
    const accessAllowed = user.status !== 'blocked' && user.activationStatus === 'active' &&
      remainingBytes > 0 && expiresAtMs > now;
    const result = { userUid, deltaUploadBytes: deltaUpload, deltaDownloadBytes: deltaDownload, deltaBytes, remainingBytes, accessAllowed };
    const activeRecharges = rechargeQuery.docs
      .filter(doc => doc.data().status === 'active')
      .sort((a, b) => Number(a.data().createdAtMs || 0) - Number(b.data().createdAtMs || 0));
    let unallocated = deltaBytes;
    for (const rechargeDoc of activeRecharges) {
      if (unallocated <= 0) break;
      const recharge = rechargeDoc.data();
      const capacity = Math.max(0, Number(recharge.amountBytes || 0) - Number(recharge.consumedBytes || 0));
      const applied = Math.min(capacity, unallocated);
      if (applied > 0) {
        tx.update(rechargeDoc.ref, { consumedBytes: Number(recharge.consumedBytes || 0) + applied, updatedAtMs: now });
        unallocated -= applied;
      }
    }
    tx.set(counterRef, { sessionId, uploadBytes, downloadBytes, updatedAtMs: now });
    tx.update(userRef, { consumedBytes, remainingBytes, vpnAccessEnabled: accessAllowed, updatedAtMs: now });
    tx.set(accessRef, { allowed: accessAllowed, reason: accessAllowed ? 'active' : (expiresAtMs <= now ? 'expired' : remainingBytes <= 0 ? 'quota_zero' : 'blocked_or_inactive'), updatedAtMs: now });
    tx.create(eventRef, { userUid, sessionId, deltaUploadBytes: deltaUpload, deltaDownloadBytes: deltaDownload, deltaBytes, beforeRemainingBytes: before, afterRemainingBytes: remainingBytes, createdAtMs: now, result });
    tx.create(db.collection('logs_admin').doc('traffic_' + eventId), {
      actorUid: 'xray-agent', actorRole: 'system', action: 'xray_traffic', target: userUid,
      amountBytes: deltaBytes, before: { remainingBytes: before }, after: { remainingBytes },
      operationId: eventId, createdAtMs: now,
    });
    return result;
  });
}

export function createApp(db = getFirestore()) {
  const app = express();
  app.use(express.json({ limit: '32kb' }));
  app.use(async (req, res, next) => {
    if (req.path === '/v1/agent/traffic' || req.path === '/v1/agent/access-status') {
      const provided = Buffer.from(String(req.headers['x-vpn-agent-token'] || ''), 'utf8');
      const expected = Buffer.from(String(process.env.VPN_AGENT_TOKEN || ''), 'utf8');
      if (!expected.length || provided.length !== expected.length || !timingSafeEqual(provided, expected)) {
        return res.status(401).json({ ok: false, code: 'AGENT_UNAUTHORIZED', error: 'Agent serveur non autorisé.' });
      }
      req.actor = { uid: 'xray-agent', role: 'agent' };
      return next();
    }
    try {
      const auth = req.headers.authorization || '';
      if (!auth.startsWith('Bearer ')) return res.status(401).json({ error: 'Connexion requise.' });
      const token = await getAuth().verifyIdToken(auth.slice(7), true);
      req.actor = { uid: token.uid, role: ['admin', 'reseller', 'user'].includes(token.role) ? token.role : 'user' };
      next();
    } catch { res.status(401).json({ error: 'Session invalide.' }); }
  });
  const route = fn => async (req, res) => {
    try { res.json({ ok: true, data: await fn(req) }); }
    catch (e) { res.status(e.status || 400).json({ ok: false, code: e.code || 'REQUEST_FAILED', error: e.message || 'Demande refusée.' }); }
  };
  app.post('/v1/admin/resellers/:uid/stock', route(req => grantResellerStock({ db, actor: req.actor, resellerUid: req.params.uid, amountBytes: req.body.amountBytes, requestId: req.body.requestId })));
  app.post('/v1/resellers/codes', route(req => createCode({ ...req.body, db, actor: req.actor })));
  app.post('/v1/codes/redeem', route(req => redeemCode({ ...req.body, db, actor: req.actor })));
  app.post('/v1/resellers/recharges', route(req => rechargeClient({ ...req.body, db, actor: req.actor })));
  app.post('/v1/recharges/:id/cancel', route(req => cancelRecharge({ db, actor: req.actor, rechargeId: req.params.id, requestId: req.body.requestId })));
  app.post('/v1/resellers/activate', route(req => activateHwid({ ...req.body, db, actor: req.actor })));
  app.get('/v1/users/:uid/state', route(req => getClientState({ db, actor: req.actor, userUid: req.params.uid })));
  app.get('/v1/users/:uid/configuration', route(req => getSignedVpnConfiguration({
    db, actor: req.actor, userUid: req.params.uid,
    privateKeyPem: process.env.VPN_CONFIG_SIGNING_PRIVATE_KEY,
    keyId: process.env.VPN_CONFIG_KEY_ID || 'vpn-ti-mbi-ed25519-v1',
  })));
  app.get('/v1/agent/access-status', route(() => getRevokedVpnClients({ db })));
  app.post('/v1/agent/traffic', route(req => recordTrafficSnapshot({
    db, userUid: req.body.userUid, sessionId: req.body.sessionId, eventId: req.body.eventId,
    uploadBytes: req.body.uploadBytes, downloadBytes: req.body.downloadBytes,
  })));
  return app;
}

if (process.env.NODE_ENV !== 'test') {
  if (!getApps().length) initializeApp();
  const app = createApp();
  const port = Number(process.env.PORT || 8081);
  app.listen(port, '127.0.0.1', () => process.stdout.write('VPN TI MBI API prête sur 127.0.0.1:' + port + '\n'));
}

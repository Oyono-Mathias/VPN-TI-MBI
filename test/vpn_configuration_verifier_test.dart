import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/services/vpn_configuration_verifier.dart';

const now = 1800000000000;
const uid = 'user-test';
const hwid = 'TI-AAAA-BBBB-CCCC-DDDD';

Future<(String, Map<String, dynamic>)> makeSigned({int issuedAt = now, int expiresAt = now + 60000}) async {
  final algorithm = Ed25519();
  final pair = await algorithm.newKeyPair();
  final publicKey = await pair.extractPublicKey();
  const prefix = <int>[0x30, 0x2a, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x03, 0x21, 0x00];
  final encodedKey = base64.encode([...prefix, ...publicKey.bytes]);
  final pem = <String>['-----BEGIN PUBLIC KEY-----', encodedKey, '-----END PUBLIC KEY-----'].join('\n');
  final payload = <String, dynamic>{
    'schemaVersion': 1, 'userUid': uid, 'hwid': hwid,
    'issuedAtMs': issuedAt, 'expiresAtMs': expiresAt,
    'config': <String, dynamic>{'protocol': 'vless', 'security': 'reality', 'port': 443},
  };
  final signature = await algorithm.sign(
    utf8.encode(VpnConfigurationVerifier.canonicalJson(payload)), keyPair: pair,
  );
  return (pem, <String, dynamic>{
    'algorithm': 'Ed25519', 'keyId': 'vpn-ti-mbi-ed25519-v1',
    'payload': payload, 'signature': base64.encode(signature.bytes),
  });
}

void main() {
  test('accepte une configuration Ed25519 valide', () async {
    final (pem, envelope) = await makeSigned();
    final config = await VpnConfigurationVerifier(publicKeyPem: pem).verify(
      envelope, expectedUid: uid, expectedHwid: hwid, nowMs: now,
    );
    expect(config['protocol'], 'vless');
  });
  test('refuse une configuration modifiée', () async {
    final (pem, envelope) = await makeSigned();
    final changed = Map<String, dynamic>.from(envelope);
    changed['payload'] = Map<String, dynamic>.from(envelope['payload'] as Map)..['config'] = {'protocol': 'faux'};
    await expectLater(VpnConfigurationVerifier(publicKeyPem: pem).verify(
      changed, expectedUid: uid, expectedHwid: hwid, nowMs: now,
    ), throwsA(isA<VpnConfigurationException>()));
  });
  test('refuse une configuration expirée', () async {
    final (pem, envelope) = await makeSigned(expiresAt: now - 1);
    await expectLater(VpnConfigurationVerifier(publicKeyPem: pem).verify(
      envelope, expectedUid: uid, expectedHwid: hwid, nowMs: now,
    ), throwsA(isA<VpnConfigurationException>()));
  });
  test('refuse une mauvaise clé publique', () async {
    final (pem, envelope) = await makeSigned();
    final (other, _) = await makeSigned();
    expect(other, isNot(pem));
    await expectLater(VpnConfigurationVerifier(publicKeyPem: other).verify(
      envelope, expectedUid: uid, expectedHwid: hwid, nowMs: now,
    ), throwsA(isA<VpnConfigurationException>()));
  });
  test('refuse un identifiant de clé inconnu', () async {
    final (pem, envelope) = await makeSigned();
    envelope['keyId'] = 'autre-cle';
    await expectLater(VpnConfigurationVerifier(publicKeyPem: pem).verify(
      envelope, expectedUid: uid, expectedHwid: hwid, nowMs: now,
    ), throwsA(isA<VpnConfigurationException>()));
  });
  test('refuse un profil destiné à un autre téléphone', () async {
    final (pem, envelope) = await makeSigned();
    await expectLater(VpnConfigurationVerifier(publicKeyPem: pem).verify(
      envelope, expectedUid: uid, expectedHwid: 'TI-1111-2222-3333-4444', nowMs: now,
    ), throwsA(isA<VpnConfigurationException>()));
  });
  test('refuse si la clé publique de production est absente', () async {
    final (_, envelope) = await makeSigned();
    await expectLater(const VpnConfigurationVerifier(publicKeyPem: '').verify(
      envelope, expectedUid: uid, expectedHwid: hwid, nowMs: now,
    ), throwsA(isA<VpnConfigurationException>()));
  });
}

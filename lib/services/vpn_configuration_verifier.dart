import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

class VpnConfigurationException implements Exception {
  const VpnConfigurationException(this.message);
  final String message;
  @override
  String toString() => message;
}

class VpnConfigurationVerifier {
  const VpnConfigurationVerifier({
    required this.publicKeyPem,
    this.expectedKeyId = 'vpn-ti-mbi-ed25519-v1',
  });
  final String publicKeyPem;
  final String expectedKeyId;

  Future<Map<String, dynamic>> verify(
    Map<String, dynamic> envelope, {
    required String expectedUid,
    required String expectedHwid,
    int? nowMs,
  }) async {
    if (publicKeyPem.trim().isEmpty) {
      throw const VpnConfigurationException('La connexion sécurisée n’est pas encore disponible.');
    }
    if (envelope['algorithm'] != 'Ed25519' ||
        envelope['keyId'] != expectedKeyId ||
        envelope['payload'] is! Map ||
        envelope['signature'] is! String) {
      throw const VpnConfigurationException('Configuration VPN invalide. Connexion refusée.');
    }
    final payload = Map<String, dynamic>.from(envelope['payload'] as Map);
    final issuedAt = payload['issuedAtMs'];
    final expiresAt = payload['expiresAtMs'];
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    if (issuedAt is! int || expiresAt is! int ||
        issuedAt > now + 30000 || expiresAt <= now || expiresAt <= issuedAt) {
      throw const VpnConfigurationException('Configuration VPN expirée. Demande une nouvelle configuration.');
    }
    if (payload['userUid'] != expectedUid ||
        payload['hwid'] != expectedHwid || payload['config'] is! Map) {
      throw const VpnConfigurationException('Cette configuration ne correspond pas à ton compte ou téléphone.');
    }
    try {
      final publicKey = _readPublicKey(publicKeyPem);
      final signatureBytes = base64.decode(envelope['signature'] as String);
      final valid = await Ed25519().verify(
        utf8.encode(canonicalJson(payload)),
        signature: Signature(
          signatureBytes,
          publicKey: SimplePublicKey(publicKey, type: KeyPairType.ed25519),
        ),
      );
      if (!valid) {
        throw const VpnConfigurationException('Configuration modifiée ou signature incorrecte. Connexion refusée.');
      }
      return Map<String, dynamic>.from(payload['config'] as Map);
    } on VpnConfigurationException {
      rethrow;
    } catch (_) {
      throw const VpnConfigurationException('Configuration VPN invalide. Connexion refusée.');
    }
  }

  static Uint8List _readPublicKey(String pem) {
    final match = RegExp(r'-----BEGIN PUBLIC KEY-----(.*?)-----END PUBLIC KEY-----', dotAll: true).firstMatch(pem);
    if (match == null) throw const VpnConfigurationException('Clé publique VPN invalide.');
    final der = base64.decode(match.group(1)!.replaceAll(RegExp(r'\s'), ''));
    const prefix = <int>[0x30, 0x2a, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x03, 0x21, 0x00];
    if (der.length != prefix.length + 32) throw const VpnConfigurationException('Clé publique VPN invalide.');
    for (var i = 0; i < prefix.length; i++) {
      if (der[i] != prefix[i]) throw const VpnConfigurationException('Clé publique VPN invalide.');
    }
    return Uint8List.fromList(der.sublist(prefix.length));
  }

  static String canonicalJson(Object? value) => jsonEncode(_canonicalize(value));
  static Object? _canonicalize(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => key.toString()).toList()..sort();
      return <String, Object?>{for (final key in keys) key: _canonicalize(value[key])};
    }
    if (value is List) return value.map(_canonicalize).toList();
    return value;
  }
}

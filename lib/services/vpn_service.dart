import 'package:flutter/services.dart';
import 'vpn_configuration_verifier.dart';

enum VpnConnectionState { disconnected, connecting, protected, error }

class VpnConnectionStatus {
  const VpnConnectionStatus({required this.state, this.message = ''});
  const VpnConnectionStatus.disconnected([this.message = '']) : state = VpnConnectionState.disconnected;
  const VpnConnectionStatus.connecting() : state = VpnConnectionState.connecting, message = '';
  const VpnConnectionStatus.protected() : state = VpnConnectionState.protected, message = '';
  const VpnConnectionStatus.error([this.message = 'Connexion impossible pour le moment']) : state = VpnConnectionState.error;
  final VpnConnectionState state;
  final String message;

  factory VpnConnectionStatus.fromPlatform(Object? value) {
    if (value is! Map) return const VpnConnectionStatus.error();
    final raw = value['state']?.toString();
    final message = value['message']?.toString() ?? '';
    final lowerMessage = message.toLowerCase();
    final nonTechnicalStop = raw == 'error' &&
        (lowerMessage.contains('autorisation') || lowerMessage.contains('activation'));
    return VpnConnectionStatus(
      state: nonTechnicalStop ? VpnConnectionState.disconnected : switch (raw) {
        'disconnected' => VpnConnectionState.disconnected,
        'connecting' => VpnConnectionState.connecting,
        'protected' => VpnConnectionState.protected,
        'error' => VpnConnectionState.error,
        _ => VpnConnectionState.error,
      },
      message: message,
    );
  }
}

class VpnService {
  VpnService._();
  static final VpnService instance = VpnService._();
  static const MethodChannel _channel = MethodChannel('vpn_ti_mbi/vpn');
  static const String _pinnedPublicKeyPem = String.fromEnvironment('VPN_CONFIG_PUBLIC_KEY_PEM');

  Future<VpnConnectionStatus> getStatus() async {
    try {
      return VpnConnectionStatus.fromPlatform(await _channel.invokeMethod<Object?>('getVpnStatus'));
    } on PlatformException {
      return const VpnConnectionStatus.error();
    } on MissingPluginException {
      return const VpnConnectionStatus.disconnected();
    }
  }

  /// Ancien appel conservé en mode fermé : sans profil signé, aucune connexion n'est lancée.
  Future<VpnConnectionStatus> connect() async =>
      const VpnConnectionStatus.disconnected('Configuration sécurisée indisponible. Connexion refusée.');

  /// La vérification Ed25519 se termine avant l'appel au service Android.
  Future<VpnConnectionStatus> connectWithSignedConfiguration({
    required Map<String, dynamic> signedConfiguration,
    required String userUid,
    required String hwid,
    VpnConfigurationVerifier? verifier,
  }) async {
    try {
      final config = await (verifier ?? const VpnConfigurationVerifier(publicKeyPem: _pinnedPublicKeyPem))
          .verify(signedConfiguration, expectedUid: userUid, expectedHwid: hwid);
      return VpnConnectionStatus.fromPlatform(
        await _channel.invokeMethod<Object?>('connectVpn', <String, Object?>{'configuration': config}),
      );
    } on VpnConfigurationException catch (error) {
      return VpnConnectionStatus.disconnected(error.message);
    } on PlatformException {
      return const VpnConnectionStatus.error();
    } on MissingPluginException {
      return const VpnConnectionStatus.disconnected('Connexion sécurisée indisponible sur cet appareil.');
    }
  }

  Future<VpnConnectionStatus> disconnect() async {
    try {
      return VpnConnectionStatus.fromPlatform(await _channel.invokeMethod<Object?>('disconnectVpn'));
    } on PlatformException {
      return const VpnConnectionStatus.error();
    } on MissingPluginException {
      return const VpnConnectionStatus.error();
    }
  }
}

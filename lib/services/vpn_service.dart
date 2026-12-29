import 'package:flutter/services.dart';
import 'vpn_configuration_verifier.dart';
import 'vpn_backend_client.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  /// Ancien appel conservé en mode fermé : sans état serveur, aucune connexion n'est lancée.
  Future<VpnConnectionStatus> connect() async =>
      const VpnConnectionStatus.disconnected('En attente d’activation par ton revendeur');

  /// Lit d'abord l'état du compte, puis télécharge et vérifie le profil signé.
  /// Aucun appel Android ne démarre avant la validation Ed25519, UID et HWID.
  Future<VpnConnectionStatus> connectFromBackend({
    required String hwid,
    VpnBackendClient? backend,
    VpnConfigurationVerifier? verifier,
    String? uid,
  }) async {
    try {
      final authUid = uid ?? FirebaseAuth.instance.currentUser?.uid;
      if (authUid == null || authUid.isEmpty) {
        return const VpnConnectionStatus.error('Connexion impossible pour le moment, réessaie');
      }
      final api = backend ?? VpnBackendClient();
      final state = await api.getClientState(authUid);
      final remaining = state['remainingBytes'];
      if (state['status'] != 'active' || state['activationStatus'] != 'active' ||
          remaining is! num || remaining <= 0) {
        return const VpnConnectionStatus.disconnected('En attente d’activation par ton revendeur');
      }
      if (state['hwid'] != hwid) {
        return const VpnConnectionStatus.disconnected('La configuration ne correspond pas à ton téléphone. Connexion refusée.');
      }
      final envelope = await api.getSignedConfiguration(authUid);
      final checked = await (verifier ?? const VpnConfigurationVerifier(publicKeyPem: _pinnedPublicKeyPem))
          .verify(envelope, expectedUid: authUid, expectedHwid: hwid);
      return VpnConnectionStatus.fromPlatform(
        await _channel.invokeMethod<Object?>('connectVpn', <String, Object?>{'configuration': checked}),
      );
    } on VpnConfigurationException {
      return const VpnConnectionStatus.disconnected('La configuration n’est pas valide. Connexion refusée.');
    } on VpnBackendException catch (error) {
      if (error.code == 'USER_NOT_FOUND') {
        return const VpnConnectionStatus.disconnected('En attente d’activation par ton revendeur');
      }
      if (['VPN_ACCESS_DENIED', 'CONFIGURATION_UNAVAILABLE', 'INVALID_CONFIGURATION_SIGNATURE'].contains(error.code)) {
        return const VpnConnectionStatus.disconnected('La configuration n’est pas valide. Connexion refusée.');
      }
      return const VpnConnectionStatus.error('Connexion impossible pour le moment, réessaie');
    } on PlatformException {
      return const VpnConnectionStatus.error('Connexion impossible pour le moment, réessaie');
    } on MissingPluginException {
      return const VpnConnectionStatus.disconnected('La connexion VPN n’est pas disponible sur cet appareil.');
    } catch (_) {
      return const VpnConnectionStatus.error('Connexion impossible pour le moment, réessaie');
    }
  }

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

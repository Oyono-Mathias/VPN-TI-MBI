import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/services/vpn_service.dart';

void main() {
  group('États du tunnel VPN', () {
    test('reconnaît Non connecté', () {
      final s = VpnConnectionStatus.fromPlatform({'state': 'disconnected', 'message': ''});
      expect(s.state, VpnConnectionState.disconnected);
    });
    test('reconnaît Connexion en cours', () {
      final s = VpnConnectionStatus.fromPlatform({'state': 'connecting', 'message': ''});
      expect(s.state, VpnConnectionState.connecting);
    });
    test('reconnaît Protégé comme état distinct', () {
      final s = VpnConnectionStatus.fromPlatform({'state': 'protected', 'message': ''});
      expect(s.state, VpnConnectionState.protected);
    });
    test('garde le message d’attente si le profil est absent', () {
      final s = VpnConnectionStatus.fromPlatform({'state': 'error', 'message': 'En attente d’activation par ton revendeur'});
      expect(s.state, VpnConnectionState.error);
      expect(s.message, 'En attente d’activation par ton revendeur');
    });
    test('un état inconnu ne devient jamais Protégé', () {
      final s = VpnConnectionStatus.fromPlatform({'state': 'unknown', 'message': ''});
      expect(s.state, VpnConnectionState.error);
      expect(s.state, isNot(VpnConnectionState.protected));
    });
    test('une réponse native invalide devient une erreur sûre', () {
      expect(VpnConnectionStatus.fromPlatform(null).state, VpnConnectionState.error);
    });
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/services/vpn_service.dart';

void main() {
  test('absence d’activation reste Non connecté, pas Erreur', () {
    final status = VpnConnectionStatus.fromPlatform({
      'state': 'disconnected',
      'message': 'En attente d’activation par ton revendeur',
    });
    expect(status.state, VpnConnectionState.disconnected);
    expect(status.message, 'En attente d’activation par ton revendeur');
  });

  test('un vrai problème technique reste Erreur', () {
    final status = VpnConnectionStatus.fromPlatform({
      'state': 'error',
      'message': 'Connexion impossible pour le moment',
    });
    expect(status.state, VpnConnectionState.error);
  });
  test('sans profil signé, la connexion reste Non connecté', () async {
    final status = await VpnService.instance.connect();
    expect(status.state, VpnConnectionState.disconnected);
    expect(status.message, 'En attente d’activation par ton revendeur');
  });
}

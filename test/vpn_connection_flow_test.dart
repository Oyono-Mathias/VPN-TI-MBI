import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/services/vpn_backend_client.dart';
import 'package:vpn_ti_mbi/services/vpn_configuration_verifier.dart';
import 'package:vpn_ti_mbi/services/vpn_service.dart';

class FakeBackend extends VpnBackendClient {
  FakeBackend({this.state = const {}, this.configuration = const {}, this.failState = false}) : super(baseUrl: 'https://backend.test');
  final Map<String, dynamic> state;
  final Map<String, dynamic> configuration;
  final bool failState;
  bool missingUser = false;
  void setMissingUser() => missingUser = true;
  @override
  Future<Map<String, dynamic>> getClientState(String uid) async {
    if (failState) throw const VpnBackendException('offline');
    if (missingUser) throw const VpnBackendException('absent', code: 'USER_NOT_FOUND');
    return state;
  }
  @override
  Future<Map<String, dynamic>> getSignedConfiguration(String uid) async => configuration;
}

void main() {
  test('compte non activé ou quota nul garde le message revendeur', () async {
    final backend = FakeBackend(state: {'status': 'pending', 'activationStatus': 'pending', 'remainingBytes': 0});
    final status = await VpnService.instance.connectFromBackend(uid: 'user-test', hwid: 'TI-AAAA-BBBB-CCCC-DDDD', backend: backend);
    expect(status.state, VpnConnectionState.disconnected);
    expect(status.message, 'En attente d’activation par ton revendeur');
  });

  test('utilisateur absent du registre reste en attente du revendeur', () async {
    final backend = FakeBackend()..setMissingUser();
    final status = await VpnService.instance.connectFromBackend(uid: 'user-test', hwid: 'TI-AAAA-BBBB-CCCC-DDDD', backend: backend);
    expect(status.state, VpnConnectionState.disconnected);
    expect(status.message, 'En attente d’activation par ton revendeur');
  });

  test('configuration invalide ou clé absente refuse la connexion avec un message simple', () async {
    final backend = FakeBackend(state: {'status': 'active', 'activationStatus': 'active', 'remainingBytes': 1000, 'hwid': 'TI-AAAA-BBBB-CCCC-DDDD'}, configuration: {'algorithm': 'Ed25519'});
    final status = await VpnService.instance.connectFromBackend(uid: 'user-test', hwid: 'TI-AAAA-BBBB-CCCC-DDDD', backend: backend, verifier: const VpnConfigurationVerifier(publicKeyPem: ''));
    expect(status.state, VpnConnectionState.disconnected);
    expect(status.message, 'La configuration n’est pas valide. Connexion refusée.');
  });

  test('serveur injoignable affiche le message de réessai', () async {
    final backend = FakeBackend(failState: true);
    final status = await VpnService.instance.connectFromBackend(uid: 'user-test', hwid: 'TI-AAAA-BBBB-CCCC-DDDD', backend: backend);
    expect(status.state, VpnConnectionState.error);
    expect(status.message, 'Connexion impossible pour le moment, réessaie');
  });
}

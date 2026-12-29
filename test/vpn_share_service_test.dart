import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/services/vpn_share_service.dart';

void main() {
  const channel = MethodChannel('vpn_ti_mbi/share');
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sans tunnel réel, HTTP et SOCKS restent désactivés sans compteurs inventés', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => {'available': false, 'http': {'port': 44355, 'enabled': false, 'uploadBytes': null, 'downloadBytes': null}, 'socks': {'port': 10808, 'enabled': false, 'uploadBytes': null, 'downloadBytes': null}});
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    final status = await VpnShareService.getStatus();
    expect(status.available, isFalse);
    expect(status.httpEnabled, isFalse);
    expect(status.socksEnabled, isFalse);
    expect(status.httpUploadBytes, isNull);
    expect(status.httpDownloadBytes, isNull);
    expect(status.socksUploadBytes, isNull);
    expect(status.socksDownloadBytes, isNull);
  });

  test('activation séparée HTTP et SOCKS reste refusée en mode indisponible', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => {'available': false});
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    expect((await VpnShareService.setEnabled('http', true)).httpEnabled, isFalse);
    expect((await VpnShareService.setEnabled('socks', true)).socksEnabled, isFalse);
  });

  test('un protocole inconnu ne peut pas être activé', () async {
    expect((await VpnShareService.setEnabled('other', true)).available, isFalse);
  });
}

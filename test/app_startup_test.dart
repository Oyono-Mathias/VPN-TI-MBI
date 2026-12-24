import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/services/app_startup.dart';

const _hwid = 'TI-1234-ABCD-5678-EF90';

void main() {
  test('le HWID local est lu sans attendre Firebase', () async {
    final hwid = await readLocalHwid(hwidReader: () async => _hwid);
    expect(hwid, _hwid);
  });

  test('Firebase bloqué expire et conserve le HWID', () async {
    final neverCompletes = Completer<String?>();
    final result = await initializeVpnTiMbi(
      timeout: const Duration(milliseconds: 20),
      firebaseInitializer: () async {},
      anonymousSession: () => neverCompletes.future,
      hwidReader: () async => _hwid,
    );
    expect(result.hwid, _hwid);
    expect(result.firebaseConnected, isFalse);
    expect(result.uid, isNull);
  });

  test('une erreur Firebase ouvre le mode hors ligne', () async {
    final result = await initializeVpnTiMbi(
      firebaseInitializer: () async => throw StateError('Firebase indisponible'),
      anonymousSession: () async => 'ne-doit-pas-etre-appele',
      hwidReader: () async => _hwid,
    );
    expect(result.hwid, _hwid);
    expect(result.firebaseConnected, isFalse);
    expect(result.uid, isNull);
  });

  test('une session anonyme valide garde le mode connecté', () async {
    final result = await initializeVpnTiMbi(
      firebaseInitializer: () async {},
      anonymousSession: () async => 'test-uid',
      hwidReader: () async => _hwid,
    );
    expect(result.hwid, _hwid);
    expect(result.firebaseConnected, isTrue);
    expect(result.uid, 'test-uid');
  });
}

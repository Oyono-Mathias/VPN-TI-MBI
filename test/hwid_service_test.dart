import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/services/hwid_service.dart';

void main() {
  test('retourne le HWID stable fourni par Android', () async {
    var calls = 0;
    final service = HwidService(
      deviceHwidReader: () async {
        calls++;
        return 'TI-1234-ABCD-5678-EF90';
      },
    );

    final first = await service.getOrCreate();
    final second = await service.getOrCreate();

    expect(first, 'TI-1234-ABCD-5678-EF90');
    expect(second, first);
    expect(calls, 2);
  });

  test('deux installations avec le même résultat Android gardent le HWID', () async {
    const androidHwid = 'TI-1234-ABCD-5678-EF90';
    final first = HwidService(deviceHwidReader: () async => androidHwid);
    final reinstalled = HwidService(deviceHwidReader: () async => androidHwid);
    expect(await first.getOrCreate(), androidHwid);
    expect(await reinstalled.getOrCreate(), androidHwid);
  });

  test('ne fabrique aucun HWID de secours si Android ne répond pas', () async {
    var calls = 0;
    final service = HwidService(
      deviceHwidReader: () async {
        calls++;
        throw StateError('ANDROID_ID indisponible');
      },
    );

    await expectLater(service.getOrCreate(), throwsA(isA<StateError>()));
    expect(calls, 1);
  });

  test('refuse un HWID qui ne respecte pas le format officiel', () async {
    final service = HwidService(
      deviceHwidReader: () async => 'TMBI-IDENTIFIANT-ALEATOIRE',
    );

    expect(service.getOrCreate(), throwsA(isA<StateError>()));
  });
}

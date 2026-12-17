import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/main.dart';

void main() {
  testWidgets('affiche le premier écran VPN TI MBI', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp());

    expect(find.text('VPN TI MBI'), findsOneWidget);
    expect(find.text('Application installée'), findsOneWidget);
    expect(find.text('Version de test 0.1.0'), findsOneWidget);
  });
}

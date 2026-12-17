import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/main.dart';

void main() {
  testWidgets('affiche les éléments principaux de l’accueil User',
      (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp());

    expect(find.text('VPN TI MBI'), findsOneWidget);
    expect(find.text('MON FORFAIT INTERNET'), findsOneWidget);
    expect(find.text('12,5'), findsOneWidget);
    expect(find.text('Connecter'), findsOneWidget);
    expect(find.text('Auto'), findsOneWidget);
    expect(find.text('MAQUETTE DE TEST • DONNÉES FICTIVES'), findsOneWidget);

    for (final label in ['Accueil', 'Compte', 'Partage', 'Logs', 'Réglages']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('le bouton Connecter ne fait qu’activer une simulation',
      (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp());

    await tester.tap(find.text('Connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Simulation activée'), findsOneWidget);
    expect(find.text('Arrêter la simulation'), findsOneWidget);
    expect(find.text('Aucune connexion VPN réelle dans cette version'),
        findsOneWidget);
  });

  testWidgets('le menu bas ouvre les écrans en préparation', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp());

    await tester.tap(find.text('Compte'));
    await tester.pumpAndSettle();

    expect(find.text('Cet écran sera construit dans une prochaine étape.'),
        findsOneWidget);
  });
}

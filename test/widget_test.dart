import 'package:flutter_test/flutter_test.dart';
import 'package:vpn_ti_mbi/main.dart';

void main() {
  testWidgets('affiche les cinq onglets et la maquette Accueil', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp());
    expect(find.text('VPN TI MBI'), findsWidgets);
    expect(find.text('MON FORFAIT INTERNET'), findsOneWidget);
    expect(find.text('12,5'), findsOneWidget);
    expect(find.text('Connecter'), findsOneWidget);
    await tester.ensureVisible(find.text('MAQUETTE DE TEST • DONNÉES FICTIVES'));
    await tester.pumpAndSettle();
    expect(find.text('MAQUETTE DE TEST • DONNÉES FICTIVES'), findsOneWidget);
    for (final label in ['Accueil', 'Compte', 'Partage', 'Logs', 'Réglages']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('le bouton Connecter annonce une simulation, pas un VPN réel', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp());
    await tester.tap(find.text('Connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Aperçu activé'), findsOneWidget);
    expect(find.text('Arrêter la simulation'), findsOneWidget);
    expect(find.text('Aucune connexion VPN réelle dans cette version'), findsOneWidget);
  });

  testWidgets('les onglets Compte, Partage, Logs et Réglages sont accessibles', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp());
    await tester.tap(find.text('Compte'));
    await tester.pumpAndSettle();
    expect(find.text('INFORMATIONS DU COMPTE'), findsOneWidget);
    await tester.tap(find.text('Partage'));
    await tester.pumpAndSettle();
    expect(find.text('Proxy HTTP'), findsOneWidget);
    await tester.tap(find.text('Logs'));
    await tester.pumpAndSettle();
    expect(find.text('Événements récents'), findsOneWidget);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('RÉSEAU ET SÉCURITÉ'), findsOneWidget);
  });

  testWidgets('la sélection du thème est visible dans les réglages', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp());
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('Sombre'), findsWidgets);
    expect(find.text('Clair'), findsWidgets);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vpn_ti_mbi/main.dart';

Future<void> openUser(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(const VpnTiMbiApp());
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
  expect(find.text('Règles d’utilisation'), findsOneWidget);
  await tester.scrollUntilVisible(find.text('J’accepte'), 300, scrollable: find.byType(Scrollable).first);
  await tester.tap(find.text('J’accepte'));
  await tester.pumpAndSettle();
}

Future<void> openRolePicker(WidgetTester tester) async {
  await tester.tap(find.text('Réglages'));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text('Changer d’espace'),
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(find.text('Changer d’espace'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('le User doit accepter les règles avant d’entrer', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp());
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Règles d’utilisation'), findsOneWidget);
    expect(find.text('Torrent interdit'), findsOneWidget);
    expect(find.text('Connecter'), findsNothing);
    await tester.scrollUntilVisible(find.text('J’accepte'), 300, scrollable: find.byType(Scrollable).first);
    await tester.scrollUntilVisible(find.text('J’accepte'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('J’accepte'));
    await tester.pumpAndSettle();
    expect(find.text('MON FORFAIT INTERNET'), findsOneWidget);
    expect(find.text('Connecter'), findsOneWidget);
  });

  testWidgets('affiche les cinq onglets et la maquette Accueil après acceptation', (tester) async {
    await openUser(tester);
    expect(find.text('VPN TI MBI'), findsWidgets);
    expect(find.text('MON FORFAIT INTERNET'), findsOneWidget);
    expect(find.text('12,5'), findsOneWidget);
    expect(find.text('Connecter'), findsOneWidget);
    for (final label in ['Accueil', 'Compte', 'Partage', 'Logs', 'Réglages']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('le bouton Connecter annonce une simulation, pas un VPN réel', (tester) async {
    await openUser(tester);
    await tester.tap(find.text('Connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Aperçu activé'), findsOneWidget);
    expect(find.text('Arrêter la simulation'), findsOneWidget);
    expect(find.text('Aucune connexion VPN réelle dans cette version'), findsOneWidget);
  });

  testWidgets('les onglets Compte, Partage, Logs et Réglages sont accessibles', (tester) async {
    await openUser(tester);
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
    await openUser(tester);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('Sombre'), findsWidgets);
    expect(find.text('Clair'), findsWidgets);
  });

  testWidgets('le Revendeur accepte ses règles avant accès', (tester) async {
    await openUser(tester);
    await openRolePicker(tester);
    await tester.tap(find.text('Revendeur'));
    await tester.pumpAndSettle();
    expect(find.text('Règles revendeur'), findsOneWidget);
    expect(find.text('Vente en privé seulement'), findsOneWidget);
    expect(find.text('Pas de publication boostée'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('illimité'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('illimité'), findsOneWidget);
    expect(find.text('Mon stock restant'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('J’accepte'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('J’accepte'));
    await tester.pumpAndSettle();
    expect(find.text('Mon stock restant'), findsOneWidget);
  });

  testWidgets('le panneau Admin affiche le créateur et les alertes du Gardien', (tester) async {
    await openUser(tester);
    await openRolePicker(tester);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Clients'), findsOneWidget);
    expect(find.textContaining('Créé par : Revendeur K-MBI'), findsOneWidget);
    await tester.tap(find.text('Alertes du Gardien'));
    await tester.pumpAndSettle();
    expect(find.text('Compte suspect Torrent'), findsOneWidget);
    expect(find.text('Compte ralenti'), findsOneWidget);
    expect(find.text('Compte suspendu'), findsOneWidget);
    expect(find.text('Revendeur sanctionné'), findsOneWidget);
    expect(find.text('Stock gelé'), findsOneWidget);
  });
}

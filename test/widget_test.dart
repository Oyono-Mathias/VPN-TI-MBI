import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show SizedBox, ValueKey;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vpn_ti_mbi/main.dart';
import 'package:vpn_ti_mbi/services/app_startup.dart';

const testStartup = StartupData(uid: 'test-anonymous-uid', hwid: 'TI-1234-ABCD-5678-EF90');
const offlineStartup = StartupData(uid: null, hwid: 'TI-1234-ABCD-5678-EF90', firebaseConnected: false);

Future<void> acceptRules(WidgetTester tester) async {
  await tester.tap(find.text('J’accepte'));
  await tester.pumpAndSettle();
}

Future<void> finishOnboarding(WidgetTester tester) async {
  await acceptRules(tester);
  expect(find.text('Ton identifiant'), findsOneWidget);
  await tester.tap(find.text('Continuer'));
  await tester.pumpAndSettle();
  expect(find.text('Envoie-le au revendeur'), findsOneWidget);
  await tester.tap(find.text('J’ai envoyé mon HWID'));
  await tester.pumpAndSettle();
  expect(find.text('Activation sécurisée'), findsOneWidget);
  await tester.tap(find.text('Continuer'));
  await tester.pumpAndSettle();
  expect(find.text('Ton profil'), findsOneWidget);
  await tester.enterText(find.byKey(const ValueKey('clientNameField')), 'Mathias');
  final finishButton = find.text('Terminer');
  await tester.ensureVisible(finishButton);
  await tester.pumpAndSettle();
  await tester.tap(finishButton);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('les règles User apparaissent avant le parcours HWID',
      (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp(initialData: testStartup));
    await tester.pumpAndSettle();

    expect(find.text('Règles d’utilisation'), findsOneWidget);
    expect(find.text('Torrent interdit'), findsOneWidget);
    expect(find.text('Ton identifiant'), findsNothing);
    expect(find.text('J’accepte'), findsOneWidget);
  });

  testWidgets('le HWID est affiché dès la première étape',
      (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp(initialData: testStartup));
    await tester.pumpAndSettle();
    await acceptRules(tester);

    expect(find.text('Ton identifiant'), findsOneWidget);
    expect(find.text('TI-1234-ABCD-5678-EF90'), findsOneWidget);
    expect(find.text('Copier'), findsOneWidget);
    expect(find.text('Partager'), findsOneWidget);
    expect(find.text('Étape 1 sur 4'), findsOneWidget);
  });

  testWidgets('les quatre étapes conduisent au profil sans attribuer de Go',
      (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp(initialData: testStartup));
    await tester.pumpAndSettle();
    await finishOnboarding(tester);

    expect(find.text('Activation en attente'), findsOneWidget);
    expect(find.text('0 Go'), findsOneWidget);
    expect(find.textContaining('Aucun quota n’a été attribué.'), findsOneWidget);
    expect(find.text('Connecter'), findsNothing);
    expect(find.text('12,5'), findsNothing);
  });

  testWidgets('les cinq onglets User restent accessibles après onboarding',
      (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp(initialData: testStartup));
    await tester.pumpAndSettle();
    await finishOnboarding(tester);

    for (final label in ['Accueil', 'Compte', 'Partage', 'Logs', 'Réglages']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text('Compte'));
    await tester.pumpAndSettle();
    expect(find.text('IDENTIFIANT HWID'), findsOneWidget);
    expect(find.text('TI-1234-ABCD-5678-EF90'), findsOneWidget);
    expect(find.text('Version application'), findsOneWidget);
    expect(find.text('0.7.1+8'), findsOneWidget);
    await tester.tap(find.text('Partage'));
    await tester.pumpAndSettle();
    expect(find.text('Partage de connexion'), findsOneWidget);
    await tester.tap(find.text('Logs'));
    await tester.pumpAndSettle();
    expect(find.text('Événements de l’application'), findsOneWidget);
  });

  testWidgets('le HWID reste visible et le User peut continuer hors ligne', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp(initialData: offlineStartup));
    await tester.pumpAndSettle();
    expect(find.text('Connexion impossible'), findsOneWidget);
    expect(find.text('TI-1234-ABCD-5678-EF90'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
    await tester.tap(find.text('Continuer hors ligne'));
    await tester.pumpAndSettle();
    expect(find.text('Règles d’utilisation'), findsOneWidget);
    await acceptRules(tester);
    expect(find.text('Ton identifiant'), findsOneWidget);
    expect(find.text('TI-1234-ABCD-5678-EF90'), findsOneWidget);
  });

  testWidgets('le profil est conservé localement après redémarrage',
      (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp(initialData: testStartup));
    await tester.pumpAndSettle();
    await finishOnboarding(tester);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const VpnTiMbiApp(initialData: testStartup));
    await tester.pumpAndSettle();

    expect(find.text('Activation en attente'), findsOneWidget);
    await tester.tap(find.text('Compte'));
    await tester.pumpAndSettle();
    expect(find.text('Mathias'), findsOneWidget);
  });
}

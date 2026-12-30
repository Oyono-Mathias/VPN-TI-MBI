import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show AnimatedContainer, Scrollable, SizedBox, ValueKey;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vpn_ti_mbi/main.dart';
import 'package:vpn_ti_mbi/services/app_startup.dart';
import 'package:vpn_ti_mbi/services/vpn_service.dart';

// Les changements de ces tests déclenchent le contrôle Android complet dans GitHub Actions.
const testStartup = StartupData(uid: 'test-anonymous-uid', hwid: 'TI-1234-ABCD-5678-EF90');
const offlineStartup = StartupData(uid: null, hwid: 'TI-1234-ABCD-5678-EF90', firebaseConnected: false);

Future<void> acceptRules(WidgetTester tester) async {
  await tester.tap(find.text('J’accepte'));
  await tester.pumpAndSettle();
}

Future<void> reachOnboarding(WidgetTester tester) async {
  await tester.pumpWidget(const VpnTiMbiApp(initialData: testStartup));
  await tester.pumpAndSettle();
  await acceptRules(tester);
}

Future<void> completeOnboarding(WidgetTester tester, {Future<VpnConnectionStatus> Function(String hwid)? connectionHandler}) async {
  await tester.pumpWidget(VpnTiMbiApp(initialData: testStartup, connectionHandler: connectionHandler));
  await tester.pumpAndSettle();
  await acceptRules(tester);
  expect(find.text('Bienvenue sur VPN TI MBI'), findsOneWidget);
  await tester.tap(find.text('Suivant'));
  await tester.pumpAndSettle();
  expect(find.text('Activer ton compte'), findsOneWidget);
  await tester.tap(find.text('Suivant'));
  await tester.pumpAndSettle();
  expect(find.text('Connexion protégée'), findsOneWidget);
  await tester.tap(find.text('Suivant'));
  await tester.pumpAndSettle();
  expect(find.text('Ton nom'), findsOneWidget);
  await tester.enterText(find.byKey(const ValueKey('clientNameField')), 'Mathias');
  final start = find.text('Commencer');
  await tester.ensureVisible(start);
  await tester.pumpAndSettle();
  await tester.tap(start);
  await tester.pumpAndSettle();
}

Future<void> enterHome(WidgetTester tester, {Future<VpnConnectionStatus> Function(String hwid)? connectionHandler}) async {
  await completeOnboarding(tester, connectionHandler: connectionHandler);
  expect(find.text('Activation de ton compte'), findsOneWidget);
  await tester.tap(find.text('Aller à l’accueil'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannel('vpn_ti_mbi/device_identity'), (call) async {
      if (call.method == 'getAppVersion') return '0.9.18+9999';
      return null;
    });
  });

  testWidgets('les règles User apparaissent avant le parcours de bienvenue', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp(initialData: testStartup));
    await tester.pumpAndSettle();
    expect(find.text('Règles d’utilisation'), findsOneWidget);
    expect(find.text('Torrent interdit'), findsOneWidget);
    expect(find.text('Bienvenue sur VPN TI MBI'), findsNothing);
    expect(find.text('J’accepte'), findsOneWidget);
  });

  testWidgets('les quatre écrans ont quatre points et Suivant, sans Passer', (tester) async {
    await reachOnboarding(tester);
    expect(find.text('Bienvenue sur VPN TI MBI'), findsOneWidget);
    expect(find.text('Passer'), findsNothing);
    expect(find.text('Suivant'), findsOneWidget);
    expect(find.text('ÉTAPE 1 SUR 4'), findsOneWidget);
    expect(find.byType(AnimatedContainer), findsNWidgets(4));
    expect(find.text('TI-1234-ABCD-5678-EF90'), findsNothing);

    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Activer ton compte'), findsOneWidget);
    expect(find.text('TI-1234-ABCD-5678-EF90'), findsOneWidget);
    expect(find.text('Copier'), findsOneWidget);
    expect(find.text('Partager'), findsOneWidget);
    expect(find.text('ÉTAPE 2 SUR 4'), findsOneWidget);

    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Connexion protégée'), findsOneWidget);
    expect(find.text('Connexion protégée'), findsOneWidget);
    expect(find.text('Protection de ta connexion'), findsOneWidget);
    expect(find.textContaining('tunnel'), findsNothing);
    expect(find.textContaining('VLESS'), findsNothing);

    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Votre nom'), findsOneWidget);
    expect(find.text('Code promo (facultatif)'), findsOneWidget);
    expect(find.textContaining('Aucun avantage n’est garanti.'), findsOneWidget);
    expect(find.text('Commencer'), findsOneWidget);
    expect(find.text('e-mail'), findsNothing);
    expect(find.text('mot de passe'), findsNothing);
  });

  testWidgets('le nom est obligatoire sur le quatrième écran et aucun bouton Passer ne permet de le contourner', (tester) async {
    await reachOnboarding(tester);
    expect(find.text('Passer'), findsNothing);
    for (var step = 0; step < 3; step++) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Ton nom'), findsOneWidget);
    expect(find.text('Votre nom'), findsOneWidget);
    expect(find.text('Commencer'), findsOneWidget);
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    expect(find.text('Activation de ton compte'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('clientNameField')), 'Mathias');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    expect(find.text('Activation de ton compte'), findsOneWidget);
  });

  testWidgets('l’activation affiche HWID, aide et état en attente', (tester) async {
    await completeOnboarding(tester);
    expect(find.text('Activation de ton compte'), findsOneWidget);
    expect(find.text('En attente'), findsOneWidget);
    expect(find.text('TI-1234-ABCD-5678-EF90'), findsOneWidget);
    expect(find.text('Copier'), findsOneWidget);
    expect(find.text('Partager'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Si l’activation tarde'), 250, scrollable: find.byType(Scrollable).first);
    expect(find.text('Si l’activation tarde'), findsOneWidget);
    expect(find.textContaining('Active tes données mobiles'), findsOneWidget);
    expect(find.text('Aller à l’accueil'), findsOneWidget);
  });

  testWidgets('les états actif et suspendu ont des messages distincts', (tester) async {
    await tester.pumpWidget(MaterialApp(home: ActivationScreen(
      hwid: 'TI-1234-ABCD-5678-EF90',
      status: ActivationStatus.active,
      onContinue: () {},
    )));
    expect(find.text('Compte actif'), findsOneWidget);
    expect(find.textContaining('Ton compte est actif'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: ActivationScreen(
      hwid: 'TI-1234-ABCD-5678-EF90',
      status: ActivationStatus.suspended,
      onContinue: () {},
    )));
    expect(find.text('Compte suspendu'), findsOneWidget);
    expect(find.textContaining('Contacte ton revendeur'), findsOneWidget);
  });

  testWidgets('les cinq onglets montrent des données honnêtes sans faux Go', (tester) async {
    await enterHome(tester);
    expect(find.text('Connecter'), findsNothing);
    expect(find.text('Glisser pour se connecter  »'), findsOneWidget);
    expect(find.text('Non connecté'), findsOneWidget);
    expect(find.byKey(const ValueKey('homeConnectControl')), findsOneWidget);
    expect(find.text('Go restant · En attente'), findsNothing);
    expect(find.text('Activation en attente'), findsWidgets);
    expect(find.byKey(const ValueKey('homeBalanceBadge')), findsOneWidget);
    expect(find.text('Sur En attente'), findsNothing);
    expect(find.text('Activation en attente'), findsWidgets);
    expect(find.text('Reçu'), findsWidgets);
    expect(find.text('Envoyé'), findsWidgets);
    expect(find.text('Durée'), findsOneWidget);
    expect(find.text('Rejoignez notre communauté'), findsOneWidget);
    expect(find.text('Bientôt'), findsNothing);
    expect(find.text('DÉBIT'), findsNothing);
    expect(find.text('ACCÈS RAPIDE'), findsNothing);
    expect(find.text('Débit'), findsOneWidget);
    expect(find.text('Accès rapide'), findsOneWidget);
    expect(find.byKey(const ValueKey('telegramCommunityIcon')), findsOneWidget);
    for (final app in ['YouTube', 'Chrome', 'Facebook', 'WhatsApp', 'Instagram']) {
      expect(find.text(app), findsOneWidget);
    }
    expect(find.text('Glisser pour se connecter  »'), findsOneWidget);
    expect(find.text('Configuration sécurisée indisponible. Connexion refusée.'), findsNothing);
    expect(find.textContaining('Firebase'), findsNothing);
    expect(find.textContaining('backend'), findsNothing);
    expect(find.textContaining('quota'), findsNothing);
    expect(find.textContaining('tunnel'), findsNothing);
    expect(find.text('Serveur · Auto ⚡'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('0 Go'), findsNWidgets(1));
    // Les trois compteurs sans mesure réelle doivent rester indisponibles.
    expect(find.text('Indisponible'), findsNWidgets(3));
    expect(find.text('Total : Indisponible'), findsOneWidget);
    expect(find.text('Activation en attente'), findsNWidgets(2));
    for (final label in ['Accueil', 'Compte', 'Partage', 'Logs', 'Réglages']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text('Compte'));
    await tester.pumpAndSettle();
    expect(find.text('IDENTIFIANT HWID'), findsOneWidget);
    expect(find.text('TI-1234-ABCD-5678-EF90'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Version application'), 250, scrollable: find.byType(Scrollable).first);
    expect(find.text('Version application'), findsOneWidget);
    expect(find.text('0.9.18+9999'), findsOneWidget);
    await tester.tap(find.text('Partage'));
    await tester.pumpAndSettle();
    expect(find.text('Partage de connexion'), findsOneWidget);
    expect(find.text('HTTP'), findsOneWidget);
    expect(find.text('Port : 44355'), findsOneWidget);
    expect(find.text('SOCKS'), findsOneWidget);
    expect(find.text('Port : 10808'), findsOneWidget);
    expect(find.text('État : Indisponible'), findsNWidgets(2));
    await tester.tap(find.text('Logs'));
    await tester.pumpAndSettle();
    expect(find.text('Événements de l’application'), findsOneWidget);
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Version 0.9.18+9999'), findsOneWidget);
  });

  testWidgets('Glisser garde le message d’attente si le compte n’est pas activé', (tester) async {
    final channel = MethodChannel('vpn_ti_mbi/vpn');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => <String, String>{'state': 'disconnected', 'message': ''});
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await enterHome(tester, connectionHandler: (_) async => const VpnConnectionStatus.disconnected('En attente d’activation par ton revendeur'));
    await tester.drag(find.byKey(const ValueKey('homeConnectControl')), const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(find.text('Non connecté'), findsOneWidget);
    expect(find.text('En attente d’activation par ton revendeur'), findsOneWidget);
    expect(find.text('Configuration sécurisée indisponible. Connexion refusée.'), findsNothing);
    expect(find.text('Protégé'), findsNothing);
  });

  testWidgets('Glisser affiche un message simple si la configuration est invalide', (tester) async {
    final channel = MethodChannel('vpn_ti_mbi/vpn');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => <String, String>{'state': 'disconnected', 'message': ''});
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await enterHome(tester, connectionHandler: (_) async => const VpnConnectionStatus.disconnected('La configuration n’est pas valide. Connexion refusée.'));
    await tester.drag(find.byKey(const ValueKey('homeConnectControl')), const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(find.text('Non connecté'), findsOneWidget);
    expect(find.text('La configuration n’est pas valide. Connexion refusée.'), findsOneWidget);
    expect(find.text('Protégé'), findsNothing);
  });

  testWidgets('Glisser affiche un message simple si le serveur est injoignable', (tester) async {
    final channel = MethodChannel('vpn_ti_mbi/vpn');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => <String, String>{'state': 'disconnected', 'message': ''});
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await enterHome(tester, connectionHandler: (_) async => const VpnConnectionStatus.error('Connexion impossible pour le moment, réessaie'));
    await tester.drag(find.byKey(const ValueKey('homeConnectControl')), const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(find.text('Erreur'), findsOneWidget);
    expect(find.text('Connexion impossible pour le moment, réessaie'), findsWidgets);
    expect(find.text('Protégé'), findsNothing);
  });

  testWidgets('le profil local reste présent après redémarrage', (tester) async {
    await enterHome(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const VpnTiMbiApp(initialData: testStartup));
    await tester.pumpAndSettle();
    expect(find.text('Go restant · En attente'), findsNothing);
    expect(find.byKey(const ValueKey('homeBalanceBadge')), findsOneWidget);
    expect(find.text('Glisser pour se connecter  »'), findsOneWidget);
    await tester.tap(find.text('Compte'));
    await tester.pumpAndSettle();
    expect(find.text('Mathias'), findsOneWidget);
  });

  testWidgets('le HWID reste visible et le User peut continuer hors ligne', (tester) async {
    await tester.pumpWidget(const VpnTiMbiApp(initialData: offlineStartup));
    await tester.pumpAndSettle();
    expect(find.text('Règles d’utilisation'), findsOneWidget);
    await acceptRules(tester);
    expect(find.text('Bienvenue sur VPN TI MBI'), findsOneWidget);
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Activer ton compte'), findsOneWidget);
    expect(find.text('TI-1234-ABCD-5678-EF90'), findsOneWidget);
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Connexion protégée'), findsOneWidget);
  });
}
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'hwid_service.dart';

class StartupData {
  const StartupData({
    required this.uid,
    required this.hwid,
    this.firebaseConnected = true,
  });

  final String? uid;
  final String hwid;
  final bool firebaseConnected;
}

/// Lit le HWID avant tout appel réseau. Aucun identifiant de secours.
Future<String> readLocalHwid({
  Future<String> Function()? hwidReader,
  Duration timeout = const Duration(seconds: 5),
}) async {
  final readHwid = hwidReader ?? HwidService().getOrCreate;
  return readHwid().timeout(timeout);
}

/// Ouvre Firebase sans bloquer l'affichage du parcours client.
Future<String?> initializeFirebaseSession({
  Future<void> Function()? firebaseInitializer,
  Future<String?> Function()? anonymousSession,
}) async {
  final initialize = firebaseInitializer ?? _initializeFirebase;
  final openSession = anonymousSession ?? _openAnonymousSession;
  await initialize();
  return openSession();
}

/// Fonction conservée pour les tests du délai maximal de connexion.
Future<StartupData> initializeVpnTiMbi({
  Duration timeout = const Duration(seconds: 15),
  Future<void> Function()? firebaseInitializer,
  Future<String?> Function()? anonymousSession,
  Future<String> Function()? hwidReader,
}) async {
  final hwid = await readLocalHwid(hwidReader: hwidReader);
  try {
    final uid = await initializeFirebaseSession(
      firebaseInitializer: firebaseInitializer,
      anonymousSession: anonymousSession,
    ).timeout(timeout);
    return StartupData(uid: uid, hwid: hwid, firebaseConnected: uid != null);
  } catch (_) {
    return StartupData(uid: null, hwid: hwid, firebaseConnected: false);
  }
}

Future<void> _initializeFirebase() async {
  await Firebase.initializeApp();
}

Future<String?> _openAnonymousSession() async {
  final auth = FirebaseAuth.instance;
  final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
  return user?.uid;
}
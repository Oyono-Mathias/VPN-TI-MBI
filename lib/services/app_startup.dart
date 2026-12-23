import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'hwid_service.dart';

/// Données locales disponibles même si Firebase est inaccessible.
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

/// Lit d'abord le HWID, puis tente Firebase pendant 15 secondes maximum.
Future<StartupData> initializeVpnTiMbi({
  Duration timeout = const Duration(seconds: 15),
  Future<void> Function()? firebaseInitializer,
  Future<String?> Function()? anonymousSession,
  Future<String> Function()? hwidReader,
}) async {
  final readHwid = hwidReader ?? HwidService().getOrCreate;
  final hwid = await readHwid().timeout(const Duration(seconds: 5));

  try {
    final uid = await (() async {
      final initialize = firebaseInitializer ?? _initializeFirebase;
      final openSession = anonymousSession ?? _openAnonymousSession;
      await initialize();
      return openSession();
    })().timeout(timeout);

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

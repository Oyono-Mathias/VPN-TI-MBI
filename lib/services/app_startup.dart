import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'hwid_service.dart';

/// Informations créées au démarrage après connexion anonyme Firebase.
class StartupData {
  const StartupData({required this.uid, required this.hwid});

  final String uid;
  final String hwid;
}

/// Ouvre Firebase, crée une session User anonyme et récupère le HWID protégé.
Future<StartupData> initializeVpnTiMbi() async {
  await Firebase.initializeApp();

  final auth = FirebaseAuth.instance;
  final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
  if (user == null) {
    throw StateError('Firebase n’a pas créé la session utilisateur.');
  }

  final hwid = await HwidService().getOrCreate();
  return StartupData(uid: user.uid, hwid: hwid);
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Crée une seule fois un identifiant d’installation et le conserve chiffré.
class HwidService {
  HwidService({FlutterSecureStorage? storage})
      : _storage = storage ?? FlutterSecureStorage();

  static const _storageKey = 'vpn_ti_mbi_hwid_v1';
  final FlutterSecureStorage _storage;

  Future<String> getOrCreate() async {
    final saved = await _storage.read(key: _storageKey);
    if (saved != null && saved.startsWith('TMBI-')) {
      return saved;
    }

    final generated = 'TMBI-${const Uuid().v4().toUpperCase()}';
    await _storage.write(key: _storageKey, value: generated);

    final verified = await _storage.read(key: _storageKey);
    if (verified != generated) {
      throw StateError('Le HWID n’a pas pu être conservé dans le stockage sécurisé.');
    }
    return generated;
  }
}

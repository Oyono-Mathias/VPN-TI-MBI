import 'package:flutter/services.dart';

/// Récupère le HWID stable calculé par Android à partir de ANDROID_ID.
class HwidService {
  HwidService({Future<String> Function()? deviceHwidReader})
      : _deviceHwidReader = deviceHwidReader ?? _readFromAndroid;

  static const MethodChannel _channel =
      MethodChannel('vpn_ti_mbi/device_identity');

  final Future<String> Function() _deviceHwidReader;

  static Future<String> _readFromAndroid() async {
    final value = await _channel.invokeMethod<String>('getStableHwid');
    if (value == null) {
      throw StateError('Android n’a pas fourni le HWID du téléphone.');
    }
    return value;
  }

  Future<String> getOrCreate() async {
    final hwid = await _deviceHwidReader();
    final valid = RegExp(r'^TI-(?:[0-9A-F]{4}-){3}[0-9A-F]{4}$');
    if (!valid.hasMatch(hwid)) {
      throw StateError('Le HWID fourni par Android a un format invalide.');
    }
    return hwid;
  }
}

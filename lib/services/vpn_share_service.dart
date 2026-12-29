import 'package:flutter/services.dart';

class ShareProxyStatus {
  const ShareProxyStatus({required this.available, required this.httpEnabled, required this.socksEnabled, this.httpUploadBytes, this.httpDownloadBytes, this.socksUploadBytes, this.socksDownloadBytes});
  const ShareProxyStatus.unavailable() : available = false, httpEnabled = false, socksEnabled = false, httpUploadBytes = null, httpDownloadBytes = null, socksUploadBytes = null, socksDownloadBytes = null;
  final bool available;
  final bool httpEnabled;
  final bool socksEnabled;
  final int? httpUploadBytes;
  final int? httpDownloadBytes;
  final int? socksUploadBytes;
  final int? socksDownloadBytes;

  factory ShareProxyStatus.fromPlatform(Object? value) {
    if (value is! Map || value['available'] != true) return const ShareProxyStatus.unavailable();
    int? number(Object? value) => value is int && value >= 0 ? value : null;
    final http = value['http'] is Map ? value['http'] as Map : const {};
    final socks = value['socks'] is Map ? value['socks'] as Map : const {};
    return ShareProxyStatus(available: true, httpEnabled: http['enabled'] == true, socksEnabled: socks['enabled'] == true, httpUploadBytes: number(http['uploadBytes']), httpDownloadBytes: number(http['downloadBytes']), socksUploadBytes: number(socks['uploadBytes']), socksDownloadBytes: number(socks['downloadBytes']));
  }
}

class VpnShareService {
  VpnShareService._();
  static const MethodChannel _channel = MethodChannel('vpn_ti_mbi/share');
  static Future<ShareProxyStatus> getStatus() async {
    try { return ShareProxyStatus.fromPlatform(await _channel.invokeMethod<Object?>('getShareStatus')); }
    on PlatformException { return const ShareProxyStatus.unavailable(); }
    on MissingPluginException { return const ShareProxyStatus.unavailable(); }
  }
  static Future<ShareProxyStatus> setEnabled(String proxy, bool enabled) async {
    if (proxy != 'http' && proxy != 'socks') return const ShareProxyStatus.unavailable();
    try { return ShareProxyStatus.fromPlatform(await _channel.invokeMethod<Object?>('setShareEnabled', <String, Object?>{'proxy': proxy, 'enabled': enabled})); }
    on PlatformException { return const ShareProxyStatus.unavailable(); }
    on MissingPluginException { return const ShareProxyStatus.unavailable(); }
  }
}

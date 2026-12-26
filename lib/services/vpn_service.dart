import 'package:flutter/services.dart';

enum VpnConnectionState { disconnected, connecting, protected, error }

class VpnConnectionStatus {
  const VpnConnectionStatus({required this.state, this.message = ''});
  const VpnConnectionStatus.disconnected() : state = VpnConnectionState.disconnected, message = '';
  const VpnConnectionStatus.connecting() : state = VpnConnectionState.connecting, message = '';
  const VpnConnectionStatus.protected() : state = VpnConnectionState.protected, message = '';
  const VpnConnectionStatus.error([this.message = 'Connexion impossible pour le moment']) : state = VpnConnectionState.error;

  final VpnConnectionState state;
  final String message;

  factory VpnConnectionStatus.fromPlatform(Object? value) {
    if (value is! Map) return const VpnConnectionStatus.error();
    final raw = value['state']?.toString();
    return VpnConnectionStatus(
      state: switch (raw) {
        'disconnected' => VpnConnectionState.disconnected,
        'connecting' => VpnConnectionState.connecting,
        'protected' => VpnConnectionState.protected,
        'error' => VpnConnectionState.error,
        _ => VpnConnectionState.error,
      },
      message: value['message']?.toString() ?? '',
    );
  }
}

class VpnService {
  VpnService._();
  static final VpnService instance = VpnService._();
  static const MethodChannel _channel = MethodChannel('vpn_ti_mbi/vpn');

  Future<VpnConnectionStatus> getStatus() async {
    try {
      return VpnConnectionStatus.fromPlatform(await _channel.invokeMethod<Object?>('getVpnStatus'));
    } on PlatformException {
      return const VpnConnectionStatus.error();
    } on MissingPluginException {
      return const VpnConnectionStatus.disconnected();
    }
  }

  Future<VpnConnectionStatus> connect() async {
    try {
      return VpnConnectionStatus.fromPlatform(await _channel.invokeMethod<Object?>('connectVpn'));
    } on PlatformException {
      return const VpnConnectionStatus.error();
    } on MissingPluginException {
      return const VpnConnectionStatus.error();
    }
  }

  Future<VpnConnectionStatus> disconnect() async {
    try {
      return VpnConnectionStatus.fromPlatform(await _channel.invokeMethod<Object?>('disconnectVpn'));
    } on PlatformException {
      return const VpnConnectionStatus.error();
    } on MissingPluginException {
      return const VpnConnectionStatus.error();
    }
  }
}
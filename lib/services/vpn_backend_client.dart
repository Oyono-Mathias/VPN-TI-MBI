import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';

class VpnBackendException implements Exception {
  const VpnBackendException(this.message, {this.code = 'SERVER_UNAVAILABLE'});
  final String message;
  final String code;
}

class VpnBackendClient {
  VpnBackendClient({String baseUrl = const String.fromEnvironment('VPN_BACKEND_URL'), this._auth, HttpClient Function()? clientFactory})
      : baseUrl = baseUrl.trim().replaceAll(RegExp(r'/+
  final String baseUrl;
  final FirebaseAuth? _auth;
  final HttpClient Function() _clientFactory;

  Future<Map<String, dynamic>> _get(String path) async {
    if (baseUrl.isEmpty) throw const VpnBackendException('Connexion impossible pour le moment, réessaie');
    try {
      final token = await (_auth ?? FirebaseAuth.instance).currentUser?.getIdToken();
      if (token == null || token.isEmpty) throw const VpnBackendException('Connexion impossible pour le moment, réessaie');
      final client = _clientFactory();
      try {
        final request = await client.getUrl(Uri.parse('$baseUrl$path')).timeout(const Duration(seconds: 8));
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response = await request.close().timeout(const Duration(seconds: 8));
        final body = await utf8.decoder.bind(response).join().timeout(const Duration(seconds: 8));
        final decoded = jsonDecode(body);
        if (response.statusCode != 200 || decoded is! Map || decoded['ok'] != true || decoded['data'] is! Map) {
          final code = decoded is Map ? decoded['code']?.toString() ?? 'SERVER_UNAVAILABLE' : 'SERVER_UNAVAILABLE';
          throw VpnBackendException(response.statusCode == 403 ? 'Accès VPN refusé.' : 'Connexion impossible pour le moment, réessaie', code: code);
        }
        return Map<String, dynamic>.from(decoded['data'] as Map);
      } finally { client.close(force: true); }
    } on VpnBackendException { rethrow; }
    catch (_) { throw const VpnBackendException('Connexion impossible pour le moment, réessaie'); }
  }

  Future<Map<String, dynamic>> getClientState(String uid) => _get('/v1/users/${Uri.encodeComponent(uid)}/state');
  Future<Map<String, dynamic>> getSignedConfiguration(String uid) => _get('/v1/users/${Uri.encodeComponent(uid)}/configuration');
}
), ''), _clientFactory = clientFactory ?? HttpClient.new;
  final String baseUrl;
  final FirebaseAuth? _auth;
  final HttpClient Function() _clientFactory;

  Future<Map<String, dynamic>> _get(String path) async {
    if (baseUrl.isEmpty) throw const VpnBackendException('Connexion impossible pour le moment, réessaie');
    try {
      final token = await (_auth ?? FirebaseAuth.instance).currentUser?.getIdToken();
      if (token == null || token.isEmpty) throw const VpnBackendException('Connexion impossible pour le moment, réessaie');
      final client = _clientFactory();
      try {
        final request = await client.getUrl(Uri.parse('$baseUrl$path')).timeout(const Duration(seconds: 8));
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response = await request.close().timeout(const Duration(seconds: 8));
        final body = await utf8.decoder.bind(response).join().timeout(const Duration(seconds: 8));
        final decoded = jsonDecode(body);
        if (response.statusCode != 200 || decoded is! Map || decoded['ok'] != true || decoded['data'] is! Map) {
          final code = decoded is Map ? decoded['code']?.toString() ?? 'SERVER_UNAVAILABLE' : 'SERVER_UNAVAILABLE';
          throw VpnBackendException(response.statusCode == 403 ? 'Accès VPN refusé.' : 'Connexion impossible pour le moment, réessaie', code: code);
        }
        return Map<String, dynamic>.from(decoded['data'] as Map);
      } finally { client.close(force: true); }
    } on VpnBackendException { rethrow; }
    catch (_) { throw const VpnBackendException('Connexion impossible pour le moment, réessaie'); }
  }

  Future<Map<String, dynamic>> getClientState(String uid) => _get('/v1/users/${Uri.encodeComponent(uid)}/state');
  Future<Map<String, dynamic>> getSignedConfiguration(String uid) => _get('/v1/users/${Uri.encodeComponent(uid)}/configuration');
}

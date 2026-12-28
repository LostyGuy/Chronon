import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:chronon/v1/Shared/auth/token_store.dart';
import 'package:chronon/v1/Shared/config/chronon_config.dart';

/// A failed API call. [statusCode] is 0 when the server was unreachable.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Thin JSON client for the FastAPI backend (`/api/v1/...`).
///
/// Adds the bearer token, decodes JSON, turns failures into [ApiException]
/// and reports 401s on authenticated calls through [onUnauthorized].
///
/// The backend must allow the app origin (https://app.chronon.com.pl) in its
/// CORS configuration.
class ApiClient {
  ApiClient({required TokenStore tokens, http.Client? client})
      : _tokens = tokens,
        _client = client ?? http.Client();

  final TokenStore _tokens;
  final http.Client _client;

  /// Called when an authenticated request comes back 401.
  VoidCallback? onUnauthorized;

  static const Duration _timeout = Duration(seconds: 15);

  Future<dynamic> get(String path, {bool authenticated = true}) =>
      _send('GET', path, authenticated: authenticated);

  Future<dynamic> post(
    String path, {
    Object? body,
    bool authenticated = true,
  }) =>
      _send('POST', path, body: body, authenticated: authenticated);

  Future<dynamic> put(
    String path, {
    Object? body,
    bool authenticated = true,
  }) =>
      _send('PUT', path, body: body, authenticated: authenticated);

  Future<dynamic> patch(
    String path, {
    Object? body,
    bool authenticated = true,
  }) =>
      _send('PATCH', path, body: body, authenticated: authenticated);

  Future<dynamic> delete(
    String path, {
    Object? body,
    bool authenticated = true,
  }) =>
      _send('DELETE', path, body: body, authenticated: authenticated);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    required bool authenticated,
  }) async {
    final uri = Uri.parse(
      '${ChrononConfig.apiBaseUrl}${ChrononConfig.apiPrefix}$path',
    );

    final token = authenticated ? _tokens.current?.accessToken : null;
    var response = await _perform(method, uri, body, token);

    // The access token is short-lived: renew it and repeat the request once.
    if (response.statusCode == 401 && authenticated && await _renew(token)) {
      response = await _perform(
        method,
        uri,
        body,
        _tokens.current?.accessToken,
      );
    }

    final decoded = _decode(response);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    if (response.statusCode == 401 && authenticated) {
      onUnauthorized?.call();
    }
    throw ApiException(
      response.statusCode,
      _messageFrom(decoded, response.statusCode),
    );
  }

  Future<bool>? _renewal;

  /// True if there is a newer access token to retry with. Parallel requests
  /// share one renewal, because each refresh token works only once.
  Future<bool> _renew(String? usedToken) => _renewal ??=
      _refresh(usedToken).whenComplete(() => _renewal = null);

  /// Returns false when the session is really over. Network and server errors
  /// are thrown instead, so they don't sign the user out.
  Future<bool> _refresh(String? usedToken) async {
    final stored = await _tokens.read();
    if (stored == null) return false;
    if (stored.accessToken != usedToken) return true;

    final response = await _perform(
      'POST',
      Uri.parse(
        '${ChrononConfig.apiBaseUrl}${ChrononConfig.apiPrefix}'
        '/auth/session/refresh',
      ),
      {'raw_refresh_token': stored.refreshToken},
      null,
    );
    final json = _decode(response);
    if (response.statusCode == 200 &&
        json is Map &&
        json['access_token'] is String &&
        json['refresh_token'] is String) {
      await _tokens.write(
        AuthTokens(
          accessToken: json['access_token'] as String,
          refreshToken: json['refresh_token'] as String,
        ),
      );
      return true;
    }
    if (response.statusCode == 401) return false;
    throw ApiException(
      response.statusCode,
      _messageFrom(json, response.statusCode),
    );
  }

  Future<http.Response> _perform(
    String method,
    Uri uri,
    Object? body,
    String? token,
  ) async {
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    if (token != null) request.headers['Authorization'] = 'Bearer $token';

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException(0, tr('Serwer zbyt długo nie odpowiada.', 'The server took too long to respond.'));
    } catch (_) {
      throw ApiException(
        0,
        tr('Brak połączenia z serwerem. Sprawdź sieć i spróbuj ponownie.', 'Cannot reach the server. Check your connection and try again.'),
      );
    }
    return response;
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  /// The backend answers with `{"details": "..."}` (custom) or
  /// `{"detail": "..."}` (FastAPI default).
  String _messageFrom(dynamic decoded, int status) {
    if (decoded is Map) {
      final detail = decoded['details'] ?? decoded['detail'];
      if (detail is String && detail.isNotEmpty) return detail;
    }
    return switch (status) {
      401 => tr('Sesja jest już nieważna.', 'Your session is no longer valid.'),
      403 => tr('Nie masz do tego uprawnień.', 'You don’t have permission to do that.'),
      404 => tr('Nie znaleziono zasobu na serwerze.', 'This resource was not found on the server.'),
      >= 500 => tr('Błąd serwera. Spróbuj później.', 'The server had a problem. Try again later.'),
      _ => tr('Żądanie nie powiodło się ($status).', 'The request failed ($status).'),
    };
  }

  void dispose() => _client.close();
}

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:chronon/v2/Shared/auth/token_store.dart';
import 'package:chronon/v2/Shared/config/chronon_config.dart';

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

  Future<dynamic> patch(
    String path, {
    Object? body,
    bool authenticated = true,
  }) =>
      _send('PATCH', path, body: body, authenticated: authenticated);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    required bool authenticated,
  }) async {
    final uri = Uri.parse(
      '${ChrononConfig.apiBaseUrl}${ChrononConfig.apiPrefix}$path',
    );

    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    if (authenticated) {
      final token = _tokens.current?.accessToken;
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
    }

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException(0, 'The server took too long to respond.');
    } catch (_) {
      throw const ApiException(
        0,
        'Cannot reach the server. Check your connection and try again.',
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
      401 => 'Your session is no longer valid.',
      403 => 'You don’t have permission to do that.',
      404 => 'This resource was not found on the server.',
      >= 500 => 'The server had a problem. Try again later.',
      _ => 'The request failed ($status).',
    };
  }

  void dispose() => _client.close();
}

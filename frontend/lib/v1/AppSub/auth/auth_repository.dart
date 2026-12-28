import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'package:flutter/foundation.dart';

import 'package:chronon/v1/Shared/auth/token_store.dart';
import 'package:chronon/v1/Shared/network/api_client.dart';

/// Talks to `/api/v1/auth/session/*` on the FastAPI backend.
class AuthRepository {
  AuthRepository({required ApiClient api, required TokenStore tokens})
      : _api = api,
        _tokens = tokens;

  final ApiClient _api;
  final TokenStore _tokens;

  /// Loads a saved session, or null if there is none.
  Future<AuthTokens?> restore() => _tokens.read();

  /// `POST /auth/session/login` -> `{access_token, refresh_token, token_type}`.
  /// Throws [ApiException] (401 for wrong credentials).
  Future<void> login({required String email, required String password}) async {
    final json = await _api.post(
      '/auth/session/login',
      authenticated: false,
      body: {
        'email': email,
        'password': password,
        'device_name': kIsWeb ? 'web_client' : defaultTargetPlatform.name,
      },
    );

    if (json is! Map ||
        json['access_token'] is! String ||
        json['refresh_token'] is! String) {
      throw ApiException(500, tr('Nieoczekiwana odpowiedź serwera.', 'Unexpected response from the server.'));
    }
    await _tokens.write(
      AuthTokens(
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String,
      ),
    );
  }

  /// `POST /auth/session/logout` revokes the refresh token server-side. The
  /// local session is cleared even if that call fails.
  Future<void> logout() async {
    final refresh = _tokens.current?.refreshToken;
    try {
      if (refresh != null) {
        await _api.post(
          '/auth/session/logout',
          authenticated: false,
          body: {'raw_refresh_token': refresh},
        );
      }
    } on ApiException {
      // Nothing useful to do: the user is leaving anyway.
    } finally {
      await _tokens.clear();
    }
  }

  Future<void> clearLocal() => _tokens.clear();
}

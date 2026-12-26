import 'package:shared_preferences/shared_preferences.dart';

/// The pair of tokens issued by `POST /api/v1/auth/session/login`.
class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;
}

/// Keeps the session between visits.
///
/// Security note: on web, shared_preferences is localStorage, readable by any
/// script on the origin. That is acceptable for the beta; before wider
/// rollout either move the refresh token to an httpOnly cookie scoped to
/// `.chronon.com.pl` (as the architecture diagram plans) or use
/// flutter_secure_storage on mobile. Only this class needs to change.
class TokenStore {
  static const String _accessKey = 'chronon.access_token';
  static const String _refreshKey = 'chronon.refresh_token';

  AuthTokens? _current;

  /// In-memory copy, valid after [read] or [write]. [ApiClient] reads this
  /// synchronously for every request.
  AuthTokens? get current => _current;

  Future<AuthTokens?> read() async {
    final prefs = await SharedPreferences.getInstance();
    // Another tab may have renewed the tokens since we last looked.
    await prefs.reload();
    final access = prefs.getString(_accessKey);
    final refresh = prefs.getString(_refreshKey);
    _current = (access == null || refresh == null)
        ? null
        : AuthTokens(accessToken: access, refreshToken: refresh);
    return _current;
  }

  Future<void> write(AuthTokens tokens) async {
    _current = tokens;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessKey, tokens.accessToken);
    await prefs.setString(_refreshKey, tokens.refreshToken);
  }

  Future<void> clear() async {
    _current = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessKey);
    await prefs.remove(_refreshKey);
  }
}

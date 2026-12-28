import 'package:chronon/v1/Shared/l10n/lang.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:chronon/v1/Shared/auth/token_store.dart';
import 'package:chronon/v1/Shared/network/api_client.dart';
import 'package:chronon/v1/AppSub/auth/auth_repository.dart';

enum AuthStatus {
  /// Still reading the saved session; show a splash.
  unknown,
  unauthenticated,
  authenticated,
}

/// Session state for the app. Widgets listen to it; nothing else owns tokens.
class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.unknown;
  AuthTokens? _tokens;
  String? _error;
  bool _busy = false;

  AuthStatus get status => _status;
  AuthTokens? get session => _tokens;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// True while a login request is running.
  bool get isBusy => _busy;

  /// Last login problem, or the "session expired" message.
  String? get error => _error;

  /// Called once at start-up.
  Future<void> restoreSession() async {
    _tokens = await _repository.restore();
    _status = _tokens == null
        ? AuthStatus.unauthenticated
        : AuthStatus.authenticated;
    notifyListeners();
  }

  /// Returns true on success.
  Future<bool> login(String email, String password) async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.login(email: email, password: password);
      _tokens = await _repository.restore();
      _status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      _error = e.statusCode == 401 ? tr('Błędny e-mail lub hasło.', 'Invalid email or password.') : e.message;
      return false;
    } catch (_) {
      _error = tr('Coś poszło nie tak. Spróbuj ponownie.', 'Something went wrong. Try again.');
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _tokens = null;
    _error = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Called by the API client when the server rejects the access token.
  void expireSession() {
    if (_status != AuthStatus.authenticated) return;
    unawaited(_repository.clearLocal());
    _tokens = null;
    _error = tr('Sesja wygasła. Zaloguj się ponownie.', 'Your session has expired. Sign in again.');
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}

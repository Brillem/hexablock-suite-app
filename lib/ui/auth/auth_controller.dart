import 'package:flutter/foundation.dart';

import '../../application/dtos/auth_dtos.dart';
import '../../application/use_cases/auth/login_use_case.dart';
import '../../application/use_cases/auth/logout_use_case.dart';
import '../../application/use_cases/auth/register_use_case.dart';
import '../../application/use_cases/auth/restore_session_use_case.dart';

/// Presentation controller holding active session, loading, and error state.
final class AuthController extends ChangeNotifier {
  AuthController({
    required this._register,
    required this._login,
    required this._logout,
    required this._restoreSession,
    AuthSessionDto? initialSession,
  }) : _session = initialSession;

  final RegisterUseCase _register;
  final LoginUseCase _login;
  final LogoutUseCase _logout;
  final RestoreSessionUseCase _restoreSession;

  AuthSessionDto? _session;
  AuthFailure? _failure;
  bool _isLoading = false;

  AuthSessionDto? get session => _session;
  bool get isAuthenticated => _session != null;
  AuthFailure? get failure => _failure;
  bool get isLoading => _isLoading;

  /// Restores any persisted session silently on app startup.
  Future<void> restoreSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      _session = await _restoreSession.execute();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Signs in with [username] and [password]. Returns `true` on success.
  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _failure = null;
    notifyListeners();
    try {
      final result = await _login.execute(
        AuthCredentialsDto(username: username, password: password),
      );
      final bool succeeded = result.fold<bool>(
        (failure) {
          _failure = failure;
          return false;
        },
        (session) {
          _session = session;
          _failure = null;
          return true;
        },
      );
      return succeeded;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registers a new account with [username] and [password]. Returns `true` on success.
  Future<bool> register({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _failure = null;
    notifyListeners();
    try {
      final result = await _register.execute(
        AuthCredentialsDto(username: username, password: password),
      );
      final bool succeeded = result.fold<bool>(
        (failure) {
          _failure = failure;
          return false;
        },
        (session) {
          _session = session;
          _failure = null;
          return true;
        },
      );
      return succeeded;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clears the active session and persisted token.
  Future<void> signOut() async {
    _isLoading = true;
    _failure = null;
    notifyListeners();
    try {
      await _logout.execute();
      _session = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Dismisses the current error banner when the user edits inputs or switches modes.
  void clearFailure() {
    if (_failure == null) return;
    _failure = null;
    notifyListeners();
  }
}

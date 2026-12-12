import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../application/aspects/authenticated_command_authorization.dart';
import '../../application/dtos/auth_dtos.dart';
import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/sync_progress_dtos.dart';
import '../../application/ports/i_command_handler.dart';
import '../../application/use_cases/auth/login_use_case.dart';
import '../../application/use_cases/auth/logout_use_case.dart';
import '../../application/use_cases/auth/register_use_case.dart';
import '../../application/use_cases/auth/restore_session_use_case.dart';

/// Presentation controller holding active session, loading, sync, and error state.
final class AuthController extends ChangeNotifier {
  AuthController({
    required this._register,
    required this._login,
    required this._logout,
    required this._restoreSession,
    this._syncProgress,
    AuthSessionDto? initialSession,
  }) : _session = initialSession;

  final RegisterUseCase _register;
  final LoginUseCase _login;
  final LogoutUseCase _logout;
  final RestoreSessionUseCase _restoreSession;
  final ICommandHandler<EmptyCommand, SyncProgressResultDto>? _syncProgress;

  AuthSessionDto? _session;
  AuthFailure? _failure;
  bool _isLoading = false;
  bool _isSyncing = false;
  bool _disposed = false;
  SyncProgressResultDto? _lastSyncResult;

  AuthSessionDto? get session => _session;
  bool get isAuthenticated => _session != null;
  AuthFailure? get failure => _failure;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get canSync => _syncProgress != null;
  SyncProgressResultDto? get lastSyncResult => _lastSyncResult;

  /// Restores any persisted session silently on app startup and triggers
  /// non-blocking progress synchronization when authenticated.
  Future<void> restoreSession() async {
    _isLoading = true;
    _safeNotify();
    try {
      _session = await _restoreSession.execute();
    } finally {
      _isLoading = false;
      _safeNotify();
    }
    if (_session != null) {
      unawaited(syncProgressNow());
    }
  }

  /// Signs in with [username] and [password]. Returns `true` on success.
  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _failure = null;
    _safeNotify();
    var succeeded = false;
    try {
      final result = await _login.execute(
        AuthCredentialsDto(username: username, password: password),
      );
      succeeded = result.fold<bool>(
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
      _safeNotify();
      if (succeeded) {
        unawaited(syncProgressNow());
      }
    }
  }

  /// Registers a new account with [username] and [password]. Returns `true` on success.
  Future<bool> register({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _failure = null;
    _safeNotify();
    var succeeded = false;
    try {
      final result = await _register.execute(
        AuthCredentialsDto(username: username, password: password),
      );
      succeeded = result.fold<bool>(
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
      _safeNotify();
      if (succeeded) {
        unawaited(syncProgressNow());
      }
    }
  }

  /// Clears the active session and persisted token.
  Future<void> signOut() async {
    _isLoading = true;
    _failure = null;
    _safeNotify();
    try {
      await _logout.execute();
      _session = null;
      _lastSyncResult = null;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  /// Synchronizes progress or records a skipped attempt for a guest.
  Future<SyncProgressResultDto?> syncProgressNow() async {
    final handler = _syncProgress;
    if (handler == null || _isSyncing) return null;

    _isSyncing = true;
    _safeNotify();
    try {
      final result = await handler.execute(const EmptyCommand());
      _lastSyncResult = result;
      return result;
    } on UnauthenticatedCommandException {
      const result = SyncProgressResultDto(skippedBecauseOfflineOrGuest: true);
      _lastSyncResult = result;
      return result;
    } finally {
      _isSyncing = false;
      _safeNotify();
    }
  }

  /// Dismisses the current error banner when the user edits inputs or switches modes.
  void clearFailure() {
    if (_failure == null) return;
    _failure = null;
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}

import 'package:flutter/material.dart';

import '../../application/dtos/auth_dtos.dart';
import '../../application/dtos/sync_progress_dtos.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_scope.dart';
import '../theme/retro_palette.dart';
import '../widgets/felt_background.dart';
import '../widgets/pixel_button.dart';
import '../widgets/pixel_icon.dart';
import '../widgets/pixel_panel.dart';

enum _AuthMode { signIn, register }

/// Retro authentication screen supporting Sign In, Create Account, Sign Out,
/// and continuing offline as a guest player.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.controller});

  /// Optional override used by widget tests; defaults to [AuthScope.of].
  final AuthController? controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  _AuthMode _mode = _AuthMode.signIn;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  AuthController _resolveController(BuildContext context) =>
      widget.controller ?? AuthScope.of(context);

  void _switchMode(AuthController controller, _AuthMode nextMode) {
    if (_mode == nextMode) return;
    controller.clearFailure();
    setState(() => _mode = nextMode);
  }

  Future<void> _submit(AuthController controller) async {
    final username = _usernameController.text;
    final password = _passwordController.text;
    if (_mode == _AuthMode.signIn) {
      await controller.signIn(username: username, password: password);
    } else {
      await controller.register(username: username, password: password);
    }
  }

  String _failureMessage(AppLocalizations l10n, AuthFailure failure) =>
      switch (failure.code) {
        AuthFailureCode.invalidCredentials => l10n.authErrorInvalidCredentials,
        AuthFailureCode.usernameTaken => l10n.authErrorUsernameTaken,
        AuthFailureCode.validationError => l10n.authErrorValidation,
        AuthFailureCode.networkError => l10n.authErrorNetwork,
        AuthFailureCode.unauthorized => l10n.authErrorUnauthorized,
        AuthFailureCode.unexpected => l10n.authErrorUnexpected,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = _resolveController(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authScreenTitle)),
      body: FeltBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => controller.isAuthenticated
                      ? _SignedInCard(
                          session: controller.session!,
                          isLoading: controller.isLoading,
                          isSyncing: controller.isSyncing,
                          lastSyncResult: controller.lastSyncResult,
                          onSyncNow: controller.canSync
                              ? () => controller.syncProgressNow()
                              : null,
                          onSignOut: controller.signOut,
                          onBack: () => Navigator.of(context).maybePop(),
                        )
                      : _CredentialsCard(
                          mode: _mode,
                          usernameController: _usernameController,
                          passwordController: _passwordController,
                          isLoading: controller.isLoading,
                          errorMessage: controller.failure == null
                              ? null
                              : _failureMessage(l10n, controller.failure!),
                          onSelectSignIn: () =>
                              _switchMode(controller, _AuthMode.signIn),
                          onSelectRegister: () =>
                              _switchMode(controller, _AuthMode.register),
                          onChanged: controller.clearFailure,
                          onSubmit: () => _submit(controller),
                          onContinueAsGuest: () =>
                              Navigator.of(context).maybePop(),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignedInCard extends StatelessWidget {
  const _SignedInCard({
    required this.session,
    required this.isLoading,
    required this.isSyncing,
    required this.lastSyncResult,
    required this.onSyncNow,
    required this.onSignOut,
    required this.onBack,
  });

  final AuthSessionDto session;
  final bool isLoading;
  final bool isSyncing;
  final SyncProgressResultDto? lastSyncResult;
  final VoidCallback? onSyncNow;
  final VoidCallback onSignOut;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final busy = isLoading || isSyncing;

    return PixelPanel(
      color: RetroPalette.feltDark,
      accent: RetroPalette.mint,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const PixelIcon(
                Icons.verified_user_rounded,
                color: RetroPalette.mint,
                size: 24,
              ),
              const SizedBox(width: 10),
              Text(
                l10n.authConnectedStatus,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: RetroPalette.mint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            session.username,
            key: const ValueKey('auth-connected-username'),
            style: theme.textTheme.titleLarge?.copyWith(
              color: RetroPalette.gold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.authRoleLabel(session.role.toUpperCase()),
            key: const ValueKey('auth-connected-role'),
            style: theme.textTheme.labelMedium?.copyWith(
              color: RetroPalette.cream,
            ),
          ),
          if (lastSyncResult != null) ...[
            const SizedBox(height: 12),
            Text(
              lastSyncResult!.hasError ||
                      lastSyncResult!.skippedBecauseOfflineOrGuest
                  ? l10n.authSyncOffline
                  : l10n.authSyncSuccess(
                      lastSyncResult!.pushedCount,
                      lastSyncResult!.pulledCount,
                    ),
              key: const ValueKey('auth-sync-status'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: RetroPalette.cream,
              ),
            ),
          ],
          const SizedBox(height: 24),
          if (onSyncNow != null) ...[
            PixelButton(
              key: const ValueKey('auth-sync-button'),
              color: RetroPalette.blue,
              onPressed: busy ? null : onSyncNow,
              child: isSyncing
                  ? const SizedBox(
                      height: 14,
                      width: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      l10n.authSyncNowAction,
                      style: const TextStyle(color: RetroPalette.cream),
                    ),
            ),
            const SizedBox(height: 12),
          ],
          PixelButton(
            key: const ValueKey('auth-logout-button'),
            color: RetroPalette.red,
            onPressed: busy ? null : onSignOut,
            child: Text(
              l10n.authSignOutAction,
              style: const TextStyle(color: RetroPalette.cream),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: busy ? null : onBack,
            child: Text(l10n.actionBack),
          ),
        ],
      ),
    );
  }
}

class _CredentialsCard extends StatelessWidget {
  const _CredentialsCard({
    required this.mode,
    required this.usernameController,
    required this.passwordController,
    required this.isLoading,
    required this.errorMessage,
    required this.onSelectSignIn,
    required this.onSelectRegister,
    required this.onChanged,
    required this.onSubmit,
    required this.onContinueAsGuest,
  });

  final _AuthMode mode;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onSelectSignIn;
  final VoidCallback onSelectRegister;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;
  final VoidCallback onContinueAsGuest;

  InputDecoration _fieldDecoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(
      fontFamily: RetroPalette.fontFamily,
      fontSize: 8,
      color: RetroPalette.muted,
    ),
    floatingLabelStyle: const TextStyle(
      fontFamily: RetroPalette.fontFamily,
      fontSize: 8,
      color: RetroPalette.gold,
    ),
    filled: true,
    fillColor: RetroPalette.panel,
    enabledBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(
        color: RetroPalette.outline,
        width: RetroPalette.outlineWidth,
      ),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(
        color: RetroPalette.gold,
        width: RetroPalette.outlineWidth,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isSignIn = mode == _AuthMode.signIn;

    return PixelPanel(
      color: RetroPalette.feltDark,
      accent: isSignIn ? RetroPalette.gold : RetroPalette.blue,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: PixelButton(
                  key: const ValueKey('auth-mode-login'),
                  color: isSignIn ? RetroPalette.gold : RetroPalette.panelLight,
                  onPressed: isLoading ? null : onSelectSignIn,
                  child: Text(
                    l10n.authSignInTab,
                    style: TextStyle(
                      color: isSignIn
                          ? RetroPalette.outline
                          : RetroPalette.cream,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PixelButton(
                  key: const ValueKey('auth-mode-register'),
                  color: !isSignIn
                      ? RetroPalette.blue
                      : RetroPalette.panelLight,
                  onPressed: isLoading ? null : onSelectRegister,
                  child: Text(
                    l10n.authRegisterTab,
                    style: const TextStyle(color: RetroPalette.cream),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.authGuestHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: RetroPalette.cream,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('auth-username-field'),
            controller: usernameController,
            enabled: !isLoading,
            onChanged: (_) => onChanged(),
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 10,
              color: RetroPalette.cream,
            ),
            decoration: _fieldDecoration(l10n.authUsernameLabel),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('auth-password-field'),
            controller: passwordController,
            enabled: !isLoading,
            obscureText: true,
            onChanged: (_) => onChanged(),
            onSubmitted: (_) => onSubmit(),
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 10,
              color: RetroPalette.cream,
            ),
            decoration: _fieldDecoration(l10n.authPasswordLabel),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 14),
            PixelPanel(
              key: const ValueKey('auth-error-banner'),
              color: RetroPalette.red,
              shadowOffset: 2,
              padding: const EdgeInsets.all(10),
              child: Text(
                errorMessage!,
                style: const TextStyle(
                  fontFamily: RetroPalette.fontFamily,
                  fontSize: 8,
                  height: 1.6,
                  color: RetroPalette.cream,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          PixelButton(
            key: const ValueKey('auth-submit-button'),
            color: isSignIn ? RetroPalette.gold : RetroPalette.mint,
            onPressed: isLoading ? null : onSubmit,
            child: isLoading
                ? const SizedBox(
                    height: 14,
                    width: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    isSignIn ? l10n.authSignInAction : l10n.authRegisterAction,
                  ),
          ),
          const SizedBox(height: 12),
          TextButton(
            key: const ValueKey('auth-guest-button'),
            onPressed: isLoading ? null : onContinueAsGuest,
            child: Text(l10n.authContinueAsGuest),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/dtos/auth_dtos.dart';
import '../../application/dtos/sync_progress_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_scope.dart';
import '../suite_scope.dart';
import '../theme/retro_palette.dart';
import '../widgets/felt_background.dart';
import '../widgets/online_widgets.dart';
import '../widgets/pixel_icon.dart';

enum _AuthMode { signIn, register }

/// Stars earned out of the stars available, shown on the account panel.
typedef StarsTally = ({int earned, int available});

/// Retro authentication screen supporting Sign In, Create Account, Sign Out,
/// and continuing offline as a guest player.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.controller, this.starsTally});

  /// Optional override used by widget tests; defaults to [AuthScope.of].
  final AuthController? controller;

  /// Optional override of the account's star tally; defaults to the Fit
  /// level list from [SuiteScope]. Returning null hides the stars cell.
  final Future<StarsTally?> Function()? starsTally;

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

  Future<StarsTally?> _loadStars() async {
    if (widget.starsTally != null) return widget.starsTally!();
    final scope = context.getInheritedWidgetOfExactType<SuiteScope>();
    if (scope == null) return null;
    final levels = await scope.suite.listLevels.execute(HexaModes.hexaFit);
    if (levels.isEmpty) return null;
    final earned = levels.fold<int>(0, (sum, l) => sum + (l.stars ?? 0));
    return (earned: earned, available: levels.length * 3);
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
    void back() => Navigator.of(context).maybePop();

    return Scaffold(
      body: FeltBackground(
        child: SafeArea(
          child: Column(
            children: [
              OnlineHeader(
                title: l10n.authScreenTitle,
                accent: RetroPalette.mint,
                onBack: back,
                backTooltip: l10n.actionBack,
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: ListenableBuilder(
                        listenable: controller,
                        builder: (context, _) => controller.isAuthenticated
                            ? _AccountView(
                                session: controller.session!,
                                isLoading: controller.isLoading,
                                isSyncing: controller.isSyncing,
                                lastSyncResult: controller.lastSyncResult,
                                loadStars: _loadStars,
                                onSyncNow: controller.canSync
                                    ? () => controller.syncProgressNow()
                                    : null,
                                onSignOut: controller.signOut,
                              )
                            : _CredentialsView(
                                mode: _mode,
                                usernameController: _usernameController,
                                passwordController: _passwordController,
                                isLoading: controller.isLoading,
                                errorMessage: controller.failure == null
                                    ? null
                                    : _failureMessage(
                                        l10n,
                                        controller.failure!,
                                      ),
                                onSelectSignIn: () =>
                                    _switchMode(controller, _AuthMode.signIn),
                                onSelectRegister: () =>
                                    _switchMode(controller, _AuthMode.register),
                                onChanged: controller.clearFailure,
                                onSubmit: () => _submit(controller),
                                onContinueAsGuest: back,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _smallLabel = TextStyle(
  fontFamily: RetroPalette.fontFamily,
  fontSize: 7,
  height: 1.8,
  color: RetroPalette.muted,
);

class _AccountView extends StatefulWidget {
  const _AccountView({
    required this.session,
    required this.isLoading,
    required this.isSyncing,
    required this.lastSyncResult,
    required this.loadStars,
    required this.onSyncNow,
    required this.onSignOut,
  });

  final AuthSessionDto session;
  final bool isLoading;
  final bool isSyncing;
  final SyncProgressResultDto? lastSyncResult;
  final Future<StarsTally?> Function() loadStars;
  final VoidCallback? onSyncNow;
  final VoidCallback onSignOut;

  @override
  State<_AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<_AccountView> {
  StarsTally? _stars;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshStars());
  }

  @override
  void didUpdateWidget(_AccountView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A finished sync may have pulled new ratings.
    if (oldWidget.lastSyncResult != widget.lastSyncResult) {
      unawaited(_refreshStars());
    }
  }

  Future<void> _refreshStars() async {
    try {
      final stars = await widget.loadStars();
      if (mounted) setState(() => _stars = stars);
    } catch (_) {
      // The stars cell is optional: hide it when the levels are unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = widget.isLoading || widget.isSyncing;
    final username = widget.session.username;
    final initial = username.isEmpty ? '?' : username.characters.first;
    final sync = widget.lastSyncResult;
    final syncFailed =
        sync != null && (sync.hasError || sync.skippedBecauseOfflineOrGuest);
    final syncText = sync == null
        ? l10n.authSyncIdle
        : syncFailed
        ? l10n.authSyncOffline
        : l10n.authSyncSuccess(sync.pushedCount, sync.pulledCount);
    final syncColor = sync == null
        ? RetroPalette.muted
        : syncFailed
        ? RetroPalette.red
        : RetroPalette.mint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Center(
          child: ChunkyHex(
            key: const ValueKey('auth-avatar'),
            width: 92,
            color: RetroPalette.mint,
            child: Text(
              initial.toUpperCase(),
              style: const TextStyle(
                fontFamily: RetroPalette.fontFamily,
                fontSize: 30,
                color: RetroPalette.cream,
                shadows: [
                  Shadow(color: RetroPalette.outline, offset: Offset(3, 3)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          username,
          key: const ValueKey('auth-connected-username'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 14,
            color: RetroPalette.cream,
            shadows: [
              Shadow(color: RetroPalette.outline, offset: Offset(2, 2)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Center(child: _ConnectedBadge(label: l10n.authConnectedStatus)),
        const SizedBox(height: 28),
        OnlinePanel(
          key: const ValueKey('auth-stats-panel'),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_stars != null) ...[
                  Expanded(
                    child: _StatCell(
                      label: l10n.authStarsLabel,
                      value: '★ ${_stars!.earned} / ${_stars!.available}',
                      valueColor: RetroPalette.gold,
                      valueKey: const ValueKey('auth-stats-stars'),
                    ),
                  ),
                  Container(width: 3, color: RetroPalette.outline),
                ],
                Expanded(
                  child: _StatCell(
                    label: l10n.authRoleTitle,
                    value: widget.session.role.toUpperCase(),
                    valueKey: const ValueKey('auth-connected-role'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OnlinePanel(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: syncColor,
                      border: const Border.fromBorderSide(
                        BorderSide(color: RetroPalette.outline, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      syncText,
                      key: const ValueKey('auth-sync-status'),
                      style: _smallLabel,
                    ),
                  ),
                ],
              ),
              if (widget.onSyncNow != null) ...[
                const SizedBox(height: 14),
                OnlineWideButton(
                  key: const ValueKey('auth-sync-button'),
                  label: l10n.authSyncNowAction,
                  color: RetroPalette.background,
                  textColor: RetroPalette.cream,
                  shadowColor: RetroPalette.shadow,
                  busy: widget.isSyncing,
                  icon: const PixelIcon(
                    Icons.refresh_rounded,
                    size: 16,
                    color: RetroPalette.gold,
                  ),
                  onPressed: busy ? null : widget.onSyncNow,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 40),
        OnlineWideButton(
          key: const ValueKey('auth-logout-button'),
          label: l10n.authSignOutAction,
          color: RetroPalette.background,
          textColor: RetroPalette.red,
          borderColor: RetroPalette.red,
          shadowColor: RetroPalette.shadow,
          onPressed: busy ? null : widget.onSignOut,
        ),
      ],
    );
  }
}

class _ConnectedBadge extends StatelessWidget {
  const _ConnectedBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('auth-connected-badge'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: const BoxDecoration(
        color: RetroPalette.background,
        border: Border.fromBorderSide(
          BorderSide(color: RetroPalette.outline, width: 3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, color: RetroPalette.mint),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 7,
              color: RetroPalette.mint,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    required this.valueKey,
    this.valueColor = RetroPalette.cream,
  });

  final String label;
  final String value;
  final Key valueKey;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: _smallLabel),
          const SizedBox(height: 6),
          Text(
            value,
            key: valueKey,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 12,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _CredentialsView extends StatelessWidget {
  const _CredentialsView({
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isSignIn = mode == _AuthMode.signIn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        const _Wordmark(),
        const SizedBox(height: 28),
        OnlinePanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: OnlineTab(
                      key: const ValueKey('auth-mode-login'),
                      label: l10n.authSignInTab,
                      selected: isSignIn,
                      onPressed: isLoading ? null : onSelectSignIn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OnlineTab(
                      key: const ValueKey('auth-mode-register'),
                      label: l10n.authRegisterTab,
                      selected: !isSignIn,
                      onPressed: isLoading ? null : onSelectRegister,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _RetroField(
                fieldKey: const ValueKey('auth-username-field'),
                label: l10n.authUsernameLabel,
                controller: usernameController,
                enabled: !isLoading,
                onChanged: onChanged,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              _RetroField(
                fieldKey: const ValueKey('auth-password-field'),
                label: l10n.authPasswordLabel,
                controller: passwordController,
                enabled: !isLoading,
                obscure: true,
                onChanged: onChanged,
                onSubmitted: onSubmit,
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  key: const ValueKey('auth-error-banner'),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: RetroPalette.red.withValues(alpha: 0.15),
                    border: const Border.fromBorderSide(
                      BorderSide(color: RetroPalette.red, width: 3),
                    ),
                  ),
                  child: Text(
                    errorMessage!,
                    style: _smallLabel.copyWith(color: RetroPalette.cream),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              OnlineWideButton(
                key: const ValueKey('auth-submit-button'),
                label: isSignIn
                    ? l10n.authSignInAction
                    : l10n.authRegisterAction,
                busy: isLoading,
                onPressed: isLoading ? null : onSubmit,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l10n.authOfflineHint,
            textAlign: TextAlign.center,
            style: _smallLabel,
          ),
        ),
        const SizedBox(height: 32),
        Center(
          child: TextButton(
            key: const ValueKey('auth-guest-button'),
            style: TextButton.styleFrom(
              side: BorderSide.none,
              shape: const RoundedRectangleBorder(),
            ),
            onPressed: isLoading ? null : onContinueAsGuest,
            child: Text(
              l10n.authContinueAsGuest,
              style: const TextStyle(
                fontFamily: RetroPalette.fontFamily,
                fontSize: 8,
                color: RetroPalette.muted,
                decoration: TextDecoration.underline,
                decorationColor: RetroPalette.muted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'HEXA',
          style: TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 26,
            color: RetroPalette.gold,
            shadows: [
              Shadow(color: RetroPalette.red, offset: Offset(3, 3)),
              Shadow(color: RetroPalette.outline, offset: Offset(5, 5)),
            ],
          ),
        ),
        SizedBox(height: 6),
        Text(
          'BLOCK SUITE',
          style: TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 10,
            color: RetroPalette.cream,
            shadows: [
              Shadow(color: RetroPalette.outline, offset: Offset(2, 2)),
            ],
          ),
        ),
      ],
    );
  }
}

class _RetroField extends StatelessWidget {
  const _RetroField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.enabled,
    required this.onChanged,
    this.obscure = false,
    this.onSubmitted,
    this.textInputAction,
  });

  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final bool obscure;
  final VoidCallback onChanged;
  final VoidCallback? onSubmitted;
  final TextInputAction? textInputAction;

  static const _border = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: RetroPalette.panelLight, width: 3),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: _smallLabel),
        const SizedBox(height: 8),
        TextField(
          key: fieldKey,
          controller: controller,
          enabled: enabled,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: !obscure,
          textInputAction: textInputAction,
          onChanged: (_) => onChanged(),
          onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
          cursorColor: RetroPalette.gold,
          cursorWidth: 8,
          style: TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 10,
            letterSpacing: obscure ? 4 : 0,
            color: RetroPalette.cream,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: RetroPalette.outline,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 15,
            ),
            border: _border,
            enabledBorder: _border,
            disabledBorder: _border,
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: RetroPalette.gold, width: 3),
            ),
          ),
        ),
      ],
    );
  }
}

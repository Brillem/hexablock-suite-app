import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/aspects/authenticated_command_authorization.dart';
import '../../application/dtos/leaderboard_dtos.dart';
import '../../application/ports/i_command_handler.dart';
import '../../domain/core/either.dart';
import '../../domain/game/hexa_modes.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_scope.dart';
import '../suite_scope.dart';
import '../theme/retro_palette.dart';
import '../widgets/felt_background.dart';
import '../widgets/pixel_button.dart';
import '../widgets/pixel_icon.dart';
import '../widgets/pixel_panel.dart';
import 'auth_screen.dart';

typedef LeaderboardHandler =
    ICommandHandler<
      GetLeaderboardCommand,
      Either<LeaderboardFailure, LeaderboardPageDto>
    >;

/// Retro global leaderboard screen (100% remote, protected by JWT).
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({
    super.key,
    this.leaderboardHandler,
    this.authController,
    this.availableLevelIds,
    this.pageSize = GetLeaderboardCommand.defaultLimit,
  });

  /// Optional test overrides; production defaults come from [SuiteScope] and [AuthScope].
  final LeaderboardHandler? leaderboardHandler;
  final AuthController? authController;
  final Future<List<int>> Function(HexaModes mode)? availableLevelIds;
  final int pageSize;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  static const _modes = <(HexaModes, String, Color)>[
    (HexaModes.hexaLine, 'LINES', RetroPalette.blue),
    (HexaModes.hexaFit, 'FIT', RetroPalette.mint),
    (HexaModes.hexaSort, 'SORT', RetroPalette.gold),
    (HexaModes.hexaMerge, 'MERGE', RetroPalette.red),
  ];

  HexaModes _selectedMode = HexaModes.hexaLine;
  List<int> _levelOptions = const <int>[1];
  int _selectedLevelId = 1;
  int _offset = 0;

  bool _initialized = false;
  bool _isLoading = false;
  bool _requiresSignIn = false;
  LeaderboardFailure? _failure;
  LeaderboardPageDto? _page;

  bool get _isLevelMode =>
      _selectedMode == HexaModes.hexaFit || _selectedMode == HexaModes.hexaSort;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      unawaited(_fetchPage());
    }
  }

  LeaderboardHandler? _resolveHandler() =>
      widget.leaderboardHandler ?? SuiteScope.of(context).getLeaderboard;

  AuthController? _resolveAuthController() =>
      widget.authController ?? AuthScope.maybeOf(context);

  Future<void> _selectMode(HexaModes mode) async {
    if (_selectedMode == mode) return;
    setState(() {
      _selectedMode = mode;
      _offset = 0;
      _selectedLevelId = 1;
      _levelOptions = const <int>[1];
    });
    if (_isLevelMode) {
      await _loadLevelOptions(mode);
    }
    await _fetchPage();
  }

  Future<void> _loadLevelOptions(HexaModes mode) async {
    try {
      final ids = widget.availableLevelIds != null
          ? await widget.availableLevelIds!(mode)
          : (await SuiteScope.of(context).listLevels.execute(mode))
                .map((entry) => entry.levelId.id)
                .toList(growable: false);
      if (!mounted || ids.isEmpty) return;
      setState(() {
        _levelOptions = ids;
        if (!_levelOptions.contains(_selectedLevelId)) {
          _selectedLevelId = _levelOptions.first;
        }
      });
    } catch (_) {
      // Keep default level 1 if level listing is unavailable.
    }
  }

  Future<void> _stepLevel(int delta) async {
    final currentIndex = _levelOptions.indexOf(_selectedLevelId);
    final nextIndex = (currentIndex < 0 ? 0 : currentIndex) + delta;
    if (nextIndex < 0 || nextIndex >= _levelOptions.length) return;
    setState(() {
      _selectedLevelId = _levelOptions[nextIndex];
      _offset = 0;
    });
    await _fetchPage();
  }

  Future<void> _stepPage(int delta) async {
    final nextOffset = _offset + (delta * widget.pageSize);
    if (nextOffset < 0) return;
    if (_page != null && nextOffset >= _page!.total && delta > 0) return;
    setState(() => _offset = nextOffset);
    await _fetchPage();
  }

  Future<void> _fetchPage() async {
    final handler = _resolveHandler();
    if (handler == null) {
      setState(() {
        _isLoading = false;
        _requiresSignIn = false;
        _failure = LeaderboardFailure.unexpected();
        _page = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _requiresSignIn = false;
      _failure = null;
    });

    final command = GetLeaderboardCommand(
      mode: _selectedMode,
      levelId: _isLevelMode ? _selectedLevelId : null,
      limit: widget.pageSize,
      offset: _offset,
    );

    try {
      final result = await handler.execute(command);
      if (!mounted) return;
      result.fold(
        (failure) {
          setState(() {
            _isLoading = false;
            _page = null;
            if (failure.code == LeaderboardFailureCode.unauthorized) {
              _requiresSignIn = true;
              _failure = null;
            } else {
              _failure = failure;
            }
          });
        },
        (page) {
          setState(() {
            _isLoading = false;
            _page = page;
            _failure = null;
            _requiresSignIn = false;
          });
        },
      );
    } on UnauthenticatedCommandException {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _page = null;
        _failure = null;
        _requiresSignIn = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _page = null;
        _failure = LeaderboardFailure.unexpected(error.toString());
      });
    }
  }

  Future<void> _openSignIn() async {
    final authController = _resolveAuthController();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthScreen(controller: authController),
      ),
    );
    if (!mounted) return;
    await _fetchPage();
  }

  String _errorText(AppLocalizations l10n, LeaderboardFailure failure) =>
      switch (failure.code) {
        LeaderboardFailureCode.networkError => l10n.leaderboardErrorNetwork,
        LeaderboardFailureCode.levelNotFound => l10n.leaderboardErrorNotFound,
        LeaderboardFailureCode.unauthorized => l10n.leaderboardSignInRequired,
        LeaderboardFailureCode.validationError ||
        LeaderboardFailureCode.unexpected => l10n.leaderboardErrorUnexpected,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentUsername = _resolveAuthController()?.session?.username;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.leaderboardTitle),
        actions: [
          IconButton(
            key: const ValueKey('leaderboard-refresh-button'),
            tooltip: l10n.leaderboardRefreshTooltip,
            onPressed: _isLoading ? null : _fetchPage,
            icon: const PixelIcon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FeltBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ModeSelector(
                  modes: _modes,
                  selected: _selectedMode,
                  enabled: !_isLoading,
                  onSelected: _selectMode,
                ),
                if (_isLevelMode) ...[
                  const SizedBox(height: 12),
                  _LevelSelector(
                    levelId: _selectedLevelId,
                    canDecrement: _levelOptions.indexOf(_selectedLevelId) > 0,
                    canIncrement:
                        _levelOptions.indexOf(_selectedLevelId) >= 0 &&
                        _levelOptions.indexOf(_selectedLevelId) <
                            _levelOptions.length - 1,
                    enabled: !_isLoading,
                    onPrevious: () => _stepLevel(-1),
                    onNext: () => _stepLevel(1),
                  ),
                ],
                const SizedBox(height: 16),
                Expanded(
                  child: _buildBody(
                    context: context,
                    l10n: l10n,
                    currentUsername: currentUsername,
                  ),
                ),
                if (_page != null && _page!.total > widget.pageSize) ...[
                  const SizedBox(height: 12),
                  _PaginationBar(
                    offset: _offset,
                    pageSize: widget.pageSize,
                    total: _page!.total,
                    enabled: !_isLoading,
                    onPrev: () => _stepPage(-1),
                    onNext: () => _stepPage(1),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required AppLocalizations l10n,
    required String? currentUsername,
  }) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_requiresSignIn) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: PixelPanel(
            key: const ValueKey('leaderboard-auth-required'),
            color: RetroPalette.feltDark,
            accent: RetroPalette.gold,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PixelIcon(
                  Icons.lock_outline_rounded,
                  color: RetroPalette.gold,
                  size: 32,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.leaderboardSignInRequired,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: RetroPalette.cream,
                  ),
                ),
                const SizedBox(height: 20),
                PixelButton(
                  key: const ValueKey('leaderboard-sign-in-button'),
                  onPressed: _openSignIn,
                  child: Text(l10n.leaderboardSignInButton),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_failure != null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: PixelPanel(
            key: const ValueKey('leaderboard-error-panel'),
            color: RetroPalette.feltDark,
            accent: RetroPalette.red,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PixelIcon(
                  Icons.wifi_off_rounded,
                  color: RetroPalette.red,
                  size: 30,
                ),
                const SizedBox(height: 14),
                Text(
                  _errorText(l10n, _failure!),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: RetroPalette.cream,
                  ),
                ),
                const SizedBox(height: 20),
                PixelButton(
                  key: const ValueKey('leaderboard-retry-button'),
                  color: RetroPalette.gold,
                  onPressed: _fetchPage,
                  child: Text(l10n.leaderboardRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final items = _page?.items ?? const <LeaderboardItemDto>[];
    if (items.isEmpty) {
      return Center(
        child: PixelPanel(
          key: const ValueKey('leaderboard-empty-panel'),
          color: RetroPalette.feltDark,
          accent: RetroPalette.muted,
          padding: const EdgeInsets.all(20),
          child: Text(
            l10n.leaderboardEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: RetroPalette.cream,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        final isCurrentUser =
            currentUsername != null && item.username == currentUsername;
        return _LeaderboardRow(item: item, isCurrentUser: isCurrentUser);
      },
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.modes,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final List<(HexaModes, String, Color)> modes;
  final HexaModes selected;
  final bool enabled;
  final ValueChanged<HexaModes> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < modes.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: PixelButton(
              key: ValueKey('leaderboard-mode-${modes[i].$1.name}'),
              color: selected == modes[i].$1
                  ? modes[i].$3
                  : RetroPalette.panelLight,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              onPressed: enabled ? () => onSelected(modes[i].$1) : null,
              child: Text(
                modes[i].$2,
                style: TextStyle(
                  fontSize: 8,
                  color:
                      selected == modes[i].$1 &&
                          modes[i].$3 == RetroPalette.gold
                      ? RetroPalette.outline
                      : RetroPalette.cream,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LevelSelector extends StatelessWidget {
  const _LevelSelector({
    required this.levelId,
    required this.canDecrement,
    required this.canIncrement,
    required this.enabled,
    required this.onPrevious,
    required this.onNext,
  });

  final int levelId;
  final bool canDecrement;
  final bool canIncrement;
  final bool enabled;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PixelPanel(
      key: const ValueKey('leaderboard-level-selector'),
      color: RetroPalette.panel,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          PixelButton(
            key: const ValueKey('leaderboard-level-prev'),
            color: RetroPalette.panelLight,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            onPressed: enabled && canDecrement ? onPrevious : null,
            child: const Text('<', style: TextStyle(color: RetroPalette.cream)),
          ),
          Text(
            l10n.leaderboardLevelLabel(levelId),
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: RetroPalette.gold),
          ),
          PixelButton(
            key: const ValueKey('leaderboard-level-next'),
            color: RetroPalette.panelLight,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            onPressed: enabled && canIncrement ? onNext : null,
            child: const Text('>', style: TextStyle(color: RetroPalette.cream)),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({required this.item, required this.isCurrentUser});

  final LeaderboardItemDto item;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return PixelPanel(
      key: ValueKey('leaderboard-row-${item.rank}'),
      color: isCurrentUser ? RetroPalette.panelLight : RetroPalette.feltDark,
      accent: isCurrentUser ? RetroPalette.mint : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              '#${item.rank}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: item.rank <= 3 ? RetroPalette.gold : RetroPalette.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              item.username,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: isCurrentUser ? RetroPalette.gold : RetroPalette.cream,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _metricWidget(l10n, theme),
        ],
      ),
    );
  }

  Widget _metricWidget(AppLocalizations l10n, ThemeData theme) {
    if (item.stars != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= 3; star++)
            PixelIcon(
              star <= item.stars!
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              size: 16,
              color: RetroPalette.gold,
            ),
        ],
      );
    }
    if (item.bestMoves != null) {
      return Text(
        l10n.leaderboardMoves(item.bestMoves!),
        style: theme.textTheme.labelMedium?.copyWith(color: RetroPalette.mint),
      );
    }
    return Text(
      l10n.leaderboardPoints(item.bestScore ?? 0),
      style: theme.textTheme.labelMedium?.copyWith(color: RetroPalette.gold),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.offset,
    required this.pageSize,
    required this.total,
    required this.enabled,
    required this.onPrev,
    required this.onNext,
  });

  final int offset;
  final int pageSize;
  final int total;
  final bool enabled;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final end = (offset + pageSize) < total ? (offset + pageSize) : total;

    return Row(
      key: const ValueKey('leaderboard-pagination'),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PixelButton(
          key: const ValueKey('leaderboard-prev-button'),
          color: RetroPalette.panelLight,
          onPressed: enabled && offset > 0 ? onPrev : null,
          child: Text(
            l10n.leaderboardPrev,
            style: const TextStyle(color: RetroPalette.cream),
          ),
        ),
        Text(
          '${offset + 1}-$end / $total',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: RetroPalette.cream),
        ),
        PixelButton(
          key: const ValueKey('leaderboard-next-button'),
          color: RetroPalette.panelLight,
          onPressed: enabled && (offset + pageSize) < total ? onNext : null,
          child: Text(
            l10n.leaderboardNext,
            style: const TextStyle(color: RetroPalette.cream),
          ),
        ),
      ],
    );
  }
}

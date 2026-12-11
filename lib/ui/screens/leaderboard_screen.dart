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
import '../widgets/leaderboard_widgets.dart';
import '../widgets/online_widgets.dart';
import '../widgets/pixel_icon.dart';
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

  /// The player's entry, once a fetched page of this board has included it.
  LeaderboardItemDto? _ownEntry;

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
      _ownEntry = null;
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
      _ownEntry = null;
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

  Future<void> _refresh() async {
    setState(() => _ownEntry = null);
    await _fetchPage();
  }

  LeaderboardItemDto? _findOwnEntry(LeaderboardPageDto page) {
    final username = _resolveAuthController()?.session?.username;
    for (final item in page.items) {
      if (item.username == username) return item;
    }
    return null;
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
            _ownEntry = _findOwnEntry(page) ?? _ownEntry;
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
    await _refresh();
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
    final levelIndex = _levelOptions.indexOf(_selectedLevelId);
    final page = _page;
    final ownEntry = _requiresSignIn || _failure != null ? null : _ownEntry;

    return Scaffold(
      body: FeltBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OnlineHeader(
                title: l10n.leaderboardTitle,
                accent: RetroPalette.gold,
                onBack: () => Navigator.of(context).maybePop(),
                backTooltip: l10n.actionBack,
                trailing: _requiresSignIn
                    ? null
                    : OnlineSquareButton(
                        key: const ValueKey('leaderboard-refresh-button'),
                        tooltip: l10n.leaderboardRefreshTooltip,
                        onPressed: _isLoading ? null : _refresh,
                        child: const PixelIcon(
                          Icons.refresh_rounded,
                          size: 18,
                          color: RetroPalette.muted,
                        ),
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Opacity(
                        opacity: _requiresSignIn ? 0.35 : 1,
                        child: _ModeSelector(
                          modes: _modes,
                          selected: _selectedMode,
                          enabled: !_isLoading && !_requiresSignIn,
                          onSelected: _selectMode,
                        ),
                      ),
                      if (_isLevelMode && !_requiresSignIn) ...[
                        const SizedBox(height: 12),
                        _LevelSelector(
                          levelId: _selectedLevelId,
                          canDecrement: levelIndex > 0,
                          canIncrement:
                              levelIndex >= 0 &&
                              levelIndex < _levelOptions.length - 1,
                          enabled: !_isLoading,
                          onPrevious: () => _stepLevel(-1),
                          onNext: () => _stepLevel(1),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Expanded(child: _buildBody(l10n, currentUsername)),
                      if (page != null && page.total > widget.pageSize) ...[
                        const SizedBox(height: 12),
                        _PaginationBar(
                          offset: _offset,
                          pageSize: widget.pageSize,
                          total: page.total,
                          enabled: !_isLoading,
                          onPrev: () => _stepPage(-1),
                          onNext: () => _stepPage(1),
                        ),
                      ],
                      if (ownEntry != null) ...[
                        const SizedBox(height: 12),
                        LeaderboardOwnRow(
                          key: const ValueKey('leaderboard-own-row'),
                          item: ownEntry,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, String? currentUsername) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: RetroPalette.gold),
      );
    }

    if (_requiresSignIn) {
      return LeaderboardLockedView(onSignIn: _openSignIn);
    }

    if (_failure != null) {
      return LeaderboardMessagePanel(
        key: const ValueKey('leaderboard-error-panel'),
        message: _errorText(l10n, _failure!),
        accent: RetroPalette.red,
        actionLabel: l10n.leaderboardRetry,
        actionKey: const ValueKey('leaderboard-retry-button'),
        onAction: _fetchPage,
      );
    }

    final items = _page?.items ?? const <LeaderboardItemDto>[];
    if (items.isEmpty) {
      return LeaderboardMessagePanel(
        key: const ValueKey('leaderboard-empty-panel'),
        message: l10n.leaderboardEmpty,
        accent: RetroPalette.muted,
      );
    }

    // Only the first page holds the top three.
    final podiumCount = _offset > 0 ? 0 : items.length.clamp(0, 3);
    final rest = items.sublist(podiumCount);

    return ListView(
      padding: const EdgeInsets.only(right: 4, bottom: 4),
      children: [
        if (podiumCount > 0)
          LeaderboardPodium(items: items.sublist(0, podiumCount)),
        if (rest.isNotEmpty)
          LeaderboardList(items: rest, currentUsername: currentUsername),
      ],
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
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: OnlineTab(
              key: ValueKey('leaderboard-mode-${modes[i].$1.name}'),
              label: modes[i].$2,
              selected: selected == modes[i].$1,
              selectedColor: modes[i].$3,
              selectedTextColor: modes[i].$3 == RetroPalette.gold
                  ? RetroPalette.outline
                  : RetroPalette.cream,
              unselectedColor: RetroPalette.panel,
              onPressed: enabled ? () => onSelected(modes[i].$1) : null,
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
    return Row(
      key: const ValueKey('leaderboard-level-selector'),
      children: [
        OnlineSquareButton(
          key: const ValueKey('leaderboard-level-prev'),
          onPressed: enabled && canDecrement ? onPrevious : null,
          child: const PixelIcon(
            Icons.chevron_left_rounded,
            size: 16,
            color: RetroPalette.muted,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OnlinePanel(
            child: SizedBox(
              height: 38,
              child: Center(
                child: Text(
                  l10n.leaderboardLevelLabel(levelId),
                  style: const TextStyle(
                    fontFamily: RetroPalette.fontFamily,
                    fontSize: 10,
                    color: RetroPalette.cream,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        OnlineSquareButton(
          key: const ValueKey('leaderboard-level-next'),
          onPressed: enabled && canIncrement ? onNext : null,
          child: const PixelIcon(
            Icons.chevron_right_rounded,
            size: 16,
            color: RetroPalette.muted,
          ),
        ),
      ],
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

    Widget button(String key, String label, VoidCallback? onPressed) =>
        SizedBox(
          width: 100,
          child: OnlineTab(
            key: ValueKey(key),
            label: label,
            selected: false,
            unselectedColor: RetroPalette.panel,
            onPressed: onPressed,
          ),
        );

    return Row(
      key: const ValueKey('leaderboard-pagination'),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        button(
          'leaderboard-prev-button',
          l10n.leaderboardPrev,
          enabled && offset > 0 ? onPrev : null,
        ),
        Text(
          '${offset + 1}-$end / $total',
          style: const TextStyle(
            fontFamily: RetroPalette.fontFamily,
            fontSize: 8,
            color: RetroPalette.cream,
          ),
        ),
        button(
          'leaderboard-next-button',
          l10n.leaderboardNext,
          enabled && (offset + pageSize) < total ? onNext : null,
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../../adapters/levels/level_json.dart';
import '../../application/dtos/level_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../l10n/app_localizations.dart';
import '../audio/sfx.dart';
import '../audio/sfx_scope.dart';
import '../home/game_summary.dart';
import '../home/square_button.dart';
import '../level_select/level_honeycomb.dart';
import '../level_select/level_panel.dart';
import '../level_select/mode_banner.dart';
import '../navigation/app_route_observer.dart';
import '../suite_scope.dart';
import '../theme/retro_palette.dart';
import '../widgets/felt_background.dart';
import '../widgets/pixel_icon.dart';
import 'game_routes.dart';

/// The levels of a level-based mode as a honeycomb, with a panel to play the
/// selected one.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({
    super.key,
    required this.mode,
    required this.title,
    required this.accent,
  });

  final HexaModes mode;
  final String title;
  final Color accent;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> with RouteAware {
  Future<List<LevelEntryDto>>? _levels;
  bool _initialSyncTriggered = false;
  bool _isSyncing = false;

  /// The level the player picked, or null to suggest the next one to play.
  LevelID? _selected;

  /// Bumped to reload the panel after playing.
  int _visit = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _levels ??= _load();
    if (!_initialSyncTriggered) {
      _initialSyncTriggered = true;
      unawaited(_syncInBackground(forceReload: false));
    }
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  /// Back on this screen after any level, including those reached through
  /// "Next level": a finished level may have unlocked the next one.
  @override
  void didPopNext() {
    // A block body: setState must not receive the Future it assigns.
    setState(() {
      _selected = null;
      _visit++;
      _levels = _load();
    });
  }

  Future<List<LevelEntryDto>> _load() =>
      SuiteScope.of(context).listLevels.execute(widget.mode);

  Future<void> _syncInBackground({required bool forceReload}) async {
    final syncLevels = SuiteScope.of(context).syncLevels;
    if (syncLevels == null || _isSyncing) return;

    if (forceReload && mounted) {
      setState(() => _isSyncing = true);
    } else {
      _isSyncing = true;
    }

    try {
      final gameId = LevelJson.gameIdOf(widget.mode);
      final result = await syncLevels.execute(gameId);
      if (!mounted) return;
      if (result.updatedCount > 0 || forceReload) {
        setState(() {
          _levels = _load();
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      } else {
        _isSyncing = false;
      }
    }
  }

  void _open(List<LevelEntryDto> levels, int index) {
    SfxScope.of(context).play(Sfx.tap);
    final ids = [for (final level in levels) level.levelId];
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GameRoutes.level(ids, index)),
    );
  }

  /// The picked level, else the first open level not yet cleared, else the
  /// last open one.
  int _selectedIndex(List<LevelEntryDto> levels) {
    final picked = levels.indexWhere(
      (level) => level.levelId == _selected && !level.locked,
    );
    if (picked >= 0) return picked;
    final next = levels.indexWhere(
      (level) => !level.locked && !level.completed,
    );
    if (next >= 0) return next;
    final last = levels.lastIndexWhere((level) => !level.locked);
    return last < 0 ? 0 : last;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasSync = SuiteScope.of(context).syncLevels != null;

    return Scaffold(
      body: SizedBox.expand(
        child: FeltBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SquareButton(
                        key: const ValueKey('levels-back-button'),
                        tooltip: l10n.backTooltip,
                        onPressed: () {
                          SfxScope.of(context).play(Sfx.tap);
                          Navigator.of(context).maybePop();
                        },
                        child: const PixelIcon(
                          Icons.chevron_left_rounded,
                          color: RetroPalette.muted,
                        ),
                      ),
                      const Spacer(),
                      if (hasSync)
                        SquareButton(
                          key: const ValueKey('levels-refresh-button'),
                          tooltip: l10n.tooltipRefreshLevels,
                          onPressed: _isSyncing
                              ? null
                              : () {
                                  SfxScope.of(context).play(Sfx.tap);
                                  unawaited(
                                    _syncInBackground(forceReload: true),
                                  );
                                },
                          child: _isSyncing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const PixelIcon(
                                  Icons.refresh_rounded,
                                  color: RetroPalette.muted,
                                ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: _body(l10n)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    return FutureBuilder<List<LevelEntryDto>>(
      future: _levels,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(l10n.levelsLoadError));
        }
        final levels = snapshot.data;
        if (levels == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final rated = widget.mode == HexaModes.hexaFit;
        final summary = LevelsSummary.from(levels, rated: rated);
        final selected = _selectedIndex(levels);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ModeBanner(
              title: widget.title,
              accent: widget.accent,
              summary: summary,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: LevelHoneycomb(
                    levels: levels,
                    selected: selected,
                    accent: widget.accent,
                    rated: rated,
                    onSelected: (index) {
                      SfxScope.of(context).play(Sfx.tap);
                      setState(() => _selected = levels[index].levelId);
                    },
                  ),
                ),
              ),
            ),
            if (levels.isNotEmpty) ...[
              const SizedBox(height: 12),
              LevelPanel(
                key: ValueKey('${levels[selected].levelId.key}-$_visit'),
                level: levels[selected],
                onPlay: () => _open(levels, selected),
              ),
            ],
          ],
        );
      },
    );
  }
}

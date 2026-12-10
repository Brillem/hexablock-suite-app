import 'dart:async';

import 'package:flutter/material.dart';

import '../../adapters/levels/level_json.dart';
import '../../application/dtos/level_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../../l10n/app_localizations.dart';
import '../audio/sfx.dart';
import '../audio/sfx_scope.dart';
import '../navigation/app_route_observer.dart';
import '../suite_scope.dart';
import '../theme/retro_palette.dart';
import '../widgets/felt_background.dart';
import '../widgets/pixel_panel.dart';
import '../widgets/pixel_icon.dart';
import 'game_routes.dart';

/// A grid of the levels of a level-based mode, with locks and progress.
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasSync = SuiteScope.of(context).syncLevels != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (hasSync)
            IconButton(
              key: const ValueKey('levels-refresh-button'),
              tooltip: l10n.tooltipRefreshLevels,
              onPressed: _isSyncing
                  ? null
                  : () {
                      SfxScope.of(context).play(Sfx.tap);
                      unawaited(_syncInBackground(forceReload: true));
                    },
              icon: _isSyncing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const PixelIcon(Icons.refresh_rounded),
            ),
        ],
      ),
      body: FeltBackground(
        child: FutureBuilder<List<LevelEntryDto>>(
          future: _levels,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(AppLocalizations.of(context).levelsLoadError),
              );
            }
            final levels = snapshot.data;
            if (levels == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 96,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: levels.length,
              itemBuilder: (context, index) => _LevelTile(
                entry: levels[index],
                accent: widget.accent,
                onTap: () => _open(levels, index),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.entry,
    required this.accent,
    required this.onTap,
  });

  final LevelEntryDto entry;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final locked = entry.locked;
    final stars = entry.stars;
    final tile = PixelPanel(
      color: locked
          ? RetroPalette.panel.withValues(alpha: 0.6)
          : Color.alphaBlend(
              accent.withValues(alpha: entry.completed ? 0.4 : 0.2),
              RetroPalette.panelLight,
            ),
      padding: EdgeInsets.zero,
      shadowOffset: locked ? 2 : 3,
      child: SizedBox.expand(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (locked)
              PixelIcon(
                Icons.lock_rounded,
                label: l10n.lockedLevel,
                color: RetroPalette.muted,
              )
            else
              Text(
                '${entry.levelId.id}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: RetroPalette.cream,
                ),
              ),
            if (stars != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var star = 1; star <= 3; star++)
                    PixelIcon(
                      star <= stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 16,
                      color: RetroPalette.gold,
                    ),
                ],
              )
            else if (entry.completed)
              const PixelIcon(
                Icons.check_rounded,
                size: 18,
                color: RetroPalette.mint,
              ),
          ],
        ),
      ),
    );
    return InkWell(
      key: ValueKey('level-${entry.levelId.key}'),
      onTap: locked ? null : onTap,
      child: tile,
    );
  }
}

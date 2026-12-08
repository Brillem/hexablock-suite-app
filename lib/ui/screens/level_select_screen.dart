import 'package:flutter/material.dart';

import '../../application/dtos/level_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../suite_scope.dart';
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

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  Future<List<LevelEntryDto>>? _levels;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _levels ??= _load();
  }

  Future<List<LevelEntryDto>> _load() =>
      SuiteScope.of(context).listLevels.execute(widget.mode);

  Future<void> _open(List<LevelEntryDto> levels, int index) async {
    final ids = [for (final level in levels) level.levelId];
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GameRoutes.level(ids, index)),
    );
    // A finished level may have unlocked the next one.
    if (!mounted) return;
    // A block body: setState must not receive the Future it assigns.
    setState(() {
      _levels = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<List<LevelEntryDto>>(
        future: _levels,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not load levels.'));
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
    final locked = entry.locked;
    final stars = entry.stars;
    return Material(
      color: locked
          ? theme.colorScheme.surfaceContainerHigh.withValues(alpha: 0.5)
          : Color.alphaBlend(
              accent.withValues(alpha: entry.completed ? 0.32 : 0.18),
              theme.colorScheme.surfaceContainerHigh,
            ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        key: ValueKey('level-${entry.levelId.key}'),
        borderRadius: BorderRadius.circular(20),
        onTap: locked ? null : onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (locked)
              Icon(
                Icons.lock_rounded,
                semanticLabel: 'Locked',
                color: theme.colorScheme.onSurfaceVariant,
              )
            else
              Text(
                '${entry.levelId.id}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            if (stars != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var star = 1; star <= 3; star++)
                    Icon(
                      star <= stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 16,
                      color: accent,
                    ),
                ],
              )
            else if (entry.completed)
              Icon(Icons.check_rounded, size: 18, color: accent),
          ],
        ),
      ),
    );
  }
}

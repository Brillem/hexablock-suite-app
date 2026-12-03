import 'package:flutter/material.dart';

import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../suite_scope.dart';
import 'game_routes.dart';

/// A grid of the bundled levels of a level-based mode.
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
  Future<List<LevelID>>? _levels;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _levels ??= SuiteScope.of(context).levels.listLevels(widget.mode);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<List<LevelID>>(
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
            itemBuilder: (context, index) => Material(
              color: Color.alphaBlend(
                widget.accent.withValues(alpha: 0.18),
                theme.colorScheme.surfaceContainerHigh,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: InkWell(
                key: ValueKey('level-${levels[index].key}'),
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GameRoutes.level(levels, index),
                  ),
                ),
                child: Center(
                  child: Text(
                    '${levels[index].id}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/level_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/progress/progress_entry.dart';
import '../../l10n/app_localizations.dart';
import '../suite_scope.dart';
import '../theme/retro_palette.dart';
import '../widgets/pixel_button.dart';
import 'level_honeycomb.dart';

/// The selected level: its size, the player's best and the PLAY button.
///
/// Give it a key per level so its details reload when the selection changes.
class LevelPanel extends StatefulWidget {
  const LevelPanel({super.key, required this.level, required this.onPlay});

  final LevelEntryDto level;
  final VoidCallback onPlay;

  @override
  State<LevelPanel> createState() => _LevelPanelState();
}

/// Fit counts pieces, Sort counts goals; Sort also keeps the fewest moves.
typedef _Details = ({int? size, int? fewestMoves});

class _LevelPanelState extends State<LevelPanel> {
  Future<_Details>? _details;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _details ??= _load();
  }

  bool get _isFit => widget.level.levelId.mode == HexaModes.hexaFit;

  Future<_Details> _load() async {
    final suite = SuiteScope.of(context);
    final levelId = widget.level.levelId;
    int? fewestMoves;
    if (!_isFit) {
      final progress = await suite.loadProgress.execute(levelId.mode);
      for (final entry in progress.entries) {
        if (entry case LevelCompleted(levelId: final id, :final moves)
            when id == levelId) {
          if (fewestMoves == null || moves < fewestMoves) fewestMoves = moves;
        }
      }
    }
    // No use case describes a level, so its size is read from a fresh start.
    // Nothing is saved, and PLAY starts the level again.
    final started = await suite.startLevel.execute(
      StartLevelCommand(levelId: levelId),
    );
    final size = switch (started.snapshot.variant.details) {
      SortStateDetailsDto(:final goalsTarget) => goalsTarget,
      _ => started.snapshot.visiblePieces.length,
    };
    return (size: size, fewestMoves: fewestMoves);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final level = widget.level;
    final stars = level.stars;
    return Container(
      key: const ValueKey('level-panel'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: RetroPalette.panel,
        border: Border.all(color: RetroPalette.outline, width: 3),
        boxShadow: const [
          BoxShadow(color: RetroPalette.shadow, offset: Offset(5, 5)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.levelPanelTitle(level.levelId.id),
                  style: _text(14, RetroPalette.gold),
                ),
              ),
              if (_isFit) LevelStars(stars: stars ?? 0, size: 16),
            ],
          ),
          const SizedBox(height: 14),
          FutureBuilder<_Details>(
            future: _details,
            builder: (context, snapshot) {
              final details = snapshot.data;
              // TODO(team): Fit's per-level best score is not stored yet
              // (pending team decision), so BEST shows the best stars.
              final best = _isFit
                  ? (stars == null ? '-' : '$stars/3')
                  : '${details?.fewestMoves ?? '-'}';
              return Row(
                children: [
                  Expanded(
                    child: _Stat(
                      key: const ValueKey('level-panel-size'),
                      label: _isFit ? l10n.statPieces : l10n.statGoals,
                      value: '${details?.size ?? '-'}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(
                      key: const ValueKey('level-panel-best'),
                      label: _isFit
                          ? l10n.levelPanelBest
                          : '${l10n.levelPanelBest} · ${l10n.statMoves}',
                      value: best,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          PixelButton(
            key: const ValueKey('level-play-button'),
            onPressed: widget.onPlay,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              l10n.levelPanelPlay,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

TextStyle _text(double size, Color color) => TextStyle(
  fontFamily: RetroPalette.fontFamily,
  fontSize: size,
  color: color,
);

class _Stat extends StatelessWidget {
  const _Stat({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: RetroPalette.background,
        border: Border.all(color: RetroPalette.outline, width: 3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label.toUpperCase(),
              style: _text(7, RetroPalette.muted),
            ),
          ),
          const SizedBox(height: 7),
          Text(value, style: _text(12, RetroPalette.cream)),
        ],
      ),
    );
  }
}

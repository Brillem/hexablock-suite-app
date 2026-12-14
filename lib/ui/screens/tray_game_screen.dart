import 'package:flutter/material.dart';

import '../../application/dtos/board_dtos.dart';
import '../../application/dtos/cell_dtos.dart';
import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/event_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../infrastructure/hexa_suite_composition.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../l10n/app_localizations.dart';
import '../board/cell_visual.dart';
import '../board/hex_board.dart';
import '../board/hex_layout.dart';
import '../board/piece_preview.dart';
import '../game/game_controller.dart';
import '../game/game_scaffold.dart';
import '../suite_scope.dart';
import '../game/game_hud.dart';
import '../game/game_records.dart';
import '../tutorial/tutorial_overlay.dart';
import '../tutorial/tutorial_targets.dart';

/// A tray game (Lines and Sort): pick a tray piece, tap a cell to place it.
class TrayGameScreen extends StatefulWidget {
  const TrayGameScreen({
    super.key,
    required this.title,
    required this.modeName,
    required this.accent,
    required this.start,
    required this.stats,
    this.defeatMessage,
    this.caption,
    this.inLevel = false,
    this.nextAction,
    this.record,
    this.tutorialId,
    this.tutorialGoal = TrayTutorialGoal.clearLine,
    this.resumes,
    this.level,
  });

  final String title;
  final String modeName;
  final Color accent;
  final Future<StartGameDto> Function(HexaSuiteComposition suite) start;
  final List<GameStat> Function(GameSnapshotDto snapshot) stats;
  final String? defeatMessage;
  final String? caption;
  final bool inLevel;
  final EndAction? nextAction;

  /// The drag tutorial this game shows on its first play, e.g. `lines`.
  final String? tutorialId;

  /// What the tutorial walks the player through before it ends.
  final TrayTutorialGoal tutorialGoal;

  /// The mode whose saved game this screen continues when it opens.
  final HexaModes? resumes;

  /// The level this screen plays, for a level mode.
  final LevelID? level;

  /// Builds the stored best this game is compared against.
  final GameRecord Function(HexaSuiteComposition suite)? record;

  @override
  State<TrayGameScreen> createState() => _TrayGameScreenState();
}

/// What a tray game's tutorial teaches.
enum TrayTutorialGoal {
  /// Clearing a line (Lines): it guides each placement until one clears.
  clearLine,

  /// Completing a stack (Sort): it guides each placement until one
  /// color fills a stack.
  completeStack,
}

class _TrayGameScreenState extends State<TrayGameScreen>
    with TickerProviderStateMixin {
  /// How long one Sort chip takes to fly between two stacks.
  static const chipFlight = Duration(milliseconds: 110);

  /// The pause that shows a completed stack before it leaves the board.
  static const completionPause = Duration(milliseconds: 220);

  /// How long the landing bounce and the line burst last.
  static const effectDuration = Duration(milliseconds: 420);

  late final _effect = AnimationController(
    vsync: this,
    duration: effectDuration,
  )..addListener(() => setState(() {}));

  /// Cells of the last placed piece, which bounce as they land.
  Set<String> _landed = const {};

  /// Cells of the lines cleared by the last move, which burst.
  Set<String> _cleared = const {};

  /// How long the combo banner stays on the board.
  static const bannerDuration = Duration(milliseconds: 1200);

  late final _bannerFade = AnimationController(
    vsync: this,
    duration: bannerDuration,
  )..addListener(() => setState(() {}));

  /// The banner of the last clear, such as "LINE!" over "+60 ×2".
  ({String title, String detail})? _banner;
  GameRecord? _record;
  final _cellScale = ValueNotifier<double>(0);
  final _animating = ValueNotifier<bool>(false);
  late final _flight = AnimationController(vsync: this, duration: chipFlight)
    ..addListener(_onFlight);
  GameController? _controller;
  int? _selectedId;
  String? _hover;
  bool _dragging = false;
  final _boardKey = GlobalKey();

  /// One key per tray slot, so the tutorial can point at any piece.
  final _pieceKeys = <int, GlobalKey>{};

  GlobalKey _pieceKey(int index) => _pieceKeys[index] ??= GlobalKey();

  /// Stack colors shown while transfers play; null shows the snapshot.
  Map<String, List<String>>? _shown;
  ({String from, String to, String color})? _flying;

  /// Bumped on every new playback or restart, so a stale one stops.
  int _playback = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final suite = SuiteScope.of(context);
    _record ??= widget.record?.call(suite);
    _controller ??=
        GameController(
            suite,
            widget.start,
            resumes: widget.resumes,
            level: widget.level,
          )
          ..addListener(_onControllerChange)
          ..start();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _flight.dispose();
    _effect.dispose();
    _bannerFade.dispose();
    _cellScale.dispose();
    _animating.dispose();
    super.dispose();
  }

  void _onFlight() => setState(() {});

  /// A restart (or any snapshot without events) cancels the playback.
  void _onControllerChange() {
    if (_shown != null && _controller!.lastEvents.isEmpty) _stopPlayback();
  }

  void _stopPlayback() {
    _playback++;
    _flight.stop();
    setState(() {
      _shown = null;
      _flying = null;
    });
    _animating.value = false;
  }

  /// The most chips a board stack holds (Sort), or 0 (Lines). See
  /// [HexBoard.stackRoom].
  static int _stackRoom(GameSnapshotDto snapshot) =>
      switch (snapshot.variant.details) {
        SortStateDetailsDto(:final stackCapacity) => stackCapacity,
        _ => 0,
      };

  static Map<String, List<String>> _stacksOf(GameSnapshotDto snapshot) => {
    for (final entry in snapshot.board.filledCells.entries)
      if (entry.value.details case StackCellDetailsDto(:final colors))
        entry.key: [...colors],
  };

  /// Replays the Sort transfers of the last move chip by chip, starting
  /// from [before] with [piece] placed at [anchor].
  Future<void> _playTransfers(
    GameSnapshotDto before,
    PieceDto piece,
    String anchor,
    List<GameEventDto> events,
  ) async {
    if (!events.any((e) => e is StackTransferredDto)) return;
    final playback = ++_playback;
    final stacks = _stacksOf(before);
    if (piece.value.details case StackCellDetailsDto(:final colors)) {
      for (final component in piece.components) {
        stacks[HexLayout.add(anchor, component)] = [...colors];
      }
    }
    _animating.value = true;
    setState(() => _shown = stacks);
    bool stale() => !mounted || playback != _playback;
    final stackCapacity = _stackRoom(before);
    for (final event in events) {
      if (event is StackTransferredDto) {
        for (var i = 0; i < event.amount; i++) {
          final source = stacks[event.from];
          if (source == null || source.isEmpty) break;
          final color = source.removeLast();
          if (source.isEmpty) stacks.remove(event.from);
          setState(
            () => _flying = (from: event.from, to: event.to, color: color),
          );
          await _flight.forward(from: 0).orCancel.catchError((_) {});
          if (stale()) return;
          setState(() {
            (stacks[event.to] ??= []).add(color);
            _flying = null;
          });
        }
      } else if (event is StackCompletedDto) {
        await Future<void>.delayed(completionPause);
        if (stale()) return;
        setState(() {
          final stack = stacks[event.at];
          if (stack == null) return;
          if (stackCapacity > 0 && stack.length > stackCapacity) {
            stack.removeRange(stack.length - stackCapacity, stack.length);
          } else {
            stacks.remove(event.at);
          }
        });
      }
    }
    if (!stale()) _stopPlayback();
  }

  Map<String, CellVisual> _cells(GameSnapshotDto snapshot) {
    final shown = _shown;
    if (shown == null) {
      return {
        for (final entry in snapshot.board.filledCells.entries)
          entry.key: CellPalette.of(entry.value),
      };
    }
    return {
      for (final entry in shown.entries)
        entry.key: CellVisual(
          fill: CellPalette.named(entry.value.last),
          stack: [for (final c in entry.value) CellPalette.named(c)],
        ),
    };
  }

  PieceDto? _selected(GameSnapshotDto snapshot) {
    final pieces = snapshot.visiblePieces;
    if (pieces.isEmpty) return null;
    return pieces.firstWhere(
      (piece) => piece.id == _selectedId,
      orElse: () => pieces.first,
    );
  }

  void _clearDragPreview() {
    if (!_dragging && _hover == null) return;
    setState(() {
      _dragging = false;
      _hover = null;
    });
  }

  Future<void> _place(GameSnapshotDto snapshot, String anchor) async {
    if (_animating.value) return;
    final piece = _selected(snapshot);
    if (piece == null) return;
    _clearDragPreview();
    final error = await _controller!.move(
      PlacePieceDto(pieceId: piece.id, anchor: anchor),
    );
    if (!mounted) return;
    showMoveError(context, error);
    if (error != null) return;
    final events = _controller!.lastEvents;
    setState(() {
      _selectedId = null;
      _hover = null;
      _dragging = false;
      _cleared = {
        for (final line in events.whereType<LineClearedDto>()) ...line.cells,
      };
      _landed = {
        for (final component in piece.components)
          HexLayout.add(anchor, component),
      }.difference(_cleared);
    });
    _effect.forward(from: 0);
    _showBanner(events, snapshot.score, _controller!.snapshot);
    await _playTransfers(snapshot, piece, anchor, events);
  }

  /// Shows what a clear earned: Lines "LINE! +n ×streak", Sort
  /// "CLEARED! +n".
  void _showBanner(
    List<GameEventDto> events,
    int scoreBefore,
    GameSnapshotDto? after,
  ) {
    final lines = events.whereType<LineClearedDto>().length;
    final stacks = events.whereType<StackCompletedDto>().length;
    if (lines == 0 && stacks == 0) return;
    final l10n = AppLocalizations.of(context);
    final points = '+${(after?.score ?? scoreBefore) - scoreBefore}';
    final streak = switch (after?.variant.details) {
      LinesStateDetailsDto(:final streak) => streak,
      _ => 1,
    };
    setState(() {
      _banner = lines > 0
          ? (
              title: lines > 1 ? l10n.bannerLines(lines) : l10n.bannerLine,
              detail: streak > 1 ? '$points ×$streak' : points,
            )
          : (title: l10n.bannerCleared, detail: points);
    });
    _bannerFade.forward(from: 0);
  }

  /// The bounce of a landed cell: it grows from 60 % and overshoots a bit.
  Map<String, double> get _pop {
    if (!_effect.isAnimating) return const {};
    final t = (_effect.value / 0.5).clamp(0.0, 1.0);
    final scale = 0.6 + 0.4 * Curves.easeOutBack.transform(t);
    return {for (final key in _landed) key: scale};
  }

  Map<String, double> get _flash {
    if (!_effect.isAnimating) return const {};
    final strength = 1 - Curves.easeIn.transform(_effect.value);
    return {for (final key in _cleared) key: strength};
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: widget.title,
      modeName: widget.modeName,
      accent: widget.accent,
      controller: _controller!,
      stats: widget.stats,
      defeatMessage:
          widget.defeatMessage ?? AppLocalizations.of(context).defeatBoardFull,
      caption: widget.caption,
      inLevel: widget.inLevel,
      nextAction: widget.nextAction,
      tutorial: _tutorial(context),
      record: _record,
      animating: _animating,
      board: (snapshot) {
        final selected = _selected(snapshot);
        final hover = _hover;
        final ghost = <String, Color>{};
        if (_dragging && selected != null && hover != null) {
          final fill = CellPalette.of(selected.value).fill;
          for (final component in selected.components) {
            ghost[HexLayout.add(hover, component)] = fill;
          }
        }
        final flying = _flying;
        final board = HexBoard(
          key: _boardKey,
          positions: snapshot.board.positions,
          cells: _cells(snapshot),
          ghost: _shown == null ? ghost : const {},
          flying: flying == null
              ? null
              : FlyingChip(
                  from: flying.from,
                  to: flying.to,
                  color: CellPalette.named(flying.color),
                  t: _flight.value,
                ),
          pop: _pop,
          flash: _flash,
          onTapCell: (key) => _place(snapshot, key),
          cellScale: _cellScale,
          stackRoom: _stackRoom(snapshot),
          onDropCell: (key) => _place(snapshot, key),
          onHoverCell: (key) {
            final next = _dragging ? key : null;
            if (next != _hover) setState(() => _hover = next);
          },
        );
        final banner = _banner;
        if (!_bannerFade.isAnimating || banner == null) return board;
        // Full for most of its time, then it fades out.
        final fade = 1 - ((_bannerFade.value - 0.7) / 0.3).clamp(0.0, 1.0);
        return Stack(
          alignment: Alignment.center,
          children: [
            board,
            IgnorePointer(
              child: Opacity(
                opacity: fade,
                child: BoardBanner(title: banner.title, detail: banner.detail),
              ),
            ),
          ],
        );
      },
      bottom: (snapshot) {
        final selected = _selected(snapshot);
        return GamePanel(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (index, piece) in snapshot.visiblePieces.indexed)
                PiecePreview(
                  key: _pieceKey(index),
                  components: piece.components,
                  visual: CellPalette.of(piece.value),
                  selected: piece.id == selected?.id,
                  onTap: () => setState(() => _selectedId = piece.id),
                  dragData: piece.id,
                  dragScale: _cellScale,
                  onDragStarted: () => setState(() {
                    _selectedId = piece.id;
                    _dragging = true;
                  }),
                  onDragEnded: _clearDragPreview,
                ),
            ],
          ),
        );
      },
    );
  }

  /// Drag the first tray piece onto the free spot nearest the center.
  TutorialSpec? _tutorial(BuildContext context) {
    final id = widget.tutorialId;
    if (id == null) return null;
    final toLine = widget.tutorialGoal == TrayTutorialGoal.clearLine;
    return TutorialSpec(
      id: id,
      cue: AppLocalizations.of(context).tutorialDrag,
      completes: toLine
          ? (events, _) => events.any((e) => e is LineClearedDto)
          : (events, _) => events.any((e) => e is StackCompletedDto),
      locate: () {
        final snapshot = _controller?.snapshot;
        if (snapshot == null || snapshot.visiblePieces.isEmpty) return null;
        final positions = snapshot.board.positions;
        final pieces = snapshot.visiblePieces;
        if (toLine) {
          final fill = TutorialTargets.lineFill(
            positions: positions,
            filled: snapshot.board.filledCells.keys.toSet(),
            pieces: [for (final p in pieces) p.components],
          );
          if (fill == null) return null;
          return TutorialTargets.drag(
            pieceKey: _pieceKey(fill.piece),
            boardKey: _boardKey,
            cells: fill.cells,
          );
        }
        final fill = TutorialTargets.stackFill(
          positions: positions,
          stacks: {
            for (final entry in snapshot.board.filledCells.entries)
              entry.key: _colors(entry.value),
          },
          pieces: [for (final p in pieces) _colors(p.value)],
        );
        if (fill == null) return null;
        return TutorialTargets.drag(
          pieceKey: _pieceKey(fill.piece),
          boardKey: _boardKey,
          cells: [fill.cell],
        );
      },
    );
  }

  /// A Sort stack's colors, bottom to top; empty for any other cell.
  static List<String> _colors(CellValueDto<Object> value) =>
      switch (value.details) {
        StackCellDetailsDto(:final colors) => colors,
        _ => const [],
      };
}

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../application/dtos/event_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../l10n/app_localizations.dart';
import '../board/hex_layout.dart';
import '../theme/retro_palette.dart';

/// Where a tutorial points, in global coordinates: the hand moves [from] →
/// [to], or taps [to] when both are the same; [ghosts] are cell centers that
/// pulse (cells of [radius]) and [skip] is where the SKIP TUTORIAL link sits.
final class TutorialPoints {
  const TutorialPoints({
    required this.from,
    required this.to,
    this.ghosts = const [],
    this.radius = 0,
    this.skip,
  });

  final Offset from;
  final Offset to;
  final List<Offset> ghosts;
  final double radius;
  final Offset? skip;

  /// Whether the hand taps in place instead of moving.
  bool get isTap => from == to;
}

/// What a game screen tells the scaffold about its tutorial.
final class TutorialSpec {
  const TutorialSpec({
    required this.id,
    required this.cue,
    required this.locate,
    this.completes,
  });

  /// The id remembered once seen, e.g. `fit-1`.
  final String id;

  /// The one cue word for the current step: DRAG, SWIPE or ROTATE.
  final String cue;

  /// Finds the points on screen; null while they cannot be found.
  final TutorialPoints? Function() locate;

  /// Whether a move's [events] and resulting [snapshot] did the event the
  /// tutorial teaches; null: any move does.
  final bool Function(List<GameEventDto> events, GameSnapshotDto snapshot)?
  completes;
}

/// The "show, don't tell" layer over a game: a pixel hand looping from a
/// piece to its target along a dashed gold guide, pulsing ghost cells, one
/// cue word and a SKIP TUTORIAL link. Only the link takes touches.
class TutorialOverlay extends StatefulWidget {
  const TutorialOverlay({
    super.key,
    required this.cue,
    required this.locate,
    required this.onSkip,
  });

  final String cue;
  final TutorialPoints? Function() locate;
  final VoidCallback onSkip;

  /// The fingertip, from the hand's top-left corner.
  static const handTip = Offset(13, 2);

  /// One loop of the hand.
  static const loop = Duration(milliseconds: 2400);

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: TutorialOverlay.loop,
  )..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  /// A tap at loop time [t]: how far the hand is pressed down (0..1) and
  /// its opacity. It fades in, presses twice, then fades out.
  static ({double press, double opacity}) _tapAt(double t) {
    if (t < 0.08) return (press: 0, opacity: 0);
    if (t < 0.16) return (press: 0, opacity: (t - 0.08) / 0.08);
    if (t < 0.68) {
      final phase = ((t - 0.16) / 0.26) % 1;
      return (press: phase < 0.4 ? phase / 0.4 : 0, opacity: 1);
    }
    if (t < 0.84) return (press: 0, opacity: 1 - (t - 0.68) / 0.16);
    return (press: 0, opacity: 0);
  }

  /// The hand at loop time [t]: progress from start to target and opacity.
  /// It fades in at the start, travels, then fades out at the target.
  static ({double travel, double opacity}) _handAt(double t) {
    if (t < 0.08) return (travel: 0, opacity: 0);
    if (t < 0.16) return (travel: 0, opacity: (t - 0.08) / 0.08);
    if (t < 0.68) {
      final p = Curves.easeInOut.transform((t - 0.16) / 0.52);
      return (travel: p, opacity: 1);
    }
    if (t < 0.84) return (travel: 1, opacity: 1 - (t - 0.68) / 0.16);
    return (travel: 1, opacity: 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final box = context.findRenderObject() as RenderBox?;
        final global = widget.locate();
        if (global == null || box == null || !box.hasSize) {
          // Located after the first layout, once this box has a position.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() {});
          });
          return const SizedBox.expand();
        }
        Offset local(Offset g) => box.globalToLocal(g);
        final from = local(global.from);
        final to = local(global.to);
        final ghosts = [for (final g in global.ghosts) local(g)];
        final skip = global.skip == null
            ? Offset(size.width / 2, size.height - 40)
            : local(global.skip!);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IgnorePointer(
              key: const ValueKey('tutorial-guide'),
              // The guide animates every frame; its own layer keeps the board
              // and the tray from being painted again with it.
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _loop,
                  builder: (context, _) {
                    final pulse =
                        0.35 + 0.65 * (1 - (2 * _loop.value * 2 % 2 - 1).abs());
                    final Offset tip;
                    final double opacity;
                    if (global.isTap) {
                      final tap = _tapAt(_loop.value);
                      tip = to + Offset(0, 4 * tap.press);
                      opacity = tap.opacity;
                    } else {
                      final hand = _handAt(_loop.value);
                      tip = Offset.lerp(from, to, hand.travel)!;
                      opacity = hand.opacity;
                    }
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _GuidePainter(
                              from: from,
                              to: to,
                              ghosts: ghosts,
                              radius: global.radius,
                              pulse: pulse,
                            ),
                          ),
                        ),
                        Positioned(
                          left: tip.dx - TutorialOverlay.handTip.dx,
                          top: tip.dy - TutorialOverlay.handTip.dy,
                          child: Opacity(
                            opacity: opacity,
                            child: const CustomPaint(
                              key: ValueKey('tutorial-hand'),
                              size: Size(34, 38),
                              painter: _HandPainter(),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            // The cue sits up and to the right of the higher end of the path,
            // clear of the hand and the tray; over a tap, centered above the
            // button so it names that button.
            Positioned(
              left:
                  ((global.isTap
                          ? to.dx - 50
                          : (to.dy < from.dy ? to : from).dx + 30))
                      .clamp(8, size.width - 128),
              // Over a tap it sits just above the button, clear of what is
              // above it (the piece being rotated).
              top:
                  (global.isTap
                          ? to.dy - 58
                          : (to.dy < from.dy ? to : from).dy - 78)
                      .clamp(8, size.height - 40),
              child: IgnorePointer(child: _CueChip(text: widget.cue)),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: skip.dy - 16,
              child: Center(
                child: GestureDetector(
                  key: const ValueKey('tutorial-skip'),
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onSkip,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Text(
                      l10n.tutorialSkip,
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
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The gold cue word in an outlined chip with a hard shadow.
class _CueChip extends StatelessWidget {
  const _CueChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: RetroPalette.gold,
        border: Border.all(color: RetroPalette.outline, width: 3),
        boxShadow: const [
          BoxShadow(color: RetroPalette.shadow, offset: Offset(3, 3)),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: RetroPalette.fontFamily,
          fontSize: 11,
          color: RetroPalette.outline,
        ),
      ),
    );
  }
}

/// The dashed guide line and the pulsing ghost cells.
class _GuidePainter extends CustomPainter {
  _GuidePainter({
    required this.from,
    required this.to,
    required this.ghosts,
    required this.radius,
    required this.pulse,
  });

  final Offset from;
  final Offset to;
  final List<Offset> ghosts;
  final double radius;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    if (radius > 0) {
      final ghost = Paint()
        ..color = RetroPalette.gold.withValues(alpha: 0.6 * pulse);
      for (final c in ghosts) {
        canvas.drawPath(HexLayout.hexPath(c, radius), ghost);
      }
    }
    final line = Paint()
      ..color = RetroPalette.gold
      ..strokeWidth = 4;
    final length = (to - from).distance;
    if (length == 0) return;
    final step = (to - from) / length;
    for (var d = 0.0; d < length; d += 16) {
      final end = d + 8 > length ? length : d + 8;
      canvas.drawLine(from + step * d, from + step * end, line);
    }
  }

  @override
  bool shouldRepaint(_GuidePainter old) =>
      old.from != from ||
      old.to != to ||
      old.pulse != pulse ||
      old.radius != radius ||
      old.ghosts != ghosts;
}

/// The pointing pixel hand, a 17×19 sprite drawn at 2×.
class _HandPainter extends CustomPainter {
  const _HandPainter();

  static final ui.Path _outline = _pixels(
    'M5 0h3v1h1v6h2v1h2v1h2v1h1v6h-1v2h-1v1H6v-1H5v-1H4v-1H3v-1H2v-1H1v-1H0v-3h3V1h1V0z',
  );
  static final ui.Path _fill = _pixels(
    'M5 1h2v7h2V8h2v1h2v1h2v5h-1v2h-1v1H7v-1H6v-1H5v-1H4v-1H3v-1H2v-1H1v-1h3V1h1z',
  );
  static final ui.Path _cuff = _pixels('M6 16h7v1H7z');

  /// Reads the sprite's path: only M, h, v, H, V and z appear in it.
  static ui.Path _pixels(String d) {
    final path = ui.Path();
    var x = 0.0, y = 0.0;
    for (final m in RegExp(r'([MhvHVz])([-\d. ]*)').allMatches(d)) {
      final args = m[2]!
          .trim()
          .split(' ')
          .where((a) => a.isNotEmpty)
          .map(double.parse);
      switch (m[1]) {
        case 'M':
          x = args.first;
          y = args.last;
          path.moveTo(x, y);
        case 'h':
          x += args.first;
          path.lineTo(x, y);
        case 'v':
          y += args.first;
          path.lineTo(x, y);
        case 'H':
          x = args.first;
          path.lineTo(x, y);
        case 'V':
          y = args.first;
          path.lineTo(x, y);
        case 'z':
          path.close();
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 17, size.height / 19)
      ..drawPath(_outline, Paint()..color = RetroPalette.outline)
      ..drawPath(_fill, Paint()..color = RetroPalette.cream)
      ..drawPath(_cuff, Paint()..color = const Color(0xFFC9BFA0))
      ..restore();
  }

  @override
  bool shouldRepaint(_HandPainter oldDelegate) => false;
}

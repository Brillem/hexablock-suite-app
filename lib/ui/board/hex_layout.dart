import 'dart:math' as math;
import 'dart:ui';

/// An axial hex coordinate parsed from a `q,r` key.
typedef Axial = ({int q, int r});

/// Pointy-top axial layout math shared by every board and piece preview.
abstract final class HexLayout {
  static final double _sqrt3 = math.sqrt(3);

  /// The six direction offsets the core accepts, as `dq,dr` keys.
  static const directions = ['1,0', '0,1', '-1,1', '-1,0', '0,-1', '1,-1'];

  static Axial parse(String key) {
    final parts = key.split(',');
    return (q: int.parse(parts[0]), r: int.parse(parts[1]));
  }

  static String encode(int q, int r) => '$q,$r';

  /// How many steps apart two cells are on the hex grid.
  static int distance(String from, String to) {
    final a = parse(from);
    final b = parse(to);
    final dq = b.q - a.q;
    final dr = b.r - a.r;
    return (dq.abs() + dr.abs() + (dq + dr).abs()) ~/ 2;
  }

  /// Adds two keys, for example a piece component to an anchor.
  static String add(String a, String b) {
    final x = parse(a);
    final y = parse(b);
    return encode(x.q + y.q, x.r + y.r);
  }

  /// Subtracts [b] from [a], for example to make a cell relative to another.
  static String subtract(String a, String b) {
    final x = parse(a);
    final y = parse(b);
    return encode(x.q - y.q, x.r - y.r);
  }

  /// Rotates a relative key [steps] times clockwise: (q, r) -> (-r, q + r).
  static String rotate(String key, int steps) {
    var cell = parse(key);
    for (var i = 0; i < steps % 6; i++) {
      cell = (q: -cell.r, r: cell.q + cell.r);
    }
    return encode(cell.q, cell.r);
  }

  /// The center of [key] for a hex of circumradius 1.
  static Offset center(String key) {
    final cell = parse(key);
    return Offset(_sqrt3 * (cell.q + cell.r / 2), 1.5 * cell.r);
  }

  /// The cell whose hex (circumradius 1) contains [point], by cube rounding.
  static String keyAt(Offset point) {
    final q = (_sqrt3 / 3 * point.dx - point.dy / 3);
    final r = 2 / 3 * point.dy;
    final s = -q - r;
    var rq = q.roundToDouble();
    var rr = r.roundToDouble();
    final rs = s.roundToDouble();
    final dq = (rq - q).abs();
    final dr = (rr - r).abs();
    final ds = (rs - s).abs();
    if (dq > dr && dq > ds) {
      rq = -rr - rs;
    } else if (dr > ds) {
      rr = -rq - rs;
    }
    return encode(rq.toInt(), rr.toInt());
  }

  /// The pixel-space bounds of [keys] for circumradius 1.
  static Rect bounds(Iterable<String> keys) {
    final halfWidth = _sqrt3 / 2;
    var rect = Rect.zero;
    var first = true;
    for (final key in keys) {
      final c = center(key);
      final cell = Rect.fromLTRB(
        c.dx - halfWidth,
        c.dy - 1,
        c.dx + halfWidth,
        c.dy + 1,
      );
      rect = first ? cell : rect.expandToInclude(cell);
      first = false;
    }
    return rect;
  }

  /// The corners of a pointy-top hex centered at [c] with circumradius [r].
  static Path hexPath(Offset c, double r) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = math.pi / 180 * (60 * i - 30);
      final p = Offset(c.dx + r * math.cos(angle), c.dy + r * math.sin(angle));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  /// The direction key closest to a screen-space [drag] vector.
  static String nearestDirection(Offset drag) {
    var best = directions.first;
    var bestDot = double.negativeInfinity;
    for (final direction in directions) {
      final v = center(direction);
      final dot = (v.dx * drag.dx + v.dy * drag.dy) / v.distance;
      if (dot > bestDot) {
        bestDot = dot;
        best = direction;
      }
    }
    return best;
  }
}

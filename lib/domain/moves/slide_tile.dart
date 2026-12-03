import '../geometry/coordinate.dart';

final class SlideTile {
  const SlideTile({required this.origin, required this.direction});

  final Coordinate origin;
  final Coordinate direction;
}

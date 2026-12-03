import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/geometry/coordinate.dart';
import '../../domain/geometry/hex_coord.dart';

/// Converts axial coordinates to and from `q,r` keys.
abstract final class HexKeys {
  static const geometryKey = 'hex-axial';

  static String encode(Coordinate coord) {
    final hex = coord as HexCoord;
    return '${hex.q},${hex.r}';
  }

  static Either<GameError, HexCoord> decode(String key) {
    final parts = key.split(',');
    final q = parts.length == 2 ? int.tryParse(parts[0].trim()) : null;
    final r = parts.length == 2 ? int.tryParse(parts[1].trim()) : null;
    if (q == null || r == null) {
      return Left(GameError('Invalid cell key "$key"'));
    }
    return Right(HexCoord(q, r));
  }

  /// Decodes a key that the application itself produced.
  static HexCoord parse(String key) =>
      decode(key)
          .fold((error) => throw FormatException(error.message), (c) => c);
}

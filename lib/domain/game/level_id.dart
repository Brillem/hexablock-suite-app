import 'hexa_modes.dart';

/// Identifies a designed level of a level-based mode (Fit or Sort).
final class LevelID {
  const LevelID(this.mode, this.id);

  /// Parses a key with the form `<mode>-<id>`, for example `hexaFit-3`.
  factory LevelID.parse(String key) {
    final separator = key.lastIndexOf('-');
    if (separator <= 0) {
      throw FormatException('Invalid level key', key);
    }
    final mode = HexaModes.values.byName(key.substring(0, separator));
    return LevelID(mode, int.parse(key.substring(separator + 1)));
  }

  final HexaModes mode;
  final int id;

  String get key => '${mode.name}-$id';

  HexaModes getMode() => mode;

  @override
  bool operator ==(Object other) =>
      other is LevelID && other.mode == mode && other.id == id;

  @override
  int get hashCode => Object.hash(mode, id);

  @override
  String toString() => key;
}

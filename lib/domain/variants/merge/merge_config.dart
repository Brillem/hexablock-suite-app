/// Free-play options of Hexa Merge.
final class MergeConfig {
  const MergeConfig({required this.seed, required this.targetValue});

  /// The goal tile when the player chooses none.
  static const defaultTargetValue = 256;

  final int seed;

  /// The goal tile. Reaching it is announced once and play goes on.
  final int targetValue;
}

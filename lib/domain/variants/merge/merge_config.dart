/// Free-play options of Hexa Merge.
final class MergeConfig {
  const MergeConfig({required this.seed, required this.targetValue});

  final int seed;

  /// The tile value that wins the game.
  final int targetValue;
}

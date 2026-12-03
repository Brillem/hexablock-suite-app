/// A value that is either a failure ([Left]) or a success ([Right]).
///
/// The domain returns `Either<GameError, T>` instead of throwing for rule
/// violations a player can trigger, such as an illegal move.
sealed class Either<L, R> {
  const Either();

  /// Runs [onLeft] or [onRight] depending on the stored side.
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight);

  bool get isLeft => this is Left<L, R>;

  bool get isRight => this is Right<L, R>;

  /// Transforms a success and keeps a failure untouched.
  Either<L, T> map<T>(T Function(R right) transform) =>
      fold((left) => Left(left), (right) => Right(transform(right)));

  /// Chains another operation that can fail.
  Either<L, T> flatMap<T>(Either<L, T> Function(R right) next) =>
      fold((left) => Left(left), next);
}

final class Left<L, R> extends Either<L, R> {
  const Left(this.value);

  final L value;

  @override
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) =>
      onLeft(value);
}

final class Right<L, R> extends Either<L, R> {
  const Right(this.value);

  final R value;

  @override
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) =>
      onRight(value);
}

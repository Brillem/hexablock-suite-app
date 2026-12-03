/// A use case entry point.
abstract interface class ICommandHandler<TCommand, TResult> {
  Future<TResult> execute(TCommand command);
}

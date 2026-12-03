/// Grants or denies a protected command. Throws when access is denied.
abstract interface class ICommandAuthorization<TCommand> {
  Future<void> authorize(TCommand command);
}

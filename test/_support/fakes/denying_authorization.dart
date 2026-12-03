import 'package:hexablock_suite/application/ports/i_command_authorization.dart';

/// Rejects every command, as a signed-out player would be rejected.
final class DenyingAuthorization<TCommand>
    implements ICommandAuthorization<TCommand> {
  const DenyingAuthorization();

  @override
  Future<void> authorize(TCommand command) async =>
      throw StateError('Access denied');
}

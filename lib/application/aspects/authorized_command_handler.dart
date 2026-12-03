import '../ports/i_command_authorization.dart';
import '../ports/i_command_handler.dart';

/// Decorator base: wraps another handler with a cross-cutting aspect.
abstract class AspectDecorator<TCommand, TResult>
    implements ICommandHandler<TCommand, TResult> {
  AspectDecorator(this.next);

  final ICommandHandler<TCommand, TResult> next;
}

/// Checks access once before running the protected handler.
final class AuthorizedCommandHandler<TCommand, TResult>
    extends AspectDecorator<TCommand, TResult> {
  AuthorizedCommandHandler(super.next, this._access);

  final ICommandAuthorization<TCommand> _access;

  @override
  Future<TResult> execute(TCommand command) async {
    await _access.authorize(command);
    return next.execute(command);
  }
}

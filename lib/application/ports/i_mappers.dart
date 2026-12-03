import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';

/// Converts move details from the screen into a domain move.
abstract interface class IMoveMapper<TMove> {
  Either<GameError, TMove> toMove(Object details);
}

/// Converts start details into a variant config and contexts into views.
abstract interface class IStartGameMapper<TDetails, TContext, TConfig> {
  TConfig toConfig(TDetails details);

  StartGameDto toView(StartGameInput<TDetails> input, TContext context);
}

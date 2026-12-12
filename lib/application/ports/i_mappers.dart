import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/events/game_event.dart';
import '../dtos/event_dtos.dart';
import '../dtos/snapshot_dtos.dart';

/// Converts move details from the screen into a domain move.
abstract interface class IMoveMapper<TDetails, TMove> {
  Either<GameError, TMove> toMove(TDetails details);
}

/// Converts start details into a variant config and contexts into views.
abstract interface class IStartGameMapper<TDetails, TContext, TConfig> {
  TConfig toConfig(TDetails details);

  StartGameDto toView(TDetails input, TContext context);
}

/// Converts the domain events of one move into DTOs.
abstract interface class IEventMapper {
  List<GameEventDto> toView(Iterable<GameEvent> events);
}

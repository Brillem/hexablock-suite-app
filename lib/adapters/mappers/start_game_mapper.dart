import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../application/ports/i_mappers.dart';
import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';

/// Start mapper configured with one function per conversion.
final class StartGameMapper<TDetails, TContext, TConfig>
    implements IStartGameMapper<TDetails, TContext, TConfig> {
  const StartGameMapper({required this._mapConfig, required this._mapView});

  final TConfig Function(TDetails details) _mapConfig;
  final StartGameDto Function(StartGameInput<TDetails>, TContext) _mapView;

  @override
  TConfig toConfig(TDetails details) => _mapConfig(details);

  @override
  StartGameDto toView(StartGameInput<TDetails> input, TContext context) =>
      _mapView(input, context);
}

/// Move mapper configured with one conversion function.
final class MoveMapper<TMove> implements IMoveMapper<TMove> {
  const MoveMapper(this._convert);

  final Either<GameError, TMove> Function(Object details) _convert;

  @override
  Either<GameError, TMove> toMove(Object details) => _convert(details);
}

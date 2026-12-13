import '../../application/dtos/event_dtos.dart';
import '../../application/ports/i_mappers.dart';
import '../../domain/events/game_event.dart';
import '../../domain/events/goal_reached.dart';
import '../../domain/events/line_cleared.dart';
import '../../domain/events/piece_placed.dart';
import '../../domain/events/stack_completed.dart';
import '../../domain/events/stack_transferred.dart';
import '../../domain/events/tile_slid.dart';
import '../../domain/events/tiles_merged.dart';
import 'hex_keys.dart';

/// Maps domain events to DTOs with hex cell keys.
final class HexEventMapper implements IEventMapper {
  const HexEventMapper();

  @override
  List<GameEventDto> toView(Iterable<GameEvent> events) => [
    for (final event in events) ?_map(event),
  ];

  GameEventDto? _map(GameEvent event) => switch (event) {
    PiecePlaced(:final numberOfCells) => PiecePlacedDto(
      numberOfCells: numberOfCells,
    ),
    TilesMerged(:final value, :final at) => TilesMergedDto(
      value: value,
      at: HexKeys.encode(at),
    ),
    LineCleared(:final cells) => LineClearedDto(
      cells: cells.map(HexKeys.encode),
    ),
    StackCompleted(:final color, :final at) => StackCompletedDto(
      color: color.name,
      at: HexKeys.encode(at),
    ),
    StackTransferred(:final from, :final to, :final color, :final amount) =>
      StackTransferredDto(
        from: HexKeys.encode(from),
        to: HexKeys.encode(to),
        color: color.name,
        amount: amount,
      ),
    GoalReached(:final value) => GoalReachedDto(value: value),
    TileSlid(:final from, :final to, :final value) => TileSlidDto(
      from: HexKeys.encode(from),
      to: HexKeys.encode(to),
      value: value,
    ),
    _ => null,
  };
}

import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/geometry/i_geometry.dart';
import '../../domain/moves/slide_tile.dart';
import '../../domain/variants/merge/merge_config.dart';
import '../../domain/variants/merge/merge_context.dart';
import '../../domain/variants/merge/merge_resolution.dart';
import 'hex_keys.dart';
import 'snapshot_mapping.dart';
import 'start_game_mapper.dart';

/// Mappers that connect Hexa Merge to the application.
abstract final class MergeMappers {
  static final start =
      StartGameMapper<MergeOptionsDto, MergeContext, MergeConfig>(
        mapConfig: (options) =>
            MergeConfig(seed: options.seed, targetValue: options.targetValue),
        mapView: (input, context) => StartGameDto(
          mode: input.mode,
          snapshot: GameSnapshotDto(
            board: SnapshotMapping.board(context.board, SnapshotMapping.number),
            score: context.currentScore,
            moves: context.moves,
            visiblePieces: const [],
            variant: VariantStateDto<Object>(
              details: MergeStateDetailsDto(
                targetValue: context.targetValue,
                spawnEvery: MergeResolution.defaultSpawnEvery,
                goalReached: context.goalReached,
              ),
            ),
          ),
        ),
      );

  /// The direction key must be one of the geometry's directions.
  static MoveMapper<SlideTile> moves(IGeometry geometry) =>
      MoveMapper<SlideTile>((details) {
        if (details is! SlideTileDto) {
          return const Left(GameError('Expected a tile slide'));
        }
        return HexKeys.decode(details.origin).flatMap(
          (origin) => HexKeys.decode(details.direction).flatMap((direction) {
            if (!geometry.getDirections().contains(direction)) {
              return Left(
                GameError('Unknown direction "${details.direction}"'),
              );
            }
            return Right(SlideTile(origin: origin, direction: direction));
          }),
        );
      });
}

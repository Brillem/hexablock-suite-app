import '../../application/dtos/command_dtos.dart';
import '../../application/dtos/snapshot_dtos.dart';
import '../../application/ports/i_mappers.dart';
import '../../domain/core/either.dart';
import '../../domain/core/game_error.dart';
import '../../domain/geometry/i_geometry.dart';
import '../../domain/moves/slide_tile.dart';
import '../../domain/variants/merge/merge_config.dart';
import '../../domain/variants/merge/merge_context.dart';
import '../../domain/variants/merge/merge_resolution.dart';
import 'hex_keys.dart';
import 'snapshot_mapping.dart';

final class MergeStartGameMapper
    implements IStartGameMapper<MergeOptionsDto, MergeContext, MergeConfig> {
  const MergeStartGameMapper();

  @override
  MergeConfig toConfig(MergeOptionsDto options) =>
      MergeConfig(seed: options.seed, targetValue: options.targetValue);

  @override
  StartGameDto toView(MergeOptionsDto input, MergeContext context) =>
      StartGameDto(
        mode: input.mode,
        snapshot: GameSnapshotDto(
          board: SnapshotMapping.board(context.board, SnapshotMapping.number),
          score: context.currentScore,
          moves: context.moves,
          visiblePieces: const [],
          variant: MergeStateDetailsDto(
            targetValue: context.targetValue,
            spawnEvery: MergeResolution.defaultSpawnEvery,
          ),
        ),
      );
}

final class SlideTileMapper implements IMoveMapper<SlideTileDto, SlideTile> {
  const SlideTileMapper(this._geometry);

  final IGeometry _geometry;

  @override
  Either<GameError, SlideTile> toMove(SlideTileDto details) =>
      HexKeys.decode(details.origin).flatMap(
        (origin) => HexKeys.decode(details.direction).flatMap((direction) {
          if (!_geometry.getDirections().contains(direction)) {
            return Left(GameError('Unknown direction "${details.direction}"'));
          }
          return Right(SlideTile(origin: origin, direction: direction));
        }),
      );
}

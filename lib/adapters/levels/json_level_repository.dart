import 'dart:convert';

import '../../application/dtos/board_dtos.dart';
import '../../application/dtos/cell_dtos.dart';
import '../../application/dtos/level_dtos.dart';
import '../../application/ports/i_level_repository.dart';
import '../../domain/game/hexa_modes.dart';
import '../../domain/game/level_id.dart';
import '../../domain/geometry/hex_geometry.dart';
import '../mappers/hex_keys.dart';
import '../mappers/snapshot_mapping.dart';
import 'i_level_file_source.dart';
import 'level_json.dart';

abstract interface class ILevelDecoder {
  LevelDto decode(
    LevelID levelId,
    List<String> positions,
    Map<String, Object?> json,
  );
}

/// Builds a typed level definition from a backend JSON file.
final class JsonLevelRepository implements ILevelRepository {
  JsonLevelRepository(this._source);

  final ILevelFileSource _source;
  static const _decoders = <HexaModes, ILevelDecoder>{
    HexaModes.hexaFit: FitLevelDecoder(),
    HexaModes.hexaSort: SortLevelDecoder(),
  };

  @override
  Future<LevelDto> load(LevelID levelId) async {
    final decoder = _decoders[levelId.getMode()];
    if (decoder == null) {
      throw ArgumentError.value(
        levelId,
        'levelId',
        'Expected a level-based mode',
      );
    }
    final json =
        jsonDecode(await _source.read(levelId)) as Map<String, Object?>;
    final gameId = LevelJson.gameIdOf(levelId.getMode());
    if (json['gameId'] != gameId || json['levelId'] != levelId.id) {
      throw FormatException('The file does not define level $levelId');
    }
    final positions = _positions(json['board']! as Map<String, Object?>);
    return decoder.decode(levelId, positions, json);
  }
}

/// Reads the ordered level identifiers from the shared backend index.
final class JsonLevelCatalog implements ILevelCatalog {
  JsonLevelCatalog(this._source);

  final ILevelFileSource _source;

  /// The level IDs of [mode] in play order.
  @override
  Future<List<LevelID>> listLevels(HexaModes mode) async {
    final index = jsonDecode(await _source.readIndex()) as Map<String, Object?>;
    final ids = (index[LevelJson.gameIdOf(mode)] as List<Object?>? ?? const []);
    return [for (final id in ids) LevelID(mode, id! as int)];
  }
}

final class FitLevelDecoder implements ILevelDecoder {
  const FitLevelDecoder();

  @override
  FitLevelDto decode(
    LevelID levelId,
    List<String> positions,
    Map<String, Object?> json,
  ) {
    final fit = json['fit']! as Map<String, Object?>;
    final scoring = fit['scoring']! as Map<String, Object?>;
    final pieces = [
      for (final raw in fit['pieces']! as List<Object?>)
        _piece(raw! as Map<String, Object?>),
    ];
    return FitLevelDto(
      levelId: levelId,
      initialBoard: _board(positions, const {}),
      pieces: pieces,
      maxMoves: (scoring['maxMoves']! as List<Object?>).cast<int>(),
      maxTimeSeconds: (scoring['maxTimeSeconds']! as List<Object?>).cast<int>(),
    );
  }
}

final class SortLevelDecoder implements ILevelDecoder {
  const SortLevelDecoder();

  @override
  SortLevelDto decode(
    LevelID levelId,
    List<String> positions,
    Map<String, Object?> json,
  ) {
    final sort = json['sort']! as Map<String, Object?>;
    final stacks = <String, CellValueDto>{};
    for (final raw in sort['initialStacks'] as List<Object?>? ?? const []) {
      final stack = raw! as Map<String, Object?>;
      stacks[LevelJson.cellKey(stack['cell'])] = StackCellDetailsDto(
        colors: (stack['colors']! as List<Object?>).cast<String>(),
      );
    }
    return SortLevelDto(
      levelId: levelId,
      initialBoard: _board(positions, stacks),
      goalsTarget: sort['goalsTarget']! as int,
      seed: sort['seed']! as int,
      colors: (sort['colors']! as List<Object?>).cast<String>(),
    );
  }
}

PieceDto _piece(Map<String, Object?> json) {
  final id = json['id']! as int;
  return PieceDto(
    id: id,
    anchor: '0,0',
    components: [
      for (final cell in json['cells']! as List<Object?>)
        LevelJson.cellKey(cell),
    ],
    value: SnapshotMapping.number(id),
  );
}

List<String> _positions(Map<String, Object?> board) => switch (board['shape']) {
  'custom' => [
    for (final cell in board['cells']! as List<Object?>)
      LevelJson.cellKey(cell),
  ],
  'radius' => [
    for (final cell in const HexGeometry().getCellsInRadius(
      HexKeys.parse(LevelJson.cellKey(board['center'])),
      board['radius']! as int,
    ))
      HexKeys.encode(cell),
  ],
  _ => throw FormatException('Unknown board shape ${board['shape']}'),
};

BoardDto _board(List<String> positions, Map<String, CellValueDto> filled) =>
    BoardDto(
      geometryKey: HexKeys.geometryKey,
      positions: positions,
      filledCells: filled,
    );

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/adapters/mappers/event_mapper.dart';
import 'package:hexablock_suite/adapters/mappers/lines_mappers.dart';
import 'package:hexablock_suite/application/dtos/command_dtos.dart';
import 'package:hexablock_suite/application/ports/i_game_actions.dart';
import 'package:hexablock_suite/application/session/game_module.dart';
import 'package:hexablock_suite/application/session/game_module_registry.dart';
import 'package:hexablock_suite/application/session/in_memory_active_game_session.dart';
import 'package:hexablock_suite/application/use_cases/start_run_use_case.dart';
import 'package:hexablock_suite/domain/game/hexa_modes.dart';
import 'package:hexablock_suite/domain/geometry/hex_geometry.dart';
import 'package:hexablock_suite/domain/variants/lines/lines_factory.dart';
import 'package:hexablock_suite/infrastructure/game_session_binding.dart';

import '../fakes/denying_authorization.dart';

/// Exercises incorrect registrations with the real Lines module and session.
final class RunRegistryTestApi {
  RunRegistryTestApi({bool registerLinesAsMerge = false}) {
    final lines = GameModule(
      kind: GameStartKind.run,
      factory: LinesFactory(const HexGeometry()),
      mapper: const LinesStartGameMapper(),
      binder: _binding,
      activeSession: _active,
      events: const HexEventMapper(),
    );
    _start = StartRunUseCase(
      GameModuleRegistry({
        HexaModes.hexaLine: lines,
        if (registerLinesAsMerge) HexaModes.hexaMerge: lines,
      }),
    );
  }

  final _active = InMemoryActiveGameSession();
  late final _binding = GameSessionBinding(
    _active,
    const SingleMoveHandlerFactory(PlacePieceMapper()),
    const DenyingAuthorization<UndoMoveCommand>(),
  );
  late final StartRunUseCase _start;
  late final BoundGameActions<MoveHandler<PlacePieceDto>> _original;
  Error? _failure;

  Future<void> givenAnActiveLinesRun() async {
    await _start.execute(const LinesOptionsDto(seed: 42));
    _original = _binding.current!;
  }

  Future<void> whenMergeStarts() async {
    try {
      await _start.execute(const MergeOptionsDto(seed: 11, targetValue: 2048));
    } on Error catch (failure) {
      _failure = failure;
    }
  }

  void thenLinesRemainsActiveAfter<TError extends Error>() {
    expect(_failure, isA<TError>());
    expect(_binding.current, same(_original));
  }
}

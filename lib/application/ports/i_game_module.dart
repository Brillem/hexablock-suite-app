import '../dtos/command_dtos.dart';
import '../dtos/snapshot_dtos.dart';

abstract interface class IGameModule {
  GameStartKind get kind;
  StartGameDto start(StartGameInput input);
}

import '../pieces/piece.dart';
import 'game_context.dart';

/// A context that offers pieces in a tray (Lines and Sort).
///
/// Sharing the tray here lets one placement strategy serve both variants.
abstract class TrayGameContext<
  TCellValue,
  TResult,
  TContext extends TrayGameContext<TCellValue, TResult, TContext>
>
    extends GameContext<TCellValue, TResult, TContext> {
  TrayGameContext({
    required super.board,
    required Iterable<Piece<TCellValue>> tray,
    super.currentScore,
    super.moves,
  }) : _tray = List.of(tray);

  final List<Piece<TCellValue>> _tray;

  List<Piece<TCellValue>> get tray => List.unmodifiable(_tray);

  bool isTrayEmpty() => _tray.isEmpty;

  void refillTray(Iterable<Piece<TCellValue>> pieces) {
    _tray.addAll(pieces);
  }

  Piece<TCellValue>? findTrayPiece(int id) {
    for (final piece in _tray) {
      if (piece.id == id) return piece;
    }
    return null;
  }

  void removeTrayPiece(int id) {
    _tray.removeWhere((piece) => piece.id == id);
  }

  /// Copies the tray pieces for a deep [clone].
  List<Piece<TCellValue>> copyTray(TCellValue Function(TCellValue) copyValue) =>
      [
        for (final piece in _tray)
          Piece<TCellValue>(
            id: piece.id,
            anchor: piece.anchor,
            value: copyValue(piece.getValue()),
            components: piece.getComponents(),
          ),
      ];
}

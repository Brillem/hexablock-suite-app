/// Memento caretaker: stores context copies without looking inside them.
final class History<TContext> {
  /// A null [maxDepth] keeps every snapshot.
  History({int? maxDepth}) : _maxDepth = maxDepth {
    if (maxDepth != null && maxDepth < 1) {
      throw RangeError.range(maxDepth, 1, null, 'maxDepth');
    }
  }

  final int? _maxDepth;
  final _undoStack = <TContext>[];
  final _redoStack = <TContext>[];

  int? get maxDepth => _maxDepth;

  /// Stores the context before a move and discards the redo branch.
  void save(TContext snapshot) {
    _undoStack.add(snapshot);
    final maxDepth = _maxDepth;
    if (maxDepth != null && _undoStack.length > maxDepth) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  /// Returns the previous snapshot and keeps [current] for redo.
  TContext? undo(TContext current) {
    if (!canUndo()) return null;
    _redoStack.add(current);
    return _undoStack.removeLast();
  }

  /// Returns the snapshot undone last and keeps [current] for undo.
  TContext? redo(TContext current) {
    if (!canRedo()) return null;
    _undoStack.add(current);
    return _redoStack.removeLast();
  }

  bool canUndo() => _undoStack.isNotEmpty;

  bool canRedo() => _redoStack.isNotEmpty;
}

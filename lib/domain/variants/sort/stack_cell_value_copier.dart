import '../../board/cell_value_copier.dart';
import '../../cells/stack.dart';

final class StackCellValueCopier implements CellValueCopier<Stack> {
  const StackCellValueCopier();

  @override
  Stack copy(Stack value) => value.clone();
}

abstract interface class CellValueCopier<TCellValue> {
  TCellValue copy(TCellValue value);
}

final class ImmutableCellValueCopier<TCellValue>
    implements CellValueCopier<TCellValue> {
  const ImmutableCellValueCopier();

  @override
  TCellValue copy(TCellValue value) => value;
}

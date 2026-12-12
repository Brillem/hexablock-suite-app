import 'package:flutter_test/flutter_test.dart';

import '../../_support/apis/hex_board_test_api.dart';
import '../../_support/mothers/tile_visual_mother.dart';

void main() {
  group('HexBoard chunky tiles', () {
    testWidgets(
      'should_draw_a_half_brightness_side_under_the_face_when_a_cell_holds_a_tile',
      (tester) async {
        // Arrange
        final api = HexBoardTestApi(tester);

        // Act
        await api.givenBoard(
          TileVisualMother.smallBoard,
          cells: {'0,0': TileVisualMother.cell()},
        );

        // Assert
        api.thenTileHasSideUnderFace(TileVisualMother.red);
      },
    );

    testWidgets('should_draw_empty_cells_flat_when_the_board_has_no_tiles', (
      tester,
    ) async {
      // Arrange
      final api = HexBoardTestApi(tester);

      // Act
      await api.givenBoard(TileVisualMother.smallBoard);

      // Assert
      api.thenEmptyCellsAreFlat();
    });

    testWidgets(
      'should_draw_the_value_with_its_shadow_over_the_face_when_a_merge_tile_has_a_value',
      (tester) async {
        // Arrange
        final api = HexBoardTestApi(tester);
        final tile = TileVisualMother.mergeValue();

        // Act
        await api.givenBoard(TileVisualMother.smallBoard, cells: {'0,0': tile});

        // Assert
        api
          ..thenTileHasSideUnderFace(tile.fill)
          ..thenValueIsDrawnOverFace(tile.fill);
      },
    );

    testWidgets(
      'should_draw_each_chip_with_its_side_from_the_bottom_up_when_a_cell_holds_a_sort_stack',
      (tester) async {
        // Arrange
        final api = HexBoardTestApi(tester);
        final stack = TileVisualMother.sortStack();

        // Act
        await api.givenBoard(
          TileVisualMother.smallBoard,
          cells: {'0,0': stack},
        );

        // Assert
        api.thenStackIsDrawnBottomUpWithSides(stack.stack);
      },
    );

    testWidgets(
      'should_keep_the_side_inside_the_cell_when_a_cell_holds_a_tile',
      (tester) async {
        // Arrange
        final api = HexBoardTestApi(tester);

        // Act
        await api.givenBoard(
          TileVisualMother.smallBoard,
          cells: {'0,0': TileVisualMother.cell()},
        );

        // Assert
        api.thenTileFitsInsideItsCell(TileVisualMother.red);
      },
    );

    testWidgets(
      'should_cover_the_whole_cell_with_the_bottom_chip_when_a_cell_holds_a_sort_stack',
      (tester) async {
        // Arrange
        final api = HexBoardTestApi(tester);
        final stack = TileVisualMother.sortStack();

        // Act
        await api.givenBoard(
          TileVisualMother.smallBoard,
          cells: {'0,0': stack},
        );

        // Assert
        api.thenBottomChipCoversItsCell(stack.stack.first);
      },
    );

    testWidgets(
      'should_raise_every_chip_by_the_same_step_when_a_cell_holds_a_full_stack',
      (tester) async {
        // Arrange
        final api = HexBoardTestApi(tester);
        final stack = TileVisualMother.fullSortStack();

        // Act
        await api.givenBoard(
          TileVisualMother.smallBoard,
          cells: {'0,0': stack},
        );

        // Assert
        // One cell, plus nine steps of 0.18 radius (0.09 cell) each.
        api.thenStackIsCellsTall(stack.stack, 1.81);
      },
    );

    testWidgets(
      'should_keep_the_board_in_place_when_a_top_row_stack_grows_on_a_board_with_stack_room',
      (tester) async {
        // Arrange
        final api = await HexBoardTestApi(tester)
            .givenBoard(TileVisualMother.smallBoard, stackRoom: 10);
        final before = api.firstCellBounds;

        // Act
        await api.givenBoard(
          TileVisualMother.smallBoard,
          cells: {'0,-1': TileVisualMother.fullSortStack()},
          stackRoom: 10,
        );

        // Assert
        api.thenFirstCellIsStillAt(before);
      },
    );

    testWidgets(
      'should_keep_a_mixed_stack_above_ten_chips_inside_the_board_box_when_stack_room_is_ten',
      (tester) async {
        // Arrange
        final api = HexBoardTestApi(tester);
        final tallStack = TileVisualMother.tallMixedSortStack();

        // Act
        await api.givenBoard(
          TileVisualMother.smallBoard,
          cells: {'0,-1': tallStack},
          stackRoom: 10,
        );

        // Assert
        api.thenStackStaysInsideBoardBox(tallStack.stack);
      },
    );

    testWidgets('should_locate_a_cell_on_screen_when_the_board_is_laid_out', (
      tester,
    ) async {
      // Arrange
      final api = await HexBoardTestApi(tester)
          .givenBoard(TileVisualMother.smallBoard);

      // Assert
      api
        ..thenCellIsLocatedAtBoardCenter('0,0')
        ..thenCellIsNotLocated('5,5');
    });

    testWidgets(
      'should_report_the_tapped_cell_when_the_board_draws_tile_sides',
      (tester) async {
        // Arrange
        final api = await HexBoardTestApi(tester).givenBoard(
          TileVisualMother.smallBoard,
          cells: {'0,0': TileVisualMother.cell()},
          tappable: true,
        );

        // Act
        await api.whenBoardCenterIsTapped();

        // Assert
        api.thenTappedCellsAre(['0,0']);
      },
    );
  });

  group('PiecePreview', () {
    testWidgets(
      'should_draw_each_cell_as_its_own_tile_when_a_fit_piece_has_several_cells',
      (tester) async {
        // Arrange
        final api = HexBoardTestApi(tester);

        // Act
        await api.givenTrayPiece(
          TileVisualMother.fitPiece,
          TileVisualMother.cell(),
        );

        // Assert
        api.thenPieceHasOneTilePerCell(
          TileVisualMother.red,
          TileVisualMother.fitPiece.length,
        );
      },
    );

    testWidgets(
      'should_draw_the_stack_as_a_tower_when_a_sort_tray_piece_is_a_stack',
      (tester) async {
        // Arrange
        final api = HexBoardTestApi(tester);
        final stack = TileVisualMother.sortStack();

        // Act
        await api.givenTrayPiece(['0,0'], stack);

        // Assert
        api.thenStackIsDrawnBottomUpWithSides(stack.stack);
      },
    );
  });
}

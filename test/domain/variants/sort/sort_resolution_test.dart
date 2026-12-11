import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/cells/color.dart';
import 'package:hexablock_suite/domain/events/stack_completed.dart';
import 'package:hexablock_suite/domain/events/stack_transferred.dart';

import '../../../_support/apis/sort_resolution_test_api.dart';
import '../../../_support/mothers/sort_mother.dart';

void main() {
  group('SortResolution mixed-stack cap and cascade rules', () {
    test('should_complete_only_top_ten_and_keep_lower_layer_when_mixed_stack_receives_matching_top_color', () {
      // Given
      final api = SortResolutionTestApi().givenBoardAndTray(
        stacks: {
          SortMother.leftCell: [(Color.red, 1), (Color.blue, 9)],
        },
        playablePiece: [(Color.blue, 2)],
      );

      // When
      api.whenPlayableStackIsPlacedAt(SortMother.centerCell);

      // Then
      api
        ..thenGoalsDoneIs(1)
        ..thenCellHolds(SortMother.leftCell, [(Color.red, 1)])
        ..thenCellHolds(SortMother.centerCell, [(Color.blue, 1)])
        ..thenSortEventsMatch([
          const StackTransferred(
            from: SortMother.centerCell,
            to: SortMother.leftCell,
            color: Color.blue,
            amount: 1,
          ),
          const StackCompleted(color: Color.blue, at: SortMother.leftCell),
        ])
        ..thenBoardHasNoAdjacentMatchingTopColors();
    });

    test('should_cascade_exposed_lower_layer_into_matching_neighbor_when_top_ten_completes', () {
      // Given
      final api = SortResolutionTestApi().givenBoardAndTray(
        stacks: {
          SortMother.leftCell: [(Color.red, 1), (Color.blue, 9)],
          SortMother.topNeighborOfLeft: [(Color.red, 4)],
        },
        playablePiece: [(Color.blue, 1)],
      );

      // When
      api.whenPlayableStackIsPlacedAt(SortMother.centerCell);

      // Then
      api
        ..thenGoalsDoneIs(1)
        ..thenCellIsEmpty(SortMother.leftCell)
        ..thenCellIsEmpty(SortMother.centerCell)
        ..thenCellHolds(SortMother.topNeighborOfLeft, [(Color.red, 5)])
        ..thenSortEventsMatch([
          const StackTransferred(
            from: SortMother.centerCell,
            to: SortMother.leftCell,
            color: Color.blue,
            amount: 1,
          ),
          const StackCompleted(color: Color.blue, at: SortMother.leftCell),
          const StackTransferred(
            from: SortMother.leftCell,
            to: SortMother.topNeighborOfLeft,
            color: Color.red,
            amount: 1,
          ),
        ])
        ..thenBoardHasNoAdjacentMatchingTopColors();
    });

    test('should_transfer_bounded_amount_to_largest_neighbor_then_cascade_remainder_when_placed_between_three_stacks', () {
      // Given: A(9 red) - B(placed 5 red) - C(5 red)
      final api = SortResolutionTestApi().givenBoardAndTray(
        stacks: {
          SortMother.leftCell: [(Color.red, 9)],
          SortMother.rightCell: [(Color.red, 5)],
        },
        playablePiece: [(Color.red, 5)],
      );

      // When
      api.whenPlayableStackIsPlacedAt(SortMother.centerCell);

      // Then
      api
        ..thenGoalsDoneIs(1)
        ..thenCellIsEmpty(SortMother.leftCell)
        ..thenCellIsEmpty(SortMother.centerCell)
        ..thenCellHolds(SortMother.rightCell, [(Color.red, 9)])
        ..thenSortEventsMatch([
          const StackTransferred(
            from: SortMother.centerCell,
            to: SortMother.leftCell,
            color: Color.red,
            amount: 1,
          ),
          const StackCompleted(color: Color.red, at: SortMother.leftCell),
          const StackTransferred(
            from: SortMother.centerCell,
            to: SortMother.rightCell,
            color: Color.red,
            amount: 4,
          ),
        ])
        ..thenBoardHasNoAdjacentMatchingTopColors();
    });

    test('should_prioritize_largest_neighbor_regardless_of_board_order_when_placed_between_three_stacks', () {
      // Given: C(5 red) at left - B(placed 5 red) at center - A(9 red) at right
      final api = SortResolutionTestApi().givenBoardAndTray(
        stacks: {
          SortMother.leftCell: [(Color.red, 5)],
          SortMother.rightCell: [(Color.red, 9)],
        },
        playablePiece: [(Color.red, 5)],
      );

      // When
      api.whenPlayableStackIsPlacedAt(SortMother.centerCell);

      // Then
      api
        ..thenGoalsDoneIs(1)
        ..thenCellIsEmpty(SortMother.rightCell)
        ..thenCellIsEmpty(SortMother.centerCell)
        ..thenCellHolds(SortMother.leftCell, [(Color.red, 9)])
        ..thenSortEventsMatch([
          const StackTransferred(
            from: SortMother.centerCell,
            to: SortMother.rightCell,
            color: Color.red,
            amount: 1,
          ),
          const StackCompleted(color: Color.red, at: SortMother.rightCell),
          const StackTransferred(
            from: SortMother.centerCell,
            to: SortMother.leftCell,
            color: Color.red,
            amount: 4,
          ),
        ])
        ..thenBoardHasNoAdjacentMatchingTopColors();
    });

    test('should_continue_cascading_lower_layer_of_source_after_bounded_and_remainder_transfers', () {
      // Given: C(5 red) - B([green x2, red x5] placed) - A(9 red), D(4 green) next to B
      final api = SortResolutionTestApi().givenBoardAndTray(
        stacks: {
          SortMother.leftCell: [(Color.red, 5)],
          SortMother.rightCell: [(Color.red, 9)],
          SortMother.bottomNeighborOfCenter: [(Color.green, 4)],
        },
        playablePiece: [(Color.green, 2), (Color.red, 5)],
      );

      // When
      api.whenPlayableStackIsPlacedAt(SortMother.centerCell);

      // Then
      api
        ..thenGoalsDoneIs(1)
        ..thenCellIsEmpty(SortMother.rightCell)
        ..thenCellIsEmpty(SortMother.centerCell)
        ..thenCellHolds(SortMother.leftCell, [(Color.red, 9)])
        ..thenCellHolds(SortMother.bottomNeighborOfCenter, [(Color.green, 6)])
        ..thenSortEventsMatch([
          const StackTransferred(
            from: SortMother.centerCell,
            to: SortMother.rightCell,
            color: Color.red,
            amount: 1,
          ),
          const StackCompleted(color: Color.red, at: SortMother.rightCell),
          const StackTransferred(
            from: SortMother.centerCell,
            to: SortMother.leftCell,
            color: Color.red,
            amount: 4,
          ),
          const StackTransferred(
            from: SortMother.centerCell,
            to: SortMother.bottomNeighborOfCenter,
            color: Color.green,
            amount: 2,
          ),
        ])
        ..thenBoardHasNoAdjacentMatchingTopColors();
    });

    test('should_break_ties_deterministically_without_cycling_when_adjacent_stacks_have_equal_top_runs', () {
      // Given: three adjacent stacks with identical 3-red top runs
      SortResolutionTestApi runOnce() => SortResolutionTestApi()
          .givenBoardAndTray(
            stacks: {
              SortMother.leftCell: [(Color.red, 3)],
              SortMother.rightCell: [(Color.red, 3)],
            },
            playablePiece: [(Color.red, 3)],
          )
          .whenPlayableStackIsPlacedAt(SortMother.centerCell);

      // When
      final firstRun = runOnce();
      final secondRun = runOnce();

      // Then
      firstRun
        ..thenGoalsDoneIs(0)
        ..thenBoardHasNoAdjacentMatchingTopColors();
      final occupied = firstRun.occupiedStacks();
      expect(occupied, hasLength(1));
      expect(occupied.values.single, List.filled(9, Color.red));
      expect(secondRun.occupiedStacks(), occupied);
    });
  });
}

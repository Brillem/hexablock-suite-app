import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/cells/color.dart';
import 'package:hexablock_suite/domain/cells/stack.dart';

import '../../_support/mothers/sort_mother.dart';

void main() {
  group('Stack top-run capacity rules', () {
    test(
      'should_allow_more_than_ten_total_tiles_when_stack_has_mixed_colors',
      () {
        // Given / When
        final stack = SortMother.stackOf([
          (Color.red, 4),
          (Color.green, 4),
          (Color.blue, 5),
        ]);

        // Then
        expect(stack.length, 13);
        expect(stack.topRunLength, 5);
        expect(stack.isFull, isFalse);
      },
    );

    test('should_accept_tenth_consecutive_top_tile_when_mixed_stack_already_has_ten_total_tiles', () {
      // Given
      final stack = SortMother.stackOf([(Color.red, 1), (Color.blue, 9)]);

      // When
      stack.addColor(Color.blue);

      // Then
      expect(stack.length, 11);
      expect(stack.topRunLength, 10);
      expect(stack.isFull, isTrue);
    });

    test(
      'should_clone_mixed_stack_above_ten_total_tiles_without_sharing_state',
      () {
        // Given
        final original = SortMother.stackOf([(Color.red, 2), (Color.blue, 9)]);

        // When
        final copy = original.clone()..addColor(Color.blue);

        // Then
        expect(original.length, 11);
        expect(copy.length, 12);
        expect(copy.topRunLength, 10);
      },
    );

    test(
      'should_reject_stack_construction_when_consecutive_run_exceeds_capacity',
      () {
        // Given / When / Then
        expect(
          () => Stack(List.filled(Stack.capacity + 1, Color.blue)),
          throwsArgumentError,
        );
      },
    );

    test('should_remove_only_completed_top_run_and_preserve_lower_layers_when_top_run_is_full', () {
      // Given
      final stack = SortMother.stackOf([(Color.red, 1), (Color.blue, 10)]);

      // When
      final completedColor = stack.removeCompletedTopRun();

      // Then
      expect(completedColor, Color.blue);
      expect(stack.colors, [Color.red]);
      expect(stack.isEmpty, isFalse);
    });

    test(
      'should_empty_stack_when_removing_completed_run_with_no_lower_layers',
      () {
        // Given
        final stack = SortMother.stackOf([(Color.blue, 10)]);

        // When
        final completedColor = stack.removeCompletedTopRun();

        // Then
        expect(completedColor, Color.blue);
        expect(stack.isEmpty, isTrue);
      },
    );

    test(
      'should_reject_adding_same_color_when_top_run_already_reached_capacity',
      () {
        // Given
        final stack = SortMother.stackOf([(Color.red, 1), (Color.blue, 10)]);

        // When / Then
        expect(() => stack.addColor(Color.blue), throwsStateError);
      },
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/ui/board/hex_layout.dart';
import 'package:hexablock_suite/ui/tutorial/tutorial_targets.dart';

void main() {
  const board = ['0,0', '1,0', '0,1', '-1,1', '-1,0', '0,-1', '1,-1'];

  group('TutorialTargets.placement', () {
    test('should_pick_the_free_spot_nearest_the_center_when_a_piece_fits', () {
      // Act
      final cells = TutorialTargets.placement(
        positions: board,
        filled: const {},
        components: const ['0,0', '1,0'],
      );

      // Assert
      expect(cells, ['0,0', '1,0']);
    });

    test('should_skip_filled_cells_when_the_center_is_taken', () {
      // Act
      final cells = TutorialTargets.placement(
        positions: board,
        filled: const {'0,0'},
        components: const ['0,0'],
      );

      // Assert
      expect(cells, isNotNull);
      expect(cells!.single, isNot('0,0'));
    });

    test('should_return_null_when_the_piece_fits_nowhere', () {
      // Act
      final cells = TutorialTargets.placement(
        positions: const ['0,0'],
        filled: const {},
        components: const ['0,0', '1,0'],
      );

      // Assert
      expect(cells, isNull);
    });
  });

  group('TutorialTargets.lineFill', () {
    test('should_complete_the_line_closest_to_full_when_a_piece_can', () {
      // Act
      final fill = TutorialTargets.lineFill(
        positions: board,
        filled: const {'0,-1'},
        pieces: const [
          ['0,0', '0,1', '0,2'],
          ['0,0'],
        ],
      );

      // Assert: either cell next to 0,-1 completes a two-cell line.
      expect(fill, isNotNull);
      expect(fill!.piece, 1);
      expect(fill.cells.single, isIn(['1,-1', '-1,0']));
    });

    test('should_return_null_when_no_piece_fits', () {
      // Act
      final fill = TutorialTargets.lineFill(
        positions: const ['0,0'],
        filled: const {'0,0'},
        pieces: const [
          ['0,0'],
        ],
      );

      // Assert
      expect(fill, isNull);
    });
  });

  group('TutorialTargets.mergeSlide', () {
    test('should_slide_a_tile_onto_an_equal_one_when_they_line_up', () {
      // Act
      final slide = TutorialTargets.mergeSlide(
        positions: board,
        values: const {'0,0': 2, '1,0': 2, '-1,1': 4},
      );

      // Assert
      expect(slide, isNotNull);
      expect(slide!.merges, isTrue);
      expect({slide.from, slide.to}, {'0,0', '1,0'});
    });

    test('should_not_merge_through_a_different_tile', () {
      // Act
      final slide = TutorialTargets.mergeSlide(
        positions: const ['-1,0', '0,0', '1,0'],
        values: const {'-1,0': 2, '0,0': 4, '1,0': 2},
      );

      // Assert
      expect(slide?.merges ?? false, isFalse);
    });

    test('should_line_two_equal_tiles_up_when_none_can_merge_yet', () {
      // Act
      final slide = TutorialTargets.mergeSlide(
        positions: board,
        values: const {'-1,0': 2, '1,-1': 2},
      );

      // Assert
      expect(slide, isNotNull);
      expect(slide!.merges, isFalse);
      final values = {
        for (final entry in const {'-1,0': 2, '1,-1': 2}.entries)
          if (entry.key != slide.from) entry.key: entry.value,
        slide.to: 2,
      };
      expect(
        TutorialTargets.mergeSlide(positions: board, values: values)?.merges,
        isTrue,
      );
    });
  });

  group('TutorialTargets.fitSolution', () {
    const figure = ['0,0', '1,0', '0,1', '1,1'];

    test('should_cover_the_figure_with_every_piece_when_it_can', () {
      // Act
      final solution = TutorialTargets.fitSolution(
        positions: figure,
        filled: const {},
        pieces: const [
          (id: 1, components: ['0,0', '1,0']),
          (id: 2, components: ['0,0', '0,1']),
        ],
      );

      // Assert
      expect(solution, isNotNull);
      expect(solution!.map((p) => p.id), [1, 2]);
      expect(solution.expand((p) => p.cells).toSet(), figure.toSet());
      expect(solution.where((p) => p.rotation != 0), hasLength(1));
    });

    test('should_keep_the_preferred_rotation_when_it_still_solves', () {
      // Act
      final solution = TutorialTargets.fitSolution(
        positions: figure,
        filled: const {},
        pieces: const [
          (id: 1, components: ['0,0', '1,0']),
          (id: 2, components: ['0,0', '0,1']),
        ],
        preferred: const {1: 1},
      );

      // Assert
      expect(solution!.first.rotation, 1);
    });

    test('should_return_null_when_the_pieces_cannot_fill_it', () {
      // Act
      final solution = TutorialTargets.fitSolution(
        positions: figure,
        filled: const {},
        pieces: const [
          (id: 1, components: ['0,0', '1,0', '2,0']),
        ],
      );

      // Assert
      expect(solution, isNull);
    });
  });

  group('TutorialTargets.stackFill', () {
    test('should_place_the_piece_whose_top_matches_a_neighbor_beside_it', () {
      // Act
      final fill = TutorialTargets.stackFill(
        positions: board,
        stacks: const {
          '0,0': ['red', 'red', 'red'],
        },
        pieces: const [
          ['blue'],
          ['blue', 'red', 'red'],
        ],
      );

      // Assert
      expect(fill, isNotNull);
      expect(fill!.piece, 1);
      expect(HexLayout.distance(fill.cell, '0,0'), 1);
    });

    test('should_join_the_longest_run_when_several_stacks_match', () {
      // Act
      final fill = TutorialTargets.stackFill(
        positions: const ['-1,0', '0,0', '1,0', '2,0'],
        stacks: const {
          '-1,0': ['red'],
          '2,0': ['red', 'red', 'red', 'red'],
        },
        pieces: const [
          ['red'],
        ],
      );

      // Assert
      expect(fill!.cell, '1,0');
    });

    test('should_return_null_when_the_board_is_full', () {
      // Act
      final fill = TutorialTargets.stackFill(
        positions: const ['0,0'],
        stacks: const {
          '0,0': ['red'],
        },
        pieces: const [
          ['red'],
        ],
      );

      // Assert
      expect(fill, isNull);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock_suite/domain/variants/lines/lines_resolution.dart';

import '../../../_support/apis/lines_resolution_test_api.dart';

void main() {
  group('LinesResolution tray refill', () {
    test('should_redraw_the_tray_when_no_dealt_piece_fits_the_board', () {
      // Given
      final api = LinesResolutionTestApi()
          .givenBoardWithOnlyIsolatedHoles()
          .givenSourceDeals([
            [LinesShape.domino, LinesShape.domino, LinesShape.domino],
            [LinesShape.singleCell, LinesShape.singleCell, LinesShape.domino],
          ]);

      // When
      api.whenTheEmptyTrayIsRefilled();

      // Then
      api
        ..thenBatchesDrawnAre(2)
        ..thenTrayShapesAre([
          LinesShape.singleCell,
          LinesShape.singleCell,
          LinesShape.domino,
        ])
        ..thenEveryTrayPieceCanBePlayed()
        ..thenGameIsStillPlaying();
    });

    test(
      'should_redraw_the_tray_when_only_some_of_its_pieces_can_be_played',
      () {
        // Given
        final api = LinesResolutionTestApi()
            .givenBoardWithOnlyIsolatedHoles()
            .givenSourceDeals([
              [
                LinesShape.singleCell,
                LinesShape.straightTriomino,
                LinesShape.straightTriomino,
              ],
              [
                LinesShape.singleCell,
                LinesShape.singleCell,
                LinesShape.straightTriomino,
              ],
            ]);

        // When
        api.whenTheEmptyTrayIsRefilled();

        // Then
        api
          ..thenBatchesDrawnAre(2)
          ..thenTrayShapesAre([
            LinesShape.singleCell,
            LinesShape.singleCell,
            LinesShape.straightTriomino,
          ])
          ..thenEveryTrayPieceCanBePlayed();
      },
    );

    test('should_keep_the_first_tray_when_all_its_pieces_can_be_played', () {
      // Given
      final api = LinesResolutionTestApi()
          .givenBoardWithOnlyIsolatedHoles()
          .givenSourceDeals([
            [LinesShape.singleCell, LinesShape.domino, LinesShape.domino],
          ]);

      // When
      api.whenTheEmptyTrayIsRefilled();

      // Then
      api
        ..thenBatchesDrawnAre(1)
        ..thenTrayShapesAre([
          LinesShape.singleCell,
          LinesShape.domino,
          LinesShape.domino,
        ]);
    });

    test(
      'should_keep_the_most_playable_tray_when_no_draw_is_fully_playable',
      () {
        // Given
        final api = LinesResolutionTestApi()
            .givenBoardWithOnlyIsolatedHoles()
            .givenSourceDeals([
              [LinesShape.domino, LinesShape.domino, LinesShape.domino],
              [
                LinesShape.singleCell,
                LinesShape.straightTriomino,
                LinesShape.straightTriomino,
              ],
            ])
            .givenSourceThenRepeats([
              LinesShape.domino,
              LinesShape.domino,
              LinesShape.domino,
            ]);

        // When
        api.whenTheEmptyTrayIsRefilled();

        // Then
        api
          ..thenBatchesDrawnAre(LinesResolution.maxRefillDraws)
          ..thenTrayShapesAre([
            LinesShape.singleCell,
            LinesShape.straightTriomino,
            LinesShape.straightTriomino,
          ])
          ..thenGameIsStillPlaying();
      },
    );
  });
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'HexaBlock Suite';

  @override
  String get homeTitle => 'HexaBlock';

  @override
  String get homeSubtitle => 'SUITE - four puzzles, one hex grid';

  @override
  String get variantLinesDescription =>
      'Drop pieces and clear full lines. How long can you last?';

  @override
  String get variantMergeDescription =>
      'Slide one tile at a time and merge your way to 2048.';

  @override
  String get variantFitDescription =>
      'Rotate the pieces until they fill the figure exactly.';

  @override
  String get variantSortDescription =>
      'Stack matching colors to clear the goals.';

  @override
  String get languageTooltip => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get levelsLoadError => 'Could not load levels.';

  @override
  String get lockedLevel => 'Locked';

  @override
  String levelTitle(String game, int level) {
    return '$game · Level $level';
  }

  @override
  String get nextLevel => 'Next level';

  @override
  String get statScore => 'Score';

  @override
  String get statMoves => 'Moves';

  @override
  String get statMultiplier => 'Multiplier';

  @override
  String get statTime => 'Time';

  @override
  String get statPieces => 'Pieces';

  @override
  String get summaryScore => 'SCORE';

  @override
  String get summaryBest => 'BEST';

  @override
  String summaryMoves(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String get invalidMove => 'Invalid move';

  @override
  String bannerCombo(int count) {
    return 'COMBO ×$count';
  }

  @override
  String bannerStreak(int count) {
    return 'STREAK ×$count';
  }

  @override
  String get fitHint =>
      'Drag a piece onto the figure or tap to place · drag a placed piece to move it or tap it to lift it';

  @override
  String get statGoals => 'Goals';

  @override
  String get statTarget => 'Target';

  @override
  String get victoryYouWon => 'You won!';

  @override
  String get victoryAllGoals => 'All goals cleared!';

  @override
  String get victoryFigure => 'Figure complete!';

  @override
  String victoryReached(int target) {
    return 'You reached $target!';
  }

  @override
  String get defeatNoMoves => 'No more moves.';

  @override
  String get defeatBoardFull => 'The board is full.';

  @override
  String get defeatNoPieceFits => 'No piece fits on the board.';

  @override
  String get defeatNoTileMoves => 'No tile can move.';

  @override
  String get bannerWin => 'WIN';

  @override
  String get bannerBust => 'BUST';

  @override
  String get actionBack => 'Back';

  @override
  String get actionPlayAgain => 'Play again';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRestart => 'Restart';

  @override
  String get restartTitle => 'Restart?';

  @override
  String get restartMessage =>
      'Your current progress in this game will be lost.';

  @override
  String get tooltipUndo => 'Undo';

  @override
  String get tooltipRedo => 'Redo';

  @override
  String get tooltipMute => 'Mute';

  @override
  String get tooltipUnmute => 'Unmute';

  @override
  String loadGameError(String error) {
    return 'Could not start the game.\n$error';
  }

  @override
  String get tooltipRotateLeft => 'Rotate left';

  @override
  String get tooltipRotateRight => 'Rotate right';

  @override
  String get mergeHintSelect =>
      'Tap a tile, then pick a direction - or swipe it.';

  @override
  String get mergeHintMove => 'Move the selected tile';
}

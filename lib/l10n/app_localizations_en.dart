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
      'Slide one tile at a time and merge your way to 256, then keep going.';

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

  @override
  String get authAccountTooltip => 'Account';

  @override
  String get authGuestLabel => 'GUEST';

  @override
  String get authScreenTitle => 'Account';

  @override
  String get authSignInTab => 'SIGN IN';

  @override
  String get authRegisterTab => 'REGISTER';

  @override
  String get authUsernameLabel => 'USERNAME';

  @override
  String get authPasswordLabel => 'PASSWORD';

  @override
  String get authSignInAction => 'SIGN IN';

  @override
  String get authRegisterAction => 'CREATE ACCOUNT';

  @override
  String get authSignOutAction => 'SIGN OUT';

  @override
  String get authContinueAsGuest => 'CONTINUE AS GUEST';

  @override
  String get authConnectedStatus => 'CONNECTED';

  @override
  String authRoleLabel(String role) {
    return 'ROLE: $role';
  }

  @override
  String get authGuestHint =>
      'Play offline anytime, or sign in to sync progress and leaderboards.';

  @override
  String get authErrorInvalidCredentials => 'Wrong username or password.';

  @override
  String get authErrorUsernameTaken => 'That username is already taken.';

  @override
  String get authErrorValidation =>
      'Check your username and password and try again.';

  @override
  String get authErrorNetwork =>
      'Cannot reach the server. Check your connection.';

  @override
  String get authErrorUnauthorized =>
      'Your session expired. Please sign in again.';

  @override
  String get authErrorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get authSyncNowAction => 'SYNC NOW';

  @override
  String authSyncSuccess(int pushed, int pulled) {
    return 'Progress synced ($pushed sent, $pulled received).';
  }

  @override
  String get authSyncOffline => 'Offline mode: local progress will sync later.';

  @override
  String get tooltipRefreshLevels => 'Refresh levels';

  @override
  String get leaderboardTooltip => 'Leaderboard';

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String get leaderboardSignInRequired =>
      'Sign in to view the global leaderboard.';

  @override
  String get leaderboardSignInButton => 'SIGN IN';

  @override
  String get leaderboardRetry => 'RETRY';

  @override
  String get leaderboardEmpty => 'No scores recorded yet.';

  @override
  String leaderboardLevelLabel(int level) {
    return 'LEVEL $level';
  }

  @override
  String get leaderboardPrev => 'PREV';

  @override
  String get leaderboardNext => 'NEXT';

  @override
  String get leaderboardRefreshTooltip => 'Refresh leaderboard';

  @override
  String leaderboardPoints(int points) {
    return '$points PTS';
  }

  @override
  String leaderboardMoves(int moves) {
    return '$moves MOVES';
  }

  @override
  String get leaderboardErrorNetwork =>
      'Cannot reach the server. Check your connection.';

  @override
  String get leaderboardErrorNotFound => 'Level not found on server.';

  @override
  String get leaderboardErrorUnexpected => 'Could not load the leaderboard.';

  @override
  String get tooltipBack => 'Back';

  @override
  String get tooltipPause => 'Pause';

  @override
  String modeLevel(String mode, String level) {
    return '$mode · LEVEL $level';
  }

  @override
  String get statCombo => 'Combo';

  @override
  String get statGoal => 'Goal';

  @override
  String get statBestTile => 'Best tile';

  @override
  String get bannerLine => 'LINE!';

  @override
  String bannerLines(int count) {
    return '$count LINES!';
  }

  @override
  String get bannerCleared => 'CLEARED!';

  @override
  String mergeNextTile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'NEW TILE IN $count MOVES',
      one: 'NEW TILE IN 1 MOVE',
    );
    return '$_temp0';
  }

  @override
  String get pauseTitle => 'PAUSED';

  @override
  String pauseSubtitle(String mode, int score) {
    return '$mode · SCORE $score';
  }

  @override
  String get pauseResume => 'RESUME';

  @override
  String get pauseSound => 'SOUND';

  @override
  String get pauseSoundOn => 'ON';

  @override
  String get pauseSoundOff => 'OFF';

  @override
  String get pauseTutorial => 'TUTORIAL';

  @override
  String get tutorialSkip => 'SKIP TUTORIAL';

  @override
  String get tutorialDrag => 'DRAG';

  @override
  String get tutorialSwipe => 'SWIPE';

  @override
  String get tutorialRotate => 'ROTATE';

  @override
  String get pauseQuit => 'QUIT TO MENU';

  @override
  String get restartQuestion => 'RESTART?';

  @override
  String get restartLoseRun => 'You will lose this run.';

  @override
  String restartScoreSoFar(int score) {
    return 'Score so far: $score';
  }

  @override
  String get endWinTitle => 'WIN!';

  @override
  String get endBustTitle => 'BUST!';

  @override
  String get endNewBest => 'NEW BEST';

  @override
  String get endFinalScore => 'FINAL SCORE';

  @override
  String get endPreviousBest => 'PREVIOUS BEST';

  @override
  String get endReplay => 'REPLAY';

  @override
  String get endLevels => 'LEVELS';

  @override
  String get endHome => 'HOME';

  @override
  String endStars(int count) {
    return '$count of 3 stars';
  }

  @override
  String get homeMarqueeTitle => 'HEXA';

  @override
  String get homeMarqueeSubtitle => 'BLOCK SUITE';

  @override
  String get homeTaglineLines => 'Clear lines. Survive.';

  @override
  String get homeTaglineMerge => 'Slide. Merge. 256.';

  @override
  String get homeTaglineFit => 'Fill the figure.';

  @override
  String get homeTaglineSort => 'Stack the colors.';

  @override
  String get homeStatBest => 'BEST';

  @override
  String get homeStatStars => 'STARS';

  @override
  String get homeStatCleared => 'CLEARED';

  @override
  String get homeTotal => 'TOTAL';

  @override
  String get homeNewTag => 'NEW';

  @override
  String get languageMenuTitle => 'LANGUAGE';

  @override
  String get languageOptionDevice => 'DEVICE';

  @override
  String get languageOptionEnglish => 'ENGLISH';

  @override
  String get languageOptionSpanish => 'ESPAÑOL';

  @override
  String languageDeviceDetected(String language) {
    return '$language (auto)';
  }

  @override
  String get languageEnglishName => 'English';

  @override
  String get languageSpanishName => 'Spanish';

  @override
  String levelSelectCleared(int cleared, int total) {
    return '$cleared/$total CLEARED';
  }

  @override
  String levelPanelTitle(int level) {
    return 'LEVEL $level';
  }

  @override
  String get levelPanelBest => 'BEST';

  @override
  String get levelPanelPlay => 'PLAY';

  @override
  String get levelStatusNew => 'NEW';

  @override
  String levelSemanticsOpen(int level) {
    return 'Level $level';
  }

  @override
  String levelSemanticsLocked(int level) {
    return 'Level $level, locked';
  }

  @override
  String get backTooltip => 'Back';

  @override
  String get authStarsLabel => 'STARS';

  @override
  String get authRoleTitle => 'ROLE';

  @override
  String get authSyncIdle => 'Not synced in this session yet.';

  @override
  String get authOfflineHint =>
      'Play offline anytime. Sign in to sync your progress and join the leaderboard.';

  @override
  String get leaderboardLockedTitle => 'TOP PLAYERS';

  @override
  String get leaderboardLockedBody =>
      'Sign in to see the global rankings and your place.';

  @override
  String leaderboardYouLabel(String username) {
    return 'YOU · $username';
  }

  @override
  String get homeStatBestTile => 'BEST TILE';

  @override
  String get goalReachedTitle => 'GOAL REACHED!';

  @override
  String get goalReachedMessage =>
      'Keep merging: the run goes on until no tile can move.';

  @override
  String get goalKeepPlaying => 'KEEP PLAYING';
}

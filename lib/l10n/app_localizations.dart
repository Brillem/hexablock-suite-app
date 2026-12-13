import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'HexaBlock Suite'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'HexaBlock'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SUITE - four puzzles, one hex grid'**
  String get homeSubtitle;

  /// No description provided for @variantLinesDescription.
  ///
  /// In en, this message translates to:
  /// **'Drop pieces and clear full lines. How long can you last?'**
  String get variantLinesDescription;

  /// No description provided for @variantMergeDescription.
  ///
  /// In en, this message translates to:
  /// **'Slide one tile at a time and merge your way to 256, then keep going.'**
  String get variantMergeDescription;

  /// No description provided for @variantFitDescription.
  ///
  /// In en, this message translates to:
  /// **'Rotate the pieces until they fill the figure exactly.'**
  String get variantFitDescription;

  /// No description provided for @variantSortDescription.
  ///
  /// In en, this message translates to:
  /// **'Stack matching colors to clear the goals.'**
  String get variantSortDescription;

  /// No description provided for @languageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTooltip;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @levelsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load levels.'**
  String get levelsLoadError;

  /// No description provided for @lockedLevel.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get lockedLevel;

  /// No description provided for @levelTitle.
  ///
  /// In en, this message translates to:
  /// **'{game} · Level {level}'**
  String levelTitle(String game, int level);

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get nextLevel;

  /// No description provided for @statScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get statScore;

  /// No description provided for @statMoves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get statMoves;

  /// No description provided for @statMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Multiplier'**
  String get statMultiplier;

  /// No description provided for @statTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get statTime;

  /// No description provided for @statPieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get statPieces;

  /// No description provided for @summaryScore.
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get summaryScore;

  /// No description provided for @summaryBest.
  ///
  /// In en, this message translates to:
  /// **'BEST'**
  String get summaryBest;

  /// No description provided for @summaryMoves.
  ///
  /// In en, this message translates to:
  /// **'{moves, plural, =1{1 move} other{{moves} moves}}'**
  String summaryMoves(int moves);

  /// No description provided for @invalidMove.
  ///
  /// In en, this message translates to:
  /// **'Invalid move'**
  String get invalidMove;

  /// No description provided for @bannerCombo.
  ///
  /// In en, this message translates to:
  /// **'COMBO ×{count}'**
  String bannerCombo(int count);

  /// No description provided for @bannerStreak.
  ///
  /// In en, this message translates to:
  /// **'STREAK ×{count}'**
  String bannerStreak(int count);

  /// No description provided for @fitHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a piece onto the figure or tap to place · drag a placed piece to move it or tap it to lift it'**
  String get fitHint;

  /// No description provided for @statGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get statGoals;

  /// No description provided for @statTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get statTarget;

  /// No description provided for @victoryYouWon.
  ///
  /// In en, this message translates to:
  /// **'You won!'**
  String get victoryYouWon;

  /// No description provided for @victoryAllGoals.
  ///
  /// In en, this message translates to:
  /// **'All goals cleared!'**
  String get victoryAllGoals;

  /// No description provided for @victoryFigure.
  ///
  /// In en, this message translates to:
  /// **'Figure complete!'**
  String get victoryFigure;

  /// No description provided for @victoryReached.
  ///
  /// In en, this message translates to:
  /// **'You reached {target}!'**
  String victoryReached(int target);

  /// No description provided for @defeatNoMoves.
  ///
  /// In en, this message translates to:
  /// **'No more moves.'**
  String get defeatNoMoves;

  /// No description provided for @defeatBoardFull.
  ///
  /// In en, this message translates to:
  /// **'The board is full.'**
  String get defeatBoardFull;

  /// No description provided for @defeatNoPieceFits.
  ///
  /// In en, this message translates to:
  /// **'No piece fits on the board.'**
  String get defeatNoPieceFits;

  /// No description provided for @defeatNoTileMoves.
  ///
  /// In en, this message translates to:
  /// **'No tile can move.'**
  String get defeatNoTileMoves;

  /// No description provided for @bannerWin.
  ///
  /// In en, this message translates to:
  /// **'WIN'**
  String get bannerWin;

  /// No description provided for @bannerBust.
  ///
  /// In en, this message translates to:
  /// **'BUST'**
  String get bannerBust;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get actionPlayAgain;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get actionRestart;

  /// No description provided for @restartTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart?'**
  String get restartTitle;

  /// No description provided for @restartMessage.
  ///
  /// In en, this message translates to:
  /// **'Your current progress in this game will be lost.'**
  String get restartMessage;

  /// No description provided for @tooltipUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get tooltipUndo;

  /// No description provided for @tooltipRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get tooltipRedo;

  /// No description provided for @tooltipMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get tooltipMute;

  /// No description provided for @tooltipUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get tooltipUnmute;

  /// No description provided for @loadGameError.
  ///
  /// In en, this message translates to:
  /// **'Could not start the game.\n{error}'**
  String loadGameError(String error);

  /// No description provided for @tooltipRotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get tooltipRotateLeft;

  /// No description provided for @tooltipRotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get tooltipRotateRight;

  /// No description provided for @mergeHintSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap a tile, then pick a direction - or swipe it.'**
  String get mergeHintSelect;

  /// No description provided for @mergeHintMove.
  ///
  /// In en, this message translates to:
  /// **'Move the selected tile'**
  String get mergeHintMove;

  /// No description provided for @authAccountTooltip.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get authAccountTooltip;

  /// No description provided for @authGuestLabel.
  ///
  /// In en, this message translates to:
  /// **'GUEST'**
  String get authGuestLabel;

  /// No description provided for @authScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get authScreenTitle;

  /// No description provided for @authSignInTab.
  ///
  /// In en, this message translates to:
  /// **'SIGN IN'**
  String get authSignInTab;

  /// No description provided for @authRegisterTab.
  ///
  /// In en, this message translates to:
  /// **'REGISTER'**
  String get authRegisterTab;

  /// No description provided for @authUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'USERNAME'**
  String get authUsernameLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'PASSWORD'**
  String get authPasswordLabel;

  /// No description provided for @authSignInAction.
  ///
  /// In en, this message translates to:
  /// **'SIGN IN'**
  String get authSignInAction;

  /// No description provided for @authRegisterAction.
  ///
  /// In en, this message translates to:
  /// **'CREATE ACCOUNT'**
  String get authRegisterAction;

  /// No description provided for @authSignOutAction.
  ///
  /// In en, this message translates to:
  /// **'SIGN OUT'**
  String get authSignOutAction;

  /// No description provided for @authContinueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE AS GUEST'**
  String get authContinueAsGuest;

  /// No description provided for @authConnectedStatus.
  ///
  /// In en, this message translates to:
  /// **'CONNECTED'**
  String get authConnectedStatus;

  /// No description provided for @authRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'ROLE: {role}'**
  String authRoleLabel(String role);

  /// No description provided for @authGuestHint.
  ///
  /// In en, this message translates to:
  /// **'Play offline anytime, or sign in to sync progress and leaderboards.'**
  String get authGuestHint;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is already taken.'**
  String get authErrorUsernameTaken;

  /// No description provided for @authErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Check your username and password and try again.'**
  String get authErrorValidation;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get authErrorUnauthorized;

  /// No description provided for @authErrorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorUnexpected;

  /// No description provided for @authSyncNowAction.
  ///
  /// In en, this message translates to:
  /// **'SYNC NOW'**
  String get authSyncNowAction;

  /// No description provided for @authSyncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Progress synced ({pushed} sent, {pulled} received).'**
  String authSyncSuccess(int pushed, int pulled);

  /// No description provided for @authSyncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: local progress will sync later.'**
  String get authSyncOffline;

  /// No description provided for @tooltipRefreshLevels.
  ///
  /// In en, this message translates to:
  /// **'Refresh levels'**
  String get tooltipRefreshLevels;

  /// No description provided for @leaderboardTooltip.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTooltip;

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTitle;

  /// No description provided for @leaderboardSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view the global leaderboard.'**
  String get leaderboardSignInRequired;

  /// No description provided for @leaderboardSignInButton.
  ///
  /// In en, this message translates to:
  /// **'SIGN IN'**
  String get leaderboardSignInButton;

  /// No description provided for @leaderboardRetry.
  ///
  /// In en, this message translates to:
  /// **'RETRY'**
  String get leaderboardRetry;

  /// No description provided for @leaderboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scores recorded yet.'**
  String get leaderboardEmpty;

  /// No description provided for @leaderboardLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'LEVEL {level}'**
  String leaderboardLevelLabel(int level);

  /// No description provided for @leaderboardPrev.
  ///
  /// In en, this message translates to:
  /// **'PREV'**
  String get leaderboardPrev;

  /// No description provided for @leaderboardNext.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get leaderboardNext;

  /// No description provided for @leaderboardRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh leaderboard'**
  String get leaderboardRefreshTooltip;

  /// No description provided for @leaderboardPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} PTS'**
  String leaderboardPoints(int points);

  /// No description provided for @leaderboardMoves.
  ///
  /// In en, this message translates to:
  /// **'{moves} MOVES'**
  String leaderboardMoves(int moves);

  /// No description provided for @leaderboardErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection.'**
  String get leaderboardErrorNetwork;

  /// No description provided for @leaderboardErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Level not found on server.'**
  String get leaderboardErrorNotFound;

  /// No description provided for @leaderboardErrorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not load the leaderboard.'**
  String get leaderboardErrorUnexpected;

  /// No description provided for @tooltipBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tooltipBack;

  /// No description provided for @tooltipPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get tooltipPause;

  /// No description provided for @modeLevel.
  ///
  /// In en, this message translates to:
  /// **'{mode} · LEVEL {level}'**
  String modeLevel(String mode, String level);

  /// No description provided for @statCombo.
  ///
  /// In en, this message translates to:
  /// **'Combo'**
  String get statCombo;

  /// No description provided for @statGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get statGoal;

  /// No description provided for @statBestTile.
  ///
  /// In en, this message translates to:
  /// **'Best tile'**
  String get statBestTile;

  /// No description provided for @bannerLine.
  ///
  /// In en, this message translates to:
  /// **'LINE!'**
  String get bannerLine;

  /// No description provided for @bannerLines.
  ///
  /// In en, this message translates to:
  /// **'{count} LINES!'**
  String bannerLines(int count);

  /// No description provided for @bannerCleared.
  ///
  /// In en, this message translates to:
  /// **'CLEARED!'**
  String get bannerCleared;

  /// No description provided for @mergeNextTile.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{NEW TILE IN 1 MOVE} other{NEW TILE IN {count} MOVES}}'**
  String mergeNextTile(int count);

  /// No description provided for @pauseTitle.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get pauseTitle;

  /// No description provided for @pauseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{mode} · SCORE {score}'**
  String pauseSubtitle(String mode, int score);

  /// No description provided for @pauseResume.
  ///
  /// In en, this message translates to:
  /// **'RESUME'**
  String get pauseResume;

  /// No description provided for @pauseSound.
  ///
  /// In en, this message translates to:
  /// **'SOUND'**
  String get pauseSound;

  /// No description provided for @pauseSoundOn.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get pauseSoundOn;

  /// No description provided for @pauseSoundOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get pauseSoundOff;

  /// No description provided for @pauseTutorial.
  ///
  /// In en, this message translates to:
  /// **'TUTORIAL'**
  String get pauseTutorial;

  /// No description provided for @tutorialSkip.
  ///
  /// In en, this message translates to:
  /// **'SKIP TUTORIAL'**
  String get tutorialSkip;

  /// No description provided for @tutorialDrag.
  ///
  /// In en, this message translates to:
  /// **'DRAG'**
  String get tutorialDrag;

  /// No description provided for @tutorialSwipe.
  ///
  /// In en, this message translates to:
  /// **'SWIPE'**
  String get tutorialSwipe;

  /// No description provided for @tutorialRotate.
  ///
  /// In en, this message translates to:
  /// **'ROTATE'**
  String get tutorialRotate;

  /// No description provided for @pauseQuit.
  ///
  /// In en, this message translates to:
  /// **'QUIT TO MENU'**
  String get pauseQuit;

  /// No description provided for @restartQuestion.
  ///
  /// In en, this message translates to:
  /// **'RESTART?'**
  String get restartQuestion;

  /// No description provided for @restartLoseRun.
  ///
  /// In en, this message translates to:
  /// **'You will lose this run.'**
  String get restartLoseRun;

  /// No description provided for @restartScoreSoFar.
  ///
  /// In en, this message translates to:
  /// **'Score so far: {score}'**
  String restartScoreSoFar(int score);

  /// No description provided for @endWinTitle.
  ///
  /// In en, this message translates to:
  /// **'WIN!'**
  String get endWinTitle;

  /// No description provided for @endBustTitle.
  ///
  /// In en, this message translates to:
  /// **'BUST!'**
  String get endBustTitle;

  /// No description provided for @endNewBest.
  ///
  /// In en, this message translates to:
  /// **'NEW BEST'**
  String get endNewBest;

  /// No description provided for @endFinalScore.
  ///
  /// In en, this message translates to:
  /// **'FINAL SCORE'**
  String get endFinalScore;

  /// No description provided for @endPreviousBest.
  ///
  /// In en, this message translates to:
  /// **'PREVIOUS BEST'**
  String get endPreviousBest;

  /// No description provided for @endReplay.
  ///
  /// In en, this message translates to:
  /// **'REPLAY'**
  String get endReplay;

  /// No description provided for @endLevels.
  ///
  /// In en, this message translates to:
  /// **'LEVELS'**
  String get endLevels;

  /// No description provided for @endHome.
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get endHome;

  /// No description provided for @endStars.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3 stars'**
  String endStars(int count);

  /// No description provided for @homeMarqueeTitle.
  ///
  /// In en, this message translates to:
  /// **'HEXA'**
  String get homeMarqueeTitle;

  /// No description provided for @homeMarqueeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'BLOCK SUITE'**
  String get homeMarqueeSubtitle;

  /// No description provided for @homeTaglineLines.
  ///
  /// In en, this message translates to:
  /// **'Clear lines. Survive.'**
  String get homeTaglineLines;

  /// No description provided for @homeTaglineMerge.
  ///
  /// In en, this message translates to:
  /// **'Slide. Merge. 256.'**
  String get homeTaglineMerge;

  /// No description provided for @homeTaglineFit.
  ///
  /// In en, this message translates to:
  /// **'Fill the figure.'**
  String get homeTaglineFit;

  /// No description provided for @homeTaglineSort.
  ///
  /// In en, this message translates to:
  /// **'Stack the colors.'**
  String get homeTaglineSort;

  /// No description provided for @homeStatBest.
  ///
  /// In en, this message translates to:
  /// **'BEST'**
  String get homeStatBest;

  /// No description provided for @homeStatStars.
  ///
  /// In en, this message translates to:
  /// **'STARS'**
  String get homeStatStars;

  /// No description provided for @homeStatCleared.
  ///
  /// In en, this message translates to:
  /// **'CLEARED'**
  String get homeStatCleared;

  /// No description provided for @homeTotal.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get homeTotal;

  /// No description provided for @homeNewTag.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get homeNewTag;

  /// No description provided for @languageMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get languageMenuTitle;

  /// No description provided for @languageOptionDevice.
  ///
  /// In en, this message translates to:
  /// **'DEVICE'**
  String get languageOptionDevice;

  /// No description provided for @languageOptionEnglish.
  ///
  /// In en, this message translates to:
  /// **'ENGLISH'**
  String get languageOptionEnglish;

  /// No description provided for @languageOptionSpanish.
  ///
  /// In en, this message translates to:
  /// **'ESPAÑOL'**
  String get languageOptionSpanish;

  /// No description provided for @languageDeviceDetected.
  ///
  /// In en, this message translates to:
  /// **'{language} (auto)'**
  String languageDeviceDetected(String language);

  /// No description provided for @languageEnglishName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglishName;

  /// No description provided for @languageSpanishName.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanishName;

  /// No description provided for @levelSelectCleared.
  ///
  /// In en, this message translates to:
  /// **'{cleared}/{total} CLEARED'**
  String levelSelectCleared(int cleared, int total);

  /// No description provided for @levelPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'LEVEL {level}'**
  String levelPanelTitle(int level);

  /// No description provided for @levelPanelBest.
  ///
  /// In en, this message translates to:
  /// **'BEST'**
  String get levelPanelBest;

  /// No description provided for @levelPanelPlay.
  ///
  /// In en, this message translates to:
  /// **'PLAY'**
  String get levelPanelPlay;

  /// No description provided for @levelStatusNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get levelStatusNew;

  /// No description provided for @levelSemanticsOpen.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelSemanticsOpen(int level);

  /// No description provided for @levelSemanticsLocked.
  ///
  /// In en, this message translates to:
  /// **'Level {level}, locked'**
  String levelSemanticsLocked(int level);

  /// No description provided for @backTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backTooltip;

  /// No description provided for @authStarsLabel.
  ///
  /// In en, this message translates to:
  /// **'STARS'**
  String get authStarsLabel;

  /// No description provided for @authRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'ROLE'**
  String get authRoleTitle;

  /// No description provided for @authSyncIdle.
  ///
  /// In en, this message translates to:
  /// **'Not synced in this session yet.'**
  String get authSyncIdle;

  /// No description provided for @authOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Play offline anytime. Sign in to sync your progress and join the leaderboard.'**
  String get authOfflineHint;

  /// No description provided for @leaderboardLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'TOP PLAYERS'**
  String get leaderboardLockedTitle;

  /// No description provided for @leaderboardLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see the global rankings and your place.'**
  String get leaderboardLockedBody;

  /// No description provided for @leaderboardYouLabel.
  ///
  /// In en, this message translates to:
  /// **'YOU · {username}'**
  String leaderboardYouLabel(String username);

  /// No description provided for @homeStatBestTile.
  ///
  /// In en, this message translates to:
  /// **'BEST TILE'**
  String get homeStatBestTile;

  /// No description provided for @goalReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'GOAL REACHED!'**
  String get goalReachedTitle;

  /// No description provided for @goalReachedMessage.
  ///
  /// In en, this message translates to:
  /// **'Keep merging: the run goes on until no tile can move.'**
  String get goalReachedMessage;

  /// No description provided for @goalKeepPlaying.
  ///
  /// In en, this message translates to:
  /// **'KEEP PLAYING'**
  String get goalKeepPlaying;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

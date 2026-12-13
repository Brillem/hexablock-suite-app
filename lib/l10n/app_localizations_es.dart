// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'HexaBlock Suite';

  @override
  String get homeTitle => 'HexaBlock';

  @override
  String get homeSubtitle => 'SUITE - cuatro puzzles, una cuadrícula hexagonal';

  @override
  String get variantLinesDescription =>
      'Coloca piezas y completa líneas. ¿Cuánto puedes resistir?';

  @override
  String get variantMergeDescription =>
      'Desliza una ficha a la vez y fusiónalas hasta llegar a 256, y sigue más allá.';

  @override
  String get variantFitDescription =>
      'Gira las piezas hasta llenar la figura exactamente.';

  @override
  String get variantSortDescription =>
      'Apila colores iguales para cumplir los objetivos.';

  @override
  String get languageTooltip => 'Idioma';

  @override
  String get languageSystem => 'Idioma del dispositivo';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get levelsLoadError => 'No se pudieron cargar los niveles.';

  @override
  String get lockedLevel => 'Bloqueado';

  @override
  String levelTitle(String game, int level) {
    return '$game · Nivel $level';
  }

  @override
  String get nextLevel => 'Siguiente nivel';

  @override
  String get statScore => 'Puntos';

  @override
  String get statMoves => 'Movs.';

  @override
  String get statMultiplier => 'Multi.';

  @override
  String get statTime => 'Tiempo';

  @override
  String get statPieces => 'Piezas';

  @override
  String get summaryScore => 'PUNTOS';

  @override
  String get summaryBest => 'MEJOR';

  @override
  String summaryMoves(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves movimientos',
      one: '1 movimiento',
    );
    return '$_temp0';
  }

  @override
  String get invalidMove => 'Movimiento inválido';

  @override
  String bannerCombo(int count) {
    return 'COMBO ×$count';
  }

  @override
  String bannerStreak(int count) {
    return 'RACHA ×$count';
  }

  @override
  String get fitHint =>
      'Arrastra una pieza a la figura o toca para colocarla · arrastra una pieza colocada para moverla o tócala para levantarla';

  @override
  String get statGoals => 'Objet.';

  @override
  String get statTarget => 'Meta';

  @override
  String get victoryYouWon => '¡Ganaste!';

  @override
  String get victoryAllGoals => '¡Todos los objetivos cumplidos!';

  @override
  String get victoryFigure => '¡Figura completa!';

  @override
  String victoryReached(int target) {
    return '¡Llegaste a $target!';
  }

  @override
  String get defeatNoMoves => 'No quedan movimientos.';

  @override
  String get defeatBoardFull => 'El tablero está lleno.';

  @override
  String get defeatNoPieceFits => 'Ninguna pieza cabe en el tablero.';

  @override
  String get defeatNoTileMoves => 'Ninguna ficha se puede mover.';

  @override
  String get bannerWin => 'GANASTE';

  @override
  String get bannerBust => 'PERDISTE';

  @override
  String get actionBack => 'Volver';

  @override
  String get actionPlayAgain => 'Jugar de nuevo';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionRestart => 'Reiniciar';

  @override
  String get restartTitle => '¿Reiniciar?';

  @override
  String get restartMessage => 'Perderás el progreso actual de esta partida.';

  @override
  String get tooltipUndo => 'Deshacer';

  @override
  String get tooltipRedo => 'Rehacer';

  @override
  String get tooltipMute => 'Silenciar';

  @override
  String get tooltipUnmute => 'Activar sonido';

  @override
  String loadGameError(String error) {
    return 'No se pudo iniciar la partida.\n$error';
  }

  @override
  String get tooltipRotateLeft => 'Girar a la izquierda';

  @override
  String get tooltipRotateRight => 'Girar a la derecha';

  @override
  String get mergeHintSelect =>
      'Toca una ficha y elige una dirección, o deslízala.';

  @override
  String get mergeHintMove => 'Mueve la ficha seleccionada';

  @override
  String get authAccountTooltip => 'Cuenta';

  @override
  String get authGuestLabel => 'INVITADO';

  @override
  String get authScreenTitle => 'Cuenta';

  @override
  String get authSignInTab => 'ENTRAR';

  @override
  String get authRegisterTab => 'REGISTRO';

  @override
  String get authUsernameLabel => 'USUARIO';

  @override
  String get authPasswordLabel => 'CONTRASEÑA';

  @override
  String get authSignInAction => 'INICIAR SESIÓN';

  @override
  String get authRegisterAction => 'CREAR CUENTA';

  @override
  String get authSignOutAction => 'CERRAR SESIÓN';

  @override
  String get authContinueAsGuest => 'CONTINUAR COMO INVITADO';

  @override
  String get authConnectedStatus => 'CONECTADO';

  @override
  String authRoleLabel(String role) {
    return 'ROL: $role';
  }

  @override
  String get authGuestHint =>
      'Juega sin conexión cuando quieras o inicia sesión para sincronizar tu progreso y rankings.';

  @override
  String get authErrorInvalidCredentials => 'Usuario o contraseña incorrectos.';

  @override
  String get authErrorUsernameTaken => 'Ese nombre de usuario ya está en uso.';

  @override
  String get authErrorValidation =>
      'Revisa tu usuario y contraseña e inténtalo de nuevo.';

  @override
  String get authErrorNetwork =>
      'No se pudo conectar con el servidor. Revisa tu conexión.';

  @override
  String get authErrorUnauthorized =>
      'Tu sesión expiró. Vuelve a iniciar sesión.';

  @override
  String get authErrorUnexpected =>
      'Ocurrió un error inesperado. Inténtalo de nuevo.';

  @override
  String get authSyncNowAction => 'SINCRONIZAR';

  @override
  String authSyncSuccess(int pushed, int pulled) {
    return 'Progreso sincronizado ($pushed enviados, $pulled recibidos).';
  }

  @override
  String get authSyncOffline =>
      'Sin conexión: el progreso local se sincronizará luego.';

  @override
  String get tooltipRefreshLevels => 'Actualizar niveles';

  @override
  String get leaderboardTooltip => 'Ranking';

  @override
  String get leaderboardTitle => 'Ranking';

  @override
  String get leaderboardSignInRequired =>
      'Inicia sesión para ver el ranking global.';

  @override
  String get leaderboardSignInButton => 'INICIAR SESIÓN';

  @override
  String get leaderboardRetry => 'REINTENTAR';

  @override
  String get leaderboardEmpty => 'Aún no hay puntajes registrados.';

  @override
  String leaderboardLevelLabel(int level) {
    return 'NIVEL $level';
  }

  @override
  String get leaderboardPrev => 'ANT.';

  @override
  String get leaderboardNext => 'SIG.';

  @override
  String get leaderboardRefreshTooltip => 'Actualizar ranking';

  @override
  String leaderboardPoints(int points) {
    return '$points PTS';
  }

  @override
  String leaderboardMoves(int moves) {
    return '$moves MOVS';
  }

  @override
  String get leaderboardErrorNetwork =>
      'No se pudo conectar con el servidor. Revisa tu conexión.';

  @override
  String get leaderboardErrorNotFound => 'Nivel no encontrado en el servidor.';

  @override
  String get leaderboardErrorUnexpected => 'No se pudo cargar el ranking.';

  @override
  String get tooltipBack => 'Volver';

  @override
  String get tooltipPause => 'Pausa';

  @override
  String modeLevel(String mode, String level) {
    return '$mode · NIVEL $level';
  }

  @override
  String get statCombo => 'Combo';

  @override
  String get statGoal => 'Meta';

  @override
  String get statBestTile => 'Mejor ficha';

  @override
  String get bannerLine => '¡LÍNEA!';

  @override
  String bannerLines(int count) {
    return '¡$count LÍNEAS!';
  }

  @override
  String get bannerCleared => '¡LIMPIO!';

  @override
  String mergeNextTile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'FICHA NUEVA EN $count JUGADAS',
      one: 'FICHA NUEVA EN 1 JUGADA',
    );
    return '$_temp0';
  }

  @override
  String get pauseTitle => 'PAUSA';

  @override
  String pauseSubtitle(String mode, int score) {
    return '$mode · PUNTOS $score';
  }

  @override
  String get pauseResume => 'SEGUIR';

  @override
  String get pauseSound => 'SONIDO';

  @override
  String get pauseSoundOn => 'SÍ';

  @override
  String get pauseSoundOff => 'NO';

  @override
  String get pauseTutorial => 'TUTORIAL';

  @override
  String get tutorialSkip => 'SALTAR TUTORIAL';

  @override
  String get tutorialDrag => 'ARRASTRA';

  @override
  String get tutorialSwipe => 'DESLIZA';

  @override
  String get tutorialRotate => 'GIRA';

  @override
  String get pauseQuit => 'SALIR AL MENÚ';

  @override
  String get restartQuestion => '¿REINICIAR?';

  @override
  String get restartLoseRun => 'Perderás esta partida.';

  @override
  String restartScoreSoFar(int score) {
    return 'Puntos hasta ahora: $score';
  }

  @override
  String get endWinTitle => '¡GANASTE!';

  @override
  String get endBustTitle => '¡PERDISTE!';

  @override
  String get endNewBest => 'NUEVO RÉCORD';

  @override
  String get endFinalScore => 'PUNTOS FINALES';

  @override
  String get endPreviousBest => 'RÉCORD ANTERIOR';

  @override
  String get endReplay => 'REPETIR';

  @override
  String get endLevels => 'NIVELES';

  @override
  String get endHome => 'INICIO';

  @override
  String endStars(int count) {
    return '$count de 3 estrellas';
  }

  @override
  String get homeMarqueeTitle => 'HEXA';

  @override
  String get homeMarqueeSubtitle => 'BLOCK SUITE';

  @override
  String get homeTaglineLines => 'Limpia líneas. Resiste.';

  @override
  String get homeTaglineMerge => 'Desliza. Fusiona. 256.';

  @override
  String get homeTaglineFit => 'Llena la figura.';

  @override
  String get homeTaglineSort => 'Apila los colores.';

  @override
  String get homeStatBest => 'RÉCORD';

  @override
  String get homeStatStars => 'ESTRELLAS';

  @override
  String get homeStatCleared => 'SUPERADOS';

  @override
  String get homeTotal => 'TOTAL';

  @override
  String get homeNewTag => 'NUEVO';

  @override
  String get languageMenuTitle => 'IDIOMA';

  @override
  String get languageOptionDevice => 'DISPOSITIVO';

  @override
  String get languageOptionEnglish => 'ENGLISH';

  @override
  String get languageOptionSpanish => 'ESPAÑOL';

  @override
  String languageDeviceDetected(String language) {
    return '$language (auto)';
  }

  @override
  String get languageEnglishName => 'Inglés';

  @override
  String get languageSpanishName => 'Español';

  @override
  String levelSelectCleared(int cleared, int total) {
    return '$cleared/$total SUPERADOS';
  }

  @override
  String levelPanelTitle(int level) {
    return 'NIVEL $level';
  }

  @override
  String get levelPanelBest => 'RÉCORD';

  @override
  String get levelPanelPlay => 'JUGAR';

  @override
  String get levelStatusNew => 'NUEVO';

  @override
  String levelSemanticsOpen(int level) {
    return 'Nivel $level';
  }

  @override
  String levelSemanticsLocked(int level) {
    return 'Nivel $level, bloqueado';
  }

  @override
  String get backTooltip => 'Volver';

  @override
  String get authStarsLabel => 'ESTRELLAS';

  @override
  String get authRoleTitle => 'ROL';

  @override
  String get authSyncIdle => 'Aún no se sincronizó en esta sesión.';

  @override
  String get authOfflineHint =>
      'Juega sin conexión cuando quieras. Inicia sesión para sincronizar tu progreso y entrar al ranking.';

  @override
  String get leaderboardLockedTitle => 'MEJORES JUGADORES';

  @override
  String get leaderboardLockedBody =>
      'Inicia sesión para ver el ranking global y tu posición.';

  @override
  String leaderboardYouLabel(String username) {
    return 'TÚ · $username';
  }

  @override
  String get homeStatBestTile => 'MEJOR FICHA';

  @override
  String get goalReachedTitle => '¡META LOGRADA!';

  @override
  String get goalReachedMessage =>
      'Sigue fusionando: la partida continúa hasta que ninguna ficha se pueda mover.';

  @override
  String get goalKeepPlaying => 'SEGUIR JUGANDO';
}

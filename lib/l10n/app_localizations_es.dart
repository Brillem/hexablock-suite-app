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
      'Desliza una ficha a la vez y fusiónalas hasta llegar a 2048.';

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
}

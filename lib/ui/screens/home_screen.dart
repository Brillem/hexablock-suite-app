import 'package:flutter/material.dart';

import '../../domain/game/hexa_modes.dart';
import '../../l10n/app_localizations.dart';
import '../audio/sfx.dart';
import '../audio/sfx_scope.dart';
import '../auth/auth_scope.dart';
import '../home/chunky_figure.dart';
import '../home/game_card.dart';
import '../home/game_summary.dart';
import '../home/home_header.dart';
import '../home/marquee_header.dart';
import '../home/total_stars_strip.dart';
import '../navigation/app_route_observer.dart';
import '../suite_scope.dart';
import '../theme/retro_palette.dart';
import '../widgets/felt_background.dart';
import 'game_routes.dart';
import 'level_select_screen.dart';

/// The marquee, the four games with the player's progress and the star total.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  Map<HexaModes, GameSummary> _summaries = const {};
  int _request = 0;

  /// The score that fills a card's progress bar. These are display targets,
  /// not game rules: score modes have no natural maximum.
  static const _linesTarget = 2000;
  static const _mergeTarget = 20000;

  static const _games = [
    _Game(
      mode: HexaModes.hexaLine,
      name: 'LINES',
      color: RetroPalette.blue,
      figure: ChunkyFigure.block(
        cells: [(0, 0), (1, 0), (-1, 1), (0, 1), (1, 1)],
        color: Color(0xFF9CC3F5),
      ),
    ),
    _Game(
      mode: HexaModes.hexaMerge,
      name: 'MERGE',
      color: RetroPalette.red,
      figure: ChunkyFigure.block(
        cells: [(0, 0), (1, 0), (0, 1)],
        color: Color(0xFFF4A9AC),
      ),
    ),
    _Game(
      mode: HexaModes.hexaFit,
      name: 'FIT',
      color: RetroPalette.mint,
      figure: ChunkyFigure.block(
        cells: [(0, 0), (-1, 1), (0, 1), (-1, 2), (0, 2)],
        color: Color(0xFFB5EBCF),
      ),
    ),
    _Game(
      mode: HexaModes.hexaSort,
      name: 'SORT',
      color: RetroPalette.gold,
      figure: ChunkyFigure.stack(count: 4, color: Color(0xFFFBE1A6)),
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Signing in may pull progress, so an account change reloads the cards.
    AuthScope.maybeOf(context);
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
    _load();
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() => _load();

  Future<void> _load() async {
    final request = ++_request;
    final suite = SuiteScope.of(context);
    final summaries = <HexaModes, GameSummary>{};
    for (final game in _games) {
      final mode = game.mode;
      try {
        summaries[mode] = switch (mode) {
          HexaModes.hexaLine => ScoreSummary.from(
            await suite.loadProgress.execute(mode),
            target: _linesTarget,
          ),
          HexaModes.hexaMerge => ScoreSummary.from(
            await suite.loadProgress.execute(mode),
            target: _mergeTarget,
          ),
          _ => LevelsSummary.from(
            await suite.listLevels.execute(mode),
            rated: mode == HexaModes.hexaFit,
          ),
        };
      } on Exception catch (error) {
        // The card still opens its game; it just shows no stats.
        debugPrint('[home] ${mode.name} progress unavailable: $error');
      }
    }
    if (!mounted || request != _request) return;
    setState(() => _summaries = summaries);
  }

  void _open(_Game game) {
    SfxScope.of(context).play(Sfx.tap);
    final page = switch (game.mode) {
      HexaModes.hexaLine => GameRoutes.lines(),
      HexaModes.hexaMerge => GameRoutes.merge(),
      HexaModes.hexaFit => LevelSelectScreen(
        mode: game.mode,
        title: 'HEXA FIT',
        accent: game.color,
      ),
      HexaModes.hexaSort => LevelSelectScreen(
        mode: game.mode,
        title: 'HEXA SORT',
        accent: game.color,
      ),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Widget _card(AppLocalizations l10n, _Game game) => Expanded(
    child: GameCard(
      key: ValueKey('variant-${game.mode.name}'),
      title: game.name,
      tagline: switch (game.mode) {
        HexaModes.hexaLine => l10n.homeTaglineLines,
        HexaModes.hexaMerge => l10n.homeTaglineMerge,
        HexaModes.hexaFit => l10n.homeTaglineFit,
        HexaModes.hexaSort => l10n.homeTaglineSort,
      },
      color: game.color,
      figure: game.figure,
      summary: _summaries[game.mode],
      onTap: () => _open(game),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rated = _summaries.values.whereType<LevelsSummary>().where(
      (summary) => summary.rated,
    );
    return Scaffold(
      body: SizedBox.expand(
        child: FeltBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HomeHeader(),
                  const SizedBox(height: 16),
                  const MarqueeHeader(),
                  const SizedBox(height: 20),
                  for (var row = 0; row < _games.length; row += 2) ...[
                    if (row > 0) const SizedBox(height: 14),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _card(l10n, _games[row]),
                          const SizedBox(width: 14),
                          _card(l10n, _games[row + 1]),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Center(
                    child: TotalStarsStrip(
                      stars: rated.fold(0, (sum, s) => sum + s.stars),
                      max: rated.fold(0, (sum, s) => sum + s.maxStars),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _Game {
  const _Game({
    required this.mode,
    required this.name,
    required this.color,
    required this.figure,
  });

  final HexaModes mode;
  final String name;
  final Color color;
  final Widget figure;
}

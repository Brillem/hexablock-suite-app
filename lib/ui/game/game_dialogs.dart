import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/retro_palette.dart';
import '../widgets/pixel_icon.dart';
import 'game_glyphs.dart';

/// What the player picked in the pause menu.
enum PauseChoice { resume, restart, tutorial, quit }

/// The dimmed backdrop behind the game dialogs.
const gameDialogBarrier = Color(0xB305030A);

/// Shows [child] centered over the game, without Material dialog chrome.
Future<T?> showGameDialog<T>(
  BuildContext context, {
  required Widget Function(BuildContext dialogContext) builder,
  bool dismissible = false,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierColor: gameDialogBarrier,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      shape: const RoundedRectangleBorder(),
      child: builder(dialogContext),
    ),
  );
}

/// The purple dialog panel with a heavy hard shadow.
class GameDialogPanel extends StatelessWidget {
  const GameDialogPanel({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 18),
    this.gap = 12,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 334),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: RetroPalette.panel,
          border: Border.all(color: RetroPalette.outline, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0xB3000000), offset: Offset(6, 6)),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of square marquee lights alternating two colors.
class MarqueeLights extends StatelessWidget {
  const MarqueeLights({
    super.key,
    required this.first,
    required this.second,
    this.count = 12,
  });

  final Color first;
  final Color second;
  final int count;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            SizedBox.square(
              dimension: 8,
              child: ColoredBox(color: i.isOdd ? second : first),
            ),
          ],
        ],
      ),
    );
  }
}

/// A full-width pixel button with a colored hard shadow, like RESUME.
class WideButton extends StatelessWidget {
  const WideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = RetroPalette.gold,
    this.shadow = const Color(0xFF8A5A00),
    this.textColor = RetroPalette.outline,
    this.height = 56,
    this.fontSize = 13,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color shadow;
  final Color textColor;
  final double height;
  final double fontSize;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          height: height,
          margin: const EdgeInsets.only(right: 4, bottom: 4),
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: RetroPalette.outline, width: 3),
            boxShadow: [BoxShadow(color: shadow, offset: const Offset(4, 4))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: textColor, size: 18),
                  child: icon!,
                ),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: RetroPalette.fontFamily,
                      fontSize: fontSize,
                      color: textColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A dark secondary button, used in pairs such as REPLAY / LEVELS.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => WideButton(
    label: label,
    onPressed: onPressed,
    color: RetroPalette.background,
    shadow: RetroPalette.shadow,
    textColor: RetroPalette.cream,
    height: 48,
    fontSize: 10,
  );
}

/// One row of the pause menu: an icon, a label and an optional trailing part.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.trailing,
    this.danger = false,
    this.selected,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final Widget? trailing;
  final bool danger;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final iconColor = danger ? RetroPalette.red : RetroPalette.gold;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      toggled: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Opacity(
          opacity: onPressed == null ? 0.45 : 1,
          child: Container(
            height: 52,
            margin: const EdgeInsets.only(right: 3, bottom: 3),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: RetroPalette.background,
              border: Border.all(
                color: danger ? RetroPalette.red : RetroPalette.outline,
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(color: RetroPalette.shadow, offset: Offset(3, 3)),
              ],
            ),
            child: Row(
              children: [
                IconTheme.merge(
                  data: IconThemeData(color: iconColor, size: 18),
                  child: icon,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontFamily: RetroPalette.fontFamily,
                        fontSize: 11,
                        color: danger
                            ? const Color(0xFFF4A9AC)
                            : RetroPalette.cream,
                      ),
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The pixel ON/OFF switch of the SOUND row.
class _SoundSwitch extends StatelessWidget {
  const _SoundSwitch({required this.on, required this.label});

  final bool on;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 62,
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 1),
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: on ? RetroPalette.mint : RetroPalette.panelLight,
            border: Border.all(color: RetroPalette.outline, width: 3),
          ),
          child: Container(
            width: 20,
            height: 14,
            decoration: BoxDecoration(
              color: RetroPalette.cream,
              border: Border.all(color: RetroPalette.outline, width: 2),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 28,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 8,
              color: on ? RetroPalette.mint : RetroPalette.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// The PAUSED panel: resume, restart, sound, tutorial and quit.
class PauseMenu extends StatelessWidget {
  const PauseMenu({
    super.key,
    required this.modeName,
    required this.score,
    required this.muted,
    required this.onToggleSound,
    required this.onChoice,
    this.hasTutorial = false,
  });

  final String modeName;
  final int score;

  /// Whether the game has a tutorial; TUTORIAL is disabled otherwise.
  final bool hasTutorial;

  /// Whether sound is off; the switch follows it while the menu is open.
  final ValueListenable<bool> muted;
  final VoidCallback onToggleSound;
  final ValueChanged<PauseChoice> onChoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameDialogPanel(
      key: const ValueKey('pause-menu'),
      children: [
        const MarqueeLights(first: RetroPalette.red, second: RetroPalette.gold),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: const BoxDecoration(
            color: RetroPalette.background,
            border: Border(
              top: BorderSide(color: RetroPalette.blue, width: 8),
              left: BorderSide(color: RetroPalette.outline, width: 3),
              right: BorderSide(color: RetroPalette.outline, width: 3),
              bottom: BorderSide(color: RetroPalette.outline, width: 3),
            ),
          ),
          child: Column(
            children: [
              Text(
                l10n.pauseTitle,
                style: const TextStyle(
                  fontFamily: RetroPalette.fontFamily,
                  fontSize: 22,
                  color: RetroPalette.gold,
                  shadows: [
                    Shadow(color: RetroPalette.outline, offset: Offset(3, 3)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.pauseSubtitle(modeName.toUpperCase(), score),
                  style: const TextStyle(
                    fontFamily: RetroPalette.fontFamily,
                    fontSize: 8,
                    color: RetroPalette.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
        WideButton(
          key: const ValueKey('pause-resume'),
          label: l10n.pauseResume,
          icon: const GameGlyphIcon(GameGlyph.play),
          onPressed: () => onChoice(PauseChoice.resume),
        ),
        _MenuRow(
          key: const ValueKey('pause-restart'),
          icon: const PixelIcon(Icons.refresh_rounded),
          label: l10n.actionRestart.toUpperCase(),
          onPressed: () => onChoice(PauseChoice.restart),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: muted,
          builder: (context, isMuted, _) => _MenuRow(
            key: const ValueKey('pause-sound'),
            icon: PixelIcon(
              isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            ),
            label: l10n.pauseSound,
            selected: !isMuted,
            onPressed: onToggleSound,
            trailing: _SoundSwitch(
              on: !isMuted,
              label: isMuted ? l10n.pauseSoundOff : l10n.pauseSoundOn,
            ),
          ),
        ),
        _MenuRow(
          key: const ValueKey('pause-tutorial'),
          icon: const GameGlyphIcon(GameGlyph.help),
          label: l10n.pauseTutorial,
          onPressed: hasTutorial ? () => onChoice(PauseChoice.tutorial) : null,
        ),
        _MenuRow(
          key: const ValueKey('pause-quit'),
          icon: const GameGlyphIcon(GameGlyph.quit),
          label: l10n.pauseQuit,
          danger: true,
          onPressed: () => onChoice(PauseChoice.quit),
        ),
      ],
    );
  }
}

/// Asks before throwing away a run: CANCEL goes back, RESTART confirms.
class RestartConfirm extends StatelessWidget {
  const RestartConfirm({
    super.key,
    required this.score,
    required this.onCancel,
    required this.onConfirm,
  });

  /// The score the player would lose.
  final int score;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const muted = TextStyle(
      fontFamily: RetroPalette.fontFamily,
      fontSize: 8,
      height: 1.8,
      color: RetroPalette.muted,
    );
    return GameDialogPanel(
      key: const ValueKey('restart-confirm'),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      gap: 14,
      children: [
        const Center(
          child: PixelIcon(
            Icons.refresh_rounded,
            size: 40,
            color: RetroPalette.gold,
          ),
        ),
        Center(
          child: Text(
            l10n.restartQuestion,
            style: const TextStyle(
              fontFamily: RetroPalette.fontFamily,
              fontSize: 18,
              color: RetroPalette.gold,
              shadows: [
                Shadow(color: RetroPalette.outline, offset: Offset(2, 2)),
              ],
            ),
          ),
        ),
        Text(
          '${l10n.restartLoseRun}\n${l10n.restartScoreSoFar(score)}',
          key: const ValueKey('restart-score'),
          textAlign: TextAlign.center,
          style: muted,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  key: const ValueKey('restart-cancel'),
                  label: l10n.actionCancel.toUpperCase(),
                  onPressed: onCancel,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: WideButton(
                  key: const ValueKey('restart-confirm-button'),
                  label: l10n.actionRestart.toUpperCase(),
                  onPressed: onConfirm,
                  color: RetroPalette.red,
                  shadow: const Color(0xFF7A1418),
                  textColor: RetroPalette.cream,
                  height: 52,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

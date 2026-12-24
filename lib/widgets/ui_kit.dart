import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'decorations.dart';

/// Composants visuels partagés par tous les modules.

/// En-tête d'un module : retour, titre, actions, branche de sakura à droite.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: topInset + 64,
      child: Stack(
        // La branche dépasse un peu sous l'en-tête, derrière les onglets.
        clipBehavior: Clip.none,
        children: [
          // Vagues collées en bas à droite de l'en-tête (elles se placent seules).
          const WaveCorner(
            width: 280,
            height: 50,
            opacity: 0.5,
            fill: AppColors.background,
          ),
          // Branche à 79 % de sa taille de référence (200 × 92). Elle part du
          // vrai bord haut de l'écran, derrière la barre d'état, comme au
          // lancement : sa coupe tombe sur le bord de l'écran.
          const Positioned(right: -6, top: 0, child: SakuraBranch(width: 158)),
          Positioned(
            left: 0,
            right: 0,
            top: topInset,
            height: 64,
            child: SafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  if (onBack != null)
                    IconButton(
                      tooltip: 'Accueil',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: onBack,
                    )
                  else
                    const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  const Spacer(),
                  // Fond blanc translucide : reste lisible devant la branche.
                  for (final action in actions)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: action,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paysage pâle collé en bas de la page, derrière son contenu et ses boutons.
/// Le corps de `MainShell` passe sous la barre du bas (`extendBody`) : le bas
/// du paysage est placé [sink] px sous le haut de cette barre. Décor pur.
class LandscapeBackdrop extends StatelessWidget {
  const LandscapeBackdrop({
    super.key,
    required this.landscape,
    required this.child,
    this.sink = 24,
    this.visible = true,
  });

  final Widget landscape;
  final Widget child;
  final double sink;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final barTop = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        if (visible)
          Positioned(
            left: 0,
            right: 0,
            bottom: max(0, barTop - sink),
            child: landscape,
          ),
        child,
      ],
    );
  }
}

/// Vagues seigaiha estompées dans un coin bas (droit par défaut).
/// À placer dans un Stack (renvoie un Positioned).
class WaveCorner extends StatelessWidget {
  const WaveCorner({
    super.key,
    required this.width,
    required this.height,
    this.left = false,
    this.opacity = 0.5,
    this.color = const Color(0xFF8CC6F0),
    this.fill = const Color(0xFFEDF5FD),
  });

  final double width;
  final double height;
  final bool left;
  final double opacity;

  /// Couleur des arcs et couleur de fond sous le motif.
  final Color color;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    // Fondu vertical en plus : évite un trait net en haut du motif.
    final waves = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.white],
        stops: [0.15, 0.6],
      ).createShader(rect),
      // Fondu circulaire depuis le coin, à l'échelle de la largeur du motif.
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => RadialGradient(
          center: Alignment.bottomRight,
          radius: width / height,
          colors: const [Colors.white, Colors.transparent],
          stops: const [0.25, 1],
        ).createShader(rect),
        child: _pattern(),
      ),
    );
    return Positioned(
      bottom: 0,
      left: left ? 0 : null,
      right: left ? null : 0,
      child: left ? Transform.flip(flipX: true, child: waves) : waves,
    );
  }

  Widget _pattern() {
    return Opacity(
      opacity: opacity,
      child: SeigaihaPattern(
        width: width,
        height: height,
        color: color,
        fill: fill,
        radius: height / 2.3,
      ),
    );
  }
}

/// Onglets en « pilule » givrée : vagues dans les coins, onglet actif en
/// dégradé bleu ciel.
class PillTabBar extends StatelessWidget {
  const PillTabBar({super.key, required this.labels, this.controller});

  final List<String> labels;
  final TabController? controller;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(30);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      decoration: BoxDecoration(
        gradient: AppColors.frostGradient,
        borderRadius: shape,
        boxShadow: AppColors.paperShadow,
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Stack(
          children: [
            const WaveCorner(width: 96, height: 34),
            if (labels.length > 2)
              const WaveCorner(width: 80, height: 28, left: true),
            Padding(
              padding: const EdgeInsets.all(4),
              child: TabBar(
                controller: controller,
                tabs: [
                  for (final label in labels) Tab(text: label, height: 42),
                ],
                indicator: BoxDecoration(
                  gradient: AppColors.pillGradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: AppColors.tabShadow,
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.navy,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
                splashBorderRadius: BorderRadius.circular(26),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton d'action en pilule givrée bleu clair (Voir la réponse, Suivant) :
/// texte navy, icône optionnelle à droite, vagues en bas à droite.
/// Estompé quand `onPressed` est null.
class FrostButton extends StatelessWidget {
  const FrostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final shape = BorderRadius.circular(30);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1 : 0.5,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF1F8FF), Color(0xFFD7EAFB)],
          ),
          borderRadius: shape,
          boxShadow: enabled
              ? AppColors.paperShadow
              : const [
                  BoxShadow(
                    color: Color(0x291E3F73),
                    offset: Offset(0, 1),
                    blurRadius: 3,
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: shape,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const WaveCorner(width: 120, height: 44, opacity: 0.7),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: shape,
                  onTap: onPressed,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (icon != null) ...[
                        const SizedBox(width: 8),
                        Icon(icon, color: AppColors.navy, size: 22),
                      ],
                    ],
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

/// Carte blanche arrondie à ombre douce.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.gradient,
    this.radius = 20,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Gradient? gradient;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: shape,
        boxShadow: AppColors.paperShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: shape,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Carte de liste givrée avec vagues en bas à droite. En mode
/// [highlighted] (élément déplié), elle passe en rose avec une branche de
/// sakura en haut à droite.
class WaveCard extends StatelessWidget {
  const WaveCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.highlighted = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(20);
    final (top, bottom, waves) = highlighted
        ? (
            const Color(0xFFFFF6F9),
            const Color(0xFFFCE4EC),
            const Color(0xFFF0A9BC),
          )
        : (Colors.white, const Color(0xFFEDF4FC), const Color(0xFF8CC6F0));
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
        borderRadius: shape,
        boxShadow: AppColors.paperShadow,
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Stack(
          children: [
            WaveCorner(
              width: 170,
              height: 46,
              opacity: highlighted ? 0.85 : 0.7,
              color: waves,
              fill: bottom,
            ),
            if (highlighted)
              const Positioned(
                right: -4,
                top: 0,
                child: SakuraBranch(width: 90),
              ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: shape,
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Boutons Raté (rouge) / Réussi (vert).
class ResultButtons extends StatelessWidget {
  const ResultButtons({
    super.key,
    required this.onFail,
    required this.onSuccess,
  });

  final VoidCallback onFail;
  final VoidCallback onSuccess;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ResultButton(
            label: 'Raté',
            icon: Icons.close_rounded,
            color: AppColors.error,
            background: AppColors.errorSoft,
            wavesLeft: true,
            onTap: onFail,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ResultButton(
            label: 'Réussi',
            icon: Icons.check_rounded,
            color: AppColors.success,
            background: AppColors.successSoft,
            onTap: onSuccess,
          ),
        ),
      ],
    );
  }
}

/// Pilule givrée teintée (même forme que [FrostButton]) : pastille + libellé,
/// vagues colorées dans le coin extérieur.
class _ResultButton extends StatelessWidget {
  const _ResultButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
    this.wavesLeft = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;
  final bool wavesLeft;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(30);
    return Container(
      height: 58,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, background],
        ),
        borderRadius: shape,
        boxShadow: AppColors.paperShadow,
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Stack(
          fit: StackFit.expand,
          children: [
            WaveCorner(
              width: 100,
              height: 40,
              left: wavesLeft,
              opacity: 0.3,
              color: color,
              fill: background,
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: shape,
                onTap: onTap,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _StatusDot(icon: icon, color: color),
                    const SizedBox(width: 10),
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton rond « Écouter ».
class SpeakButton extends StatelessWidget {
  const SpeakButton({
    super.key,
    required this.onPressed,
    this.size = 40,
    this.background = AppColors.primarySoft,
    this.foreground = AppColors.primary,
  });

  final VoidCallback onPressed;
  final double size;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: AppColors.paperShadowLight,
      ),
      child: IconButton(
        tooltip: 'Écouter',
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
        ),
        iconSize: size * 0.5,
        onPressed: onPressed,
        icon: const Icon(Icons.volume_up_rounded),
      ),
    );
  }
}

/// Score (-5 à +5) en anneau : pourcentage de la série de réussites,
/// rouge avec « ! » quand l'élément est à revoir (score négatif).
class ScoreRing extends StatelessWidget {
  const ScoreRing({super.key, required this.score, this.size = 46});

  final int score;
  final double size;

  Color get _color => switch (score) {
    >= 4 => AppColors.success,
    >= 2 => const Color(0xFFEBA937),
    1 => AppColors.orange,
    0 => const Color(0xFFB4BFCD),
    _ => AppColors.error,
  };

  @override
  Widget build(BuildContext context) {
    return ProgressRing(
      value: score.abs() / 5,
      size: size,
      // 4 px dans la liste Phrases (46), 3 px dans la liste Lecture (36).
      strokeWidth: (size * 0.09).roundToDouble(),
      color: _color,
      // Disque blanc : les vagues de la carte ne passent pas dans le cercle.
      fill: Colors.white,
      bloom: score >= 5,
      child: score < 0
          ? Icon(Icons.priority_high, color: _color, size: size * 0.4)
          : Text(
              '${score * 20}%',
              style: TextStyle(
                fontSize: size * 0.24,
                fontWeight: FontWeight.w800,
                color: switch (score) {
                  0 => AppColors.muted,
                  // Arc orange, mais pourcentage foncé (lisible sur blanc).
                  < 4 => AppColors.familiarText,
                  _ => _color,
                },
              ),
            ),
    );
  }
}

/// Anneau de progression « papier » : piste gris-bleu, arc qui part du haut
/// dans le sens horaire (bouts arrondis), avec son ombre. Arc en [gradient]
/// fixe (il ne tourne pas avec l'arc) ou en [color]. Aucun arc à 0 ; à 100 %
/// avec [bloom], une fleur de cerisier est posée en haut à droite.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.size,
    required this.strokeWidth,
    this.color,
    this.gradient,
    this.raised = false,
    this.bloom = false,
    this.fill,
    this.child,
  }) : assert(color != null || gradient != null);

  final double value;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Gradient? gradient;

  /// Disque plein sous l'anneau (ex. blanc dans les listes, sur les vagues).
  final Color? fill;

  /// Piste en relief (anneaux de l'Accueil) : ombre portée + ombre intérieure.
  final bool raised;

  /// Fleur de cerisier quand l'anneau est complet.
  final bool bloom;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final flowerWidth = size * 0.41;
    final flowerScale = flowerWidth / 34;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        // La fleur dépasse un peu du cercle : pas de rognage.
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _ProgressRingPainter(
              value: value.clamp(0, 1),
              strokeWidth: strokeWidth,
              color: color,
              gradient: gradient,
              raised: raised,
              fill: fill,
            ),
          ),
          if (child != null) Center(child: child),
          if (bloom && value >= 1)
            // Fleur de rayon 17 % du diamètre, centrée à (86 %, 14 %) ; son
            // centre est à (17, 17) dans son dessin de 34 × 36.
            Positioned(
              left: size * 0.86 - 17 * flowerScale,
              top: size * 0.14 - 17 * flowerScale,
              child: SakuraBloom(width: flowerWidth),
            ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.value,
    required this.strokeWidth,
    required this.color,
    required this.gradient,
    required this.raised,
    required this.fill,
  });

  final double value;
  final double strokeWidth;
  final Color? color;
  final Gradient? gradient;
  final bool raised;
  final Color? fill;

  static const _track = Color(0xFFE8EEF5);

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final center = bounds.center;
    final radius = (size.shortestSide - strokeWidth) / 2;
    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(
        Rect.fromCircle(center: center, radius: radius + strokeWidth / 2),
      )
      ..addOval(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      );

    // Piste, en relief à l'Accueil : ombre 18 %, (0, 2), flou 5.
    if (raised) {
      canvas.drawPath(
        ring.shift(const Offset(0, 2)),
        Paint()
          ..color = const Color(0x2E1E3F73)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
    }
    final fill = this.fill;
    if (fill != null) {
      canvas.drawCircle(
        center,
        radius + strokeWidth / 2,
        Paint()..color = fill,
      );
    }
    canvas.drawPath(ring, Paint()..color = _track);
    if (raised) {
      // Légère ombre intérieure : le bord haut de la piste paraît creusé.
      canvas.save();
      canvas.clipPath(ring);
      canvas.drawPath(
        (Path()
              ..fillType = PathFillType.evenOdd
              ..addRect(bounds.inflate(strokeWidth))
              ..addPath(ring, Offset.zero))
            .shift(const Offset(0, 1)),
        Paint()
          ..color = const Color(0x1F1E3F73)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      );
      canvas.restore();
    }

    if (value <= 0) return;
    final arcRect = Rect.fromCircle(center: center, radius: radius);
    const start = -pi / 2;
    final sweep = 2 * pi * value;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Ombre de l'arc : 28 %, décalage (0, 1.2).
    canvas.save();
    canvas.translate(0, 1.2);
    canvas.drawArc(
      arcRect,
      start,
      sweep,
      false,
      Paint.from(stroke)
        ..color = const Color(0x471E3F73)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
    );
    canvas.restore();

    final gradient = this.gradient;
    if (gradient != null) {
      // Dégradé calé sur le carré, fixe quel que soit l'avancement.
      stroke.shader = gradient.createShader(bounds);
    } else {
      stroke.color = color!;
    }
    canvas.drawArc(arcRect, start, sweep, false, stroke);
  }

  @override
  bool shouldRepaint(_ProgressRingPainter old) =>
      old.value != value ||
      old.strokeWidth != strokeWidth ||
      old.color != color ||
      old.gradient != gradient ||
      old.raised != raised ||
      old.fill != fill;
}

enum ChoiceState { neutral, correct, wrong, dimmed }

/// Carte de réponse d'un QCM, colorée après la réponse.
/// Avec [leading] : deux colonnes (japonais à gauche | détail à droite)
/// séparées par un trait vertical ; sinon [child] est centré.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.state,
    required this.onTap,
    required this.child,
    this.leading,
  });

  final ChoiceState state;
  final VoidCallback onTap;
  final Widget child;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final background = switch (state) {
      ChoiceState.correct => AppColors.successSoft,
      ChoiceState.wrong => AppColors.errorSoft,
      _ => Colors.white,
    };
    final shape = BorderRadius.circular(18);
    final status = SizedBox(
      width: 30,
      child: switch (state) {
        ChoiceState.correct => const _StatusDot(
          icon: Icons.check_rounded,
          color: AppColors.success,
        ),
        ChoiceState.wrong => const _StatusDot(
          icon: Icons.close_rounded,
          color: AppColors.error,
        ),
        _ => null,
      },
    );
    final leading = this.leading;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: background,
          borderRadius: shape,
          boxShadow: AppColors.paperShadow,
        ),
        // Contour fin des réponses vertes / rouges, dessiné par-dessus :
        // il ne change ni la taille ni la position du contenu.
        foregroundDecoration: BoxDecoration(
          borderRadius: shape,
          border: switch (state) {
            ChoiceState.correct => Border.all(
              color: AppColors.successChoiceBorder,
            ),
            ChoiceState.wrong => Border.all(color: AppColors.errorChoiceBorder),
            _ => null,
          },
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: shape,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: leading == null
                  ? Row(
                      children: [
                        const SizedBox(width: 30),
                        Expanded(child: child),
                        status,
                      ],
                    )
                  : IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(flex: 5, child: Center(child: leading)),
                          const VerticalDivider(
                            width: 28,
                            thickness: 1,
                            indent: 4,
                            endIndent: 4,
                            color: AppColors.border,
                          ),
                          Expanded(
                            flex: 6,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: child,
                            ),
                          ),
                          status,
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: AppColors.paperShadowLight,
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}

/// Carte de question décorée : sakura en haut à gauche, vagues en bas à droite.
class PromptCard extends StatelessWidget {
  const PromptCard({
    super.key,
    required this.child,
    this.minHeight = 150,
    this.extraDecoration,
    this.extraRight = 8,
    this.extraBottom = 10,
    this.hangingDecoration,
  });

  final Widget child;
  final double minHeight;

  /// Décor supplémentaire en bas à droite (ex. torii, grue), devant les
  /// vagues, à [extraRight] / [extraBottom] du coin.
  final Widget? extraDecoration;
  final double extraRight;
  final double extraBottom;

  /// Décor suspendu au bord haut, à droite (ex. chōchin).
  final Widget? hangingDecoration;

  static const _padding = 20.0;
  static const _hangingRight = 18.0;

  /// Écart minimal entre le texte principal (`PromptText`) et l'objet.
  static const _decorationGap = 8.0;

  /// Largeur des objets décoratifs connus (0 pour un autre widget).
  static double _decorationWidth(Widget? decoration) => switch (decoration) {
    OrigamiCrane(:final width) => width,
    Torii(:final width) => width,
    Daruma(:final width) => width,
    Koi(:final width) => width,
    Chochin(:final width) => width,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    const top = Color(0xFFF7FAFE);
    const bottom = Color(0xFFE2EEFB);
    // Retrait du texte principal, des deux côtés pour qu'il reste centré :
    // il s'arrête à 8 px au moins de l'objet.
    final textInset = [
      0.0,
      if (extraDecoration != null)
        _decorationWidth(extraDecoration) +
            extraRight +
            _decorationGap -
            _padding,
      if (hangingDecoration != null)
        _decorationWidth(hangingDecoration) +
            _hangingRight +
            _decorationGap -
            _padding,
    ].reduce(max);
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.paperShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: FadedCorner(
                child: Opacity(
                  opacity: 0.45,
                  child: SeigaihaPattern(
                    width: 170,
                    height: 60,
                    fill: bottom,
                    radius: 13,
                  ),
                ),
              ),
            ),
            // Branche à 45 % de sa taille de référence, en miroir.
            const Positioned(
              left: -4,
              top: 0,
              child: SakuraBranch(width: 90, mirrored: true),
            ),
            if (extraDecoration != null)
              Positioned(
                right: extraRight,
                bottom: extraBottom,
                child: extraDecoration!,
              ),
            if (hangingDecoration != null)
              Positioned(
                right: _hangingRight,
                top: 0,
                child: hangingDecoration!,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(_padding, 34, _padding, 26),
              child: Center(
                child: _PromptTextInset(inset: textInset, child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Retrait du texte principal d'une `PromptCard`, lu par `PromptText`.
class _PromptTextInset extends InheritedWidget {
  const _PromptTextInset({required this.inset, required super.child});

  final double inset;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PromptTextInset>()?.inset ??
      0;

  @override
  bool updateShouldNotify(_PromptTextInset old) => old.inset != inset;
}

/// Texte principal d'une `PromptCard`, centré et jamais à moins de 8 px de
/// l'objet décoratif. Garde sa taille s'il tient sur une ligne ; sinon il
/// est réduit jusqu'à [minScale] de sa taille, puis passe sur plusieurs lignes
/// de largeur équilibrée (pas de mot seul sur la dernière ligne).
class PromptText extends StatelessWidget {
  const PromptText(
    this.text, {
    super.key,
    required this.style,
    this.minScale = 0.75,
  });

  final String text;
  final TextStyle style;
  final double minScale;

  /// Espace avant ? ! : ; » et après « : insécable, la ponctuation ne
  /// part jamais seule à la ligne (rendu identique).
  static final _frenchSpace = RegExp(r' (?=[?!:;»])|(?<=«) ');

  @override
  Widget build(BuildContext context) {
    final display = text.replaceAll(_frenchSpace, ' ');
    final base = DefaultTextStyle.of(context).style.merge(style);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    TextPainter measure(TextStyle style) => TextPainter(
      text: TextSpan(text: display, style: style),
      textAlign: TextAlign.center,
      textDirection: direction,
      textScaler: scaler,
    )..layout();

    double naturalWidth(TextStyle style) {
      final painter = measure(style);
      final width = painter.width;
      painter.dispose();
      return width;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _PromptTextInset.of(context)),
      child: LayoutBuilder(
        builder: (context, box) {
          final maxWidth = box.maxWidth;
          final minSize = base.fontSize! * minScale;
          // Réduit jusqu'à tenir sur une ligne (la largeur n'est pas tout à
          // fait proportionnelle à la taille : on remesure), sans passer
          // sous [minScale].
          var fitted = base;
          var oneLine = naturalWidth(base);
          for (var i = 0; i < 4 && oneLine > maxWidth; i++) {
            final size = fitted.fontSize!;
            final next = max(minSize, size * maxWidth / oneLine * 0.99);
            if (next >= size) break;
            fitted = fitted.copyWith(fontSize: next);
            oneLine = naturalWidth(fitted);
          }
          if (oneLine <= maxWidth) {
            return Text(display, textAlign: TextAlign.center, style: fitted);
          }

          // Variantes séparées par « / » : si chacune tient sur sa ligne,
          // on ne coupe qu'après les « / » (« Dormir / » « Se coucher »).
          var wrapped = display;
          final variants = display.split(' / ');
          if (variants.length > 1) {
            final kept = [
              for (final (i, v) in variants.indexed)
                '${v.replaceAll(' ', ' ')}'
                    '${i < variants.length - 1 ? ' /' : ''}',
            ];
            final fits = kept.every((v) {
              final painter = TextPainter(
                text: TextSpan(text: v, style: fitted),
                textDirection: direction,
                textScaler: scaler,
              )..layout();
              final ok = painter.width <= maxWidth;
              painter.dispose();
              return ok;
            });
            if (fits) wrapped = kept.join(' ');
          }

          int lineCount(double width) {
            final painter = TextPainter(
              text: TextSpan(text: wrapped, style: fitted),
              textAlign: TextAlign.center,
              textDirection: direction,
              textScaler: scaler,
            )..layout(maxWidth: width);
            final count = painter.computeLineMetrics().length;
            painter.dispose();
            return count;
          }

          // Plusieurs lignes : la largeur la plus étroite qui garde le même
          // nombre de lignes équilibre leur longueur.
          final lines = lineCount(maxWidth);
          var low = oneLine / lines;
          var high = maxWidth;
          for (var i = 0; i < 12 && high - low > 1; i++) {
            final mid = (low + high) / 2;
            if (lineCount(mid) <= lines) {
              high = mid;
            } else {
              low = mid;
            }
          }
          return SizedBox(
            width: min(maxWidth, high.ceilToDouble() + 1),
            child: Text(wrapped, textAlign: TextAlign.center, style: fitted),
          );
        },
      ),
    );
  }
}

/// Bloc « titre + texte » précédé d'une icône (Contexte, Où on le voit…).
class InfoBlock extends StatelessWidget {
  const InfoBlock({
    super.key,
    required this.icon,
    required this.title,
    this.text,
    this.child,
    this.trailing,
  }) : assert(text != null || child != null);

  final IconData icon;
  final String title;
  final String? text;

  /// Contenu riche, à la place de [text].
  final Widget? child;

  /// Petit objet décoratif à droite (ex. grue, éventail), centré
  /// verticalement, à 12 px du texte qui passe à la ligne avant lui.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    if (trailing != null) {
      return Row(
        children: [
          Expanded(child: _buildContent()),
          const SizedBox(width: 12),
          trailing,
        ],
      );
    }
    return _buildContent();
  }

  Widget _buildContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.navy),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 2),
              child ??
                  Text(
                    text!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.muted,
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Champ de recherche arrondi, avec un bouton optionnel à droite.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.trailing,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: AppColors.paperShadow,
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: AppColors.muted),
                  prefixIcon: const Icon(Icons.search, color: AppColors.navy),
                  suffixIcon: controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            controller.clear();
                            onChanged('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border.copyWith(
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  isDense: true,
                ),
              ),
            ),
          ),
          if (trailing != null) trailing! else const SizedBox(width: 8),
        ],
      ),
    );
  }
}

/// Titre de catégorie dans les listes.
class CategoryTitle extends StatelessWidget {
  const CategoryTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: AppColors.navy,
      ),
    );
  }
}

/// Correction d'un QCM : bandeau vert (correct) / rouge (raté) à vagues,
/// corps blanc. En cas d'erreur, « Réponse correcte : » précède [child].
class FeedbackBox extends StatelessWidget {
  const FeedbackBox({
    super.key,
    required this.correct,
    required this.child,
    this.headerTrailing,
    this.cornerDecoration,
  });

  final bool correct;
  final Widget child;
  final Widget? headerTrailing;

  /// Décor collé au coin bas-droit du corps, derrière le contenu
  /// (ex. `OmamoriCorner`) ; au contenu de lui laisser la place.
  final Widget? cornerDecoration;

  @override
  Widget build(BuildContext context) {
    final color = correct ? AppColors.success : AppColors.error;
    final soft = correct ? AppColors.successSoft : AppColors.errorSoft;
    final shape = BorderRadius.circular(18);
    final card = _buildCard(color, soft, shape);
    if (!correct) return card;
    // Pétales et fleurs au-dessus de la carte, qui en dépassent un peu :
    // pleine largeur d'écran, 16 px au-dessus du haut de la carte.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        Positioned(
          left: -16,
          right: -16,
          top: -16,
          child: LayoutBuilder(
            builder: (context, box) => PetalShower(width: box.maxWidth),
          ),
        ),
      ],
    );
  }

  /// Fin du bandeau : petit daruma penché après « Raté ! » (persévérance),
  /// puis l'étiquette de forme à droite. Le daruma disparaît si la place
  /// manque ; il ne change pas la hauteur du bandeau.
  Widget _buildHeaderEnd() {
    return LayoutBuilder(
      builder: (context, box) {
        final trailing = headerTrailing;
        return Row(
          children: [
            Expanded(
              child: correct
                  ? const SizedBox.shrink()
                  : LayoutBuilder(
                      builder: (context, slot) => slot.maxWidth < 12 + 36
                          ? const SizedBox.shrink()
                          : Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: SizedBox(
                                  width: 36,
                                  height: 22,
                                  child: OverflowBox(
                                    maxHeight: 35,
                                    child: Transform.rotate(
                                      angle: 10 * pi / 180,
                                      child: const Daruma(
                                        width: 36,
                                        height: 35,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              // L'étiquette garde sa largeur naturelle (ou se coupe si elle
              // dépasse) : c'est le daruma qui cède la place.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: max(0, box.maxWidth - 8)),
                child: trailing,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCard(Color color, Color soft, BorderRadius shape) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: shape,
        boxShadow: AppColors.paperShadow,
      ),
      // Contour fin par-dessus (bandeau compris), sans décaler le contenu ;
      // les pétales de « Correct ! » restent au-dessus.
      foregroundDecoration: BoxDecoration(
        borderRadius: shape,
        border: Border.all(
          color: correct
              ? AppColors.successCardBorder
              : AppColors.errorCardBorder,
        ),
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: soft,
              child: Stack(
                children: [
                  WaveCorner(
                    width: 150,
                    height: 44,
                    opacity: 0.3,
                    color: color,
                    fill: soft,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
                    child: Row(
                      children: [
                        Icon(
                          correct ? Icons.check_circle : Icons.cancel,
                          color: color,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          correct ? 'Correct !' : 'Raté !',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: color,
                            fontSize: 17,
                          ),
                        ),
                        Expanded(child: _buildHeaderEnd()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Stack(
              children: [
                if (cornerDecoration != null)
                  Positioned(right: 0, bottom: 0, child: cornerDecoration!),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!correct) ...[
                        const Text(
                          'Réponse correcte :',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      child,
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

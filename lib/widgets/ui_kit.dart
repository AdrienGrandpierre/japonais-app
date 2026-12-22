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
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 64,
        child: Stack(
          children: [
            const WaveCorner(
              width: 280,
              height: 50,
              opacity: 0.5,
              fill: AppColors.background,
            ),
            const Positioned(
              right: -6,
              top: 0,
              child: SakuraBranch(width: 170, height: 62),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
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
          ],
        ),
      ),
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
        border: Border.all(color: const Color(0xFFD5E6F7), width: 1.2),
        boxShadow: AppColors.glowShadow,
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
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1483CC).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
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
          border: Border.all(color: const Color(0xFFC9E0F6), width: 1.2),
          boxShadow: enabled ? AppColors.glowShadow : null,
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
    this.borderColor = AppColors.border,
    this.radius = 20,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Gradient? gradient;
  final Color borderColor;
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
        border: Border.all(color: borderColor),
        boxShadow: AppColors.softShadow,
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
    final (top, bottom, border, waves) = highlighted
        ? (
            const Color(0xFFFFF6F9),
            const Color(0xFFFCE4EC),
            const Color(0xFFF6CFDA),
            const Color(0xFFF0A9BC),
          )
        : (
            Colors.white,
            const Color(0xFFEDF4FC),
            AppColors.border,
            const Color(0xFF8CC6F0),
          );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
        borderRadius: shape,
        border: Border.all(color: border, width: 1.2),
        boxShadow: AppColors.softShadow,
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
                child: SakuraBranch(width: 120, height: 34),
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
        // Bordure très discrète, juste pour rester cohérent avec les cartes.
        border: Border.all(color: color.withValues(alpha: 0.12)),
        boxShadow: AppColors.softShadow,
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
    return SizedBox.square(
      dimension: size,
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
    final value = score.abs() / 5;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: value,
            strokeWidth: size * 0.09,
            strokeCap: StrokeCap.round,
            backgroundColor: const Color(0xFFE8EEF5),
            color: _color,
          ),
          Center(
            child: score < 0
                ? Icon(Icons.priority_high, color: _color, size: size * 0.4)
                : Text(
                    '${score * 20}%',
                    style: TextStyle(
                      fontSize: size * 0.24,
                      fontWeight: FontWeight.w800,
                      color: score == 0 ? AppColors.muted : _color,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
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
    final (background, border) = switch (state) {
      ChoiceState.correct => (
        AppColors.successSoft,
        AppColors.success.withValues(alpha: 0.35),
      ),
      ChoiceState.wrong => (
        AppColors.errorSoft,
        AppColors.error.withValues(alpha: 0.35),
      ),
      _ => (Colors.white, AppColors.border),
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
          border: Border.all(color: border),
          boxShadow: AppColors.softShadow,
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
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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
    this.hangingDecoration,
  });

  final Widget child;
  final double minHeight;

  /// Décor supplémentaire en bas à droite (ex. torii, grue).
  final Widget? extraDecoration;

  /// Décor suspendu au bord haut, à droite (ex. chōchin).
  final Widget? hangingDecoration;

  @override
  Widget build(BuildContext context) {
    const top = Color(0xFFF7FAFE);
    const bottom = Color(0xFFE2EEFB);
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.softShadow,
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
            const Positioned(
              left: -4,
              top: 0,
              child: SakuraBranch(width: 92, height: 48, mirrored: true),
            ),
            if (extraDecoration != null)
              Positioned(right: 14, bottom: 10, child: extraDecoration!),
            if (hangingDecoration != null)
              Positioned(right: 22, top: 0, child: hangingDecoration!),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 34, 20, 26),
              child: Center(child: child),
            ),
          ],
        ),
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
  }) : assert(text != null || child != null);

  final IconData icon;
  final String title;
  final String? text;

  /// Contenu riche, à la place de [text].
  final Widget? child;

  @override
  Widget build(BuildContext context) {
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
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
      child: Row(
        children: [
          Expanded(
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: shape,
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: AppColors.softShadow,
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
                        if (headerTrailing != null) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: headerTrailing,
                            ),
                          ),
                        ],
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

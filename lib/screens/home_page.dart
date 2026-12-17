import 'package:flutter/material.dart';

import '../enums/app_section.dart';
import '../models/phrase.dart';
import '../models/reading_word.dart';
import '../theme/app_theme.dart';
import '../widgets/decorations.dart';
import '../widgets/ui_kit.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.phrases,
    required this.performance,
    required this.readingWords,
    required this.readingPerformance,
    required this.onStartRevision,
    required this.onOpenSection,
  });

  final List<Phrase> phrases;
  final Map<String, int> performance;
  final List<ReadingWord> readingWords;
  final Map<String, int> readingPerformance;
  final VoidCallback onStartRevision;
  final ValueChanged<AppSection> onOpenSection;

  /// Sous-titre et couleurs de chaque raccourci « S'entraîner ».
  _TileStyle _sectionStyle(AppSection section) => switch (section) {
    AppSection.home => const _TileStyle(
      subtitle: '',
      top: Color(0xFFF1F7FF),
      bottom: Color(0xFFDCEAFD),
      border: Color(0xFFC5DBF6),
      waves: Color(0xFF8DBDF0),
    ),
    AppSection.phrases => const _TileStyle(
      subtitle: 'Quiz et liste',
      top: Color(0xFFFFF4F7),
      bottom: Color(0xFFFDE3EA),
      border: Color(0xFFF6CAD6),
      waves: Color(0xFFF2A3B7),
    ),
    AppSection.verbs => const _TileStyle(
      subtitle: 'Conjugaisons',
      subtitleColor: AppColors.primary,
      top: Color(0xFFF1F7FF),
      bottom: Color(0xFFDCEAFD),
      border: Color(0xFFC5DBF6),
      waves: Color(0xFF8DBDF0),
    ),
    AppSection.reading => const _TileStyle(
      subtitle: 'Mots et panneaux',
      top: Color(0xFFFFF8EE),
      bottom: Color(0xFFFDEBD3),
      border: Color(0xFFF5D7AC),
      waves: Color(0xFFEFC07C),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final phraseScores = [
      for (final phrase in phrases) performance[phrase.key] ?? 0,
    ];
    final readingScores = [
      for (final word in readingWords) readingPerformance[word.key] ?? 0,
    ];
    final toReview = phraseScores.where((s) => s <= -2).length;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const _HomeHeader(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ProgressCard(
                phraseScores: phraseScores,
                readingScores: readingScores,
              ),
              const SizedBox(height: 14),
              _RevisionCard(toReview: toReview, onTap: onStartRevision),
              const SizedBox(height: 22),
              const Text(
                "S'entraîner",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final (i, section)
                      in AppSection.values
                          .where((s) => s != AppSection.home)
                          .indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _ModuleTile(
                        section: section,
                        style: _sectionStyle(section),
                        onTap: () => onOpenSection(section),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bandeau : logo, salutation, Fuji, pagode et sakura.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      height: 200 + topInset,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD5E7FA), AppColors.background],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 30,
            top: topInset + 34,
            child: const FujiLandscape(width: 190, height: 110),
          ),
          Positioned(
            right: 8,
            top: topInset + 58,
            child: const Pagoda(width: 66, height: 104),
          ),
          Positioned(
            right: -6,
            top: topInset,
            child: const SakuraBranch(width: 150, height: 66),
          ),
          Positioned(
            left: 20,
            top: topInset + 14,
            right: 150,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hanasō',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    color: AppColors.navy,
                    height: 1.1,
                  ),
                ),
                Text(
                  '話そう',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.red,
                  ),
                ),
                SizedBox(height: 28),
                Text(
                  'Bonjour !',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  'Continuez votre apprentissage 👋',
                  style: TextStyle(fontSize: 14, color: AppColors.navy),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.phraseScores,
    required this.readingScores,
  });

  final List<int> phraseScores;
  final List<int> readingScores;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Ma progression',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _ProgressRing(
                    label: 'Phrases',
                    scores: phraseScores,
                    color: AppColors.primaryLight,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: _ProgressRing(
                    label: 'Lecture',
                    scores: readingScores,
                    color: const Color(0xFF34B3A0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Anneau de progression : part des éléments maîtrisés (4 réussites d'affilée).
class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.label,
    required this.scores,
    required this.color,
  });

  final String label;
  final List<int> scores;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final mastered = scores.where((s) => s >= 4).length;
    final toReview = scores.where((s) => s <= -2).length;
    final ratio = scores.isEmpty ? 0.0 : mastered / scores.length;
    return Column(
      children: [
        SizedBox.square(
          dimension: 76,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: ratio,
                strokeWidth: 8,
                strokeCap: StrokeCap.round,
                backgroundColor: const Color(0xFFE8EEF5),
                color: color,
              ),
              Center(
                child: Text(
                  '${(ratio * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
          ),
        ),
        Text(
          '$mastered / ${scores.length} maîtrisés',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        if (toReview > 0)
          Text(
            '$toReview à revoir',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.error,
            ),
          ),
      ],
    );
  }
}

/// « Prêt à pratiquer ? » : ouvre le quiz de phrases Français → Japonais.
class _RevisionCard extends StatelessWidget {
  const _RevisionCard({required this.toReview, required this.onTap});

  final int toReview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      gradient: const LinearGradient(
        colors: [Color(0xFFF4F9FF), Color(0xFFDDEBFB)],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Prêt à pratiquer ?',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  toReview > 0
                      ? 'Réviser maintenant · $toReview ${toReview > 1 ? 'phrases' : 'phrase'} à revoir'
                      : 'Réviser maintenant',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Torii(width: 46, height: 40),
        ],
      ),
    );
  }
}

class _TileStyle {
  const _TileStyle({
    required this.subtitle,
    required this.top,
    required this.bottom,
    required this.border,
    required this.waves,
    this.subtitleColor = AppColors.navy,
  });

  final String subtitle;
  final Color subtitleColor;

  /// Dégradé du fond (haut-gauche → bas-droite).
  final Color top;
  final Color bottom;
  final Color border;
  final Color waves;
}

/// Raccourci pastel vers un module : titre, sous-titre, vagues dans le coin.
class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.section,
    required this.style,
    required this.onTap,
  });

  final AppSection section;
  final _TileStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(20);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [style.top, style.bottom],
        ),
        borderRadius: shape,
        border: Border.all(color: style.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: style.waves.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: Stack(
          children: [
            WaveCorner(
              width: 84,
              height: 38,
              opacity: 0.9,
              color: style.waves,
              fill: style.bottom,
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 22, 4, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        section.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        style.subtitle,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: style.subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

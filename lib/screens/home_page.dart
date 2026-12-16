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

  /// Sous-titre et couleurs (texte, fond) de chaque raccourci « S'entraîner ».
  (String, Color, Color) _sectionStyle(AppSection section) => switch (section) {
    AppSection.home => ('', AppColors.primary, AppColors.primarySoft),
    AppSection.phrases => (
      'Quiz et liste',
      const Color(0xFFE0525F),
      AppColors.sakuraSoft,
    ),
    AppSection.verbs => (
      'Conjugaisons',
      AppColors.primary,
      AppColors.primarySoft,
    ),
    AppSection.reading => (
      'Mots et panneaux',
      AppColors.orange,
      AppColors.orangeSoft,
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
                    fontSize: 19,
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
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.section,
    required this.style,
    required this.onTap,
  });

  final AppSection section;
  final (String, Color, Color) style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (subtitle, color, background) = style;
    return SoftCard(
      onTap: onTap,
      color: background,
      borderColor: color.withValues(alpha: 0.15),
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      child: Column(
        children: [
          Icon(section.selectedIcon, color: color, size: 28),
          const SizedBox(height: 6),
          Text(
            section.label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.navy),
          ),
        ],
      ),
    );
  }
}

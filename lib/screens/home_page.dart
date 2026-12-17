import 'package:flutter/material.dart';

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
  });

  final List<Phrase> phrases;
  final Map<String, int> performance;
  final List<ReadingWord> readingWords;
  final Map<String, int> readingPerformance;

  @override
  Widget build(BuildContext context) {
    final phraseScores = [
      for (final phrase in phrases) performance[phrase.key] ?? 0,
    ];
    final readingScores = [
      for (final word in readingWords) readingPerformance[word.key] ?? 0,
    ];

    // Le paysage remplit l'espace restant, collé en bas (défile si l'écran est petit).
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              const _HomeHeader(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _ProgressCard(
                  phraseScores: phraseScores,
                  readingScores: readingScores,
                ),
              ),
            ],
          ),
        ),
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(top: 8),
              child: HomeLandscape(),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bandeau : logo, salutation et branche de sakura.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      height: 180 + topInset,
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
            right: -6,
            top: topInset,
            child: const SakuraBranch(width: 210, height: 92),
          ),
          Positioned(
            left: 20,
            top: topInset + 14,
            right: 20,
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

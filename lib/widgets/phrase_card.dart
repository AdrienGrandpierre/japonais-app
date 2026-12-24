import 'package:flutter/material.dart';

import '../models/phrase.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

/// Ligne de la liste des phrases : score, phrase, écoute ; le chevron
/// déplie le contexte et le dialogue.
class PhraseCard extends StatefulWidget {
  const PhraseCard({
    super.key,
    required this.phrase,
    required this.onPlay,
    this.onSpeak,
    this.score = 0,
  });

  final Phrase phrase;
  final VoidCallback onPlay;

  /// Lecture d'une ligne de dialogue.
  final ValueChanged<String>? onSpeak;
  final int score;

  @override
  State<PhraseCard> createState() => _PhraseCardState();
}

class _PhraseCardState extends State<PhraseCard> {
  bool _expanded = false;

  bool get _hasDetails =>
      widget.phrase.context.isNotEmpty || widget.phrase.dialog.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final phrase = widget.phrase;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: WaveCard(
        highlighted: _expanded,
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        onTap: _hasDetails
            ? () => setState(() => _expanded = !_expanded)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ScoreRing(score: widget.score),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        phrase.japanese,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        phrase.romanji,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        phrase.french,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SpeakButton(
                  onPressed: widget.onPlay,
                  background: _expanded
                      ? const Color(0xFFFAD9E3)
                      : AppColors.primarySoft,
                  foreground: _expanded ? AppColors.navy : AppColors.primary,
                ),
                SizedBox(
                  width: 36,
                  child: _hasDetails
                      ? AnimatedRotation(
                          turns: _expanded ? 0.25 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: const Icon(
                            Icons.chevron_right,
                            color: AppColors.navy,
                          ),
                        )
                      : null,
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: !_expanded
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 10, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Divider(),
                          const SizedBox(height: 12),
                          if (phrase.context.isNotEmpty)
                            InfoBlock(
                              icon: Icons.assignment_outlined,
                              title: 'Contexte',
                              text: phrase.context,
                            ),
                          if (phrase.context.isNotEmpty &&
                              phrase.dialog.isNotEmpty)
                            const SizedBox(height: 14),
                          if (phrase.dialog.isNotEmpty)
                            PhraseDialogView(
                              lines: phrase.dialog,
                              onSpeak: widget.onSpeak,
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

/// Dialogue d'exemple : chaque ligne en japonais, romanji et français.
class PhraseDialogView extends StatelessWidget {
  const PhraseDialogView({super.key, required this.lines, this.onSpeak});

  final List<PhraseDialogLine> lines;
  final ValueChanged<String>? onSpeak;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Icon(Icons.forum_outlined, size: 20, color: AppColors.navy),
            SizedBox(width: 10),
            Text(
              'Dialogue',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final (i, line) in lines.indexed)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
            decoration: BoxDecoration(
              color: i.isEven ? AppColors.primarySoft : Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.japanese,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        line.romanji,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        line.french,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onSpeak != null)
                  IconButton(
                    tooltip: 'Écouter',
                    visualDensity: VisualDensity.compact,
                    color: AppColors.primary,
                    icon: const Icon(Icons.volume_up_rounded),
                    onPressed: () => onSpeak!(line.japanese),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../models/reading_word.dart';
import '../theme/app_theme.dart';
import 'decorations.dart';
import 'ui_kit.dart';

/// Mot à reconnaître, affiché en grand comme sur un panneau.
class ReadingPrompt extends StatelessWidget {
  const ReadingPrompt({super.key, required this.word});

  final ReadingWord word;

  @override
  Widget build(BuildContext context) {
    return PromptCard(
      minHeight: 170,
      // Lanterne d'izakaya : le mot se lit comme une enseigne.
      hangingDecoration: const Chochin(),
      // Un mot d'enseigne ne se coupe pas : il peut descendre à 50 % de sa
      // taille pour tenir sur une ligne à côté de la lanterne.
      child: PromptText(
        word.japanese,
        minScale: 0.5,
        style: const TextStyle(
          fontSize: 64,
          fontWeight: FontWeight.w800,
          color: AppColors.navy,
        ),
      ),
    );
  }
}

/// Correction d'un mot : romanji, sens, « où on le voit » et écoute.
/// [correct] ajoute l'en-tête vert / rouge (QCM) ; null = carte neutre.
class ReadingAnswer extends StatelessWidget {
  const ReadingAnswer({
    super.key,
    required this.word,
    required this.onSpeak,
    this.correct,
  });

  final ReadingWord word;
  final VoidCallback onSpeak;
  final bool? correct;

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    word.romanji,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    word.french,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
            SpeakButton(onPressed: onSpeak),
          ],
        ),
        if (word.context.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(),
          ),
          InfoBlock(
            icon: Icons.assignment_outlined,
            title: 'Où on le voit',
            text: word.context,
            // Éventail sur la carte de Lecture normal seulement : la carte
            // « Réponse correcte » du mode facile n'a pas la place.
            trailing: correct == null ? const Sensu(width: 56) : null,
          ),
        ],
      ],
    );

    final result = correct;
    if (result != null) return FeedbackBox(correct: result, child: body);
    return SoftCard(padding: const EdgeInsets.all(18), child: body);
  }
}

/// Icône et couleur d'une catégorie de mots (liste du module Lecture).
(IconData, Color) readingCategoryStyle(String category) => switch (category) {
  'Transport' => (Icons.directions_bus_rounded, AppColors.primary),
  'Directions' => (Icons.directions_walk_rounded, AppColors.success),
  'Lieux' => (Icons.store_mall_directory_rounded, const Color(0xFF8E5BD0)),
  'Restaurant' => (Icons.ramen_dining_rounded, AppColors.orange),
  _ => (Icons.signpost_rounded, AppColors.navy),
};

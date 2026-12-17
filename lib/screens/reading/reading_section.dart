import 'package:flutter/material.dart';

import '../../models/reading_word.dart';
import '../../widgets/ui_kit.dart';
import 'reading_choice_page.dart';
import 'reading_list_page.dart';
import 'reading_recall_page.dart';

class ReadingSection extends StatelessWidget {
  const ReadingSection({
    super.key,
    required this.words,
    required this.performance,
    required this.onResult,
    required this.onBack,
  });

  final List<ReadingWord> words;
  final Map<String, int> performance;
  final void Function(String key, bool correct) onResult;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(
          children: [
            SectionHeader(title: 'Lecture', onBack: onBack),
            const PillTabBar(labels: ['Facile', 'Normal', 'Liste']),
            Expanded(
              child: TabBarView(
                children: [
                  ReadingChoicePage(words: words),
                  ReadingRecallPage(
                    words: words,
                    performance: performance,
                    onResult: onResult,
                  ),
                  ReadingListPage(words: words, performance: performance),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

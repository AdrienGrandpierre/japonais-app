import 'package:flutter/material.dart';

import '../../models/phrase.dart';
import '../../widgets/ui_kit.dart';
import 'phrase_list_page.dart';
import 'phrase_quiz_page.dart';

class PhrasesSection extends StatefulWidget {
  const PhrasesSection({
    super.key,
    required this.phrases,
    required this.performance,
    required this.onResult,
    required this.onBack,
  });

  final List<Phrase> phrases;
  final Map<String, int> performance;
  final void Function(String key, bool correct) onResult;
  final VoidCallback onBack;

  @override
  State<PhrasesSection> createState() => _PhrasesSectionState();
}

class _PhrasesSectionState extends State<PhrasesSection>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SectionHeader(title: 'Phrases', onBack: widget.onBack),
          PillTabBar(
            controller: _tabController,
            labels: const ['Quiz', 'Liste'],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                PhraseQuizPage(
                  phrases: widget.phrases,
                  performance: widget.performance,
                  onResult: widget.onResult,
                ),
                PhraseListPage(
                  phrases: widget.phrases,
                  performance: widget.performance,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

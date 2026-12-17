import 'package:flutter/material.dart';

import '../../data/verb_repository.dart';
import '../../enums/verb_difficulty.dart';
import '../../models/verb.dart';
import '../../widgets/ui_kit.dart';
import 'verb_quiz_page.dart';

class VerbsSection extends StatefulWidget {
  const VerbsSection({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<VerbsSection> createState() => _VerbsSectionState();
}

class _VerbsSectionState extends State<VerbsSection> {
  List<Verb>? _verbs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final verbs = await VerbRepository.loadVerbs();
    if (mounted) setState(() => _verbs = verbs);
  }

  @override
  Widget build(BuildContext context) {
    final verbs = _verbs;
    return DefaultTabController(
      length: VerbDifficulty.values.length,
      initialIndex: VerbDifficulty.normal.index,
      child: Scaffold(
        body: Column(
          children: [
            SectionHeader(title: 'Verbes', onBack: widget.onBack),
            PillTabBar(
              labels: [for (final d in VerbDifficulty.values) d.label],
            ),
            Expanded(
              child: verbs == null
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      children: [
                        for (final d in VerbDifficulty.values)
                          VerbQuizPage(verbs: verbs, difficulty: d),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

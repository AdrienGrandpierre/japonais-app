import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../models/reading_word.dart';
import '../../theme/app_theme.dart';
import '../../widgets/reading_word_views.dart';
import '../../widgets/ui_kit.dart';

/// Liste : lexique groupé par catégorie avec le score de chaque mot.
class ReadingListPage extends StatefulWidget {
  const ReadingListPage({
    super.key,
    required this.words,
    required this.performance,
  });

  final List<ReadingWord> words;
  final Map<String, int> performance;

  @override
  State<ReadingListPage> createState() => _ReadingListPageState();
}

class _ReadingListPageState extends State<ReadingListPage>
    with AutomaticKeepAliveClientMixin {
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  @override
  void dispose() {
    _tts.stop();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('ja-JP');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
  }

  Widget _buildWordCard(ReadingWord word) {
    final (icon, color) = readingCategoryStyle(word.category);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: WaveCard(
        padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                // Teinte opaque (équivalent de 12 % sur blanc) : l'ombre ne
                // doit pas transparaître sous la pastille.
                color: Color.alphaBlend(
                  color.withValues(alpha: 0.12),
                  Colors.white,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: AppColors.paperShadowLight,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    children: [
                      Text(
                        word.japanese,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        word.romanji,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    word.french,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  if (word.context.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      word.context,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                SpeakButton(onPressed: () => _tts.speak(word.japanese)),
                const SizedBox(height: 8),
                ScoreRing(score: widget.performance[word.key] ?? 0, size: 36),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final query = _searchQuery.toLowerCase().trim();
    final filtered = query.isEmpty
        ? widget.words
        : widget.words.where(
            (w) =>
                w.french.toLowerCase().contains(query) ||
                w.romanji.toLowerCase().contains(query) ||
                w.japanese.contains(query),
          );

    final grouped = <String, List<ReadingWord>>{};
    for (final word in filtered) {
      grouped.putIfAbsent(word.category, () => []).add(word);
    }

    return SafeArea(
      top: false,
      child: Column(
        children: [
          SearchField(
            controller: _searchController,
            hint: 'Rechercher un mot...',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          Expanded(
            child: grouped.isEmpty
                ? const Center(
                    child: Text(
                      'Aucun mot trouvé.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    children: [
                      for (final entry in grouped.entries) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 10),
                          child: CategoryTitle(entry.key),
                        ),
                        for (final word in entry.value) _buildWordCard(word),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

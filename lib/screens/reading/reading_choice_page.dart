import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../models/reading_word.dart';
import '../../theme/app_theme.dart';
import '../../widgets/decorations.dart';
import '../../widgets/reading_word_views.dart';
import '../../widgets/ui_kit.dart';

/// Facile : QCM, le mot en grand → trouver son sens parmi 4 propositions.
class ReadingChoicePage extends StatefulWidget {
  const ReadingChoicePage({super.key, required this.words});

  final List<ReadingWord> words;

  @override
  State<ReadingChoicePage> createState() => _ReadingChoicePageState();
}

class _ReadingChoicePageState extends State<ReadingChoicePage>
    with AutomaticKeepAliveClientMixin {
  final Random _random = Random();
  final FlutterTts _tts = FlutterTts();
  final ScrollController _scrollController = ScrollController();
  ReadingWord? _current;
  List<ReadingWord> _choices = [];
  int _correctIndex = 0;
  int? _selectedIndex;

  bool get _answered => _selectedIndex != null;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initTts();
    if (widget.words.isNotEmpty) _prepareQuestion();
  }

  @override
  void dispose() {
    _tts.stop();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('ja-JP');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
  }

  void _prepareQuestion() {
    final words = widget.words;
    final candidates = words.length > 1
        ? words.where((w) => w != _current).toList()
        : words;
    final word = candidates[_random.nextInt(candidates.length)];

    // Distracteurs pris d'abord dans la même catégorie, complétés par les autres.
    final sameCategory =
        words.where((w) => w != word && w.category == word.category).toList()
          ..shuffle(_random);
    final others =
        words.where((w) => w != word && w.category != word.category).toList()
          ..shuffle(_random);
    final distractors = <ReadingWord>[];
    for (final w in [...sameCategory, ...others]) {
      if (distractors.length == 3) break;
      if (w.french == word.french ||
          distractors.any((d) => d.french == w.french)) {
        continue;
      }
      distractors.add(w);
    }

    _current = word;
    _choices = [word, ...distractors]..shuffle(_random);
    _correctIndex = _choices.indexOf(word);
    _selectedIndex = null;
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _nextQuestion() => setState(_prepareQuestion);

  void _onChoiceTap(int index) {
    if (_answered) return;
    setState(() => _selectedIndex = index);
    // Fait apparaître la correction, affichée sous les choix.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  ChoiceState _choiceState(int index) {
    if (!_answered) return ChoiceState.neutral;
    if (index == _correctIndex) return ChoiceState.correct;
    if (index == _selectedIndex) return ChoiceState.wrong;
    return ChoiceState.dimmed;
  }

  Widget _buildChoice(int i) {
    final choice = _choices[i];
    // Avant la réponse : le sens seul. Après : « mot | romanji + sens »,
    // pour apprendre aussi les mauvais choix.
    if (!_answered) {
      return ChoiceCard(
        state: _choiceState(i),
        onTap: () => _onChoiceTap(i),
        child: Text(
          choice.french,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
      );
    }
    return ChoiceCard(
      state: _choiceState(i),
      onTap: () => _onChoiceTap(i),
      leading: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          choice.japanese,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            choice.romanji,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          Text(
            choice.french,
            style: const TextStyle(fontSize: 14, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final current = _current;
    if (current == null) {
      return const Center(child: Text('Aucun mot disponible.'));
    }

    // Paysage seulement sur la question : 48 px plus bas que d'habitude
    // pour que la pagode ne touche pas la dernière réponse.
    return LandscapeBackdrop(
      landscape: const ReadingLandscape(),
      sink: 48,
      visible: !_answered,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                // Marges à l'intérieur de la zone qui défile : les ombres des
                // cartes et les pétales ne sont pas coupés sur les bords.
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ReadingPrompt(word: current),
                      const SizedBox(height: 16),
                      for (var i = 0; i < _choices.length; i++) _buildChoice(i),
                      if (_answered) ...[
                        const SizedBox(height: 4),
                        ReadingAnswer(
                          word: current,
                          correct: _selectedIndex == _correctIndex,
                          onSpeak: () => _tts.speak(current.japanese),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Masqué tant qu'on n'a pas répondu, sa place reste réservée.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Visibility(
                  visible: _answered,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: FrostButton(
                    label: 'Suivant',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _answered ? _nextQuestion : null,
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

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../enums/quiz_mode.dart';
import '../../models/phrase.dart';
import '../../theme/app_theme.dart';
import '../../widgets/decorations.dart';
import '../../widgets/phrase_card.dart';
import '../../widgets/ui_kit.dart';

class PhraseQuizPage extends StatefulWidget {
  const PhraseQuizPage({
    super.key,
    required this.phrases,
    required this.performance,
    required this.onResult,
    required this.revisionRequest,
  });

  final List<Phrase> phrases;
  final Map<String, int> performance;
  final void Function(String key, bool correct) onResult;

  /// Incrémenté par l'Accueil pour relancer le quiz en Français → Japonais.
  final int revisionRequest;

  @override
  State<PhraseQuizPage> createState() => _PhraseQuizPageState();
}

class _PhraseQuizPageState extends State<PhraseQuizPage>
    with AutomaticKeepAliveClientMixin {
  static const _modes = [
    QuizMode.frenchToJapanese,
    QuizMode.japaneseToFrench,
    QuizMode.mix,
  ];

  final Random _random = Random();
  final FlutterTts _tts = FlutterTts();
  final ScrollController _scrollController = ScrollController();
  late Phrase _currentPhrase;
  QuizMode _mode = QuizMode.frenchToJapanese;
  bool _answerVisible = false;
  bool _isFrenchPrompt = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initTts();
    if (widget.phrases.isNotEmpty) _nextPhrase();
  }

  @override
  void didUpdateWidget(PhraseQuizPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revisionRequest != widget.revisionRequest &&
        widget.phrases.isNotEmpty) {
      _mode = QuizMode.frenchToJapanese;
      _nextPhrase();
    }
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

  int _phraseWeight(Phrase phrase) {
    final performance = widget.performance[phrase.key] ?? 0;
    return (5 - performance).clamp(1, 10);
  }

  Phrase _choosePhrase() {
    final phrases = widget.phrases;
    final weights = phrases.map(_phraseWeight).toList();
    final totalWeight = weights.fold<int>(0, (sum, weight) => sum + weight);
    var target = _random.nextInt(totalWeight);

    for (var i = 0; i < phrases.length; i++) {
      target -= weights[i];
      if (target < 0) return phrases[i];
    }
    return phrases.first;
  }

  void _nextPhrase() {
    _currentPhrase = _choosePhrase();
    _answerVisible = false;
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    _isFrenchPrompt = _mode == QuizMode.mix
        ? _random.nextBool()
        : _mode == QuizMode.frenchToJapanese;
  }

  void _pickNewQuestion() => setState(_nextPhrase);

  void _recordAnswerResult(bool correct) {
    if (_mode == QuizMode.frenchToJapanese) {
      widget.onResult(_currentPhrase.key, correct);
    }
    _pickNewQuestion();
  }

  void _changeMode(QuizMode mode) {
    _mode = mode;
    _pickNewQuestion();
  }

  String _modeLabel(QuizMode mode) => switch (mode) {
    QuizMode.frenchToJapanese => 'FR → JP',
    QuizMode.japaneseToFrench => 'JP → FR',
    QuizMode.mix => 'Mixte',
  };

  void _speak() => _tts.speak(_currentPhrase.japanese);

  /// Question en grand, avant de dévoiler la réponse.
  Widget _buildPrompt() {
    final phrase = _currentPhrase;
    return PromptCard(
      // Torii sur les questions « Comment dit-on… ? » (comme Verbes › Facile).
      extraDecoration: _isFrenchPrompt
          ? const Torii(width: 52, height: 44)
          : null,
      minHeight: 190,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _isFrenchPrompt
                ? 'Comment dit-on en japonais ?'
                : 'Que veut dire cette phrase ?',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.navy),
          ),
          const SizedBox(height: 14),
          if (_isFrenchPrompt)
            Text(
              phrase.french,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                height: 1.25,
              ),
            )
          else ...[
            Text(
              phrase.japanese,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              phrase.romanji,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            SpeakButton(onPressed: _speak, size: 44),
          ],
        ],
      ),
    );
  }

  /// Rappel compact de la question, une fois la réponse dévoilée.
  Widget _buildQuestionRecap() {
    final phrase = _currentPhrase;
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isFrenchPrompt ? 'Français' : 'Japonais',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 2),
          if (_isFrenchPrompt)
            Text(
              phrase.french,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            )
          else
            Text(
              '${phrase.japanese}  ${phrase.romanji}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAnswer() {
    final phrase = _currentPhrase;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEFF5FD), Colors.white],
          stops: [0, 0.45],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.softShadow,
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _isFrenchPrompt
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            phrase.japanese,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            phrase.romanji,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        phrase.french,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
              ),
              if (_isFrenchPrompt) ...[
                const SizedBox(width: 8),
                SpeakButton(onPressed: _speak),
              ],
            ],
          ),
          if (phrase.context.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(),
            ),
            InfoBlock(
              icon: Icons.assignment_outlined,
              title: 'Contexte',
              text: phrase.context,
            ),
          ],
          if (phrase.dialog.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(),
            ),
            PhraseDialogView(lines: phrase.dialog, onSpeak: _tts.speak),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.phrases.isEmpty) {
      return const Center(child: Text('Aucune phrase disponible.'));
    }
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ModeSelector<QuizMode>(
              values: _modes,
              selected: _mode,
              labelOf: _modeLabel,
              onChanged: _changeMode,
            ),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.only(bottom: 8),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _answerVisible
                      ? Column(
                          key: const ValueKey('answer'),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildQuestionRecap(),
                            const SizedBox(height: 12),
                            _buildAnswer(),
                          ],
                        )
                      : KeyedSubtree(
                          key: ValueKey(_currentPhrase),
                          child: _buildPrompt(),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_answerVisible)
              ResultButtons(
                onFail: () => _recordAnswerResult(false),
                onSuccess: () => _recordAnswerResult(true),
              )
            else
              FrostButton(
                label: 'Voir la réponse',
                onPressed: () => setState(() => _answerVisible = true),
              ),
          ],
        ),
      ),
    );
  }
}

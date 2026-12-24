import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../models/phrase.dart';
import '../../theme/app_theme.dart';
import '../../widgets/decorations.dart';
import '../../widgets/phrase_card.dart';
import '../../widgets/ui_kit.dart';

/// Quiz de phrases : la question est en français, on doit la dire en japonais.
class PhraseQuizPage extends StatefulWidget {
  const PhraseQuizPage({
    super.key,
    required this.phrases,
    required this.performance,
    required this.onResult,
  });

  final List<Phrase> phrases;
  final Map<String, int> performance;
  final void Function(String key, bool correct) onResult;

  @override
  State<PhraseQuizPage> createState() => _PhraseQuizPageState();
}

class _PhraseQuizPageState extends State<PhraseQuizPage>
    with AutomaticKeepAliveClientMixin {
  final Random _random = Random();
  final FlutterTts _tts = FlutterTts();
  final ScrollController _scrollController = ScrollController();
  late Phrase _currentPhrase;
  bool _answerVisible = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initTts();
    if (widget.phrases.isNotEmpty) _nextPhrase();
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
  }

  void _recordAnswerResult(bool correct) {
    widget.onResult(_currentPhrase.key, correct);
    setState(_nextPhrase);
  }

  void _speak() => _tts.speak(_currentPhrase.japanese);

  /// Question en grand, avant de dévoiler la réponse.
  Widget _buildPrompt() {
    return PromptCard(
      extraDecoration: const OrigamiCrane(),
      extraBottom: 11,
      minHeight: 190,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Comment dit-on en japonais ?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.navy),
          ),
          const SizedBox(height: 14),
          Text(
            _currentPhrase.french,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  /// Rappel compact de la question, une fois la réponse dévoilée.
  Widget _buildQuestionRecap() {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Français',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 2),
          Text(
            _currentPhrase.french,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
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
        boxShadow: AppColors.paperShadow,
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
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
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SpeakButton(onPressed: _speak),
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
              trailing: const OrigamiCrane(width: 50),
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
    return LandscapeBackdrop(
      landscape: const PhrasesLandscape(),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                // Marges à l'intérieur de la zone qui défile : les ombres des
                // cartes ne sont pas coupées sur les bords.
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _answerVisible
                    ? ResultButtons(
                        onFail: () => _recordAnswerResult(false),
                        onSuccess: () => _recordAnswerResult(true),
                      )
                    : FrostButton(
                        label: 'Voir la réponse',
                        onPressed: () => setState(() => _answerVisible = true),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

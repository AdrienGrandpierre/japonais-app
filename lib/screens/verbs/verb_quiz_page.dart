import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../enums/verb_difficulty.dart';
import '../../models/verb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/decorations.dart';
import '../../widgets/ui_kit.dart';

class VerbQuizPage extends StatefulWidget {
  const VerbQuizPage({
    super.key,
    required this.verbs,
    required this.difficulty,
  });

  final List<Verb> verbs;
  final VerbDifficulty difficulty;

  @override
  State<VerbQuizPage> createState() => _VerbQuizPageState();
}

class _VerbQuizPageState extends State<VerbQuizPage>
    with AutomaticKeepAliveClientMixin {
  // Familles de formes faciles à confondre, utilisées comme distracteurs en mode normal
  static const _formFamilies = [
    ['past_polite', 'past_casual', 'negative_polite', 'negative_casual'],
    ['progressive', 'permission', 'try'],
    ['want', 'potential', 'imperative'],
  ];
  static final _registerSuffix = RegExp(r'\s*\((poli|familier)\)$');
  // Formes les plus utiles à l'oral, montrées en correction du mode facile
  static const _commonForms = [
    'past_polite',
    'negative_polite',
    'progressive',
    'want',
  ];

  final Random _random = Random();
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _tts = FlutterTts();

  VerbDifficulty get _difficulty => widget.difficulty;
  late Verb _currentVerb;
  late VerbForm _targetForm;
  List<_VerbChoice> _choices = [];
  int _correctIndex = 0;
  int? _selectedIndex;
  bool get _answered => _selectedIndex != null;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initTts();
    if (widget.verbs.isNotEmpty) _prepareQuestion();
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

  Widget _buildSpeakButton(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: SpeakButton(onPressed: () => _tts.speak(text)),
    );
  }

  void _prepareQuestion() {
    final verbs = widget.verbs;
    final verb = verbs[_random.nextInt(verbs.length)];
    final formKeys = verb.forms.keys.toList();
    final targetKey = formKeys[_random.nextInt(formKeys.length)];
    final target = verb.forms[targetKey]!;
    final otherVerbs = verbs.where((v) => v != verb).toList()..shuffle(_random);

    final _VerbChoice correct;
    final List<_VerbChoice> distractors;
    switch (_difficulty) {
      case VerbDifficulty.easy:
        correct = _verbChoice(verb);
        distractors = otherVerbs.take(3).map(_verbChoice).toList();
      case VerbDifficulty.normal:
        correct = _formChoice(verb, target);
        distractors = _pickDistractorKeys(
          verb,
          targetKey,
        ).map((k) => _formChoice(verb, verb.forms[k]!)).toList();
      case VerbDifficulty.hard:
        correct = _formChoice(verb, target);
        distractors = otherVerbs
            .where((v) => v.forms.containsKey(targetKey))
            .take(3)
            .map((v) => _formChoice(v, v.forms[targetKey]!))
            .toList();
    }

    final choices = [correct, ...distractors]..shuffle(_random);

    _currentVerb = verb;
    _targetForm = target;
    _choices = choices;
    _correctIndex = choices.indexOf(correct);
    _selectedIndex = null;
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _nextQuestion() => setState(_prepareQuestion);

  List<String> _pickDistractorKeys(Verb verb, String targetKey) {
    final family = _formFamilies.firstWhere(
      (f) => f.contains(targetKey),
      orElse: () => const [],
    );
    final close =
        family
            .where((k) => k != targetKey && verb.forms.containsKey(k))
            .toList()
          ..shuffle(_random);
    final others =
        verb.forms.keys
            .where((k) => k != targetKey && !close.contains(k))
            .toList()
          ..shuffle(_random);
    return [...close, ...others].take(3).toList();
  }

  _VerbChoice _verbChoice(Verb verb) => _VerbChoice(
    japanese: verb.japanese,
    romanji: verb.romanji,
    detail: verb.french,
  );

  _VerbChoice _formChoice(Verb verb, VerbForm form) => _VerbChoice(
    japanese: form.japanese,
    romanji: form.romanji,
    detail: _difficulty == VerbDifficulty.hard
        ? '${verb.french} · ${form.label}'
        : form.label,
    ending: form.ending,
    endingRomanji: form.endingRomanji,
  );

  /// Style du rōmaji : bleu d'accent, graisse 600 (partout dans l'app).
  static const _romanjiStyle = TextStyle(
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  /// Mot avec sa terminaison (donnée par verbs.json) en gras et couleur sombre.
  /// Sans terminaison (ou introuvable), le mot est affiché tel quel.
  TextSpan _withEnding(
    String word,
    String? ending,
    TextStyle style,
    ThemeData theme,
  ) {
    final start = ending == null || ending.isEmpty
        ? -1
        : word.toLowerCase().lastIndexOf(ending.toLowerCase());
    if (start < 0) return TextSpan(text: word, style: style);
    final end = start + ending!.length;
    return TextSpan(
      style: style,
      children: [
        TextSpan(text: word.substring(0, start)),
        TextSpan(
          text: word.substring(start, end),
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
        TextSpan(text: word.substring(end)),
      ],
    );
  }

  /// Rōmaji en bleu : graisse 600, ou radical 400 + terminaison 700 quand
  /// la terminaison est mise en avant (Ne**masen**).
  TextSpan _romanjiWithEnding(String word, String? ending, double fontSize) {
    final style = _romanjiStyle.copyWith(fontSize: fontSize);
    final start = ending == null || ending.isEmpty
        ? -1
        : word.toLowerCase().lastIndexOf(ending.toLowerCase());
    if (start < 0) return TextSpan(text: word, style: style);
    final end = start + ending!.length;
    return TextSpan(
      style: style.copyWith(fontWeight: FontWeight.w400),
      children: [
        TextSpan(text: word.substring(0, start)),
        TextSpan(
          text: word.substring(start, end),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: word.substring(end)),
      ],
    );
  }

  void _onChoiceTap(int index) {
    if (_answered) return;
    setState(() => _selectedIndex = index);
    // Fait apparaître le feedback, affiché sous les choix.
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

  Widget _buildChip(String label, (Color, Color) colors) {
    final (text, background) = colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }

  Widget _buildFormBadge(ThemeData theme) {
    const blue = (AppColors.chipBlueText, AppColors.chipBlueSoft);
    final register = _targetForm.register;
    final registerColors = switch (register) {
      'poli' => blue,
      'familier' => (AppColors.familiarText, AppColors.familiarSoft),
      _ => null,
    };
    return Wrap(
      spacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _buildChip(_targetForm.label.replaceAll(_registerSuffix, ''), blue),
        if (registerColors != null)
          _buildChip(
            '${register[0].toUpperCase()}${register.substring(1)}',
            registerColors,
          ),
      ],
    );
  }

  Widget _buildConjugatedFrench(ThemeData theme) {
    return PromptText(
      '« ${_targetForm.french.replaceAll(_registerSuffix, '')} »',
      style: const TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: AppColors.navy,
      ),
    );
  }

  Widget _buildCorrectAnswer(_VerbChoice choice, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          _withEnding(
            choice.japanese,
            choice.ending,
            const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
            theme,
          ),
        ),
        Text.rich(_romanjiWithEnding(choice.romanji, choice.endingRomanji, 16)),
      ],
    );
  }

  /// Terminaison de la forme + verbe au dictionnaire (formes conjuguées).
  Widget _buildEndingInfo(_VerbChoice choice, ThemeData theme) {
    final ending = choice.ending ?? '';
    final dictionary = Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 14, color: AppColors.muted),
        children: [
          TextSpan(text: '${_currentVerb.japanese}   '),
          TextSpan(text: _currentVerb.romanji, style: _romanjiStyle),
          TextSpan(text: ' — ${_currentVerb.french}'),
        ],
      ),
    );
    if (ending.isEmpty) {
      return InfoBlock(
        icon: Icons.menu_book_outlined,
        title: 'Verbe',
        child: dictionary,
      );
    }
    return InfoBlock(
      icon: Icons.assignment_outlined,
      title: 'Terminaison',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '〜$ending',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                TextSpan(
                  text: '   -${choice.endingRomanji}',
                  style: _romanjiStyle.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          dictionary,
        ],
      ),
    );
  }

  Widget _buildPrompt(ThemeData theme) {
    const onContainer = AppColors.navy;
    final easy = _difficulty == VerbDifficulty.easy;
    // Un objet par difficulté, posé devant les vagues du coin bas droit.
    final (decoration, right, bottom) = switch (_difficulty) {
      VerbDifficulty.easy => (const Torii(), 8.0, 5.0),
      VerbDifficulty.normal => (const Daruma(), 8.0, 10.0),
      VerbDifficulty.hard => (const Koi(), 4.0, 3.0),
    };
    return PromptCard(
      minHeight: easy ? 130 : 150,
      extraDecoration: decoration,
      extraRight: right,
      extraBottom: bottom,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: switch (_difficulty) {
          VerbDifficulty.easy => [
            const Text(
              'Comment dit-on...',
              style: TextStyle(fontSize: 14, color: AppColors.navy),
            ),
            const SizedBox(height: 6),
            PromptText(
              _currentVerb.french,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: onContainer,
              ),
            ),
          ],
          VerbDifficulty.normal => [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _currentVerb.japanese,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: onContainer,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _currentVerb.romanji,
                  style: _romanjiStyle.copyWith(fontSize: 15),
                ),
              ],
            ),
            Text(
              _currentVerb.french,
              style: TextStyle(
                fontSize: 14,
                color: onContainer.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 16),
            _buildConjugatedFrench(theme),
            const SizedBox(height: 10),
            _buildFormBadge(theme),
          ],
          VerbDifficulty.hard => [
            _buildConjugatedFrench(theme),
            const SizedBox(height: 10),
            _buildFormBadge(theme),
          ],
        },
      ),
    );
  }

  Widget _buildChoice(int i, ThemeData theme) {
    final choice = _choices[i];
    return ChoiceCard(
      state: _choiceState(i),
      onTap: () => _onChoiceTap(i),
      // Terminaison mise en valeur seulement après la réponse. Le verbe
      // reste sur une ligne : réduit s'il est trop long, sinon à sa taille.
      leading: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text.rich(
          _withEnding(
            choice.japanese,
            _answered ? choice.ending : null,
            const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
            theme,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          softWrap: false,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            _romanjiWithEnding(
              choice.romanji,
              _answered ? choice.endingRomanji : null,
              15,
            ),
          ),
          if (_answered)
            Text(
              choice.detail,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
        ],
      ),
    );
  }

  Widget _buildCommonForm(VerbForm form, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            form.label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: form.japanese,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: '  ${form.romanji}',
                  style: _romanjiStyle.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          Text(form.french, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildFeedback(ThemeData theme) {
    return FeedbackBox(
      correct: _selectedIndex == _correctIndex,
      cornerDecoration: const OmamoriCorner(),
      headerTrailing: _difficulty == VerbDifficulty.easy
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                _targetForm.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildCorrectAnswer(_choices[_correctIndex], theme),
              ),
              _buildSpeakButton(_choices[_correctIndex].japanese),
            ],
          ),
          if (_difficulty == VerbDifficulty.easy) ...[
            Text(
              _currentVerb.french,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            Text('Formes courantes', style: theme.textTheme.labelLarge),
            for (final key in _commonForms)
              if (_currentVerb.forms[key] case final form?)
                _buildCommonForm(form, theme),
          ] else ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            _buildEndingInfo(_choices[_correctIndex], theme),
            const SizedBox(height: 14),
            InfoBlock(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'Exemple',
              // Marge à droite : place laissée à l'omamori du coin.
              child: Padding(
                padding: const EdgeInsets.only(right: 70),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Écoute juste après la phrase, plus en bout de ligne.
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            _targetForm.example.japanese,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        _buildSpeakButton(_targetForm.example.japanese),
                      ],
                    ),
                    Text(
                      _targetForm.example.romanji,
                      style: _romanjiStyle.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _targetForm.example.french,
                      style: const TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.verbs.isEmpty) {
      return const Center(child: Text('Aucun verbe disponible.'));
    }

    final theme = Theme.of(context);
    // Paysage seulement sur la question : la correction remplit l'écran.
    return LandscapeBackdrop(
      landscape: const VerbsLandscape(),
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
                      _buildPrompt(theme),
                      const SizedBox(height: 16),
                      for (var i = 0; i < _choices.length; i++)
                        _buildChoice(i, theme),
                      if (_answered) ...[
                        const SizedBox(height: 4),
                        _buildFeedback(theme),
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

class _VerbChoice {
  const _VerbChoice({
    required this.japanese,
    required this.romanji,
    required this.detail,
    this.ending,
    this.endingRomanji,
  });

  final String japanese;
  final String romanji;
  final String detail;

  /// Terminaison de la forme (formes conjuguées seulement, null en facile).
  final String? ending;
  final String? endingRomanji;
}

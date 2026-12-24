# Hanasō — Contexte projet pour Copilot

## Vue d'ensemble
Application Flutter d'apprentissage du japonais avec quiz de phrases, jeu de verbes, lecture des mots vus au Japon, et consultation complète des phrases.
L'objectif principal est d'apprendre à parler un japonais fluide, très orienté oral et conversation courante.
L'interface est entièrement en français. Le nom affiché est "Hanasō".

## Stack technique
- **Framework** : Flutter (Dart SDK ^3.11.4, Material 3)
- **Packages** : `flutter_tts` (synthèse vocale japonaise), `shared_preferences` (persistance locale)
- **Dev** : `flutter_launcher_icons` (icône : `dart run flutter_launcher_icons`) et `flutter_native_splash` (lancement natif : `dart run flutter_native_splash:create`), configurés dans `pubspec.yaml` à partir de `assets/icone/` (icône adaptative Android avec couche monochrome pour les icônes à thème, variantes iOS sombre et teintée) et `hanaso-assets/lancement/` (fichiers sources, pas déclarés dans les assets)
- **Plateformes** : Android, iOS, Web, Windows, Linux, macOS

## Architecture des fichiers
```
lib/
├── main.dart              # Point d'entrée, MaterialApp (home: MainShell), thème buildAppTheme()
├── data/
│   ├── performance_repository.dart  # Scores (SharedPreferences), une instance par module : .phrases, .reading
│   ├── phrase_repository.dart    # Charge phrases.json depuis les assets
│   ├── reading_repository.dart   # Charge reading.json depuis les assets
│   └── verb_repository.dart      # Charge verbs.json depuis les assets
├── enums/
│   ├── app_section.dart   # AppSection {home, phrases, verbs, reading, settings} (label + icônes des onglets)
│   └── verb_difficulty.dart  # VerbDifficulty {easy, normal, hard} (+ label)
├── theme/
│   └── app_theme.dart     # AppColors (palette bleu ciel / navy / sakura, dégradé primaire, ombre douce) + buildAppTheme()
├── models/
│   ├── phrase.dart        # Modèles Phrase et PhraseDialogLine
│   ├── reading_word.dart  # Modèle ReadingWord (mot du module Lecture)
│   └── verb.dart          # Modèles Verb, VerbForm, VerbFormExample
├── screens/
│   ├── main_shell.dart    # Racine : NavigationBar + IndexedStack (`extendBody: true`), charge phrases, mots de lecture + scores une seule fois (LaunchView pendant le chargement)
│   ├── launch_view.dart   # Écran de chargement : dégradé, branche, logo Hanasō / 話そう, HomeLandscape (prend le relais du lancement natif)
│   ├── home_page.dart     # Accueil : bandeau (logo, salutation, sakura), « Ma progression » (ProgressRing en dégradé, fleur à 100 %), paysage `HomeLandscape` collé en bas
│   ├── phrases/
│   │   ├── phrases_section.dart   # SectionHeader + PillTabBar Quiz / Liste
│   │   ├── phrase_quiz_page.dart  # Onglet Quiz (sélection pondérée, TTS, modes)
│   │   └── phrase_list_page.dart  # Onglet Liste (recherche, saut par catégorie, scores)
│   ├── reading/
│   │   ├── reading_section.dart     # SectionHeader + PillTabBar Facile / Normal / Liste
│   │   ├── reading_choice_page.dart # Onglet Facile (QCM sur le sens)
│   │   ├── reading_recall_page.dart # Onglet Normal (de tête, met à jour le score)
│   │   └── reading_list_page.dart   # Onglet Liste (recherche, groupé par catégorie, scores)
│   ├── settings/
│   │   └── settings_page.dart     # Paramètres : lignes « Réinitialiser le quiz … » + popup de confirmation Oui / Non
│   └── verbs/
│       ├── verbs_section.dart     # Charge verbs.json, SectionHeader + PillTabBar Facile / Normal / Difficile
│       └── verb_quiz_page.dart    # QCM sur les conjugaisons (une instance par difficulté)
└── widgets/
    ├── paper_art.dart     # Moteur des illustrations « papier découpé » : PaperShape / PaperGroup (nombres des SVG repris tels quels, tracés `d` lus par parseSvgPath),
    │                      #   ombres PaperShadow.grande / petite (drawPaper), paperFlower (fleur de cerisier paramétrée), paperCloud, paperGrass, paperPetal, PaperArt / PaperArtFullWidth (CustomPainter, IgnorePointer + ExcludeSemantics + RepaintBoundary)
    ├── decorations.dart   # Décors dessinés d'après hanaso-assets/illustrations/svg (pas d'images) : SakuraBranch, SakuraBloom (fleur à 100 %), OrigamiCrane, Torii, Daruma, Koi, Chochin, Omamori, Sensu (éventail), PetalShower (pétales du « Correct ! »),
    │                      #   HomeLandscape, GardenScene (Paramètres), PhrasesLandscape, ReadingLandscape, VerbsLandscape, SeigaihaPattern, OmamoriCorner, FadedCorner
    ├── ui_kit.dart        # Composants partagés : SectionHeader, LandscapeBackdrop (paysage en bas, derrière le contenu), WaveCorner (vagues de coin teintables), PillTabBar, SoftCard, WaveCard (carte de liste à vagues, rose + sakura si dépliée), FrostButton, ResultButtons, SpeakButton (40 × 40), ScoreRing, ProgressRing,
    │                      #   ChoiceCard (+ ChoiceState), PromptCard (bleue, décor optionnel) + PromptText (texte principal centré, à 8 px au moins de l'objet : réduit jusqu'à 75 %, puis lignes équilibrées coupées de préférence après « / »), InfoBlock (objet décoratif `trailing` optionnel), SearchField, CategoryTitle, FeedbackBox (pétales si correct, daruma si raté)
    ├── phrase_card.dart   # Ligne de liste en WaveCard (ScoreRing, écoute, chevron qui déplie contexte/dialogue) + PhraseDialogView
    └── reading_word_views.dart  # ReadingPrompt (mot en grand, chōchin suspendu) + ReadingAnswer (correction) + readingCategoryStyle (icône/couleur par catégorie)
```

## Données (assets/phrases.json)
- Structure : objet JSON avec des catégories comme clés (`"Base"`, etc.)
- Chaque catégorie contient un tableau d'objets phrase
- Champs d'une phrase : `japanese`, `romanji`, `french`, `context` (optionnel), `dialog` (optionnel)
- Un dialog est un tableau d'objets avec `japanese`, `romanji`, `french`

## Données (assets/verbs.json)
- Structure : objet JSON avec l'id romanji du verbe comme clé (ex: `"taberu"`, `"iku"`)
- Chaque verbe contient : `japanese` (forme dictionnaire), `romanji`, `french` (infinitif, ex: "Manger"), `forms` (objet)
- Clés de forms : `past_polite`, `past_casual`, `negative_polite`, `negative_casual`, `want`, `progressive`, `permission`, `potential`, `imperative`, `try` (libellés FR via `VerbForm.label`)
- Chaque form contient : `japanese`, `romanji`, `ending`, `ending_romanji`, `french` (phrase conjuguée, ex: "J'ai mangé (poli)"), `register` (optionnel, défaut: "neutre"), `example` (objet)
- `ending` / `ending_romanji` : terminaison qui donne la forme, présente telle quelle en fin de mot (ponctuation finale ignorée). Suffixe officiel (ました, ません, ない, たい, られる, ろ) ; pour les formes en た/て des verbes godan, inclut le changement phonétique (った, んだ, した, ってる…) ; potentiel/impératif godan : kana en -e (める, め) ; できる entier pour する
- Chaque example contient : `japanese`, `romanji`, `french`

## Données (assets/reading.json)
- Structure : objet JSON avec des catégories comme clés (`"Transport"`, `"Directions"`, `"Lieux"`, `"Restaurant"`)
- Chaque catégorie contient un tableau de mots : `japanese`, `romanji`, `french`, `context` (optionnel, « où on le voit »)

## Logique du quiz de phrases (PhraseQuizPage)
- **Un seul sens** : Français → Japonais (pas de sélecteur de mode, pas de JP → FR ni de mixte)
- **Affichage** : `PromptCard` décorée d'une grue en origami (« Comment dit-on en japonais ? » + phrase française) + « Voir la réponse » (`FrostButton`) ; une fois dévoilé : rappel de la phrase française, carte réponse blanche unie (japonais, romanji, écoute, Contexte, Dialogue) et `ResultButtons`
- **Score** : chaque phrase a un score de -5 à +5 (persisté dans SharedPreferences sous la clé `phrasePerformance` via `PerformanceRepository`), détenu par `MainShell` et partagé avec l'Accueil, le Quiz et la Liste
- **Sélection pondérée** : poids = `(5 - score).clamp(1, 10)` — les phrases mal maîtrisées apparaissent plus souvent
- **Clé unique phrase** : `"$japanese|$romanji|$french"`
- Boutons "Réussi" / "Raté" après avoir dévoilé la réponse (mettent à jour le score) ; le score est une série : réussi → `max(score, 0) + 1`, raté → `min(score, 0) - 1`
- TTS japonais (vitesse 0.45, pitch 1.0), à la demande : icône « Écouter » à droite du japonais de la réponse et de chaque ligne de dialogue

## Accueil (HomePage)
- Bandeau + carte « Ma progression » uniquement : pas de raccourcis vers les modules (la `NavigationBar` du bas suffit)
- Stats des phrases et de la lecture (`_ProgressCard`) : maîtrisées (score ≥ 4 = 4 réussites d'affilée), en cours, à revoir (score ≤ -2 = 2 ratés d'affilée)
- Anneaux de progression = part des éléments maîtrisés ; « N à revoir » affiché sous l'anneau si > 0

## Logique du quiz de verbes (VerbQuizPage)
- **Format** : QCM à 4 choix (japonais + romanji) ; la difficulté est choisie via les onglets de l'AppBar (`VerbDifficulty.label`, Normal par défaut) ; contenu scrollable, bouton « Suivant » (`FrostButton`) fixé en bas, masqué (place réservée, `Visibility(maintainSize)`) tant qu'on n'a pas répondu
- **Facile** : « Comment dit-on... » + infinitif français (ex: "Venir"), carte décorée d'un torii → trouver le verbe brut parmi 4 verbes ; la correction montre les formes courantes (`_commonForms` : passé poli, négatif poli, progressif, vouloir)
- **Normal** (défaut) : verbe en petit (japonais + romanji sur la même ligne, français en dessous) + phrase conjuguée en français en grand (sans « (poli) »/« (familier) ») + chips forme et registre coloré (poli bleu, familier orange, neutre masqué) → distracteurs pris d'abord dans la même famille de formes (`_formFamilies` : passé/négatif poli/familier, formes en -te, vouloir/potentiel/impératif)
- **Difficile** : phrase conjuguée en français + chips forme/registre seulement → 4 verbes différents à la même forme
- **Choix** : `ChoiceCard` en deux colonnes (`leading` japonais | romanji + détail après réponse)
- **Après réponse** : vert/rouge sur les choix, détail de chaque choix, feedback `FeedbackBox` (scroll automatique, chip de la forme dans le bandeau) avec la bonne réponse (terminaison `ending`/`ending_romanji` en gras couleur primaire dans le mot, aussi sur chaque choix) ; sauf en facile : `InfoBlock` « Terminaison » (〜ました -mashita + verbe au dictionnaire) puis `InfoBlock` « Exemple » ; en facile : sens + formes courantes
- TTS uniquement à la demande (pas de lecture automatique) : bouton « Écouter » dans le feedback, à côté de la bonne réponse et de l'exemple (sauf en facile)
- Pas de score persisté pour les verbes

## Module Lecture (reconnaissance visuelle)
- **Objectif** : reconnaître d'un coup d'œil les kanji et mots vus partout au Japon (panneaux, gares, magasins, menus)
- **Onglets** : Facile / Normal / Liste ; mot affiché en grand (`ReadingPrompt`, chōchin suspendu en haut à droite = « enseigne ») ; correction commune (`ReadingAnswer` : romanji, français, « Où on le voit », bouton écouter)
- **Facile** : QCM, mot → 4 sens en français (après réponse, chaque choix passe en deux colonnes « mot | romanji + sens »), distracteurs pris d'abord dans la même catégorie (sans doublon de sens) ; pas de lecture audio automatique ; bouton « Suivant » fixé en bas, masqué tant qu'on n'a pas répondu ; ne met pas à jour le score
- **Normal** : de tête, mot seul → « Voir la réponse » (`FrostButton`) → Réussi / Raté ; sélection pondérée (même formule que les phrases, jamais deux fois le même mot d'affilée)
- **Liste** : recherche (français, romanji, japonais), groupée par catégorie, tuile icône de catégorie (`readingCategoryStyle`) + mot + romanji + sens + contexte + TTS + `ScoreRing`
- **Score** : même série -5 à +5 que les phrases, mis à jour uniquement en Normal, persisté sous `readingPerformance` (`PerformanceRepository.reading`) ; clé unique `"$japanese|$romanji"`

## Paramètres (SettingsPage)
- Section « Progression » : une ligne par quiz avec score (« Réinitialiser le quiz Phrases », « Réinitialiser le quiz Lecture ») → `AlertDialog` Oui / Non → si Oui, remise à zéro via `MainShell._resetScores` + SnackBar ; petit jardin `GardenScene` (étang, pas japonais, cerisier, lanterne en pierre) collé en bas de l'écran
- Seul endroit où l'on réinitialise les scores (plus de bouton reset dans les en-têtes des modules)

## Navigation
- **MainShell** : `NavigationBar` en bas + `IndexedStack` (l'état de chaque onglet est conservé)
- **Onglets** (`AppSection`) : Accueil (défaut) / Phrases / Verbes / Lecture / Paramètres
- **Bouton retour** : `PopScope` dans MainShell → revient à l'Accueil depuis un autre onglet, ne quitte l'app que depuis l'Accueil
- **En-tête des modules** (`SectionHeader`) : flèche retour (`onBack` → Accueil, passé par MainShell), titre, actions, branche de sakura qui part du vrai bord haut de l'écran, derrière la barre d'état (comme sur l'Accueil et le lancement) ; barre d'état transparente à icônes foncées (`AnnotatedRegion` dans `main.dart`)
- **Phrases** : `PillTabBar` Quiz / Liste ; **Verbes** : `PillTabBar` Facile / Normal / Difficile ; **Lecture** : `PillTabBar` Facile / Normal / Liste (TabBar stylée en pilule, `AutomaticKeepAliveClientMixin` sur les onglets)
- **Ajouter un module** : nouvelle valeur dans `AppSection` + cas dans `MainShell._buildSection` ; max 5 onglets (déjà atteint : il faudra déplacer Paramètres, ex. icône sur l'Accueil)
- Pas de tiroir, pas de navigation nommée, pas de `Navigator.push` entre modules

## Design (UI)
- Inspiré d'un moodboard « Japon doux » : fond bleu ciel (`AppColors.background`), cartes blanches arrondies (18–22), texte navy, onglets `PillTabBar` et boutons d'action `FrostButton` (Voir la réponse, Suivant) en pilule « givrée » (`AppColors.frostGradient`) avec vagues dans les coins, Raté/Réussi (`ResultButtons`) en pilules givrées teintées rouge/verte (pastille ✗/✓, vagues colorées dans le coin extérieur)
- Rendu « papier découpé » : pas de contour sur les cartes, réponses neutres, recherche, onglets et boutons, mais `AppColors.paperShadow` (deux ombres bleu nuit) ; `paperShadowLight` pour les boutons audio et pastilles d'icône, `tabShadow` pour l'onglet actif, `navBarShadow` pour la barre du bas
- Couleurs lisibles : vert `success` #23863F, rouge `error` #D93F45 ; chips « Familier » `familiarText`/`familiarSoft`, chips de forme et « Poli » `chipBlueText`/`chipBlueSoft`
- Rōmaji toujours en `AppColors.primary`, graisse 600 (terminaison mise en avant : radical 400 + terminaison 700 ; phrases d'exemple : 400) ; libellés des formes courantes en `muted` ; mot de la question en navy
- QCM : `ChoiceCard` blanche, après réponse fond vert/rouge doux + contour 1 px (`successChoiceBorder`/`errorChoiceBorder`, en `foregroundDecoration` : le contenu ne bouge pas) + pastille ✓/✗ à droite (mêmes pastilles que `ResultButtons`) ; `FeedbackBox` = bandeau coloré à vagues (« Correct ! » avec pétales `PetalShower` qui dépassent de la carte / « Raté ! » avec petit daruma penché, qui disparaît s'il manque de place) + corps blanc, contour 1 px `successCardBorder`/`errorCardBorder`, « Réponse correcte : » si raté ; réponses Verbes sur une ligne (`FittedBox` scaleDown)
- Décors japonais dessinés (`widgets/decorations.dart`, moteur `paper_art.dart`) : aplats superposés avec ombres douces, convertis depuis `hanaso-assets/illustrations/svg/` (les PNG du dossier servent de modèles de comparaison, pas d'assets) ; sakura + vagues dans les en-têtes, sakura dans les cartes de question, vagues dans les cartes de liste (`WaveCard`), vagues seigaiha estompées (`FadedCorner`), placement fixe (jamais aléatoire) :
  - cartes de question (`PromptCard.extraDecoration`, coin bas droit devant les vagues) : grue (Phrases), torii (Verbes facile), daruma (Verbes normal), carpe koï (Verbes difficile) ; chōchin suspendu sur la carte du mot de Lecture (`hangingDecoration`, mot réduit jusqu'à 50 % sans jamais se couper) ; le texte principal (`PromptText`) garde la place de l'objet des deux côtés
  - cartes de réponse (`InfoBlock.trailing`) : grue à droite du « Contexte » (Phrases), éventail à droite du « Où on le voit » (Lecture normal seulement)
  - `OmamoriCorner` (amulette sur vagues seigaiha) dans le coin bas-droit du feedback Verbes (`FeedbackBox.cornerDecoration`) ; l'exemple garde 70 px à droite et son bouton Écouter suit la phrase japonaise
  - paysages pâles en bas d'écran via `LandscapeBackdrop` (derrière le contenu, ils glissent sous la barre du bas grâce à `extendBody`) : Fuji / torii (Phrases, question et réponse), pagode (Lecture normal ; Lecture facile sur la question seulement, 48 px plus bas), pont (Verbes, question seulement) ; paysage Fuji / lac / pagode / chemin en bas de l'Accueil (`SliverFillRemaining`, défile sur petit écran), jardin avec lanterne en pierre en bas des Paramètres
  - règle : grands décors intégrés en arrière-plan ; petits objets seulement aux places ci-dessus ; pas de bloc rose dans les quiz/réponses (le rose est réservé à la phrase dépliée de la liste)
- Avec `extendBody`, le corps passe sous la barre du bas : chaque page garde son contenu au-dessus avec `SafeArea` ou `MediaQuery.paddingOf(context).bottom`
- Toujours réutiliser `AppColors` et les composants de `ui_kit.dart` plutôt que des couleurs / widgets Material bruts
- Score affiché en anneau (`ScoreRing`, basé sur `ProgressRing`) : % = série de réussites × 20, couleur selon le score, rouge avec « ! » si score négatif, pourcentage orange en `familiarText`, disque blanc sous l'anneau (`ProgressRing.fill`) pour masquer les vagues, fleur de cerisier à 100 % ; anneaux de l'Accueil en dégradé `pillGradient`, en relief, fleur à 100 %

## Conventions de code
- Dart idiomatique, classes immutables avec `const` constructors
- Widgets StatelessWidget quand possible, StatefulWidget sinon
- Pas de state management externe (setState uniquement) ; données partagées remontées dans `MainShell` et passées en paramètres + callbacks
- Écrans organisés par module dans `screens/<module>/`
- Commentaires en français si nécessaire

## Commandes utiles
- `flutter run` — lancer l'app
- `flutter build apk` — build Android
- `flutter analyze` — vérifier le code
- `flutter test` — lancer les tests (aucun test écrit pour l'instant)


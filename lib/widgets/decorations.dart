import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'paper_art.dart';

/// Décors dessinés en « papier découpé » (pas d'images) : branche de sakura,
/// grue, torii, chōchin, omamori, daruma, carpe koï, éventail, fleur et
/// pétales, paysages des écrans ; plus les vagues seigaiha.
/// Les nombres viennent des SVG de la maquette (`hanaso-assets/illustrations/svg/`),
/// rendus par le moteur de `paper_art.dart`.

const _petite = PaperShadow.petite;
const _grande = PaperShadow.grande;
const _ink = Color(0xFF2E3646);
const _vermilion = Color(0xFFDB5145);
const _bark = Color(0xFF6E4C40);

// ---------------------------------------------------------------------------
// Branche de cerisier
// ---------------------------------------------------------------------------

final _branchNodes = <PaperNode>[
  PaperGroup([
    PaperShape.d(
      'M206 11C150 16 90 34 22 56',
      stroke: _bark,
      strokeWidth: 4,
      roundCap: true,
    ),
    PaperShape.d(
      'M126 20C108 10 94 6 78 3M84 33C82 46 72 58 64 70M174 16C170 32 162 44 150 52',
      stroke: _bark,
      strokeWidth: 2.4,
      roundCap: true,
    ),
  ], shadow: _petite),
  paperFlower(
    21,
    57,
    rotate: 8,
    cy: 8.1,
    rx: 5.0,
    ry: 6.3,
    heart: 3.1,
    dot: 1.4,
  ),
  paperFlower(
    46,
    41,
    rotate: 30,
    cy: 5.8,
    rx: 3.6,
    ry: 4.5,
    heart: 2.2,
    dot: 1.0,
  ),
  paperFlower(
    59,
    75,
    rotate: 15,
    cy: 7.5,
    rx: 4.7,
    ry: 5.9,
    heart: 2.9,
    dot: 1.3,
  ),
  paperFlower(80, 3, cy: 7.0, rx: 4.3, ry: 5.4, heart: 2.6, dot: 1.2),
  paperFlower(
    111,
    25,
    rotate: 20,
    cy: 8.7,
    rx: 5.4,
    ry: 6.8,
    heart: 3.3,
    dot: 1.5,
  ),
  paperFlower(
    147,
    55,
    rotate: 5,
    cy: 8.1,
    rx: 5.0,
    ry: 6.3,
    heart: 3.1,
    dot: 1.4,
  ),
  paperFlower(
    185,
    27,
    rotate: 25,
    cy: 6.4,
    rx: 4.0,
    ry: 5.0,
    heart: 2.4,
    dot: 1.1,
  ),
  PaperShape.circle(101, 11, 3, fill: const Color(0xFFE0708F)),
  PaperShape.circle(164, 66, 3, fill: const Color(0xFFE0708F)),
  paperPetal(33, 14, 35),
  paperPetal(6, 83, 35),
  paperPetal(122, 84, 35),
];

/// Branche de cerisier en fleurs, qui part du bord droit (ou gauche si
/// [mirrored]). Taille de référence : 200 × 92.
class SakuraBranch extends StatelessWidget {
  const SakuraBranch({
    super.key,
    this.width = 200,
    this.height,
    this.mirrored = false,
  });

  final double width;
  final double? height;
  final bool mirrored;

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(0, 0, 200, 92),
    nodes: _branchNodes,
    width: width,
    height: height,
    mirrored: mirrored,
  );
}

/// Fleur de cerisier seule (cercle de progression à 100 %). 34 × 36.
class SakuraBloom extends StatelessWidget {
  const SakuraBloom({super.key, this.width = 34});

  final double width;

  static final _nodes = <PaperNode>[
    paperFlower(
      0,
      0,
      rotate: 10,
      cy: 8.1,
      rx: 5.0,
      ry: 6.3,
      heart: 3.1,
      dot: 1.4,
    ),
  ];

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(-17, -17, 34, 36),
    nodes: _nodes,
    width: width,
  );
}

// ---------------------------------------------------------------------------
// Petits objets des cartes
// ---------------------------------------------------------------------------

/// Grue en origami rose (cartes Phrases). 70 × 56.
class OrigamiCrane extends StatelessWidget {
  const OrigamiCrane({super.key, this.width = 70, this.height});

  final double width;
  final double? height;

  static final _nodes = <PaperNode>[
    PaperGroup([
      PaperShape.d('M286 146l-3-5 4-7 5 4z', fill: const Color(0xFFD9688A)),
      PaperShape.d(
        'M284 138L291 135 322 163 302 161z',
        fill: const Color(0xFFE98CA6),
      ),
      PaperShape.d('M304 127L302 160H316z', fill: const Color(0xFFFBD3DE)),
      PaperShape.d('M333 127L314 156 323 162z', fill: const Color(0xFFE98CA6)),
      PaperShape.d('M342 137L322 163 328 164z', fill: const Color(0xFFD9688A)),
      PaperShape.d('M300 161H328L313 171z', fill: const Color(0xFFD9688A)),
    ], shadow: _petite),
  ];

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(278, 122, 70, 56),
    nodes: _nodes,
    width: width,
    height: height,
  );
}

/// Portique torii (carte Verbes facile). 62 × 56.
class Torii extends StatelessWidget {
  const Torii({super.key, this.width = 62, this.height});

  final double width;
  final double? height;

  static final _nodes = <PaperNode>[
    PaperGroup([
      PaperShape.d('M302 90h5v29h-5zM327 90h5v29h-5z', fill: _vermilion),
      PaperShape.d(
        'M294 84h46v5h-46zM295 95h44v4h-44zM314.500 89h5v6h-5z',
        fill: _vermilion,
      ),
      PaperShape.d('M291 78Q317 86 343 78L340 84H294z', fill: _ink),
      PaperShape.d('M300 116h9v6h-9zM326 116h9v6h-9z', fill: _ink),
    ], shadow: _petite),
  ];

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(286, 72, 62, 56),
    nodes: _nodes,
    width: width,
    height: height,
  );
}

/// Daruma (carte Verbes normal, bandeaux « Raté ! »). 64 × 64.
class Daruma extends StatelessWidget {
  const Daruma({super.key, this.width = 64, this.height});

  final double width;
  final double? height;

  static final _nodes = <PaperNode>[
    PaperGroup(
      [
        PaperShape.d(
          'M0-27C17-27 27-14 27 3C27 18 16 25 0 25S-27 18-27 3C-27-14-17-27 0-27Z',
          fill: _vermilion,
        ),
        PaperShape.d(
          'M0-17C12-19 19-12 18-3C17 5 9 8 0 7C-9 8-17 5-18-3C-19-12-12-19 0-17Z',
          fill: const Color(0xFFFFF6EC),
        ),
        PaperShape.d(
          'M-14-9Q-9-15-2-10M14-9Q9-15 2-10',
          stroke: _ink,
          strokeWidth: 3,
          roundCap: true,
        ),
        PaperShape.circle(-7.5, -4, 3.6, fill: Colors.white, stroke: _ink),
        PaperShape.circle(7.5, -4, 3.6, fill: Colors.white, stroke: _ink),
        PaperShape.circle(-7.5, -4, 1.6, fill: _ink),
        PaperShape.circle(7.5, -4, 1.6, fill: _ink),
        PaperShape.d(
          'M-4 3Q0 5 4 3',
          stroke: _vermilion,
          strokeWidth: 1.5,
          roundCap: true,
        ),
        PaperShape.d(
          'M-19 11Q-13 21-5 21M19 11Q13 21 5 21M0 12v9M-5 15h10',
          stroke: const Color(0xFFFBD28E),
          strokeWidth: 2,
          roundCap: true,
        ),
      ],
      dx: 316,
      dy: 158,
      shadow: _grande,
    ),
  ];

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(284, 126, 64, 64),
    nodes: _nodes,
    width: width,
    height: height,
  );
}

/// Carpe koï, déjà inclinée de -38° (carte Verbes difficile). 76 × 74.
class Koi extends StatelessWidget {
  const Koi({super.key, this.width = 76, this.height});

  final double width;
  final double? height;

  static const _peach = Color(0xFFF7B79B);

  static final _nodes = <PaperNode>[
    PaperGroup(
      [
        PaperShape.d(
          'M-19 0C-27-3-32-11-36-9C-36-4-33-1-31 1C-35 4-37 9-35 12C-29 12-24 6-19 3Z',
          fill: _peach,
        ),
        PaperShape.d(
          'M4-8C2-15-3-18-8-17C-7-12-5-9-3-7ZM4 8C2 15-3 18-8 17C-7 12-5 9-3 7Z',
          fill: _peach,
        ),
        PaperShape.d(
          'M30 0C28-8 16-11 5-10C-7-9-15-4-23 1C-15 5-7 9 5 10C16 11 28 8 30 0Z',
          fill: Colors.white,
        ),
        PaperShape.d(
          'M28-4C23-9 17-10 13-10Q10-1 17 4Q24 4 28-4ZM4-10C-3-10-8-7-12-5Q-10 4-2 5Q7 0 4-10ZM-14-3L-22 1-14 4Q-11 0-14-3Z',
          fill: const Color(0xFFE8604A),
        ),
        PaperShape.circle(23, -4.5, 1.3, fill: _ink),
        PaperShape.circle(23, 4.5, 1.3, fill: _ink),
      ],
      dx: 314,
      dy: 108,
      rotate: -38,
      shadow: _grande,
    ),
  ];

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(276, 72, 76, 74),
    nodes: _nodes,
    width: width,
    height: height,
  );
}

/// Lanterne en papier (chōchin) suspendue (cartes Lecture). 54 × 90.
class Chochin extends StatelessWidget {
  const Chochin({super.key, this.width = 54, this.height});

  final double width;
  final double? height;

  static final _nodes = <PaperNode>[
    PaperGroup([
      PaperShape.d('M311 0v10', stroke: _ink, strokeWidth: 1.3),
      PaperShape.rect(290, 13, 42, 56, rx: 15, fill: const Color(0xFFE4645E)),
      PaperShape.rect(303, 13, 16, 56, fill: const Color(0xFFF08D87)),
      PaperShape.d(
        'M290 27h42M290 37h42M290 47h42M290 57h42',
        stroke: const Color(0xFFC94A46),
        strokeWidth: .9,
        opacity: .6,
      ),
      PaperShape.rect(298, 8, 26, 7, rx: 2, fill: _ink),
      PaperShape.rect(300, 67, 22, 6, rx: 2, fill: _ink),
      PaperShape.d('M309.500 73h3v4l2.500 5h-8l2.500-5z', fill: _vermilion),
    ], shadow: _grande),
    paperFlower(
      311,
      41,
      cy: 5.8,
      rx: 3.6,
      ry: 4.5,
      heart: 2.2,
      dot: 1.0,
      petal: Colors.white,
    ),
  ];

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(284, 0, 54, 90),
    nodes: _nodes,
    width: width,
    height: height,
  );
}

/// Amulette omamori, déjà penchée de 16° (correction Verbes). 76 × 100.
class Omamori extends StatelessWidget {
  const Omamori({super.key, this.width = 76, this.height});

  final double width;
  final double? height;

  static const _pink = Color(0xFFF29BB0);

  static final _nodes = <PaperNode>[
    PaperGroup(
      [
        PaperShape.d(
          'M-3-34C-14-52 14-58 9-36',
          stroke: _pink,
          strokeWidth: 3.5,
        ),
        PaperShape.d(
          'M-17-34h34l8 9v52a5 5 0 0 1-5 5h-40a5 5 0 0 1-5-5v-52z',
          fill: const Color(0xFF6E95DB),
        ),
        PaperShape.d(
          'M-15-30h30l6 7v48h-42v-48z',
          stroke: const Color(0xFFC3D8F6),
          strokeWidth: 1.3,
        ),
        PaperShape.d(
          'M-21 25v-8a7 7 0 0 1 14 0a7 7 0 0 1 14 0a7 7 0 0 1 14 0v8z'
          'M-17 25v-6a3 3 0 0 1 6 0v6M-3 25v-6a3 3 0 0 1 6 0v6'
          'M11 25v-6a3 3 0 0 1 6 0v6',
          stroke: const Color(0xFFE6F0FD),
          strokeWidth: 1.3,
        ),
        PaperShape.d('M-10-36q10-4 20 0l-2 6q-8-4-16 0z', fill: _pink),
      ],
      dx: 299,
      dy: 50,
      rotate: 16,
      shadow: _grande,
    ),
    paperFlower(
      299,
      47,
      rotate: 16,
      cy: 7.5,
      rx: 4.7,
      ry: 5.9,
      heart: 2.9,
      dot: 1.3,
      petal: const Color(0xFFFBDCE5),
    ),
  ];

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(262, -8, 76, 100),
    nodes: _nodes,
    width: width,
    height: height,
  );
}

/// Éventail (sensu) bleu à fleurs (réponse Lecture normal). 78 × 52.
class Sensu extends StatelessWidget {
  const Sensu({super.key, this.width = 78, this.height});

  final double width;
  final double? height;

  static const _dark = Color(0xFF6E95DB);
  static const _light = Color(0xFF86A9E4);
  static const _tipDark = Color(0xFFC3D8F6);
  static const _tipLight = Color(0xFFDCE8FA);

  static final _nodes = <PaperNode>[
    PaperGroup([
      PaperShape.d(
        'M35 46L21 38.3M35 46L23.2 35.2M35 46L26.1 32.7M35 46L29.4 31'
        'M35 46L33.1 30.1M35 46L36.9 30.1M35 46L40.6 31M35 46L43.9 32.7'
        'M35 46L46.8 35.2M35 46L49 38.3',
        stroke: _bark,
        strokeWidth: 1.6,
        roundCap: true,
      ),
      PaperShape.d('M-0.2 31.8L4.1 23.9L23.6 37.9L22 40.8Z', fill: _dark),
      PaperShape.d('M4.1 23.9L10.2 17.2L25.9 35.4L23.6 37.9Z', fill: _light),
      PaperShape.d('M10.2 17.2L17.6 12.2L28.6 33.5L25.9 35.4Z', fill: _dark),
      PaperShape.d('M17.6 12.2L26.1 9.1L31.7 32.4L28.6 33.5Z', fill: _light),
      PaperShape.d('M26.1 9.1L35 8L35 32L31.7 32.4Z', fill: _dark),
      PaperShape.d('M35 8L43.9 9.1L38.3 32.4L35 32Z', fill: _light),
      PaperShape.d('M43.9 9.1L52.4 12.2L41.4 33.5L38.3 32.4Z', fill: _dark),
      PaperShape.d('M52.4 12.2L59.8 17.2L44.1 35.4L41.4 33.5Z', fill: _light),
      PaperShape.d('M59.8 17.2L65.9 23.9L46.4 37.9L44.1 35.4Z', fill: _dark),
      PaperShape.d('M65.9 23.9L70.2 31.8L48 40.8L46.4 37.9Z', fill: _light),
      PaperShape.d('M-0.2 31.8L4.1 23.9L7.8 26.5L3.9 33.5Z', fill: _tipDark),
      PaperShape.d('M4.1 23.9L10.2 17.2L13.1 20.6L7.8 26.5Z', fill: _tipLight),
      PaperShape.d('M10.2 17.2L17.6 12.2L19.7 16.2L13.1 20.6Z', fill: _tipDark),
      PaperShape.d('M17.6 12.2L26.1 9.1L27.1 13.4L19.7 16.2Z', fill: _tipLight),
      PaperShape.d('M26.1 9.1L35 8L35 12.5L27.1 13.4Z', fill: _tipDark),
      PaperShape.d('M35 8L43.9 9.1L42.9 13.4L35 12.5Z', fill: _tipLight),
      PaperShape.d('M43.9 9.1L52.4 12.2L50.3 16.2L42.9 13.4Z', fill: _tipDark),
      PaperShape.d(
        'M52.4 12.2L59.8 17.2L56.9 20.6L50.3 16.2Z',
        fill: _tipLight,
      ),
      PaperShape.d('M59.8 17.2L65.9 23.9L62.2 26.5L56.9 20.6Z', fill: _tipDark),
      PaperShape.d(
        'M65.9 23.9L70.2 31.8L66.1 33.5L62.2 26.5Z',
        fill: _tipLight,
      ),
      PaperShape.circle(35, 46, 2.6, fill: const Color(0xFFF29BB0)),
      paperFlower(
        27,
        23.5,
        rotate: 10,
        cy: 4.1,
        rx: 2.5,
        ry: 3.1,
        heart: 1.4,
        petal: const Color(0xFFFBDCE5),
        shadow: PaperShadow.none,
      ),
      paperFlower(
        45,
        26,
        rotate: 30,
        cy: 2.9,
        rx: 1.8,
        ry: 2.2,
        heart: 1.0,
        petal: const Color(0xFFFBDCE5),
        shadow: PaperShadow.none,
      ),
    ], shadow: _petite),
  ];

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(-4, 4, 78, 52),
    nodes: _nodes,
    width: width,
    height: height,
  );
}

/// Pétales et petites fleurs autour du bandeau « Correct ! ». Pleine
/// largeur d'écran (390 × 92 sur la maquette).
class PetalShower extends StatelessWidget {
  const PetalShower({super.key, required this.width});

  final double width;

  static const _rose = Color(0xFFF8B4C6);
  static const _pale = Color(0xFFFBD0DB);
  static const _deep = Color(0xFFF29BB2);

  static PaperGroup _petal(
    double x,
    double y,
    double rotate,
    double scale,
    Color fill,
  ) => PaperGroup(
    [
      PaperShape.d(
        'M-6 0C-4-4 2-5 6-1.500L4.500 0 6 1.500C2 5-4 4-6 0Z',
        fill: fill,
      ),
    ],
    dx: x,
    dy: y,
    rotate: rotate,
    scaleX: scale,
    shadow: _petite,
  );

  static final _nodes = <PaperNode>[
    _petal(62, 334, 20, 0.9, _rose),
    _petal(112, 337, -30, 1, _pale),
    _petal(150, 328, 15, 0.8, _deep),
    _petal(186, 350, 40, 1.1, _rose),
    _petal(206, 373, -20, 0.9, _pale),
    _petal(236, 341, -50, 1, _deep),
    _petal(251, 366, 25, 1.1, _rose),
    _petal(180, 378, 10, 0.7, _pale),
    _petal(300, 331, -15, 0.9, _deep),
    _petal(335, 336, 35, 0.7, _rose),
    _petal(12, 362, 70, 0.9, _pale),
    _petal(379, 362, -60, 1, _deep),
    _petal(376, 394, 20, 0.8, _rose),
    _petal(15, 398, -20, 0.7, _pale),
    paperFlower(
      23,
      335,
      rotate: 10,
      cy: 7.0,
      rx: 4.3,
      ry: 5.4,
      heart: 2.6,
      dot: 1.2,
    ),
    paperFlower(
      41,
      328,
      rotate: 30,
      cy: 4.6,
      rx: 2.9,
      ry: 3.6,
      heart: 1.8,
      dot: 0.8,
      petal: _pale,
    ),
    paperFlower(
      367,
      333,
      rotate: 20,
      cy: 6.4,
      rx: 4.0,
      ry: 5.0,
      heart: 2.4,
      dot: 1.1,
    ),
    paperFlower(
      222,
      357,
      cy: 4.1,
      rx: 2.5,
      ry: 3.1,
      heart: 1.5,
      dot: 0.7,
      petal: _pale,
    ),
  ];

  @override
  Widget build(BuildContext context) => PaperArt(
    viewBox: const Rect.fromLTWH(0, 316, 390, 92),
    nodes: _nodes,
    width: width,
  );
}

// ---------------------------------------------------------------------------
// Paysages (pleine largeur, en bas des écrans)
// ---------------------------------------------------------------------------

/// Pagode à quatre toits, couleurs au choix (pâle ou vive).
PaperGroup _pagoda({
  required double dx,
  required double dy,
  required double scale,
  required Color spire,
  required Color body,
  required Color window,
  required Color roof,
  required Color base,
}) => PaperGroup(
  [
    PaperShape.d(
      'M-1.500-190h3v42h-3zM-7-180H7v3H-7zM-7-172H7v3H-7zM-7-164H7v3H-7z',
      fill: spire,
    ),
    PaperShape.rect(-24, -140, 48, 26, fill: body),
    PaperShape.d(
      'M-13.200000000000001 -131h10.8v12h-10.8zM2.4000000000000004 -131h10.8v12h-10.8z',
      fill: window,
    ),
    PaperShape.d(
      'M-38 -149Q-22 -144 -18 -150H18Q22 -144 38 -149Q30 -135 24 -135H-24Q-30 -135 -38 -149Z',
      fill: roof,
    ),
    PaperShape.rect(-28, -106, 56, 26, fill: body),
    PaperShape.d(
      'M-15.400000000000002 -97h12.6v12h-12.6zM2.8000000000000003 -97h12.6v12h-12.6z',
      fill: window,
    ),
    PaperShape.d(
      'M-42 -115Q-26 -110 -22 -116H22Q26 -110 42 -115Q34 -101 28 -101H-28Q-34 -101 -42 -115Z',
      fill: roof,
    ),
    PaperShape.rect(-32, -72, 64, 26, fill: body),
    PaperShape.d(
      'M-17.6 -63h14.4v12h-14.4zM3.2 -63h14.4v12h-14.4z',
      fill: window,
    ),
    PaperShape.d(
      'M-46 -81Q-30 -76 -26 -82H26Q30 -76 46 -81Q38 -67 32 -67H-32Q-38 -67 -46 -81Z',
      fill: roof,
    ),
    PaperShape.rect(-36, -38, 72, 26, fill: body),
    PaperShape.d(
      'M-19.8 -29h16.2v12h-16.2zM3.6 -29h16.2v12h-16.2z',
      fill: window,
    ),
    PaperShape.d(
      'M-50 -47Q-34 -42 -30 -48H30Q34 -42 50 -47Q42 -33 36 -33H-36Q-42 -33 -50 -47Z',
      fill: roof,
    ),
    PaperShape.rect(-46, -12, 92, 12, fill: base),
  ],
  dx: dx,
  dy: dy,
  scaleX: scale,
);

/// Paysage de l'Accueil : Fuji, nuages, lac, colline à pagode et chemin.
/// Pleine largeur (390 × 354 sur la maquette). Sert aussi à l'écran de
/// chargement.
class HomeLandscape extends StatelessWidget {
  const HomeLandscape({super.key});

  static const viewBox = Rect.fromLTWH(0, 436, 390, 354);

  static final _nodes = <PaperNode>[
    PaperShape.d(
      'M-10 566C40 552 90 556 140 566V600H-10ZM250 560C300 528 350 530 400 548V600H250Z',
      fill: const Color(0xFFBDD6F0),
      shadow: _grande,
    ),
    PaperShape.d(
      'M10 584C78 545 116 490 144 448Q155 441 166 446Q177 441 188 448C214 490 252 545 316 584Z',
      fill: const Color(0xFF8FB2E3),
      shadow: _grande,
    ),
    PaperShape.d(
      'M104 501C118 484 132 466 144 448Q155 441 166 446Q177 441 188 448C197 462 206 475 216 488'
      'Q200 502 191 494C182 480 172 478 164 490Q152 516 145 500C136 484 126 490 118 497Z',
      fill: Colors.white,
      shadow: _petite,
    ),
    paperCloud(34, 572, 0.65, fill: Colors.white),
    paperCloud(86, 576, 0.79, fill: Colors.white),
    paperCloud(191, 574, 0.98, fill: Colors.white),
    PaperShape.rect(0, 581, 390, 200, fill: const Color(0xFFD6EBDD)),
    PaperShape.d(
      'M-6 582H255C300 582 300 600 280 620C250 660 200 684 120 684C70 684 30 680 -6 671Z',
      fill: const Color(0xFFB9D7F3),
      stroke: Colors.white,
      strokeWidth: 2.5,
      shadow: _grande,
    ),
    PaperShape.d(
      'M20 590H250C214 616 196 640 180 679Q168 660 156 672Q136 684 122 682C96 650 62 612 20 590Z',
      fill: const Color(0xFFA3C5EC),
    ),
    for (final d in const [
      'M39 612h39',
      'M171 604h32',
      'M93 640h47',
      'M47 663h27',
      'M140 671h24',
    ])
      PaperShape.d(
        d,
        stroke: Colors.white,
        strokeWidth: 1.8,
        roundCap: true,
        opacity: .85,
      ),
    PaperShape.d(
      'M150 722C200 640 250 592 310 592C350 590 380 594 400 600V790H150Z',
      fill: const Color(0xFFBADFCA),
      shadow: _grande,
    ),
    PaperShape.d(
      'M-10 716C70 700 150 706 215 738V790H-10Z',
      fill: const Color(0xFFA9D7BD),
      shadow: _grande,
    ),
    PaperShape.d(
      'M312 594H341C346 640 292 690 288 790H172C230 720 322 680 312 594Z',
      fill: const Color(0xFFF5E7CC),
      stroke: const Color(0xFFE8D0A2),
      strokeWidth: 1.5,
      shadow: _grande,
    ),
    PaperShape.ellipse(325, 620, 6, 2.7, fill: const Color(0xFFE5CFA6)),
    PaperShape.ellipse(308, 655, 9, 4.0, fill: const Color(0xFFE5CFA6)),
    PaperShape.ellipse(269, 702, 12, 5.4, fill: const Color(0xFFE5CFA6)),
    PaperShape.ellipse(234, 749, 15, 6.8, fill: const Color(0xFFE5CFA6)),
    PaperGroup([
      _pagoda(
        dx: 328,
        dy: 594,
        scale: 0.6,
        spire: _ink,
        body: _vermilion,
        window: const Color(0xFFFBDDB0),
        roof: _ink,
        base: const Color(0xFF8E93A0),
      ),
    ], shadow: _grande),
    paperGrass(28, 737),
    paperGrass(118, 713),
    paperGrass(188, 752),
    paperGrass(242, 643),
    paperGrass(371, 643),
    paperGrass(359, 756),
    paperPetal(195, 550, -25),
    paperPetal(70, 628, 20),
    paperPetal(156, 659, -15),
    paperPetal(242, 679, -35),
    paperPetal(117, 737, 40),
  ];

  @override
  Widget build(BuildContext context) =>
      PaperArtFullWidth(viewBox: viewBox, nodes: _nodes);
}

/// Petit jardin des Paramètres : collines, prairie, étang, cerisier en fleurs,
/// lanterne en pierre, rochers et fleurs. Pleine largeur (390 × 200).
class GardenScene extends StatelessWidget {
  const GardenScene({super.key});

  static PaperGroup _whiteFlower(double x, double y) => paperFlower(
    x,
    y,
    cy: 3.5,
    rx: 2.2,
    ry: 2.7,
    heart: 1.3,
    dot: 0.6,
    petal: Colors.white,
  );

  static PaperGroup _tinyFlower(double x, double y) =>
      paperFlower(x, y, cy: 2.9, rx: 1.8, ry: 2.2, heart: 1.1, dot: 0.5);

  static final _nodes = <PaperNode>[
    PaperShape.d(
      'M-10 676C50 640 130 650 200 680H-10Z',
      fill: const Color(0xFFC3DAF1),
      shadow: _grande,
    ),
    PaperShape.d(
      'M150 677C220 630 330 630 400 652V690H150Z',
      fill: const Color(0xFFB7D1EE),
      shadow: _grande,
    ),
    PaperShape.d(
      'M-10 680C100 674 280 680 400 674V790H-10Z',
      fill: const Color(0xFFD0E8D8),
      shadow: _grande,
    ),
    PaperShape.ellipse(
      195,
      735,
      90,
      25,
      fill: const Color(0xFFF1F7F0),
      shadow: _grande,
    ),
    PaperShape.ellipse(195, 735, 85, 21, fill: const Color(0xFFBBDAF5)),
    PaperShape.d(
      'M163 727h24M202 739h32M234 729h16',
      stroke: Colors.white,
      strokeWidth: 1.5,
      roundCap: true,
    ),
    PaperShape.ellipse(140, 739, 9, 3, fill: const Color(0xFF8CC7A2)),
    PaperShape.ellipse(242, 745, 9, 3, fill: const Color(0xFF8CC7A2)),
    paperFlower(142, 737, cy: 3.5, rx: 2.2, ry: 2.7, heart: 1.3, dot: 0.6),
    PaperShape.ellipse(51, 757, 31, 4.5, fill: const Color(0xFFA5D3B7)),
    PaperGroup([
      PaperShape.d(
        'M41 754C40 720 42 690 50 660L59 664C52 692 48 722 51 754Z',
        fill: _bark,
      ),
      PaperShape.d(
        'M45 706L25 683M50 692L86 668',
        stroke: _bark,
        strokeWidth: 4.5,
      ),
    ], shadow: _grande),
    PaperShape.circle(
      63,
      632,
      33,
      fill: const Color(0xFFF9CBD6),
      shadow: _grande,
    ),
    PaperShape.circle(
      31,
      648,
      27,
      fill: const Color(0xFFF6B3C5),
      shadow: _grande,
    ),
    PaperShape.circle(
      101,
      646,
      27,
      fill: const Color(0xFFF6B3C5),
      shadow: _grande,
    ),
    PaperShape.circle(
      78,
      616,
      23,
      fill: const Color(0xFFFBD9E1),
      shadow: _grande,
    ),
    PaperShape.circle(
      16,
      665,
      19,
      fill: const Color(0xFFF9CBD6),
      shadow: _grande,
    ),
    PaperShape.circle(
      117,
      661,
      17,
      fill: const Color(0xFFF9CBD6),
      shadow: _grande,
    ),
    _whiteFlower(70, 612),
    _whiteFlower(47, 628),
    _whiteFlower(86, 641),
    _whiteFlower(27, 653),
    PaperGroup([
      PaperShape.d('M300 707h24l8 32h-40z', fill: const Color(0xFF8596B8)),
      PaperShape.rect(293, 678, 38, 27, fill: const Color(0xFF9FB1CF)),
      PaperShape.rect(299, 684, 26, 17, fill: const Color(0xFFF5A04C)),
      PaperShape.circle(312, 692.5, 6, fill: const Color(0xFFFFD97A)),
      PaperShape.d(
        'M312 684v17M299 692.500h26',
        stroke: const Color(0xFF7C8CAD),
        strokeWidth: 1.3,
      ),
      PaperShape.rect(288, 704, 48, 6, rx: 3, fill: const Color(0xFFA9BAD6)),
      PaperShape.d(
        'M266 675Q296 670 303 659H321Q328 670 358 675L355 680H269Z',
        fill: const Color(0xFFA9BAD6),
      ),
      PaperShape.d(
        'M305 657h14v-3h-3q2-3-4-7q-6 4-4 7h-3z',
        fill: const Color(0xFF8596B8),
      ),
    ], shadow: _grande),
    PaperShape.ellipse(
      294,
      737,
      13,
      7,
      fill: const Color(0xFFA3B1CC),
      shadow: _petite,
    ),
    PaperShape.ellipse(
      332,
      737,
      13,
      7,
      fill: const Color(0xFFA3B1CC),
      shadow: _petite,
    ),
    PaperShape.ellipse(
      281,
      741,
      8,
      5,
      fill: const Color(0xFFB4C0D8),
      shadow: _petite,
    ),
    PaperShape.ellipse(
      344,
      741,
      8,
      5,
      fill: const Color(0xFFB4C0D8),
      shadow: _petite,
    ),
    PaperShape.ellipse(
      312,
      739,
      16,
      7,
      fill: const Color(0xFFB4C0D8),
      shadow: _petite,
    ),
    PaperShape.ellipse(
      300,
      753,
      10,
      4,
      fill: const Color(0xFFC9D3E4),
      shadow: _petite,
    ),
    PaperShape.ellipse(
      275,
      760,
      10,
      4,
      fill: const Color(0xFFC9D3E4),
      shadow: _petite,
    ),
    PaperShape.ellipse(
      242,
      770,
      13,
      5,
      fill: const Color(0xFFC9D3E4),
      shadow: _petite,
    ),
    PaperShape.d(
      'M264 746q0-10 8-14M344 730q-1-6-5-11M347 730q0-8 4-12M350 732q3-6 10-5',
      stroke: const Color(0xFF8CC7A2),
      strokeWidth: 2.5,
      roundCap: true,
    ),
    paperFlower(273, 730, cy: 4.1, rx: 2.5, ry: 3.1, heart: 1.5, dot: 0.7),
    _tinyFlower(266, 734),
    _tinyFlower(284, 733),
    paperGrass(15, 767),
    paperGrass(117, 767),
    paperGrass(359, 767),
    paperPetal(132, 632, 35),
    paperPetal(179, 648, 10),
    paperPetal(156, 673, -25),
    paperPetal(117, 697, 60),
    paperPetal(86, 718, -40),
  ];

  @override
  Widget build(BuildContext context) => PaperArtFullWidth(
    viewBox: const Rect.fromLTWH(0, 590, 390, 200),
    nodes: _nodes,
  );
}

/// Paysage pâle du quiz Phrases : Fuji, nuages, collines et torii
/// (390 × 234).
class PhrasesLandscape extends StatelessWidget {
  const PhrasesLandscape({super.key});

  static final _nodes = <PaperNode>[
    PaperShape.d(
      'M60 720C115 690 145 618 170 580Q181 573 192 579Q203 573 214 580C240 620 274 690 330 720Z',
      fill: const Color(0xFFD8E7F6),
      shadow: _grande,
    ),
    PaperShape.d(
      'M148 616C157 601 164 589 170 580Q181 573 192 579Q203 573 214 580C221 590 228 602 236 615'
      'Q224 624 214 612Q203 628 192 614Q180 630 170 614Q160 624 148 616Z',
      fill: const Color(0xFFF6FAFE),
    ),
    paperCloud(26, 642, 0.81),
    paperCloud(266, 618, 0.88),
    PaperShape.d(
      'M-10 690C60 650 140 672 210 690C280 706 340 672 400 660V800H-10Z',
      fill: const Color(0xFFCDE0F3),
      shadow: _grande,
    ),
    PaperGroup(
      [
        PaperShape.d(
          'M-19-34h6v34h-6zM13-34h6v34h-6zM-27-42h54v6h-54zM-25-28h50v5h-50zM-31-50Q0-42 31-50L28-43H-28z',
          fill: const Color(0xFFC2D9F0),
        ),
      ],
      dx: 330,
      dy: 683,
      scaleX: 0.8,
      shadow: _petite,
    ),
    PaperShape.d(
      'M-10 728C90 700 220 742 400 706V800H-10Z',
      fill: const Color(0xFFC2D9F0),
      shadow: _grande,
    ),
  ];

  @override
  Widget build(BuildContext context) => PaperArtFullWidth(
    viewBox: const Rect.fromLTWH(0, 566, 390, 234),
    nodes: _nodes,
  );
}

/// Paysage pâle des quiz Lecture : collines, nuages et pagode (390 × 260).
class ReadingLandscape extends StatelessWidget {
  const ReadingLandscape({super.key});

  static final _nodes = <PaperNode>[
    PaperShape.d(
      'M-10 660C50 600 100 610 160 650C220 596 300 590 400 640V800H-10Z',
      fill: const Color(0xFFE2EDF9),
      shadow: _grande,
    ),
    paperCloud(38, 606, 0.71),
    paperCloud(196, 588, 0.85),
    PaperGroup([
      _pagoda(
        dx: 76,
        dy: 694,
        scale: 0.72,
        spire: const Color(0xFFC2D9F0),
        body: const Color(0xFFCDE0F3),
        window: const Color(0xFFF6FAFE),
        roof: const Color(0xFFC2D9F0),
        base: const Color(0xFFC2D9F0),
      ),
    ], shadow: _grande),
    PaperShape.d(
      'M-10 690C80 664 190 700 260 684C320 670 360 676 400 668V800H-10Z',
      fill: const Color(0xFFCDE0F3),
      shadow: _grande,
    ),
    PaperShape.d(
      'M-10 728C120 744 250 700 400 724V800H-10Z',
      fill: const Color(0xFFC2D9F0),
      shadow: _grande,
    ),
  ];

  @override
  Widget build(BuildContext context) => PaperArtFullWidth(
    viewBox: const Rect.fromLTWH(0, 540, 390, 260),
    nodes: _nodes,
  );
}

/// Paysage pâle des quiz Verbes : collines, nuages, eau et petit pont
/// japonais (390 × 190).
class VerbsLandscape extends StatelessWidget {
  const VerbsLandscape({super.key});

  static const _bridge = Color(0xFFB3CEEC);

  static final _nodes = <PaperNode>[
    PaperShape.d(
      'M-10 676C60 636 130 644 200 672C270 640 340 634 400 656V800H-10Z',
      fill: const Color(0xFFE2EDF9),
      shadow: _grande,
    ),
    paperCloud(34, 672, 0.67),
    paperCloud(268, 664, 0.77),
    PaperShape.d('M-10 708H400V800H-10Z', fill: const Color(0xFFE9F2FC)),
    PaperShape.d(
      'M128 726h34M206 734h40M168 743h24',
      stroke: const Color(0xFFF6FAFE),
      strokeWidth: 2.4,
      roundCap: true,
    ),
    PaperShape.d(
      'M-10 694C40 684 88 700 120 724C130 736 126 760 110 800H-10Z',
      fill: const Color(0xFFCDE0F3),
      shadow: _grande,
    ),
    PaperShape.d(
      'M400 690C352 684 306 700 274 724C264 736 268 760 284 800H400Z',
      fill: const Color(0xFFCDE0F3),
      shadow: _grande,
    ),
    PaperGroup([
      PaperShape.d('M146 700h5v44h-5zM239 700h5v44h-5z', fill: _bridge),
      PaperShape.d(
        'M88 720Q195 640 302 720L302 731Q195 657 88 731Z',
        fill: _bridge,
      ),
      PaperShape.d(
        'M96.2 691.6h4V716.6h-4zM95.2 689.1h6v3h-6zM128.5 672.9h4V697.9h-4z'
        'M127.5 670.4h6v3h-6zM160.7 661.7h4V686.7h-4zM159.7 659.2h6v3h-6z'
        'M193.0 658.0h4V683.0h-4zM192.0 655.5h6v3h-6zM225.3 661.7h4V686.7h-4z'
        'M224.3 659.2h6v3h-6zM257.5 672.9h4V697.9h-4zM256.5 670.4h6v3h-6z'
        'M289.8 691.6h4V716.6h-4zM288.8 689.1h6v3h-6z',
        fill: _bridge,
      ),
      PaperShape.d(
        'M92 706.5Q195 630.5 298 706.5',
        stroke: _bridge,
        strokeWidth: 3,
      ),
    ], shadow: _grande),
    PaperShape.d(
      'M-10 742C100 722 230 762 400 736V800H-10Z',
      fill: const Color(0xFFC2D9F0),
      shadow: _grande,
    ),
  ];

  @override
  Widget build(BuildContext context) => PaperArtFullWidth(
    viewBox: const Rect.fromLTWH(0, 610, 390, 190),
    nodes: _nodes,
  );
}

// ---------------------------------------------------------------------------
// Vagues seigaiha et compositions
// ---------------------------------------------------------------------------

/// Motif de vagues japonaises (seigaiha), à poser en fond de carte.
class SeigaihaPattern extends StatelessWidget {
  const SeigaihaPattern({
    super.key,
    this.width = 140,
    this.height = 70,
    this.color = AppColors.primaryLight,
    this.fill = Colors.white,
    this.radius = 16,
  });

  final double width;
  final double height;
  final Color color;
  final Color fill;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ClipRect(
        child: CustomPaint(
          size: Size(width, height),
          painter: _SeigaihaPainter(color, fill, radius),
        ),
      ),
    );
  }
}

class _SeigaihaPainter extends CustomPainter {
  _SeigaihaPainter(this.color, this.fill, this.radius);

  final Color color;
  final Color fill;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final background = Paint()..color = fill;
    var row = 0;
    for (var y = 0.0; y <= size.height + radius; y += radius / 2, row++) {
      final offset = row.isOdd ? radius : 0.0;
      for (
        var x = -radius + offset;
        x <= size.width + radius;
        x += radius * 2
      ) {
        final center = Offset(x, y);
        canvas.drawCircle(center, radius, background);
        for (final f in const [1.0, 0.72, 0.44]) {
          canvas.drawCircle(center, radius * f, stroke);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SeigaihaPainter old) =>
      old.color != color || old.fill != fill || old.radius != radius;
}

/// Coin décoratif : omamori (déjà penché) posé sur des vagues seigaiha
/// estompées. Amulette à 18 px du bord droit et 8 px du bas.
class OmamoriCorner extends StatelessWidget {
  const OmamoriCorner({super.key, this.width = 130, this.height = 108});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: FadedCorner(
                child: Opacity(
                  opacity: 0.55,
                  child: SeigaihaPattern(
                    width: width,
                    height: height * 0.5,
                    radius: height * 0.13,
                  ),
                ),
              ),
            ),
            const Positioned(right: 18, bottom: 8, child: Omamori()),
          ],
        ),
      ),
    );
  }
}

/// Fond le décor vers le haut-gauche, pour qu'il n'ait pas de bord net.
class FadedCorner extends StatelessWidget {
  const FadedCorner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => const RadialGradient(
        center: Alignment.bottomRight,
        radius: 1.1,
        colors: [Colors.white, Colors.transparent],
        stops: [0.35, 1],
      ).createShader(rect),
      child: child,
    );
  }
}

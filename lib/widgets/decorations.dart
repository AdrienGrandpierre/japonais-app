import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Décors dessinés (pas d'images) : branche de sakura, vagues seigaiha,
/// mont Fuji, pagode, torii, grue en origami, chōchin, omamori, lanterne en pierre,
/// jardin des Paramètres.

/// Branche de cerisier en fleurs, qui part du bord droit (ou gauche si [mirrored]).
class SakuraBranch extends StatelessWidget {
  const SakuraBranch({
    super.key,
    this.width = 150,
    this.height = 70,
    this.mirrored = false,
  });

  final double width;
  final double height;
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size(width, height),
        painter: _SakuraBranchPainter(mirrored),
      ),
    );
  }
}

class _SakuraBranchPainter extends CustomPainter {
  _SakuraBranchPainter(this.mirrored);

  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (mirrored) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }

    final branch = Paint()
      ..color = AppColors.branch
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final main = Path()
      ..moveTo(w * 1.02, h * 0.12)
      ..quadraticBezierTo(w * 0.6, h * 0.2, w * 0.12, h * 0.62);
    canvas.drawPath(main, branch..strokeWidth = max(2.2, h * 0.045));

    final twigs = [
      Path()
        ..moveTo(w * 0.62, h * 0.22)
        ..quadraticBezierTo(w * 0.52, h * 0.08, w * 0.4, h * 0.04),
      Path()
        ..moveTo(w * 0.42, h * 0.36)
        ..quadraticBezierTo(w * 0.38, h * 0.62, w * 0.3, h * 0.82),
      Path()
        ..moveTo(w * 0.85, h * 0.16)
        ..quadraticBezierTo(w * 0.82, h * 0.45, w * 0.72, h * 0.6),
    ];
    for (final twig in twigs) {
      canvas.drawPath(twig, branch..strokeWidth = max(1.2, h * 0.025));
    }

    final r = h * 0.13;
    const flowers = [
      (0.12, 0.62, 1.0),
      (0.4, 0.04, 0.9),
      (0.3, 0.82, 0.95),
      (0.72, 0.6, 1.05),
      (0.55, 0.28, 1.1),
      (0.9, 0.3, 0.85),
      (0.24, 0.45, 0.75),
    ];
    for (final (dx, dy, scale) in flowers) {
      _drawFlower(canvas, Offset(w * dx, h * dy), r * scale, dx * 7);
    }

    final bud = Paint()..color = AppColors.sakuraDeep;
    canvas.drawCircle(Offset(w * 0.5, h * 0.12), r * 0.28, bud);
    canvas.drawCircle(Offset(w * 0.8, h * 0.72), r * 0.25, bud);

    // Pétales qui tombent.
    final petal = Paint()..color = AppColors.sakura.withValues(alpha: 0.8);
    for (final (dx, dy) in const [(0.05, 0.9), (0.6, 0.92), (0.18, 0.15)]) {
      canvas.save();
      canvas.translate(w * dx, h * dy);
      canvas.rotate(0.6);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 0.7, height: r * 0.4),
        petal,
      );
      canvas.restore();
    }
  }

  void _drawFlower(Canvas canvas, Offset center, double r, double rotation) {
    final petal = Paint()..color = AppColors.sakura;
    final edge = Paint()
      ..color = AppColors.sakuraDeep.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    for (var i = 0; i < 5; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(rotation + i * 2 * pi / 5);
      final rect = Rect.fromCenter(
        center: Offset(0, -r * 0.55),
        width: r * 0.8,
        height: r * 1.0,
      );
      canvas.drawOval(rect, petal);
      canvas.drawOval(rect, edge);
      canvas.restore();
    }
    canvas.drawCircle(center, r * 0.22, Paint()..color = AppColors.sakuraDeep);
    canvas.drawCircle(
      center,
      r * 0.1,
      Paint()..color = const Color(0xFFF7D774),
    );
  }

  @override
  bool shouldRepaint(_SakuraBranchPainter old) => old.mirrored != mirrored;
}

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

/// Paysage de l'Accueil : mont Fuji enneigé, collines et nuages.
class FujiLandscape extends StatelessWidget {
  const FujiLandscape({super.key, this.width = 200, this.height = 100});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: Size(width, height), painter: _FujiPainter()),
    );
  }
}

class _FujiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Offset p(double u, double v) => Offset(w * u, h * v);

    // Montagne : pentes concaves, sommet aplati avec un léger cratère.
    final mountain = Path()
      ..moveTo(w * 0.04, h * 0.92)
      ..quadraticBezierTo(w * 0.30, h * 0.55, w * 0.45, h * 0.07)
      ..quadraticBezierTo(w * 0.485, h * 0.02, w * 0.52, h * 0.06)
      ..quadraticBezierTo(w * 0.555, h * 0.02, w * 0.59, h * 0.07)
      ..quadraticBezierTo(w * 0.74, h * 0.55, w * 1.0, h * 0.92)
      ..close();
    canvas.drawPath(
      mountain,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7FA6DE), Color(0xFFB8D1F1)],
        ).createShader(Offset.zero & size),
    );

    canvas.save();
    canvas.clipPath(mountain);

    // Collines plus sombres au pied de la montagne.
    final ridges = Paint()
      ..color = const Color(0xFF6A92D0).withValues(alpha: 0.3);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.08, h * 0.95)
        ..cubicTo(w * 0.24, h * 0.70, w * 0.34, h * 0.57, w * 0.42, h * 0.57)
        ..cubicTo(w * 0.52, h * 0.57, w * 0.64, h * 0.72, w * 0.84, h * 0.95)
        ..close(),
      ridges,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.46, h * 0.95)
        ..cubicTo(w * 0.56, h * 0.74, w * 0.65, h * 0.61, w * 0.73, h * 0.61)
        ..cubicTo(w * 0.81, h * 0.61, w * 0.90, h * 0.72, w * 1.0, h * 0.85)
        ..lineTo(w, h * 0.95)
        ..close(),
      ridges,
    );

    // Neige : bord inférieur arrondi avec des coulées vers le bas.
    const edge = [
      (1.0, 0.44),
      (0.80, 0.44),
      (0.72, 0.30),
      (0.66, 0.36),
      (0.61, 0.44),
      (0.57, 0.31),
      (0.53, 0.29),
      (0.50, 0.40),
      (0.47, 0.50),
      (0.44, 0.38),
      (0.40, 0.33),
      (0.34, 0.45),
      (0.0, 0.47),
    ];
    final snow = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w * edge.first.$1, h * edge.first.$2);
    for (var i = 1; i < edge.length - 1; i++) {
      final (u, v) = edge[i];
      final (nu, nv) = edge[i + 1];
      snow.quadraticBezierTo(w * u, h * v, w * (u + nu) / 2, h * (v + nv) / 2);
    }
    snow
      ..lineTo(w * edge.last.$1, h * edge.last.$2)
      ..close();
    canvas.drawPath(
      snow,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [Colors.white, Color(0xFFE2EBF8)],
        ).createShader(Rect.fromPoints(p(0.4, 0), p(0.7, 0.5))),
    );
    canvas.drawPath(
      snow,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(0.8, w * 0.004)
        ..color = const Color(0xFF9DB9E6),
    );
    canvas.restore();

    // Fin liseré bleu autour de la montagne.
    canvas.drawPath(
      mountain,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(0.8, w * 0.005)
        ..color = const Color(0xFF8FB0E2),
    );

    // Nuages : gauche, droite, puis celui du premier plan.
    _cloud(canvas, size, p(0.21, 0.96), w * 0.25);
    _cloud(canvas, size, p(0.77, 0.99), w * 0.34);
    _cloud(canvas, size, p(0.39, 1.0), w * 0.27);
  }

  /// Nuage à bosses, base plate en [base] (centre bas), largeur [cw].
  void _cloud(Canvas canvas, Size size, Offset base, double cw) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            base.dx - cw * 0.48,
            base.dy - cw * 0.16,
            base.dx + cw * 0.48,
            base.dy,
          ),
          Radius.circular(cw * 0.08),
        ),
      );
    for (final (dx, dy, r) in const [
      (-0.32, -0.13, 0.17),
      (-0.10, -0.25, 0.24),
      (0.17, -0.20, 0.21),
      (0.36, -0.10, 0.13),
    ]) {
      path.addOval(
        Rect.fromCircle(
          center: Offset(base.dx + cw * dx, base.dy + cw * dy),
          radius: cw * r,
        ),
      );
    }
    final top = base.dy - cw * 0.5;
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.white, Color(0xFFD5E3F6)],
          stops: [0, 0.45, 1],
        ).createShader(Rect.fromLTRB(0, top, size.width, base.dy)),
    );
  }

  @override
  bool shouldRepaint(_FujiPainter old) => false;
}

/// Ardoise des toits (pagode, kasagi du torii) et rouge vermillon.
const _roofTop = Color(0xFF4B5163);
const _roofBottom = Color(0xFF32363F);
const _vermilion = Color(0xFFDD5148);
const _vermilionShade = Color(0xFFC4433B);

/// Pagode à quatre étages : toits ardoise relevés, murs rouges, fenêtres crème.
class Pagoda extends StatelessWidget {
  const Pagoda({super.key, this.width = 70, this.height = 100});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: Size(width, height), painter: _PagodaPainter()),
    );
  }
}

class _PagodaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final dark = Paint()..color = _roofBottom;

    // Flèche (sōrin) et ses anneaux.
    canvas.drawRect(
      Rect.fromLTRB(cx - w * 0.018, 0, cx + w * 0.018, h * 0.2),
      dark,
    );
    for (var i = 0; i < 4; i++) {
      final y = h * (0.05 + i * 0.035);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, y),
            width: w * (0.10 + i * 0.015),
            height: h * 0.012,
          ),
          const Radius.circular(1),
        ),
        dark,
      );
    }

    const roofTops = [0.19, 0.385, 0.575, 0.765];
    final t = h * 0.085;

    // Murs puis fenêtres (sous les toits).
    for (var i = 0; i < roofTops.length; i++) {
      final top = h * roofTops[i] + t * 0.8;
      final bottom = i + 1 < roofTops.length
          ? h * roofTops[i + 1] + t * 0.3
          : h * 0.92;
      final half = w * (0.23 + i * 0.02);
      canvas.drawRect(
        Rect.fromLTRB(cx - half, top, cx + half, bottom),
        Paint()..color = _vermilion,
      );
      canvas.drawRect(
        Rect.fromLTRB(cx + half * 0.62, top, cx + half, bottom),
        Paint()..color = _vermilionShade,
      );
      // Deux carreaux crème côte à côte.
      final winH = h * 0.065;
      final winY = (top + bottom) / 2 + t * 0.15 - winH / 2;
      for (final side in [-1, 1]) {
        canvas.drawRect(
          Rect.fromLTWH(
            side < 0 ? cx - w * 0.135 : cx + w * 0.01,
            winY,
            w * 0.125,
            winH,
          ),
          Paint()..color = const Color(0xFFF7DDB6),
        );
      }
    }

    // Toits aux pointes relevées, de plus en plus larges vers le bas.
    for (var i = 0; i < roofTops.length; i++) {
      _drawRoof(canvas, cx, h * roofTops[i], w * (0.34 + i * 0.055), t);
    }

    // Socle en pierre.
    canvas.drawRect(
      Rect.fromLTRB(w * 0.1, h * 0.92, w * 0.9, h),
      Paint()..color = const Color(0xFF9A9FA9),
    );
    canvas.drawRect(
      Rect.fromLTRB(w * 0.1, h * 0.975, w * 0.9, h),
      Paint()..color = const Color(0xFF80858F),
    );
  }

  void _drawRoof(Canvas canvas, double cx, double y0, double hw, double t) {
    final roof = Path()
      ..moveTo(cx - hw, y0)
      // Dessus : pointes relevées, faîte plat au centre.
      ..quadraticBezierTo(
        cx - hw * 0.7,
        y0 + t * 0.45,
        cx - hw * 0.4,
        y0 + t * 0.3,
      )
      ..lineTo(cx + hw * 0.4, y0 + t * 0.3)
      ..quadraticBezierTo(cx + hw * 0.7, y0 + t * 0.45, cx + hw, y0)
      // Dessous : avant-toit épais qui remonte vers les pointes.
      ..lineTo(cx + hw * 0.95, y0 + t * 0.5)
      ..quadraticBezierTo(cx + hw * 0.65, y0 + t * 1.2, cx, y0 + t * 1.2)
      ..quadraticBezierTo(
        cx - hw * 0.65,
        y0 + t * 1.2,
        cx - hw * 0.95,
        y0 + t * 0.5,
      )
      ..close();
    canvas.drawPath(
      roof,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_roofTop, _roofBottom],
        ).createShader(Rect.fromLTRB(cx - hw, y0, cx + hw, y0 + t * 1.15)),
    );
  }

  @override
  bool shouldRepaint(_PagodaPainter old) => false;
}

/// Portail torii : kasagi ardoise aux pointes relevées, structure vermillon.
class Torii extends StatelessWidget {
  const Torii({super.key, this.width = 60, this.height = 50});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: Size(width, height), painter: _ToriiPainter()),
    );
  }
}

class _ToriiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final red = Paint()..color = _vermilion;
    final shade = Paint()..color = _vermilionShade;
    final dark = Paint()..color = _roofBottom;

    // Piliers légèrement évasés, ombrés à droite.
    for (final (top, bottom) in const [
      ((0.20, 0.29), (0.18, 0.29)),
      ((0.71, 0.80), (0.71, 0.82)),
    ]) {
      final pillar = Path()
        ..moveTo(w * top.$1, h * 0.2)
        ..lineTo(w * top.$2, h * 0.2)
        ..lineTo(w * bottom.$2, h * 0.9)
        ..lineTo(w * bottom.$1, h * 0.9)
        ..close();
      canvas.drawPath(pillar, red);
      final split = (top.$1 + top.$2) / 2 + (top.$2 - top.$1) * 0.2;
      final splitBottom =
          (bottom.$1 + bottom.$2) / 2 + (bottom.$2 - bottom.$1) * 0.2;
      canvas.drawPath(
        Path()
          ..moveTo(w * split, h * 0.2)
          ..lineTo(w * top.$2, h * 0.2)
          ..lineTo(w * bottom.$2, h * 0.9)
          ..lineTo(w * splitBottom, h * 0.9)
          ..close(),
        shade,
      );
      // Socle noir (kamaki).
      final mid = (bottom.$1 + bottom.$2) / 2;
      canvas.drawRect(
        Rect.fromLTRB(w * (mid - 0.08), h * 0.87, w * (mid + 0.08), h),
        dark,
      );
    }

    // Traverse basse (nuki), qui dépasse des piliers.
    canvas.drawRect(Rect.fromLTRB(w * 0.09, h * 0.37, w * 0.91, h * 0.46), red);
    canvas.drawRect(
      Rect.fromLTRB(w * 0.09, h * 0.43, w * 0.91, h * 0.46),
      shade,
    );
    // Plaque centrale (gakuzuka).
    canvas.drawRect(Rect.fromLTRB(w * 0.46, h * 0.22, w * 0.54, h * 0.38), red);
    // Poutre rouge sous le kasagi (shimaki).
    canvas.drawRect(Rect.fromLTRB(w * 0.07, h * 0.13, w * 0.93, h * 0.24), red);
    canvas.drawRect(
      Rect.fromLTRB(w * 0.07, h * 0.21, w * 0.93, h * 0.24),
      shade,
    );

    // Kasagi : poutre ardoise courbe, pointes relevées.
    final kasagi = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(w * 0.5, h * 0.17, w, 0)
      ..lineTo(w * 0.96, h * 0.09)
      ..quadraticBezierTo(w * 0.5, h * 0.205, w * 0.04, h * 0.09)
      ..close();
    canvas.drawPath(
      kasagi,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_roofTop, _roofBottom],
        ).createShader(Rect.fromLTRB(0, 0, w, h * 0.16)),
    );
  }

  @override
  bool shouldRepaint(_ToriiPainter old) => false;
}

/// Verts tendres du paysage de l'Accueil.
const _grassLight = Color(0xFFDDEFE3);
const _grass = Color(0xFFC6E3D0);
const _grassDeep = Color(0xFFADD5BC);

/// Paysage de l'Accueil : Fuji au bord d'un lac (avec son reflet), colline
/// avec pagode et chemin qui y monte. S'étire sur toute la largeur.
class HomeLandscape extends StatelessWidget {
  const HomeLandscape({super.key});

  /// Ligne d'horizon (rive du fond du lac), en fraction de la hauteur.
  static const _horizon = 0.5;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AspectRatio(
        aspectRatio: 1.0,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            final hz = h * _horizon;
            final fujiW = w * 0.78;
            final fujiH = fujiW * 0.48;
            final fujiLeft = w * 0.02;
            final pagodaW = w * 0.2;
            final pagodaH = pagodaW * 1.45;
            final fuji = FujiLandscape(width: fujiW, height: fujiH);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _LandscapeBackPainter(_horizon)),
                ),
                Positioned(left: fujiLeft, top: hz - fujiH * 0.98, child: fuji),
                Positioned.fill(
                  child: CustomPaint(painter: _LakePainter(_horizon)),
                ),
                // Reflet du Fuji, découpé à la forme du lac.
                Positioned.fill(
                  child: ClipPath(
                    clipper: _LakeClipper(_horizon),
                    child: Stack(
                      children: [
                        Positioned(
                          left: fujiLeft,
                          top: hz - fujiH * 0.02,
                          child: Opacity(
                            opacity: 0.28,
                            child: Transform.flip(flipY: true, child: fuji),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(painter: _LandscapeFrontPainter(_horizon)),
                ),
                Positioned(
                  left: w * 0.84 - pagodaW / 2,
                  top: h * 0.535 - pagodaH,
                  child: Pagoda(width: pagodaW, height: pagodaH),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Contour du lac, partagé entre le dessin et le découpage du reflet.
Path _lakePath(Size size, double horizon) {
  final w = size.width;
  final h = size.height;
  final hz = h * horizon;
  return Path()
    ..moveTo(0, hz)
    ..lineTo(w * 0.62, hz)
    ..cubicTo(w * 0.80, hz, w * 0.83, hz + h * 0.10, w * 0.70, hz + h * 0.17)
    ..cubicTo(w * 0.55, h * 0.77, w * 0.25, h * 0.79, 0, h * 0.73)
    ..close();
}

class _LakeClipper extends CustomClipper<Path> {
  const _LakeClipper(this.horizon);

  final double horizon;

  @override
  Path getClip(Size size) => _lakePath(size, horizon);

  @override
  bool shouldReclip(_LakeClipper old) => old.horizon != horizon;
}

/// Prairie et collines lointaines (derrière le Fuji).
class _LandscapeBackPainter extends CustomPainter {
  const _LandscapeBackPainter(this.horizon);

  final double horizon;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final hz = h * horizon;

    // Collines bleutées au loin, de part et d'autre du Fuji.
    canvas.drawPath(
      Path()
        ..moveTo(-w * 0.05, hz)
        ..quadraticBezierTo(w * 0.12, hz - h * 0.10, w * 0.34, hz)
        ..close(),
      Paint()..color = const Color(0xFFC3DAEE),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.52, hz)
        ..cubicTo(
          w * 0.66,
          hz - h * 0.14,
          w * 0.90,
          hz - h * 0.16,
          w * 1.05,
          hz - h * 0.04,
        )
        ..lineTo(w * 1.05, hz)
        ..close(),
      Paint()..color = const Color(0xFFB9D3EC),
    );

    // Prairie sous l'horizon.
    canvas.drawRect(
      Rect.fromLTRB(0, hz - 1, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_grassLight, _grass],
        ).createShader(Rect.fromLTRB(0, hz, w, h)),
    );
  }

  @override
  bool shouldRepaint(_LandscapeBackPainter old) => old.horizon != horizon;
}

/// Eau du lac, rive claire et petites rides.
class _LakePainter extends CustomPainter {
  const _LakePainter(this.horizon);

  final double horizon;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final hz = h * horizon;
    final lake = _lakePath(size, horizon);
    canvas.drawPath(
      lake,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD3E6F8), Color(0xFFA7C9EC)],
        ).createShader(Rect.fromLTRB(0, hz, w, h * 0.78)),
    );
    canvas.drawPath(
      lake,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, w * 0.006)
        ..color = Colors.white.withValues(alpha: 0.8),
    );

    final ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = max(1.2, w * 0.004)
      ..strokeCap = StrokeCap.round;
    for (final (x, y, len) in const [
      (0.10, 0.58, 0.10),
      (0.44, 0.56, 0.08),
      (0.24, 0.65, 0.12),
      (0.52, 0.68, 0.09),
      (0.12, 0.71, 0.07),
      (0.36, 0.73, 0.06),
    ]) {
      canvas.drawLine(
        Offset(w * x, h * y),
        Offset(w * (x + len), h * y),
        ripple,
      );
    }
  }

  @override
  bool shouldRepaint(_LakePainter old) => old.horizon != horizon;
}

/// Colline de la pagode, chemin, herbe du premier plan et pétales.
class _LandscapeFrontPainter extends CustomPainter {
  const _LandscapeFrontPainter(this.horizon);

  final double horizon;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final grassShader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [_grass, _grassDeep],
    ).createShader(Rect.fromLTRB(0, h * 0.5, w, h));

    // Colline de la pagode : monte en pente douce depuis le bas à gauche.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.28, h * 1.02)
        ..cubicTo(w * 0.42, h * 0.80, w * 0.56, h * 0.58, w * 0.72, h * 0.535)
        ..cubicTo(w * 0.80, h * 0.515, w * 0.90, h * 0.515, w * 1.05, h * 0.56)
        ..lineTo(w * 1.05, h * 1.02)
        ..close(),
      Paint()..shader = grassShader,
    );

    // Herbe du premier plan, sur toute la largeur.
    canvas.drawPath(
      Path()
        ..moveTo(-w * 0.05, h * 0.86)
        ..quadraticBezierTo(w * 0.22, h * 0.78, w * 0.50, h * 0.88)
        ..quadraticBezierTo(w * 0.78, h * 0.97, w * 1.05, h * 0.90)
        ..lineTo(w * 1.05, h * 1.02)
        ..lineTo(-w * 0.05, h * 1.02)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_grass, _grassDeep],
        ).createShader(Rect.fromLTRB(0, h * 0.78, w, h)),
    );

    // Chemin sinueux : large au premier plan, il monte jusqu'à la pagode.
    final path = Path()
      ..moveTo(w * 0.44, h * 1.02)
      ..cubicTo(w * 0.56, h * 0.84, w * 0.82, h * 0.74, w * 0.80, h * 0.535)
      ..lineTo(w * 0.87, h * 0.535)
      ..cubicTo(w * 0.90, h * 0.70, w * 0.72, h * 0.82, w * 0.74, h * 1.02)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF2E3C6), Color(0xFFF8EEDB)],
        ).createShader(Rect.fromLTRB(0, h * 0.54, w, h)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, w * 0.004)
        ..color = const Color(0xFFE2CA9F),
    );

    // Pas japonais (pierres plates) sur le chemin.
    final stone = Paint()..color = const Color(0xFFE6D3AE);
    for (final (x, y, sw) in const [
      (0.60, 0.93, 0.075),
      (0.69, 0.81, 0.06),
      (0.79, 0.69, 0.045),
      (0.835, 0.60, 0.032),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * x, h * y),
          width: w * sw,
          height: w * sw * 0.45,
        ),
        stone,
      );
    }

    // Touffes d'herbe : brins courbes qui s'écartent du centre.
    final blade = Paint()..color = const Color(0xFF94C7A7);
    for (final (x, y, s) in const [
      (0.07, 0.90, 1.0),
      (0.30, 0.84, 0.8),
      (0.48, 0.94, 1.1),
      (0.62, 0.66, 0.7),
      (0.95, 0.66, 0.8),
      (0.92, 0.95, 1.0),
    ]) {
      final bx = w * x;
      final by = h * y;
      final unit = w * 0.03 * s;
      for (final (lean, tall) in const [
        (-1.0, 0.7),
        (-0.45, 1.0),
        (0.1, 1.2),
        (0.6, 0.95),
        (1.0, 0.65),
      ]) {
        final tip = Offset(bx + unit * lean, by - unit * tall * 1.3);
        canvas.drawPath(
          Path()
            ..moveTo(bx - unit * 0.12, by)
            ..quadraticBezierTo(bx, by - unit * tall * 0.6, tip.dx, tip.dy)
            ..quadraticBezierTo(
              bx + unit * 0.1,
              by - unit * tall * 0.5,
              bx + unit * 0.12,
              by,
            )
            ..close(),
          blade,
        );
      }
    }

    // Pétales de sakura portés par le vent et sur l'eau.
    final petal = Paint()..color = AppColors.sakura;
    for (final (x, y, angle) in const [
      (0.18, 0.62, 0.4),
      (0.40, 0.70, -0.3),
      (0.30, 0.90, 0.8),
      (0.62, 0.75, -0.6),
      (0.90, 0.40, 0.2),
      (0.50, 0.42, -0.5),
    ]) {
      canvas.save();
      canvas.translate(w * x, h * y);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: w * 0.022,
          height: w * 0.012,
        ),
        petal,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LandscapeFrontPainter old) => old.horizon != horizon;
}

/// Fleur de sakura à cinq pétales (motif des lanternes et de l'omamori).
void _drawSakuraFlower(
  Canvas canvas,
  Offset center,
  double r, {
  Color petal = Colors.white,
  Color heart = AppColors.sakuraDeep,
}) {
  final paint = Paint()..color = petal;
  for (var i = 0; i < 5; i++) {
    final a = -pi / 2 + i * 2 * pi / 5;
    canvas.drawCircle(
      center + Offset(cos(a), sin(a)) * r * 0.55,
      r * 0.45,
      paint,
    );
  }
  canvas.drawCircle(center, r * 0.22, Paint()..color = heart);
}

/// Grue en origami rose : facettes en trois tons, cou à gauche, queue à droite.
class OrigamiCrane extends StatelessWidget {
  const OrigamiCrane({super.key, this.width = 60, this.height = 46});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: Size(width, height), painter: _CranePainter()),
    );
  }
}

class _CranePainter extends CustomPainter {
  static const _light = Color(0xFFFAD3DE);
  static const _mid = Color(0xFFF4AFC2);
  static const _deep = Color(0xFFE8869F);
  static const _shadow = Color(0xFFD96C8A);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    void facet(List<(double, double)> pts, Color color) {
      final path = Path()..moveTo(w * pts.first.$1, h * pts.first.$2);
      for (final p in pts.skip(1)) {
        path.lineTo(w * p.$1, h * p.$2);
      }
      canvas.drawPath(path..close(), Paint()..color = color);
    }

    // Aile arrière (derrière le corps), plus sombre.
    facet([(0.50, 0.56), (0.84, 0.04), (0.68, 0.58)], _deep);
    // Queue, relevée vers la droite.
    facet([(0.64, 0.62), (0.99, 0.24), (0.74, 0.66)], _mid);
    facet([(0.70, 0.64), (0.99, 0.24), (0.74, 0.66)], _deep);
    // Cou et tête repliée.
    facet([(0.30, 0.66), (0.07, 0.20), (0.40, 0.60)], _mid);
    facet([(0.34, 0.63), (0.07, 0.20), (0.40, 0.60)], _deep);
    facet([(0.07, 0.20), (0.0, 0.34), (0.12, 0.26)], _shadow);
    // Corps en losange : moitié haute claire, basse ombrée.
    facet([(0.28, 0.64), (0.50, 0.50), (0.74, 0.64)], _mid);
    facet([(0.28, 0.64), (0.74, 0.64), (0.50, 0.84)], _shadow);
    // Aile avant, grande, en deux facettes.
    facet([(0.40, 0.60), (0.34, 0.0), (0.52, 0.58)], _light);
    facet([(0.52, 0.58), (0.34, 0.0), (0.64, 0.60)], _mid);

    // Plis marqués d'un trait clair.
    final fold = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 0.8;
    canvas.drawLine(Offset(w * 0.34, 0), Offset(w * 0.52, h * 0.58), fold);
    canvas.drawLine(
      Offset(w * 0.28, h * 0.64),
      Offset(w * 0.74, h * 0.64),
      fold,
    );
  }

  @override
  bool shouldRepaint(_CranePainter old) => false;
}

/// Lanterne en papier (chōchin) suspendue : corps rouge rosé à nervures,
/// fleur de sakura, coiffes sombres et pompon.
class Chochin extends StatelessWidget {
  const Chochin({super.key, this.width = 34, this.height = 58});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: Size(width, height), painter: _ChochinPainter()),
    );
  }
}

class _ChochinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final dark = Paint()..color = _roofBottom;

    // Cordon de suspension.
    canvas.drawLine(
      Offset(cx, 0),
      Offset(cx, h * 0.12),
      Paint()
        ..color = _roofBottom
        ..strokeWidth = 1.2,
    );

    // Corps arrondi, plus clair au centre.
    final bodyRect = Rect.fromLTRB(w * 0.04, h * 0.15, w * 0.96, h * 0.85);
    final body = RRect.fromRectAndRadius(
      bodyRect,
      Radius.elliptical(w * 0.46, h * 0.2),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFD9544F), Color(0xFFF59292), Color(0xFFD9544F)],
        ).createShader(bodyRect),
    );
    // Nervures horizontales du papier.
    canvas.save();
    canvas.clipRRect(body);
    final rib = Paint()
      ..color = const Color(0xFFA83A36).withValues(alpha: 0.35)
      ..strokeWidth = 0.8;
    for (var i = 1; i < 7; i++) {
      final y = bodyRect.top + bodyRect.height * i / 7;
      canvas.drawLine(Offset(bodyRect.left, y), Offset(bodyRect.right, y), rib);
    }
    canvas.restore();

    _drawSakuraFlower(
      canvas,
      Offset(cx, h * 0.5),
      w * 0.2,
      petal: Colors.white.withValues(alpha: 0.92),
    );

    // Coiffes haute et basse.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(cx - w * 0.28, h * 0.10, cx + w * 0.28, h * 0.18),
        const Radius.circular(2),
      ),
      dark,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(cx - w * 0.24, h * 0.82, cx + w * 0.24, h * 0.89),
        const Radius.circular(2),
      ),
      dark,
    );
    // Pompon.
    canvas.drawRect(
      Rect.fromLTRB(cx - w * 0.04, h * 0.89, cx + w * 0.04, h * 0.94),
      dark,
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx - w * 0.07, h)
        ..lineTo(cx, h * 0.93)
        ..lineTo(cx + w * 0.07, h)
        ..close(),
      Paint()..color = _vermilion,
    );
  }

  @override
  bool shouldRepaint(_ChochinPainter old) => false;
}

/// Amulette omamori : sachet bleu aux coins du haut arrondis, liseré clair,
/// fleur de sakura au centre, vagues en bas, cordon rose et petit nœud.
class Omamori extends StatelessWidget {
  const Omamori({super.key, this.width = 52, this.height = 80});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: Size(width, height), painter: _OmamoriPainter()),
    );
  }
}

class _OmamoriPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final top = h * 0.26;

    // Cordon : boucle rose au-dessus du sachet.
    canvas.drawPath(
      Path()
        ..moveTo(cx - w * 0.06, top + h * 0.02)
        ..cubicTo(
          cx - w * 0.36,
          h * 0.0,
          cx + w * 0.36,
          h * 0.0,
          cx + w * 0.06,
          top + h * 0.02,
        ),
      Paint()
        ..color = const Color(0xFFF59AAE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );

    // Sachet.
    final bagRect = Rect.fromLTRB(w * 0.04, top, w * 0.96, h);
    final bag = RRect.fromRectAndCorners(
      bagRect,
      topLeft: Radius.circular(w * 0.2),
      topRight: Radius.circular(w * 0.2),
      bottomLeft: Radius.circular(w * 0.08),
      bottomRight: Radius.circular(w * 0.08),
    );
    canvas.drawRRect(
      bag,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7FA6E6), Color(0xFF5D88D4)],
        ).createShader(bagRect),
    );
    // Liseré intérieur clair.
    final inner = bag.deflate(w * 0.07);
    canvas.drawRRect(
      inner,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.025,
    );

    _drawSakuraFlower(
      canvas,
      Offset(cx, top + (h - top) * 0.4),
      w * 0.21,
      petal: const Color(0xFFFDE6EC),
    );

    // Vagues blanches en bas.
    canvas.save();
    canvas.clipRRect(inner);
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025;
    final r = w * 0.12;
    for (final (row, offset) in [(h * 0.86, 0.0), (h * 0.95, r)]) {
      for (var x = offset; x < w + r; x += r * 2) {
        for (final k in [1.0, 0.55]) {
          canvas.drawArc(
            Rect.fromCircle(center: Offset(x, row), radius: r * k),
            pi,
            pi,
            false,
            wave,
          );
        }
      }
    }
    canvas.restore();

    // Petit nœud rose au col.
    final bowY = top + h * 0.015;
    final bow = Paint()..color = const Color(0xFFF59AAE);
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + side * w * 0.11, bowY),
          width: w * 0.2,
          height: h * 0.075,
        ),
        bow,
      );
    }
    canvas.drawCircle(
      Offset(cx, bowY),
      w * 0.055,
      Paint()..color = AppColors.sakuraDeep,
    );
  }

  @override
  bool shouldRepaint(_OmamoriPainter old) => false;
}

/// Coin décoratif : omamori penché posé sur des vagues seigaiha estompées.
class OmamoriCorner extends StatelessWidget {
  const OmamoriCorner({super.key, this.width = 130, this.height = 104});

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
            Positioned(
              right: width * 0.2,
              bottom: height * 0.12,
              child: Transform.rotate(
                angle: 0.3,
                child: Omamori(width: height * 0.52, height: height * 0.8),
              ),
            ),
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

/// Lanterne en pierre (tōrō) gris-bleu : joyau, large toit arrondi aux pointes
/// relevées, foyer à fenêtre chaude croisillonnée, plateau, pied trapu,
/// rochers au sol, fleurs roses à gauche et herbes à droite.
class StoneLantern extends StatelessWidget {
  const StoneLantern({super.key, this.width = 150, this.height = 160});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size(width, height),
        painter: _StoneLanternPainter(),
      ),
    );
  }
}

class _StoneLanternPainter extends CustomPainter {
  static const _light = Color(0xFFC5D2E4);
  static const _stone = Color(0xFF9DAFC8);
  static const _dark = Color(0xFF7D91AE);
  static const _deep = Color(0xFF687C99);

  Shader _vertical(Rect rect, Color a, Color b) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [a, b],
  ).createShader(rect);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Halo chaud derrière le foyer.
    canvas.drawCircle(
      Offset(cx, h * 0.45),
      w * 0.2,
      Paint()
        ..color = const Color(0xFFFFD27A).withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Pied trapu, évasé vers le bas, ombré à droite.
    final foot = Path()
      ..moveTo(w * 0.38, h * 0.64)
      ..lineTo(w * 0.62, h * 0.64)
      ..quadraticBezierTo(w * 0.64, h * 0.78, w * 0.70, h * 0.86)
      ..lineTo(w * 0.30, h * 0.86)
      ..quadraticBezierTo(w * 0.36, h * 0.78, w * 0.38, h * 0.64)
      ..close();
    canvas.drawPath(
      foot,
      Paint()
        ..shader = _vertical(
          Rect.fromLTRB(0, h * 0.64, w, h * 0.86),
          _stone,
          _dark,
        ),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.54, h * 0.64)
        ..lineTo(w * 0.62, h * 0.64)
        ..quadraticBezierTo(w * 0.64, h * 0.78, w * 0.70, h * 0.86)
        ..lineTo(w * 0.58, h * 0.86)
        ..close(),
      Paint()..color = _dark.withValues(alpha: 0.6),
    );

    // Plateau sous le foyer.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.26, h * 0.595, w * 0.74, h * 0.655),
        Radius.circular(w * 0.03),
      ),
      Paint()
        ..shader = _vertical(
          Rect.fromLTRB(0, h * 0.595, w, h * 0.655),
          _light,
          _stone,
        ),
    );

    // Foyer : cadre de pierre et fenêtre allumée à croisillons.
    final box = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.31, h * 0.38, w * 0.69, h * 0.6),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(box, Paint()..color = _stone);
    final window = Rect.fromLTRB(w * 0.37, h * 0.415, w * 0.63, h * 0.575);
    canvas.drawRRect(
      RRect.fromRectAndRadius(window, Radius.circular(w * 0.015)),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFF0B8), Color(0xFFFFC461), Color(0xFFF2994A)],
          stops: [0, 0.6, 1],
        ).createShader(window),
    );
    final bar = Paint()..color = _dark;
    canvas.drawRect(
      Rect.fromLTRB(cx - w * 0.008, window.top, cx + w * 0.008, window.bottom),
      bar,
    );
    canvas.drawRect(
      Rect.fromLTRB(window.left, h * 0.49, window.right, h * 0.497),
      bar,
    );

    // Toit large, dessus bombé, pointes relevées.
    final roofRect = Rect.fromLTRB(w * 0.04, h * 0.17, w * 0.96, h * 0.4);
    final roof = Path()
      ..moveTo(w * 0.05, h * 0.335)
      ..quadraticBezierTo(w * 0.22, h * 0.32, w * 0.36, h * 0.22)
      ..quadraticBezierTo(cx, h * 0.15, w * 0.64, h * 0.22)
      ..quadraticBezierTo(w * 0.78, h * 0.32, w * 0.95, h * 0.335)
      ..quadraticBezierTo(w * 0.96, h * 0.37, w * 0.9, h * 0.385)
      ..quadraticBezierTo(cx, h * 0.41, w * 0.1, h * 0.385)
      ..quadraticBezierTo(w * 0.04, h * 0.37, w * 0.05, h * 0.335)
      ..close();
    canvas.drawPath(
      roof,
      Paint()..shader = _vertical(roofRect, _light, _stone),
    );
    // Tranche du toit, plus sombre.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.07, h * 0.36)
        ..quadraticBezierTo(cx, h * 0.39, w * 0.93, h * 0.36)
        ..quadraticBezierTo(w * 0.93, h * 0.375, w * 0.9, h * 0.385)
        ..quadraticBezierTo(cx, h * 0.41, w * 0.1, h * 0.385)
        ..quadraticBezierTo(w * 0.07, h * 0.375, w * 0.07, h * 0.36)
        ..close(),
      Paint()..color = _dark,
    );

    // Joyau (hōju) sur un petit disque.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.43, h * 0.155, w * 0.57, h * 0.185),
        Radius.circular(w * 0.02),
      ),
      Paint()..color = _stone,
    );
    final jewel = Path()
      ..moveTo(cx, h * 0.06)
      ..quadraticBezierTo(cx + w * 0.02, h * 0.1, cx + w * 0.055, h * 0.12)
      ..quadraticBezierTo(cx + w * 0.07, h * 0.16, cx, h * 0.16)
      ..quadraticBezierTo(cx - w * 0.07, h * 0.16, cx - w * 0.055, h * 0.12)
      ..quadraticBezierTo(cx - w * 0.02, h * 0.1, cx, h * 0.06)
      ..close();
    canvas.drawPath(
      jewel,
      Paint()
        ..shader = _vertical(
          Rect.fromLTRB(0, h * 0.06, w, h * 0.16),
          _light,
          _stone,
        ),
    );

    // Herbes à droite (derrière les rochers).
    final blade = Paint()
      ..color = const Color(0xFF9CCB9A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round;
    for (final (x, tipX, tipY) in const [
      (0.80, 0.84, 0.74),
      (0.83, 0.92, 0.77),
      (0.86, 0.97, 0.83),
      (0.78, 0.76, 0.76),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * x, h * 0.93)
          ..quadraticBezierTo(w * x, h * 0.82, w * tipX, h * tipY),
        blade,
      );
    }

    // Rochers arrondis au pied.
    for (final (l, t, r, b, c) in const [
      (0.20, 0.84, 0.42, 0.97, _dark),
      (0.56, 0.84, 0.82, 0.97, _dark),
      (0.34, 0.86, 0.66, 0.99, _stone),
      (0.12, 0.90, 0.28, 0.99, _stone),
      (0.74, 0.90, 0.90, 0.99, _light),
    ]) {
      final rect = Rect.fromLTRB(w * l, h * t, w * r, h * b);
      canvas.drawOval(rect, Paint()..shader = _vertical(rect, _light, c));
    }
    canvas.drawOval(
      Rect.fromLTRB(w * 0.1, h * 0.97, w * 0.9, h),
      Paint()..color = _deep.withValues(alpha: 0.15),
    );

    // Buisson fleuri à gauche.
    final leaf = Paint()..color = const Color(0xFF9CCB9A);
    for (final (x, y, a) in const [
      (0.1, 0.9, -0.6),
      (0.18, 0.88, 0.2),
      (0.05, 0.94, -1.0),
    ]) {
      canvas.save();
      canvas.translate(w * x, h * y);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: w * 0.12, height: w * 0.05),
        leaf,
      );
      canvas.restore();
    }
    for (final (x, y, s) in const [
      (0.12, 0.84, 0.065),
      (0.22, 0.87, 0.05),
      (0.05, 0.88, 0.045),
    ]) {
      _drawSakuraFlower(
        canvas,
        Offset(w * x, h * y),
        w * s,
        petal: const Color(0xFFF7A8BD),
        heart: AppColors.sakuraDeep,
      );
    }
  }

  @override
  bool shouldRepaint(_StoneLanternPainter old) => false;
}

/// Petit jardin (bas des Paramètres) : collines au loin, prairie, étang,
/// pas japonais, cerisier en fleurs et lanterne en pierre au bord de l'eau.
/// S'étire sur toute la largeur, le haut reste transparent.
class GardenScene extends StatelessWidget {
  const GardenScene({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AspectRatio(
        aspectRatio: 1.9,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            final lanternW = w * 0.26;
            final lanternH = lanternW * 1.07;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: CustomPaint(painter: _GardenPainter())),
                Positioned(
                  left: w * 0.80 - lanternW / 2,
                  top: h * 0.86 - lanternH,
                  child: StoneLantern(width: lanternW, height: lanternH),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GardenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Collines bleutées au loin.
    canvas.drawPath(
      Path()
        ..moveTo(-w * 0.05, h * 0.52)
        ..quadraticBezierTo(w * 0.22, h * 0.26, w * 0.5, h * 0.5)
        ..close(),
      Paint()..color = const Color(0xFFC3DAEE),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.38, h * 0.52)
        ..cubicTo(w * 0.55, h * 0.3, w * 0.85, h * 0.28, w * 1.05, h * 0.42)
        ..lineTo(w * 1.05, h * 0.52)
        ..close(),
      Paint()..color = const Color(0xFFB9D3EC),
    );

    // Prairie au bord supérieur ondulé.
    final ground = Path()
      ..moveTo(0, h * 0.54)
      ..cubicTo(w * 0.3, h * 0.46, w * 0.65, h * 0.58, w, h * 0.5)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      ground,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_grassLight, _grass],
        ).createShader(Rect.fromLTRB(0, h * 0.46, w, h)),
    );

    // Étang : rive claire, eau en dégradé, petites rides.
    final pond = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.8),
      width: w * 0.44,
      height: h * 0.2,
    );
    canvas.drawOval(
      pond.inflate(w * 0.012),
      Paint()..color = const Color(0xFFEAF3EC),
    );
    canvas.drawOval(
      pond,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD5E9F8), Color(0xFFB7D7F1)],
        ).createShader(pond),
    );
    final ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (final (x, y, l) in const [
      (0.42, 0.76, 0.06),
      (0.52, 0.82, 0.08),
      (0.6, 0.77, 0.04),
    ]) {
      canvas.drawLine(Offset(w * x, h * y), Offset(w * (x + l), h * y), ripple);
    }
    // Deux nénuphars.
    for (final (x, y) in const [(0.36, 0.82), (0.62, 0.85)]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * x, h * y),
          width: w * 0.045,
          height: h * 0.03,
        ),
        Paint()..color = _grassDeep,
      );
    }
    _drawSakuraFlower(
      canvas,
      Offset(w * 0.365, h * 0.81),
      w * 0.012,
      petal: AppColors.sakura,
    );

    // Pas japonais qui mènent à la lanterne.
    for (final (x, y, s) in const [
      (0.62, 0.97, 1.0),
      (0.7, 0.92, 0.85),
      (0.77, 0.885, 0.7),
    ]) {
      final rect = Rect.fromCenter(
        center: Offset(w * x, h * y),
        width: w * 0.07 * s,
        height: h * 0.05 * s,
      );
      canvas.drawOval(
        rect.shift(Offset(0, h * 0.008)),
        Paint()..color = _grassDeep,
      );
      canvas.drawOval(rect, Paint()..color = const Color(0xFFD6DEEA));
    }

    // Cerisier à gauche : tronc courbe, deux branches, nuages de fleurs.
    final bark = Paint()
      ..color = AppColors.branch
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.12, h * 0.9)
        ..quadraticBezierTo(w * 0.1, h * 0.6, w * 0.16, h * 0.36),
      bark..strokeWidth = w * 0.022,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.13, h * 0.58)
        ..quadraticBezierTo(w * 0.2, h * 0.48, w * 0.27, h * 0.42),
      bark..strokeWidth = w * 0.012,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.12, h * 0.66)
        ..quadraticBezierTo(w * 0.07, h * 0.56, w * 0.04, h * 0.48),
      bark..strokeWidth = w * 0.01,
    );
    const blossoms = [
      (0.16, 0.3, 0.085, Color(0xFFF8C9D5)),
      (0.08, 0.38, 0.07, Color(0xFFF6B3C4)),
      (0.26, 0.37, 0.07, Color(0xFFF6B3C4)),
      (0.04, 0.46, 0.05, Color(0xFFF8C9D5)),
      (0.2, 0.22, 0.06, Color(0xFFFAD6DF)),
      (0.3, 0.44, 0.045, Color(0xFFF8C9D5)),
    ];
    for (final (x, y, r, c) in blossoms) {
      canvas.drawCircle(Offset(w * x, h * y), w * r, Paint()..color = c);
    }
    for (final (x, y) in const [
      (0.12, 0.28),
      (0.22, 0.34),
      (0.07, 0.4),
      (0.18, 0.2),
    ]) {
      _drawSakuraFlower(canvas, Offset(w * x, h * y), w * 0.014);
    }
    // Ombre douce au pied de l'arbre.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.13, h * 0.91),
        width: w * 0.16,
        height: h * 0.04,
      ),
      Paint()..color = _grassDeep,
    );

    // Pétales qui tombent.
    final petal = Paint()..color = AppColors.sakura;
    for (final (x, y, a) in const [
      (0.34, 0.3, 0.6),
      (0.4, 0.5, -0.4),
      (0.3, 0.62, 1.1),
      (0.46, 0.38, 0.2),
      (0.22, 0.72, -0.8),
    ]) {
      canvas.save();
      canvas.translate(w * x, h * y);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: w * 0.018,
          height: w * 0.01,
        ),
        petal,
      );
      canvas.restore();
    }

    // Touffes d'herbe.
    final blade = Paint()
      ..color = _grassDeep
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final x in const [0.3, 0.92, 0.04, 0.68]) {
      final base = Offset(w * x, h * 0.95);
      for (final dx in const [-0.012, 0.0, 0.012]) {
        canvas.drawLine(base, base + Offset(w * dx * 1.5, -h * 0.05), blade);
      }
    }
  }

  @override
  bool shouldRepaint(_GardenPainter old) => false;
}

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Moteur des illustrations « papier découpé » : aplats superposés, chaque
/// couche avec son ombre douce. Les dessins sont décrits avec les nombres des
/// SVG de la maquette (`hanaso-assets/illustrations/svg/`), repris tels quels :
/// tracés (`d`), rectangles, cercles, ellipses et groupes transformés.
/// Tout est dessiné dans un `CustomPainter` : pas d'image, pas de flutter_svg.

/// Ombre portée d'un élément (attribut `data-ombre` des SVG).
enum PaperShadow {
  none(Color(0x00000000), 0, 0),

  /// Grandes couches (collines, objets) : 22 %, décalage 2.5, flou 2.5.
  grande(Color(0x381E3F73), 2.5, 2.5),

  /// Fleurs et petits objets : 28 %, décalage 1.2, flou 1.
  petite(Color(0x471E3F73), 1.2, 1);

  const PaperShadow(this.color, this.dy, this.sigma);

  final Color color;
  final double dy;
  final double sigma;
}

/// Dessine [draw] avec son ombre papier, comme une seule silhouette :
/// le dessin est d'abord rendu dans un calque teinté, flouté et décalé.
void drawPaper(
  Canvas canvas,
  void Function(Canvas canvas) draw, {
  PaperShadow shadow = PaperShadow.grande,
}) {
  if (shadow == PaperShadow.none) {
    draw(canvas);
    return;
  }
  canvas.saveLayer(
    null,
    Paint()
      ..imageFilter = ui.ImageFilter.blur(
        sigmaX: shadow.sigma,
        sigmaY: shadow.sigma,
        tileMode: TileMode.decal,
      )
      ..colorFilter = ColorFilter.mode(shadow.color, BlendMode.srcIn),
  );
  canvas.translate(0, shadow.dy);
  draw(canvas);
  canvas.restore();
  draw(canvas);
}

/// Élément d'une illustration.
abstract class PaperNode {
  const PaperNode();

  void paint(Canvas canvas);
}

/// Forme pleine et/ou tracée.
class PaperShape extends PaperNode {
  PaperShape(
    this.path, {
    this.fill,
    this.stroke,
    this.strokeWidth = 1,
    this.roundCap = false,
    this.opacity = 1,
    this.shadow = PaperShadow.none,
  });

  /// Tracé SVG (attribut `d`).
  PaperShape.d(
    String d, {
    Color? fill,
    Color? stroke,
    double strokeWidth = 1,
    bool roundCap = false,
    double opacity = 1,
    PaperShadow shadow = PaperShadow.none,
  }) : this(
         parseSvgPath(d),
         fill: fill,
         stroke: stroke,
         strokeWidth: strokeWidth,
         roundCap: roundCap,
         opacity: opacity,
         shadow: shadow,
       );

  /// `<rect>`, avec coins arrondis optionnels.
  PaperShape.rect(
    double x,
    double y,
    double width,
    double height, {
    double rx = 0,
    required Color fill,
    PaperShadow shadow = PaperShadow.none,
  }) : this(
         Path()..addRRect(
           RRect.fromRectAndRadius(
             Rect.fromLTWH(x, y, width, height),
             Radius.circular(rx),
           ),
         ),
         fill: fill,
         shadow: shadow,
       );

  /// `<circle>`.
  PaperShape.circle(
    double cx,
    double cy,
    double r, {
    Color? fill,
    Color? stroke,
    double strokeWidth = 1,
    PaperShadow shadow = PaperShadow.none,
  }) : this(
         Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
         fill: fill,
         stroke: stroke,
         strokeWidth: strokeWidth,
         shadow: shadow,
       );

  /// `<ellipse>`.
  PaperShape.ellipse(
    double cx,
    double cy,
    double rx,
    double ry, {
    required Color fill,
    PaperShadow shadow = PaperShadow.none,
  }) : this(
         Path()..addOval(
           Rect.fromCenter(
             center: Offset(cx, cy),
             width: rx * 2,
             height: ry * 2,
           ),
         ),
         fill: fill,
         shadow: shadow,
       );

  final Path path;
  final Color? fill;
  final Color? stroke;
  final double strokeWidth;
  final bool roundCap;
  final double opacity;
  final PaperShadow shadow;

  void _draw(Canvas canvas, {Color? tint}) {
    final fill = this.fill;
    final stroke = this.stroke;
    if (fill != null) {
      canvas.drawPath(
        path,
        Paint()..color = tint ?? fill.withValues(alpha: fill.a * opacity),
      );
    }
    if (stroke != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = tint ?? stroke.withValues(alpha: stroke.a * opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = roundCap ? StrokeCap.round : StrokeCap.butt,
      );
    }
  }

  @override
  void paint(Canvas canvas) {
    if (shadow == PaperShadow.none) {
      _draw(canvas);
    } else if (fill != null && stroke != null) {
      // Remplissage + contour : une seule silhouette pour l'ombre.
      drawPaper(canvas, _draw, shadow: shadow);
    } else {
      // Forme seule : même rendu qu'un calque, en moins cher.
      final shade = Paint()
        ..color = shadow.color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadow.sigma);
      canvas.save();
      canvas.translate(0, shadow.dy);
      if (fill != null) canvas.drawPath(path, shade);
      if (stroke != null) {
        canvas.drawPath(
          path,
          shade
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..strokeCap = roundCap ? StrokeCap.round : StrokeCap.butt,
        );
      }
      canvas.restore();
      _draw(canvas);
    }
  }
}

/// Groupe `<g>` : transformation (dans l'ordre SVG : translate, rotate,
/// scale) et, s'il y a lieu, une seule ombre pour tout le groupe.
class PaperGroup extends PaperNode {
  PaperGroup(
    this.children, {
    this.dx = 0,
    this.dy = 0,
    this.rotate = 0,
    this.scaleX = 1,
    double? scaleY,
    this.shadow = PaperShadow.none,
  }) : scaleY = scaleY ?? scaleX;

  final List<PaperNode> children;
  final double dx;
  final double dy;

  /// Rotation en degrés, comme dans le SVG.
  final double rotate;
  final double scaleX;
  final double scaleY;
  final PaperShadow shadow;

  void _drawChildren(Canvas canvas) {
    for (final child in children) {
      child.paint(canvas);
    }
  }

  @override
  void paint(Canvas canvas) {
    canvas.save();
    canvas.translate(dx, dy);
    if (rotate != 0) canvas.rotate(rotate * pi / 180);
    if (scaleX != 1 || scaleY != 1) canvas.scale(scaleX, scaleY);
    drawPaper(canvas, _drawChildren, shadow: shadow);
    canvas.restore();
  }
}

/// Fleur de cerisier à cinq pétales, paramétrée comme dans les SVG :
/// pétales (ellipses rx × ry centrées à [cy] au-dessus du cœur), cœur rose,
/// point doré optionnel. Sert à la branche, aux pétales, à la fleur à 100 %,
/// à l'amulette, à l'éventail et aux paysages.
PaperGroup paperFlower(
  double x,
  double y, {
  double rotate = 0,
  required double cy,
  required double rx,
  required double ry,
  required double heart,
  double? dot,
  Color petal = const Color(0xFFF8B4C6),
  Color heartColor = const Color(0xFFE0708F),
  Color dotColor = const Color(0xFFFBD9A0),
  PaperShadow shadow = PaperShadow.petite,
}) {
  return PaperGroup(
    [
      for (var i = 0; i < 5; i++)
        PaperGroup([
          PaperShape.ellipse(0, -cy, rx, ry, fill: petal),
        ], rotate: i * 72.0),
      PaperShape.circle(0, 0, heart, fill: heartColor),
      if (dot != null) PaperShape.circle(0, 0, dot, fill: dotColor),
    ],
    dx: x,
    dy: y,
    rotate: rotate,
    shadow: shadow,
  );
}

/// Pétale isolé (ellipse 4.2 × 2.4 tournée), sans ombre.
PaperGroup paperPetal(double x, double y, double rotate) => PaperGroup(
  [PaperShape.ellipse(0, 0, 4.2, 2.4, fill: const Color(0xFFF8B4C6))],
  dx: x,
  dy: y,
  rotate: rotate,
);

/// Nuage des paysages, mis à l'échelle.
PaperGroup paperCloud(
  double x,
  double y,
  double scale, {
  Color fill = const Color(0xFFF6FAFE),
}) => PaperGroup(
  [
    PaperShape.d(
      'M12 0a15 15 0 0 1 0-30a22 22 0 0 1 36-14a24 24 0 0 1 34 14a15 15 0 0 1 12 30z',
      fill: fill,
    ),
  ],
  dx: x,
  dy: y,
  scaleX: scale,
  shadow: PaperShadow.grande,
);

/// Touffe d'herbe des paysages, posée en (x, y).
PaperShape paperGrass(double x, double y) => PaperShape.d(
  'M$x ${y}l-6-9 5 6-2-12 4 11 4-12-1 12 7-7-6 11z',
  fill: const Color(0xFF7DBF9C),
);

/// Peint une illustration décrite par [nodes] dans le repère [viewBox]
/// (« minX minY largeur hauteur » du SVG), rognée à ce repère.
class PaperArtPainter extends CustomPainter {
  const PaperArtPainter(this.viewBox, this.nodes, {this.mirrored = false});

  final Rect viewBox;
  final List<PaperNode> nodes;

  /// Miroir horizontal (ex. branche dans le coin gauche).
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (mirrored) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.scale(size.width / viewBox.width);
    canvas.translate(-viewBox.left, -viewBox.top);
    for (final node in nodes) {
      node.paint(canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PaperArtPainter old) =>
      old.viewBox != viewBox || old.nodes != nodes || old.mirrored != mirrored;
}

/// Widget d'une illustration fixe : décor pur, sans appui ni lecture
/// d'écran, dans son propre calque de rendu.
class PaperArt extends StatelessWidget {
  const PaperArt({
    super.key,
    required this.viewBox,
    required this.nodes,
    required this.width,
    this.height,
    this.mirrored = false,
  });

  final Rect viewBox;
  final List<PaperNode> nodes;
  final double width;

  /// Par défaut, la hauteur suit les proportions du viewBox.
  final double? height;
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size(width, height ?? width * viewBox.height / viewBox.width),
            painter: PaperArtPainter(viewBox, nodes, mirrored: mirrored),
          ),
        ),
      ),
    );
  }
}

/// Illustration qui s'étire sur toute la largeur disponible, en gardant
/// les proportions de son viewBox (paysages).
class PaperArtFullWidth extends StatelessWidget {
  const PaperArtFullWidth({
    super.key,
    required this.viewBox,
    required this.nodes,
  });

  final Rect viewBox;
  final List<PaperNode> nodes;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AspectRatio(
            aspectRatio: viewBox.width / viewBox.height,
            child: CustomPaint(painter: PaperArtPainter(viewBox, nodes)),
          ),
        ),
      ),
    );
  }
}

/// Convertit un attribut `d` de SVG en [Path] (commandes M L H V C S Q T A Z,
/// absolues et relatives, séries de nombres répétées).
Path parseSvgPath(String d) {
  final tokens = RegExp(
    r'[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?',
  ).allMatches(d).map((m) => m.group(0)!).toList();
  final path = Path();
  var i = 0;
  var command = '';
  var current = Offset.zero;
  var start = Offset.zero;
  Offset? lastCubic; // second point de contrôle (pour S)
  Offset? lastQuad; // point de contrôle (pour T)

  bool isCommand(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
  double next() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (isCommand(tokens[i])) {
      command = tokens[i++];
    } else if (command.isEmpty) {
      throw FormatException('Tracé SVG invalide : $d');
    }
    final relative = command == command.toLowerCase();
    final base = relative ? current : Offset.zero;
    Offset point() {
      final x = next();
      final y = next();
      return base + Offset(x, y);
    }

    Offset? cubic;
    Offset? quad;
    switch (command.toUpperCase()) {
      case 'M':
        current = point();
        start = current;
        path.moveTo(current.dx, current.dy);
        // Les paires suivantes sont des « L ».
        command = relative ? 'l' : 'L';
      case 'L':
        current = point();
        path.lineTo(current.dx, current.dy);
      case 'H':
        final x = next();
        current = Offset(relative ? current.dx + x : x, current.dy);
        path.lineTo(current.dx, current.dy);
      case 'V':
        final y = next();
        current = Offset(current.dx, relative ? current.dy + y : y);
        path.lineTo(current.dx, current.dy);
      case 'C':
        final c1 = point();
        final c2 = point();
        final end = point();
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
        cubic = c2;
        current = end;
      case 'S':
        final c1 = lastCubic == null ? current : current * 2 - lastCubic;
        final c2 = point();
        final end = point();
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
        cubic = c2;
        current = end;
      case 'Q':
        final c = point();
        final end = point();
        path.quadraticBezierTo(c.dx, c.dy, end.dx, end.dy);
        quad = c;
        current = end;
      case 'T':
        final c = lastQuad == null ? current : current * 2 - lastQuad;
        final end = point();
        path.quadraticBezierTo(c.dx, c.dy, end.dx, end.dy);
        quad = c;
        current = end;
      case 'A':
        final rx = next();
        final ry = next();
        final rotation = next();
        final largeArc = next() != 0;
        final sweep = next() != 0;
        final end = point();
        path.arcToPoint(
          end,
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: largeArc,
          clockwise: sweep,
        );
        current = end;
      case 'Z':
        path.close();
        current = start;
    }
    lastCubic = cubic;
    lastQuad = quad;
  }
  return path;
}

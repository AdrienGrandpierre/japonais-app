import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Décors dessinés (pas d'images) : branche de sakura, vagues seigaiha,
/// mont Fuji, pagode et torii.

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

/// Paysage de l'Accueil : mont Fuji enneigé et nuages.
class FujiLandscape extends StatelessWidget {
  const FujiLandscape({super.key, this.width = 200, this.height = 110});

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
    final base = h * 0.92;
    final leftFoot = Offset(0, base);
    final rightFoot = Offset(w, base);
    final peakLeft = Offset(w * 0.43, h * 0.12);
    final peakRight = Offset(w * 0.57, h * 0.12);

    final mountain = Path()
      ..moveTo(leftFoot.dx, leftFoot.dy)
      ..quadraticBezierTo(w * 0.3, h * 0.45, peakLeft.dx, peakLeft.dy)
      ..lineTo(peakRight.dx, peakRight.dy)
      ..quadraticBezierTo(w * 0.7, h * 0.45, rightFoot.dx, rightFoot.dy)
      ..close();
    canvas.drawPath(
      mountain,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4F86C9), Color(0xFFA8CAEE)],
        ).createShader(Offset.zero & size),
    );

    // Neige : bord inférieur en zigzag.
    final snowY = h * 0.42;
    double slopeX(double y, bool left) {
      final t = (y - peakLeft.dy) / (base - peakLeft.dy);
      return left
          ? peakLeft.dx - (peakLeft.dx - w * 0.2) * t
          : peakRight.dx + (w * 0.8 - peakRight.dx) * t;
    }

    final snow = Path()
      ..moveTo(peakLeft.dx, peakLeft.dy)
      ..lineTo(peakRight.dx, peakRight.dy)
      ..lineTo(slopeX(snowY, false), snowY);
    final xl = slopeX(snowY, true);
    final xr = slopeX(snowY, false);
    const teeth = 6;
    for (var i = 1; i <= teeth; i++) {
      final x = xr - (xr - xl) * i / teeth;
      final y = i.isOdd ? snowY + h * 0.09 : snowY - h * 0.02;
      snow.lineTo(x, i == teeth ? snowY : y);
    }
    snow.close();
    canvas.drawPath(snow, Paint()..color = Colors.white);

    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (final (dx, dy, rw) in const [
      (0.15, 0.88, 0.22),
      (0.32, 0.92, 0.2),
      (0.75, 0.86, 0.24),
      (0.92, 0.92, 0.18),
      (0.55, 0.96, 0.26),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * dx, h * dy),
          width: w * rw,
          height: h * 0.14,
        ),
        cloud,
      );
    }
  }

  @override
  bool shouldRepaint(_FujiPainter old) => false;
}

/// Pagode à étages (rouge, toits sombres).
class Pagoda extends StatelessWidget {
  const Pagoda({super.key, this.width = 70, this.height = 110});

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
    final body = Paint()..color = const Color(0xFFC8433A);
    final roof = Paint()..color = const Color(0xFF3A3F4B);
    final window = Paint()..color = const Color(0xFFF3D9A4);

    // Flèche.
    final spireTop = h * 0.02;
    final spireBottom = h * 0.2;
    canvas.drawLine(
      Offset(cx, spireTop),
      Offset(cx, spireBottom),
      Paint()
        ..color = roof.color
        ..strokeWidth = max(1.5, w * 0.03),
    );
    for (var i = 0; i < 4; i++) {
      final y = spireTop + (spireBottom - spireTop) * (0.3 + i * 0.17);
      canvas.drawLine(
        Offset(cx - w * 0.05, y),
        Offset(cx + w * 0.05, y),
        Paint()
          ..color = roof.color
          ..strokeWidth = 1.2,
      );
    }

    const tiers = 4;
    final top = spireBottom;
    final tierH = (h * 0.94 - top) / tiers;
    for (var i = 0; i < tiers; i++) {
      final y = top + tierH * i;
      final bodyW = w * (0.32 + 0.07 * i);
      final roofW = w * (0.62 + 0.12 * i);
      final bodyRect = Rect.fromLTWH(
        cx - bodyW / 2,
        y + tierH * 0.35,
        bodyW,
        tierH * 0.65,
      );
      canvas.drawRect(bodyRect, body);
      canvas.drawRect(
        Rect.fromCenter(
          center: bodyRect.center,
          width: bodyW * 0.25,
          height: bodyRect.height * 0.5,
        ),
        window,
      );
      // Toit aux bords relevés.
      final roofPath = Path()
        ..moveTo(cx - roofW * 0.22, y)
        ..lineTo(cx + roofW * 0.22, y)
        ..quadraticBezierTo(
          cx + roofW * 0.35,
          y + tierH * 0.3,
          cx + roofW / 2,
          y + tierH * 0.22,
        )
        ..lineTo(cx + roofW * 0.44, y + tierH * 0.42)
        ..lineTo(cx - roofW * 0.44, y + tierH * 0.42)
        ..lineTo(cx - roofW / 2, y + tierH * 0.22)
        ..quadraticBezierTo(
          cx - roofW * 0.35,
          y + tierH * 0.3,
          cx - roofW * 0.22,
          y,
        )
        ..close();
      canvas.drawPath(roofPath, roof);
    }
    canvas.drawRect(
      Rect.fromLTWH(cx - w * 0.38, h * 0.94, w * 0.76, h * 0.06),
      Paint()..color = const Color(0xFF8A8F99),
    );
  }

  @override
  bool shouldRepaint(_PagodaPainter old) => false;
}

/// Portail torii rouge.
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
    final red = Paint()..color = const Color(0xFFD9473F);
    final dark = Paint()..color = const Color(0xFF3A3F4B);

    // Linteau supérieur (kasagi) aux extrémités relevées.
    final kasagi = Path()
      ..moveTo(0, h * 0.04)
      ..quadraticBezierTo(w / 2, h * 0.18, w, h * 0.04)
      ..lineTo(w * 0.96, h * 0.16)
      ..quadraticBezierTo(w / 2, h * 0.28, w * 0.04, h * 0.16)
      ..close();
    canvas.drawPath(kasagi, dark);
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.2, w * 0.84, h * 0.08), red);
    // Traverse (nuki).
    canvas.drawRect(Rect.fromLTWH(w * 0.1, h * 0.38, w * 0.8, h * 0.07), red);
    // Plaque centrale.
    canvas.drawRect(Rect.fromLTWH(w * 0.46, h * 0.26, w * 0.08, h * 0.13), red);
    // Piliers légèrement inclinés.
    for (final left in [true, false]) {
      final x = left ? w * 0.22 : w * 0.78;
      final pillar = Path()
        ..moveTo(x - w * 0.04, h * 0.26)
        ..lineTo(x + w * 0.04, h * 0.26)
        ..lineTo(x + w * 0.05 + (left ? -w * 0.03 : w * 0.03), h)
        ..lineTo(x - w * 0.05 + (left ? -w * 0.03 : w * 0.03), h)
        ..close();
      canvas.drawPath(pillar, red);
      canvas.drawRect(
        Rect.fromLTWH(
          x - w * 0.06 + (left ? -w * 0.03 : w * 0.03),
          h * 0.92,
          w * 0.12,
          h * 0.08,
        ),
        dark,
      );
    }
  }

  @override
  bool shouldRepaint(_ToriiPainter old) => false;
}

import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Ramadan at dusk: a pierced lantern in the window, dates, and the town under a crescent.
void ramadan(Canvas canvas) {
  drawSky(canvas, 0x35102F, 0x641D44, 0xE9824E);
  drawStars(canvas, Random(17), 0xFFDDB8, 110);
  drawCloud(canvas, 330, -300, 300, const Color(0x40FFB98A));
  drawCloud(canvas, -420, -250, 260, const Color(0x40FFB98A));
  canvas.drawPath(
    Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: const Offset(214, -352), radius: 46)),
      Path()..addOval(Rect.fromCircle(center: const Offset(230, -363), radius: 45)),
    ),
    fillOf(0xFFE9C4),
  );
  drawBirds(canvas, const Color(0xFF45143A), const [
    (60, -300, 26), (92, -316, 22), (124, -296, 20), (330, -262, 22), //
  ]);
  drawLand(canvas, 0xA84A55, const [
    (-760, -190), (-520, -236), (-250, -196), (40, -226), (330, -188), (760, -232), //
  ]);
  drawLand(canvas, 0x7A2C4C, const [
    (-760, -150), (-430, -176), (-60, -150), (280, -168), (760, -146), //
  ]);
  final random = Random(5);
  _town(canvas, random);
  _lantern(canvas, const Offset(-128, -190));
  _sill(canvas, random);
}

void _town(Canvas canvas, Random random) {
  const walls = [0x6A2A48, 0x5B2342, 0x7B3550, 0x4F1E3C];
  drawHouses(
    canvas,
    random,
    base: (x) => -112 + x.abs() * .02,
    from: -770,
    to: 760,
    walls: walls,
    window: 0xF7B45A,
    size: .8,
    lit: .5,
  );
  _mosque(canvas, 214, -60);
  for (var row = 0; row < 4; row++) {
    drawHouses(
      canvas,
      random,
      base: (x) => -58 + row * 44 + x.abs() * .02,
      from: -780 + row * 11,
      to: 760,
      walls: row > 1 ? const [0x4A1C3A, 0x3F1733, 0x592444] : walls,
      window: 0xFFC163,
      size: 1.0 + row * .22,
      lit: .56,
    );
    // Lamps strung from roof to roof.
    if (row == 1 || row == 3) {
      for (var i = -4; i < 4; i++) {
        final from = Offset(i * 190.0 + row * 20, -92 + row * 42);
        final to = from + const Offset(190, 6);
        canvas.drawPath(
          Path()
            ..moveTo(from.dx, from.dy)
            ..quadraticBezierTo(from.dx + 95, from.dy + 52, to.dx, to.dy),
          lineOf(0x2A0F26, 2.4),
        );
        for (var k = 1; k < 8; k++) {
          final t = k / 8;
          final at = Offset(
            from.dx + 190 * t,
            from.dy * (1 - t) * (1 - t) +
                2 * (from.dy + 52) * t * (1 - t) +
                to.dy * t * t +
                5,
          );
          canvas
            ..drawCircle(at, 9, Paint()..color = const Color(0x40FFB347))
            ..drawCircle(at, 4, fillOf(0xFFE09A));
        }
      }
    }
  }
}

void _mosque(Canvas canvas, double x, double y) {
  // Two slim minarets with their balconies, and a ribbed dome between them.
  for (final mx in [x - 122, x + 130]) {
    canvas
      ..drawRect(Rect.fromLTRB(mx - 11, y - 190, mx + 11, y + 40), fillOf(0xC97A5A))
      ..drawRect(Rect.fromLTRB(mx + 2, y - 190, mx + 11, y + 40), fillOf(0x93475A))
      ..drawPath(
        polygon([
          (mx - 11, y - 142),
          (mx - 19, y - 154),
          (mx + 19, y - 154),
          (mx + 11, y - 142),
        ]),
        fillOf(0x7A3550),
      )
      ..drawRect(Rect.fromLTRB(mx - 20, y - 166, mx + 20, y - 154), fillOf(0xE79A68))
      ..drawPath(archway(mx, y - 166, 8, 20), fillOf(0xFFC163))
      ..drawPath(
        polygon([(mx - 14, y - 190), (mx, y - 232), (mx + 14, y - 190)]),
        fillOf(0x3E7F86),
      )
      ..drawPath(
        polygon([(mx + 2, y - 190), (mx, y - 232), (mx + 14, y - 190)]),
        fillOf(0x2A5C6C),
      )
      ..drawLine(Offset(mx, y - 230), Offset(mx, y - 246), lineOf(0xF2C27A, 2.6));
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTRB(mx - 11, y - 128 + i * 30, mx + 11, y - 123 + i * 30),
        fillOf(0x3E7F86),
      );
    }
  }
  canvas.drawRect(Rect.fromLTRB(x - 92, y - 74, x + 92, y + 40), fillOf(0xC97A5A));
  canvas.drawRect(Rect.fromLTRB(x + 44, y - 74, x + 92, y + 40), fillOf(0x93475A));
  canvas.drawRect(Rect.fromLTRB(x - 96, y - 80, x + 96, y - 72), fillOf(0xE79A68));
  canvas.drawRect(Rect.fromLTRB(x - 56, y - 104, x + 56, y - 78), fillOf(0xB46052));
  for (var i = -4; i <= 4; i++) {
    canvas.drawPath(archway(x + i * 11.6, y - 82, 6, 15), fillOf(0xFFC163));
  }
  final dome = Path()
    ..moveTo(x - 58, y - 102)
    ..cubicTo(x - 76, y - 156, x - 26, y - 172, x, y - 200)
    ..cubicTo(x + 26, y - 172, x + 76, y - 156, x + 58, y - 102)
    ..close();
  canvas
    ..drawPath(dome, fillOf(0x3E7F86))
    ..save()
    ..clipPath(dome)
    ..drawPath(
      Path()
        ..moveTo(x + 6, y - 202)
        ..cubicTo(x + 34, y - 160, x + 34, y - 130, x + 22, y - 100)
        ..lineTo(x + 90, y - 100)
        ..lineTo(x + 90, y - 202)
        ..close(),
      fillOf(0x2A5C6C),
    );
  for (var i = -3; i <= 3; i++) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y - 200)
        ..cubicTo(x + i * 9, y - 170, x + i * 21, y - 150, x + i * 16, y - 100),
      lineOf(0x6FAFAA, 2),
    );
  }
  canvas
    ..restore()
    ..drawLine(Offset(x, y - 198), Offset(x, y - 222), lineOf(0xF2C27A, 3.4))
    ..drawCircle(Offset(x, y - 206), 4.4, fillOf(0xF2C27A));
  for (var i = -2; i <= 2; i++) {
    canvas
      ..drawPath(archway(x + i * 33.0, y + 10, 24, 58), fillOf(0x7A3550))
      ..drawPath(archway(x + i * 33.0, y + 10, 16, 48), fillOf(0xF7A94E));
  }
}

const _hole = 0xFFD98A, _brass = 0xC98A2E, _dark = 0x5E3413;

void _lantern(Canvas canvas, Offset at) {
  canvas
    ..save()
    ..translate(at.dx, at.dy);
  for (final (r, alpha) in const [(236.0, 0x16), (182.0, 0x1E), (136.0, 0x2C)]) {
    canvas.drawCircle(
      const Offset(0, 30),
      r,
      Paint()..color = Color(alpha << 24 | 0xFFB04A),
    );
  }
  // The chain, dark up to where the lantern lights it.
  for (var y = -2200.0; y < -196; y += 22) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, y), width: 9, height: 20),
      lineOf(y > -262 ? 0xE0A646 : 0x250A22, 3),
    );
  }
  canvas.drawCircle(const Offset(0, -192), 15, lineOf(0xE9B45A, 7));
  // Cap: a small onion and the pierced dome under it.
  final cap = Path()
    ..moveTo(-14, -178)
    ..lineTo(14, -178)
    ..cubicTo(18, -160, 34, -152, 26, -132)
    ..lineTo(-26, -132)
    ..cubicTo(-34, -152, -18, -160, -14, -178)
    ..close();
  final dome = Path()
    ..moveTo(-26, -134)
    ..cubicTo(-52, -118, -104, -108, -112, -58)
    ..lineTo(112, -58)
    ..cubicTo(104, -108, 52, -118, 26, -134)
    ..close();
  canvas
    ..drawPath(cap, fillOf(0xE0A646))
    ..drawPath(
      polygon(const [(6, -178), (14, -178), (30, -146), (26, -132), (8, -132)]),
      fillOf(0x9A621F),
    )
    ..drawPath(dome, fillOf(_brass))
    ..save()
    ..clipPath(dome)
    ..drawPath(
      Path()
        ..moveTo(18, -140)
        ..quadraticBezierTo(62, -100, 66, -50)
        ..lineTo(130, -50)
        ..lineTo(130, -140)
        ..close(),
      fillOf(0x8E5A1E),
    );
  for (var ring = 0; ring < 3; ring++) {
    final y = -112.0 + ring * 20, half = const [44.0, 74.0, 96.0][ring];
    final count = 5 + ring * 3;
    for (var i = 0; i < count; i++) {
      final a = pi * (i + .5) / count;
      final x = -cos(a) * half;
      final w = 5.4 * sin(a) + 1.6;
      canvas.drawPath(
        polygon([(x, y - 8), (x + w, y), (x, y + 8), (x - w, y)]),
        fillOf(_hole),
      );
    }
  }
  canvas.restore();
  _rim(canvas, -58, 120, 11);
  // Three faces of the six-sided body.
  _face(canvas, -108, -54, .55, 0xB87A28);
  _face(canvas, 54, 108, .55, 0x84531C);
  _face(canvas, -54, 54, 1, _brass);
  for (final x in const [-108.0, -54.0, 54.0, 108.0]) {
    canvas
      ..drawLine(Offset(x, -46), Offset(x, 112), lineOf(_dark, 9))
      ..drawLine(Offset(x - 1.5, -46), Offset(x - 1.5, 112), lineOf(0xF0BE63, 3.4));
  }
  _rim(canvas, 112, 120, 11);
  final base = Path()
    ..moveTo(-108, 124)
    ..cubicTo(-90, 168, -34, 168, -20, 194)
    ..lineTo(20, 194)
    ..cubicTo(34, 168, 90, 168, 108, 124)
    ..close();
  canvas
    ..drawPath(base, fillOf(_brass))
    ..save()
    ..clipPath(base)
    ..drawPath(
      Path()
        ..moveTo(60, 120)
        ..quadraticBezierTo(46, 166, 10, 200)
        ..lineTo(130, 200)
        ..lineTo(130, 120)
        ..close(),
      fillOf(0x8E5A1E),
    )
    ..restore();
  for (var i = 0; i < 9; i++) {
    final x = -cos(pi * (i + .5) / 9) * 86;
    canvas.drawPath(archway(x, 148 - x * x * .0016, 9, 17), fillOf(_hole));
  }
  canvas
    ..drawCircle(const Offset(0, 201), 13, fillOf(0xE0A646))
    ..drawCircle(const Offset(4, 203), 7, fillOf(0x9A621F))
    ..drawLine(const Offset(0, 212), const Offset(0, 226), lineOf(0xE0A646, 5))
    ..restore();
}

void _rim(Canvas canvas, double y, double half, double h) {
  canvas
    ..drawRect(Rect.fromLTRB(-half, y, half, y + h), fillOf(0xF0BE63))
    ..drawRect(Rect.fromLTRB(half * .4, y, half, y + h), fillOf(0xB87A28))
    ..drawRect(Rect.fromLTRB(-half, y + h - 3, half, y + h + 1), fillOf(_dark));
  for (var x = -half + 8; x < half - 4; x += 12) {
    canvas.drawCircle(Offset(x, y + h * .42), 2.3, fillOf(0x8A561C));
  }
}

/// One brass face with an arch of pierced stars; [squash] narrows a side face.
void _face(Canvas canvas, double from, double to, double squash, int metal) {
  final middle = (from + to) / 2;
  canvas
    ..drawRect(Rect.fromLTRB(from, -48, to, 112), fillOf(metal))
    ..save()
    ..translate(middle, 0)
    ..scale(squash, 1);
  final arch = archway(0, 104, 82, 144);
  canvas
    ..drawPath(arch, fillOf(squash == 1 ? 0xF39A34 : 0xDB7F28))
    ..save()
    ..clipPath(arch);
  if (squash == 1) {
    canvas
      ..drawCircle(const Offset(0, 40), 46, fillOf(0xFFBE55))
      ..drawCircle(const Offset(0, 42), 26, fillOf(0xFFE7A6));
  }
  // The net of brass left between the holes: slanting bars with a boss where they meet.
  for (var i = -8; i <= 8; i++) {
    final x = i * 20.0;
    canvas
      ..drawLine(Offset(x - 90, -50), Offset(x + 90, 130), lineOf(_dark, 3.4))
      ..drawLine(Offset(x + 90, -50), Offset(x - 90, 130), lineOf(_dark, 3.4));
  }
  for (var row = 0; row < 18; row++) {
    for (var i = -3; i <= 3; i++) {
      canvas.drawCircle(
        Offset(i * 20.0 + (row.isOdd ? 10 : 0), -50 + row * 10.0),
        row % 2 == 0 ? 4.6 : 3,
        fillOf(_dark),
      );
    }
  }
  canvas
    ..restore()
    ..drawPath(arch, lineOf(_dark, 4.4));
  for (final side in const [-1.0, 1.0]) {
    canvas.drawCircle(Offset(side * 38, -34), 4.4, fillOf(_hole));
  }
  canvas.restore();
}

/// The wooden sill with what the fast is broken with.
void _sill(Canvas canvas, Random random) {
  canvas
    ..drawRect(const Rect.fromLTRB(sceneLeft, 84, sceneRight, 900), fillOf(0x4A2118))
    ..drawRect(const Rect.fromLTRB(sceneLeft, 84, sceneRight, 90), fillOf(0xB0633A))
    ..drawOval(const Rect.fromLTRB(-420, 92, 160, 196), fillOf(0x6B3220))
    ..drawOval(const Rect.fromLTRB(-310, 100, 50, 176), fillOf(0x8A4526));
  for (var i = 0; i < 46; i++) {
    final x = sceneLeft + random.nextDouble() * sceneWidth;
    final y = 96 + random.nextDouble() * 110;
    final w = 90 + random.nextDouble() * 200;
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + w / 2, y - 4, x + w, y + 1),
      lineOf(i % 3 == 0 ? 0x7A3E26 : 0x391610, 2),
    );
  }
  // The carved front edge.
  canvas
    ..drawRect(const Rect.fromLTRB(sceneLeft, 212, sceneRight, 900), fillOf(0x2F120F))
    ..drawRect(const Rect.fromLTRB(sceneLeft, 206, sceneRight, 214), fillOf(0x8A4A2C));
  for (var x = -750.0; x < 760; x += 50) {
    canvas
      ..drawPath(
        polygon([(x, 222), (x + 21, 243), (x, 264), (x - 21, 243)]),
        fillOf(0x6B3220),
      )
      ..drawPath(
        polygon([(x, 233), (x + 10, 243), (x, 253), (x - 10, 243)]),
        fillOf(0x2F120F),
      )
      ..drawCircle(Offset(x + 25, 243), 3.6, fillOf(0x8A4A2C));
  }
  canvas.drawRect(const Rect.fromLTRB(sceneLeft, 272, sceneRight, 278), fillOf(0x8A4A2C));
  _dates(canvas, random, const Offset(150, 146));
  _glass(canvas, const Offset(-60, 166), .92);
  _glass(canvas, const Offset(-128, 184), 1);
  _basil(canvas, random, const Offset(-318, 168));
  _basil(canvas, random, const Offset(520, 160));
}

void _dates(Canvas canvas, Random random, Offset at) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..drawOval(const Rect.fromLTRB(-128, 10, 158, 58), fillOf(0x260D0B));
  for (var i = 0; i < 30; i++) {
    final row = i < 12 ? 0 : (i < 21 ? 1 : (i < 27 ? 2 : 3));
    final start = const [0, 12, 21, 27][row], count = const [12, 9, 6, 3][row];
    final x = ((i - start) - (count - 1) / 2) * 17.5;
    final y = -6.0 - row * 17 + x * x * .0009;
    canvas
      ..save()
      ..translate(x, y)
      ..rotate((random.nextDouble() - .5) * 1.5)
      ..drawOval(
        const Rect.fromLTRB(-18, -10, 18, 10),
        fillOf(const [0x5A2413, 0x6E2F18, 0x47190F][i % 3]),
      )
      ..drawOval(
        const Rect.fromLTRB(-13, -7, 8, 0),
        fillOf(i.isEven ? 0xA5552A : 0x8A421F),
      )
      ..drawLine(const Offset(-9, -5), const Offset(1, -5), lineOf(0xE8A565, 2.4))
      ..restore();
  }
  canvas
    ..drawPath(
      Path()
        ..moveTo(-124, -4)
        ..quadraticBezierTo(0, 26, 124, -4)
        ..quadraticBezierTo(98, 44, 44, 46)
        ..lineTo(-44, 46)
        ..quadraticBezierTo(-98, 44, -124, -4)
        ..close(),
      fillOf(0x2F8088),
    )
    ..drawPath(
      Path()
        ..moveTo(30, 18)
        ..quadraticBezierTo(80, 14, 124, -4)
        ..quadraticBezierTo(98, 44, 44, 46)
        ..close(),
      fillOf(0x1C5664),
    )
    ..drawPath(
      Path()
        ..moveTo(-124, -4)
        ..quadraticBezierTo(0, 26, 124, -4),
      lineOf(0xF6D59A, 5),
    );
  for (var i = -5; i <= 5; i++) {
    final x = i * 17.0, y = 27 - i * i * .55;
    canvas.drawPath(
      polygon([(x, y - 7), (x + 6, y), (x, y + 7), (x - 6, y)]),
      fillOf(0xF6D59A),
    );
  }
  canvas.restore();
}

/// A small waisted glass of tea.
void _glass(Canvas canvas, Offset at, double s) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(s)
    ..drawOval(const Rect.fromLTRB(-40, -8, 50, 16), fillOf(0x260D0B))
    ..drawOval(const Rect.fromLTRB(-38, -14, 38, 10), fillOf(0xF3E3C8))
    ..drawOval(const Rect.fromLTRB(-26, -10, 26, 5), fillOf(0xC9A98A));
  Path glass(double grow, double top) => Path()
    ..moveTo(-21 - grow, top)
    ..cubicTo(-21, -52, -11 - grow, -46, -13 - grow, -32)
    ..cubicTo(-24 - grow, -20, -22 - grow, -4, -11, 0)
    ..lineTo(11, 0)
    ..cubicTo(22 + grow, -4, 24 + grow, -20, 13 + grow, -32)
    ..cubicTo(11 + grow, -46, 21, -52, 21 + grow, top)
    ..close();
  canvas
    ..drawPath(glass(1, -76), Paint()..color = const Color(0x73FFE9D0))
    ..drawPath(glass(-2, -62), fillOf(0xB53A16))
    ..drawPath(
      Path()
        ..moveTo(-15, -58)
        ..cubicTo(-14, -48, -8, -44, -9, -32)
        ..cubicTo(-17, -22, -16, -10, -9, -4)
        ..lineTo(-2, -4)
        ..lineTo(-4, -58)
        ..close(),
      fillOf(0xF07A28),
    )
    ..drawOval(const Rect.fromLTRB(-22, -80, 22, -71), lineOf(0xFFF1DC, 2.4))
    ..drawLine(const Offset(13, -66), const Offset(8, -42), lineOf(0xFFF1DC, 2.4))
    ..restore();
}

void _basil(Canvas canvas, Random random, Offset at) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..drawOval(const Rect.fromLTRB(-66, 12, 84, 44), fillOf(0x260D0B));
  for (var i = 0; i < 64; i++) {
    final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble());
    canvas
      ..save()
      ..translate(cos(a) * d * 78, -92 + sin(a) * d * 62)
      ..rotate(a)
      ..drawOval(
        const Rect.fromLTRB(-9, -7, 15, 7),
        fillOf(
          const [0x1F4A40, 0x2C6650, 0x18382F, 0x4B8A5C][(i * 5 + (d * 3).toInt()) % 4],
        ),
      )
      ..drawLine(const Offset(-6, 0), const Offset(12, 0), lineOf(0x163229, 1.4))
      ..restore();
  }
  canvas
    ..drawPath(
      polygon(const [(-50, -44), (50, -44), (36, 28), (-36, 28)]),
      fillOf(0xB85F35),
    )
    ..drawPath(polygon(const [(8, -44), (50, -44), (36, 28), (4, 28)]), fillOf(0x7E3A25))
    ..drawRect(const Rect.fromLTRB(-56, -56, 56, -38), fillOf(0xD27A48))
    ..drawRect(const Rect.fromLTRB(10, -56, 56, -38), fillOf(0x96482C))
    ..restore();
}

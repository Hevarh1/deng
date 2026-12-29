import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// The wheat harvest on the terraces: reaped with sickles, bound and stood in stooks.
void harvest(Canvas canvas) {
  drawSky(canvas, 0xEFA238, 0xF6C055, 0xFCE7A6);
  drawCloud(canvas, 290, -1020, 260, const Color(0x40FFF6D8));
  drawCloud(canvas, -330, -880, 230, const Color(0x33FFF6D8));
  drawCloud(canvas, 420, -540, 220, const Color(0x59FFF6D8));
  drawCloud(canvas, -250, -384, 230, const Color(0x99FFF9E4));
  // Swallows over the fields.
  for (final (x, y, s) in const [
    (60.0, -412.0, 1.0),
    (116.0, -434.0, .8),
    (6.0, -434.0, .7),
    (-300.0, -1040.0, 1.0), //
    (-250.0, -1064.0, .7),
  ]) {
    canvas.drawPath(
      polygon([
        (x - 26 * s, y - 12 * s),
        (x - 8 * s, y - 5 * s),
        (x, y - 7 * s),
        (x + 9 * s, y - 7 * s), //
        (x + 25 * s, y - 18 * s),
        (x + 12 * s, y),
        (x + 3 * s, y + 3 * s),
        (x + 7 * s, y + 17 * s),
        (x, y + 7 * s), (x - 7 * s, y + 16 * s), (x - 5 * s, y + 2 * s),
      ]),
      fillOf(0x5A3040),
    );
  }
  final random = Random(27);
  _range(canvas, random, 0xC98A7C, 0xB57672, const [
    (-760, -280), (-600, -330), (-430, -300), (-260, -350), (-140, -318), (-30, -388), //
    (60, -350), (170, -400), (290, -330), (430, -350), (600, -310), (760, -340),
  ]);
  _range(canvas, random, 0xA9666C, 0x955660, const [
    (-760, -220), (-560, -250), (-380, -210), (-200, -260), (-60, -214), (90, -270), //
    (240, -214), (420, -250), (600, -210), (760, -240),
  ]);
  drawLand(canvas, 0xB98A3C, const [
    (-760, -120), (-300, -150), (0, -172), (300, -150), (760, -120), //
  ]);
  _village(canvas, random);
  _terraces(canvas, random, -1);
  _terraces(canvas, random, 1);
  drawLand(canvas, 0xE9B23F, const [
    (-760, -40), (-420, -34), (-120, -50), (180, -46), (480, -30), (760, -44), //
  ]);
  _threshing(canvas);
  _tree(canvas, random);
  _field(canvas, random);
  _front(canvas, random);
}

void _range(
  Canvas canvas,
  Random random,
  int color,
  int shade,
  List<(double, double)> ridge,
) {
  final dark = Path();
  for (var i = 0; i < ridge.length - 1; i++) {
    final (x0, y0) = ridge[i];
    final (x1, y1) = ridge[i + 1];
    for (var j = 0; j < 4; j++) {
      final t = j / 4, h = 40 + random.nextDouble() * 80;
      final p = Offset(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t);
      final lean = (y1 - y0) * .22;
      dark.addPolygon([
        p,
        p + Offset(16, h * .34),
        p + Offset(lean + 8, h * .6),
        p + Offset(lean * 1.6 + 14, h * 1.3),
        p + Offset(lean - 8, h * .66),
        p + Offset(2, h * .34),
      ], true);
    }
  }
  canvas
    ..drawPath(polygon([...ridge, (760, 0), (-760, 0)]), fillOf(color))
    ..drawPath(dark, fillOf(shade));
}

/// Flat-roofed houses between the slopes, straw stacked on the roofs.
void _village(Canvas canvas, Random random) {
  for (var row = 0; row < 3; row++) {
    drawHouses(
      canvas,
      random,
      base: (x) => -150 + row * 27 + x.abs() * .08,
      from: -190 - row * 16,
      to: 170 + row * 16,
      walls: const [0xE8C48C, 0xD9AC74, 0xF0D5A2, 0xC99866],
      window: 0x5A3540,
      size: .62 + row * .12,
    );
  }
  drawBushes(canvas, random, 0x6E7A3A, 40, const Rect.fromLTRB(-260, -76, 260, -60), 10);
  for (final (x, h) in const [
    (-214.0, 84.0),
    (-196.0, 100.0),
    (190.0, 94.0),
    (210.0, 76.0),
    (18.0, 70.0),
  ]) {
    drawPoplar(canvas, x, -66, h, 0x5E7038);
  }
}

/// Terraces stepping down a hillside, each with its wall; some reaped, some standing.
void _terraces(Canvas canvas, Random random, double side) {
  canvas
    ..save()
    ..scale(side, 1);
  for (var k = 0; k < 8; k++) {
    final near = k / 7;
    final y = -322.0 + k * 34 + k * k * .7, end = 440.0 - k * 34 + (k * 29 % 5) * 6;
    final reaped = (k + (side > 0 ? 1 : 0)) % 3 == 1;
    Path slab(double drop) => Path()
      ..moveTo(780, y - 26 + drop)
      ..cubicTo(660, y - 40 + drop, end + 130, y - 22 + drop, end + 24, y + 12 + drop)
      ..quadraticBezierTo(end - 12, y + 26 + drop, end + 18, y + 38 + drop)
      ..lineTo(780, y + 70 + drop)
      ..close();
    // Wall below, field on top.
    canvas
      ..drawPath(slab(13 + near * 5), fillOf(0x9A6A3C))
      ..drawPath(
        slab(0),
        fillOf(reaped ? 0xF5D584 : const [0xE2A233, 0xEDB445, 0xD9942B][k % 3]),
      );
    final lines = Path();
    for (var i = 0; i < 22; i++) {
      final t = i / 21, x = end + 40 + (770 - end) * t;
      final top = y + 12 - 44 * sin(t * pi * .5) + 6;
      if (reaped) {
        lines
          ..moveTo(x, top + 6)
          ..lineTo(x - 26, top + 34);
      } else {
        for (var j = 0; j < 3; j++) {
          final a = Offset(x + random.nextDouble() * 20, top + random.nextDouble() * 26);
          lines
            ..moveTo(a.dx, a.dy)
            ..lineTo(a.dx + 1.6, a.dy - 7);
        }
      }
    }
    canvas.drawPath(lines, lineOf(reaped ? 0xE0B45C : 0xF8D274, reaped ? 1.8 : 2.2));
    if (reaped) {
      for (var i = 0; i < 6; i++) {
        final t = .1 + i * .15, x = end + 40 + (770 - end) * t;
        _stook(
          canvas,
          x,
          y + 24 - 44 * sin(t * pi * .5) + (i.isEven ? 10 : 0),
          .3 + near * .2,
        );
      }
    }
    if (k % 3 == 2) {
      final x = end + 60 + random.nextDouble() * 60;
      drawBushes(canvas, random, 0x7C7E38, 5, Rect.fromLTWH(x, y - 14, 46, 10), 11);
    }
  }
  canvas.restore();
}

/// Sheaves leaning together, ears up.
void _stook(Canvas canvas, double x, double y, double s) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s);
  void sheaf(double lean, int body, int ears, int dark) {
    canvas
      ..save()
      ..rotate(lean)
      ..drawPath(
        Path()
          ..moveTo(-17, 0)
          ..quadraticBezierTo(-10, -22, -7, -38)
          ..quadraticBezierTo(-14, -52, -20, -66)
          ..lineTo(20, -66)
          ..quadraticBezierTo(14, -52, 7, -38)
          ..quadraticBezierTo(10, -22, 17, 0)
          ..close(),
        fillOf(body),
      )
      ..drawPath(
        Path()
          ..moveTo(4, 0)
          ..quadraticBezierTo(4, -22, 2, -38)
          ..quadraticBezierTo(8, -52, 10, -66)
          ..lineTo(20, -66)
          ..quadraticBezierTo(14, -52, 7, -38)
          ..quadraticBezierTo(10, -22, 17, 0)
          ..close(),
        fillOf(dark),
      );
    final straw = lineOf(dark, 1.6);
    for (final k in const [-10.0, -4.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(k, 0)
          ..quadraticBezierTo(k * .4, -30, k * .4, -38)
          ..quadraticBezierTo(k * .9, -52, k * 1.3, -64),
        straw,
      );
    }
    for (var i = -3; i <= 3; i++) {
      canvas
        ..save()
        ..translate(i * 5.6, -65)
        ..rotate(i * .13)
        ..drawOval(const Rect.fromLTRB(-3.6, -21, 3.6, 3), fillOf(i.isEven ? ears : dark))
        ..restore();
    }
    canvas
      ..drawRect(const Rect.fromLTRB(-8, -41, 8, -35), fillOf(0x9A5E2C))
      ..restore();
  }

  sheaf(-.3, 0xDB9E38, 0xE9B44E, 0xB97A28);
  sheaf(.3, 0xDB9E38, 0xE9B44E, 0xB97A28);
  sheaf(0, 0xF2C25A, 0xFAD884, 0xCF9034);
  canvas.restore();
}

/// Oxen treading out the corn on the threshing floor, at the right.
void _threshing(Canvas canvas) {
  canvas
    ..drawOval(const Rect.fromLTRB(236, -44, 520, 4), fillOf(0xF7DC94))
    ..drawPath(
      Path()
        ..moveTo(440, -20)
        ..quadraticBezierTo(470, -78, 506, -84)
        ..quadraticBezierTo(544, -74, 566, -18)
        ..close(),
      fillOf(0xF2C25A),
    )
    ..drawPath(
      Path()
        ..moveTo(506, -84)
        ..quadraticBezierTo(544, -74, 566, -18)
        ..lineTo(520, -18)
        ..quadraticBezierTo(524, -60, 506, -84)
        ..close(),
      fillOf(0xD29A3C),
    );
  for (final (x, y, color, dark) in const [
    (318.0, -16.0, 0x7A4632, 0x5A3028), (352.0, -10.0, 0xA5633C, 0x7E4730), //
  ]) {
    canvas
      ..save()
      ..translate(x, y);
    for (final lx in const [-20.0, -13.0, 12.0, 19.0]) {
      canvas.drawRect(Rect.fromLTRB(lx - 2, -14, lx + 2, 0), fillOf(dark));
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(-26, -32)
          ..quadraticBezierTo(0, -38, 18, -38)
          ..quadraticBezierTo(30, -38, 34, -30)
          ..lineTo(44, -26)
          ..lineTo(43, -19)
          ..lineTo(30, -20)
          ..quadraticBezierTo(22, -8, 0, -9)
          ..quadraticBezierTo(-24, -9, -26, -32)
          ..close(),
        fillOf(color),
      )
      ..drawPath(
        Path()
          ..moveTo(32, -32)
          ..quadraticBezierTo(34, -44, 42, -43),
        lineOf(0xF3E0B8, 2.6)..strokeCap = StrokeCap.round,
      )
      ..restore();
  }
  canvas
    ..drawLine(const Offset(342, -46), const Offset(384, -42), lineOf(0x5A3028, 4))
    ..drawLine(const Offset(352, -40), const Offset(284, -20), lineOf(0x5A3028, 2));
  _standing(canvas, 276, 0, 74, 0xF3E6CC, 0x6A4A3C, 0x8E2F2F);
}

/// The big mulberry at the edge of the field, with someone's lunch in its shade.
void _tree(Canvas canvas, Random random) {
  canvas
    ..drawOval(const Rect.fromLTRB(-520, -14, -250, 26), fillOf(0xC48A32))
    ..drawPath(
      Path()
        ..moveTo(-402, 10)
        ..cubicTo(-388, -40, -396, -70, -420, -104)
        ..lineTo(-406, -108)
        ..quadraticBezierTo(-388, -86, -380, -74)
        ..quadraticBezierTo(-368, -96, -350, -112)
        ..lineTo(-340, -104)
        ..cubicTo(-364, -70, -366, -40, -362, 10)
        ..close(),
      fillOf(0x5E3C30),
    );
  for (final (color, dy, r, n) in const [
    (0x59642E, 0.0, 34.0, 26),
    (0x78803A, -16.0, 28.0, 22),
    (0x9BA04A, -32.0, 17.0, 20),
  ]) {
    final leaves = Path();
    for (var i = 0; i < n; i++) {
      final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble());
      leaves.addOval(
        Rect.fromCircle(
          center: Offset(-382 + cos(a) * d * 92, -146 + dy + sin(a) * d * 46),
          radius: r * (.7 + random.nextDouble() * .5),
        ),
      );
    }
    canvas.drawPath(leaves, fillOf(color));
  }
  // A water jar and a bundle.
  canvas
    ..drawPath(
      Path()
        ..moveTo(-338, -22)
        ..lineTo(-326, -22)
        ..quadraticBezierTo(-326, -16, -320, -10)
        ..quadraticBezierTo(-316, 8, -326, 12)
        ..lineTo(-338, 12)
        ..quadraticBezierTo(-348, 8, -344, -10)
        ..quadraticBezierTo(-338, -16, -338, -22)
        ..close(),
      fillOf(0xB5562E),
    )
    ..drawOval(const Rect.fromLTRB(-312, -6, -284, 14), fillOf(0xB02F33))
    ..drawPath(
      polygon(const [(-302, -4), (-308, -14), (-298, -8), (-290, -15), (-294, -4)]),
      fillOf(0xD9583A),
    );
}

/// The field itself: standing wheat behind, stubble and stooks in front, and the reapers
/// along the line between them.
void _field(Canvas canvas, Random random) {
  double edge(double x) => 34 + 10 * sin(x * .008) + x * .012;
  final wheat = Path()..moveTo(-760, 300);
  for (var x = -760.0; x <= 760; x += 5) {
    wheat
      ..lineTo(x, edge(x) - 34 - random.nextDouble() * 9)
      ..lineTo(x + 2.5, edge(x) - 27);
  }
  canvas.drawPath(wheat..lineTo(760, 300), fillOf(0xD9942B));
  final light = Path(), dark = Path();
  for (var i = 0; i < 620; i++) {
    final x = -760 + random.nextDouble() * 1520,
        y = edge(x) - 32 + random.nextDouble() * 24;
    (i % 3 == 0 ? dark : light)
      ..moveTo(x, y)
      ..lineTo(x + 2.4, y - 9);
  }
  canvas
    ..drawPath(dark, lineOf(0xB87722, 2.6)..strokeCap = StrokeCap.round)
    ..drawPath(light, lineOf(0xF7CB62, 3)..strokeCap = StrokeCap.round);
  // Stubble.
  canvas.drawPath(
    Path()
      ..moveTo(-760, edge(-760))
      ..quadraticBezierTo(-380, edge(-380) - 8, 0, edge(0))
      ..quadraticBezierTo(380, edge(380) + 8, 760, edge(760))
      ..lineTo(760, 900)
      ..lineTo(-760, 900)
      ..close(),
    fillOf(0xF3CF7C),
  );
  final stubble = Path(), bright = Path();
  for (var row = 0; row < 15; row++) {
    final y = 46 + row * 9.0 + row * row * .5;
    for (var x = -760 + random.nextDouble() * 20; x < 760; x += 9 + row * 1.1) {
      final h = 5 + row * .8;
      ((row + x ~/ 40) % 4 == 0 ? bright : stubble)
        ..moveTo(x, y + edge(x) - 34)
        ..lineTo(x + (random.nextDouble() - .5) * 4, y + edge(x) - 34 - h);
    }
  }
  canvas
    ..drawPath(stubble, lineOf(0xD9A34A, 2.4))
    ..drawPath(bright, lineOf(0xFDEDB8, 2.4));
  for (final (x, y, s) in const [
    (-560.0, 78.0, .8),
    (-450.0, 92.0, .9),
    (-300.0, 78.0, .8),
    (300.0, 80.0, .82),
    (420.0, 96.0, .94), //
    (560.0, 84.0, .86), (650.0, 104.0, 1.0), (-660.0, 100.0, .95),
  ]) {
    canvas.drawOval(
      Rect.fromLTWH(x - 34 * s, y - 7 * s, 92 * s, 16 * s),
      fillOf(0xD59C44),
    );
    _stook(canvas, x, y, s);
  }
  _reaper(canvas, -196, 74, 1.12, 0xF6EEDA, 0x4A5F7C, 0x7A2E30, false);
  _reaper(canvas, -58, 82, 1.16, 0xC9384A, 0x2F7480, 0xF7E6B8, true);
  _reaper(canvas, 82, 80, 1.14, 0x5E7A9A, 0x6A4A3C, 0xD9B06A, false);
  _carrier(canvas, 206, 152, 1.3);
  _binder(canvas, -330, 146, 1.2);
}

/// Bent over with a sickle, a handful of stalks in the other hand.
void _reaper(
  Canvas canvas,
  double x,
  double y,
  double s,
  int top,
  int below,
  int sash,
  bool woman,
) {
  Color shade(int c) => Color.lerp(Color(0xFF000000 | c), const Color(0xFF4A1E30), .34)!;
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s)
    ..drawOval(const Rect.fromLTRB(-30, -5, 60, 8), fillOf(0xD59C44));
  // Stalks about to fall.
  for (var i = 0; i < 9; i++) {
    final sx = 50 + i * 3.4;
    canvas
      ..drawLine(
        Offset(sx, 2),
        Offset(sx - 3 + i * .4, -38),
        lineOf(i.isEven ? 0xC98A2C : 0xE9B44E, 2),
      )
      ..drawOval(
        Rect.fromLTWH(sx - 6 + i * .4, -52, 5, 16),
        fillOf(i.isEven ? 0xF7CB62 : 0xDB9E38),
      );
  }
  if (woman) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(-14, -56)
          ..cubicTo(-24, -40, -26, -16, -24, -1)
          ..quadraticBezierTo(0, 4, 22, -1)
          ..cubicTo(20, -20, 14, -42, 8, -56)
          ..close(),
        fillOf(below),
      )
      ..drawPath(
        Path()
          ..moveTo(-14, -56)
          ..cubicTo(-24, -40, -26, -16, -24, -1)
          ..quadraticBezierTo(-14, 1.6, -6, 1.8)
          ..cubicTo(-8, -20, -8, -40, -4, -56)
          ..close(),
        Paint()..color = shade(below),
      );
    for (var i = 0; i < 9; i++) {
      canvas.drawCircle(Offset(-21 + i * 5.0, -5), 1.1, fillOf(0xF9DFA0));
    }
  } else {
    canvas
      ..drawOval(const Rect.fromLTRB(-17, -4, -4, 2), fillOf(0x4A2E2C))
      ..drawOval(const Rect.fromLTRB(9, -4, 23, 2), fillOf(0x4A2E2C))
      ..drawPath(
        Path()
          ..moveTo(-14, -57)
          ..cubicTo(-23, -42, -24, -20, -19, -4)
          ..quadraticBezierTo(-10, 0, -4, -4)
          ..cubicTo(-3, -18, 0, -28, 2, -36)
          ..lineTo(4, -56)
          ..close(),
        Paint()..color = shade(below),
      )
      ..drawPath(
        Path()
          ..moveTo(-8, -57)
          ..cubicTo(-8, -40, 2, -20, 6, -4)
          ..quadraticBezierTo(14, 0, 20, -5)
          ..cubicTo(20, -26, 16, -46, 9, -56)
          ..close(),
        fillOf(below),
      );
  }
  // The far arm, holding the stalks.
  canvas
    ..drawPath(
      Path()
        ..moveTo(30, -60)
        ..lineTo(42, -42)
        ..lineTo(54, -32),
      Paint()
        ..color = shade(top)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawCircle(const Offset(56, -31), 3.2, fillOf(0xB5764E))
    // Back and shoulders.
    ..drawPath(
      Path()
        ..moveTo(-13, -56)
        ..cubicTo(-10, -72, 14, -80, 32, -74)
        ..quadraticBezierTo(42, -68, 36, -58)
        ..quadraticBezierTo(18, -50, 9, -50)
        ..close(),
      fillOf(top),
    )
    ..drawPath(
      Path()
        ..moveTo(-3, -53)
        ..quadraticBezierTo(16, -60, 38, -62)
        ..quadraticBezierTo(34, -56, 18, -51)
        ..lineTo(9, -49)
        ..close(),
      Paint()..color = shade(top),
    )
    ..drawPath(
      polygon(const [(-15, -60), (-9, -68), (11, -53), (7, -47), (-13, -51)]),
      fillOf(sash),
    )
    // The near arm and the sickle.
    ..drawPath(
      Path()
        ..moveTo(28, -66)
        ..lineTo(32, -44)
        ..lineTo(42, -24),
      lineOf(top, 7.6)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawCircle(const Offset(43, -21), 3.4, fillOf(0xC98A60))
    ..drawLine(const Offset(38, -22), const Offset(49, -18), lineOf(0x6A3E28, 3.6))
    ..drawPath(
      Path()
        ..moveTo(48, -20)
        ..cubicTo(62, -8, 78, -14, 74, -32)
        ..cubicTo(74, -20, 62, -16, 50, -22)
        ..close(),
      fillOf(0xF4F1E6),
    );
  // Head bowed, wrapped against the sun.
  if (woman) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(32, -70)
          ..cubicTo(34, -88, 56, -84, 55, -68)
          ..quadraticBezierTo(54, -60, 47, -58)
          ..quadraticBezierTo(38, -58, 30, -66)
          ..lineTo(20, -66)
          ..close(),
        fillOf(0xF7E6B8),
      )
      ..drawPath(
        Path()
          ..moveTo(55, -68)
          ..quadraticBezierTo(54, -60, 47, -58)
          ..quadraticBezierTo(38, -58, 30, -66)
          ..quadraticBezierTo(44, -64, 55, -68)
          ..close(),
        fillOf(0xDDBE84),
      );
  } else {
    canvas
      ..drawOval(const Rect.fromLTRB(36, -74, 49, -57), fillOf(0xB5764E))
      ..drawPath(
        polygon(const [(33, -76), (38, -72), (32, -56), (26, -60)]),
        fillOf(0xCDB894),
      )
      ..drawOval(const Rect.fromLTRB(32, -83, 53, -67), fillOf(0xF3E6CC));
    for (final d in const [0.0, 4.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(33, -77 + d)
          ..quadraticBezierTo(42, -72 + d, 52, -78 + d),
        lineOf(0x5A3A40, 1.2),
      );
    }
  }
  canvas.restore();
}

/// Someone standing, seen from behind.
void _standing(
  Canvas canvas,
  double x,
  double y,
  double h,
  int coat,
  int legs,
  int sash,
) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(h / 100);
  for (final k in const [-1.0, 1.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(0, -56)
        ..lineTo(k * 9.6, -56)
        ..cubicTo(k * 14, -42, k * 15, -22, k * 13, -4)
        ..quadraticBezierTo(k * 8, 0, k * 3, -3)
        ..cubicTo(k * 2, -18, k, -30, 0, -38)
        ..close(),
      fillOf(legs),
    );
  }
  canvas
    ..drawPath(
      polygon(const [
        (-5, -83),
        (-13, -78),
        (-15, -58),
        (-9, -56),
        (9, -56),
        (15, -58),
        (13, -78),
        (5, -83),
      ]),
      fillOf(coat),
    )
    ..drawRect(const Rect.fromLTRB(-10.4, -63, 10.4, -54), fillOf(sash))
    ..drawOval(const Rect.fromLTRB(-5, -97, 5, -82), fillOf(0x6A4234))
    ..drawOval(const Rect.fromLTRB(-8, -102, 8, -90), fillOf(0xF3E6CC))
    ..restore();
}

/// A woman walking off with a sheaf on her shoulder.
void _carrier(Canvas canvas, double x, double y, double s) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s)
    ..drawOval(const Rect.fromLTRB(-22, -5, 60, 8), fillOf(0xD59C44))
    ..drawPath(
      Path()
        ..moveTo(-8, -62)
        ..lineTo(8, -62)
        ..cubicTo(12, -42, 17, -20, 20, -2)
        ..quadraticBezierTo(0, 4, -18, -1)
        ..cubicTo(-16, -22, -12, -44, -8, -62)
        ..close(),
      fillOf(0x3E7A56),
    )
    ..drawPath(
      Path()
        ..moveTo(1, -62)
        ..lineTo(8, -62)
        ..cubicTo(12, -42, 17, -20, 20, -2)
        ..quadraticBezierTo(12, 1, 6, 1.4)
        ..cubicTo(6, -20, 4, -42, 1, -62)
        ..close(),
      fillOf(0x2C5C46),
    )
    ..drawPath(
      polygon(const [(-5, -83), (-11, -79), (-9, -61), (9, -61), (11, -79), (5, -83)]),
      fillOf(0x7A2E4C),
    )
    ..drawRect(const Rect.fromLTRB(-9, -64, 9, -60), fillOf(0xF2B63C));
  for (var i = 0; i < 9; i++) {
    canvas.drawCircle(Offset(-15 + i * 4.0, -6), 1.1, fillOf(0xF9DFA0));
  }
  final arm = lineOf(0x4E9068, 6.6)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas
    ..drawPath(
      Path()
        ..moveTo(-9, -78)
        ..lineTo(-15, -66)
        ..lineTo(-12, -54),
      arm,
    )
    ..drawPath(
      Path()
        ..moveTo(-8, -84)
        ..cubicTo(-10, -106, 10, -106, 8, -84)
        ..lineTo(0, -64)
        ..close(),
      fillOf(0xE9583A),
    )
    ..drawPath(
      Path()
        ..moveTo(0, -101)
        ..cubicTo(9, -100, 9, -92, 8, -84)
        ..lineTo(0, -64)
        ..quadraticBezierTo(4, -84, 0, -101)
        ..close(),
      fillOf(0xB8402F),
    )
    // The sheaf across her shoulder.
    ..save()
    ..translate(10, -84)
    ..rotate(1.15)
    ..translate(0, 34)
    ..scale(1.02);
  _sheafOnly(canvas);
  canvas
    ..restore()
    ..drawPath(
      Path()
        ..moveTo(9, -78)
        ..lineTo(20, -76)
        ..lineTo(18, -90),
      arm,
    )
    ..restore();
}

void _sheafOnly(Canvas canvas) {
  canvas
    ..drawPath(
      Path()
        ..moveTo(-13, 6)
        ..quadraticBezierTo(-9, -20, -7, -36)
        ..quadraticBezierTo(-13, -52, -18, -64)
        ..lineTo(18, -64)
        ..quadraticBezierTo(13, -52, 7, -36)
        ..quadraticBezierTo(9, -20, 13, 6)
        ..close(),
      fillOf(0xF2C25A),
    )
    ..drawPath(
      Path()
        ..moveTo(3, 6)
        ..quadraticBezierTo(3, -20, 2, -36)
        ..quadraticBezierTo(7, -52, 9, -64)
        ..lineTo(18, -64)
        ..quadraticBezierTo(13, -52, 7, -36)
        ..quadraticBezierTo(9, -20, 13, 6)
        ..close(),
      fillOf(0xCF9034),
    );
  for (var i = -3; i <= 3; i++) {
    canvas
      ..save()
      ..translate(i * 5.2, -63)
      ..rotate(i * .13)
      ..drawOval(
        const Rect.fromLTRB(-3.6, -20, 3.6, 3),
        fillOf(i.isEven ? 0xFAD884 : 0xDB9E38),
      )
      ..restore();
  }
  canvas.drawRect(const Rect.fromLTRB(-8, -39, 8, -33), fillOf(0x9A5E2C));
}

/// A man on one knee, tying a sheaf.
void _binder(Canvas canvas, double x, double y, double s) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s)
    ..drawOval(const Rect.fromLTRB(-34, -5, 80, 9), fillOf(0xD59C44))
    ..save()
    ..translate(46, 2)
    ..scale(1.05);
  _sheafOnly(canvas);
  canvas
    ..restore()
    ..drawPath(
      Path()
        ..moveTo(-16, -36)
        ..cubicTo(-28, -24, -32, -6, -26, 0)
        ..lineTo(8, 1)
        ..quadraticBezierTo(12, -8, 4, -14)
        ..lineTo(8, -36)
        ..close(),
      fillOf(0x59423E),
    )
    ..drawPath(
      Path()
        ..moveTo(-6, -36)
        ..cubicTo(10, -38, 26, -32, 26, -22)
        ..lineTo(25, 0)
        ..lineTo(11, 0)
        ..lineTo(8, -16)
        ..close(),
      fillOf(0x755A4E),
    )
    ..drawOval(const Rect.fromLTRB(9, -4, 28, 3), fillOf(0x4A2E2C))
    ..drawPath(
      Path()
        ..moveTo(-16, -40)
        ..cubicTo(-20, -58, -6, -70, 8, -68)
        ..quadraticBezierTo(18, -64, 14, -50)
        ..lineTo(8, -38)
        ..close(),
      fillOf(0xF6EEDA),
    )
    ..drawPath(
      Path()
        ..moveTo(-16, -40)
        ..cubicTo(-20, -58, -12, -66, -4, -68)
        ..quadraticBezierTo(-10, -54, -6, -39)
        ..close(),
      fillOf(0xD9BE98),
    )
    ..drawPath(
      polygon(const [(-18, -44), (10, -42), (9, -33), (-18, -35)]),
      fillOf(0x2F6A74),
    )
    ..drawPath(
      Path()
        ..moveTo(6, -62)
        ..lineTo(22, -48)
        ..lineTo(38, -38),
      lineOf(0xEADBBE, 7.6)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawCircle(const Offset(40, -37), 3.4, fillOf(0xC98A60))
    ..drawOval(const Rect.fromLTRB(7, -82, 20, -65), fillOf(0xB5764E))
    ..drawPath(polygon(const [(4, -84), (9, -80), (4, -64), (-3, -68)]), fillOf(0xCDB894))
    ..drawOval(const Rect.fromLTRB(3, -92, 24, -76), fillOf(0xF3E6CC));
  for (final d in const [0.0, 4.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(4, -86 + d)
        ..quadraticBezierTo(13, -81 + d, 23, -87 + d),
      lineOf(0x5A3A40, 1.2),
    );
  }
  canvas.restore();
}

/// Uncut wheat at the near edge, ear by ear, with poppies and cornflowers in it.
void _front(Canvas canvas, Random random) {
  void ear(double x, double y, double h, double lean, int light, int dark, double s) {
    final top = Offset(x + lean, y - h);
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + lean * .1, y - h * .6, top.dx, top.dy),
      lineOf(dark, 3 * s),
    );
    canvas
      ..save()
      ..translate(top.dx, top.dy)
      ..rotate(atan2(lean, h) * 1.5)
      ..scale(s);
    final beard = Path(), grain = Path(), shaded = Path();
    for (var i = 0; i < 6; i++) {
      for (final k in const [-1.0, 1.0]) {
        final gy = -3.0 - i * 7;
        beard
          ..moveTo(k * 4, gy - 4)
          ..lineTo(k * (11 - i * .7), gy - 32);
        (k < 0 ? grain : shaded).addPath(
          Path()
            ..moveTo(0, gy + 3)
            ..quadraticBezierTo(k * 9, gy, k * 6.4, gy - 10)
            ..quadraticBezierTo(k * 1, gy - 8, 0, gy + 3)
            ..close(),
          Offset.zero,
        );
      }
    }
    canvas
      ..drawPath(beard, lineOf(light, 1.2))
      ..drawPath(shaded, fillOf(dark))
      ..drawPath(grain, fillOf(light))
      ..drawOval(const Rect.fromLTRB(-3, -52, 3, -40), fillOf(light))
      ..restore();
  }

  for (final (y, color, step) in const [
    (222.0, 0xC98A2C, 17.0),
    (262.0, 0xA86A22, 20.0),
  ]) {
    final near = y > 240;
    final bed = Path()..moveTo(-760, 320);
    double dip(double x) => (1 - (x / 760).abs()) * (near ? 14 : 34);
    for (var x = -760.0; x <= 760; x += 6) {
      bed
        ..lineTo(x, y + dip(x) - 8 - random.nextDouble() * 22)
        ..lineTo(x + 3, y + dip(x) + 4);
    }
    canvas.drawPath(bed..lineTo(760, 320), fillOf(color));
    var i = 0;
    for (
      var x = -756 + random.nextDouble() * step;
      x < 760;
      x += step * (.6 + random.nextDouble() * .7)
    ) {
      final h = (near ? 58 : 48) + random.nextDouble() * 30;
      ear(
        x,
        y + dip(x) + 6,
        h,
        6 + random.nextDouble() * 14,
        const [0xFBD77E, 0xF2BC4C, 0xFFE6A4][i % 3],
        near ? 0xA86A22 : 0xC98A2C,
        near ? 1.0 : .82,
      );
      if (++i % 6 == 0) {
        final at = Offset(x + 9, y + dip(x) - h * .7);
        if (i % 12 == 0) {
          canvas
            ..drawCircle(at, 9, fillOf(0x3F62A8))
            ..drawCircle(at, 4, fillOf(0x2A3F78));
          for (var k = 0; k < 8; k++) {
            canvas.drawCircle(
              at + Offset(cos(k * pi / 4) * 9, sin(k * pi / 4) * 8),
              3.4,
              fillOf(0x5C83C9),
            );
          }
        } else {
          canvas
            ..drawOval(
              Rect.fromCenter(center: at + const Offset(-6, 0), width: 19, height: 20),
              fillOf(0xC42A22),
            )
            ..drawOval(
              Rect.fromCenter(center: at + const Offset(6, 0), width: 19, height: 20),
              fillOf(0xD93A28),
            )
            ..drawOval(
              Rect.fromCenter(center: at + const Offset(0, 4), width: 19, height: 15),
              fillOf(0xF0523A),
            )
            ..drawCircle(at, 3.6, fillOf(0x3A1420));
        }
      }
    }
  }
  drawGround(canvas, 0x8E5520, 288);
}

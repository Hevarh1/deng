import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Spring: poppies, buttercups and grape hyacinths in the high meadows, below
/// mountains that still have their snow.
void spring(Canvas canvas) {
  drawSky(canvas, 0x13558F, 0x2775B4, 0x8FCBE2);
  drawCloud(canvas, -270, -1022, 250, const Color(0x2EFFFFFF));
  drawCloud(canvas, 350, -900, 240, const Color(0x24FFFFFF));
  drawCloud(canvas, -440, -640, 230, const Color(0x24FFFFFF));
  drawCloud(canvas, 300, -376, 250, const Color(0xCCFFFFFF));
  drawCloud(canvas, -330, -390, 200, const Color(0xB3FFFFFF));
  // Storks, back from the south.
  _storks(canvas);
  final random = Random(3);
  _snowy(canvas, random, 0xF6FAFC, 0xA9C6DE, 0x8099B8, const [
    (-760, -290), (-650, -352), (-560, -318), (-430, -398), (-330, -336), (-250, -372), //
    (-150, -318), (-40, -424), (40, -380), (90, -404), (200, -300), (310, -350),
    (400, -322), (510, -410), (620, -340), (700, -368), (760, -320),
  ], -120);
  // Green shoulders with the last patches of snow.
  drawLand(canvas, 0x4E8C78, const [
    (-760, -190), (-560, -236), (-330, -160), (-100, -196), (140, -140), (380, -214), //
    (600, -176), (760, -230),
  ]);
  drawLand(canvas, 0x3F7E66, const [
    (-760, -120), (-600, -180), (-420, -130), (-200, -150), (60, -96), (330, -150), //
    (560, -120), (760, -168),
  ]);
  for (final (x, y, w) in const [
    (-590.0, -196.0, 70.0), (-300.0, -140.0, 44.0), (-120.0, -166.0, 74.0), //
    (-40.0, -140.0, 40.0), (330.0, -178.0, 80.0), (420.0, -150.0, 46.0),
    (240.0, -136.0, 38.0), (610.0, -146.0, 60.0), (-480.0, -156.0, 40.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x - w * .5, y + w * .02)
        ..cubicTo(x - w * .4, y - w * .16, x - w * .1, y - w * .06, x, y - w * .14)
        ..cubicTo(x + w * .2, y - w * .2, x + w * .5, y - w * .1, x + w * .48, y)
        ..cubicTo(x + w * .4, y + w * .12, x + w * .1, y + w * .04, x, y + w * .12)
        ..cubicTo(
          x - w * .2,
          y + w * .2,
          x - w * .44,
          y + w * .14,
          x - w * .5,
          y + w * .02,
        )
        ..close(),
      fillOf(0xEAF3F4),
    );
  }
  drawLand(canvas, 0x5C9C4E, const [
    (-760, -60),
    (-520, -112),
    (-260, -58),
    (0, -40),
    (260, -66),
    (520, -104),
    (760, -58), //
  ]);
  // Terraces and tracks on the hill.
  final path = lineOf(0x7DB55F, 4)..strokeCap = StrokeCap.round;
  for (final (x0, y0, x1, y1) in const [
    (-700.0, -64.0, -330.0, -44.0), (-650.0, -84.0, -400.0, -66.0), //
    (330.0, -62.0, 720.0, -50.0), (400.0, -82.0, 640.0, -74.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x0, y0)
        ..quadraticBezierTo((x0 + x1) / 2, min(y0, y1) - 22, x1, y1),
      path,
    );
  }
  _hamlet(canvas);
  drawBushes(canvas, random, 0x2F6A3E, 46, const Rect.fromLTRB(-760, -34, -130, -16), 12);
  drawBushes(canvas, random, 0x2F6A3E, 46, const Rect.fromLTRB(130, -34, 760, -16), 12);
  for (final (x, h) in const [
    (-232.0, 88.0), (-210.0, 104.0), (-186.0, 80.0), (196.0, 92.0), (220.0, 110.0), //
    (246.0, 90.0), (-560.0, 100.0), (-536.0, 84.0), (590.0, 96.0),
  ]) {
    drawPoplar(canvas, x, -10, h, 0x3D7E3F);
  }
  // The meadow.
  drawLand(canvas, 0x76B04A, const [
    (-760, -14), (-380, -30), (0, -6), (380, -30), (760, -12), //
  ]);
  for (final (x, y, s) in const [
    (-330.0, 4.0, 1.0), (330.0, 10.0, 1.2), (-470.0, 20.0, 1.35), (500.0, 24.0, 1.4), //
  ]) {
    _almond(canvas, x, y, s, random);
  }
  drawLand(canvas, 0x5E9C41, const [
    (-760, 44), (-420, 24), (-60, 46), (300, 22), (760, 44), //
  ]);
  // The brook, from the snow down to the front.
  canvas.drawPath(
    Path()
      ..moveTo(-6, -8)
      ..cubicTo(60, 14, 70, 24, 6, 42)
      ..cubicTo(-90, 66, -100, 92, -20, 118)
      ..cubicTo(60, 146, 60, 190, -30, 300)
      ..lineTo(130, 300)
      ..cubicTo(170, 200, 140, 144, 60, 110)
      ..cubicTo(0, 86, 10, 72, 66, 48)
      ..cubicTo(120, 22, 70, 0, 6, -12)
      ..close(),
    fillOf(0x3E93BE),
  );
  for (final (x, y, w) in const [
    (20.0, 22.0, 34.0), (-26.0, 62.0, 40.0), (-44.0, 86.0, 44.0), (10.0, 118.0, 60.0), //
    (56.0, 150.0, 50.0), (34.0, 186.0, 70.0), (10.0, 224.0, 90.0), (60.0, 206.0, 46.0),
  ]) {
    canvas.drawLine(
      Offset(x, y),
      Offset(x + w, y),
      lineOf(0xBFE6F0, 3)..strokeCap = StrokeCap.round,
    );
  }
  _flowers(canvas, random);
}

double _bank(double y, bool left) {
  // Where the brook's sides are, roughly, so that nothing grows in the water.
  const at = [
    (-10.0, -4.0, 8.0), (20.0, 40.0, 96.0), (45.0, 0.0, 70.0), (70.0, -72.0, 18.0), //
    (92.0, -80.0, 20.0), (118.0, -26.0, 82.0), (150.0, 34.0, 140.0), (200.0, 26.0, 156.0),
    (300.0, -36.0, 134.0), (900.0, -36.0, 134.0),
  ];
  for (var i = 1; i < at.length; i++) {
    if (y > at[i].$1) continue;
    final t = (y - at[i - 1].$1) / (at[i].$1 - at[i - 1].$1);
    return left
        ? at[i - 1].$2 + (at[i].$2 - at[i - 1].$2) * t
        : at[i - 1].$3 + (at[i].$3 - at[i - 1].$3) * t;
  }
  return 0;
}

/// Mountains under snow: lit on one side, blue on the other, with rock in streaks.
void _snowy(
  Canvas canvas,
  Random random,
  int snow,
  int shade,
  int rock,
  List<(double, double)> ridge,
  double foot,
) {
  final rough = <Offset>[];
  for (var i = 0; i < ridge.length - 1; i++) {
    final (x0, y0) = ridge[i];
    final (x1, y1) = ridge[i + 1];
    for (var j = 0; j < 4; j++) {
      final t = j / 4;
      rough.add(
        Offset(
          x0 + (x1 - x0) * t,
          y0 + (y1 - y0) * t + (j == 0 ? 0 : (random.nextDouble() - .5) * 13),
        ),
      );
    }
  }
  rough.add(Offset(ridge.last.$1, ridge.last.$2));
  final outline = Path()
    ..addPolygon([...rough, Offset(760, foot), Offset(-760, foot)], true);
  canvas.drawPath(outline, fillOf(snow));
  final dark = Path(), stone = Path();
  for (var i = 1; i < ridge.length - 1; i++) {
    final (x, y) = ridge[i];
    final (rx, ry) = ridge[i + 1];
    if (y > ry || y > ridge[i - 1].$2) continue;
    // The shaded side runs from the top along the right ridge, back up a jagged spur.
    final h = ry - y, w = rx - x;
    dark.addPolygon([
      for (final p in rough)
        if (p.dx >= x && p.dx <= rx) p,
      Offset(rx - w * .04, ry + w * .22),
      Offset(rx - w * .22, ry + w * .4),
      Offset(rx - w * .2, ry + w * .62),
      Offset(x + w * .42, ry + w * 1.15),
      Offset(x + w * .4, ry + w * .7),
      Offset(x + w * .22, ry + w * .44),
      Offset(x + w * .3, ry + w * .1),
      Offset(x - h * .12, y + h * .8),
      Offset(x + h * .12, y + h * .4),
    ], true);
    // Spurs on the lit side.
    for (final side in const [-.7, -1.5]) {
      final top = Offset(x + side * h * .8, y + h * (.55 - side * .3));
      dark.addPolygon([
        top,
        top + Offset(h * .3, h * .5),
        top + Offset(h * .14, h * .7),
        top + Offset(h * .26, h * 1.2),
        top + Offset(-h * .02, h * .6),
      ], true);
    }
  }
  // Rock shows in thin streaks down the slope, and in tongues along the snow line.
  for (var i = 0; i < 46; i++) {
    final x = -760 + random.nextDouble() * 1520;
    final y = -350 + 190 * sqrt(random.nextDouble());
    final lean = (random.nextDouble() - .5) * 10;
    for (var j = 0; j < 5; j++) {
      final at = Offset(
        x + j * 6 + random.nextDouble() * 4,
        y + random.nextDouble() * 16,
      );
      final h = 10 + random.nextDouble() * 22;
      stone.addPolygon([
        at,
        at + Offset(1.6 + lean * .5, h * .5),
        at + Offset(lean, h),
        at + Offset(lean * .4 - 1.4, h * .5),
      ], true);
    }
  }
  stone.moveTo(-760, foot + 40);
  for (var x = -760.0; x <= 780; x += 18 + random.nextDouble() * 22) {
    final y = foot - 34 + sin(x * .011) * 22;
    stone
      ..lineTo(x, y - 6 - random.nextDouble() * 30)
      ..lineTo(x + 12, y + 6 + random.nextDouble() * 14);
  }
  stone
    ..lineTo(780, foot + 40)
    ..close();
  canvas
    ..save()
    ..clipPath(outline)
    ..drawPath(dark, fillOf(shade))
    ..drawPath(stone, fillOf(rock))
    ..restore();
}

/// Flat-roofed stone houses at the foot of the hill.
void _hamlet(Canvas canvas) {
  for (final (x, y, w, h) in const [
    (-116.0, -34.0, 48.0, 34.0),
    (-150.0, -26.0, 42.0, 26.0),
    (-74.0, -26.0, 54.0, 28.0), //
    (60.0, -28.0, 46.0, 30.0), (100.0, -24.0, 54.0, 24.0), (30.0, -22.0, 38.0, 24.0),
  ]) {
    canvas
      ..drawRect(Rect.fromLTWH(x, y - h, w, h + 20), fillOf(0xD8B88A))
      ..drawRect(Rect.fromLTWH(x + w * .7, y - h, w * .3, h + 20), fillOf(0xAE8B63))
      ..drawRect(Rect.fromLTWH(x - 3, y - h - 5, w + 6, 6), fillOf(0x7E5F46))
      ..drawRect(Rect.fromLTWH(x + w * .14, y - h + 8, 7, 10), fillOf(0x2F5C84))
      ..drawRect(Rect.fromLTWH(x + w * .44, y - h + 8, 7, 10), fillOf(0x4A372C));
  }
}

/// An almond tree in blossom.
void _almond(Canvas canvas, double x, double y, double s, Random random) {
  final wood = lineOf(0x5B4236, 8 * s)..strokeCap = StrokeCap.round;
  canvas
    ..drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + 4 * s, y - 30 * s, x - 6 * s, y - 54 * s),
      wood,
    )
    ..drawLine(
      Offset(x, y - 34 * s),
      Offset(x + 24 * s, y - 64 * s),
      lineOf(0x5B4236, 5 * s)..strokeCap = StrokeCap.round,
    )
    ..drawLine(
      Offset(x - 2 * s, y - 42 * s),
      Offset(x - 28 * s, y - 66 * s),
      lineOf(0x5B4236, 5 * s)..strokeCap = StrokeCap.round,
    );
  for (final (color, up, spread, r, count) in const [
    (0xD98FA6, 66.0, 40.0, 15.0, 13),
    (0xF1BCC8, 76.0, 38.0, 13.0, 15),
    (0xFCE9EC, 86.0, 34.0, 8.0, 18),
  ]) {
    final blossom = Path();
    for (var i = 0; i < count; i++) {
      final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble());
      blossom.addOval(
        Rect.fromCircle(
          center: Offset(
            x + cos(a) * d * spread * s,
            y - up * s + sin(a) * d * spread * .62 * s,
          ),
          radius: r * s * (.7 + random.nextDouble() * .5),
        ),
      );
    }
    canvas.drawPath(blossom, fillOf(color));
  }
}

/// White storks with black wing tips and trailing red legs.
void _storks(Canvas canvas) {
  for (final (x, y, s) in const [
    (262.0, -1030.0, 1.0),
    (322.0, -1050.0, .7),
    (-160.0, -404.0, .9),
    (-104.0, -424.0, .7), //
  ]) {
    canvas
      ..save()
      ..translate(x, y)
      ..scale(s)
      ..drawLine(const Offset(10, 1), const Offset(34, 5), lineOf(0xD5503A, 2.4))
      ..drawLine(const Offset(-14, 0), const Offset(-36, 2), lineOf(0xD5503A, 3))
      ..drawPath(
        Path()
          ..moveTo(-24, -2)
          ..quadraticBezierTo(-4, -7, 14, 1)
          ..quadraticBezierTo(-4, 7, -24, 2)
          ..close(),
        fillOf(0xFFFFFF),
      )
      ..drawPath(
        polygon(const [(-10, -1), (2, -1), (-2, -22), (-10, -34), (-16, -24)]),
        fillOf(0xC4D2DE),
      )
      ..drawPath(polygon(const [(-8, -2), (8, 0), (20, -26), (8, -30)]), fillOf(0xFFFFFF))
      ..drawPath(
        polygon(const [(8, 0), (20, -26), (8, -30), (22, -46), (28, -38), (24, -14)]),
        fillOf(0x26303E),
      )
      ..restore();
  }
}

/// The flowers, small and thick far off, large at the front.
void _flowers(Canvas canvas, Random random) {
  final red = Path(), deep = Path(), yellow = Path(), white = Path(), blades = Path();
  for (var i = 0; i < 1300; i++) {
    final near = pow(random.nextDouble(), 1.2) as double;
    final y = 6 + near * 170;
    final x = -760 + random.nextDouble() * 1520;
    if (x > _bank(y, true) - 6 && x < _bank(y, false) + 6) continue;
    final r = 1.6 + near * 5.2;
    if (i % 4 == 0) {
      blades.addPolygon([
        Offset(x - r * .5, y),
        Offset(x + r * (random.nextDouble() - .5) * 2, y - r * 4),
        Offset(x + r * .5, y),
      ], true);
      continue;
    }
    // They grow in drifts.
    final drift = sin(x * .013 + y * .05) + sin(x * .031 - y * .02);
    final path = drift > .1
        ? (i.isEven ? red : deep)
        : drift > -.7
        ? yellow
        : white;
    path.addOval(Rect.fromCenter(center: Offset(x, y), width: r * 2.2, height: r * 1.5));
  }
  canvas
    ..drawPath(blades, fillOf(0x3F7D35))
    ..drawPath(white, fillOf(0xF7F6EA))
    ..drawPath(yellow, fillOf(0xF7CB3A))
    ..drawPath(deep, fillOf(0xC42A22))
    ..drawPath(red, fillOf(0xE8412E));
  for (var row = 0; row < 5; row++) {
    final near = row / 4, y = 118 + near * 158, size = .46 + near * .72;
    // A bed of grass for each row to stand in.
    final grass = Path();
    for (var x = -770.0; x < 770; x += 7 + near * 7) {
      final h = (38 + random.nextDouble() * 34) * size;
      final lean = (random.nextDouble() - .5) * 26 * size;
      if (x > _bank(y, true) - 4 && x < _bank(y, false) + 4 && row < 4) continue;
      grass
        ..moveTo(x - 4 * size, y + 60)
        ..quadraticBezierTo(x, y - h * .5, x + lean, y - h)
        ..quadraticBezierTo(x + 5 * size, y - h * .4, x + 5 * size, y + 60)
        ..close();
    }
    canvas.drawPath(
      grass,
      fillOf(const [0x4F8F3B, 0x438235, 0x37742F, 0x2C652B, 0x215426][row]),
    );
    if (row == 4) drawGround(canvas, 0x215426, y + 8);
    for (
      var x = -760 + random.nextDouble() * 40;
      x < 770;
      x += (30 + random.nextDouble() * 34) * (.6 + near * .75)
    ) {
      if (x > _bank(y, true) - 16 && x < _bank(y, false) + 16 && row < 4) continue;
      final at = Offset(x, y - (46 + random.nextDouble() * 36) * size);
      final lean = (random.nextDouble() - .5) * 20;
      final kind = random.nextInt(11);
      if (kind < 6) {
        _poppy(canvas, at, size, lean, kind.isEven);
      } else if (kind < 8) {
        _buttercup(canvas, at + Offset(0, 12 * size), size, lean);
      } else if (kind < 9) {
        _hyacinth(canvas, at + Offset(0, 26 * size), size);
      } else {
        _daisy(canvas, at + Offset(0, 16 * size), size, lean);
      }
    }
  }
}

void _stem(Canvas canvas, double length, double lean) => canvas.drawPath(
  Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(lean * .2, length * .5, -lean, length),
  lineOf(0x3B7A36, 3.2),
);

/// A corn poppy, open towards us or seen from the side.
void _poppy(Canvas canvas, Offset at, double s, double lean, bool open) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(s);
  _stem(canvas, 92, lean);
  canvas.rotate(lean * .014);
  if (open) {
    canvas
      ..drawOval(const Rect.fromLTRB(-19, -31, 19, 0), fillOf(0xC42A22))
      ..drawOval(const Rect.fromLTRB(-31, -21, 3, 13), fillOf(0xE8412E))
      ..drawOval(const Rect.fromLTRB(-3, -21, 31, 13), fillOf(0xDB3527))
      ..drawOval(const Rect.fromLTRB(-20, -7, 20, 21), fillOf(0xF4573B));
    // Folds in the petals, then the black heart with its ring of stamens.
    final fold = lineOf(0xC42A22, 1.8)..strokeCap = StrokeCap.round;
    for (final (x, y) in const [
      (-24.0, -8.0),
      (-22.0, 2.0),
      (24.0, -8.0),
      (22.0, 2.0),
      (-8.0, 16.0),
      (8.0, 16.0), //
      (-8.0, -25.0), (8.0, -25.0),
    ]) {
      canvas.drawLine(Offset(x * .55, y * .55 - 1), Offset(x, y), fold);
    }
    canvas.drawPath(
      polygon(const [
        (-13, -7), (-5, -8), (0, -13), (5, -8), (13, -7), (8, -1), (12, 5), (4, 5), //
        (0, 11), (-4, 5), (-12, 5), (-8, -1),
      ]),
      fillOf(0x2A1420),
    );
    canvas.drawCircle(const Offset(0, -1), 3.8, fillOf(0x9DB565));
  } else {
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, 4)
          ..cubicTo(-34, 0, -32, -30, -20, -34)
          ..quadraticBezierTo(0, -24, 20, -34)
          ..cubicTo(32, -30, 34, 0, 0, 4)
          ..close(),
        fillOf(0xC42A22),
      )
      ..drawPath(
        Path()
          ..moveTo(0, 5)
          ..cubicTo(-30, 4, -32, -16, -24, -24)
          ..quadraticBezierTo(-6, -26, 4, -16)
          ..quadraticBezierTo(6, -4, 0, 5)
          ..close(),
        fillOf(0xF4573B),
      )
      ..drawPath(
        Path()
          ..moveTo(0, 5)
          ..cubicTo(30, 4, 32, -14, 25, -22)
          ..quadraticBezierTo(8, -24, -2, -12)
          ..quadraticBezierTo(-4, -2, 0, 5)
          ..close(),
        fillOf(0xE8412E),
      )
      ..drawOval(const Rect.fromLTRB(-7, -5, 7, 5), fillOf(0x2A1420));
  }
  canvas.restore();
}

void _buttercup(Canvas canvas, Offset at, double s, double lean) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(s);
  _stem(canvas, 76, lean);
  for (var i = 0; i < 5; i++) {
    canvas
      ..drawOval(
        const Rect.fromLTRB(-7, -17, 7, 0),
        fillOf(i.isEven ? 0xF9D348 : 0xEDB92B),
      )
      ..rotate(2 * pi / 5);
  }
  canvas
    ..drawCircle(Offset.zero, 4.6, fillOf(0xC98A1E))
    ..restore();
}

void _daisy(Canvas canvas, Offset at, double s, double lean) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(s);
  _stem(canvas, 76, lean);
  for (var i = 0; i < 9; i++) {
    canvas
      ..drawOval(
        const Rect.fromLTRB(-3.6, -18, 3.6, -2),
        fillOf(i.isEven ? 0xFFFFFF : 0xDDE8EE),
      )
      ..rotate(2 * pi / 9);
  }
  canvas
    ..drawCircle(Offset.zero, 5.6, fillOf(0xF2BE3A))
    ..restore();
}

/// A grape hyacinth: a spike of small deep-blue bells.
void _hyacinth(Canvas canvas, Offset at, double s) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(s);
  _stem(canvas, 60, 0);
  canvas.drawPath(
    Path()
      ..moveTo(0, -36)
      ..cubicTo(8, -34, 11, -8, 7, 2)
      ..lineTo(-7, 2)
      ..cubicTo(-11, -8, -8, -34, 0, -36)
      ..close(),
    fillOf(0x2F3A92),
  );
  for (var row = 0; row < 6; row++) {
    for (final x in row.isEven ? const [-4.4, 4.4] : const [-7.0, 0.0, 7.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x * (.45 + row * .12), -29 + row * 6),
          width: 7,
          height: 6.4,
        ),
        fillOf(x == 0 ? 0x6A7BE0 : 0x4C5AC2),
      );
    }
  }
  canvas.restore();
}

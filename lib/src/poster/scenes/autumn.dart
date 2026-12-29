import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// A pomegranate orchard in autumn: the picking, the walnut gone gold, and the stream
/// that waters it all.
void autumn(Canvas canvas) {
  drawSky(canvas, 0xC7CDA8, 0xDFDDBB, 0xF7E9C8);
  drawCloud(canvas, -280, -1016, 250, const Color(0x59FFFFF0));
  drawCloud(canvas, 330, -890, 240, const Color(0x4DFFFFF0));
  drawCloud(canvas, -420, -560, 230, const Color(0x66FFFFF0));
  drawCloud(canvas, 210, -392, 290, const Color(0xB3FFFFF4));
  // Cranes on their way south.
  for (var i = 0; i < 9; i++) {
    final k = i - 3;
    drawBirds(canvas, const Color(0xFF6A5A4E), [
      (-190.0 + k.abs() * 30 + (k < 0 ? 6 : 0), -404.0 + k * 11 - (k < 0 ? 4 : 0), 24), //
    ]);
  }
  final random = Random(52);
  _range(canvas, random, 0xA9B09A, 0x98A08C, const [
    (-760, -310), (-610, -360), (-470, -318), (-320, -376), (-200, -330), (-60, -290), //
    (80, -330), (210, -396), (330, -350), (470, -384), (620, -330), (760, -360),
  ], 0);
  _range(canvas, random, 0xB98A52, 0xA67742, const [
    (-760, -230), (-600, -286), (-450, -240), (-300, -262), (-150, -196), (-20, -166), //
    (120, -204), (270, -270), (420, -236), (580, -290), (760, -236),
  ], 1);
  // Oak woods, rust and gold, on the lower slopes.
  drawLand(canvas, 0x9C5A2E, const [
    (-760, -150), (-520, -186), (-300, -150), (-110, -90), (20, -78), (170, -104), //
    (360, -160), (560, -190), (760, -150),
  ]);
  _woods(canvas, random);
  drawLand(canvas, 0xC98B3A, const [
    (-760, -44),
    (-420, -62),
    (-120, -34),
    (60, -28),
    (300, -56),
    (560, -64),
    (760, -40), //
  ]);
  _huts(canvas);
  for (final (x, y, h, color) in const [
    (-236.0, -34.0, 130.0, 0xE9B43A),
    (-210.0, -30.0, 158.0, 0xF2C450),
    (-184.0, -28.0, 124.0, 0xD99A2C), //
    (150.0, -34.0, 120.0, 0xE9B43A),
    (176.0, -38.0, 150.0, 0xF2C450),
    (-520.0, -50.0, 130.0, 0xE9B43A),
    (560.0, -50.0, 140.0, 0xF2C450), (590.0, -50.0, 112.0, 0xD99A2C),
  ]) {
    drawPoplar(canvas, x, y, h, color);
  }
  drawLand(canvas, 0xB06A30, const [
    (-760, 4), (-440, -14), (-160, 0), (60, 6), (280, -8), (540, -16), (760, 2), //
  ]);
  _stream(canvas);
  _walls(canvas, random);
  // Smaller trees of the orchard behind, then the two that stand in front.
  for (final (x, y, s) in const [
    (-130.0, 16.0, .52),
    (190.0, 14.0, .5),
    (470.0, 6.0, .62),
    (-330.0, 10.0, .6),
    (300.0, 18.0, .6), //
    (-620.0, 14.0, .7), (640.0, 22.0, .74),
  ]) {
    _pomegranate(canvas, random, x, y, s, 9);
  }
  _walnut(canvas, random, -440, 92);
  _pomegranate(canvas, random, 318, 112, 1.22, 17);
  _pomegranate(canvas, random, 566, 100, 1.1, 14);
  _pomegranate(canvas, random, -222, 104, .92, 13);
  _leaves(canvas, random);
  _picker(canvas, 190, 142);
  _porter(canvas, -132, 150);
  _front(canvas, random);
}

void _range(
  Canvas canvas,
  Random random,
  int color,
  int shade,
  List<(double, double)> ridge,
  int seed,
) {
  final dark = Path();
  for (var i = 0; i < ridge.length - 1; i++) {
    final (x0, y0) = ridge[i];
    final (x1, y1) = ridge[i + 1];
    for (var j = 0; j < 3; j++) {
      final t = (j + random.nextDouble() * .5) / 3, h = 30 + random.nextDouble() * 80;
      final p = Offset(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t);
      final lean = (y1 - y0) * .24;
      dark.addPolygon([
        p,
        p + Offset(18, h * .36),
        p + Offset(lean + 8, h * .62),
        p + Offset(lean * 1.6 + 16, h * 1.3),
        p + Offset(lean - 9, h * .66),
        p + Offset(1, h * .34),
      ], true);
    }
  }
  canvas
    ..drawPath(polygon([...ridge, (760, 0), (-760, 0)]), fillOf(color))
    ..drawPath(dark, fillOf(shade));
}

void _woods(Canvas canvas, Random random) {
  for (final (color, n, up) in const [
    (0x7E4526, 150, 0.0),
    (0xBF6A2C, 130, 4.0),
    (0xD98F34, 80, 8.0),
    (0x8A7A3A, 40, 5.0), //
  ]) {
    final path = Path();
    for (var i = 0; i < n; i++) {
      final x = -760 + random.nextDouble() * 1520;
      final low = -44 - x.abs() * .02, high = -74 - x.abs() * .2;
      final y = high + (low - high) * random.nextDouble() - up;
      final r = 7 + random.nextDouble() * 8;
      path.addOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2.1, height: r * 1.8),
      );
    }
    canvas.drawPath(path, fillOf(color));
  }
}

/// Two flat-roofed houses of the village, peppers drying on the walls.
void _huts(Canvas canvas) {
  for (final (x, y, w, h, wall) in const [
    (-96.0, -30.0, 56.0, 40.0, 0xD9B58A),
    (-46.0, -26.0, 66.0, 56.0, 0xE8CBA0),
    (16.0, -26.0, 52.0, 36.0, 0xCDA57A), //
    (66.0, -28.0, 60.0, 48.0, 0xE0BF92),
  ]) {
    canvas
      ..drawRect(Rect.fromLTWH(x, y - h, w, h + 30), fillOf(wall))
      ..drawRect(Rect.fromLTWH(x + w * .7, y - h, w * .3, h + 30), fillOf(0xA57C5A))
      ..drawRect(Rect.fromLTWH(x - 4, y - h - 6, w + 8, 7), fillOf(0x6A4632))
      ..drawRect(Rect.fromLTWH(x + 8, y - h + 10, 9, 12), fillOf(0x3E6A78))
      ..drawRect(Rect.fromLTWH(x + w * .7 - 16, y - h + 10, 9, 12), fillOf(0x4A3228));
    for (var i = 0; i < (w < 60 ? 0 : 5); i++) {
      canvas.drawOval(
        Rect.fromLTWH(x + w * .35 - 3 + (i.isEven ? 0 : 3), y - h + 6 + i * 4.4, 4, 7),
        fillOf(0xC8322B),
      );
    }
  }
}

double _left(double y) => y < 40
    ? -34 + (y - 0) * -.3
    : y < 120
    ? -46 - (y - 40) * .2
    : -62 - (y - 120) * .75;
double _right(double y) => y < 40
    ? 10 + y * .7
    : y < 120
    ? 38 + (y - 40) * .5
    : 78 + (y - 120) * .9;

/// The stream, stepping down over stones.
void _stream(Canvas canvas) {
  Path water(double inset) => Path()
    ..moveTo(-26 + inset, 2)
    ..cubicTo(-36 + inset, 20, -30 + inset, 34, -46 + inset, 44)
    ..cubicTo(-72 + inset, 66, -40 + inset, 96, -62 + inset, 122)
    ..cubicTo(-96 + inset, 160, -110 + inset, 220, -170 + inset, 300)
    ..lineTo(240 - inset, 300)
    ..cubicTo(200 - inset, 220, 120 - inset, 160, 78 - inset, 120)
    ..cubicTo(50 - inset, 92, 74 - inset, 68, 38 - inset, 42)
    ..cubicTo(16 - inset, 28, 26 - inset, 18, 10 - inset, 2)
    ..close();
  canvas
    ..drawPath(water(-9), fillOf(0x7E4526))
    ..drawPath(water(0), fillOf(0x2C6A70))
    ..save()
    ..clipPath(water(0));
  // The gold of the trees lies in it.
  for (final (x, y, w, h, color) in const [
    (-30.0, 88.0, 40.0, 34.0, 0xA5823A),
    (60.0, 78.0, 34.0, 30.0, 0xA5823A),
    (-84.0, 200.0, 70.0, 60.0, 0xA5823A), //
    (150.0, 196.0, 90.0, 62.0, 0x9A5A34), (-10.0, 30.0, 26.0, 18.0, 0xA5823A),
  ]) {
    canvas.drawPath(
      polygon([
        (x - w, y), (x - w * .4, y - h * .3), (x + w * .5, y - h * .34), (x + w, y), //
        (x + w * .4, y + h * .16),
        (x + w * .6, y + h * .4),
        (x, y + h * .3),
        (x - w * .5, y + h * .5),
        (x - w * .4, y + h * .18),
      ]),
      fillOf(color),
    );
  }
  // Small falls, white at the lip and the foot.
  for (final (y, w) in const [(44.0, 48.0), (118.0, 80.0), (196.0, 170.0)]) {
    final drop = 9 + y * .07;
    canvas.drawPath(
      Path()
        ..moveTo(6 - w, y)
        ..quadraticBezierTo(6, y - 7, 6 + w, y + 1)
        ..lineTo(6 + w, y + drop)
        ..quadraticBezierTo(6, y + drop + 5, 6 - w, y + drop)
        ..close(),
      fillOf(0x58A0A0),
    );
    for (var x = 6 - w; x < 6 + w; x += 9 + y * .04) {
      canvas
        ..drawLine(
          Offset(x, y - 2),
          Offset(x - 1, y + drop * .8),
          lineOf(0xDDEDE4, 2.6)..strokeCap = StrokeCap.round,
        )
        ..drawOval(
          Rect.fromCenter(
            center: Offset(x + 3, y + drop + 1 + (x * 7 % 4)),
            width: 10 + (x * 13 % 11),
            height: 5 + (x * 5 % 3),
          ),
          fillOf(0xF1F6EC),
        );
    }
  }
  for (final (x, y, w) in const [
    (-20.0, 24.0, 22.0),
    (-34.0, 74.0, 34.0),
    (18.0, 92.0, 30.0),
    (-60.0, 160.0, 50.0),
    (40.0, 152.0, 46.0), //
    (-10.0, 178.0, 44.0),
    (-120.0, 240.0, 70.0),
    (60.0, 236.0, 84.0),
    (0.0, 258.0, 60.0),
    (110.0, 262.0, 60.0),
  ]) {
    canvas.drawLine(
      Offset(x, y),
      Offset(x + w, y),
      lineOf(0x7DB9B4, 3)..strokeCap = StrokeCap.round,
    );
  }
  canvas.restore();
  // Boulders on the banks.
  for (final (x, y, s) in const [
    (-54.0, 46.0, .42),
    (50.0, 44.0, .46),
    (-74.0, 120.0, .7),
    (96.0, 122.0, .74),
    (4.0, 122.0, .4), //
    (-134.0, 200.0, 1.0),
    (176.0, 200.0, 1.05),
    (-104.0, 166.0, .6),
    (134.0, 164.0, .62),
    (40.0, 204.0, .62),
    (-34.0, 206.0, .5),
  ]) {
    canvas
      ..drawPath(
        polygon([
          (x - 34 * s, y + 10 * s), (x - 28 * s, y - 14 * s), (x - 6 * s, y - 26 * s), //
          (x + 22 * s, y - 20 * s),
          (x + 36 * s, y + 4 * s),
          (x + 26 * s, y + 16 * s),
          (x - 20 * s, y + 18 * s),
        ]),
        fillOf(0x7C6E66),
      )
      ..drawPath(
        polygon([
          (x - 28 * s, y - 14 * s), (x - 6 * s, y - 26 * s), (x + 22 * s, y - 20 * s), //
          (x + 6 * s, y - 8 * s), (x - 16 * s, y - 4 * s),
        ]),
        fillOf(0xC4B7A2),
      )
      ..drawPath(
        polygon([
          (x - 28 * s, y - 14 * s),
          (x - 16 * s, y - 4 * s),
          (x - 12 * s, y + 17 * s),
          (x - 34 * s, y + 10 * s), //
        ]),
        fillOf(0x9C8E80),
      );
  }
}

/// Dry-stone walls that hold up the beds of the orchard.
void _walls(Canvas canvas, Random random) {
  for (final (x0, x1, y, size) in const [
    (-760.0, -70.0, 36.0, 1.0), (60.0, 760.0, 34.0, 1.0), //
  ]) {
    for (var row = 0; row < 2; row++) {
      for (var x = x0 + row * 9; x < x1 - 8; x += 20 * size) {
        canvas.drawRRect(
          RRect.fromLTRBR(
            x,
            y + row * 9 - 8 - random.nextDouble() * 2,
            x + 18.6 * size,
            y + row * 9 + .4,
            const Radius.circular(3),
          ),
          fillOf(const [0x9C8E80, 0xB5A68F, 0x7C6E66][random.nextInt(3)]),
        );
      }
    }
  }
}

/// Leaves of a crown, all in one path: slim ones, turned every way.
Path _foliage(
  Random random,
  double x,
  double y,
  double rx,
  double ry,
  int count,
  double size,
) {
  final path = Path();
  for (var i = 0; i < count; i++) {
    final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble());
    final at = Offset(x + cos(a) * d * rx, y + sin(a) * d * ry);
    final turn = random.nextDouble() * pi, long = size * (.8 + random.nextDouble() * .5);
    final along = Offset(cos(turn), sin(turn)) * long;
    final across = Offset(-sin(turn), cos(turn)) * long * .42;
    path
      ..moveTo(at.dx - along.dx, at.dy - along.dy)
      ..quadraticBezierTo(
        at.dx + across.dx,
        at.dy + across.dy,
        at.dx + along.dx,
        at.dy + along.dy,
      )
      ..quadraticBezierTo(
        at.dx - across.dx,
        at.dy - across.dy,
        at.dx - along.dx,
        at.dy - along.dy,
      );
  }
  return path;
}

/// A pomegranate: many thin stems, yellowing narrow leaves, red fruit with a crown.
void _pomegranate(Canvas canvas, Random random, double x, double y, double s, int fruit) {
  canvas.drawOval(
    Rect.fromCenter(center: Offset(x + 8 * s, y + 2), width: 150 * s, height: 18 * s),
    fillOf(0x8A4C28),
  );
  for (final (foot, top, high, w) in const [
    (-10.0, -52.0, 96.0, 7.0),
    (-4.0, -22.0, 124.0, 8.0),
    (2.0, 12.0, 130.0, 9.0),
    (8.0, 48.0, 100.0, 7.0), //
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x + foot * s, y)
        ..cubicTo(
          x + foot * s,
          y - 40 * s,
          x + top * .5 * s,
          y - 56 * s,
          x + top * s,
          y - high * s,
        ),
      lineOf(0x5E3C2C, w * s)..strokeCap = StrokeCap.round,
    );
  }
  final cy = y - 124 * s, n = (s * 90).round() + 24;
  final base = Path();
  for (final (dx, dy, r) in const [
    (-46.0, 14.0, 36.0),
    (-22.0, -20.0, 42.0),
    (22.0, -24.0, 42.0),
    (50.0, 12.0, 36.0),
    (0.0, 14.0, 44.0), //
  ]) {
    base.addOval(Rect.fromCircle(center: Offset(x + dx * s, cy + dy * s), radius: r * s));
  }
  canvas
    ..drawPath(base, fillOf(0xA8772A))
    ..drawPath(_foliage(random, x, cy, 84 * s, 62 * s, n, 11 * s + 2), fillOf(0x8E6A28))
    ..drawPath(
      _foliage(random, x - 4 * s, cy - 6 * s, 82 * s, 60 * s, n, 11 * s + 2),
      fillOf(0xD9982C),
    )
    ..drawPath(
      _foliage(random, x - 8 * s, cy - 14 * s, 74 * s, 50 * s, n, 10 * s + 2),
      fillOf(0xF2C044),
    )
    ..drawPath(
      _foliage(random, x + 6 * s, cy + 4 * s, 80 * s, 54 * s, n ~/ 3, 10 * s + 2),
      fillOf(0x9A9A3E),
    );
  for (var i = 0; i < fruit; i++) {
    final a = i * 2.4, d = sqrt((i + .6) / fruit);
    _fruit(
      canvas,
      Offset(x + cos(a) * d * 70 * s, cy + 6 * s + sin(a) * d * 50 * s),
      10.5 * s * (.9 + random.nextDouble() * .3),
      hanging: true,
    );
  }
}

/// One fruit; it hangs with its crown down, or lies with the crown to one side.
void _fruit(Canvas canvas, Offset at, double r, {bool hanging = false, double turn = 0}) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(hanging ? pi : turn);
  canvas
    ..drawPath(
      Path()
        ..moveTo(-r * .3, -r * .84)
        ..lineTo(-r * .52, -r * 1.5)
        ..lineTo(-r * .16, -r * 1.2)
        ..lineTo(0, -r * 1.6)
        ..lineTo(r * .16, -r * 1.2)
        ..lineTo(r * .52, -r * 1.5)
        ..lineTo(r * .3, -r * .84)
        ..close(),
      fillOf(0xA82A24),
    )
    ..drawPath(
      Path()
        ..moveTo(0, -r * .96)
        ..cubicTo(r * .9, -r, r * 1.2, -r * .1, r * .84, r * .56)
        ..quadraticBezierTo(r * .4, r * 1.04, 0, r)
        ..quadraticBezierTo(-r * .4, r * 1.04, -r * .84, r * .56)
        ..cubicTo(-r * 1.2, -r * .1, -r * .9, -r, 0, -r * .96)
        ..close(),
      fillOf(0xCE352B),
    );
  final k = hanging ? -1.0 : 1.0;
  canvas
    ..drawPath(
      Path()
        ..moveTo(k * r * .3, -r * .9)
        ..cubicTo(k * r * 1.1, -r * .8, k * r * 1.2, -r * .1, k * r * .84, r * .56)
        ..quadraticBezierTo(k * r * .4, r * 1.04, -k * r * .1, r)
        ..cubicTo(k * r * .7, r * .5, k * r * .7, -r * .4, k * r * .3, -r * .9)
        ..close(),
      fillOf(0x9E231F),
    )
    ..drawOval(
      Rect.fromCenter(
        center: Offset(-k * r * .42, hanging ? r * .3 : -r * .3),
        width: r * .36,
        height: r * .54,
      ),
      fillOf(0xF0705A),
    )
    ..restore();
}

/// The old walnut on the left bank, broad and gold.
void _walnut(Canvas canvas, Random random, double x, double y) {
  canvas
    ..drawOval(
      Rect.fromCenter(center: Offset(x + 20, y + 4), width: 330, height: 34),
      fillOf(0x8A4C28),
    )
    ..drawPath(
      Path()
        ..moveTo(x - 32, y + 4)
        ..cubicTo(x - 14, y - 30, x - 18, y - 70, x - 24, y - 104)
        ..cubicTo(x - 40, y - 140, x - 70, y - 160, x - 92, y - 178)
        ..lineTo(x - 82, y - 186)
        ..cubicTo(x - 50, y - 170, x - 26, y - 156, x - 10, y - 134)
        ..cubicTo(x - 8, y - 170, x - 18, y - 200, x - 22, y - 226)
        ..lineTo(x - 10, y - 228)
        ..cubicTo(x + 2, y - 196, x + 8, y - 170, x + 10, y - 138)
        ..cubicTo(x + 30, y - 160, x + 60, y - 170, x + 88, y - 190)
        ..lineTo(x + 96, y - 180)
        ..cubicTo(x + 66, y - 156, x + 34, y - 130, x + 24, y - 100)
        ..cubicTo(x + 16, y - 66, x + 20, y - 30, x + 40, y + 4)
        ..close(),
      fillOf(0x6B5144),
    )
    ..drawPath(
      Path()
        ..moveTo(x + 6, y - 120)
        ..cubicTo(x + 6, y - 70, x + 4, y - 30, x + 10, y + 4)
        ..lineTo(x + 40, y + 4)
        ..cubicTo(x + 20, y - 30, x + 16, y - 66, x + 24, y - 100)
        ..close(),
      fillOf(0x4E382E),
    );
  final base = Path();
  for (final (dx, dy, r) in const [
    (-112.0, -176.0, 52.0),
    (-66.0, -226.0, 60.0),
    (0.0, -250.0, 66.0),
    (70.0, -228.0, 60.0), //
    (112.0, -180.0, 50.0), (-30.0, -186.0, 48.0), (40.0, -184.0, 48.0),
  ]) {
    base.addOval(Rect.fromCircle(center: Offset(x + dx, y + dy), radius: r));
  }
  canvas
    ..drawPath(base, fillOf(0xC4701F))
    ..drawPath(_foliage(random, x, y - 206, 170, 96, 170, 17), fillOf(0xA8541E))
    ..drawPath(_foliage(random, x - 6, y - 220, 164, 90, 190, 17), fillOf(0xE08A28))
    ..drawPath(_foliage(random, x - 14, y - 238, 140, 72, 150, 16), fillOf(0xF6B23C));
}

/// Fallen leaves, thick under the trees, some drifting on the water.
void _leaves(Canvas canvas, Random random) {
  final tones = [Path(), Path(), Path()];
  for (var i = 0; i < 620; i++) {
    final double y = 48 + 190 * pow(random.nextDouble(), .8).toDouble(),
        x = -760 + random.nextDouble() * 1520;
    final wet = x > _left(y) - 6 && x < _right(y) + 6;
    if (wet && i % 9 != 0) continue;
    final s = 2.6 + (y - 40) * .024, turn = random.nextDouble() * pi;
    final a = Offset(cos(turn) * s * 1.7, sin(turn) * s * .8);
    final b = Offset(-sin(turn) * s, cos(turn) * s * .6);
    tones[i % 3]
      ..moveTo(x - a.dx, y - a.dy)
      ..quadraticBezierTo(x + b.dx, y + b.dy, x + a.dx, y + a.dy)
      ..quadraticBezierTo(x - b.dx, y - b.dy, x - a.dx, y - a.dy);
  }
  canvas
    ..drawPath(tones[0], fillOf(0xF2B440))
    ..drawPath(tones[1], fillOf(0xD9702B))
    ..drawPath(tones[2], fillOf(0x8A3E22));
}

/// A woman reaching up into the tree, seen from behind.
void _picker(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(1.28)
    ..drawOval(const Rect.fromLTRB(-24, -5, 40, 8), fillOf(0x7E4526))
    ..drawPath(
      Path()
        ..moveTo(-8, -62)
        ..lineTo(8, -62)
        ..cubicTo(12, -42, 17, -20, 20, -2)
        ..quadraticBezierTo(0, 4, -20, -1)
        ..cubicTo(-16, -22, -12, -44, -8, -62)
        ..close(),
      fillOf(0x2A5F86),
    )
    ..drawPath(
      Path()
        ..moveTo(-8, -62)
        ..lineTo(-1, -62)
        ..cubicTo(-3, -42, -7, -20, -8, 1)
        ..lineTo(-20, -1)
        ..cubicTo(-16, -22, -12, -44, -8, -62)
        ..close(),
      fillOf(0x1D4668),
    );
  for (var i = 0; i < 9; i++) {
    canvas
      ..drawCircle(Offset(-17 + i * 4.3, -6), 1.1, fillOf(0xF9DFA0))
      ..drawCircle(Offset(-13 + i * 3.2, -24), .9, fillOf(0xF9DFA0));
  }
  canvas
    ..drawPath(
      polygon(const [(-5, -83), (-11, -79), (-9, -61), (9, -61), (11, -79), (5, -83)]),
      fillOf(0x5E2348),
    )
    ..drawRect(const Rect.fromLTRB(-9, -64, 9, -60), fillOf(0xF2B63C));
  final sleeve = lineOf(0x3C7AA8, 6.8)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas
    ..drawPath(
      Path()
        ..moveTo(9, -78)
        ..lineTo(20, -90)
        ..lineTo(29, -108),
      sleeve,
    )
    // The long tail of the sleeve.
    ..drawPath(
      polygon(const [(18, -92), (25, -96), (27, -66), (20, -74)]),
      fillOf(0x2A5F86),
    )
    ..drawCircle(const Offset(30, -111), 2.8, fillOf(0xC98A60))
    ..drawPath(
      Path()
        ..moveTo(-9, -78)
        ..lineTo(-16, -66)
        ..lineTo(-12, -52),
      sleeve,
    )
    ..drawPath(
      Path()
        ..moveTo(-8, -84)
        ..cubicTo(-10, -106, 10, -106, 8, -84)
        ..lineTo(1, -58)
        ..close(),
      fillOf(0xF6E7C6),
    )
    ..drawPath(
      Path()
        ..moveTo(-8, -84)
        ..cubicTo(-9, -98, -4, -101, 0, -101)
        ..quadraticBezierTo(-3, -84, 1, -58)
        ..close(),
      fillOf(0xD9C096),
    )
    ..restore();
  _fruit(canvas, Offset(x + 40, y - 148), 9, hanging: true);
}

/// A man going up from the water with a full basket on his back.
void _porter(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(1.3)
    ..drawOval(const Rect.fromLTRB(-24, -5, 40, 8), fillOf(0x7E4526));
  for (final (k, lift, color) in const [(-1.0, 0.0, 0x5E5A40), (1.0, 5.0, 0x46442F)]) {
    canvas
      ..drawOval(
        Rect.fromCenter(center: Offset(k * 7.8, -1 - lift), width: 9, height: 5),
        fillOf(0x33241E),
      )
      ..drawPath(
        Path()
          ..moveTo(0, -56)
          ..lineTo(k * 9.6, -56)
          ..cubicTo(k * 14, -42, k * 15.4, -22 - lift, k * 13.4, -5 - lift)
          ..quadraticBezierTo(k * 8, -1 - lift, k * 3, -4 - lift)
          ..cubicTo(k * 2, -18 - lift, k, -30, 0, -38)
          ..close(),
        fillOf(color),
      );
  }
  canvas
    ..drawPath(
      polygon(const [
        (-5, -83),
        (-13, -78),
        (-14, -58),
        (-9, -56),
        (9, -56),
        (14, -58),
        (13, -78),
        (5, -83),
      ]),
      fillOf(0x6E6A4A),
    )
    ..drawRect(const Rect.fromLTRB(-10.6, -63, 10.6, -53), fillOf(0xC9B48C));
  for (final sy in const [-60.0, -57.0]) {
    canvas.drawLine(Offset(-10.6, sy), Offset(10.6, sy + .6), lineOf(0x7A5A40, .9));
  }
  final arm = lineOf(0x5E5A40, 6.8)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas
    ..drawPath(
      Path()
        ..addPolygon(const [Offset(-12, -76), Offset(-19, -64), Offset(-13, -72)], false),
      arm,
    )
    ..drawPath(
      Path()
        ..addPolygon(const [Offset(12, -76), Offset(19, -64), Offset(13, -72)], false),
      arm,
    )
    ..drawOval(const Rect.fromLTRB(-5, -99, 5, -85), fillOf(0x3A2A24))
    ..drawOval(const Rect.fromLTRB(-8.4, -106, 8.4, -93), fillOf(0xF3E6CC));
  for (final dy in const [0.0, 3.4, 6.6]) {
    canvas.drawPath(
      Path()
        ..moveTo(-7.8, -101.6 + dy)
        ..quadraticBezierTo(0, -98.6 + dy, 7.8, -103.6 + dy),
      lineOf(0x4A3036, 1.1),
    );
  }
  for (final (dx, dy) in const [
    (-10.0, -86.0),
    (0.0, -89.0),
    (10.0, -86.0),
    (-5.0, -83.0),
    (6.0, -82.0),
  ]) {
    _fruit(canvas, Offset(dx, dy), 6, turn: dx * .06);
  }
  _basket(canvas, 0, -52, 34, 32);
  canvas.restore();
}

/// A willow basket standing on [y], [w] wide at the rim.
void _basket(Canvas canvas, double x, double y, double w, double h) {
  final shape = polygon([
    (x - w / 2, y - h), (x + w / 2, y - h), (x + w * .38, y), (x - w * .38, y), //
  ]);
  canvas
    ..drawPath(shape, fillOf(0xC08A4A))
    ..save()
    ..clipPath(shape)
    ..drawPath(
      polygon([
        (x + w * .16, y - h),
        (x + w / 2, y - h),
        (x + w * .4, y),
        (x + w * .1, y),
      ]),
      fillOf(0x9A6632),
    );
  final cell = h / 5;
  for (var row = 0; row < 5; row++) {
    for (var i = -5; i <= 5; i++) {
      final cx = x + (i + (row.isEven ? 0 : .5)) * w / 9;
      canvas.drawLine(
        Offset(cx - w * .035, y - h + cell * (row + .55)),
        Offset(cx + w * .035, y - h + cell * (row + .55)),
        lineOf(row.isEven ? 0x7A4C26 : 0xE2B06A, cell * .4),
      );
    }
  }
  canvas
    ..restore()
    ..drawLine(
      Offset(x - w * .52, y - h),
      Offset(x + w * .52, y - h),
      lineOf(0x7A4C26, h * .12)..strokeCap = StrokeCap.round,
    );
}

/// The bank nearest to us: full baskets, a fruit split open, and leaves to the edge.
void _front(Canvas canvas, Random random) {
  for (final side in const [-1.0, 1.0]) {
    canvas.drawPath(
      side < 0
          ? (Path()
              ..moveTo(-760, 184)
              ..cubicTo(-500, 170, -250, 190, -150, 310)
              ..lineTo(-760, 310)
              ..close())
          : (Path()
              ..moveTo(760, 176)
              ..cubicTo(540, 170, 270, 190, 196, 310)
              ..lineTo(760, 310)
              ..close()),
      fillOf(0x7A3E20),
    );
  }
  for (final (cx, half) in const [(-460.0, 290.0), (480.0, 280.0)]) {
    for (final (color, n) in const [
      (0x9E4A22, 70),
      (0xD9702B, 60),
      (0xF2B440, 48),
      (0x5E2C1A, 26),
    ]) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final x = cx + (random.nextDouble() - .5) * 2 * half;
        final y = 204 + random.nextDouble() * 82 + max(0, 330 - x.abs()) * .34;
        path.addPath(_foliage(random, x, y, 6, 4, 1, 13), Offset.zero);
      }
      canvas.drawPath(path, fillOf(color));
    }
  }
  for (final (x, y, w, h) in const [
    (-300.0, 246.0, 118.0, 72.0),
    (322.0, 252.0, 108.0, 66.0),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x + 6, y + 2), width: w * 1.1, height: 18),
      fillOf(0x4E2414),
    );
    for (final (dx, dy, r, turn) in const [
      (-.3, -.98, .16, -.5),
      (.02, -1.1, .17, .2),
      (.32, -.98, .16, .7),
      (-.14, -.92, .16, -.2),
      (.18, -.92, .16, .4), //
      (-.18, -1.26, .14, -.4), (.2, -1.24, .14, .5),
    ]) {
      _fruit(canvas, Offset(x + dx * w, y + dy * h), r * w, turn: turn);
    }
    _basket(canvas, x, y, w, h);
  }
  _fruit(canvas, const Offset(-216, 246), 17, turn: 1.1);
  _fruit(canvas, const Offset(-400, 244), 18, turn: -.9);
  _fruit(canvas, const Offset(412, 246), 18, turn: .8);
  _fruit(canvas, const Offset(560, 232), 17, turn: -.6);
  _fruit(canvas, const Offset(-560, 236), 17, turn: .5);
  _split(canvas, const Offset(246, 250), 23);
  drawGround(canvas, 0x5E2C1A, 296);
}

/// A pomegranate broken open, its seeds showing.
void _split(Canvas canvas, Offset at, double r) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..drawOval(Rect.fromLTRB(-r * 1.2, r * .5, r * 1.3, r * 1.2), fillOf(0x4E2414))
    ..drawCircle(Offset.zero, r, fillOf(0xCE352B))
    ..drawPath(
      polygon([
        (-r * .3, -r * .9),
        (-r * .46, -r * 1.4),
        (-r * .1, -r * 1.16),
        (r * .08, -r * 1.5), //
        (r * .2, -r * 1.14), (r * .5, -r * 1.3), (r * .34, -r * .86),
      ]),
      fillOf(0xA82A24),
    )
    ..drawPath(
      polygon([
        (-r * .7, -r * .5), (-r * .1, -r * .74), (r * .6, -r * .5), (r * .84, r * .1), //
        (r * .5, r * .62), (-r * .1, r * .78), (-r * .66, r * .46), (-r * .84, 0),
      ]),
      fillOf(0xF6E3B4),
    );
  for (var row = 0; row < 5; row++) {
    for (var i = 0; i < 5; i++) {
      final dx = (i - 2 + (row.isEven ? 0 : .5)) * r * .27, dy = (row - 1.9) * r * .25;
      if (dx * dx + dy * dy > r * r * .4) continue;
      canvas
        ..drawOval(
          Rect.fromCenter(center: Offset(dx, dy), width: r * .25, height: r * .22),
          fillOf(0x9E1230),
        )
        ..drawCircle(Offset(dx - r * .04, dy - r * .04), r * .045, fillOf(0xF28A94));
    }
  }
  canvas.restore();
}

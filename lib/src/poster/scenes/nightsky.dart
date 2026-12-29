import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// A summer night in the mountains: the Milky Way over a still lake, and shepherds at
/// their fire with the flock asleep round them.
void nightsky(Canvas canvas) {
  drawSky(canvas, 0x04141F, 0x0A2B39, 0x1B5E69);
  final random = Random(31);
  _milkyWay(canvas, random);
  _stars(canvas, random);
  _ridge(canvas, 0x124653, 0x0F3D4A, const [
    (-760, -210), (-640, -262), (-540, -226), (-420, -290), (-300, -232), (-190, -206), //
    (-60, -166), (60, -150), (200, -186), (330, -250), (430, -222), (560, -300),
    (660, -250), (760, -276),
  ]);
  _ridge(canvas, 0x0C3340, 0x092B37, const [
    (-760, -140), (-620, -196), (-480, -150), (-350, -178), (-220, -110), (-80, -84), //
    (90, -78), (260, -112), (400, -170), (520, -132), (640, -184), (760, -150),
  ]);
  _lake(canvas, random);
  _headland(canvas, random);
  _shore(canvas, random);
}

/// Where the middle of the galaxy runs: 0 at the horizon, 1 high up.
Offset _along(double t) => Offset(170 - 420 * t - 150 * t * t, -90 - 1240 * t);

/// Star clouds, in puffs that thin out towards the edge of the band.
void _milkyWay(Canvas canvas, Random random) {
  void clouds(
    int color,
    double from,
    double to,
    double spread,
    double r,
    int count, [
    double shift = 0,
  ]) {
    final path = Path();
    for (var i = 0; i < count; i++) {
      final u = (i + random.nextDouble()) / count, t = from + (to - from) * u;
      // Widest a third of the way up, thin at the far end.
      final wide = .35 + .65 * sin(pi * pow(1 - u, 1.5));
      final off =
          (random.nextDouble() + random.nextDouble() - 1) * spread * wide + shift * wide;
      final size = r * (.45 + random.nextDouble() * .75) * (.5 + .5 * wide);
      final at = _along(t) + Offset(off, off * .32);
      // Each puff is three circles in a row along the band.
      for (final k in const [-.8, 0.0, .8]) {
        path.addOval(
          Rect.fromCircle(
            center: at + Offset(k * size * .38, k * size),
            radius: size * (1 - k.abs() * .4),
          ),
        );
      }
    }
    canvas.drawPath(path, fillOf(color));
  }

  clouds(0x0C3341, -.04, 1.2, 170, 74, 90);
  clouds(0x113E4C, -.04, 1.15, 100, 50, 100);
  // The bright heart of it stays below the words.
  clouds(0x1C5C68, -.04, .36, 200, 40, 70);
  clouds(0x2F7C80, -.04, .31, 150, 32, 80);
  clouds(0x62AA9E, -.04, .28, 104, 23, 84);
  clouds(0xA9D2AF, -.03, .25, 72, 15, 80, 8);
  clouds(0xEDEBBC, -.02, .21, 46, 10, 60, 14);
  clouds(0xFFF7D6, .0, .15, 24, 6, 26, 18);
  // Rose-coloured dust, then the dark rift that splits the band.
  clouds(0xD9988A, .05, .2, 20, 7, 12, 64);
  clouds(0xD9988A, .1, .25, 20, 7, 9, -58);
  clouds(0x174F5C, -.03, .36, 26, 13, 58, -14);
  clouds(0x174F5C, .1, .3, 22, 9, 22, 34);
  clouds(0x174F5C, .03, .15, 26, 7, 14, -56);
}

void _stars(Canvas canvas, Random random) {
  final faint = Path(), bright = Path(), warm = Path();
  void star(Path path, Offset at, double r) =>
      path.addOval(Rect.fromCircle(center: at, radius: r));
  for (var i = 0; i < 420; i++) {
    final at = Offset(
      -760 + random.nextDouble() * 1520,
      -1250 + random.nextDouble() * 1100,
    );
    final quiet = at.dy > -960 && at.dy < -430 && at.dx.abs() < 480;
    star(
      quiet ? faint : (i % 7 == 0 ? warm : bright),
      at,
      1 + random.nextDouble() * (quiet ? 1.1 : 2),
    );
  }
  // Star dust along the band.
  for (var i = 0; i < 330; i++) {
    final t = pow(random.nextDouble(), 1.4) * .95;
    final w = 130 * (random.nextDouble() + random.nextDouble() - 1);
    final at = _along(t) + Offset(w, 0);
    star(at.dy < -430 ? faint : bright, at, .8 + random.nextDouble() * 1.5);
  }
  canvas
    ..drawPath(faint, fillOf(0x47727C))
    ..drawPath(bright, fillOf(0xE6F2DE))
    ..drawPath(warm, fillOf(0xFFD9A0));
  // A few great ones, and a meteor.
  for (final (x, y, r) in const [
    (-250.0, -396.0, 9.0),
    (330.0, -372.0, 11.0),
    (-330.0, -330.0, 7.0),
    (420.0, -1010.0, 10.0), //
    (-300.0, -1040.0, 8.0),
    (540.0, -420.0, 9.0),
    (-560.0, -440.0, 11.0),
    (20.0, -1050.0, 6.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x, y, x + r, y)
        ..quadraticBezierTo(x, y, x, y + r)
        ..quadraticBezierTo(x, y, x - r, y)
        ..quadraticBezierTo(x, y, x, y - r)
        ..close(),
      fillOf(0xFFF6D8),
    );
  }
  canvas.drawPath(
    polygon(const [(-160, -424), (-262, -366), (-268, -360), (-259, -362)]),
    fillOf(0xE6F2DE),
  );
}

void _ridge(Canvas canvas, int color, int shade, List<(double, double)> ridge) {
  canvas.drawPath(polygon([...ridge, (760, 40), (-760, 40)]), fillOf(color));
  final dark = Path();
  for (var i = 1; i < ridge.length - 1; i++) {
    final (x, y) = ridge[i];
    final (rx, ry) = ridge[i + 1];
    if (y > ry || y > ridge[i - 1].$2) continue;
    final h = ry - y, w = rx - x;
    dark.addPolygon([
      Offset(x, y),
      Offset(rx, ry),
      Offset(rx - w * .1, ry + w * .3),
      Offset(rx - w * .3, ry + w * .5),
      Offset(x + w * .4, ry + w * 1.1),
      Offset(x + w * .3, ry + w * .6),
      Offset(x + w * .1, ry + w * .4),
      Offset(x + w * .22, ry),
      Offset(x - h * .1, y + h * .6),
    ], true);
  }
  canvas.drawPath(dark, fillOf(shade));
}

/// The lake, with the ridges and the light of the sky upside down in it.
void _lake(Canvas canvas, Random random) {
  canvas.drawRect(const Rect.fromLTRB(-760, -48, 760, 300), fillOf(0x0E3A48));
  canvas.drawPath(
    polygon(const [
      (-760, -48), (760, -48), (760, 6), (640, 26), (520, -4), (400, 16), (260, -20), //
      (90, -36), (-80, -34), (-220, -18), (-350, 18), (-480, 0), (-620, 30), (-760, -2),
    ]),
    fillOf(0x0A2C38),
  );
  // Broken strips of light under the galaxy.
  for (final (color, half, count, seed) in const [
    (0x1F6671, 150.0, 26, 1), (0x3F8E8C, 100.0, 22, 2), (0x9CCBB0, 58.0, 17, 3), //
    (0xF3EBC0, 26.0, 12, 4),
  ]) {
    final r = Random(seed);
    final path = Path();
    for (var i = 0; i < count; i++) {
      final y = -34 + i * 206 / count + r.nextDouble() * 5;
      final x = 176 - (y + 48) * .36 + (r.nextDouble() - .5) * half * .7;
      final w = half * (.35 + r.nextDouble() * .75), h = 2.2 + (y + 48) * .013;
      path.addPolygon([
        Offset(x - w, y),
        Offset(x - w * .3, y - h),
        Offset(x + w * .5, y - h * .8),
        Offset(x + w, y),
        Offset(x + w * .3, y + h),
        Offset(x - w * .5, y + h * .8),
      ], true);
    }
    canvas.drawPath(path, fillOf(color));
  }
  for (var i = 0; i < 70; i++) {
    final y = -20 + random.nextDouble() * 200, x = -760 + random.nextDouble() * 1520;
    final w = 6 + random.nextDouble() * 34;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + w, y),
      lineOf(i % 4 == 0 ? 0x5FA39C : 0x16505E, 2)..strokeCap = StrokeCap.round,
    );
  }
}

/// A spit of land with a stone house, its two windows lit, and poplars beside it.
void _headland(Canvas canvas, Random random) {
  // Its reflection first.
  canvas.drawPath(
    polygon(const [
      (-760, -20),
      (-120, -20),
      (-150, -2),
      (-250, 14),
      (-300, 40),
      (-360, 20),
      (-480, 38),
      (-760, 30), //
    ]),
    fillOf(0x061E29),
  );
  for (final (x, y, w) in const [
    (-262.0, 2.0, 20.0),
    (-258.0, 12.0, 14.0),
    (-264.0, 24.0, 18.0),
    (-256.0, 38.0, 10.0), //
    (-232.0, 4.0, 18.0), (-236.0, 16.0, 12.0), (-230.0, 30.0, 14.0),
  ]) {
    canvas.drawLine(
      Offset(x - w / 2, y),
      Offset(x + w / 2, y),
      lineOf(0xF2A23E, 3)..strokeCap = StrokeCap.round,
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(-760, -78)
      ..cubicTo(-600, -96, -480, -84, -400, -66)
      ..cubicTo(-300, -50, -200, -34, -110, -20)
      ..lineTo(-760, -18)
      ..close(),
    fillOf(0x072430),
  );
  for (final (x, h) in const [
    (-404.0, 96.0),
    (-382.0, 118.0),
    (-358.0, 104.0),
    (-338.0, 82.0),
    (-520.0, 100.0),
    (-545.0, 80.0), //
  ]) {
    drawPoplar(canvas, x, -56, h, 0x051C26);
  }
  canvas
    ..drawRect(const Rect.fromLTRB(-290, -86, -208, -30), fillOf(0x24434A))
    ..drawRect(const Rect.fromLTRB(-228, -86, -208, -30), fillOf(0x122E38))
    ..drawRect(const Rect.fromLTRB(-295, -92, -203, -84), fillOf(0x3B5F62))
    ..drawRect(const Rect.fromLTRB(-326, -66, -290, -34), fillOf(0x1B3A44))
    ..drawRect(const Rect.fromLTRB(-330, -71, -288, -64), fillOf(0x305358));
  for (final x in const [-270.0, -244.0]) {
    canvas
      ..drawRect(Rect.fromLTWH(x - 7, -72, 14, 18), fillOf(0xFFB445))
      ..drawRect(Rect.fromLTWH(x - 7, -57.5, 14, 3.5), fillOf(0xFFDB8C))
      ..drawRect(Rect.fromLTWH(x - .8, -72, 1.6, 18), fillOf(0x24434A));
  }
  drawBushes(canvas, random, 0x051C26, 40, const Rect.fromLTRB(-760, -34, -150, -22), 10);
  drawBushes(canvas, random, 0x072430, 40, const Rect.fromLTRB(330, -58, 760, -44), 9);
}

/// The near shore: the fire, the shepherds, the flock.
void _shore(Canvas canvas, Random random) {
  drawLand(canvas, 0x072430, const [
    (-760, 74), (-520, 92), (-280, 128), (-40, 150), (200, 138), (460, 96), (760, 78), //
  ]);
  // Firelight on the ground.
  for (final (w, h, color) in const [
    (430.0, 92.0, 0x12323A), (300.0, 62.0, 0x33403A), (180.0, 38.0, 0x7A5232), //
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-70, 172), width: w, height: h),
      fillOf(color),
    );
  }
  for (final (x, y, s, left) in const [
    (150.0, 160.0, .9, true), (214.0, 148.0, .85, false), (276.0, 164.0, 1.0, true), //
    (196.0, 184.0, 1.05, false), (330.0, 140.0, .85, true), (420.0, 146.0, .95, false),
    (352.0, 180.0, 1.1, true),
    (500.0, 128.0, .9, true),
    (560.0, 152.0, 1.0, false),
    (640.0, 130.0, .9, true),
    (270.0, 200.0, 1.15, true), (470.0, 184.0, 1.15, false),
  ]) {
    _sleeping(canvas, x, y, s, left);
  }
  _fire(canvas, -70, 170);
  _sitter(canvas, -156, 187, 1.0, 0x3E5C80, 0xE8DCC4, 1, man: true);
  _sitter(canvas, 14, 188, .96, 0x8E3A50, 0xE0B04E, -1, man: false);
  _dog(canvas, 80, 190);
  // Reeds and grass against the water, larger at the bottom.
  for (var i = 0; i < 150; i++) {
    final x = -760 + random.nextDouble() * 1520;
    final y = 232 + random.nextDouble() * 60, h = 34 + random.nextDouble() * 50;
    final middle = (x + 40).abs() < 210;
    final lean = (random.nextDouble() - .5) * h * .9;
    canvas.drawPath(
      Path()
        ..moveTo(x - 4, y + 20)
        ..quadraticBezierTo(x, y - h * .4, x + lean, y - h * (middle ? .5 : 1))
        ..quadraticBezierTo(x + 5, y - h * .3, x + 5, y + 20)
        ..close(),
      fillOf(const [0x0F3B42, 0x0A2E38, 0x184C4E][i % 3]),
    );
  }
  drawGround(canvas, 0x051C26, 276);
  for (var i = 0; i < 44; i++) {
    // Night-blooming white flowers.
    final at = Offset(-740 + random.nextDouble() * 1480, 214 + random.nextDouble() * 56);
    if ((at.dx + 60).abs() < 170 && at.dy < 236) continue;
    for (var k = 0; k < 5; k++) {
      canvas.drawCircle(
        at + Offset(cos(k * 1.257) * 3.6, sin(k * 1.257) * 3),
        2.5,
        fillOf(0xA9CDBE),
      );
    }
    canvas.drawCircle(at, 1.8, fillOf(0xF2C86A));
  }
}

void _fire(Canvas canvas, double x, double y) {
  void tongue(double dx, double w, double h, double sway, int color) => canvas.drawPath(
    Path()
      ..moveTo(x + dx - w, y)
      ..cubicTo(
        x + dx - w * 1.5,
        y - h * .4,
        x + dx - w * .2,
        y - h * .6,
        x + dx + sway,
        y - h,
      )
      ..cubicTo(x + dx + w * .6, y - h * .66, x + dx + w * 1.5, y - h * .4, x + dx + w, y)
      ..close(),
    fillOf(color),
  );
  tongue(-9, 11, 46, -5, 0xE4572B);
  tongue(8, 12, 58, 4, 0xE4572B);
  tongue(-5, 8, 32, -2, 0xFBA226);
  tongue(6, 9, 42, 3, 0xFBA226);
  tongue(2, 5, 24, 1, 0xFFF0B8);
  for (final (a, b, c, color) in const [
    (-32.0, 20.0, -4.0, 0x6A4028),
    (30.0, -22.0, -3.0, 0x523022),
    (-20.0, 28.0, 5.0, 0x7A4A2C), //
  ]) {
    canvas.drawLine(
      Offset(x + a, y + 5),
      Offset(x + b, y + c),
      lineOf(color, 6.4)..strokeCap = StrokeCap.round,
    );
  }
  for (final (dx, dy) in const [
    (-8.0, -66.0),
    (10.0, -78.0),
    (2.0, -96.0),
    (16.0, -108.0),
    (-4.0, -120.0),
  ]) {
    canvas.drawCircle(Offset(x + dx, y + dy), 1.7, fillOf(0xFFB445));
  }
}

/// Someone sitting cross-legged with their back to us; [to] is the side of the fire.
void _sitter(
  Canvas canvas,
  double x,
  double y,
  double s,
  int color,
  int cloth,
  double to, {
  required bool man,
}) {
  Color tone(int c, double t) =>
      Color.lerp(Color(0xFF000000 | c), const Color(0xFF03141E), t)!;
  Path half(double k) => Path()
    ..moveTo(0, -56)
    ..lineTo(k * 7, -56)
    ..cubicTo(k * 21, -53, k * 21, -36, k * 21, -20)
    ..cubicTo(k * 36, -14, k * 38, 0, k * 30, 6)
    ..lineTo(0, 6)
    ..close();
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s)
    ..drawPath(half(-to), Paint()..color = tone(color, .72))
    ..drawPath(half(to), Paint()..color = tone(color, .3))
    ..drawPath(
      Path()
        ..moveTo(to * 9, -55.6)
        ..cubicTo(to * 21, -53, to * 21, -36, to * 21, -20)
        ..cubicTo(to * 34, -14, to * 37, -3, to * 31, 5),
      lineOf(0xF08A3E, 2)..strokeCap = StrokeCap.round,
    );
  if (man) {
    canvas
      ..drawRect(const Rect.fromLTRB(-4, -62, 4, -54), fillOf(0x5E3A2C))
      ..drawOval(const Rect.fromLTRB(-8, -76, 8, -57), fillOf(0x2A2024))
      ..drawOval(
        const Rect.fromLTRB(-13, -84, 13, -65),
        Paint()..color = tone(cloth, .55),
      )
      ..drawPath(
        Path()
          ..moveTo(to * 2, -84)
          ..cubicTo(to * 17, -83, to * 17, -66, to * 2, -65)
          ..quadraticBezierTo(to * 7, -74, to * 2, -84)
          ..close(),
        Paint()..color = tone(cloth, .1),
      );
    for (final dy in const [0.0, 5.4, 10.8]) {
      canvas.drawPath(
        Path()
          ..moveTo(-11.6, -77 + dy)
          ..quadraticBezierTo(0, -73 + dy, 11.6, -80 + dy),
        lineOf(0x22303A, 1.4),
      );
    }
    // The sash.
    canvas.drawPath(
      polygon(const [(-20, -26), (20, -26), (20, -14), (-20, -14)]),
      Paint()..color = tone(0xC9B48C, .5),
    );
  } else {
    canvas
      ..drawPath(
        Path()
          ..moveTo(-10, -56)
          ..cubicTo(-13, -86, 13, -86, 10, -56)
          ..lineTo(0, -30)
          ..close(),
        Paint()..color = tone(cloth, .55),
      )
      ..drawPath(
        Path()
          ..moveTo(0, -78.5)
          ..cubicTo(to * 11, -78, to * 11.6, -66, to * 10, -56)
          ..lineTo(0, -30)
          ..quadraticBezierTo(to * 4, -58, 0, -78.5)
          ..close(),
        Paint()..color = tone(cloth, .1),
      );
  }
  canvas.restore();
}

/// A sheep lying down, its fleece just touched by the light.
void _sleeping(Canvas canvas, double x, double y, double s, bool left) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(left ? s : -s, s);
  final fleece = Path(), rim = Path();
  for (final (bx, by, r) in const [
    (-14.0, -10.0, 11.0),
    (-3.0, -14.0, 12.0),
    (10.0, -13.0, 12.0),
    (20.0, -8.0, 9.0),
    (2.0, -6.0, 11.0), //
  ]) {
    fleece.addOval(Rect.fromCircle(center: Offset(bx, by), radius: r));
    rim.addOval(Rect.fromCircle(center: Offset(bx - 1.6, by - 2.4), radius: r * .74));
  }
  canvas
    ..drawPath(fleece, fillOf(0x4C6E70))
    ..drawPath(rim, fillOf(0x86A69A))
    ..drawPath(
      Path()
        ..moveTo(-20, -14)
        ..quadraticBezierTo(-32, -14, -33, -4)
        ..quadraticBezierTo(-30, 2, -22, -1)
        ..quadraticBezierTo(-16, -6, -20, -14)
        ..close(),
      fillOf(0x2A3236),
    )
    ..drawOval(const Rect.fromLTRB(-24, -16, -14, -11), fillOf(0x2A3236))
    ..restore();
}

void _dog(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y)
    ..drawPath(
      Path()
        ..moveTo(-20, 2)
        ..cubicTo(-18, -16, 0, -20, 14, -16)
        ..cubicTo(28, -14, 32, -6, 28, 2)
        ..close(),
      fillOf(0x6E5A48),
    )
    ..drawPath(
      Path()
        ..moveTo(-10, -14)
        ..cubicTo(-18, -22, -28, -16, -30, -8)
        ..lineTo(-37, -2)
        ..quadraticBezierTo(-35, 3, -26, 2)
        ..lineTo(-10, 2)
        ..close(),
      fillOf(0xA57C50),
    )
    ..drawPath(
      polygon(const [(-20, -18), (-13, -16), (-13, -6), (-18, -9)]),
      fillOf(0x33292A),
    )
    ..restore();
}

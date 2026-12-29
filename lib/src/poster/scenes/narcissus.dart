import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// A winter bunch of narcissus in a turquoise jar, with snow on the hills outside.
void narcissus(Canvas canvas) {
  drawSky(canvas, 0x4A4585, 0x5F5A9E, 0x9A93C8);
  final random = Random(21);
  _snowyRange(canvas);
  for (var i = 0; i < 170; i++) {
    final at = Offset(
      sceneLeft + random.nextDouble() * sceneWidth,
      -1240 + random.nextDouble() * 1200,
    );
    final behind = at.dy > -960 && at.dy < -430 && at.dx.abs() < 500;
    canvas.drawCircle(
      at,
      behind ? 2.2 : 2 + random.nextDouble() * 3.6,
      Paint()..color = Color(behind ? 0x40FFFFFF : 0xB0F4F2FF),
    );
  }
  _sill(canvas);
  // Loose bunches lying at the sides, tied as they are sold.
  _lying(canvas, random, const Offset(-520, 72), 1);
  _lying(canvas, random, const Offset(540, 84), -1);
  // The bunch in its jar, set on the runner.
  canvas
    ..save()
    ..translate(0, -10)
    ..scale(.9);
  _leaves(canvas, random);
  const heads = [
    // x, y, size, near
    (-236.0, -236.0, .86, false),
    (226.0, -254.0, .86, false),
    (-20.0, -386.0, .84, false), //
    (-146.0, -340.0, .86, false),
    (122.0, -352.0, .86, false),
    (-300.0, -120.0, .84, false),
    (304.0, -136.0, .84, false), (-70.0, -290.0, .96, true), (62.0, -282.0, .96, true),
    (-196.0, -196.0, 1.0, true), (186.0, -204.0, 1.0, true), (-4.0, -196.0, 1.06, true),
    (-236.0, -84.0, .96, true), (240.0, -88.0, .96, true), (-112.0, -104.0, 1.08, true),
    (108.0, -108.0, 1.08, true), (-2.0, -62.0, 1.04, true),
  ];
  for (final (x, y, _, _) in heads) {
    canvas.drawPath(
      Path()
        ..moveTo(x * .16, 60)
        ..quadraticBezierTo(x * .5, y * .3, x, y),
      lineOf(0x4F8F5A, 8),
    );
  }
  _jar(canvas);
  for (final (x, y, size, near) in heads) {
    _head(canvas, random, Offset(x, y), size, near);
  }
  canvas.restore();
  // Two flowers that dropped on the cloth.
  _flower(canvas, const Offset(-206, 150), 38, .5, .62, true);
  _flower(canvas, const Offset(246, 162), 40, 1.4, .58, true);
}

/// Two ranges under snow: lit faces and shaded ones.
void _snowyRange(Canvas canvas) {
  void range(int seed, int lit, int shade, List<(double, double)> ridge) {
    final random = Random(seed);
    canvas.drawPath(polygon([(sceneLeft, 60), ...ridge, (sceneRight, 60)]), fillOf(lit));
    for (var i = 1; i < ridge.length - 1; i++) {
      final (x, y) = ridge[i];
      final (nextX, nextY) = ridge[i + 1];
      if (nextY < y) continue;
      // The shaded face falls from the peak along a broken edge.
      final face = <(double, double)>[(x, y)];
      var ex = x, ey = y;
      for (var k = 0; k < 6; k++) {
        ey += 34 + random.nextDouble() * 12;
        ex += k.isEven ? -20 : 26;
        face.add((ex, ey));
      }
      face
        ..add((nextX + 70, 60))
        ..add((nextX, nextY));
      canvas.drawPath(polygon(face), fillOf(shade));
    }
  }

  range(3, 0xB4AEDB, 0x8E87C2, const [
    (-760, -270), (-640, -352), (-520, -290), (-390, -398), (-220, -300), (-60, -368), //
    (110, -290), (330, -408), (480, -312), (610, -366), (760, -290),
  ]);
  range(8, 0xDAD8F0, 0x9F99CE, const [
    (-760, -110), (-600, -232), (-460, -140), (-340, -198), (-160, -110), (40, -170), //
    (210, -110), (430, -236), (590, -140), (690, -196), (760, -160),
  ]);
}

void _sill(Canvas canvas) {
  drawGround(canvas, 0x2E2750, 18);
  canvas.drawRect(const Rect.fromLTRB(sceneLeft, 8, sceneRight, 30), fillOf(0x8D86BE));
  // Boards of the table.
  for (final (y, tone) in const [(30.0, 0x3A3162), (70.0, 0x352C5A), (128.0, 0x3A3162)]) {
    canvas.drawRect(Rect.fromLTRB(sceneLeft, y, sceneRight, y + 54), fillOf(tone));
  }
  // A woven runner with stepped diamonds.
  canvas.drawPath(
    polygon(const [(-300, 60), (300, 60), (420, 420), (-420, 420)]),
    fillOf(0xE8A93C),
  );
  canvas.drawPath(
    polygon(const [(-276, 60), (276, 60), (384, 420), (-384, 420)]),
    fillOf(0xC4532F),
  );
  for (var row = 0; row < 5; row++) {
    final y = 84.0 + row * 46 + row * row * 4;
    final step = 46.0 + row * 5;
    for (var i = -5; i <= 5; i++) {
      final x = i * step + (row.isOdd ? step / 2 : 0);
      if (x.abs() > 262 + row * 12) continue;
      final s = step / 9;
      for (var k = -3; k <= 3; k++) {
        final half = (4 - k.abs()) * s;
        canvas.drawRect(
          Rect.fromLTRB(x - half, y + k * s * .8, x + half, y + (k + 1.06) * s * .8),
          fillOf(row.isEven ? 0xF3C45A : 0x5A2A5E),
        );
        if (k == 0) {
          final small = 2 * s;
          canvas.drawRect(
            Rect.fromLTRB(x - small, y + k * s * .8, x + small, y + (k + 1.06) * s * .8),
            fillOf(row.isEven ? 0x7A2A3A : 0xF6E2B0),
          );
        }
      }
    }
  }
}

void _leaves(Canvas canvas, Random random) {
  for (var i = 0; i < 34; i++) {
    final t = (i * 13 % 34) / 33 * 2 - 1;
    final near = i > 16;
    final h = (near ? 300 : 420) - 130 * t * t + random.nextDouble() * 60;
    final tip = Offset(t * (near ? 350 : 330) + (random.nextDouble() - .5) * 40, 20 - h);
    final bend = Offset(t * 130, -h * .55);
    final root = Offset(t * 74, 50);
    const w = 11.0;
    Path blade(double from, double to) => Path()
      ..moveTo(root.dx + from, root.dy)
      ..quadraticBezierTo(bend.dx + from * 1.6, bend.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(bend.dx + to * 1.6, bend.dy, root.dx + to, root.dy)
      ..close();
    canvas
      ..drawPath(blade(-w, w), fillOf(near ? 0x2F6E52 : 0x2B5A54))
      ..drawPath(blade(-w, -w * .1), fillOf(near ? 0x54996A : 0x3D7664));
  }
}

/// One stem's cluster: buds and flowers that look every way.
void _head(Canvas canvas, Random random, Offset at, double size, bool near) {
  final start = random.nextDouble() * 2 * pi;
  for (var i = 0; i < 2; i++) {
    final a = start + 2 + i * 1.9;
    final tip = at + Offset(cos(a) * 66, sin(a) * 58 - 12) * size;
    canvas
      ..drawLine(at, tip, lineOf(0x4F8F5A, 4))
      ..save()
      ..translate(tip.dx, tip.dy)
      ..rotate(a)
      ..drawOval(const Rect.fromLTRB(-16, -9, 20, 9), fillOf(near ? 0xE9ECDD : 0xBFC3DC))
      ..drawOval(const Rect.fromLTRB(-18, -7, 0, 7), fillOf(0x86B06A))
      ..restore();
  }
  for (var i = 0; i < 6; i++) {
    final a = start + i * pi / 3 + random.nextDouble() * .4;
    final d = i == 5 ? 6.0 : 46 + random.nextDouble() * 10;
    _flower(
      canvas,
      at + Offset(cos(a) * d, sin(a) * d * .86) * size,
      (36 + random.nextDouble() * 6) * size,
      a,
      i == 5 ? .97 : .68 + random.nextDouble() * .24,
      near,
    );
  }
}

/// A flower of radius [r] looking towards [turn], seen the more from the side the
/// smaller [open] is.
void _flower(Canvas canvas, Offset at, double r, double turn, double open, bool near) {
  final light = near ? 0xFFFDF6 : 0xDCDDF0;
  final shade = near ? 0xE3E4EE : 0xBDBFDD;
  final fold = near ? 0xC3C6DC : 0xA3A5CC;
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn)
    ..scale(open, 1);
  final petal = Path()
    ..moveTo(0, -r * .16)
    ..cubicTo(r * .5, -r * .3, r * .5, -r * .8, r * .04, -r * 1.06)
    ..cubicTo(-r * .46, -r * .82, -r * .5, -r * .3, 0, -r * .16)
    ..close();
  final half = Path()
    ..moveTo(0, -r * .16)
    ..cubicTo(r * .5, -r * .3, r * .5, -r * .8, r * .04, -r * 1.06)
    ..quadraticBezierTo(r * .1, -r * .6, 0, -r * .16)
    ..close();
  for (final front in const [false, true]) {
    canvas
      ..save()
      ..rotate(front ? pi / 3 : 0);
    for (var i = 0; i < 3; i++) {
      canvas
        ..drawPath(petal, fillOf(front ? light : shade))
        ..drawPath(half, fillOf(front ? shade : fold))
        ..rotate(2 * pi / 3);
    }
    canvas.restore();
  }
  // The cup leans out towards where the flower looks.
  final lean = Offset(r * .3 * (1 - open), 0);
  final path = Path();
  for (var i = 0; i <= 24; i++) {
    final a = 2 * pi * i / 24;
    final d = r * (.35 + (i.isEven ? .025 : -.02));
    final p = lean + Offset(cos(a) * d, sin(a) * d);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  canvas
    ..drawCircle(Offset(r * .03, r * .05), r * .39, fillOf(near ? 0xBFB98F : 0x9C97AE))
    ..drawPath(path, fillOf(near ? 0xF8BE2E : 0xDDA53C))
    ..drawCircle(lean * 1.1, r * .23, fillOf(near ? 0xD9861A : 0xB4762C));
  for (var i = 0; i < 3; i++) {
    final a = i * 2 * pi / 3 + .4;
    canvas.drawCircle(
      lean + Offset(cos(a), sin(a)) * (r * .1),
      r * .055,
      fillOf(0xFBE79A),
    );
  }
  canvas.restore();
}

void _lying(Canvas canvas, Random random, Offset at, double side) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(side, 1)
    ..drawOval(const Rect.fromLTRB(-240, 14, 170, 58), fillOf(0x231C40));
  for (var i = 0; i < 13; i++) {
    final y = -30.0 + i * 5;
    canvas.drawPath(
      Path()
        ..moveTo(-300, y * 1.7)
        ..quadraticBezierTo(-60, y * .4, 70, y * 1.6),
      lineOf(i.isEven ? 0x3D7F56 : 0x5BA16C, 9),
    );
  }
  canvas
    ..drawRect(const Rect.fromLTRB(-66, -24, -42, 26), fillOf(0xD8B06A))
    ..drawRect(const Rect.fromLTRB(-60, -24, -56, 26), fillOf(0xA87C3E))
    ..drawRect(const Rect.fromLTRB(-51, -24, -47, 26), fillOf(0xA87C3E));
  for (final (x, y) in const [(64.0, -44.0), (70.0, 40.0), (112.0, -4.0)]) {
    _head(canvas, random, Offset(x, y), .84, true);
  }
  canvas.restore();
}

/// The glazed jar, with the glaze run thick near its foot.
void _jar(Canvas canvas) {
  canvas.drawOval(const Rect.fromLTRB(-140, 176, 210, 230), fillOf(0x6E2A24));
  final body = Path()
    ..moveTo(-92, 26)
    ..quadraticBezierTo(-74, 48, -96, 66)
    ..cubicTo(-150, 96, -138, 178, -74, 210)
    ..quadraticBezierTo(0, 224, 74, 210)
    ..cubicTo(138, 178, 150, 96, 96, 66)
    ..quadraticBezierTo(74, 48, 92, 26)
    ..close();
  canvas
    ..drawPath(body, fillOf(0x1E9C9E))
    ..save()
    ..clipPath(body)
    ..drawPath(
      Path()
        ..moveTo(30, 20)
        ..cubicTo(96, 90, 82, 170, 10, 230)
        ..lineTo(180, 230)
        ..lineTo(180, 20)
        ..close(),
      fillOf(0x147480),
    )
    ..drawPath(
      Path()
        ..moveTo(84, 20)
        ..cubicTo(140, 96, 116, 170, 60, 230)
        ..lineTo(180, 230)
        ..lineTo(180, 20)
        ..close(),
      fillOf(0x0E5764),
    );
  // A brushed band of black under the glaze.
  for (final (y, w) in const [(92.0, 5.0), (158.0, 5.0)]) {
    canvas.drawPath(
      Path()
        ..moveTo(-150, y - 12)
        ..quadraticBezierTo(0, y + 18, 150, y - 12),
      lineOf(0x0B3F4E, w),
    );
  }
  for (var i = -5; i <= 5; i++) {
    final x = i * 25.0, y = 125 + 15 - i * i * .62;
    canvas
      ..drawPath(
        polygon([(x, y - 21), (x + 10, y), (x, y + 21), (x - 10, y)]),
        fillOf(0x0B3F4E),
      )
      ..drawPath(
        polygon([(x, y - 9), (x + 4.4, y), (x, y + 9), (x - 4.4, y)]),
        fillOf(0x7FD6CC),
      );
  }
  canvas
    ..drawPath(
      Path()
        ..moveTo(-108, 84)
        ..cubicTo(-132, 112, -122, 150, -106, 170)
        ..quadraticBezierTo(-112, 126, -92, 88)
        ..close(),
      fillOf(0xB4F0E6),
    )
    // Bare clay where the glaze stops short.
    ..drawPath(
      Path()
        ..moveTo(-150, 196)
        ..quadraticBezierTo(-60, 192, -30, 204)
        ..quadraticBezierTo(20, 194, 60, 203)
        ..quadraticBezierTo(100, 194, 150, 192)
        ..lineTo(150, 240)
        ..lineTo(-150, 240)
        ..close(),
      fillOf(0xA8623C),
    )
    ..restore()
    ..drawOval(const Rect.fromLTRB(-98, 12, 98, 42), fillOf(0x4CC0BA))
    ..drawOval(const Rect.fromLTRB(-84, 16, 84, 37), fillOf(0x123A3C));
  // Stems going in.
  for (var i = -7; i <= 7; i++) {
    canvas.drawLine(
      Offset(i * 10.0, 30 - i * i * .1),
      Offset(i * 13.0, -34),
      lineOf(i.isEven ? 0x4F8F5A : 0x2F6E52, 9),
    );
  }
}

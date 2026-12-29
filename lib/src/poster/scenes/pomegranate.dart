import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Pomegranates on a copper tray, one broken open, under a dim bough.
void pomegranate(Canvas canvas) {
  canvas.drawRect(const Rect.fromLTRB(sceneLeft, -2400, sceneRight, 0), fillOf(0x0D2723));
  // Leaves in the dark behind, one tone apart, thinner where the words stand.
  final random = Random(12);
  for (final (x, y, turn, size, near) in const [
    (-640.0, -1130.0, .55, 1.5, false),
    (690.0, -1010.0, 2.5, 1.45, false),
    (-700.0, -640.0, .1, 1.2, false),
    (720.0, -470.0, 3.3, 1.25, false),
    (-660.0, -330.0, -.35, 1.5, true),
    (690.0, -250.0, 3.55, 1.45, true),
  ]) {
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(turn)
      ..scale(size);
    _bough(canvas, random, near ? 0x1D4A3C : 0x133330, near ? 0x265B47 : 0x173A35);
    canvas.restore();
  }
  _table(canvas, random);
  _tray(canvas);
  // The pile, from the back forward.
  _leaf(canvas, const Offset(-232, -168), 118, -2.55, 0x2F6B45, 0x4C8E58);
  _leaf(canvas, const Offset(-240, -120), 104, 3.0, 0x285D3E, 0x3F7E4F);
  _leaf(canvas, const Offset(236, -176), 122, -.62, 0x2F6B45, 0x4C8E58);
  _leaf(canvas, const Offset(252, -120), 108, -.1, 0x285D3E, 0x3F7E4F);
  _fruit(canvas, random, const Offset(-22, -246), 104, -.12, 0xA81F2C);
  _fruit(canvas, random, const Offset(-190, -112), 112, -.5, 0xC22D33);
  _fruit(canvas, random, const Offset(186, -122), 118, .42, 0xB62430);
  _leaf(canvas, const Offset(-86, -180), 92, -2.2, 0x3B7D4C, 0x5DA163);
  _opened(canvas, random, const Offset(-20, -34), 132);
  _wedge(canvas, random, const Offset(236, 62));
  _leaf(canvas, const Offset(-262, 66), 128, 2.72, 0x2F6B45, 0x4C8E58);
  _leaf(canvas, const Offset(-252, 74), 104, 2.2, 0x3B7D4C, 0x5DA163);
  _fruit(canvas, random, const Offset(-500, 40), 122, -.9, 0x9E1C2B);
  _fruit(canvas, random, const Offset(520, 24), 128, .7, 0xAE2230);
  // Seeds that fell out.
  for (final (x, y, turn) in const [
    (-150.0, 138.0, .4),
    (-112.0, 158.0, 2.1),
    (-176.0, 166.0, 1.2),
    (38.0, 150.0, -.5), //
    (72.0, 168.0, .9), (108.0, 146.0, 2.6), (-30.0, 176.0, 1.9), (150.0, 176.0, .2),
    (-226.0, 206.0, 2.9), (204.0, 214.0, 1.1), (-74.0, 222.0, .7), (20.0, 230.0, 2.4),
    (300.0, 196.0, .3), (-318.0, 178.0, 1.4),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x + 3, y + 9), width: 30, height: 9),
      fillOf(0x24100C),
    );
    _seed(canvas, Offset(x, y), turn, 13, 0xD42A3C);
  }
}

void _bough(Canvas canvas, Random random, int dark, int light) {
  canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(120, -22, 270, 16),
    lineOf(dark, 7)..strokeCap = StrokeCap.round,
  );
  for (var i = 0; i < 13; i++) {
    final x = 24.0 + i * 20;
    final up = i.isEven ? -1 : 1;
    _leaf(
      canvas,
      Offset(x, -8 + x * x * .0003),
      66 + random.nextDouble() * 26,
      up * (.55 + random.nextDouble() * .5),
      dark,
      light,
    );
  }
}

/// A narrow leaf from [at], [length] long, light on one side of its rib.
void _leaf(Canvas canvas, Offset at, double length, double turn, int dark, int light) {
  final w = length * .19;
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn)
    ..drawPath(
      Path()
        ..quadraticBezierTo(length * .4, -w * 1.7, length, 0)
        ..quadraticBezierTo(length * .4, w * 1.7, 0, 0),
      fillOf(dark),
    )
    ..drawPath(
      Path()
        ..quadraticBezierTo(length * .4, -w * 1.7, length, 0)
        ..quadraticBezierTo(length * .5, -w * .3, 0, 0),
      fillOf(light),
    )
    ..restore();
}

void _table(Canvas canvas, Random random) {
  drawGround(canvas, 0x3A1D14, -74);
  canvas.drawRect(const Rect.fromLTRB(sceneLeft, -74, sceneRight, -66), fillOf(0x6B3A22));
  const edges = [-66.0, -18.0, 48.0, 140.0, 268.0, 440.0, 900.0];
  for (var i = 0; i < edges.length - 1; i++) {
    final top = edges[i], bottom = edges[i + 1], h = bottom - top;
    canvas.drawRect(
      Rect.fromLTRB(sceneLeft, top, sceneRight, bottom),
      fillOf(i.isEven ? 0x44231A : 0x4C281B),
    );
    for (var j = 0; j < 15; j++) {
      final x = sceneLeft + random.nextDouble() * sceneWidth;
      final y = top + h * (.12 + random.nextDouble() * .76);
      final w = 120 + random.nextDouble() * 320;
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + w * .5, y - h * .07, x + w, y + h * .02),
        lineOf(j % 3 == 0 ? 0x63361F : 0x381A13, 1.6 + h * .015),
      );
    }
    // A knot in the plank with the grain going round it.
    final knot = Offset(-560 + (i * 487) % 1100, top + h * .5);
    for (final (k, tone) in const [(1.0, 0x381A13), (.66, 0x5A301E), (.34, 0x2C130E)]) {
      canvas.drawOval(
        Rect.fromCenter(center: knot, width: h * 1.1 * k, height: h * .34 * k),
        fillOf(tone),
      );
    }
    canvas.drawRect(
      Rect.fromLTRB(sceneLeft, bottom - 3, sceneRight, bottom),
      fillOf(0x24100C),
    );
  }
}

void _tray(Canvas canvas) {
  Rect oval(double grow, [double down = 0]) => Rect.fromCenter(
    center: Offset(0, 30 + down),
    width: 2 * (372 + grow),
    height: 2 * (108 + grow * .32),
  );
  canvas
    ..drawOval(oval(8, 24), fillOf(0x24100C))
    ..drawOval(oval(0, 9), fillOf(0x6E3318))
    ..drawOval(oval(0), fillOf(0xD98A4E))
    ..drawOval(oval(-10, 1), fillOf(0xA65A2C))
    ..drawOval(oval(-34, 5), fillOf(0xC06F39))
    ..drawOval(oval(-58, 6), fillOf(0x8E4922));
  // Hammered petals round the rim and across the floor.
  for (var i = 0; i < 72; i++) {
    final a = 2 * pi * i / 72;
    final at = Offset(cos(a) * 350, 33 + sin(a) * 101);
    canvas.drawCircle(at, 4.4, fillOf(i.isEven ? 0xE9A468 : 0x7A3C1C));
  }
  for (var i = 0; i < 48; i++) {
    final a = 2 * pi * i / 48;
    canvas.drawLine(
      Offset(cos(a) * 262, 36 + sin(a) * 76),
      Offset(cos(a + .06) * 306, 36 + sin(a + .06) * 88),
      lineOf(0xB4662F, 3),
    );
  }
  canvas
    ..drawArc(oval(-3), pi * 1.08, pi * .36, false, lineOf(0xF6C391, 5))
    ..drawArc(oval(-3), pi * .12, pi * .2, false, lineOf(0xF0B47C, 4));
}

/// A whole fruit of radius [r] with its crown turned by [turn].
void _fruit(Canvas canvas, Random random, Offset at, double r, double turn, int body) {
  final base = Color(0xFF000000 | body);
  Color mix(int other, double t) => Color.lerp(base, Color(0xFF000000 | other), t)!;
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn);
  // The crown: far teeth, then near ones.
  Path crown(double h, double lean) {
    final path = Path()..moveTo(-r * .2, -r * .86);
    for (var i = 0; i < 4; i++) {
      final x = -r * .3 + i * r * .2;
      path
        ..lineTo(x + lean * r, -r * (h + (i.isOdd ? .05 : 0)))
        ..lineTo(-r * .2 + (i + 1) * r * .1, -r * 1.12);
    }
    return path
      ..lineTo(r * .2, -r * .86)
      ..close();
  }

  canvas
    ..drawPath(crown(1.38, .05), Paint()..color = mix(0x3A0A14, .6))
    ..drawPath(crown(1.3, -.02), Paint()..color = mix(0xF08A4A, .32));
  final shape = Path()
    ..moveTo(-r * .2, -r * .93)
    ..cubicTo(-r * .72, -r * .96, -r * 1.06, -r * .5, -r * 1.02, r * .04)
    ..cubicTo(-r * 1.0, r * .62, -r * .56, r * .97, 0, r * .98)
    ..cubicTo(r * .56, r * .97, r * 1.0, r * .62, r * 1.02, r * .04)
    ..cubicTo(r * 1.06, -r * .5, r * .72, -r * .96, r * .2, -r * .93)
    ..quadraticBezierTo(0, -r * .84, -r * .2, -r * .93)
    ..close();
  canvas
    ..drawPath(shape, Paint()..color = base)
    ..save()
    ..clipPath(shape)
    ..rotate(-turn)
    // Shade lies low and to the right, whichever way the fruit leans.
    ..drawPath(
      Path()
        ..addRect(Rect.fromCircle(center: Offset.zero, radius: r * 1.4))
        ..addOval(Rect.fromCircle(center: Offset(-r * .26, -r * .24), radius: r * 1.02))
        ..fillType = PathFillType.evenOdd,
      Paint()..color = mix(0x2E0716, .42),
    )
    ..drawPath(
      Path()
        ..addRect(Rect.fromCircle(center: Offset.zero, radius: r * 1.4))
        ..addOval(Rect.fromCircle(center: Offset(-r * .42, -r * .42), radius: r * 1.34))
        ..fillType = PathFillType.evenOdd,
      Paint()..color = mix(0x24050F, .66),
    )
    ..drawOval(
      Rect.fromCenter(
        center: Offset(-r * .36, -r * .3),
        width: r * .98,
        height: r * 1.02,
      ),
      Paint()..color = mix(0xF2683C, .2),
    )
    ..drawOval(
      Rect.fromCenter(center: Offset(-r * .42, -r * .38), width: r * .56, height: r * .6),
      Paint()..color = mix(0xF98050, .3),
    )
    ..drawPath(
      Path()
        ..moveTo(-r * .7, -r * .28)
        ..quadraticBezierTo(-r * .62, -r * .62, -r * .32, -r * .72)
        ..quadraticBezierTo(-r * .5, -r * .54, -r * .56, -r * .26)
        ..close(),
      Paint()..color = mix(0xFFE3C4, .72),
    );
  // Freckles of the rind.
  for (var i = 0; i < 26; i++) {
    final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble()) * r * .94;
    canvas.drawCircle(
      Offset(cos(a) * d, sin(a) * d),
      .8 + random.nextDouble() * 1.8,
      Paint()..color = mix(i.isEven ? 0x3A0A14 : 0xF9B070, .5),
    );
  }
  canvas
    ..restore()
    ..restore();
}

/// One glassy seed, its point towards [turn].
void _seed(Canvas canvas, Offset at, double turn, double r, int color) {
  final base = Color(0xFF000000 | color);
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn)
    ..drawPath(
      Path()
        ..moveTo(r * 1.15, 0)
        ..lineTo(r * .3, r * .72)
        ..quadraticBezierTo(-r * .9, r * .78, -r * .95, 0)
        ..quadraticBezierTo(-r * .9, -r * .78, r * .3, -r * .72)
        ..close(),
      Paint()..color = Color.lerp(base, const Color(0xFF3A0514), .45)!,
    )
    ..drawPath(
      Path()
        ..moveTo(r * .8, -r * .1)
        ..lineTo(r * .2, r * .4)
        ..quadraticBezierTo(-r * .7, r * .4, -r * .76, -r * .06)
        ..quadraticBezierTo(-r * .66, -r * .6, r * .2, -r * .54)
        ..close(),
      Paint()..color = base,
    )
    ..drawOval(
      Rect.fromCenter(center: Offset(-r * .3, -r * .22), width: r * .5, height: r * .26),
      Paint()..color = Color.lerp(base, const Color(0xFFFFE0D8), .75)!,
    )
    ..restore();
}

/// The fruit broken open: rind, pith and six chambers of seeds.
void _opened(Canvas canvas, Random random, Offset at, double r) {
  canvas
    ..save()
    ..translate(at.dx, at.dy);
  final rim = Path();
  final inner = Path();
  for (var i = 0; i <= 72; i++) {
    final a = 2 * pi * i / 72;
    final wave = 1 + .035 * sin(a * 5 + .6) + .02 * sin(a * 11);
    final p = Offset(cos(a) * r * wave * 1.04, sin(a) * r * wave * .97);
    final q = p * .915;
    i == 0 ? rim.moveTo(p.dx, p.dy) : rim.lineTo(p.dx, p.dy);
    i == 0 ? inner.moveTo(q.dx, q.dy) : inner.lineTo(q.dx, q.dy);
  }
  canvas
    ..drawOval(
      Rect.fromCenter(center: Offset(14, r * .98), width: r * 2, height: 40),
      fillOf(0x5E2C14),
    )
    ..save()
    ..translate(5, 9)
    ..drawPath(rim, fillOf(0x74121F))
    ..restore()
    ..drawPath(rim, fillOf(0xC93236))
    ..drawPath(inner, fillOf(0xF7DFA8))
    ..save()
    ..clipPath(inner)
    ..drawCircle(Offset(r * .14, r * .16), r * .8, fillOf(0xEBC27E))
    ..restore();
  for (var c = 0; c < 6; c++) {
    final from = c * pi / 3 + .22, mid = from + pi / 6;
    // Each chamber is a rounded wedge.
    final chamber = Path();
    for (var i = 0; i <= 12; i++) {
      final a = from + .035 + (pi / 3 - .07) * i / 12;
      final d = r * (.83 + .03 * sin(i * 1.3 + c));
      final p = Offset(cos(a) * d * 1.04, sin(a) * d * .97);
      i == 0 ? chamber.moveTo(p.dx, p.dy) : chamber.lineTo(p.dx, p.dy);
    }
    chamber
      ..lineTo(cos(mid) * r * .12, sin(mid) * r * .12)
      ..close();
    canvas.drawPath(chamber, fillOf(0x7E0F22));
    for (var ring = 5; ring >= 1; ring--) {
      final d = r * (.12 + ring * .134);
      final count = ring;
      for (var i = 0; i < count; i++) {
        final a = from + (pi / 3) * (i + .5) / count * .96 + pi / 150;
        final jitter = (random.nextDouble() - .5) * r * .03;
        _seed(
          canvas,
          Offset(cos(a) * (d + jitter) * 1.04, sin(a) * (d + jitter) * .97),
          a + pi + (random.nextDouble() - .5) * .5,
          r * .088,
          const [0xD42A3C, 0xC21F35, 0xE34350, 0xB3182F][random.nextInt(4)],
        );
      }
    }
  }
  canvas
    ..drawCircle(Offset.zero, r * .07, fillOf(0xF7DFA8))
    ..restore();
}

/// A broken piece, seeds up.
void _wedge(Canvas canvas, Random random, Offset at) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(-.12)
    ..drawOval(const Rect.fromLTRB(-88, 26, 104, 62), fillOf(0x5E2C14))
    ..drawPath(
      Path()
        ..moveTo(-92, -14)
        ..quadraticBezierTo(-72, 58, 6, 56)
        ..quadraticBezierTo(82, 54, 96, -20)
        ..quadraticBezierTo(0, 20, -92, -14)
        ..close(),
      fillOf(0xB62430),
    )
    ..drawPath(
      Path()
        ..moveTo(-40, 36)
        ..quadraticBezierTo(0, 58, 40, 48)
        ..quadraticBezierTo(82, 36, 96, -20)
        ..quadraticBezierTo(60, 26, -40, 36)
        ..close(),
      fillOf(0x7A1526),
    )
    ..drawPath(
      Path()
        ..moveTo(-92, -14)
        ..quadraticBezierTo(-40, -46, 0, -40)
        ..quadraticBezierTo(60, -52, 96, -20)
        ..quadraticBezierTo(0, 24, -92, -14)
        ..close(),
      fillOf(0xF7DFA8),
    );
  for (var row = 0; row < 3; row++) {
    for (var i = 0; i < 8 - row; i++) {
      final x = -64 + i * 19.0 + row * 9;
      _seed(
        canvas,
        Offset(x, -8 - row * 13 - 14 * cos(x / 60) + 10),
        pi / 2 + (random.nextDouble() - .5) * .8,
        12,
        const [0xD42A3C, 0xC21F35, 0xE34350][random.nextInt(3)],
      );
    }
  }
  canvas.restore();
}

import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Two rock partridges close together under an almond bough in flower, in the blue hour.
void love(Canvas canvas) {
  drawSky(canvas, 0x123A5A, 0x1F5F80, 0xE79CC0);
  drawCloud(canvas, 300, -1010, 260, const Color(0x1FFFFFFF));
  drawCloud(canvas, -390, -790, 220, const Color(0x1FFFFFFF));
  drawCloud(canvas, -260, -372, 280, const Color(0x4DFFD9D0));
  drawBirds(canvas, const Color(0xFF0E2B44), const [
    (-300, -330, 26), (-268, -344, 20), (-236, -326, 18), //
  ]);
  drawLand(canvas, 0x5F93A8, const [
    (-760, -270), (-560, -336), (-330, -262), (-90, -318), (160, -250), (420, -330), //
    (760, -262),
  ]);
  drawLand(canvas, 0x3C7590, const [
    (-760, -210), (-470, -236), (-200, -186), (90, -232), (360, -190), (760, -244), //
  ]);
  drawLand(canvas, 0x275A78, const [
    (-760, -120), (-420, -168), (-60, -122), (300, -160), (760, -118), //
  ]);
  final random = Random(14);
  for (final (x, y, h) in const [
    (-470.0, -96.0, 74.0), (-444.0, -90.0, 92.0), (-414.0, -92.0, 70.0), //
    (-330.0, -104.0, 56.0), (-306.0, -100.0, 66.0), (330.0, -100.0, 70.0),
    (356.0, -96.0, 90.0),
    (440.0, -92.0, 76.0),
    (560.0, -90.0, 96.0),
    (-590.0, -88.0, 88.0),
  ]) {
    drawPoplar(canvas, x, y, h, 0x103349);
  }
  drawLand(canvas, 0x1B4662, const [
    (-760, -40), (-420, -70), (-120, -20), (240, -44), (520, -84), (760, -50), //
  ]);
  _bough(canvas, random);
  _rock(canvas, random);
  canvas
    ..save()
    ..translate(-172, 60)
    ..scale(1.1)
    ..rotate(.04);
  _partridge(canvas, false);
  canvas
    ..restore()
    ..save()
    ..translate(180, 72)
    ..scale(-1.0, 1.0)
    ..rotate(.05);
  _partridge(canvas, true);
  canvas.restore();
  _front(canvas, random);
}

/// A partridge facing right, standing on (0, 0); [soft] is the paler hen.
void _partridge(Canvas canvas, bool soft) {
  // Legs and toes.
  for (final (x, dark) in const [(-6.0, true), (34.0, false)]) {
    final leg = lineOf(dark ? 0x9E3038 : 0xD9483F, 9)..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(x, -46), Offset(x + 6, -4), leg)
      ..drawLine(Offset(x + 6, -4), Offset(x + 30, 0), leg..strokeWidth = 7)
      ..drawLine(Offset(x + 6, -4), Offset(x + 22, 9), leg)
      ..drawLine(Offset(x + 6, -4), Offset(x - 12, 1), leg);
  }
  // Tail, rust-red underneath.
  canvas
    ..drawPath(
      polygon(const [(-80, -108), (-206, -64), (-214, -42), (-190, -34), (-70, -52)]),
      fillOf(0xA6472F),
    )
    ..drawPath(
      polygon(const [(-80, -124), (-206, -64), (-214, -42), (-90, -86)]),
      fillOf(0x7A6470),
    )
    ..drawLine(const Offset(-96, -84), const Offset(-206, -48), lineOf(0x5C4757, 3));
  final body = Path()
    ..moveTo(84, -270)
    ..cubicTo(118, -278, 142, -258, 139, -234)
    ..cubicTo(136, -214, 118, -202, 121, -180)
    ..cubicTo(142, -138, 132, -70, 62, -44)
    ..cubicTo(10, -28, -50, -34, -100, -62)
    ..cubicTo(-128, -78, -132, -96, -112, -118)
    ..cubicTo(-90, -146, -52, -166, -20, -180)
    ..cubicTo(14, -194, 34, -206, 44, -230)
    ..cubicTo(50, -254, 62, -266, 84, -270)
    ..close();
  final breast = soft ? 0xB7AEBB : 0xA39DB2;
  canvas
    ..drawPath(body, fillOf(breast))
    ..save()
    ..clipPath(body)
    // The breast's lit front and the buff belly.
    ..drawPath(
      Path()
        ..moveTo(96, -190)
        ..cubicTo(112, -140, 96, -90, 40, -60)
        ..lineTo(150, -40)
        ..lineTo(160, -190)
        ..close(),
      fillOf(soft ? 0xD2C8CD : 0xC2B9C6),
    )
    ..drawPath(
      Path()
        ..moveTo(110, -88)
        ..cubicTo(60, -52, -30, -56, -130, -92)
        ..lineTo(-130, -20)
        ..lineTo(120, -20)
        ..close(),
      fillOf(0xE0A263),
    )
    ..drawPath(
      Path()
        ..moveTo(70, -52)
        ..cubicTo(20, -40, -50, -46, -130, -82)
        ..lineTo(-130, -20)
        ..lineTo(90, -20)
        ..close(),
      fillOf(0xB8743F),
    )
    // Crown and nape.
    ..drawPath(
      Path()
        ..moveTo(136, -262)
        ..quadraticBezierTo(98, -262, 80, -236)
        ..quadraticBezierTo(68, -206, 58, -170)
        ..lineTo(-40, -160)
        ..lineTo(20, -290)
        ..lineTo(140, -290)
        ..close(),
      fillOf(soft ? 0xA98F94 : 0x94808D),
    );
  // Cream cheek and throat inside the black necklace.
  final throat = Path()
    ..moveTo(150, -246)
    ..quadraticBezierTo(112, -250, 92, -236)
    ..quadraticBezierTo(74, -218, 86, -196)
    ..quadraticBezierTo(98, -178, 128, -182)
    ..lineTo(150, -200)
    ..close();
  canvas
    ..drawPath(throat, fillOf(0xFFF0D6))
    ..drawPath(
      Path()
        ..moveTo(138, -258)
        ..quadraticBezierTo(104, -264, 84, -244),
      lineOf(0xF6E6D6, 5),
    )
    ..drawPath(
      Path()
        ..moveTo(146, -248)
        ..quadraticBezierTo(112, -252, 92, -236)
        ..quadraticBezierTo(74, -216, 86, -196)
        ..quadraticBezierTo(98, -176, 130, -180),
      lineOf(0x2B1A2E, 11),
    );
  // The barred flank: cream feathers edged in black and chestnut.
  for (var i = 0; i < 9; i++) {
    final x = 70.0 - i * 18, y = -128.0 + i * 4.6;
    final h = 58.0 - (i - 3).abs() * 4.4;
    Path bar(double dx, double w) => Path()
      ..moveTo(x + dx, y)
      ..quadraticBezierTo(x + dx + 10, y + h * .5, x + dx - 9, y + h)
      ..quadraticBezierTo(x + dx - w, y + h * .5, x + dx - w * .7, y + 4)
      ..close();
    canvas
      ..drawPath(bar(0, 19), fillOf(0xF9E4C0))
      ..drawPath(bar(-1, 8), fillOf(0x2B1A2E))
      ..drawPath(bar(-7, 3), fillOf(0xA9502F));
  }
  // The folded wing over it.
  final wing = Path()
    ..moveTo(50, -172)
    ..cubicTo(66, -148, 44, -122, 6, -114)
    ..cubicTo(-40, -104, -90, -92, -146, -66)
    ..cubicTo(-140, -110, -90, -160, -20, -190)
    ..close();
  canvas
    ..restore()
    ..drawPath(wing, fillOf(soft ? 0xBC9484 : 0xA57F7A))
    ..save()
    ..clipPath(wing)
    ..drawPath(
      Path()
        ..moveTo(40, -190)
        ..cubicTo(20, -160, -60, -140, -150, -84)
        ..lineTo(-150, -200)
        ..close(),
      fillOf(soft ? 0xCFAB96 : 0xB9938A),
    );
  for (var row = 0; row < 3; row++) {
    for (var i = 0; i < 7; i++) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(38 - i * 25.0 - row * 10, -158 + i * 11.0 + row * 17),
          width: 30,
          height: 22,
        ),
        .3,
        2.4,
        false,
        lineOf(0x7C5661, 2.4),
      );
    }
  }
  canvas.restore();
  // Beak and eye.
  canvas
    ..drawPath(
      Path()
        ..moveTo(134, -254)
        ..quadraticBezierTo(160, -254, 166, -234)
        ..quadraticBezierTo(150, -230, 136, -232)
        ..close(),
      fillOf(0xE2473C),
    )
    ..drawPath(
      Path()
        ..moveTo(136, -240)
        ..quadraticBezierTo(152, -240, 166, -234)
        ..quadraticBezierTo(150, -228, 136, -230)
        ..close(),
      fillOf(0xA92A33),
    )
    ..drawCircle(const Offset(110, -245), 9.4, fillOf(0xD9483F))
    ..drawCircle(const Offset(110, -245), 6.4, fillOf(0x1E1020))
    ..drawCircle(const Offset(112.4, -247.6), 2, fillOf(0xFFF6EA));
}

/// The almond: a dark bough that reaches in from the right, thick with blossom.
void _bough(Canvas canvas, Random random) {
  final limbs = <(List<Offset>, double)>[
    (const [Offset(700, 300), Offset(560, 40), Offset(600, -180), Offset(470, -330)], 40),
    (
      const [Offset(560, -250), Offset(470, -350), Offset(300, -330), Offset(110, -396)],
      17,
    ),
    (
      const [Offset(360, -346), Offset(300, -330), Offset(250, -290), Offset(170, -290)],
      9,
    ),
    (
      const [Offset(500, -330), Offset(430, -420), Offset(424, -470), Offset(470, -560)],
      12,
    ),
    (
      const [
        Offset(-720, -300),
        Offset(-600, -420),
        Offset(-520, -380),
        Offset(-400, -424),
      ],
      14,
    ),
  ];
  for (final (points, width) in limbs) {
    final [a, b, c, d] = points;
    final path = Path()..moveTo(a.dx, a.dy);
    final normal = Offset(-(d - a).dy, (d - a).dx) / (d - a).distance * width / 2;
    path
      ..moveTo(a.dx + normal.dx, a.dy + normal.dy)
      ..cubicTo(
        b.dx + normal.dx,
        b.dy + normal.dy,
        c.dx + normal.dx * .6,
        c.dy + normal.dy * .6,
        d.dx,
        d.dy,
      )
      ..cubicTo(
        c.dx - normal.dx * .6,
        c.dy - normal.dy * .6,
        b.dx - normal.dx,
        b.dy - normal.dy,
        a.dx - normal.dx,
        a.dy - normal.dy,
      )
      ..close();
    canvas
      ..drawPath(path, fillOf(0x2A2230))
      ..save()
      ..clipPath(path)
      ..translate(-normal.dx * .9, -normal.dy * .9)
      ..drawPath(path, fillOf(0x574455))
      ..restore();
  }
  for (final (points, width) in limbs) {
    final [a, b, c, d] = points;
    final count = width > 30 ? 9 : 26;
    for (var i = 0; i < count; i++) {
      final t = width > 30 ? .72 + .28 * i / count : .12 + .88 * (i + 1) / count;
      final u = 1 - t;
      final at =
          a * (u * u * u) + b * (3 * u * u * t) + c * (3 * u * t * t) + d * (t * t * t);
      final off = Offset(random.nextDouble() - .5, random.nextDouble() - .5) * 58;
      final r = 11 + random.nextDouble() * 9;
      if (i % 4 == 3) {
        // A bud still closed.
        canvas
          ..drawLine(at, at + off, lineOf(0x2A2230, 2.6))
          ..drawCircle(at + off, 6.4, fillOf(0xE46F8E))
          ..drawCircle(at + off * 1.08, 4, fillOf(0xF9B4C0));
      } else {
        _blossom(canvas, at + off, r, random.nextDouble() * pi, i.isEven);
      }
    }
  }
}

void _blossom(Canvas canvas, Offset at, double r, double turn, bool light) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn);
  for (var i = 0; i < 5; i++) {
    canvas
      ..drawOval(
        Rect.fromCenter(center: Offset(0, -r * .62), width: r * .86, height: r * 1.02),
        fillOf(
          light ? (i.isEven ? 0xFFF7F2 : 0xFBDDDF) : (i.isEven ? 0xFAD0D6 : 0xF0AFBE),
        ),
      )
      ..rotate(2 * pi / 5);
  }
  canvas.drawCircle(Offset.zero, r * .3, fillOf(0xD04A74));
  for (var i = 0; i < 6; i++) {
    canvas.drawCircle(
      Offset(cos(i * pi / 3), sin(i * pi / 3)) * (r * .42),
      1.7,
      fillOf(0xF5BC4C),
    );
  }
  canvas.restore();
}

void _rock(Canvas canvas, Random random) {
  final top = polygon(const [
    (-760, 60), (-600, 24), (-470, 36), (-350, 10), (-180, 22), (40, 8), (220, 24), //
    (380, 6), (520, 34), (650, 18), (760, 44), (760, 900), (-760, 900),
  ]);
  canvas
    ..drawPath(top, fillOf(0x8FA3AE))
    ..save()
    ..clipPath(top);
  // Shaded faces of the slab, stepping down towards us.
  for (final (tone, points) in const [
    (
      0x667F92,
      [
        (-760.0, 116.0),
        (-560.0, 92.0),
        (-410.0, 118.0),
        (-250.0, 98.0),
        (-90.0, 122.0), //
        (120.0, 100.0), (290.0, 124.0), (470.0, 94.0), (640.0, 116.0), (760.0, 98.0),
      ],
    ),
    (
      0x3E5A72,
      [
        (-760.0, 176.0),
        (-520.0, 158.0),
        (-330.0, 182.0),
        (-120.0, 164.0),
        (70.0, 188.0), //
        (260.0, 166.0), (450.0, 186.0), (760.0, 160.0),
      ],
    ),
  ]) {
    canvas.drawPath(
      polygon([(sceneLeft, 900), ...points, (sceneRight, 900)]),
      fillOf(tone),
    );
  }
  canvas.drawOval(const Rect.fromLTRB(-330, 46, -60, 82), fillOf(0x5A7285));
  canvas.drawOval(const Rect.fromLTRB(60, 50, 330, 86), fillOf(0x5A7285));
  // Cracks and lichen.
  for (var i = 0; i < 9; i++) {
    var x = sceneLeft + i * 180 + random.nextInt(120), y = 60.0 + random.nextInt(60);
    final crack = Path()..moveTo(x, y);
    for (var k = 0; k < 5; k++) {
      x += (random.nextDouble() - .35) * 44;
      y += 10 + random.nextDouble() * 26;
      crack.lineTo(x, y);
    }
    canvas.drawPath(crack, lineOf(0x3A5268, 3)..strokeJoin = StrokeJoin.round);
  }
  for (var i = 0; i < 70; i++) {
    final at = Offset(
      sceneLeft + random.nextDouble() * sceneWidth,
      40 + random.nextDouble() * 120,
    );
    canvas.drawOval(
      Rect.fromCenter(center: at, width: 8 + random.nextDouble() * 18, height: 5),
      fillOf(i % 3 == 0 ? 0xC9CFC8 : 0x7A8F9D),
    );
  }
  canvas.restore();
}

/// Grass and wild flowers on the near bank, and petals come down from the bough.
void _front(Canvas canvas, Random random) {
  for (var i = 0; i < 26; i++) {
    final at = Offset(-480 + random.nextDouble() * 960, 30 + random.nextDouble() * 130);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(random.nextDouble() * pi)
      ..drawOval(
        const Rect.fromLTRB(-7, -4, 7, 4),
        fillOf(i.isEven ? 0xFFF0EC : 0xF9C3CB),
      )
      ..restore();
  }
  drawLand(canvas, 0x0F2F42, const [
    (-760, 170),
    (-480, 196),
    (-240, 226),
    (0, 236),
    (240, 222),
    (500, 190),
    (760, 166), //
  ]);
  for (var i = 0; i < 190; i++) {
    final x = sceneLeft + random.nextDouble() * sceneWidth;
    final edge = 226 - (x / 760).abs() * 66;
    final y = edge + random.nextDouble() * 50;
    final h = 34 + random.nextDouble() * 40 + (x.abs() > 280 ? 26 : 0);
    final lean = (random.nextDouble() - .5) * 34;
    canvas.drawPath(
      Path()
        ..moveTo(x - 4, y)
        ..quadraticBezierTo(x - 2, y - h * .6, x + lean, y - h)
        ..quadraticBezierTo(x + 5, y - h * .5, x + 4, y)
        ..close(),
      fillOf(const [0x1D5560, 0x0C2636, 0x2F7272][i % 3]),
    );
  }
  for (var i = 0; i < 30; i++) {
    final x = -620 + i * 43.0 + random.nextInt(24);
    final y = 196 - (x / 760).abs() * 86 + random.nextDouble() * 40;
    final r = 12 + random.nextDouble() * 6;
    canvas.drawLine(Offset(x, y), Offset(x + 3, y + 70), lineOf(0x0C2636, 3.4));
    // Wild tulips, three petals each.
    canvas
      ..drawPath(
        Path()
          ..moveTo(x, y + r * 1.1)
          ..quadraticBezierTo(x - r * 1.5, y, x - r * .8, y - r * 1.3)
          ..lineTo(x, y - r * .5)
          ..lineTo(x + r * .8, y - r * 1.3)
          ..quadraticBezierTo(x + r * 1.5, y, x, y + r * 1.1)
          ..close(),
        fillOf(i % 3 == 0 ? 0xE7DDF2 : 0xC96FA6),
      )
      ..drawPath(
        Path()
          ..moveTo(x, y + r * 1.1)
          ..quadraticBezierTo(x - r * .9, y, x, y - r * 1.5)
          ..quadraticBezierTo(x + r * .9, y, x, y + r * 1.1)
          ..close(),
        fillOf(i % 3 == 0 ? 0xFFFFFF : 0xEE9CC6),
      );
  }
}

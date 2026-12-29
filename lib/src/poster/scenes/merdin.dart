import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Merdin by night: the lit minaret of the Great Mosque with its ribbed cap, the ribbed
/// dome beside it, the stone houses, and the lights of the plain as far as one can see.
void merdin(Canvas canvas) {
  drawSky(canvas, 0x04141B, 0x08262F, 0x10434B);
  drawStars(canvas, Random(47), 0xFFE9BE, 190);
  drawCloud(canvas, 330, -1010, 280, const Color(0x12BFE6E0));
  drawCloud(canvas, -360, -560, 250, const Color(0x12BFE6E0));
  drawMoon(canvas, const Offset(330, -468), 22, 0xFFE9BE);
  final random = Random(1176);

  // Measured on the photograph, whose pixels are the units from here on: the minaret
  // stands at 357, from its finial at 196 to the roofs at 557.
  canvas
    ..save()
    ..scale(1.05)
    ..translate(-470, -590);
  _plain(canvas, random);
  _dome(canvas);
  _minaret(canvas, random);
  _houses(canvas, random);
  canvas.translate(0, -24);
  _terrace(canvas, random);
  canvas.restore();
}

const _amber = 0xFFB52E, _warm = 0xFFDC8A, _dark = 0x061A20;

/// The plain of Mesopotamia: far villages, the straight road south, the lower town.
void _plain(Canvas canvas, Random random) {
  canvas.drawPath(
    polygon(const [
      (-300, 196),
      (0, 190),
      (300, 193),
      (640, 188),
      (960, 192),
      (1300, 188),
      (1300, 1500), //
      (-300, 1500),
    ]),
    fillOf(0x0A2C34),
  );
  for (final (points, tone) in const [
    (
      [
        (-300.0, 236.0),
        (100.0, 246.0),
        (520.0, 238.0),
        (1300.0, 250.0),
        (1300.0, 330.0),
        (-300.0, 320.0),
      ],
      0x08252D,
    ),
    (
      [
        (-300.0, 300.0),
        (260.0, 312.0),
        (700.0, 300.0),
        (1300.0, 306.0),
        (1300.0, 420.0),
        (-300.0, 420.0),
      ],
      0x0B2F36,
    ),
    (
      [
        (-300.0, 350.0),
        (180.0, 364.0),
        (560.0, 356.0),
        (1300.0, 366.0),
        (1300.0, 520.0),
        (-300.0, 520.0),
      ],
      0x08262E,
    ),
  ]) {
    canvas.drawPath(polygon(points), fillOf(tone));
  }
  void lights(Rect area, int count, List<int> tones, {double size = 1, double lean = 0}) {
    for (var i = 0; i < count; i++) {
      final u = random.nextDouble(), v = random.nextDouble();
      final x = area.left + u * area.width;
      final y = area.top + v * area.height + u * lean;
      final r = size * (.6 + random.nextDouble() * .9);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2.4, height: r * 1.6),
        fillOf(tones[i % tones.length]),
      );
    }
  }

  const gold = [_amber, _warm, 0xF08A24], mixed = [_warm, 0xDDF3EE, _amber];
  lights(const Rect.fromLTRB(-140, 200, 960, 214), 150, gold, size: .8);
  lights(const Rect.fromLTRB(10, 219, 334, 233), 170, gold);
  lights(const Rect.fromLTRB(380, 214, 1100, 238), 120, mixed, size: .9);
  lights(const Rect.fromLTRB(540, 244, 700, 266), 50, gold);
  lights(const Rect.fromLTRB(440, 272, 1100, 296), 40, mixed, size: .9);
  lights(const Rect.fromLTRB(500, 310, 760, 326), 40, mixed);
  lights(const Rect.fromLTRB(790, 312, 1060, 354), 150, const [
    0xDDF3EE,
    _warm,
    0xB6E0E2,
  ]);
  lights(const Rect.fromLTRB(-180, 262, 200, 340), 24, mixed, size: .9);
  lights(const Rect.fromLTRB(430, 364, 750, 398), 210, gold, size: 1.1);
  // Dotted roads between the villages.
  void dots(Offset a, Offset b, int count, int tone, double r) {
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(Offset.lerp(a, b, i / count)!, r, fillOf(tone));
    }
  }

  dots(const Offset(200, 260), const Offset(332, 269), 18, 0xDDF3EE, 1.1);
  dots(const Offset(252, 243), const Offset(332, 266), 22, _amber, 1);
  dots(const Offset(384, 247), const Offset(488, 265), 36, _amber, 1.3);
  dots(const Offset(384, 250), const Offset(488, 267), 30, _warm, .9);
  dots(const Offset(488, 265), const Offset(700, 270), 34, _warm, 1);
  // The road south: two streams of light that draw together far off.
  canvas.drawPath(
    polygon(const [
      (486, 265),
      (490, 265),
      (453, 360),
      (420, 437),
      (399, 442),
      (442, 356),
    ]),
    fillOf(0x2A2420),
  );
  for (var i = 0; i < 38; i++) {
    // Closer together and smaller towards the far end.
    final t = pow(i / 37, 1.35).toDouble();
    final x = t < .54
        ? 487.6 + (445 - 487.6) * t / .54
        : 445 + (404 - 445) * (t - .54) / .46;
    final y = 267 + 172 * t, gap = .8 + 3.4 * t, r = .7 + .75 * t;
    canvas
      ..drawCircle(Offset(x - gap, y), r, fillOf(i % 5 == 0 ? 0xFFF3CF : _warm))
      ..drawCircle(Offset(x + gap, y + 1.4), r, fillOf(i % 4 == 0 ? _amber : 0xF08A24));
  }

  // The lower town on its slope, and the road that curls round it.
  for (var i = 0; i < 560; i++) {
    final x = 72 + 262 * pow(random.nextDouble(), .8) + random.nextDouble() * 14;
    final top = 442 - (x - 72) * .36;
    final low = 450 + (x - 72) * .19;
    final spread = (random.nextDouble() + random.nextDouble() * 1.1 - .1) / 1.4;
    final y = top - 26 * (i % 3) * random.nextDouble() + spread * (low - top);
    final w = 2 + random.nextDouble() * 5;
    if (i % 4 == 0) {
      canvas.drawRect(
        Rect.fromLTWH(x.toDouble(), y, w + 3, w),
        fillOf(i.isEven ? 0x5B3A22 : 0x3C3A32),
      );
    }
    canvas.drawCircle(
      Offset(x + w / 2, y + 1),
      .9 + random.nextDouble() * .9,
      fillOf(const [_amber, _warm, 0xF08A24, _amber, 0xDDF3EE][i % 5]),
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(218, 478)
      ..cubicTo(232, 488, 280, 490, 334, 497),
    lineOf(_warm, 2.6),
  );
  // The dark shoulders of the hill.
  canvas.drawPath(
    polygon(const [
      (-300, 420),
      (-60, 424),
      (70, 449),
      (130, 470),
      (200, 492),
      (270, 502),
      (420, 503), //
      (420, 900), (-300, 900),
    ]),
    fillOf(_dark),
  );
  canvas.drawPath(
    polygon(const [
      (384, 446),
      (430, 434),
      (500, 416),
      (570, 402),
      (680, 398),
      (760, 386),
      (800, 370), //
      (834, 364), (880, 372), (960, 396), (1300, 420), (1300, 900), (384, 900),
    ]),
    fillOf(_dark),
  );
  canvas.drawPath(
    polygon(const [
      (570, 402),
      (680, 398),
      (760, 386),
      (800, 370),
      (834, 364),
      (840, 380),
      (780, 404), //
      (680, 420), (600, 420),
    ]),
    fillOf(0x0B2A31),
  );
}

/// The great dome of the mosque, ribbed like a melon, lit white.
void _dome(Canvas canvas) {
  final dome = Path()
    ..moveTo(268, 550)
    ..cubicTo(270, 528, 292, 514, 314, 513)
    ..cubicTo(338, 514, 358, 530, 360, 550)
    ..close();
  canvas.drawPath(dome, fillOf(0xC9D9CB));
  canvas.save();
  canvas.clipPath(dome);
  for (var i = -8; i <= 8; i++) {
    canvas.drawPath(
      Path()
        ..moveTo(314 + i * .8, 512)
        ..quadraticBezierTo(314 + i * 5.2, 522, 314 + i * 6.2, 552),
      lineOf(0x6E8C84, 1.8),
    );
  }
  canvas.drawPath(
    polygon(const [(300, 512), (328, 512), (334, 520), (314, 517), (294, 520)]),
    fillOf(0x7A4A3C),
  );
  canvas.restore();
  for (final (y, r) in const [(510.0, 2.4), (505.5, 2.0), (501.6, 1.6)]) {
    canvas.drawCircle(Offset(314, y), r, fillOf(0xDDF3EE));
  }
}

/// The minaret, zone by zone as it was carved in 1176 and rebuilt in 1889.
void _minaret(Canvas canvas, Random random) {
  const red = 0xB93C16, fire = 0xE96A1C, glow = 0xFFA62B, shadow = 0x54201A;
  final shaft = polygon(const [
    (332, 304), (382.5, 304), (383, 420), (383.5, 562), (330.5, 562), (331.5, 420), //
  ]);
  canvas.drawPath(shaft, fillOf(red));
  canvas.save();
  canvas.clipPath(shaft);
  canvas.drawRect(const Rect.fromLTRB(328, 304, 386, 404), fillOf(0x7E2E1C));
  canvas.drawRect(const Rect.fromLTRB(328, 404, 386, 420), fillOf(0x8E3318));
  canvas.drawRect(const Rect.fromLTRB(328, 476, 386, 488), fillOf(shadow));
  canvas.drawRect(const Rect.fromLTRB(328, 496, 386, 562), fillOf(fire));
  // Courses of small stone.
  for (var y = 308.0; y < 562; y += 4) {
    canvas.drawLine(
      Offset(330, y),
      Offset(385, y),
      lineOf(y > 496 ? 0xC95214 : 0x6E2717, .7),
    );
    for (var x = 332 + random.nextDouble() * 9; x < 384; x += 9) {
      if (random.nextInt(4) == 0) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, 6, 3.4),
          fillOf(y > 496 ? 0xF58226 : (y > 404 ? 0xD24E1B : 0x93391F)),
        );
      }
    }
  }
  // Double mouldings, bright from the lamps under them.
  for (final (y, h) in const [
    (311.0, 2.6), (319.0, 2.2), (402.6, 2.4), (410.0, 2.8), (487.0, 2.8), (495.0, 3.0), //
  ]) {
    canvas.drawRect(Rect.fromLTWH(328, y + h, 58, 2), fillOf(shadow));
    canvas.drawRect(Rect.fromLTWH(328, y, 58, h), fillOf(0xF58226));
  }
  canvas.drawRect(const Rect.fromLTRB(328, 405.4, 386, 409.6), fillOf(shadow));
  canvas.drawRect(const Rect.fromLTRB(328, 490.4, 386, 494.6), fillOf(shadow));
  // Small arches on a stepped line, then tall blind arches below them.
  for (final (x, w) in const [(334.6, 6.0), (350.5, 12.0), (369.5, 12.0), (383.0, 6.0)]) {
    canvas.drawPath(
      Path()
        ..moveTo(x - w / 2, 341)
        ..lineTo(x - w / 2, 334)
        ..cubicTo(x - w / 2, 326, x + w / 2, 326, x + w / 2, 334)
        ..lineTo(x + w / 2, 341),
      lineOf(0xF58226, 1.6),
    );
    canvas.drawRect(
      Rect.fromLTRB(x - w / 2 - 3, 341, x - w / 2 + .8, 342.8),
      fillOf(0xF58226),
    );
  }
  for (final (x, w) in const [(340.0, 9.0), (359.5, 13.0), (377.5, 8.0)]) {
    canvas.drawPath(archway(x, 380, w, 34), fillOf(0x5E241A));
    canvas.drawPath(archway(x, 380, w, 34), lineOf(0xB04A1E, 1.1));
  }
  canvas.drawRect(const Rect.fromLTRB(341, 354, 343.4, 360), fillOf(_dark));
  // A row of oblong panels.
  for (final (x0, x1) in const [
    (328.0, 339.0), (344.0, 356.0), (363.0, 375.0), (379.0, 386.0), //
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x0, 398)
        ..lineTo(x0, 385.6)
        ..lineTo(x1, 385.6)
        ..lineTo(x1, 398),
      lineOf(0xE96A1C, 1.6),
    );
  }
  // The great arches, with a roundel in each and drops hanging between them.
  for (final (x, w) in const [(334.0, 11.0), (353.5, 19.0), (376.5, 13.0)]) {
    canvas.drawPath(archway(x, 478, w, 50), fillOf(0xCB4717));
    canvas.drawPath(
      Path()
        ..moveTo(x - w / 2, 440)
        ..cubicTo(x - w / 2, 426, x + w / 2, 426, x + w / 2, 440),
      lineOf(glow, 1.7),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 453), width: w * .66, height: 13),
      fillOf(shadow),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 453), width: w * .66, height: 13),
      lineOf(0xF58226, 1.3),
    );
  }
  for (final x in const [341.5, 366.5]) {
    canvas.drawRect(Rect.fromLTRB(x - 1.2, 438, x + 1.2, 466), fillOf(shadow));
    canvas.drawPath(
      polygon([
        (x - 3, 464),
        (x, 458),
        (x + 3, 464),
        (x + 2.4, 471),
        (x, 474),
        (x - 2.4, 471),
      ]),
      fillOf(glow),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 467), width: 3, height: 6),
      fillOf(red),
    );
  }
  // Teardrops at the foot.
  for (final (x, w) in const [(339.0, 11.0), (358.0, 14.0), (376.0, 11.0)]) {
    canvas.drawRect(Rect.fromLTRB(x - .9, 513, x + .9, 526), fillOf(shadow));
    final drop = Path()
      ..moveTo(x, 522)
      ..quadraticBezierTo(x + w * .3, 530, x + w * .5, 538)
      ..arcToPoint(Offset(x - w * .5, 538), radius: Radius.circular(w * .52))
      ..quadraticBezierTo(x - w * .3, 530, x, 522)
      ..close();
    canvas.drawPath(drop, fillOf(shadow));
    canvas.drawPath(drop, lineOf(_warm, 1.5));
    canvas.drawPath(archway(x, 545, w * .5, 9), fillOf(0xE96A1C));
  }
  canvas.drawRect(
    const Rect.fromLTRB(372, 300, 386, 562),
    Paint()..color = const Color(0x33200A10),
  );
  canvas.restore();

  // The corbel and the balcony with its railing.
  canvas.drawPath(
    polygon(const [
      (327, 296),
      (387, 296),
      (384, 302),
      (382, 306),
      (332, 306),
      (330, 302),
    ]),
    fillOf(0xF58226),
  );
  for (var x = 331.0; x < 384; x += 4) {
    canvas.drawPath(archway(x, 306, 2.4, 6, pointed: false), fillOf(0x8E3318));
  }
  // The lantern: eight-sided, with scalloped arches and little doors, brightest of all.
  canvas.drawRect(const Rect.fromLTRB(338, 236, 376.6, 298), fillOf(glow));
  canvas.drawRect(const Rect.fromLTRB(338, 236, 348, 298), fillOf(0xF08A24));
  canvas.drawRect(const Rect.fromLTRB(367, 236, 376.6, 298), fillOf(0xF08A24));
  canvas.drawRect(const Rect.fromLTRB(351, 258, 364, 298), fillOf(0xFFCB52));
  for (final (x, w) in const [(344.0, 12.0), (357.6, 15.0), (370.6, 12.0)]) {
    Path bow(double d) => Path()
      ..moveTo(x - w / 2, 259 + d)
      ..quadraticBezierTo(x - w * .42, 251 + d, x, 246 + d)
      ..quadraticBezierTo(x + w * .42, 251 + d, x + w / 2, 259 + d);
    canvas.drawPath(bow(0), lineOf(shadow, 3.4));
    canvas.drawPath(bow(3.4), lineOf(_warm, 1.1));
  }
  canvas.drawPath(archway(345.6, 288, 5, 18), fillOf(0x8E2A14));
  canvas.drawPath(archway(370, 288, 4.4, 18), fillOf(0x8E2A14));
  canvas.drawRect(const Rect.fromLTRB(327, 280, 387, 282), fillOf(0x9A3A16));
  for (var x = 328.0; x < 388; x += 4.4) {
    canvas.drawRect(
      Rect.fromLTRB(x, 280, x + 1.7, 297),
      fillOf(x > 338 && x < 376 ? 0xFFE08A : 0xF58226),
    );
  }
  canvas.drawRect(const Rect.fromLTRB(326.6, 295, 387.4, 298), fillOf(0xB93C16));
  // The ribbed cap.
  canvas.drawPath(
    polygon(const [(336.6, 233), (378, 233), (377.4, 238), (337.4, 238)]),
    fillOf(0x3A1C1C),
  );
  final cap = Path()
    ..moveTo(339.6, 234)
    ..cubicTo(339, 218, 346, 204, 357.5, 202)
    ..cubicTo(369, 204, 376, 218, 375.4, 234)
    ..close();
  canvas.drawPath(cap, fillOf(0x6A4038));
  canvas.save();
  canvas.clipPath(cap);
  for (var i = -4; i <= 4; i++) {
    canvas.drawPath(
      Path()
        ..moveTo(357.5 + i * .5, 201)
        ..quadraticBezierTo(357.5 + i * 3.6, 210, 357.5 + i * 4.2, 230),
      lineOf(i < 0 ? 0xC08A64 : 0x9A6650, 1.8),
    );
  }
  canvas.restore();
  for (final (y, r) in const [(200.6, 1.9), (197.0, 1.5), (194.0, 1.1)]) {
    canvas.drawCircle(Offset(357.5, y), r, fillOf(0x9A6650));
  }
}

/// A lamp with a small flat halo.
void _lamp(Canvas canvas, double x, double y, double r) {
  canvas.drawCircle(Offset(x, y), r * 3.2, Paint()..color = const Color(0x33FFB52E));
  canvas.drawCircle(Offset(x, y), r, fillOf(0xFFF3CF));
}

/// The houses of the old town below the mosque, each where it stands.
void _houses(Canvas canvas, Random random) {
  void block(
    double x0,
    double y0,
    double x1,
    double y1,
    int wall, {
    int? top,
    double side = .24,
  }) {
    canvas.drawRect(Rect.fromLTRB(x0, y0, x1, y1), fillOf(wall));
    canvas.drawRect(
      Rect.fromLTRB(x1 - (x1 - x0) * side, y0, x1, y1),
      Paint()..color = const Color(0x40041419),
    );
    canvas.drawRect(
      Rect.fromLTRB(x0 - 2, y0 - 3, x1 + 2, y0 + 1),
      fillOf(top ?? 0x6B4A36),
    );
  }

  void window(
    double x,
    double y,
    double w,
    double h, {
    bool lit = true,
    bool arched = true,
  }) {
    if (arched) {
      canvas.drawPath(archway(x, y + 1.5, w + 4, h + 4), fillOf(0xE3B27A));
      canvas.drawPath(archway(x, y, w, h), fillOf(lit ? _warm : 0x1B2C31));
    } else {
      canvas.drawRect(
        Rect.fromLTWH(x - w / 2, y - h, w, h),
        fillOf(lit ? _warm : 0x1B2C31),
      );
    }
    canvas.drawLine(
      Offset(x, y),
      Offset(x, y - h),
      lineOf(lit ? 0xB06A26 : 0x3C4C4E, 1.1),
    );
  }

  // The court roofs of the mosque below the minaret, and the house with the pierced wall.
  canvas.drawPath(
    polygon(const [
      (-300, 584),
      (60, 588),
      (150, 580),
      (160, 560),
      (250, 556),
      (430, 560),
      (430, 900), //
      (-300, 900),
    ]),
    fillOf(0x0A2027),
  );
  canvas.drawPath(
    polygon(const [(262, 549), (382, 552), (366, 575), (250, 562)]),
    fillOf(0x51605C),
  );
  for (var x = 268.0; x < 380; x += 7) {
    canvas.drawLine(Offset(x, 550), Offset(x - 11, 564), lineOf(0x2F4242, 1.4));
  }
  canvas.drawPath(
    polygon(const [(250, 562), (366, 575), (380, 554), (386, 640), (250, 640)]),
    fillOf(0x1A3036),
  );
  canvas.drawRect(const Rect.fromLTRB(382, 562, 424, 640), fillOf(0x2B2A2C));
  canvas.drawRect(const Rect.fromLTRB(383, 583, 398, 597), fillOf(0xB6E0E2));
  canvas.drawLine(
    const Offset(390.5, 583),
    const Offset(390.5, 597),
    lineOf(0x24484E, 1.2),
  );
  canvas.drawPath(
    polygon(const [(106, 610), (230, 604), (315, 580), (315, 720), (106, 720)]),
    fillOf(0x8D6A47),
  );
  canvas.drawPath(
    polygon(const [
      (100, 606),
      (228, 602),
      (315, 576),
      (315, 581),
      (230, 608),
      (100, 612),
    ]),
    fillOf(0x4E3C30),
  );
  canvas.drawPath(
    polygon(const [(106, 610), (180, 607), (180, 720), (106, 720)]),
    fillOf(0x5F4835),
  );
  for (var row = 0; row < 3; row++) {
    for (var i = 0; i < 9; i++) {
      final x = 228 + i * 5.2 + (row.isOdd ? 2.6 : 0), y = 620 - i * 1.5 + row * 6;
      canvas.drawPath(
        polygon([(x, y - 2.6), (x + 2, y), (x, y + 2.6), (x - 2, y)]),
        fillOf(0x2E2420),
      );
    }
  }
  window(292, 606, 9, 10, lit: false, arched: false);
  for (final (x, y) in const [(174.0, 575.0), (183.0, 611.0), (260.0, 553.0)]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 10, height: 13),
      fillOf(0xA8B5AF),
    );
    canvas.drawLine(Offset(x, y + 5), Offset(x + 3, y + 14), lineOf(0x51605C, 1.6));
  }

  // The dark block and the rosy one at the back.
  block(752, 456, 814, 560, 0x23363A, top: 0x142429);
  for (final (x, y, lit) in const [
    (760.0, 477.0, false),
    (772.0, 474.0, false),
    (788.0, 498.0, false),
    (757.0, 504.0, true), //
    (758.0, 531.0, true), (804.0, 496.0, false), (788.0, 526.0, false),
  ]) {
    window(x, y, 9, 11, lit: lit, arched: false);
  }
  block(618, 466, 690, 520, 0x63483A);
  block(648, 456, 752, 560, 0xA8785A, top: 0x5B4034);
  block(684, 443, 717, 458, 0xC08E68, top: 0x5B4034);
  window(710, 492, 13, 16, lit: false, arched: false);
  window(732, 489, 5, 9, lit: false, arched: false);
  window(745, 487, 5, 9, lit: false, arched: false);
  canvas.drawRect(const Rect.fromLTRB(700, 504, 752, 560), fillOf(0x7E5038));

  // Roof terraces hung with lamps.
  block(384, 512, 534, 560, 0x8C7256, top: 0x4E3C30);
  block(452, 474, 536, 506, 0xD6A873, top: 0x4E3C30);
  canvas.drawRect(const Rect.fromLTRB(470, 482, 484, 505), fillOf(_warm));
  canvas.drawRect(const Rect.fromLTRB(500, 482, 516, 505), fillOf(0x3A2A22));
  canvas.drawPath(
    polygon(const [(420, 500), (536, 502), (536, 512), (420, 508)]),
    fillOf(0x3E2C24),
  );
  // The tall house with its corner of golden stone and paired windows.
  block(514, 470, 612, 640, 0xC48C50, top: 0x5B4034, side: 0);
  canvas.drawPath(
    polygon(const [(578, 474), (612, 466), (612, 640), (578, 640)]),
    fillOf(0xEDB565),
  );
  canvas.drawPath(
    polygon(const [
      (508, 464),
      (580, 467),
      (624, 458),
      (624, 465),
      (580, 474),
      (508, 471),
    ]),
    fillOf(0x7A5534),
  );
  for (var y = 482.0; y < 640; y += 8) {
    canvas.drawLine(Offset(516, y), Offset(578, y), lineOf(0xA8713C, 1));
    canvas.drawLine(Offset(578, y), Offset(612, y - 3), lineOf(0xCB9149, 1));
  }
  canvas.drawRect(const Rect.fromLTRB(533, 474, 545, 482), fillOf(0xE6E4D6));
  window(564, 508, 9, 20);
  for (final (x, y) in const [
    (592.0, 509.0),
    (603.0, 507.0),
    (592.0, 552.0),
    (603.0, 550.0),
    (592.0, 594.0),
    (603.0, 592.0), //
  ]) {
    window(x, y, 6, 19, lit: y < 560);
  }
  // The awning strung with coloured lamps.
  canvas.drawPath(
    polygon(const [(478, 544), (582, 532), (578, 562), (474, 572)]),
    fillOf(0x2B3A3A),
  );
  for (var i = 0; i < 9; i++) {
    canvas.drawLine(
      Offset(482 + i * 12.0, 543 - i * 1.4),
      Offset(478 + i * 12.0, 571 - i * 1.2),
      lineOf(0x7E8A80, 1.3),
    );
    canvas.drawCircle(
      Offset(482 + i * 11.0, 556 - i * 1.2),
      2,
      fillOf(const [0xFF6A4A, 0x5BD69A, 0x6FB8FF, _warm][i % 4]),
    );
  }
  // The arcaded house with two carved balconies.
  block(612, 516, 700, 640, 0xD99A52, top: 0x7A5534, side: 0);
  for (final (x, y) in const [
    (622.0, 556.0),
    (638.0, 555.0),
    (663.0, 553.0),
    (680.0, 552.0),
  ]) {
    window(x, y, 9, 24, lit: x < 650);
  }
  for (final (x, y) in const [(640.0, 624.0), (658.0, 623.0), (678.0, 622.0)]) {
    canvas.drawPath(archway(x, y, 15, 34), fillOf(_warm));
    canvas.drawPath(archway(x, y, 15, 34), lineOf(0xA8713C, 2));
  }
  for (final (y, x0, x1) in const [(505.0, 606.0, 701.0), (564.0, 608.0, 698.0)]) {
    canvas.drawRect(Rect.fromLTRB(x0, y, x1, y + 3), fillOf(0xF6CC86));
    for (var x = x0 + 2; x < x1 - 2; x += 5) {
      canvas.drawRect(Rect.fromLTRB(x, y + 3, x + 2.4, y + 14), fillOf(0xF6CC86));
    }
    canvas.drawRect(Rect.fromLTRB(x0, y + 13, x1, y + 17), fillOf(0xB87A3C));
  }
  // The pale house in front, with a garden on its roof.
  canvas.drawPath(
    polygon(const [(418, 582), (470, 586), (580, 562), (580, 720), (418, 720)]),
    fillOf(0xCDB08C),
  );
  canvas.drawPath(
    polygon(const [(418, 582), (470, 586), (470, 720), (418, 720)]),
    fillOf(0xA38567),
  );
  canvas.drawPath(
    polygon(const [
      (414, 577),
      (470, 581),
      (584, 557),
      (584, 563),
      (470, 588),
      (414, 584),
    ]),
    fillOf(0x6B4A36),
  );
  window(500, 613, 13, 20, arched: false);
  window(530, 603, 14, 18, arched: false);
  window(564, 590, 14, 13, lit: false, arched: false);
  window(481, 616, 8, 16, arched: false);
  canvas.drawPath(
    polygon(const [
      (488, 640),
      (494, 622),
      (514, 618),
      (534, 624),
      (540, 640),
      (540, 720),
      (488, 720),
    ]),
    fillOf(0xF2C46B),
  );
  // Shops and roofs down the main street.
  block(700, 548, 830, 640, 0x9A9183, top: 0x51605C);
  canvas.drawPath(
    polygon(const [(706, 578), (820, 562), (824, 570), (708, 588)]),
    fillOf(0xD9D3C2),
  );
  for (var i = 0; i < 5; i++) {
    canvas.drawRect(
      Rect.fromLTWH(716 + i * 21.0, 592 - i * 2.6, 15, 30),
      fillOf(i.isEven ? _warm : 0xDDF3EE),
    );
  }
  block(828, 554, 908, 640, 0xD6A873, top: 0x6B4A36);
  canvas.drawRect(const Rect.fromLTRB(850, 588, 864, 612), fillOf(0xDDF3EE));
  canvas.drawRect(const Rect.fromLTRB(884, 580, 899, 612), fillOf(0xDDF3EE));
  block(836, 524, 914, 548, 0x3C3A34, top: 0x23302F);
  block(874, 450, 906, 512, 0xC9A07C, top: 0x6B4A36);
  block(902, 458, 1010, 512, 0x9C7458, top: 0x5B4034);
  block(906, 506, 1010, 660, 0x6E4A34, top: 0x35302C);
  window(936, 573, 32, 26, arched: false, lit: false);
  canvas.drawLine(const Offset(925, 547), const Offset(925, 573), lineOf(0xE6E4D6, 1.6));
  block(1010, 520, 1090, 660, 0xA37A56, top: 0x4E3C30);
  window(1036, 560, 10, 18);
  window(1062, 560, 10, 18, lit: false);
  block(1090, 490, 1300, 660, 0x5F4835, top: 0x35302C);
  canvas.drawPath(
    polygon(const [
      (716, 630),
      (826, 612),
      (906, 622),
      (900, 634),
      (800, 640),
      (712, 642),
    ]),
    fillOf(0x50382C),
  );
  // People at the tables above, only small shapes among the lamps.
  for (final (x, y) in const [
    (430.0, 506.0), (444.0, 507.0), (490.0, 508.0), (520.0, 508.0), (556.0, 465.0), //
    (586.0, 464.0),
    (600.0, 462.0),
    (636.0, 506.0),
    (668.0, 504.0),
    (850.0, 548.0),
    (872.0, 548.0),
  ]) {
    drawPerson(canvas, x, y, 17, 0x1C2224);
  }
  for (final (x, y, r) in const [
    (433.0, 485.0, 2.2), (448.0, 460.0, 2.2), (504.0, 503.0, 2.4), (482.0, 463.0, 2.0), //
    (518.0, 448.0, 2.2), (554.0, 440.0, 2.0), (585.0, 453.0, 2.2), (607.0, 444.0, 1.8),
    (668.0, 496.0, 2.4), (697.0, 499.0, 2.2), (637.0, 489.0, 2.0), (422.0, 566.0, 2.4),
    (668.0, 562.0, 2.4), (838.0, 520.0, 2.2), (855.0, 512.0, 2.2), (870.0, 505.0, 2.2),
    (882.0, 499.0, 2.4), (796.0, 566.0, 2.6), (936.0, 478.0, 2.2),
  ]) {
    _lamp(canvas, x, y, r);
  }
  // Pots of green along the roofs.
  for (final (x, y, w) in const [
    (430.0, 576.0, 30.0),
    (470.0, 576.0, 26.0),
    (540.0, 466.0, 24.0),
    (602.0, 460.0, 20.0), //
    (560.0, 560.0, 26.0), (398.0, 510.0, 24.0),
  ]) {
    for (var i = 0; i < 9; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + (random.nextDouble() - .5) * w, y - random.nextDouble() * 9),
          width: 9,
          height: 6,
        ),
        fillOf(const [0x2F6B4C, 0x1E4B3A, 0x4E8A58][i % 3]),
      );
    }
  }
}

/// The near roofs, and a terrace with cushions and tea where people look out at it all.
void _terrace(Canvas canvas, Random random) {
  for (var row = 0; row < 3; row++) {
    drawHouses(
      canvas,
      random,
      base: (x) => 684 + row * 34 + (x - 470).abs() * .02,
      from: -300 + row * 16,
      to: 1300,
      walls: const [0x7E5B40, 0x9A7350, 0x5F4835, 0xB88A5C, 0x4E4038],
      window: _warm,
      size: 1 + row * .2,
      lit: .42,
    );
  }
  canvas.drawRect(const Rect.fromLTRB(-300, 756, 1300, 1500), fillOf(0x3A2A24));
  // The parapet of dressed stone.
  canvas.drawRect(const Rect.fromLTRB(-300, 742, 1300, 782), fillOf(0xC9925A));
  canvas.drawRect(const Rect.fromLTRB(-300, 736, 1300, 746), fillOf(0xF0C07A));
  for (var x = -290.0; x < 1300; x += 44) {
    canvas.drawPath(
      polygon([(x, 764), (x + 15, 751), (x + 30, 764), (x + 15, 777)]),
      fillOf(0xA06C3C),
    );
    canvas.drawPath(
      polygon([(x + 8, 764), (x + 15, 758), (x + 22, 764), (x + 15, 770)]),
      fillOf(0x54382A),
    );
    canvas.drawCircle(Offset(x + 37, 764), 2.6, fillOf(0xA06C3C));
  }
  canvas.drawRect(const Rect.fromLTRB(-300, 782, 1300, 788), fillOf(0x7A5534));
  canvas.drawRect(const Rect.fromLTRB(-300, 788, 1300, 1500), fillOf(0x6B4A36));
  for (var x = -280.0; x < 1300; x += 70) {
    canvas.drawLine(
      Offset(x, 788),
      Offset(470 + (x - 470) * 1.5, 900),
      lineOf(0x54382A, 2),
    );
  }
  // Cushions in the weave of the region.
  var i = 0;
  for (var x = -270.0; x < 1280; x += 62) {
    final tone = const [0xB8333A, 0x1F7A78, 0xE0A23A, 0x7A2A4E][i++ % 4];
    if (x > 330 && x < 560) continue;
    canvas.drawRRect(
      RRect.fromLTRBR(x, 790, x + 56, 814, const Radius.circular(6)),
      fillOf(tone),
    );
    for (var d = 8.0; d < 50; d += 14) {
      canvas.drawPath(
        polygon([(x + d, 802), (x + d + 6, 796), (x + d + 12, 802), (x + d + 6, 808)]),
        fillOf(0xF6DFAE),
      );
    }
  }
  // Friends with their backs to us, a tray of tea between them.
  for (final (x, h, coat, hair, veil) in const [
    (368.0, 112.0, 0x1F7A78, 0xF1ECDD, true),
    (430.0, 122.0, 0x26343C, 0x1A1416, false), //
    (548.0, 118.0, 0xB8333A, 0x1A1416, false),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x - 38, 850)
        ..cubicTo(x - 38, 822, x - 32, 850 - h * .62, x - 12, 850 - h * .68)
        ..lineTo(x + 12, 850 - h * .68)
        ..cubicTo(x + 32, 850 - h * .62, x + 38, 822, x + 38, 850)
        ..close(),
      fillOf(coat),
    );
    canvas.drawRect(
      Rect.fromLTRB(x - 6, 850 - h * .76, x + 6, 850 - h * .64),
      fillOf(0xC98A5C),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 850 - h * .86), width: 28, height: 32),
      fillOf(hair),
    );
    if (veil) {
      canvas.drawPath(
        polygon([
          (x - 14, 850 - h * .86), (x + 14, 850 - h * .86), (x + 20, 850 - h * .5), //
          (x, 850 - h * .42), (x - 20, 850 - h * .5),
        ]),
        fillOf(hair),
      );
    }
  }
  canvas.drawOval(const Rect.fromLTRB(466, 826, 516, 842), fillOf(0xE6C27A));
  for (final x in const [478.0, 500.0]) {
    canvas.drawPath(
      polygon([
        (x - 5, 818),
        (x + 5, 818),
        (x + 3.4, 825),
        (x + 5, 833),
        (x - 5, 833),
        (x - 3.4, 825),
      ]),
      fillOf(0xB8431E),
    );
  }
  _lamp(canvas, 160, 716, 5);
  _lamp(canvas, 780, 712, 5);
  canvas.drawLine(const Offset(160, 720), const Offset(160, 740), lineOf(0x1C2224, 3));
  canvas.drawLine(const Offset(780, 716), const Offset(780, 740), lineOf(0x1C2224, 3));
  // Vines in pots at the corners.
  for (final x in const [70.0, 880.0, -60.0, 1010.0]) {
    canvas.drawPath(
      polygon([(x - 24, 812), (x + 24, 812), (x + 18, 860), (x - 18, 860)]),
      fillOf(0xA8532E),
    );
    for (var k = 0; k < 40; k++) {
      final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble());
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + cos(a) * d * 56, 776 + sin(a) * d * 44),
          width: 22,
          height: 14,
        ),
        fillOf(const [0x1E4B3A, 0x2F6B4C, 0x4E8A58][k % 3]),
      );
    }
  }
}

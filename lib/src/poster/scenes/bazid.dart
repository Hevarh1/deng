import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Bazid: Ishak Pasha's palace on its spur, gold in the last light of a winter day, with
/// its striped minaret, red dome and carved gate above the snowbound plain.
void bazid(Canvas canvas) {
  drawSky(canvas, 0x1D3149, 0x3C5D7E, 0xB9CEDF);
  drawCloud(canvas, 290, -1010, 280, const Color(0x1FFFFFFF));
  drawCloud(canvas, -340, -890, 260, const Color(0x17FFFFFF));
  drawCloud(canvas, 390, -570, 260, const Color(0x1FFFFFFF));
  drawCloud(canvas, -350, -430, 330, const Color(0x4DFFFFFF));
  drawCloud(canvas, 330, -416, 300, const Color(0x66FFFFFF));
  final random = Random(1784);
  for (var i = 0; i < 120; i++) {
    final at = Offset(
      -700 + random.nextDouble() * 1400,
      -1100 + random.nextDouble() * 720,
    );
    final behind = at.dy > -950 && at.dy < -430 && at.dx.abs() < 430;
    canvas.drawCircle(
      at,
      1.6 + random.nextDouble() * 2,
      Paint()..color = Color(behind ? 0x40FFFFFF : 0x99FFFFFF),
    );
  }
  drawBirds(canvas, const Color(0xFF16263A), const [
    (106, -392, 34),
    (148, -408, 26),
    (-170, -376, 28),
    (-132, -392, 22),
    (184, -384, 20), //
  ]);

  // Measured on the photograph, whose pixels are the units from here on: the palace runs
  // from 90 to 840; the minaret's tip is at 235, the foot of the front wall at 583.
  canvas
    ..save()
    ..scale(.98)
    ..translate(-465, -590);
  _land(canvas, random);
  _harem(canvas);
  _mosque(canvas, random);
  _court(canvas, random);
  _outerWalls(canvas, random);
  _gate(canvas);
  _front(canvas, random);
  canvas.restore();
}

const _gold = 0xE0A558, _pale = 0xF2C883, _deep = 0xB37538, _shade = 0x7D5238;
const _night = 0x2E2A33, _snow = 0xEAF2F8, _blue = 0xB4C9DC;

/// The mountains over the plain, the town, and the slopes on both sides.
void _land(Canvas canvas, Random random) {
  canvas.drawPath(
    polygon(const [
      (-200, 262), (0, 243), (60, 249), (130, 238), (180, 243), (240, 236), (290, 240), //
      (318, 247), (360, 232), (400, 226), (440, 213), (470, 208), (500, 212), (535, 205),
      (560, 211), (588, 204), (640, 206), (700, 216), (760, 230), (820, 241), (870, 239),
      (920, 250), (960, 249), (1100, 262), (1300, 244), (1300, 420), (-200, 420),
    ]),
    fillOf(0xA3BCD4),
  );
  for (final snow in const [
    [
      (500.0, 236.0),
      (536.0, 207.0),
      (560.0, 214.0),
      (586.0, 206.0),
      (640.0, 208.0),
      (700.0, 218.0),
      (740.0, 230.0),
      (690.0, 226.0),
      (640.0, 236.0),
      (600.0, 218.0),
      (560.0, 226.0),
      (530.0, 238.0),
    ],
    [
      (318.0, 248.0),
      (400.0, 228.0),
      (440.0, 216.0),
      (430.0, 228.0),
      (380.0, 242.0),
      (330.0, 254.0),
    ],
    [(440.0, 232.0), (470.0, 222.0), (498.0, 214.0), (490.0, 230.0), (458.0, 244.0)],
    [
      (100.0, 246.0),
      (130.0, 239.0),
      (178.0, 244.0),
      (240.0, 238.0),
      (292.0, 242.0),
      (230.0, 250.0),
      (150.0, 254.0),
    ],
    [(760.0, 236.0), (870.0, 242.0), (900.0, 250.0), (820.0, 252.0)],
    [(980.0, 256.0), (1100.0, 264.0), (1200.0, 254.0), (1120.0, 276.0)],
  ]) {
    canvas.drawPath(polygon(snow), fillOf(0xFBF3E4));
  }
  for (final fold in const [
    [(360.0, 268.0), (400.0, 256.0), (440.0, 262.0), (470.0, 276.0), (420.0, 278.0)],
    [
      (486.0, 246.0),
      (540.0, 230.0),
      (600.0, 238.0),
      (700.0, 240.0),
      (720.0, 256.0),
      (640.0, 262.0),
      (540.0, 264.0),
    ],
    [(560.0, 270.0), (620.0, 262.0), (690.0, 272.0), (640.0, 284.0)],
    [(740.0, 262.0), (820.0, 256.0), (900.0, 262.0), (860.0, 280.0), (780.0, 276.0)],
    [(980.0, 280.0), (1080.0, 272.0), (1160.0, 284.0), (1060.0, 296.0)],
    [(400.0, 222.0), (460.0, 210.0), (480.0, 212.0), (440.0, 224.0), (412.0, 234.0)],
  ]) {
    canvas.drawPath(polygon(fold), fillOf(0x6888AE));
  }
  // The lone crag in the plain.
  canvas.drawPath(
    polygon(const [
      (122, 282),
      (160, 270),
      (186, 256),
      (206, 252),
      (222, 254),
      (236, 264),
      (262, 252), //
      (290, 249), (304, 258), (314, 274), (328, 284), (348, 298), (240, 298), (150, 290),
    ]),
    fillOf(0x3F5673),
  );
  canvas.drawPath(
    polygon(const [
      (186, 256),
      (206, 252),
      (214, 262),
      (190, 276),
      (166, 280),
      (176, 268),
    ]),
    fillOf(0x9DB4CB),
  );
  canvas.drawPath(
    polygon(const [
      (262, 252),
      (290, 249),
      (296, 262),
      (280, 284),
      (268, 286),
      (276, 266),
    ]),
    fillOf(0x9DB4CB),
  );
  canvas.drawRect(const Rect.fromLTRB(-200, 298, 1300, 360), fillOf(0x93AAC1));
  canvas.drawPath(
    polygon(const [
      (-200, 312),
      (200, 306),
      (600, 316),
      (900, 326),
      (1300, 318),
      (1300, 344),
      (800, 350), //
      (300, 344), (-200, 350),
    ]),
    fillOf(0x7D95AE),
  );
  canvas.drawRect(const Rect.fromLTRB(-200, 354, 1300, 1700), fillOf(0xD3E0EB));
  for (var i = 0; i < 60; i++) {
    final x = 560 + random.nextDouble() * 700, y = 358 + random.nextDouble() * 70;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + 20 + random.nextDouble() * 60, y + 1),
      lineOf(i.isEven ? 0xAFC3D5 : 0xF1F6FA, 1.6),
    );
  }
  // The town of the plain, small under its snow.
  for (var i = 0; i < 150; i++) {
    final x = -140 + random.nextDouble() * 500, y = 352 + random.nextDouble() * 48;
    final w = 3 + random.nextDouble() * 8;
    canvas.drawRect(
      Rect.fromLTWH(x, y, w, 3.4),
      fillOf(const [0x7F7078, 0xC79A72, 0x5F6E82, 0xA8837A][i % 4]),
    );
    canvas.drawRect(Rect.fromLTWH(x, y - 1.4, w, 1.6), fillOf(0xF6FAFD));
  }
  final road = Path()
    ..moveTo(182, 352)
    ..cubicTo(150, 368, 160, 384, 140, 400)
    ..cubicTo(110, 428, 70, 432, 90, 438)
    ..cubicTo(120, 444, 130, 446, 140, 458);
  canvas.drawPath(road, lineOf(0x5D6E82, 3.4));
  // The crag on the left, with terraces below it and the road that climbs.
  canvas.drawPath(
    polygon(const [
      (-200, 330), (-110, 356), (0, 400), (22, 404), (46, 418), (62, 422), (74, 446), //
      (86, 466), (40, 476), (-200, 500),
    ]),
    fillOf(0x4D4239),
  );
  canvas.drawPath(
    polygon(const [
      (-200, 350),
      (-100, 372),
      (-20, 404),
      (20, 412),
      (30, 436),
      (-40, 430),
      (-200, 420), //
    ]),
    fillOf(0x7A6650),
  );
  for (var i = 0; i < 34; i++) {
    final x = -140 + random.nextDouble() * 210;
    final y = 400 + x * .2 + random.nextDouble() * 60;
    canvas.drawOval(Rect.fromLTWH(x, y, 12, 4), fillOf(0xDCE7F0));
  }
  canvas.drawPath(
    polygon(const [(-200, 480), (0, 470), (92, 462), (92, 560), (-200, 600)]),
    fillOf(0xDCE7F0),
  );
  for (var i = 0; i < 6; i++) {
    canvas.drawPath(
      Path()
        ..moveTo(-120, 478 + i * 7)
        ..quadraticBezierTo(50, 498 + i * 8, 84 - i * 3, 470 + i * 4),
      lineOf(0x7C8DA0, 2.2),
    );
  }
  canvas.drawPath(
    polygon(const [
      (-200, 520), (0, 512), (92, 494), (92, 502), (40, 516), (14, 532), (0, 542), //
      (-200, 560),
    ]),
    fillOf(0x5A6472),
  );
  canvas.drawRect(const Rect.fromLTRB(16, 453, 50, 467), fillOf(0xB98455));
  canvas.drawRect(const Rect.fromLTRB(14, 450, 52, 454), fillOf(_snow));
  for (final x in const [20.0, 28.0, 38.0, 44.0]) {
    canvas.drawRect(Rect.fromLTWH(x, 458, 3, 4), fillOf(_night));
  }
  // The brown hill on the right and the gullies under the wall.
  canvas.drawPath(
    polygon(const [
      (720, 440),
      (770, 418),
      (808, 400),
      (834, 384),
      (852, 376),
      (900, 376),
      (940, 380), //
      (1000, 378), (1100, 352), (1300, 300), (1300, 480), (840, 470), (780, 456),
    ]),
    fillOf(0x6B5546),
  );
  canvas.drawPath(
    polygon(const [
      (852, 376),
      (900, 376),
      (940, 380),
      (1000, 378),
      (1100, 352),
      (1300, 300),
      (1300, 360), //
      (1100, 404), (960, 402), (900, 396),
    ]),
    fillOf(0x8C705A),
  );
  canvas.drawPath(
    polygon(const [
      (740, 422),
      (764, 432),
      (800, 446),
      (816, 452),
      (812, 456),
      (780, 450),
      (738, 430), //
    ]),
    fillOf(_snow),
  );
  canvas.drawPath(
    polygon(const [(800, 446), (840, 441), (900, 446), (868, 454), (830, 456)]),
    fillOf(_snow),
  );
  canvas.drawPath(
    polygon(const [
      (820, 480), (900, 500), (1000, 484), (1300, 470), (1300, 700), (820, 640), //
    ]),
    fillOf(0x5B4A40),
  );
  for (var i = 0; i < 26; i++) {
    final x = 836 + random.nextDouble() * 400, y = 492 + random.nextDouble() * 120;
    canvas.drawPath(
      polygon([
        (x, y), (x + 50, y - 9), (x + 96, y - 24), (x + 70, y - 6), (x + 30, y + 8), //
      ]),
      fillOf(i.isEven ? _snow : 0xB9CADA),
    );
  }
}

/// Lines of masonry, kept inside [within].
void _stone(Canvas canvas, Random random, Path within, int color, {double gap = 5}) {
  final box = within.getBounds();
  canvas.save();
  canvas.clipPath(within);
  for (var y = box.top + gap; y < box.bottom; y += gap) {
    for (var x = box.left - random.nextDouble() * 20; x < box.right;) {
      final w = 6 + random.nextDouble() * 20;
      canvas.drawLine(Offset(x, y), Offset(x + w, y), lineOf(color, .9));
      x += w + 4 + random.nextDouble() * 12;
    }
  }
  canvas.restore();
}

/// A glazed roof as laid over the halls today: dark panes with thin ribs.
void _glazed(Canvas canvas, List<(double, double)> four, int ribs, {int across = 3}) {
  final [a, b, c, d] = [for (final (x, y) in four) Offset(x, y)];
  canvas.drawPath(polygon(four), fillOf(0x33465A));
  for (var i = 1; i < ribs; i++) {
    final t = i / ribs;
    canvas.drawLine(Offset.lerp(a, b, t)!, Offset.lerp(d, c, t)!, lineOf(0x7F97AC, 1));
  }
  for (var i = 1; i < across; i++) {
    final t = i / across;
    canvas.drawLine(Offset.lerp(a, d, t)!, Offset.lerp(b, c, t)!, lineOf(0x7F97AC, 1));
  }
}

/// The far court: the tower with the pointed roof, the living quarters and their portal.
void _harem(Canvas canvas) {
  // The curved white roof behind the portal.
  canvas.drawPath(
    polygon(const [
      (312, 374), (330, 366), (380, 367), (412, 372), (420, 402), (330, 402), //
    ]),
    fillOf(_snow),
  );
  canvas.drawRect(const Rect.fromLTRB(369, 380, 398, 404), fillOf(0xC9D3DA));
  canvas.drawRect(const Rect.fromLTRB(388, 380, 398, 404), fillOf(0x9FB0BE));
  canvas.drawPath(
    polygon(const [(219, 372), (246, 380), (246, 390), (219, 380)]),
    fillOf(0x33465A),
  );
  canvas.drawPath(
    polygon(const [(245, 368), (262, 364), (314, 369), (315, 394), (250, 400)]),
    fillOf(_deep),
  );
  canvas.drawPath(
    polygon(const [(245, 368), (262, 364), (314, 369), (300, 374), (256, 373)]),
    fillOf(_snow),
  );
  canvas.drawRect(const Rect.fromLTRB(265.5, 350, 292, 367), fillOf(_gold));
  canvas.drawRect(const Rect.fromLTRB(283, 350, 292, 367), fillOf(_deep));
  canvas.drawRect(const Rect.fromLTRB(264, 349, 293, 351.5), fillOf(_shade));
  canvas.drawRect(const Rect.fromLTRB(279.5, 355, 283.5, 363), fillOf(_night));
  canvas.drawRect(const Rect.fromLTRB(265.5, 356, 268, 363), fillOf(_night));
  canvas.drawPath(
    polygon(const [(263.5, 350), (278.5, 329), (293.5, 350)]),
    fillOf(0xB5553A),
  );
  canvas.drawPath(
    polygon(const [(278.5, 329), (293.5, 350), (282, 350)]),
    fillOf(0x8C3D30),
  );

  // Its long western side, dark at the foot, with one row of windows.
  canvas.drawPath(
    polygon(const [(222, 381), (285, 410), (285, 446), (220, 440)]),
    fillOf(0xC98B47),
  );
  canvas.drawPath(
    polygon(const [(220, 412), (285, 443), (285, 450), (220, 440)]),
    fillOf(0x5A3E30),
  );
  for (var i = 0; i < 8; i++) {
    final x = 247.0 + i * 4.7, y = 405 + i * 2.2;
    canvas.drawRect(Rect.fromLTWH(x, y, 2, 7), fillOf(_night));
  }
  _glazed(canvas, const [(252, 394), (284, 384), (300, 392), (280, 409)], 6);
  canvas.drawPath(
    polygon(const [
      (284, 384),
      (312, 383),
      (330, 391),
      (328, 402),
      (286, 410),
      (280, 409),
      (300, 392), //
    ]),
    fillOf(_snow),
  );
  // The front of the living quarters.
  canvas.drawPath(
    polygon(const [
      (285, 410),
      (328, 402),
      (328, 388),
      (334, 386),
      (337, 376),
      (344, 374),
      (366, 374), //
      (368, 380), (369, 406), (386, 410), (402, 402), (424, 402), (424, 450), (285, 448),
    ]),
    fillOf(_gold),
  );
  canvas.drawPath(
    polygon(const [(285, 415), (330, 414), (330, 418), (285, 419)]),
    fillOf(_shade),
  );
  // Its portal.
  canvas.drawRect(const Rect.fromLTRB(337, 376, 368, 448), fillOf(_pale));
  canvas.drawRect(const Rect.fromLTRB(362, 376, 368, 448), fillOf(_deep));
  canvas.drawRect(const Rect.fromLTRB(342, 381, 362, 444), lineOf(_deep, 1.4));
  canvas.drawRect(const Rect.fromLTRB(341, 380, 361, 383), fillOf(_deep));
  canvas.drawRect(const Rect.fromLTRB(349, 393, 353.5, 401), fillOf(0x54677D));
  canvas.drawPath(archway(351.5, 444, 14, 34), fillOf(_deep));
  canvas.drawRect(const Rect.fromLTRB(346.5, 428, 353.5, 442), fillOf(_night));
  canvas.drawRect(const Rect.fromLTRB(382, 436, 391, 446), fillOf(0xC9D3DA));
}

/// The mosque: drum and red dome, its turrets, and the minaret banded in two colours.
void _mosque(Canvas canvas, Random random) {
  // Minaret.
  final shaft = polygon(const [(471.5, 330), (472.5, 280), (490, 280), (491, 336)]);
  canvas.drawPath(shaft, fillOf(0xF6C77C));
  canvas.save();
  canvas.clipPath(shaft);
  for (var y = 282.5; y < 336; y += 5) {
    canvas.drawRect(Rect.fromLTWH(470, y, 24, 2.4), fillOf(0x8E3F2A));
  }
  canvas.drawRect(
    const Rect.fromLTRB(484, 278, 494, 338),
    Paint()..color = const Color(0x4D3A1A20),
  );
  canvas.restore();
  final neck = polygon(const [(475.5, 272), (475.5, 257), (489, 257), (489, 272)]);
  canvas.drawPath(neck, fillOf(0xF6C77C));
  for (final y in const [258.5, 262.5, 266.5]) {
    canvas.drawRect(Rect.fromLTWH(475.5, y, 13.5, 2), fillOf(0x8E3F2A));
  }
  canvas.drawRect(
    const Rect.fromLTRB(484, 257, 489, 272),
    Paint()..color = const Color(0x4D3A1A20),
  );
  canvas.drawPath(
    polygon(const [
      (470, 271),
      (493, 271),
      (493, 278),
      (489, 283),
      (473, 283),
      (470, 278),
    ]),
    fillOf(0xE5AE62),
  );
  for (var x = 472.0; x < 492; x += 4) {
    canvas.drawRect(Rect.fromLTWH(x, 272.4, 2, 4.4), fillOf(_shade));
  }
  canvas.drawPath(
    polygon(const [(475, 257.5), (482, 236), (489.5, 257.5)]),
    fillOf(0xE9BD79),
  );
  canvas.drawPath(
    polygon(const [(482, 236), (489.5, 257.5), (484, 257.5)]),
    fillOf(_deep),
  );
  canvas.drawLine(const Offset(482, 237), const Offset(482, 231), lineOf(_night, 1.2));

  // The wing beyond, with two red-capped turrets.
  canvas.drawPath(
    polygon(const [
      (512, 384),
      (512, 366),
      (538, 364),
      (560, 366),
      (559, 401),
      (512, 401),
    ]),
    fillOf(_gold),
  );
  for (final (x, top, eave, foot) in const [
    (525.5, 344.0, 358.0, 370.0),
    (551.5, 348.0, 362.0, 382.0), //
  ]) {
    canvas.drawRect(Rect.fromLTRB(x - 7, eave, x + 7, foot), fillOf(_pale));
    canvas.drawRect(Rect.fromLTRB(x + 2, eave, x + 7, foot), fillOf(_deep));
    canvas.drawPath(
      polygon([(x - 8.5, eave), (x, top), (x + 8.5, eave)]),
      fillOf(0xB5553A),
    );
    canvas.drawPath(
      polygon([(x, top), (x + 8.5, eave), (x + 2, eave)]),
      fillOf(0x8C3D30),
    );
  }
  canvas.drawRect(const Rect.fromLTRB(522, 363, 525, 369), fillOf(_night));
  canvas.drawRect(const Rect.fromLTRB(552.5, 372, 555, 376), fillOf(_night));
  canvas.drawPath(
    polygon(const [(511, 385), (520, 380), (561, 381), (561, 385), (520, 386)]),
    fillOf(_shade),
  );

  // The body, its lit and its shaded side.
  canvas.drawPath(
    polygon(const [(399, 374), (420, 372), (420, 450), (399, 440)]),
    fillOf(_gold),
  );
  canvas.drawRect(const Rect.fromLTRB(398, 372, 420, 375.5), fillOf(_shade));
  canvas.drawPath(archway(414, 404, 11, 18, pointed: false), fillOf(0x7E97AF));
  canvas.drawPath(
    polygon(const [(418, 372), (441, 377), (441, 450), (418, 450)]),
    fillOf(_deep),
  );
  final body = polygon(const [
    (441, 377), (517, 373), (517, 384), (560, 385), (559, 410), (441, 414), //
  ]);
  canvas.drawPath(body, fillOf(0xEBB268));
  _stone(canvas, random, body, 0xCB9149);
  canvas.drawPath(archway(426, 402, 3, 18), fillOf(_night));
  canvas.drawPath(archway(436, 412, 4, 20), fillOf(_night));

  // The drum and the dome of red stone.
  canvas.drawRect(const Rect.fromLTRB(436, 354, 497, 370), fillOf(_pale));
  canvas.drawRect(const Rect.fromLTRB(481, 354, 497, 370), fillOf(0xCB9149));
  for (var x = 440.0; x < 496; x += 8.6) {
    canvas.drawLine(Offset(x, 358), Offset(x, 369), lineOf(0xCB9149, 1));
  }
  final dome = Path()
    ..moveTo(434, 357)
    ..cubicTo(430, 338, 446, 318, 466, 315)
    ..cubicTo(486, 318, 502, 338, 498, 357)
    ..close();
  canvas.drawPath(dome, fillOf(0xC2624A));
  canvas.save();
  canvas.clipPath(dome);
  canvas.drawPath(
    Path()
      ..moveTo(474, 312)
      ..cubicTo(488, 326, 490, 344, 486, 360)
      ..lineTo(504, 360)
      ..lineTo(504, 312)
      ..close(),
    fillOf(0x99443B),
  );
  for (var y = 321.0; y < 356; y += 4.6) {
    canvas.drawLine(Offset(430, y), Offset(502, y), lineOf(0xA94E3E, 1));
    for (var x = 432 + (y % 7); x < 500; x += 9) {
      if (random.nextInt(3) == 0) {
        canvas.drawRect(Rect.fromLTWH(x, y, 6, 3.6), fillOf(0xD98268));
      }
    }
  }
  canvas.restore();
  canvas.drawLine(const Offset(466, 316), const Offset(466, 307), lineOf(_night, 1.4));
  canvas.drawRect(const Rect.fromLTRB(453, 362, 456.5, 368), fillOf(_night));
  canvas.drawRect(const Rect.fromLTRB(476.5, 362, 480, 368), fillOf(_night));
  // The cornice, and the small stone turrets that stand on it.
  canvas.drawPath(
    polygon(const [
      (414, 366),
      (420, 364),
      (441, 371),
      (517, 368),
      (518, 373),
      (441, 378),
      (415, 371), //
    ]),
    fillOf(_shade),
  );
  for (final (x, top, foot) in const [
    (426.0, 346.0, 367.0),
    (445.5, 351.0, 370.0),
    (507.0, 350.0, 368.0), //
  ]) {
    canvas.drawRect(Rect.fromLTRB(x - 3.8, top + 8, x + 3.8, foot), fillOf(_gold));
    canvas.drawRect(Rect.fromLTRB(x + .8, top + 8, x + 3.8, foot), fillOf(_deep));
    canvas.drawRect(Rect.fromLTRB(x - 5.4, top + 7, x + 5.4, top + 9.6), fillOf(_pale));
    canvas.drawPath(
      Path()
        ..moveTo(x - 5, top + 7.4)
        ..cubicTo(x - 5.4, top + 1, x - 1, top + 2, x, top - 1)
        ..cubicTo(x + 1, top + 2, x + 5.4, top + 1, x + 5, top + 7.4)
        ..close(),
      fillOf(_gold),
    );
  }
}

/// The inner court: the tomb, the halls with their glazed roof, the little snowed-in annex.
void _court(Canvas canvas, Random random) {
  canvas.drawPath(
    polygon(const [
      (285, 446),
      (424, 440),
      (500, 440),
      (600, 470),
      (600, 520),
      (440, 520),
      (360, 464), //
    ]),
    fillOf(0x9A8274),
  );
  canvas.drawPath(
    polygon(const [
      (215, 442), (250, 440), (290, 446), (330, 444), (366, 462), (300, 456), //
    ]),
    fillOf(_snow),
  );
  // The arcaded wall that joins the mosque and the hall.
  final arcade = polygon(const [
    (441, 406), (482, 424), (490, 430), (490, 474), (441, 450), //
  ]);
  canvas.drawPath(arcade, fillOf(_gold));
  for (final (x, y) in const [
    (449.0, 446.0),
    (457.0, 449.0),
    (466.0, 453.0),
    (476.0, 457.0),
  ]) {
    canvas.drawPath(archway(x, y, 6.4, 24), fillOf(_deep));
    canvas.drawRect(Rect.fromLTRB(x - 1.6, y - 12, x + 1.6, y - 3), fillOf(_night));
  }
  // The tomb: an eight-sided kiosk with a pointed cap.
  canvas.drawPath(
    polygon(const [(422, 450), (421, 426), (443, 426), (442, 450)]),
    fillOf(_pale),
  );
  canvas.drawRect(const Rect.fromLTRB(435, 426, 443, 450), fillOf(_deep));
  canvas.drawPath(
    polygon(const [(419, 427), (423, 416), (432, 405), (441, 416), (445, 427)]),
    fillOf(_gold),
  );
  canvas.drawPath(
    polygon(const [(432, 405), (441, 416), (445, 427), (435, 427)]),
    fillOf(_deep),
  );
  canvas.drawPath(archway(433, 450, 5, 10), fillOf(_night));
  canvas.drawRect(const Rect.fromLTRB(403, 437, 418, 450), fillOf(_gold));
  canvas.drawPath(archway(410, 450, 5, 8), fillOf(_night));

  // The hall: glazed roof, tall arch, windows.
  canvas.drawPath(
    polygon(const [(486, 386), (512, 388), (622, 414), (618, 420), (560, 406)]),
    fillOf(_snow),
  );
  _glazed(canvas, const [(462, 401), (488, 389), (596, 412), (544, 426)], 11);
  final hall = polygon(const [
    (475, 428), (488, 426), (522, 423), (546, 430), (622, 428), (622, 500), (584, 506), //
    (490, 508), (475, 500),
  ]);
  canvas.drawPath(hall, fillOf(0xEBB268));
  _stone(canvas, random, hall, 0xCB9149);
  canvas.drawPath(
    polygon(const [(475, 428), (491, 426), (491, 500), (475, 500)]),
    fillOf(_deep),
  );
  canvas.drawPath(archway(500.5, 474, 23, 46), fillOf(_pale));
  canvas.drawPath(archway(501, 470, 17, 38), fillOf(0x8C705A));
  canvas.drawPath(archway(503, 470, 11, 32), fillOf(0xA9BBCB));
  canvas.drawRect(const Rect.fromLTRB(492, 480, 503, 500), fillOf(_night));
  canvas.drawPath(archway(541.5, 469, 13, 22), fillOf(_deep));
  canvas.drawPath(archway(542.5, 468, 9, 19), fillOf(_night));
  for (final x in const [573.0, 595.0]) {
    canvas.drawPath(archway(x, 449.5, 5.5, 14), fillOf(_night));
  }
  canvas.drawRect(const Rect.fromLTRB(566, 487, 571, 500), fillOf(0xC9D3DA));
  void gable(
    List<(double, double)> outline,
    double from,
    double to,
    double top,
    double foot,
  ) {
    canvas.drawPath(polygon(outline), fillOf(0xF1F0EA));
    canvas.save();
    canvas.clipPath(polygon(outline));
    for (var x = from; x < to; x += (to - from) / 8) {
      canvas.drawRect(
        Rect.fromLTRB(x + 1, top, x + (to - from) / 8, foot),
        fillOf(_night),
      );
    }
    canvas.restore();
  }

  gable(
    const [
      (543, 428),
      (554, 418),
      (572, 414),
      (598, 414),
      (614, 418),
      (622, 422),
      (619, 429), //
    ],
    552,
    610,
    418,
    427,
  );
  canvas.drawPath(
    polygon(const [
      (543, 428),
      (554, 418),
      (572, 414),
      (598, 414),
      (614, 418),
      (622, 422),
      (622, 419), //
      (614, 414), (598, 410), (572, 410), (552, 414), (540, 426),
    ]),
    fillOf(_snow),
  );

  // The annex between the courts.
  canvas.drawPath(
    polygon(const [(398, 470), (476, 462), (476, 506), (456, 512), (398, 480)]),
    fillOf(0xE5AE62),
  );
  for (final (x, y, w, h) in const [
    (445.0, 485.0, 5.0, 8.0), (462.0, 484.0, 7.0, 8.0), (462.0, 497.0, 7.0, 10.0), //
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), fillOf(_night));
  }
  canvas.drawPath(
    polygon(const [
      (362, 462), (385, 455), (455, 450), (472, 461), (400, 468), (380, 470), //
    ]),
    fillOf(_snow),
  );
  _glazed(canvas, const [(397, 467), (474, 460), (478, 468), (400, 477)], 8, across: 2);

  // The long glazed hall by the gate, its snow, and the gable at its end.
  canvas.drawPath(
    polygon(const [
      (622, 416),
      (640, 416),
      (740, 440),
      (840, 466),
      (838, 474),
      (700, 440),
      (625, 424), //
    ]),
    fillOf(_snow),
  );
  canvas.drawPath(
    polygon(const [(678, 470), (752, 486), (752, 496), (678, 494)]),
    fillOf(0x8A5A48),
  );
  _glazed(canvas, const [(622, 430), (650, 420), (806, 462), (754, 482)], 15, across: 4);
  canvas.drawPath(
    polygon(const [(622, 430), (754, 482), (754, 488), (640, 448)]),
    fillOf(0xC9D3DA),
  );
  gable(
    const [
      (754, 482),
      (770, 470),
      (796, 465),
      (820, 466),
      (842, 474),
      (838, 486),
      (760, 490), //
    ],
    762,
    832,
    469,
    487,
  );
  canvas.drawPath(
    polygon(const [
      (752, 482),
      (768, 468),
      (796, 462),
      (822, 463),
      (846, 472),
      (842, 477),
      (820, 468), //
      (796, 467), (770, 473), (756, 486),
    ]),
    fillOf(_snow),
  );
}

/// The outer wall round the spur: the high western side with its windows, then the turn
/// towards the gate.
void _outerWalls(Canvas canvas, Random random) {
  // The spur under the walls.
  canvas.drawPath(
    polygon(const [
      (30, 580), (60, 560), (92, 540), (110, 550), (150, 566), (400, 566), (460, 600), //
      (300, 640), (30, 620),
    ]),
    fillOf(0x5C4536),
  );
  final west = polygon(const [
    (92, 456), (112, 474), (131, 496), (136, 566), (116, 570), (100, 548), (90, 534), //
  ]);
  canvas.drawPath(west, fillOf(0xA66E44));
  _stone(canvas, random, west, 0x8A5938);
  canvas.drawPath(
    polygon(const [(94, 470), (104, 480), (102, 500), (94, 492)]),
    fillOf(_shade),
  );
  canvas.drawPath(
    polygon(const [(112, 520), (128, 530), (136, 566), (118, 560)]),
    fillOf(0x5F3E30),
  );
  canvas.drawPath(
    polygon(const [
      (92, 455), (97, 455), (131, 490), (132, 420), (130, 446), (106, 454), (131, 484), //
    ]),
    fillOf(_snow),
  );
  canvas.drawPath(polygon(const [(108, 455), (131, 451), (131, 462)]), fillOf(0x8A5A48));
  canvas.drawPath(
    polygon(const [(142, 420), (180, 418), (190, 434), (152, 430)]),
    fillOf(0x8A5A48),
  );
  canvas.drawPath(
    polygon(const [(190, 432), (220, 420), (222, 440), (188, 438)]),
    fillOf(0x8A6A58),
  );

  final high = polygon(const [
    (132, 419), (148, 428), (220, 440), (290, 451), (361, 462), (361, 525), (300, 512), //
    (250, 501), (150, 481), (132, 470),
  ]);
  canvas.drawPath(high, fillOf(0xE5A95E));
  _stone(canvas, random, high, 0xC78C47);
  canvas.save();
  canvas.clipPath(high);
  canvas.drawPath(
    polygon(const [
      (130, 416), (150, 426), (150, 484), (130, 474), //
    ]),
    fillOf(0xB87B45),
  );
  canvas.drawPath(
    polygon(const [
      (150, 427),
      (361, 461),
      (361, 482),
      (320, 478),
      (280, 462),
      (220, 462),
      (150, 440), //
    ]),
    fillOf(_pale),
  );
  canvas.drawPath(
    polygon(const [
      (300, 484), (340, 490), (361, 500), (361, 526), (316, 516), (290, 500), //
    ]),
    fillOf(0xCF8E54),
  );
  canvas.restore();
  // The rough wall below the ledge.
  final low = polygon(const [
    (132, 471), (150, 481), (250, 501), (300, 512), (361, 526), (392, 566), (370, 560), //
    (310, 556), (250, 562), (200, 570), (150, 566), (134, 558),
  ]);
  canvas.drawPath(low, fillOf(0xAD7850));
  _stone(canvas, random, low, 0x8F6041, gap: 4.4);
  for (final (x, y, w, h) in const [
    (284.0, 506.0, 26.0, 16.0), (282.0, 530.0, 16.0, 9.0), (308.0, 534.0, 18.0, 13.0), //
    (200.0, 492.0, 52.0, 10.0),
  ]) {
    canvas.drawOval(Rect.fromLTWH(x, y, w, h), fillOf(0x6A4434));
  }
  canvas.drawPath(
    polygon(const [
      (340, 530), (361, 526), (392, 566), (370, 560), (346, 556), //
    ]),
    fillOf(0x6A4434),
  );
  canvas.drawPath(
    polygon(const [
      (150, 566),
      (200, 570),
      (250, 562),
      (310, 556),
      (370, 560),
      (310, 550),
      (240, 554), //
      (190, 560), (148, 556),
    ]),
    fillOf(0x6A4434),
  );
  canvas.drawPath(
    polygon(const [
      (132, 470),
      (150, 480),
      (250, 500),
      (300, 511),
      (361, 524),
      (361, 528),
      (300, 515), //
      (250, 504), (150, 484), (132, 474),
    ]),
    fillOf(0x6A4434),
  );
  // Windows: five and two large ones above the ledge, small ones along the turn.
  for (final (x, y, w, h) in const [
    (194.0, 468.0, 7.0, 15.0), (210.0, 477.0, 5.6, 14.0), (224.0, 480.0, 5.6, 14.0), //
    (239.0, 483.0, 5.6, 14.0), (253.5, 485.0, 6.4, 14.0), (292.0, 490.0, 6.6, 17.0),
    (312.0, 494.0, 7.4, 17.0),
  ]) {
    canvas.drawRect(Rect.fromLTRB(x - 2, y - 2, x + w + 2, y + h + 2), fillOf(_pale));
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), fillOf(_night));
  }
  for (final (x, y) in const [
    (173.0, 453.0), (181.0, 454.0), (162.0, 463.0), (135.0, 449.0), (138.5, 453.0), //
    (142.0, 457.0), (145.0, 460.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y, 2.2, 6), fillOf(_night));
  }
  for (final (x, y) in const [
    (156.0, 490.0), (178.0, 496.0), (200.0, 501.0), (227.0, 505.0), (255.0, 514.0), //
    (300.0, 520.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y, 2.6, 6), fillOf(_night));
  }
  // The stretch that falls away towards the corner.
  canvas.drawPath(
    polygon(const [
      (361, 526), (392, 545), (424, 566), (430, 572), (388, 568), (372, 560), //
    ]),
    fillOf(0x3F2F2C),
  );
  final turn = polygon(const [(361, 462), (455, 517), (455, 583), (361, 526)]);
  canvas.drawPath(turn, fillOf(0xD0944F));
  _stone(canvas, random, turn, 0xB47A3E);
  canvas.save();
  canvas.clipPath(turn);
  canvas.drawPath(
    polygon(const [
      (361, 462),
      (455, 517),
      (455, 530),
      (424, 524),
      (416, 534),
      (404, 528),
      (396, 508), //
      (376, 500), (361, 482),
    ]),
    fillOf(0xE9D3AE),
  );
  canvas.restore();
  final front = polygon(const [(455, 517), (588, 501), (588, 571), (455, 583)]);
  canvas.drawPath(front, fillOf(0xEBB268));
  _stone(canvas, random, front, 0xCB9149);
  canvas.drawPath(
    polygon(const [
      (455, 517),
      (588, 501),
      (588, 509),
      (540, 520),
      (500, 520),
      (470, 532),
      (455, 530), //
    ]),
    fillOf(_pale),
  );
  canvas.drawPath(
    polygon(const [(455, 574), (588, 562), (588, 571), (455, 583)]),
    fillOf(_deep),
  );
  canvas.drawRect(const Rect.fromLTRB(567, 552, 577, 566), fillOf(0xC9D3DA));
  // Snow along the tops.
  canvas.drawPath(
    polygon(const [
      (361, 461), (374, 463), (430, 492), (456, 510), (456, 518), (420, 497), //
    ]),
    fillOf(_snow),
  );
  canvas.drawPath(
    polygon(const [(455, 517), (588, 501), (588, 498), (500, 508), (455, 512)]),
    fillOf(_snow),
  );
  // The wall beyond the gate.
  final east = polygon(const [
    (680, 498),
    (755, 493),
    (839, 485),
    (839, 548),
    (700, 557),
    (680, 562),
  ]);
  canvas.drawPath(east, fillOf(0xE5A95E));
  _stone(canvas, random, east, 0xC78C47);
  canvas.save();
  canvas.clipPath(east);
  canvas.drawPath(
    polygon(const [
      (690, 498),
      (839, 486),
      (839, 500),
      (806, 510),
      (790, 534),
      (760, 536),
      (720, 540), //
      (704, 524),
    ]),
    fillOf(_pale),
  );
  canvas.drawPath(
    polygon(const [(780, 540), (839, 534), (839, 550), (780, 554)]),
    fillOf(_deep),
  );
  canvas.restore();
  canvas.drawPath(
    polygon(const [(680, 494), (740, 489), (756, 491), (755, 495), (680, 501)]),
    fillOf(_snow),
  );
}

/// The great gate: a tall carved frame, its niche of stone honeycomb and dark door.
void _gate(Canvas canvas) {
  canvas.drawPath(
    polygon(const [(588, 466), (680, 463), (681, 561), (640, 564), (587, 569)]),
    fillOf(_pale),
  );
  canvas.drawPath(
    polygon(const [(587, 466), (595, 466), (595, 568), (586, 570)]),
    fillOf(_gold),
  );
  for (final (x0, x1, c) in const [
    (598.0, 601.0, _deep),
    (605.0, 607.0, _gold),
    (656.0, 659.0, _deep),
    (664.0, 667.0, _gold), //
    (672.0, 676.0, _deep),
  ]) {
    canvas.drawRect(Rect.fromLTRB(x0, 474, x1, 562), fillOf(c));
  }
  canvas.drawRect(const Rect.fromLTRB(596, 471, 678, 474), fillOf(_deep));
  for (final x in const [600.5, 669.5]) {
    // Trees of life in low relief, one on each side.
    canvas.drawLine(Offset(x, 556), Offset(x, 528), lineOf(_shade, 1.4));
    for (var y = 530.0; y < 550; y += 5) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 7 - (548 - y) * .16, height: 3),
        fillOf(_shade),
      );
    }
  }
  canvas.drawPath(archway(632, 562, 46, 88), fillOf(_deep));
  canvas.drawPath(archway(632, 562, 40, 82), fillOf(_gold));
  // The honeycomb: rows of little niches that widen as they come down.
  for (var row = 0; row < 7; row++) {
    final half = 2.0 + row * 2.7, y = 486 + row * 5.4;
    for (var i = 0; i <= row; i++) {
      final x = row == 0 ? 632.0 : 632 - half + 2 * half * i / row;
      canvas.drawPath(archway(x, y + 4.4, 4, 5), fillOf(i.isEven ? _shade : _deep));
      canvas.drawRect(Rect.fromLTWH(x - 2.2, y + 4.4, 4.4, 1), fillOf(_pale));
    }
  }
  canvas.drawPath(archway(624.5, 564, 25, 38, pointed: false), fillOf(_shade));
  canvas.drawPath(archway(624.5, 564, 22, 35, pointed: false), fillOf(_night));
  canvas.drawLine(
    const Offset(624.5, 531),
    const Offset(624.5, 564),
    lineOf(0x55505C, 1.2),
  );
  canvas.drawLine(const Offset(614, 546), const Offset(635, 546), lineOf(0x55505C, 1.2));
  // The cover over the gate.
  canvas.drawPath(
    polygon(const [(592, 455), (610, 461), (677, 457), (677, 464), (592, 467)]),
    fillOf(0xE4E3DC),
  );
  _glazed(canvas, const [(582, 446), (640, 444), (683, 452), (612, 461)], 8);
  canvas.drawPath(
    polygon(const [(582, 446), (606, 441), (642, 442), (640, 446), (600, 448)]),
    fillOf(_snow),
  );
}

/// Someone walking in winter clothes.
void _walker(
  Canvas canvas,
  double x,
  double y,
  double h,
  int coat,
  int scarf, {
  bool dress = false,
}) {
  canvas.drawPath(
    polygon([
      (x + h * .1, y),
      (x + h * .2, y - 1),
      (x + h * .95, y + h * .16),
      (x + h * .8, y + h * .2), //
    ]),
    fillOf(0x9FB6CC),
  );
  drawPerson(canvas, x, y, h, coat, dress: dress);
  canvas.drawRect(
    Rect.fromLTRB(x - h * .1, y - h * .81, x + h * .1, y - h * .74),
    fillOf(scarf),
  );
}

/// The snowy hill in front, the rock beside the road, and people on their way up.
void _front(Canvas canvas, Random random) {
  canvas.drawPath(
    polygon(const [
      (-200, 590),
      (40, 578),
      (130, 580),
      (160, 572),
      (230, 568),
      (300, 560),
      (370, 566), //
      (430, 574), (460, 586), (590, 576), (690, 562), (840, 552), (900, 590), (1000, 620),
      (1300, 640), (1300, 1700), (-200, 1700),
    ]),
    fillOf(0xDCE8F1),
  );
  // The road round the hill to the gate.
  canvas.drawPath(
    Path()
      ..moveTo(612, 566)
      ..lineTo(648, 562)
      ..cubicTo(660, 580, 600, 600, 520, 612)
      ..cubicTo(400, 632, 320, 650, 340, 690)
      ..cubicTo(370, 740, 520, 760, 560, 900)
      ..lineTo(320, 900)
      ..cubicTo(320, 800, 200, 760, 190, 700)
      ..cubicTo(186, 640, 330, 606, 460, 594)
      ..cubicTo(540, 588, 600, 580, 612, 566)
      ..close(),
    fillOf(0xA98F7C),
  );
  canvas.drawPath(
    Path()
      ..moveTo(618, 566)
      ..lineTo(630, 566)
      ..cubicTo(620, 586, 560, 596, 480, 606)
      ..cubicTo(330, 626, 240, 660, 260, 700)
      ..cubicTo(280, 750, 420, 780, 440, 900)
      ..lineTo(400, 900)
      ..cubicTo(390, 800, 240, 750, 226, 700)
      ..cubicTo(220, 650, 340, 614, 470, 600)
      ..cubicTo(560, 590, 610, 580, 618, 566)
      ..close(),
    fillOf(0xEAF2F8),
  );
  for (final (from, to, y) in const [
    (-200.0, 170.0, 640.0),
    (-200.0, 150.0, 690.0),
    (420.0, 640.0, 660.0),
    (600.0, 1300.0, 740.0), //
    (-200.0, 200.0, 780.0), (640.0, 1300.0, 810.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(from, y)
        ..quadraticBezierTo((from + to) / 2, y - 26, to, y + 8)
        ..quadraticBezierTo((from + to) / 2, y - 8, from, y),
      fillOf(_blue),
    );
  }
  // The rock.
  canvas.drawPath(
    polygon(const [
      (640, 640),
      (660, 604),
      (672, 584),
      (700, 568),
      (740, 558),
      (800, 552),
      (850, 556), //
      (880, 576), (906, 600), (930, 640), (960, 690), (840, 720), (700, 700), (650, 676),
    ]),
    fillOf(0x5E4A3E),
  );
  for (var i = 0; i < 44; i++) {
    final x = 664 + random.nextDouble() * 230, y = 566 + random.nextDouble() * 110;
    if (x > 830 && y < 590 || x < 690 && y < 600) continue;
    canvas.drawPath(
      polygon([
        (x, y), (x + 20, y - 11), (x + 44, y - 4), (x + 30, y + 6), (x + 8, y + 9), //
      ]),
      fillOf(const [0x7E6552, 0x4A3A32, 0x6F594A][i % 3]),
    );
  }
  canvas.drawPath(
    polygon(const [
      (668, 590),
      (700, 566),
      (740, 556),
      (800, 550),
      (850, 554),
      (884, 578),
      (850, 566), //
      (800, 562), (764, 572), (730, 568), (704, 584),
    ]),
    fillOf(_snow),
  );
  for (final (x, y, w) in const [
    (724.0, 622.0, 46.0),
    (806.0, 606.0, 40.0),
    (860.0, 640.0, 50.0),
  ]) {
    canvas.drawPath(
      polygon([(x, y), (x + w * .4, y - 9), (x + w, y - 3), (x + w * .7, y + 5)]),
      fillOf(_snow),
    );
  }
  // Dry stems through the snow.
  for (var i = 0; i < 90; i++) {
    final x = -160 + random.nextDouble() * 1400, y = 640 + random.nextDouble() * 220;
    if (x > 180 && x < 580) continue;
    if (x > 636 && x < 960 && y < 730) continue;
    final h = 8 + (y - 620) * .08;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + (i.isEven ? 4 : -4), y - h),
      lineOf(0x8C705A, 1.8),
    );
    canvas.drawCircle(Offset(x + (i.isEven ? 4 : -4), y - h), 2, fillOf(0xB37538));
  }
  // People going up, a horse with firewood, children and their sledge.
  _walker(canvas, 560, 598, 26, 0x33273A, 0xC23B3B);
  _walker(canvas, 575, 597, 24, 0x7A2F45, 0xF2C883, dress: true);
  _walker(canvas, 318, 664, 44, 0x2F4A63, 0xF2C883);
  _walker(canvas, 342, 668, 40, 0xB23A3A, 0xEAF2F8, dress: true);
  _horse(canvas, 356, 782, 1.35);
  _walker(canvas, 272, 790, 96, 0x33273A, 0xC23B3B);
  canvas.drawLine(const Offset(286, 734), const Offset(312, 726), lineOf(0x33273A, 2.6));
  canvas.drawPath(
    polygon(const [(610, 762), (668, 744), (676, 750), (618, 770)]),
    fillOf(0xB23A3A),
  );
  canvas.drawLine(const Offset(612, 774), const Offset(686, 750), lineOf(0x33273A, 2.6));
  _walker(canvas, 640, 754, 44, 0x2F7A7A, 0xF2C883);
  _walker(canvas, 584, 770, 58, 0xD08A2F, 0xB23A3A);
  canvas.drawLine(const Offset(594, 742), const Offset(612, 764), lineOf(0x33273A, 1.6));
  // Junipers heavy with snow at the lower corners.
  for (final (x, y, h) in const [
    (90.0, 860.0, 130.0),
    (146.0, 880.0, 100.0),
    (20.0, 850.0, 160.0),
    (820.0, 870.0, 150.0), //
    (880.0, 850.0, 110.0),
    (764.0, 884.0, 96.0),
    (-80.0, 850.0, 130.0),
    (1000.0, 860.0, 140.0),
  ]) {
    for (var i = 0; i < 4; i++) {
      final top = y - h + i * h * .2, w = h * (.16 + i * .08), drop = h * .34;
      canvas.drawPath(
        polygon([
          (x, top),
          (x + w, top + drop),
          (x + w * .3, top + drop * .86),
          (x, top + drop), //
          (x - w * .4, top + drop * .86), (x - w, top + drop),
        ]),
        fillOf(0x23424A),
      );
      canvas.drawPath(
        polygon([
          (x, top), (x + w * .5, top + drop * .55), (x + w * .1, top + drop * .42), //
          (x - w * .3, top + drop * .66), (x - w * .5, top + drop * .55),
        ]),
        fillOf(0xF3F8FB),
      );
    }
  }
}

/// A laden horse, [s] times its first size.
void _horse(Canvas canvas, double x, double y, double s) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s);
  final coat = fillOf(0x6B3A24);
  for (final leg in const [-22.0, -16.0, 17.0, 23.0]) {
    canvas.drawRect(Rect.fromLTRB(leg - 2.4, -28, leg + 2.4, 0), coat);
  }
  canvas
    ..drawPath(
      polygon(const [
        (-28, -44),
        (-20, -50),
        (22, -50),
        (29, -44),
        (27, -26),
        (-22, -25),
        (-27, -32), //
      ]),
      coat,
    )
    ..drawPath(
      polygon(const [
        (-18, -46),
        (-26, -70),
        (-32, -74),
        (-47, -60),
        (-45, -55),
        (-34, -58),
        (-26, -30), //
      ]),
      coat,
    )
    ..drawPath(polygon(const [(-29, -71), (-29, -80), (-24, -69)]), coat)
    ..drawPath(
      polygon(const [(-24, -70), (-20, -62), (-12, -47), (-20, -48)]),
      fillOf(0x33211C),
    )
    ..drawPath(
      polygon(const [(27, -46), (37, -40), (35, -14), (30, -18)]),
      fillOf(0x33211C),
    );
  for (var i = 0; i < 7; i++) {
    canvas.drawLine(
      Offset(-18, -50 - (i % 4) * 4),
      Offset(22 + (i % 3) * 3, -48 - (i % 4) * 4.4),
      lineOf(i.isEven ? 0x8C5A38 : 0x54382A, 4),
    );
  }
  canvas
    ..drawRect(const Rect.fromLTRB(-3, -66, 1, -26), fillOf(0xF2C883))
    ..restore();
}

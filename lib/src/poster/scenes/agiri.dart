import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Agiri: the great mountain on a spring morning, snow down to its knees and its own cloud
/// on the summit, with the red foothills, the village, and a flock in the new grass.
void agiri(Canvas canvas) {
  drawSky(canvas, 0xEFF4CF, 0xCFE8CC, 0x8FCDBC);
  drawCloud(canvas, 340, -1000, 260, const Color(0x80FFFFFF));
  drawCloud(canvas, -400, -940, 230, const Color(0x73FFFFFF));
  drawCloud(canvas, 430, -700, 190, const Color(0x80FFFFFF));
  final random = Random(5137);

  // Measured on the photograph, whose pixels are the units from here on: the slopes leave
  // the cloud at (345, 283) and (562, 277), the snow ends near 400, the village is at 575.
  canvas
    ..save()
    ..scale(1.05)
    ..translate(-470, -600);
  _clouds(canvas);
  _mountain(canvas, random);
  _cap(canvas);
  _backHills(canvas, random);
  _redHills(canvas, random);
  _village(canvas, random);
  _pasture(canvas, random);
  canvas.restore();
}

const _snow = 0xFFFDF2, _blue = 0xA9C6D6, _deep = 0x6D8CA6, _rock = 0x7590A6;

/// A closed outline that bends softly through [points].
Path _smooth(List<(double, double)> points) {
  (double, double) mid(int i) {
    final (ax, ay) = points[i % points.length];
    final (bx, by) = points[(i + 1) % points.length];
    return ((ax + bx) / 2, (ay + by) / 2);
  }

  final (sx, sy) = mid(0);
  final path = Path()..moveTo(sx, sy);
  for (var i = 1; i <= points.length; i++) {
    final (x, y) = points[i % points.length];
    final (mx, my) = mid(i);
    path.quadraticBezierTo(x, y, mx, my);
  }
  return path..close();
}

/// The long flat clouds of the photograph, behind the mountain.
void _clouds(Canvas canvas) {
  canvas
    ..drawPath(
      _smooth(const [
        (-60, 218),
        (0, 210),
        (60, 204),
        (120, 194),
        (165, 190),
        (204, 194),
        (150, 203), //
        (60, 212), (0, 219),
      ]),
      fillOf(0xF2F6E4),
    )
    ..drawPath(
      _smooth(const [
        (690, 228),
        (735, 206),
        (770, 190),
        (810, 200),
        (850, 184),
        (900, 186),
        (960, 176), //
        (1100, 180), (1100, 226), (900, 232), (780, 228),
      ]),
      fillOf(0xDDEBD9),
    )
    ..drawPath(
      _smooth(const [
        (-200, 336),
        (-60, 322),
        (20, 326),
        (70, 316),
        (110, 312),
        (150, 330),
        (120, 340), //
        (-60, 346),
      ]),
      fillOf(0xC4E2D2),
    )
    ..drawPath(
      _smooth(const [
        (176, 334),
        (204, 318),
        (232, 304),
        (256, 318),
        (262, 332),
        (220, 340),
      ]),
      fillOf(0xD9ECDC),
    )
    ..drawPath(
      _smooth(const [
        (16, 319),
        (40, 310),
        (62, 306),
        (84, 310),
        (96, 320),
        (64, 326),
        (40, 320),
      ]),
      fillOf(0x6FAFA8),
    )
    ..drawPath(
      _smooth(const [(655, 300), (680, 294), (690, 288), (706, 294), (700, 300)]),
      fillOf(0xC4E2D2),
    )
    ..drawPath(
      _smooth(const [(790, 297), (806, 291), (822, 296), (806, 298)]),
      fillOf(0xC4E2D2),
    );
}

/// The snow cone with the gullies that run down it, and the bare blue rock below.
void _mountain(Canvas canvas, Random random) {
  final body = polygon(const [
    (-300, 392), (-200, 384), (-100, 376), (0, 368), (46, 370), (64, 364), (84, 363), //
    (102, 363), (113, 371), (128, 368), (146, 361), (160, 358), (188, 357), (204, 350),
    (230, 343), (252, 332), (284, 318), (312, 301), (345, 283), (390, 262), (470, 244),
    (530, 262), (562, 277), (584, 285), (602, 298), (620, 309), (636, 314), (642, 313),
    (656, 324), (676, 334), (704, 345), (730, 351), (764, 354), (800, 354), (826, 361),
    (852, 367), (878, 369), (900, 378), (926, 384), (950, 392), (980, 404), (1060, 424),
    (1240, 440), (1240, 520), (-300, 520),
  ]);
  canvas
    ..drawPath(body, fillOf(_snow))
    ..save()
    ..clipPath(body);

  // The upper cone lies in the shadow of the cloud, and all the right side is turned away.
  canvas
    ..drawPath(
      polygon(const [
        (330, 283),
        (470, 200),
        (600, 270),
        (680, 336),
        (730, 352),
        (772, 356),
        (738, 366), //
        (690, 352),
        (640, 352),
        (598, 344),
        (560, 334),
        (526, 326),
        (500, 326),
        (478, 318),
        (462, 322),
        (430, 320),
        (404, 321),
        (380, 312),
        (352, 308),
        (326, 306),
        (300, 311),
      ]),
      fillOf(0xD3E4E6),
    )
    ..drawPath(
      polygon(const [
        (560, 272),
        (606, 298),
        (644, 312),
        (690, 338),
        (736, 352),
        (700, 351),
        (650, 344), //
        (612, 326), (584, 306),
      ]),
      fillOf(_blue),
    );

  // Bare rock from the edge of the snow downwards, the edge as ragged as it is there.
  final edge = <(double, double)>[(-300, 420), (100, 420), (108, 408)];
  for (var x = 112.0; x < 800; x += 5 + random.nextDouble() * 6) {
    final sag = x < 250 ? (250 - x) * .05 : (x > 700 ? (x - 700) * .14 : 0.0);
    edge.add((x, 397 + sag + (random.nextDouble() - .5) * 13));
  }
  canvas.drawPath(polygon([...edge, (820, 425), (820, 520), (-300, 520)]), fillOf(_rock));

  // Snow lies in the hollows below the edge, and rock breaks through above it.
  void fall(double x, double y, double length, double width, int color) {
    final dx = x - 466, dy = max(24.0, y - 196) * (1.1 + (y - 280) * .003);
    final d = sqrt(dx * dx + dy * dy);
    final ux = dx / d, uy = dy / d;
    final bend = (random.nextDouble() - .5) * length * .3;
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(
          x + ux * length * .5 - uy * (bend + width),
          y + uy * length * .5 + ux * (bend + width),
          x + ux * length,
          y + uy * length,
        )
        ..quadraticBezierTo(
          x + ux * length * .5 - uy * (bend - width),
          y + uy * length * .5 + ux * (bend - width),
          x,
          y,
        ),
      fillOf(color),
    );
  }

  for (var i = 0; i < 70; i++) {
    fall(
      140 + random.nextDouble() * 640,
      396 + random.nextDouble() * 16,
      8 + random.nextDouble() * 14,
      1.6,
      0xE9F2EE,
    );
  }
  for (var i = 0; i < 90; i++) {
    final x = 110 + random.nextDouble() * 660, y = 408 + random.nextDouble() * 40;
    fall(x, y, 10 + random.nextDouble() * 24, 1.6, i.isEven ? 0x5C7892 : 0x8CA5B6);
  }
  for (var i = 0; i < 150; i++) {
    final x = 190 + random.nextDouble() * 560, y = 330 + random.nextDouble() * 62;
    fall(
      x,
      y,
      9 + random.nextDouble() * 24,
      1 + random.nextDouble() * 1.8,
      i % 3 == 0 ? _deep : _blue,
    );
  }
  for (var i = 0; i < 120; i++) {
    final x = 360 + random.nextDouble() * 260, y = 276 + random.nextDouble() * 50;
    fall(x, y, 10 + random.nextDouble() * 22, .9, i % 3 == 0 ? _deep : 0xB4CDD8);
  }
  // The gullies large enough to be known one by one.
  for (final (x, y, length, width, tone) in const [
    (448.0, 276.0, 34.0, 2.4, _deep),
    (404.0, 306.0, 20.0, 2.6, _deep),
    (368.0, 303.0, 16.0, 3.0, _deep), //
    (356.0, 288.0, 14.0, 2.0, _deep),
    (500.0, 280.0, 30.0, 4.0, _deep),
    (520.0, 300.0, 34.0, 4.0, _deep),
    (552.0, 296.0, 38.0, 3.0, _deep),
    (572.0, 284.0, 40.0, 3.0, _deep),
    (478.0, 306.0, 30.0, 2.6, _deep),
    (378.0, 330.0, 30.0, 4.0, _blue),
    (384.0, 348.0, 40.0, 5.0, _deep),
    (404.0, 374.0, 24.0, 4.0, _deep),
    (456.0, 362.0, 38.0, 4.0, _blue),
    (474.0, 322.0, 40.0, 3.4, _blue),
    (530.0, 336.0, 50.0, 4.4, _deep),
    (552.0, 352.0, 46.0, 4.4, _deep),
    (602.0, 372.0, 36.0, 4.0, _deep),
    (616.0, 392.0, 26.0, 4.0, 0x4F6B86),
    (640.0, 340.0, 50.0, 3.0, _blue),
    (690.0, 362.0, 44.0, 3.6, _deep),
    (346.0, 362.0, 24.0, 3.4, _deep),
    (276.0, 334.0, 26.0, 2.0, _blue),
    (240.0, 350.0, 30.0, 2.0, _blue),
    (420.0, 350.0, 18.0, 5.0, _deep),
  ]) {
    fall(x, y, length, width, tone);
  }
  // The dark crag on the left of the cone, its spine lit.
  canvas
    ..drawPath(
      polygon(const [
        (312, 370),
        (322, 368),
        (330, 376),
        (338, 386),
        (330, 396),
        (318, 400),
        (306, 396), //
        (310, 384),
      ]),
      fillOf(_deep),
    )
    ..drawPath(
      polygon(const [
        (522, 380),
        (534, 374),
        (548, 382),
        (566, 398),
        (548, 402),
        (530, 398),
        (516, 402), //
      ]),
      fillOf(_deep),
    )
    ..drawPath(
      polygon(const [(534, 374), (540, 384), (556, 398), (546, 398), (532, 386)]),
      fillOf(0xE9F2EE),
    );

  // The low cones on the shoulders, left and right.
  for (final (x, y, w) in const [
    (70.0, 366.0, 34.0),
    (138.0, 366.0, 30.0),
    (156.0, 362.0, 22.0),
    (128.0, 376.0, 14.0), //
    (150.0, 390.0, 9.0), (120.0, 392.0, 14.0), (190.0, 358.0, 16.0),
  ]) {
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(x + i * w / 6, y + sin(i * 2.3) * 2 - i * .5),
        1.2 + random.nextDouble(),
        fillOf(_deep),
      );
    }
  }
  canvas
    ..drawPath(
      _smooth(const [
        (742, 366),
        (772, 356),
        (800, 355),
        (836, 364),
        (870, 384),
        (820, 392),
        (776, 382),
      ]),
      fillOf(0xF1F5EC),
    )
    ..drawPath(
      polygon(const [
        (812, 358),
        (852, 367),
        (878, 370),
        (904, 380),
        (952, 394),
        (930, 396),
        (884, 386), //
        (862, 392), (842, 380),
      ]),
      fillOf(_blue),
    );
  for (var i = 0; i < 70; i++) {
    final x = 740 + random.nextDouble() * 230,
        y = 384 + random.nextDouble() * 24 + (x - 740) * .03;
    canvas.drawOval(
      Rect.fromLTWH(x, y, 4 + random.nextDouble() * 9, 1.6 + random.nextDouble() * 1.6),
      fillOf(i % 3 == 0 ? _deep : _blue),
    );
  }
  for (var i = 0; i < 60; i++) {
    final x = -260 + random.nextDouble() * 440, y = 380 + random.nextDouble() * 34;
    canvas.drawOval(
      Rect.fromLTWH(x, y, 6 + random.nextDouble() * 14, 1.2 + random.nextDouble()),
      fillOf(_blue),
    );
  }
  canvas.restore();
}

/// The cloud that hides the summit, streaming away to the left.
void _cap(Canvas canvas) {
  canvas
    ..drawPath(
      _smooth(const [
        (-300, 270),
        (-100, 264),
        (80, 266),
        (240, 264),
        (330, 262),
        (240, 284),
        (130, 292), //
        (0, 296), (-160, 292),
      ]),
      fillOf(0x9CCFC4),
    )
    ..drawPath(
      _smooth(const [
        (-320, 228),
        (-120, 222),
        (0, 218),
        (70, 215),
        (112, 219),
        (150, 205),
        (205, 199), //
        (252, 206),
        (300, 216),
        (350, 214),
        (410, 218),
        (470, 221),
        (525, 226),
        (560, 236),
        (606, 243),
        (652, 252),
        (622, 260),
        (612, 268),
        (650, 283),
        (622, 290),
        (590, 286),
        (560, 284),
        (520, 279),
        (480, 283),
        (440, 281),
        (400, 285),
        (350, 286),
        (318, 285),
        (290, 292), (272, 286), (286, 276), (306, 271), (240, 273), (120, 277), (0, 277),
        (-160, 282), (-320, 276),
      ]),
      fillOf(0xF9FBEF),
    )
    ..drawPath(
      _smooth(const [
        (470, 262),
        (540, 254),
        (600, 250),
        (654, 252),
        (622, 260),
        (610, 267),
        (560, 268), //
        (510, 266),
      ]),
      fillOf(0xCFE3DB),
    )
    ..drawPath(
      _smooth(const [
        (400, 274),
        (470, 268),
        (540, 271),
        (600, 270),
        (652, 283),
        (622, 291),
        (590, 286), //
        (560, 284), (520, 279), (480, 283), (440, 281),
      ]),
      fillOf(0xBBD7D2),
    )
    ..drawPath(
      _smooth(const [
        (-320, 262),
        (-100, 258),
        (100, 260),
        (260, 258),
        (380, 262),
        (300, 270),
        (120, 276), //
        (-100, 278), (-320, 276),
      ]),
      fillOf(0xDCEBDD),
    )
    ..drawPath(
      _smooth(const [
        (380, 232),
        (440, 226),
        (510, 231),
        (566, 240),
        (500, 239),
        (430, 236),
      ]),
      fillOf(0xFFFFFF),
    );
}

/// Spurs inside [hill]; [tones] go in pairs, the lit side and then the shaded one.
void _ribs(
  Canvas canvas,
  Random random,
  Path hill,
  int count,
  List<int> tones, {
  double size = 26,
  double wide = 1,
}) {
  final area = hill.getBounds();
  canvas
    ..save()
    ..clipPath(hill);
  for (var i = 0; i < count; i++) {
    // From the top down, so that nearer spurs cover the feet of those behind.
    final y = area.top - 6 + area.height * i / count;
    final x = area.left + random.nextDouble() * area.width;
    final h = size * (.5 + random.nextDouble() * .8),
        lean = (random.nextDouble() - .35) * h;
    final w = h * wide * (.3 + random.nextDouble() * .25);
    final crest = [
      (x, y),
      (x + lean * .3 + h * .05, y + h * .3),
      (x + lean * .55 - h * .05, y + h * .62), //
      (x + lean, y + h),
    ];
    final pair = (i % (tones.length ~/ 2)) * 2;
    canvas
      ..drawPath(
        polygon([...crest, (x + lean - w, y + h * .96), (x - w * .5, y + h * .5)]),
        fillOf(tones[pair]),
      )
      ..drawPath(
        polygon([...crest, (x + lean + w * .8, y + h * .9), (x + w * .5, y + h * .4)]),
        fillOf(tones[pair + 1]),
      );
  }
  canvas.restore();
}

/// The dark ridge under the snow and the olive hills before it.
void _backHills(Canvas canvas, Random random) {
  final ridge = polygon(const [
    (-300, 420),
    (100, 414),
    (128, 424),
    (148, 418),
    (168, 413),
    (186, 411),
    (198, 418), //
    (214, 426), (222, 423), (232, 426), (252, 430), (276, 427), (284, 432), (296, 438),
    (320, 435), (350, 434), (380, 426), (400, 419), (414, 418), (440, 421), (462, 432),
    (474, 432), (492, 438), (512, 444), (544, 444), (570, 439), (592, 435), (616, 440),
    (664, 443), (700, 437), (734, 430), (760, 419), (782, 412), (794, 406), (820, 414),
    (846, 415), (872, 407), (904, 405), (940, 401), (956, 396), (1000, 402), (1080, 412),
    (1240, 408), (1240, 600), (-300, 600),
  ]);
  canvas.drawPath(ridge, fillOf(0x3F5A50));
  final hills = polygon(const [
    (120, 440), (160, 428), (190, 420), (230, 440), (270, 446), (300, 450), (350, 450), //
    (398, 446), (420, 444), (448, 444), (460, 436), (474, 432), (498, 446), (526, 458),
    (556, 456), (576, 448), (591, 437), (610, 448), (640, 460), (654, 454), (662, 446),
    (670, 448), (684, 456), (712, 444), (742, 434), (744, 442), (800, 456), (850, 448),
    (866, 436), (884, 428), (900, 434), (924, 446), (960, 454), (1040, 440), (1120, 452),
    (1240, 444), (1240, 620), (120, 620),
  ]);
  canvas.drawPath(hills, fillOf(0x79874F));
  _ribs(
    canvas,
    random,
    hills,
    210,
    const [0x87954F, 0x6D7D4A, 0x818F52, 0x70814B, 0x909C5B, 0x66774A],
    size: 30,
    wide: 1.9,
  );
  // Valleys in shadow, as they fall between the hills.
  for (final dark in const [
    [
      (150.0, 424.0),
      (196.0, 440.0),
      (230.0, 462.0),
      (262.0, 474.0),
      (300.0, 490.0),
      (300.0, 506.0),
      (270.0, 520.0),
      (240.0, 490.0),
      (190.0, 452.0),
    ],
    [
      (498.0, 446.0),
      (540.0, 458.0),
      (580.0, 476.0),
      (612.0, 496.0),
      (580.0, 490.0),
      (540.0, 468.0),
    ],
    [
      (700.0, 472.0),
      (736.0, 478.0),
      (752.0, 472.0),
      (760.0, 490.0),
      (776.0, 497.0),
      (744.0, 494.0),
    ],
    [(650.0, 480.0), (680.0, 490.0), (704.0, 500.0), (668.0, 498.0)],
    [(856.0, 470.0), (880.0, 484.0), (900.0, 494.0), (870.0, 500.0), (846.0, 490.0)],
  ]) {
    canvas.drawPath(polygon(dark), fillOf(0x435A46));
  }
  // The crags on their tops.
  for (final (x, y, s) in const [
    (664.0, 446.0, 1.0), (884.0, 432.0, 1.5), (474.0, 436.0, 1.0), (186.0, 420.0, 1.3), //
    (268.0, 432.0, 1.0), (734.0, 446.0, .9), (910.0, 466.0, 1.2),
  ]) {
    canvas
      ..drawPath(
        polygon([
          (x - 12 * s, y + 14 * s),
          (x - 6 * s, y + 2 * s),
          (x - 2 * s, y + 4 * s),
          (x, y - 2 * s), //
          (x + 5 * s, y + 3 * s), (x + 12 * s, y + 15 * s), (x, y + 10 * s),
        ]),
        fillOf(0x4C5E49),
      )
      ..drawPath(
        polygon([
          (x - 10 * s, y + 12 * s),
          (x - 5 * s, y + 3 * s),
          (x - 1 * s, y + 6 * s),
          (x - 4 * s, y + 13 * s), //
        ]),
        fillOf(0xA9AF72),
      );
  }
}

/// The red rock on the left and the red hills in the middle.
void _redHills(Canvas canvas, Random random) {
  const lit = 0xD98A5C, red = 0xB9643F, dim = 0x7A4139;
  final slope = polygon(const [
    (-300, 440), (-180, 420), (-80, 424), (0, 409), (22, 401), (50, 399), (70, 400), //
    (100, 407), (114, 418), (132, 430), (166, 446), (190, 456), (212, 462), (214, 470),
    (244, 474), (258, 486), (264, 496), (272, 516), (290, 530), (240, 560), (-300, 570),
  ]);
  canvas.drawPath(slope, fillOf(red));
  _ribs(canvas, random, slope, 290, const [
    lit,
    0xA4553A,
    0xCB7549,
    0x9A4E38,
    0xE0A071,
    dim,
  ], size: 24);
  for (final dark in const [
    [
      (38.0, 402.0),
      (56.0, 400.0),
      (90.0, 424.0),
      (112.0, 446.0),
      (134.0, 466.0),
      (160.0, 480.0),
      (176.0, 500.0),
      (166.0, 520.0),
      (150.0, 508.0),
      (130.0, 480.0),
      (96.0, 450.0),
      (66.0, 428.0),
    ],
    [(6.0, 428.0), (24.0, 440.0), (30.0, 456.0), (18.0, 452.0)],
    [(44.0, 462.0), (60.0, 472.0), (74.0, 498.0), (60.0, 494.0)],
    [(170.0, 462.0), (190.0, 476.0), (196.0, 484.0), (182.0, 482.0)],
    [(-60.0, 440.0), (-30.0, 470.0), (-8.0, 520.0), (-40.0, 506.0)],
    [(-180.0, 430.0), (-140.0, 470.0), (-120.0, 520.0), (-160.0, 500.0)],
  ]) {
    canvas.drawPath(polygon(dark), fillOf(0x54353A));
  }
  final middle = polygon(const [
    (180, 566), (240, 546), (270, 530), (300, 512), (330, 504), (356, 498), (380, 486), //
    (404, 472), (426, 469), (448, 470), (482, 478), (500, 484), (524, 494), (546, 502),
    (566, 499), (580, 498), (598, 500), (614, 510), (640, 516), (656, 528), (676, 526),
    (690, 536), (700, 548), (620, 562), (420, 572),
  ]);
  canvas.drawPath(middle, fillOf(0xC4724C));
  _ribs(canvas, random, middle, 170, const [
    0xD88C62,
    0xA85B41,
    0xCF7F57,
    0xB26346,
    0xE0A077,
    0x8E4B3D,
  ], size: 24);
  for (final dark in const [
    [(396.0, 500.0), (414.0, 508.0), (428.0, 522.0), (426.0, 540.0), (418.0, 522.0)],
    [(596.0, 500.0), (618.0, 514.0), (640.0, 524.0), (632.0, 536.0), (612.0, 524.0)],
    [(500.0, 500.0), (530.0, 516.0), (552.0, 532.0), (540.0, 540.0), (518.0, 524.0)],
    [(452.0, 520.0), (466.0, 534.0), (462.0, 544.0)],
  ]) {
    canvas.drawPath(polygon(dark), fillOf(0x6E3C38));
  }
  for (final small in const [
    [(686.0, 526.0), (702.0, 522.0), (716.0, 526.0), (724.0, 534.0), (700.0, 534.0)],
    [
      (852.0, 532.0),
      (862.0, 526.0),
      (880.0, 534.0),
      (908.0, 546.0),
      (932.0, 538.0),
      (962.0, 552.0),
      (1010.0, 548.0),
      (1040.0, 560.0),
      (900.0, 556.0),
    ],
    [(896.0, 560.0), (912.0, 553.0), (930.0, 562.0)],
  ]) {
    canvas.drawPath(polygon(small), fillOf(0xCF8258));
  }
}

/// The valley floor with its bright fields, and the village scattered over it.
void _village(Canvas canvas, Random random) {
  canvas
    ..drawPath(
      Path()
        ..moveTo(-300, 556)
        ..cubicTo(-100, 552, 60, 552, 200, 562)
        ..cubicTo(380, 572, 560, 562, 700, 546)
        ..cubicTo(820, 534, 940, 566, 1240, 556)
        ..lineTo(1240, 720)
        ..lineTo(-300, 720)
        ..close(),
      fillOf(0x7F9A55),
    )
    // The brown hill at the left edge, and the dark one behind the last houses.
    ..drawPath(
      polygon(const [
        (-300, 552),
        (-60, 548),
        (20, 552),
        (60, 558),
        (96, 570),
        (150, 582),
        (100, 594), //
        (0, 600), (-300, 604),
      ]),
      fillOf(0x7B5548),
    )
    ..drawPath(
      _smooth(const [
        (96, 602),
        (150, 588),
        (176, 574),
        (164, 584),
        (140, 596),
        (60, 612),
        (-40, 616),
      ]),
      fillOf(0xD8C692),
    );
  for (final (field, tone) in const [
    (
      [(690.0, 552.0), (750.0, 546.0), (820.0, 545.0), (800.0, 552.0), (720.0, 558.0)],
      0xA9C64F,
    ), //
    ([(620.0, 574.0), (650.0, 569.0), (664.0, 572.0), (640.0, 578.0)], 0xA9C64F),
    (
      [(380.0, 600.0), (480.0, 590.0), (520.0, 592.0), (470.0, 604.0), (380.0, 610.0)],
      0x9DBE48,
    ),
    ([(478.0, 604.0), (492.0, 600.0), (496.0, 612.0), (470.0, 618.0)], 0xB9CF52),
    ([(488.0, 602.0), (512.0, 598.0), (518.0, 612.0), (496.0, 614.0)], 0x4F8343),
    ([(550.0, 616.0), (572.0, 606.0), (590.0, 612.0), (580.0, 618.0)], 0xB9CF52),
    ([(620.0, 604.0), (740.0, 603.0), (740.0, 610.0), (600.0, 614.0)], 0x9DBE48),
    ([(260.0, 630.0), (380.0, 610.0), (450.0, 620.0), (360.0, 632.0)], 0x9DBE48),
    ([(440.0, 632.0), (500.0, 626.0), (546.0, 630.0), (490.0, 640.0)], 0x4F8343),
    ([(-160.0, 620.0), (40.0, 612.0), (120.0, 616.0), (-40.0, 630.0)], 0x9DBE48),
    ([(960.0, 580.0), (1100.0, 572.0), (1160.0, 580.0), (1000.0, 592.0)], 0xA9C64F),
  ]) {
    canvas.drawPath(polygon(field), fillOf(tone));
  }
  canvas
    ..drawPath(
      _smooth(const [
        (740, 598),
        (770, 584),
        (800, 576),
        (830, 584),
        (870, 600),
        (800, 608),
      ]),
      fillOf(0x587A4A),
    )
    ..drawPath(
      _smooth(const [
        (374, 622),
        (396, 612),
        (424, 607),
        (448, 614),
        (466, 622),
        (420, 625),
      ]),
      fillOf(0xD08A5E),
    );
  // Houses, thick in the middle and thinning out to both sides.
  for (var i = 0; i < 150; i++) {
    final x = 380 + (random.nextDouble() + random.nextDouble()) * 230;
    final slant = (x - 480) * -.045;
    final y = 584 + slant + (random.nextDouble() - .5) * 26;
    if (x > 756 && x < 850 && y > 572) continue;
    final w = 3 + random.nextDouble() * 4.5, h = 2.4 + random.nextDouble() * 1.6;
    canvas
      ..drawRect(Rect.fromLTWH(x, y, w, h), fillOf(i % 4 == 0 ? 0xE9DDBE : 0xFFFBEA))
      ..drawRect(Rect.fromLTWH(x + w * .7, y, w * .4, h), fillOf(0x6F6A56));
  }
  // The poplars of the village.
  for (final (x, y, n) in const [
    (560.0, 581.0, 5),
    (582.0, 581.0, 4),
    (826.0, 560.0, 6),
    (848.0, 578.0, 7),
  ]) {
    for (var i = 0; i < n; i++) {
      canvas.drawOval(
        Rect.fromLTWH(x + i * 3.4, y - 9 - (i % 3) * 2, 3, 11 + (i % 3) * 2.0),
        fillOf(i.isEven ? 0x3F6A3F : 0x5F8A48),
      );
    }
  }
}

/// One sheep, [s] times its first size, facing left unless [right].
void _sheep(
  Canvas canvas,
  double x,
  double y,
  double s, {
  bool right = false,
  bool grazes = false,
  int wool = 0xFFF8E6,
}) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(right ? -s : s, s);
  for (final leg in const [-6.0, -3.0, 4.0, 7.0]) {
    canvas.drawRect(Rect.fromLTWH(leg, -7, 1.7, 7), fillOf(0x3B332C));
  }
  final shade = Color.lerp(Color(0xFF000000 | wool), const Color(0xFF6D7F72), .3)!;
  canvas
    ..drawPath(
      _smooth(const [
        (-9, -8),
        (-9.5, -15),
        (-3, -17.6),
        (5, -17),
        (11, -14.6),
        (11.4, -7),
        (4, -4.4),
        (-5, -4.6),
      ]),
      Paint()..color = shade,
    )
    ..drawPath(
      _smooth(const [
        (-9, -9),
        (-9.5, -15),
        (-3, -17.6),
        (5, -17),
        (11, -14.6),
        (9.4, -10),
        (2, -8),
        (-5, -7.4),
      ]),
      fillOf(wool),
    );
  final head = grazes ? const Offset(-11.6, -4.6) : const Offset(-12, -15.6);
  canvas
    ..drawOval(Rect.fromCenter(center: head, width: 6.6, height: 5), fillOf(0x3B332C))
    ..drawLine(
      head + const Offset(2, -1.4),
      head + const Offset(4.6, .4),
      lineOf(0x3B332C, 1.6),
    )
    ..restore();
}

/// The new grass nearest to us, with the flock, the shepherd in his felt coat and the dog.
void _pasture(Canvas canvas, Random random) {
  canvas
    ..drawPath(
      Path()
        ..moveTo(-300, 634)
        ..cubicTo(-60, 622, 160, 648, 420, 642)
        ..cubicTo(640, 636, 860, 614, 1240, 628)
        ..lineTo(1240, 1500)
        ..lineTo(-300, 1500)
        ..close(),
      fillOf(0x8DBB55),
    )
    ..drawPath(
      Path()
        ..moveTo(-300, 690)
        ..cubicTo(0, 704, 260, 680, 520, 696)
        ..cubicTo(760, 710, 960, 676, 1240, 692)
        ..lineTo(1240, 1500)
        ..lineTo(-300, 1500)
        ..close(),
      fillOf(0x74A748),
    )
    ..drawPath(
      Path()
        ..moveTo(-300, 762)
        ..cubicTo(60, 744, 330, 772, 600, 760)
        ..cubicTo(820, 750, 1000, 772, 1240, 756)
        ..lineTo(1240, 1500)
        ..lineTo(-300, 1500)
        ..close(),
      fillOf(0x558C40),
    );
  for (var i = 0; i < 260; i++) {
    final x = -200 + random.nextDouble() * 1340, y = 646 + random.nextDouble() * 200;
    canvas.drawPath(
      polygon([(x, y), (x + 1.6, y - 4 - (y - 640) * .03), (x + 3, y)]),
      fillOf(const [0xB3D46A, 0x4C8040, 0x9CC65C][i % 3]),
    );
  }
  for (final (x, y, s, right, grazes, dark) in const [
    (120.0, 676.0, 1.2, false, true, false),
    (158.0, 668.0, 1.1, false, false, false),
    (196.0, 680.0, 1.3, true, true, false), //
    (232.0, 670.0, 1.2, false, true, true),
    (268.0, 682.0, 1.4, false, false, false),
    (306.0, 672.0, 1.2, true, true, false),
    (340.0, 686.0, 1.5, false, true, false),
    (178.0, 702.0, 1.6, false, true, false),
    (236.0, 708.0, 1.7, true, false, false),
    (298.0, 712.0, 1.7, false, true, false),
    (356.0, 716.0, 1.8, false, false, true),
    (412.0, 700.0, 1.6, true, true, false),
    (392.0, 676.0, 1.2, false, true, false),
    (440.0, 684.0, 1.3, false, false, false),
    (262.0, 718.0, 1.0, false, false, false),
    (88.0, 700.0, 1.5, true, true, false),
    (30.0, 688.0, 1.4, false, true, false),
    (-30.0, 700.0, 1.5, false, true, false),
  ]) {
    _sheep(
      canvas,
      x,
      y,
      s,
      right: right,
      grazes: grazes,
      wool: dark ? 0x5E4A3C : 0xFFF8E6,
    );
  }
  _shepherd(canvas, 676, 728);
  // The dog sits and watches the flock.
  canvas
    ..drawPath(
      polygon(const [
        (604, 728),
        (603, 712),
        (599, 706),
        (592, 705),
        (591, 701),
        (598, 696),
        (601, 691), //
        (605, 695),
        (608, 698),
        (613, 710),
        (620, 720),
        (622, 727),
        (630, 724),
        (630, 728),
      ]),
      fillOf(0xE8CF9E),
    )
    ..drawPath(
      polygon(const [
        (591, 701),
        (598, 696),
        (601, 691),
        (603, 699),
        (598, 706),
        (592, 705),
      ]),
      fillOf(0x3B332C),
    );
  // Cow parsley and wild tulips.
  for (var i = 0; i < 130; i++) {
    final left = i.isEven;
    final x = left ? -40 + random.nextDouble() * 300 : 690 + random.nextDouble() * 320;
    final y = 738 + random.nextDouble() * 110;
    canvas.drawCircle(Offset(x, y), 1.8 + random.nextDouble() * 1.4, fillOf(0xFFFBEA));
  }
  for (final (x, y, h) in const [
    (74.0, 772.0, 26.0),
    (98.0, 790.0, 30.0),
    (52.0, 800.0, 28.0),
    (140.0, 806.0, 30.0), //
    (806.0, 774.0, 26.0),
    (838.0, 792.0, 30.0),
    (872.0, 778.0, 28.0),
    (780.0, 806.0, 30.0),
    (470.0, 812.0, 28.0), (520.0, 826.0, 30.0), (906.0, 804.0, 30.0), (20.0, 780.0, 26.0),
  ]) {
    final top = y - h;
    canvas
      ..drawLine(Offset(x, y), Offset(x + 2, top), lineOf(0x2F6636, 1.8))
      ..drawPath(
        polygon([
          (x, y),
          (x - 9, y - h * .6),
          (x - 1, y - h * .3),
          (x + 8, y - h * .66),
          (x + 2, y),
        ]),
        fillOf(0x3B773C),
      )
      ..drawPath(
        polygon([
          (x - 3, top + 2), (x - 4.4, top - 8), (x - .6, top - 5), (x + 2, top - 10), //
          (x + 4.6, top - 5), (x + 8.4, top - 8), (x + 7, top + 2), (x + 2, top + 4),
        ]),
        fillOf(0xD6402F),
      );
  }
}

/// The shepherd, wide-shouldered in a stiff felt coat, leaning on his staff.
void _shepherd(Canvas canvas, double x, double y) {
  canvas
    ..drawRect(Rect.fromLTWH(x - 7, y - 10, 5, 10), fillOf(0x33413C))
    ..drawRect(Rect.fromLTWH(x + 2, y - 10, 5, 10), fillOf(0x33413C))
    ..drawPath(
      polygon([
        (x - 17, y - 53),
        (x - 6, y - 57),
        (x + 6, y - 57),
        (x + 17, y - 53),
        (x + 19, y - 8), //
        (x - 19, y - 8),
      ]),
      fillOf(0xF3E5C3),
    )
    ..drawPath(
      polygon([(x + 5, y - 57), (x + 17, y - 53), (x + 19, y - 8), (x + 7, y - 8)]),
      fillOf(0xD2BE95),
    )
    ..drawLine(Offset(x, y - 54), Offset(x, y - 8), lineOf(0x8C4A35, 1.6))
    ..drawCircle(Offset(x, y - 62), 5.6, fillOf(0xC98F68))
    ..drawPath(
      _smooth([
        (x - 8, y - 63),
        (x - 7, y - 70),
        (x, y - 73),
        (x + 7, y - 70),
        (x + 8, y - 63),
        (x, y - 66), //
      ]),
      fillOf(0x33413C),
    )
    ..drawLine(Offset(x - 26, y), Offset(x - 22, y - 60), lineOf(0x6B4527, 2.4))
    ..drawLine(Offset(x - 15, y - 44), Offset(x - 24, y - 40), lineOf(0xD2BE95, 5));
}

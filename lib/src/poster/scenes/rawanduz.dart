import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

typedef _Points = List<(double, double)>;

/// The height of the line through [points] at [x].
double _at(_Points points, double x) {
  for (var i = 1; i < points.length; i++) {
    final (x0, y0) = points[i - 1];
    final (x1, y1) = points[i];
    if (x <= x1 || i == points.length - 1) return y0 + (y1 - y0) * (x - x0) / (x1 - x0);
  }
  return points.first.$2;
}

/// Broken beds of rock between the lines [top] and [bottom].
void _beds(
  Canvas canvas,
  Random random,
  _Points top,
  _Points bottom,
  int count,
  double dash,
  Paint paint,
) {
  final lines = <Offset>[];
  final from = top.first.$1, to = top.last.$1;
  for (var i = 0; i < count; i++) {
    final t = (i + .3 + random.nextDouble() * .4) / count;
    var x = from + random.nextDouble() * dash;
    while (x < to) {
      final end = min(to, x + dash * (.4 + random.nextDouble()));
      Offset? last;
      for (var at = x; at <= end; at += 12) {
        final here = Offset(
          at,
          _at(top, at) * (1 - t) + _at(bottom, at) * t + random.nextDouble() * 2 - 1,
        );
        if (last != null) lines.addAll([last, here]);
        last = here;
      }
      x = end + dash * (.15 + random.nextDouble() * .7);
    }
  }
  canvas.drawPoints(PointMode.lines, lines, paint);
}

/// Cracks that run down a cliff between [top] and [bottom].
void _cracks(
  Canvas canvas,
  Random random,
  _Points top,
  _Points bottom,
  int count,
  Paint paint,
) {
  final lines = <Offset>[];
  for (var i = 0; i < count; i++) {
    final x =
        top.first.$1 +
        (top.last.$1 - top.first.$1) * (i + random.nextDouble() * .8) / count;
    final high = _at(top, x), low = _at(bottom, x);
    final from = random.nextDouble() * random.nextDouble() * .7;
    final to = min(1.0, from + .1 + random.nextDouble() * .3);
    final bend = Offset(
      x + random.nextDouble() * 6 - 3,
      high + (low - high) * (from + to) / 2,
    );
    lines.addAll([
      Offset(x, high + (low - high) * from),
      bend,
      bend,
      Offset(x + random.nextDouble() * 6 - 3, high + (low - high) * to),
    ]);
  }
  canvas.drawPoints(PointMode.lines, lines, paint);
}

/// Oak scrub in [area]: each bush dark, with a lit top.
void _scrub(
  Canvas canvas,
  Random random,
  Path area,
  int count,
  double size,
  int dark,
  int light,
) {
  final box = area.getBounds();
  final deep = fillOf(dark), lit = fillOf(light);
  final tops = <Rect>[];
  for (var i = 0; i < count; i++) {
    final at = Offset(
      box.left + random.nextDouble() * box.width,
      box.top + random.nextDouble() * box.height,
    );
    if (!area.contains(at)) continue;
    final r = size * (.5 + random.nextDouble() * .8);
    canvas.drawOval(Rect.fromCenter(center: at, width: r * 2.3, height: r * 1.7), deep);
    if (size > 3) {
      tops.add(
        Rect.fromCenter(
          center: at + Offset(r * .25, -r * .3),
          width: r * 1.4,
          height: r * .9,
        ),
      );
    }
  }
  for (final top in tops) {
    canvas.drawOval(top, lit);
  }
}

/// A cliff between two lines, broken along its edges: blocks in light and shade, beds
/// and cracks, with bushes along its foot in [green].
void _cliff(
  Canvas canvas,
  Random random,
  _Points top,
  _Points bottom,
  int face,
  int dark,
  int light, {
  int beds = 5,
  int cracks = 24,
  int? green,
}) {
  final from = top.first.$1, to = top.last.$1;
  final step = ((to - from) / 60).clamp(5.0, 11.0);
  final high = <(double, double)>[], low = <(double, double)>[];
  for (var x = from; x < to; x += step * (.6 + random.nextDouble() * .8)) {
    final tall = _at(bottom, x) - _at(top, x);
    final rough = min(4.0, tall * .12);
    high.add((x, _at(top, x) + (random.nextDouble() - .5) * rough));
    low.add((x, _at(bottom, x) + (random.nextDouble() - .4) * rough * 2.4));
  }
  high.add(top.last);
  low.add(bottom.last);
  canvas
    ..drawPath(polygon([...high, ...low.reversed]), fillOf(face))
    ..save()
    ..clipPath(polygon([...high, ...low.reversed]), doAntiAlias: false);
  final shade = Path(), sun = Path();
  for (var i = 0; i < cracks; i++) {
    final x = from + (to - from) * random.nextDouble();
    final tall = _at(bottom, x) - _at(top, x);
    final wide = tall * (.08 + random.nextDouble() * .22);
    final start = random.nextDouble() * .7;
    final y = _at(top, x) + tall * start;
    final down = tall * (.18 + random.nextDouble() * .4);
    (i % 5 < 3 ? shade : sun).addPolygon([
      Offset(x, y),
      Offset(x + wide, y + (_at(top, min(to, x + wide)) - _at(top, x))),
      Offset(x + wide * .8, y + down * .8),
      Offset(x + wide * .35, y + down),
    ], true);
  }
  canvas
    ..drawPath(shade, Paint()..color = Color(0xFF000000 | dark).withValues(alpha: .38))
    ..drawPath(sun, Paint()..color = Color(0xFF000000 | light).withValues(alpha: .5));
  _beds(canvas, random, top, bottom, beds, 60, lineOf(dark, 1.7));
  _beds(canvas, random, top, bottom, max(2, beds ~/ 2), 34, lineOf(light, 2));
  _cracks(canvas, random, top, bottom, cracks ~/ 2, lineOf(dark, 1.8));
  canvas.restore();
  if (green == null) return;
  final tufts = Path();
  for (final (x, y) in [
    ...low,
    for (final (x, y) in high)
      if (random.nextInt(3) == 0) (x, y),
  ]) {
    if (random.nextInt(3) == 0) continue;
    final r = 2 + random.nextDouble() * 3.4;
    tufts.addOval(
      Rect.fromCenter(center: Offset(x, y + 1), width: r * 2.4, height: r * 1.6),
    );
  }
  canvas.drawPath(tufts, fillOf(green));
}

/// The Rawanduz canyon in the early light, seen from its rim: the red cliff on the right,
/// the flat-topped mountain that closes the gorge, the road and the river below.
void rawanduz(Canvas canvas) {
  drawSky(canvas, 0xF2A98F, 0xF9CDB0, 0xFDE9CF);
  // Seen only in the hairlines between the slopes.
  drawGround(canvas, 0x5F7F55, -60);
  drawCloud(canvas, -262, -1012, 240, const Color(0x40FFFFFF));
  drawCloud(canvas, 330, -960, 210, const Color(0x40FFFFFF));
  drawCloud(canvas, 400, -470, 210, const Color(0x66FFFFFF));
  drawBirds(canvas, const Color(0xFF6B3B40), const [
    (-300, -424, 46), (-244, -396, 32), (-352, -384, 26), (250, -418, 30), //
    (292, -436, 24),
  ]);
  final random = Random(8);
  void cliff(
    _Points top,
    _Points bottom,
    int face,
    int dark,
    int light, [
    int beds = 5,
    int cracks = 24,
    int? green,
  ]) => _cliff(
    canvas,
    random,
    top,
    bottom,
    face,
    dark,
    light,
    beds: beds,
    cracks: cracks,
    green: green,
  );
  void scrub(_Points area, int count, double size, int dark, int light) =>
      _scrub(canvas, random, polygon(area), count, size, dark, light);
  void patch(int color, _Points shape) => canvas.drawPath(polygon(shape), fillOf(color));

  // From here the numbers are those of the photograph, 960 by 640.
  canvas
    ..save()
    ..scale(1.1)
    ..translate(-480, -436);

  // The long back of the plateau, then the mountain that closes the gorge.
  patch(0x7FAEA2, const [
    (400, 49), (480, 53), (520, 58), (560, 58), (600, 62), (640, 70), (680, 74), //
    (720, 80), (760, 85), (960, 88), (1180, 80), (1180, 130), (400, 130),
  ]);
  const mountain = [
    (-220.0, 190.0), (20.0, 176.0), (55.0, 160.0), (80.0, 150.0), (100.0, 137.0), //
    (120.0, 126.0), (140.0, 118.0), (160.0, 108.0), (180.0, 97.0), (200.0, 81.0), //
    (207.0, 72.0), (222.0, 62.0), (225.0, 52.0), (240.0, 50.0), (280.0, 49.0), //
    (320.0, 46.0), (350.0, 45.5), (400.0, 49.0), (480.0, 53.0), (560.0, 66.0), //
    (580.0, 100.0), (580.0, 460.0), (-220.0, 460.0),
  ];
  patch(0x86A98A, mountain);
  canvas
    ..save()
    ..clipPath(polygon(mountain));
  patch(0x6B9C8C, const [
    (222, 62), (320, 66), (420, 82), (500, 86), (580, 92), (580, 40), (220, 40), //
  ]);
  patch(0x9DB48C, const [
    (150, 112), (200, 82), (226, 66), (250, 90), (236, 130), (262, 176), (240, 192), //
    (190, 176), (150, 150),
  ]);
  patch(0x97B28A, const [
    (268, 100), (330, 82), (410, 92), (400, 128), (420, 190), (330, 210), (290, 190), //
  ]);
  scrub(mountain, 1000, 2.8, 0x5C8A78, 0x6F9A82);
  _beds(
    canvas,
    random,
    const [(225, 66), (320, 70), (440, 96)],
    const [(150, 150), (262, 190), (440, 230)],
    7,
    40,
    lineOf(0xB9BE97, 1.8),
  );
  _beds(
    canvas,
    random,
    const [(390, 196), (440, 204), (520, 208)],
    const [(390, 232), (440, 236), (500, 232)],
    6,
    60,
    lineOf(0x5F8A72, 2),
  );
  // Its broken crown, the shaded cliff on the right and three steps of rock at its foot.
  cliff(
    const [(205, 74), (214, 66), (226, 52), (242, 51)],
    const [(205, 82), (214, 78), (226, 74), (242, 66)],
    0xA9988A,
    0x7E7A7C,
    0xC7B49C,
    2,
    6,
    0x6F9A82, //
  );
  cliff(
    const [
      (408, 136),
      (424, 126),
      (440, 112),
      (478, 103),
      (510, 101),
      (526, 93),
      (580, 95),
    ],
    const [
      (408, 160),
      (424, 186),
      (440, 196),
      (478, 190),
      (510, 172),
      (526, 160),
      (580, 150),
    ],
    0x7F7C86,
    0x5F6673,
    0x9B9290,
    5,
    20,
    0x5C8A78, //
  );
  cliff(
    const [
      (60, 164),
      (110, 158),
      (138, 144),
      (150, 160),
      (200, 184),
      (240, 192),
      (264, 200),
    ],
    const [
      (60, 176),
      (110, 180),
      (138, 194),
      (150, 200),
      (200, 204),
      (240, 212),
      (264, 236),
    ],
    0xB59A8C,
    0x857A7D,
    0xD0B49C,
    4,
    30,
    0x5C8A78, //
  );
  cliff(
    const [
      (256, 214),
      (272, 214),
      (292, 228),
      (322, 238),
      (400, 242),
      (450, 243),
      (500, 232),
    ],
    const [
      (256, 236),
      (272, 246),
      (292, 258),
      (322, 263),
      (400, 273),
      (450, 272),
      (500, 262),
    ],
    0xB1958A,
    0x7F7479,
    0xD3B59B,
    4,
    34,
    0x5C8A78, //
  );
  cliff(
    const [(312, 278), (340, 282), (365, 277), (410, 280), (450, 284)],
    const [(312, 290), (340, 299), (365, 303), (410, 306), (450, 306)],
    0xA58C84,
    0x786F75,
    0xC9AC95,
    3,
    20,
    0x5C8A78, //
  );
  canvas.restore();

  // The left wall, still in the shade, with the upper road cut into it.
  const wall = [
    (-220.0, 96.0), (-120.0, 112.0), (-40.0, 116.0), (0.0, 121.0), (35.0, 125.0), //
    (42.0, 133.0), (44.0, 150.0), (55.0, 160.0), (70.0, 163.0), (76.0, 175.0), //
    (95.0, 185.0), (120.0, 200.0), (150.0, 208.0), (180.0, 216.0), (230.0, 230.0), //
    (262.0, 246.0), (280.0, 255.0), (290.0, 265.0), (302.0, 268.0), (320.0, 280.0), //
    (335.0, 300.0), (360.0, 320.0), (380.0, 340.0), (388.0, 352.0), (385.0, 365.0), //
    (375.0, 385.0), (362.0, 420.0), (350.0, 450.0), (350.0, 700.0), (-220.0, 700.0),
  ];
  patch(0x4A6560, wall);
  canvas
    ..save()
    ..clipPath(polygon(wall));
  patch(0x5C7A66, const [
    (100, 188), (180, 216), (262, 246), (296, 268), (262, 306), (214, 292), (150, 250), //
  ]);
  scrub(wall, 900, 3.8, 0x36524F, 0x567263);
  _beds(
    canvas,
    random,
    const [(0, 200), (120, 214), (290, 270)],
    const [(0, 290), (120, 330), (250, 390)],
    9,
    44,
    lineOf(0x6E7F72, 1.8),
  );
  cliff(
    const [(-220, 104), (-60, 124), (0, 132), (30, 133), (43, 134), (50, 168)],
    const [(-220, 178), (-60, 190), (0, 192), (30, 194), (43, 184), (50, 172)],
    0x86706B,
    0x594F58,
    0xA98B78,
    5,
    40,
    0x36524F, //
  );
  cliff(
    const [(-20, 262), (40, 258), (80, 250), (108, 240)],
    const [(-20, 276), (40, 276), (80, 278), (108, 272)],
    0x6F6263,
    0x4C4A54,
    0x8D776D,
    3,
    20,
    0x36524F, //
  );
  cliff(
    const [(278, 296), (300, 284), (322, 284), (344, 306), (372, 332), (388, 352)],
    const [(278, 400), (300, 440), (322, 440), (344, 410), (372, 388), (388, 356)],
    0x7A6564,
    0x55505A,
    0x98796B,
    7,
    22,
    0x36524F, //
  );
  scrub(
    const [(270, 330), (330, 300), (386, 356), (350, 450), (290, 440)],
    110,
    5,
    0x36524F,
    0x567263, //
  );
  final upperRoad = Path()
    ..moveTo(296, 266)
    ..quadraticBezierTo(302, 276, 290, 284)
    ..quadraticBezierTo(272, 294, 270, 305)
    ..quadraticBezierTo(262, 318, 246, 332)
    ..quadraticBezierTo(230, 342, 234, 354)
    ..quadraticBezierTo(246, 366, 226, 381)
    ..lineTo(196, 393);
  canvas
    ..drawPath(upperRoad.shift(const Offset(-2, -4)), lineOf(0x8A7064, 9))
    ..drawPath(upperRoad, lineOf(0xD9C8BC, 5.5))
    ..restore();

  // The floor of the gorge and its river.
  patch(0x55794F, const [
    (386, 330), (420, 326), (430, 480), (540, 700), (330, 700), (345, 440), (372, 390), //
  ]);
  canvas
    ..drawPath(
      Path()
        ..moveTo(404, 344)
        ..lineTo(392, 346)
        ..quadraticBezierTo(396, 358, 384, 370)
        ..quadraticBezierTo(372, 384, 382, 396)
        ..quadraticBezierTo(392, 408, 374, 420)
        ..quadraticBezierTo(356, 434, 364, 452),
      lineOf(0xBFE0DA, 7),
    )
    ..drawPath(
      Path()
        ..moveTo(364, 452)
        ..quadraticBezierTo(384, 468, 402, 474)
        ..quadraticBezierTo(420, 492, 412, 512)
        ..quadraticBezierTo(440, 548, 468, 574),
      lineOf(0xBFE0DA, 11),
    )
    ..drawPath(
      Path()
        ..moveTo(464, 566)
        ..quadraticBezierTo(494, 600, 516, 640)
        ..lineTo(540, 700)
        ..lineTo(488, 700)
        ..quadraticBezierTo(484, 620, 460, 576)
        ..close(),
      fillOf(0xBFE0DA),
    );

  // The right side: scrub on tilted ledges under the great red cliff.
  const slope = [
    (566.0, 97.0), (568.0, 146.0), (540.0, 160.0), (528.0, 178.0), (524.0, 206.0), //
    (500.0, 230.0), (480.0, 245.0), (460.0, 262.0), (440.0, 280.0), (420.0, 300.0), //
    (410.0, 325.0), (400.0, 340.0), (396.0, 362.0), (393.0, 400.0), (396.0, 430.0), //
    (400.0, 458.0), (426.0, 482.0), (440.0, 520.0), (470.0, 566.0), (500.0, 600.0), //
    (520.0, 640.0), (545.0, 700.0), (1180.0, 700.0), (1180.0, 97.0),
  ];
  patch(0xB4B56E, slope);
  canvas
    ..save()
    ..clipPath(polygon(slope));
  patch(0x9AA662, const [
    (524, 206), (480, 245), (420, 300), (393, 400), (400, 460), (470, 566), (620, 700), //
    (640, 640), (560, 500), (500, 420), (474, 340), (500, 270),
  ]);
  const ledgeTop = [(400.0, 250.0), (520.0, 300.0), (700.0, 356.0), (1180.0, 470.0)];
  const ledgeLow = [(400.0, 440.0), (520.0, 520.0), (700.0, 690.0), (1180.0, 900.0)];
  _beds(canvas, random, ledgeTop, ledgeLow, 17, 60, lineOf(0x7E8450, 3));
  _beds(canvas, random, ledgeTop, ledgeLow, 19, 50, lineOf(0xE6D3A6, 2.6));
  scrub(slope, 1000, 4.2, 0x5E7A45, 0x7F9A52);

  // The step of rock below the great cliff, falling away to the right.
  cliff(
    const [(524, 236), (560, 240), (610, 248), (660, 262), (720, 286), (760, 310)],
    const [(524, 306), (560, 318), (610, 346), (660, 362), (720, 366), (760, 372)],
    0xC99C7C,
    0x966E63,
    0xE8C39C,
    8,
    30,
    0x6F8A48, //
  );
  cliff(
    const [(640, 402), (680, 404), (720, 416), (770, 420)],
    const [(640, 424), (680, 440), (720, 452), (770, 470)],
    0xC99C7C,
    0x966E63,
    0xE8C39C,
    4,
    14,
    0x6F8A48, //
  );
  cliff(
    const [(752, 344), (790, 342), (840, 342), (900, 366), (960, 372)],
    const [(752, 418), (790, 440), (840, 442), (900, 434), (960, 430)],
    0xD6A580,
    0x9C6E60,
    0xF0CBA0,
    9,
    24,
    0x6F8A48, //
  );
  patch(0x8C6460, const [(800, 340), (838, 342), (840, 392), (812, 396), (802, 376)]);
  // Bastions of thin beds, the largest half in shadow, and a pinnacle.
  cliff(
    const [(716, 440), (736, 420), (760, 426), (766, 440)],
    const [(716, 478), (736, 484), (760, 488), (766, 482)],
    0xC4957A,
    0x8A635E,
    0xE6BF99,
    5,
    8,
    0x6F8A48, //
  );
  cliff(
    const [(768, 520), (786, 508), (802, 512), (806, 530)],
    const [(768, 540), (786, 552), (802, 554), (806, 552)],
    0xB98C74,
    0x7E5A5A,
    0xE0B893,
    5,
    5,
    0x6F8A48, //
  );
  cliff(
    const [(846, 520), (868, 482), (886, 400), (950, 392), (1000, 396)],
    const [(846, 598), (868, 604), (886, 592), (950, 520), (1000, 500)],
    0xC4957A,
    0x7E5A5A,
    0xEBC49C,
    17,
    10,
    0x6F8A48, //
  );
  canvas.drawPath(
    polygon(const [
      (884, 402), (960, 392), (1010, 400), (1000, 470), (946, 478), (940, 520), //
      (916, 556), (904, 520), (884, 472),
    ]),
    Paint()..color = const Color(0x8A4A3B4E),
  );
  cliff(
    const [(946, 500), (980, 480), (1060, 470), (1180, 480)],
    const [(946, 556), (980, 592), (1060, 620), (1180, 640)],
    0xD6A580,
    0x9C6E60,
    0xF0CBA0,
    10,
    20,
    0x6F8A48, //
  );
  cliff(
    const [(804, 626), (830, 604), (880, 610), (930, 640)],
    const [(804, 700), (830, 700), (880, 700), (930, 700)],
    0xC4957A,
    0x8A635E,
    0xE6BF99,
    9,
    10,
    0x6F8A48, //
  );
  // The great cliff itself, with its dark chimneys and the green plateau on top.
  cliff(
    const [
      (565, 97), (600, 96), (700, 98), (760, 98), (836, 98), (870, 109), (892, 118), //
      (920, 116), (934, 107), (1000, 104), (1180, 100),
    ],
    const [
      (565, 178), (576, 200), (640, 212), (662, 230), (722, 238), (760, 250), //
      (792, 250), (806, 264), (850, 274), (920, 284), (960, 300), (1180, 330),
    ],
    0xE3A27C,
    0xB57561,
    0xF7CDA3,
    9,
    90,
    0x6F8A48, //
  );
  patch(0xCB8A6C, const [
    (562, 140), (620, 154), (720, 170), (800, 190), (960, 200), (1180, 214), //
    (1180, 222), (960, 208), (800, 198), (700, 176), (562, 150),
  ]);
  patch(0x8E5C5A, const [(642, 100), (662, 100), (664, 136), (652, 152), (642, 142)]);
  patch(0x9A6660, const [(684, 98), (699, 98), (696, 114), (686, 116)]);
  patch(0xA56C60, const [(850, 246), (870, 248), (868, 276), (850, 274)]);
  patch(0x8E5C5A, const [(872, 195), (900, 193), (906, 199), (880, 200)]);
  canvas.restore();
  const plateau = [
    (562.0, 96.0), (600.0, 92.0), (640.0, 92.0), (720.0, 87.0), (800.0, 84.0), //
    (860.0, 80.0), (960.0, 76.0), (1180.0, 72.0), (1180.0, 102.0), (1000.0, 106.0), //
    (934.0, 108.0), (920.0, 117.0), (892.0, 119.0), (870.0, 110.0), (836.0, 99.0), //
    (700.0, 98.0), (600.0, 97.0),
  ];
  patch(0xA3AE62, plateau);
  scrub(plateau, 300, 3.2, 0x4F6E45, 0x6C8A4C);
  for (var i = 0; i < 26; i++) {
    final x = 600 + i * 22 + random.nextDouble() * 14;
    canvas.drawCircle(
      Offset(x, 91 - (x - 600) * .036),
      2 + random.nextDouble() * 1.6,
      fillOf(0x4F6E45),
    );
  }
  // The cut bank above the river, and the wood below it.
  cliff(
    const [(412, 374), (440, 392), (480, 444), (520, 470), (560, 498), (604, 552)],
    const [(412, 392), (440, 424), (480, 470), (520, 494), (560, 524), (604, 572)],
    0xA88A74,
    0x6F5C5B,
    0xD3B08E,
    3,
    30,
    0x3E6238, //
  );
  const wood = [
    (386.0, 456.0), (410.0, 440.0), (440.0, 462.0), (480.0, 474.0), (520.0, 500.0), //
    (560.0, 530.0), (606.0, 578.0), (626.0, 640.0), (640.0, 700.0), (548.0, 700.0), //
    (518.0, 640.0), (482.0, 580.0), (440.0, 534.0), (420.0, 500.0),
  ];
  patch(0x55793F, wood);
  scrub(wood, 360, 7, 0x3E6238, 0x7DA24A);

  // The spur between road and river.
  const spur = [
    (322.0, 452.0), (345.0, 450.0), (372.0, 470.0), (402.0, 492.0), (424.0, 512.0), //
    (442.0, 532.0), (456.0, 560.0), (470.0, 590.0), (484.0, 640.0), (494.0, 700.0), //
    (330.0, 700.0), (340.0, 520.0),
  ];
  patch(0x7A7A54, spur);
  patch(0xA58E6E, const [
    (376, 534), (396, 546), (440, 562), (456, 590), (474, 640), (484, 700), (440, 700), //
    (404, 610), (364, 556),
  ]);
  for (var i = 0; i < 7; i++) {
    canvas.drawLine(
      Offset(376 + i * 11, 548 + i * 3),
      Offset(410 + i * 12, 640 + i * 6),
      lineOf(0x8A755E, 2),
    );
  }
  scrub(spur, 90, 5, 0x3E5A3C, 0x64824A);

  // The near slope, its edge just touched by the light, with banded buttes.
  const near = [
    (-220.0, 214.0), (-100.0, 256.0), (0.0, 300.0), (40.0, 325.0), (80.0, 337.0), //
    (120.0, 360.0), (160.0, 378.0), (200.0, 388.0), (235.0, 398.0), (262.0, 415.0), //
    (285.0, 432.0), (302.0, 445.0), (318.0, 460.0), (322.0, 476.0), (328.0, 494.0), //
    (322.0, 526.0), (330.0, 546.0), (333.0, 600.0), (326.0, 640.0), (316.0, 700.0), //
    (-220.0, 700.0),
  ];
  patch(0x3B5246, near);
  canvas
    ..save()
    ..clipPath(polygon(near));
  patch(0xA3A660, const [
    (-220, 214), (0, 300), (80, 337), (160, 378), (235, 398), (285, 432), (318, 460), //
    (300, 462), (262, 446), (238, 414), (200, 408), (150, 392), (80, 350), (0, 312), //
    (-220, 226),
  ]);
  patch(0x5B7048, const [
    (200, 430), (262, 462), (310, 520), (326, 560), (326, 640), (300, 640), (262, 560), //
    (220, 490),
  ]);
  scrub(near, 600, 5.6, 0x2A3F3B, 0x4C6748);
  _beds(
    canvas,
    random,
    const [(120, 380), (200, 396), (300, 460)],
    const [(120, 520), (200, 560), (320, 640)],
    7,
    34,
    lineOf(0x7C7A66, 2.4),
  );
  cliff(
    const [(-220, 420), (0, 444), (28, 444), (76, 480)],
    const [(-220, 490), (0, 504), (28, 496), (76, 486)],
    0x75676A,
    0x4B4853,
    0x9A8579,
    7,
    30,
    0x2A3F3B, //
  );
  for (final (grass, top, bottom) in const [
    (
      [(100.0, 512.0), (120.0, 498.0), (138.0, 498.0), (146.0, 510.0), (124.0, 516.0)],
      [(104.0, 510.0), (124.0, 512.0), (144.0, 508.0), (152.0, 530.0)],
      [(104.0, 534.0), (124.0, 544.0), (144.0, 546.0), (152.0, 544.0)],
    ),
    (
      [(98.0, 566.0), (112.0, 546.0), (182.0, 536.0), (184.0, 554.0), (150.0, 570.0)],
      [(96.0, 566.0), (124.0, 568.0), (150.0, 566.0), (184.0, 552.0)],
      [(96.0, 576.0), (124.0, 580.0), (150.0, 582.0), (184.0, 572.0)],
    ),
    (
      [(94.0, 604.0), (110.0, 582.0), (198.0, 584.0), (212.0, 598.0), (160.0, 610.0)],
      [(90.0, 604.0), (124.0, 608.0), (160.0, 606.0), (212.0, 596.0)],
      [(90.0, 632.0), (124.0, 634.0), (160.0, 636.0), (212.0, 634.0)],
    ),
    (
      [(-220.0, 584.0), (-60.0, 560.0), (60.0, 562.0), (84.0, 576.0), (0.0, 592.0)],
      [(-220.0, 584.0), (-60.0, 586.0), (40.0, 586.0), (84.0, 574.0)],
      [(-220.0, 606.0), (-60.0, 602.0), (40.0, 598.0), (84.0, 588.0)],
    ),
    (
      [(60.0, 678.0), (110.0, 650.0), (200.0, 646.0), (260.0, 678.0), (120.0, 680.0)],
      [(60.0, 676.0), (120.0, 672.0), (200.0, 668.0), (260.0, 676.0)],
      [(60.0, 700.0), (120.0, 700.0), (200.0, 700.0), (260.0, 700.0)],
    ),
  ]) {
    patch(0x9C9A58, grass);
    cliff(top, bottom, 0x877473, 0x514A56, 0xB09A8A, 4, 14, 0x2A3F3B);
  }
  canvas.restore();

  // The road at the bottom, with the morning's cars.
  final road = Path()
    ..moveTo(320, 462)
    ..quadraticBezierTo(338, 462, 344, 478)
    ..quadraticBezierTo(348, 492, 341, 512)
    ..quadraticBezierTo(340, 528, 348, 545)
    ..quadraticBezierTo(354, 580, 352, 640)
    ..lineTo(348, 700)
    ..lineTo(318, 700)
    ..lineTo(328, 640)
    ..quadraticBezierTo(338, 580, 332, 550)
    ..quadraticBezierTo(320, 530, 323, 514)
    ..quadraticBezierTo(334, 492, 320, 476)
    ..close();
  canvas
    ..drawPath(road, fillOf(0xD9C8BC))
    ..drawPath(road, lineOf(0xF2E6D6, 1.6));
  for (final (i, (x, y)) in const [
    (334.0, 477.0), (338.0, 484.0), (331.0, 511.0), (329.0, 540.0), (341.0, 558.0), //
    (335.0, 574.0), (347.0, 584.0), (340.0, 594.0), (337.0, 612.0), (334.0, 626.0), //
    (343.0, 650.0),
  ].indexed) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: 4, height: 6.4),
        const Radius.circular(1.4),
      ),
      fillOf(const [0xFFFFFF, 0x3C3F4D, 0xB8483C][i % 3]),
    );
  }
  scrub(
    const [(352, 540), (362, 545), (366, 700), (350, 700)],
    60,
    4,
    0x3E6238,
    0x7DA24A, //
  );
  canvas.restore();
}

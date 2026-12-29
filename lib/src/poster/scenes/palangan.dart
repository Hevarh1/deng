import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

typedef _Points = List<(double, double)>;
typedef _House = (
  double left,
  double right,
  double top,
  double bottom,
  double corner,
  int stone,
  int roof,
  List<(double, double)> windows,
  int glass,
);

/// The houses of the village from the top row to the bottom one: left, right, roof, foot,
/// the corner between the shaded and the sunlit wall, stone, roof, windows and their paint.
const List<_House> _houses = [
  (318, 408, 91, 122, 362, 2, 0, [(341, 97), (350, 97), (369, 95)], 0x4F7F95),
  (462, 508, 85, 114, 500, 0, 1, [], 0),
  (502, 606, 82, 113, 524, 0, 0, [(541, 86), (565, 86), (588, 87)], 0x6B4A3C),
  (606, 640, 104, 124, 607, 1, 1, [], 0),
  (
    358,
    448,
    103,
    140,
    402,
    2,
    0,
    [
      (368, 112), (383, 111), (392, 111), (407, 108), //
      (418, 107), (375, 128), (390, 128),
    ],
    0xE9E2D2,
  ),
  (446, 484, 102, 130, 448, 1, 0, [(460, 108)], 0x8AA0A0),
  (478, 580, 114, 138, 520, 2, 0, [(528, 122), (546, 122)], 0x3E5F8A),
  (482, 543, 139, 162, 484, 1, 0, [(486, 143), (503, 143), (529, 143)], 0x1F7F8E),
  (
    543,
    640,
    136,
    162,
    562,
    1,
    0,
    [(577, 139), (595, 141), (607, 141), (630, 142)],
    0x4F6F86,
  ),
  (640, 662, 144, 170, 641, 0, 1, [(647, 151)], 0x5C4636),
  (660, 692, 151, 172, 678, 0, 1, [], 0),
  (640, 660, 164, 182, 641, 0, 1, [], 0),
  (400, 448, 143, 163, 440, 1, 0, [(418, 148)], 0xA9B7B0),
  (355, 402, 143, 180, 402, 3, 1, [(365, 149), (379, 149), (394, 149)], 0xE9DCC0),
  (446, 486, 139, 166, 470, 0, 1, [(478, 146)], 0x5C4636),
  (484, 584, 163, 188, 526, 1, 0, [(545, 169), (565, 171)], 0x6C7F86),
  (582, 664, 172, 196, 594, 0, 1, [(616, 177), (634, 177), (655, 178)], 0x2F7FA8),
  (664, 736, 180, 216, 668, 1, 0, [(680, 187), (725, 200)], 0x8FA8AE),
  (357, 470, 176, 220, 372, 0, 0, [(380, 181), (399, 181), (435, 180)], 0xDCE6E6),
  (310, 358, 189, 246, 322, 2, 1, [(317, 222)], 0x4A3A34),
  (484, 600, 185, 210, 555, 0, 0, [(540, 188)], 0xE9E2D2),
  (
    597,
    692,
    194,
    230,
    618,
    0,
    0,
    [(633, 203), (645, 203), (659, 202), (662, 216)],
    0x8FA8AE,
  ),
  (455, 556, 213, 242, 528, 0, 0, [(493, 219), (512, 219)], 0x3F5670),
  (482, 536, 234, 262, 500, 3, 1, [], 0),
  (728, 782, 217, 250, 762, 0, 0, [(770, 225)], 0x5C4636),
  (
    750,
    823,
    215,
    276,
    778,
    0,
    0,
    [
      (787, 220), (798, 220), (811, 223), (772, 243), //
      (785, 254), (798, 242), (811, 243),
    ],
    0x3F5670,
  ),
  (535, 621, 225, 262, 570, 0, 0, [(592, 233)], 0x3F5670),
  (
    618,
    750,
    228,
    264,
    652,
    0,
    0,
    [
      (660, 234), (677, 235), (688, 235), (707, 237), //
      (724, 237), (739, 237),
    ],
    0x2F7FA8,
  ),
  (868, 944, 235, 264, 906, 0, 1, [(921, 240)], 0x2F6FA0),
  (823, 892, 242, 278, 824, 0, 1, [(835, 246), (856, 246), (877, 248)], 0x55707A),
  (900, 958, 256, 284, 902, 0, 1, [], 0),
  (843, 930, 264, 300, 868, 0, 1, [(897, 270), (915, 270), (897, 285)], 0x5C4636),
  (288, 336, 290, 314, 330, 3, 1, [(311, 294)], 0x5C4636),
  (
    488,
    626,
    259,
    296,
    512,
    0,
    1,
    [(505, 266), (533, 264), (505, 287), (560, 272)],
    0x5C4636,
  ),
  (
    328,
    492,
    242,
    330,
    400,
    0,
    0,
    [
      (356, 252), (367, 252), (378, 252), (390, 251), //
      (420, 250),
      (462, 252),
      (422, 281),
      (457, 283),
      (353, 285),
      (367, 285),
      (378, 285), //
      (424, 308),
    ],
    0xDCE6E6,
  ),
  (600, 728, 279, 302, 640, 0, 0, [(636, 286), (710, 285)], 0x3F5670),
  (
    748,
    882,
    280,
    338,
    812,
    0,
    0,
    [(821, 285), (859, 286), (835, 304), (846, 304)],
    0xDCE6E6,
  ),
  (880, 946, 297, 330, 890, 0, 0, [(897, 304)], 0x5C4636),
  (190, 236, 311, 348, 230, 3, 0, [], 0),
  (235, 322, 312, 358, 300, 0, 0, [(258, 318), (290, 322)], 0x5C4636),
  (448, 546, 300, 326, 450, 0, 1, [], 0),
  (318, 392, 304, 332, 330, 3, 0, [(338, 309), (352, 309), (370, 312)], 0x5C4636),
  (
    590,
    728,
    299,
    362,
    606,
    0,
    0,
    [
      (636, 307), (675, 307), (696, 307), (640, 338), //
      (662, 338),
    ],
    0x2F7FA8,
  ),
  (726, 776, 330, 362, 728, 0, 1, [(757, 338)], 0x5C4636),
  (
    408,
    614,
    326,
    362,
    480,
    0,
    0,
    [
      (422, 330), (437, 330), (518, 333), (549, 333), //
      (597, 333),
    ],
    0xE9E2D2,
  ),
  (
    266,
    388,
    331,
    392,
    320,
    0,
    0,
    [
      (277, 339), (295, 338), (303, 338), (325, 336), //
      (354, 335), (298, 364), (355, 361),
    ],
    0x8FA8AE,
  ),
  (
    427,
    582,
    350,
    434,
    428,
    0,
    0,
    [
      (460, 361), (518, 360), (557, 360), (511, 398), //
      (552, 398),
    ],
    0x4A4F5C,
  ),
  (392, 429, 388, 442, 394, 3, 0, [], 0),
  (155, 218, 388, 456, 196, 3, 0, [(163, 404), (171, 404)], 0x4A3A34),
  (
    216,
    380,
    397,
    470,
    298,
    0,
    0,
    [
      (233, 408), (257, 410), (266, 410), (284, 408), //
      (320, 410), (257, 446), (231, 440),
    ],
    0xE9E2D2,
  ),
  (440, 508, 433, 458, 508, 3, 0, [(455, 437), (492, 436)], 0x6C7F5C),
  (385, 512, 456, 510, 420, 0, 0, [(428, 487)], 0xB9C3B4),
  (
    478,
    648,
    424,
    472,
    549,
    1,
    0,
    [(515, 434), (533, 436), (586, 435), (617, 436)],
    0x3F5670,
  ),
  (514, 648, 466, 556, 606, 0, 0, [(548, 515), (625, 472)], 0x4A3A34),
  (18, 186, 480, 552, 73, 0, 1, [(47, 492), (62, 494), (96, 496), (140, 490)], 0x4A3A34),
  (102, 188, 460, 484, 124, 3, 0, [(136, 468)], 0x4A3A34),
  (38, 170, 540, 612, 68, 0, 1, [(52, 546), (57, 546)], 0x4A4F5C),
  (404, 516, 522, 556, 408, 3, 1, [(455, 536), (466, 536), (430, 536)], 0x4A3A34),
];

/// What the houses, the rock and the walls of the village are laid with: short strokes.
void _stones(Canvas canvas, Random random, Rect r, int color, int count) {
  final lines = <Offset>[];
  for (var i = 0; i < count; i++) {
    final x = r.left + random.nextDouble() * max(1, r.width - 5);
    final y = r.top + 4 + random.nextDouble() * max(1, r.height - 6);
    lines.addAll([Offset(x, y), Offset(x + 2.5 + random.nextDouble() * 3, y)]);
  }
  canvas.drawPoints(PointMode.lines, lines, lineOf(color, 1.5));
}

void _house(Canvas canvas, Random random, _House house) {
  final (left, right, top, bottom, corner, stone, roof, windows, glass) = house;
  final (lit, shade, joint) = const [
    (0xE9B871, 0xB9824D, 0xC98F52),
    (0xF1DDB2, 0xC9A97C, 0xD8BC8C),
    (0xD9CDB8, 0x9F9484, 0xB9AC97),
    (0xD8995A, 0xA66E42, 0xB97D48),
  ][stone];
  final split = corner.clamp(left, right);
  canvas
    ..drawRect(Rect.fromLTRB(left, top, split, bottom), fillOf(shade))
    ..drawRect(Rect.fromLTRB(split, top, right, bottom), fillOf(lit));
  final area = (right - left) * (bottom - top);
  _stones(
    canvas,
    random,
    Rect.fromLTRB(split, top, right, bottom),
    joint,
    (right - split) * (bottom - top) ~/ 90,
  );
  _stones(
    canvas,
    random,
    Rect.fromLTRB(left, top, split, bottom),
    0x99683E,
    (split - left) * (bottom - top) ~/ 110,
  );
  // The shade right under the roof.
  canvas.drawRect(
    Rect.fromLTRB(left, top, right, top + min(4, area / 900)),
    Paint()..color = const Color(0x4D4A2A20),
  );
  for (final (x, y) in windows) {
    final frame = Rect.fromLTWH(x - 4.5, y, 9, 13);
    canvas
      ..drawRect(frame, fillOf(x < split ? 0x7C5638 : 0xFBF0D8))
      ..drawRect(frame.deflate(1.4), fillOf(glass))
      ..drawLine(Offset(x, y + 1), Offset(x, y + 12), lineOf(0xFBF0D8, 1));
  }
  if (roof == 0) {
    canvas
      ..drawRect(Rect.fromLTRB(left - 3, top - 5, right + 3, top - 1), fillOf(0xF4EEDF))
      ..drawRect(Rect.fromLTRB(left - 3, top - 1, right + 3, top + 1), fillOf(0x8A6A50));
  } else {
    canvas.drawRect(
      Rect.fromLTRB(left - 3, top - 5, right + 3, top + 1),
      fillOf(0xA98C54),
    );
    for (var x = left; x < right; x += 7) {
      canvas.drawOval(
        Rect.fromLTWH(x - 3, top - 7, 9 + random.nextDouble() * 4, 5),
        fillOf(random.nextBool() ? 0x92A65C : 0xB79C5E),
      );
    }
  }
}

/// A young woman seen from behind, in the flowered black scarf and blue dress of the
/// valley, with a daf held up on her left.
void _dafPlayer(Canvas canvas, Random random, double x, double y, double s) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s)
    // The daf: its wooden hoop, its skin, and the little rings inside.
    ..drawCircle(const Offset(-92, 58), 74, fillOf(0x6E3F28))
    ..drawCircle(const Offset(-94, 58), 69, fillOf(0xEBCB92))
    ..drawPath(
      Path()
        ..addArc(Rect.fromCircle(center: const Offset(-94, 58), radius: 69), -.5, 2.4)
        ..quadraticBezierTo(-70, 78, -34, 26)
        ..close(),
      fillOf(0xD9B276),
    );
  for (var i = 0; i < 26; i++) {
    final angle = i * 2 * pi / 26;
    canvas.drawCircle(
      Offset(-94 + cos(angle) * 61, 58 + sin(angle) * 61),
      3,
      lineOf(0xA8743F, 1.6),
    );
  }
  canvas
    // The arms and the dress.
    ..drawPath(
      Path()
        ..moveTo(-34, 62)
        ..quadraticBezierTo(-62, 84, -66, 126)
        ..lineTo(-34, 142)
        ..lineTo(-20, 80)
        ..close(),
      fillOf(0x2B49B8),
    )
    ..drawPath(
      Path()
        ..moveTo(-66, 126)
        ..quadraticBezierTo(-78, 122, -82, 112)
        ..quadraticBezierTo(-70, 112, -60, 116)
        ..close(),
      fillOf(0xD59B74),
    )
    ..drawPath(
      Path()
        ..moveTo(-40, 58)
        ..quadraticBezierTo(0, 40, 42, 60)
        ..quadraticBezierTo(62, 90, 60, 150)
        ..lineTo(86, 420)
        ..lineTo(-78, 420)
        ..lineTo(-44, 170)
        ..quadraticBezierTo(-50, 100, -40, 58)
        ..close(),
      fillOf(0x3458D0),
    )
    ..drawPath(
      Path()
        ..moveTo(42, 60)
        ..quadraticBezierTo(62, 90, 60, 150)
        ..lineTo(86, 420)
        ..lineTo(40, 420)
        ..quadraticBezierTo(20, 240, 34, 150)
        ..close(),
      fillOf(0x263FA0),
    );
  for (final dx in const [-34.0, -8.0, 20.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(dx, 182)
        ..quadraticBezierTo(dx - 12, 280, dx - 14, 420),
      lineOf(0x5B7CEB, 4),
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(-34, 58)
      ..lineTo(40, 58)
      ..quadraticBezierTo(48, 110, 42, 172)
      ..quadraticBezierTo(0, 184, -38, 172)
      ..quadraticBezierTo(-40, 110, -34, 58)
      ..close(),
    fillOf(0x1D1922),
  );
  for (var i = 0; i < 12; i++) {
    canvas.drawCircle(
      Offset(-34 + i * 6.6, 176 + sin(i * .5) * 3),
      2.6,
      fillOf(0xE2B04A),
    );
  }
  // The scarf, falling to a point between the shoulders.
  final scarf = Path()
    ..moveTo(0, -48)
    ..cubicTo(26, -48, 37, -28, 34, -6)
    ..quadraticBezierTo(32, 14, 25, 26)
    ..quadraticBezierTo(34, 44, 54, 58)
    ..quadraticBezierTo(34, 84, 10, 126)
    ..quadraticBezierTo(-20, 92, -48, 62)
    ..quadraticBezierTo(-32, 46, -25, 26)
    ..quadraticBezierTo(-33, 12, -34, -8)
    ..cubicTo(-37, -28, -26, -48, 0, -48)
    ..close();
  canvas
    ..drawPath(scarf, fillOf(0x15121A))
    ..save()
    ..clipPath(scarf)
    ..drawArc(const Rect.fromLTRB(-30, -40, 30, 30), 3.5, 2.4, false, lineOf(0xF7F1E4, 3))
    ..drawPath(
      Path()
        ..moveTo(-36, 58)
        ..quadraticBezierTo(-10, 88, 12, 118)
        ..quadraticBezierTo(26, 82, 46, 56),
      lineOf(0xF7F1E4, 3.4),
    )
    ..drawPath(
      Path()
        ..moveTo(-26, 12)
        ..quadraticBezierTo(-4, 34, 28, 14),
      lineOf(0xF7F1E4, 2.4),
    );
  for (final (dx, dy) in const [
    (-20.0, -14.0),
    (-6.0, 6.0),
    (12.0, 40.0),
    (-20.0, 40.0),
    (30.0, 52.0),
    (-4.0, 56.0), //
    (24.0, -26.0), (-10.0, -32.0), (4.0, 78.0), (22.0, 26.0), (-24.0, 60.0),
  ]) {
    for (var k = 0; k < 4; k++) {
      final a = k * pi / 2 + .5;
      canvas.drawCircle(
        Offset(dx + cos(a) * 3.4, dy + sin(a) * 3.4),
        1.7,
        fillOf(0xF7F1E4),
      );
    }
  }
  for (final (dx, dy, r) in const [
    (12.0, -4.0, 11.0),
    (8.0, 62.0, 9.0),
    (-18.0, 24.0, 7.0),
  ]) {
    for (var k = 0; k < 9; k++) {
      final a = k * 2 * pi / 9;
      canvas.drawOval(
        Rect.fromCircle(
          center: Offset(dx + cos(a) * r * .7, dy + sin(a) * r * .7),
          radius: r * .4,
        ),
        fillOf(0xD8283F),
      );
    }
    canvas.drawCircle(Offset(dx, dy), r * .34, fillOf(0x15121A));
  }
  canvas
    ..restore()
    ..restore();
}

/// The stepped village of Palangan on a misty spring morning, every flat roof the yard of the
/// house above it, while the women of the valley play the daf across the river.
void palangan(Canvas canvas) {
  final random = Random(33);
  drawSky(canvas, 0xE9F0E4, 0xD8E8DA, 0xF6E7C6);
  drawCloud(canvas, -280, -1010, 230, const Color(0x8CFFFFFF));
  drawCloud(canvas, 310, -950, 250, const Color(0x73FFFFFF));
  drawBirds(canvas, const Color(0xFF5E7466), const [
    (60, -1040, 38), (104, -1062, 28), (18, -1058, 26), //
  ]);
  drawLand(canvas, 0xBFD6C6, const [
    (-760, -430), (-600, -470), (-470, -420), (-300, -390), (760, -300), //
  ]);
  // The mountain above, its ridge climbing to the right, soft in the mist.
  drawLand(canvas, 0xB5CDB2, const [
    (-760, -372), (-627, -438), (-418, -528), (-209, -584), (0, -596), (209, -606), //
    (418, -620), (760, -640),
  ]);
  drawLand(canvas, 0xA3BF9F, const [
    (-760, -250), (-560, -330), (-330, -420), (-120, -452), (140, -462), (420, -440), //
    (760, -500),
  ]);
  // From here the numbers are those of the photograph, 960 by 640.
  canvas
    ..save()
    ..scale(.9)
    ..translate(-480, -560);
  void patch(int color, _Points shape) => canvas.drawPath(polygon(shape), fillOf(color));
  void scrub(Rect area, int count, double size, int dark, int light) {
    final tops = <Rect>[];
    for (var i = 0; i < count; i++) {
      final at = Offset(
        area.left + random.nextDouble() * area.width,
        area.top + random.nextDouble() * area.height,
      );
      final r = size * (.5 + random.nextDouble() * .8);
      canvas.drawOval(
        Rect.fromCenter(center: at, width: r * 2.3, height: r * 1.7),
        fillOf(dark),
      );
      tops.add(
        Rect.fromCenter(
          center: at + Offset(r * .2, -r * .3),
          width: r * 1.4,
          height: r * .9,
        ),
      );
    }
    for (final top in tops) {
      canvas.drawOval(top, fillOf(light));
    }
  }

  scrub(const Rect.fromLTRB(-360, 110, 1320, 330), 230, 6, 0x86A886, 0x94B48F);
  // The slope the village stands on: earth to the left, bare rock to the right.
  patch(0x8FA477, const [
    (-370, 330), (-100, 262), (100, 214), (230, 150), (330, 96), (470, 66), (610, 74), //
    (700, 130), (800, 178), (880, 220), (960, 262), (1330, 330), (1330, 800), (-370, 800),
  ]);
  patch(0xC79A64, const [
    (-370, 372), (0, 262), (110, 222), (200, 196), (180, 232), (60, 300), (-60, 350), //
    (-370, 440),
  ]);
  patch(0xA9A878, const [
    (640, 92),
    (700, 130),
    (800, 178),
    (880, 220),
    (960, 262),
    (1330, 330),
    (1330, 380), //
    (960, 330), (860, 260), (760, 212), (680, 160),
  ]);
  scrub(const Rect.fromLTRB(-360, 300, 320, 560), 170, 7, 0x5F7F56, 0x86A062);
  scrub(const Rect.fromLTRB(230, 100, 330, 200), 24, 6, 0x5F7F56, 0x86A062);
  scrub(const Rect.fromLTRB(930, 300, 1320, 520), 90, 7, 0x5F7F56, 0x86A062);
  // Boulders left of the houses.
  for (var i = 0; i < 60; i++) {
    final x = -300 + random.nextDouble() * 620, y = 230 + random.nextDouble() * 250;
    final r = 4 + random.nextDouble() * 9;
    if (y < 330 - x * .42) continue;
    patch(i.isEven ? 0xBDB79A : 0x9FA083, [
      (x - r, y),
      (x - r * .5, y - r),
      (x + r * .6, y - r * .8),
      (x + r, y + r * .2),
      (x, y + r * .5), //
    ]);
  }

  // The cliff that carries the right side of the village.
  patch(0xCDBB95, const [
    (560, 330),
    (740, 330),
    (850, 320),
    (900, 318),
    (950, 330),
    (1010, 372),
    (1080, 440), //
    (1180, 500), (1330, 540), (1330, 620), (540, 660), (560, 480),
  ]);
  for (var i = 0; i < 170; i++) {
    final x = 600 + random.nextDouble() * 560;
    final y = 346 + (x - 600) * .12 + random.nextDouble() * 200;
    final long = 22 + random.nextDouble() * 48, wide = 6 + random.nextDouble() * 11;
    patch(const [0xA08E74, 0xE6D7B2, 0x8B7D69, 0xB7A47F][i % 4], [
      (x, y),
      (x + wide, y + long * .2),
      (x + long * .62, y + long),
      (x + long * .4, y + long * .96), //
      (x + wide * .1, y + long * .45),
    ]);
  }
  patch(0xF1E3C2, const [
    (640, 446), (652, 452), (668, 486), (694, 548), (722, 592), (700, 606), (600, 612), //
    (606, 552), (640, 524),
  ]);
  patch(0xD2BF97, const [
    (652, 500), (672, 540), (694, 592), (680, 604), (660, 560), (642, 520), //
  ]);
  patch(0xDCCBA6, const [
    (812, 452), (836, 450), (858, 490), (872, 520), (850, 524), (820, 494), (806, 470), //
  ]);
  scrub(const Rect.fromLTRB(840, 350, 960, 520), 46, 6, 0x7E9A55, 0x9DB765);

  patch(0xB59B70, const [
    (300, 110), (340, 92), (500, 84), (610, 90), (700, 150), (750, 220), (900, 250), //
    (950, 290), (940, 332), (740, 362), (600, 372), (560, 560), (20, 560), (20, 490), //
    (150, 450), (160, 380), (200, 330), (290, 280), (320, 180),
  ]);
  // The concrete house that was never finished.
  canvas
    ..drawRect(const Rect.fromLTRB(214, 199, 284, 240), fillOf(0xA39A8C))
    ..drawRect(const Rect.fromLTRB(237, 204, 244, 214), fillOf(0x4A3A34));
  patch(0xD2C9B8, const [(250, 150), (306, 153), (292, 170), (280, 197), (250, 197)]);
  final frame = lineOf(0xB5AB9B, 4);
  canvas
    ..drawRect(const Rect.fromLTRB(224, 156, 250, 196), fillOf(0x6A5E56))
    ..drawLine(const Offset(224, 154), const Offset(224, 198), frame)
    ..drawLine(const Offset(237, 140), const Offset(237, 198), frame)
    ..drawLine(const Offset(222, 155), const Offset(252, 155), frame)
    ..drawLine(const Offset(222, 175), const Offset(256, 173), frame);

  for (final house in _houses) {
    _house(canvas, random, house);
  }

  // The rock that the house of the third row stands on.
  patch(0xA98A62, const [
    (357, 220), (470, 220), (462, 236), (440, 240), (420, 230), (396, 240), (366, 238), //
  ]);
  // Balconies and railings: white, wood and blue.
  void rail(double l, double r, double y, double h, int color) {
    canvas
      ..drawLine(Offset(l, y), Offset(r, y), lineOf(color, 2))
      ..drawLine(Offset(l, y + h), Offset(r, y + h), lineOf(color, 2));
    for (var x = l; x <= r; x += 5) {
      canvas.drawLine(Offset(x, y), Offset(x, y + h), lineOf(color, 1.2));
    }
  }

  canvas
    ..drawRect(const Rect.fromLTRB(312, 201, 345, 213), fillOf(0xF4EEDF))
    ..drawRect(const Rect.fromLTRB(903, 238, 944, 250), fillOf(0x3F7FB4))
    ..drawRect(const Rect.fromLTRB(487, 165, 527, 187), fillOf(0x6FA284))
    ..drawLine(const Offset(506, 165), const Offset(506, 187), lineOf(0xF4EEDF, 2));
  rail(340, 400, 266, 9, 0xF1DDB2);
  rail(345, 400, 296, 7, 0xF1DDB2);
  rail(240, 299, 427, 11, 0xF4EEDF);
  rail(385, 480, 456, 11, 0x2F7FA8);
  // Washing on the lines, in the colours of the village.
  for (final (x, y, step) in const [(452.0, 254.0, 5.0), (690.0, 189.0, 6.0)]) {
    canvas.drawLine(Offset(x - 4, y), Offset(x + step * 6, y), lineOf(0x6A5E56, 1));
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(x + i * step, y, step - 1.4, 8 + (i * 5 % 4)),
        fillOf(const [0xD8283F, 0xF4EEDF, 0x3458D0, 0xE2B04A, 0xD8283F, 0x2F8F80][i]),
      );
    }
  }
  // Water tanks and dishes on the roofs.
  for (final (x, y) in const [
    (252.0, 390.0), (300.0, 390.0), (566.0, 415.0), (520.0, 415.0), (792.0, 275.0), //
    (640.0, 124.0), (580.0, 78.0),
  ]) {
    canvas
      ..drawRect(Rect.fromLTWH(x - 6, y - 7, 12, 9), fillOf(0xF4EEDF))
      ..drawRect(Rect.fromLTWH(x - 6, y - 7, 5, 9), fillOf(0xA9BCC4));
  }

  // Dry stone terraces, then the low houses with their broad earthen roofs.
  void wall(_Points shape, int color) {
    patch(color, shape);
    final r = polygon(shape).getBounds();
    canvas
      ..save()
      ..clipPath(polygon(shape));
    _stones(canvas, random, r, 0x9A7A58, r.width * r.height ~/ 45);
    canvas.restore();
  }

  wall(const [
    (286, 498),
    (400, 486),
    (440, 510),
    (440, 540),
    (340, 538),
    (240, 520),
  ], 0xC9AB7C);
  patch(0xC9B873, const [(38, 534), (150, 526), (162, 546), (66, 556)]);
  wall(const [(176, 536), (232, 530), (232, 560), (182, 558)], 0xC59562);
  wall(const [(228, 528), (344, 530), (330, 552), (262, 558), (230, 552)], 0xD6A86C);
  patch(0xB9BE74, const [
    (228, 524),
    (300, 518),
    (344, 524),
    (340, 534),
    (268, 536),
    (232, 532),
  ]);
  patch(0xD9BE7E, const [
    (76, 566), (150, 556), (330, 546), (400, 552), (520, 552), (568, 556), (562, 566), //
    (380, 568), (286, 576), (168, 576),
  ]);
  wall(const [(80, 568), (168, 576), (286, 576), (286, 700), (80, 700)], 0xB9824D);
  wall(const [(168, 576), (286, 576), (286, 700), (178, 700)], 0xD9A562);
  wall(const [(286, 576), (380, 568), (564, 564), (566, 700), (286, 700)], 0xE0AC68);
  wall(const [(286, 576), (400, 568), (404, 600), (286, 600)], 0xBE8B52);
  final eave = Path();
  for (var x = 78.0; x < 566; x += 6) {
    final y = x < 168 ? 566 + (x - 78) * .11 : (x < 286 ? 576.0 : 576 - (x - 286) * .042);
    eave.addOval(Rect.fromLTWH(x - 4, y - 3, 11, 7));
  }
  for (var x = 284.0; x < 398; x += 6) {
    eave.addOval(Rect.fromLTWH(x - 4, 590 + (x - 284) * .07, 11, 8));
  }
  canvas.drawPath(eave, fillOf(0x8FA055));
  for (final (x, y, w, h) in const [
    (200.0, 584.0, 11.0, 18.0), (250.0, 580.0, 11.0, 18.0), (334.0, 608.0, 16.0, 26.0), //
    (372.0, 606.0, 14.0, 28.0), (110.0, 586.0, 11.0, 16.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), fillOf(0x5C4636));
  }
  canvas
    ..drawPath(archway(417, 596, 18, 24, pointed: false), fillOf(0xF1DDB2))
    ..drawPath(archway(417, 595, 12, 19, pointed: false), fillOf(0x5C6A70));
  for (final x in const [458.0, 504.0]) {
    canvas
      ..drawRect(Rect.fromLTWH(x - 7, 571, 14, 20), fillOf(0xFBF0D8))
      ..drawRect(Rect.fromLTWH(x - 5, 573, 10, 16), fillOf(0x4F7F95));
  }
  // The men who sit in the sun on the edge of that roof.
  for (final (i, x) in const [
    359.0, 368.0, 380.0, 391.0, 399.0, 408.0, 419.0, 427.0, 145.0, 116.0, //
  ].indexed) {
    final y = x < 200 ? 560.0 : 566.0;
    canvas
      ..drawPath(
        Path()
          ..moveTo(x - 5, y)
          ..quadraticBezierTo(x - 5, y - 9, x, y - 9)
          ..quadraticBezierTo(x + 5, y - 9, x + 5, y)
          ..close(),
        fillOf(const [0x2F2A33, 0x4A4F6A, 0x6B4A3C][i % 3]),
      )
      ..drawCircle(Offset(x, y - 11), 2.8, fillOf(i % 4 == 1 ? 0xF4EEDF : 0x3A2A26));
  }
  // Poles and wires.
  final pole = lineOf(0x5C4636, 2.4);
  for (final (x, y0, y1) in const [
    (26.0, 506.0, 580.0),
    (221.0, 408.0, 478.0),
    (399.0, 422.0, 508.0),
    (408.0, 262.0, 322.0), //
    (662.0, 576.0, 660.0),
    (181.0, 362.0, 396.0),
    (534.0, 250.0, 300.0),
    (904.0, 520.0, 556.0),
  ]) {
    canvas.drawLine(Offset(x, y0), Offset(x, y1), pole);
  }

  // The road under the cliff on its long stone wall, and the tin roof beside it.
  patch(0xE3D5B8, const [
    (470, 646),
    (620, 612),
    (700, 604),
    (790, 584),
    (960, 548),
    (1330, 470),
    (1330, 500), //
    (960, 566), (800, 604), (640, 640), (560, 700), (440, 700),
  ]);
  wall(const [
    (640, 640),
    (800, 604),
    (960, 566),
    (1330, 500),
    (1330, 560),
    (960, 622),
    (800, 650), //
    (640, 690),
  ], 0xC9AB7C);
  patch(0x6A5E56, const [(742, 552), (832, 552), (826, 584), (742, 592)]);
  patch(0x8FB6C8, const [(733, 549), (780, 535), (836, 547), (800, 563)]);
  patch(0xB9D2DA, const [(782, 528), (846, 526), (866, 534), (858, 546), (830, 538)]);
  canvas
    ..drawLine(const Offset(744, 552), const Offset(744, 592), pole)
    ..drawLine(const Offset(798, 562), const Offset(798, 586), pole);

  // Down to the river that runs past the village.
  patch(0x7E9A55, const [
    (-370, 612),
    (80, 640),
    (300, 634),
    (560, 648),
    (640, 676),
    (960, 610),
    (1330, 552), //
    (1330, 800), (-370, 800),
  ]);
  scrub(const Rect.fromLTRB(-360, 628, 1320, 668), 170, 9, 0x55773F, 0x8FAE55);
  patch(0xD9CBA6, const [
    (-370, 668),
    (100, 672),
    (500, 668),
    (900, 662),
    (1330, 650),
    (1330, 1200),
    (-370, 1200), //
  ]);
  patch(0x5FA9A4, const [
    (-370, 678),
    (100, 682),
    (500, 678),
    (900, 672),
    (1330, 662),
    (1330, 772),
    (900, 780), //
    (300, 770), (-370, 782),
  ]);
  final ripples = <Offset>[], foam = <Offset>[];
  for (var i = 0; i < 120; i++) {
    final x = -360 + random.nextDouble() * 1660, y = 690 + random.nextDouble() * 74;
    (i % 3 == 0 ? foam : ripples).addAll([
      Offset(x, y),
      Offset(x + 14 + random.nextDouble() * 34, y - 1),
    ]);
  }
  canvas
    ..drawPoints(PointMode.lines, ripples, lineOf(0x8ECBC2, 3))
    ..drawPoints(PointMode.lines, foam, lineOf(0xF2F8F0, 3.4));
  for (var i = 0; i < 46; i++) {
    final x = -360 + random.nextDouble() * 1660;
    final y = i.isEven ? 678 + random.nextDouble() * 6 : 768 + random.nextDouble() * 14;
    final r = 6 + random.nextDouble() * 9;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: r * 2.4, height: r * 1.4),
      fillOf(const [0xB7A98C, 0xE8DCC0, 0x94907C][i % 3]),
    );
  }
  canvas.restore();
  drawGround(canvas, 0x8FAE55, 196);
  drawBushes(canvas, random, 0x6E9048, 120, const Rect.fromLTRB(-760, 190, 760, 330), 14);

  for (final (x, y, s) in const [
    (640.0, 108.0, .56), (478.0, 108.0, .59), (308.0, 107.0, .62), (130.0, 106.0, .66), //
    (-58.0, 105.0, .7), (-258.0, 104.0, .74), (-470.0, 103.0, .78), (-696.0, 102.0, .82),
  ]) {
    _dafPlayer(canvas, random, x, y, s);
  }
}

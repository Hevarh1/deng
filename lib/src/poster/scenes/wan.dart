import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Wan: the long castle rock from the north-west at sunset, its mud-brick towers on the
/// crest, poplars and silver willows at the foot, and geese in the meadow.
void wan(Canvas canvas) {
  drawSky(canvas, 0x4A1440, 0x96305F, 0xF7A06A);
  drawCloud(canvas, 300, -1015, 260, const Color(0x1FFFD0C0));
  drawCloud(canvas, -340, -890, 240, const Color(0x1AFFD0C0));
  drawCloud(canvas, 390, -590, 230, const Color(0x1FFFD0C0));
  drawCloud(canvas, -380, -356, 330, const Color(0xB3FFC79A));
  drawCloud(canvas, -230, -330, 200, const Color(0x8CFFDDB4));
  drawCloud(canvas, 380, -432, 260, const Color(0x59FFC79A));
  drawBirds(canvas, const Color(0xFF3E1236), const [
    (-60, -402, 40), (-14, -420, 30), (26, -398, 26), (-110, -386, 24), //
    (-290, -1036, 40), (-248, -1058, 28),
  ]);
  final random = Random(840);

  // Measured on the photograph, whose pixels are the units from here on: the towers of
  // the crest stand from 519 to 580 with their top at 65; the meadow begins at 345.
  canvas
    ..save()
    ..scale(1.35)
    ..translate(-420, -345);
  _rock(canvas, random);
  _walls(canvas, random);
  _towers(canvas);
  _trees(canvas, random);
  _meadow(canvas, random);
  canvas.restore();
}

const _grass = 0xE9A955, _dry = 0xC47F42, _cliff = 0x9A6672, _dim = 0x633D55;
const _lit = 0xE0AA95, _brick = 0xC98F6C, _brickDim = 0x7E4F55;

const _crest = [
  (-120.0, 330.0),
  (-40.0, 292.0),
  (0.0, 262.0),
  (30.0, 243.0),
  (64.0, 225.0),
  (78.0, 212.0), //
  (100.0, 208.0), (112.0, 196.0), (122.0, 180.0), (148.0, 170.0), (160.0, 158.0),
  (205.0, 153.0), (224.0, 147.0), (262.0, 143.0), (290.0, 138.0), (298.0, 128.0),
  (330.0, 123.0), (342.0, 116.0), (362.0, 118.0), (400.0, 122.0), (440.0, 114.0),
  (489.0, 114.0), (494.0, 102.0), (518.0, 90.0), (580.0, 98.0), (592.0, 122.0),
  (640.0, 117.0), (675.0, 107.0), (715.0, 97.0), (732.0, 90.0), (740.0, 80.0),
  (760.0, 72.0),
  (788.0, 68.0),
  (800.0, 74.0),
  (830.0, 76.0),
  (900.0, 73.0),
  (945.0, 64.0),
  (1100.0, 40.0), (1100.0, 700.0), (-120.0, 700.0),
];

/// Broken facets of stone inside [area].
void _crag(
  Canvas canvas,
  Random random,
  Rect area,
  int count,
  List<int> tones,
  double size,
) {
  for (var i = 0; i < count; i++) {
    final x = area.left + random.nextDouble() * area.width;
    final y = area.top + random.nextDouble() * area.height;
    final w = size * (.5 + random.nextDouble()),
        h = size * (.5 + random.nextDouble() * .7);
    canvas.drawPath(
      polygon([
        (x, y),
        (x + w * .5, y - h * .5),
        (x + w, y - h * .1),
        (x + w * .8, y + h * .6), //
        (x + w * .3, y + h * .4),
      ]),
      fillOf(tones[i % tones.length]),
    );
  }
}

/// A shelf of layered rock in the grass, lit from the left and dark underneath.
void _ledge(Canvas canvas, Random random, Rect area, int count) {
  final lean = area.left < 640 ? -.2 : .1;
  double line(double x) => area.center.dy + (x - area.center.dx) * lean;
  final half = area.height * .42;
  final top = <(double, double)>[], low = <(double, double)>[];
  for (var x = area.left; x < area.right; x += 7 + random.nextDouble() * 6) {
    final thin = sin((x - area.left) / area.width * pi) * .8 + .2;
    top.add((x, line(x) - half * thin * (.6 + random.nextDouble() * .6)));
    low.add((x + 3, line(x) + half * thin * (.6 + random.nextDouble() * .6)));
  }
  canvas.drawPath(polygon([...top, ...low.reversed]), fillOf(_cliff));
  for (var i = 0; i < count * 2; i++) {
    final x = area.left + random.nextDouble() * area.width * .92;
    final thin = sin((x - area.left) / area.width * pi);
    final up = random.nextDouble() * 1.5 - .8;
    final y = line(x) + up * half * thin;
    final w = 7 + random.nextDouble() * 13, h = 1.6 + random.nextDouble() * 2.6;
    canvas.drawPath(
      polygon([
        (x, y), (x + w * .3, y - h + w * .3 * lean), (x + w, y + w * lean - h * .3), //
        (x + w * .8, y + w * .8 * lean + h * .6), (x + w * .2, y + h * .7),
      ]),
      fillOf(up < -.05 ? (i.isEven ? _lit : 0xC58D88) : (up < .35 ? 0x7E5063 : _dim)),
    );
  }
}

/// The long hill with its cliff and ledges, and Mount Erek far behind.
void _rock(Canvas canvas, Random random) {
  // Mount Erek far off to the left, with the last of its snow.
  canvas.drawPath(
    polygon(const [
      (-120, 226), (-60, 208), (-20, 216), (6, 212), (28, 212), (46, 206), (54, 207), //
      (72, 214), (110, 250), (110, 330), (-120, 330),
    ]),
    fillOf(0xA0587E),
  );
  canvas.drawPath(
    polygon(const [
      (-84, 215), (-60, 208), (-40, 212), (-52, 218), (-62, 214), (-74, 221), //
    ]),
    fillOf(0xFFE0CF),
  );
  canvas.drawPath(
    polygon(const [
      (28, 212),
      (46, 206),
      (54, 207),
      (66, 212),
      (52, 215),
      (44, 211),
      (36, 218),
    ]),
    fillOf(0xFFE0CF),
  );

  final hill = polygon(_crest);
  canvas.drawPath(hill, fillOf(_grass));
  canvas.save();
  canvas.clipPath(hill);
  // Folds of the slope, away from the sun.
  for (final fold in const [
    [
      (840.0, 120.0),
      (1100.0, 60.0),
      (1100.0, 330.0),
      (900.0, 330.0),
      (800.0, 230.0),
      (850.0, 190.0),
    ],
    [(640.0, 200.0), (760.0, 180.0), (800.0, 230.0), (740.0, 260.0), (660.0, 230.0)],
    [(560.0, 260.0), (700.0, 262.0), (800.0, 300.0), (800.0, 340.0), (520.0, 340.0)],
    [(80.0, 214.0), (130.0, 190.0), (150.0, 196.0), (120.0, 226.0), (86.0, 226.0)],
    [(700.0, 124.0), (790.0, 104.0), (850.0, 110.0), (780.0, 136.0), (720.0, 146.0)],
  ]) {
    canvas.drawPath(polygon(fold), fillOf(_dry));
  }
  for (var i = 0; i < 170; i++) {
    final x = 60 + random.nextDouble() * 860, y = 120 + random.nextDouble() * 200;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + 5 + random.nextDouble() * 12, y - 1.6),
      lineOf(i.isEven ? 0xF7C67C : 0xB87239, 1),
    );
  }
  // The cliff under the lower wall, darkest where it turns in.
  canvas.drawPath(
    polygon(const [
      (56, 262), (72, 240), (92, 244), (104, 252), (172, 236), (206, 214), (270, 206), //
      (300, 206), (324, 190), (350, 172), (420, 164), (436, 186), (402, 214), (372, 236),
      (344, 254), (330, 300), (60, 300), (40, 280),
    ]),
    fillOf(_cliff),
  );
  canvas.drawPath(
    polygon(const [
      (276, 208),
      (324, 192),
      (350, 174),
      (424, 166),
      (436, 186),
      (402, 214),
      (372, 236), //
      (344, 254), (322, 262), (304, 250), (298, 226),
    ]),
    fillOf(_dim),
  );
  canvas.drawPath(
    polygon(const [(48, 262), (64, 240), (82, 244), (84, 280), (40, 288)]),
    fillOf(_dim),
  );
  _crag(canvas, random, const Rect.fromLTRB(100, 246, 290, 282), 70, const [
    _lit,
    0x7E5063,
    0xBD8583,
  ], 13);
  _crag(canvas, random, const Rect.fromLTRB(196, 214, 280, 250), 40, const [
    _lit,
    0xBD8583,
    0x86566A,
  ], 12);
  _crag(canvas, random, const Rect.fromLTRB(300, 196, 400, 212), 24, const [
    0x7E5063,
    0x4E2F47,
    0x8E5C6C,
  ], 13);
  _crag(canvas, random, const Rect.fromLTRB(320, 210, 366, 246), 20, const [
    0x7E5063,
    0x4E2F47,
  ], 12);
  canvas.restore();
  // The bands of rock that cross the grass, each at its measured place.
  for (final (l, t, r, b, n, size) in const [
    (0.0, 254.0, 36.0, 276.0, 14, 9.0), (150.0, 196.0, 226.0, 208.0, 16, 9.0), //
    (222.0, 178.0, 300.0, 202.0, 30, 10.0), (326.0, 146.0, 380.0, 164.0, 22, 11.0),
    (300.0, 176.0, 340.0, 194.0, 14, 10.0), (376.0, 134.0, 424.0, 152.0, 16, 9.0),
    (440.0, 116.0, 492.0, 130.0, 16, 10.0), (560.0, 120.0, 640.0, 138.0, 22, 9.0),
    (570.0, 132.0, 580.0, 160.0, 6, 9.0), (648.0, 156.0, 700.0, 172.0, 20, 9.0),
    (674.0, 104.0, 720.0, 114.0, 14, 11.0), (690.0, 118.0, 780.0, 126.0, 18, 8.0),
    (684.0, 132.0, 724.0, 144.0, 12, 12.0), (736.0, 78.0, 830.0, 92.0, 26, 11.0),
    (752.0, 98.0, 800.0, 104.0, 14, 12.0), (738.0, 172.0, 850.0, 186.0, 26, 11.0),
    (850.0, 100.0, 920.0, 116.0, 22, 11.0), (584.0, 184.0, 630.0, 192.0, 12, 8.0),
    (620.0, 198.0, 650.0, 206.0, 8, 8.0), (752.0, 208.0, 816.0, 224.0, 18, 10.0),
    (476.0, 226.0, 510.0, 240.0, 16, 9.0), (510.0, 212.0, 545.0, 232.0, 12, 8.0),
    (550.0, 200.0, 578.0, 212.0, 8, 7.0), (520.0, 238.0, 600.0, 252.0, 20, 9.0),
    (600.0, 234.0, 690.0, 250.0, 26, 9.0), (476.0, 252.0, 566.0, 276.0, 28, 11.0),
    (830.0, 74.0, 930.0, 82.0, 20, 8.0),
  ]) {
    _ledge(canvas, random, Rect.fromLTRB(l, t, r, b), (n / 2 + size / 3).round());
  }
}

/// The walls that ring the rock: the upper one step by step, the long lower one with its
/// half-fallen tower, and the minaret stub of the castle mosque.
void _walls(Canvas canvas, Random random) {
  void wall(List<(double, double)> points, int tone) {
    final path = polygon(points);
    canvas.drawPath(path, fillOf(tone));
    final box = path.getBounds();
    canvas.save();
    canvas.clipPath(path);
    for (var y = box.top + 3; y < box.bottom; y += 3.6) {
      canvas.drawLine(
        Offset(box.left, y + 1),
        Offset(box.right, y),
        Paint()
          ..color = const Color(0x2E3A1830)
          ..strokeWidth = .8,
      );
    }
    canvas.restore();
  }

  wall(const [
    (158, 160),
    (164, 157),
    (196, 154),
    (196, 160),
    (180, 164),
    (160, 167),
  ], _brick);
  wall(const [
    (110, 198), (112, 187), (120, 181), (134, 179), (136, 174), (150, 173), (152, 184), //
    (134, 191),
  ], _brickDim);
  wall(const [
    (150, 185), (152, 173), (162, 172), (164, 184), (172, 173), (206, 170), (207, 178), //
    (174, 191), (166, 186),
  ], _brick);
  canvas.drawPath(
    polygon(const [(164, 172), (174, 172), (174, 191), (166, 186)]),
    fillOf(_dim),
  );
  wall(const [
    (190, 170), (200, 156), (216, 153), (214, 168), (206, 172), //
  ], _brickDim);
  wall(const [
    (214, 168), (224, 154), (262, 146), (290, 140), (292, 156), (276, 160), (240, 164), //
  ], _brickDim);
  canvas.drawPath(
    polygon(const [(288, 140), (298, 132), (298, 146), (291, 156)]),
    fillOf(_brick),
  );
  wall(const [
    (321, 144), (330, 135), (398, 126), (424, 126), (420, 134), (366, 138), (330, 144), //
  ], _brickDim);
  // The square keep behind.
  wall(const [(356, 126), (362, 117), (372, 114), (372, 126)], _brickDim);
  wall(const [
    (372, 126), (372, 114), (386, 115), (387, 113.5), (398, 114.5), (399, 127), //
  ], 0xEDB586);
  for (final x in const [378.0, 385.0, 392.0]) {
    canvas.drawRect(Rect.fromLTWH(x, 119, 1.8, 1.8), fillOf(_dim));
  }
  // The minaret.
  canvas.drawPath(
    polygon(const [(251, 144), (252.3, 128), (257, 128), (258, 144)]),
    fillOf(0xF4B98A),
  );
  canvas.drawPath(
    polygon(const [(252.8, 128), (253.2, 121), (255.8, 121), (256.4, 128)]),
    fillOf(0xF4B98A),
  );
  canvas.drawPath(
    polygon(const [(255, 121), (255.8, 121), (258, 144), (255, 144)]),
    fillOf(_brickDim),
  );
  canvas.drawRect(const Rect.fromLTRB(251.6, 127, 257.6, 128.6), fillOf(_brickDim));

  // Lower left: two round towers and the wall that joins them.
  wall(const [
    (66, 240),
    (67, 214),
    (70, 213),
    (77, 216),
    (78, 232),
    (74, 238),
  ], _brickDim);
  canvas.drawPath(
    polygon(const [(66, 238), (67, 215), (70, 214), (70, 238)]),
    fillOf(_brick),
  );
  wall(const [(78, 226), (90, 236), (92, 246), (76, 236)], _brickDim);
  wall(const [(89, 262), (91, 241), (99, 240), (100, 262), (94, 270)], _brickDim);
  canvas.drawPath(
    polygon(const [(89, 262), (91, 241), (93.5, 241), (92.5, 266)]),
    fillOf(_brick),
  );
  wall(const [
    (100, 244), (118, 237), (134, 231), (134, 238), (150, 226), (172, 219), (173, 235), //
    (134, 243), (102, 254),
  ], _brick);
  wall(const [(242, 214), (272, 208), (274, 220), (246, 222)], _brick);
  wall(const [
    (314, 206),
    (330, 192),
    (352, 186),
    (352, 194),
    (336, 208),
    (318, 212),
  ], _brick);
  // The long lower wall.
  wall(const [
    (350, 173), (380, 168), (404, 165), (426, 160), (428, 190), (418, 196), (410, 182), //
    (392, 188), (380, 186), (352, 194),
  ], _brickDim);
  wall(const [
    (436, 164), (470, 162), (500, 159), (550, 154), (550, 163), (512, 167), (470, 175), //
    (434, 188),
  ], _brickDim);
  canvas.drawPath(
    polygon(const [
      (436, 164),
      (470, 162),
      (500, 159),
      (550, 154),
      (550, 156),
      (500, 162),
      (470, 165), //
      (436, 167),
    ]),
    fillOf(_brick),
  );
  // Its tower, open at the top.
  wall(const [
    (420, 164), (424, 152), (428, 149), (428, 139), (430, 135), (433, 138), (437, 136), //
    (439, 140), (439, 150), (447, 155), (446, 164), (436, 166), (433, 182), (426, 186),
  ], _brick);
  canvas.drawPath(archway(434, 147, 2.6, 6), fillOf(_dim));
  canvas.drawPath(
    polygon(const [(420, 164), (424, 152), (428, 149), (429, 184), (424, 186)]),
    fillOf(_brickDim),
  );
}

/// The citadel on the crest: tall ribbed towers of mud brick, worn by rain into fingers.
void _towers(Canvas canvas) {
  canvas.drawPath(
    polygon(const [
      (462, 160), (468, 142), (484, 134), (489, 112), (500, 100), (518, 92), (552, 92), //
      (580, 98), (592, 122), (574, 142), (548, 152), (500, 158),
    ]),
    fillOf(_cliff),
  );
  final random = Random(4);
  canvas.save();
  canvas.clipPath(
    polygon(const [
      (462, 160),
      (468, 142),
      (484, 134),
      (489, 112),
      (500, 104),
      (552, 108),
      (580, 104), //
      (592, 122), (574, 142), (548, 152), (500, 158),
    ]),
  );
  _crag(canvas, random, const Rect.fromLTRB(468, 120, 580, 154), 56, const [
    _lit,
    _dim,
    0xBD8583,
  ], 11);
  canvas.restore();
  // The lower wall that climbs to them.
  canvas.drawPath(
    polygon(const [
      (488, 116), (490, 104), (502, 98), (504, 94), (520, 88), (520, 104), (506, 108), //
    ]),
    fillOf(_brickDim),
  );
  canvas.drawPath(
    polygon(const [(486, 140), (492, 122), (516, 114), (516, 130), (500, 142)]),
    fillOf(_brick),
  );
  void tower(List<(double, double)> outline, double shade, double rib) {
    final path = polygon(outline);
    canvas.drawPath(path, fillOf(_brick));
    final box = path.getBounds();
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      Rect.fromLTRB(box.left + box.width * shade, box.top, box.right, box.bottom),
      fillOf(0x94604F),
    );
    canvas.drawRect(
      Rect.fromLTRB(box.left, box.top, box.left + box.width * .22, box.bottom),
      fillOf(0xEDB586),
    );
    for (var y = box.top + 5; y < box.bottom; y += rib) {
      canvas.drawLine(
        Offset(box.left, y),
        Offset(box.right, y),
        Paint()
          ..color = const Color(0x383A1830)
          ..strokeWidth = .8,
      );
    }
    canvas.restore();
  }

  tower(
    const [(540, 112), (541, 78), (546, 66), (550, 65), (554, 69), (555, 86), (556, 112)],
    .5,
    3,
  );
  tower(
    const [(519, 98), (521, 80), (523, 66), (527, 64.5), (531, 67), (532, 98)],
    .6,
    3,
  );
  tower(
    const [(530, 104), (531, 70), (533, 67), (540, 68), (541, 72), (541, 104)],
    .56,
    3,
  );
  tower(const [(540, 100), (540.5, 68), (546, 67.5), (547, 74), (547, 100)], .5, 3);
  canvas.drawRect(const Rect.fromLTRB(531.4, 70, 532.8, 96), fillOf(_dim));
  canvas.drawRect(const Rect.fromLTRB(540.2, 70, 541.6, 98), fillOf(_dim));
  tower(
    const [(552, 112), (554, 92), (558, 83), (562, 79), (566, 84), (568, 96), (568, 112)],
    .55,
    3,
  );
  tower(
    const [
      (567, 110),
      (569, 92),
      (570, 84),
      (573.5, 81),
      (577, 84),
      (580, 98),
      (582, 112),
    ],
    .55,
    3,
  );
  tower(
    const [(517, 128), (519, 95), (523, 91.5), (530, 91.5), (534, 95), (535, 128)],
    .6,
    3,
  );
  canvas.drawPath(
    polygon(const [
      (556, 132),
      (560, 116),
      (572, 108),
      (582, 110),
      (592, 122),
      (580, 126),
      (568, 134), //
    ]),
    fillOf(_lit),
  );
}

/// Leaves scattered over an oval, the lighter ones to the top and left.
void _tuft(
  Canvas canvas,
  Random random,
  double x,
  double y,
  double w,
  double h,
  List<int> tones,
  int count, {
  double leaf = 9,
}) {
  for (var i = 0; i < count; i++) {
    final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble());
    final at = Offset(x + cos(a) * d * w * .5, y + sin(a) * d * h * .5);
    // Lighter leaves gather on top and to the left, where the light falls.
    final up = (y - at.dy) / h + (x - at.dx) / w + (random.nextDouble() - .5) * .7;
    canvas.drawOval(
      Rect.fromCenter(center: at, width: leaf * 1.6, height: leaf),
      fillOf(tones[up > .34 ? 2 : (up > -.1 ? 1 : 0)]),
    );
  }
}

const _poplar = [0x22372F, 0x2F4C39, 0x48684A];
const _willow = [0x35473B, 0x5F7356, 0x9FAE86];
const _green = [0x28402F, 0x456238, 0x7E9552];

/// Poplars before the cliff and round silver willows along the brook.
void _trees(Canvas canvas, Random random) {
  canvas.drawPath(
    polygon(const [
      (-200, 300),
      (60, 288),
      (200, 284),
      (330, 290),
      (480, 300),
      (620, 312),
      (800, 306), //
      (1100, 290), (1100, 420), (-200, 420),
    ]),
    fillOf(0x3F5138),
  );
  canvas.drawPath(
    polygon(const [
      (306, 320),
      (420, 306),
      (600, 306),
      (640, 318),
      (600, 336),
      (300, 340),
    ]),
    fillOf(0xD59A55),
  );
  for (final (x, top, foot, w) in const [
    (28.0, 268.0, 290.0, 10.0), (72.0, 262.0, 290.0, 9.0), (208.0, 246.0, 284.0, 22.0), //
    (226.0, 244.0, 284.0, 18.0), (241.0, 256.0, 290.0, 16.0), (252.0, 232.0, 290.0, 13.0),
    (264.0, 232.0, 290.0, 13.0), (276.0, 226.0, 290.0, 13.0), (289.0, 222.0, 290.0, 18.0),
    (313.0, 250.0, 310.0, 24.0), (333.0, 238.0, 312.0, 12.0), (363.0, 215.0, 256.0, 22.0),
    (386.0, 212.0, 248.0, 20.0), (363.0, 256.0, 312.0, 24.0), (387.0, 250.0, 312.0, 22.0),
    (416.0, 208.0, 294.0, 22.0), (465.0, 186.0, 266.0, 23.0),
  ]) {
    canvas.drawRect(Rect.fromLTRB(x - 1, foot - 14, x + 1, foot + 6), fillOf(0x4A2C3A));
    final mid = (top + foot) / 2, count = ((foot - top) * w / 22).round();
    canvas.drawOval(
      Rect.fromLTRB(x - w * .42, top + 3, x + w * .42, foot),
      fillOf(_poplar[0]),
    );
    _tuft(canvas, random, x, mid, w, foot - top, _poplar, count + 12, leaf: 5);
  }
  for (final (x, y, w, h, n, tones) in const [
    (10.0, 304.0, 60.0, 44.0, 60, _green), (60.0, 312.0, 74.0, 56.0, 80, _willow), //
    (116.0, 310.0, 74.0, 66.0, 90, _green), (176.0, 308.0, 70.0, 64.0, 90, _willow),
    (268.0, 320.0, 92.0, 76.0, 120, _willow), (218.0, 330.0, 80.0, 60.0, 90, _green),
    (156.0, 340.0, 50.0, 46.0, 50, _willow), (232.0, 348.0, 40.0, 50.0, 46, _green),
    (478.0, 310.0, 120.0, 92.0, 160, _willow), (548.0, 336.0, 82.0, 60.0, 90, _willow),
    (404.0, 354.0, 90.0, 76.0, 120, _willow), (448.0, 338.0, 60.0, 60.0, 60, _green),
    (690.0, 330.0, 124.0, 112.0, 190, _willow), (752.0, 300.0, 100.0, 90.0, 130, _green),
    (880.0, 290.0, 180.0, 190.0, 300, _green), (960.0, 300.0, 120.0, 180.0, 150, _green),
    (-60.0, 312.0, 100.0, 70.0, 90, _green),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y + h * .06), width: w * .92, height: h * .9),
      fillOf(tones[0]),
    );
    _tuft(canvas, random, x, y, w, h, tones, n);
  }
}

/// The meadow with its brook, a flock of geese, a girl who minds them, and a white cat.
void _meadow(Canvas canvas, Random random) {
  canvas.drawPath(
    polygon(const [
      (-200, 352),
      (60, 350),
      (220, 362),
      (360, 384),
      (560, 382),
      (690, 378),
      (820, 374), //
      (1100, 372), (1100, 1000), (-200, 1000),
    ]),
    fillOf(0x6F8A3E),
  );
  // Reeds in front of the willows.
  for (var i = 0; i < 210; i++) {
    final x = 224 + random.nextDouble() * 660;
    final h = 9 + random.nextDouble() * 15;
    canvas.drawLine(
      Offset(x, 390 + random.nextDouble() * 4),
      Offset(x + (random.nextDouble() - .5) * 6, 390 - h),
      lineOf(const [0x8FA64A, 0x4F6B34, 0xB5B85C][i % 3], 1.6),
    );
  }
  Path strip(double top, double bend) => Path()
    ..moveTo(-200, top)
    ..cubicTo(100, top - bend, 340, top + bend, 560, top)
    ..cubicTo(740, top - bend, 900, top + bend, 1100, top)
    ..lineTo(1100, 1000)
    ..lineTo(-200, 1000)
    ..close();
  canvas.drawPath(strip(398, 7), fillOf(0x8FA64A));
  canvas.drawPath(strip(424, -9), fillOf(0x7B9440));
  // The brook, which takes its colour from the sky.
  canvas.drawPath(
    Path()
      ..moveTo(1100, 428)
      ..cubicTo(860, 424, 700, 440, 600, 446)
      ..cubicTo(450, 456, 420, 474, 520, 492)
      ..cubicTo(640, 514, 700, 540, 640, 620)
      ..lineTo(420, 620)
      ..cubicTo(500, 560, 470, 530, 380, 506)
      ..cubicTo(270, 474, 330, 446, 560, 436)
      ..cubicTo(720, 428, 900, 416, 1100, 418)
      ..close(),
    fillOf(0x4E6330),
  );
  canvas.drawPath(
    Path()
      ..moveTo(1100, 425)
      ..cubicTo(860, 422, 700, 438, 598, 444)
      ..cubicTo(440, 453, 408, 474, 508, 494)
      ..cubicTo(624, 516, 680, 544, 620, 620)
      ..lineTo(440, 620)
      ..cubicTo(520, 560, 480, 526, 392, 504)
      ..cubicTo(290, 474, 344, 448, 562, 439)
      ..cubicTo(720, 431, 900, 420, 1100, 421)
      ..close(),
    fillOf(0xE98A72),
  );
  for (final (x, y, w, c) in const [
    (372.0, 474.0, 56.0, 0xFFC79A),
    (410.0, 462.0, 80.0, 0xB04A6E),
    (440.0, 500.0, 60.0, 0xFFC79A), //
    (680.0, 434.0, 60.0, 0xB04A6E), (420.0, 488.0, 36.0, 0xFFC79A),
  ]) {
    canvas.drawLine(
      Offset(x, y),
      Offset(x + w, y),
      lineOf(c, 2)..strokeCap = StrokeCap.round,
    );
  }
  for (var i = 0; i < 240; i++) {
    final x = -40 + random.nextDouble() * 960, y = 402 + random.nextDouble() * 150;
    if (y > 418 && x > 290 && x < 700) continue;
    final h = 3 + (y - 390) * .06;
    canvas.drawPath(
      polygon([
        (x - 1.6, y),
        (x - 3, y - h),
        (x, y - h * .4),
        (x + 3, y - h),
        (x + 1.6, y),
      ]),
      fillOf(i.isEven ? 0xA9B955 : 0x56702F),
    );
    if (i % 5 == 0) {
      canvas.drawCircle(
        Offset(x + 6, y - h),
        1.5 + (y - 400) * .006,
        fillOf(i % 10 == 0 ? 0xFFF1DC : 0xF0688A),
      );
    }
  }
  for (final (x, y, s, left) in const [
    (250.0, 430.0, .8, false), (276.0, 434.0, .84, false), (300.0, 428.0, .78, true), //
    (222.0, 440.0, .9, false), (330.0, 442.0, .9, false), (268.0, 452.0, 1.0, true),
    (392.0, 470.0, .9, true), (424.0, 480.0, .95, true),
  ]) {
    _goose(canvas, x, y, s, left: left, swims: x > 380);
  }
  drawPerson(canvas, 194, 452, 48, 0x3E1236, dress: true);
  canvas.drawPath(
    polygon(const [(189, 411.5), (199, 411.5), (201, 424), (194, 428), (187, 424)]),
    fillOf(0xFFE0CF),
  );
  canvas.drawLine(const Offset(202, 430), const Offset(214, 406), lineOf(0x5B2F2A, 1.8));
  drawPerson(canvas, 640, 420, 34, 0x3E1236);
  drawPerson(canvas, 655, 421, 26, 0x9C2F4F, dress: true);
  _cat(canvas, 596, 484);
  // Flags and tall grass on the near bank.
  for (final (x, n) in const [
    (120.0, 34),
    (740.0, 34),
    (20.0, 24),
    (850.0, 24),
    (250.0, 16),
  ]) {
    for (var i = 0; i < n; i++) {
      final lean = (i - n / 2) / n, h = 40 + random.nextDouble() * 46;
      final foot = x + lean * 90, tip = Offset(foot + lean * 44, 580 - h);
      canvas.drawPath(
        Path()
          ..moveTo(foot - 3, 590)
          ..quadraticBezierTo(foot - 1, 580 - h * .5, tip.dx, tip.dy)
          ..quadraticBezierTo(foot + 4, 580 - h * .5, foot + 4, 590)
          ..close(),
        fillOf(const [0x3C5229, 0x56702F, 0x28402F][i % 3]),
      );
      if (i % 7 == 3) {
        for (final (dx, dy, c) in const [
          (-5.0, 2.0, 0x7C4AA8),
          (5.0, 2.0, 0x7C4AA8),
          (0.0, -5.0, 0xA878D0),
          (0.0, 4.0, 0xFFC94E), //
        ]) {
          canvas.drawOval(
            Rect.fromCenter(center: tip + Offset(dx, dy), width: 8, height: 10),
            fillOf(c),
          );
        }
      }
    }
  }
}

/// A goose, on its feet or swimming.
void _goose(
  Canvas canvas,
  double x,
  double y,
  double s, {
  bool left = false,
  bool swims = false,
}) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(left ? -s : s, s);
  if (!swims) {
    canvas
      ..drawLine(const Offset(-1, -4), const Offset(-1, 0), lineOf(0xE88A2E, 1.5))
      ..drawLine(const Offset(3, -4), const Offset(3, 0), lineOf(0xE88A2E, 1.5));
  }
  canvas
    ..drawPath(
      Path()
        ..moveTo(-14, -12)
        ..quadraticBezierTo(-8, -17, 2, -15)
        ..quadraticBezierTo(7, -15, 7, -25)
        ..quadraticBezierTo(8, -30, 12, -29)
        ..quadraticBezierTo(15, -27, 12, -23)
        ..quadraticBezierTo(12, -14, 11, -9)
        ..quadraticBezierTo(6, -2, -4, -3)
        ..quadraticBezierTo(-11, -4, -14, -12),
      fillOf(0xFFF4E6),
    )
    ..drawPath(
      Path()
        ..moveTo(-12, -11)
        ..quadraticBezierTo(-4, -13, 4, -9)
        ..quadraticBezierTo(-4, -4, -12, -11),
      fillOf(0xDDB8B0),
    )
    ..drawPath(polygon(const [(13, -28), (18, -25.5), (13, -24.5)]), fillOf(0xE88A2E))
    ..restore();
}

/// The white cat of Wan, sitting with its back half turned.
void _cat(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y)
    ..drawOval(
      const Rect.fromLTRB(-20, -4, 30, 3),
      Paint()..color = const Color(0x33203010),
    )
    ..drawPath(
      Path()
        ..moveTo(12, -2)
        ..quadraticBezierTo(34, 2, 32, -12)
        ..quadraticBezierTo(31, -20, 25, -17)
        ..quadraticBezierTo(27, -8, 12, -9)
        ..close(),
      fillOf(0xF0BE8C),
    )
    ..drawPath(
      Path()
        ..moveTo(-13, 0)
        ..quadraticBezierTo(-15, -16, -9, -25)
        ..lineTo(5, -26)
        ..quadraticBezierTo(17, -16, 15, 0)
        ..close(),
      fillOf(0xFFF8EE),
    )
    ..drawPath(
      Path()
        ..moveTo(6, -24)
        ..quadraticBezierTo(17, -16, 15, 0)
        ..lineTo(6, 0)
        ..quadraticBezierTo(10, -12, 3, -22)
        ..close(),
      fillOf(0xE6C4B8),
    )
    ..drawOval(const Rect.fromLTRB(-13, -40, 5, -24), fillOf(0xFFF8EE))
    ..drawPath(polygon(const [(-13, -34), (-13, -45), (-6, -39)]), fillOf(0xF0BE8C))
    ..drawPath(polygon(const [(5, -34), (5, -45), (-2, -39)]), fillOf(0xF0BE8C))
    ..restore();
}

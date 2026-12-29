import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Heskif before the flood, at dawn: the minaret with its storks, the cliff with the small
/// palace, the caves, the houses above the river and the broken pier of the old bridge.
void heskif(Canvas canvas) {
  drawSky(canvas, 0xF3C9C0, 0xF9DECB, 0xF6B79A);
  drawCloud(canvas, 290, -1018, 250, const Color(0x40FFFFFF));
  drawCloud(canvas, -340, -890, 230, const Color(0x33FFFFFF));
  drawCloud(canvas, 370, -560, 240, const Color(0x40FFFFFF));
  drawCloud(canvas, -430, -470, 230, const Color(0x73FFF4E6));
  drawCloud(canvas, 60, -402, 250, const Color(0x8CFFF4E6));
  // Storks coming home.
  drawBirds(canvas, const Color(0xFF6B3B45), const [
    (-62, -424, 48),
    (-6, -440, 36),
    (44, -420, 30),
    (-270, -1034, 44),
    (-222, -1058, 32), //
    (300, -424, 26),
  ]);
  final random = Random(1409);

  // Measured on the photograph, whose pixels are the units from here on: the minaret
  // stands at 403 from 113 to 296, the cliff's corner is at 582, the pier at 789 to 960.
  canvas
    ..save()
    ..scale(.98)
    ..translate(-590, -480);
  _cliffs(canvas, random);
  _village(canvas, random);
  canvas.drawRect(const Rect.fromLTRB(-300, 424, 1500, 1600), fillOf(0x6FA39C));
  _promontory(canvas, random);
  _bank(canvas, random);
  _water(canvas, random);
  _pier(canvas, random);
  canvas.translate(0, -44);
  _near(canvas, random);
  canvas.restore();
}

/// Short level strokes, the layers of the limestone.
void _strata(Canvas canvas, Random random, Path within, Rect area, int color, int count) {
  canvas.save();
  canvas.clipPath(within);
  for (var i = 0; i < count; i++) {
    final x = area.left + random.nextDouble() * area.width;
    final y = area.top + random.nextDouble() * area.height;
    final w = 10 + random.nextDouble() * 34;
    canvas.drawPath(
      polygon([
        (x, y), (x + w * .5, y - 1.8), (x + w, y - .5), (x + w * .6, y + 1.8), //
      ]),
      fillOf(color),
    );
  }
  canvas.restore();
}

/// Tall stains and clefts that run down a cliff.
void _streaks(
  Canvas canvas,
  Random random,
  Path within,
  Rect area,
  List<int> tones,
  int count,
) {
  canvas.save();
  canvas.clipPath(within);
  for (var i = 0; i < count; i++) {
    final x = area.left + random.nextDouble() * area.width;
    final y = area.top + random.nextDouble() * area.height * .7;
    final h = area.height * (.15 + random.nextDouble() * .4);
    final w = 4 + random.nextDouble() * 12;
    canvas.drawPath(
      polygon([
        (x, y), (x + w, y + h * .1), (x + w * .8, y + h * .7), (x + w * .2, y + h), //
        (x - w * .3, y + h * .5),
      ]),
      fillOf(tones[i % tones.length]),
    );
  }
  canvas.restore();
}

/// The great cliff behind the town, with its caves and clefts.
void _cliffs(Canvas canvas, Random random) {
  canvas.drawPath(
    polygon(const [
      (-300, 110), (-120, 92), (0, 87), (60, 90), (112, 87), (178, 95), (206, 112), //
      (300, 130), (425, 106), (480, 112), (552, 126), (640, 126), (690, 121), (760, 140),
      (760, 300), (-300, 300),
    ]),
    fillOf(0xDFA7A2),
  );
  // The gorge wall between the two cliffs, crowned with ruins.
  final middle = polygon(const [
    (480, 145), (498, 135), (502, 123), (512, 123), (516, 130), (533, 129), (545, 121), //
    (560, 123), (580, 117), (600, 118), (600, 330), (480, 330),
  ]);
  canvas.drawPath(middle, fillOf(0xD0958A));
  _strata(canvas, random, middle, const Rect.fromLTRB(480, 125, 600, 300), 0xB67C74, 40);
  _strata(canvas, random, middle, const Rect.fromLTRB(480, 140, 600, 300), 0xE5B2A2, 26);

  // The left cliff: dry grass on its back, a face of grey and rose under it.
  final left = polygon(const [
    (-300, 176), (0, 148), (58, 138), (110, 134), (150, 128), (178, 114), (214, 110), //
    (250, 105), (300, 101), (345, 101), (392, 103), (424, 108), (455, 118), (480, 132),
    (496, 152), (516, 182), (526, 206), (522, 230), (528, 250), (544, 264), (560, 300),
    (560, 400), (-300, 400),
  ]);
  canvas.drawPath(left, fillOf(0xB37B77));
  canvas.save();
  canvas.clipPath(left);
  canvas.drawPath(
    polygon(const [
      (-300, 170), (0, 146), (110, 132), (180, 111), (300, 98), (424, 106), (470, 126), //
      (440, 120), (390, 114), (330, 110), (250, 118), (190, 124), (150, 140), (90, 148),
      (20, 168), (-300, 214),
    ]),
    fillOf(0xE8B884),
  );
  for (final (points, tone) in const [
    (
      [(143.0, 142.0), (176.0, 136.0), (186.0, 168.0), (150.0, 168.0), (134.0, 166.0)],
      0xE4B0A0,
    ),
    (
      [
        (180.0, 126.0),
        (250.0, 120.0),
        (300.0, 114.0),
        (380.0, 116.0),
        (388.0, 146.0),
        (300.0, 148.0),
        (210.0, 150.0),
      ],
      0x99656A,
    ),
    ([(300.0, 200.0), (330.0, 214.0), (338.0, 250.0), (300.0, 246.0)], 0xD9A093),
    ([(226.0, 212.0), (280.0, 212.0), (284.0, 240.0), (230.0, 244.0)], 0xCF968A),
    (
      [
        (330.0, 150.0),
        (376.0, 158.0),
        (392.0, 190.0),
        (390.0, 226.0),
        (350.0, 214.0),
        (334.0, 180.0),
      ],
      0xC98E84,
    ),
    ([(410.0, 120.0), (426.0, 170.0), (424.0, 240.0), (412.0, 250.0)], 0xE4B0A0),
    (
      [
        (430.0, 124.0),
        (470.0, 134.0),
        (498.0, 160.0),
        (504.0, 200.0),
        (470.0, 196.0),
        (440.0, 170.0),
      ],
      0xD2978A,
    ),
    (
      [(440.0, 176.0), (476.0, 204.0), (470.0, 250.0), (436.0, 236.0), (428.0, 206.0)],
      0x9A666B,
    ),
    (
      [(480.0, 204.0), (512.0, 200.0), (520.0, 230.0), (500.0, 250.0), (478.0, 236.0)],
      0xA8706F,
    ),
    (
      [(496.0, 152.0), (516.0, 182.0), (526.0, 206.0), (522.0, 232.0), (510.0, 200.0)],
      0x855560,
    ),
  ]) {
    canvas.drawPath(polygon(points), fillOf(tone));
  }
  canvas.restore();
  _strata(canvas, random, left, const Rect.fromLTRB(150, 120, 520, 260), 0x8E5C62, 60);
  _strata(canvas, random, left, const Rect.fromLTRB(150, 130, 520, 250), 0xDDA798, 40);
  drawBushes(canvas, random, 0x76813F, 9, const Rect.fromLTRB(208, 102, 290, 108), 4);
  drawBushes(canvas, random, 0x76813F, 6, const Rect.fromLTRB(384, 100, 428, 106), 4);

  // The great right cliff, with the small palace on its corner.
  final right = polygon(const [
    (560, 420), (566, 330), (580, 300), (583, 260), (582, 200), (584, 140), (592, 128), //
    (612, 125), (632, 128), (644, 138), (672, 132), (700, 113), (745, 95), (782, 93),
    (815, 98),
    (840, 101),
    (880, 95),
    (892, 92),
    (903, 88),
    (916, 92),
    (926, 96),
    (946, 93),
    (975, 97), (1006, 98), (1010, 88), (1018, 98), (1060, 112), (1130, 128), (1240, 150),
    (1500, 190), (1500, 440), (560, 440),
  ]);
  canvas.drawPath(right, fillOf(0xC48A80));
  canvas.save();
  canvas.clipPath(right);
  for (final (points, tone) in const [
    // Grass on the crown and broken ground under it.
    (
      [
        (640.0, 140.0),
        (700.0, 108.0),
        (780.0, 88.0),
        (815.0, 98.0),
        (812.0, 108.0),
        (750.0, 112.0),
        (700.0, 134.0),
        (660.0, 146.0),
      ],
      0xE8B884,
    ),
    (
      [
        (820.0, 108.0),
        (900.0, 104.0),
        (1000.0, 108.0),
        (1240.0, 152.0),
        (1240.0, 164.0),
        (980.0, 122.0),
        (850.0, 122.0),
      ],
      0xDDA67E,
    ),
    (
      [(748.0, 108.0), (810.0, 108.0), (816.0, 128.0), (770.0, 148.0), (746.0, 140.0)],
      0x9F6A6C,
    ),
    (
      [
        (812.0, 118.0),
        (960.0, 122.0),
        (1100.0, 140.0),
        (1100.0, 152.0),
        (940.0, 134.0),
        (820.0, 134.0),
      ],
      0xA8716F,
    ),
    // The pale corner that catches the first light.
    (
      [
        (583.0, 178.0),
        (622.0, 178.0),
        (634.0, 200.0),
        (652.0, 214.0),
        (654.0, 300.0),
        (650.0, 322.0),
        (600.0, 330.0),
        (560.0, 350.0),
        (566.0, 326.0),
        (582.0, 300.0),
      ],
      0xF0C3AC,
    ),
    (
      [(566.0, 326.0), (640.0, 318.0), (684.0, 330.0), (686.0, 392.0), (560.0, 400.0)],
      0xDDA795,
    ),
    // Shaded folds.
    (
      [(626.0, 172.0), (660.0, 150.0), (674.0, 170.0), (662.0, 210.0), (640.0, 208.0)],
      0xA36C6C,
    ),
    (
      [(676.0, 160.0), (712.0, 180.0), (716.0, 230.0), (690.0, 260.0), (664.0, 236.0)],
      0xAE7673,
    ),
    (
      [
        (740.0, 150.0),
        (800.0, 144.0),
        (802.0, 250.0),
        (790.0, 300.0),
        (752.0, 300.0),
        (748.0, 230.0),
      ],
      0xB57D77,
    ),
    (
      [(868.0, 150.0), (900.0, 140.0), (912.0, 260.0), (906.0, 340.0), (884.0, 260.0)],
      0xD49C8E,
    ),
    ([(940.0, 140.0), (1010.0, 146.0), (1020.0, 400.0), (950.0, 400.0)], 0xB57D77),
    ([(1080.0, 150.0), (1140.0, 150.0), (1150.0, 300.0), (1100.0, 390.0)], 0xD49C8E),
    ([(1200.0, 160.0), (1500.0, 200.0), (1500.0, 420.0), (1230.0, 420.0)], 0xB57D77),
  ]) {
    canvas.drawPath(polygon(points), fillOf(tone));
  }
  canvas.restore();
  _streaks(
    canvas,
    random,
    right,
    const Rect.fromLTRB(740, 140, 1300, 390), //
    const [0xCF968A, 0xB37B77, 0xDBA697, 0xAB7472],
    70,
  );
  _strata(canvas, random, right, const Rect.fromLTRB(584, 182, 650, 270), 0xC98F82, 34);
  _strata(canvas, random, right, const Rect.fromLTRB(660, 160, 1300, 390), 0xA56E6E, 60);
  // The two long clefts, and the caves.
  const dark = 0x5B3440;
  canvas.drawPath(
    polygon(const [
      (680, 158),
      (676, 176),
      (671, 196),
      (664, 210),
      (658, 232),
      (655, 252),
      (656, 276), //
      (658, 298), (653, 298), (652, 270), (653, 240), (659, 214), (666, 200), (672, 176),
    ]),
    fillOf(0x7B4A52),
  );
  canvas.drawPath(
    polygon(const [
      (726, 166),
      (732, 163),
      (730, 180),
      (718, 192),
      (724, 206),
      (738, 222),
      (746, 242), //
      (748, 262), (744, 282), (737, 298), (741, 308), (736, 309), (731, 300), (738, 274),
      (740, 256), (734, 232), (720, 210), (711, 192), (722, 180),
    ]),
    fillOf(0x7B4A52),
  );
  canvas.drawPath(
    polygon(const [
      (750, 312),
      (756, 326),
      (764, 340),
      (782, 346),
      (790, 352),
      (770, 350),
      (758, 342), //
    ]),
    fillOf(0x7B4A52),
  );
  canvas.drawPath(
    polygon(const [(902, 150), (908, 200), (911, 232), (906, 200)]),
    fillOf(0x8E5C62),
  );
  for (final (x, y, w, h) in const [
    (660.0, 274.0, 11.0, 8.0), (755.0, 138.0, 11.0, 5.0), (776.0, 134.0, 13.0, 4.0), //
    (858.0, 126.0, 12.0, 4.0), (902.0, 126.0, 6.0, 5.0), (918.0, 126.0, 8.0, 7.0),
    (770.0, 262.0, 14.0, 5.0), (783.0, 263.0, 3.0, 6.0), (644.0, 310.0, 11.0, 9.0),
    (590.0, 340.0, 16.0, 6.0), (706.0, 366.0, 26.0, 18.0), (756.0, 350.0, 9.0, 22.0),
    (802.0, 240.0, 10.0, 9.0), (556.0, 272.0, 9.0, 5.0), (532.0, 272.0, 8.0, 5.0),
    (1040.0, 150.0, 8.0, 5.0), (1090.0, 156.0, 9.0, 5.0), (984.0, 128.0, 7.0, 5.0),
  ]) {
    canvas.drawPath(archway(x + w / 2, y + h, w, h, pointed: false), fillOf(dark));
  }
  // The small palace: warm masonry down to a ragged line on the rock.
  canvas.drawPath(
    polygon(const [
      (584, 178),
      (583, 140),
      (591, 128),
      (604, 125),
      (618, 125),
      (632, 129),
      (643, 139), //
      (640, 150), (630, 160), (622, 168), (618, 178), (602, 180),
    ]),
    fillOf(0xDB9C72),
  );
  canvas.drawPath(
    polygon(const [
      (620, 125),
      (632, 129),
      (643, 139),
      (640, 150),
      (630, 160),
      (622, 168),
      (621, 146), //
    ]),
    fillOf(0xB27668),
  );
  for (final y in const [138.0, 146.0, 154.0, 162.0, 170.0]) {
    canvas.drawLine(Offset(585, y), Offset(620, y), lineOf(0xC4865F, 1));
  }
  canvas.drawRect(const Rect.fromLTRB(597, 152, 602, 157), fillOf(dark));
  canvas.drawRect(const Rect.fromLTRB(626, 153, 628.5, 157), fillOf(dark));
  // The ruined fort on the crown.
  canvas.drawPath(
    polygon(const [
      (893, 116), (893, 96), (903, 88), (914, 92), (916, 104), (912, 104), (911, 116), //
    ]),
    fillOf(0xC98B70),
  );
  canvas.drawRect(const Rect.fromLTRB(933, 95, 956, 116), fillOf(0xD29A7E));
}

/// One small house with its windows.
void _house(
  Canvas canvas,
  double x,
  double y,
  double w,
  double h,
  int wall, {
  List<(double, double)> windows = const [],
  double win = 5,
}) {
  canvas.drawRect(Rect.fromLTWH(x, y, w, h), fillOf(wall));
  canvas.drawRect(
    Rect.fromLTWH(x + w * .74, y, w * .26, h),
    Paint()..color = const Color(0x24401828),
  );
  canvas.drawRect(Rect.fromLTWH(x - 1.5, y - 2, w + 3, 3), fillOf(0x8C5F58));
  for (final (wx, wy) in windows) {
    canvas.drawRect(Rect.fromLTWH(wx, wy, win, win * 1.5), fillOf(0x54333C));
  }
}

/// The houses and trees below the minaret.
void _village(Canvas canvas, Random random) {
  // The slope of rubble and earth the houses climb.
  canvas.drawPath(
    polygon(const [
      (-300, 220), (0, 196), (90, 190), (180, 186), (260, 190), (280, 212), (320, 252), //
      (380, 250), (430, 262), (520, 268), (590, 296), (590, 420), (-300, 420),
    ]),
    fillOf(0xC99683),
  );
  for (var i = 0; i < 120; i++) {
    final x = -40 + random.nextDouble() * 620, y = 205 + random.nextDouble() * 100;
    if (x > 260 && y < 246) continue;
    final r = 2 + random.nextDouble() * 5;
    canvas.drawPath(
      polygon([
        (x - r, y + r * .5),
        (x - r * .3, y - r * .6),
        (x + r, y - r * .2),
        (x + r * .7, y + r), //
      ]),
      fillOf(const [0xE7BDA6, 0xA97469, 0xB98577][i % 3]),
    );
  }
  void trees(double x, double y, double w, double h) {
    for (var i = 0; i < 24; i++) {
      final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble()) * .42;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + cos(a) * d * w, y + sin(a) * d * h),
          width: w * .3,
          height: h * .28,
        ),
        fillOf(i < 13 ? 0x4C6A4C : 0x6F8A55),
      );
    }
  }

  // Old houses built into the rock, high on the left.
  _house(
    canvas,
    137,
    168,
    14,
    24,
    0xC98F72,
    windows: const [(140, 173), (146, 173)],
    win: 2.6,
  );
  _house(canvas, 60, 184, 26, 16, 0xB98577);
  _house(
    canvas,
    180,
    176,
    48,
    20,
    0xCB9276,
    windows: const [(192, 184), (200, 184), (209, 184), (217, 184)],
    win: 2.6,
  );
  _house(
    canvas,
    250,
    168,
    22,
    22,
    0xC58A70,
    windows: const [(255, 174), (264, 174)],
    win: 2.4,
  );
  _house(
    canvas,
    229,
    184,
    34,
    12,
    0xD49C80,
    windows: const [(238, 188), (250, 188)],
    win: 2.4,
  );
  _house(
    canvas,
    160,
    214,
    40,
    34,
    0xD09A84,
    windows: const [(166, 220), (180, 220), (192, 238)],
    win: 3,
  );
  trees(117, 175, 38, 30);
  trees(36, 192, 18, 18);
  _house(canvas, 110, 200, 30, 12, 0xF1DDCB);
  _house(canvas, 66, 216, 38, 12, 0xE9EDEA);
  _house(canvas, -120, 206, 60, 24, 0xD8A48E);
  _house(canvas, -30, 224, 62, 18, 0xB98577);
  _house(canvas, 34, 218, 30, 12, 0xD09A84);
  trees(30, 210, 34, 22);
  trees(80, 206, 20, 18);
  _house(canvas, -200, 238, 80, 60, 0xE4B49A, windows: const [(-180, 256), (-160, 256)]);
  _house(canvas, 0, 242, 94, 16, 0x9E7470);
  _house(canvas, 90, 256, 34, 30, 0xCF9880);
  _house(
    canvas,
    128,
    254,
    36,
    28,
    0xD6A084,
    windows: const [(140, 262), (151, 262)],
    win: 3,
  );
  _house(canvas, 160, 254, 74, 32, 0xDFA48C);
  trees(94, 226, 74, 40);
  trees(152, 236, 36, 38);
  trees(116, 252, 40, 50);
  _house(canvas, 3, 258, 75, 36, 0x7F7F90, windows: const [(37, 275), (56, 274)], win: 6);
  canvas.drawRect(const Rect.fromLTRB(15, 256, 64, 260), fillOf(0x3E8FA3));
  _house(canvas, 78, 280, 34, 18, 0xC48E7B);
  trees(258, 262, 46, 48);
  trees(222, 278, 30, 32);
  trees(150, 292, 24, 18);
  _house(canvas, 284, 272, 20, 12, 0xD6A084);
  for (var x = 256.0; x < 364; x += 15) {
    trees(x, 294 + (x % 4), 26, 40);
  }

  // The minaret of El Rizk: a square foot, a round shaft with its bands, and the nest.
  canvas.drawPath(
    polygon(const [(391, 303), (391, 292), (403, 284), (414, 292), (414, 303)]),
    fillOf(0xC88A62),
  );
  canvas.drawPath(
    polygon(const [
      (393, 292), (393.5, 150), (394, 130), (396, 124), (410, 124), (411.5, 130), //
      (412, 150), (413, 292),
    ]),
    fillOf(0xE2A273),
  );
  canvas.drawPath(
    polygon(const [
      (405.5, 124), (410, 124), (411.5, 130), (412, 150), (413, 292), (406, 292), //
    ]),
    fillOf(0xB97554),
  );
  for (final (y, h) in const [
    (148.0, 2.4), (171.0, 2.0), (195.0, 2.0), (199.0, 1.2), (232.0, 2.6), (256.0, 1.4), //
    (274.0, 1.4), (282.0, 1.4),
  ]) {
    canvas.drawRect(Rect.fromLTRB(393, y, 413, y + h), fillOf(0x96583F));
  }
  // Panels of carved stone between the bands.
  for (final (top, count, step) in const [
    (134.0, 2, 6.0), (176.0, 3, 6.0), (204.0, 4, 6.4), (238.0, 3, 5.6), //
  ]) {
    for (var row = 0; row < count; row++) {
      for (var i = 0; i < 4; i++) {
        final x = 396.0 + i * 4.6, y = top + row * step;
        canvas.drawPath(
          polygon([(x, y - 2.2), (x + 1.6, y), (x, y + 2.2), (x - 1.6, y)]),
          fillOf(i < 3 ? 0xC98A5F : 0x9C5E44),
        );
      }
    }
  }
  canvas.drawRect(const Rect.fromLTRB(401.5, 140, 404, 147), fillOf(0x54333C));
  canvas.drawRect(const Rect.fromLTRB(406, 203, 407.5, 207), fillOf(0x54333C));
  canvas.drawPath(
    polygon(const [(397, 125), (398, 119), (409, 119), (410, 125)]),
    fillOf(0xC88A62),
  );
  canvas.drawOval(const Rect.fromLTRB(397, 113, 411, 121), fillOf(0x4B2F33));
  // A stork on its nest.
  canvas.drawOval(const Rect.fromLTRB(400, 105.5, 408, 110), fillOf(0xFFF8EE));
  canvas.drawLine(
    const Offset(400.6, 108),
    const Offset(398.4, 101),
    lineOf(0xFFF8EE, 1.7),
  );
  canvas.drawLine(
    const Offset(398.4, 101),
    const Offset(394, 103),
    lineOf(0xD2513C, 1.1),
  );
  canvas.drawLine(const Offset(404, 110), const Offset(404, 115), lineOf(0xD2513C, 1));

  // Lower houses along the edge of the bank, each at its measured place.
  _house(canvas, 446, 282, 50, 16, 0xCB9580);
  _house(canvas, 470, 280, 30, 10, 0xE3B79D);
  trees(520, 270, 40, 30);
  trees(478, 306, 46, 20);
  _house(canvas, 540, 288, 28, 20, 0x8EA0A8);
  canvas.drawPath(
    polygon(const [(530, 282), (560, 276), (582, 280), (582, 285), (530, 288)]),
    fillOf(0xB77F6A),
  );
  _house(
    canvas,
    161,
    286,
    63,
    32,
    0xB8453B,
    windows: const [(186, 289), (201, 289)],
    win: 3,
  );
  canvas.drawRect(const Rect.fromLTRB(186, 279, 199, 286), fillOf(0x7E3230));
  _house(canvas, 122, 302, 52, 25, 0xE9A07F, windows: const [(131, 305)], win: 4);
  _house(
    canvas,
    170,
    303,
    50,
    26,
    0xEBA583,
    windows: const [(178, 313), (200, 313)],
    win: 7,
  );
  _house(canvas, 224, 301, 18, 22, 0xD6A084, windows: const [(229, 306)], win: 4);
  _house(canvas, 0, 296, 90, 30, 0xDCC3B4, windows: const [(44, 308), (60, 308)], win: 6);
  canvas.drawRect(const Rect.fromLTRB(8, 306, 19, 328), fillOf(0x54333C));
  canvas.drawRect(const Rect.fromLTRB(109, 303, 121, 312), fillOf(0x3E7FC0));
  _house(canvas, 18, 328, 72, 34, 0xC4A79C);
  canvas.drawRect(const Rect.fromLTRB(24, 333, 80, 360), fillOf(0x6A464B));
  _house(canvas, 88, 328, 24, 34, 0xCF9880);
}

/// The river wall of rock with its masonry, hanging green and the great arched cave.
void _promontory(Canvas canvas, Random random) {
  final rock = polygon(const [
    (-300, 366), (0, 356), (112, 360), (170, 330), (222, 326), (250, 326), (322, 323), //
    (560, 318), (560, 380), (562, 398), (568, 420), (574, 444), (560, 454), (530, 474),
    (480, 487), (420, 492), (360, 498), (318, 504), (270, 518), (210, 532), (130, 552),
    (60, 562), (0, 570), (-300, 600),
  ]);
  canvas.drawPath(rock, fillOf(0xB5796F));
  canvas.save();
  canvas.clipPath(rock);
  for (final (points, tone) in const [
    // Pale water-worn rock along the foot.
    (
      [
        (250.0, 396.0),
        (288.0, 398.0),
        (296.0, 440.0),
        (300.0, 470.0),
        (420.0, 452.0),
        (460.0, 456.0),
        (500.0, 470.0),
        (480.0, 492.0),
        (360.0, 500.0),
        (262.0, 492.0),
        (262.0, 440.0),
      ],
      0xDDA795,
    ),
    (
      [
        (460.0, 400.0),
        (556.0, 396.0),
        (576.0, 446.0),
        (530.0, 474.0),
        (480.0, 490.0),
        (452.0, 460.0),
      ],
      0xD29A8A,
    ),
    (
      [(530.0, 400.0), (560.0, 396.0), (576.0, 446.0), (550.0, 460.0), (534.0, 440.0)],
      0xE4B29D,
    ),
    (
      [(0.0, 470.0), (96.0, 450.0), (108.0, 480.0), (60.0, 520.0), (0.0, 540.0)],
      0xD29A8A,
    ),
    (
      [
        (286.0, 398.0),
        (360.0, 402.0),
        (412.0, 400.0),
        (410.0, 446.0),
        (340.0, 450.0),
        (296.0, 440.0),
      ],
      0x8A5458,
    ),
    ([(300.0, 412.0), (340.0, 408.0), (366.0, 420.0), (330.0, 432.0)], 0xC98F80),
  ]) {
    canvas.drawPath(polygon(points), fillOf(tone));
  }
  canvas.restore();
  // Masonry that stands on the rock.
  void masonry(List<(double, double)> points, int tone, int joint) {
    final wall = polygon(points);
    canvas.drawPath(wall, fillOf(tone));
    final box = wall.getBounds();
    canvas.save();
    canvas.clipPath(wall);
    for (var y = box.top + 5; y < box.bottom; y += 6) {
      canvas.drawLine(Offset(box.left, y), Offset(box.right, y), lineOf(joint, .9));
      for (var x = box.left + random.nextDouble() * 9; x < box.right; x += 9) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 6), lineOf(joint, .9));
      }
    }
    canvas.restore();
  }

  masonry(
    const [
      (36, 364), (110, 362), (152, 362), (166, 380), (174, 430), (150, 456), (90, 440), //
      (20, 448), (44, 400),
    ],
    0xC58A78,
    0xA66E63,
  );
  masonry(
    const [
      (250, 328), (322, 326), (322, 384), (290, 390), (276, 396), (250, 396), //
    ],
    0xD09880,
    0xB27A6A,
  );
  masonry(
    const [
      (322, 350),
      (366, 350),
      (440, 344),
      (440, 372),
      (412, 400),
      (404, 440),
      (366, 420), //
      (364, 400), (322, 398),
    ],
    0xC58A78,
    0xA66E63,
  );
  masonry(
    const [
      (440, 336), (524, 336), (524, 396), (470, 402), (452, 420), (440, 372), //
    ],
    0xCF967F,
    0xAE7667,
  );
  masonry(const [(520, 324), (558, 322), (556, 394), (524, 398)], 0xBE8370, 0x9E675C);
  // The arched cave.
  canvas.drawPath(archway(432, 446, 42, 72), fillOf(0x9A6460));
  canvas.drawPath(
    polygon(const [
      (412, 446),
      (414, 402),
      (418, 386),
      (428, 377),
      (440, 378),
      (450, 390),
      (452, 420), //
      (446, 440), (432, 448),
    ]),
    fillOf(0x40242E),
  );
  canvas.drawPath(
    polygon(const [
      (284, 398),
      (300, 390),
      (320, 400),
      (360, 404),
      (370, 414),
      (320, 420),
      (296, 414), //
    ]),
    fillOf(0x5B3440),
  );
  canvas.drawOval(const Rect.fromLTRB(296, 420, 322, 440), fillOf(0x5B3440));
  for (final (x, y) in const [
    (263.0, 346.0), (278.0, 346.0), (262.0, 367.0), (278.0, 366.0), (330.0, 358.0), //
    (535.0, 350.0), (535.0, 374.0), (296.0, 360.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y, 4, 9), fillOf(0x54333C));
  }
  // Houses right on the edge.
  _house(
    canvas,
    112,
    336,
    60,
    28,
    0xE2A78E,
    windows: const [(116, 348), (122, 348)],
    win: 5,
  );
  _house(canvas, 286, 306, 66, 18, 0xC58A78);
  _house(
    canvas,
    324,
    321,
    28,
    26,
    0xE7C3A4,
    windows: const [(328, 330), (334, 330)],
    win: 5,
  );
  _house(
    canvas,
    351,
    320,
    48,
    22,
    0xF0DCCB,
    windows: const [(362, 326), (369, 326)],
    win: 4,
  );
  _house(
    canvas,
    369,
    302,
    36,
    21,
    0xEDB557,
    windows: const [(383, 309), (389, 309)],
    win: 5,
  );
  _house(canvas, 404, 300, 36, 24, 0xB57F70, windows: const [(414, 308)], win: 5);
  _house(
    canvas,
    390,
    326,
    64,
    18,
    0xCB9580,
    windows: const [(408, 332), (416, 332), (440, 332)],
    win: 5,
  );
  _house(
    canvas,
    440,
    316,
    84,
    22,
    0xC08876,
    windows: const [(480, 327), (488, 327)],
    win: 5,
  );
  canvas.drawPath(
    polygon(const [(520, 328), (572, 325), (572, 329), (520, 333)]),
    fillOf(0xF3E7D8),
  );
  canvas.drawRect(const Rect.fromLTRB(545, 332, 554, 342), fillOf(0xC5C24A));
  canvas.drawRect(const Rect.fromLTRB(32, 356, 102, 358.5), fillOf(0xF6EBDD));
  // Green that hangs down to the water on the left.
  for (final (x, y, w, h, n) in const [
    (196.0, 372.0, 40.0, 60.0, 34),
    (214.0, 420.0, 50.0, 90.0, 46),
    (20.0, 380.0, 50.0, 50.0, 26), //
    (190.0, 480.0, 90.0, 80.0, 70),
    (130.0, 520.0, 110.0, 40.0, 50),
    (30.0, 548.0, 120.0, 30.0, 44),
    (240.0, 500.0, 60.0, 34.0, 34),
    (80.0, 414.0, 30.0, 40.0, 16),
    (290.0, 498.0, 50.0, 16.0, 18),
    (52.0, 346.0, 40.0, 12.0, 14),
    (-60.0, 560.0, 110.0, 60.0, 50),
    (384.0, 430.0, 20.0, 24.0, 10),
    (528.0, 372.0, 8.0, 30.0, 8),
  ]) {
    for (var i = 0; i < n; i++) {
      final at = Offset(
        x + (random.nextDouble() - .5) * w,
        y + (random.nextDouble() - .5) * h,
      );
      canvas.drawOval(
        Rect.fromCenter(center: at, width: 13, height: 9),
        fillOf(const [0x3B5440, 0x4C6A4C, 0x6F8A55][i % 3]),
      );
    }
  }
}

/// The meadow under the great cliff, with its trees and shelters.
void _bank(Canvas canvas, Random random) {
  canvas.drawPath(
    polygon(const [
      (562, 398),
      (600, 386),
      (700, 388),
      (770, 394),
      (820, 400),
      (1500, 404),
      (1500, 430), //
      (870, 428), (800, 424), (750, 426), (700, 434), (640, 446), (606, 450), (574, 444),
    ]),
    fillOf(0xA7A45E),
  );
  canvas.drawPath(
    polygon(const [
      (570, 398), (640, 390), (720, 394), (700, 402), (620, 404), (590, 414), //
    ]),
    fillOf(0xE3BD96),
  );
  for (var i = 0; i < 90; i++) {
    final x = 580 + random.nextDouble() * 190;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, 446 - (x - 580) * .13 - random.nextDouble() * 24),
        width: 15,
        height: 9,
      ),
      fillOf(const [0x55704A, 0x748C4E, 0x8BA05A][i % 3]),
    );
  }
  for (final (x, y, w) in const [
    (608.0, 368.0, 40.0),
    (636.0, 376.0, 40.0),
    (664.0, 372.0, 38.0),
    (686.0, 378.0, 26.0), //
  ]) {
    canvas.drawLine(Offset(x, y), Offset(x, 398), lineOf(0x5B3440, 2.4));
    for (var i = 0; i < 26; i++) {
      final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble()) * .5;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + cos(a) * d * w, y + sin(a) * d * w * .6),
          width: 13,
          height: 9,
        ),
        fillOf(const [0x3B5440, 0x4C6A4C, 0x628052][i % 3]),
      );
    }
  }
  for (final (x, y, w, c) in const [
    (766.0, 370.0, 26.0, 0xF3E7D8),
    (770.0, 382.0, 26.0, 0xE7D5C6),
    (728.0, 374.0, 20.0, 0xC2473C), //
    (686.0, 390.0, 34.0, 0xA36C5A),
  ]) {
    canvas.drawPath(
      polygon([(x, y + 6), (x + 4, y), (x + w - 2, y + 3), (x + w, y + 7)]),
      fillOf(c),
    );
  }
  canvas.drawRect(const Rect.fromLTRB(742, 398, 800, 410), fillOf(0x6A464B));
  canvas.drawRect(const Rect.fromLTRB(738, 395, 802, 401), fillOf(0xC98A5A));
}

/// The Tigris, with broken light on it.
void _water(Canvas canvas, Random random) {
  // The cliff, the houses and the pier lie rose and dark on the stream.
  canvas.drawPath(
    polygon(const [
      (-300, 596),
      (0, 570),
      (130, 552),
      (270, 518),
      (360, 498),
      (480, 487),
      (574, 446), //
      (610, 460), (560, 520), (440, 560), (260, 590), (60, 640), (-300, 700),
    ]),
    fillOf(0x54827F),
  );
  for (var i = 0; i < 70; i++) {
    final t = random.nextDouble();
    final x = 650 + random.nextDouble() * 640, y = 434 + t * 62;
    if (x < 810 && y < 470 - (x - 640) * .24) continue;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + 60 * (1.2 - t), y),
      lineOf(i % 4 == 0 ? 0xE3B4A2 : 0xBF9A90, 3.2)..strokeCap = StrokeCap.round,
    );
  }
  canvas.drawPath(
    polygon(const [
      (820, 480), (970, 484), (960, 540), (940, 600), (880, 612), (840, 560), //
    ]),
    fillOf(0x54827F),
  );
  for (var i = 0; i < 150; i++) {
    final y = 452 + pow(random.nextDouble(), .8) * 280;
    final x = -100 + random.nextDouble() * 1400;
    if (y < 580 - (x + 100) * .16 && x < 600) continue;
    final w = 16 + random.nextDouble() * 40 + (y - 450) * .22;
    canvas.drawLine(
      Offset(x, y.toDouble()),
      Offset(x + w, y.toDouble()),
      lineOf(
        const [0xF6D3C0, 0x8CBDB2, 0x4D7E7C, 0xA9CFC2][i % 4],
        1.6 + (y - 450) * .007,
      )..strokeCap = StrokeCap.round,
    );
  }
  // The islet of willow below the cave.
  canvas.drawPath(
    polygon(const [
      (446, 512),
      (480, 500),
      (536, 490),
      (616, 488),
      (622, 494),
      (530, 500),
    ]),
    fillOf(0x55704A),
  );
  for (var i = 0; i < 70; i++) {
    final x = 536 + random.nextDouble() * 82;
    final h = x < 580 ? 40.0 : 26.0;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, 492 - random.nextDouble() * h),
        width: 14,
        height: 9,
      ),
      fillOf(const [0x3B5440, 0x55704A, 0x748C4E][i % 3]),
    );
  }
}

/// The broken pier: rubble core, the smooth facing left on it, and the cutwater.
void _pier(Canvas canvas, Random random) {
  final pier = polygon(const [
    (788, 351), (798, 344), (806, 330), (818, 322), (832, 324), (844, 330), (846, 318), //
    (843, 304), (846, 290), (858, 287), (876, 288), (882, 292), (884, 299), (893, 299),
    (896, 312), (896, 326), (906, 330), (908, 340), (918, 338), (918, 306), (920, 299),
    (932, 299), (940, 312), (940, 340), (944, 372), (952, 390), (960, 408), (962, 470),
    (940, 482), (900, 484), (840, 480), (822, 474), (814, 440), (804, 410), (798, 396),
    (793, 374),
  ]);
  canvas.drawPath(pier, fillOf(0xC97F5D));
  canvas.save();
  canvas.clipPath(pier);
  for (final (points, tone) in const [
    (
      [
        (786.0, 346.0),
        (806.0, 330.0),
        (812.0, 420.0),
        (826.0, 476.0),
        (812.0, 474.0),
        (790.0, 380.0),
      ],
      0x8E5148,
    ),
    (
      [(844.0, 286.0), (884.0, 286.0), (890.0, 330.0), (864.0, 354.0), (846.0, 340.0)],
      0xA8685A,
    ),
    ([(866.0, 334.0), (904.0, 330.0), (906.0, 354.0), (866.0, 354.0)], 0xF1D2B8),
    ([(852.0, 356.0), (908.0, 354.0), (912.0, 398.0), (854.0, 402.0)], 0xDF9B73),
    ([(908.0, 336.0), (918.0, 336.0), (924.0, 400.0), (912.0, 404.0)], 0x9A5A4C),
    (
      [
        (918.0, 296.0),
        (942.0, 296.0),
        (946.0, 370.0),
        (964.0, 410.0),
        (964.0, 440.0),
        (924.0, 404.0),
      ],
      0xBB7156,
    ),
    ([(846.0, 330.0), (856.0, 350.0), (854.0, 402.0), (844.0, 402.0)], 0x9A5A4C),
  ]) {
    canvas.drawPath(polygon(points), fillOf(tone));
  }
  for (var y = 362.0; y < 402; y += 9) {
    canvas.drawLine(Offset(853, y), Offset(910, y), lineOf(0xB8714F, 1.1));
    for (var x = 860.0 + random.nextInt(9); x < 908; x += 15) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 9), lineOf(0xB8714F, 1.1));
    }
  }
  canvas.drawRect(const Rect.fromLTRB(866, 343, 906, 344.5), fillOf(0xD3A98F));
  for (var i = 0; i < 150; i++) {
    final x = 790 + random.nextDouble() * 170, y = 292 + random.nextDouble() * 180;
    if (x > 850 && x < 912 && y > 332 && y < 402) continue;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 6, height: 3.6),
      fillOf(const [0xE3A27C, 0x9A5A4C, 0xB66E54][i % 3]),
    );
  }
  canvas.restore();
  // The cutwater: a worn half cone of rubble over a drum.
  final cone = polygon(const [
    (826, 446), (834, 428), (852, 408), (876, 403), (906, 404), (930, 420), (946, 446), //
    (958, 456), (944, 480), (900, 486), (836, 480),
  ]);
  canvas.drawPath(cone, fillOf(0xA8685A));
  canvas.drawPath(
    polygon(const [
      (852, 408),
      (876, 403),
      (900, 404),
      (890, 420),
      (868, 426),
      (850, 440),
      (830, 444), //
    ]),
    fillOf(0xD69A7E),
  );
  canvas.drawPath(
    polygon(const [
      (828, 450),
      (870, 446),
      (920, 452),
      (958, 456),
      (944, 480),
      (900, 486),
      (836, 480), //
    ]),
    fillOf(0x8E5148),
  );
  canvas.save();
  canvas.clipPath(cone);
  for (var i = 0; i < 80; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(828 + random.nextDouble() * 126, 408 + random.nextDouble() * 74),
        width: 8,
        height: 3.4,
      ),
      fillOf(const [0xC98A72, 0x7A443F, 0xB4735F][i % 3]),
    );
  }
  canvas.restore();
  // Dry grass on the broken top.
  for (var i = 0; i < 16; i++) {
    final x = 816 + i * 1.8;
    canvas.drawLine(
      Offset(x, 328),
      Offset(x + 2 - i * .2, 318 + (i % 3)),
      lineOf(0xE3A24F, 1.5),
    );
  }
  canvas.drawLine(const Offset(822, 483), const Offset(966, 487), lineOf(0xF6D3C0, 2.4));
}

/// The near bank, where people sat over the water on platforms roofed with branches.
void _near(Canvas canvas, Random random) {
  Path shore(double d) => Path()
    ..moveTo(-300, 640 + d)
    ..cubicTo(0, 640 + d, 150, 668 + d, 300, 690 + d)
    ..cubicTo(480, 712 + d, 640, 716 + d, 800, 696 + d)
    ..cubicTo(960, 676 + d, 1100, 640 + d, 1500, 636 + d)
    ..lineTo(1500, 1600)
    ..lineTo(-300, 1600)
    ..close();
  canvas.drawPath(shore(-7), fillOf(0xF6D3C0));
  canvas.drawPath(shore(0), fillOf(0xA5695F));
  canvas.drawPath(shore(14), fillOf(0xC98A72));
  canvas.drawPath(shore(56), fillOf(0xAD6F62));
  for (var i = 0; i < 170; i++) {
    final x = -40 + random.nextDouble() * 1280;
    final y = 730 + random.nextDouble() * 60 - (x > 860 ? (x - 860) * .12 : 0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y),
        width: 5 + (i % 7) * 1.7,
        height: 3 + (i % 5),
      ),
      fillOf(const [0xE9BDA2, 0x8E5148, 0xDDA795, 0x7A443F][i % 4]),
    );
  }
  // The platform.
  canvas
    ..save()
    ..translate(330, 690);
  const wood = 0x54303A, light = 0x8C5548;
  for (final x in const [-86.0, -30.0, 30.0, 86.0]) {
    canvas.drawLine(Offset(x, -104), Offset(x, 26), lineOf(wood, 5));
  }
  canvas.drawPath(
    polygon(const [(-100, -26), (100, -26), (104, -17), (-104, -17)]),
    fillOf(light),
  );
  canvas.drawRect(const Rect.fromLTRB(-104, -17, 104, -12), fillOf(wood));
  canvas.drawPath(
    polygon(const [(-96, -32), (96, -32), (100, -26), (-100, -26)]),
    fillOf(0xB8353F),
  );
  for (var x = -88.0; x < 92; x += 16) {
    canvas.drawPath(
      polygon([(x, -29), (x + 5, -32), (x + 10, -29), (x + 5, -26)]),
      fillOf(0xF2C46B),
    );
  }
  for (var i = 0; i < 74; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-106 + random.nextDouble() * 212, -110 + random.nextDouble() * 14),
        width: 24,
        height: 8,
      ),
      fillOf(const [0x55704A, 0x3B5440, 0x8BA05A][i % 3]),
    );
  }
  // Three people over tea: a man, a woman, a boy with his feet above the water.
  for (final (x, coat, scarf) in const [
    (-58.0, 0x3B2A3A, 0xF6EBDD), (8.0, 0x2F6F73, 0xF6EBDD), (62.0, 0x54303A, 0x54303A), //
  ]) {
    canvas.drawPath(
      polygon([
        (x - 17, -31),
        (x - 13, -50),
        (x - 6, -58),
        (x + 6, -58),
        (x + 13, -50),
        (x + 17, -31), //
      ]),
      fillOf(coat),
    );
    canvas.drawCircle(Offset(x, -65), 7, fillOf(0xD99A78));
    canvas.drawPath(
      Path()
        ..moveTo(x - 8, -64)
        ..quadraticBezierTo(x - 8, -75, x, -75)
        ..quadraticBezierTo(x + 8, -75, x + 8, -64)
        ..quadraticBezierTo(x, -70, x - 8, -64),
      fillOf(scarf),
    );
  }
  canvas.drawOval(const Rect.fromLTRB(-38, -39, -12, -33), fillOf(0xF2C46B));
  canvas.drawRect(const Rect.fromLTRB(-29, -50, -21, -38), fillOf(0xE7D5C6));
  canvas.restore();
  // A boat drawn up on the stones, and children by the water.
  canvas.drawPath(
    Path()
      ..moveTo(664, 712)
      ..quadraticBezierTo(690, 746, 760, 746)
      ..quadraticBezierTo(820, 744, 846, 700)
      ..quadraticBezierTo(760, 722, 664, 712)
      ..close(),
    fillOf(0x2F6F73),
  );
  canvas.drawPath(
    Path()
      ..moveTo(664, 712)
      ..quadraticBezierTo(760, 722, 846, 700)
      ..quadraticBezierTo(760, 708, 664, 712),
    fillOf(0xF6EBDD),
  );
  drawPerson(canvas, 900, 716, 62, 0x54303A);
  drawPerson(canvas, 928, 712, 48, 0xB8353F, dress: true);
  drawPerson(canvas, 560, 742, 66, 0x3B2A3A, dress: true);
  // Oleander, which flowers all down the Tigris.
  for (final (x, y, w, h, n) in const [
    (110.0, 764.0, 190.0, 100.0, 90), (1010.0, 750.0, 240.0, 100.0, 100), //
    (0.0, 760.0, 160.0, 120.0, 60),
    (1190.0, 740.0, 200.0, 120.0, 70),
    (600.0, 790.0, 260.0, 34.0, 60),
  ]) {
    for (var i = 0; i < n; i++) {
      final a = random.nextDouble() * pi, d = sqrt(random.nextDouble());
      final at = Offset(x + cos(a) * d * w * .5, y - sin(a) * d * h);
      final bloom = i > n * .72;
      canvas.drawOval(
        Rect.fromCenter(center: at, width: bloom ? 11 : 26, height: bloom ? 9 : 13),
        fillOf(
          bloom
              ? (i.isEven ? 0xF06A86 : 0xFFB3B8)
              : const [0x3B5440, 0x4C6A4C, 0x628052][i % 3],
        ),
      );
    }
  }
}

import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

typedef _Points = List<(double, double)>;

double _at(_Points points, double x) {
  for (var i = 1; i < points.length; i++) {
    final (x0, y0) = points[i - 1];
    final (x1, y1) = points[i];
    if (x <= x1 || i == points.length - 1) return y0 + (y1 - y0) * (x - x0) / (x1 - x0);
  }
  return points.first.$2;
}

/// Beds of limestone between the [seams]: long uneven slabs in the given [tones] with a
/// lit upper edge, the dark undercut of each bed, and here and there a cleft.
void _rock(
  Canvas canvas,
  Random random,
  double from,
  double to,
  List<_Points> seams,
  List<int> tones,
  int gap,
  int edge, {
  double block = 240,
}) {
  canvas.drawPath(polygon([...seams.first, ...seams.last.reversed]), fillOf(tones.first));
  final slabs = [for (final _ in tones) Path()];
  final under = Path(), clefts = Path(), edges = <Offset>[];
  for (var row = 1; row < seams.length; row++) {
    final top = seams[row - 1], low = seams[row];
    for (var x = from - random.nextDouble() * block; x < to;) {
      final w = block * (.4 + random.nextDouble() * 1.4);
      final h = _at(low, x) - _at(top, x);
      final t0 = random.nextDouble() * .35, t1 = .6 + random.nextDouble() * .4;
      double y(double at, double t) => _at(top, at) * (1 - t) + _at(low, at) * t;
      final rough = h * .16;
      double r() => (random.nextDouble() - .5) * rough;
      final crown = [
        for (var i = 0; i <= 4; i++) Offset(x + w * i / 4, y(x + w * i / 4, t0) + r()), //
      ];
      slabs[random.nextInt(tones.length)].addPolygon([
        ...crown,
        Offset(x + w * 1.05, y(x + w, (t0 + t1) / 2)),
        for (var i = 4; i >= 0; i--)
          Offset(x + w * (.04 + i * .23), y(x + w * i / 4, t1) + r()), //
        Offset(x - w * .04, y(x, (t0 + t1) / 2)),
      ], true);
      if (random.nextInt(5) > 1) {
        final i = random.nextInt(3);
        edges.addAll([crown[i], crown[i + 1], crown[i + 1], crown[i + 2]]);
      }
      if (random.nextInt(4) > 0) {
        final a = x + w * .1, c = x + w * (.7 + random.nextDouble() * .4);
        final thick = h * (.08 + random.nextDouble() * .16);
        under.addPolygon([
          Offset(a, y(a, 1)),
          Offset((a + c) / 2, y((a + c) / 2, 1) - thick * .4 + r() * .4),
          Offset(c, y(c, 1)),
          Offset((a * .4 + c * .6), y((a + c) / 2, 1) + thick),
        ], true);
      }
      if (random.nextInt(5) == 0) {
        final a = x + w * random.nextDouble(), long = h * (.5 + random.nextDouble());
        clefts.addPolygon([
          Offset(a - 5, y(a, .1)),
          Offset(a + 6, y(a, .1)),
          Offset(a + 9 + r() * .3, y(a, .1) + long * .5),
          Offset(a + 1, y(a, .1) + long),
          Offset(a - 2, y(a, .1) + long * .5),
        ], true);
      }
      x += w * (.7 + random.nextDouble() * .4);
    }
  }
  for (final (i, slab) in slabs.indexed) {
    canvas.drawPath(slab, fillOf(tones[i]));
  }
  canvas
    ..drawPath(under, fillOf(gap))
    ..drawPath(clefts, fillOf(gap))
    ..drawPoints(PointMode.lines, edges, lineOf(edge, 6));
}

/// Leaves that hang over the rock around [heart].
void _leaves(
  Canvas canvas,
  Random random,
  Rect heart,
  int count,
  double size,
  List<int> tones,
) {
  final paints = [for (final tone in tones) fillOf(tone)];
  for (var i = 0; i < count; i++) {
    final angle = random.nextDouble() * 2 * pi, far = sqrt(random.nextDouble());
    final at =
        heart.center +
        Offset(cos(angle) * far * heart.width / 2, sin(angle) * far * heart.height / 2);
    final r = size * (.6 + random.nextDouble() * .8);
    canvas.drawOval(
      Rect.fromCenter(center: at, width: r * 2.2, height: r * 1.3),
      paints[min(tones.length - 1, i * tones.length ~/ count)],
    );
  }
}

/// Someone sitting in a boat, facing [side], one arm on the oar.
void _rower(Canvas canvas, double x, double y, double s, int shirt, double side) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s * side, s)
    ..drawPath(
      Path()
        ..moveTo(-24, 0)
        ..quadraticBezierTo(-28, -44, -10, -58)
        ..lineTo(10, -58)
        ..quadraticBezierTo(24, -48, 22, 0)
        ..close(),
      fillOf(shirt),
    )
    ..drawLine(
      const Offset(8, -46),
      const Offset(44, -20),
      lineOf(0xC98F6B, 9)..strokeCap = StrokeCap.round,
    )
    ..drawLine(
      const Offset(6, -48),
      const Offset(24, -34),
      lineOf(shirt, 14)..strokeCap = StrokeCap.round,
    )
    ..drawRect(const Rect.fromLTRB(-5, -68, 6, -54), fillOf(0xB57C5A))
    ..drawOval(const Rect.fromLTRB(-11, -92, 14, -62), fillOf(0xC98F6B))
    ..drawPath(
      Path()
        ..moveTo(-13, -72)
        ..quadraticBezierTo(-16, -98, 4, -96)
        ..quadraticBezierTo(18, -94, 14, -83)
        ..quadraticBezierTo(-2, -86, -6, -72)
        ..close(),
      fillOf(0x2A2323),
    )
    ..restore();
}

/// A rubber boat, [w] long, with its water line at [y].
void _boat(Canvas canvas, double x, double y, double w, int band) {
  final h = w * .27;
  final hull = RRect.fromRectAndRadius(
    Rect.fromLTWH(x - w / 2, y - h * .78, w, h),
    Radius.circular(h * .5),
  );
  canvas
    ..drawOval(
      Rect.fromCenter(center: Offset(x, y + h * .2), width: w * 1.12, height: h * .5),
      fillOf(0x2B756B),
    )
    ..drawRRect(hull, fillOf(0xE3E6DC))
    ..save()
    ..clipRRect(hull)
    ..drawRect(Rect.fromLTWH(x - w * .32, y - h, w * .5, h * 2), fillOf(band))
    ..drawRect(
      Rect.fromLTWH(x - w, y - h * .16, w * 2, h * .5),
      const Color(0x33203A40).fill,
    )
    ..drawRect(Rect.fromLTWH(x - w, y - h * .3, w * 2, h * .07), fillOf(0x2F4A63))
    ..restore()
    ..drawLine(
      Offset(x - w * .52, y + h * .32),
      Offset(x + w * .6, y + h * .32),
      lineOf(0xE9F4EC, w * .018),
    );
}

extension on Color {
  Paint get fill => Paint()..color = this;
}

void _oar(Canvas canvas, Offset from, Offset to, double s) {
  final way = (to - from) / (to - from).distance;
  final across = Offset(-way.dy, way.dx) * 13 * s;
  final blade = to - way * 46 * s;
  canvas
    ..drawLine(from, to, lineOf(0xD5CDB8, 7 * s))
    ..drawPath(
      Path()..addPolygon([
        blade - across * .4,
        blade + way * 14 * s - across,
        to - across * .8,
        to + across * .8,
        blade + way * 14 * s + across,
        blade + across * .4,
      ], true),
      fillOf(0x2F3B3C),
    );
}

/// The Gali Ali Beg waterfall in its shaded gorge: one curtain that parts in two over the
/// dark rock, the sunlit rock at its shoulder, and the boats on the green pool.
void geliyeli(Canvas canvas) {
  final random = Random(21);
  canvas
    ..drawRect(const Rect.fromLTRB(-760, -2400, 760, 900), fillOf(0x1D6A72))
    ..drawPath(
      polygon(const [
        (-760, -1010), (-200, -1030), (120, -985), (420, -1015), (760, -990), //
        (760, 0), (-760, 0),
      ]),
      fillOf(0x28777C),
    )
    ..drawPath(
      polygon(const [
        (-760, -800), (-200, -770), (60, -800), (420, -760), (760, -790), (760, 0), //
        (-760, 0),
      ]),
      fillOf(0x34868A),
    );
  drawBirds(canvas, const Color(0xFFEAF3EA), const [
    (30, -1020, 40), (76, -1042, 28), (-20, -1000, 24), //
  ]);
  // From here the numbers are those of the photograph, 960 by 1444, the lip of the fall at
  // 118 to 207 and the pool at 1145.
  canvas
    ..save()
    ..scale(.43)
    ..translate(-475, -1145);
  void patch(int color, _Points shape) => canvas.drawPath(polygon(shape), fillOf(color));

  // The gorge above: a green slope, then the two walls that nearly close it.
  patch(0x2F6F5A, const [
    (-200, -300), (60, -330), (240, -240), (420, -210), (640, -330), (1000, -420), //
    (1000, 200), (-200, 200),
  ]);
  _leaves(canvas, random, const Rect.fromLTRB(120, -330, 760, -120), 60, 26, const [
    0x24594B, 0x3F8463, //
  ]);
  const leftWall = [
    (-1300.0, -3600.0), (-150.0, -3600.0), (-110.0, -1500.0), (-60.0, -1290.0), //
    (20.0, -1180.0), (10.0, -1000.0), (90.0, -860.0), (180.0, -790.0), (170.0, -640.0), //
    (120.0, -500.0), (110.0, -330.0), (190.0, -200.0), (330.0, -70.0), (340.0, 30.0), //
    (326.0, 92.0), (330.0, 118.0), (330.0, 400.0), (330.0, 1180.0), (-1300.0, 1180.0),
  ];
  const rightWall = [
    (2250.0, -3600.0), (1290.0, -3600.0), (1240.0, -1500.0), (1130.0, -1240.0), //
    (1060.0, -1130.0), (1040.0, -900.0), (900.0, -760.0), (860.0, -560.0), //
    (700.0, -420.0), (560.0, -330.0), (430.0, -230.0), (314.0, -70.0), (322.0, 14.0), //
    (336.0, 44.0), (350.0, 112.0), (400.0, 122.0), (640.0, 210.0), (640.0, 1180.0), //
    (2250.0, 1180.0),
  ];
  patch(0x173B3B, leftWall);
  canvas
    ..save()
    ..clipPath(polygon(leftWall));
  _rock(
    canvas,
    random,
    -1300,
    340,
    [
      for (final (i, y) in const [
        -1700.0,
        -1480.0,
        -1290.0,
        -1100.0,
        -880.0,
        -700.0,
        -500.0,
        -330.0,
        -190.0,
        -60.0, //
      ].indexed)
        [(-1300, y - 120), (0, y + (i.isEven ? 20 : -16)), (340, y + 60)],
    ],
    const [0x173B3B, 0x1A3F3E, 0x153737],
    0x133334,
    0x1C4341,
    block: 560,
  );
  _rock(
    canvas,
    random,
    -1300,
    340,
    const [
      [(-1300, -170), (0, -60), (200, 40), (340, 90)],
      [(-1300, 40), (0, 40), (120, 60), (340, 140)],
      [(-1300, 130), (0, 128), (100, 150), (180, 176), (340, 210)],
      [(-1300, 250), (0, 252), (150, 275), (340, 306)],
      [(-1300, 340), (0, 322), (150, 350), (340, 372)],
      [(-1300, 500), (0, 508), (150, 520), (250, 530), (340, 536)],
      [(-1300, 560), (0, 556), (150, 572), (340, 584)],
      [(-1300, 660), (0, 640), (150, 650), (340, 670)],
      [(-1300, 760), (0, 748), (340, 760)],
      [(-1300, 880), (0, 870), (340, 880)],
      [(-1300, 1010), (0, 990), (340, 1000)],
      [(-1300, 1180), (0, 1160), (340, 1160)],
    ],
    const [0x2B4B47, 0x325249, 0x274540, 0x3A5B51],
    0x18312F,
    0x55776A,
  );
  patch(0x1F4341, const [
    (-1300, -260),
    (-700, -210),
    (0, -150),
    (240, -40),
    (330, 60),
    (330, 130),
    (210, 62), //
    (60, -6), (-160, 36), (-420, -30), (-700, 10), (-980, -60), (-1300, -20),
  ]);
  // Pale streaks where water once ran, and the hollow under the overhang.
  for (final (x, y, w, h) in const [
    (62.0, 142.0, 12.0, 56.0), (96.0, 208.0, 14.0, 60.0), (30.0, 150.0, 8.0, 40.0), //
    (-160.0, 260.0, 14.0, 90.0),
    (-330.0, 210.0, 12.0, 70.0),
    (-520.0, 400.0, 16.0, 110.0),
    (150.0, 300.0, 10.0, 44.0), (-820.0, 230.0, 16.0, 100.0),
  ]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(w / 2)),
      fillOf(0x6B8472),
    );
  }
  patch(0x1A3331, const [
    (-120, 420), (-40, 400), (40, 420), (52, 470), (40, 560), (10, 600), (-90, 610), //
    (-150, 540),
  ]);
  patch(0x1B3634, const [
    (-1300, 800),
    (-600, 830),
    (-200, 860),
    (60, 830),
    (270, 780),
    (340, 800),
    (340, 1180), //
    (-1300, 1180),
  ]);
  patch(0x244440, const [
    (-1300, 1010), (-700, 1040), (-260, 1020), (0, 1040), (180, 1060), (240, 1100), //
    (240, 1180), (-1300, 1180),
  ]);
  canvas.restore();

  patch(0x173B3B, rightWall);
  canvas
    ..save()
    ..clipPath(polygon(rightWall));
  _rock(
    canvas,
    random,
    330,
    2250,
    [
      for (final (i, y) in const [
        -1700.0,
        -1460.0,
        -1240.0,
        -1060.0,
        -860.0,
        -640.0,
        -450.0,
        -280.0,
        -140.0,
        0.0, //
      ].indexed)
        [(330, y + 60), (900, y + (i.isEven ? 16 : -20)), (2250, y - 100)],
    ],
    const [0x173B3B, 0x1A3F3E, 0x153737],
    0x133334,
    0x1C4341,
    block: 560,
  );
  _rock(
    canvas,
    random,
    330,
    2250,
    const [
      [(330, -80), (600, -110), (900, -90), (2250, -190)],
      [(330, 20), (560, 0), (660, 10), (820, 20), (960, 6), (2250, -90)],
      [(330, 110), (570, 70), (700, 80), (780, 74), (840, 42), (960, 60), (2250, 20)],
      [(330, 200), (620, 116), (740, 112), (860, 100), (960, 96), (2250, 90)],
      [(330, 300), (700, 210), (800, 168), (900, 170), (960, 160), (2250, 120)],
      [(330, 340), (720, 290), (820, 238), (900, 240), (960, 232), (2250, 250)],
      [(330, 440), (760, 420), (850, 404), (960, 392), (2250, 340)],
      [(330, 560), (760, 530), (860, 516), (960, 500), (2250, 450)],
      [(330, 760), (800, 700), (900, 690), (960, 700), (2250, 660)],
      [(330, 860), (820, 800), (960, 806), (2250, 780)],
      [(330, 1000), (820, 930), (960, 950), (2250, 900)],
      [(330, 1180), (820, 1160), (960, 1170), (2250, 1170)],
    ],
    const [0x4D695D, 0x587364, 0x456055, 0x627C6A],
    0x25443F,
    0x86A088,
  );
  patch(0x1F4341, const [
    (330, -90), (600, -160), (1000, -150), (1500, -230), (2250, -260), (2250, 40), //
    (1900, -40), (1600, 20), (1330, -60), (1100, 10), (900, -40), (700, 4), (560, -20), //
    (440, 10), (330, 10),
  ]);
  patch(0x36554C, const [
    (440, 10), (560, -20), (700, 4), (900, -40), (1100, 10), (1330, -60), (1600, 20), //
    (1900, -40),
    (2250, 40),
    (2250, 110),
    (1950, 40),
    (1600, 84),
    (1300, 20),
    (1100, 70), //
    (900, 24), (720, 50), (560, 30),
  ]);
  // The shaded undercut between the upper and the lower wall.
  patch(0x21403C, const [
    (630, 98),
    (700, 84),
    (760, 78),
    (830, 44),
    (870, 38),
    (800, 30),
    (700, 60),
    (620, 70), //
  ]);
  patch(0x21403C, const [
    (900, 180), (960, 196), (1010, 190), (1040, 250), (980, 262), (925, 240), //
  ]);
  canvas.restore();

  // The slabs and boulders the river comes over.
  patch(0x6E7F70, const [
    (150, -10), (200, 42), (240, 62), (276, 86), (300, 108), (345, 114), (348, 96), //
    (334, 70), (344, 56), (290, 8), (270, -20),
  ]);
  canvas
    ..drawLine(const Offset(160, 0), const Offset(276, 88), lineOf(0xB9BFA6, 7))
    ..drawLine(const Offset(272, -14), const Offset(342, 58), lineOf(0xB9BFA6, 6))
    ..drawLine(const Offset(206, 24), const Offset(330, 72), lineOf(0x36504A, 6));
  patch(0x586F62, const [
    (334, 40), (354, 16), (386, 4), (440, -10), (530, 0), (556, 40), (572, 104), //
    (560, 124), (530, 134), (440, 134), (400, 124), (352, 112), (346, 70),
  ]);
  patch(0x71836F, const [
    (334, 40), (354, 16), (386, 4), (408, 10), (384, 34), (380, 70), (352, 66), //
  ]);
  canvas
    ..drawLine(const Offset(396, 40), const Offset(418, 122), lineOf(0x36504A, 5))
    ..drawLine(const Offset(418, 60), const Offset(470, 30), lineOf(0x36504A, 4))
    ..drawLine(const Offset(530, 6), const Offset(560, 80), lineOf(0x36504A, 5));
  patch(0x889079, const [
    (440, 134), (452, 122), (500, 112), (534, 112), (520, 128), (492, 156), (460, 154), //
  ]);
  patch(0xA7A98B, const [(500, 166), (520, 142), (544, 132), (556, 142), (528, 164)]);
  patch(0x4C5F50, const [(500, 166), (530, 162), (556, 142), (568, 166), (566, 200)]);
  patch(0x7D8872, const [(566, 200), (580, 172), (604, 158), (622, 160), (632, 208)]);
  // The rock at its shoulder, the one place the sun reaches.
  patch(0xCDBD98, const [
    (622, 204), (630, 160), (640, 130), (654, 108), (684, 100), (704, 102), (736, 114), //
    (756, 124), (742, 146), (744, 172), (766, 196), (776, 208), (790, 208), (800, 224), //
    (818, 240), (822, 256), (800, 280), (782, 320), (764, 338), (742, 326), (726, 288), //
    (718, 262), (690, 208),
  ]);
  patch(0xA7966F, const [
    (690, 208), (718, 262), (726, 288), (742, 326), (764, 338), (762, 300), (744, 270), //
    (736, 230), (712, 196),
  ]);
  patch(0xE3D6B4, const [
    (654, 108), (684, 100), (704, 102), (736, 114), (716, 130), (680, 124), (660, 140), //
  ]);
  for (final (x0, y0, x1, y1) in const [
    (652.0, 142.0, 700.0, 152.0),
    (672.0, 164.0, 742.0, 166.0),
    (700.0, 180.0, 760.0, 204.0),
    (744.0, 214.0, 790.0, 244.0), (640.0, 176.0, 690.0, 190.0), //
    (756.0, 262.0, 800.0, 268.0),
  ]) {
    canvas.drawLine(Offset(x0, y0), Offset(x1, y1), lineOf(0x8E7F5E, 5));
  }
  patch(0x5A5638, const [
    (632, 208), (690, 204), (708, 236), (690, 280), (650, 292), (640, 250), //
  ]);

  // Wet dark rock right of the fall, with its moss.
  patch(0x14292A, const [
    (640, 270), (690, 290), (704, 400), (742, 520), (780, 600), (800, 720), (836, 800), //
    (842, 1000), (836, 1160), (560, 1160), (600, 700),
  ]);
  _leaves(canvas, random, const Rect.fromLTRB(676, 270, 752, 560), 110, 11, const [
    0x2C5A2C, 0x3F7A35, 0x74A548, //
  ]);
  _leaves(canvas, random, const Rect.fromLTRB(716, 500, 800, 780), 70, 10, const [
    0x24502C, 0x356B35, //
  ]);
  for (final (x, y, w, h) in const [
    (850.0, 690.0, 56.0, 80.0),
    (944.0, 680.0, 60.0, 90.0),
    (1130.0, 620.0, 90.0, 120.0), //
    (900.0, 850.0, 200.0, 90.0),
    (1250.0, 800.0, 260.0, 110.0),
    (1480.0, 560.0, 120.0, 150.0),
    (1720.0, 760.0, 260.0, 140.0), (1380.0, 300.0, 90.0, 90.0),
  ]) {
    _leaves(
      canvas,
      random,
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      60,
      12,
      const [0x24502C, 0x3A7238, 0x6E9C48],
    );
  }
  // The rough ochre block at the water's edge.
  patch(0x9A8247, const [
    (826, 952), (858, 954), (900, 966), (960, 972), (1080, 985), (1260, 1000), //
    (1420, 1060), (1500, 1165), (842, 1165), (828, 1020),
  ]);
  patch(0xC7AE68, const [
    (826, 952),
    (858, 954),
    (900, 966),
    (960, 972),
    (1080, 985),
    (1000, 1000),
    (900, 990), //
    (840, 990),
  ]);
  for (var i = 0; i < 44; i++) {
    final x = 850 + random.nextDouble() * 520, y = 1000 + random.nextDouble() * 150;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 30, height: 13),
      fillOf(i % 3 == 0 ? 0xC7AE68 : 0x75632F),
    );
  }

  // Sunlit lips of the ledges to the left of the water.
  for (final (x, y, w) in const [
    (244.0, 124.0, 52.0),
    (248.0, 164.0, 44.0),
    (250.0, 210.0, 34.0),
    (244.0, 248.0, 50.0), //
    (254.0, 298.0, 40.0), (264.0, 384.0, 30.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y - 4)
        ..lineTo(x + w * .7, y - 2)
        ..lineTo(x + w, y + 16)
        ..lineTo(x + w * .4, y + 12)
        ..close(),
      fillOf(0xB5B07A),
    );
  }

  // The rock behind the fall, then its two curtains.
  const whole = [
    (290.0, 118.0), (350.0, 117.0), (400.0, 129.0), (440.0, 145.0), (480.0, 165.0), //
    (520.0, 185.0), (560.0, 195.0), (600.0, 205.0), (632.0, 207.0), (640.0, 250.0), //
    (648.0, 288.0), (676.0, 306.0), (690.0, 380.0), (680.0, 440.0), (662.0, 500.0), //
    (656.0, 650.0), (650.0, 800.0), (656.0, 1000.0), (662.0, 1150.0), (236.0, 1150.0), //
    (250.0, 1050.0), (264.0, 900.0), (284.0, 780.0), (294.0, 640.0), (290.0, 520.0), //
    (298.0, 430.0), (312.0, 330.0), (318.0, 250.0), (304.0, 180.0),
  ];
  patch(0x1D3A3E, whole);
  canvas
    ..save()
    ..clipPath(polygon(whole));
  patch(0x3B6972, const [
    (290, 118),
    (632, 207),
    (690, 306),
    (690, 440),
    (664, 700),
    (664, 1150),
    (236, 1150), //
    (264, 900), (290, 640), (290, 430),
  ]);
  patch(0x25474F, const [
    (500, 330),
    (524, 460),
    (524, 640),
    (536, 800),
    (560, 940),
    (572, 1150),
    (424, 1150), //
    (446, 960), (468, 800), (480, 640), (482, 470),
  ]);
  _leaves(canvas, random, const Rect.fromLTRB(468, 630, 526, 760), 34, 9, const [
    0x24502C, 0x3A7238, //
  ]);
  patch(0x8FBCC2, const [
    (290, 118), (350, 117), (440, 145), (560, 195), (632, 207), (648, 288), (676, 306), //
    (690, 380), (668, 480), (640, 560), (560, 540), (524, 420), (500, 350), (482, 440), //
    (452, 560), (380, 600), (296, 560), (298, 430), (312, 330), (318, 250), (304, 180),
  ]);
  // Threads of water, thick at the lip and thinning out: x, where it ends, width. The
  // heaviest falls stand at 375 and at 640, and hardly any between 470 and 530.
  final pale = Path(), white = Path(), shade = <Offset>[];
  for (var x = 292.0; x < 684; x += 3.4) {
    final gap = x > 478 && x < 526;
    final heavy = max(0, 1 - (x - 375).abs() / 40) + max(0, 1.2 - (x - 636).abs() / 34);
    final reach = gap
        ? .16 + random.nextDouble() * .2
        : (.42 + heavy * .4 + random.nextDouble() * .42);
    final top = 118 + max(0, x - 340) * .3 + random.nextDouble() * 90;
    final end = min(1152.0, 118 + 1032 * reach);
    final lean = x < 480 ? -(480 - x) * .22 : (x < 600 ? (600 - x) * .3 : -8.0);
    final low = x + lean * (end - 118) / 1032;
    final w = 4 + random.nextDouble() * 7 + heavy * 3;
    (random.nextInt(5) < 2 ? pale : white).addPolygon([
      Offset(x - w * .7, top),
      Offset(x + w * .7, top),
      Offset((x + low) / 2 + w * .6, (top + end) / 2),
      Offset(low + w * .2, end),
      Offset(low - w * .2, end),
      Offset((x + low) / 2 - w * .6, (top + end) / 2),
    ], true);
    if (random.nextBool()) {
      final at = top + 60 + random.nextDouble() * 380;
      final at2 = at + 40 + random.nextDouble() * 110;
      shade.addAll([
        Offset(x + lean * (at - 118) / 1032, at),
        Offset(x + lean * (at2 - 118) / 1032, at2),
      ]);
    }
  }
  patch(0xF4FAF7, const [
    (292, 118), (350, 117), (440, 145), (560, 195), (632, 207), (642, 270), (600, 262), //
    (584, 330), (560, 260), (530, 300), (512, 226), (480, 210), (458, 330), (436, 230), //
    (410, 380), (392, 220), (372, 350), (352, 210), (330, 260), (318, 180),
  ]);
  canvas
    ..drawPath(pale, fillOf(0xB9D8DA))
    ..drawPath(white, fillOf(0xF4FAF7))
    ..drawPoints(PointMode.lines, shade, lineOf(0x7FB0B8, 4));
  // The broken end of the fall: short dashes among the threads.
  final dashes = <Offset>[];
  for (var i = 0; i < 260; i++) {
    final y = 560 + random.nextDouble() * 570;
    final t = (y - 118) / 1032;
    final left = random.nextInt(5) < 3;
    final x = left
        ? 292 - 40 * t + random.nextDouble() * 180
        : 540 + 30 * t + random.nextDouble() * (124 - 40 * t);
    dashes.addAll([Offset(x, y), Offset(x - 2, y + 14 + random.nextDouble() * 34)]);
  }
  canvas.drawPoints(PointMode.lines, dashes, lineOf(0xCFE6E6, 3.4));
  // Drops flying in the dark gap and at the edges.
  final drops = [
    for (var i = 0; i < 190; i++)
      Offset(270 + random.nextDouble() * 400, 420 + random.nextDouble() * 720),
  ];
  canvas
    ..drawPoints(
      PointMode.points,
      drops,
      lineOf(0xE3F1EF, 5)..strokeCap = StrokeCap.round,
    )
    ..restore();
  // Where it rolls over the lip.
  canvas.drawPath(
    Path()
      ..moveTo(300, 132)
      ..quadraticBezierTo(400, 132, 470, 176)
      ..quadraticBezierTo(540, 206, 628, 218),
    lineOf(0xB9D8DA, 6),
  );

  // The pool.
  canvas.drawRect(const Rect.fromLTRB(-1300, 1150, 2250, 3300), fillOf(0x3F9384));
  patch(0x2B756B, const [
    (-1300, 1150), (2250, 1150), (2250, 1176), (1400, 1190), (840, 1176), (240, 1172), //
    (-200, 1200), (-1300, 1230),
  ]);
  patch(0x378577, const [
    (-1300, 1560), (-300, 1500), (500, 1540), (1300, 1480), (2250, 1540), (2250, 3300), //
    (-1300, 3300),
  ]);
  patch(0x2E776C, const [
    (-1300, 1700), (-200, 1660), (700, 1690), (1400, 1640), (2250, 1690), (2250, 3300), //
    (-1300, 3300),
  ]);
  // The fall's light on the water, and its ripples.
  final ripples = <Offset>[], sparks = <Offset>[];
  for (var i = 0; i < 190; i++) {
    final y = 1175 + random.nextDouble() * random.nextDouble() * 640;
    final w = 26 + (y - 1150) * .16 * (.5 + random.nextDouble());
    final near = i % 3 == 0;
    final x = near
        ? 450 + (random.nextDouble() - .5) * 520
        : -1250 + random.nextDouble() * 3450;
    (near ? sparks : ripples).addAll([Offset(x - w, y), Offset(x + w, y)]);
  }
  canvas
    ..drawPoints(PointMode.lines, ripples, lineOf(0x6DB7A2, 5))
    ..drawPoints(PointMode.lines, sparks, lineOf(0xCBE8DA, 6));
  for (var i = 0; i < 34; i++) {
    final x = 236 + i * 13.4 + random.nextDouble() * 8;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, 1150 + random.nextDouble() * 8),
        width: 40 + random.nextDouble() * 30,
        height: 14 + random.nextDouble() * 14,
      ),
      fillOf(i.isEven ? 0xFFFFFF : 0xDDEFEA),
    );
  }
  canvas.drawLine(const Offset(640, 1160), const Offset(850, 1163), lineOf(0xDDEFEA, 9));

  // The floats on their rope that keep boats from the fall.
  canvas.drawPath(
    Path()
      ..moveTo(-1300, 1200)
      ..quadraticBezierTo(-400, 1206, 330, 1190)
      ..quadraticBezierTo(560, 1202, 750, 1208)
      ..quadraticBezierTo(1300, 1224, 2250, 1208),
    lineOf(0xA6563F, 5),
  );
  for (final (x, y) in const [
    (-860.0, 1204.0), (-600.0, 1204.0), (-330.0, 1203.0), (-80.0, 1202.0), //
    (356.0, 1190.0),
    (558.0, 1196.0),
    (755.0, 1208.0),
    (962.0, 1216.0),
    (1180.0, 1220.0), //
    (1410.0, 1220.0), (1660.0, 1218.0),
  ]) {
    canvas
      ..drawRect(
        Rect.fromCenter(center: Offset(x, y), width: 68, height: 26),
        fillOf(0xCFC4A4),
      )
      ..drawRect(Rect.fromLTWH(x - 34, y + 3, 68, 10), fillOf(0x93835F));
  }

  // The boats: two friends by the rocks, two below the fall, two coming closer.
  _oar(canvas, const Offset(96, 1168), const Offset(-24, 1216), 1);
  _rower(canvas, 186, 1172, 1.12, 0xE8C32F, -1);
  _rower(canvas, 34, 1172, 1.12, 0x5E7394, 1);
  _boat(canvas, 130, 1206, 350, 0xE3E6DC);
  _oar(canvas, const Offset(150, 1164), const Offset(16, 1228), 1);
  _rower(canvas, 522, 1194, 1.2, 0xB9A58C, -1);
  _rower(canvas, 492, 1222, 1.2, 0x27324A, 1);
  _oar(canvas, const Offset(560, 1212), const Offset(744, 1202), 1);
  _oar(canvas, const Offset(446, 1206), const Offset(268, 1244), 1);
  _boat(canvas, 500, 1272, 246, 0x2F7FC4);
  _rower(canvas, 916, 1388, 1.8, 0xC5402F, 1);
  _rower(canvas, 1050, 1388, 1.8, 0xD9C79E, -1);
  _boat(canvas, 980, 1462, 470, 0x2F7FC4);
  _oar(canvas, const Offset(980, 1370), const Offset(1140, 1500), 1.6);

  // The fig that covers the foot of the left wall, and leaves close to us.
  for (final (rect, count) in const [
    (Rect.fromLTRB(-240, 700, 230, 900), 200),
    (Rect.fromLTRB(80, 580, 290, 760), 90),
    (Rect.fromLTRB(-820, 640, -180, 940), 260),
    (Rect.fromLTRB(-1200, 520, -760, 900), 160),
  ]) {
    _leaves(canvas, random, rect, count, 15, const [0x1C4738, 0x28604A, 0x3E8160]);
  }
  _leaves(canvas, random, const Rect.fromLTRB(-1160, 1500, -120, 2200), 260, 32, const [
    0x123330, 0x1D4C3E, 0x2F6E4C, //
  ]);
  _leaves(canvas, random, const Rect.fromLTRB(1080, 1610, 2100, 2200), 220, 32, const [
    0x123330, 0x1D4C3E, 0x2F6E4C, //
  ]);
  canvas.restore();
}

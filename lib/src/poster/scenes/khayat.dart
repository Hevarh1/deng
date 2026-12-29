import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

typedef _Points = List<(double, double)>;

const _dome = 0xFFF4DE, _cream = 0xF9E2BC, _sand = 0xE6B987, _brick = 0xD39F70;
const _dusk = 0xA87D7C, _deep = 0x86616F, _edge = 0xB98662, _tile = 0x2C9F97;

/// A dome or half dome standing on [base].
Path _domed(double x, double half, double top, double base) => Path()
  ..moveTo(x - half, base)
  ..cubicTo(x - half * .94, base - (base - top) * .72, x - half * .5, top, x, top)
  ..cubicTo(x + half * .5, top, x + half * .94, base - (base - top) * .72, x + half, base)
  ..close();

/// A window with a pointed head and its pierced screen.
void _pierced(Canvas canvas, double x, double top, double half, double h, int stone) {
  final shape = archway(x, top + h, half * 2, h);
  canvas
    ..drawPath(archway(x, top + h + 2, half * 2 + 5, h + 5), fillOf(stone))
    ..drawPath(shape, fillOf(0x6E4A58));
  final holes = <Offset>[];
  for (var y = top + half * .8, row = 0; y < top + h; y += 5, row++) {
    for (var dx = -half + (row.isEven ? 3 : 5.5); dx < half - 1; dx += 5) {
      holes.add(Offset(x + dx, y));
    }
  }
  canvas.drawPoints(
    PointMode.points,
    holes,
    lineOf(stone, 2.6)..strokeCap = StrokeCap.round,
  );
}

/// One of the two minarets: eight-sided shaft, two balconies on stalactites, the open
/// lantern on its columns and the bulb with the crescent. Its axis runs at x = 0.
void _minaret(Canvas canvas, double foot) {
  void slab(double top, double a, double low, double b, int color, [int? side]) {
    canvas.drawPath(polygon([(-a, top), (a, top), (b, low), (-b, low)]), fillOf(color));
    if (side != null) {
      canvas.drawPath(
        polygon([(a * .4, top), (a, top), (b, low), (b * .4, low)]),
        fillOf(side),
      );
    }
  }

  // Shaft: the lower part with tall panels, the upper with ribs that end in points.
  slab(756, 44, foot, 44, _brick, _dusk);
  canvas.drawRect(const Rect.fromLTRB(-9, 776, 1, 787), fillOf(_tile));
  for (final (x, half) in const [(-31.0, 7.0), (-4.0, 11.0), (30.0, 8.0)]) {
    canvas
      ..drawPath(archway(x, foot + 30, half * 2, foot + 30 - 818), lineOf(0xBFC4C8, 3))
      ..drawPath(archway(x, foot + 30, half, foot + 30 - 830), fillOf(0xCDB9A8));
  }
  slab(452, 42, 666, 44, _brick, _dusk);
  final ribs = lineOf(0xA97A62, 3);
  for (final x in const [-28.0, 0.0, 28.0]) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(x - 9, 466)
          ..lineTo(x + 9, 466)
          ..lineTo(x + 9, 500)
          ..lineTo(x + 14, 514)
          ..moveTo(x - 9, 466)
          ..lineTo(x - 9, 500)
          ..lineTo(x - 14, 514),
        ribs,
      )
      ..drawPath(
        Path()
          ..moveTo(x - 9, 660)
          ..lineTo(x - 9, 534)
          ..lineTo(x, 520)
          ..lineTo(x + 9, 534)
          ..lineTo(x + 9, 660),
        ribs,
      );
  }
  // The balconies.
  for (final (rail, half) in const [(372.0, 58.0), (680.0, 63.0)]) {
    slab(rail + 40, half - 2, rail + 84, half - 17, _cream, 0xD9B48F);
    final teeth = <Offset>[];
    for (var row = 0; row < 3; row++) {
      final wide = half - 6 - row * 5;
      for (var x = -wide; x <= wide; x += wide / 5) {
        teeth.addAll([Offset(x, rail + 47 + row * 12), Offset(x, rail + 54 + row * 12)]);
      }
    }
    canvas.drawPoints(PointMode.lines, teeth, lineOf(0xB78C72, 3.4));
    canvas.drawRect(
      Rect.fromLTRB(-half + 15, rail + 82, half - 15, rail + 86),
      fillOf(_tile),
    );
    slab(rail - 8, half + 2, rail, half + 2, _dome, 0xE4C6A2);
    slab(rail, half - 2, rail + 42, half - 4, _cream, 0xE0BE98);
    for (final (x, w) in const [
      (-.84, 8.0), (-.58, 12.0), (-.24, 16.0), (.14, 16.0), //
      (.48, 14.0), (.78, 9.0),
    ]) {
      canvas.drawRect(
        Rect.fromLTWH(x * half - w / 2 + 2, rail + 4, w, 26),
        fillOf(0x5A5566),
      );
    }
    for (var i = 0; i < 8; i++) {
      final x = -half + 3 + i * (half * 2 - 6) / 7;
      canvas
        ..drawCircle(Offset(x, rail - 17), 5, fillOf(_dome))
        ..drawRect(Rect.fromLTRB(x - 2.4, rail - 14, x + 2.4, rail - 6), fillOf(_cream));
    }
  }
  // The lantern.
  slab(268, 24, 356, 24, 0xC9A3A0);
  for (final (x, color) in const [
    (-32.0, _dome), (-15.0, _cream), (0.0, 0xD9B48F), //
    (14.0, _cream), (31.0, 0xE0BE98),
  ]) {
    canvas
      ..drawRect(Rect.fromLTRB(x - 4, 276, x + 4, 360), fillOf(color))
      ..drawRect(Rect.fromLTRB(x - 6.5, 266, x + 6.5, 278), fillOf(color));
  }
  slab(236, 39, 270, 38, _cream, 0xE0BE98);
  for (final (x, w) in const [(-24.0, 9.0), (0.0, 13.0), (25.0, 9.0)]) {
    canvas.drawPath(archway(x, 271, w, 22, pointed: false), fillOf(0x7A5564));
  }
  for (var x = -32.0; x < 36; x += 9) {
    canvas.drawRect(Rect.fromLTWH(x, 229, 4, 10), fillOf(0xB78C72));
  }
  canvas
    ..drawPath(
      Path()
        ..moveTo(-42, 230)
        ..quadraticBezierTo(-30, 220, -26, 200)
        ..lineTo(26, 200)
        ..quadraticBezierTo(30, 220, 42, 230)
        ..close(),
      fillOf(_dome),
    )
    ..drawRect(const Rect.fromLTRB(-27, 197, 27, 203), fillOf(_cream))
    ..drawPath(
      Path()
        ..moveTo(-15, 198)
        ..quadraticBezierTo(-12, 184, -18, 172)
        ..cubicTo(-32, 148, -18, 124, 0, 106)
        ..cubicTo(18, 124, 32, 148, 18, 172)
        ..quadraticBezierTo(12, 184, 15, 198)
        ..close(),
      fillOf(_dome),
    )
    ..drawPath(
      Path()
        ..moveTo(6, 198)
        ..quadraticBezierTo(4, 184, 8, 172)
        ..cubicTo(18, 148, 10, 124, 0, 106)
        ..cubicTo(18, 124, 32, 148, 18, 172)
        ..quadraticBezierTo(12, 184, 15, 198)
        ..close(),
      fillOf(0xE9CFAE),
    )
    ..drawOval(const Rect.fromLTRB(-7, 92, 7, 106), fillOf(_dome))
    ..drawPath(polygon(const [(-5, 94), (-2, 72), (2, 72), (5, 94)]), fillOf(_dome));
  drawMoon(canvas, const Offset(-1, 63), 10, _dome);
}

/// The Jalil Khayat mosque in Erbil in the first lilac light of the day: the great dome
/// over its falling half domes, two square towers with small domes, and two minarets.
void khayat(Canvas canvas) {
  final random = Random(9);
  drawSky(canvas, 0xA99BD6, 0xCDBFE8, 0xFBDCCB);
  drawCloud(canvas, -280, -1010, 230, const Color(0x4DFFFFFF));
  drawCloud(canvas, 320, -945, 250, const Color(0x40FFFFFF));
  drawCloud(canvas, -400, -430, 230, const Color(0x80FFF4EA));
  drawCloud(canvas, 370, -360, 260, const Color(0x99FFF4EA));
  // The pigeons of the city.
  drawBirds(canvas, const Color(0xFFFFFFFF), const [
    (-60, -372, 32), (-22, -392, 26), (-96, -396, 22), (30, -366, 24), (280, -300, 28), //
    (316, -318, 22),
  ]);
  // The town behind, only a haze.
  drawLand(canvas, 0xDDBFD0, const [(-760, -70), (-300, -96), (200, -84), (760, -108)]);
  drawHouses(
    canvas,
    random,
    base: (x) => 6,
    from: -760,
    to: 760,
    walls: const [0xD0AEC2, 0xC9A6BC, 0xDABBCB],
    window: 0xB890AC,
    size: 1.5,
  );

  // From here the numbers are pixels of the photograph, cut to 1000 by 1300 around the
  // mosque. The photograph leans a little, and is turned upright.
  canvas
    ..save()
    ..scale(.4)
    ..rotate(.022)
    ..translate(-500, -1160);
  void patch(int color, _Points shape) => canvas.drawPath(polygon(shape), fillOf(color));
  void box(int color, double l, double t, double r, double b) =>
      canvas.drawRect(Rect.fromLTRB(l, t, r, b), fillOf(color));
  void dome(double x, double half, double top, double base, [int lit = _dome, int? dim]) {
    final shape = _domed(x, half, top, base);
    canvas
      ..drawPath(shape, fillOf(lit))
      ..save()
      ..clipPath(shape)
      ..drawPath(
        Path()
          ..moveTo(x + half * .2, top - 4)
          ..quadraticBezierTo(
            x + half * .72,
            top + (base - top) * .4,
            x + half * .62,
            base,
          )
          ..lineTo(x + half * 1.2, base)
          ..lineTo(x + half * 1.2, top - 4)
          ..close(),
        fillOf(dim ?? 0xE9CFB4),
      )
      ..restore();
  }

  void drum(double l, double r, double t, double b, List<double> at, double half) {
    box(_cream, l, t, r, b);
    box(0xE5C6A0, l + (r - l) * .78, t, r, b);
    box(_dome, l - 3, t - 2, r + 3, t + 3);
    for (final x in at) {
      _pierced(canvas, x, t + 9, half, b - t - 13, _cream);
      box(0xC99F80, x + half + 6, t + 3, x + half + 9, b);
    }
  }

  // The minarets stand at the back corners; seen from here the right one is a little higher.
  for (final (x, y) in const [(88.0, 0.0), (870.0, -32.0)]) {
    canvas
      ..save()
      ..translate(x, y + 60)
      ..rotate(-.022)
      ..translate(0, -60);
    _minaret(canvas, 1010);
    canvas.restore();
  }

  // The side half domes, the left one lit and the right one in shade.
  dome(300, 100, 764, 872, _dome, _cream);
  box(_cream, 196, 838, 320, 890);
  dome(690, 106, 748, 830, _dusk, _deep);
  patch(_dusk, const [(676, 806), (820, 812), (832, 880), (676, 880)]);
  patch(_deep, const [(676, 806), (820, 812), (821, 818), (676, 812)]);
  // The great dome on its ring of windows.
  dome(492, 160, 535, 656);
  canvas
    ..drawRect(const Rect.fromLTRB(486, 516, 491, 536), fillOf(0x5A5566))
    ..drawOval(const Rect.fromLTRB(483, 516, 494, 530), fillOf(0x5A5566))
    ..drawOval(const Rect.fromLTRB(484, 506, 493, 517), fillOf(0x5A5566))
    ..drawOval(const Rect.fromLTRB(486, 496, 491, 507), fillOf(0x5A5566));
  drum(343, 644, 650, 722, const [378, 410, 463, 520, 573, 616], 9.5);
  // Stairs of masonry that come down from it on both sides.
  final steps = <(double, double)>[(330, 880), (366, 880)];
  for (var i = 0; i <= 6; i++) {
    steps.addAll([(366 + i * 8.0, 772 - i * 8.4), (374 + i * 8.0, 772 - i * 8.4)]);
  }
  for (var i = 0; i <= 8; i++) {
    steps.addAll([(570 + i * 8.0, 720 + i * 9.0), (578 + i * 8.0, 720 + i * 9.0)]);
  }
  steps.addAll([(680, 800), (680, 880)]);
  patch(_cream, steps);
  final treads = <Offset>[];
  for (var i = 3; i < steps.length - 3; i++) {
    treads.addAll([
      Offset(steps[i].$1, steps[i].$2 + 1.5),
      Offset(steps[i + 1].$1, steps[i + 1].$2 + 1.5),
    ]);
  }
  canvas.drawPoints(PointMode.lines, treads, lineOf(_edge, 3));
  // The four-square turrets.
  for (final (l, r, cap, ledge, low) in const [
    (307.0, 353.0, 652.0, 742.0, 880.0),
    (620.0, 673.0, 636.0, 735.0, 880.0),
  ]) {
    dome((l + r) / 2, (r - l) / 2, cap, cap + 32);
    box(_cream, l, cap + 30, r, low);
    box(0xE0BE98, l + (r - l) * .74, cap + 30, r, low);
    box(_dome, l - 3, cap + 28, r + 3, cap + 34);
    box(_dome, l - 4, ledge, r + 4, ledge + 5);
    box(_edge, l - 4, ledge + 5, r + 4, ledge + 7);
  }
  // The first half dome in front, and the second below it with its two small companions.
  dome(494, 122, 734, 802);
  drum(368, 636, 799, 848, const [392, 427, 469, 514, 556, 597], 8.5);
  patch(_cream, const [
    (352, 940), (352, 900), (384, 884), (412, 866), (430, 846), (556, 846), (572, 862), //
    (590, 874), (604, 890), (664, 890), (664, 940),
  ]);
  dome(357, 28, 878, 908);
  dome(632, 29, 862, 896);
  box(0xE0BE98, 600, 894, 664, 966);
  _pierced(canvas, 626, 904, 6, 24, _cream);
  dome(490, 78, 854, 898);
  drum(404, 592, 895, 942, const [433, 472, 517, 555], 8.5);

  // The wings: small domes and a window on the left, the right one in shade.
  box(_cream, 86, 934, 134, 1010);
  dome(128, 40, 906, 938);
  dome(112, 30, 971, 1004);
  box(_sand, 62, 1008, 134, 1310);
  box(_cream, 58, 1003, 134, 1010);
  canvas.drawPath(archway(110, 1310, 44, 258), fillOf(_brick));
  _pierced(canvas, 110, 1074, 11, 42, _cream);
  _pierced(canvas, 110, 1154, 11, 42, _cream);
  box(_cream, 38, 974, 64, 1030);
  box(_dome, 35, 968, 66, 976);
  box(0x5A5566, 54, 990, 62, 1002);
  patch(0xD9B48F, const [(40, 1030), (62, 1030), (62, 1064), (54, 1050)]);
  dome(880, 42, 878, 912, 0xC9A3A0, _dusk);
  dome(885, 32, 940, 980, 0xC9A3A0, _dusk);
  box(_deep, 860, 910, 924, 942);
  box(_dusk, 860, 978, 962, 1310);
  box(0xC9A3A0, 860, 975, 966, 981);
  box(_deep, 940, 981, 962, 1310);
  canvas.drawPath(archway(900, 1310, 46, 290), fillOf(_deep));
  for (final y in const [1048.0, 1138.0, 1226.0]) {
    _pierced(canvas, 900, y, 12, 52, 0xB98F92);
  }

  // The middle of the front, with its pierced panel and two more small domes.
  dome(364, 34, 948, 982);
  dome(630, 33, 934, 970, 0xF3DCC2, 0xC9A3A0);
  patch(_sand, const [
    (314, 982),
    (398, 982),
    (398, 942),
    (594, 942),
    (594, 968),
    (690, 968),
    (690, 1310), //
    (314, 1310),
  ]);
  box(_dome, 394, 938, 598, 946);
  box(_dome, 312, 979, 398, 986);
  box(_dome, 590, 964, 692, 971);
  box(_edge, 398, 946, 594, 949);
  box(0xC4A47C, 414, 953, 576, 994);
  final ticks = <Offset>[
    for (var row = 0; row < 4; row++)
      for (var x = 418.0; x < 574; x += 5) ...[
        Offset(x, 956 + row * 10),
        Offset(x, 963 + row * 10),
      ],
  ];
  canvas.drawPoints(PointMode.lines, ticks, lineOf(0x9A7D60, 2));
  for (final x in const [364.0, 634.0]) {
    canvas
      ..drawPath(archway(x, 1310, 68, 290), fillOf(_edge))
      ..drawPath(archway(x, 1310, 60, 284), fillOf(_brick));
    _pierced(canvas, x, 1042, 16, 58, _cream);
    _pierced(canvas, x, 1134, 16, 56, _cream);
    _pierced(canvas, x, 1222, 16, 56, _cream);
  }

  // The two square towers with their band of turquoise tiles.
  for (final (l, r, top, d, half, crown, a, b, arch) in const [
    (133.0, 329.0, 892.0, 232.0, 74.0, 832.0, 188.0, 275.0, 944.0),
    (662.0, 862.0, 872.0, 758.0, 78.0, 813.0, 724.0, 806.0, 924.0),
  ]) {
    canvas
      ..drawRect(Rect.fromLTRB(d - 2, crown - 28, d + 2, crown), fillOf(0x5A5566))
      ..drawOval(Rect.fromLTRB(d - 4, crown - 14, d + 4, crown - 4), fillOf(0x5A5566));
    dome(d, half, crown, top - 2);
    box(_sand, l, top, r, 1310);
    box(_dome, l - 4, top - 6, r + 4, top + 1);
    box(_tile, l + 4, top + 7, r - 4, top + 19);
    box(_edge, l + 8, top + 28, r - 8, top + 31);
    for (final x in [a, b]) {
      canvas
        ..drawPath(archway(x, 1310, 70, 1310 - arch), fillOf(_edge))
        ..drawPath(archway(x, 1310, 60, 1304 - arch), fillOf(_sand))
        ..drawPath(archway(x, 1310, 46, 1296 - arch), fillOf(_brick));
      for (final y in const [28.0, 120.0, 208.0, 296.0]) {
        _pierced(canvas, x, arch + y, 16, 58, _cream);
      }
    }
  }
  // The long shadow that the left of the building throws over the right tower.
  final shadow = Paint()..color = const Color(0x5C6B4470);
  canvas
    ..drawPath(
      polygon(const [
        (662, 960),
        (720, 976),
        (862, 1046),
        (862, 1310),
        (690, 1310),
        (690, 968),
        (662, 968), //
      ]),
      shadow,
    )
    ..drawPath(
      polygon(const [
        (580, 1076),
        (640, 1112),
        (690, 1160),
        (690, 1310),
        (600, 1310),
        (600, 1120),
      ]),
      shadow,
    );

  // The porch, under its own half dome, with a panel of blue tiles.
  dome(498, 76, 1038, 1082);
  drum(414, 588, 1080, 1118, const [430, 452, 481, 514, 544, 568], 6.5);
  box(_sand, 403, 1118, 598, 1310);
  box(_dome, 399, 1112, 602, 1120);
  box(_edge, 412, 1128, 590, 1131);
  box(0x2F3F9A, 420, 1146, 576, 1170);
  canvas.drawRect(const Rect.fromLTRB(424, 1150, 572, 1166), lineOf(_tile, 2));
  for (var x = 434.0; x < 568; x += 11) {
    canvas
      ..drawArc(Rect.fromLTWH(x - 5, 1153, 10, 10), 0, 4.4, false, lineOf(_dome, 1.8))
      ..drawCircle(Offset(x, 1158), 1.6, fillOf(0xE5B94A));
  }
  canvas.restore();

  // The dark conifers on the left and the trees along the wall.
  void conifer(double x, double y, double h) {
    canvas.drawRect(Rect.fromLTRB(x - 4, y - h * .2, x + 4, y), fillOf(0x4A3346));
    for (final (dark, shift) in const [(0x3F5566, 0.0), (0x5D7C7E, 5.0)]) {
      for (var i = 0; i < 11; i++) {
        final t = i / 11;
        final w = h * (.05 + t * .2) * (i.isEven ? 1 : .8) * (shift == 0 ? 1 : .5);
        final top = y - h + h * .88 * t;
        canvas.drawPath(
          Path()
            ..moveTo(x + shift, top)
            ..quadraticBezierTo(
              x + shift + w * .5,
              top + h * .1,
              x + shift + w,
              top + h * .13,
            )
            ..quadraticBezierTo(x + shift, top + h * .1, x + shift - w, top + h * .13)
            ..quadraticBezierTo(x + shift - w * .5, top + h * .1, x + shift, top)
            ..close(),
          fillOf(dark),
        );
      }
    }
  }

  void broadleaf(double x, double y, double r, int dark, int light) {
    canvas.drawRect(Rect.fromLTRB(x - r * .07, y - r, x + r * .07, y), fillOf(0x5A4048));
    for (var i = 0; i < 26; i++) {
      final a = random.nextDouble() * 2 * pi, f = sqrt(random.nextDouble()) * r * .75;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + cos(a) * f, y - r * 1.35 + sin(a) * f * .95),
          width: r * .62,
          height: r * .4,
        ),
        fillOf(i < 16 ? dark : light),
      );
    }
  }

  conifer(-676, 60, 330);
  conifer(-620, 60, 380);
  conifer(-532, 60, 404);
  conifer(-318, 60, 300);
  conifer(-440, 60, 250);
  conifer(470, 60, 250);
  conifer(640, 60, 330);
  for (final (x, r) in const [
    (-380.0, 44.0), (-250.0, 40.0), (-196.0, 34.0), (-150.0, 42.0), (-86.0, 36.0), //
    (-30.0, 30.0),
    (12.0, 26.0),
    (42.0, 30.0),
    (178.0, 38.0),
    (236.0, 44.0),
    (310.0, 40.0),
    (390.0, 46.0),
    (560.0, 46.0),
    (730.0, 44.0), //
    (-580.0, 40.0), (-730.0, 46.0),
  ]) {
    broadleaf(x, 62, r, 0x54707A, 0x7F9E88);
  }

  // The fence: brick pillars crowned with balls of turquoise tiles, as around the court.
  canvas.drawRect(const Rect.fromLTRB(-760, 50, 760, 78), fillOf(0xCFA078));
  canvas.drawRect(const Rect.fromLTRB(-760, 48, 760, 53), fillOf(_dome));
  final bars = <Offset>[
    for (var x = -758.0; x < 760; x += 7) ...[Offset(x, 26), Offset(x, 50)],
  ];
  canvas
    ..drawPoints(PointMode.lines, bars, lineOf(0x4E4560, 1.8))
    ..drawLine(const Offset(-760, 28), const Offset(760, 28), lineOf(0x4E4560, 2.4));
  for (var x = -720.0; x < 760; x += 96) {
    canvas
      ..drawRect(Rect.fromLTRB(x - 11, 20, x + 11, 78), fillOf(_sand))
      ..drawRect(Rect.fromLTRB(x + 4, 20, x + 11, 78), fillOf(_edge))
      ..drawRect(Rect.fromLTRB(x - 13, 15, x + 13, 21), fillOf(_dome))
      ..drawOval(Rect.fromLTRB(x - 11, -8, x + 11, 16), fillOf(_tile))
      ..drawOval(Rect.fromLTRB(x - 7, -4, x + 1, 7), fillOf(0x6CC7BC))
      ..drawRect(Rect.fromLTRB(x - 2, -14, x + 2, -6), fillOf(0x4E4560));
  }
  // The pavement, the street, a red car and people on their way.
  canvas
    ..drawRect(const Rect.fromLTRB(-760, 78, 760, 104), fillOf(0xE9CFC4))
    ..drawRect(const Rect.fromLTRB(-760, 104, 760, 111), fillOf(0xA98AA0))
    ..drawRect(const Rect.fromLTRB(-760, 111, 760, 900), fillOf(0x7D6A8C));
  for (var x = -740.0; x < 760; x += 120) {
    canvas.drawRect(Rect.fromLTWH(x, 146, 64, 5), fillOf(0xE9DDEB));
  }
  for (var x = -752.0; x < 760; x += 30) {
    canvas.drawLine(Offset(x, 78), Offset(x + 4, 104), lineOf(0xCFAFAF, 1.8));
  }
  for (final (x, h, color, dress) in const [
    (-128.0, 58.0, 0x4A3A5A, false), (-104.0, 40.0, 0xB5483C, false), //
    (-300.0, 56.0, 0x2F6F78, true), (126.0, 60.0, 0x3A3346, false), //
    (150.0, 56.0, 0x7A3550, true), (420.0, 58.0, 0x4A3A5A, false), //
    (-520.0, 58.0, 0x4A3A5A, false),
  ]) {
    drawPerson(canvas, x, 102, h, color, dress: dress);
  }
  canvas
    ..save()
    ..translate(16, 134)
    ..drawOval(const Rect.fromLTRB(-64, -6, 66, 7), fillOf(0x5F4F70))
    ..drawPath(
      Path()
        ..moveTo(-60, -4)
        ..quadraticBezierTo(-64, -22, -48, -25)
        ..lineTo(-32, -28)
        ..quadraticBezierTo(-16, -46, 6, -46)
        ..quadraticBezierTo(38, -46, 50, -30)
        ..quadraticBezierTo(64, -26, 61, -4)
        ..close(),
      fillOf(0xC5353F),
    )
    ..drawPath(
      Path()
        ..moveTo(-22, -28)
        ..quadraticBezierTo(-10, -41, 5, -41)
        ..lineTo(5, -28)
        ..close(),
      fillOf(0x4E4560),
    )
    ..drawPath(
      Path()
        ..moveTo(10, -28)
        ..lineTo(10, -41)
        ..quadraticBezierTo(32, -41, 42, -28)
        ..close(),
      fillOf(0x4E4560),
    )
    ..drawRect(const Rect.fromLTRB(-60, -12, 61, -8), fillOf(0x9A2434))
    ..drawOval(const Rect.fromLTRB(-61, -22, -50, -15), fillOf(0xFFF4DE));
  for (final x in const [-36.0, 38.0]) {
    canvas
      ..drawCircle(Offset(x, -3), 11, fillOf(0x332B40))
      ..drawCircle(Offset(x, -3), 5, fillOf(0xCFC4D6));
  }
  canvas.restore();

  // The green shoots we look through.
  final leaves = [Path(), Path(), Path()];
  void shoot(double x, double y, double h, double lean) {
    for (var i = 0; i < 15; i++) {
      final t = i / 14;
      final at = Offset(x + lean * t * t, y - h * t);
      final side = i.isEven ? 1.0 : -1.0;
      final long = h * (.3 - t * .14);
      final angle = -pi / 2 + side * (.85 - t * .5) + lean / h * .8;
      final way = Offset(cos(angle), sin(angle)), across = Offset(-way.dy, way.dx);
      leaves[(i + x.toInt().abs()) % 3]
        ..moveTo(at.dx, at.dy)
        ..quadraticBezierTo(
          at.dx + way.dx * long * .5 + across.dx * long * .17,
          at.dy + way.dy * long * .5 + across.dy * long * .17,
          at.dx + way.dx * long,
          at.dy + way.dy * long,
        )
        ..quadraticBezierTo(
          at.dx + way.dx * long * .5 - across.dx * long * .17,
          at.dy + way.dy * long * .5 - across.dy * long * .17,
          at.dx,
          at.dy,
        )
        ..close();
    }
  }

  canvas.drawRect(const Rect.fromLTRB(-760, 262, 760, 900), fillOf(0x2C5548));
  for (var i = 0; i < 74; i++) {
    final x = -770 + i * 21 + random.nextDouble() * 14;
    final far = (x.abs() / 760);
    shoot(
      x,
      300,
      86 + far * far * 190 + random.nextDouble() * 54,
      random.nextDouble() * 50 - 25,
    );
  }
  for (final (i, color) in const [0x2C5548, 0x47805A, 0x7DAA62].indexed) {
    canvas.drawPath(leaves[i], fillOf(color));
  }
}

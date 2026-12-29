import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// The black goat-hair tent of the nomads in the summer pasture, with the flock, the
/// churn and the kettle on the fire.
void tent(Canvas canvas) {
  drawSky(canvas, 0x7CCBD0, 0xA9DFDB, 0xF6EDC8);
  drawCloud(canvas, 280, -1016, 270, const Color(0x66FFFFFF));
  drawCloud(canvas, -340, -870, 230, const Color(0x59FFFFFF));
  drawCloud(canvas, 400, -560, 220, const Color(0x59FFFFFF));
  drawCloud(canvas, -210, -410, 280, const Color(0xCCFFFFFF));
  drawBirds(canvas, const Color(0xFF4F6B7A), const [
    (200, -420, 46), (258, -446, 32), (-280, -1040, 44), //
  ]);
  final random = Random(18);
  _range(canvas, random);
  drawLand(canvas, 0x86A98C, const [
    (-760, -250), (-520, -296), (-280, -250), (-40, -214), (220, -262), (480, -318), //
    (760, -290),
  ]);
  // Oaks, scattered on the slopes as they are in the Zagros.
  drawBushes(
    canvas,
    random,
    0x6C9176,
    70,
    const Rect.fromLTRB(-760, -236, -240, -150),
    8,
  );
  drawBushes(canvas, random, 0x6C9176, 70, const Rect.fromLTRB(260, -250, 760, -160), 8);
  drawLand(canvas, 0xA5B764, const [
    (-760, -150), (-500, -196), (-200, -140), (120, -150), (420, -204), (760, -160), //
  ]);
  // Two more tents and a flock, further up.
  _farTent(canvas, -520, -150, .9);
  _farTent(canvas, 520, -160, 1.05);
  _farTent(canvas, 640, -136, .8);
  for (var i = 0; i < 46; i++) {
    final x = -700 + random.nextDouble() * 260, y = -128 + random.nextDouble() * 30;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 9, height: 6),
      fillOf(i % 5 == 0 ? 0x4A3B36 : 0xF7F0DC),
    );
  }
  drawLand(canvas, 0xBFC25E, const [
    (-760, -70), (-430, -100), (0, -70), (430, -104), (760, -76), //
  ]);
  drawBushes(canvas, random, 0x8FA64A, 60, const Rect.fromLTRB(-760, -60, 760, -10), 9);
  drawLand(canvas, 0xCFCB66, const [(-760, -8), (-300, -22), (300, -14), (760, -2)]);

  _tent(canvas, random);
  // Trodden earth in front.
  for (final (x, y, w, h) in const [
    (-60.0, 46.0, 560.0, 26.0),
    (190.0, 62.0, 380.0, 24.0),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      fillOf(0xE2CF86),
    );
  }
  _wash(canvas);
  drawLand(canvas, 0xAFBB53, const [
    (-760, 96),
    (-360, 76),
    (80, 104),
    (460, 78),
    (760, 92),
  ]);
  for (final (x, y, s, dark, left) in const [
    (520.0, 60.0, .82, false, true),
    (590.0, 78.0, .9, true, false),
    (660.0, 58.0, .8, false, true), //
    (450.0, 84.0, .9, false, false),
    (-590.0, 70.0, .85, false, false),
    (-520.0, 92.0, .95, true, true),
    (-660.0, 98.0, .95, false, true),
    (330.0, 112.0, 1.05, false, true),
    (410.0, 138.0, 1.15, false, false),
    (520.0, 142.0, 1.2, false, true), (620.0, 128.0, 1.15, true, true),
  ]) {
    _sheep(canvas, x, y, s, dark, left);
  }
  _churn(canvas, 150, 122);
  _dog(canvas, 292, 180);
  _hearth(canvas, -204, 158);
  _front(canvas, random);
}

/// The range behind, with snow left in its gullies.
void _range(Canvas canvas, Random random) {
  const ridge = [
    (-760.0, -330.0),
    (-660.0, -362.0),
    (-560.0, -340.0),
    (-450.0, -352.0),
    (-330.0, -398.0), //
    (-240.0, -424.0), (-170.0, -412.0), (-80.0, -420.0), (0.0, -392.0), (70.0, -396.0),
    (150.0, -432.0), (230.0, -438.0), (320.0, -400.0), (420.0, -366.0), (520.0, -388.0),
    (640.0, -360.0), (760.0, -378.0),
  ];
  final shape = polygon([...ridge, (760, -160), (-760, -160)]);
  canvas
    ..drawPath(shape, fillOf(0x9FA3C0))
    ..save()
    ..clipPath(shape);
  final dark = Path(), snow = Path();
  for (var x = -760.0; x < 760; x += 22 + random.nextDouble() * 40) {
    var i = 0;
    while (ridge[i + 1].$1 < x) {
      i++;
    }
    final (x0, y0) = ridge[i];
    final (x1, y1) = ridge[i + 1];
    final top = y0 + (y1 - y0) * (x - x0) / (x1 - x0);
    final h = 60 + random.nextDouble() * 70;
    dark.addPolygon([
      Offset(x, top),
      Offset(x + 14, top + h * .5),
      Offset(x + 4, top + h * .7),
      Offset(x + 20, top + h * 1.4),
      Offset(x - 8, top + h * .8),
    ], true);
    // Only the high part keeps its snow.
    final deep = (-352 - top).clamp(0, 90) * (.7 + random.nextDouble() * .6);
    if (deep < 6) continue;
    for (final (dx, s) in const [(0.0, 1.0), (17.0, .7)]) {
      snow.addPolygon([
        Offset(x + dx - 30, top + 10),
        Offset(x + dx - 30, top - 30),
        Offset(x + dx + 30, top - 30),
        Offset(x + dx + 30, top + 8),
        Offset(x + dx + 20, top + deep * .5 * s),
        Offset(x + dx + 8, top + deep * .42 * s),
        Offset(x + dx + 13, top + deep * 1.25 * s),
        Offset(x + dx - 1, top + deep * .6 * s),
        Offset(x + dx - 7, top + deep * .95 * s),
      ], true);
    }
  }
  canvas
    ..drawPath(dark, fillOf(0x8389AE))
    ..drawPath(snow, fillOf(0xFBF9F0))
    ..restore();
}

void _farTent(Canvas canvas, double x, double y, double s) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s)
    ..drawPath(
      polygon(const [
        (-52, 0),
        (-50, -14),
        (-30, -26),
        (0, -24),
        (30, -27),
        (52, -12),
        (54, 0),
      ]),
      fillOf(0x3E2C2A),
    )
    ..drawPath(
      polygon(const [
        (-50, -14),
        (-30, -26),
        (0, -24),
        (30, -27),
        (52, -12),
        (24, -15),
        (0, -11),
        (-26, -14),
      ]),
      fillOf(0x6A4A3E),
    )
    ..drawLine(const Offset(-26, 0), const Offset(-28, -18), lineOf(0xD8B98A, 2))
    ..drawLine(const Offset(24, 0), const Offset(23, -19), lineOf(0xD8B98A, 2))
    ..restore();
}

/// The tent, in the units of the photographs it was measured in: a long low roof on
/// three rows of poles, open in front, its back wall held down by a wall of stones.
void _tent(Canvas canvas, Random random) {
  canvas
    ..save()
    ..translate(-404, -335)
    ..scale(.54);
  void pole(double x0, double y0, double x1, double y1, [double w = 13]) {
    canvas
      ..drawLine(Offset(x0, y0), Offset(x1, y1), lineOf(0xC59A66, w))
      ..drawLine(
        Offset(x0 + w * .28, y0),
        Offset(x1 + w * .28, y1),
        lineOf(0x8F6741, w * .42),
      );
  }

  // Inside: the back wall of woven strips, stitched together with pale yarn.
  final inside = polygon(const [
    (26, 322),
    (318, 352),
    (760, 345),
    (1240, 352),
    (1470, 366),
    (1482, 640),
    (1300, 664), //
    (780, 650), (336, 632), (40, 600),
  ]);
  canvas
    ..drawPath(inside, fillOf(0x33262B))
    ..save()
    ..clipPath(inside);
  final seam = lineOf(0x8E7A68, 3.4);
  for (final y in const [402.0, 436.0, 470.0, 504.0, 536.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(20, y - 24)
        ..quadraticBezierTo(180, y + 14, 336, y - 8)
        ..quadraticBezierTo(560, y + 26, 780, y)
        ..quadraticBezierTo(1010, y + 26, 1240, y - 2)
        ..quadraticBezierTo(1360, y + 18, 1490, y + 4),
      seam,
    );
    for (var x = 60 + (y * 7) % 90; x < 1460; x += 128) {
      canvas.drawLine(Offset(x, y + 4), Offset(x + 3, y + 30), lineOf(0x6A5850, 3));
    }
  }
  // The low stone wall.
  for (var row = 0; row < 3; row++) {
    for (var x = 30.0 + row * 14; x < 1480; x += 34) {
      canvas.drawOval(
        Rect.fromLTWH(
          x + random.nextDouble() * 6,
          532 + row * 24 + random.nextDouble() * 6,
          36,
          27,
        ),
        fillOf(const [0x9C8D7C, 0x85776B, 0xB3A28C][random.nextInt(3)]),
      );
    }
  }
  canvas.restore();
  // Bedding folded in a stack, sacks woven in stripes, a chest.
  void bale(double x, double y, double w, double h, int color, int band) {
    final shape = RRect.fromLTRBR(x, y - h, x + w, y, Radius.circular(h * .4));
    canvas
      ..drawRRect(shape, fillOf(color))
      ..drawRect(Rect.fromLTWH(x + w * .18, y - h, w * .1, h), fillOf(band))
      ..drawRect(Rect.fromLTWH(x + w * .7, y - h, w * .1, h), fillOf(band))
      ..drawRRect(
        RRect.fromLTRBR(x, y - h * .24, x + w, y, Radius.circular(h * .3)),
        Paint()..color = const Color(0x33200A18),
      );
  }

  for (final (x, y, w, h, color, band) in const [
    (420.0, 606.0, 150.0, 44.0, 0xB23A34, 0xF0D9A8),
    (420.0, 564.0, 146.0, 36.0, 0x2F6F8C, 0xF0D9A8), //
    (424.0, 530.0, 138.0, 34.0, 0xD98B32, 0x8E2A2A),
    (428.0, 498.0, 126.0, 30.0, 0x8E2F4C, 0xE8C27A),
    (570.0, 610.0, 140.0, 46.0, 0x3E6E50, 0xE8C27A),
    (574.0, 566.0, 130.0, 38.0, 0xC9503A, 0x2A2434),
    (860.0, 616.0, 150.0, 48.0, 0x8E2F2F, 0xE9A23C),
    (864.0, 570.0, 140.0, 38.0, 0xE0B65A, 0x7A2A34),
    (1010.0, 618.0, 130.0, 46.0, 0x35507E, 0xE8D2A2),
    (1016.0, 574.0, 118.0, 34.0, 0xA83A4C, 0xF0D9A8),
    (196.0, 594.0, 104.0, 46.0, 0xA5523A, 0xF0D9A8),
  ]) {
    bale(x, y, w, h, color, band);
  }
  // Grain sacks in cream and black stripes with tassels.
  for (final (x, y, w, h) in const [
    (70.0, 588.0, 122.0, 62.0),
    (706.0, 612.0, 118.0, 66.0),
    (1140.0, 624.0, 112.0, 62.0), //
  ]) {
    canvas.drawRRect(
      RRect.fromLTRBR(x, y - h, x + w, y, const Radius.circular(14)),
      fillOf(0xE8D6B4),
    );
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(x + 3, y - h + 11 + i * 10.0),
        Offset(x + w - 3, y - h + 11 + i * 10.0),
        lineOf(0x3A2A30, i.isEven ? 3.6 : 1.8),
      );
    }
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(x + 18 + (i % 3) * (w - 36) / 2, y - h + 16 + (i ~/ 3) * 30),
        5,
        fillOf(const [0xC9372F, 0xE9A23C, 0x2F7480][i % 3]),
      );
    }
  }
  // Inner poles.
  pole(446, 388, 478, 612, 11);
  pole(838, 372, 842, 622, 11);
  pole(1276, 388, 1262, 636, 11);
  // Rugs on the floor.
  canvas
    ..drawPath(
      polygon(const [(300, 612), (780, 616), (800, 664), (250, 640)]),
      fillOf(0x9E2B2E),
    )
    ..drawPath(
      polygon(const [(820, 620), (1230, 628), (1290, 672), (826, 664)]),
      fillOf(0x7E2434),
    );
  for (var i = 0; i < 9; i++) {
    _diamond(canvas, 330 + i * 54.0, 630 + i * 1.8, 20, 9, 0xE9B250, 0x2E5C74);
  }
  for (var i = 0; i < 8; i++) {
    _diamond(canvas, 858 + i * 52.0, 643 + i * 1.4, 19, 9, 0xF0D9A8, 0xD0632E);
  }

  // The roof: goat hair, brown-black, drawn up to a point by each pole of the ridge
  // and hanging between them.
  final roof = Path()
    ..moveTo(286, 352)
    ..cubicTo(330, 330, 420, 300, 462, 226)
    ..cubicTo(520, 268, 560, 276, 650, 276)
    ..cubicTo(740, 274, 790, 262, 838, 218)
    ..cubicTo(890, 262, 940, 276, 1030, 276)
    ..cubicTo(1120, 276, 1170, 264, 1220, 224)
    ..cubicTo(1260, 296, 1380, 326, 1446, 352)
    ..quadraticBezierTo(1340, 374, 1240, 354)
    ..quadraticBezierTo(1000, 412, 760, 345)
    ..quadraticBezierTo(540, 398, 318, 352)
    ..close();
  for (final (x, y) in const [(462.0, 226.0), (838.0, 218.0), (1220.0, 224.0)]) {
    pole(x - 4, y - 18, x + 2, y + 20, 10);
  }
  canvas
    ..drawPath(roof, fillOf(0x5A3A34))
    ..save()
    ..clipPath(roof);
  // Away from the sun each fall of cloth is a tone darker.
  for (final (x, y, l, r) in const [
    (462.0, 226.0, 420.0, 690.0),
    (838.0, 218.0, 800.0, 1070.0),
    (1220.0, 224.0, 1190.0, 1460.0), //
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + 6, y + 90, l + 40, 420)
        ..lineTo(r, 420)
        ..quadraticBezierTo(x + 90, y + 100, x, y)
        ..close(),
      fillOf(0x442A29),
    );
  }
  // The seams of the strips, running down from the ridge.
  for (final (x, y, down) in const [
    (462.0, 226.0, [330.0, 390.0, 450.0, 510.0, 570.0, 630.0]),
    (838.0, 218.0, [690.0, 750.0, 810.0, 870.0, 930.0, 990.0]),
    (1220.0, 224.0, [1070.0, 1130.0, 1190.0, 1250.0, 1310.0, 1390.0]),
  ]) {
    for (final (i, to) in down.indexed) {
      canvas.drawPath(
        Path()
          ..moveTo(x + (to - x) * .16, y + 14)
          ..quadraticBezierTo(x + (to - x) * .66, y + 74, to, 400),
        lineOf(i.isEven ? 0x7A5448 : 0x2E1D1D, 2.6),
      );
    }
  }
  canvas.restore();
  // The fringe on its edge.
  final fringe = Path();
  for (var i = 0; i <= 74; i++) {
    final x = 326 + i * 12.2;
    final t = x < 760 ? (x - 318) / 442 : (x - 760) / 480;
    final y = (x < 760 ? 98 : 124) * t * (1 - t) + 349;
    fringe
      ..moveTo(x, y)
      ..lineTo(x + (i.isEven ? 2 : -2), y + 13);
  }
  canvas.drawPath(fringe, lineOf(0x5A3A34, 3));
  // Side wings, hung lower.
  canvas
    ..drawPath(
      Path()
        ..moveTo(318, 352)
        ..quadraticBezierTo(180, 362, 26, 318)
        ..lineTo(24, 334)
        ..quadraticBezierTo(180, 382, 322, 366)
        ..close(),
      fillOf(0x5A3A34),
    )
    ..drawPath(
      polygon(const [(26, 318), (12, 420), (18, 600), (44, 606), (40, 430), (46, 326)]),
      fillOf(0x472C2A),
    )
    ..drawPath(
      Path()
        ..moveTo(1240, 354)
        ..quadraticBezierTo(1340, 376, 1476, 350)
        ..lineTo(1482, 366)
        ..quadraticBezierTo(1350, 392, 1238, 368)
        ..close(),
      fillOf(0x5A3A34),
    )
    ..drawPath(
      polygon(const [
        (1476, 350),
        (1498, 440),
        (1504, 640),
        (1478, 646),
        (1474, 460),
        (1462, 356),
      ]),
      fillOf(0x472C2A),
    );
  // Front poles, their heads standing clear, with the ropes to their pegs.
  final rope = lineOf(0xF3E2B8, 4.4);
  for (final (x0, y0, x1, y1) in const [
    (316.0, 346.0, 160.0, 640.0),
    (322.0, 356.0, 176.0, 650.0),
    (752.0, 344.0, 606.0, 700.0), //
    (756.0, 356.0, 620.0, 704.0),
    (1240.0, 352.0, 1212.0, 716.0),
    (1240.0, 360.0, 1230.0, 720.0),
    (26.0, 316.0, -66.0, 604.0), (1476.0, 350.0, 1590.0, 640.0),
  ]) {
    canvas.drawLine(Offset(x0, y0), Offset(x1, y1), rope);
    canvas.drawLine(
      Offset(x1 - 4, y1 - 14),
      Offset(x1 + 2, y1 + 10),
      lineOf(0x6A4630, 9),
    );
  }
  pole(318, 292, 337, 642);
  pole(757, 306, 780, 668);
  pole(1238, 310, 1300, 676);
  pole(24, 300, 146, 616);
  pole(1482, 330, 1440, 654);
  // Tassels where the cloth is tied.
  for (final (x, y) in const [(318.0, 352.0), (759.0, 346.0), (1242.0, 354.0)]) {
    canvas
      ..drawCircle(Offset(x, y), 10, fillOf(0xD8432E))
      ..drawPath(
        polygon([(x - 8, y + 4), (x + 8, y + 4), (x + 12, y + 34), (x - 10, y + 34)]),
        fillOf(0xB12C2A),
      );
  }
  canvas.restore();
}

void _diamond(
  Canvas canvas,
  double x,
  double y,
  double w,
  double h,
  int outer,
  int inner,
) {
  canvas
    ..drawPath(polygon([(x - w, y), (x, y - h), (x + w, y), (x, y + h)]), fillOf(outer))
    ..drawPath(
      polygon([(x - w * .5, y), (x, y - h * .5), (x + w * .5, y), (x, y + h * .5)]),
      fillOf(inner),
    );
}

/// Rugs and a blanket airing on a line at the right of the tent.
void _wash(Canvas canvas) {
  canvas
    ..drawLine(const Offset(-590, 44), const Offset(-584, -50), lineOf(0x8F6741, 6))
    ..drawLine(const Offset(-440, 40), const Offset(-446, -54), lineOf(0x8F6741, 6))
    ..drawPath(
      Path()
        ..moveTo(-584, -48)
        ..quadraticBezierTo(-516, -36, -446, -52),
      lineOf(0xF3E2B8, 2.6),
    );
  for (final (x, w, h, color, band, spot) in const [
    (-572.0, 52.0, 70.0, 0xB02F33, 0xE9B250, 0x2E5C74),
    (-512.0, 50.0, 62.0, 0x2E6A7E, 0xF0D9A8, 0xC9503A),
  ]) {
    canvas
      ..drawRect(Rect.fromLTWH(x, -42, w, h), fillOf(color))
      ..drawRect(Rect.fromLTWH(x, -36, w, 6), fillOf(band))
      ..drawRect(Rect.fromLTWH(x, -54 + h, w, 6), fillOf(band));
    for (var i = 0; i < 2; i++) {
      _diamond(canvas, x + w / 2, -16 + i * 18.0, w * .34, 9, band, spot);
    }
  }
}

/// A fat-tailed sheep, or a black goat with its horns.
void _sheep(Canvas canvas, double x, double y, double s, bool goat, bool left) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(left ? s : -s, s);
  final wool = goat ? 0x3B2C2E : 0xF6EDD6, shade = goat ? 0x281D22 : 0xD9C8A4;
  final skin = goat ? 0x2A1E22 : 0x6E4A36;
  for (final (lx, color) in [
    (-20.0, shade),
    (-12.0, skin),
    (14.0, shade),
    (22.0, skin),
  ]) {
    canvas.drawRect(
      Rect.fromLTRB(lx - 2.4, -16, lx + 2.4, 0),
      fillOf(goat ? color : skin),
    );
  }
  final body = Path();
  if (goat) {
    body.addPolygon(const [
      Offset(-30, -38),
      Offset(-8, -42),
      Offset(18, -44),
      Offset(31, -38),
      Offset(34, -46), //
      Offset(36, -32), Offset(28, -12), Offset(18, -16), Offset(4, -8), Offset(-16, -12),
      Offset(-28, -14),
    ], true);
  } else {
    for (final (bx, by, r) in const [
      (-22.0, -30.0, 13.0),
      (-8.0, -34.0, 15.0),
      (8.0, -34.0, 15.0),
      (22.0, -29.0, 13.0), //
      (-12.0, -22.0, 13.0), (6.0, -21.0, 13.0), (20.0, -21.0, 11.0), (33.0, -26.0, 8.0),
    ]) {
      body.addOval(Rect.fromCircle(center: Offset(bx, by), radius: r));
    }
  }
  canvas
    ..drawPath(body, fillOf(wool))
    ..drawPath(
      Path()
        ..moveTo(-28, -18)
        ..quadraticBezierTo(0, -22, 32, -20)
        ..quadraticBezierTo(26, -8, 4, -8)
        ..quadraticBezierTo(-22, -8, -28, -18)
        ..close(),
      fillOf(shade),
    );
  // Head down to graze.
  canvas
    ..drawPath(
      Path()
        ..moveTo(-28, -36)
        ..quadraticBezierTo(-44, -36, -46, -20)
        ..quadraticBezierTo(-46, -8, -40, -7)
        ..quadraticBezierTo(-34, -10, -28, -24)
        ..close(),
      fillOf(skin),
    )
    ..drawOval(const Rect.fromLTRB(-34, -36, -22, -29), fillOf(skin));
  if (goat) {
    canvas.drawPath(
      Path()
        ..moveTo(-34, -34)
        ..quadraticBezierTo(-36, -50, -24, -54),
      lineOf(0xCDB78C, 3.6)..strokeCap = StrokeCap.round,
    );
  }
  canvas.restore();
}

/// A woman rocking the goatskin churn that hangs from three poles.
void _churn(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y);
  final pole = lineOf(0x9C7348, 6)..strokeCap = StrokeCap.round;
  canvas
    ..drawOval(const Rect.fromLTRB(-70, -8, 170, 12), fillOf(0x9AA648))
    ..drawLine(const Offset(86, -4), const Offset(56, -132), pole)
    ..drawLine(const Offset(-10, 0), const Offset(60, -132), pole)
    ..drawLine(const Offset(132, 2), const Offset(52, -132), pole)
    ..drawLine(const Offset(56, -122), const Offset(24, -66), lineOf(0xF3E2B8, 2.6))
    ..drawLine(const Offset(56, -122), const Offset(92, -66), lineOf(0xF3E2B8, 2.6))
    ..drawPath(
      Path()
        ..moveTo(14, -66)
        ..quadraticBezierTo(30, -76, 56, -72)
        ..quadraticBezierTo(84, -76, 100, -68)
        ..lineTo(112, -76)
        ..lineTo(108, -56)
        ..quadraticBezierTo(98, -28, 58, -28)
        ..quadraticBezierTo(20, -30, 12, -52)
        ..lineTo(2, -62)
        ..close(),
      fillOf(0x8A5A3A),
    )
    ..drawPath(
      Path()
        ..moveTo(12, -54)
        ..quadraticBezierTo(56, -36, 108, -58)
        ..quadraticBezierTo(98, -28, 58, -28)
        ..quadraticBezierTo(20, -30, 12, -52)
        ..close(),
      fillOf(0x6A4230),
    );
  // She stands with her back half to us.
  canvas
    ..translate(-22, 6)
    ..scale(1.24);
  canvas
    ..drawPath(
      Path()
        ..moveTo(-8, -64)
        ..lineTo(8, -64)
        ..cubicTo(12, -44, 18, -22, 22, -2)
        ..quadraticBezierTo(0, 4, -20, -1)
        ..cubicTo(-17, -22, -12, -44, -8, -64)
        ..close(),
      fillOf(0x8E2F6E),
    )
    ..drawPath(
      Path()
        ..moveTo(-8, -64)
        ..lineTo(-1, -64)
        ..cubicTo(-2, -44, -6, -22, -7, 1)
        ..lineTo(-20, -1)
        ..cubicTo(-17, -22, -12, -44, -8, -64)
        ..close(),
      fillOf(0x6C2256),
    )
    ..drawPath(
      polygon(const [(-10, -84), (10, -84), (9, -63), (-9, -63)]),
      fillOf(0x233A5E),
    )
    ..drawRect(const Rect.fromLTRB(-9, -66, 9, -62), fillOf(0xF0B84A));
  for (var i = 0; i < 9; i++) {
    canvas.drawCircle(Offset(-17 + i * 4.6, -6), 1.1, fillOf(0xF7D98A));
  }
  final sleeve = lineOf(0xA83C82, 7)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas
    ..drawPath(
      Path()
        ..moveTo(9, -80)
        ..lineTo(17, -66)
        ..lineTo(28, -58),
      sleeve,
    )
    ..drawCircle(const Offset(30, -57), 2.8, fillOf(0xC98A60))
    ..drawPath(
      Path()
        ..moveTo(-8, -84)
        ..cubicTo(-11, -106, 11, -106, 8, -84)
        ..lineTo(3, -66)
        ..lineTo(-4, -66)
        ..close(),
      fillOf(0xF6E7C6),
    )
    ..drawPath(
      Path()
        ..moveTo(-8, -84)
        ..cubicTo(-9, -98, -4, -101, 0, -101)
        ..quadraticBezierTo(-4, -86, -1, -66)
        ..lineTo(-4, -66)
        ..close(),
      fillOf(0xDCC59A),
    )
    ..drawPath(
      Path()
        ..moveTo(-7.6, -92)
        ..quadraticBezierTo(0, -96, 7.6, -92),
      lineOf(0xC23A34, 2),
    )
    ..restore();
}

/// The shepherd dog, asleep in the sun: fawn with a black mask.
void _dog(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y)
    ..drawOval(const Rect.fromLTRB(-60, -6, 66, 10), fillOf(0x93A045))
    ..drawPath(
      Path()
        ..moveTo(-34, 2)
        ..cubicTo(-30, -26, -4, -34, 22, -30)
        ..cubicTo(50, -28, 62, -14, 56, 2)
        ..close(),
      fillOf(0xE2B878),
    )
    ..drawPath(
      Path()
        ..moveTo(10, 2)
        ..cubicTo(20, -20, 44, -18, 50, 2)
        ..close(),
      fillOf(0xC4955A),
    )
    ..drawPath(
      Path()
        ..moveTo(56, 0)
        ..quadraticBezierTo(74, -2, 70, -18),
      lineOf(0xE2B878, 7)..strokeCap = StrokeCap.round,
    )
    ..drawPath(
      Path()
        ..moveTo(-16, -22)
        ..cubicTo(-30, -34, -46, -26, -50, -12)
        ..lineTo(-62, -4)
        ..quadraticBezierTo(-60, 4, -44, 3)
        ..lineTo(-22, 2)
        ..close(),
      fillOf(0xEBC68A),
    )
    ..drawPath(
      Path()
        ..moveTo(-49, -13)
        ..lineTo(-62, -4)
        ..quadraticBezierTo(-60, 4, -46, 3)
        ..quadraticBezierTo(-42, -4, -49, -13)
        ..close(),
      fillOf(0x33262B),
    )
    ..drawPath(
      polygon(const [(-34, -28), (-22, -26), (-22, -10), (-31, -14)]),
      fillOf(0x4A3430),
    )
    ..drawLine(const Offset(-46, -13), const Offset(-40, -12), lineOf(0x33262B, 2.4))
    ..restore();
}

/// Three stones, a fire and the blackened kettle on them.
void _hearth(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(.76)
    ..drawOval(const Rect.fromLTRB(-104, -12, 108, 26), fillOf(0x8C8250))
    ..drawOval(const Rect.fromLTRB(-60, -8, 62, 18), fillOf(0x4A3A36));
  // Smoke, thin.
  canvas.drawPath(
    Path()
      ..moveTo(-4, -92)
      ..cubicTo(-30, -130, 26, -150, 2, -196)
      ..cubicTo(-10, -224, 20, -240, 10, -268)
      ..cubicTo(40, -240, 14, -220, 24, -196)
      ..cubicTo(46, -150, -6, -130, 10, -92)
      ..close(),
    Paint()..color = const Color(0x66FFFFFF),
  );
  void flame(double fx, double w, double h, int color) => canvas.drawPath(
    Path()
      ..moveTo(fx - w, 6)
      ..quadraticBezierTo(fx - w * 1.1, -h * .5, fx + w * .1, -h)
      ..quadraticBezierTo(fx + w * 1.2, -h * .4, fx + w, 6)
      ..close(),
    fillOf(color),
  );
  flame(-26, 14, 40, 0xE4572B);
  flame(24, 15, 44, 0xE4572B);
  flame(0, 18, 38, 0xE4572B);
  flame(-24, 8, 26, 0xFBB03B);
  flame(24, 9, 28, 0xFBB03B);
  flame(0, 10, 24, 0xFFE08A);
  for (final (x0, x1, y1, color) in const [
    (-76.0, 18.0, 6.0, 0x7A5236),
    (72.0, -20.0, 8.0, 0x94663F),
    (-46.0, 40.0, 14.0, 0x634128), //
  ]) {
    canvas.drawLine(
      Offset(x0, 14),
      Offset(x1, y1),
      lineOf(color, 9)..strokeCap = StrokeCap.round,
    );
  }
  for (final (sx, sw, sh) in const [(-50.0, 34.0, 32.0), (48.0, 38.0, 34.0)]) {
    canvas
      ..drawPath(
        polygon([
          (sx - sw * .5, 14), (sx - sw * .44, 14 - sh * .8), (sx - sw * .1, 14 - sh), //
          (sx + sw * .4, 14 - sh * .86), (sx + sw * .54, 12), (sx, 20),
        ]),
        fillOf(0x8E867A),
      )
      ..drawPath(
        polygon([
          (sx - sw * .44, 14 - sh * .8),
          (sx - sw * .1, 14 - sh),
          (sx + sw * .4, 14 - sh * .86), //
          (sx + sw * .04, 14 - sh * .62),
        ]),
        fillOf(0xC4BAA4),
      );
  }
  // The kettle.
  canvas
    ..drawPath(
      Path()
        ..moveTo(-24, -66)
        ..cubicTo(-30, -104, 30, -104, 24, -66),
      lineOf(0x2E2830, 5),
    )
    ..drawPath(
      Path()
        ..moveTo(28, -46)
        ..quadraticBezierTo(44, -48, 52, -72)
        ..lineTo(60, -70)
        ..quadraticBezierTo(54, -34, 30, -30)
        ..close(),
      fillOf(0x3A333C),
    )
    ..drawPath(
      Path()
        ..moveTo(-22, -66)
        ..cubicTo(-44, -56, -44, -24, -30, -16)
        ..lineTo(30, -16)
        ..cubicTo(44, -24, 44, -56, 22, -66)
        ..close(),
      fillOf(0x4C4550),
    )
    ..drawPath(
      Path()
        ..moveTo(8, -66)
        ..cubicTo(26, -52, 26, -28, 14, -16)
        ..lineTo(30, -16)
        ..cubicTo(44, -24, 44, -56, 22, -66)
        ..close(),
      fillOf(0x2E2830),
    )
    ..drawPath(
      Path()
        ..moveTo(-26, -54)
        ..quadraticBezierTo(-32, -42, -28, -30),
      lineOf(0x8C8490, 4)..strokeCap = StrokeCap.round,
    )
    ..drawOval(const Rect.fromLTRB(-23, -73, 23, -61), fillOf(0x5E5662))
    ..drawCircle(const Offset(0, -75), 4.6, fillOf(0x2E2830))
    ..restore();
}

/// A rug with tea on it, and the flowers and stones of the pasture up to the edge.
void _front(Canvas canvas, Random random) {
  drawLand(canvas, 0x93A846, const [
    (-760, 176),
    (-300, 196),
    (120, 186),
    (480, 200),
    (760, 180),
  ]);
  const quad = [(-86.0, 176.0), (178.0, 170.0), (250.0, 262.0), (-120.0, 272.0)];
  Offset at(double u, double v) {
    Offset p(int i) => Offset(quad[i].$1, quad[i].$2);
    return Offset.lerp(Offset.lerp(p(0), p(1), u), Offset.lerp(p(3), p(2), u), v)!;
  }

  Path patch(double u0, double v0, double u1, double v1) =>
      Path()..addPolygon([at(u0, v0), at(u1, v0), at(u1, v1), at(u0, v1)], true);
  canvas
    ..drawPath(patch(-.02, -.03, 1.02, 1.03), fillOf(0x6E7F38))
    ..drawPath(patch(0, 0, 1, 1), fillOf(0xA82A30))
    ..drawPath(patch(.04, .06, .96, .94), fillOf(0xF0D3A0))
    ..drawPath(patch(.06, .1, .94, .9), fillOf(0x27405E))
    ..drawPath(patch(.13, .22, .87, .78), fillOf(0xB8322F));
  for (var i = 0; i < 13; i++) {
    for (final v in const [.16, .84]) {
      final c = at(.1 + i * .0667, v);
      _diamond(canvas, c.dx, c.dy, 9, 4.6, i.isEven ? 0xE9A83C : 0xD9583A, 0x27405E);
    }
  }
  for (final u in const [.27, .5, .73]) {
    final c = at(u, .5);
    _diamond(canvas, c.dx, c.dy, 33, 21, 0xE9A83C, 0x27405E);
    _diamond(canvas, c.dx, c.dy, 9, 6, 0xF0D3A0, 0xB8322F);
  }
  for (var i = 0; i <= 14; i++) {
    for (final u in const [0.0, 1.0]) {
      final c = at(u, i / 14);
      canvas.drawLine(c, c + Offset(u == 0 ? -10 : 10, 2), lineOf(0xF0D3A0, 2.6));
    }
  }
  // A tray with two glasses of tea and sugar.
  final tray = at(.3, .42);
  canvas
    ..drawOval(Rect.fromCenter(center: tray, width: 96, height: 30), fillOf(0x8C8A92))
    ..drawOval(
      Rect.fromCenter(center: tray - const Offset(0, 3), width: 90, height: 26),
      fillOf(0xE6E3DC),
    );
  for (final dx in const [-22.0, 6.0]) {
    final g = tray + Offset(dx, -2);
    canvas
      ..drawOval(
        Rect.fromCenter(center: g + const Offset(0, 2), width: 24, height: 8),
        fillOf(0xFFFFFF),
      )
      ..drawPath(
        Path()
          ..moveTo(g.dx - 7, g.dy - 24)
          ..quadraticBezierTo(g.dx - 3, g.dy - 13, g.dx - 6.4, g.dy)
          ..lineTo(g.dx + 6.4, g.dy)
          ..quadraticBezierTo(g.dx + 3, g.dy - 13, g.dx + 7, g.dy - 24)
          ..close(),
        fillOf(0xB5421E),
      )
      ..drawLine(
        g + const Offset(-7, -26),
        g + const Offset(7, -26),
        lineOf(0xFFFFFF, 3),
      );
  }
  canvas
    ..drawOval(
      Rect.fromCenter(center: tray + const Offset(32, -6), width: 22, height: 12),
      fillOf(0x2E6A7E),
    )
    ..drawRect(Rect.fromLTWH(tray.dx + 24, tray.dy - 17, 7, 7), fillOf(0xFFFFFF))
    ..drawRect(Rect.fromLTWH(tray.dx + 32, tray.dy - 18, 7, 7), fillOf(0xF1EADC));
  // Tufts, thistles, yellow and white flowers.
  for (var i = 0; i < 170; i++) {
    final x = -760 + random.nextDouble() * 1520, y = 206 + random.nextDouble() * 84;
    if (x > -150 && x < 280) continue;
    final h = 12 + (y - 190) * .24;
    canvas.drawPath(
      Path()
        ..moveTo(x - 4, y)
        ..quadraticBezierTo(x - 3, y - h * .6, x - h * .5, y - h)
        ..quadraticBezierTo(x + 1, y - h * .7, x + 1, y - h * 1.3)
        ..quadraticBezierTo(x + 3, y - h * .6, x + h * .6, y - h * .9)
        ..quadraticBezierTo(x + 5, y - h * .4, x + 4, y)
        ..close(),
      fillOf(const [0x7C9238, 0x6A8232, 0xD9CE6A][i % 3]),
    );
    if (i % 3 == 0) {
      final c = Offset(x + h * .1, y - h * 1.3);
      canvas
        ..drawCircle(c, 5, fillOf(const [0xF8F1DA, 0xF2B22E, 0x9A5FB0][i % 9 ~/ 3]))
        ..drawCircle(c, 1.9, fillOf(const [0xF2B22E, 0xC9801E, 0x6A3A86][i % 9 ~/ 3]));
    }
  }
  drawGround(canvas, 0x7C9238, 286);
  for (final (x, y, w) in const [
    (-330.0, 252.0, 92.0),
    (-410.0, 262.0, 60.0),
    (330.0, 258.0, 100.0),
    (560.0, 250.0, 90.0),
  ]) {
    canvas
      ..drawPath(
        polygon([
          (x - w * .5, y + 6), (x - w * .4, y - w * .26), (x - w * .06, y - w * .4), //
          (x + w * .36, y - w * .28), (x + w * .52, y + 4), (x, y + 12),
        ]),
        fillOf(0x9C9388),
      )
      ..drawPath(
        polygon([
          (x - w * .4, y - w * .26),
          (x - w * .06, y - w * .4),
          (x + w * .36, y - w * .28), //
          (x + w * .06, y - w * .16),
        ]),
        fillOf(0xD0C7B2),
      );
  }
}

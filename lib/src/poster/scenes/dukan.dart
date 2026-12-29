import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

typedef _Points = List<(double, double)>;

/// A slim open boat with a raised bow, as they lie along the shore of the lake.
void _skiff(Canvas canvas, double x, double y, double s, int hull, int inside) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s, s.abs())
    ..drawPath(
      Path()
        ..moveTo(-15, -3)
        ..quadraticBezierTo(0, -1, 17, -6)
        ..quadraticBezierTo(12, 3, 4, 3)
        ..lineTo(-12, 3)
        ..close(),
      fillOf(hull),
    )
    ..drawPath(
      Path()
        ..moveTo(-13, -2.6)
        ..quadraticBezierTo(0, -.6, 13, -4.6)
        ..quadraticBezierTo(4, 1, -12, -.6)
        ..close(),
      fillOf(inside),
    )
    ..restore();
}

/// A pine, dark, with flat tufts of lighter needles.
void _pine(
  Canvas canvas,
  Random random,
  double x,
  double y,
  double h,
  int dark,
  int light,
) {
  canvas.drawRect(
    Rect.fromLTRB(x - h * .03, y - h * .4, x + h * .03, y),
    fillOf(0x5A4030),
  );
  final low = <Rect>[], high = <Rect>[];
  for (var i = 0; i < 16; i++) {
    final up = random.nextDouble();
    final side = (random.nextDouble() - .5) * h * .9 * (1 - up * .75);
    final at = Offset(x + side, y - h * (.2 + up * .74));
    low.add(Rect.fromCenter(center: at, width: h * .36, height: h * .22));
    if (i.isEven) {
      high.add(
        Rect.fromCenter(
          center: at + Offset(h * .04, -h * .04),
          width: h * .2,
          height: h * .08,
        ),
      );
    }
  }
  for (final r in low) {
    canvas.drawOval(r, fillOf(dark));
  }
  for (final r in high) {
    canvas.drawOval(r, fillOf(light));
  }
}

/// Lake Dukan at high noon in summer, from the height above the landing: the bare folded
/// hills under their one rocky peak, the green lake, and the boats along the spit.
void dukan(Canvas canvas) {
  final random = Random(17);
  drawSky(canvas, 0x7CCFD6, 0xA9E0DE, 0xE6F3DE);
  drawCloud(canvas, -270, -1012, 240, const Color(0x80FFFFFF));
  drawCloud(canvas, 330, -960, 230, const Color(0x73FFFFFF));
  drawCloud(canvas, 270, -420, 260, const Color(0xB3FFFFFF));
  drawCloud(canvas, -420, -400, 220, const Color(0x99FFFFFF));
  // From here the numbers are those of the photograph, 960 by 720: the peak at 180, the far
  // shore at 300.
  canvas
    ..save()
    ..scale(1.26)
    ..translate(-455, -506);
  void patch(int color, _Points shape) => canvas.drawPath(polygon(shape), fillOf(color));
  void soft(int color, _Points shape) {
    final path = Path()..moveTo(shape.first.$1, shape.first.$2);
    for (var i = 1; i < shape.length; i++) {
      final (x0, y0) = shape[i - 1];
      final (x1, y1) = shape[i];
      path.quadraticBezierTo(x0, y0, (x0 + x1) / 2, (y0 + y1) / 2);
    }
    canvas.drawPath(
      path
        ..lineTo(shape.last.$1, shape.last.$2)
        ..close(),
      fillOf(color),
    );
  }

  // The hills across the lake, and the grey rock of the peak.
  const ridge = [
    (-170.0, 222.0), (-80.0, 214.0), (0.0, 214.0), (40.0, 212.0), (80.0, 211.0), //
    (125.0, 211.0), (150.0, 215.0), (185.0, 221.0), (220.0, 218.0), (270.0, 220.0), //
    (310.0, 220.0), (326.0, 217.0), (335.0, 210.0), (342.0, 200.0), (352.0, 190.0), //
    (358.0, 187.0), (370.0, 186.0), (372.0, 181.0), (385.0, 180.0), (395.0, 183.0), //
    (405.0, 185.0), (420.0, 189.0), (436.0, 195.0), (450.0, 197.0), (465.0, 202.0), //
    (490.0, 208.0), (520.0, 216.0), (545.0, 226.0), (565.0, 229.0), (600.0, 230.0), //
    (640.0, 232.0), (660.0, 237.0), (690.0, 234.0), (708.0, 240.0), (740.0, 243.0), //
    (780.0, 249.0), (815.0, 251.0), (850.0, 255.0), (890.0, 260.0), (930.0, 262.0), //
    (960.0, 264.0), (1080.0, 262.0), (1080.0, 320.0), (-170.0, 320.0),
  ];
  patch(0xDFAE8C, ridge);
  canvas
    ..save()
    ..clipPath(polygon(ridge));
  soft(0xCF9A7C, const [
    (150, 200), (190, 224), (230, 244), (262, 270), (300, 292), (360, 292), (330, 262), //
    (318, 236), (326, 214), (270, 220), (185, 221),
  ]);
  soft(0xC9917A, const [
    (326, 216), (336, 230), (330, 248), (350, 262), (346, 280), (400, 286), (420, 262), //
    (398, 246), (410, 226), (392, 214),
  ]);
  soft(0xCF9A7C, const [
    (450, 196), (470, 214), (462, 232), (490, 246), (480, 270), (540, 280), (560, 262), //
    (530, 246), (536, 226), (490, 208),
  ]);
  soft(0xCF9A7C, const [
    (565, 228), (580, 244), (572, 258), (610, 270), (660, 262), (640, 250), (650, 236), //
  ]);
  soft(0xCF9A7C, const [
    (690, 234), (712, 252), (740, 262), (800, 268), (900, 272), (870, 258), (780, 249), //
  ]);
  soft(0xEBC29E, const [
    (400, 214), (430, 226), (420, 244), (444, 262), (470, 258), (458, 236), (464, 214), //
    (440, 200),
  ]);
  patch(0x9B8686, const [
    (326, 217), (342, 200), (352, 190), (370, 186), (372, 181), (385, 180), (405, 185), //
    (436, 195), (450, 197), (440, 206), (424, 204), (418, 216), (404, 210), (396, 224), //
    (384, 212), (372, 224), (362, 214), (350, 222), (340, 216),
  ]);
  patch(0xB9A09A, const [
    (372, 181), (385, 180), (405, 185), (398, 194), (404, 204), (392, 200), (386, 210), //
    (380, 196),
  ]);
  patch(0x7E6C74, const [
    (352, 190),
    (364, 192),
    (358, 204),
    (362, 212),
    (346, 210),
    (340, 204),
  ]);
  // The gullies that fold the bare slopes.
  final gullies = <Offset>[], crests = <Offset>[];
  for (var i = 0; i < 150; i++) {
    final x = -160 + random.nextDouble() * 1230;
    final y = 226 + random.nextDouble() * 54;
    final way = x > 300 && x < 385 ? -1.0 : 1.0;
    final long = 8 + random.nextDouble() * 16;
    final to = Offset(x + way * long, y + long * .7);
    gullies.addAll([Offset(x, y), to]);
    if (i.isEven) crests.addAll([Offset(x + 2.4, y - .6), to + const Offset(2.4, -.6)]);
  }
  canvas
    ..drawPoints(PointMode.lines, gullies, lineOf(0xB98370, 1.5))
    ..drawPoints(PointMode.lines, crests, lineOf(0xF0CDA8, 1.3))
    ..restore();
  soft(0x9E7F78, const [
    (606, 294), (625, 279), (650, 269), (680, 258), (706, 262), (728, 278), (744, 294), //
  ]);
  for (var i = 0; i < 12; i++) {
    final x = 628 + i * 9.0;
    canvas.drawLine(
      Offset(x, 276 + (x - 680).abs() * .16),
      Offset(x + 5, 292),
      lineOf(0x7E6C74, 1.6),
    );
  }

  // The golden hills on the left, down to the narrows.
  const left = [
    (-170.0, 232.0), (0.0, 236.0), (50.0, 240.0), (110.0, 243.0), (160.0, 246.0), //
    (200.0, 256.0), (232.0, 268.0), (262.0, 284.0), (292.0, 294.0), (236.0, 301.0), //
    (166.0, 307.0), (110.0, 330.0), (-170.0, 330.0),
  ];
  patch(0xEBC27E, left);
  soft(0xD9A768, const [
    (-170, 250), (0, 256), (60, 254), (130, 262), (200, 274), (262, 286), (292, 294), //
    (230, 292), (150, 282), (70, 276), (0, 278), (-170, 274),
  ]);
  soft(0xD9A768, const [
    (-170, 292),
    (60, 286),
    (140, 290),
    (230, 297),
    (236, 301),
    (166, 307),
    (-170, 312), //
  ]);
  for (final (x0, y0, x1, y1) in const [
    (20.0, 244.0, 96.0, 252.0),
    (100.0, 248.0, 170.0, 258.0),
    (130.0, 268.0, 220.0, 282.0),
    (40.0, 266.0, 120.0, 272.0), (170.0, 260.0, 226.0, 276.0), //
    (60.0, 246.0, 118.0, 250.0),
  ]) {
    canvas.drawLine(Offset(x0, y0), Offset(x1, y1), lineOf(0xB98458, 1.8));
  }
  canvas.drawRect(const Rect.fromLTRB(121, 275, 138, 280), fillOf(0x8A7468));

  // The lake, in long flat bands that deepen towards us.
  canvas.drawRect(const Rect.fromLTRB(-170, 299, 1080, 900), fillOf(0x3FB0B4));
  patch(0x3FB0B4, const [(276, 291), (346, 288), (352, 300), (240, 304)]);
  patch(0x3FB0B4, const [(520, 293), (740, 291), (740, 304), (520, 304)]);
  soft(0x2A9FA6, const [
    (-170, 330),
    (240, 326),
    (420, 336),
    (620, 344),
    (820, 362),
    (1080, 372),
    (1080, 900), //
    (-170, 900),
  ]);
  soft(0x1A8C96, const [
    (-170, 420),
    (260, 392),
    (430, 410),
    (560, 398),
    (720, 424),
    (900, 412),
    (1080, 430), //
    (1080, 900), (-170, 900),
  ]);
  soft(0x137B87, const [
    (-170, 520),
    (430, 470),
    (600, 500),
    (760, 486),
    (920, 510),
    (1080, 500),
    (1080, 900), //
    (-170, 900),
  ]);
  soft(0x0F6A78, const [
    (-170, 620),
    (540, 580),
    (700, 604),
    (860, 584),
    (1080, 612),
    (1080, 900),
    (-170, 900), //
  ]);
  final ripples = <Offset>[], sparks = <Offset>[];
  for (var i = 0; i < 150; i++) {
    final x = 220 + random.nextDouble() * 850;
    final y = 312 + random.nextDouble() * random.nextDouble() * 370;
    final w = 6 + (y - 300) * .09 * (.6 + random.nextDouble());
    (i % 5 == 0 ? sparks : ripples).addAll([Offset(x, y), Offset(x + w, y + .6)]);
  }
  canvas
    ..drawPoints(PointMode.lines, ripples, lineOf(0x6CCBC8, 1.8))
    ..drawPoints(PointMode.lines, sparks, lineOf(0xE4F6EE, 1.8));

  // The low island in the middle, half dark rock and half sand, and an islet.
  soft(0xA58070, const [
    (322, 299), (370, 291), (420, 279), (456, 274), (484, 276), (500, 286), (500, 304), //
    (400, 302),
  ]);
  soft(0xD8A982, const [
    (462, 274), (484, 275), (522, 284), (546, 294), (562, 301), (500, 304), (480, 292), //
  ]);
  for (var i = 0; i < 9; i++) {
    canvas.drawLine(
      Offset(388 + i * 10, 288 - i * .9),
      Offset(394 + i * 10, 300),
      lineOf(0x86655F, 1.6),
    );
  }
  soft(0xB98A70, const [
    (600, 303),
    (616, 296),
    (632, 295),
    (648, 300),
    (648, 305),
    (612, 307),
  ]);

  // The peninsula on the right, its two lobes, with houses and pines along its back.
  const back = [
    (606.0, 327.0), (640.0, 320.0), (655.0, 308.0), (670.0, 304.0), (700.0, 300.0), //
    (720.0, 292.0), (745.0, 285.0), (770.0, 277.0), (800.0, 276.0), (850.0, 278.0), //
    (890.0, 281.0), (930.0, 282.0), (960.0, 280.0), (1080.0, 274.0), (1080.0, 380.0), //
    (880.0, 352.0), (850.0, 356.0), (800.0, 355.0), (755.0, 349.0), (735.0, 342.0), //
    (695.0, 340.0), (680.0, 335.0), (640.0, 333.0),
  ];
  patch(0xD9A06C, back);
  canvas
    ..save()
    ..clipPath(polygon(back));
  for (final (x, y, w, h) in const [
    (664.0, 306.0, 50.0, 26.0), (712.0, 300.0, 56.0, 36.0), (772.0, 306.0, 64.0, 46.0), //
    (836.0, 300.0, 58.0, 50.0), (900.0, 288.0, 60.0, 60.0), (968.0, 290.0, 60.0, 70.0),
  ]) {
    soft(0xB97F58, [
      (x, y), (x + w * .5, y + h * .3), (x + w, y + h), (x + w * .5, y + h), //
      (x + w * .3, y + h * .6),
    ]);
    soft(0xEDBE86, [
      (x - 2, y), (x + w * .26, y + h * .6), (x + w * .44, y + h), (x + w * .1, y + h), //
      (x - w * .06, y + h * .5),
    ]);
  }
  canvas.restore();
  const lobe = [
    (740.0, 377.0), (760.0, 376.0), (790.0, 372.0), (815.0, 363.0), (850.0, 357.0), //
    (876.0, 350.0), (900.0, 330.0), (930.0, 310.0), (960.0, 304.0), (1080.0, 296.0), //
    (1080.0, 406.0), (960.0, 399.0), (930.0, 395.0), (880.0, 390.0), (820.0, 387.0), //
    (790.0, 382.0), (742.0, 380.0),
  ];
  patch(0xE3AE78, lobe);
  canvas
    ..save()
    ..clipPath(polygon(lobe));
  for (final (x, y, w, h) in const [
    (838.0, 360.0, 60.0, 34.0), (892.0, 340.0, 70.0, 60.0), (960.0, 316.0, 80.0, 84.0), //
    (1030.0, 306.0, 60.0, 90.0),
  ]) {
    soft(0xC4895E, [
      (x, y), (x + w * .5, y + h * .3), (x + w, y + h), (x + w * .5, y + h), //
      (x + w * .3, y + h * .6),
    ]);
  }
  canvas.restore();
  final waterline = Path();
  for (final line in const [
    [
      (606.0, 328.0), (640.0, 334.0), (680.0, 336.0), (695.0, 341.0), (735.0, 343.0), //
      (755.0, 350.0), (800.0, 356.0), (850.0, 357.0),
    ],
    [
      (740.0, 379.0), (790.0, 383.0), (820.0, 388.0), (880.0, 391.0), (930.0, 396.0), //
      (960.0, 400.0), (1080.0, 407.0),
    ],
  ]) {
    waterline.addPolygon([for (final (x, y) in line) Offset(x, y)], false);
  }
  canvas.drawPath(waterline, lineOf(0xF6DDB0, 3));
  patch(0xF6DDB0, const [(738, 360), (764, 360), (770, 363), (742, 364)]);
  patch(0xD9A06C, const [(858, 404), (870, 402), (876, 405), (866, 408)]);
  for (final (x, y, w, h) in const [
    (774.0, 280.0, 14.0, 9.0), (794.0, 279.0, 10.0, 7.0), (900.0, 272.0, 20.0, 10.0), //
    (884.0, 279.0, 10.0, 8.0),
  ]) {
    canvas
      ..drawRect(Rect.fromLTWH(x, y, w, h), fillOf(0xF7EBD2))
      ..drawRect(Rect.fromLTWH(x - 1, y - 2, w + 2, 2.6), fillOf(0xB5573C));
  }
  for (final (x, y, h) in const [
    (664.0, 307.0, 12.0),
    (676.0, 305.0, 13.0),
    (690.0, 302.0, 12.0),
    (706.0, 299.0, 11.0), //
    (752.0, 286.0, 14.0),
    (764.0, 281.0, 16.0),
    (776.0, 277.0, 18.0),
    (788.0, 277.0, 20.0), //
    (800.0, 277.0, 18.0),
    (812.0, 278.0, 19.0),
    (824.0, 279.0, 17.0),
    (846.0, 280.0, 12.0), //
    (866.0, 282.0, 12.0),
    (876.0, 282.0, 11.0),
    (946.0, 281.0, 14.0),
    (956.0, 280.0, 16.0), //
    (1000.0, 280.0, 16.0),
    (1040.0, 278.0, 15.0),
    (724.0, 312.0, 8.0),
    (742.0, 300.0, 9.0), //
    (786.0, 300.0, 9.0), (818.0, 304.0, 9.0), (836.0, 314.0, 10.0), (870.0, 300.0, 8.0),
  ]) {
    _pine(canvas, random, x, y, h * 1.25, 0x3B5B45, 0x5D7D52);
  }

  // Our own shore: the terraced slope with its trees, then the spit of bare earth.
  const slope = [
    (-170.0, 262.0), (0.0, 280.0), (60.0, 290.0), (120.0, 300.0), (160.0, 312.0), //
    (180.0, 322.0), (200.0, 333.0), (230.0, 343.0), (237.0, 348.0), (230.0, 358.0), //
    (238.0, 378.0), (265.0, 388.0), (290.0, 398.0), (330.0, 412.0), (345.0, 420.0), //
    (370.0, 432.0), (390.0, 440.0), (420.0, 447.0), (428.0, 452.0), (412.0, 460.0), //
    (400.0, 468.0), (440.0, 464.0), (462.0, 468.0), (480.0, 476.0), (500.0, 488.0), //
    (520.0, 505.0), (535.0, 525.0), (543.0, 545.0), (540.0, 556.0), (525.0, 568.0), //
    (512.0, 590.0), (520.0, 612.0), (540.0, 632.0), (575.0, 650.0), (640.0, 690.0), //
    (640.0, 900.0), (-170.0, 900.0),
  ];
  patch(0xE0A55E, slope);
  canvas
    ..save()
    ..clipPath(polygon(slope));
  soft(0xC98A4C, const [
    (-170, 340), (0, 350), (90, 362), (150, 392), (250, 424), (330, 452), (300, 470), //
    (190, 440), (110, 420), (0, 404), (-170, 400),
  ]);
  soft(0xEFC07C, const [
    (120, 300), (180, 322), (237, 348), (230, 358), (238, 378), (330, 412), (428, 452), //
    (340, 446), (260, 414), (200, 380), (160, 340),
  ]);
  soft(0xC98A4C, const [
    (300, 440), (370, 434), (428, 452), (400, 468), (350, 470), (300, 462), //
  ]);
  final ledges = <Offset>[];
  for (var i = 0; i < 90; i++) {
    final x = -160 + random.nextDouble() * 480;
    final y = 350 + max(0, x) * .28 + random.nextDouble() * 170;
    final long = 10 + random.nextDouble() * 26;
    ledges.addAll([Offset(x, y), Offset(x + long, y + long * .3)]);
  }
  canvas
    ..drawPoints(PointMode.lines, ledges, lineOf(0xA86C3E, 1.8))
    ..drawPath(
      Path()
        ..moveTo(110, 452)
        ..quadraticBezierTo(180, 452, 230, 432)
        ..quadraticBezierTo(244, 414, 232, 398)
        ..moveTo(150, 462)
        ..quadraticBezierTo(270, 480, 460, 468),
      lineOf(0xF3D19A, 4),
    );
  // The spit, scored all over by wheels.
  soft(0xF0C888, const [
    (290, 484), (360, 470), (440, 462), (480, 474), (500, 486), (440, 486), (340, 498), //
  ]);
  const face = [
    (318.0, 502.0), (380.0, 490.0), (440.0, 484.0), (500.0, 486.0), (520.0, 503.0), //
    (536.0, 524.0), (545.0, 546.0), (538.0, 558.0), (510.0, 562.0), (440.0, 552.0), //
    (372.0, 534.0), (330.0, 518.0),
  ];
  patch(0xA36B42, face);
  canvas
    ..save()
    ..clipPath(polygon(face));
  soft(0xB97F50, const [
    (318, 502), (400, 494), (470, 506), (520, 530), (538, 558), (460, 546), (380, 526), //
  ]);
  for (var i = 0; i < 30; i++) {
    final x = 322 + random.nextDouble() * 200, top = 484 + random.nextDouble() * 18;
    final bend = random.nextDouble() * 34 - 8, long = 30 + random.nextDouble() * 44;
    canvas.drawPath(
      Path()
        ..moveTo(x, top)
        ..quadraticBezierTo(x + bend, top + long * .4, x + bend * .6 + 10, top + long),
      lineOf(i % 3 == 0 ? 0xE9BC84 : 0xCE935C, 1.5),
    );
  }
  for (var i = 0; i < 4; i++) {
    canvas.drawPath(
      Path()
        ..moveTo(330 + i * 26, 516 + i * 9)
        ..quadraticBezierTo(440 + i * 10, 520 + i * 9, 540, 541 + i * 5),
      lineOf(0xDDA76E, 1.5),
    );
  }
  canvas.restore();
  soft(0xD39A5C, const [
    (300, 506), (360, 534), (440, 556), (520, 566), (512, 590), (520, 612), (540, 632), //
    (420, 626), (330, 580), (290, 530),
  ]);
  for (var i = 0; i < 16; i++) {
    canvas.drawLine(
      Offset(320 + i * 11, 536 + i * 3.4),
      Offset(352 + i * 11, 545 + i * 3.4),
      lineOf(0xA86C3E, 1.8),
    );
  }
  canvas.restore();
  canvas.drawPath(
    Path()..addPolygon([for (final (x, y) in slope.sublist(6, 33)) Offset(x, y)], false),
    lineOf(0xF6DDB0, 3),
  );

  // Terraces, farm roofs, the white container and the trees of the slope.
  patch(0xA9674A, const [(40, 290), (98, 286), (104, 296), (46, 300)]);
  patch(0xE9D9BE, const [(66, 302), (114, 297), (116, 300), (70, 306)]);
  for (final (x, y, h) in const [
    (-150.0, 290.0, 34.0),
    (-110.0, 296.0, 38.0),
    (-70.0, 300.0, 34.0),
    (-30.0, 300.0, 36.0), //
    (6.0, 284.0, 24.0), (20.0, 286.0, 26.0), (36.0, 288.0, 24.0), (52.0, 292.0, 20.0), //
    (10.0, 316.0, 30.0), (34.0, 318.0, 30.0), (58.0, 318.0, 28.0), (92.0, 312.0, 26.0), //
    (108.0, 314.0, 28.0),
    (122.0, 316.0, 30.0),
    (134.0, 322.0, 22.0),
    (148.0, 312.0, 14.0), //
    (30.0, 344.0, 24.0),
    (74.0, 344.0, 24.0),
    (126.0, 340.0, 24.0),
    (146.0, 352.0, 28.0), //
    (160.0, 360.0, 30.0),
    (178.0, 362.0, 18.0),
    (104.0, 362.0, 20.0),
    (6.0, 390.0, 44.0), //
    (32.0, 392.0, 40.0),
    (66.0, 394.0, 42.0),
    (96.0, 392.0, 34.0),
    (-40.0, 380.0, 50.0), //
    (-90.0, 390.0, 52.0), (-140.0, 384.0, 50.0), (122.0, 380.0, 20.0),
  ]) {
    _pine(canvas, random, x, y, h, 0x2F5540, 0x55804E);
  }
  void roofed(double l, double t, double r, double b) {
    canvas
      ..drawRect(Rect.fromLTRB(l + 3, t + 14, r - 2, b), fillOf(0x6B4A40))
      ..drawPath(
        polygon([(l + 3, t), (r - 4, t - 2), (r, t + 15), (l - 1, t + 17)]),
        fillOf(0xF1EADB),
      );
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(
          l + 5 + random.nextDouble() * (r - l - 10),
          t + 2 + random.nextDouble() * 11,
        ),
        1.2,
        fillOf(0x8A7468),
      );
    }
  }

  roofed(34, 422, 104, 446);
  roofed(33, 496, 87, 528);
  patch(0xF7F0E0, const [(254, 475), (272, 474), (278, 484), (262, 486)]);
  patch(0xD8CDB8, const [(254, 475), (262, 486), (262, 497), (254, 488)]);
  patch(0xB7A890, const [(262, 486), (278, 484), (278, 496), (262, 497)]);
  canvas.drawRect(const Rect.fromLTRB(275, 463, 292, 473), fillOf(0xA9674A));
  for (final (x, y, r, dark, light) in const [
    (36.0, 446.0, 20.0, 0x55703F, 0x7E9950), (132.0, 442.0, 18.0, 0x3F6A42, 0x669050), //
    (136.0, 476.0, 18.0, 0x7E8A3E, 0xA9AE52), (122.0, 512.0, 26.0, 0x8A8A3C, 0xB3AE50), //
    (48.0, 548.0, 26.0, 0x55703F, 0x7E9950),
  ]) {
    canvas.drawRect(Rect.fromLTRB(x - 1.6, y, x + 1.6, y + r), fillOf(0x5A4030));
    for (var i = 0; i < 14; i++) {
      final a = random.nextDouble() * 2 * pi, f = sqrt(random.nextDouble()) * r * .8;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + cos(a) * f * 1.1, y + sin(a) * f * .7),
          width: r * .9,
          height: r * .56,
        ),
        fillOf(i < 9 ? dark : light),
      );
    }
  }

  // The boats: tied up along the shore, one white launch, and one on its way out.
  for (final (x, y, s) in const [
    (348.0, 421.0, .7), (365.0, 428.0, .7), (380.0, 436.0, .8), (412.0, 461.0, .8), //
    (238.0, 352.0, .5), (238.0, 372.0, .5), (540.0, 561.0, .8), (537.0, 572.0, 1.0), //
    (531.0, 581.0, .9), (528.0, 604.0, .8), (536.0, 614.0, 1.0), (540.0, 621.0, 1.0),
  ]) {
    final hull = const [0x2E4A66, 0xF7F0E0, 0x3F7E72, 0xB5573C][random.nextInt(4)];
    _skiff(canvas, x, y, s, hull, 0xE9D9BE);
  }
  patch(0xE4F6EE, const [(938, 420), (976, 419), (990, 423), (940, 424)]);
  patch(0xFFFFFF, const [(942, 412), (974, 410), (968, 420), (946, 420)]);
  patch(0xFFFFFF, const [(948, 406), (964, 405), (966, 412), (946, 412)]);
  patch(0x8FD0D2, const [(500, 384), (640, 420), (652, 428), (600, 414)]);
  patch(0x8FD0D2, const [(560, 446), (640, 430), (656, 432), (600, 444)]);
  _skiff(canvas, 672, 430, 1.9, 0xF7F0E0, 0xB5573C);
  drawPerson(canvas, 664, 429, 22, 0x2E3A4A);
  drawPerson(canvas, 677, 428, 19, 0x9A3A2E, dress: true);
  canvas.drawRect(const Rect.fromLTRB(645, 420, 650, 430), fillOf(0x2E3A4A));

  // The height we stand on: dry grass, stones, the pine, and the pale rocks at its edge.
  soft(0xEBC27E, const [
    (-170, 596), (0, 590), (100, 590), (210, 600), (300, 610), (420, 624), (540, 640), //
    (610, 656), (700, 664), (800, 690), (960, 710), (1080, 716), (1080, 900), (-170, 900),
  ]);
  soft(0xD9A25E, const [
    (-170, 640),
    (80, 632),
    (260, 650),
    (440, 662),
    (620, 690),
    (800, 716),
    (1080, 736), //
    (1080, 900), (-170, 900),
  ]);
  canvas.save();
  canvas.restore();
  _pine(canvas, random, 228, 612, 112, 0x2F5540, 0x5F8A4E);
  _pine(canvas, random, 200, 612, 74, 0x2A4C3C, 0x55804E);
  _pine(canvas, random, 262, 612, 70, 0x2A4C3C, 0x55804E);
  final blades = <Offset>[], pale = <Offset>[];
  for (var i = 0; i < 520; i++) {
    final x = -165 + random.nextDouble() * 1230;
    final y = 612 + max(0, x - 300) * .13 + random.nextDouble() * 110;
    final h = 5 + random.nextDouble() * 9;
    (i.isEven ? blades : pale).addAll([
      Offset(x, y),
      Offset(x + random.nextDouble() * 6 - 3, y - h),
    ]);
  }
  canvas
    ..drawPoints(PointMode.lines, blades, lineOf(0xB57B40, 1.6))
    ..drawPoints(PointMode.lines, pale, lineOf(0xF9E0A4, 1.6));
  void stone(double x, double y, double w, double h) {
    patch(0xF3E0BC, [
      (x - w * .5, y),
      (x - w * .42, y - h * .6),
      (x - w * .1, y - h),
      (x + w * .26, y - h * .86), //
      (x + w * .5, y - h * .3), (x + w * .46, y),
    ]);
    patch(0xB58A66, [
      (x - w * .1, y - h * .5), (x + w * .26, y - h * .86), (x + w * .5, y - h * .3), //
      (x + w * .46, y), (x - w * .04, y),
    ]);
  }

  for (var i = 0; i < 46; i++) {
    final x = -160 + random.nextDouble() * 1220;
    final y = 622 + max(0, x - 300) * .14 + random.nextDouble() * 92;
    final w = 6 + random.nextDouble() * 15;
    stone(x, y, w, w * .6);
  }
  for (final (x, y, w, h) in const [
    (114.0, 684.0, 36.0, 24.0), (252.0, 666.0, 26.0, 17.0), (334.0, 712.0, 26.0, 18.0), //
    (440.0, 652.0, 66.0, 14.0), (672.0, 668.0, 78.0, 24.0), (750.0, 682.0, 80.0, 44.0), //
    (836.0, 704.0, 120.0, 32.0),
    (920.0, 716.0, 40.0, 20.0),
    (590.0, 664.0, 30.0, 14.0), //
    (1010.0, 722.0, 70.0, 28.0), (30.0, 706.0, 60.0, 26.0), (-60.0, 690.0, 70.0, 34.0),
  ]) {
    stone(x, y, w, h);
  }
  drawPerson(canvas, 508, 684, 62, 0x3A3B5A);
  drawPerson(canvas, 534, 688, 57, 0xA8324A, dress: true);
  canvas.restore();
  drawBirds(canvas, const Color(0xFFFFFFFF), const [
    (120, -180, 34), (164, -196, 26), (86, -200, 22), (-250, -150, 26), //
  ]);
}

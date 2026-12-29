import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// The chukar partridge, the kew, on its rock at first light above a deep valley.
void partridge(Canvas canvas) {
  drawSky(canvas, 0xF39A82, 0xF8BF9E, 0xFCE3BE);
  drawCloud(canvas, 300, -1010, 260, const Color(0x40FFF3E0));
  drawCloud(canvas, -330, -884, 230, const Color(0x33FFF3E0));
  drawCloud(canvas, -430, -470, 250, const Color(0x80FFF3E0));
  drawCloud(canvas, 330, -424, 260, const Color(0x99FFF3E0));
  drawBirds(canvas, const Color(0xFF8A4A52), const [
    (300, -400, 34),
    (340, -418, 26),
    (266, -384, 22),
    (-256, -1030, 36),
    (-292, -1012, 26), //
  ]);
  _range(canvas, 0xD9A3A0, 0xC78E95, const [
    (-760, -330), (-640, -386), (-560, -350), (-430, -432), (-330, -372), (-240, -396), //
    (-120, -330), (20, -300), (130, -340), (260, -392), (350, -356), (470, -424),
    (590, -352), (680, -380), (760, -340),
  ]);
  _range(canvas, 0xA97C93, 0x936984, const [
    (-760, -270), (-600, -330), (-470, -282), (-330, -306), (-200, -216), (-40, -160), //
    (90, -196), (230, -286), (330, -262), (480, -340), (640, -282), (760, -310),
  ]);
  _range(canvas, 0x74688A, 0x615879, const [
    (-760, -210), (-620, -236), (-460, -190), (-300, -150), (-150, -70), (0, -30), //
    (150, -84), (300, -190), (420, -206), (560, -250), (760, -196),
  ]);
  final random = Random(5);
  // The valley floor, with its river and the lights of a village still asleep.
  drawLand(canvas, 0x4A6A72, const [
    (-760, -120),
    (-480, -96),
    (-200, -20),
    (60, 0),
    (280, -60),
    (520, -130),
    (760, -150), //
  ]);
  canvas.drawPath(
    Path()
      ..moveTo(120, -62)
      ..cubicTo(200, -36, 330, -44, 300, -8)
      ..cubicTo(270, 24, 420, 30, 470, 70)
      ..cubicTo(540, 120, 500, 200, 620, 300)
      ..lineTo(780, 300)
      ..cubicTo(600, 180, 640, 110, 540, 56)
      ..cubicTo(470, 18, 330, 12, 350, -10)
      ..cubicTo(380, -50, 220, -48, 132, -66)
      ..close(),
    fillOf(0xF6C9A6),
  );
  for (final (x, y, w) in const [
    (300.0, -24.0, 34.0), (316.0, 6.0, 60.0), (440.0, 34.0, 60.0), (524.0, 84.0, 50.0), //
    (540.0, 140.0, 44.0), (580.0, 200.0, 70.0),
  ]) {
    canvas.drawLine(Offset(x, y), Offset(x + w, y), lineOf(0xFFE9CF, 3));
  }
  for (final (x, y, h) in const [
    (420.0, 6.0, 52.0), (440.0, 10.0, 66.0), (462.0, 14.0, 56.0), (240.0, 2.0, 44.0), //
    (222.0, -2.0, 36.0), (580.0, 40.0, 80.0), (606.0, 46.0, 96.0), (636.0, 50.0, 78.0),
  ]) {
    drawPoplar(canvas, x, y, h, 0x35535E);
  }
  drawBushes(canvas, random, 0x35535E, 50, const Rect.fromLTRB(380, -70, 760, -20), 10);
  drawBushes(canvas, random, 0x35535E, 40, const Rect.fromLTRB(-760, -80, -300, -20), 12);

  _rocks(canvas, random);
  canvas
    ..save()
    ..translate(-498, -516)
    ..scale(.672);
  _chukar(canvas);
  canvas.restore();
  _herbs(canvas, random);
}

/// A sharp range; the side of each peak away from the light is a tone darker.
void _range(Canvas canvas, int color, int shade, List<(double, double)> ridge) {
  canvas.drawPath(polygon([...ridge, (760, 60), (-760, 60)]), fillOf(color));
  final dark = Path();
  for (var i = 1; i < ridge.length - 1; i++) {
    final (x, y) = ridge[i];
    final (lx, ly) = ridge[i - 1];
    if (y > ly || y > ridge[i + 1].$2) continue;
    final h = ly - y;
    dark.addPolygon([
      Offset(x, y),
      Offset(x + h * .12, y + h * .5),
      Offset(x - h * .16, y + h * .8),
      Offset(x + h * .1, y + h * 1.3),
      Offset(x - h * .1, y + h * 1.9),
      Offset(x - h * .02, y + h * 2.6),
      Offset(lx + (x - lx) * .55, y + h * 2.1),
      Offset(lx + (x - lx) * .3, y + h * 1.7),
      Offset(lx, ly),
    ], true);
  }
  canvas.drawPath(dark, fillOf(shade));
}

/// The bird, in the units its proportions were measured in: 730 from bill to tail
/// and 590 from crown to foot.
void _chukar(Canvas canvas) {
  // Legs, coral red.
  final leg = lineOf(0xB8402F, 19)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final toe = lineOf(0xB8402F, 11)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas
    ..drawPath(
      Path()
        ..moveTo(786, 620)
        ..lineTo(766, 694)
        ..lineTo(758, 764),
      leg..color = const Color(0xFF9C3528),
    )
    ..drawPath(
      Path()
        ..moveTo(790, 770)
        ..lineTo(756, 762)
        ..lineTo(700, 770)
        ..moveTo(756, 762)
        ..lineTo(716, 780),
      toe..color = const Color(0xFF9C3528),
    )
    ..drawPath(
      Path()
        ..moveTo(622, 672)
        ..lineTo(596, 708)
        ..lineTo(584, 766),
      leg..color = const Color(0xFFC94A36),
    )
    ..drawPath(
      Path()
        ..moveTo(618, 776)
        ..lineTo(582, 766)
        ..lineTo(520, 774)
        ..moveTo(582, 766)
        ..lineTo(536, 788),
      toe..color = const Color(0xFFC94A36),
    );
  final body = Path()
    ..moveTo(424, 214)
    ..cubicTo(440, 190, 470, 180, 500, 184)
    ..cubicTo(532, 190, 548, 216, 552, 252)
    ..cubicTo(556, 288, 566, 312, 586, 328)
    ..cubicTo(640, 344, 700, 350, 740, 366)
    ..cubicTo(820, 398, 900, 440, 944, 474)
    ..cubicTo(1000, 494, 1064, 520, 1112, 542)
    ..cubicTo(1090, 554, 1040, 558, 992, 560)
    ..cubicTo(930, 562, 892, 580, 858, 600)
    ..cubicTo(820, 628, 760, 638, 700, 634)
    ..cubicTo(676, 638, 656, 662, 632, 694)
    ..quadraticBezierTo(614, 706, 600, 690)
    ..cubicTo(598, 660, 590, 632, 576, 606)
    ..cubicTo(520, 574, 478, 530, 460, 472)
    ..cubicTo(442, 420, 440, 380, 452, 344)
    ..cubicTo(458, 316, 456, 296, 440, 280)
    ..cubicTo(424, 266, 418, 240, 424, 214)
    ..close();
  canvas.drawPath(body, fillOf(0xA9B0BC));
  canvas
    ..save()
    ..clipPath(body);
  // The breast is blue-grey, the belly and thighs warm buff.
  canvas.drawPath(
    Path()
      ..moveTo(470, 520)
      ..cubicTo(540, 590, 640, 600, 760, 570)
      ..cubicTo(860, 540, 940, 540, 1010, 530)
      ..lineTo(1010, 720)
      ..lineTo(470, 720)
      ..close(),
    fillOf(0xE2B98A),
  );
  canvas.drawPath(
    Path()
      ..moveTo(560, 590)
      ..cubicTo(660, 634, 780, 628, 868, 572)
      ..lineTo(900, 700)
      ..lineTo(640, 720)
      ..quadraticBezierTo(646, 650, 560, 590)
      ..close(),
    fillOf(0xC99A6C),
  );
  // Rufous under the tail.
  canvas.drawPath(
    Path()
      ..moveTo(850, 610)
      ..cubicTo(880, 560, 960, 530, 1120, 540)
      ..lineTo(1120, 620)
      ..close(),
    fillOf(0xB8683A),
  );
  // Crown and nape: grey, a little pinker towards the back.
  canvas.drawPath(
    Path()
      ..moveTo(424, 210)
      ..cubicTo(440, 180, 540, 160, 552, 250)
      ..cubicTo(560, 300, 580, 330, 620, 350)
      ..lineTo(520, 340)
      ..cubicTo(530, 290, 530, 240, 500, 214)
      ..close(),
    fillOf(0x8E95A6),
  );
  // Mantle and wing.
  final wing = Path()
    ..moveTo(520, 330)
    ..cubicTo(600, 300, 760, 340, 960, 480)
    ..lineTo(932, 512)
    ..cubicTo(880, 512, 824, 512, 778, 526)
    ..cubicTo(764, 470, 690, 440, 610, 434)
    ..cubicTo(570, 430, 540, 416, 534, 398)
    ..cubicTo(524, 380, 514, 350, 520, 330)
    ..close();
  canvas.drawPath(wing, fillOf(0xA88476));
  canvas.drawPath(
    Path()
      ..moveTo(590, 326)
      ..lineTo(700, 330)
      ..cubicTo(800, 370, 900, 430, 1000, 490)
      ..lineTo(932, 512)
      ..cubicTo(880, 450, 760, 380, 590, 326)
      ..close(),
    fillOf(0x8C7478),
  );
  canvas.drawPath(
    Path()
      ..moveTo(540, 404)
      ..cubicTo(620, 380, 760, 420, 932, 512)
      ..cubicTo(880, 512, 824, 512, 778, 526)
      ..cubicTo(764, 470, 690, 440, 610, 434)
      ..cubicTo(570, 430, 546, 420, 540, 404)
      ..close(),
    fillOf(0xBC9882),
  );
  // Flight feathers.
  final quill = lineOf(0x8A6A62, 4)..strokeCap = StrokeCap.round;
  for (final (x0, y0, x1, y1) in const [
    (640.0, 414.0, 880.0, 506.0),
    (680.0, 440.0, 850.0, 512.0),
    (720.0, 414.0, 905.0, 500.0), //
    (730.0, 462.0, 820.0, 516.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x0, y0)
        ..quadraticBezierTo((x0 + x1) / 2 + 20, y0 + 20, x1, y1),
      quill,
    );
  }
  final scale = lineOf(0xC9A894, 3.4)..strokeCap = StrokeCap.round;
  for (final (x, y) in const [
    (590.0, 356.0), (630.0, 372.0), (640.0, 350.0), (676.0, 384.0), (690.0, 362.0), //
    (730.0, 398.0), (744.0, 380.0), (790.0, 420.0), (800.0, 402.0), (850.0, 440.0),
    (566.0, 384.0), (604.0, 392.0),
  ]) {
    canvas.drawArc(Rect.fromLTWH(x, y, 30, 18), -.5, 2.2, false, scale);
  }
  // Tail: grey above, rust at the end.
  canvas.drawPath(
    polygon(const [(930, 466), (1112, 540), (1050, 540), (920, 512)]),
    fillOf(0x8C8E9C),
  );
  canvas.drawPath(
    polygon(const [(1010, 512), (1114, 542), (1070, 552), (1004, 532)]),
    fillOf(0x9A4628),
  );
  // Flank: cream, crossed by ten black bars that are chestnut behind.
  final flank = Path()
    ..moveTo(532, 408)
    ..cubicTo(560, 432, 640, 436, 700, 452)
    ..cubicTo(744, 464, 772, 490, 780, 528)
    ..cubicTo(762, 556, 740, 574, 706, 590)
    ..cubicTo(650, 606, 600, 606, 572, 588)
    ..cubicTo(536, 556, 512, 480, 532, 408)
    ..close();
  canvas.drawPath(flank, fillOf(0xFBEFD9));
  canvas
    ..save()
    ..clipPath(flank);
  for (final (x0, y0, x1, y1, w) in const [
    (530.0, 414.0, 542.0, 546.0, 5.0), (551.0, 420.0, 562.0, 574.0, 5.6), //
    (573.0, 426.0, 577.0, 594.0, 6.2), (596.0, 434.0, 606.0, 604.0, 6.2),
    (620.0, 440.0, 636.0, 604.0, 6.8), (648.0, 446.0, 671.0, 594.0, 6.8),
    (674.0, 450.0, 706.0, 582.0, 6.8), (704.0, 456.0, 742.0, 558.0, 6.2),
    (730.0, 468.0, 762.0, 540.0, 5.0), (754.0, 484.0, 776.0, 526.0, 3.7),
  ]) {
    Path bar(double shift, double w) {
      final mx = (x0 + x1) / 2 - 8 + shift, my = (y0 + y1) / 2;
      return Path()
        ..moveTo(x0 + shift - w * .3, y0)
        ..quadraticBezierTo(mx - w, my, x1 + shift - 1, y1)
        ..lineTo(x1 + shift + 1, y1)
        ..quadraticBezierTo(mx + w, my, x0 + shift + w * .3, y0)
        ..close();
    }

    canvas
      ..drawPath(bar(4, w * 1.15), fillOf(0xA85A32))
      ..drawPath(bar(0, w), fillOf(0x231C22));
  }
  canvas
    ..restore()
    // Cheeks and throat, cream inside the black band.
    ..drawPath(
      Path()
        ..moveTo(424, 232)
        ..cubicTo(460, 214, 500, 226, 514, 246)
        ..cubicTo(520, 280, 480, 310, 452, 350)
        ..cubicTo(440, 320, 400, 270, 424, 232)
        ..close(),
      fillOf(0xFFF3DF),
    )
    // A pale line over the eye.
    ..drawPath(
      Path()
        ..moveTo(424, 206)
        ..cubicTo(450, 190, 500, 198, 532, 232)
        ..cubicTo(500, 212, 450, 202, 420, 214)
        ..close(),
      fillOf(0xE9DCD2),
    )
    // The band: from the bill through the eye, down the neck, meeting on the breast.
    ..drawPath(
      Path()
        ..moveTo(414, 208)
        ..cubicTo(446, 200, 492, 204, 516, 222)
        ..cubicTo(534, 240, 530, 268, 514, 292)
        ..cubicTo(494, 318, 466, 334, 448, 366)
        ..lineTo(446, 350)
        ..cubicTo(458, 324, 480, 306, 496, 284)
        ..cubicTo(510, 264, 514, 246, 500, 236)
        ..cubicTo(476, 220, 446, 222, 416, 222)
        ..close(),
      fillOf(0x231C22),
    )
    ..restore();
  // Bill, eye ring, eye and the small dark mark at the gape.
  canvas
    ..drawPath(
      Path()
        ..moveTo(428, 216)
        ..cubicTo(408, 218, 388, 232, 378, 258)
        ..cubicTo(396, 252, 412, 254, 432, 250)
        ..close(),
      fillOf(0xD63A2C),
    )
    ..drawPath(
      Path()
        ..moveTo(382, 254)
        ..cubicTo(400, 242, 416, 242, 434, 240)
        ..lineTo(432, 250)
        ..cubicTo(412, 254, 396, 252, 382, 254)
        ..close(),
      fillOf(0xA92A22),
    )
    ..drawOval(const Rect.fromLTRB(424, 238, 442, 250), fillOf(0x231C22))
    ..drawCircle(const Offset(458, 216), 12.5, fillOf(0xD63A2C))
    ..drawCircle(const Offset(458, 216), 8.5, fillOf(0x3A1416))
    ..drawCircle(const Offset(455.5, 213), 2.8, fillOf(0xFFFFFF));
}

/// The crag the bird stands on, in planes of lit and shaded limestone.
void _rocks(Canvas canvas, Random random) {
  void stone(int color, List<(double, double)> points) =>
      canvas.drawPath(polygon(points), fillOf(color));
  stone(0x5B4A5A, const [
    (-760, 60), (-640, 30), (-520, 56), (-420, 10), (-300, 26), (-180, -4), (-90, 2), //
    (60, -4), (190, 0), (270, 22), (330, 70), (420, 110), (500, 190), (620, 236),
    (760, 260), (760, 900), (-760, 900),
  ]);
  // Lit tops.
  stone(0xE3B394, const [
    (-420, 10), (-300, 26), (-180, -4), (-90, 2), (60, -4), (190, 0), (270, 22), //
    (200, 40), (90, 34), (-20, 52), (-150, 42), (-270, 66), (-380, 48),
  ]);
  stone(0xE3B394, const [(-760, 60), (-640, 30), (-520, 56), (-600, 84), (-760, 98)]);
  stone(0xC98F7C, const [
    (-380, 48),
    (-270, 66),
    (-150, 42),
    (-20, 52),
    (-60, 128),
    (-190, 168),
    (-330, 130), //
  ]);
  stone(0xA97270, const [
    (-20, 52), (90, 34), (200, 40), (240, 110), (130, 176), (10, 150), (-60, 128), //
  ]);
  stone(0x86595F, const [
    (200, 40), (270, 22), (330, 70), (420, 110), (400, 180), (280, 170), (240, 110), //
  ]);
  stone(0xB67F75, const [
    (-520, 56),
    (-420, 10),
    (-380, 48),
    (-330, 130),
    (-420, 180),
    (-560, 130),
    (-600, 84), //
  ]);
  stone(0x8E626A, const [
    (-760, 98), (-600, 84), (-560, 130), (-620, 210), (-760, 220), //
  ]);
  stone(0x7A5560, const [
    (-330, 130), (-190, 168), (-160, 250), (-300, 320), (-460, 280), (-420, 180), //
  ]);
  stone(0x976A6C, const [
    (-190, 168), (-60, 128), (10, 150), (60, 240), (-40, 320), (-160, 250), //
  ]);
  stone(0x6C4C5A, const [
    (10, 150), (130, 176), (240, 110), (280, 170), (260, 270), (140, 330), (60, 240), //
  ]);
  stone(0x9B6E6C, const [
    (280, 170), (400, 180), (500, 190), (520, 270), (400, 330), (260, 270), //
  ]);
  stone(0xC08A7A, const [(420, 110), (500, 190), (400, 180)]);
  final crack = lineOf(0x4A3A4C, 3)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  for (final points in const [
    [(-250.0, 72.0), (-238.0, 104.0), (-258.0, 130.0), (-246.0, 152.0)],
    [(60.0, 44.0), (72.0, 80.0), (58.0, 104.0), (80.0, 140.0)],
    [(160.0, 48.0), (152.0, 74.0), (170.0, 96.0)],
    [(-470.0, 60.0), (-456.0, 92.0), (-474.0, 116.0)],
    [(-90.0, 180.0), (-70.0, 210.0), (-84.0, 240.0)],
    [(340.0, 200.0), (356.0, 226.0), (344.0, 262.0)],
    [(-110.0, 60.0), (-120.0, 84.0), (-104.0, 108.0)],
  ]) {
    canvas.drawPath(
      Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], false),
      crack,
    );
  }
  // Lichen, orange and pale green.
  for (var i = 0; i < 70; i++) {
    final at = Offset(-480 + random.nextDouble() * 760, 50 + random.nextDouble() * 110);
    canvas.drawOval(
      Rect.fromCenter(
        center: at,
        width: 5 + random.nextDouble() * 15,
        height: 3 + random.nextDouble() * 6,
      ),
      fillOf(const [0xE8A24A, 0xD9C9A0, 0xC97A3E][i % 3]),
    );
  }
}

/// Dry grass and wild tulips in the cracks, and along the bottom of the picture.
void _herbs(Canvas canvas, Random random) {
  void grass(double x, double y, double h, int count, int color) {
    for (var i = 0; i < count; i++) {
      final lean = (i / (count - 1) - .5) * h * 1.2;
      final tall = h * (.7 + random.nextDouble() * .4);
      canvas.drawPath(
        Path()
          ..moveTo(x - 2.4 + i, y)
          ..quadraticBezierTo(x + lean * .2, y - tall * .7, x + lean, y - tall)
          ..quadraticBezierTo(x + lean * .2 + 5, y - tall * .6, x + 2.4 + i, y)
          ..close(),
        fillOf(color),
      );
    }
  }

  void tulip(double x, double y, double h, double lean) {
    final top = Offset(x + lean, y - h);
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x, y - h * .6, top.dx, top.dy),
      lineOf(0x4E6B4C, 4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x - h * .34, y - h * .3, x - h * .3, y - h * .74)
        ..quadraticBezierTo(x - h * .12, y - h * .4, x, y),
      fillOf(0x5E7F58),
    );
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + h * .3, y - h * .26, x + h * .32, y - h * .56)
        ..quadraticBezierTo(x + h * .1, y - h * .3, x, y),
      fillOf(0x4E6B4C),
    );
    final s = h * .17;
    Path petal(double dx, double w) => Path()
      ..moveTo(top.dx, top.dy + s)
      ..cubicTo(
        top.dx + dx - w,
        top.dy + s * .6,
        top.dx + dx - w,
        top.dy - s * .5,
        top.dx + dx,
        top.dy - s * 1.5,
      )
      ..cubicTo(
        top.dx + dx + w,
        top.dy - s * .5,
        top.dx + dx + w,
        top.dy + s * .6,
        top.dx,
        top.dy + s,
      );
    canvas
      ..drawPath(petal(-s * .6, s * .7), fillOf(0xB3261E))
      ..drawPath(petal(s * .6, s * .7), fillOf(0xC93226))
      ..drawPath(petal(0, s * .8), fillOf(0xE5492F));
  }

  grass(-330, 36, 96, 9, 0xD9A05C);
  grass(-352, 44, 70, 7, 0xB87C48);
  grass(238, 22, 84, 8, 0xD9A05C);
  grass(-560, 70, 100, 9, 0xD9A05C);
  tulip(-300, 40, 92, -8);
  tulip(-272, 48, 66, 10);
  tulip(262, 30, 70, 10);
  tulip(-590, 80, 90, 6);
  drawBushes(canvas, random, 0x3F3547, 60, const Rect.fromLTRB(-760, 246, 760, 330), 30);
  drawBushes(canvas, random, 0x5E7F58, 46, const Rect.fromLTRB(-760, 236, 760, 330), 17);
  for (var x = -740.0; x < 760; x += 62 + random.nextDouble() * 40) {
    grass(x, 262, 70 + random.nextDouble() * 40, 7, x % 3 < 1.4 ? 0xD9A05C : 0x8FA068);
  }
  for (final (x, h, lean) in const [
    (-352.0, 118.0, -8.0),
    (-306.0, 90.0, 12.0),
    (-226.0, 74.0, -6.0),
    (196.0, 80.0, 8.0), //
    (276.0, 112.0, -10.0), (330.0, 92.0, 10.0), (-470.0, 104.0, 8.0), (450.0, 112.0, 6.0),
    (540.0, 90.0, -8.0), (-580.0, 112.0, -4.0),
  ]) {
    tulip(x, 268, h, lean);
  }
}

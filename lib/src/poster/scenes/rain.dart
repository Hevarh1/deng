import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Soft rain over a mountain valley, and someone walking home along the wet road.
void rain(Canvas canvas) {
  _sky(canvas);
  final random = Random(41);
  _hills(canvas, 0x7F98A6, 0x748D9C, const [
    (-760, -330), (-620, -388), (-470, -350), (-330, -410), (-180, -330), (-20, -268), //
    (130, -300), (290, -392), (420, -430), (560, -372), (760, -400),
  ]);
  _mist(canvas, -286, 0xA9BDC5, 0);
  _hills(canvas, 0x62808F, 0x587584, const [
    (-760, -250), (-600, -318), (-430, -276), (-280, -298), (-120, -196), (40, -150), //
    (190, -206), (340, -300), (480, -270), (620, -334), (760, -290),
  ]);
  _mist(canvas, -196, 0x93ABB5, 1);
  _hills(canvas, 0x47687A, 0x3E5D6F, const [
    (-760, -190), (-590, -230), (-420, -196), (-250, -150), (-90, -84), (80, -66), //
    (240, -120), (400, -196), (560, -214), (760, -180),
  ]);
  _farRoad(canvas);
  drawBushes(canvas, random, 0x38586A, 90, const Rect.fromLTRB(-760, -170, -260, -90), 9);
  drawBushes(canvas, random, 0x38586A, 90, const Rect.fromLTRB(280, -170, 760, -90), 9);
  _mist(canvas, -108, 0x7F9BA6, 2);
  drawLand(canvas, 0x3A5E62, const [
    (-760, -90), (-540, -116), (-300, -64), (-60, -26), (160, -30), (380, -84), //
    (600, -120), (760, -96),
  ]);
  _farm(canvas);
  drawBushes(canvas, random, 0x2C4B52, 60, const Rect.fromLTRB(-760, -80, -330, -50), 13);
  drawBushes(canvas, random, 0x2C4B52, 60, const Rect.fromLTRB(260, -76, 760, -40), 13);
  for (final (x, y, h) in const [
    (-330.0, -34.0, 128.0),
    (-300.0, -28.0, 154.0),
    (-268.0, -22.0, 134.0),
    (-240.0, -16.0, 104.0), //
    (348.0, -40.0, 120.0),
    (320.0, -32.0, 146.0),
    (-520.0, -60.0, 120.0),
    (-548.0, -64.0, 96.0),
    (560.0, -66.0, 130.0), (590.0, -70.0, 108.0),
  ]) {
    drawPoplar(canvas, x, y, h, 0x274851);
  }
  _river(canvas);
  drawLand(canvas, 0x46706A, const [
    (-760, 10), (-480, -8), (-220, 14), (40, 26), (300, 6), (540, -18), (760, 4), //
  ]);
  _terraces(canvas);
  _road(canvas, random);
  _walker(canvas, 34, 142);
  _near(canvas, random);
  _drops(canvas, random);
}

/// Low cloud in rolls, darkest overhead.
void _sky(Canvas canvas) {
  canvas.drawRect(const Rect.fromLTRB(sceneLeft, -2400, sceneRight, 0), fillOf(0x2A3F50));
  for (final (i, (y, color, r)) in const [
    (-1040.0, 0x30475A, 120.0),
    (-880.0, 0x374F63, 130.0),
    (-710.0, 0x3F586D, 120.0),
    (-540.0, 0x496378, 110.0),
    (-420.0, 0x64808F, 90.0),
    (-330.0, 0x9DB3BC, 80.0),
  ].indexed) {
    // Each bank hangs over the paler one below it.
    final bank = Path()..moveTo(sceneLeft, 0);
    var x = sceneLeft - 60 - i * 37 % 90;
    bank.lineTo(x, y);
    for (var k = 0; x < sceneRight; k++) {
      final w = r * (1.5 + ((k * 5 + i * 3) % 7) * .22);
      bank.quadraticBezierTo(
        x + w * .5,
        y + r * (.34 + (k * 3 + i) % 4 * .08),
        x + w,
        y + (k % 3 - 1) * 12,
      );
      x += w;
    }
    bank
      ..lineTo(sceneRight, 0)
      ..close();
    canvas.drawPath(bank, fillOf(color));
  }
}

/// A rough ridge with darker gullies running down from it.
void _hills(Canvas canvas, int color, int dark, List<(double, double)> ridge) {
  final random = Random(ridge.length + color);
  final top = <Offset>[];
  for (var i = 0; i < ridge.length - 1; i++) {
    final (x0, y0) = ridge[i];
    final (x1, y1) = ridge[i + 1];
    for (var j = 0; j < 5; j++) {
      final t = j / 5;
      top.add(
        Offset(
          x0 + (x1 - x0) * t,
          y0 + (y1 - y0) * t + (j == 0 ? 0 : (random.nextDouble() - .5) * 15),
        ),
      );
    }
  }
  top.add(Offset(ridge.last.$1, ridge.last.$2));
  final gullies = Path();
  for (var i = 1; i < top.length - 1; i += 2) {
    final p = top[i], h = 50 + random.nextDouble() * 90;
    final lean = (top[i + 1].dy - top[i - 1].dy) * .6;
    gullies.addPolygon([
      p,
      p + Offset(13, h * .3),
      p + Offset(lean + 6, h * .55),
      p + Offset(lean * 1.4 + 10, h),
      p + Offset(lean - 7, h * .6),
      p + Offset(2, h * .3),
    ], true);
  }
  canvas
    ..drawPath(
      Path()..addPolygon([...top, const Offset(760, 40), const Offset(-760, 40)], true),
      fillOf(color),
    )
    ..drawPath(gullies, fillOf(dark));
}

/// Mist lying across the valley in long torn wisps, thin at both ends.
void _mist(Canvas canvas, double y, int color, int i) {
  final random = Random(60 + i);
  final path = Path();
  for (final (dx, dy, w, h) in const [
    (-500.0, 6.0, 640.0, 34.0), (-90.0, 24.0, 620.0, 40.0), (330.0, 12.0, 560.0, 36.0), //
    (620.0, 34.0, 420.0, 26.0), (-330.0, 46.0, 420.0, 22.0), (170.0, 52.0, 460.0, 24.0),
  ]) {
    final x0 = dx * (i.isEven ? 1 : -1) - w / 2, y0 = y + dy;
    path.moveTo(x0, y0 + h * .2);
    // Soft heads of cloud above, a long even curve below.
    const n = 7;
    var at = Offset(x0, y0 + h * .2);
    for (var k = 1; k <= n; k++) {
      final u = k / n;
      final to = Offset(x0 + w * u, y0 + h * (.2 - .55 * sin(pi * u)));
      final up = h * (.35 + random.nextDouble() * .5) * sin(pi * (u - .5 / n));
      path.quadraticBezierTo((at.dx + to.dx) / 2, (at.dy + to.dy) / 2 - up, to.dx, to.dy);
      at = to;
    }
    path
      ..quadraticBezierTo(x0 + w * .72, y0 + h * .62, x0 + w * .5, y0 + h * .42)
      ..quadraticBezierTo(x0 + w * .26, y0 + h * .7, x0, y0 + h * .2)
      ..close();
  }
  canvas.drawPath(path, fillOf(color));
}

/// The pass road, climbing the far slope in hairpins.
void _farRoad(Canvas canvas) {
  canvas.drawPath(
    Path()
      ..moveTo(250, -92)
      ..lineTo(420, -112)
      ..quadraticBezierTo(440, -118, 420, -126)
      ..lineTo(310, -136)
      ..quadraticBezierTo(292, -142, 312, -148)
      ..lineTo(470, -164)
      ..quadraticBezierTo(490, -170, 472, -178)
      ..lineTo(390, -186),
    lineOf(0x8FA8B0, 5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
}

/// A farm on the left slope, its lamp on.
void _farm(Canvas canvas) {
  for (final (x, y, w, h, wall) in const [
    (-196.0, -36.0, 62.0, 36.0, 0x8A9490),
    (-146.0, -30.0, 74.0, 46.0, 0xA3A9A0),
    (-84.0, -26.0, 44.0, 28.0, 0x8A9490), //
    (196.0, -34.0, 58.0, 34.0, 0x939B95), (244.0, -40.0, 48.0, 42.0, 0x838D8B),
  ]) {
    canvas
      ..drawRect(Rect.fromLTWH(x, y - h, w, h + 24), fillOf(wall))
      ..drawRect(Rect.fromLTWH(x + w * .7, y - h, w * .3, h + 24), fillOf(0x5F6E72))
      ..drawRect(Rect.fromLTWH(x - 4, y - h - 6, w + 8, 7), fillOf(0x3B4C55));
  }
  for (final (x, y, on) in const [
    (-134.0, -66.0, true),
    (-114.0, -66.0, false),
    (-184.0, -62.0, false),
    (208.0, -58.0, false), //
    (256.0, -72.0, true),
  ]) {
    canvas
      ..drawRect(Rect.fromLTWH(x - 2, y - 2, 13, 17), fillOf(0xC9CFC8))
      ..drawRect(Rect.fromLTWH(x, y, 9, 13), fillOf(on ? 0xF2C069 : 0x34454F));
  }
  canvas
    ..drawRect(const Rect.fromLTRB(-90, -96, -84, -76), fillOf(0x3B4C55))
    ..drawPath(
      Path()
        ..moveTo(-90, -98)
        ..cubicTo(-104, -128, -74, -140, -88, -172)
        ..cubicTo(-92, -188, -70, -200, -60, -212)
        ..cubicTo(-62, -194, -72, -186, -70, -170)
        ..cubicTo(-60, -140, -88, -126, -82, -98)
        ..close(),
      fillOf(0xA9BDC5),
    );
}

void _river(Canvas canvas) {
  canvas.drawPath(
    Path()
      ..moveTo(60, -34)
      ..cubicTo(150, -26, 120, -8, 200, 2)
      ..cubicTo(290, 12, 420, 10, 560, 40)
      ..lineTo(760, 60)
      ..lineTo(760, 0)
      ..cubicTo(560, 6, 420, -14, 300, -14)
      ..cubicTo(200, -14, 190, -34, 80, -38)
      ..close(),
    fillOf(0xA9C0C6),
  );
}

/// Small walled fields on the slope in front.
void _terraces(Canvas canvas) {
  for (final (x0, y0, x1, y1, color) in const [
    (-760.0, 40.0, -190.0, 46.0, 0x3C635F), (-760.0, 76.0, -240.0, 84.0, 0x4F7B70), //
    (-760.0, 118.0, -270.0, 128.0, 0x3C635F), (300.0, 40.0, 760.0, 26.0, 0x3C635F),
    (300.0, 78.0, 760.0, 64.0, 0x4F7B70), (330.0, 124.0, 760.0, 106.0, 0x3C635F),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x0, y0)
        ..quadraticBezierTo((x0 + x1) / 2, y0 - 20, x1, y1)
        ..quadraticBezierTo(
          x1 + (x0 < 0 ? 26 : 4),
          y1 + 20,
          x1 - (x0 < 0 ? 40 : 0),
          y1 + 34,
        )
        ..quadraticBezierTo((x0 + x1) / 2, y0 + 24, x0 - (x0 < 0 ? 0 : 30), y0 + 40)
        ..close(),
      fillOf(color),
    );
    final stones = Path();
    for (var i = 0; i < 34; i++) {
      final t = i / 34;
      final y = y0 + (y1 - y0) * t - 40 * t * (1 - t);
      stones.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x0 + (x1 - x0) * t, y - 5 - i * 7 % 3, (x1 - x0) / 38, 8),
          const Radius.circular(3),
        ),
      );
    }
    canvas.drawPath(stones, fillOf(0x8C9C9B));
  }
}

/// The road in the wet: a pale sky lies in the ruts and the puddles.
void _road(Canvas canvas, Random random) {
  canvas
    ..drawPath(
      Path()
        ..moveTo(-60, 14)
        ..cubicTo(60, 26, 130, 34, 60, 56)
        ..cubicTo(-60, 92, -150, 130, -170, 300)
        ..lineTo(330, 300)
        ..cubicTo(240, 176, 130, 130, 170, 84)
        ..cubicTo(210, 40, 90, 16, -50, 8)
        ..close(),
      fillOf(0x55656F),
    )
    ..drawPath(
      Path()
        ..moveTo(-30, 14)
        ..cubicTo(80, 26, 140, 36, 74, 58)
        ..cubicTo(-40, 96, -120, 134, -132, 300)
        ..lineTo(290, 300)
        ..cubicTo(206, 180, 104, 132, 146, 84)
        ..cubicTo(184, 42, 80, 18, -30, 11)
        ..close(),
      fillOf(0x6F828C),
    );
  void puddle(double x, double y, double w, double h) {
    canvas.drawPath(
      Path()
        ..moveTo(x - w * .5, y)
        ..cubicTo(
          x - w * .46,
          y - h * .7,
          x - w * .1,
          y - h * .3,
          x + w * .06,
          y - h * .5,
        )
        ..cubicTo(x + w * .3, y - h * .8, x + w * .54, y - h * .3, x + w * .5, y + h * .1)
        ..cubicTo(x + w * .4, y + h * .6, x + w * .1, y + h * .3, x - w * .06, y + h * .5)
        ..cubicTo(x - w * .3, y + h * .7, x - w * .52, y + h * .4, x - w * .5, y)
        ..close(),
      fillOf(0xB4C7CD),
    );
    for (final (dx, r) in [(x > 100 ? .16 : -.18, .2)]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + dx * w, y + h * .02),
          width: w * r * 1.5,
          height: h * r * 1.8,
        ),
        lineOf(0xE9F1F1, 2),
      );
    }
  }

  puddle(92, 46, 52, 10);
  puddle(-48, 128, 86, 20);
  puddle(126, 170, 96, 22);
  puddle(-66, 214, 130, 32);
  puddle(160, 246, 130, 30);
  for (final (x, y, w) in const [
    (90.0, 72.0, 40.0), (30.0, 96.0, 50.0), (60.0, 116.0, 30.0), (-20.0, 170.0, 60.0), //
    (40.0, 232.0, 80.0), (70.0, 206.0, 44.0), (-100.0, 176.0, 40.0),
  ]) {
    canvas.drawLine(
      Offset(x, y),
      Offset(x + w, y),
      lineOf(0x90A5AD, 3)..strokeCap = StrokeCap.round,
    );
  }
  // Whitewashed stones along the edge.
  for (final (x, y, s) in const [
    (196.0, 72.0, .5), (178.0, 98.0, .62), (180.0, 126.0, .78), (208.0, 156.0, .95), //
    (246.0, 190.0, 1.15), (296.0, 232.0, 1.4), (-28.0, 74.0, .52), (-84.0, 100.0, .66),
    (-128.0, 134.0, .84), (-160.0, 178.0, 1.06), (-184.0, 234.0, 1.36),
  ]) {
    canvas
      ..drawPath(
        polygon([
          (x - 13 * s, y),
          (x - 11 * s, y - 26 * s),
          (x + 9 * s, y - 28 * s),
          (x + 13 * s, y), //
        ]),
        fillOf(0xDCE3E1),
      )
      ..drawPath(
        polygon([
          (x + 3 * s, y),
          (x + 3 * s, y - 27.4 * s),
          (x + 9 * s, y - 28 * s),
          (x + 13 * s, y), //
        ]),
        fillOf(0x9FB0B4),
      );
  }
}

/// Seen from behind: a red umbrella, a long coat over the wide-legged suit, a bag of bread.
void _walker(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(1.3);
  // Mirrored in the wet.
  canvas
    ..drawPath(
      polygon(const [(-13, 3), (12, 3), (9, 20), (13, 30), (3, 44), (-9, 34), (-6, 22)]),
      fillOf(0x54646F),
    )
    ..drawPath(
      polygon(const [(-30, 52), (-8, 46), (20, 48), (34, 54), (10, 60), (-14, 58)]),
      fillOf(0xA25A5C),
    );
  void leg(double k, double lift, int color) => canvas
    ..drawOval(
      Rect.fromCenter(center: Offset(k * 7.6, -1 - lift), width: 9, height: 5),
      fillOf(0x1E2A34),
    )
    ..drawPath(
      Path()
        ..moveTo(0, -50)
        ..lineTo(k * 10, -50)
        ..cubicTo(k * 14, -38, k * 15, -20 - lift, k * 13, -6 - lift)
        ..quadraticBezierTo(k * 8, -1 - lift, k * 3, -4 - lift)
        ..cubicTo(k * 2, -18 - lift, k, -28, 0, -34)
        ..close(),
      fillOf(color),
    );
  leg(-1, 0, 0x5E5248);
  leg(1, 5, 0x4A4240);
  // Coat.
  canvas
    ..drawPath(
      Path()
        ..moveTo(-5, -83)
        ..quadraticBezierTo(-15, -81, -14.4, -66)
        ..lineTo(-15, -34)
        ..quadraticBezierTo(0, -30, 15, -34)
        ..lineTo(14.4, -66)
        ..quadraticBezierTo(15, -81, 5, -83)
        ..close(),
      fillOf(0x2E4152),
    )
    ..drawPath(
      Path()
        ..moveTo(1, -83)
        ..lineTo(5, -83)
        ..quadraticBezierTo(15, -81, 14.4, -66)
        ..lineTo(15, -34)
        ..quadraticBezierTo(8, -31.6, 2, -31.6)
        ..close(),
      fillOf(0x223342),
    )
    ..drawLine(const Offset(0, -56), const Offset(0, -32), lineOf(0x1A2832, 1.2))
    ..drawPath(
      Path()
        ..moveTo(-12, -76)
        ..lineTo(-18, -60)
        ..lineTo(-17, -44),
      lineOf(0x2E4152, 7)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawPath(
      Path()
        ..moveTo(-24, -38)
        ..quadraticBezierTo(-17, -46, -10, -38)
        ..lineTo(-8, -18)
        ..quadraticBezierTo(-17, -14, -26, -18)
        ..close(),
      fillOf(0xD9B26A),
    )
    ..drawOval(const Rect.fromLTRB(-23, -44, -11, -34), fillOf(0xE9C98C))
    ..drawPath(
      Path()
        ..moveTo(12, -76)
        ..lineTo(18, -66)
        ..lineTo(11, -74),
      lineOf(0x223342, 7)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  // Head and the wound cloth.
  canvas
    ..drawRect(const Rect.fromLTRB(-3, -87, 3, -81), fillOf(0xB88462))
    ..drawOval(const Rect.fromLTRB(-5, -97, 5, -84), fillOf(0x2A2A30))
    ..drawOval(const Rect.fromLTRB(-8, -103, 8, -91), fillOf(0xE4E6E2))
    ..drawPath(
      polygon(const [(-3, -93), (4, -93), (8, -78), (2, -80)]),
      fillOf(0xB9C2C2),
    );
  for (final dy in const [0.0, 3.4, 6.6]) {
    canvas.drawPath(
      Path()
        ..moveTo(-7.4, -99 + dy)
        ..quadraticBezierTo(0, -96 + dy, 7.4, -101 + dy),
      lineOf(0x39454F, 1),
    );
  }
  // The umbrella, tipped a little into the rain.
  canvas
    ..translate(13, -70)
    ..rotate(-.16)
    ..drawLine(const Offset(0, 6), const Offset(0, -62), lineOf(0x2A2A30, 2.2))
    ..drawPath(
      Path()
        ..moveTo(-46, -34)
        ..cubicTo(-42, -62, -18, -74, 0, -75)
        ..cubicTo(18, -74, 42, -62, 46, -34)
        ..quadraticBezierTo(38, -41, 29, -35)
        ..quadraticBezierTo(15, -43, 0, -36)
        ..quadraticBezierTo(-15, -43, -29, -35)
        ..quadraticBezierTo(-38, -41, -46, -34)
        ..close(),
      fillOf(0xC8322E),
    )
    ..drawPath(
      Path()
        ..moveTo(0, -75)
        ..cubicTo(18, -74, 42, -62, 46, -34)
        ..quadraticBezierTo(38, -41, 29, -35)
        ..cubicTo(26, -56, 14, -70, 0, -75)
        ..close(),
      fillOf(0x97231F),
    )
    ..drawPath(
      Path()
        ..moveTo(0, -75)
        ..cubicTo(-14, -70, -26, -56, -29, -35)
        ..quadraticBezierTo(-15, -43, 0, -36)
        ..close(),
      fillOf(0xE04A3C),
    )
    ..drawLine(const Offset(0, -75), const Offset(0, -80), lineOf(0x2A2A30, 2.4))
    ..restore();
}

/// Thistles, grass and wet stones along the bottom.
void _near(Canvas canvas, Random random) {
  for (final side in const [-1.0, 1.0]) {
    final from = side < 0 ? -760.0 : 350.0;
    canvas.drawPath(
      side < 0
          ? (Path()
              ..moveTo(-760, 166)
              ..cubicTo(-520, 150, -300, 176, -190, 300)
              ..lineTo(-760, 300)
              ..close())
          : (Path()
              ..moveTo(760, 150)
              ..cubicTo(600, 140, 410, 170, 336, 300)
              ..lineTo(760, 300)
              ..close()),
      fillOf(0x2F524F),
    );
    for (var i = 0; i < 90; i++) {
      final x = from + random.nextDouble() * (side < 0 ? 520 : 410);
      final y = 196 + random.nextDouble() * 96;
      final h = 28 + random.nextDouble() * 48;
      final lean = 8 + random.nextDouble() * 22;
      canvas.drawPath(
        Path()
          ..moveTo(x - 4, y + 10)
          ..quadraticBezierTo(x - 1, y - h * .5, x + lean, y - h)
          ..quadraticBezierTo(x + 5, y - h * .4, x + 4, y + 10)
          ..close(),
        fillOf(const [0x4B7A68, 0x3C6459, 0x6B9478][i % 3]),
      );
    }
  }
  drawGround(canvas, 0x55656F, 299);
  for (final (x, y, h) in const [
    (-330.0, 236.0, 96.0),
    (-286.0, 250.0, 78.0),
    (-420.0, 230.0, 88.0),
    (-250.0, 262.0, 64.0), //
    (376.0, 240.0, 90.0),
    (430.0, 232.0, 78.0),
    (-560.0, 226.0, 90.0),
    (560.0, 226.0, 88.0),
  ]) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(x, y + 12)
          ..quadraticBezierTo(x + 2, y - h * .5, x - 8, y - h),
        lineOf(0x7FA287, 3.4),
      )
      ..drawPath(
        polygon([
          (x, y - h * .3),
          (x - 24, y - h * .44),
          (x - 12, y - h * .5),
          (x - 3, y - h * .42),
        ]),
        fillOf(0x7FA287),
      )
      ..drawPath(
        polygon([
          (x, y - h * .46),
          (x + 22, y - h * .62),
          (x + 10, y - h * .64),
          (x - 3, y - h * .56),
        ]),
        fillOf(0x6B9478),
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(x - 8, y - h), width: 17, height: 17),
        fillOf(0x5F7F74),
      )
      ..drawPath(
        polygon([
          (x - 17, y - h - 4),
          (x - 20, y - h - 17),
          (x - 12, y - h - 12),
          (x - 8, y - h - 21), //
          (x - 4, y - h - 12), (x + 4, y - h - 17), (x + 1, y - h - 4),
        ]),
        fillOf(0xA886C2),
      );
  }
}

/// The rain itself, slanting; hardly there behind the words.
void _drops(Canvas canvas, Random random) {
  final faint = Path(), near = Path(), splash = Path();
  for (var i = 0; i < 520; i++) {
    final x = -780 + random.nextDouble() * 1560, y = -1240 + random.nextDouble() * 1500;
    final high = y < -440;
    final h = high ? 18 + random.nextDouble() * 20 : 16 + random.nextDouble() * 26;
    (high ? faint : near)
      ..moveTo(x, y)
      ..lineTo(x + h * .2, y + h);
  }
  // Where drops strike the road.
  for (var i = 0; i < 40; i++) {
    final y = 66 + random.nextDouble() * 190;
    final x = 60 + (random.nextDouble() - .5) * (90 + (y - 60) * 1.7);
    if ((x - 34).abs() < 42 && y < 158) continue;
    splash
      ..moveTo(x - 6, y - 5)
      ..quadraticBezierTo(x - 4, y, x - 1.6, y + 1)
      ..moveTo(x + 6, y - 6)
      ..quadraticBezierTo(x + 4, y, x + 1.6, y + 1);
  }
  canvas
    ..drawPath(faint, lineOf(0x5C7689, 1.8)..strokeCap = StrokeCap.round)
    ..drawPath(near, lineOf(0xCFDDE0, 1.8)..strokeCap = StrokeCap.round)
    ..drawPath(splash, lineOf(0xE9F1F1, 1.8)..strokeCap = StrokeCap.round);
}

import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Newroz eve: the bonfire on the hill, and the halperke danced round it hand in hand.
void newroz(Canvas canvas) {
  drawSky(canvas, 0x1F0A1C, 0x471329, 0xB4402D);
  drawStars(canvas, Random(14), 0xFFD9B8, 120);
  final random = Random(6);
  _smoke(canvas);
  // Sparks.
  for (var i = 0; i < 70; i++) {
    final up = random.nextDouble();
    canvas.drawCircle(
      Offset(30 * up + (random.nextDouble() - .5) * (120 + 300 * up), -230 - up * 250),
      1.4 + random.nextDouble() * 2.6 * (1 - up * .5),
      Paint()..color = Color(0xFFFFB347).withValues(alpha: .95 - up * .75),
    );
  }
  drawLand(canvas, 0x7A2A33, const [
    (-760, -250), (-600, -318), (-430, -262), (-250, -300), (-60, -236), (150, -286), //
    (360, -248), (560, -330), (760, -262),
  ]);
  drawLand(canvas, 0x561C2D, const [
    (-760, -190), (-540, -224), (-330, -176), (-80, -206), (200, -168), (420, -226), //
    (640, -190), (760, -214),
  ]);
  // Every hill has its fire tonight.
  for (final (x, y, s) in const [
    (-598.0, -322.0, 1.0),
    (-262.0, -304.0, .8),
    (556.0, -334.0, 1.0),
    (356.0, -254.0, .7), //
    (422.0, -230.0, 1.1), (-536.0, -228.0, 1.2),
  ]) {
    drawFlame(canvas, Offset(x, y), s);
  }
  // The town in the valley.
  drawHouses(
    canvas,
    random,
    base: (x) => -112 + (x * x) * .00006,
    from: -760,
    to: 760,
    walls: const [0x5E2632, 0x6E2F36, 0x4C1C2C],
    window: 0xFFC163,
    size: .62,
    lit: .7,
  );
  drawHouses(
    canvas,
    random,
    base: (x) => -84 + (x * x) * .00005,
    from: -770,
    to: 760,
    walls: const [0x5E2632, 0x6E2F36, 0x4C1C2C],
    window: 0xFFC163,
    size: .74,
    lit: .6,
  );
  // The hilltop, lit in rings by the fire.
  drawLand(canvas, 0x32121F, const [
    (-760, -40), (-420, -62), (0, -70), (420, -62), (760, -40), //
  ]);
  for (final (w, h, color) in const [
    (1300.0, 330.0, 0x4A1A24),
    (960.0, 236.0, 0x6E2A28),
    (640.0, 160.0, 0x9A4229),
    (360.0, 92.0, 0xD0702F),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 62), width: w, height: h),
      fillOf(color),
    );
  }
  // Grass and stones that catch the light.
  for (var i = 0; i < 150; i++) {
    final a = random.nextDouble() * 2 * pi, d = .5 + random.nextDouble() * .9;
    final at = Offset(cos(a) * 470 * d, 66 + sin(a) * 120 * d);
    canvas.drawLine(
      at,
      at + Offset(3 - random.nextDouble() * 6, -5 - random.nextDouble() * 7),
      lineOf(d > 1 ? 0x7C3428 : 0xC96A33, 2.4)..strokeCap = StrokeCap.round,
    );
  }

  final dancers = _line();
  for (final d in dancers) {
    // Shadows run outward, away from the fire.
    final out = Offset(d.x, (d.y - 40) * 2.4);
    final to = Offset(d.x, d.y) + out / out.distance * d.h * .9;
    final side = Offset(-out.dy, out.dx) / out.distance * d.h * .1;
    canvas.drawPath(
      Path()..addPolygon([
        Offset(d.x, d.y) - side,
        Offset(to.dx, d.y + (to.dy - d.y) * .4) - side * .5,
        Offset(to.dx, d.y + (to.dy - d.y) * .4) + side * .5,
        Offset(d.x, d.y) + side,
      ], true),
      Paint()..color = const Color(0x59200A18),
    );
  }
  final order = [...dancers]..sort((a, b) => a.y.compareTo(b.y));
  var burning = false;
  for (final d in order) {
    if (!burning && d.y > 58) {
      _bonfire(canvas, random);
      burning = true;
    }
    d.paint(canvas);
  }
  _musicians(canvas);
  _onlookers(canvas, random);
}

/// Smoke in flat, faint shapes that lean with the wind.
void _smoke(Canvas canvas) {
  for (final (color, w) in const [(0x1AFF9A6A, 1.0), (0x14FFB58A, .6)]) {
    canvas.drawPath(
      Path()
        ..moveTo(-60 * w, -230)
        ..cubicTo(-150 * w, -380, 30, -420, 10 - 60 * w, -560)
        ..cubicTo(-20 - 60 * w, -700, 150, -760, 170 - 60 * w, -1240)
        ..lineTo(330 + 130 * w, -1240)
        ..cubicTo(330 + 60 * w, -780, 100 + 80 * w, -720, 110 + 70 * w, -580)
        ..cubicTo(130 + 80 * w, -450, 30 + 90 * w, -380, 70 * w, -230)
        ..close(),
      Paint()..color = Color(color),
    );
  }
}

void _bonfire(Canvas canvas, Random random) {
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(0, 58), width: 230, height: 44),
    fillOf(0x4A1A1C),
  );
  void log(double x0, double y0, double x1, double y1, int color, [double w = 17]) {
    canvas.drawLine(
      Offset(x0, y0),
      Offset(x1, y1),
      lineOf(color, w)..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(x0, y0), w * .5, fillOf(0xE08A45));
    canvas.drawCircle(Offset(x0, y0), w * .26, fillOf(0xA85228));
  }

  log(-98, 48, 26, -64, 0x5A2418);
  log(98, 46, -24, -70, 0x4A1C16);
  log(-54, 62, 30, -90, 0x6E2E1C);

  // Each tongue is a leaf with a bent tip.
  void tongues(int color, List<(double, double, double, double)> list) {
    final path = Path();
    for (final (x, w, h, sway) in list) {
      path
        ..moveTo(x - w * .36, 50)
        ..cubicTo(
          x - w * .8,
          50 - h * .26,
          x - w * .3,
          50 - h * .5,
          x + sway * .2,
          50 - h * .7,
        )
        ..quadraticBezierTo(x + sway * .1, 50 - h * .86, x + sway, 50 - h)
        ..cubicTo(
          x + sway * .9 + w * .1,
          50 - h * .8,
          x + w * .5,
          50 - h * .6,
          x + w * .52,
          50 - h * .34, //
        )
        ..quadraticBezierTo(x + w * .56, 50 - h * .1, x + w * .34, 50)
        ..close();
    }
    canvas.drawPath(path, fillOf(color));
  }

  tongues(0xD8361F, const [
    (-74, 74, 170, -24), (-40, 90, 270, -18), (8, 116, 392, 26), (52, 90, 300, 30), //
    (82, 66, 180, 22),
  ]);
  tongues(0xF2681F, const [
    (-62, 56, 126, -14),
    (-32, 74, 214, -20),
    (8, 96, 320, 14),
    (44, 70, 236, 26),
    (70, 46, 130, 16),
  ]);
  tongues(0xFBA226, const [
    (-42, 50, 118, -12), (-18, 58, 176, -14), (10, 76, 244, 10), (40, 50, 160, 18), //
  ]);
  tongues(0xFFD75A, const [(-24, 40, 92, -8), (4, 56, 172, -6), (28, 40, 108, 10)]);
  tongues(0xFFF3BE, const [(-6, 30, 70, -4), (12, 32, 104, 4)]);
  // Loose flames that have torn away.
  for (final (x, y, s) in const [
    (-58.0, -238.0, 1.0),
    (62.0, -290.0, 1.2),
    (24.0, -362.0, .8),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x - 9 * s, y - 14 * s, x + 6 * s, y - 34 * s)
        ..quadraticBezierTo(x + 14 * s, y - 12 * s, x, y),
      fillOf(0xF2681F),
    );
  }
  log(-116, 66, 60, 34, 0x7A3420, 19);
  log(114, 68, -44, 40, 0x632819, 19);
  for (var i = 0; i < 26; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-96 + random.nextDouble() * 192, 62 + random.nextDouble() * 16),
        width: 7 + random.nextDouble() * 9,
        height: 4 + random.nextDouble() * 3,
      ),
      fillOf(const [0xFFB347, 0xE4572B, 0x8E2A1E][i % 3]),
    );
  }
}

/// The dancers from the leader at the right end, round behind the fire, to the left.
List<_Dancer> _line() {
  const men = [
    (0x34507E, 0x1F2A40),
    (0x8A5A38, 0xD9C7A0),
    (0x5D7A5A, 0x2E3A30),
    (0xA98B62, 0x5A2E2A), //
    (0x3F6F7C, 0x24343C), (0x6D4A5C, 0xC9B48C),
  ];
  const women = [
    (0x1F9A8C, 0xF2C14E),
    (0xD9366A, 0xF7D9A0),
    (0x7A48B0, 0xF0B84A),
    (0xE8B02E, 0xB8324A), //
    (0x2F78C4, 0xF4E3C0), (0x3E9A50, 0xF2C14E), (0xE2603A, 0xF6D98A),
  ];
  final list = <_Dancer>[];
  var a = -34 * pi / 180;
  for (var i = 0; a < pi + 34 * pi / 180; i++) {
    final x = 326 * cos(a), y = 66 - 94 * sin(a);
    final h = 128 + (y + 28) * .62;
    final woman = i % 5 == 1 || i % 5 == 3 || i % 5 == 4;
    final (body, trim) = woman ? women[i % 7] : men[i % 6];
    list.add(
      _Dancer(
        x,
        y,
        h * (woman ? .95 : 1) * (.97 + (i * 37 % 7) * .01),
        woman,
        body,
        trim,
        i,
      ),
    );
    final dx = 326 * sin(a), dy = 94 * 1.05 * cos(a);
    a += h * .345 / sqrt(dx * dx + dy * dy);
  }
  for (var i = 0; i + 1 < list.length; i++) {
    // Neighbours hold hands low and close, elbows bent.
    final p = list[i], q = list[i + 1];
    final hand = Offset((p.x + q.x) / 2, (p.y + q.y) / 2 - (p.h + q.h) * .27);
    p.left = hand;
    q.right = hand;
  }
  return list;
}

class _Dancer {
  _Dancer(this.x, this.y, this.h, this.woman, this.body, this.trim, this.i);

  final double x, y, h;
  final bool woman;
  final int body, trim, i;
  Offset? left, right;

  static Color _mix(int color, int with_, double t) =>
      Color.lerp(Color(0xFF000000 | color), Color(0xFF000000 | with_), t)!;

  void paint(Canvas canvas) {
    // Those nearer than the fire turn their backs to us.
    final back = y > 74;
    final lit = Paint()..color = _mix(body, 0xFFB060, back ? .12 : .24);
    final dim = Paint()..color = _mix(body, 0x240A18, back ? .42 : .3);
    final skin = Paint()..color = _mix(0xC98A60, 0xFFB060, .2);
    canvas
      ..save()
      ..translate(x, y)
      ..scale(h / 100);
    // The fire is on this side of them.
    final to = x > 20 ? -1.0 : 1.0;
    final step = const [0.0, 1.0, 2.0, 1.0][i % 4];
    woman
        ? _dress(canvas, lit, dim, to, step, back)
        : _suit(canvas, lit, dim, to, step, back);
    _arms(canvas, lit, dim, skin, to);
    woman ? _scarf(canvas, skin, to, back) : _turban(canvas, skin, to, back);
    canvas.restore();
  }

  void _arms(Canvas canvas, Paint lit, Paint dim, Paint skin, double to) {
    void arm(double side, Offset? held) {
      final shoulder = Offset(side * 10.5, -77);
      final leader = held == null;
      final hand = leader
          ? Offset(side * (i == 0 ? 19 : 25), i == 0 ? -110 : -58)
          : (held - Offset(x, y)) * (100 / h);
      final elbow = leader && i == 0
          ? Offset(side * 21, -86)
          : Offset((shoulder.dx + hand.dx) / 2 + side * 2.4, max(hand.dy, -56) - 2);
      final sleeve = Paint()
        ..color = (side == to ? lit : dim).color
        ..style = PaintingStyle.stroke
        ..strokeWidth = woman ? 7.4 : 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas
        ..drawPath(
          Path()
            ..moveTo(shoulder.dx, shoulder.dy)
            ..lineTo(elbow.dx, elbow.dy)
            ..lineTo(
              hand.dx + (elbow.dx - hand.dx) * .2,
              hand.dy + (elbow.dy - hand.dy) * .2,
            ),
          sleeve,
        )
        ..drawCircle(hand, 2.7, skin);
      if (leader && i == 0) {
        // The one who leads waves a scarf.
        canvas
          ..drawPath(
            Path()
              ..moveTo(hand.dx, hand.dy)
              ..cubicTo(
                hand.dx + 10,
                hand.dy - 16,
                hand.dx + 16,
                hand.dy + 2,
                hand.dx + 30,
                hand.dy - 10,
              )
              ..cubicTo(
                hand.dx + 24,
                hand.dy + 6,
                hand.dx + 14,
                hand.dy + 12,
                hand.dx,
                hand.dy,
              )
              ..close(),
            fillOf(0xF4E3C0),
          )
          ..drawPath(
            Path()
              ..moveTo(hand.dx, hand.dy)
              ..cubicTo(
                hand.dx + 12,
                hand.dy - 6,
                hand.dx + 16,
                hand.dy + 6,
                hand.dx + 30,
                hand.dy - 10,
              )
              ..cubicTo(
                hand.dx + 24,
                hand.dy + 6,
                hand.dx + 14,
                hand.dy + 12,
                hand.dx,
                hand.dy,
              )
              ..close(),
            fillOf(0xE0A86A),
          );
      }
    }

    arm(1, right);
    arm(-1, left);
  }

  /// Rank u chogha: a jacket tucked into a wide wound sash, and full trousers.
  void _suit(Canvas canvas, Paint lit, Paint dim, double to, double step, bool back) {
    final up = step == 1 ? 7.0 : 0.0;
    void leg(double side, double lift, Paint paint) {
      canvas
        ..drawOval(
          Rect.fromCenter(center: Offset(side * 8, -2 - lift), width: 9, height: 5),
          fillOf(0x1C0E18),
        )
        ..drawPath(
          Path()
            ..moveTo(0, -56)
            ..lineTo(side * 9.6, -56)
            ..cubicTo(side * 13, -44, side * 15, -26 - lift, side * 14, -8 - lift)
            ..quadraticBezierTo(side * 9, -2 - lift, side * 3, -5 - lift)
            ..cubicTo(side * 2.4, -20 - lift, side * 1.4, -34, 0, -39)
            ..close(),
          paint,
        );
    }

    leg(-to, step == 2 ? 6 : 0, dim);
    leg(to, up, lit);
    if (i % 3 == 1) {
      // Striped homespun.
      final stripe = lineOf(trim, 1.3);
      for (final s in const [-10.0, -6.4, 6.4, 10.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(s * .72, -54)
            ..quadraticBezierTo(s * 1.1, -30, s * 1.1, -8 - (s * to > 0 ? up : 0)),
          stripe,
        );
      }
    }
    Path coat(double s) => Path()
      ..moveTo(0, -83)
      ..lineTo(s * 5, -83)
      ..quadraticBezierTo(s * 13, -81, s * 13.4, -74)
      ..quadraticBezierTo(s * 11, -66, s * 10, -60)
      ..lineTo(0, -60)
      ..close();
    canvas
      ..drawPath(coat(-to), dim)
      ..drawPath(coat(to), lit);
    if (!back) {
      canvas
        ..drawPath(polygon(const [(-4.4, -84), (4.4, -84), (0, -65)]), fillOf(0xF7E4C6))
        ..drawPath(
          Path()
            ..moveTo(-5, -84)
            ..lineTo(0, -64)
            ..lineTo(5, -84),
          lineOf(trim, 1.2),
        );
    } else {
      canvas.drawLine(const Offset(0, -82), const Offset(0, -62), lineOf(0x2A1420, .7));
    }
    // The sash, wound several times.
    canvas.drawPath(
      Path()
        ..moveTo(-10.4, -63)
        ..quadraticBezierTo(0, -60.6, 10.4, -63)
        ..lineTo(10.6, -54.4)
        ..quadraticBezierTo(0, -52, -10.6, -54.4)
        ..close(),
      fillOf(i % 3 == 1 ? 0xB9A98C : trim),
    );
    final fold = lineOf(i % 3 == 1 ? 0x6E5C4A : 0xC98A55, .8);
    for (final y in const [-60.6, -58.2, -55.8]) {
      canvas.drawPath(
        Path()
          ..moveTo(-10.4, y)
          ..quadraticBezierTo(0, y + 2.6, 10.4, y - .4),
        fold,
      );
    }
  }

  void _turban(Canvas canvas, Paint skin, double to, bool back) {
    canvas
      ..drawRect(const Rect.fromLTRB(-2.8, -86, 2.8, -81), skin)
      ..drawOval(
        const Rect.fromLTRB(-4.8, -97, 4.8, -83.6),
        back ? fillOf(0x2A1218) : skin,
      );
    if (!back && i.isEven) {
      // A dark beard.
      canvas.drawPath(
        Path()
          ..moveTo(-4.7, -90)
          ..quadraticBezierTo(0, -86.6, 4.7, -90)
          ..quadraticBezierTo(4, -83, 0, -82.6)
          ..quadraticBezierTo(-4, -83, -4.7, -90)
          ..close(),
        fillOf(0x3A1A1C),
      );
    }
    const cloth = 0xE9D8C0, mark = 0x3A2430;
    canvas
      ..drawPath(
        Path()
          ..moveTo(-to * 3, -93)
          ..lineTo(-to * 7.6, -92)
          ..quadraticBezierTo(-to * 9.4, -86, -to * 8, -80)
          ..lineTo(-to * 5.6, -84)
          ..close(),
        fillOf(0xB59A88),
      )
      ..drawOval(const Rect.fromLTRB(-7.4, -102, 7.4, -91.6), fillOf(cloth));
    final band = lineOf(mark, .9);
    for (final y in const [-2.6, 0.0, 2.6]) {
      canvas.drawPath(
        Path()
          ..moveTo(-to * 6.8, -97.4 + y)
          ..quadraticBezierTo(to * 1.4, -95.4 + y, to * 6.4, -99.4 + y),
        band,
      );
    }
  }

  /// A long straight dress under an open coat, or a dark waistcoat, with a gold belt.
  void _dress(Canvas canvas, Paint lit, Paint dim, double to, double step, bool back) {
    final sway = (step - 1) * 3;
    Path skirt(double s) => Path()
      ..moveTo(0, -62)
      ..lineTo(s * 7.6, -62)
      ..cubicTo(s * 10.6, -46, s * 12.6 + sway, -22, s * 14.6 + sway, -2)
      ..quadraticBezierTo(s * 8 + sway, 1.6, sway, 0)
      ..close();
    canvas
      ..drawPath(skirt(-to), dim)
      ..drawPath(skirt(to), lit);
    // The lighter underdress shows down the front.
    final under = Paint()..color = _mix(trim, 0xE0702E, .18);
    if (!back) {
      canvas.drawPath(
        Path()
          ..moveTo(-3, -62)
          ..lineTo(3, -62)
          ..quadraticBezierTo(5, -30, 8 + sway, -.4)
          ..quadraticBezierTo(sway, 1.4, -7 + sway, -.4)
          ..quadraticBezierTo(-5, -30, -3, -62)
          ..close(),
        under,
      );
    }
    // Folds, a spangled hem.
    final fold = Paint()
      ..color = dim.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final s in const [-10.0, 10.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(s * .5, -58)
          ..quadraticBezierTo(s * .92, -30, s * 1.05 + sway, -4),
        fold,
      );
    }
    for (var k = -5; k <= 5; k++) {
      canvas.drawCircle(
        Offset(k * 2.55 + sway, -4.6 + k.abs() * .1),
        .9,
        fillOf(0xFFE08A),
      );
      if (k.isOdd) {
        canvas.drawCircle(Offset(k * 2.1 + sway * .6, -20), .8, fillOf(0xFFE08A));
      }
    }
    Path bodice(double s) => Path()
      ..moveTo(0, -82)
      ..lineTo(s * 4.4, -83)
      ..quadraticBezierTo(s * 11.4, -81, s * 11.6, -75)
      ..quadraticBezierTo(s * 8.6, -68, s * 7.8, -61)
      ..lineTo(0, -61)
      ..close();
    canvas
      ..drawPath(bodice(-to), dim)
      ..drawPath(bodice(to), lit);
    if (i % 3 == 0) {
      final vest = fillOf(0x3A1630);
      for (final s in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(s * (back ? 0 : 3), -82.4)
            ..lineTo(s * 7.6, -81.6)
            ..lineTo(s * 7.8, -61)
            ..lineTo(s * (back ? 0 : 4), -61)
            ..close(),
          vest,
        );
      }
    } else if (!back) {
      // Or the coat hangs open from the shoulders over the dress.
      canvas.drawPath(
        Path()
          ..moveTo(-4.4, -83)
          ..quadraticBezierTo(0, -77, 4.4, -83)
          ..lineTo(4.2, -61)
          ..lineTo(-4.2, -61)
          ..close(),
        under,
      );
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(-7.8, -63.6)
          ..quadraticBezierTo(0, -61.6, 7.8, -63.6)
          ..lineTo(7.8, -60)
          ..quadraticBezierTo(0, -58, -7.8, -60)
          ..close(),
        fillOf(0xF2B63C),
      )
      ..drawCircle(const Offset(0, -61), 2, fillOf(0xFFE9A8));
  }

  void _scarf(Canvas canvas, Paint skin, double to, bool back) {
    final cloth = fillOf(const [0x2A1838, 0xB8283C, 0x173E4C, 0xF0DCC0][i % 4]);
    final light = fillOf(const [0x5A3A6E, 0xE4573E, 0x2F7480, 0xFFF3DC][i % 4]);
    // Hair, or a long veil, down the back.
    canvas.drawPath(
      Path()
        ..moveTo(-5.4, -94)
        ..quadraticBezierTo(-8, -84, -6.4, -76)
        ..lineTo(6.4, -76)
        ..quadraticBezierTo(8, -84, 5.4, -94)
        ..close(),
      back ? cloth : fillOf(0x34161A),
    );
    if (back) {
      canvas.drawPath(polygon(const [(-6, -78), (6, -78), (0, -62)]), cloth);
    } else {
      canvas
        ..drawRect(const Rect.fromLTRB(-2.4, -86, 2.4, -80), skin)
        ..drawOval(const Rect.fromLTRB(-4.5, -96, 4.5, -83.6), skin);
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(-6, -91.6)
          ..cubicTo(-6.6, -101, 6.6, -101, 6, -91.6)
          ..quadraticBezierTo(0, -95.4, -6, -91.6)
          ..close(),
        cloth,
      )
      ..drawPath(
        Path()
          ..moveTo(0, -98.6)
          ..quadraticBezierTo(to * 6, -98, to * 6, -91.6)
          ..quadraticBezierTo(to * 3, -94.4, 0, -94)
          ..close(),
        light,
      );
    // Coins or red tassels along the brow.
    for (var k = -3; k <= 3; k++) {
      canvas.drawCircle(
        Offset(k * 1.8, -92.8 - (3 - k.abs()) * .45),
        .95,
        fillOf(i.isEven ? 0xE4432E : 0xFFD35A),
      );
    }
  }
}

/// Drum and zurna, at the left beside the ring.
void _musicians(Canvas canvas) {
  for (final (x, y, h, i, body, trim) in const [
    (-468.0, 128.0, 206.0, 2, 0x4A5F8C, 0x6E2A30),
    (-560.0, 112.0, 196.0, 7, 0x8A5A38, 0xD9C7A0),
  ]) {
    final man = _Dancer(x, y, h, false, body, trim, i)
      ..left = Offset(x + (i == 2 ? 12 : 26), y - h * .5)
      ..right = Offset(x + (i == 2 ? 62 : 46), y - h * (i == 2 ? .56 : .72));
    if (i == 2) {
      man.paint(canvas);
      // The dahol, slung at the hip.
      canvas
        ..drawOval(Rect.fromLTWH(x - 4, y - h * .62, 78, 88), fillOf(0x6B2A1E))
        ..drawOval(Rect.fromLTWH(x + 10, y - h * .62, 72, 88), fillOf(0xF1CFA0))
        ..drawOval(Rect.fromLTWH(x + 10, y - h * .62, 72, 88), lineOf(0xB5642E, 4))
        ..drawLine(
          Offset(x + 60, y - h * .6),
          Offset(x + 36, y - h * .38),
          lineOf(0x4A1C16, 4)..strokeCap = StrokeCap.round,
        );
    } else {
      man.paint(canvas);
      canvas
        ..drawLine(
          Offset(x + 8, y - h * .87),
          Offset(x + 54, y - h * .66),
          lineOf(0xD08A45, 6)..strokeCap = StrokeCap.round,
        )
        ..drawPath(
          polygon([(x + 48, y - h * .7), (x + 72, y - h * .64), (x + 58, y - h * .54)]),
          fillOf(0xE8A85A),
        );
    }
  }
}

/// People sitting at the edge of the light with their backs to us.
void _onlookers(Canvas canvas, Random random) {
  drawLand(canvas, 0x260D1B, const [
    (-760, 176), (-420, 214), (0, 236), (420, 214), (760, 176), //
  ]);
  for (final (x, y, s, color, scarf, woman) in const [
    (-650.0, 262.0, 1.15, 0x4C6A3E, 0xE9D8C0, false),
    (-520.0, 276.0, 1.2, 0x9A2E54, 0xF0B84A, true),
    (-398.0, 280.0, 1.1, 0x7A5230, 0xE9D8C0, false),
    (-296.0, 292.0, 1.15, 0x1F7A74, 0xD9476A, true),
    (-196.0, 300.0, .86, 0xC77A2E, 0x3A2A5C, true),
    (212.0, 298.0, .84, 0x6A3E8C, 0xF0B84A, true),
    (304.0, 292.0, 1.15, 0x34507E, 0xE9D8C0, false),
    (410.0, 282.0, 1.1, 0xB8324A, 0x1F6A72, true),
    (536.0, 274.0, 1.2, 0x6D4A5C, 0xE9D8C0, false),
    (660.0, 262.0, 1.15, 0x2F78A4, 0xF4E3C0, true),
  ]) {
    final to = x > 0 ? -1.0 : 1.0;
    canvas
      ..save()
      ..translate(x, y)
      ..scale(s);
    Path half(double k) => Path()
      ..moveTo(0, -74)
      ..lineTo(k * 12, -74)
      ..cubicTo(k * 34, -70, k * 34, -44, k * 36, -24)
      ..cubicTo(k * 58, -16, k * 62, 6, k * 52, 26)
      ..lineTo(0, 26)
      ..close();
    canvas
      ..drawPath(half(-to), Paint()..color = _Dancer._mix(color, 0x240A18, .62))
      ..drawPath(half(to), Paint()..color = _Dancer._mix(color, 0x240A18, .3))
      // The rim that the fire catches.
      ..drawPath(
        Path()
          ..moveTo(to * 14, -74)
          ..cubicTo(to * 34, -70, to * 34, -44, to * 36, -24),
        lineOf(0xF08A3E, 3)..strokeCap = StrokeCap.round,
      );
    if (woman) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(-18, -70)
            ..cubicTo(-22, -122, 22, -122, 18, -70)
            ..quadraticBezierTo(10, -46, 0, -34)
            ..quadraticBezierTo(-10, -46, -18, -70)
            ..close(),
          Paint()..color = _Dancer._mix(scarf, 0x240A18, .45),
        )
        ..drawPath(
          Path()
            ..moveTo(0, -109)
            ..cubicTo(to * 20, -108, to * 20, -84, to * 18, -70)
            ..quadraticBezierTo(to * 10, -46, 0, -34)
            ..quadraticBezierTo(to * 8, -74, 0, -109)
            ..close(),
          Paint()..color = _Dancer._mix(scarf, 0x240A18, .12),
        );
    } else {
      canvas
        ..drawOval(const Rect.fromLTRB(-13, -104, 13, -70), fillOf(0x4A2420))
        ..drawOval(
          const Rect.fromLTRB(-21, -118, 21, -86),
          Paint()..color = _Dancer._mix(scarf, 0x240A18, .4),
        )
        ..drawPath(
          Path()
            ..moveTo(0, -118)
            ..cubicTo(to * 28, -116, to * 28, -88, 0, -86)
            ..quadraticBezierTo(to * 8, -102, 0, -118)
            ..close(),
          Paint()..color = _Dancer._mix(scarf, 0xE08A45, .2),
        );
      for (final k in const [0.0, 9.0, 18.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(-19, -106 + k)
            ..quadraticBezierTo(0, -98 + k, 19, -112 + k),
          lineOf(0x4A2A34, 2),
        );
      }
    }
    canvas.restore();
  }
  drawBushes(canvas, random, 0x1A0815, 60, const Rect.fromLTRB(-760, 268, 760, 330), 26);
}

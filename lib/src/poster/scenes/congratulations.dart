import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Joy: women in sequined Kurdish dresses dance in a line, the leaders waving scarves.
void congratulations(Canvas canvas) {
  drawSky(canvas, 0xFBD267, 0xF9BE45, 0xF2914A);
  drawCloud(canvas, -330, -1000, 250, const Color(0x4DFFF3CC));
  drawCloud(canvas, 380, -830, 230, const Color(0x40FFF3CC));
  drawLand(canvas, 0xE8773F, const [
    (-760, -210), (-520, -290), (-280, -220), (-40, -280), (230, -216), (500, -300), //
    (760, -220),
  ]);
  drawLand(canvas, 0xCF5140, const [
    (-760, -130), (-460, -190), (-160, -136), (140, -178), (430, -130), (760, -190), //
  ]);
  drawLand(canvas, 0x8E2B4F, const [(-760, -44), (-300, -66), (200, -48), (760, -70)]);
  final random = Random(23);
  _meadow(canvas, random);
  // The far side of the ring, then the near line, hand in hand.
  const dresses = [_plum, _teal, _coral, _violet, _sky, _pink, _amber];
  for (var i = 0; i < 21; i++) {
    final at = Offset(-620.0 + i * 62, 12 + (i - 10) * (i - 10) * .16);
    _dancer(canvas, random, at, .56, dresses[(i * 3 + 1) % 7], _Arms.joined, i.isOdd, 1);
  }
  for (final (i, x) in const [-600.0, -515.0, -430.0, 430.0, 515.0, 600.0].indexed) {
    final at = Offset(x, 96 + (600 - x.abs()) * .12);
    _dancer(canvas, random, at, .8, dresses[(i * 2 + 3) % 7], _Arms.joined, i.isEven, 1);
  }
  const near = [_violet, _amber, _teal, _pink, _sky];
  for (var i = 0; i < near.length; i++) {
    final x = (i - 2) * 117.0;
    final arms = i == 0 ? _Arms.left : (i == 4 ? _Arms.right : _Arms.joined);
    final at = Offset(x, 184 - x.abs() * .05 - (i.isOdd ? 5 : 0));
    _dancer(canvas, random, at, 1.1, near[i], arms, i.isOdd, 2);
  }
  // Flowers close to us.
  for (var i = 0; i < 46; i++) {
    final x = sceneLeft + i * 33.5 + random.nextInt(18);
    final y = 226 + random.nextDouble() * 46;
    final tone = const [0xF9C846, 0xF7E3C0, 0xEE6A8C, 0xF08A3C][i % 4];
    canvas.drawLine(Offset(x, y), Offset(x - 2, y + 60), lineOf(0x3F1436, 3));
    for (var k = 0; k < 6; k++) {
      final a = k * pi / 3;
      canvas.drawCircle(Offset(x + cos(a) * 6.4, y + sin(a) * 5), 5, fillOf(tone));
    }
    canvas.drawCircle(Offset(x, y), 4, fillOf(0x6A2140));
  }
}

enum _Arms { left, right, joined }

/// A dress: skirt, its shade, its light, the waistcoat, then sash and scarf and their shade.
typedef _Dress = (int, int, int, int, int, int);

const _teal = (0x0F8C93, 0x0A6472, 0x3FBDB8, 0x5A1746, 0xE23D7C, 0xA8235C);
const _pink = (0xD92C74, 0x9C1A58, 0xF46C9E, 0x2B2A5E, 0x23A7AE, 0x14757F);
const _sky = (0x3D5CC0, 0x29408E, 0x7A97E8, 0x7A1E3C, 0xFFE9B8, 0xE0B868);
const _violet = (0x7B3FA8, 0x552878, 0xAB74D4, 0x16505E, 0xF4774B, 0xC04A34);
const _plum = (0xA3224E, 0x74153A, 0xD65478, 0x1F3E62, 0x8E62CF, 0x613F9C);
const _coral = (0xE9603C, 0xB43F2E, 0xFF9266, 0x4A1D52, 0x2FB3B0, 0x1A7C82);
const _amber = (0xE9A21E, 0xB26F14, 0xFFD467, 0x6B1D4F, 0x2F56B0, 0x203C80);
const _gold = 0xF6C445, _goldDark = 0xB9812A;

/// Someone dancing with her back to us, her feet at [at], a hand to each neighbour.
void _dancer(
  Canvas canvas,
  Random random,
  Offset at,
  double s,
  _Dress dress,
  _Arms arms,
  bool draped,
  int detail,
) {
  final (skirt, shade, light, vest, scarf, scarfShade) = dress;
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(s)
    ..drawOval(const Rect.fromLTRB(-70, -12, 88, 14), fillOf(0x4E1638));
  for (final x in const [-17.0, 19.0]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 0), width: 25, height: 13),
      fillOf(_goldDark),
    );
  }
  // The dress falls long and nearly straight to the ankles.
  Offset hem(double t) => Offset(-57 + 114 * t, -9 + 4 * sin(t * pi * 4 + at.dx));
  final whole = Path()
    ..moveTo(-28, -214)
    ..cubicTo(-46, -150, -50, -90, hem(0).dx, hem(0).dy);
  for (var i = 1; i <= 12; i++) {
    whole.lineTo(hem(i / 12).dx, hem(i / 12).dy);
  }
  whole
    ..cubicTo(50, -90, 46, -150, 28, -214)
    ..close();
  canvas
    ..drawPath(whole, fillOf(skirt))
    ..save()
    ..clipPath(whole);
  for (var i = 0; i < 4; i += 3 - detail) {
    final top = -20 + i * 14.0, foot = -48 + i * 31.0;
    canvas
      ..drawPath(
        Path()
          ..moveTo(top, -214)
          ..quadraticBezierTo(top * 1.6, -120, foot, 4)
          ..lineTo(foot + 13, 4)
          ..quadraticBezierTo(top * 1.6 + 5, -120, top, -214)
          ..close(),
        fillOf(shade),
      )
      ..drawPath(
        Path()
          ..moveTo(top + 5, -214)
          ..quadraticBezierTo(top * 1.6 + 11, -120, foot + 20, 4)
          ..lineTo(foot + 25, 4)
          ..quadraticBezierTo(top * 1.6 + 14, -120, top + 5, -214)
          ..close(),
        fillOf(light),
      );
  }
  if (detail > 1) {
    // Curling sprays sewn in gold thread, with sequins scattered along them.
    final thread = Path();
    for (final (x, y, turn, r) in const [
      (-20.0, -34.0, 1.0, 17.0),
      (22.0, -48.0, -1.0, 17.0),
      (-14.0, -92.0, -1.0, 14.0),
      (18.0, -116.0, 1.0, 13.0),
      (-12.0, -146.0, 1.0, 10.0),
    ]) {
      thread
        ..moveTo(x - turn * r, y + r * 1.4)
        ..cubicTo(
          x - turn * r * 1.7,
          y - r * .6,
          x + turn * r * .6,
          y - r * 1.8,
          x + turn * r,
          y - r * .3,
        )
        ..cubicTo(
          x + turn * r * 1.1,
          y + r * .7,
          x - turn * r * .1,
          y + r * .7,
          x + turn * r * .1,
          y - r * .1,
        );
      for (var k = 0; k < 5; k++) {
        final a = k * 1.1 + turn;
        canvas.drawCircle(
          Offset(x + cos(a) * r * 1.5, y + sin(a) * r * 1.5),
          2.3,
          fillOf(k.isEven ? 0xFFF6D8 : _gold),
        );
      }
    }
    canvas.drawPath(thread, lineOf(_gold, 2.8)..strokeCap = StrokeCap.round);
  }
  for (final tone in const [0xFFF6D8, _gold, 0xFFFFFF]) {
    canvas.drawPoints(PointMode.points, [
      for (var i = 0; i < (detail > 1 ? 12 : 3); i++)
        Offset(
          (random.nextDouble() - .5) * (70 + 30 * (i % 2)),
          -186 + 172 * random.nextDouble(),
        ),
    ], lineOf(tone, detail > 1 ? 3.8 : 6)..strokeCap = StrokeCap.round);
  }
  canvas.restore();
  final edge = Path()..moveTo(hem(0).dx, hem(0).dy - 4);
  for (var i = 1; i <= 12; i++) {
    edge.lineTo(hem(i / 12).dx, hem(i / 12).dy - 4);
  }
  canvas.drawPath(edge, lineOf(_gold, 4.4));

  // Arms: one in the air if she leads, the others down to the next hand.
  for (final side in const [-1.0, 1.0]) {
    final raised = (arms == _Arms.left && side < 0) || (arms == _Arms.right && side > 0);
    final hand = raised ? Offset(side * 78, -364) : Offset(side * 54, -222);
    final elbow = raised ? Offset(side * 72, -296) : Offset(side * 56, -262);
    final tone = side < 0 ? skirt : shade;
    // The long point of the sleeve swings from the wrist.
    canvas
      ..drawPath(
        raised
            ? (Path()
                ..moveTo(side * 62, -308)
                ..lineTo(hand.dx, hand.dy + 8)
                ..cubicTo(side * 98, -330, side * 92, -286, side * 110, -246)
                ..quadraticBezierTo(side * 74, -270, side * 62, -308)
                ..close())
            : (Path()
                ..moveTo(side * 44, -246)
                ..lineTo(side * 56, -226)
                ..quadraticBezierTo(side * 50, -200, side * 53, -172)
                ..quadraticBezierTo(side * 38, -204, side * 44, -246)
                ..close()),
        fillOf(side < 0 ? light : tone),
      )
      ..drawPath(
        Path()
          ..moveTo(side * 30, -272)
          ..quadraticBezierTo(elbow.dx, elbow.dy, hand.dx, hand.dy),
        lineOf(tone, 17)..strokeCap = StrokeCap.round,
      )
      ..drawCircle(hand + Offset(0, raised ? -9 : 5), 7.4, fillOf(0xD99468));
  }

  // The waistcoat with its gold braid.
  final back = Path()
    ..moveTo(-37, -278)
    ..quadraticBezierTo(0, -292, 37, -278)
    ..cubicTo(38, -250, 30, -236, 29, -218)
    ..lineTo(-29, -218)
    ..cubicTo(-30, -236, -38, -250, -37, -278)
    ..close();
  canvas
    ..drawPath(back, fillOf(vest))
    ..drawPath(
      polygon(const [(12, -287), (37, -278), (31, -240), (29, -218), (14, -218)]),
      Paint()..color = const Color(0x40000000),
    );
  for (final dx in const [-26.0, 26.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(dx * 1.1, -284)
        ..quadraticBezierTo(dx * .6, -250, dx * .9, -218),
      lineOf(_gold, 3),
    );
  }
  // A wide shawl wound round the waist, printed, over a row of coins.
  final sash = Path()
    ..moveTo(-31, -228)
    ..quadraticBezierTo(0, -221, 31, -228)
    ..lineTo(34, -190)
    ..quadraticBezierTo(0, -181, -34, -190)
    ..close();
  canvas
    ..drawPath(sash, fillOf(scarf))
    ..save()
    ..clipPath(sash);
  for (var i = 0; i < 4; i++) {
    canvas.drawPath(
      Path()
        ..moveTo(-36, -222 + i * 10)
        ..quadraticBezierTo(4, -208 + i * 10, 36, -224 + i * 10),
      lineOf(scarfShade, 3.4),
    );
  }
  if (detail > 1) {
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(-30 + (i * 23 % 62), -221 + (i * 17 % 33)),
        2,
        fillOf(i.isEven ? 0xFFF6D8 : _gold),
      );
    }
  }
  canvas.restore();
  for (var i = -4; detail > 1 && i <= 4; i++) {
    canvas
      ..drawCircle(Offset(i * 7.6, -183 - i * i * .4), 4, fillOf(_goldDark))
      ..drawCircle(Offset(i * 7.6 - .8, -184 - i * i * .4), 2.9, fillOf(0xFFE08A));
  }
  _head(canvas, dress, draped);

  // The leaders' scarves stream in over the line.
  if (arms != _Arms.joined) {
    final side = arms == _Arms.left ? -1.0 : 1.0;
    _scarf(
      canvas,
      [
        Offset(side * 78, -378),
        Offset(side * 44, -492),
        Offset(side * -8, -392),
        Offset(side * -88, -464),
      ],
      62,
      scarf,
      scarfShade,
    );
  }
  canvas.restore();
}

/// The head from behind: a draped scarf edged with coins, or a tasselled one over plaits.
void _head(Canvas canvas, _Dress dress, bool draped) {
  final (_, _, _, vest, scarf, scarfShade) = dress;
  canvas.drawRect(const Rect.fromLTRB(-9, -298, 9, -276), fillOf(0xC9835A));
  if (draped) {
    final cloth = Path()
      ..moveTo(-24, -312)
      ..cubicTo(-26, -346, 26, -346, 24, -312)
      ..cubicTo(26, -290, 32, -276, 26, -240)
      ..quadraticBezierTo(8, -248, -4, -232)
      ..quadraticBezierTo(-14, -246, -27, -244)
      ..cubicTo(-32, -276, -26, -290, -24, -312)
      ..close();
    canvas
      ..drawPath(cloth, fillOf(scarf))
      ..drawPath(
        Path()
          ..moveTo(8, -336)
          ..cubicTo(14, -300, 6, -272, 10, -246)
          ..quadraticBezierTo(18, -244, 26, -240)
          ..cubicTo(32, -276, 26, -290, 24, -312)
          ..quadraticBezierTo(22, -332, 8, -336)
          ..close(),
        fillOf(scarfShade),
      );
    for (final (x, y) in const [
      (-25.0, -245.0), (-15.0, -243.0), (-5.0, -234.0), (6.0, -240.0), (16.0, -243.0), //
      (25.0, -241.0), (-8.0, -318.0), (-14.0, -298.0), (-10.0, -276.0), (-20.0, -262.0),
    ]) {
      canvas.drawCircle(Offset(x, y), 2.7, fillOf(_gold));
    }
    return;
  }
  for (final side in const [-1.0, 1.0]) {
    for (var i = 0; i < 6; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * (13 - i * .5), -290 + i * 10.0),
          width: 12 - i * .5,
          height: 13,
        ),
        fillOf(i.isEven ? 0x3A1B1E : 0x55292A),
      );
    }
  }
  final head = Path()
    ..moveTo(-24, -308)
    ..cubicTo(-28, -346, 28, -346, 24, -308)
    ..quadraticBezierTo(16, -290, 0, -286)
    ..quadraticBezierTo(-16, -290, -24, -308)
    ..close();
  canvas
    ..drawPath(head, fillOf(vest))
    ..drawPath(
      Path()
        ..moveTo(8, -336)
        ..quadraticBezierTo(16, -310, 8, -288)
        ..quadraticBezierTo(20, -294, 24, -308)
        ..quadraticBezierTo(25, -330, 8, -336)
        ..close(),
      Paint()..color = const Color(0x3D000000),
    );
  for (var row = 0; row < 2; row++) {
    for (var i = -3; i <= 3; i++) {
      final x = i * (row == 0 ? 6.0 : 7.0);
      final y = (row == 0 ? -326.0 : -309.0) + i * i * (row == 0 ? .6 : -.2);
      canvas
        ..drawLine(Offset(x, y), Offset(x, y + 8), lineOf(scarf, 3.4))
        ..drawCircle(Offset(x, y), 2.4, fillOf(_gold));
    }
  }
}

/// A thin scarf along a curve, rippling, with sequins and a fringe at its loose end.
void _scarf(Canvas canvas, List<Offset> curve, double width, int color, int shade) {
  final [a, b, c, d] = curve;
  Offset along(double t) {
    final u = 1 - t;
    return a * (u * u * u) + b * (3 * u * u * t) + c * (3 * u * t * t) + d * (t * t * t);
  }

  const steps = 40;
  final base = Color(0xFF000000 | color);
  final light = Color.lerp(base, const Color(0xFFFFFFFF), .3)!;
  final dark = Color(0xFF000000 | shade);
  (Offset, Offset) cut(double i) {
    final t = i / steps;
    final way = along(min(1, t + .02)) - along(max(0, t - .02));
    final normal = Offset(-way.dy, way.dx) / way.distance;
    // Gathered in the hand, wide where it flies free.
    final open = min(1.0, t * 2.4);
    final w = width * (.14 + .86 * open);
    final ripple = sin(t * 19) * 7 * open;
    return (
      along(t) + normal * (w / 2 + ripple),
      along(t) - normal * (w / 2 - ripple * .6),
    );
  }

  for (var i = 0; i < steps; i++) {
    final (p, q) = cut(i.toDouble());
    final (r, s) = cut(min(steps.toDouble(), i + 1.2));
    final fold = sin(i / steps * 19 + .9);
    canvas.drawPath(
      Path()
        ..moveTo(p.dx, p.dy)
        ..lineTo(r.dx, r.dy)
        ..lineTo(s.dx, s.dy)
        ..lineTo(q.dx, q.dy)
        ..close(),
      Paint()..color = fold > .45 ? light : (fold < -.4 ? dark : base),
    );
    if (i.isOdd) {
      canvas
        ..drawCircle(Offset.lerp(p, q, .14)!, 2.6, fillOf(_gold))
        ..drawCircle(Offset.lerp(p, q, .86)!, 2.6, fillOf(_gold));
      if (i % 4 == 1) canvas.drawCircle(Offset.lerp(p, q, .5)!, 2.8, fillOf(0xFFF6D8));
    }
  }
  {
    final (p, q) = cut(steps.toDouble());
    final way = (d - c) / (d - c).distance * 22;
    for (var i = 0; i <= 6; i++) {
      final from = Offset.lerp(p, q, i / 6)!;
      canvas
        ..drawLine(from, from + way + const Offset(0, 5), lineOf(_gold, 3))
        ..drawCircle(from + way + const Offset(0, 6), 3, fillOf(_goldDark));
    }
  }
}

void _meadow(Canvas canvas, Random random) {
  drawLand(canvas, 0x6A2145, const [(-760, 40), (-260, 24), (260, 38), (760, 20)]);
  drawLand(canvas, 0x5A1A3E, const [(-760, 130), (-200, 108), (300, 128), (760, 104)]);
  drawLand(canvas, 0x47142F, const [(-760, 214), (-240, 196), (240, 212), (760, 194)]);
  for (var i = 0; i < 260; i++) {
    final x = sceneLeft + random.nextDouble() * sceneWidth;
    final y = 20 + random.nextDouble() * 250;
    final h = 10 + y * .09;
    if (i % 4 == 0) {
      canvas.drawCircle(
        Offset(x, y),
        2 + y * .012,
        fillOf(const [0xF9C846, 0xEE6A8C, 0xF7E3C0][i % 3]),
      );
    } else {
      canvas.drawLine(
        Offset(x, y),
        Offset(x + random.nextInt(9) - 4, y - h),
        lineOf(i.isEven ? 0x7E2B50 : 0x3F1436, 2.6),
      );
    }
  }
}

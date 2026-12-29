import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// A daf from the side its rings hang on, and a tembur, against a blue-washed wall.
void daf(Canvas canvas) {
  final random = Random(19);
  _wall(canvas, random);
  _rug(canvas);
  // Shadows fall to the right on the wall.
  canvas
    ..drawOval(const Rect.fromLTRB(-430, -190, -90, 160), fillOf(0x123B4C))
    ..drawOval(const Rect.fromLTRB(-280, -254, 164, 182), fillOf(0x123B4C))
    ..save()
    ..translate(262, 160)
    ..rotate(.23)
    ..drawPath(_body(1.06), fillOf(0x123B4C))
    ..drawRect(const Rect.fromLTRB(-13, -610, 15, -200), fillOf(0x123B4C))
    ..restore();
  _front(canvas, const Offset(-296, -4), 166);
  _open(canvas, const Offset(-92, -42), 212);
  canvas
    ..save()
    ..translate(214, 176)
    ..rotate(.175);
  _tembur(canvas);
  canvas.restore();
}

void _wall(Canvas canvas, Random random) {
  canvas.drawRect(
    const Rect.fromLTRB(sceneLeft, -2400, sceneRight, 200),
    fillOf(0x1F6078),
  );
  // Lime wash, brushed on in every direction.
  for (var i = 0; i < 150; i++) {
    final at = Offset(
      sceneLeft + random.nextDouble() * sceneWidth,
      -1240 + random.nextDouble() * 1300,
    );
    final w = 90 + random.nextDouble() * 170, h = 14 + random.nextDouble() * 24;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate((random.nextDouble() - .5) * 1.3)
      ..drawPath(
        Path()
          ..moveTo(-w / 2, 0)
          ..quadraticBezierTo(0, -h, w / 2, -h * .2)
          ..quadraticBezierTo(0, h * .5, -w / 2, 0)
          ..close(),
        fillOf(const [0x23667F, 0x1C5A71, 0x216379][i % 3]),
      )
      ..restore();
  }
  // One patch of evening light, with the shadow of a branch outside the window.
  final light = polygon(const [(-352, -386), (96, -424), (168, -60), (-286, -20)]);
  canvas
    ..drawPath(light, fillOf(0x2C7088))
    ..save()
    ..clipPath(light)
    ..drawPath(
      Path()
        ..moveTo(-370, -250)
        ..quadraticBezierTo(-160, -330, 150, -372),
      lineOf(0x22657C, 9),
    );
  for (var i = 0; i < 17; i++) {
    final x = -340.0 + i * 28;
    canvas
      ..save()
      ..translate(x, -262 - (x + 370) * .23 + (x + 370) * (x + 370) * .00004)
      ..rotate(i.isEven ? .7 : -1.3)
      ..drawPath(
        Path()
          ..quadraticBezierTo(28, -19, 66, 0)
          ..quadraticBezierTo(28, 19, 0, 0),
        fillOf(0x22657C),
      )
      ..restore();
  }
  canvas.restore();
  _peppers(canvas, const Offset(530, -420), 300);
  _peppers(canvas, const Offset(-545, -380), 220);
  for (final (x, y) in const [(-420.0, -480.0), (430.0, -640.0)]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..lineTo(x + 12, y + 30)
        ..lineTo(x + 4, y + 52)
        ..lineTo(x + 26, y + 90)
        ..lineTo(x + 18, y + 128),
      lineOf(0x164C60, 3),
    );
  }
}

/// Red peppers threaded on a string and hung on a peg to dry.
void _peppers(Canvas canvas, Offset at, double length) {
  canvas
    ..drawPath(
      Path()
        ..moveTo(at.dx + 22, at.dy + 14)
        ..lineTo(at.dx + 74, at.dy + 60)
        ..lineTo(at.dx + 62, at.dy + length + 30)
        ..lineTo(at.dx + 4, at.dy + length + 20)
        ..close(),
      fillOf(0x174E63),
    )
    ..drawLine(at, at + Offset(0, length), lineOf(0xE9C98F, 3))
    ..drawRect(Rect.fromCenter(center: at, width: 14, height: 22), fillOf(0x5A2A18));
  for (var y = 30.0, i = 0; y < length; y += 15, i++) {
    final side = i.isEven ? 1.0 : -1.0;
    canvas
      ..save()
      ..translate(at.dx, at.dy + y)
      ..scale(side, 1)
      ..rotate(.15 * (i % 3))
      ..drawPath(
        Path()
          ..moveTo(0, -5)
          ..cubicTo(26, -12, 38, 12, 44, 42)
          ..cubicTo(26, 30, 8, 26, 0, 9)
          ..close(),
        fillOf(i % 3 == 0 ? 0xB3261F : 0xD23A26),
      )
      ..drawPath(
        Path()
          ..moveTo(6, -2)
          ..cubicTo(22, -4, 30, 10, 36, 28)
          ..quadraticBezierTo(20, 8, 6, 4)
          ..close(),
        fillOf(0xEE6A42),
      )
      ..drawLine(const Offset(-6, -6), const Offset(3, 1), lineOf(0x5F7A3A, 5))
      ..restore();
  }
}

/// The rug on the floor: a striped Kurdish jajim with rows of small signs.
void _rug(Canvas canvas) {
  drawGround(canvas, 0x3B2320, 96);
  canvas.drawRect(const Rect.fromLTRB(sceneLeft, 96, sceneRight, 104), fillOf(0x123B4C));
  const stripes = [
    (104.0, 118.0, 0x7A2B22, 0),
    (118.0, 124.0, 0xE9C98F, 0),
    (124.0, 146.0, 0xC65A2C, 1), //
    (146.0, 151.0, 0x2A1B2A, 0), (151.0, 159.0, 0xE3A33C, 0), (159.0, 188.0, 0x25344F, 2),
    (188.0, 196.0, 0xE3A33C, 0), (196.0, 202.0, 0x2A1B2A, 0), (202.0, 236.0, 0xA63A28, 3),
    (236.0, 243.0, 0xE9C98F, 0), (243.0, 282.0, 0xC65A2C, 1), (282.0, 900.0, 0x25344F, 0),
  ];
  for (final (top, bottom, tone, sign) in stripes) {
    final h = bottom - top;
    canvas.drawRect(Rect.fromLTRB(sceneLeft, top, sceneRight, bottom), fillOf(tone));
    if (sign == 0) continue;
    final middle = (top + bottom) / 2, step = h * 1.5;
    for (var i = -(760 ~/ step); i <= 760 ~/ step; i++) {
      final x = i * step;
      if (sign == 1) {
        // A stepped diamond.
        for (var k = -2; k <= 2; k++) {
          final half = (3 - k.abs()) * h * .13;
          canvas.drawRect(
            Rect.fromLTRB(
              x - half,
              middle + (k - .5) * h * .15,
              x + half,
              middle + (k + .55) * h * .15,
            ),
            fillOf(i.isEven ? 0xF1DDB2 : 0x25344F),
          );
        }
      } else if (sign == 2) {
        // Running water.
        canvas.drawPath(
          Path()
            ..moveTo(x - step / 2, bottom - h * .2)
            ..lineTo(x, top + h * .2)
            ..lineTo(x + step / 2, bottom - h * .2),
          lineOf(0xF1DDB2, h * .14),
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x, bottom - h * .26),
            width: h * .2,
            height: h * .2,
          ),
          fillOf(0xE3A33C),
        );
      } else {
        // Combs, turned up and down.
        final up = i.isEven ? 1 : -1;
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x, middle + up * h * .22),
            width: h * .9,
            height: h * .14,
          ),
          fillOf(0xE9C98F),
        );
        for (var k = -2; k <= 2; k++) {
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(x + k * h * .2, middle - up * h * .05),
              width: h * .1,
              height: h * .5,
            ),
            fillOf(0xE9C98F),
          );
        }
      }
    }
  }
  // Threads across the weave, and the shade the instruments stand in.
  for (var y = 107.0; y < 300; y += 5) {
    canvas.drawLine(
      Offset(sceneLeft, y),
      Offset(sceneRight, y),
      Paint()
        ..color = const Color(0x1F140808)
        ..strokeWidth = 1.6,
    );
  }
  final shade = Paint()..color = const Color(0x66140A12);
  canvas
    ..drawOval(const Rect.fromLTRB(-390, 132, -120, 172), shade)
    ..drawOval(const Rect.fromLTRB(-230, 146, 130, 198), shade)
    ..drawOval(const Rect.fromLTRB(140, 156, 350, 196), shade);
}

/// The smaller drum behind, its skin to us, tacked round the rim.
void _front(Canvas canvas, Offset at, double r) {
  Rect circle(double d, [Offset by = Offset.zero]) =>
      Rect.fromCircle(center: at + by, radius: d);
  canvas
    ..drawOval(circle(r, const Offset(7, 4)), fillOf(0x5E2F1C))
    ..drawOval(circle(r), fillOf(0xB8733C))
    ..drawOval(circle(r - 7), fillOf(0xE7D2A6))
    ..save()
    ..clipPath(Path()..addOval(circle(r - 7)))
    ..drawOval(circle(r, const Offset(-22, -20)), fillOf(0xF3E3BE))
    ..drawOval(circle(r * .5, const Offset(6, 18)), fillOf(0xE9D3A4))
    ..drawOval(circle(r * .3, const Offset(10, 26)), fillOf(0xDDBF8A));
  // Veins in the hide.
  for (var i = 0; i < 7; i++) {
    final a = i * .9;
    canvas.drawPath(
      Path()
        ..moveTo(at.dx + cos(a) * r, at.dy + sin(a) * r)
        ..quadraticBezierTo(
          at.dx + cos(a + .5) * r * .7,
          at.dy + sin(a + .5) * r * .7,
          at.dx + cos(a + .2) * r * .34,
          at.dy + sin(a + .2) * r * .34,
        ),
      lineOf(0xE8D3A5, 2.4),
    );
  }
  canvas.restore();
  for (var i = 0; i < 40; i++) {
    final a = i * 2 * pi / 40;
    canvas.drawCircle(
      at + Offset(cos(a), sin(a)) * (r - 3.4),
      2.8,
      fillOf(i > 20 && i < 34 ? 0xF9E3A8 : 0x7A4522),
    );
  }
}

/// The daf from inside: the deep frame, the back of the skin, and the rings.
void _open(Canvas canvas, Offset at, double r) {
  Rect circle(double d, [Offset by = Offset.zero]) =>
      Rect.fromCircle(center: at + by, radius: d);
  const deep = Offset(9, 7);
  final hole = Path()..addOval(circle(r - 11));
  canvas
    ..drawOval(circle(r), fillOf(0xD08A48))
    ..drawArc(circle(r - 3), pi * .95, pi * .72, false, lineOf(0xF3BE7A, 6))
    ..drawArc(circle(r - 3), -pi * .1, pi * .62, false, lineOf(0x9A5A2C, 6))
    ..save()
    ..clipPath(hole)
    ..drawOval(circle(r), fillOf(0x7A4022));
  // Grain running round the inner face of the frame.
  for (var i = 0; i < 4; i++) {
    canvas.drawOval(
      circle(r - 14 - i * 8, deep * (i / 5)),
      lineOf(i.isEven ? 0x96542C : 0x633018, 3),
    );
  }
  canvas
    ..drawOval(circle(r - 44, deep), fillOf(0x4A2414))
    ..drawOval(circle(r - 48, deep), fillOf(0xDDBB82))
    ..save()
    ..clipPath(Path()..addOval(circle(r - 48, deep)))
    // Light comes through the hide, palest where it is thin.
    ..drawOval(circle(r - 50, const Offset(-26, -30)), fillOf(0xE9CD98))
    ..drawOval(circle(r * .52, const Offset(-24, -34)), fillOf(0xF3DDB0))
    ..drawPath(
      Path()
        ..moveTo(at.dx + 40, at.dy + 190)
        ..quadraticBezierTo(at.dx + 60, at.dy + 60, at.dx + 180, at.dy - 20)
        ..lineTo(at.dx + 220, at.dy + 190)
        ..close(),
      fillOf(0xCFA66C),
    );
  for (var i = 0; i < 9; i++) {
    final a = i * .74 + .3;
    canvas.drawPath(
      Path()
        ..moveTo(at.dx + cos(a) * r, at.dy + sin(a) * r)
        ..quadraticBezierTo(
          at.dx + cos(a + .45) * r * .66,
          at.dy + sin(a + .45) * r * .66,
          at.dx + cos(a + .1) * r * .36,
          at.dy + sin(a + .1) * r * .36,
        ),
      lineOf(0xE0C28C, 2.4),
    );
  }
  canvas.restore();
  // Rings in pairs, hung from staples and pulled straight down by their weight.
  for (var i = 0; i < 46; i++) {
    final a = i * 2 * pi / 46;
    final staple = at + deep * .4 + Offset(cos(a), sin(a)) * (r - 26);
    final low = sin(a) > .55;
    final first = staple + Offset(0, low ? -6 : 8);
    final second = first + Offset(i.isEven ? 5 : -4, low ? -7 : 14);
    for (final (c, tone) in [(second, 0xB9862F), (first, 0xF0C865)]) {
      canvas
        ..drawCircle(c + const Offset(2, 3), 9.5, lineOf(0x4A2414, 2.6))
        ..drawCircle(c, 9.5, lineOf(tone, 3.4))
        ..drawArc(
          Rect.fromCircle(center: c, radius: 9.5),
          pi,
          pi * .5,
          false,
          lineOf(0xFFF0C4, 3),
        );
    }
    canvas.drawCircle(staple, 3, fillOf(0x3A1A0E));
  }
  canvas.restore();
}

/// The long half-pear of the tembur's body, its foot at (0, 0).
Path _body(double s) => Path()
  ..moveTo(-34 * s, 0)
  ..cubicTo(-78 * s, -20 * s, -76 * s, -110 * s, -44 * s, -168 * s)
  ..cubicTo(-28 * s, -200 * s, -16 * s, -214 * s, -13 * s, -246 * s)
  ..lineTo(13 * s, -246 * s)
  ..cubicTo(16 * s, -214 * s, 28 * s, -200 * s, 44 * s, -168 * s)
  ..cubicTo(76 * s, -110 * s, 78 * s, -20 * s, 34 * s, 0)
  ..quadraticBezierTo(0, 8 * s, -34 * s, 0)
  ..close();

void _tembur(Canvas canvas) {
  final body = _body(1);
  // Neck and head first: the soundboard laps over the heel of the neck.
  canvas
    ..drawRect(const Rect.fromLTRB(-13, -606, 13, -230), fillOf(0x5A2A18))
    ..drawRect(const Rect.fromLTRB(-13, -606, -3, -230), fillOf(0x8A4826))
    ..drawRect(const Rect.fromLTRB(6, -606, 13, -230), fillOf(0x3A180F))
    ..drawPath(
      polygon(const [(-13, -604), (-9, -622), (9, -622), (13, -604)]),
      fillOf(0xF1DDB2),
    );
  for (final (y, side) in const [(-590.0, 1.0), (-572.0, -1.0), (-552.0, 1.0)]) {
    canvas
      ..drawLine(Offset(0, y), Offset(side * 32, y), lineOf(0x3A180F, 7))
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(side * 38, y), width: 15, height: 24),
          const Radius.circular(6),
        ),
        fillOf(0x8A4826),
      )
      ..drawRect(
        Rect.fromCenter(center: Offset(side * 35, y), width: 4, height: 18),
        fillOf(0xC98048),
      );
  }
  canvas
    ..drawPath(body, fillOf(0x7A3A1E))
    ..save()
    ..clipPath(body)
    ..drawPath(
      Path()
        ..moveTo(20, 10)
        ..cubicTo(60, -30, 58, -110, 30, -168)
        ..lineTo(90, -168)
        ..lineTo(90, 10)
        ..close(),
      fillOf(0x4E2212),
    )
    ..restore()
    ..save()
    ..translate(0, -8)
    ..scale(.86, .95);
  // The mulberry soundboard, its grain, and the small holes burnt through it.
  canvas
    ..drawPath(body, fillOf(0xD99B55))
    ..clipPath(body)
    ..drawPath(
      Path()
        ..moveTo(-90, 10)
        ..lineTo(-90, -260)
        ..lineTo(-4, -260)
        ..cubicTo(-20, -160, -24, -80, -14, 10)
        ..close(),
      fillOf(0xEBB76E),
    );
  for (var i = -8; i <= 8; i++) {
    canvas.drawPath(
      Path()
        ..moveTo(i * 9.0, 10)
        ..quadraticBezierTo(i * 9.4, -110, i * 3.0, -250),
      lineOf(i.isEven ? 0xC68744 : 0xCF914B, 1.8),
    );
  }
  for (final (x, y) in const [
    (0.0, -118.0), (-13.0, -106.0), (13.0, -106.0), (-13.0, -130.0), (13.0, -130.0), //
    (-38.0, -76.0), (38.0, -76.0), (-24.0, -160.0), (24.0, -160.0),
  ]) {
    canvas.drawCircle(Offset(x, y), 3.4, fillOf(0x3A180F));
  }
  canvas
    ..restore()
    ..drawRect(const Rect.fromLTRB(-26, -52, 26, -44), fillOf(0x3A180F))
    ..drawRect(const Rect.fromLTRB(-26, -54, 26, -50), fillOf(0x8A4826));
  // Gut frets tied round the neck, closer together towards the body.
  var y = -528.0, gap = 27.0;
  for (var i = 0; i < 14; i++) {
    canvas
      ..drawRect(Rect.fromLTRB(-15, y, 15, y + 4), fillOf(0xF1DDB2))
      ..drawRect(Rect.fromLTRB(4, y, 15, y + 4), fillOf(0xB99A6A));
    y += gap;
    gap *= .955;
  }
  // Three strings.
  for (final x in const [-6.0, 0.0, 6.0]) {
    canvas.drawLine(Offset(x * .8, -596), Offset(x * 1.6, -4), lineOf(0xFFF3D2, 1.8));
  }
  canvas
    ..drawRect(const Rect.fromLTRB(-13, -540, 13, -534), fillOf(0xF1DDB2))
    ..drawRect(const Rect.fromLTRB(-14, -8, 14, 3), fillOf(0x3A180F));
  // A tassel tied under the pegs.
  canvas.drawPath(
    Path()
      ..moveTo(-13, -540)
      ..quadraticBezierTo(-34, -520, -28, -484),
    lineOf(0xE3A33C, 3.4),
  );
  for (var i = -3; i <= 3; i++) {
    canvas.drawLine(
      const Offset(-28, -486),
      Offset(-28 + i * 3.4, -440),
      lineOf(i.isEven ? 0xC65A2C : 0xE8803C, 4),
    );
  }
  canvas.drawCircle(const Offset(-28, -484), 7, fillOf(0xE3A33C));
}

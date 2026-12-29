import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Morning tea in a waisted glass, with sugar, bread and a brass samovar behind.
void tea(Canvas canvas) {
  final random = Random(6);
  _wall(canvas);
  _cloth(canvas);
  _samovar(canvas, const Offset(150, 24));
  _bread(canvas, random, const Offset(-292, 22));
  _glass(canvas, const Offset(-150, 132), 1);
  _sugar(canvas, const Offset(214, 122));
  _glass(canvas, const Offset(500, 96), .84);
}

/// A pistachio wall with a painted sprig, and light from a window across it.
void _wall(Canvas canvas) {
  canvas.drawRect(const Rect.fromLTRB(sceneLeft, -2400, sceneRight, 0), fillOf(0xC9DEC6));
  canvas.drawPath(
    polygon(const [(-760, -900), (120, -1300), (760, -1300), (760, -700), (-760, 40)]),
    fillOf(0xD8E9D2),
  );
  for (var row = 0; row < 11; row++) {
    for (var i = -5; i <= 5; i++) {
      final x = i * 150.0 + (row.isOdd ? 75 : 0), y = -1200 + row * 118.0;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(row.isOdd ? .3 : -.3)
        ..drawPath(
          Path()
            ..moveTo(0, 34)
            ..quadraticBezierTo(-6, 0, 0, -20),
          lineOf(0xC1D8BD, 3),
        );
      for (final (dx, dy, turn) in const [
        (-11.0, 14.0, -.9),
        (11.0, 6.0, .9),
        (-10.0, -5.0, -.8),
        (0.0, -28.0, 0.0),
      ]) {
        canvas
          ..save()
          ..translate(dx, dy)
          ..rotate(turn)
          ..drawOval(const Rect.fromLTRB(-5, -11, 5, 11), fillOf(0xC1D8BD))
          ..restore();
      }
      canvas.restore();
    }
  }
}

/// The table under its cloth, printed all over with small flowers.
void _cloth(Canvas canvas) {
  drawGround(canvas, 0xBF3A32, -36);
  canvas
    ..drawRect(const Rect.fromLTRB(sceneLeft, -36, sceneRight, -29), fillOf(0xE46A52))
    ..drawPath(
      polygon(const [(-760, 40), (300, -36), (760, -36), (760, 30), (-760, 210)]),
      fillOf(0xCB463A),
    );
  // Rows open out as they come nearer.
  for (var row = 0; row < 8; row++) {
    final y = -14.0 + row * 26 + row * row * 3.4;
    final step = 66.0 + row * 9, s = .5 + row * .1;
    for (var i = -12; i <= 12; i++) {
      final x = (i + (row.isOdd ? .5 : 0)) * step;
      if (x.abs() > 790) continue;
      canvas
        ..save()
        ..translate(x, y)
        ..scale(s, s * .62)
        ..drawOval(const Rect.fromLTRB(12, -4, 40, 9), fillOf(0x2F6D5C))
        ..drawOval(const Rect.fromLTRB(-40, -4, -12, 9), fillOf(0x2F6D5C));
      for (var k = 0; k < 5; k++) {
        canvas
          ..drawOval(
            const Rect.fromLTRB(-9, -24, 9, -3),
            fillOf(k.isEven ? 0xFBEBD2 : 0xF0CFAF),
          )
          ..rotate(2 * pi / 5);
      }
      canvas
        ..drawCircle(Offset.zero, 7, fillOf(0xE9A83A))
        ..restore();
    }
  }
  for (final (x, bend) in const [(-430.0, -60.0), (60.0, 10.0), (420.0, 70.0)]) {
    canvas.drawPath(
      Path()
        ..moveTo(x * .8, -30)
        ..quadraticBezierTo(x + bend * .3, 80, x + bend, 900)
        ..lineTo(x + bend + 26, 900)
        ..quadraticBezierTo(x + bend * .3 + 12, 80, x * .8, -30)
        ..close(),
      Paint()..color = const Color(0x2E3A0610),
    );
  }
}

void _samovar(Canvas canvas, Offset at) {
  const brass = 0xD49C3B,
      light = 0xF3CF78,
      glint = 0xFFF3CC,
      shade = 0x9E6726,
      deep = 0x693F1C;
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..drawOval(const Rect.fromLTRB(-130, -18, 230, 34), fillOf(0x7E1F22));

  // Draws a part in brass: body tone, lit left side, shaded right side.
  void part(Path path, double half) {
    canvas
      ..drawPath(path, fillOf(brass))
      ..save()
      ..clipPath(path)
      ..drawRect(Rect.fromLTRB(-half * .78, -500, -half * .34, 60), fillOf(light))
      ..drawRect(Rect.fromLTRB(-half * .64, -500, -half * .52, 60), fillOf(glint))
      ..drawRect(Rect.fromLTRB(half * .34, -500, half * 1.2, 60), fillOf(shade))
      ..drawRect(Rect.fromLTRB(half * .74, -500, half * 1.2, 60), fillOf(deep))
      ..restore();
  }

  Path turned(List<(double, double)> profile) {
    // A turned shape from (half width, height) pairs, smooth between them.
    final path = Path()..moveTo(-profile.first.$1, profile.first.$2);
    for (var i = 1; i < profile.length; i++) {
      final (w0, y0) = profile[i - 1];
      final (w1, y1) = profile[i];
      path.cubicTo(-w0, (y0 + y1) / 2, -w1, (y0 + y1) / 2, -w1, y1);
    }
    path.lineTo(profile.last.$1, profile.last.$2);
    for (var i = profile.length - 1; i > 0; i--) {
      final (w0, y0) = profile[i];
      final (w1, y1) = profile[i - 1];
      path.cubicTo(w0, (y0 + y1) / 2, w1, (y0 + y1) / 2, w1, y1);
    }
    return path..close();
  }

  // Feet, plinth and stem.
  for (final x in const [-62.0, 62.0]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 2), width: 34, height: 18),
      fillOf(shade),
    );
  }
  part(Path()..addRect(const Rect.fromLTRB(-78, -22, 78, -2)), 78);
  part(turned(const [(70, -22), (38, -40), (34, -56), (62, -70)]), 56);
  // Handles.
  for (final side in const [-1.0, 1.0]) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(side * 92, -226)
          ..cubicTo(side * 150, -250, side * 158, -170, side * 90, -168),
        lineOf(side < 0 ? brass : shade, 11),
      )
      ..drawLine(
        Offset(side * 137, -222),
        Offset(side * 136, -186),
        lineOf(0x3C1E16, 19)..strokeCap = StrokeCap.round,
      );
  }
  // The urn, fluted below, with a band of beading round it.
  final urn = turned(const [(48, -66), (84, -112), (104, -176), (106, -232), (72, -262)]);
  part(urn, 106);
  canvas
    ..save()
    ..clipPath(urn);
  for (var i = -7; i <= 7; i++) {
    final x = sin(i * pi / 16) * 108;
    canvas.drawPath(
      Path()
        ..moveTo(x * .46, -66)
        ..quadraticBezierTo(x * .86, -110, x * .98, -168),
      lineOf(i < 1 ? shade : deep, 3.4),
    );
  }
  canvas
    ..drawRect(const Rect.fromLTRB(-120, -178, 120, -166), fillOf(shade))
    ..drawRect(const Rect.fromLTRB(-120, -240, 120, -234), fillOf(shade));
  for (var i = -8; i <= 8; i++) {
    final x = sin(i * pi / 17) * 106;
    canvas
      ..drawCircle(Offset(x, -172), 4, fillOf(i < 3 ? light : brass))
      ..drawPath(
        polygon([
          (x, -224),
          (x + 5 * cos(i * pi / 18), -211),
          (x, -198),
          (x - 5 * cos(i * pi / 18), -211),
        ]),
        fillOf(i < 3 ? deep : 0x4A2A14),
      );
  }
  canvas.restore();
  // The tap with its key.
  canvas
    ..drawOval(const Rect.fromLTRB(-30, -146, 14, -100), fillOf(0x4A2A14))
    ..drawCircle(const Offset(-8, -122), 17, fillOf(shade))
    ..drawCircle(const Offset(-10, -124), 13, fillOf(light))
    ..drawPath(
      Path()
        ..moveTo(-20, -126)
        ..lineTo(2, -126)
        ..lineTo(0, -92)
        ..quadraticBezierTo(0, -82, -9, -82)
        ..quadraticBezierTo(-18, -82, -18, -92)
        ..close(),
      fillOf(brass),
    )
    ..drawOval(const Rect.fromLTRB(-16, -90, -2, -81), fillOf(deep))
    ..drawLine(const Offset(-9, -126), const Offset(-9, -146), lineOf(shade, 6))
    ..drawOval(const Rect.fromLTRB(-37, -163, 19, -140), fillOf(0x4A2A14))
    ..drawOval(const Rect.fromLTRB(-34, -160, 16, -143), fillOf(light));
  // Collar and the crown that holds the teapot.
  part(turned(const [(72, -260), (58, -272), (54, -286)]), 66);
  part(Path()..addRect(const Rect.fromLTRB(-68, -296, 68, -284)), 68);
  for (var i = -4; i <= 4; i++) {
    canvas.drawPath(archway(i * 13.6, -286, 7, 9), fillOf(deep));
  }
  _teapot(canvas);
  canvas.restore();
}

/// The china teapot that keeps warm on top.
void _teapot(Canvas canvas) {
  canvas
    ..save()
    ..translate(0, -296);
  final body = Path()
    ..moveTo(-34, 0)
    ..cubicTo(-74, -10, -76, -66, -30, -76)
    ..lineTo(30, -76)
    ..cubicTo(76, -66, 74, -10, 34, 0)
    ..close();
  final spout = Path()
    ..moveTo(-54, -20)
    ..cubicTo(-92, -26, -78, -64, -108, -76)
    ..lineTo(-96, -86)
    ..cubicTo(-66, -76, -74, -54, -52, -54)
    ..close();
  canvas
    ..drawPath(
      Path()
        ..moveTo(56, -60)
        ..cubicTo(108, -80, 112, -12, 56, -18),
      lineOf(0xC9BDB2, 10),
    )
    ..drawPath(spout, fillOf(0xF6EFE2))
    ..drawPath(body, fillOf(0xFBF6EA))
    ..save()
    ..clipPath(body)
    ..drawPath(
      Path()
        ..moveTo(26, -80)
        ..cubicTo(58, -56, 52, -20, 16, 4)
        ..lineTo(90, 4)
        ..lineTo(90, -80)
        ..close(),
      fillOf(0xDCD0C2),
    )
    ..drawRect(const Rect.fromLTRB(-90, -12, 90, -6), fillOf(0xD49C3B))
    ..drawRect(const Rect.fromLTRB(-90, -70, 90, -66), fillOf(0xD49C3B))
    ..restore();
  // A painted rose.
  for (final (x, y, s) in const [
    (-10.0, -40.0, 1.0),
    (28.0, -34.0, .6),
    (-44.0, -34.0, .55),
  ]) {
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(x - 15 * s, y + 8 * s),
          width: 18 * s,
          height: 9 * s,
        ),
        fillOf(0x3F7E5B),
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(x + 15 * s, y + 7 * s),
          width: 18 * s,
          height: 9 * s,
        ),
        fillOf(0x3F7E5B),
      )
      ..drawCircle(Offset(x, y), 12 * s, fillOf(0xD24B55))
      ..drawCircle(Offset(x - 2 * s, y - 2 * s), 7.4 * s, fillOf(0xEE8286))
      ..drawCircle(Offset(x - 1 * s, y - 1 * s), 3.4 * s, fillOf(0xA82C3C));
  }
  canvas
    ..drawPath(
      Path()
        ..moveTo(-34, -74)
        ..quadraticBezierTo(-24, -98, 0, -98)
        ..quadraticBezierTo(24, -98, 34, -74)
        ..close(),
      fillOf(0xF6EFE2),
    )
    ..drawPath(
      Path()
        ..moveTo(4, -98)
        ..quadraticBezierTo(24, -98, 34, -74)
        ..lineTo(12, -74)
        ..close(),
      fillOf(0xDCD0C2),
    )
    ..drawCircle(const Offset(0, -104), 9, fillOf(0xD49C3B))
    ..drawCircle(const Offset(-3, -107), 3.4, fillOf(0xFFF3CC))
    ..restore();
}

/// The waisted glass on its saucer, standing at [at].
void _glass(Canvas canvas, Offset at, double s) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(s)
    ..drawOval(const Rect.fromLTRB(-128, -26, 176, 58), fillOf(0x7E1F22))
    ..drawOval(const Rect.fromLTRB(-142, -46, 142, 44), fillOf(0xD3C4B4))
    ..drawOval(const Rect.fromLTRB(-142, -53, 142, 34), fillOf(0xFDF8EE))
    ..drawOval(const Rect.fromLTRB(-138, -51, 138, 32), lineOf(0xD49C3B, 4));
  // Red petals and gold dots round the saucer.
  for (var i = 0; i < 12; i++) {
    final a = i * pi / 6 + .2;
    final c = Offset(cos(a) * 112, -9 + sin(a) * 32);
    if (i.isEven) {
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..scale(1, .42)
        ..rotate(a)
        ..drawPath(
          Path()
            ..moveTo(-24, 0)
            ..quadraticBezierTo(0, -26, 22, -13)
            ..quadraticBezierTo(28, 0, 22, 13)
            ..quadraticBezierTo(0, 26, -24, 0)
            ..close(),
          fillOf(0xC5303A),
        )
        ..restore();
    } else {
      for (var k = -1; k <= 1; k++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(k * 11.0, k == 0 ? -4 : 2),
            width: 7,
            height: 4.4,
          ),
          fillOf(0xD49C3B),
        );
      }
    }
  }
  canvas
    ..drawOval(const Rect.fromLTRB(-78, -33, 78, 15), fillOf(0xE9DDCD))
    ..drawOval(const Rect.fromLTRB(-66, -26, 88, 17), fillOf(0xE0A488));

  // Outline through rim, waist, belly and foot; [inset] is the glass's thickness.
  Path glass(double top, double inset, double foot) => Path()
    ..moveTo(-74 + inset + (top + 246) * .1, top)
    ..cubicTo(-62 + inset, -190, -44 + inset, -176, -46 + inset, -140)
    ..cubicTo(-48 + inset, -110, -72 + inset, -90, -66 + inset, -46)
    ..cubicTo(-63 + inset, -16, -50 + inset, foot, -36, foot)
    ..lineTo(36, foot)
    ..cubicTo(50 - inset, foot, 63 - inset, -16, 66 - inset, -46)
    ..cubicTo(72 - inset, -90, 48 - inset, -110, 46 - inset, -140)
    ..cubicTo(44 - inset, -176, 62 - inset, -190, 74 - inset - (top + 246) * .1, top)
    ..close();
  final liquid = glass(-206, 5, -10);
  canvas
    ..drawPath(glass(-246, 0, 0), Paint()..color = const Color(0x8CF4FAF0))
    ..drawPath(liquid, fillOf(0x9A2412))
    ..save()
    ..clipPath(liquid)
    ..drawRect(const Rect.fromLTRB(-100, -120, 100, 0), fillOf(0xB83416))
    ..drawPath(
      Path()
        ..moveTo(-100, -74)
        ..quadraticBezierTo(0, -98, 100, -66)
        ..lineTo(100, 0)
        ..lineTo(-100, 0)
        ..close(),
      fillOf(0xD9521B),
    )
    ..drawPath(
      Path()
        ..moveTo(-46, -26)
        ..quadraticBezierTo(0, -64, 48, -28)
        ..quadraticBezierTo(30, -8, 0, -8)
        ..quadraticBezierTo(-34, -8, -46, -26)
        ..close(),
      fillOf(0xF58A2C),
    )
    ..drawPath(
      Path()
        ..moveTo(30, -210)
        ..cubicTo(22, -170, 26, -130, 40, -100)
        ..cubicTo(56, -70, 44, -30, 30, -8)
        ..lineTo(100, 0)
        ..lineTo(100, -210)
        ..close(),
      Paint()..color = const Color(0x59500A08),
    )
    ..restore()
    // The surface of the tea and the gilt rim.
    ..drawOval(const Rect.fromLTRB(-66, -217, 66, -194), fillOf(0x7A1B10))
    ..drawOval(const Rect.fromLTRB(-58, -214, 34, -198), fillOf(0xC24A22))
    ..drawPath(
      Path()
        ..moveTo(-52, -236)
        ..cubicTo(-46, -190, -30, -180, -32, -140)
        ..cubicTo(-34, -112, -58, -92, -54, -50)
        ..quadraticBezierTo(-52, -34, -46, -28)
        ..cubicTo(-46, -92, -20, -110, -20, -140)
        ..cubicTo(-20, -178, -36, -196, -38, -236)
        ..close(),
      Paint()..color = const Color(0x99FFF4DC),
    )
    ..drawLine(
      const Offset(52, -66),
      const Offset(50, -40),
      lineOf(0xFFD9A8, 6)..strokeCap = StrokeCap.round,
    )
    ..drawOval(const Rect.fromLTRB(-74, -258, 74, -234), lineOf(0xD49C3B, 6))
    ..drawArc(
      const Rect.fromLTRB(-74, -258, 74, -234),
      pi * .55,
      pi * .4,
      false,
      lineOf(0xFFE9A8, 5),
    )
    // A thick clear foot.
    ..drawPath(
      Path()
        ..moveTo(-42, -12)
        ..quadraticBezierTo(0, 0, 42, -12)
        ..lineTo(36, 0)
        ..quadraticBezierTo(0, 9, -36, 0)
        ..close(),
      fillOf(0xF3D3BC),
    )
    // The small spoon across the saucer.
    ..drawLine(
      const Offset(66, 14),
      const Offset(196, -22),
      lineOf(0x8F8A88, 9)..strokeCap = StrokeCap.round,
    )
    ..drawLine(
      const Offset(66, 11),
      const Offset(194, -24),
      lineOf(0xE9E6E0, 5)..strokeCap = StrokeCap.round,
    )
    ..save()
    ..translate(48, 18)
    ..rotate(-.2)
    ..drawOval(const Rect.fromLTRB(-30, -11, 26, 12), fillOf(0x8F8A88))
    ..drawOval(const Rect.fromLTRB(-28, -11, 24, 7), fillOf(0xE9E6E0))
    ..drawOval(const Rect.fromLTRB(-20, -7, 14, 3), fillOf(0xB9B3AE))
    ..restore();
  // Steam, in thin curls.
  for (final (x, h) in const [(-26.0, 92.0), (4.0, 118.0), (30.0, 84.0)]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, -266)
        ..cubicTo(x - 22, -266 - h * .35, x + 24, -266 - h * .6, x + 2, -266 - h),
      Paint()
        ..color = const Color(0xB3F7FCF2)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5,
    );
  }
  canvas.restore();
}

/// A glass dish of lump sugar.
void _sugar(Canvas canvas, Offset at) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..drawOval(const Rect.fromLTRB(-92, 6, 130, 62), fillOf(0x7E1F22));
  void cube(double x, double y, double s, double turn) {
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(turn)
      ..drawPath(
        polygon([(-s, -s * .5), (0, -s), (s, -s * .5), (0, 0)]),
        fillOf(0xFFFFFF),
      )
      ..drawPath(
        polygon([(-s, -s * .5), (0, 0), (0, s * 1.05), (-s, s * .55)]),
        fillOf(0xE9E6E2),
      )
      ..drawPath(
        polygon([(s, -s * .5), (0, 0), (0, s * 1.05), (s, s * .55)]),
        fillOf(0xC3BFC2),
      );
    // Rough where the lump was broken off.
    canvas
      ..drawPath(
        polygon([
          (-s, -s * .5),
          (-s * .72, -s * .36),
          (-s * .8, -s * .1),
          (-s, -s * .16),
        ]),
        fillOf(0xFFFFFF),
      )
      ..drawLine(
        Offset(-s * .5, s * .3),
        Offset(-s * .24, s * .46),
        lineOf(0xD5D1CF, 1.6),
      )
      ..drawLine(
        Offset(-s * .7, s * .06),
        Offset(-s * .56, s * .14),
        lineOf(0xD5D1CF, 1.6),
      );
    canvas.restore();
  }

  for (final (x, y, s, turn) in const [
    (-46.0, -22.0, 20.0, -.2), (0.0, -30.0, 21.0, .1), (46.0, -22.0, 20.0, .3), //
    (-22.0, -50.0, 20.0, .15), (24.0, -52.0, 20.0, -.25), (2.0, -76.0, 19.0, .05),
    (-28.0, -10.0, 21.0, .1), (24.0, -8.0, 21.0, -.1),
  ]) {
    cube(x, y, s, turn);
  }
  final bowl = Path()
    ..moveTo(-88, -14)
    ..quadraticBezierTo(0, 16, 88, -14)
    ..cubicTo(80, 26, 46, 40, 30, 42)
    ..lineTo(-30, 42)
    ..cubicTo(-46, 40, -80, 26, -88, -14)
    ..close();
  canvas
    ..drawPath(bowl, fillOf(0x3F8E9A))
    ..save()
    ..clipPath(bowl)
    ..drawPath(
      polygon(const [(24, -20), (100, -20), (100, 50), (10, 50)]),
      fillOf(0x28687A),
    );
  for (var i = -5; i <= 5; i++) {
    canvas.drawLine(Offset(i * 17.0, -20), Offset(i * 7.0, 44), lineOf(0x8CCBCB, 3));
  }
  canvas
    ..restore()
    ..drawPath(
      Path()
        ..moveTo(-88, -14)
        ..quadraticBezierTo(0, 16, 88, -14),
      lineOf(0xC4E6E0, 5),
    );
  cube(-112, 34, 18, .1);
  cube(116, 46, 18, -.15);
  canvas.restore();
}

/// Flat rounds of bread on a wooden board.
void _bread(Canvas canvas, Random random, Offset at) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..drawOval(const Rect.fromLTRB(-196, -8, 176, 46), fillOf(0x7E1F22))
    ..drawOval(const Rect.fromLTRB(-190, -30, 160, 34), fillOf(0x5E331F))
    ..drawOval(const Rect.fromLTRB(-190, -40, 160, 24), fillOf(0x98603A));
  for (var i = 0; i < 6; i++) {
    final y = -18.0 - i * 13;
    final x = -14.0 + (i * 37 % 23) - 10;
    canvas
      ..drawOval(
        Rect.fromCenter(center: Offset(x, y + 7), width: 262, height: 56),
        fillOf(0xA8662C),
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 262, height: 54),
        fillOf(0xEBC07A),
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(x - 6, y - 2), width: 226, height: 42),
        fillOf(0xF4D79C),
      );
  }
  for (var i = 0; i < 26; i++) {
    final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble());
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-20 + cos(a) * d * 100, -85 + sin(a) * d * 17),
        width: 9 + random.nextDouble() * 15,
        height: 5,
      ),
      fillOf(i % 3 == 0 ? 0xA8662C : 0xD69B50),
    );
  }
  canvas.restore();
}

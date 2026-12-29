import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// One candle at night on the wall shelf of a village house, three narcissus beside it.
void condolence(Canvas canvas) {
  final random = Random(9);
  canvas.drawRect(
    const Rect.fromLTRB(sceneLeft, -2400, sceneRight, sceneBelow),
    fillOf(0x12110F),
  );
  _wall(canvas, random);
  _niche(canvas, random);
  _shelf(canvas, random);
  _candle(canvas);
  _stem(canvas, const Offset(74, 92), const Offset(250, 60), const Offset(352, 128), 1);
  _stem(
    canvas,
    const Offset(64, 116),
    const Offset(210, 118),
    const Offset(372, 176),
    .7,
  );
  _stem(canvas, const Offset(96, 74), const Offset(214, 16), const Offset(330, 84), 1);
  _flower(canvas, const Offset(120, 40), 45, -.3, .9, 0);
  _flower(canvas, const Offset(48, 84), 48, .5, .96, 0);
  _flower(canvas, const Offset(104, 128), 43, 1.2, .76, 0);
  // A petal that fell.
  canvas.drawPath(
    Path()
      ..moveTo(-196, 142)
      ..quadraticBezierTo(-172, 118, -138, 134)
      ..quadraticBezierTo(-164, 150, -196, 142)
      ..close(),
    fillOf(0xD9D0BC),
  );
}

/// How brightly the candle lights what is [distance] away, in flat steps.
Color _lit(int dark, int bright, double distance) {
  final t = (1 - distance / 620).clamp(0.0, 1.0);
  return Color.lerp(
    Color(0xFF000000 | dark),
    Color(0xFF000000 | bright),
    (t * t * 7).round() / 7,
  )!;
}

const _flame = Offset(-110, -214);

/// A house wall of field stones in mud, each lit by how near it is to the flame.
void _wall(Canvas canvas, Random random) {
  var row = 0;
  for (var y = -1500.0; y < 60; row++) {
    final h = 50.0 + random.nextInt(26);
    for (var x = sceneLeft - random.nextInt(90); x < sceneRight;) {
      final w = 58.0 + random.nextInt(104);
      final d = (Offset(x + w / 2, y + h / 2) - _flame).distance;
      double shake() => (random.nextDouble() - .5) * 13;
      // An eight-cornered stone, no two alike.
      final stone = polygon([
        (x + 14 + shake(), y + 5 + shake() * .4),
        (x + w * .5, y + 3 + shake() * .5),
        (x + w - 14 + shake(), y + 6 + shake() * .4),
        (x + w - 4, y + h * .5 + shake()),
        (x + w - 13 + shake(), y + h - 5 + shake() * .4),
        (x + w * .5, y + h - 3 + shake() * .4),
        (x + 13 + shake(), y + h - 5 + shake() * .4),
        (x + 4, y + h * .5 + shake()),
      ]);
      final tone = random.nextInt(3);
      canvas
        ..drawPath(
          stone,
          Paint()..color = _lit(const [0x1B1A17, 0x1F1D1A, 0x181714][tone], 0x4E3F2E, d),
        )
        ..drawPath(
          Path()
            ..moveTo(x + 16, y + h * .42)
            ..quadraticBezierTo(x + w * .3, y + 9, x + w * .72, y + 11),
          Paint()
            ..color = _lit(0x26241F, 0x6B5438, d)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(
          Offset(
            x + 18 + random.nextDouble() * (w - 36),
            y + 16 + random.nextDouble() * (h - 28),
          ),
          2,
          Paint()..color = _lit(0x141310, 0x382D21, d),
        );
      }
      x += w;
    }
    y += h;
  }
}

/// The shelf let into the wall, square, under a lintel of poplar poles.
void _niche(Canvas canvas, Random random) {
  final inside = polygon(const [(-318, 40), (-306, -352), (312, -358), (322, 40)]);
  canvas
    ..drawPath(
      polygon(const [(-350, 40), (-338, -372), (342, -376), (354, 40)]),
      fillOf(0x33291F),
    )
    ..drawPath(
      polygon(const [(-350, 40), (-338, -372), (-306, -352), (-318, 40)]),
      fillOf(0x44362A),
    );
  for (final (y, tone, light) in const [
    (-372.0, 0x4A3422, 0x7A5433),
    (-398.0, 0x3A291B, 0x5E4229),
  ]) {
    canvas
      ..drawRRect(
        RRect.fromLTRBR(-424, y - 15, 428, y + 13, const Radius.circular(12)),
        fillOf(tone),
      )
      ..drawRect(Rect.fromLTRB(-410, y - 9, 412, y - 4), fillOf(light));
    for (var i = 0; i < 9; i++) {
      final x = -390 + i * 88.0 + random.nextInt(40);
      canvas
        ..drawOval(Rect.fromLTWH(x, y - 1, 20, 7), fillOf(0x22170F))
        ..drawLine(Offset(x + 26, y + 5), Offset(x + 70, y + 4), lineOf(0x22170F, 2));
    }
  }
  canvas
    ..drawPath(inside, fillOf(0x1B1612))
    ..save()
    ..clipPath(inside);
  for (final (r, tone) in const [
    (330.0, 0x241B14),
    (250.0, 0x33241A),
    (178.0, 0x473020),
    (112.0, 0x624026),
    (62.0, 0x875629),
  ]) {
    final path = Path();
    for (var i = 0; i <= 40; i++) {
      final a = 2 * pi * i / 40;
      final d = r * (1 + .025 * sin(a * 5 + r));
      final p = _flame + Offset(cos(a) * d, sin(a) * d * 1.04);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, fillOf(tone));
  }
  // Old plaster: pits and hairline cracks.
  for (var i = 0; i < 90; i++) {
    final at = Offset(-290 + random.nextDouble() * 580, -370 + random.nextDouble() * 400);
    canvas.drawOval(
      Rect.fromCenter(center: at, width: 5 + random.nextDouble() * 9, height: 3),
      Paint()..color = const Color(0x3D0C0A08),
    );
  }
  for (final (x, y) in const [(150.0, -330.0), (206.0, -180.0), (-250.0, -150.0)]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..lineTo(x + 16, y + 34)
        ..lineTo(x + 6, y + 58)
        ..lineTo(x + 26, y + 96)
        ..lineTo(x + 20, y + 130),
      lineOf(0x120F0C, 2.4),
    );
  }
  canvas.restore();
}

void _shelf(Canvas canvas, Random random) {
  canvas
    ..drawRect(
      const Rect.fromLTRB(sceneLeft, 24, sceneRight, sceneBelow),
      fillOf(0x211B15),
    )
    ..save()
    ..clipRect(const Rect.fromLTRB(sceneLeft, 24, sceneRight, 200));
  for (final (w, h, tone) in const [
    (1240.0, 230.0, 0x2B2219),
    (880.0, 170.0, 0x3A2C1E),
    (560.0, 116.0, 0x523B25),
    (300.0, 68.0, 0x70502D),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-110, 92), width: w, height: h),
      fillOf(tone),
    );
  }
  for (var i = 0; i < 130; i++) {
    final at = Offset(
      sceneLeft + random.nextDouble() * sceneWidth,
      30 + random.nextDouble() * 160,
    );
    canvas.drawLine(
      at,
      at + Offset(8 + random.nextDouble() * 16, 1),
      Paint()
        ..color = Color(i.isEven ? 0x40100C08 : 0x26E8B878)
        ..strokeWidth = 2.4,
    );
  }
  canvas
    ..restore()
    // The front edge of the shelf, worn, and the dark below.
    ..drawRect(const Rect.fromLTRB(sceneLeft, 190, sceneRight, 198), fillOf(0x4A3825))
    ..drawRect(const Rect.fromLTRB(sceneLeft, 198, sceneRight, 900), fillOf(0x181410));
  for (var x = -700.0; x < 760; x += 190) {
    canvas.drawRect(Rect.fromLTRB(x, 198, x + 4, 900), fillOf(0x0E0C0A));
  }
  for (var i = 0; i < 90; i++) {
    final at = Offset(
      sceneLeft + random.nextDouble() * sceneWidth,
      208 + random.nextDouble() * 90,
    );
    canvas.drawLine(at, at + const Offset(9, 7), lineOf(0x241D16, 2.4));
  }
}

void _candle(Canvas canvas) {
  // Its shadow falls away from the light, its foot stands in a clay dish.
  canvas
    ..drawOval(const Rect.fromLTRB(-222, 74, 10, 130), fillOf(0x2A1D12))
    ..drawOval(const Rect.fromLTRB(-212, 60, -8, 116), fillOf(0x6B3B22))
    ..drawOval(const Rect.fromLTRB(-212, 52, -8, 104), fillOf(0xB06A3A))
    ..drawOval(const Rect.fromLTRB(-198, 57, -22, 98), fillOf(0x7C4627))
    ..drawOval(const Rect.fromLTRB(-158, 60, -58, 94), fillOf(0xD9C09A));
  const left = -141.0, right = -79.0, top = -150.0, foot = 78.0;
  final body = Path()
    ..moveTo(left, top + 6)
    ..quadraticBezierTo(left + 8, top - 10, left + 20, top + 2)
    ..quadraticBezierTo(-108, top + 14, right - 14, top)
    ..quadraticBezierTo(right - 4, top - 8, right, top + 8)
    ..lineTo(right, foot)
    ..quadraticBezierTo(-110, foot + 16, left, foot)
    ..close();
  canvas
    ..drawPath(body, fillOf(0xE6D3AE))
    ..save()
    ..clipPath(body)
    ..drawRect(const Rect.fromLTRB(-98, -170, -70, 100), fillOf(0xB99E74))
    ..drawRect(const Rect.fromLTRB(-86, -170, -70, 100), fillOf(0x8E7550))
    // Wax glows where the flame shines through it.
    ..drawPath(
      Path()
        ..moveTo(-150, -170)
        ..lineTo(-70, -170)
        ..lineTo(-70, -96)
        ..quadraticBezierTo(-108, -66, -150, -104)
        ..close(),
      fillOf(0xF8E3B2),
    )
    ..drawPath(
      Path()
        ..moveTo(-150, -170)
        ..lineTo(-70, -170)
        ..lineTo(-70, -124)
        ..quadraticBezierTo(-108, -104, -150, -128)
        ..close(),
      fillOf(0xFFD27A),
    )
    ..restore();
  // Runs of wax.
  for (final (x, y, h, w) in const [
    (-138.0, -146.0, 92.0, 13.0),
    (-120.0, -142.0, 48.0, 10.0),
    (-84.0, -146.0, 124.0, 12.0),
  ]) {
    canvas.drawRRect(
      RRect.fromLTRBR(x - w / 2, y, x + w / 2, y + h, Radius.circular(w / 2)),
      fillOf(x < -100 ? 0xF4E4C2 : 0xCDB386),
    );
    canvas.drawCircle(
      Offset(x, y + h - 2),
      w * .64,
      fillOf(x < -100 ? 0xF4E4C2 : 0xCDB386),
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(-110, -146)
      ..quadraticBezierTo(-113, -160, -108, -174),
    lineOf(0x2A1A12, 4.6)..strokeCap = StrokeCap.round,
  );
  Path flame(double w, double h, double foot) => Path()
    ..moveTo(-108, foot - h)
    ..cubicTo(-108 + w * .3, foot - h * .7, -108 + w * 1.3, foot - h * .3, -108, foot)
    ..cubicTo(-108 - w * 1.4, foot - h * .3, -108 - w * .4, foot - h * .6, -108, foot - h)
    ..close();
  canvas
    ..drawPath(flame(25, 112, -156), fillOf(0xF09A32))
    ..drawPath(flame(18, 84, -158), fillOf(0xFFCF5E))
    ..drawPath(flame(11, 52, -160), fillOf(0xFFF6D6));
}

void _stem(Canvas canvas, Offset from, Offset bend, Offset to, double light) {
  Path line(double dy) => Path()
    ..moveTo(from.dx, from.dy + dy)
    ..quadraticBezierTo(bend.dx, bend.dy + dy, to.dx, to.dy + dy);
  canvas
    ..drawPath(line(12), lineOf(0x1C150F, 9)..strokeCap = StrokeCap.round)
    ..drawPath(line(0), lineOf(0x33472E, 9)..strokeCap = StrokeCap.round)
    ..drawPath(
      line(-2.4),
      lineOf(light > .8 ? 0x6E8250 : 0x55693F, 3.4)..strokeCap = StrokeCap.round,
    );
}

void _flower(Canvas canvas, Offset at, double r, double turn, double open, int tone) {
  canvas
    ..drawOval(
      Rect.fromCenter(center: at + Offset(12, r * .62), width: r * 2, height: r * .7),
      fillOf(0x1C150F),
    )
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn)
    ..scale(open, 1);
  final petal = Path()
    ..moveTo(0, -r * .16)
    ..cubicTo(r * .52, -r * .3, r * .5, -r * .8, r * .04, -r * 1.08)
    ..cubicTo(-r * .46, -r * .82, -r * .52, -r * .3, 0, -r * .16)
    ..close();
  final half = Path()
    ..moveTo(0, -r * .16)
    ..cubicTo(r * .52, -r * .3, r * .5, -r * .8, r * .04, -r * 1.08)
    ..quadraticBezierTo(r * .12, -r * .6, 0, -r * .16)
    ..close();
  for (final front in const [false, true]) {
    canvas
      ..save()
      ..rotate(front ? pi / 3 : 0);
    for (var i = 0; i < 3; i++) {
      canvas
        ..drawPath(petal, fillOf(front ? 0xF6EEDC : 0xCFC4AE))
        ..drawPath(half, fillOf(front ? 0xD8CCB4 : 0xA5997F))
        ..drawLine(Offset(0, -r * .4), Offset(r * .03, -r * .9), lineOf(0xB9AD94, 1.4))
        ..rotate(2 * pi / 3);
    }
    canvas.restore();
  }
  final cup = Path();
  for (var i = 0; i <= 24; i++) {
    final a = 2 * pi * i / 24;
    final d = r * (.34 + (i.isEven ? .025 : -.02));
    final p = Offset(cos(a) * d, sin(a) * d);
    i == 0 ? cup.moveTo(p.dx, p.dy) : cup.lineTo(p.dx, p.dy);
  }
  canvas
    ..drawCircle(Offset(r * .03, r * .05), r * .39, fillOf(0x8E8064))
    ..drawPath(cup, fillOf(0xE3A93C))
    ..drawCircle(Offset.zero, r * .22, fillOf(0xA9691F));
  for (var i = 0; i < 3; i++) {
    final a = i * 2 * pi / 3 + .4;
    canvas.drawCircle(Offset(cos(a), sin(a)) * (r * .1), r * .05, fillOf(0xF3D98C));
  }
  canvas.restore();
}

import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// A stone village in the mountains under deep snow at dusk: each roof is the yard of
/// the house above it, the stoves are lit and so are the windows.
void snow(Canvas canvas) {
  drawSky(canvas, 0xBDB4DC, 0xD9CCE6, 0xFBD9C8);
  drawCloud(canvas, -300, -1014, 250, const Color(0x59FFFFFF));
  drawCloud(canvas, 330, -880, 240, const Color(0x4DFFFFFF));
  drawCloud(canvas, 420, -520, 240, const Color(0x66FFF4EE));
  drawCloud(canvas, -440, -430, 240, const Color(0x80FFF4EE));
  final random = Random(23);
  _mountain(canvas, random, 0xE4D8EC, 0xB7AFD6, 0x9A93C0, const [
    (-760, -330), (-640, -390), (-520, -348), (-400, -380), (-260, -330), (300, -330), //
    (420, -400), (520, -366), (620, -418), (700, -380), (760, -396),
  ]);
  _mountain(canvas, random, 0xF6EEF4, 0xBDB9DE, 0x8781AE, const [
    (-760, -200), (-600, -262), (-470, -300), (-380, -338), (-300, -352), (-200, -404), //
    (-90, -440), (60, -366), (170, -330), (290, -262), (420, -230),
    (560, -262), (680, -226), (760, -240),
  ]);
  // Poplars without leaves, far down the valley.
  for (var i = 0; i < 34; i++) {
    final x = (i.isEven ? 1 : -1) * (430 + random.nextDouble() * 330);
    _bareTree(
      canvas,
      random,
      x,
      -92 + random.nextDouble() * 22,
      62 + random.nextDouble() * 30,
      slim: true,
    );
  }
  drawLand(canvas, 0xEDE6F2, const [
    (-760, -96), (-560, -84), (-380, -150), (-160, -262), (60, -330), (230, -262), //
    (400, -140), (580, -76), (760, -96),
  ]);
  drawLand(canvas, 0xD5CEE8, const [
    (-760, -40), (-560, -30), (-400, -90), (-200, -190), (40, -250), (260, -170), //
    (420, -70), (600, -20), (760, -44),
  ]);
  _village(canvas, random);
  _foreground(canvas, random);
}

/// A mountain with its snow, blue on the shaded side, streaked with bare rock.
void _mountain(
  Canvas canvas,
  Random random,
  int snow,
  int shade,
  int rock,
  List<(double, double)> ridge,
) {
  final shape = polygon([...ridge, (760, 0), (-760, 0)]);
  final dark = Path(), stone = Path();
  for (var i = 1; i < ridge.length - 1; i++) {
    final (x, y) = ridge[i];
    final (rx, ry) = ridge[i + 1];
    if (y > ry || y > ridge[i - 1].$2) continue;
    final h = max(ry - y, 34.0), w = rx - x;
    dark.addPolygon([
      Offset(x, y),
      Offset(rx, ry),
      Offset(rx - w * .06, ry + w * .16),
      Offset(rx - w * .22, ry + w * .34),
      Offset(rx - w * .2, ry + w * .56),
      Offset(x + w * .46, ry + w * 1.05),
      Offset(x + w * .42, ry + w * .66),
      Offset(x + w * .24, ry + w * .42),
      Offset(x + w * .32, ry + w * .1),
      Offset(x - h * .1, y + h * .8),
      Offset(x + h * .14, y + h * .4),
    ], true);
    // A lesser spur on the bright side.
    dark.addPolygon([
      Offset(x - w * .5, y + h * 1.1),
      Offset(x - w * .3, y + h * 1.9),
      Offset(x - w * .38, y + h * 2.3),
      Offset(x - w * .26, y + h * 3.4),
      Offset(x - w * .5, y + h * 2.1),
    ], true);
  }
  double top(double x) {
    var i = 0;
    while (ridge[i + 1].$1 < x) {
      i++;
    }
    final (x0, y0) = ridge[i];
    final (x1, y1) = ridge[i + 1];
    return y0 + (y1 - y0) * (x - x0) / (x1 - x0);
  }

  // Couloirs: long dark lines falling from the ridge.
  for (
    var x = -750.0;
    x < 750;
    x += random.nextInt(4) == 0 ? 50 + random.nextDouble() * 50 : 9
  ) {
    final y = top(x) + 20 + random.nextDouble() * 70;
    final h = 16 + random.nextDouble() * 52, lean = (random.nextDouble() - .5) * 18;
    stone.addPolygon([
      Offset(x, y),
      Offset(x + 4 + lean * .3, y + h * .4),
      Offset(x + lean * .6, y + h * .55),
      Offset(x + lean + 2, y + h),
      Offset(x + lean * .4 - 4, y + h * .6),
      Offset(x - 2, y + h * .3),
    ], true);
  }
  canvas
    ..drawPath(shape, fillOf(snow))
    ..save()
    ..clipPath(shape)
    ..drawPath(dark, fillOf(shade))
    ..drawPath(stone, fillOf(rock))
    ..restore();
}

void _bareTree(
  Canvas canvas,
  Random random,
  double x,
  double y,
  double h, {
  bool slim = false,
  int color = 0x7D7299,
  int? snow,
}) {
  final wood = Path(), white = Path();
  void branch(Offset from, double angle, double length, double w, int depth) {
    final to = from + Offset(cos(angle), sin(angle)) * length;
    final across = Offset(-sin(angle), cos(angle)) * w / 2;
    wood.addPolygon([
      from - across,
      to - across * .62,
      to + across * .62,
      from + across,
    ], true);
    if (snow != null && w > 2.2 && cos(angle).abs() > .3) {
      final up = Offset(0, -w * .5);
      white.addPolygon([from + up, to + up * .8, to + up * 2, from + up * 2.1], true);
    }
    if (depth == 0) return;
    final n = slim ? 2 : 2 + random.nextInt(2);
    for (var i = 0; i < n; i++) {
      final spread = slim ? .32 : .72;
      branch(
        Offset.lerp(from, to, .72 + .28 * i / max(1, n - 1))!,
        angle + (i - (n - 1) / 2) * spread * 1.4 + (random.nextDouble() - .5) * .35,
        length * (slim ? .62 : .7) * (.85 + random.nextDouble() * .3),
        w * .64,
        depth - 1,
      );
    }
  }

  branch(
    Offset(x, y),
    -pi / 2 + (random.nextDouble() - .5) * .12,
    h * (slim ? .42 : .34),
    h * (slim ? .035 : .075),
    slim ? 3 : 5,
  );
  canvas.drawPath(wood, fillOf(color));
  if (snow != null) canvas.drawPath(white, fillOf(snow));
}

/// The houses, from the highest to the nearest.
void _village(Canvas canvas, Random random) {
  const walls = [0xB0907C, 0x9C7E72, 0xC2A088, 0xA68A80, 0x8E7470];
  for (var row = 0; row < 8; row++) {
    final near = row / 7, size = .62 + near * .62;
    final reach = const [90.0, 170.0, 240.0, 310.0, 370.0, 430.0, 500.0, 560.0][row];
    final centre = 46.0 - row * 5;
    var x = centre - reach + random.nextDouble() * 20;
    while (x < centre + reach) {
      final w = (66 + random.nextInt(40)) * size, h = (46 + random.nextInt(18)) * size;
      final mid = x + w / 2 - centre;
      final y =
          -262 + row * 41.0 + mid.abs() * .33 * (1 - near * .8) + random.nextDouble() * 6;
      _house(canvas, random, x, y, w, h, size, walls[random.nextInt(walls.length)]);
      // A lane or a bank of snow now and then.
      x += w + (random.nextInt(4) == 0 ? 20 : 2) * size;
    }
    if (row.isOdd) {
      for (final side in const [-1.0, 1.0]) {
        final tx = centre + side * (reach + 26);
        _bareTree(
          canvas,
          random,
          tx,
          -250 + row * 41.0 + reach * .33 * (1 - near * .8),
          70 * size + 20,
          color: 0x5A4A62,
          snow: 0xF6F0F6,
        );
      }
    }
  }
}

void _house(
  Canvas canvas,
  Random random,
  double x,
  double y,
  double w,
  double h,
  double s,
  int wall,
) {
  final side = w * .26;
  final front = Rect.fromLTRB(x, y - h, x + w - side, y + 34 * s);
  canvas
    ..drawRect(front, fillOf(wall))
    ..drawRect(Rect.fromLTRB(front.right, y - h, x + w, y + 34 * s), fillOf(0x6A5566));
  // Stones, lighter and darker than the wall.
  final light = Path(), dark = Path(), shaded = Path();
  for (var i = 0; i < 13; i++) {
    final sx = front.left + 2 * s + random.nextDouble() * (front.width - 12 * s);
    final sy = y - h + 8 * s + random.nextDouble() * h;
    (i.isEven ? light : dark).addRect(
      Rect.fromLTWH(sx, sy, (5 + random.nextDouble() * 5) * s, 3.2 * s),
    );
  }
  for (var i = 0; i < 4; i++) {
    shaded.addRect(
      Rect.fromLTWH(
        front.right + 1 + random.nextDouble() * (side - 9 * s),
        y - h + 8 * s + random.nextDouble() * h * .9,
        6 * s,
        3 * s,
      ),
    );
  }
  canvas
    ..drawPath(light, Paint()..color = const Color(0x40FFF1DC))
    ..drawPath(dark, Paint()..color = const Color(0x2B2A1436))
    ..drawPath(shaded, Paint()..color = const Color(0x33C9B6D6));
  // Windows in painted frames; most of them lit.
  final count = max(1, front.width ~/ (24 * s));
  final door = random.nextInt(count + 3);
  for (var i = 0; i < count; i++) {
    final cx = front.left + front.width * (i + .5) / count;
    if (i == door) {
      // The nearest houses are seen down to the ground.
      final low = s > 1.2 ? 26 * s : 0;
      canvas
        ..drawRect(
          Rect.fromLTRB(cx - 7 * s, y - 30 * s + low, cx + 7 * s, y + 4 * s + low),
          fillOf(0x3E5F86),
        )
        ..drawRect(
          Rect.fromLTRB(cx - .8 * s, y - 28 * s + low, cx + .8 * s, y + 4 * s + low),
          fillOf(0x2A3F60),
        );
      continue;
    }
    final pane = Rect.fromLTWH(cx - 6.5 * s, y - h + 14 * s, 13 * s, 17 * s);
    final on = random.nextInt(5) != 0;
    canvas
      ..drawRect(pane.inflate(1.8 * s), fillOf(i.isEven ? 0x4C7396 : 0xEBDCCB))
      ..drawRect(pane, fillOf(on ? 0xFFB23E : 0x4A3D5C));
    if (on) {
      canvas.drawRect(
        Rect.fromLTWH(pane.left, pane.top + 13.5 * s, pane.width, 3.5 * s),
        fillOf(0xFFD27A),
      );
    }
    canvas
      ..drawRect(
        Rect.fromLTWH(cx - .8 * s, pane.top, 1.6 * s, pane.height),
        fillOf(i.isEven ? 0x4C7396 : 0xEBDCCB),
      )
      // Snow on the sill.
      ..drawRect(
        Rect.fromLTWH(
          pane.left - 3 * s,
          pane.bottom + 1.4 * s,
          pane.width + 6 * s,
          2.6 * s,
        ),
        fillOf(0xFBF6FA),
      );
  }
  // The roof: beam ends, a slab of earth, then the snow.
  final eave = Rect.fromLTRB(x - 4 * s, y - h - 5 * s, x + w + 3 * s, y - h + 1.6 * s);
  for (var bx = x + 5 * s; bx < front.right; bx += 9 * s) {
    canvas.drawCircle(Offset(bx, y - h + 4 * s), 1.7 * s, fillOf(0x4A3444));
  }
  canvas.drawRect(eave, fillOf(0x54404E));
  final deep = (9 + random.nextInt(6)) * s;
  final cap = Path()
    ..moveTo(eave.left - 2 * s, eave.top + 3 * s)
    ..quadraticBezierTo(
      eave.left - 3 * s,
      eave.top - deep,
      eave.left + 12 * s,
      eave.top - deep,
    )
    ..quadraticBezierTo(
      x + w * .5,
      eave.top - deep * 1.4,
      eave.right - 12 * s,
      eave.top - deep,
    )
    ..quadraticBezierTo(
      eave.right + 3 * s,
      eave.top - deep,
      eave.right + 2 * s,
      eave.top + 3 * s,
    );
  for (var i = 6; i >= 0; i--) {
    final cx = eave.left + (eave.width) * i / 6;
    cap.quadraticBezierTo(
      cx + eave.width / 12,
      eave.top + (i.isEven ? 7 : 2) * s,
      cx,
      eave.top + 2 * s,
    );
  }
  canvas
    ..drawPath(cap..close(), fillOf(0xFCF7FA))
    ..drawPath(
      Path()
        ..moveTo(front.right, eave.top + 3 * s)
        ..lineTo(front.right + 5 * s, eave.top - deep * 1.06)
        ..lineTo(eave.right - 12 * s, eave.top - deep)
        ..quadraticBezierTo(
          eave.right + 3 * s,
          eave.top - deep,
          eave.right + 2 * s,
          eave.top + 3 * s,
        )
        ..close(),
      fillOf(0xC4BEE0),
    );
  if (random.nextInt(4) == 0) {
    // A stovepipe with its smoke.
    final px = x + w * (.2 + random.nextDouble() * .3), py = eave.top - deep;
    canvas
      ..drawRect(
        Rect.fromLTRB(px - 2.6 * s, py - 17 * s, px + 2.6 * s, py + 4 * s),
        fillOf(0x54404E),
      )
      ..drawRect(
        Rect.fromLTRB(px - 4.4 * s, py - 20 * s, px + 4.4 * s, py - 16 * s),
        fillOf(0x3A2C3C),
      )
      ..drawPath(
        Path()
          ..moveTo(px - 3 * s, py - 20 * s)
          ..cubicTo(
            px - 14 * s,
            py - 44 * s,
            px + 14 * s,
            py - 54 * s,
            px + 6 * s,
            py - 82 * s,
          )
          ..cubicTo(
            px,
            py - 100 * s,
            px + 22 * s,
            py - 110 * s,
            px + 34 * s,
            py - 122 * s,
          )
          ..cubicTo(
            px + 34 * s,
            py - 106 * s,
            px + 16 * s,
            py - 98 * s,
            px + 20 * s,
            py - 80 * s,
          )
          ..cubicTo(
            px + 28 * s,
            py - 52 * s,
            px + 2 * s,
            py - 42 * s,
            px + 3 * s,
            py - 20 * s,
          )
          ..close(),
        Paint()..color = const Color(0xB3FFFFFF),
      );
  }
}

/// The field below the village, the trodden path, and someone bringing wood home.
void _foreground(Canvas canvas, Random random) {
  drawLand(canvas, 0xF4EEF6, const [
    (-760, 34), (-460, 58), (-180, 74), (120, 66), (420, 50), (760, 30), //
  ]);
  drawLand(canvas, 0xE2DCEF, const [
    (-760, 84), (-420, 104), (-60, 96), (300, 116), (760, 82), //
  ]);
  // The path, pressed into the snow.
  canvas
    ..drawPath(
      Path()
        ..moveTo(18, 60)
        ..cubicTo(70, 88, 20, 104, -40, 124)
        ..cubicTo(-130, 156, -60, 200, 20, 300)
        ..lineTo(190, 300)
        ..cubicTo(80, 206, 20, 168, 70, 136)
        ..cubicTo(130, 106, 110, 82, 44, 58)
        ..close(),
      fillOf(0xC9C2E2),
    )
    ..drawPath(
      Path()
        ..moveTo(34, 60)
        ..cubicTo(92, 88, 60, 106, 4, 128)
        ..cubicTo(-70, 160, -10, 204, 70, 300)
        ..lineTo(190, 300)
        ..cubicTo(80, 206, 20, 168, 70, 136)
        ..cubicTo(130, 106, 110, 82, 44, 58)
        ..close(),
      fillOf(0xD9D3EB),
    );
  for (final (x, y, s) in const [
    (-10.0, 128.0, .8), (-34.0, 140.0, .85), (-30.0, 156.0, .95), (-4.0, 170.0, 1.0), //
    (4.0, 188.0, 1.1), (30.0, 204.0, 1.2), (44.0, 224.0, 1.3), (76.0, 242.0, 1.4),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 13 * s, height: 6 * s),
      fillOf(0x9F97C8),
    );
  }
  // Stone walls of the orchards, capped with snow.
  for (final (x0, y0, x1, y1) in const [
    (-760.0, 106.0, -190.0, 132.0), (190.0, 138.0, 760.0, 100.0), //
  ]) {
    final n = 26;
    for (var i = 0; i < n; i++) {
      final t = i / n, x = x0 + (x1 - x0) * t, y = y0 + (y1 - y0) * t;
      final w = (x1 - x0) / n;
      canvas
        ..drawRRect(
          RRect.fromLTRBR(x, y - 18, x + w - 1.5, y - 2, const Radius.circular(4)),
          fillOf(const [0x8E7470, 0x7A6270, 0xA68A80][random.nextInt(3)]),
        )
        ..drawRRect(
          RRect.fromLTRBR(x - 4, y - 3, x + w - 6, y + 14, const Radius.circular(4)),
          fillOf(const [0x7A6270, 0x6A5566, 0x8E7470][random.nextInt(3)]),
        )
        ..drawOval(
          Rect.fromLTWH(x - 5, y - 28 - random.nextDouble() * 3, w + 10, 15),
          fillOf(0xFCF7FA),
        );
    }
  }
  _bareTree(canvas, random, -300, 164, 176, color: 0x4E3F58, snow: 0xFCF7FA);
  _bareTree(canvas, random, 330, 160, 160, color: 0x4E3F58, snow: 0xFCF7FA);
  _bareTree(canvas, random, -520, 170, 190, color: 0x4E3F58, snow: 0xFCF7FA);
  _bareTree(canvas, random, 560, 168, 180, color: 0x4E3F58, snow: 0xFCF7FA);
  _donkey(canvas, 40, 142);
  _walker(canvas, -18, 160);
  drawLand(canvas, 0xF8F3F9, const [
    (-760, 176), (-480, 162), (-220, 186), (-40, 250), (60, 300), (120, 300), //
    (220, 236), (420, 176), (760, 168),
  ]);
  canvas.drawPath(
    Path()
      ..moveTo(-760, 214)
      ..quadraticBezierTo(-480, 186, -230, 214)
      ..quadraticBezierTo(-120, 230, -30, 290)
      ..lineTo(-760, 290)
      ..close(),
    fillOf(0xE2DCEF),
  );
  canvas.drawPath(
    Path()
      ..moveTo(760, 204)
      ..quadraticBezierTo(520, 186, 330, 218)
      ..quadraticBezierTo(220, 240, 170, 290)
      ..lineTo(760, 290)
      ..close(),
    fillOf(0xE2DCEF),
  );
  drawGround(canvas, 0xE2DCEF, 289);
  // Dry stalks and rose hips that stand out of the drift.
  for (final (x, y, h) in const [
    (-350.0, 226.0, 74.0),
    (-318.0, 236.0, 96.0),
    (-280.0, 240.0, 64.0),
    (-232.0, 252.0, 80.0), //
    (300.0, 246.0, 82.0),
    (336.0, 236.0, 100.0),
    (262.0, 258.0, 60.0),
    (-470.0, 220.0, 90.0),
    (-600.0, 226.0, 80.0), (470.0, 224.0, 92.0), (610.0, 220.0, 84.0),
  ]) {
    final lean = (x * 7 % 23) - 11;
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x, y - h * .5, x + lean, y - h)
        ..moveTo(x + lean * .2, y - h * .46)
        ..lineTo(x - 15, y - h * .78)
        ..moveTo(x + lean * .4, y - h * .62)
        ..lineTo(x + 19, y - h * .9),
      lineOf(0x5E4658, 2.8)..strokeCap = StrokeCap.round,
    );
    for (final (dx, dy) in [(lean, h), (-15.0, h * .78), (19.0, h * .9), (6.0, h * .6)]) {
      canvas
        ..drawCircle(Offset(x + dx, y - dy), 4.6, fillOf(0xC8352F))
        ..drawCircle(Offset(x + dx - 1, y - dy - 3.4), 2.8, fillOf(0xFCF7FA));
    }
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y + 1), width: 30, height: 8),
      fillOf(0xF8F3F9),
    );
  }
  // A few flakes still falling, none where the words stand.
  for (var i = 0; i < 80; i++) {
    final at = Offset(
      -760 + random.nextDouble() * 1520,
      -430 + random.nextDouble() * 680,
    );
    canvas.drawCircle(at, 1.6 + random.nextDouble() * 2, fillOf(0xFFFFFF));
  }
}

/// A donkey under a load of firewood, walking away up the path.
void _donkey(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y)
    ..drawOval(const Rect.fromLTRB(-34, -5, 40, 7), fillOf(0xA9A1CF));
  for (final (lx, c) in const [
    (-19.0, 0x5C4A56),
    (-11.0, 0x7A6468),
    (14.0, 0x5C4A56),
    (22.0, 0x7A6468),
  ]) {
    canvas.drawPath(
      polygon([(lx - 3, -24), (lx + 3, -24), (lx + 2.4, 0), (lx - 2.4, 0)]),
      fillOf(c),
    );
  }
  canvas
    ..drawOval(const Rect.fromLTRB(-27, -46, 28, -18), fillOf(0x8A7274))
    ..drawPath(
      polygon(const [
        (18, -40),
        (32, -58),
        (42, -56),
        (52, -44),
        (48, -39),
        (36, -42),
        (28, -26),
      ]),
      fillOf(0x8A7274),
    )
    ..drawPath(
      polygon(const [(45, -49), (52, -44), (48, -39), (42, -42)]),
      fillOf(0xE8DCDC),
    )
    ..drawPath(polygon(const [(31, -56), (27, -74), (35, -60)]), fillOf(0x6A5560))
    ..drawPath(polygon(const [(35, -57), (36, -76), (41, -58)]), fillOf(0x8A7274))
    ..drawLine(const Offset(-26, -38), const Offset(-31, -20), lineOf(0x5C4A56, 3));
  for (var i = 0; i < 9; i++) {
    final dy = -56 + (i % 3) * 7.0, dx = (i ~/ 3) * 4.0;
    canvas
      ..drawLine(
        Offset(-30 + dx, dy + 6),
        Offset(18 + dx, dy - 2),
        lineOf(const [0x7A5236, 0x94663F, 0x634128][i % 3], 5)
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(Offset(-30 + dx, dy + 6), 2.4, fillOf(0xD9B080));
  }
  canvas
    ..drawLine(const Offset(-10, -62), const Offset(-8, -26), lineOf(0xE8DCC8, 2))
    ..drawLine(const Offset(8, -64), const Offset(10, -26), lineOf(0xE8DCC8, 2))
    ..restore();
}

/// Its owner, from behind, in a felt waistcoat over the wide-legged suit.
void _walker(Canvas canvas, double x, double y) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(.86)
    ..drawOval(const Rect.fromLTRB(-24, -4, 34, 7), fillOf(0xA9A1CF))
    ..drawPath(
      Path()
        ..moveTo(-10, -52)
        ..lineTo(0, -52)
        ..lineTo(0, -34)
        ..cubicTo(-1, -20, -2, -12, -3, -4)
        ..quadraticBezierTo(-9, 0, -14, -5)
        ..cubicTo(-16, -22, -14, -40, -10, -52)
        ..close(),
      fillOf(0x33507A),
    )
    ..drawPath(
      Path()
        ..moveTo(0, -52)
        ..lineTo(10, -52)
        ..cubicTo(14, -40, 16, -24, 14, -10)
        ..quadraticBezierTo(9, -4, 3, -8)
        ..cubicTo(2, -18, 1, -26, 0, -34)
        ..close(),
      fillOf(0x27406A),
    )
    ..drawLine(
      const Offset(-12, -74),
      const Offset(-18, -48),
      lineOf(0x33507A, 7)..strokeCap = StrokeCap.round,
    )
    ..drawPath(
      Path()
        ..moveTo(12, -74)
        ..lineTo(20, -62)
        ..lineTo(28, -66),
      lineOf(0x27406A, 7)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawLine(const Offset(28, -74), const Offset(30, 0), lineOf(0x7A5236, 3))
    ..drawPath(
      Path()
        ..moveTo(-6, -82)
        ..lineTo(6, -82)
        ..quadraticBezierTo(14, -80, 13, -68)
        ..lineTo(13, -46)
        ..lineTo(-13, -46)
        ..lineTo(-13, -68)
        ..quadraticBezierTo(-14, -80, -6, -82)
        ..close(),
      fillOf(0xE2BC82),
    );
  for (final sx in const [-8.0, -3.0, 2.0, 7.0]) {
    canvas.drawLine(Offset(sx, -78), Offset(sx * 1.1, -47), lineOf(0xC39A62, 1.4));
  }
  canvas
    ..drawRect(const Rect.fromLTRB(-3, -86, 3, -80), fillOf(0xB07E5E))
    ..drawOval(const Rect.fromLTRB(-5, -96, 5, -83), fillOf(0x3A2A34))
    ..drawOval(const Rect.fromLTRB(-8, -101, 8, -89), fillOf(0xF1E6E6))
    ..drawPath(
      polygon(const [(-4, -91), (4, -91), (7, -76), (0, -79), (-5, -75)]),
      fillOf(0xD8CAD2),
    );
  for (final dy in const [0.0, 3.6]) {
    canvas.drawPath(
      Path()
        ..moveTo(-7.4, -96 + dy)
        ..quadraticBezierTo(0, -93 + dy, 7.4, -98 + dy),
      lineOf(0x4A3A50, 1.2),
    );
  }
  canvas.restore();
}

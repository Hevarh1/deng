/// What the drawn pictures are made with.
///
/// A scene is drawn with its ground line at y = 0 and its landmark centred on
/// x = 0, standing up to 430 units tall. It covers x from -760 to 760, with sky
/// from -1100 and a foreground down to 270. Words go between -930 and -450, so
/// what is in the sky there is kept faint.
library;

import 'dart:math';
import 'dart:ui';

const sceneLeft = -760.0, sceneRight = 760.0, sceneWidth = 1520.0, sceneBelow = 900.0;

Paint fillOf(int color) => Paint()..color = Color(0xFF000000 | color);

Paint lineOf(int color, double width) => fillOf(color)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width;

Path polygon(List<(double, double)> points) =>
    Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true);

/// Land with a smooth outline through [ridge], filled down past the ground.
void drawLand(Canvas canvas, int color, List<(double, double)> ridge) {
  final path = Path()
    ..moveTo(sceneLeft, sceneBelow)
    ..lineTo(ridge.first.$1, ridge.first.$2);
  for (var i = 1; i < ridge.length; i++) {
    final (x0, y0) = ridge[i - 1];
    final (x1, y1) = ridge[i];
    final middle = (x0 + x1) / 2;
    path.cubicTo(middle, y0, middle, y1, x1, y1);
  }
  canvas.drawPath(path..lineTo(sceneRight, sceneBelow), fillOf(color));
}

void drawGround(Canvas canvas, int color, [double top = 0]) =>
    canvas.drawRect(Rect.fromLTRB(sceneLeft, top, sceneRight, sceneBelow), fillOf(color));

/// A doorway or window with a pointed (or round) head, standing on [bottom].
Path archway(
  double x,
  double bottom,
  double width,
  double height, {
  bool pointed = true,
}) {
  final half = width / 2;
  final spring = bottom - height + (pointed ? half * 1.25 : half);
  final path = Path()
    ..moveTo(x - half, bottom)
    ..lineTo(x - half, spring);
  if (pointed) {
    path
      ..quadraticBezierTo(x - half, spring - half * .8, x, bottom - height)
      ..quadraticBezierTo(x + half, spring - half * .8, x + half, spring);
  } else {
    path.arcToPoint(Offset(x + half, spring), radius: Radius.circular(half));
  }
  return path
    ..lineTo(x + half, bottom)
    ..close();
}

/// A sky of flat layers with soft edges, darkest or clearest at the top. The
/// three colours are at the top, behind the last of the words, and at the horizon.
void drawSky(Canvas canvas, int top, int middle, int low) {
  Color mix(int a, int b, double t) =>
      Color.lerp(Color(0xFF000000 | a), Color(0xFF000000 | b), t)!;
  canvas.drawRect(
    const Rect.fromLTRB(sceneLeft, -2400, sceneRight, 0),
    Paint()..color = mix(top, middle, 0),
  );
  for (final (i, (y, color)) in [
    (-880.0, mix(top, middle, .33)),
    (-690.0, mix(top, middle, .66)),
    (-520.0, mix(top, middle, 1)),
    (-385.0, mix(middle, low, .5)),
    (-255.0, mix(middle, low, 1)),
  ].indexed) {
    // Each one leans the other way, like hills far off.
    final side = i.isEven ? 1 : -1;
    canvas.drawPath(
      Path()
        ..moveTo(sceneLeft, 0)
        ..lineTo(sceneLeft, y + 34 * side)
        ..cubicTo(-420, y - 74 * side, -170, y - 50 * side, 40, y + 6 * side)
        ..cubicTo(260, y + 64 * side, 480, y + 52 * side, sceneRight, y - 36 * side)
        ..lineTo(sceneRight, 0)
        ..close(),
      Paint()..color = color,
    );
  }
}

/// A flat-bottomed cloud, [width] across, standing on [y].
void drawCloud(Canvas canvas, double x, double y, double width, Color color) {
  final w = width / 10;
  final path = Path();
  for (final (dx, r) in const [(-3.6, 1.0), (-1.7, 1.7), (.7, 2.2), (2.9, 1.3)]) {
    path.addOval(
      Rect.fromCircle(center: Offset(x + dx * w, y - r * w * .72), radius: r * w),
    );
  }
  final whole = Path.combine(
    PathOperation.union,
    path,
    Path()..addRRect(
      RRect.fromLTRBR(x - 5 * w, y - 1.1 * w, x + 5 * w, y, Radius.circular(w * .55)),
    ),
  );
  canvas.save();
  canvas.clipRect(Rect.fromLTRB(x - 6 * w, y - 6 * w, x + 6 * w, y));
  canvas.drawPath(whole, Paint()..color = color);
  canvas.restore();
}

/// Birds on the wing, each at (x, y, wingspan).
void drawBirds(Canvas canvas, Color color, List<(double, double, double)> birds) {
  for (final (x, y, w) in birds) {
    canvas.drawPath(
      Path()
        ..moveTo(x - w * .5, y - w * .16)
        ..quadraticBezierTo(x - w * .24, y - w * .34, x, y)
        ..quadraticBezierTo(x + w * .2, y - w * .4, x + w * .5, y - w * .24)
        ..quadraticBezierTo(x + w * .2, y - w * .2, x + w * .03, y + w * .13)
        ..quadraticBezierTo(x - w * .2, y - w * .16, x - w * .5, y - w * .16)
        ..close(),
      Paint()..color = color,
    );
  }
}

void drawStars(Canvas canvas, Random random, int color, int count) {
  for (var i = 0; i < count; i++) {
    final at = Offset(
      sceneLeft + random.nextDouble() * sceneWidth,
      -1240 + random.nextDouble() * 880,
    );
    // Faint where words may go.
    final behind = at.dy > -950 && at.dy < -440 && at.dx.abs() < 500;
    canvas.drawCircle(
      at,
      1.4 + random.nextDouble() * (behind ? 1.2 : 2.6),
      Paint()..color = Color(0xFF000000 | color).withValues(alpha: behind ? .35 : .85),
    );
  }
}

void drawMoon(Canvas canvas, Offset at, double radius, int color) => canvas.drawPath(
  Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: at, radius: radius)),
    Path()..addOval(
      Rect.fromCircle(
        center: at + Offset(radius * .46, -radius * .2),
        radius: radius * .86,
      ),
    ),
  ),
  fillOf(color),
);

/// Someone standing at [x] with their feet at [y], in a wide-legged suit or, if
/// [dress], a long dress.
void drawPerson(
  Canvas canvas,
  double x,
  double y,
  double height,
  int color, {
  bool dress = false,
}) {
  final h = height;
  final paint = fillOf(color);
  canvas.drawCircle(Offset(x, y - h * .89), h * .095, paint);
  canvas.drawPath(
    Path()
      ..moveTo(x - h * .05, y - h * .8)
      ..quadraticBezierTo(x - h * .17, y - h * .78, x - h * .17, y - h * .62)
      ..lineTo(x - h * (dress ? .12 : .13), y - h * .42)
      ..lineTo(x - h * (dress ? .24 : .17), y)
      ..lineTo(x + h * (dress ? .24 : .17), y)
      ..lineTo(x + h * (dress ? .12 : .13), y - h * .42)
      ..lineTo(x + h * .17, y - h * .62)
      ..quadraticBezierTo(x + h * .17, y - h * .78, x + h * .05, y - h * .8)
      ..close(),
    paint,
  );
}

/// A slim poplar, as they line the valleys.
void drawPoplar(Canvas canvas, double x, double y, double height, int color) {
  canvas.drawRect(Rect.fromLTRB(x - 2, y - height * .3, x + 2, y), fillOf(0x4A3526));
  canvas.drawPath(
    Path()
      ..moveTo(x, y - height)
      ..cubicTo(
        x + height * .15,
        y - height * .7,
        x + height * .16,
        y - height * .3,
        x,
        y - height * .12,
      )
      ..cubicTo(
        x - height * .16,
        y - height * .3,
        x - height * .15,
        y - height * .7,
        x,
        y - height,
      ),
    fillOf(color),
  );
}

/// A torch's flame, burning at [at].
void drawFlame(Canvas canvas, Offset at, double s) {
  canvas.drawCircle(at, 17 * s, Paint()..color = const Color(0x55FF9A2E));
  canvas.drawPath(
    Path()
      ..moveTo(at.dx, at.dy - 19 * s)
      ..quadraticBezierTo(at.dx + 11 * s, at.dy - 2 * s, at.dx, at.dy + 6 * s)
      ..quadraticBezierTo(at.dx - 11 * s, at.dy - 2 * s, at.dx, at.dy - 19 * s),
    fillOf(0xFFB02E),
  );
  canvas.drawCircle(at, 3.6 * s, fillOf(0xFFF0B8));
}

/// Lines of paving that run towards the landmark, across (from, to).
void drawPaving(Canvas canvas, int color, double from, double to) {
  for (var i = -14; i <= 14; i++) {
    canvas.drawLine(Offset(i * 46, from), Offset(i * 112, to), lineOf(color, 2.4));
  }
  for (var y = from, step = 14.0; y < to; y += step, step *= 1.42) {
    canvas.drawLine(Offset(sceneLeft, y), Offset(sceneRight, y), lineOf(color, 2.4));
  }
}

/// A date palm with its foot at [x], [y]; [s] is 1 for one 280 units tall.
void drawPalm(
  Canvas canvas,
  double x,
  double y,
  double s,
  int trunk,
  int leaf,
  int light,
) {
  canvas.save();
  canvas.translate(x, y);
  canvas.scale(s);
  canvas.translate(375, -6);
  canvas.drawPath(
    Path()
      ..moveTo(-392, 6)
      ..quadraticBezierTo(-376, -70, -384, -150)
      ..lineTo(-366, -150)
      ..quadraticBezierTo(-356, -70, -360, 6)
      ..close(),
    fillOf(trunk),
  );
  for (var i = 0; i < 13; i++) {
    final angle = pi + pi * i / 12;
    final tip = Offset(
      -375 + cos(angle) * 152,
      -168 + sin(angle) * 118 + 46 * cos(angle).abs(),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-375, -156)
        ..quadraticBezierTo(
          -375 + cos(angle) * 84,
          -196 + sin(angle) * 104,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(-375 + cos(angle) * 66, -166 + sin(angle) * 80, -375, -140)
        ..close(),
      fillOf(i.isEven ? leaf : light),
    );
  }
  canvas.restore();
}

/// Flat-roofed houses, drawn from the back row to the front.
void drawHouses(
  Canvas canvas,
  Random random, {
  required double Function(double x) base,
  required double from,
  required double to,
  required List<int> walls,
  required int window,
  double size = 1,
  double lit = 1,
}) {
  for (var x = from; x < to;) {
    final w = (34 + random.nextInt(34)) * size;
    final h = (28 + random.nextInt(34)) * size;
    final y = base(x + w / 2);
    final wall = walls[random.nextInt(walls.length)];
    canvas.drawRect(Rect.fromLTWH(x, y - h, w, h + 40 * size), fillOf(wall));
    canvas.drawRect(
      Rect.fromLTWH(x + w * .72, y - h, w * .28, h + 40 * size),
      Paint()..color = const Color(0x2E000000),
    );
    canvas.drawRect(
      Rect.fromLTWH(x - 2 * size, y - h - 4 * size, w + 4 * size, 5 * size),
      Paint()..color = const Color(0x40000000),
    );
    for (var wx = x + 7 * size; wx < x + w * .72 - 8 * size; wx += 14 * size) {
      if (random.nextDouble() > lit) continue;
      canvas.drawRect(
        Rect.fromLTWH(wx, y - h + 10 * size, 7 * size, 10 * size),
        fillOf(window),
      );
    }
    x += w * .92;
  }
}

void drawBushes(
  Canvas canvas,
  Random random,
  int color,
  int count,
  Rect area,
  double size,
) {
  final paint = fillOf(color);
  for (var i = 0; i < count; i++) {
    final at = Offset(
      area.left + random.nextDouble() * area.width,
      area.top + random.nextDouble() * area.height,
    );
    final r = size * (.6 + random.nextDouble() * .8);
    canvas.drawOval(Rect.fromCenter(center: at, width: r * 2.3, height: r * 1.7), paint);
  }
}

void drawNarcissus(Canvas canvas, Offset at, double size, double lean) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(size)
    ..rotate(lean)
    ..drawLine(Offset.zero, const Offset(2, 46), lineOf(0x4F8A66, 3.4))
    ..drawLine(const Offset(2, 46), const Offset(-9, 12), lineOf(0x3E7458, 4))
    ..drawLine(const Offset(2, 46), const Offset(13, 18), lineOf(0x3E7458, 4));
  final petal = Rect.fromCenter(center: const Offset(0, -8), width: 9.4, height: 13);
  for (var i = 0; i < 6; i++) {
    canvas
      ..drawOval(petal, fillOf(i.isEven ? 0xF7F8FA : 0xDDE4EA))
      ..rotate(pi / 3);
  }
  canvas
    ..drawCircle(Offset.zero, 4.6, fillOf(0xF2BE4E))
    ..drawCircle(Offset.zero, 2.1, fillOf(0xD98E2B))
    ..restore();
}

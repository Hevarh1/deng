import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

typedef _Points = List<(double, double)>;

const _white = 0xFBF1E4, _dim = 0xE4D3CF, _shade = 0xBFA6B0, _line = 0x9C808F;
const _wood = 0xD98B3A, _dark = 0x3A1B23, _lattice = 0xE0AE62, _green = 0x2C6150;

/// An arch with a round head: [x] its middle, [top] its crown, [spring] where it meets
/// its jambs, which stand on [bottom].
Path _arch(double x, double half, double top, double spring, double bottom) => Path()
  ..moveTo(x - half, bottom)
  ..lineTo(x - half, spring)
  ..arcToPoint(Offset(x + half, spring), radius: Radius.elliptical(half, spring - top))
  ..lineTo(x + half, bottom)
  ..close();

/// A stone or stucco panel with a cusped head.
Path _cusped(Rect r) {
  final w = r.width / 8, x = r.center.dx;
  return Path()
    ..moveTo(r.left, r.bottom)
    ..lineTo(r.left, r.top + 3 * w)
    ..quadraticBezierTo(r.left, r.top + 1.6 * w, r.left + 2 * w, r.top + 1.7 * w)
    ..quadraticBezierTo(x - 1.6 * w, r.top, x, r.top)
    ..quadraticBezierTo(x + 1.6 * w, r.top, r.right - 2 * w, r.top + 1.7 * w)
    ..quadraticBezierTo(r.right, r.top + 1.6 * w, r.right, r.top + 3 * w)
    ..lineTo(r.right, r.bottom)
    ..close();
}

/// One white column of the gallery: its base, slim shaft, ring and carved capital.
void _column(Canvas canvas, double x, double top) {
  void part(double half, double from, double to, int color, [double? foot]) =>
      canvas.drawPath(
        polygon([
          (x - half, from), (x + half, from), (x + (foot ?? half), to), //
          (x - (foot ?? half), to),
        ]),
        fillOf(color),
      );
  part(12, 540, 654, _white);
  canvas
    ..drawRect(Rect.fromLTRB(x + 4, 540, x + 12, 654), fillOf(_dim))
    ..drawLine(Offset(x - 3, 548), Offset(x - 3, 650), lineOf(_dim, 2));
  part(17, 650, 658, _white);
  part(14, 658, 670, _dim, 20);
  part(20, 670, 681, _white);
  canvas.drawOval(Rect.fromLTRB(x - 14, 526, x + 14, 543), fillOf(_white));
  part(17, 508, 526, _white, 12);
  part(16, top + 5, 508, _dim);
  part(18, top, top + 7, _white);
  for (final dx in const [-10.0, 0.0, 10.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(x + dx - 5, 510)
        ..quadraticBezierTo(x + dx, 530, x + dx + 5, 510)
        ..close(),
      fillOf(_shade),
    );
  }
  canvas.drawCircle(Offset(x, 498), 4, fillOf(_shade));
}

/// A wooden screen under an arch: ovals of glass over [doors] arched windows.
void _screen(
  Canvas canvas,
  Path shape,
  double x,
  List<(double, int)> rows,
  double pitch,
  List<double> doors,
  double half,
  double sill,
) {
  canvas
    ..drawPath(shape, fillOf(_lattice))
    ..save()
    ..clipPath(shape);
  final glass = fillOf(0x59333A), frame = lineOf(0xB57D3E, 1.8);
  for (final (y, count) in rows) {
    for (var i = 0; i < count; i++) {
      final at = Offset(x + (i - (count - 1) / 2) * pitch, y);
      canvas
        ..drawRect(
          Rect.fromCenter(center: at, width: pitch * .84, height: pitch * 1.02),
          frame,
        )
        ..drawOval(
          Rect.fromCenter(center: at, width: pitch * .58, height: pitch * .82),
          glass,
        );
    }
  }
  final low = rows.last.$1 + pitch * .8;
  canvas.drawLine(Offset(x - 130, low), Offset(x + 130, low), lineOf(0xB57D3E, 2.4));
  for (final door in doors) {
    final top = sill - half * 1.55;
    canvas
      ..drawPath(_arch(door, half * 1.08, top - 3, top + half, 681), fillOf(0xF1CB84))
      ..drawPath(_arch(door, half * .84, top + 3, top + half, 681), fillOf(0x59333A));
    for (var i = 1; i < 6; i++) {
      final angle = pi + pi * i / 6;
      canvas.drawLine(
        Offset(door, top + half),
        Offset(door + cos(angle) * half * .82, top + half + sin(angle) * half * .9),
        lineOf(0xF1CB84, 1.8),
      );
    }
    canvas
      ..drawPath(
        _arch(door, half * .45, top + half * .5, top + half, top + half),
        lineOf(0xF1CB84, 1.8),
      )
      ..drawLine(
        Offset(door - half, top + half),
        Offset(door + half, top + half),
        lineOf(0xF1CB84, 3),
      );
    for (final dx in const [-.42, 0.0, .42]) {
      canvas.drawLine(
        Offset(door + dx * half, top + half),
        Offset(door + dx * half, 681),
        lineOf(0xF1CB84, 1.8),
      );
    }
  }
  canvas.restore();
}

/// Leaves of the plane tree, five-pointed, scattered in [area].
void _leaves(
  Canvas canvas,
  Random random,
  Rect area,
  int count,
  double size,
  List<int> tones,
) {
  final paths = [for (final _ in tones) Path()];
  for (var i = 0; i < count; i++) {
    final angle = random.nextDouble() * 2 * pi, far = sqrt(random.nextDouble());
    final at =
        area.center +
        Offset(cos(angle) * far * area.width / 2, sin(angle) * far * area.height / 2);
    final s = size * (.6 + random.nextDouble() * .7);
    final turn = pi / 2 + random.nextDouble() * 1.8 - .9;
    paths[random.nextInt(tones.length)].addPolygon([
      for (final (a, r) in const [
        (0.0, 1.0),
        (.36, .46),
        (.86, .9),
        (1.25, .4),
        (1.9, .62),
        (2.6, .28),
        (3.14, .3), //
        (3.68, .28), (4.38, .62), (5.03, .4), (5.42, .9), (5.92, .46),
      ])
        at + Offset(cos(a + turn) * r * s, sin(a + turn) * r * s),
    ], true);
  }
  for (final (i, path) in paths.indexed) {
    canvas.drawPath(path, fillOf(tones[i]));
  }
}

void _duck(Canvas canvas, double x, double y, double s, int body, int wing) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s, s.abs())
    ..drawPath(
      Path()
        ..moveTo(-16, -7)
        ..quadraticBezierTo(-8, -9, 0, -8)
        ..quadraticBezierTo(8, -8, 8, -18)
        ..quadraticBezierTo(9, -25, 15, -24)
        ..quadraticBezierTo(21, -23, 19, -16)
        ..quadraticBezierTo(16, -10, 16, -5)
        ..quadraticBezierTo(14, 2, 4, 2)
        ..lineTo(-8, 2)
        ..quadraticBezierTo(-15, 0, -16, -7)
        ..close(),
      fillOf(body),
    )
    ..drawPath(polygon(const [(19, -20), (26, -17), (19, -16)]), fillOf(0xE08A2E))
    ..drawOval(const Rect.fromLTRB(-11, -7, 7, 0), fillOf(wing))
    ..restore();
}

/// The garden front of the Khosrow Abad mansion in Sanandaj on an autumn evening: the
/// wooden kiosk with its curved eave over the white gallery, the gate and the pool.
void sine(Canvas canvas) {
  final random = Random(14);
  drawSky(canvas, 0x5E2145, 0x8F3558, 0xE9896B);
  // Seen only in the hairlines between the shapes.
  drawGround(canvas, 0x3C5A35, -60);
  drawCloud(canvas, -300, -1010, 220, const Color(0x26FFD9C2));
  drawCloud(canvas, 300, -950, 240, const Color(0x1FFFD9C2));
  drawCloud(canvas, 330, -430, 230, const Color(0x4DFFCFA8));
  drawBirds(canvas, const Color(0xFF3A1B23), const [
    (-160, -410, 34), (-196, -430, 26), (-124, -434, 22), //
  ]);
  // From here the numbers are those of the photograph, 960 by 1280. The axis of the house
  // is at 545, its foot at 1085 and the crown of the kiosk at 163.
  canvas
    ..save()
    ..scale(.48)
    ..translate(-545, -1085);
  void patch(int color, _Points shape) => canvas.drawPath(polygon(shape), fillOf(color));
  void box(int color, double l, double t, double r, double b) =>
      canvas.drawRect(Rect.fromLTRB(l, t, r, b), fillOf(color));

  // The planes of the garden on both sides of the house.
  for (final (x, y, w, h) in const [
    (-420.0, 420.0, 620.0, 700.0),
    (-140.0, 640.0, 420.0, 560.0),
    (-760.0, 600.0, 700.0, 900.0),
    (1520.0, 440.0, 620.0, 680.0),
    (1240.0, 660.0, 420.0, 560.0),
    (1860.0, 620.0, 700.0, 900.0),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      fillOf(0x54263A),
    );
    _leaves(
      canvas,
      random,
      Rect.fromCenter(center: Offset(x, y), width: w * 1.12, height: h * 1.1),
      110,
      34,
      const [0x6E2B38, 0x8E3B34, 0x54263A],
    );
  }

  drawBushes(
    canvas,
    random,
    0x54263A,
    60,
    const Rect.fromLTRB(-1050, 940, 2150, 1010),
    60,
  );

  // The wall of the house, and the gallery in its own shade.
  box(_white, -10, 400, 1100, 1090);
  box(_shade, -10, 470, 1100, 681);
  patch(_dim, const [
    (-10, 560), (120, 520), (384, 600), (430, 600), (430, 681), (-10, 681), //
  ]);
  patch(_dim, const [
    (655, 560),
    (720, 640),
    (900, 560),
    (1100, 520),
    (1100, 681),
    (655, 681),
  ]);
  // Painted ceilings of the gallery.
  for (final (l, r) in const [(-10.0, 384.0), (700.0, 1100.0)]) {
    box(_green, l, 424, r, 462);
    box(0xD5C3BE, l, 462, r, 470);
  }
  // Its arched screens: middle, half width, crown.
  for (final (x, half) in const [(290.0, 84.0), (805.0, 92.0)]) {
    canvas.drawPath(_arch(x, half, 537, 620, 681), fillOf(_dim));
    _screen(
      canvas,
      _arch(x, half - 10, 550, 624, 681),
      x,
      const [(566, 3), (586, 5), (607, 7)],
      19,
      [x - 58, x, x + 58],
      24,
      676,
    );
  }
  for (final x in const [62.0, 1036.0]) {
    canvas.drawPath(_arch(x, 74, 560, 640, 681), fillOf(_white));
    canvas.drawPath(_arch(x, 60, 574, 644, 681), fillOf(_dim));
  }

  // The red spandrels with their white scrolls, over the arches of the gallery.
  for (final (from, to, arches) in const [
    (-10.0, 402.0, [55.0, 192.0, 327.0]),
    (680.0, 1100.0, [765.0, 906.0, 1046.0]),
  ]) {
    var spandrel = Path()..addRect(Rect.fromLTRB(from, 414, to, 484));
    for (final x in arches) {
      spandrel = Path.combine(
        PathOperation.difference,
        spandrel,
        _arch(x, 57, 434, 486, 490),
      );
    }
    canvas
      ..drawPath(spandrel, fillOf(0xA63F38))
      ..save()
      ..clipPath(spandrel);
    for (final x in arches) {
      for (final side in const [-1.0, 1.0]) {
        for (final (dx, dy, r) in const [
          (69.0, 474.0, 6.0),
          (66.0, 458.0, 8.0),
          (56.0, 441.0, 7.0),
          (40.0, 428.0, 5.5), //
          (70.0, 436.0, 8.0), (54.0, 424.0, 5.0), (24.0, 421.0, 4.0),
        ]) {
          canvas
            ..drawArc(
              Rect.fromCircle(center: Offset(x + side * dx, dy), radius: r),
              side < 0 ? 0 : pi,
              4.6,
              false,
              lineOf(_white, 3.4),
            )
            ..drawCircle(Offset(x + side * (dx - 1), dy), r * .34, fillOf(_white));
        }
      }
    }
    canvas.restore();
    for (final x in arches) {
      canvas.drawArc(
        Rect.fromLTRB(x - 62, 429, x + 62, 543),
        pi,
        pi,
        false,
        lineOf(_white, 10),
      );
      for (var i = 1; i < 22; i++) {
        final angle = pi + pi * i / 22;
        canvas.drawCircle(
          Offset(x + cos(angle) * 62, 486 + sin(angle) * 57),
          1.8,
          fillOf(_line),
        );
      }
    }
    // A line of moulding, and the eave with its hanging wooden drops.
    box(_white, from, 408, to, 418);
    final outer = from < 0 ? -30.0 : 1120.0, inner = from < 0 ? 402.0 : 688.0;
    patch(_dark, [(inner, 360), (outer, 372), (outer, 410), (inner, 408)]);
    patch(0xF1CB84, [(inner, 356), (outer, 368), (outer, 374), (inner, 362)]);
    patch(_wood, [(inner, 401), (outer, 407), (outer, 412), (inner, 407)]);
    for (var x = min(inner, outer) + 12; x < max(inner, outer); x += 27) {
      canvas
        ..drawLine(Offset(x, 374), Offset(x, 404), lineOf(_wood, 4))
        ..drawCircle(Offset(x, 406), 5, fillOf(0x8A4A24));
    }
  }

  // The middle: painted ceiling, the great arch and its screen.
  box(_shade, 428, 408, 658, 681);
  patch(_dim, const [(428, 408), (446, 408), (452, 474), (436, 474)]);
  patch(_dim, const [(658, 408), (640, 408), (634, 474), (650, 474)]);
  box(0xD5C3BE, 440, 458, 648, 476);
  patch(_green, const [(441, 409), (642, 409), (640, 458), (448, 458)]);
  final stars = <Offset>[
    for (var row = 0; row < 5; row++)
      for (var i = 0; i < 14; i++)
        Offset(452 + i * 14.2 + (row.isOdd ? 7 : 0), 415 + row * 9.4),
  ];
  canvas
    ..drawPoints(PointMode.points, stars, lineOf(0xE5B94A, 4.4))
    ..drawPath(_arch(547, 112, 488, 594, 681), fillOf(_dim))
    ..drawPath(_arch(547, 108, 492, 594, 681), fillOf(0xF3E2D2));
  _screen(
    canvas,
    _arch(545, 104, 504, 598, 681),
    547,
    const [(531, 5), (557, 7), (583, 9)],
    21.7,
    const [473, 546, 617],
    29,
    680,
  );
  for (var x = 446.0; x < 648; x += 12) {
    canvas.drawPath(
      polygon([(x, 606), (x + 6, 600), (x + 12, 606), (x + 6, 612)]),
      lineOf(0xB57D3E, 1.6),
    );
  }

  // Four columns on each side count, and the two tall pilasters by the middle.
  for (final x in const [-12.0, 122.0, 257.0, 387.0, 695.0, 838.0, 980.0, 1108.0]) {
    _column(canvas, x, 482);
  }
  for (final (l, r) in const [(404.0, 428.0), (656.0, 679.0)]) {
    box(_white, l, 408, r, 681);
    box(_dim, r - 8, 470, r, 660);
    box(_dim, l + 3, 412, r - 3, 436);
    box(_white, l + 6, 416, r - 6, 432);
    box(_dim, l, 462, r, 467);
    box(_white, l - 4, 656, r + 4, 681);
    box(_dim, l - 4, 664, r + 4, 668);
  }

  // The kiosk: its curved eave seen from below, brackets like the ribs of a fan.
  const rim = [
    (402.0, 402.0), (401.0, 231.0), (452.0, 228.0), (460.0, 217.0), (468.0, 208.0), //
    (482.0, 200.0), (497.0, 193.0), (512.0, 176.0), (525.0, 167.0), (544.0, 163.0), //
    (560.0, 165.0), (575.0, 173.0), (590.0, 188.0), (605.0, 195.0), (622.0, 203.0), //
    (634.0, 222.0), (640.0, 224.0), (686.0, 222.0), (688.0, 402.0),
  ];
  const mouth = [
    (432.0, 384.0), (432.0, 266.0), (484.0, 266.0), (484.0, 241.0), (500.0, 233.0), //
    (515.0, 225.0), (525.0, 212.0), (535.0, 204.0), (546.0, 202.0), (558.0, 205.0), //
    (568.0, 216.0), (582.0, 226.0), (597.0, 235.0), (605.0, 240.0), (605.0, 264.0), //
    (657.0, 264.0), (657.0, 384.0),
  ];
  patch(_dark, rim);
  final ribs = <Offset>[];
  for (final (x0, y0, x1, y1) in const [
    (430.0, 230.0, 432.0, 262.0),
    (456.0, 224.0, 459.0, 258.0),
    (470.0, 208.0, 482.0, 232.0), //
    (489.0, 197.0, 498.0, 228.0),
    (509.0, 180.0, 520.0, 214.0),
    (527.0, 167.0, 534.0, 202.0),
    (544.0, 164.0, 546.0, 200.0),
    (560.0, 166.0, 554.0, 200.0),
    (577.0, 176.0, 562.0, 206.0),
    (592.0, 189.0, 574.0, 218.0),
    (608.0, 197.0, 588.0, 226.0),
    (622.0, 204.0, 600.0, 232.0),
    (633.0, 222.0, 632.0, 258.0), (658.0, 224.0, 658.0, 258.0),
  ]) {
    ribs.addAll([Offset(x0, y0), Offset(x1, y1)]);
  }
  for (var y = 250.0; y < 396; y += 13) {
    ribs.addAll([Offset(403, y), Offset(430, y + 5), Offset(686, y), Offset(660, y + 5)]);
  }
  canvas
    ..drawPoints(PointMode.lines, ribs, lineOf(_wood, 4))
    ..drawPath(
      Path()..addPolygon([for (final (x, y) in rim) Offset(x, y)], false),
      lineOf(0xF1CB84, 4.5)..strokeJoin = StrokeJoin.round,
    );
  patch(0x25111A, mouth);
  canvas
    ..save()
    ..clipPath(polygon(mouth));
  box(0x7A4427, 436, 292, 652, 384);
  box(0x8C5230, 592, 272, 652, 384);
  canvas.drawPath(_arch(546, 46, 243, 290, 384), fillOf(0xB06C38));
  for (var x = 506.0; x < 592; x += 9) {
    canvas.drawLine(Offset(x, 250), Offset(x, 372), lineOf(0x9C5C2E, 1.8));
  }
  box(0xE7C08A, 452, 365, 638, 370);
  box(0x6A2F3C, 432, 376, 657, 384);
  box(0xB5757A, 474, 272, 480, 384);
  box(0xB5757A, 608, 272, 614, 384);
  canvas
    ..restore()
    ..drawPath(
      Path()..addPolygon([for (final (x, y) in mouth) Offset(x, y)], false),
      lineOf(_wood, 6),
    );
  for (final (x, y) in const [(476.0, 254.0), (613.0, 253.0)]) {
    box(_wood, x - 9, y - 13, x + 9, y + 12);
    canvas.drawCircle(Offset(x, y), 3.4, fillOf(_dark));
  }
  // The carved beam under it.
  box(_wood, 430, 384, 684, 409);
  box(0xF1CB84, 430, 384, 684, 387);
  for (var x = 436.0; x < 676; x += 26.8) {
    canvas
      ..drawRect(Rect.fromLTWH(x, 390, 19, 15), lineOf(0x8A4A24, 1.8))
      ..drawCircle(Offset(x + 9.5, 397.5), 3.2, fillOf(_dark));
  }

  // The brick edge of the gallery floor, and the long mouldings below it.
  box(0xDC9A68, -10, 681, 1100, 706);
  box(0xF0BC8A, -10, 681, 1100, 684);
  for (var x = -8.0; x < 1100; x += 6) {
    canvas.drawLine(Offset(x, 685), Offset(x, 694), lineOf(0xB06C48, 1.8));
  }
  canvas
    ..drawLine(const Offset(-10, 696), const Offset(1100, 696), lineOf(0xB06C48, 2))
    ..drawLine(const Offset(-10, 702), const Offset(1100, 702), lineOf(0xB06C48, 1.4));
  box(_line, -10, 706, 1100, 709);
  for (var x = 6.0; x < 1040; x += 72) {
    canvas.drawRect(Rect.fromLTWH(x, 714, 60, 13), lineOf(_shade, 2));
  }
  // The evening shade that has climbed up to here.
  patch(_dim, const [
    (-10, 790), (140, 770), (300, 800), (420, 760), (560, 780), (700, 800), (860, 770), //
    (1100, 800), (1100, 1090), (-10, 1090),
  ]);

  // The side arches of the ground floor.
  for (final (x, left) in const [(242.0, true), (848.0, false)]) {
    final hollow = _arch(x, 102, 763, 856, 1090);
    canvas
      ..drawRect(Rect.fromLTRB(x - 110, 738, x + 110, 1090), lineOf(_shade, 2.4))
      ..drawLine(Offset(x - 110, 738), Offset(x + 110, 738), lineOf(_line, 4))
      ..drawPath(_arch(x, 108, 757, 856, 1090), fillOf(_white))
      ..drawPath(hollow, fillOf(0xA68C9B))
      ..save()
      ..clipPath(hollow)
      ..drawPath(_arch(x + (left ? 14 : -14), 96, 790, 880, 1090), fillOf(0xB79CA8));
    if (left) {
      canvas
        ..drawPath(_arch(199, 36, 866, 902, 1090), fillOf(0xC9B0B8))
        ..drawPath(_arch(199, 29, 875, 904, 1090), fillOf(_dark))
        ..drawPath(_arch(302, 32, 870, 902, 919), fillOf(_dim));
    } else {
      patch(_white, const [
        (815, 890),
        (850, 874),
        (900, 876),
        (960, 890),
        (960, 1090),
        (800, 1090),
        (796, 912), //
      ]);
      box(0x9A5A32, 862, 917, 922, 1090);
      canvas
        ..drawRect(const Rect.fromLTRB(862, 917, 922, 1090), lineOf(0x6E3C26, 3))
        ..drawLine(
          const Offset(892, 920),
          const Offset(892, 1080),
          lineOf(0x6E3C26, 2.4),
        );
    }
    canvas.restore();
  }
  // The outer bays: a round opening over an arched window.
  for (final x in const [38.0, 1052.0]) {
    canvas
      ..drawCircle(Offset(x, 794), 11, fillOf(_line))
      ..drawCircle(Offset(x, 794), 8, fillOf(_dark))
      ..drawPath(_arch(x, 28, 826, 852, 1004), fillOf(_white))
      ..drawPath(_arch(x, 22, 832, 854, 976), fillOf(_dark))
      ..drawLine(Offset(x - 22, 862), Offset(x + 22, 862), lineOf(_shade, 3));
  }

  // The four piers, each with a cusped panel, a rosette and another panel.
  for (final (l, r) in const [
    (66.0, 128.0),
    (344.0, 403.0),
    (676.0, 735.0),
    (960.0, 1022.0),
  ]) {
    box(_white, l, 736, r, 1090);
    box(_shade, l, 736, l + 2.4, 1090);
    box(_shade, r - 2.4, 736, r, 1090);
    box(_shade, l + 4, 744, r - 4, 747);
    for (var x = l + 8; x < r - 6; x += 8) {
      canvas.drawCircle(Offset(x, 740), 2.4, fillOf(_shade));
    }
    canvas
      ..drawPath(_cusped(Rect.fromLTRB(l + 9, 756, r - 9, 852)), fillOf(_dim))
      ..drawPath(_cusped(Rect.fromLTRB(l + 9, 756, r - 9, 852)), lineOf(_line, 2));
    box(_shade, l, 855, r, 859);
    final heart = Offset((l + r) / 2, 890);
    canvas
      ..drawRect(Rect.fromCenter(center: heart, width: 48, height: 50), lineOf(_shade, 2))
      ..drawCircle(heart, 20, lineOf(_line, 2.4))
      ..drawCircle(heart, 8, fillOf(_shade))
      ..drawCircle(heart, 4, fillOf(_line));
    box(_shade, l, 920, r, 924);
    canvas
      ..drawPath(_cusped(Rect.fromLTRB(l + 9, 934, r - 9, 1004)), fillOf(_dim))
      ..drawPath(_cusped(Rect.fromLTRB(l + 9, 934, r - 9, 1004)), lineOf(_line, 2));
    box(0xC98A66, l, 1014, r, 1090);
  }

  // The gate: a beaded frame, the wide arch on its pilasters, the door and its carving.
  box(_white, 404, 733, 674, 1090);
  canvas.drawRect(const Rect.fromLTRB(411, 736, 666, 870), lineOf(_line, 5));
  final beads = [
    for (var x = 414.0; x < 666; x += 6) Offset(x, 736),
    for (var y = 742.0; y < 860; y += 6) ...[Offset(411, y), Offset(666, y)],
  ];
  canvas
    ..drawPoints(PointMode.points, beads, lineOf(_white, 2.6))
    ..drawPath(_arch(540, 126, 752, 860, 862), fillOf(_line))
    ..drawPath(_arch(540, 122, 756, 860, 862), fillOf(_white))
    ..drawPath(_arch(540, 113, 765, 862, 862), fillOf(_line))
    ..drawPath(_arch(540, 110, 768, 862, 1012), fillOf(_dim));
  for (final (l, r) in const [(405.0, 431.0), (647.0, 673.0)]) {
    box(_white, l, 858, r, 1012);
    box(_shade, l - 2, 857, r + 2, 862);
    for (var x = l + 3; x < r; x += 6) {
      canvas.drawLine(Offset(x, 864), Offset(x, 886), lineOf(_shade, 2.4));
    }
    box(_line, l - 2, 888, r + 2, 891);
    for (var x = l + 6; x < r - 3; x += 7) {
      canvas.drawLine(Offset(x, 896), Offset(x, 1006), lineOf(_dim, 2));
    }
  }
  // Stucco in the head of the arch: the stepped line, a vase of flowers, two scrolls.
  final stucco = lineOf(_line, 2.6);
  canvas
    ..drawPath(
      Path()
        ..moveTo(476, 832)
        ..lineTo(476, 815)
        ..lineTo(502, 815)
        ..quadraticBezierTo(504, 784, 530, 782)
        ..moveTo(546, 782)
        ..quadraticBezierTo(570, 784, 573, 815)
        ..lineTo(598, 815)
        ..lineTo(598, 832),
      stucco,
    )
    ..drawArc(const Rect.fromLTWH(440, 838, 34, 22), pi, 3.9, false, stucco)
    ..drawArc(const Rect.fromLTWH(602, 838, 34, 22), 2 * pi, -3.9, false, stucco)
    ..drawOval(const Rect.fromLTRB(528, 814, 548, 832), fillOf(_line))
    ..drawRect(const Rect.fromLTRB(534, 800, 542, 816), fillOf(_line));
  for (final (dx, dy) in const [
    (0.0, 0.0), (-10.0, 4.0), (10.0, 4.0), (-6.0, -7.0), (6.0, -7.0), //
  ]) {
    canvas.drawCircle(Offset(538 + dx, 790 + dy), 5.4, fillOf(dx == 0 ? _white : _line));
  }
  // A garland climbs around the door.
  for (var i = 0; i <= 30; i++) {
    final t = i / 30;
    final angle = pi + pi * ((t - .32) / .36).clamp(0.0, 1.0);
    final y = t < .32
        ? 1000 - t / .32 * 96
        : (t > .68 ? 904 + (t - .68) / .32 * 96 : 904 + sin(angle) * 66);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(538 + cos(angle) * 78, y), width: 9, height: 5),
      fillOf(_line),
    );
  }
  canvas
    ..drawPath(_arch(538, 58, 847, 906, 1090), fillOf(_white))
    ..drawPath(_arch(538, 58, 847, 906, 1090), lineOf(_shade, 2.4))
    ..drawPath(_arch(538, 52, 858, 908, 1090), fillOf(0x2A141C))
    ..drawPath(_arch(538, 50, 860, 908, 914), fillOf(0x8A4A24));
  for (final (dx, dy, r) in const [
    (0.0, -28.0, 9.0), (-20.0, -18.0, 8.0), (20.0, -18.0, 8.0), (-33.0, -5.0, 6.0), //
    (33.0, -5.0, 6.0), (0.0, -8.0, 7.0),
  ]) {
    canvas.drawCircle(Offset(538 + dx, 908 + dy), r, lineOf(_wood, 2.4));
  }
  box(_wood, 486, 914, 590, 921);
  // Through the open door, the light of the garden behind.
  box(0x7E5A34, 516, 960, 562, 1078);
  patch(0xE2A44E, const [(522, 966), (556, 966), (556, 1040), (522, 1052)]);
  drawPerson(canvas, 540, 1078, 88, 0x25111A, dress: true);
  for (final (l, r) in const [(405.0, 482.0), (596.0, 673.0)]) {
    box(0xC98A66, l, 1012, r, 1090);
    for (var y = 1020.0; y < 1088; y += 9) {
      canvas.drawLine(Offset(l, y), Offset(r, y), lineOf(0xA8694C, 1.8));
    }
  }

  // The pool before the gate, its little jet and the ducks.
  box(0x7B4350, -1100, 1086, 2200, 3200);
  patch(0xE4C4AE, const [(300, 1078), (800, 1078), (830, 1100), (270, 1100)]);
  patch(0x3E6F78, const [(270, 1096), (830, 1096), (900, 1196), (190, 1196)]);
  canvas
    ..drawPoints(PointMode.lines, const [
      Offset(300, 1120), Offset(420, 1120), Offset(640, 1112), Offset(740, 1112), //
      Offset(260, 1152), Offset(360, 1152), Offset(690, 1146), Offset(810, 1146),
      Offset(230, 1180), Offset(420, 1180), Offset(640, 1178), Offset(860, 1178),
    ], lineOf(0x8FB4B4, 4))
    ..drawPath(
      Path()
        ..moveTo(532, 1132)
        ..quadraticBezierTo(540, 1070, 548, 1132)
        ..close(),
      fillOf(_white),
    )
    ..drawOval(const Rect.fromLTRB(512, 1126, 568, 1138), fillOf(_dim));
  patch(0xE4C4AE, const [(190, 1192), (900, 1192), (916, 1222), (174, 1222)]);
  patch(0xA87A78, const [(174, 1222), (916, 1222), (920, 1250), (170, 1250)]);
  _duck(canvas, 330, 1148, 1.7, 0xFFFFFF, 0xE4D3CF);
  _duck(canvas, 410, 1176, 1.9, 0xE7C9A0, 0xA8694C);
  _duck(canvas, 716, 1160, -1.8, 0xFFFFFF, 0xE4D3CF);
  _duck(canvas, 790, 1186, -1.9, 0x5A3A34, 0x8A5A44);

  // The paved walk with the water channel down its middle, between clipped hedges.
  patch(0xC79A8C, const [(170, 1250), (920, 1250), (1500, 3200), (-410, 3200)]);
  final joints = <Offset>[];
  for (final (i, y) in const [1290.0, 1340.0, 1402.0, 1480.0, 1576.0, 1694.0].indexed) {
    final spread = (y - 1250) * .297;
    joints.addAll([Offset(170 - spread, y), Offset(920 + spread, y)]);
    final next = const [1340.0, 1402.0, 1480.0, 1576.0, 1694.0, 1840.0][i];
    final grown = (next - 1250) * .297;
    for (final t in i.isEven ? const [.16, .33, .72, .88] : const [.08, .26, .64, .8]) {
      joints.addAll([
        Offset(170 - spread + t * (750 + 2 * spread), y),
        Offset(170 - grown + t * (750 + 2 * grown), next),
      ]);
    }
  }
  canvas.drawPoints(PointMode.lines, joints, lineOf(0x9E6F6C, 5));
  patch(0x8A5A5E, const [(490, 1250), (588, 1250), (680, 3200), (400, 3200)]);
  patch(0x3E6F78, const [(500, 1250), (578, 1250), (660, 3200), (420, 3200)]);
  for (var y = 1284.0; y < 1700; y += 46) {
    canvas.drawLine(Offset(512, y), Offset(560, y + 4), lineOf(0x8FB4B4, 4));
  }
  for (final side in const [-1.0, 1.0]) {
    double x(double from) => 545 + side * from;
    // In the photograph the hedge starts 305 to the left and 110 to the right of the axis.
    final near = side < 0 ? 312.0 : 330.0;
    patch(0x3F5A3A, [
      (x(near), 1012), (x(1700), 1012), (x(1700), 3200), (x(near + 900), 3200), //
      (x(near + 60), 1230),
    ]);
    patch(0x5E7C45, [
      (x(near), 1012), (x(1700), 1012), (x(1700), 1100), (x(near + 120), 1066), //
    ]);
    patch(0x2C4231, [
      (x(near), 1012),
      (x(near + 120), 1066),
      (x(near + 1200), 3200),
      (x(near + 600), 3200), //
      (x(near + 44), 1240),
    ]);
  }
  drawBushes(
    canvas,
    random,
    0x4F6E3F,
    150,
    const Rect.fromLTRB(-1050, 1110, 60, 1600),
    16,
  );
  drawBushes(
    canvas,
    random,
    0x4F6E3F,
    150,
    const Rect.fromLTRB(1040, 1110, 2150, 1600),
    16,
  );

  // Two people on the walk, and the first leaves on the ground.
  drawPerson(canvas, 332, 1430, 190, 0x3A1B2A);
  drawPerson(canvas, 262, 1440, 176, 0x7C2A3A, dress: true);
  _leaves(canvas, random, const Rect.fromLTRB(-100, 1290, 1190, 1760), 60, 16, const [
    0xE2A03A, 0xC4552C, 0x9A3A2E, //
  ]);
  canvas.restore();

  // The nearest plane trees, whose branches reach over the roof.
  for (final side in const [-1.0, 1.0]) {
    canvas
      ..save()
      ..scale(side, 1)
      ..drawPath(
        Path()
          ..moveTo(side < 0 ? 372 : 420, 300)
          ..quadraticBezierTo(side < 0 ? 402 : 446, -40, 430, -330)
          ..lineTo(470, -330)
          ..quadraticBezierTo(490, -40, 520, 300)
          ..close(),
        fillOf(0xA5847B),
      )
      ..drawPath(
        Path()
          ..moveTo(456, 300)
          ..quadraticBezierTo(462, -40, 452, -330)
          ..lineTo(470, -330)
          ..quadraticBezierTo(490, -40, 520, 300)
          ..close(),
        fillOf(0x7A5560),
      )
      ..drawPath(
        Path()
          ..moveTo(446, -250)
          ..quadraticBezierTo(400, -340, 300, -372),
        lineOf(0x7A5560, 12),
      );
    for (final (x, y, w, h) in const [
      (438.0, 40.0, 22.0, 50.0),
      (450.0, -80.0, 18.0, 44.0),
      (436.0, 150.0, 20.0, 40.0), //
    ]) {
      canvas.drawOval(Rect.fromLTWH(x, y, w, h), fillOf(0xC9A99A));
    }
    canvas.restore();
    for (final (rect, count) in [
      (Rect.fromLTRB(side < 0 ? -780 : 380, -640, side < 0 ? -380 : 780, -280), 150),
      (Rect.fromLTRB(side < 0 ? -460 : 280, -450, side < 0 ? -270 : 470, -290), 60),
    ]) {
      _leaves(canvas, random, rect, count, 30, const [
        0xC4552C, 0xE2A03A, 0x9A3A2E, 0xD9782E, //
      ]);
    }
  }
}

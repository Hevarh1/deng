import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

typedef _Points = List<(double, double)>;

/// The inner edges of the three arches of the bridge, left to right, in photograph pixels.
const List<_Points> _arches = [
  [
    (197, 297),
    (203, 287),
    (213, 279),
    (227, 273.5),
    (242, 272),
    (256, 274),
    (270, 281), //
    (282, 293), (290, 304), (296, 316),
  ],
  [
    (388, 306),
    (397, 294),
    (410, 284),
    (427, 275),
    (446, 271.5),
    (464, 275),
    (481, 285), //
    (497, 299), (510, 315), (521, 334),
  ],
  [
    (632, 328),
    (642, 313),
    (657, 301),
    (676, 292),
    (700, 287.5),
    (722, 287),
    (742, 291), //
    (762, 301), (780, 319), (792, 337), (803, 360),
  ],
];

/// The foot of each arch on its left, upwards, and on its right, downwards.
const List<(_Points, _Points)> _jambs = [
  ([(219, 374), (212, 355), (201, 322)], [(293, 316), (293, 390)]),
  (
    [(403, 394), (400, 370), (394, 343), (387, 318)],
    [(517, 336), (517, 404), (421, 398)],
  ),
  ([(644, 418), (636, 390), (631, 358)], [(803, 418)]),
];

/// The far edge of the vault of each arch, from its top down to the river bed.
const List<_Points> _vaults = [
  [(258, 277), (246, 288), (238, 305), (235, 330), (233, 374)],
  [(461, 277), (443, 291), (428, 310), (423, 335), (422, 365), (421, 398)],
  [(715, 288), (692, 301), (673, 324), (662, 348), (658, 380), (657, 418)],
];

/// The edge of the roadway of the bridge, and of the wall under it.
const _Points _edge = [
  (66, 294), (110, 283), (160, 271), (200, 263), (240, 257), (300, 252), (400, 250.5), //
  (480, 249), (560, 253), (640, 257.5), (700, 262), (760, 274), (804, 284),
];

/// The same line with three more points between every two, so that an arch runs round.
List<Offset> _round(_Points points) {
  Offset at(int i) {
    final (x, y) = points[i.clamp(0, points.length - 1)];
    return Offset(x, y);
  }

  final line = <Offset>[];
  for (var i = 0; i < points.length - 1; i++) {
    final a = at(i - 1), b = at(i), c = at(i + 1), d = at(i + 2);
    for (final t in const [0.0, .25, .5, .75]) {
      line.add(
        (b * 2 +
                (c - a) * t +
                (a * 2 - b * 5 + c * 4 - d) * t * t +
                (b * 3 - a - c * 3 + d) * t * t * t) /
            2,
      );
    }
  }
  return line..add(at(points.length - 1));
}

/// An olive tree: a loose silver crown on a short dark stem.
void _olive(Path dark, Path light, Random random, double x, double y, double r) {
  for (var i = 0; i < 3; i++) {
    final at = Offset(
      x + (random.nextDouble() - .5) * r * 1.1,
      y - r * .9 + (random.nextDouble() - .5) * r * .9,
    );
    dark.addOval(Rect.fromCenter(center: at, width: r * 1.5, height: r * 1.25));
    if (i == 0) {
      light.addOval(
        Rect.fromCenter(
          center: at + Offset(r * .15, -r * .3),
          width: r * .9,
          height: r * .5,
        ),
      );
    }
  }
  dark.addRect(Rect.fromLTWH(x - r * .1, y - r * .5, r * .2, r * .6));
}

/// A bush of the river bed: upright leaves fanning out of one root.
void _bush(
  Canvas canvas,
  Random random,
  double x,
  double y,
  double r,
  int dark,
  int light,
) {
  final low = Path(), high = Path();
  for (var i = 0; i < 20 + r * 1.1; i++) {
    final a = -pi / 2 + (random.nextDouble() - .5) * 1.5;
    final l = r * (.55 + random.nextDouble() * .75), w = 1 + r * .045;
    final root = Offset(
      x + (random.nextDouble() - .5) * r * 1.5,
      y - random.nextDouble() * r * .3,
    );
    final tip = root + Offset(cos(a) * l, sin(a) * l),
        side = Offset(-sin(a) * w, cos(a) * w);
    final middle = Offset.lerp(root, tip, .5)!;
    (i % 5 < 3 ? low : high).addPolygon([root, middle + side, tip, middle - side], true);
  }
  low.addOval(Rect.fromCenter(center: Offset(x, y - r * .4), width: r * 1.8, height: r));
  canvas
    ..drawPath(low, fillOf(dark))
    ..drawPath(high, fillOf(light));
}

/// The three old arches near Nebi Huri with the river low between them.
void _bridge(Canvas canvas, Random random) {
  void patch(int color, _Points shape) => canvas.drawPath(polygon(shape), fillOf(color));
  final openings = [
    for (final (i, arch) in _arches.indexed)
      polygon([
        ..._jambs[i].$1,
        for (final at in _round(arch)) (at.dx, at.dy),
        ..._jambs[i].$2,
      ]),
  ];

  // What is seen through the arches: the far bank, the reeds and the water.
  for (final (i, opening) in openings.indexed) {
    canvas
      ..save()
      ..clipPath(opening);
    patch(0xCDBE9C, const [(190, 260), (810, 260), (810, 430), (190, 430)]);
    if (i == 0) {
      patch(0x8E9A45, const [(230, 260), (300, 260), (300, 318), (262, 321), (230, 318)]);
      patch(0xB59A74, const [(230, 334), (300, 338), (300, 356), (230, 352)]);
      patch(0x54443F, const [
        (219, 374),
        (232, 352),
        (262, 354),
        (300, 350),
        (300, 386),
        (262, 382),
      ]);
      _bush(canvas, random, 262, 316, 16, 0x3E6B3C, 0x7C9A3E);
      _bush(canvas, random, 284, 314, 14, 0x3E6B3C, 0x7C9A3E);
      _bush(canvas, random, 261, 353, 7, 0x6E8440, 0x9AA94E);
    } else if (i == 1) {
      patch(0xA3A44A, const [(420, 260), (520, 260), (520, 314), (470, 318), (420, 314)]);
      patch(0xB9A06E, const [(420, 339), (520, 342), (520, 360), (420, 362)]);
      patch(0x86A24A, const [(420, 361), (520, 356), (520, 366), (420, 370)]);
      patch(0xD9D2C0, const [(420, 371), (520, 368), (520, 380), (420, 380)]);
      patch(0x54443F, const [
        (400, 398),
        (421, 377),
        (470, 380),
        (520, 384),
        (520, 398),
        (440, 392),
      ]);
      patch(0x9FC3C4, const [(424, 398), (520, 395), (520, 406), (424, 406)]);
      _bush(canvas, random, 478, 300, 15, 0x3E6B3C, 0x7C9A3E);
      _bush(canvas, random, 470, 340, 19, 0x3E6440, 0x6E8E4C);
      _bush(canvas, random, 490, 338, 20, 0x3E6440, 0x6E8E4C);
      _bush(canvas, random, 433, 360, 7, 0x6E8440, 0x9AA94E);
      _bush(canvas, random, 490, 357, 6, 0x6E8440, 0x9AA94E);
    } else {
      patch(0xB5A06E, const [(690, 282), (810, 282), (810, 306), (690, 302)]);
      patch(0x9FC3C4, const [
        (655, 362),
        (690, 360),
        (740, 372),
        (770, 377),
        (730, 384),
        (655, 390),
      ]);
      patch(0xD6E4DC, const [(664, 366), (700, 368), (738, 376), (700, 376), (664, 372)]);
      patch(0x86A24A, const [
        (655, 391),
        (720, 383),
        (810, 378),
        (810, 396),
        (720, 402),
        (655, 402),
      ]);
      patch(0xE3DAC4, const [(724, 354), (810, 368), (810, 376), (766, 374), (730, 362)]);
      for (var k = 0; k < 11; k++) {
        _bush(
          canvas,
          random,
          672 + k * 13,
          361 + k * .6,
          12 + k * 1.6,
          0x3F7A3C,
          0x86AE48,
        );
      }
      patch(0x7FAAB4, const [(655, 402), (700, 410), (704, 418), (655, 418)]);
      patch(0x54443F, const [(690, 409), (740, 402), (810, 396), (810, 418), (704, 418)]);
      _bush(canvas, random, 710, 318, 6, 0x4C7040, 0x7C9A3E);
      _bush(canvas, random, 724, 317, 7, 0x4C7040, 0x7C9A3E);
    }
    canvas.restore();
  }

  // The front wall, laid in uneven courses that follow the road.
  final front = Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(
      polygon([
        ..._edge,
        (804, 420),
        (640, 420),
        (540, 416),
        (517, 404),
        (400, 396),
        (292, 390), //
        (219, 376), (150, 374), (60, 372), (40, 330), (52, 306),
      ]),
      Offset.zero,
    );
  for (final opening in openings) {
    front.addPath(opening, Offset.zero);
  }
  canvas
    ..drawPath(front, fillOf(0xD8C3A0))
    ..save()
    ..clipPath(front);
  const tones = [0xCDB08A, 0xE0CDAB, 0xD3B895, 0xE8D9BC, 0xC2A27F, 0xDBC5A2, 0xCFBCA0];
  final blocks = [for (final _ in tones) Path()], gaps = <Offset>[];
  for (var row = 0; row < 14; row++) {
    for (var x = 60.0 + random.nextDouble() * 12; x < 806;) {
      final rough = x < 200;
      final w = (rough ? 6 : 9) + random.nextDouble() * (rough ? 8 : 15);
      final h = 9.5 + (random.nextDouble() - .5) * (rough ? 5 : 2);
      var top = 250.0;
      for (var k = 1; k < _edge.length; k++) {
        final (x0, y0) = _edge[k - 1];
        final (x1, y1) = _edge[k];
        if (x >= x0 && x <= x1) top = y0 + (y1 - y0) * (x - x0) / (x1 - x0);
      }
      final y = top + 8 + row * 10.0;
      final j = random.nextDouble() * 1.6;
      blocks[random.nextInt(tones.length)].addPolygon([
        Offset(x + j, y),
        Offset(x + w - 1, y + j * .6),
        Offset(x + w - 1.2 - j * .4, y + h - 1),
        Offset(x, y + h - 1.4 + j * .3),
      ], true);
      if (random.nextInt(5) == 0) {
        gaps.addAll([Offset(x + j, y + h), Offset(x + w * .8, y + h - .4)]);
      }
      x += w;
    }
  }
  for (final (i, path) in blocks.indexed) {
    canvas.drawPath(path, fillOf(tones[i]));
  }
  canvas
    ..drawPoints(PointMode.lines, gaps, lineOf(0x957660, 1.6))
    ..restore();
  // The two hollow niches over the piers.
  for (final (l, r, top, foot) in const [
    (330.0, 350.0, 264.0, 306.0), (558.0, 587.0, 273.0, 325.0), //
  ]) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(l, foot - 3)
          ..lineTo(l + 1, top + 11)
          ..quadraticBezierTo(l + 4, top, (l + r) / 2, top)
          ..quadraticBezierTo(r - 1, top + 1, r, top + 13)
          ..lineTo(r + 1, foot)
          ..close(),
        fillOf(0xC9A47E),
      )
      ..drawPath(
        Path()
          ..moveTo(l + 2, top + 12)
          ..quadraticBezierTo(l + 5, top + 1, (l + r) / 2, top)
          ..quadraticBezierTo(r - 1, top + 1, r, top + 13)
          ..lineTo(r + 1, foot)
          ..lineTo(r - 3, foot - 2)
          ..lineTo(r - 6, foot - 20)
          ..lineTo(r - 8, top + 15)
          ..lineTo(l + 6, top + 9)
          ..close(),
        fillOf(0x9A735A),
      )
      ..drawLine(
        Offset(l + 3, foot - 15),
        Offset(r - 9, foot - 14),
        lineOf(0xB08A68, 1.2),
      )
      ..drawLine(
        Offset(l + 3, foot - 26),
        Offset(r - 11, foot - 25),
        lineOf(0xB08A68, 1.2),
      );
  }

  // The vaults in shade, then the ring of dressed stones round every arch.
  for (final (i, arch) in _arches.indexed) {
    final vault = polygon([
      ..._jambs[i].$1,
      for (final at in _round(arch).take(21)) (at.dx, at.dy),
      ..._vaults[i],
    ]);
    canvas
      ..drawPath(vault, fillOf(0x5E433D))
      ..save()
      ..clipPath(vault);
    final courses = <Offset>[];
    final r = vault.getBounds();
    for (var k = 0; k < 34; k++) {
      final at = Offset(
        r.left + random.nextDouble() * r.width,
        r.top + random.nextDouble() * r.height,
      );
      courses.addAll([at, at + Offset(8 + random.nextDouble() * 8, -2)]);
    }
    canvas
      ..drawPoints(PointMode.lines, courses, lineOf(0x7B5A4C, 1.6))
      ..drawRect(
        Rect.fromLTRB(r.left, r.bottom - 26, r.right, r.bottom),
        Paint()..color = const Color(0x55302A30),
      )
      ..restore();

    final width = const [9.5, 10.5, 14.0][i];
    final outer = <Offset>[], inner = _round(arch);
    for (var k = 0; k < inner.length; k++) {
      final d = inner[min(k + 1, inner.length - 1)] - inner[max(k - 1, 0)];
      outer.add(inner[k] + Offset(d.dy, -d.dx) / d.distance * width);
    }
    canvas.drawPath(
      Path()..addPolygon([...inner, ...outer.reversed], true),
      fillOf(0xDCD6C6),
    );
    final joints = <Offset>[];
    for (var k = 0; k < inner.length - 1; k++) {
      if (k.isEven) joints.addAll([inner[k], outer[k]]);
    }
    canvas
      ..drawPoints(PointMode.lines, joints, lineOf(0xA59C8E, 1.1))
      ..drawPath(Path()..addPolygon(outer, false), lineOf(0x9A6E50, 1.5))
      ..drawPath(Path()..addPolygon(inner, false), lineOf(0xF4EEDC, 1.6));
  }

  // The two round piers that part the water. Their courses curve with the drum, and on
  // the right each of them grows into the foot of the next arch.
  for (final (l, r, top, foot, cap, rough, flank)
      in const <(double, double, double, double, double, double, _Points)>[
        (
          292,
          374,
          318,
          393,
          12,
          28,
          [
            (366, 316),
            (386, 312),
            (388, 322),
            (396, 347),
            (401, 371),
            (404, 393),
            (384, 399),
            (366, 400),
          ],
        ),
        (
          516,
          612,
          338,
          410,
          9,
          21,
          [
            (600, 334),
            (631, 330),
            (631, 358),
            (637, 391),
            (645, 417),
            (620, 419),
            (600, 418),
          ],
        ),
      ]) {
    final middle = (l + r) / 2, wide = (r - l) / 2, bulge = wide * .13;
    // How far a course at this place on the drum hangs below its ends.
    double hang(double x) => bulge * sqrt(max(0, 1 - pow((x - middle) / wide, 2)));
    Path course(double from, double to) {
      final path = Path()..moveTo(l, from);
      for (var x = l; x <= r; x += 4) {
        path.lineTo(x, from + hang(x));
      }
      path.lineTo(r, from);
      path.lineTo(r, to);
      for (var x = r; x >= l; x -= 4) {
        path.lineTo(x, to + hang(x));
      }
      return path
        ..lineTo(l, to)
        ..close();
    }

    patch(0xE6D8BC, flank);
    canvas
      ..save()
      ..clipPath(polygon(flank));
    final beds = <Offset>[];
    for (var y = top + 6; y < foot + 20; y += 10) {
      beds.addAll([Offset(r - 10, y + 2), Offset(r + 40, y - 3)]);
      for (var x = r - 6; x < r + 36; x += 13) {
        beds.addAll([Offset(x + y % 7, y), Offset(x + y % 7, y + 9)]);
      }
    }
    canvas
      ..drawPoints(PointMode.lines, beds, lineOf(0xCBB797, 1))
      ..restore();
    final body = course(top, foot);
    canvas
      ..drawPath(body, fillOf(0xE9DCC2))
      ..save()
      ..clipPath(body);
    final dark = Path(), light = Path(), pits = Path(), seams = <Offset>[];
    for (var y = top + cap, row = 0; y < foot; y += 10, row++) {
      for (var x = l; x < r - 1; x += 4) {
        seams.addAll([Offset(x, y + hang(x)), Offset(x + 4, y + hang(x + 4))]);
      }
      // Blocks narrow towards the sides, as the drum turns away.
      for (var a = .12 + (row.isEven ? 0 : .17); a < pi; a += .34) {
        final x0 = middle - cos(a) * wide, x1 = middle - cos(min(pi, a + .34)) * wide;
        seams.addAll([Offset(x0, y + hang(x0)), Offset(x0, y + 10 + hang(x0))]);
        final block = [
          Offset(x0, y + hang(x0)),
          Offset(x1, y + hang(x1)),
          Offset(x1, y + 10 + hang(x1)),
          Offset(x0, y + 10 + hang(x0)),
        ];
        if (y < top + cap + rough) {
          (random.nextBool() ? dark : light).addPolygon(block, true);
          if (random.nextInt(5) < 3) {
            pits.addPolygon([
              Offset.lerp(block[3], block[0], .3)!,
              Offset.lerp(block[2], block[1], .15 + random.nextDouble() * .4)!,
              Offset.lerp(block[2], block[3], .1)!,
              Offset.lerp(block[3], block[2], .2)!,
            ], true);
          }
        } else if (random.nextInt(4) == 0) {
          light.addPolygon(block, true);
        }
      }
    }
    canvas
      ..drawPath(light, fillOf(0xDCC8A6))
      ..drawPath(dark, fillOf(0xC4A07C))
      ..drawPath(pits, fillOf(0x8A6652))
      ..drawPoints(PointMode.lines, seams, lineOf(0xC2AF92, 1));
    // The side of the drum turned from the sun, in three steps, and its wet foot.
    for (final w in const [.06, .15, .28]) {
      canvas.drawRect(
        Rect.fromLTRB(l, top, l + (r - l) * w, foot + bulge),
        Paint()..color = const Color(0x33755A50),
      );
    }
    canvas
      ..drawPath(course(foot - 8, foot), Paint()..color = const Color(0x55857A6E))
      ..restore()
      // The grey ring of stones on top, and the flat top seen a little from above.
      ..drawPath(course(top, top + cap), fillOf(0xB3AA9C));
    final slots = <Offset>[];
    for (var a = .3; a < pi; a += .4) {
      final x = middle - cos(a) * wide;
      slots.addAll([Offset(x, top + hang(x)), Offset(x, top + cap + hang(x))]);
    }
    canvas
      ..drawPoints(PointMode.lines, slots, lineOf(0x8C8377, 1.2))
      ..drawPath(
        Path()
          ..moveTo(l, top)
          ..quadraticBezierTo(l + wide * .3, top - 5, middle, top - 5)
          ..lineTo(r + 6, top - 5)
          ..lineTo(r, top)
          ..quadraticBezierTo(middle, top + bulge * 2, l, top)
          ..close(),
        fillOf(0xF3E9D2),
      );
  }

  // The abutment on the right bank, in shade, with its stepped buttress.
  final flank = polygon(const [
    (803, 283),
    (860, 298),
    (960, 329),
    (1100, 372),
    (1100, 420),
    (884, 420),
    (803, 418), //
  ]);
  canvas
    ..drawPath(flank, fillOf(0x8C6A56))
    ..save()
    ..clipPath(flank);
  final knots = <Offset>[], specks = <Offset>[];
  for (var i = 0; i < 340; i++) {
    final x = 805 + random.nextDouble() * 290, y = 288 + random.nextDouble() * 130;
    if (x > 884 && y > 366) continue;
    (i.isEven ? knots : specks).addAll([
      Offset(x, y),
      Offset(x + 3 + random.nextDouble() * 4, y + 1),
    ]);
  }
  canvas
    ..drawPoints(PointMode.lines, knots, lineOf(0x64473E, 2.2))
    ..drawPoints(PointMode.lines, specks, lineOf(0xAE8B70, 2));
  for (var row = 0; row < 9; row++) {
    canvas.drawLine(
      Offset(884, 367 + row * 6),
      Offset(1100, 377 + row * 6),
      lineOf(row.isEven ? 0xE3D0AE : 0x584038, 2.6),
    );
  }
  canvas.restore();
  patch(0xA47D62, const [
    (805, 340), (860, 350), (862, 361), (868, 361), (869, 372), (874, 373), (875, 392), //
    (880, 393), (881, 418), (805, 418),
  ]);
  for (var i = 0; i < 26; i++) {
    final x = 806 + (i % 6) * 9.6, y = 348 + (i ~/ 6) * 13.5 + (i % 6) * 1.2;
    canvas.drawRect(
      Rect.fromLTWH(x, y, 8.6, 12),
      fillOf(const [0x92694F, 0xB58D6E, 0x84604C, 0xA8856C][random.nextInt(4)]),
    );
  }
  patch(0xF1E3C6, const [
    (805, 339), (862, 346), (876, 350), (877, 359), (885, 360), (886, 418), (881, 418), //
    (880, 393),
    (875, 392),
    (874, 373),
    (869, 372),
    (868, 361),
    (861, 360),
    (859, 352),
    (805, 343),
  ]);

  // The white roadway, seen from above where it comes down to the right.
  patch(0xEEE9DA, const [
    (52, 298),
    (110, 281),
    (160, 269),
    (200, 261),
    (240, 255),
    (300, 250),
    (400, 248.6), //
    (480, 246.6),
    (560, 250.6),
    (640, 254),
    (720, 260),
    (780, 264),
    (830, 270),
    (900, 282),
    (960, 300), (1100, 340), (1100, 374), (960, 329), (860, 298), (804, 284), (760, 274),
    (700, 262.6), (640, 258), (560, 254), (480, 250), (400, 252), (300, 254), (240, 259),
    (200, 265), (160, 273), (110, 285), (60, 298),
  ]);
  patch(0xD3D2C8, const [
    (720, 262),
    (780, 266),
    (830, 272),
    (900, 284),
    (960, 302),
    (1100, 342),
    (1100, 352), //
    (960, 312), (880, 288), (800, 272),
  ]);
  final slabs = <Offset>[];
  for (var x = 740.0; x < 1090; x += 14) {
    final y = 264 + max(0, x - 760) * .2;
    slabs.addAll([Offset(x, y + 2), Offset(x + 12, y + 4 + (x - 740) * .07)]);
  }
  canvas.drawPoints(PointMode.lines, slabs, lineOf(0xC2BFB2, 1.4));
  final teeth = <Offset>[];
  for (var x = 80.0; x < 800; x += 7) {
    var y = 250.0;
    for (var k = 1; k < _edge.length; k++) {
      final (x0, y0) = _edge[k - 1];
      final (x1, y1) = _edge[k];
      if (x >= x0 && x <= x1) y = y0 + (y1 - y0) * (x - x0) / (x1 - x0);
    }
    teeth.addAll([Offset(x, y + 3.4), Offset(x + 4.6, y + 3.4)]);
  }
  canvas.drawPoints(PointMode.lines, teeth, lineOf(0x8A5F49, 2.6));
}

/// The first rain over Efrin: olive groves in rows on the white chalk hills, the orchards
/// below them, and a farmer taking his olives home over the old bridge.
void efrin(Canvas canvas) {
  // Seen only in the hairlines between the shapes.
  drawGround(canvas, 0xA99A78, -60);
  final random = Random(23);
  canvas.drawRect(const Rect.fromLTRB(-900, -2400, 900, 0), fillOf(0xF1E2A6));
  // The rain clouds moving off, bank over bank, with a pale break of light under them.
  for (final (color, low, swell) in const [
    (0xB9BFA4, -424.0, 9.0), (0x80958F, -438.0, 14.0), (0x5F777C, -470.0, 18.0), //
    (0x4C626B, -600.0, 26.0), (0x40545E, -770.0, 30.0), (0x354751, -960.0, 34.0),
  ]) {
    final cloud = Path()..moveTo(-960, -2400);
    cloud.lineTo(-960, low);
    var x = -960.0;
    while (x < 960) {
      final w = 110 + random.nextDouble() * 130;
      final y = low - swell * random.nextDouble();
      cloud.quadraticBezierTo(x + w * .5, y + swell * 1.6, x + w, y);
      x += w;
    }
    cloud
      ..lineTo(x, -2400)
      ..close();
    canvas.drawPath(cloud, fillOf(color));
  }
  drawBirds(canvas, const Color(0xFFF2EFDC), const [
    (236, -474, 24), (270, -490, 19), (204, -492, 17), //
  ]);
  // From here the numbers are those of the photograph, 960 by 642.
  canvas
    ..save()
    ..scale(1.25)
    ..translate(-480, -400);
  void patch(int color, _Points shape) => canvas.drawPath(polygon(shape), fillOf(color));

  // The chalk hills.
  const ridge = [
    (-140.0, 28.0),
    (0.0, 34.0),
    (60.0, 37.0),
    (120.0, 39.0),
    (160.0, 42.0),
    (200.0, 45.0), //
    (240.0, 50.0),
    (280.0, 54.0),
    (340.0, 54.0),
    (370.0, 53.0),
    (420.0, 57.0),
    (480.0, 61.0),
    (540.0, 65.0),
    (600.0, 71.0),
    (640.0, 72.0),
    (700.0, 69.0),
    (760.0, 67.0),
    (960.0, 70.0),
    (1100.0, 68.0),
  ];
  final hills = polygon([...ridge, (1100, 210), (-140, 210)]);
  canvas
    ..drawPath(hills, fillOf(0xEDE6D3))
    ..save()
    ..clipPath(hills);
  patch(0xCB9A76, const [
    (-140, 28),
    (0, 34),
    (120, 39),
    (240, 50),
    (300, 56),
    (290, 62),
    (240, 60),
    (180, 58), //
    (110, 46), (0, 41), (-140, 38),
  ]);
  patch(0xDDBB97, const [
    (110, 46),
    (180, 58),
    (240, 60),
    (300, 60),
    (330, 74),
    (290, 82),
    (230, 76),
    (170, 66),
    (120, 56), //
  ]);
  patch(0xE0C6A4, const [
    (300, 60),
    (480, 63),
    (600, 72),
    (640, 74),
    (600, 84),
    (520, 82),
    (480, 88),
    (400, 78),
    (330, 72), //
  ]);
  patch(0xDDBB97, const [
    (690, 71),
    (760, 69),
    (960, 72),
    (1100, 70),
    (1100, 84),
    (960, 82),
    (860, 80),
    (740, 74), //
  ]);
  patch(0xD9C5A2, const [
    (-140, 124), (0, 126), (120, 134), (330, 146), (330, 170), (-140, 170), //
  ]);
  patch(0xDFD2B6, const [
    (300, 90), (480, 92), (520, 130), (470, 140), (380, 134), (310, 122), //
  ]);
  // The gullies the rain has cut in the chalk, each running down to the valley.
  final cuts = Path(), rims = Path();
  void gully(double x0, double y0, double x1, double y1, double w) {
    final d = Offset(x1 - x0, y1 - y0), n = Offset(-d.dy, d.dx) / d.distance;
    final a = Offset(x0, y0), bend = (random.nextDouble() - .5) * 9;
    final m1 = a + d * .35 + n * bend, m2 = a + d * .7 - n * bend * .6;
    cuts.addPolygon([
      a,
      m1 + n * w,
      m2 + n * w * .8,
      a + d,
      m2 - n * w * .4,
      m1 - n * w * .3,
    ], true);
    rims.addPolygon([
      a - n,
      m1 - n * (w * .9),
      m2 - n * w,
      a + d,
      m2 - n * w * .4,
      m1 - n * w * .3,
    ], true);
  }

  for (final (x0, y0, x1, y1, w) in const [
    (8.0, 48.0, 30.0, 78.0, 3.0),
    (30.0, 44.0, 6.0, 72.0, 3.0),
    (44.0, 46.0, 60.0, 80.0, 4.0), //
    (70.0, 46.0, 84.0, 74.0, 4.0),
    (100.0, 46.0, 82.0, 78.0, 4.0),
    (98.0, 56.0, 60.0, 82.0, 3.0),
    (112.0, 60.0, 90.0, 84.0, 3.0),
    (82.0, 74.0, 112.0, 88.0, 3.0),
    (118.0, 66.0, 150.0, 92.0, 4.0),
    (140.0, 66.0, 170.0, 88.0, 4.0),
    (160.0, 72.0, 176.0, 90.0, 3.0),
    (190.0, 78.0, 168.0, 92.0, 3.0),
    (222.0, 62.0, 260.0, 86.0, 4.0),
    (240.0, 62.0, 278.0, 80.0, 3.0),
    (284.0, 72.0, 262.0, 94.0, 3.0),
    (-20.0, 46.0, -50.0, 80.0, 4.0),
    (-60.0, 44.0, -90.0, 84.0, 4.0),
    (-100.0, 44.0, -70.0, 90.0, 4.0),
    (600.0, 76.0, 636.0, 98.0, 4.0),
    (626.0, 80.0, 650.0, 100.0, 4.0),
    (706.0, 72.0, 668.0, 104.0, 5.0),
    (690.0, 74.0, 662.0, 98.0, 4.0),
    (728.0, 76.0, 676.0, 110.0, 4.0),
    (752.0, 76.0, 690.0, 114.0, 4.0),
    (772.0, 84.0, 700.0, 124.0, 4.0),
    (800.0, 100.0, 750.0, 122.0, 4.0),
    (806.0, 100.0, 850.0, 148.0, 4.0),
    (820.0, 104.0, 870.0, 142.0, 4.0),
    (840.0, 90.0, 900.0, 112.0, 4.0),
    (850.0, 118.0, 880.0, 150.0, 3.0),
    (880.0, 118.0, 920.0, 150.0, 4.0),
    (900.0, 122.0, 950.0, 146.0, 4.0),
    (700.0, 118.0, 740.0, 146.0, 3.0),
    (660.0, 112.0, 716.0, 142.0, 4.0),
    (520.0, 94.0, 580.0, 116.0, 3.0),
    (540.0, 86.0, 600.0, 104.0, 3.0),
    (560.0, 102.0, 640.0, 128.0, 3.0),
    (610.0, 120.0, 690.0, 146.0, 3.0),
    (500.0, 100.0, 540.0, 126.0, 3.0),
    (1000.0, 84.0, 1040.0, 130.0, 4.0),
    (1040.0, 84.0, 1080.0, 120.0, 4.0),
    (980.0, 110.0, 1010.0, 146.0, 4.0),
  ]) {
    gully(x0, y0, x1, y1, w);
  }
  canvas
    ..drawPath(cuts, fillOf(0xB9B4A6))
    ..drawPath(rims, fillOf(0xFBF7EA));
  patch(0x9C8A74, const [
    (642, 88),
    (662, 96),
    (688, 86),
    (676, 100),
    (664, 114),
    (654, 100),
  ]);
  // Dark scrub that holds to the chalk.
  final scrub = Path();
  for (final (x, y, w) in const [
    (596.0, 79.0, 9.0), (626.0, 73.0, 10.0), (645.0, 86.0, 10.0), (662.0, 98.0, 24.0), //
    (690.0, 75.0, 20.0), (758.0, 72.0, 14.0), (775.0, 69.0, 10.0), (767.0, 85.0, 10.0),
    (800.0, 73.0, 8.0), (812.0, 84.0, 8.0), (834.0, 85.0, 14.0), (715.0, 112.0, 24.0),
    (697.0, 123.0, 11.0), (651.0, 113.0, 9.0), (652.0, 134.0, 12.0), (856.0, 92.0, 22.0),
    (872.0, 86.0, 12.0), (897.0, 98.0, 24.0), (855.0, 110.0, 14.0), (875.0, 111.0, 14.0),
    (897.0, 126.0, 10.0), (909.0, 126.0, 8.0), (938.0, 104.0, 20.0), (886.0, 117.0, 7.0),
    (939.0, 144.0, 13.0), (755.0, 100.0, 12.0), (510.0, 97.0, 8.0), (484.0, 89.0, 10.0),
    (532.0, 96.0, 10.0), (395.0, 64.0, 18.0), (413.0, 69.0, 8.0), (460.0, 68.0, 12.0),
    (445.0, 76.0, 12.0),
    (332.0, 58.0, 8.0),
    (28.0, 64.0, 7.0),
    (82.0, 63.0, 6.0),
    (105.0, 84.0, 9.0),
    (125.0, 61.0, 7.0), (186.0, 97.0, 6.0), (996.0, 98.0, 16.0), (1040.0, 108.0, 18.0),
  ]) {
    for (var k = 0.0; k < w; k += 3.4) {
      scrub.addOval(
        Rect.fromLTWH(x - w / 2 + k, y - 3.6 + random.nextDouble() * 2, 6, 4.6),
      );
    }
  }
  canvas
    ..drawPath(scrub, fillOf(0x3C5647))
    ..restore();

  // The groves: row beside row on the slope, and close together at its foot.
  final dark = Path(), light = Path(), cast = Path();
  void olive(double x, double y, double r) {
    cast.addOval(
      Rect.fromCenter(center: Offset(x - r * .7, y + .3), width: r * 2.4, height: r * .7),
    );
    _olive(dark, light, random, x, y, r);
  }

  for (var i = 0; i < ridge.length - 1; i++) {
    final (x0, y0) = ridge[i];
    final (x1, y1) = ridge[i + 1];
    for (var x = x0; x < x1; x += 5.2) {
      _olive(dark, light, random, x, y0 + (y1 - y0) * (x - x0) / (x1 - x0) + 1.4, 3.9);
    }
  }
  for (final (x0, y0, x1, y1) in const [
    (290.0, 66.0, 298.0, 84.0),
    (309.0, 67.0, 316.0, 96.0),
    (325.0, 70.0, 329.0, 104.0), //
    (342.0, 66.0, 345.0, 106.0), (356.0, 70.0, 360.0, 108.0), (371.0, 74.0, 379.0, 114.0),
    (386.0, 78.0, 393.0, 118.0), (401.0, 88.0, 411.0, 122.0), (413.0, 82.0, 427.0, 122.0),
    (428.0, 84.0, 445.0, 126.0), (443.0, 88.0, 460.0, 126.0), (456.0, 86.0, 480.0, 128.0),
    (470.0, 86.0, 496.0, 128.0),
  ]) {
    for (var t = 0.0; t <= 1; t += 5.2 / (y1 - y0)) {
      olive(x0 + (x1 - x0) * t + random.nextDouble(), y0 + (y1 - y0) * t, 3.7 + t * 1.5);
    }
  }
  for (final (x, y) in const [
    (129.0, 54.0),
    (137.0, 58.0),
    (142.0, 51.0),
    (148.0, 54.0),
    (154.0, 48.0),
    (155.0, 60.0), //
    (171.0, 48.0),
    (169.0, 63.0),
    (174.0, 61.0),
    (188.0, 67.0),
    (200.0, 74.0),
    (206.0, 68.0),
    (214.0, 79.0),
    (224.0, 84.0),
    (230.0, 76.0),
    (240.0, 86.0),
    (253.0, 90.0),
    (264.0, 92.0),
    (278.0, 97.0),
    (292.0, 101.0),
    (310.0, 101.0),
    (240.0, 80.0),
    (186.0, 52.0),
    (204.0, 47.0),
    (252.0, 52.0),
    (260.0, 55.0),
    (275.0, 58.0),
    (44.0, 98.0),
    (24.0, 100.0),
    (72.0, 91.0),
    (63.0, 86.0), (82.0, 97.0), (100.0, 96.0), (40.0, 85.0), (500.0, 74.0), (514.0, 74.0),
    (528.0, 80.0),
    (546.0, 80.0),
    (556.0, 78.0),
    (570.0, 82.0),
    (580.0, 80.0),
    (492.0, 80.0),
  ]) {
    olive(x, y, 3.3);
  }
  // The young trees between the rows and the windbreak, and thinly over the bare ground.
  for (var i = 0; i < 70; i++) {
    final x = 230 + random.nextDouble() * 270;
    olive(x, 108 + (x - 230) * .06 + random.nextDouble() * 20, 3.8);
  }
  for (var i = 0; i < 46; i++) {
    final x = 480 + random.nextDouble() * 150;
    olive(x, 72 + (x - 480) * .06 + random.nextDouble() * 16, 2.5);
  }
  for (var x = 850.0; x < 1090; x += 14) {
    for (var k = 0; k < 4; k++) {
      olive(x + k * 1.2, 77 + k * 3.4, 2.8);
    }
  }
  for (var row = 0; row < 8; row++) {
    for (var x = -136.0 + row * 4; x < 200 + row * 24; x += 9.4) {
      final y = 103 + row * 5.6 + max(0, x) * .026 + random.nextDouble() * 2.4;
      if (row > 5 && x < 110) continue;
      if (random.nextInt(9) != 0) olive(x + random.nextDouble() * 3, y, 4.6 + row * .22);
    }
  }
  for (var x = -136.0; x < 120; x += 8) {
    olive(x, 141 + x * .02 + random.nextDouble() * 2, 3);
  }
  canvas
    ..drawPath(cast, fillOf(0xB3AA98))
    ..drawPath(dark, fillOf(0x4B6A5A))
    ..drawPath(light, fillOf(0x93AB8C));

  // The ploughed field, dark from the rain, and the trees along its far side.
  patch(0xBE9A7E, const [
    (-140, 148),
    (0, 152),
    (100, 152),
    (320, 163),
    (480, 176),
    (700, 181),
    (860, 190),
    (960, 193), //
    (1100, 196), (1100, 300), (-140, 300),
  ]);
  patch(0xD3B596, const [
    (-140, 156),
    (60, 158),
    (240, 160),
    (400, 176),
    (640, 190),
    (860, 202),
    (1100, 206), //
    (1100, 212), (860, 208), (620, 196), (380, 184), (200, 168), (-140, 164),
  ]);
  patch(0xCDB38E, const [
    (890, 160),
    (960, 159),
    (1100, 158),
    (1100, 176),
    (960, 172),
    (900, 172),
  ]);
  final furrows = <Offset>[];
  for (var i = 0; i < 110; i++) {
    final x = -130 + random.nextDouble() * 1210;
    final y = 164 + max(0, x) * .034 + random.nextDouble() * 34;
    furrows.addAll([Offset(x, y), Offset(x + 20 + random.nextDouble() * 40, y + 1.4)]);
  }
  canvas.drawPoints(PointMode.lines, furrows, lineOf(0xA5806A, 1.2));
  void leafy(double x, double y, double w, double h, int low, int high) {
    final under = Path(), over = Path();
    for (var i = 0; i < 12 + w * .6; i++) {
      final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble());
      final at = Offset(x + cos(a) * d * w * .42, y - h * .5 + sin(a) * d * h * .4);
      final s = 2.2 + w * .07;
      under.addOval(Rect.fromCenter(center: at, width: s * 2.6, height: s * 2));
      if (i % 2 == 0) {
        over.addOval(
          Rect.fromCenter(
            center: at - Offset(-s * .3, s * .5),
            width: s * 1.5,
            height: s * .8,
          ),
        );
      }
    }
    canvas
      ..drawPath(under, fillOf(low))
      ..drawPath(over, fillOf(high));
  }

  for (var x = 688.0; x < 960; x += 15) {
    leafy(x, 178 + (x - 688) * .03, 24, x < 800 ? 26 : 18, 0x5C7A40, 0x9CAA4C);
  }
  for (var x = 505.0; x < 560; x += 12) {
    leafy(x, 174, 20, 26, 0x5C7A40, 0x9CAA4C);
  }
  leafy(512, 150, 27, 30, 0x2F5A40, 0x54804C);
  leafy(612, 152, 24, 34, 0x3F6A44, 0x6E9250);
  leafy(740, 180, 26, 26, 0x4C6A3E, 0x86984A);
  leafy(752, 152, 28, 16, 0x5C7A40, 0x86984A);
  leafy(780, 157, 23, 24, 0x2F5A40, 0x54804C);
  leafy(782, 158, 20, 8, 0x5C7A40, 0x86984A);
  leafy(834, 187, 66, 44, 0x39573A, 0x7A8A42);
  leafy(873, 158, 26, 14, 0x3F6450, 0x6C8A62);
  leafy(906, 158, 24, 10, 0x3F6450, 0x6C8A62);
  leafy(930, 160, 24, 10, 0x3F6450, 0x6C8A62);
  leafy(970, 158, 24, 12, 0x3F6450, 0x6C8A62);
  // The windbreak of cypresses.
  final spires = Path(), lit = Path();
  void cypress(double x, double top, double foot, double w) {
    spires.addPolygon([
      Offset(x, top),
      Offset(x + w * .34, top + (foot - top) * .3),
      Offset(x + w * .5, foot - 5), //
      Offset(x + w * .3, foot), Offset(x - w * .3, foot), Offset(x - w * .5, foot - 5),
      Offset(x - w * .34, top + (foot - top) * .3),
    ], true);
    lit.addPolygon([
      Offset(x + .6, top + 3),
      Offset(x + w * .3, top + (foot - top) * .4),
      Offset(x + w * .3, foot - 7), //
      Offset(x + w * .1, foot - 10),
    ], true);
  }

  for (var x = 326.0; x < 516; x += 5.4) {
    cypress(
      x,
      136 + random.nextDouble() * 13 + (x - 326) * .02,
      164 + (x - 326) * .065,
      7.6,
    );
  }
  for (final (x, top) in const [
    (553.0, 117.0),
    (563.0, 122.0),
    (571.0, 126.0),
    (585.0, 116.0),
    (595.0, 116.0),
    (604.0, 140.0), //
    (614.0, 142.0),
    (622.0, 124.0),
    (630.0, 124.0),
    (638.0, 136.0),
    (647.0, 139.0),
    (655.0, 140.0),
    (666.0, 137.0),
    (674.0, 146.0),
    (681.0, 148.0),
    (578.0, 146.0),
    (558.0, 148.0),
    (548.0, 150.0),
  ]) {
    cypress(x, top, 176 + (x - 550) * .035, 10);
  }
  canvas
    ..drawPath(spires, fillOf(0x213F3A))
    ..drawPath(lit, fillOf(0x3A5E4C));

  // The young orchard along the river, tree after tree, down to the bridge.
  patch(0x8E9A4C, const [
    (-140, 210),
    (200, 206),
    (500, 214),
    (720, 232),
    (840, 226),
    (960, 250),
    (1100, 262), //
    (1100, 352),
    (960, 306),
    (780, 268),
    (560, 256),
    (300, 256),
    (140, 280),
    (60, 300),
    (-140, 300),
  ]);
  patch(0xC7B48C, const [
    (-140, 252),
    (30, 240),
    (150, 246),
    (320, 238),
    (340, 246),
    (200, 262),
    (60, 292),
    (-140, 300), //
  ]);
  patch(0xB7B06A, const [
    (690, 246),
    (800, 244),
    (960, 262),
    (1100, 276),
    (1100, 340),
    (900, 282),
    (780, 264), //
  ]);
  for (var row = 0; row < 3; row++) {
    for (var x = -130.0 + row * 7; x < 720 - row * 40; x += 11.5) {
      final top = 181 + max(0, x - 80) * .052;
      final foot = top + 38 + row * 13 - max(0, x - 300) * .02;
      final yellow = random.nextInt(4) == 0;
      if (row == 2 && x > 40 && x < 330 && random.nextInt(3) != 0) continue;
      final h =
          (row == 0 ? 40 : 46) * (.8 + random.nextDouble() * .3) - max(0, x - 300) * .03;
      final low = Path(), high = Path();
      for (var k = 0; k < 7; k++) {
        final t = k / 7, w = 13 * (1.1 - t) + 3;
        final at = Offset(
          x + (random.nextDouble() - .5) * w * .8,
          foot - 5 - t * (h - 6),
        );
        low.addOval(Rect.fromCenter(center: at, width: w, height: 9));
        if (k.isOdd) {
          high.addOval(
            Rect.fromCenter(
              center: at + const Offset(1.6, -2),
              width: w * .55,
              height: 4,
            ),
          );
        }
      }
      canvas
        ..drawLine(Offset(x, foot), Offset(x, foot - 8), lineOf(0x5A4B3A, 1.5))
        ..drawPath(low, fillOf(yellow ? 0x7E8A3A : (row == 0 ? 0x2F5A3E : 0x3A6B3E)))
        ..drawPath(high, fillOf(yellow ? 0xB9B450 : 0x6F9A48));
    }
  }
  for (final (x, y, w, h) in const [
    (740.0, 246.0, 22.0, 34.0), (760.0, 244.0, 18.0, 26.0), (722.0, 246.0, 20.0, 34.0), //
    (780.0, 250.0, 18.0, 28.0), (800.0, 252.0, 18.0, 26.0), (850.0, 252.0, 26.0, 40.0),
    (832.0, 250.0, 18.0, 28.0), (895.0, 262.0, 34.0, 46.0), (930.0, 262.0, 24.0, 28.0),
    (955.0, 260.0, 26.0, 26.0), (990.0, 270.0, 34.0, 38.0), (1030.0, 280.0, 34.0, 40.0),
    (870.0, 262.0, 14.0, 20.0), (843.0, 272.0, 12.0, 20.0), (770.0, 262.0, 16.0, 22.0),
    (795.0, 266.0, 10.0, 18.0),
  ]) {
    leafy(x, y, w, h, 0x35603C, 0x7C9A48);
  }
  // The pump house among the trees and the shelter behind the bridge.
  canvas
    ..drawRect(const Rect.fromLTRB(150, 224, 185, 244), fillOf(0xEDE6D3))
    ..drawRect(const Rect.fromLTRB(150, 224, 160, 244), fillOf(0xC9BFAA))
    ..drawRect(const Rect.fromLTRB(153, 212, 181, 215), fillOf(0xEDE6D3))
    ..drawRect(const Rect.fromLTRB(155, 215, 157, 224), fillOf(0x8E8274))
    ..drawRect(const Rect.fromLTRB(176, 215, 178, 224), fillOf(0x8E8274))
    ..drawRect(const Rect.fromLTRB(345, 240, 365, 252), fillOf(0x4E3B38))
    ..drawRect(const Rect.fromLTRB(357, 241, 363, 252), fillOf(0xEDE6D3))
    ..drawRect(const Rect.fromLTRB(344, 239, 366, 241), fillOf(0xA9604A));

  // The river bed, the thin stream in it, and the banks.
  patch(0xDACDAE, const [
    (-140, 286),
    (0, 284),
    (66, 292),
    (60, 330),
    (120, 366),
    (230, 374),
    (420, 374),
    (804, 400), //
    (884, 416), (960, 398), (1100, 376), (1100, 1000), (-140, 1000),
  ]);
  patch(0xEFE7D2, const [
    (-140, 276),
    (0, 277),
    (84, 281),
    (76, 288),
    (0, 291),
    (-140, 292),
  ]);
  patch(0xC6AC82, const [
    (-140, 296),
    (0, 294),
    (64, 298),
    (120, 296),
    (180, 306),
    (200, 330),
    (212, 366),
    (120, 380), //
    (0, 372), (-140, 380),
  ]);
  patch(0xDCC6A0, const [
    (0, 300), (90, 300), (170, 312), (196, 340), (150, 352), (60, 344), (0, 340), //
  ]);
  _bridge(canvas, random);
  patch(0xE8E0CC, const [
    (120, 378), (219, 373), (292, 388), (310, 396), (240, 402), (140, 400), (60, 398), //
  ]);
  patch(0x8EA350, const [
    (-140, 380),
    (0, 374),
    (50, 384),
    (150, 394),
    (260, 394),
    (360, 400),
    (420, 402),
    (520, 406), //
    (500, 414), (380, 416), (260, 412), (120, 404), (0, 402), (-140, 410),
  ]);
  patch(0x9FC3C4, const [
    (-140, 398),
    (60, 398),
    (180, 401),
    (260, 399),
    (330, 402),
    (420, 400),
    (517, 399),
    (520, 405), //
    (440, 408), (330, 408), (240, 406), (120, 404), (-140, 405),
  ]);
  patch(0xDFEAE0, const [(240, 401), (300, 401), (330, 404), (280, 405), (240, 404)]);
  patch(0xDFEAE0, const [(446, 401), (500, 400), (510, 403), (460, 404)]);
  patch(0xD5C08E, const [
    (640, 420),
    (720, 417),
    (804, 417),
    (884, 417),
    (960, 398),
    (1100, 374),
    (1100, 460), //
    (960, 470), (840, 440), (700, 446), (600, 430),
  ]);

  // Stones, dry grass and the ruts of the track, with the rain still standing in them.
  final near = polygon(const [(-140, 408), (1100, 408), (1100, 760), (-140, 760)]);
  canvas
    ..save()
    ..clipPath(near);
  patch(0xCBBB98, const [
    (-140, 500),
    (120, 486),
    (360, 462),
    (560, 440),
    (640, 452),
    (560, 480),
    (300, 520), //
    (60, 556), (-140, 590),
  ]);
  patch(0xC2AC86, const [
    (-140, 640),
    (200, 580),
    (480, 520),
    (700, 480),
    (840, 462),
    (860, 480),
    (700, 520), //
    (480, 580), (300, 650), (200, 760), (-140, 760),
  ]);
  patch(0xA98C6A, const [
    (770, 520),
    (820, 492),
    (880, 478),
    (960, 470),
    (1100, 452),
    (1100, 520),
    (960, 520), //
    (860, 528),
  ]);
  patch(0xE8DEC4, const [
    (560, 760),
    (640, 650),
    (760, 590),
    (900, 552),
    (1100, 520),
    (1100, 590),
    (960, 604), //
    (820, 650), (720, 760),
  ]);
  final pebbles = Path(), chips = Path(), straw = <Offset>[], ruts = <Offset>[];
  for (var i = 0; i < 300; i++) {
    final x = -130 + random.nextDouble() * 1220, y = 412 + random.nextDouble() * 330;
    final r = .8 + random.nextDouble() * (.8 + (y - 400) * .008);
    (i.isEven ? pebbles : chips).addOval(
      Rect.fromCenter(center: Offset(x, y), width: r * 3, height: r * 1.8),
    );
    if (i % 3 == 0) ruts.addAll([Offset(x, y), Offset(x + 16 + r * 10, y - 5 - r * 2)]);
  }
  for (final (x, y, w) in const [
    (700.0, 474.0, 70.0),
    (660.0, 484.0, 40.0),
    (740.0, 520.0, 30.0),
    (756.0, 500.0, 24.0), //
    (730.0, 556.0, 44.0),
    (690.0, 572.0, 30.0),
    (606.0, 596.0, 26.0),
    (850.0, 470.0, 40.0),
    (930.0, 480.0, 40.0),
    (800.0, 450.0, 60.0),
    (900.0, 440.0, 60.0),
    (960.0, 430.0, 60.0),
    (40.0, 530.0, 60.0), (200.0, 520.0, 60.0), (120.0, 600.0, 60.0), (420.0, 620.0, 50.0),
    (520.0, 640.0, 40.0),
    (870.0, 632.0, 50.0),
    (560.0, 432.0, 60.0),
    (840.0, 540.0, 40.0),
  ]) {
    for (var k = 0; k < w * .8; k++) {
      final at = Offset(
        x + (random.nextDouble() + random.nextDouble() - 1) * w * .8,
        y + random.nextDouble() * 12,
      );
      straw.addAll([
        at,
        at + Offset((random.nextDouble() - .5) * 9, -3 - random.nextDouble() * 6),
      ]);
    }
  }
  canvas
    ..drawPoints(PointMode.lines, ruts, lineOf(0xB9A27C, 2.2))
    ..drawPath(pebbles, fillOf(0xF1EAD6))
    ..drawPath(chips, fillOf(0xAD9C80));
  for (final (x, y, w) in const [
    (300.0, 552.0, 74.0),
    (420.0, 512.0, 54.0),
    (190.0, 596.0, 90.0),
    (560.0, 496.0, 44.0), //
    (470.0, 566.0, 50.0), (80.0, 640.0, 90.0), (820.0, 590.0, 60.0),
  ]) {
    canvas
      ..drawPath(
        polygon([
          (x - w * .5, y + 3),
          (x - w * .3, y - 3),
          (x, y - 5),
          (x + w * .34, y - 7),
          (x + w * .5, y - 5), //
          (x + w * .3, y + 1), (x, y + 5), (x - w * .3, y + 7),
        ]),
        fillOf(0x8FA9AC),
      )
      ..drawPath(
        polygon([
          (x - w * .3, y + 1),
          (x, y - 3),
          (x + w * .3, y - 5),
          (x + w * .1, y),
          (x - w * .16, y + 4), //
        ]),
        fillOf(0xDCE6DA),
      );
  }
  canvas
    ..drawPoints(PointMode.lines, straw, lineOf(0xD8B46A, 1.3))
    ..restore();

  // The oleanders and tamarisks of the river bed.
  for (final (x, y, r) in const [
    (127.0, 377.0, 21.0),
    (163.0, 376.0, 25.0),
    (218.0, 428.0, 11.0),
    (6.0, 474.0, 34.0), //
    (-40.0, 480.0, 38.0), (-90.0, 484.0, 36.0), (40.0, 460.0, 28.0), (66.0, 462.0, 28.0),
    (96.0, 456.0, 32.0), (124.0, 456.0, 32.0), (152.0, 446.0, 30.0), (180.0, 440.0, 26.0),
    (280.0, 461.0, 13.0),
    (337.0, 455.0, 16.0),
    (380.0, 461.0, 19.0),
    (440.0, 459.0, 23.0),
    (456.0, 456.0, 20.0),
    (505.0, 457.0, 19.0),
    (405.0, 420.0, 11.0),
    (440.0, 422.0, 14.0),
    (482.0, 424.0, 24.0),
    (500.0, 420.0, 20.0),
    (516.0, 418.0, 20.0),
    (587.0, 420.0, 11.0),
  ]) {
    _bush(canvas, random, x, y, r, 0x355F40, 0x6E9A4A);
  }

  // A flock coming up from the water along the track, and the boy who leads it.
  for (final (i, (x, y)) in const [
    (330.0, 506.0), (352.0, 516.0), (306.0, 516.0), (374.0, 502.0), (396.0, 512.0), //
    (328.0, 528.0), (420.0, 503.0), (284.0, 528.0), (362.0, 532.0), (262.0, 520.0),
  ].indexed) {
    final fleece = i % 4 == 2 ? 0x6A5048 : 0xFAF3E0,
        face = i % 3 == 0 ? 0x4A3A38 : 0xC9A07C;
    final wool = Path();
    for (var k = 0; k < 6; k++) {
      wool.addOval(
        Rect.fromLTWH(x - 11 + k * 2.6, y - 17 + (k.isEven ? 0 : 1.4), 8.6, 10),
      );
    }
    for (final dx in const [-6.5, -3.0, 4.0, 7.0]) {
      canvas.drawLine(Offset(x + dx, y - 8), Offset(x + dx, y), lineOf(0x4A3A38, 1.8));
    }
    canvas
      ..drawPath(
        wool.shift(const Offset(.6, 1.6)),
        fillOf(i % 4 == 2 ? 0x4E3A36 : 0xCFC3AC),
      )
      ..drawPath(wool, fillOf(fleece))
      ..drawOval(Rect.fromLTWH(x + 9, y - 18, 8, 6), fillOf(face))
      ..drawOval(Rect.fromLTWH(x + 8, y - 18.6, 4, 3), fillOf(face));
  }
  canvas
    ..drawPath(
      polygon(const [
        (446, 474),
        (455, 474),
        (457, 486),
        (455.6, 508),
        (451.6, 508),
        (450.8, 492),
        (448, 508), //
        (444, 508), (444.6, 486),
      ]),
      fillOf(0x3E5A6B),
    )
    ..drawRect(const Rect.fromLTRB(444.8, 485, 456.6, 488.6), fillOf(0xB8402F))
    ..drawLine(const Offset(455, 478), const Offset(461, 486), lineOf(0x3E5A6B, 2.6))
    ..drawLine(const Offset(461, 474), const Offset(464, 508), lineOf(0x5A4038, 1.5))
    ..drawCircle(const Offset(450.6, 469.6), 3.9, fillOf(0xC98A62))
    ..drawPath(
      Path()
        ..addArc(Rect.fromCircle(center: const Offset(450.6, 469), radius: 4.5), pi, pi),
      fillOf(0x33262C),
    );

  // Home over the bridge with the olives: a man in his sash, a loaded donkey, a woman behind.
  void walker(double x, double y, int coat, int cloth, {bool skirt = false}) {
    canvas
      ..drawPath(
        polygon(
          skirt
              ? [(x - 3, y - 17), (x + 3, y - 17), (x + 5.4, y), (x - 5.4, y)]
              : [
                  (x - 3.4, y - 17),
                  (x + 3.4, y - 17),
                  (x + 3.6, y - 9),
                  (x + 4.8, y),
                  (x + 1.6, y), //
                  (x, y - 6), (x - 2, y), (x - 5, y), (x - 3.6, y - 9),
                ],
        ),
        fillOf(coat),
      )
      ..drawRect(Rect.fromLTRB(x - 3.5, y - 11.6, x + 3.5, y - 9), fillOf(cloth))
      ..drawCircle(Offset(x, y - 19.6), 2.7, fillOf(0xC98A62))
      ..drawPath(
        Path()..addArc(Rect.fromCircle(center: Offset(x, y - 20.2), radius: 3.2), pi, pi),
        fillOf(cloth),
      );
  }

  walker(566, 252, 0x4C5A48, 0xB8402F);
  final hide = fillOf(0x6C6460);
  canvas
    ..drawLine(const Offset(562, 240), const Offset(553, 239), lineOf(0x4E3B38, 1))
    ..drawOval(const Rect.fromLTRB(527, 235, 549, 245), hide)
    ..drawPath(
      polygon(const [
        (544, 241),
        (549, 230),
        (550, 224.6),
        (551.6, 229),
        (553.4, 225),
        (554, 230),
        (558.6, 236), //
        (556.4, 238.4), (552, 236), (549, 243),
      ]),
      hide,
    );
  for (final x in const [530.0, 534.0, 543.0, 547.0]) {
    canvas.drawLine(
      Offset(x, 242),
      Offset(x + (x > 540 ? .8 : -.6), 251),
      lineOf(0x6C6460, 1.8),
    );
  }
  canvas
    ..drawOval(const Rect.fromLTRB(529, 232, 540, 245), fillOf(0xD9B46E))
    ..drawOval(const Rect.fromLTRB(536, 232, 547, 245), fillOf(0xC79A54))
    ..drawOval(const Rect.fromLTRB(532, 229.4, 544, 236), fillOf(0xE6C98A));
  walker(512, 250.6, 0x9A3550, 0xF2E6C8, skirt: true);
  // Two egrets fishing in the stream.
  for (final (x, y, s) in const [(352.0, 408.0, 1.0), (366.0, 409.0, -1.0)]) {
    canvas
      ..drawLine(Offset(x, y), Offset(x, y - 7), lineOf(0x4E3B38, .9))
      ..drawLine(Offset(x + 1.6, y), Offset(x + 1.6, y - 7), lineOf(0x4E3B38, .9))
      ..drawOval(
        Rect.fromCenter(center: Offset(x, y - 9.4), width: 10, height: 5.4),
        fillOf(0xFFFDF4),
      )
      ..drawPath(
        Path()
          ..moveTo(x + 3.6 * s, y - 10)
          ..quadraticBezierTo(x + 8 * s, y - 14, x + 5 * s, y - 17)
          ..quadraticBezierTo(x + 4 * s, y - 20, x + 7.4 * s, y - 20),
        lineOf(0xFFFDF4, 1.8),
      )
      ..drawLine(
        Offset(x + 7.4 * s, y - 20),
        Offset(x + 12 * s, y - 18.6),
        lineOf(0xE0A23E, 1.2),
      );
  }
  canvas.restore();
}

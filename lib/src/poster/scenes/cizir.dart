import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Cizir: what is left of the old Tigris bridge, one great arch between two broken piers,
/// standing in the summer fields now that the river has moved away.
void cizir(Canvas canvas) {
  drawSky(canvas, 0xF3C766, 0xF8DB92, 0xFCEDC4);
  drawCloud(canvas, 330, -1010, 270, const Color(0x59FFF6DC));
  drawCloud(canvas, -390, -960, 220, const Color(0x4DFFF6DC));
  drawCloud(canvas, 420, -640, 210, const Color(0x66FFF6DC));
  drawCloud(canvas, -400, -420, 260, const Color(0x99FFF9E6));
  drawCloud(canvas, 300, -388, 190, const Color(0x80FFF9E6));
  drawBirds(canvas, const Color(0xFF6B4A2A), const [
    (120, -398, 30), (160, -414, 24), (84, -384, 22), //
  ]);
  final random = Random(1164);

  // Measured on the photograph, whose pixels are the units from here on: the crown of the
  // arch at (652, 263), its feet at 620 and 756, the piers from 443 to 918.
  canvas
    ..save()
    ..scale(1.5)
    ..translate(-680, -400);
  _hills(canvas, random);
  _plain(canvas, random);
  _farPier(canvas, random);
  _arch(canvas, random);
  _nearPier(canvas, random);
  _bushes(canvas, random);
  _meadow(canvas, random);
  canvas.restore();
}

const _stone = 0x3A342E, _under = 0x2A2623;
const _hay = 0xB9853F, _hayDim = 0x94652F, _hayLit = 0xD8A75A;
const _rubble = [0xDDBE94, 0xCDAA7E, 0xC49E72, 0xB78F63, 0x7A5B3F];
const _leaf = [0x3C5227, 0x5F7A34, 0x8DA24A];

/// Loose stones lying along the slope [lean], kept inside [within].
void _stones(
  Canvas canvas,
  Random random,
  Path within,
  int count,
  List<int> tones, {
  double lean = 0,
  double size = 5,
}) {
  final area = within.getBounds();
  canvas
    ..save()
    ..clipPath(within);
  for (var i = 0; i < count; i++) {
    final x = area.left + random.nextDouble() * area.width;
    final y = area.top + random.nextDouble() * area.height;
    final w = size * (.5 + random.nextDouble() * .8),
        h = w * (.35 + random.nextDouble() * .3);
    canvas.drawPath(
      polygon([
        (x, y), (x + w * .5, y - h + w * .5 * lean), (x + w, y + w * lean), //
        (x + w * .6, y + h * .7 + w * .6 * lean),
      ]),
      fillOf(tones[random.nextInt(tones.length)]),
    );
  }
  canvas.restore();
}

/// Short dry stalks inside [within].
void _stalks(Canvas canvas, Random random, Path within, int count, List<int> tones) {
  final area = within.getBounds();
  canvas
    ..save()
    ..clipPath(within);
  for (var i = 0; i < count; i++) {
    final x = area.left + random.nextDouble() * area.width;
    final y = area.top + random.nextDouble() * area.height;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + 2 + random.nextDouble() * 3, y - 2 - random.nextDouble() * 2),
      lineOf(tones[i % tones.length], .9),
    );
  }
  canvas.restore();
}

/// A bush of overlapping leaves, lighter towards the sun at the upper left.
void _bush(
  Canvas canvas,
  Random random,
  double x,
  double y,
  double w,
  double h,
  int count,
) {
  canvas.drawOval(
    Rect.fromCenter(center: Offset(x, y), width: w * .9, height: h * .9),
    fillOf(_leaf[0]),
  );
  for (var i = 0; i < count; i++) {
    final a = random.nextDouble() * 2 * pi, d = sqrt(random.nextDouble());
    final at = Offset(x + cos(a) * d * w * .5, y + sin(a) * d * h * .5);
    final up = (y - at.dy) / h + (x - at.dx) / w * .6 + (random.nextDouble() - .5) * .6;
    canvas.drawOval(
      Rect.fromCenter(center: at, width: 9, height: 5.5),
      fillOf(_leaf[up > .3 ? 2 : (up > -.1 ? 1 : 0)]),
    );
  }
}

/// The dry hills across the valley, and the mountains behind them.
void _hills(Canvas canvas, Random random) {
  canvas.drawPath(
    polygon(const [
      (160, 178),
      (200, 182),
      (214, 174),
      (236, 171),
      (255, 175),
      (272, 173),
      (284, 176), //
      (300, 167), (312, 169), (325, 168), (338, 171), (352, 169), (372, 176), (400, 190),
      (160, 200),
    ]),
    fillOf(0xE3BE94),
  );
  canvas.drawPath(
    polygon(const [
      (440, 200),
      (480, 190),
      (530, 188),
      (575, 189),
      (620, 187),
      (690, 186),
      (735, 186), //
      (766, 192), (800, 230), (800, 290), (440, 290),
    ]),
    fillOf(0xDDA65C),
  );
  final left = polygon(const [
    (140, 192), (175, 188), (215, 181), (262, 180), (300, 184), (335, 181), (380, 179), //
    (430, 180),
    (458, 186),
    (482, 191),
    (520, 206),
    (560, 222),
    (600, 246),
    (660, 290),
    (140, 290),
  ]);
  final right = polygon(const [
    (560, 250), (600, 232), (650, 212), (700, 198), (740, 194), (764, 193), (778, 187), //
    (800, 187), (832, 189), (870, 190), (900, 188), (960, 188), (1040, 184), (1110, 178),
    (1200, 180), (1200, 290), (560, 290),
  ]);
  canvas
    ..drawPath(left, fillOf(0xCF9350))
    ..drawPath(right, fillOf(0xC58749))
    ..save()
    ..clipPath(Path.combine(PathOperation.union, left, right));
  // Gullies run down from the crest; shelves of rock lie across them.
  for (final (x, y, dx, h, w) in const [
    (238.0, 184.0, -26.0, 60.0, 15.0),
    (306.0, 186.0, 34.0, 64.0, 17.0),
    (404.0, 182.0, 46.0, 70.0, 18.0), //
    (352.0, 184.0, -14.0, 46.0, 12.0),
    (486.0, 194.0, 62.0, 58.0, 15.0),
    (690.0, 204.0, -40.0, 56.0, 15.0),
    (806.0, 190.0, 24.0, 66.0, 16.0),
    (756.0, 198.0, -30.0, 56.0, 13.0),
    (888.0, 191.0, 44.0, 66.0, 18.0),
    (944.0, 190.0, -10.0, 60.0, 13.0), (1010.0, 188.0, 36.0, 70.0, 18.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..cubicTo(x + dx * .2, y + h * .4, x + dx * .8, y + h * .5, x + dx, y + h)
        ..cubicTo(x + dx + w * .4, y + h * .7, x + dx * .8 + w, y + h * .4, x, y),
      fillOf(0xBB7D44),
    );
  }
  for (final (x, y, w) in const [
    (366.0, 241.0, 66.0),
    (400.0, 251.0, 40.0),
    (452.0, 249.0, 50.0),
    (540.0, 262.0, 60.0), //
    (590.0, 256.0, 40.0),
    (586.0, 208.0, 60.0),
    (640.0, 214.0, 50.0),
    (720.0, 208.0, 46.0),
    (780.0, 188.6, 50.0),
    (820.0, 268.0, 56.0),
    (700.0, 262.0, 50.0),
    (880.0, 240.0, 34.0),
    (860.0, 204.0, 30.0), (330.0, 212.0, 40.0), (290.0, 254.0, 50.0),
  ]) {
    for (var i = 0; i < 7; i++) {
      final at = x + i * w / 7;
      canvas.drawLine(
        Offset(at, y + sin(i * 1.7) * 1.4),
        Offset(at + w / 9, y + sin(i * 1.7) * 1.4 + .6),
        lineOf(0x855530, 1.1 + random.nextDouble()),
      );
    }
  }
  for (var i = 0; i < 150; i++) {
    final x = 170 + random.nextDouble() * 1020, y = 190 + random.nextDouble() * 82;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + 3 + random.nextDouble() * 9, y + random.nextDouble() * 2 - 1),
      lineOf(i.isEven ? 0xE2B06B : 0x9C6838, .9),
    );
  }
  canvas.restore();
}

/// The valley floor: a road, a belt of green, gravel heaps and small fields.
void _plain(Canvas canvas, Random random) {
  canvas
    ..drawRect(const Rect.fromLTRB(160, 274, 1200, 420), fillOf(0xC79A50))
    ..drawRect(const Rect.fromLTRB(160, 276, 1200, 278.4), fillOf(0xF3D9A4))
    ..drawRect(const Rect.fromLTRB(160, 283, 1200, 290), fillOf(0xA78E45));
  // The village at the foot of the hills.
  for (final (x, w, h) in const [
    (300.0, 9.0, 5.0),
    (314.0, 8.0, 4.0),
    (326.0, 12.0, 5.0),
  ]) {
    canvas
      ..drawRect(Rect.fromLTWH(x, 275 - h, w, h), fillOf(0xF6E3BC))
      ..drawRect(Rect.fromLTWH(x + w * .7, 275 - h, w * .3, h), fillOf(0xA0744A));
  }
  for (var i = 0; i < 16; i++) {
    canvas.drawCircle(
      Offset(334 + i * 1.7, 270 + sin(i * 2.0) * 2.4),
      3.6,
      fillOf(_leaf[i % 2]),
    );
  }
  for (var x = 166.0; x < 1196; x += 5 + random.nextDouble() * 6) {
    final near = x > 420 && x < 600;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, 293 + random.nextDouble() * 6),
        width: 13 + random.nextDouble() * 8,
        height: (near ? 13 : 7) + random.nextDouble() * 5,
      ),
      fillOf(_leaf[random.nextInt(2)]),
    );
  }
  // Heaps of washed gravel.
  for (final heap in const [
    [
      (200.0, 312.0),
      (240.0, 303.0),
      (270.0, 301.0),
      (300.0, 304.0),
      (330.0, 300.0),
      (352.0, 299.0),
    ],
    [
      (352.0, 299.0),
      (384.0, 296.0),
      (400.0, 303.0),
      (420.0, 300.0),
      (440.0, 306.0),
      (440.0, 314.0),
    ],
    [
      (480.0, 311.0),
      (488.0, 302.0),
      (528.0, 301.0),
      (541.0, 306.0),
      (568.0, 307.0),
      (574.0, 312.0),
    ],
  ]) {
    canvas.drawPath(
      polygon([...heap, (heap.last.$1, 318), (heap.first.$1, 318)]),
      fillOf(0xE9D8B4),
    );
    canvas.drawPath(
      polygon([heap[2], heap[3], (heap[3].$1 + 14, 316), (heap[2].$1 + 18, 316)]),
      fillOf(0xCDB78D),
    );
  }
  canvas
    ..drawRect(const Rect.fromLTRB(780, 309, 1200, 332), fillOf(0xE0A850))
    ..drawRect(const Rect.fromLTRB(780, 318, 1200, 320), fillOf(0xF0C06C))
    ..drawRect(const Rect.fromLTRB(780, 332, 1200, 344), fillOf(0x9C7F38))
    ..drawRect(const Rect.fromLTRB(160, 336, 450, 430), fillOf(0x8E9A42))
    ..drawRect(const Rect.fromLTRB(640, 326, 1200, 470), fillOf(0x93A047));
  for (var i = 0; i < 13; i++) {
    final y = 330 + i * 6.4;
    canvas.drawLine(Offset(640, y), Offset(1200, y + 5), lineOf(0xA3A64E, 1.3));
    if (y > 340) {
      canvas.drawLine(Offset(160, y), Offset(440, y + 3), lineOf(0x7F8D3D, 1.6));
    }
  }
  for (final (x, w) in const [
    (842.0, 26.0),
    (880.0, 22.0),
    (898.0, 30.0),
    (1010.0, 40.0),
  ]) {
    for (var i = 0; i < 6; i++) {
      canvas.drawOval(
        Rect.fromLTWH(x + i * w / 6, 334 - (i % 3) * 2.0, 9, 7),
        fillOf(_leaf[i % 2]),
      );
    }
  }
}

/// The pier on the left, sunk in dry grass, its casing gone from the lower part.
void _farPier(Canvas canvas, Random random) {
  final body = polygon(const [
    (443, 321), (478, 316), (572, 316), (574, 392), (443, 392), //
  ]);
  canvas
    ..drawPath(body, fillOf(0x453729))
    ..drawPath(
      polygon(const [(443, 321), (480, 321), (456, 346), (451, 384), (443, 384)]),
      fillOf(_under),
    );
  _stones(
    canvas,
    random,
    polygon(const [(452, 351), (540, 348), (543, 390), (446, 390)]),
    150,
    const [0xB89D7C, 0x7B624A, 0x66503C, 0x4F3E2F, 0x35291F],
    size: 5,
  );
  canvas.drawPath(
    polygon(const [
      (445, 320),
      (452, 313),
      (464, 309),
      (500, 309.5),
      (540, 311),
      (572, 310),
      (580, 305), //
      (590, 302), (572, 332), (558, 333), (541, 322), (480, 322),
    ]),
    fillOf(_hayLit),
  );
  final dome = polygon(const [
    (455, 344), (462, 337), (473, 330), (482, 320), (500, 320), (520, 321), (538, 325), //
    (546, 334), (540, 343), (532, 349), (512, 350), (492, 355), (478, 354), (462, 349),
  ]);
  canvas.drawPath(dome, fillOf(_hay));
  _stalks(canvas, random, dome, 170, const [_hayDim, _hayLit, 0xA87437]);
  // Rubble shows between the grass and the arch.
  _stones(
    canvas,
    random,
    polygon(const [(528, 320), (574, 318), (569, 331), (556, 332), (544, 334)]),
    46,
    _rubble,
    size: 4.5,
  );
  // The dressed wall that carries the arch, with its moulding running down to the spring.
  canvas
    ..drawPath(
      polygon(const [
        (541, 335),
        (571, 330),
        (566, 358),
        (560, 396),
        (532, 392),
        (534, 348),
      ]),
      fillOf(0x423A31),
    )
    ..drawPath(
      polygon(const [
        (541, 338),
        (546, 339),
        (565, 357),
        (621, 357),
        (621, 360),
        (562, 360),
      ]),
      fillOf(0x6B5E4C),
    );
  for (final (x, y, w) in const [
    (536.0, 356.0, 18.0),
    (536.0, 364.0, 26.0),
    (534.0, 372.0, 26.0),
    (534.0, 380.0, 26.0), //
  ]) {
    canvas.drawLine(Offset(x, y), Offset(x + w, y), lineOf(0x322C26, .9));
  }
}

/// The pointed arch, its dark underside, and the rubble roadway climbing over it.
void _arch(Canvas canvas, Random random) {
  // Rough stones behind the right-hand edge of the opening on the left side.
  _stones(
    canvas,
    random,
    polygon(const [(626, 352), (632, 352), (636, 366), (639, 382), (620, 386)]),
    60,
    const [0xF0DDB8, 0xD3B98F, 0x5A4632],
    size: 4,
  );

  final deck = polygon(const [
    (652, 263),
    (676, 262),
    (700, 262.5),
    (722, 264),
    (738, 271),
    (752, 280),
    (765, 289), //
    (772, 299), (784, 306), (793, 313), (786, 316), (800, 322), (802, 328), (760, 330),
    (742, 330), (716, 300), (690, 280),
  ]);
  canvas.drawPath(deck, fillOf(0xC39D70));
  _stones(
    canvas,
    random,
    deck,
    320,
    const [
      0xE8CDA4, 0xDDBE94, 0xD0AE82, 0xB58D62, 0x8A6848, //
    ],
    lean: .45,
    size: 5,
  );

  final slope = polygon(const [
    (720, 300), (738, 312), (752, 314), (762, 311), (786, 319), (808, 328), (834, 338), //
    (862, 343), (850, 352), (800, 366), (776, 366), (752, 354), (738, 324),
  ]);
  canvas.drawPath(slope, fillOf(_hay));
  _stalks(canvas, random, slope, 190, const [_hayDim, _hayLit, 0xA87437]);
  canvas.drawPath(
    polygon(const [
      (756, 311),
      (764, 311),
      (788, 319),
      (810, 328),
      (836, 337.5),
      (862, 343),
      (832, 341), //
      (806, 332), (782, 322),
    ]),
    fillOf(0xF0D29A),
  );
  _stones(
    canvas,
    random,
    polygon(const [(746, 336), (772, 338), (784, 352), (776, 359), (758, 352)]),
    44,
    _rubble,
    lean: .3,
    size: 4,
  );

  // The underside, seen on the left where the vault turns towards us.
  final vault = Path()
    ..moveTo(652, 263)
    ..cubicTo(628, 268, 606, 281, 590, 302)
    ..cubicTo(580, 316, 572, 330, 566, 358)
    ..lineTo(560, 392)
    ..lineTo(620, 392)
    ..cubicTo(620, 366, 628, 346, 641, 326)
    ..cubicTo(652, 310, 668, 295, 684, 288)
    ..lineTo(690, 278)
    ..close();
  canvas
    ..drawPath(vault, fillOf(_under))
    ..save()
    ..clipPath(vault);
  for (var i = 0; i < 7; i++) {
    final d = i * 7.6;
    canvas.drawPath(
      Path()
        ..moveTo(574 + d, 357)
        ..cubicTo(578 + d, 330, 594 + d, 304, 618 + d * 1.05, 288 + d * .06)
        ..cubicTo(634 + d, 280, 650 + d * .6, 278, 676, 282),
      lineOf(i.isEven ? 0x43382B : 0x352D25, i.isEven ? 1.6 : 2.4)
        ..style = PaintingStyle.stroke,
    );
  }
  // Light thrown up from the field warms the crown and the wall under the spring.
  canvas
    ..drawPath(
      Path()
        ..moveTo(622, 291)
        ..cubicTo(640, 281, 660, 279, 680, 284)
        ..cubicTo(664, 291, 652, 300, 642, 312)
        ..cubicTo(644, 298, 636, 290, 622, 291),
      Paint()..color = const Color(0x808A5B2C),
    )
    ..drawRect(const Rect.fromLTRB(556, 360, 622, 394), fillOf(0x3D3023))
    ..drawRect(const Rect.fromLTRB(556, 357.4, 624, 360), fillOf(0x62533F));
  for (var i = 0; i < 4; i++) {
    canvas.drawLine(
      Offset(562, 366 + i * 7),
      Offset(622, 366 + i * 7),
      lineOf(0x2C2520, .9),
    );
  }
  canvas.restore();

  // The ring on the near face.
  final ring = Path()
    ..moveTo(652, 262)
    ..cubicTo(628, 267, 605, 280, 589, 302)
    ..cubicTo(579, 316, 571, 331, 565, 358)
    ..lineTo(571, 358)
    ..cubicTo(577, 334, 586, 318, 597, 304)
    ..cubicTo(612, 286, 632, 276, 654, 274)
    ..cubicTo(666, 277, 676, 282, 684, 288)
    ..cubicTo(702, 298, 716, 314, 727, 332)
    ..cubicTo(738, 350, 747, 372, 754, 401)
    ..lineTo(766, 401)
    ..lineTo(760, 378)
    ..lineTo(774, 365)
    ..lineTo(770, 357)
    ..lineTo(754, 355)
    ..cubicTo(747, 336, 735, 317, 718, 299)
    ..cubicTo(698, 279, 676, 268, 652, 262)
    ..close();
  canvas
    ..drawPath(ring, fillOf(_stone))
    ..save()
    ..clipPath(ring);
  const joints = [
    (567.0, 350.0, .3), (571.0, 340.0, .35), (576.0, 329.0, .45), (582.0, 318.0, .55), //
    (589.0, 308.0, .7), (598.0, 298.0, .8), (607.0, 289.0, .95), (618.0, 281.0, 1.1),
    (629.0, 275.0, 1.25), (641.0, 271.0, 1.4), (653.0, 268.0, 1.57), (666.0, 271.0, 1.95),
    (679.0, 276.0, 2.1), (691.0, 283.0, 2.2), (702.0, 292.0, 2.35), (712.0, 302.0, 2.45),
    (721.0, 312.0, 2.5), (729.0, 324.0, 2.6), (736.0, 336.0, 2.7), (742.0, 348.0, 2.75),
  ];
  for (final (i, (x, y, a)) in joints.indexed) {
    final d = Offset(cos(a), sin(a)) * 9;
    canvas.drawLine(
      Offset(x, y) - d,
      Offset(x, y) + d,
      lineOf(i.isEven ? 0x6C5F4E : 0x231F1B, 1),
    );
  }
  for (var y = 366.0; y < 400; y += 8) {
    canvas.drawLine(Offset(744, y), Offset(776, y - 3), lineOf(0x231F1B, 1));
  }
  canvas.restore();
  canvas
    ..drawPath(
      polygon(const [(745, 367), (775, 359), (775, 362.5), (747, 372)]),
      fillOf(0x6B5E4C),
    )
    ..drawPath(
      Path()
        ..moveTo(652, 262.6)
        ..cubicTo(676, 268, 698, 279, 718, 299)
        ..cubicTo(735, 317, 747, 336, 754, 355),
      lineOf(0xCBAA78, 1)..style = PaintingStyle.stroke,
    );
}

/// The pier on the right: a dome of rubble and grass over the last courses of its casing.
void _nearPier(Canvas canvas, Random random) {
  final base = polygon(const [
    (758, 384), (770, 372), (848, 386), (918, 382), (919, 395), (904, 402), (848, 420), //
    (764, 412),
  ]);
  canvas.drawPath(base, fillOf(0x3E352B));
  final dome = polygon(const [
    (764, 378), (776, 366), (790, 357), (806, 351), (820, 346), (842, 344), (862, 343), //
    (878, 347), (892, 353), (903, 358), (902, 368), (906, 376), (910, 386), (900, 391),
    (850, 396), (842, 388), (800, 391), (770, 396),
  ]);
  canvas.drawPath(dome, fillOf(0xA4703A));
  _stalks(canvas, random, dome, 200, const [_hayDim, _hayLit, 0x7E5529]);
  final rough = polygon(const [
    (846, 362), (872, 361), (902, 364), (906, 376), (910, 386), (898, 391), (852, 396), //
    (846, 388), (838, 370),
  ]);
  canvas.drawPath(rough, fillOf(0x4B3828));
  _stones(canvas, random, rough, 60, const [0x6E5138, 0x36291E, 0x8A6A4A], size: 5);
  for (final (patch, count) in [
    (
      polygon(const [
        (822, 350),
        (846, 344),
        (878, 347),
        (903, 358),
        (898, 366),
        (836, 368),
      ]),
      130,
    ),
    (polygon(const [(772, 372), (800, 372), (842, 384), (840, 392), (770, 397)]), 120),
  ]) {
    _stones(canvas, random, patch, count, _rubble, lean: .12, size: 5.5);
  }
  // The dressed courses, broken off unevenly, with the pale ledge along the end wall.
  for (final (x, y, w, tone) in const [
    (766.0, 397.0, 9.0, 0x332C26),
    (776.0, 398.0, 11.0, 0x574A3B),
    (788.0, 397.0, 11.0, 0x332C26), //
    (800.0, 390.0, 4.0, 0x7A6852),
    (805.0, 392.0, 6.0, 0x2C2621),
    (812.0, 390.0, 3.0, 0x7A6852),
    (816.0, 393.0, 8.0, 0x332C26),
    (825.0, 393.0, 5.0, 0x5B4E3E),
    (831.0, 389.0, 5.0, 0x7A6852),
    (837.0, 387.0, 10.0, 0x4B4135),
  ]) {
    canvas.drawRect(Rect.fromLTRB(x, y, x + w, 416), fillOf(tone));
  }
  canvas
    ..drawPath(
      polygon(const [(766, 395.6), (790, 396.4), (790, 398.4), (768, 398)]),
      fillOf(0xEAD5AE),
    )
    ..drawPath(
      polygon(const [
        (848, 396),
        (872, 397),
        (896, 394),
        (917, 392.4),
        (917, 395),
        (890, 397.6),
        (862, 401), //
        (850, 401),
      ]),
      fillOf(0xEAD5AE),
    )
    ..drawPath(
      polygon(const [(894, 389), (904, 386.6), (917, 384), (917, 387), (896, 391.4)]),
      fillOf(0xD9BD92),
    )
    ..drawRect(const Rect.fromLTRB(914, 383, 919, 395), fillOf(0x6B5640));
}

/// Tamarisk and wild fig, grown up where the river used to run.
void _bushes(Canvas canvas, Random random) {
  _bush(canvas, random, 424, 330, 56, 68, 110);
  _bush(canvas, random, 430, 366, 44, 44, 70);
  _bush(canvas, random, 353, 348, 124, 84, 330);
  _bush(canvas, random, 300, 384, 60, 24, 40);
  for (final (x, y, w, h, n) in const [
    (652.0, 356.0, 44.0, 44.0, 80),
    (690.0, 372.0, 60.0, 40.0, 100),
    (726.0, 386.0, 56.0, 34.0, 80), //
    (652.0, 388.0, 60.0, 34.0, 80),
    (600.0, 396.0, 64.0, 28.0, 70),
    (566.0, 390.0, 44.0, 26.0, 50),
    (540.0, 398.0, 60.0, 24.0, 50),
    (490.0, 384.0, 34.0, 36.0, 60),
    (460.0, 392.0, 60.0, 26.0, 50),
    (760.0, 412.0, 56.0, 26.0, 60),
    (700.0, 402.0, 90.0, 24.0, 80),
    (786.0, 420.0, 40.0, 24.0, 50),
    (820.0, 419.0, 34.0, 26.0, 50),
    (884.0, 418.0, 74.0, 46.0, 150),
    (936.0, 404.0, 40.0, 20.0, 30),
  ]) {
    _bush(canvas, random, x, y, w, h, n);
  }
}

/// One cow, [s] times its first size, facing left unless [right].
void _cow(
  Canvas canvas,
  double x,
  double y,
  double s,
  int color, {
  bool right = false,
  bool grazes = true,
}) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(right ? -s : s, s);
  final paint = fillOf(color);
  for (final leg in const [-9.0, -5.5, 7.0, 10.5]) {
    canvas.drawRect(Rect.fromLTWH(leg, -9, 2.2, 9), paint);
  }
  canvas.drawPath(
    polygon(const [
      (-12, -18),
      (-4, -17.4),
      (8, -18),
      (13, -17),
      (14, -9),
      (9, -7.4),
      (-7, -7),
      (-12, -9.5), //
    ]),
    paint,
  );
  canvas.drawLine(const Offset(13.4, -16.6), const Offset(15.4, -6), lineOf(color, 1));
  if (grazes) {
    canvas.drawPath(
      polygon(const [
        (-10, -18),
        (-15, -13),
        (-18.4, -4),
        (-17.4, -1),
        (-15, -1),
        (-13, -6),
        (-9, -10), //
      ]),
      paint,
    );
  } else {
    canvas
      ..drawPath(
        polygon(const [
          (-9, -18),
          (-14, -23),
          (-20, -20),
          (-21, -17.6),
          (-19, -16.4),
          (-14.6, -17),
          (-10, -9), //
        ]),
        paint,
      )
      ..drawLine(
        const Offset(-14.6, -22),
        const Offset(-16.6, -25.4),
        lineOf(0xF3E2BE, 1.1),
      );
  }
  if (!grazes) {
    canvas.drawPath(
      polygon(const [(-6, -17.6), (2, -17.6), (4, -13), (-1, -9), (-6, -11)]),
      fillOf(0xF6E8CB),
    );
  }
  canvas.restore();
}

/// The meadow towards us, dry on top and full of small white flowers, with cattle on it.
void _meadow(Canvas canvas, Random random) {
  canvas
    ..drawPath(
      polygon(const [
        (160, 402),
        (260, 398),
        (330, 402),
        (420, 402),
        (500, 404),
        (600, 406),
        (690, 408), //
        (740, 424),
        (800, 436),
        (850, 438),
        (960, 442),
        (1200, 434),
        (1200, 1100),
        (160, 1100),
      ]),
      fillOf(0xC2A64E),
    )
    ..drawPath(
      polygon(const [
        (836, 436),
        (870, 440),
        (920, 438),
        (960, 430),
        (1200, 424),
        (1200, 448),
        (980, 452), //
        (900, 446),
      ]),
      fillOf(0xEBCB8E),
    )
    ..drawPath(
      Path()
        ..moveTo(160, 440)
        ..cubicTo(340, 428, 560, 462, 760, 452)
        ..cubicTo(920, 446, 1060, 462, 1200, 456)
        ..lineTo(1200, 1100)
        ..lineTo(160, 1100)
        ..close(),
      fillOf(0xB0A348),
    )
    ..drawPath(
      Path()
        ..moveTo(160, 508)
        ..cubicTo(320, 512, 460, 486, 640, 496)
        ..cubicTo(820, 506, 980, 490, 1200, 504)
        ..lineTo(1200, 1100)
        ..lineTo(160, 1100)
        ..close(),
      fillOf(0x9A9B3C),
    )
    ..drawPath(
      Path()
        ..moveTo(160, 556)
        ..cubicTo(380, 540, 560, 566, 760, 556)
        ..cubicTo(900, 550, 1040, 566, 1200, 554)
        ..lineTo(1200, 1100)
        ..lineTo(160, 1100)
        ..close(),
      fillOf(0x7F8A33),
    );
  for (var i = 0; i < 300; i++) {
    final x = 170 + random.nextDouble() * 1020,
        y = 412 + pow(random.nextDouble(), .8).toDouble() * 180;
    if (x > 800 && y < 452) continue;
    final h = (y - 380) * .045;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + random.nextDouble() * 4 - 2, y - h),
      lineOf(const [0xE0BD63, 0x7C7F30, 0xD3A24E, 0x8F9A3E][i % 4], 1),
    );
  }
  _cow(canvas, 548, 474, 1.25, 0x8A4B26);
  _cow(canvas, 604, 482, 1.4, 0x3B2A20, right: true);
  _cow(canvas, 500, 492, 1.5, 0xA9632F, grazes: false);
  _cow(canvas, 536, 486, .9, 0x8A4B26, right: true);
  drawPerson(canvas, 806, 492, 38, 0x3F4A2A);
  canvas.drawLine(const Offset(815, 492), const Offset(818, 456), lineOf(0x5D3E22, 1.4));
  drawPerson(canvas, 834, 494, 34, 0x9C2F2A, dress: true);
  drawPerson(canvas, 854, 495, 22, 0x2F4B57);
  // Mayweed in drifts, thick to the left as in the photograph.
  for (final (x, y, w, n) in const [
    (330.0, 508.0, 130.0, 60), (480.0, 540.0, 150.0, 60), (640.0, 520.0, 140.0, 44), //
    (760.0, 536.0, 170.0, 60), (930.0, 520.0, 160.0, 50), (420.0, 456.0, 160.0, 34),
    (720.0, 466.0, 160.0, 30), (680.0, 580.0, 700.0, 110), (680.0, 630.0, 800.0, 90),
  ]) {
    for (var i = 0; i < n; i++) {
      final at = Offset(
        x + (random.nextDouble() + random.nextDouble() - 1) * w * .6,
        y + (random.nextDouble() - .5) * w * .13,
      );
      canvas.drawCircle(
        at,
        1 + (at.dy - 440) * .008,
        fillOf(i % 9 == 0 ? 0xF2C94C : 0xFFF7E0),
      );
    }
  }
  _thistles(canvas, random);
}

/// Tall thistles and dry grasses nearest to us, at both edges.
void _thistles(Canvas canvas, Random random) {
  for (var i = 0; i < 46; i++) {
    final side = i.isEven
        ? 300 + random.nextDouble() * 130
        : 930 + random.nextDouble() * 140;
    final h = 30 + random.nextDouble() * 34, lean = random.nextDouble() * 14 - 7;
    canvas.drawPath(
      Path()
        ..moveTo(side, 600)
        ..quadraticBezierTo(side, 600 - h * .6, side + lean, 600 - h),
      lineOf(const [0xE3BC63, 0x5E6B28, 0xC9963F][i % 3], 1.3)
        ..style = PaintingStyle.stroke,
    );
  }
  for (final (x, y, h) in const [
    (346.0, 552.0, 46.0),
    (372.0, 546.0, 34.0),
    (330.0, 540.0, 40.0),
    (962.0, 548.0, 44.0), //
    (992.0, 540.0, 52.0),
    (940.0, 560.0, 34.0),
    (1030.0, 556.0, 44.0),
    (300.0, 558.0, 40.0),
  ]) {
    canvas
      ..drawLine(Offset(x, y + h), Offset(x + 3, y), lineOf(0x55652A, 1.8))
      ..drawPath(
        polygon([
          (x + 2, y + h * .5),
          (x - 9, y + h * .36),
          (x - 4, y + h * .5),
          (x - 8, y + h * .6), //
          (x + 2, y + h * .62), (x + 11, y + h * .46), (x + 6, y + h * .44),
        ]),
        fillOf(0x66772F),
      )
      ..drawOval(
        Rect.fromCenter(center: Offset(x + 3, y), width: 8, height: 7.4),
        fillOf(0x5B6A2C),
      )
      ..drawPath(
        polygon([
          (x - 1, y - 2),
          (x - 3.4, y - 8),
          (x + .6, y - 5.6),
          (x + 3, y - 9.4),
          (x + 5.4, y - 5.6), //
          (x + 9.4, y - 8), (x + 7, y - 2),
        ]),
        fillOf(0xA8456E),
      );
  }
}

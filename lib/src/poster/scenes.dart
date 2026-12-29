/// The city illustrations, redrawn from reference photographs of each place.
/// They are drawn as `drawing.dart` says.
library;

import 'dart:math';
import 'dart:ui';

import 'drawing.dart';

/// Changes to the pixels of a photograph the place was measured on: [x], [y] in it
/// comes to the middle of the ground line, and a pixel is [scale] units.
void _measured(Canvas canvas, double x, double y, double scale) => canvas
  ..scale(scale)
  ..translate(-x, -y);

/// A smooth line through [points], added to [onto] or begun at the first of them.
Path _smooth(List<(double, double)> points, [Path? onto]) {
  final all = [for (final (x, y) in points) Offset(x, y)];
  final path = onto ?? (Path()..moveTo(all.first.dx, all.first.dy));
  if (onto != null) path.lineTo(all.first.dx, all.first.dy);
  for (var i = 0; i < all.length - 1; i++) {
    final from = all[i], to = all[i + 1];
    final a = from + (to - all[max(0, i - 1)]) / 6;
    final b = to - (all[min(all.length - 1, i + 2)] - from) / 6;
    path.cubicTo(a.dx, a.dy, b.dx, b.dy, to.dx, to.dy);
  }
  return path;
}

/// Erbil: the citadel over the main square, with the south gate and its paved ramp.
void erbil(Canvas canvas) {
  drawSky(canvas, 0x0B5563, 0x2A8C8C, 0xF3B562);
  drawCloud(canvas, -250, -1018, 221, const Color(0x24FFFFFF));
  drawCloud(canvas, 330, -905, 200, const Color(0x1AFFFFFF));
  drawCloud(canvas, -420, -560, 240, const Color(0x1AFFFFFF));
  drawCloud(canvas, 300, -392, 230, const Color(0x59FFF1D6));
  // The pigeons of the citadel.
  drawBirds(canvas, const Color(0xFFFFF6E3), const [
    (-262, -424, 40), (-212, -430, 32), (-176, -412, 28), (-300, -384, 26), //
    (-130, -420, 22), (236, -1034, 44), (286, -1058, 34), (322, -1022, 28),
  ]);
  drawLand(canvas, 0x3E7F78, const [
    (-760, -50),
    (-400, -84),
    (0, -60),
    (420, -92),
    (760, -56),
  ]);
  // The south side of the citadel as it stands above the square, from the houses over
  // the west slope to those over the east one.
  canvas.save();
  _measured(canvas, 850, 800, .95);
  void face(int color, List<(double, double)> points) =>
      canvas.drawPath(polygon(points), fillOf(color));
  void holes(double w, double h, List<(double, double)> at, {bool arched = false}) {
    final all = Path();
    for (final (x, y) in at) {
      if (arched) {
        all.addPath(archway(x, y + h / 2, w, h, pointed: false), Offset.zero);
      } else {
        all.addRect(Rect.fromCenter(center: Offset(x, y), width: w, height: h));
      }
    }
    canvas.drawPath(all, fillOf(0x4A2A1C));
  }

  // A wall of brick: its top from left to right, the foot below it, its tone.
  const lit = 0xEFC78B, plain = 0xDDAB68, shade = 0xB9803F, deep = 0x8A5528;
  void wall(int color, List<(double, double)> top, double footLeft, double footRight) {
    final path = polygon([...top, (top.last.$1, footRight), (top.first.$1, footLeft)]);
    canvas.drawPath(path, fillOf(color));
    canvas.save();
    canvas.clipPath(path);
    final deepest = max(footLeft, footRight) - top.map((p) => p.$2).reduce(min);
    final courses = Path();
    for (var d = 8.0; d < deepest; d += 8) {
      courses.addPolygon([for (final (x, y) in top) Offset(x, y + d)], false);
    }
    canvas.drawPath(
      courses,
      Paint()
        ..color = const Color(0x1C5A2E10)
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke,
    );
    canvas.restore();
    canvas.drawPath(
      Path()..addPolygon([for (final (x, y) in top) Offset(x, y + 1)], false),
      lineOf(0xA9713A, 3.4),
    );
  }

  final mound = _smooth(const [
    (-80, 830), (-20, 730), (24, 668), (110, 652), (240, 638), (300, 640), (400, 642), //
    (560, 624),
    (850, 624),
    (960, 606),
    (1300, 610),
    (1430, 618),
    (1560, 636),
    (1640, 660),
    (1700, 712), (1760, 770), (1810, 830),
  ])..close();
  canvas.drawPath(mound, fillOf(0xC98B4B));
  final random = Random(4);
  canvas.save();
  canvas.clipPath(mound);
  // Gullies in the bare earth on the right, dry grass everywhere else.
  for (final (x, y, w) in const [
    (985.0, 640.0, 30.0),
    (1060.0, 632.0, 38.0),
    (1130.0, 640.0, 34.0),
    (1225.0, 642.0, 40.0), //
    (1310.0, 640.0, 46.0),
    (1400.0, 660.0, 60.0),
    (1520.0, 668.0, 60.0),
    (90.0, 680.0, 50.0),
    (200.0, 676.0, 60.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + w, y + 30, x + w * 1.1, y + 160)
        ..lineTo(x + w * .3, y + 160)
        ..quadraticBezierTo(x + w * .4, y + 50, x, y),
      fillOf(0xB67A3D),
    );
  }
  final grass = Path();
  for (var i = 0; i < 330; i++) {
    final x = -60 + random.nextDouble() * 1860, y = 650 + random.nextDouble() * 170;
    grass
      ..moveTo(x, y)
      ..lineTo(x + 5, y - 10);
  }
  canvas.drawPath(grass, lineOf(0xE3AE66, 2.8));
  canvas.restore();
  // The steep ramp paved with pale cobbles, below the gate.
  final ramp = polygon(const [
    (546, 652),
    (582, 640),
    (770, 634),
    (846, 650),
    (980, 690),
    (1120, 726),
    (1190, 770), //
    (1200, 830), (486, 830), (506, 740), (524, 690),
  ]);
  canvas.drawPath(ramp, fillOf(0xE6C79A));
  canvas.save();
  canvas.clipPath(ramp);
  final dark = Path(), pale = Path();
  for (var i = 0; i < 420; i++) {
    final x = 410 + random.nextDouble() * 780, y = 640 + random.nextDouble() * 190;
    (i % 3 == 0 ? pale : dark).addOval(
      Rect.fromCenter(center: Offset(x, y), width: 9, height: 5),
    );
  }
  canvas.drawPath(dark, fillOf(0xCBA673));
  canvas.drawPath(pale, fillOf(0xF5DFB8));
  for (final (x, y, w) in const [
    (684.0, 642.0, 26.0),
    (842.0, 672.0, 40.0),
    (880.0, 678.0, 30.0),
    (610.0, 740.0, 34.0), //
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: 9),
      fillOf(0x7C8A45),
    );
  }
  canvas.restore();

  // Far left: a row of old houses round the bend.
  wall(plain, const [(33, 624), (38, 612), (60, 601), (82, 592), (112, 590)], 668, 654);
  for (final (x, y, h) in const [
    (56.0, 663.0, 28.0),
    (70.0, 661.0, 38.0),
    (86.0, 659.0, 44.0),
  ]) {
    canvas.drawPath(archway(x, y, 10, h, pointed: false), fillOf(shade));
  }
  holes(4, 7, const [(48, 622), (62, 617), (78, 611), (80, 630), (92, 627)]);
  face(deep, const [(82, 612), (99, 610), (99, 615), (82, 617)]);
  face(deep, const [(35, 634), (56, 630), (56, 635), (35, 639)]);
  wall(shade, const [(104, 590), (113, 594)], 656, 654);
  wall(lit, const [(109, 583), (140, 575), (175, 568)], 654, 642);
  holes(5, 9, const [
    (122, 602), (131, 600), (140, 598), (148, 597), (157, 595), (166, 594), //
  ]);
  for (var x = 116.0; x < 168; x += 5.6) {
    canvas.drawRect(Rect.fromLTWH(x, 628 - (x - 116) * .13, 3, 3), fillOf(deep));
    canvas.drawRect(Rect.fromLTWH(x, 588 - (x - 116) * .24, 3, 3), fillOf(deep));
  }
  wall(plain, const [(173, 568), (215, 562), (245, 555)], 643, 638);
  holes(5, 10, const [(196, 591), (206, 589), (224, 583), (235, 580)]);
  holes(3.4, 4, const [(196, 617), (224, 610), (234, 609)]);
  face(deep, const [(173, 603), (216, 596), (216, 600), (173, 607)]);
  canvas.drawPath(archway(210, 640, 11, 36, pointed: false), fillOf(deep));
  wall(shade, const [(245, 555), (259, 557)], 638, 637);
  wall(
    shade,
    const [(259, 579), (268, 577), (278, 580), (290, 577), (304, 580)],
    637,
    648,
  );

  // The two blank bastions, with a dark cleft between them.
  wall(deep, const [(396, 592), (416, 590)], 654, 652);
  wall(lit, const [(304, 568), (312, 563), (322, 563)], 654, 658);
  wall(plain, const [(320, 564), (350, 560), (397, 556)], 657, 655);
  wall(shade, const [(391, 557), (399, 556)], 655, 654);
  holes(4, 9, const [(334, 575), (342, 574), (350, 573)], arched: true);
  wall(shade, const [(410, 580), (414, 562), (432, 557)], 652, 650);
  wall(plain, const [(430, 557), (470, 552), (537, 545)], 650, 636);
  holes(4.6, 16, const [(503, 564), (513, 563), (523, 562)], arched: true);

  // The gate: a slim tower, the open balcony over the arch, and the long house whose
  // corner is rounded towards it.
  wall(plain, const [(536, 512), (576, 509)], 636, 630);
  holes(8, 15, const [(557, 539)], arched: true);
  canvas.drawPath(
    Path()
      ..addPolygon(const [Offset(551, 535), Offset(551, 526), Offset(565, 525)], false),
    lineOf(0xA9713A, 2),
  );
  holes(7, 9, const [(551, 564), (565, 563)]);
  wall(shade, const [(575, 510), (582, 512)], 630, 628);
  face(0x5B3320, const [(578, 514), (657, 512), (657, 549), (578, 551)]);
  face(0x3A2016, const [(582, 522), (655, 520), (655, 546), (582, 546)]);
  for (final x in const [603.0, 626.0]) {
    canvas.drawRect(Rect.fromLTWH(x - 2, 519, 4, 30), fillOf(0xC59455));
  }
  face(0xA9713A, const [(576, 511), (658, 509), (658, 514), (576, 517)]);
  for (var x = 580.0; x < 656; x += 4.6) {
    canvas.drawLine(Offset(x, 537), Offset(x, 548), lineOf(0x9A6236, 1.6));
  }
  canvas.drawLine(const Offset(578, 537), const Offset(656, 535), lineOf(0xC59455, 2.4));
  canvas.drawLine(const Offset(576, 549), const Offset(656, 548), lineOf(0x5B3320, 4));
  wall(plain, const [(580, 551), (626, 551)], 630, 630);
  canvas.drawPath(archway(602, 628, 40, 56), fillOf(0xF6D9A4));
  canvas.drawPath(archway(602, 628, 32, 50), fillOf(0x4A2A1C));
  wall(lit, const [(622, 549), (636, 546), (657, 542)], 630, 630);
  wall(
    lit,
    const [(655, 499), (670, 494), (725, 488), (787, 482), (788, 479), (832, 477)],
    630,
    640,
  );
  wall(shade, const [(830, 478), (846, 480)], 640, 634);
  canvas.drawPath(
    Path()
      ..moveTo(655, 543)
      ..quadraticBezierTo(690, 537, 740, 535)
      ..lineTo(830, 533),
    lineOf(0xCF9B57, 2.6),
  );
  for (final (x, y) in const [
    (666.0, 528.0), (688.0, 525.0), (712.0, 523.0), (735.0, 522.0), (757.0, 520.0), //
    (783.0, 518.0), (808.0, 517.0),
  ]) {
    holes(9.4, 19, [(x, y)], arched: true);
    canvas.drawPath(
      Path()..addPolygon([
        Offset(x - 8, y - 4),
        Offset(x - 8, y - 14),
        Offset(x + 8, y - 16),
      ], false),
      lineOf(0xC59455, 2),
    );
    canvas.drawLine(Offset(x, y - 8), Offset(x, y + 9), lineOf(0x8A5528, 1.2));
  }
  holes(7, 8, const [(665, 557)]);
  holes(10, 12, const [(690, 565), (723, 564), (757, 561), (804, 559)]);
  for (var i = 0; i < 11; i++) {
    holes(4, 6, [(665 + i * 14.5, 590 - i * .75)]);
  }

  // The recess beside it, dark, with four arches one sees the sky through.
  wall(deep, const [(846, 522), (880, 523), (912, 524), (929, 528)], 634, 634);
  for (final (x, y) in const [
    (849.0, 580.0),
    (861.0, 580.0),
    (873.0, 580.0),
    (885.0, 581.0),
  ]) {
    canvas.drawPath(archway(x, y + 10, 7, 19, pointed: false), fillOf(0xF3B562));
  }
  wall(plain, const [(929, 530), (948, 527), (969, 526)], 636, 636);
  wall(shade, const [(929, 566), (952, 560), (969, 560)], 636, 632);
  holes(7, 7, const [(939, 554)]);

  // The houses to the right, on their footing of pale stone.
  face(0xE9D3A8, const [
    (966, 584),
    (1150, 586),
    (1300, 600),
    (1306, 628),
    (1160, 626),
    (966, 626),
  ]);
  for (var y = 594.0; y < 626; y += 8) {
    canvas.drawLine(Offset(966, y), Offset(1303, y + 8), lineOf(0xCBA673, 1.8));
  }
  wall(plain, const [(968, 512), (985, 510), (1010, 507), (1046, 508)], 588, 588);
  holes(8, 9, const [(984, 542)]);
  holes(7, 13, const [(1008, 539), (1032, 539)]);
  holes(3.6, 5, const [(1008, 525), (1033, 524)]);
  wall(lit, const [(1040, 500), (1054, 489), (1060, 488)], 590, 590);
  wall(plain, const [(1053, 489), (1096, 491), (1144, 494)], 590, 594);
  holes(8, 13, const [(1066, 531), (1091, 531), (1118, 535)]);
  holes(3.6, 5, const [(1066, 514), (1092, 514), (1133, 518)]);
  wall(lit, const [(1138, 495), (1150, 487), (1162, 480)], 594, 600);
  wall(
    plain,
    const [(1156, 480), (1172, 479), (1205, 485), (1252, 488), (1299, 493)],
    600,
    606,
  );
  holes(8, 18, const [(1163, 519)], arched: true);
  holes(5, 13, const [(1181, 522), (1212, 525), (1229, 527)]);
  holes(8, 14, const [(1195, 524)]);
  holes(4.6, 13, const [(1248, 530), (1264, 529)], arched: true);
  holes(7, 9, const [(1171, 549), (1203, 554), (1237, 554), (1273, 558)]);
  holes(3.6, 4.6, const [
    (1164, 500), (1195, 505), (1229, 509), (1249, 509), (1264, 510), (1288, 513), //
  ]);
  canvas.drawPath(
    Path()..addPolygon(const [
      Offset(1158, 535),
      Offset(1210, 541),
      Offset(1298, 547),
    ], false),
    lineOf(0xB9803F, 2),
  );
  wall(shade, const [(1299, 503), (1330, 508), (1356, 512)], 607, 612);
  wall(plain, const [(1340, 509), (1385, 518), (1432, 526)], 612, 622);
  holes(9, 12, const [(1314, 550), (1349, 553)]);
  holes(6, 12, const [(1382, 559), (1405, 563), (1418, 564)]);
  holes(3.8, 6, const [
    (1324, 530), (1338, 533), (1361, 537), (1374, 540), (1392, 544), (1403, 546), //
    (1420, 548),
  ]);

  // The house with the loggia: arches below, a gallery above.
  wall(shade, const [(1431, 526), (1480, 540), (1538, 554)], 626, 642);
  wall(lit, const [(1429, 526), (1437, 528)], 628, 630);
  for (var i = 0; i < 6; i++) {
    final x = 1449 + i * 16.2;
    canvas.drawPath(
      archway(x, 632 + i * 1.6, 14.5, 40 - i * 1.2, pointed: false),
      fillOf(lit),
    );
    canvas.drawPath(
      archway(x, 632 + i * 1.6, 11, 37 - i * 1.2, pointed: false),
      fillOf(deep),
    );
  }
  canvas.drawPath(archway(1489, 586, 15, 26, pointed: false), fillOf(lit));
  canvas.drawPath(archway(1489, 586, 11, 23, pointed: false), fillOf(0x4A2A1C));
  holes(6, 13, const [(1441, 562), (1455, 566), (1467, 569), (1511, 580), (1526, 584)]);
  holes(3.4, 5, const [(1454, 551), (1468, 555), (1511, 565), (1526, 569)]);
  canvas.drawLine(const Offset(1430, 577), const Offset(1542, 602), lineOf(lit, 5));
  wall(deep, const [(1536, 570), (1552, 566)], 642, 644);
  wall(plain, const [(1546, 567), (1573, 565)], 644, 648);
  wall(shade, const [(1573, 565), (1602, 580), (1631, 598)], 648, 654);
  holes(3.6, 9, const [
    (1592, 605), (1601, 609), (1609, 613), (1616, 616), (1623, 619), //
  ]);
  for (var i = 0; i < 9; i++) {
    holes(2.6, 3.6, [(1578 + i * 5.8, 622 + i * 2.6), (1578 + i * 5.8, 582 + i * 3.4)]);
  }
  face(plain, const [
    (1631, 636),
    (1642, 642),
    (1648, 660),
    (1678, 676),
    (1680, 690),
    (1631, 664),
  ]);

  // The brick terrace before the gate, and the walls that step down beside the ramp.
  void parapet(List<(double, double)> top, double height) {
    face(0xC58F4C, [...top, for (final (x, y) in top.reversed) (x, y + height)]);
    canvas.drawPath(
      Path()..addPolygon([for (final (x, y) in top) Offset(x, y + 1.5)], false),
      lineOf(0xF6D9A4, 3),
    );
  }

  parapet(const [(430, 636), (500, 632), (566, 630)], 14);
  parapet(const [(565, 623), (640, 621), (700, 620), (772, 620), (792, 625)], 18);
  parapet(const [(790, 634), (842, 636)], 20);
  parapet(const [(832, 629), (900, 630), (966, 629)], 14);
  parapet(const [
    (842, 648),
    (890, 648),
    (890, 657),
    (956, 659),
    (956, 671),
    (1012, 672),
  ], 12);
  parapet(const [
    (1010, 676),
    (1060, 679),
    (1060, 690),
    (1118, 694),
    (1118, 706),
    (1170, 712),
  ], 12);
  drawPerson(canvas, 632, 624, 14, 0x4A1C16);
  canvas.restore();
  // The park at its foot, with the long pool and its fountains.
  drawGround(canvas, 0xA9502F, 12);
  drawPaving(canvas, 0x95432A, 40, 300);
  drawBushes(canvas, random, 0x2C5F4A, 90, const Rect.fromLTRB(-760, 14, 760, 26), 17);
  drawBushes(canvas, random, 0x4C8559, 34, const Rect.fromLTRB(-760, 8, 760, 18), 9);
  for (final x in const [-330.0, -262.0, 262.0, 330.0, -540.0, 540.0]) {
    drawPoplar(canvas, x, 38, 104, 0x1F4D40);
  }
  canvas.drawPath(
    polygon(const [(-152, 66), (152, 66), (262, 232), (-262, 232)]),
    fillOf(0xEBC08A),
  );
  canvas.drawPath(
    polygon(const [(-138, 73), (138, 73), (238, 221), (-238, 221)]),
    fillOf(0x17707A),
  );
  for (final (x, y, w) in const [
    (-96.0, 92.0, 60.0), (40.0, 104.0, 74.0), (-140.0, 140.0, 80.0), //
    (70.0, 156.0, 96.0), (-60.0, 186.0, 110.0), (110.0, 204.0, 70.0),
  ]) {
    canvas.drawLine(Offset(x, y), Offset(x + w, y), lineOf(0x4FA3A6, 3));
  }
  for (final (y, half, h) in const [
    (96.0, 132.0, 50.0),
    (136.0, 160.0, 62.0),
    (184.0, 194.0, 76.0),
  ]) {
    for (final side in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(side * half, y)
          ..quadraticBezierTo(side * half * .66, y - h * 1.7, side * half * .2, y),
        lineOf(0xE9F6F2, 3.4)..strokeCap = StrokeCap.round,
      );
    }
  }
  for (final (x, y, h, dress) in const [
    (-306.0, 150.0, 74.0, false),
    (-272.0, 154.0, 68.0, true),
    (322.0, 128.0, 62.0, false), //
    (-196.0, 84.0, 44.0, false), (206.0, 92.0, 46.0, true), (228.0, 94.0, 48.0, false),
  ]) {
    drawPerson(canvas, x, y, h, 0x4A1C16, dress: dress);
  }
  drawBushes(canvas, random, 0x1F4D40, 60, const Rect.fromLTRB(-760, 256, 760, 300), 32);
  drawBushes(canvas, random, 0xE8734A, 50, const Rect.fromLTRB(-760, 238, 760, 290), 5);
}

/// Duhok: the dam and its winding lake among bare mountains, above the colourful town.
void duhok(Canvas canvas) {
  drawSky(canvas, 0xF5D99B, 0xFBEFD2, 0xBFDDD6);
  drawCloud(canvas, 250, -1018, 255, const Color(0x8CFFFFFF));
  drawCloud(canvas, -330, -850, 240, const Color(0x66FFFFFF));
  drawCloud(canvas, 390, -600, 220, const Color(0x59FFFFFF));
  drawCloud(canvas, -240, -420, 280, const Color(0xA6FFFFFF));
  drawBirds(canvas, const Color(0xFF7A4B34), const [
    (170, -404, 38), (216, -428, 30), (252, -398, 26), (128, -384, 24), //
    (-250, -1034, 42), (-206, -1056, 32), (-180, -1022, 26),
  ]);
  // Seen from the height below the dam: the bare mountain on its left bank, the lake
  // winding away between the hills, and the dam across the gorge.
  canvas.save();
  _measured(canvas, 800, 1030, .5);
  Path land(List<(double, double)> ridge, [double floor = 1300]) => _smooth(ridge)
    ..lineTo(ridge.last.$1, floor)
    ..lineTo(ridge.first.$1, floor)
    ..close();
  canvas.drawPath(
    land(const [
      (-740, 230),
      (300, 236),
      (600, 216),
      (800, 214),
      (900, 215),
      (1000, 222),
      (1120, 232), //
      (1230, 240), (1350, 252), (1450, 240), (1540, 250), (1640, 246), (1720, 252),
      (1800, 242), (1900, 240), (2050, 250), (2340, 236),
    ]),
    fillOf(0x3F7D74),
  );
  canvas.drawPath(
    land(const [
      (560, 300),
      (720, 272),
      (900, 262),
      (1060, 280),
      (1240, 292),
      (1420, 286),
      (1600, 276), //
      (1900, 282), (2340, 270),
    ]),
    fillOf(0x2E6A5C),
  );
  canvas.drawPath(
    land(const [
      (620, 380),
      (740, 318),
      (880, 330),
      (950, 336),
      (1040, 348),
      (1130, 362),
      (1240, 356), //
      (1340, 368), (1420, 340), (1540, 312), (1650, 296), (1760, 296), (1880, 330),
      (2050, 372), (2340, 340),
    ]),
    fillOf(0xB98A55),
  );
  canvas.drawPath(
    polygon(const [
      (1650, 296), (1760, 296), (1880, 330), (1960, 352), (1860, 366), (1790, 340), //
      (1730, 372), (1680, 340), (1600, 372), (1630, 322),
    ]),
    fillOf(0xA37845),
  );
  for (final (x, y, w, h) in const [
    (900.0, 336.0, 60.0, 34.0),
    (980.0, 352.0, 70.0, 40.0),
    (1120.0, 366.0, 80.0, 26.0), //
    (780.0, 330.0, 50.0, 40.0), (1480.0, 336.0, 60.0, 40.0),
  ]) {
    canvas.drawPath(
      polygon([(x, y), (x + w, y + h), (x + w * .3, y + h), (x - w * .3, y + h * .7)]),
      fillOf(0xA37845),
    );
  }

  // The mountain on the left, its beds of rock tilted up on edge.
  final mountain = land(const [
    (-740, 330),
    (-560, 260),
    (-400, 236),
    (-220, 214),
    (-80, 196),
    (0, 188),
    (62, 180), //
    (110, 196), (205, 184), (260, 180), (330, 168), (405, 160), (440, 170), (510, 164),
    (560, 180), (620, 206), (690, 226), (770, 262), (850, 296), (900, 318), (960, 350),
    (1010, 392), (1060, 430),
  ]);
  canvas.drawPath(mountain, fillOf(0xC99B63));
  canvas.save();
  canvas.clipPath(mountain);
  for (final (x, y, w, h) in const [
    (-700.0, 330.0, 240.0, 260.0),
    (-460.0, 262.0, 220.0, 300.0),
    (-230.0, 224.0, 190.0, 300.0), //
    (-30.0, 196.0, 150.0, 220.0),
    (150.0, 200.0, 130.0, 200.0),
    (300.0, 178.0, 130.0, 160.0),
    (430.0, 176.0, 120.0, 150.0),
    (560.0, 196.0, 130.0, 150.0),
    (700.0, 250.0, 120.0, 130.0),
  ]) {
    canvas.drawPath(
      polygon([
        (x, y), (x + w * .36, y + h * .22), (x + w * .3, y + h * .5), (x + w, y + h), //
        (x + w * .5, y + h * .96), (x + w * .05, y + h * .62), (x + w * .12, y + h * .3),
      ]),
      fillOf(0xB4864F),
    );
  }
  // Red earth among them.
  for (final patch in const [
    [
      (420.0, 240.0),
      (520.0, 206.0),
      (640.0, 236.0),
      (700.0, 270.0),
      (560.0, 268.0),
      (470.0, 290.0),
    ],
    [(290.0, 270.0), (350.0, 236.0), (400.0, 262.0), (350.0, 300.0)],
    [
      (150.0, 420.0),
      (240.0, 410.0),
      (350.0, 530.0),
      (330.0, 580.0),
      (250.0, 640.0),
      (190.0, 560.0),
    ],
    [(620.0, 450.0), (720.0, 420.0), (840.0, 440.0), (760.0, 480.0), (640.0, 478.0)],
  ]) {
    canvas.drawPath(polygon(patch), fillOf(0xC47B4C));
  }
  // The scrub on it.
  final scrub = Random(2);
  for (var i = 0; i < 420; i++) {
    final at = Offset(-740 + scrub.nextDouble() * 1800, 190 + scrub.nextDouble() * 430);
    canvas.drawCircle(at, 2.6 + scrub.nextDouble() * 3, fillOf(0x8A7440));
  }
  // The pale spur that comes down to the gorge.
  canvas.drawPath(
    polygon(const [
      (20, 480), (70, 430), (128, 380), (146, 440), (112, 500), (150, 560), (190, 612), //
      (60, 616), (-60, 600), (-10, 550),
    ]),
    fillOf(0xE3C08A),
  );
  canvas.drawPath(
    polygon(const [
      (128, 380),
      (146, 440),
      (112, 500),
      (150, 560),
      (190, 612),
      (262, 630),
      (236, 540),
      (196, 430),
    ]),
    fillOf(0xB4864F),
  );
  canvas.restore();

  // The lake, with the capes that reach into it from both banks.
  canvas.drawPath(
    _smooth(const [
      (268, 700),
      (264, 668),
      (330, 630),
      (430, 615),
      (510, 622),
      (560, 650),
      (640, 630), //
      (720, 600), (800, 560), (830, 516), (880, 480), (880, 452), (960, 448), (1060, 440),
      (1130, 430), (1190, 412), (1250, 404), (1330, 412), (1400, 440), (1420, 470),
      (1560, 498), (1750, 494), (1960, 520), (2340, 560), (2340, 990), (1500, 1006),
      (1330, 1000), (1250, 1010), (1300, 1080), (900, 966), (600, 868), (290, 764),
    ])..close(),
    fillOf(0x2478A8),
  );
  // Each cape: its shore, and the land on it.
  for (final cape in const [
    [
      (560.0, 590.0),
      (560.0, 500.0),
      (700.0, 486.0),
      (820.0, 490.0),
      (914.0, 498.0),
      (820.0, 506.0),
      (700.0, 510.0),
    ],
    [
      (560.0, 570.0),
      (600.0, 514.0),
      (720.0, 512.0),
      (820.0, 526.0),
      (910.0, 562.0),
      (820.0, 586.0),
      (700.0, 592.0),
    ],
    [
      (200.0, 660.0),
      (300.0, 590.0),
      (420.0, 566.0),
      (600.0, 594.0),
      (720.0, 600.0),
      (782.0, 612.0),
      (740.0, 636.0),
      (640.0, 634.0),
      (590.0, 640.0),
      (566.0, 664.0),
      (520.0, 640.0),
      (430.0, 618.0),
      (340.0, 632.0),
      (280.0, 660.0),
      (300.0, 700.0),
      (400.0, 730.0),
      (360.0, 768.0),
      (240.0, 744.0),
    ],
    [(880.0, 440.0), (980.0, 446.0), (1094.0, 482.0), (1040.0, 486.0), (900.0, 460.0)],
    [
      (1336.0, 512.0),
      (1400.0, 500.0),
      (1520.0, 512.0),
      (1588.0, 530.0),
      (1540.0, 544.0),
      (1440.0, 540.0),
    ],
    [
      (1540.0, 592.0),
      (1640.0, 588.0),
      (1700.0, 540.0),
      (1700.0, 510.0),
      (1900.0, 490.0),
      (2340.0, 500.0),
      (2340.0, 760.0),
      (1920.0, 720.0),
      (1800.0, 716.0),
      (1640.0, 682.0),
      (1650.0, 664.0),
      (1710.0, 650.0),
      (1640.0, 616.0),
    ],
    [
      (1640.0, 814.0),
      (1700.0, 798.0),
      (1770.0, 802.0),
      (1750.0, 776.0),
      (1840.0, 782.0),
      (2340.0, 760.0),
      (2340.0, 860.0),
      (1780.0, 842.0),
      (1690.0, 830.0),
    ],
    [
      (1424.0, 886.0),
      (1500.0, 878.0),
      (1640.0, 870.0),
      (1800.0, 850.0),
      (2340.0, 850.0),
      (2340.0, 1200.0),
      (1560.0, 1200.0),
      (1540.0, 1010.0),
      (1590.0, 974.0),
      (1680.0, 962.0),
      (1560.0, 934.0),
    ],
  ]) {
    canvas.drawPath(_smooth(cape)..close(), fillOf(0xEAC28C));
    canvas.save();
    canvas.translate(0, -5);
    canvas.clipPath(_smooth(cape)..close());
    canvas.drawPath(
      (_smooth(cape)..close()).shift(Offset(cape.first.$1 > 1200 ? 14 : -14, -6)),
      fillOf(0xBE8A52),
    );
    canvas.restore();
  }
  for (final (x, y, w) in const [
    (1010.0, 560.0, 240.0), (860.0, 680.0, 300.0), (1180.0, 760.0, 260.0), //
    (640.0, 740.0, 180.0), (1150.0, 470.0, 120.0), (1080.0, 890.0, 240.0),
  ]) {
    canvas.drawLine(Offset(x, y), Offset(x + w, y), lineOf(0x6FB4D0, 5));
  }

  for (var i = 0; i < 90; i++) {
    final x = 1720 + scrub.nextDouble() * 600, y = 350 + scrub.nextDouble() * 330;
    canvas.drawCircle(Offset(x, y), 3 + scrub.nextDouble() * 4, fillOf(0x6E6B3A));
  }

  // The dam: a long bank of rock with the road on its crest and berms along its face.
  const face = [
    (286.0, 758.0),
    (1334.0, 1092.0),
    (1300.0, 1130.0),
    (900.0, 1150.0),
    (560.0, 1130.0), //
    (330.0, 1070.0), (312.0, 960.0), (288.0, 860.0),
  ];
  canvas.drawPath(polygon(face), fillOf(0xE3C08A));
  canvas.save();
  canvas.clipPath(polygon(face));
  canvas.drawPath(
    polygon(const [
      (286, 852), (1000, 1100), (1100, 1160), (300, 1160), //
    ]),
    fillOf(0xD2AA70),
  );
  canvas.drawPath(
    polygon(const [(300, 960), (640, 1100), (700, 1160), (300, 1160)]),
    fillOf(0xC1965C),
  );
  for (final (x0, y0, x1, y1) in const [
    (286.0, 802.0, 1250.0, 1100.0), (290.0, 846.0, 1010.0, 1106.0), //
    (300.0, 896.0, 800.0, 1126.0),
    (314.0, 960.0, 640.0, 1106.0),
    (320.0, 1012.0, 470.0, 1086.0),
  ]) {
    canvas.drawLine(Offset(x0, y0), Offset(x1, y1), lineOf(0xF6E2BC, 7));
    canvas.drawLine(Offset(x0, y0 + 7), Offset(x1, y1 + 7), lineOf(0xB98F56, 4));
  }
  canvas.restore();
  canvas.drawLine(const Offset(270, 748), const Offset(1346, 1092), lineOf(0xF6E2BC, 13));
  canvas.drawLine(const Offset(274, 757), const Offset(1346, 1100), lineOf(0x8E7A5E, 7));

  // The rock at its left end, with the round intake works, and the grove at its right.
  final random = Random(11);
  canvas.drawPath(
    _smooth(const [
        (-740, 640),
        (-300, 610),
        (0, 604),
        (120, 606),
        (200, 650),
        (270, 700),
        (292, 760), //
        (270, 800), (284, 880), (310, 980), (330, 1080), (300, 1200),
      ])
      ..lineTo(-740, 1200)
      ..close(),
    fillOf(0xB98A55),
  );
  canvas.drawPath(
    polygon(const [
      (292, 760),
      (270, 800),
      (284, 880),
      (310, 980),
      (330, 1080),
      (250, 1080),
      (240, 960), //
      (206, 880), (222, 800),
    ]),
    fillOf(0x94693B),
  );
  canvas.drawRect(const Rect.fromLTRB(196, 690, 264, 716), fillOf(0xF1E3C8));
  canvas.drawRect(const Rect.fromLTRB(206, 672, 222, 692), fillOf(0xD9705A));
  canvas.drawOval(const Rect.fromLTRB(238, 704, 288, 730), fillOf(0xF1E3C8));
  canvas.drawOval(const Rect.fromLTRB(246, 707, 280, 722), fillOf(0x8E7A5E));
  void grove(double left, double top, double right, double bottom, int count) {
    for (var i = 0; i < count; i++) {
      final x = left + random.nextDouble() * (right - left);
      final y = top + (bottom - top) * i / count;
      final h = 26.0 + random.nextInt(22);
      canvas.drawPath(
        polygon([(x, y - h), (x + h * .34, y), (x - h * .34, y)]),
        fillOf(i % 3 == 0 ? 0x3C7D45 : 0x23562F),
      );
    }
  }

  grove(-700, 640, 230, 740, 90);
  grove(150, 760, 250, 960, 40);
  grove(-700, 820, 120, 1000, 46);
  canvas.drawPath(
    _smooth(const [
      (1212, 1002), (1270, 988), (1420, 996), (1560, 1010), (1700, 980), (2340, 960), //
      (2340, 1300), (1330, 1300), (1330, 1086),
    ])..close(),
    fillOf(0xB98A55),
  );
  // The road that winds off from its right end.
  canvas.drawPath(
    _smooth(const [
      (1340, 1096),
      (1450, 1072),
      (1600, 1070),
      (1740, 1090),
      (1700, 1040),
      (1640, 1010), //
      (1720, 990), (1900, 1000),
    ]),
    lineOf(0x8E7A5E, 14)..strokeJoin = StrokeJoin.round,
  );
  grove(1280, 980, 1440, 1050, 44);
  canvas.restore();
  // Trees and villas at its foot.
  drawLand(canvas, 0x2F6B3C, const [
    (-760, 6), (-430, 0), (-240, 26), (0, 46), (190, 40), (460, 30), (760, 16), //
  ]);
  drawBushes(canvas, random, 0x23562F, 130, const Rect.fromLTRB(-760, 14, 760, 60), 12);
  for (final (x, y, w) in const [
    (-332.0, 22.0, 40.0),
    (62.0, 62.0, 46.0),
    (-150.0, 58.0, 30.0),
    (520.0, 44.0, 38.0), //
    (-560.0, 34.0, 34.0), (236.0, 60.0, 28.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y - w * .5, w, w * .5), fillOf(0xF1E3C8));
    canvas.drawRect(
      Rect.fromLTWH(x + w * .7, y - w * .5, w * .3, w * .5),
      fillOf(0xC7B493),
    );
    canvas.drawRect(
      Rect.fromLTWH(x + w * .14, y - w * .7, w * .5, w * .22),
      fillOf(0xE2C39A),
    );
    for (var k = 0; k < 3; k++) {
      canvas.drawRect(
        Rect.fromLTWH(x + w * (.1 + k * .2), y - w * .36, w * .1, w * .14),
        fillOf(0x3B4A55),
      );
    }
  }
  const walls = [0xF1E3C8, 0xE2C39A, 0xD9705A, 0x5FA7A0, 0xF0B95A, 0xC7D3D0, 0xB3404A];
  // The town comes closer, down to the gardens.
  for (var row = 0; row < 4; row++) {
    if (row.isEven) {
      drawBushes(
        canvas,
        random,
        0x2F6B3C,
        60,
        Rect.fromLTRB(-760, 48 + row * 40, 760, 60 + row * 40),
        11 + row * 6,
      );
    }
    drawHouses(
      canvas,
      random,
      base: (x) => 80 + row * 30 + row * row * 5 - x.abs() * .03,
      from: -770 + row * 13,
      to: 760,
      walls: walls,
      window: 0x3B4A55,
      size: .78 + row * .3,
    );
  }
  drawGround(canvas, 0x1E4F33, 236);
  for (final (x, h) in const [
    (-350.0, 170.0), (-316.0, 130.0), (338.0, 186.0), (-520.0, 150.0), (560.0, 160.0), //
  ]) {
    drawPoplar(canvas, x, 262, h, 0x23562F);
  }
  drawBushes(canvas, random, 0x1E4F33, 80, const Rect.fromLTRB(-760, 232, 760, 262), 34);
  drawBushes(canvas, random, 0x3C7D45, 40, const Rect.fromLTRB(-760, 250, 760, 300), 22);
}

/// Sulaymaniyah: the Grand Millennium tower at dusk, below the ridge of Goizha.
void sulaymaniyah(Canvas canvas) {
  drawSky(canvas, 0x1F1847, 0x553A80, 0xE9795D);
  drawStars(canvas, Random(5), 0xFFE9C9, 130);
  drawMoon(canvas, const Offset(-236, -392), 34, 0xFFE3B0);
  drawCloud(canvas, -300, -470, 300, const Color(0x2EFFB9A0));
  drawCloud(canvas, 330, -392, 260, const Color(0x47FFC2A2));
  drawCloud(canvas, -250, -316, 220, const Color(0x59FFC2A2));
  // Goizha: the long ridge with its masts, and the shaded face with its spurs.
  drawLand(canvas, 0x5D4A86, const [
    (-760, -248), (-628, -243), (-520, -246), (-440, -242), (-340, -232), (-276, -236), //
    (-164, -208), (-84, -202), (44, -220), (130, -212), (244, -176), (380, -168),
    (560, -180), (760, -204),
  ]);
  for (final (x, h) in const [(-441.0, 46.0), (-424.0, 26.0)]) {
    canvas.drawLine(Offset(x, -240), Offset(x, -240 - h), lineOf(0x7E6AA0, 2.4));
  }
  drawLand(canvas, 0x6E5894, const [
    (-760, -150), (-644, -196), (-520, -140), (-380, -120), (0, -120), (760, -120), //
  ]);
  drawLand(canvas, 0x4F3F7A, const [
    (-760, -100), (-560, -112), (-420, -150), (-268, -190), (-156, -202), (-60, -190), //
    (52, -164), (172, -152), (372, -146), (484, -138), (572, -110), (760, -74),
  ]);
  for (final (x, y, w) in const [
    (-250.0, -186.0, 70.0), (-120.0, -196.0, 90.0), (70.0, -158.0, 80.0), //
    (240.0, -148.0, 70.0), (410.0, -142.0, 60.0),
  ]) {
    canvas.drawPath(
      polygon([
        (x, y),
        (x + w * .5, y + 40),
        (x + w * 1.5, y + 90),
        (x + w * .3, y + 86),
      ]),
      fillOf(0x463870),
    );
  }
  drawLand(canvas, 0x41356B, const [
    (-760, -96), (-440, -104), (-120, -92), (240, -106), (760, -98), //
  ]);
  final random = Random(7);
  for (var i = 0; i < 130; i++) {
    final at = Offset(
      sceneLeft + random.nextDouble() * sceneWidth,
      -120 + random.nextDouble() * 80,
    );
    canvas.drawCircle(at, 2.4, fillOf(i.isEven ? 0xF6C667 : 0xF09A5A));
  }
  // The hotel on its hill, from the town's side: the glass sail on the left, the bay of
  // balconies behind its curved white frame, and the straight shaft with a glass foot.
  canvas.save();
  _measured(canvas, 1035, 773, 1.22);
  void face(int color, List<(double, double)> points) =>
      canvas.drawPath(polygon(points), fillOf(color));
  face(0x4F4078, const [
    (900, 800),
    (940, 782),
    (1330, 782),
    (1370, 800),
    (1370, 840),
    (900, 840),
  ]);
  // The halls round its foot.
  face(0xCBB8C9, const [
    (1110, 746), (1160, 742), (1164, 735), (1296, 733), (1298, 764), (1322, 768), //
    (1322, 792), (1110, 792),
  ]);
  face(0xA992AE, const [(1183, 742), (1210, 748), (1222, 790), (1176, 790)]);
  face(0xA992AE, const [(1266, 748), (1298, 740), (1298, 790), (1272, 790)]);
  for (var x = 1214.0; x < 1262; x += 7) {
    canvas.drawRect(Rect.fromLTWH(x, 755, 4, 30), fillOf(0xF6C667));
  }
  for (final x in const [1121.0, 1130.0, 1139.0]) {
    canvas.drawRect(Rect.fromLTWH(x, 751, 6, 39), fillOf(0x2C6C8E));
  }
  face(0xCBB8C9, const [(961, 749), (984, 742), (1112, 742), (1116, 790), (961, 790)]);
  face(0x2C6C8E, const [(975, 750), (1044, 747), (1044, 762), (972, 763)]);
  face(0xE0CFC0, const [(961, 766), (1030, 762), (1012, 780), (961, 782)]);
  for (var x = 1062.0; x < 1108; x += 7.4) {
    canvas.drawRect(Rect.fromLTWH(x, 748, 5, 12), fillOf(0xF6C667));
    if (x < 1096) canvas.drawRect(Rect.fromLTWH(x, 766, 5, 14), fillOf(0xF6C667));
  }

  final sail = _smooth(const [
    (999, 531), (992, 570), (987, 612), (985, 660), (987, 742), //
  ])..lineTo(1018, 742);
  _smooth(const [(1018, 742), (1017, 660), (1019, 605), (1026, 565), (1036, 531)], sail);
  canvas.drawPath(sail..close(), fillOf(0x2C6C8E));
  canvas.save();
  canvas.clipPath(sail);
  final turned = _smooth(const [(1004, 531), (997, 580), (994, 640), (996, 742)]);
  canvas.drawPath(
    turned
      ..lineTo(970, 742)
      ..lineTo(970, 531),
    fillOf(0x1C4C6E),
  );
  for (var y = 540.0; y < 742; y += 8.6) {
    canvas.drawLine(Offset(980, y), Offset(1040, y), lineOf(0x4E95B0, 1.1));
  }
  canvas.restore();
  // The bay, and the 24 balconies that glow violet at night.
  const inner = [
    (1050.0, 508.0),
    (1044.0, 540.0),
    (1036.0, 580.0),
    (1031.0, 620.0),
    (1029.5, 660.0), //
    (1030.0, 742.0),
  ];
  final bay = _smooth(inner)
    ..lineTo(1068, 742)
    ..lineTo(1067, 508)
    ..close();
  canvas.drawPath(bay, fillOf(0x2B1F66));
  canvas.save();
  canvas.clipPath(bay);
  for (var i = 0; i < 24; i++) {
    final y = 533 + i * 8.5;
    canvas.drawRect(Rect.fromLTRB(1024, y, 1055 + i * .17, y + 3.4), fillOf(0x9A6BFF));
  }
  canvas.restore();
  // The curved frame, open like a ladder, and its arms over the roof.
  final frame = _smooth(const [
    (1050, 503), (1044, 540), (1036, 580), (1031, 620), (1029.5, 660), (1030, 742), //
  ])..lineTo(1017, 742);
  _smooth(const [(1017, 742), (1017, 650), (1019, 605), (1026, 565), (1036, 531)], frame);
  canvas.drawPath(
    frame
      ..lineTo(1041, 516)
      ..lineTo(1012, 517)
      ..lineTo(1007, 531)
      ..lineTo(1002, 531)
      ..lineTo(1013, 507)
      ..lineTo(1050, 503)
      ..close(),
    fillOf(0xD9D3E6),
  );
  for (var y = 553.0; y < 696; y += 8.6) {
    final x = 1020.6 + 9.6 * pow(max(0, 640 - y) / 87, 1.8);
    canvas.drawRect(Rect.fromLTWH(x, y, 3.4, 5.6), fillOf(0x43608A));
  }
  face(0xD9D3E6, const [
    (1048, 503), (1067, 504), (1067, 531), (1063, 531), (1063, 516), (1046, 516), //
  ]);
  // The shaft, with its stair of glass, and the glass foot.
  final foot = _smooth(const [(1084, 694), (1092, 716), (1109, 742)])..lineTo(1083, 742);
  canvas.drawPath(foot..close(), fillOf(0x56809C));
  final glint = _smooth(const [(1084, 694), (1092, 716), (1109, 742)])..lineTo(1101, 742);
  canvas.drawPath(glint..close(), fillOf(0x8FB9CE));
  face(0xD9D3E6, const [(1065, 523), (1082, 523), (1084, 742), (1068, 742)]);
  face(0x7A4BE8, const [(1069, 537), (1077, 537), (1079.5, 742), (1071.5, 742)]);
  for (var y = 546.0; y < 742; y += 8.6) {
    canvas.drawLine(Offset(1068, y), Offset(1080, y), lineOf(0xB7A2F0, .9));
  }
  for (var y = 526.0; y < 694; y += 8.6) {
    canvas.drawRect(Rect.fromLTWH(1082.4, y, 3, 4.6), fillOf(0xB9B0CF));
  }
  // The crown: neck, a round pod with a band of windows, and the mast.
  face(0xB9B0CF, const [(1040, 497), (1058, 497), (1060, 504), (1038, 504)]);
  canvas.drawPath(
    _smooth(const [
      (1018, 484), (1026, 493), (1039, 499), (1049.5, 500), (1060, 499), (1073, 493), //
      (1081, 484),
    ])..close(),
    fillOf(0x8FB9CE),
  );
  canvas.drawPath(
    _smooth(const [(1034, 496.5), (1049.5, 500), (1060, 499), (1073, 493), (1081, 484)])
      ..close(),
    fillOf(0x6E9BB8),
  );
  face(0x1C4C6E, const [(1019, 476), (1080, 476), (1080, 485), (1019, 485)]);
  for (var x = 1024.0; x < 1080; x += 7) {
    canvas.drawLine(Offset(x, 477), Offset(x, 484), lineOf(0x8FB9CE, .9));
  }
  canvas.drawPath(
    _smooth(const [
      (1018, 477.5),
      (1025, 467.5),
      (1037, 461),
      (1049.5, 459),
      (1062, 461),
      (1074, 467.5), //
      (1081, 477.5),
    ])..close(),
    fillOf(0xCFE3EA),
  );
  canvas.drawPath(
    _smooth(const [(1054, 459.2), (1064, 462), (1074, 467.5), (1081, 477.5)])
      ..lineTo(1064, 477.5)
      ..close(),
    fillOf(0xA9C6D6),
  );
  canvas.drawRect(const Rect.fromLTRB(1046.5, 446, 1052.5, 460), fillOf(0xE9E4F2));
  for (var y = 447.0; y < 459; y += 3.4) {
    canvas.drawRect(Rect.fromLTWH(1044.6, y, 9.8, 1.5), fillOf(0xB9B0CF));
  }
  face(0xE9E4F2, const [(1047.4, 447), (1048.6, 420), (1050.4, 420), (1051.6, 447)]);
  canvas.restore();

  const walls = [0x6B5B8C, 0x574A7C, 0x7D6A94, 0x4B3F70];
  for (var row = 0; row < 3; row++) {
    // They leave the hill of the hotel free.
    for (final (from, to) in const [(-760.0, -120.0), (352.0, 760.0)]) {
      drawHouses(
        canvas,
        random,
        base: (x) => -34 + row * 26,
        from: from,
        to: to,
        walls: walls,
        window: 0xF6C667,
        size: row == 0 ? 1 : .9,
        lit: row == 0 ? .5 : .4,
      );
    }
  }
  // The lit streets come closer.
  for (var row = 0; row < 4; row++) {
    drawBushes(
      canvas,
      random,
      0x2A2150,
      50,
      Rect.fromLTRB(-760, 20 + row * 46, 760, 34 + row * 46),
      15 + row * 6,
    );
    drawHouses(
      canvas,
      random,
      base: (x) => 62 + row * 46 + row * row * 5 + x * .02 * (row.isEven ? 1 : -1),
      from: -775 + row * 11,
      to: 760,
      walls: const [
        [0x5E4F84, 0x4E4276, 0x6E5C8E],
        [0x54467C, 0x463A6C, 0x625186],
        [0x483C70, 0x3C3162, 0x55477C],
        [0x3C3162, 0x322856, 0x483C70],
      ][row],
      window: 0xF6C667,
      size: 1.15 + row * .28,
      lit: .42,
    );
  }
  drawGround(canvas, 0x1B1440, 240);
  drawBushes(canvas, random, 0x1B1440, 90, const Rect.fromLTRB(-760, 236, 760, 266), 34);
}

/// Halabja: the monument, its crown of metal fingers above the hall roofed in stones.
void halabja(Canvas canvas) {
  drawSky(canvas, 0x101A2C, 0x2B3E5C, 0x8898AE);
  drawStars(canvas, Random(8), 0xD8DCE3, 90);
  drawCloud(canvas, -300, -1018, 255, const Color(0x14FFFFFF));
  drawCloud(canvas, 320, -880, 260, const Color(0x12FFFFFF));
  drawCloud(canvas, 330, -330, 260, const Color(0x2EFFFFFF));
  drawCloud(canvas, -340, -270, 230, const Color(0x24FFFFFF));
  // White doves.
  drawBirds(canvas, const Color(0xFFF1F3F6), const [
    (-250, -404, 56),
    (-186, -424, 44),
    (-306, -430, 32),
    (222, -420, 48),
    (276, -388, 34), //
  ]);
  drawLand(canvas, 0x3A4A63, const [
    (-760, -120), (-500, -176), (-240, -140), (60, -166), (380, -196), (760, -130), //
  ]);
  // The hall with its cone of ribs, which end above the neck in bent metal fingers.
  canvas.save();
  _measured(canvas, 545, 1016, .53);
  void face(int color, List<(double, double)> points) =>
      canvas.drawPath(polygon(points), fillOf(color));
  // One face of the cone, between its left and right edges at the heights in [levels].
  const levels = [530.0, 600.0, 650.0, 700.0, 750.0, 800.0, 850.0, 900.0, 950.0];
  void band(int color, List<double> left, List<double> right) {
    final path = _smooth([for (final (i, x) in left.indexed) (x, levels[i])]);
    final back = [for (final (i, x) in right.indexed) (x, levels[i])];
    canvas.drawPath(_smooth(back.reversed.toList(), path)..close(), fillOf(color));
  }

  const west = [450.0, 434.0, 416.0, 398.0, 374.0, 342.0, 302.0, 250.0, 200.0];
  const east = [630.0, 650.0, 668.0, 689.0, 716.0, 756.0, 796.0, 848.0, 910.0];
  band(0x243861, west, east);
  // Glass: lighter where the sky is in it.
  band(
    0x2B4270,
    const [482, 478, 466, 450, 434, 412, 384, 348, 300],
    const [499, 496, 491, 486, 476, 465, 455, 440, 420],
  );
  band(
    0x1E2F55,
    const [524, 522, 520, 516, 510, 502, 492, 480, 462],
    const [541, 544, 547, 551, 558, 564, 570, 576, 583],
  );
  band(
    0x1E2F55,
    const [627, 636, 652, 672, 693, 720, 756, 808, 860],
    const [630, 650, 668, 689, 716, 756, 796, 848, 910],
  );
  final cone = _smooth([for (final (i, x) in west.indexed) (x, levels[i])]);
  _smooth([for (final (i, x) in east.indexed) (x, levels[i])].reversed.toList(), cone);
  canvas.save();
  canvas.clipPath(cone..close());
  for (var y = 664.0; y < 950; y += 34) {
    canvas.drawLine(Offset(180, y + 12), Offset(920, y - 6), lineOf(0x152344, 2.4));
  }
  canvas.restore();
  // The six ribs one sees: the side in shade, then the front.
  for (final (side, front, left, right, edge) in const [
    (
      0x7F889B,
      0xD8DCE3,
      [450.0, 437.0, 419.0, 400.0, 378.0, 347.0, 304.0, 259.0, 212.0],
      [460.0, 448.0, 430.0, 414.0, 391.0, 360.0, 323.0, 277.0, 230.0],
      [465.0, 455.0, 441.0, 425.0, 404.0, 376.0, 340.0, 296.0, 250.0],
    ),
    (
      0x59647C,
      0xE6E9EE,
      [467.0, 455.0, 442.0, 427.0, 411.0, 388.0, 357.0, 322.0, 278.0],
      [482.0, 474.0, 463.0, 450.0, 434.0, 411.0, 381.0, 347.0, 300.0],
      [484.0, 478.0, 470.0, 463.0, 449.0, 430.0, 405.0, 372.0, 330.0],
    ),
    (
      0x59647C,
      0xB2B9C6,
      [500.0, 496.0, 491.0, 486.0, 476.0, 465.0, 455.0, 440.0, 420.0],
      [521.0, 520.0, 515.0, 508.0, 499.0, 487.0, 477.0, 464.0, 444.0],
      [524.0, 525.0, 522.0, 518.0, 511.0, 503.0, 494.0, 482.0, 464.0],
    ),
    (
      0x59647C,
      0x9AA3B4,
      [541.0, 544.0, 547.0, 551.0, 558.0, 564.0, 570.0, 576.0, 583.0],
      [557.0, 564.0, 572.0, 576.0, 581.0, 588.0, 595.0, 601.0, 610.0],
      [557.0, 564.0, 572.0, 576.0, 581.0, 588.0, 595.0, 601.0, 610.0],
    ),
    (
      0x4A5570,
      0x8D96A8,
      [577.0, 588.0, 601.0, 615.0, 629.0, 651.0, 676.0, 701.0, 732.0],
      [597.0, 610.0, 624.0, 638.0, 654.0, 678.0, 699.0, 722.0, 762.0],
      [572.0, 580.0, 590.0, 602.0, 614.0, 632.0, 654.0, 678.0, 708.0],
    ),
    (
      0x4A5570,
      0xA9B0BF,
      [605.0, 620.0, 635.0, 653.0, 676.0, 705.0, 737.0, 787.0, 836.0],
      [622.0, 635.0, 651.0, 671.0, 692.0, 719.0, 755.0, 808.0, 860.0],
      [601.0, 613.0, 626.0, 641.0, 660.0, 685.0, 715.0, 756.0, 800.0],
    ),
  ]) {
    if (edge.last < left.last) {
      band(side, edge, left);
    } else {
      band(side, right, edge);
    }
    band(front, left, right);
  }

  // The fingers at the back, and the ball of wire hoops they hold.
  face(0x4A5570, const [(523, 346), (538, 346), (538, 500), (512, 490), (518, 400)]);
  face(0x4A5570, const [
    (558, 347),
    (573, 346),
    (585, 390),
    (585, 430),
    (572, 500),
    (556, 500),
  ]);
  face(0xC7CDD7, const [(480, 378), (482, 412), (474, 456), (459, 430), (460, 420)]);
  for (var y = 372.0; y < 484; y += 8) {
    final reach = 40 * sqrt(1 - pow((y - 428) / 60, 2));
    canvas.drawArc(
      Rect.fromCenter(center: Offset(548, y), width: reach * 2, height: 9),
      0,
      pi,
      false,
      lineOf(0xA9B0BF, 1.8),
    );
  }
  canvas.drawRect(const Rect.fromLTRB(535, 350, 539, 500), fillOf(0xE6E9EE));
  canvas.drawLine(const Offset(541, 312), const Offset(541, 206), lineOf(0xC7CDD7, 3));
  // The bowl they rise from.
  face(0x303C56, const [
    (374, 452), (424, 442), (480, 436), (499, 437), (512, 474), (536, 498), (543, 440), //
    (562, 435), (572, 500), (584, 480), (601, 436), (617, 435), (672, 438), (692, 462),
    (628, 530), (451, 530),
  ]);
  // The great finger on the left.
  face(0x59647C, const [
    (386, 354), (463, 281), (484, 305), (424, 361), (419, 425), (424, 446), (466, 518), //
    (387, 439),
  ]);
  face(0x3A4761, const [(373, 365), (380, 358), (380, 442), (374, 452)]);
  face(0xE6E9EE, const [(379, 358), (387, 354), (387, 438), (379, 443)]);
  face(0x8D96A8, const [(374, 452), (387, 439), (462, 520), (451, 530)]);
  // The second, nearly side on.
  face(0x3A4761, const [
    (424, 361), (481, 307), (497, 317), (480, 357), (460, 386), (459, 430), (471, 455), //
    (497, 494), (482, 516), (437, 442), (437, 368), (424, 372),
  ]);
  face(0xD8DCE3, const [(424, 371), (466, 336), (438, 368)]);
  face(0x9AA3B4, const [(424, 371), (438, 368), (437, 441), (423, 444)]);
  face(0x7F889B, const [(423, 444), (437, 441), (480, 516), (466, 519)]);
  // The three in front.
  face(0x303C56, const [
    (517, 310), (521, 330), (514, 353), (517, 362), (508, 385), (507, 425), (517, 452), //
    (512, 480), (499, 440), (499, 361),
  ]);
  face(0xC7CDD7, const [(500, 310), (517, 310), (500, 361), (480, 362)]);
  face(0x8D96A8, const [(480, 362), (500, 361), (499, 438), (480, 438)]);
  face(0x59647C, const [(480, 438), (499, 438), (522, 514), (500, 516)]);
  face(0x303C56, const [(533, 310), (540, 361), (543, 435), (537, 400)]);
  face(0xE6E9EE, const [(533, 310), (551, 310), (560, 361), (540, 361)]);
  face(0xA9B0BF, const [(540, 361), (560, 361), (562, 435), (543, 435)]);
  face(0x6C768C, const [(543, 435), (562, 435), (562, 514), (543, 514)]);
  face(0x303C56, const [
    (576, 356), (598, 361), (601, 436), (592, 480), (586, 425), (585, 385), //
  ]);
  face(0xE6E9EE, const [(567, 308), (561, 325), (598, 366), (600, 360)]);
  face(0x9AA3B4, const [(567, 308), (583, 309), (606, 344), (615, 362), (598, 362)]);
  face(0x7F889B, const [(598, 361), (615, 362), (617, 435), (601, 436)]);
  face(0x59647C, const [(601, 436), (617, 435), (601, 512), (580, 514)]);
  face(0xC7CDD7, const [(579, 453), (586, 481), (577, 505), (571, 482)]);
  // And the two on the right, from their dark side.
  face(0x3A4761, const [
    (606, 341), (622, 350), (692, 412), (693, 463), (630, 530), (606, 514), (640, 440), //
    (617, 435), (615, 362),
  ]);
  face(0x59647C, const [(606, 341), (622, 350), (692, 412), (687, 412), (660, 398)]);
  face(0x8D96A8, const [(662, 399), (671, 400), (672, 438), (662, 441)]);
  face(0x7F889B, const [(662, 441), (672, 438), (618, 517), (606, 513)]);
  face(0xA9B0BF, const [(687, 411), (692, 412), (693, 463), (687, 456)]);
  canvas.drawPath(
    _smooth(const [(451, 529), (490, 516), (545, 512), (600, 516), (629, 527)])
      ..lineTo(631, 538)
      ..quadraticBezierTo(540, 522, 451, 540)
      ..close(),
    fillOf(0xD8DCE3),
  );

  // The hall itself: trees and a side wing, dark glass between piers, an ochre band.
  final random = Random(16);
  drawBushes(
    canvas,
    random,
    0x1A2B33,
    26,
    const Rect.fromLTRB(-860, 1010, 120, 1190),
    60,
  );
  drawBushes(
    canvas,
    random,
    0x1A2B33,
    20,
    const Rect.fromLTRB(1600, 1010, 1960, 1190),
    60,
  );
  canvas.drawRect(const Rect.fromLTRB(20, 1078, 1610, 1222), fillOf(0x8E8878));
  canvas.drawRect(const Rect.fromLTRB(1256, 1066, 1610, 1222), fillOf(0x9B937F));
  for (final x in const [1330.0, 1430.0, 1530.0]) {
    canvas.drawRect(Rect.fromLTWH(x, 1108, 46, 70), fillOf(0x18233A));
  }
  canvas.drawRect(const Rect.fromLTRB(20, 1128, 205, 1140), fillOf(0x5C5448));
  canvas.drawRect(const Rect.fromLTRB(20, 1086, 205, 1096), fillOf(0x5C5448));
  canvas.drawRect(const Rect.fromLTRB(205, 1078, 1258, 1212), fillOf(0x141D30));
  for (final (x, w) in const [
    (232.0, 18.0), (346.0, 24.0), (614.0, 26.0), (862.0, 24.0), (1050.0, 24.0), //
    (1236.0, 22.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, 1078, w, 134), fillOf(0xA79F8C));
    canvas.drawRect(Rect.fromLTWH(x + w * .7, 1078, w * .3, 134), fillOf(0x7D7666));
  }
  for (final x in const [420.0, 500.0, 700.0, 780.0, 950.0, 1140.0]) {
    canvas.drawRect(Rect.fromLTWH(x, 1090, 3, 122), fillOf(0x3A4761));
  }
  // The cloud of stone on its roof, three rows deep.
  for (final (y, r, shade, body, light) in const [
    (950.0, 72.0, 0x4F4E4B, 0x74726B, 0x8B8980),
    (980.0, 62.0, 0x565550, 0x827F76, 0x9D9A8F),
    (1010.0, 52.0, 0x5F5D58, 0x918E84, 0xB0ADA2),
  ]) {
    for (var x = 160.0 + r * .5; x < 1580; x += r * 1.46) {
      final size = r * (.86 + random.nextDouble() * .34);
      final low = x > 1240 || x < 200 ? 14 : 0;
      final stone = Rect.fromCenter(
        center: Offset(x, y + low + random.nextInt(10)),
        width: size * 1.9,
        height: size * 1.36,
      );
      canvas.drawOval(stone, fillOf(shade));
      canvas.save();
      canvas.clipPath(Path()..addOval(stone));
      canvas.drawOval(stone.translate(-size * .13, -size * .12), fillOf(body));
      canvas.drawOval(
        Rect.fromCenter(
          center: stone.center - Offset(size * .3, size * .38),
          width: size,
          height: size * .42,
        ),
        fillOf(light),
      );
      canvas.restore();
    }
  }
  canvas.drawPath(
    _smooth(const [(203, 1036), (420, 1026), (640, 1021), (900, 1022), (1258, 1034)])
      ..lineTo(1258, 1088)
      ..cubicTo(1000, 1078, 480, 1072, 203, 1096)
      ..close(),
    fillOf(0xA98F56),
  );
  canvas.drawRect(const Rect.fromLTRB(1258, 1046, 1612, 1072), fillOf(0xA98F56));
  for (var x = 256.0; x < 1250; x += 53) {
    canvas.drawLine(Offset(x, 1032), Offset(x, 1080), lineOf(0x8A7443, 2.4));
  }
  canvas.restore();
  canvas.drawRect(const Rect.fromLTRB(sceneLeft, 102, sceneRight, 112), fillOf(0xC9BD9F));
  drawGround(canvas, 0x24483F, 112);
  drawLand(canvas, 0x1D3E37, const [(-760, 146), (-300, 134), (160, 150), (760, 136)]);
  drawLand(canvas, 0x17342F, const [(-760, 196), (-200, 206), (260, 194), (760, 210)]);
  // The path through the garden.
  canvas.drawPath(
    polygon(const [(-42, 112), (42, 112), (108, 300), (-108, 300)]),
    fillOf(0x8D939C),
  );
  canvas.drawPath(
    polygon(const [(15, 112), (42, 112), (108, 300), (48, 300)]),
    fillOf(0x747B87),
  );
  // Narcissus on both sides, which flowers here in March, larger towards the front.
  for (var row = 0; row < 9; row++) {
    final near = row / 8, y = 126 + 134 * pow(near, 1.2);
    final size = .42 + 1.13 * near, gap = 26 + 42 * near;
    for (var x = sceneLeft + random.nextDouble() * gap; x < sceneRight; x += gap) {
      final at = Offset(
        x + (random.nextDouble() - .5) * gap * .6,
        y + (random.nextDouble() - .5) * gap * .4,
      );
      if (at.dx.abs() < 46 + (at.dy - 118) * .36 + 12 * size) continue;
      drawNarcissus(canvas, at, size, (random.nextDouble() - .5) * .5);
    }
  }
}

/// Zakho: Delal Bridge over the Khabur, five uneven arches among the boulders of the river.
void zakho(Canvas canvas) {
  drawSky(canvas, 0x15508C, 0x3286C0, 0xB4D9E6);
  drawCloud(canvas, 290, -1018, 238, const Color(0x2EFFFFFF));
  drawCloud(canvas, -330, -880, 240, const Color(0x24FFFFFF));
  drawCloud(canvas, 380, -560, 230, const Color(0x2EFFFFFF));
  drawCloud(canvas, -350, -372, 210, const Color(0xB3FFFFFF));
  drawCloud(canvas, 60, -330, 150, const Color(0xD9FFFFFF));
  drawCloud(canvas, 400, -290, 170, const Color(0x99FFFFFF));
  // Storks on their way along the river.
  drawBirds(canvas, const Color(0xFFFFFFFF), const [
    (190, -404, 50), (246, -380, 38), (146, -372, 32), (284, -414, 28), //
    (-250, -1036, 46), (-200, -1060, 36), (-168, -1024, 28),
  ]);
  canvas.save();
  _measured(canvas, 560, 345, 1.42);
  void face(int color, List<(double, double)> points) =>
      canvas.drawPath(polygon(points), fillOf(color));
  void round(int color, List<(double, double)> points) =>
      canvas.drawPath(_smooth(points)..close(), fillOf(color));

  // The town and the banks behind: a slope of gravel on the left with low houses, trees and
  // white walls behind the great arch, a road bridge and green fields behind the next ones.
  for (final (x, y, w, h, color) in const [
    (20.0, 176.0, 34.0, 26.0, 0xD8C3A2), (62.0, 172.0, 44.0, 26.0, 0xE9DDC6), //
    (112.0, 180.0, 40.0, 22.0, 0xF6F3EA), (156.0, 175.0, 42.0, 28.0, 0xE3CBA4),
    (200.0, 189.0, 22.0, 12.0, 0xF6F3EA),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), fillOf(color));
    canvas.drawRect(Rect.fromLTWH(x, y, w, 2.6), fillOf(0xB98E68));
    for (var i = x + 5; i < x + w - 5; i += 9) {
      canvas.drawRect(Rect.fromLTWH(i, y + 7, 3.6, 5), fillOf(0x5C6B74));
    }
  }
  void tree(double x, double y, double r, [int color = 0x2C5237]) => canvas.drawPath(
    Path()
      ..addOval(Rect.fromCenter(center: Offset(x, y), width: r * 1.7, height: r * 1.7))
      ..addOval(
        Rect.fromCenter(center: Offset(x - r, y + r), width: r * 1.6, height: r * 1.6),
      )
      ..addOval(
        Rect.fromCenter(center: Offset(x + r, y + r), width: r * 1.6, height: r * 1.6),
      )
      ..addRect(Rect.fromLTRB(x - r * .9, y + r * .6, x + r * .9, y + r * 1.8)),
    fillOf(color),
  );
  tree(231, 184, 7);
  // The minaret.
  face(0xF6F3EA, const [(276.6, 190), (277, 164), (281, 164), (281.4, 190)]);
  face(0x4E7F86, const [(275, 159), (283, 159), (282, 164.5), (276, 164.5)]);
  face(0xF6F3EA, const [(277, 159), (277.4, 151), (279, 143), (280.6, 151), (281, 159)]);
  // Behind the great arch.
  tree(390, 199, 15, 0x3F7443);
  tree(424, 193, 17, 0x25472F);
  tree(446, 208, 14, 0x25472F);
  tree(369, 212, 11, 0x3F7443);
  tree(408, 210, 14, 0x34643C);
  face(0xF6F3EA, const [(355, 228), (412, 230), (470, 227), (470, 242), (355, 242)]);
  face(0xC8D3D2, const [(355, 236), (470, 238), (470, 242), (355, 242)]);
  tree(416, 224, 8, 0x25472F);
  face(0xC8AE86, const [(345, 240), (400, 238), (470, 241), (470, 262), (345, 262)]);
  face(0xA98D68, const [(345, 252), (470, 254), (470, 262), (345, 262)]);
  // Behind the next ones.
  face(0xA9B7A8, const [
    (490, 219),
    (530, 214),
    (570, 217),
    (640, 214),
    (735, 220),
    (735, 240),
    (490, 240),
  ]);
  for (final (x, w, h) in const [
    (512.0, 7.0, 9.0), (528.0, 9.0, 8.0), (541.0, 7.0, 11.0), (552.0, 9.0, 7.0), //
    (566.0, 8.0, 9.0), (578.0, 8.0, 6.0), (670.0, 13.0, 14.0), (692.0, 9.0, 8.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, 229 - h, w, h + 3), fillOf(0xF3EADB));
  }
  face(0x7FA356, const [
    (490, 232),
    (540, 228),
    (600, 224),
    (735, 229),
    (735, 275),
    (490, 262),
  ]);
  tree(522, 217, 5);
  tree(546, 223, 5, 0x3F7443);
  tree(561, 224, 4);
  tree(702, 230, 4.4, 0x3F7443);
  canvas.drawRect(const Rect.fromLTRB(490, 239, 735, 242), fillOf(0x55707A));
  canvas.drawRect(const Rect.fromLTRB(490, 234, 735, 239.4), fillOf(0xDCDDD6));
  for (final x in const [546.0, 583.0, 679.0]) {
    canvas.drawRect(Rect.fromLTRB(x, 241, x + 3.4, 254), fillOf(0xB4B9B4));
  }
  face(0xB79B70, const [(490, 252), (540, 253), (595, 250), (595, 262), (490, 262)]);
  tree(874, 199, 13, 0x2C5237);
  tree(892, 194, 14, 0x25472F);
  tree(985, 214, 12, 0x2C5237);

  // The river, winding down between the rocks.
  final random = Random(11);
  canvas.drawRect(const Rect.fromLTRB(20, 257, 1100, 980), fillOf(0x2386AE));
  face(0x4BA5C4, const [
    (352, 262),
    (450, 264),
    (436, 276),
    (412, 286),
    (330, 300),
    (300, 300),
  ]);
  round(0x1B739C, const [
    (440, 330),
    (520, 318),
    (640, 322),
    (720, 350),
    (690, 385),
    (640, 430),
    (660, 500),
    (600, 545), //
    (470, 560), (470, 460), (570, 420), (580, 360), (520, 338),
  ]);
  final glints = Path(), depths = Path();
  for (var i = 0; i < 230; i++) {
    final y = 262 + random.nextDouble() * 290;
    final x = 200 + random.nextDouble() * 640,
        w = 7 + random.nextDouble() * 13 + (y - 262) * .05;
    (i.isEven ? glints : depths)
      ..moveTo(x, y)
      ..quadraticBezierTo(x + w / 2, y - 1.8, x + w, y);
  }
  canvas.drawPath(glints, lineOf(0x63B7CF, 1.3)..strokeCap = StrokeCap.round);
  canvas.drawPath(depths, lineOf(0x155F88, 1.3)..strokeCap = StrokeCap.round);
  round(0xBFA183, const [
    (536, 266),
    (545, 260),
    (556, 258),
    (563, 261),
    (565, 267),
    (555, 271),
    (541, 274),
  ]);

  face(0x7FA356, const [(640, 240), (900, 240), (900, 300), (640, 300)]);
  face(0x9DB56B, const [
    (640, 247),
    (690, 250),
    (735, 246),
    (735, 254),
    (690, 259),
    (640, 255),
  ]);

  // The roadway: a short climb from the left, the crest over the great arch, and the long
  // fall to the right, its parapet broken.
  const road = [
    (196.0, 203.0), (220.0, 197.0), (240.0, 191.0), (250.0, 187.0), (270.0, 183.0), //
    (290.0, 178.0), (310.0, 172.0), (320.0, 169.0), (340.0, 165.0), (360.0, 161.0),
    (370.0, 158.0), (380.0, 157.0), (386.0, 157.6), (388.0, 156.0), (404.0, 155.0),
    (412.0, 154.0), (424.0, 153.0), (430.6, 154.0), (431.0, 158.0), (445.0, 160.4),
    (452.0, 160.6), (453.0, 163.0), (470.0, 165.0), (481.0, 165.6), (482.4, 162.0),
    (500.0, 164.0), (513.0, 166.4), (525.0, 167.0), (530.0, 170.0), (550.0, 172.0),
    (556.0, 174.4), (570.0, 176.0), (590.0, 178.0), (598.0, 179.0), (601.0, 181.0),
    (625.0, 186.0), (650.0, 189.0), (680.0, 191.6), (700.0, 196.0), (725.0, 199.0),
    (750.0, 204.0), (775.0, 209.0), (800.0, 211.0), (825.0, 215.0), (850.0, 218.0),
    (870.0, 221.0), (900.0, 224.0), (940.0, 229.0), (1000.0, 237.0), (1100.0, 250.0),
  ];
  // Of each arch the edge, and what one sees through it past the vault.
  const great = [
    (418.0, 172.0), (428.0, 180.0), (436.0, 189.0), (443.0, 200.0), (449.0, 212.0), //
    (453.0, 222.0),
    (456.0, 232.0),
    (457.0, 241.0),
    (454.0, 252.0),
    (450.0, 263.0),
    (447.0, 274.0),
  ];
  const second = [
    (568.0, 191.0), (575.0, 196.0), (581.0, 203.0), (587.0, 212.0), (590.5, 220.0), //
    (592.0, 230.0), (593.0, 245.0), (593.0, 266.0),
  ];
  const third = [
    (664.6, 270.0), (664.6, 250.0), (666.0, 240.0), (670.0, 232.0), (676.0, 226.6), //
    (682.0, 223.0),
  ];
  const arches = [
    (
      [
        (246.0, 241.0), (246.6, 234.0), (249.0, 227.0), (253.0, 220.0), (258.0, 216.0), //
        (262.0, 215.0), (266.0, 213.0), (270.0, 217.0), (274.0, 219.0), (275.0, 224.0),
        (279.0, 226.0), (280.6, 234.0), (280.0, 244.0), (279.0, 254.0), (246.0, 254.0),
      ],
      [(272.0, 224.0), (276.0, 224.4), (279.0, 228.0), (277.0, 232.0), (272.0, 231.0)],
    ),
    (
      [
        (340.0, 274.0), (340.6, 244.0), (342.6, 230.0), (346.0, 218.0), (350.0, 209.0), //
        (358.0, 197.0), (366.0, 187.0), (374.0, 179.0), (382.0, 172.0), (390.0, 168.0),
        (398.0, 166.0), (408.0, 167.4), ...great,
      ],
      [
        (358.0, 274.0), (358.6, 244.0), (360.0, 228.0), (363.0, 217.0), (369.0, 207.0), //
        (377.0, 197.0), (387.0, 187.0), (397.0, 179.0), (407.0, 173.4), ...great,
      ],
    ),
    (
      [
        (509.0, 266.0), (505.6, 250.0), (500.0, 239.0), (497.0, 230.0), (499.4, 220.0), //
        (504.0, 210.0), (511.0, 200.0), (518.0, 193.6), (528.0, 189.0), (540.0, 186.6),
        (550.0, 186.0), (560.0, 187.6), ...second,
      ],
      [
        (509.0, 266.0), (507.0, 250.0), (509.0, 238.0), (510.0, 226.0), (512.0, 216.0), //
        (517.0, 207.0), (524.0, 199.6), (533.0, 194.0), (542.0, 191.4), (552.0, 190.4),
        (561.0, 190.6), ...second,
      ],
    ),
    (
      [
        ...third, (690.0, 220.4), (698.0, 220.0), (706.0, 222.8), (713.0, 227.6), //
        (719.0, 234.0), (723.4, 241.0), (726.0, 250.0), (726.0, 262.0), (725.0, 275.0),
      ],
      [
        ...third, (690.0, 222.0), (698.0, 224.6), (706.0, 230.0), (712.6, 237.0), //
        (717.0, 245.0), (718.0, 255.0), (717.0, 275.0),
      ],
    ),
    (
      [
        (838.0, 286.0), (838.0, 246.0), (840.0, 240.0), (846.0, 237.0), (854.0, 236.0), //
        (863.0, 236.4), (869.0, 239.6), (872.0, 246.0), (872.0, 286.0),
      ],
      [
        (838.0, 270.0), (838.0, 246.0), (840.0, 241.0), (845.0, 238.6), (849.0, 241.0), //
        (849.6, 254.0), (849.0, 270.0),
      ],
    ),
  ];
  final edges = Path(), through = Path();
  for (final (edge, beyond) in arches) {
    edges.addPath(_smooth(edge)..close(), Offset.zero);
    through.addPath(_smooth(beyond)..close(), Offset.zero);
  }
  final body = polygon(const [...road, (1100, 292), (591, 292), (591, 266), (196, 266)]);
  final bridge = Path.combine(PathOperation.difference, body, edges);
  final vaults = Path.combine(PathOperation.difference, edges, through);

  canvas.drawPath(vaults, fillOf(0x59402F));
  canvas.save();
  canvas.clipPath(vaults);
  // Light on the foot of the great vault, and the small arches all in the dark.
  face(0xA67B50, const [
    (338, 268),
    (338, 236),
    (345, 229),
    (351, 233),
    (357, 243),
    (360, 268),
  ]);
  face(0x33251E, const [(240, 205), (284, 205), (284, 256), (240, 256)]);
  face(0x33251E, const [(836, 232), (876, 232), (876, 290), (836, 290)]);
  final rings = Path();
  for (final d in const [5.0, 10.0]) {
    rings
      ..addPath(_smooth(arches[1].$1), Offset(d * 1.3, d * .6))
      ..addPath(_smooth(arches[2].$1), Offset(d * .7, d * .4));
  }
  canvas.drawPath(rings, lineOf(0x473225, 1));
  canvas.restore();

  canvas.drawPath(bridge, fillOf(0xDFB07A));
  canvas.save();
  canvas.clipPath(bridge);
  // Old smooth walling on the left, rough pale blocks from the third pier on, and grey
  // rubble at the far end.
  face(0xE7C293, const [
    (190, 150),
    (318, 150),
    (322, 200),
    (338, 236),
    (338, 270),
    (190, 270),
  ]);
  face(0xEBD3AB, const [
    (601, 150),
    (735, 150),
    (733, 205),
    (738, 226),
    (730, 250),
    (732, 300),
    (590, 300),
    (590, 262), //
    (598, 240), (592, 214), (600, 200),
  ]);
  face(0xCDB594, const [
    (742, 205),
    (800, 210),
    (900, 222),
    (1100, 245),
    (1100, 300),
    (880, 300),
    (832, 280),
    (822, 236), //
    (780, 222),
  ]);
  final joints = Path(), lights = Path(), gaps = Path();
  for (var y = 160.0; y < 292; y += 6.4) {
    for (var x = 318.0 + random.nextInt(9); x < 1000; x += 9 + random.nextInt(9)) {
      final w = 5.0 + random.nextInt(9), at = y + random.nextDouble() * 1.6;
      // The courses fall a little with the roadway.
      final fall = x > 440 ? (x - 440) * .02 : 0.0;
      joints
        ..moveTo(x, at + fall)
        ..lineTo(x + w, at + fall + .3);
      if (random.nextInt(3) == 0) {
        joints
          ..moveTo(x + w, at + fall)
          ..lineTo(x + w + .4, at + fall + 6);
      }
      if (random.nextInt(5) == 0) {
        lights.addRect(Rect.fromLTWH(x, at + fall + 1, w, 4.6));
      }
      if (random.nextInt(x < 480 ? 13 : 26) == 0) {
        gaps.addRect(Rect.fromLTWH(x, at + fall - .6, w * .7, 1.9));
      }
    }
  }
  canvas.drawPath(lights, Paint()..color = const Color(0x59FFF0D2));
  canvas.drawPath(joints, lineOf(0xB98C5C, .9));
  canvas.drawPath(gaps, fillOf(0x7A5638));
  // A paler skirt where the pier meets its rock.
  face(0xE6CBA2, const [(446, 244), (512, 244), (512, 268), (440, 268)]);
  // The wedge stones round the arches.
  for (final (i, wide) in const [(1, 17.0), (2, 17.0), (3, 15.0), (4, 9.0)]) {
    canvas.drawPath(_smooth(arches[i].$1), lineOf(i == 3 ? 0xF3E0BC : 0xEFCB99, wide));
    for (final metric in _smooth(arches[i].$1).computeMetrics()) {
      final wedges = Path();
      for (var d = 3.0; d < metric.length; d += 6) {
        final at = metric.getTangentForOffset(d)!;
        final out = Offset(at.vector.dy, -at.vector.dx) * wide / 2;
        wedges
          ..moveTo(at.position.dx, at.position.dy)
          ..lineTo(at.position.dx + out.dx, at.position.dy + out.dy);
      }
      canvas.drawPath(wedges, lineOf(0xB98C5C, .9));
    }
  }
  // The top course in the light; from the third pier on grass has grown over it.
  canvas.drawPath(
    Path()..addPolygon([for (final (x, y) in road.take(34)) Offset(x, y + 1.4)], false),
    lineOf(0xF3DBB2, 3),
  );
  face(0x9A8B4B, const [
    (601, 180),
    (650, 188),
    (700, 195),
    (750, 203),
    (800, 210),
    (870, 220),
    (1100, 249),
    (1100, 262), //
    (870, 230), (820, 224), (770, 212), (700, 198.6), (650, 192), (601, 184),
  ]);
  canvas.restore();
  final grass = Path(), tufts = Path();
  for (var i = 34; i < road.length - 1; i++) {
    final (x, y) = road[i];
    final (x1, y1) = road[i + 1];
    for (var t = 0.0; t < 1; t += .16) {
      final at = Offset(x + (x1 - x) * t, y + (y1 - y) * t + 1);
      final r = x < 700 ? 1.8 + random.nextDouble() * 1.8 : .9 + random.nextDouble();
      grass.addOval(Rect.fromCenter(center: at, width: r * 3.2, height: r * 1.7));
    }
  }
  canvas.drawPath(grass, fillOf(0x66803A));
  for (final (x, y, r) in const [
    (606.0, 208.0, 3.6), (604.0, 217.0, 3.0), (616.0, 212.0, 2.4), (634.0, 218.0, 3.4), //
    (643.0, 212.0, 2.8), (654.0, 204.0, 2.8), (659.0, 213.0, 3.8), (668.0, 201.0, 4.2),
    (680.0, 212.0, 3.0), (698.0, 207.0, 3.4), (632.0, 235.0, 4.0), (641.0, 245.0, 3.0),
    (646.0, 236.0, 2.0), (655.0, 230.0, 1.8), (627.0, 200.0, 2.0), (648.0, 197.0, 2.2),
    (612.0, 198.0, 2.2), (690.0, 199.0, 1.8), (823.0, 254.0, 2.6),
  ]) {
    tufts
      ..addOval(Rect.fromCenter(center: Offset(x, y), width: r * 1.7, height: r * 2))
      ..addOval(
        Rect.fromCenter(
          center: Offset(x + r * .7, y + r * .8),
          width: r,
          height: r * 1.4,
        ),
      );
  }
  canvas.drawPath(tufts, fillOf(0x5F6B35));

  // The rocks are river pebbles cemented together: a light top, a shaded side, and pebbles
  // in both.
  void rock(
    List<(double, double)> outline,
    List<List<(double, double)>> shades,
    int pebbles, {
    double grain = 3,
    int color = 0xD2B797,
    List<List<(double, double)>> patches = const [],
  }) {
    final shape = _smooth(outline)..close();
    canvas.drawPath(shape, fillOf(color));
    canvas.save();
    canvas.clipPath(shape);
    final box = shape.getBounds();
    final pale = Path(), dull = Path();
    for (var i = 0; i < pebbles; i++) {
      final at = Offset(
        box.left + random.nextDouble() * box.width,
        box.top + random.nextDouble() * box.height,
      );
      final w = grain * (.7 + random.nextDouble() * 1.3);
      (i % 3 == 0 ? pale : dull).addOval(
        Rect.fromCenter(center: at, width: w * 1.5, height: w * .85),
      );
    }
    canvas.drawPath(dull, fillOf(0xAF9075));
    canvas.drawPath(pale, fillOf(0xEAD6B8));
    for (final patch in patches) {
      canvas.drawPath(_smooth(patch)..close(), fillOf(0xA08268));
    }
    for (final shade in shades) {
      canvas.drawPath(_smooth(shade)..close(), fillOf(0x5B463B));
    }
    // A few of the pebbles show in the shade too.
    canvas.drawPath(pale, Paint()..color = const Color(0x2EEAD6B8));
    canvas.restore();
  }

  // The slope of gravel and the layered bank under the left end.
  face(0xD9CBB4, const [
    (20, 200),
    (75, 196),
    (200, 203),
    (232, 214),
    (247, 236),
    (247, 246),
    (20, 246),
  ]);
  rock(
    const [
      (10, 236),
      (60, 240),
      (100, 233),
      (150, 233),
      (200, 232),
      (244, 233),
      (250, 243),
      (264, 248), //
      (281, 250),
      (296, 243),
      (308, 240),
      (322, 243),
      (333, 249),
      (346, 254),
      (358, 256),
      (362, 264),
      (358, 274),
      (363, 279),
      (354, 283),
      (336, 286),
      (324, 290),
      (300, 293),
      (280, 295),
      (250, 298),
      (220, 299), (200, 302), (160, 310), (100, 322), (10, 330),
    ],
    const [
      [(214, 241), (228, 238), (244, 238), (238, 246), (218, 247)],
      [(229, 257), (247, 253), (243, 259), (231, 262)],
      [
        (120, 262),
        (125, 244),
        (150, 240),
        (178, 243),
        (172, 254),
        (140, 264),
        (110, 274),
      ],
      [(296, 247), (310, 243), (322, 246), (308, 248), (302, 252)],
      [
        (186, 289),
        (206, 284),
        (222, 281),
        (236, 274),
        (232, 282),
        (210, 287),
        (190, 291),
      ],
      [(328, 278), (342, 272), (358, 267), (358, 276), (344, 278), (334, 284)],
      [(200, 270), (230, 262), (270, 259), (232, 266), (204, 274)],
      [(256, 271), (290, 267), (318, 264), (290, 270), (258, 274)],
      [(220, 299), (280, 293), (326, 287), (330, 292), (280, 300), (220, 304)],
    ],
    340,
    grain: 2.4,
  );
  // The boulder that carries the pier.
  round(0x59463C, const [
    (508, 266),
    (522, 261),
    (533, 266),
    (546, 280),
    (530, 276),
    (516, 272),
  ]);
  rock(
    const [
      (450, 261),
      (441, 270),
      (426, 277),
      (415, 283),
      (412, 290),
      (417, 297),
      (430, 300), //
      (442, 304), (470, 305), (490, 302), (510, 298), (516, 292), (514, 283), (526, 280),
      (541, 278), (528, 273), (516, 269), (508, 261), (480, 263),
    ],
    const [
      [
        (413, 288),
        (420, 287),
        (421, 296),
        (434, 299),
        (446, 301),
        (470, 302),
        (494, 297),
        (512, 296),
        (500, 306),
        (440, 308),
        (410, 300),
      ],
      [
        (462, 282),
        (474, 289),
        (490, 286),
        (500, 276),
        (498, 290),
        (482, 297),
        (470, 293),
      ],
      [(436, 285), (450, 279), (444, 290)],
    ],
    130,
    grain: 2.4,
  );
  // The bank under the right end, hollow below.
  round(0x4A3A33, const [
    (684, 292),
    (740, 288),
    (800, 288),
    (860, 296),
    (910, 314),
    (1100, 330),
    (1100, 375),
    (900, 368), //
    (860, 350), (800, 336), (740, 334), (700, 318),
  ]);
  rock(
    const [
      (586, 268),
      (598, 261),
      (630, 261),
      (664, 262),
      (682, 261),
      (696, 268),
      (710, 272),
      (724, 267), //
      (745, 266),
      (770, 265),
      (792, 272),
      (836, 276),
      (856, 282),
      (874, 281),
      (900, 276),
      (1100, 290),
      (1100, 330),
      (905, 326),
      (880, 318),
      (852, 306),
      (812, 303),
      (797, 296),
      (788, 300),
      (758, 298),
      (742, 294),
      (746, 309),
      (728, 308),
      (712, 298),
      (700, 294),
      (690, 300),
      (700, 312),
      (712, 318),
      (690, 315),
      (672, 307),
      (650, 302),
      (625, 299),
      (600, 297),
      (580, 292),
      (562, 288),
      (574, 283),
    ],
    const [
      [
        (588, 269),
        (600, 263),
        (613, 265),
        (616, 276),
        (610, 283),
        (600, 279),
        (590, 284),
        (582, 279),
      ],
      [(698, 280), (712, 280), (722, 284), (708, 283)],
      [(736, 280), (750, 283), (742, 285)],
      [(757, 288), (770, 285), (790, 292), (776, 291), (762, 291)],
      [(772, 266), (786, 271), (806, 274), (778, 276)],
      [
        (664, 253),
        (680, 256),
        (692, 266),
        (704, 272),
        (690, 269),
        (676, 262),
        (664, 260),
      ],
      [(888, 266), (900, 266), (900, 282)],
    ],
    300,
    grain: 2.4,
  );
  round(0x93994A, const [(744, 274), (758, 271), (772, 274), (766, 281), (752, 281)]);
  round(0x93994A, const [(826, 275), (834, 273), (842, 279), (832, 280)]);

  // The green willow at the edge of the water.
  rock(
    const [(820, 352), (880, 344), (1100, 350), (1100, 400), (830, 400)],
    const [],
    60,
  );
  round(0x5E7D34, const [
    (708, 350),
    (712, 338),
    (726, 332),
    (745, 328),
    (764, 336),
    (785, 334),
    (806, 330),
    (830, 336), //
    (846, 346), (862, 358), (850, 376), (760, 384), (736, 380), (718, 366),
  ]);
  for (final (color, count) in const [(0x5E7D34, 120), (0x8DA64F, 90), (0x3F5A2A, 40)]) {
    final leaves = Path();
    for (var i = 0; i < count; i++) {
      final from = 730 + random.nextDouble() * 110,
          lean = (from - 785) * .4 + random.nextDouble() * 16 - 8;
      final root = 380 - random.nextDouble() * 28, h = 12 + random.nextDouble() * 26;
      leaves
        ..moveTo(from, root)
        ..quadraticBezierTo(from + lean * .2, root - h * .7, from + lean, root - h);
    }
    canvas.drawPath(leaves, lineOf(color, 1.8)..strokeCap = StrokeCap.round);
  }

  // The great boulders of the near bank.
  rock(
    const [
      (649, 444),
      (652, 431),
      (662, 419),
      (676, 412),
      (690, 402),
      (715, 393),
      (735, 386),
      (752, 377), //
      (780, 375),
      (802, 372),
      (826, 373),
      (850, 366),
      (872, 363),
      (900, 366),
      (1100, 384),
      (1100, 620),
      (900, 600),
      (830, 545),
      (792, 512),
      (766, 497),
      (730, 490),
      (710, 483),
      (690, 477),
      (671, 472),
      (658, 465), (651, 455),
    ],
    const [
      [
        (762, 500),
        (764, 480),
        (800, 484),
        (852, 481),
        (900, 446),
        (1000, 424),
        (1100, 420), //
        (1100, 640), (900, 640), (790, 530),
      ],
    ],
    420,
    grain: 4.4,
    patches: const [
      [
        (732, 450),
        (770, 438),
        (800, 429),
        (840, 440),
        (872, 452),
        (878, 462),
        (850, 478), //
        (812, 464), (782, 474), (750, 466),
      ],
      [(814, 406), (824, 391), (842, 383), (858, 395), (850, 403), (830, 408)],
      [
        (655, 458),
        (690, 462),
        (720, 472),
        (764, 480),
        (764, 498),
        (720, 490),
        (672, 476),
      ],
    ],
  );
  rock(
    const [
      (326, 338),
      (340, 328),
      (364, 323),
      (372, 312),
      (385, 304),
      (400, 300),
      (415, 301),
      (430, 305), //
      (442, 314),
      (450, 328),
      (456, 341),
      (464, 349),
      (482, 349),
      (500, 346),
      (522, 348),
      (545, 355),
      (558, 365),
      (564, 375),
      (566, 386),
      (563, 400),
      (560, 415),
      (550, 425),
      (530, 428),
      (508, 431),
      (490, 438),
      (465, 441),
      (440, 445),
      (400, 452),
      (375, 460),
      (345, 468),
      (312, 480),
      (296, 486),
      (280, 500), (280, 440), (330, 400),
    ],
    const [
      [
        (350, 384),
        (366, 380),
        (384, 389),
        (402, 392),
        (380, 398),
        (362, 408),
        (350, 404),
      ],
      [(374, 326), (396, 329), (404, 326), (398, 333), (380, 330)],
      [
        (462, 389),
        (480, 383),
        (500, 378),
        (516, 372),
        (504, 381),
        (482, 389),
        (466, 393),
      ],
    ],
    380,
    grain: 4.4,
    patches: const [
      [
        (292, 492),
        (300, 476),
        (340, 462),
        (380, 453),
        (440, 440),
        (500, 430),
        (552, 420), //
        (565, 400), (572, 420), (550, 434), (440, 452), (340, 480),
      ],
    ],
  );
  rock(
    const [
      (10, 326),
      (50, 316),
      (90, 312),
      (112, 318),
      (150, 318),
      (190, 308),
      (215, 303),
      (240, 300), //
      (270, 301),
      (290, 305),
      (305, 312),
      (314, 320),
      (318, 328),
      (330, 336),
      (344, 344),
      (355, 353),
      (357, 372),
      (360, 395),
      (352, 418),
      (336, 432),
      (318, 448),
      (300, 466),
      (286, 488),
      (270, 520),
      (240, 600), (10, 600),
    ],
    const [
      [
        (334, 338),
        (312, 342),
        (292, 352),
        (276, 351),
        (256, 366),
        (236, 365),
        (230, 380),
        (224, 395), //
        (200, 405),
        (174, 412),
        (150, 415),
        (112, 412),
        (90, 425),
        (60, 430),
        (10, 442),
        (10, 640),
        (280, 640), (320, 460), (380, 400), (366, 346),
      ],
      [
        (198, 348),
        (222, 338),
        (258, 330),
        (300, 330),
        (262, 338),
        (226, 350),
        (204, 356),
      ],
      [(110, 372), (140, 366), (176, 360), (150, 374), (116, 380)],
    ],
    560,
    grain: 4.4,
  );
  canvas.drawPath(
    Path()
      ..addPath(
        _smooth(const [
          (234, 428),
          (246, 420),
          (262, 425),
          (284, 418),
          (288, 423),
          (270, 434),
          (256, 442), //
          (240, 448),
        ])..close(),
        Offset.zero,
      )
      ..addOval(const Rect.fromLTWH(122, 438, 14, 6))
      ..addOval(const Rect.fromLTWH(180, 460, 18, 7)),
    fillOf(0xA08268),
  );
  rock(
    const [
      (478, 494),
      (484, 478),
      (498, 471),
      (520, 469),
      (560, 467),
      (584, 470),
      (596, 478),
      (608, 488), //
      (616, 502), (618, 530), (600, 600), (488, 600), (476, 530),
    ],
    const [],
    120,
    grain: 4.4,
    patches: const [
      [(476, 506), (500, 520), (560, 524), (618, 512), (630, 620), (470, 620)],
    ],
  );
  canvas.restore();
  // People crossing.
  for (final (x, y, h, dress) in const [
    (-212.0, -270.0, 18.0, false),
    (-198.0, -271.0, 17.0, true),
    (-30.0, -249.0, 18.0, false), //
    (-318.0, -244.0, 17.0, false), (146.0, -217.0, 18.0, true),
  ]) {
    drawPerson(canvas, x, y, h, 0x3A2228, dress: dress);
  }
}

/// Amedi: the town that fills the flat top of its own rock, seen from above.
void amedi(Canvas canvas) {
  drawSky(canvas, 0xF7FAFB, 0xE3EEF4, 0xA9CBE0);
  // The snowy range behind.
  canvas.drawPath(
    polygon(const [
      (-760, -400),
      (-620, -435),
      (-520, -415),
      (-390, -452),
      (-270, -420),
      (-160, -431), //
      (-20, -405),
      (120, -426),
      (250, -450),
      (380, -418),
      (500, -443),
      (640, -415),
      (760, -435),
      (760, -300), (-760, -300),
    ]),
    fillOf(0x94B4CF),
  );
  for (final peak in const [
    [
      (-620.0, -435.0),
      (-566.0, -424.0),
      (-600.0, -418.0),
      (-630.0, -423.0),
      (-668.0, -423.0),
    ],
    [
      (-390.0, -452.0),
      (-326.0, -435.0),
      (-362.0, -429.0),
      (-392.0, -436.0),
      (-446.0, -435.0),
    ],
    [(250.0, -450.0), (316.0, -434.0), (276.0, -428.0), (244.0, -435.0), (194.0, -435.0)],
    [(500.0, -443.0), (556.0, -432.0), (516.0, -426.0), (492.0, -432.0), (444.0, -431.0)],
  ]) {
    canvas.drawPath(polygon(peak), fillOf(0xFFFFFF));
  }
  drawCloud(canvas, -270, -1018, 272, const Color(0x8CC9DEEA));
  drawCloud(canvas, 330, -860, 260, const Color(0x73C9DEEA));
  drawCloud(canvas, -400, -640, 220, const Color(0x59C9DEEA));
  drawCloud(canvas, 60, -398, 300, const Color(0xB3FFFFFF));
  // Eagles over the valley.
  drawBirds(canvas, const Color(0xFF3A4A5E), const [
    (262, -1034, 58), (196, -1058, 38), (-250, -424, 34), //
  ]);
  drawLand(canvas, 0x6D93B8, const [
    (-760, -360),
    (-540, -424),
    (-300, -372),
    (-40, -412),
    (260, -380),
    (520, -428),
    (760, -366), //
  ]);
  drawLand(canvas, 0x4C759C, const [
    (-760, -290), (-460, -336), (-120, -300), (220, -340), (560, -300), (760, -330), //
  ]);
  // The green valley behind, and the mountain whose top the town fills to the edge.
  drawLand(canvas, 0x5B9474, const [
    (-760, -236), (-480, -262), (-160, -300), (160, -290), (480, -268), (760, -240), //
  ]);
  drawLand(canvas, 0x3F7F5B, const [
    (-760, -150), (-560, -176), (-330, -240), (0, -330), (380, -330), (520, -250), //
    (760, -130),
  ]);
  canvas.save();
  _measured(canvas, 860, 836, .56);
  final random = Random(32);
  const back = [
    (92.0, 640.0), (100.0, 600.0), (150.0, 545.0), (196.0, 490.0), (240.0, 400.0), //
    (300.0, 335.0), (390.0, 300.0), (490.0, 278.0), (570.0, 240.0), (650.0, 196.0),
    (750.0, 160.0), (840.0, 146.0), (1000.0, 156.0), (1130.0, 164.0), (1260.0, 176.0),
    (1430.0, 180.0), (1540.0, 192.0), (1600.0, 206.0), (1622.0, 240.0),
  ];
  const near = [
    (1626.0, 292.0),
    (1560.0, 340.0),
    (1505.0, 380.0),
    (1510.0, 440.0),
    (1505.0, 484.0), //
    (1420.0, 520.0), (1400.0, 566.0), (1320.0, 578.0), (1200.0, 574.0), (1120.0, 588.0),
    (1050.0, 606.0), (960.0, 616.0), (925.0, 660.0), (850.0, 694.0), (760.0, 712.0),
    (690.0, 734.0), (600.0, 768.0), (556.0, 800.0), (440.0, 822.0), (330.0, 818.0),
    (230.0, 778.0), (140.0, 706.0),
  ];
  // The rock face: how far it drops under each point of the near edge.
  const drops = [
    96.0, 74.0, 60.0, 74.0, 118.0, 150.0, 118.0, 120.0, 128.0, 164.0, 150.0, 120.0, //
    150.0, 138.0, 96.0, 84.0, 176.0, 140.0, 92.0, 82.0, 96.0, 60.0,
  ];
  final foot = [for (final (i, (x, y)) in near.indexed) (x + 4, y + drops[i])];
  canvas.drawPath(polygon([...near, ...foot.reversed]), fillOf(0xC98F56));
  // It is split into tall buttresses, light on the left and dark in the clefts.
  for (var i = 0; i < near.length - 1; i++) {
    final (x0, y0) = near[i];
    final (x1, y1) = near[i + 1];
    final steps = max(1, ((x0 - x1).abs() / 34).round());
    for (var k = 0; k < steps; k++) {
      final t = (k + random.nextDouble() * .5) / steps;
      final x = x0 + (x1 - x0) * t, y = y0 + (y1 - y0) * t;
      final drop = drops[i] + (drops[i + 1] - drops[i]) * t;
      final deep = drop * (.55 + random.nextDouble() * .45);
      canvas.drawPath(
        polygon([(x, y), (x + 11, y), (x + 7, y + deep), (x - 5, y + deep * .8)]),
        fillOf(0x9A6236),
      );
      canvas.drawPath(
        polygon([
          (x - 20, y + 5),
          (x - 4, y + 2),
          (x - 9, y + deep * .7),
          (x - 22, y + deep * .5), //
        ]),
        fillOf(0xE0AE74),
      );
    }
  }
  // The left end, in shade, and the ledge at the far right.
  canvas.drawPath(
    polygon(const [
      (92, 640),
      (140, 706),
      (230, 778),
      (330, 818),
      (334, 900),
      (250, 880),
      (200, 800), //
      (140, 758), (104, 700),
    ]),
    fillOf(0x7E5232),
  );
  canvas.drawPath(
    polygon(const [
      (1600, 204), (1650, 226), (1662, 262), (1646, 300), (1656, 380), (1628, 388), //
      (1610, 330),
    ]),
    fillOf(0xB57C48),
  );
  canvas.drawPath(
    polygon(const [
      (1420, 520),
      (1505, 484),
      (1548, 500),
      (1552, 590),
      (1520, 690),
      (1440, 700),
      (1400, 566), //
    ]),
    fillOf(0xC98F56),
  );
  for (final (x, y, h) in const [
    (1512.0, 500.0, 120.0),
    (1474.0, 512.0, 150.0),
    (1434.0, 530.0, 120.0),
  ]) {
    canvas.drawPath(
      polygon([(x, y), (x + 12, y), (x + 4, y + h), (x - 8, y + h * .8)]),
      fillOf(0x9A6236),
    );
    canvas.drawPath(
      polygon([(x + 14, y), (x + 32, y - 4), (x + 24, y + h * .7), (x + 10, y + h * .8)]),
      fillOf(0xE0AE74),
    );
  }
  canvas.drawPath(polygon([...back, ...near]), fillOf(0xC7AE84));
  canvas.restore();

  // The town: rows of houses from the far edge to the near one.
  const walls = [0xF3E6CE, 0xE4C9A2, 0xD98B62, 0xF0D9B5, 0xB9C9C2, 0xC96F55, 0xE9B96C];
  double edge(List<(double, double)> line, double y) {
    for (var i = 1; i < line.length; i++) {
      final (x0, y0) = line[i - 1];
      final (x1, y1) = line[i];
      if (y >= min(y0, y1) && y <= max(y0, y1)) {
        return x0 + (x1 - x0) * (y - y0) / (y1 - y0);
      }
    }
    return 860;
  }

  const west = [
    (820.0, 140.0), (750.0, 160.0), (650.0, 196.0), (490.0, 278.0), (390.0, 300.0), //
    (300.0, 335.0), (240.0, 400.0), (196.0, 490.0), (100.0, 600.0), (92.0, 640.0),
    (140.0, 706.0), (230.0, 778.0), (330.0, 818.0),
  ];
  const east = [
    (1000.0, 140.0),
    (1430.0, 180.0),
    (1600.0, 206.0),
    (1626.0, 292.0),
    (1505.0, 380.0), //
    (1510.0, 440.0), (1505.0, 484.0), (1400.0, 566.0), (1200.0, 584.0), (960.0, 616.0),
    (925.0, 660.0), (850.0, 694.0), (690.0, 734.0), (600.0, 768.0), (556.0, 800.0),
    (440.0, 822.0),
  ];
  canvas.save();
  canvas.clipPath(
    polygon([
      (-640, -640),
      (-430, -120),
      for (final (x, y) in near.reversed) ((x - 860) * .56, (y - 834) * .56),
      (640, -640), //
    ]),
  );
  var y = 172.0, row = 0;
  while (y < 816) {
    final size = .3 + .28 * (y - 172) / 640;
    final from = (edge(west, y) + 6 - 860) * .56, to = (edge(east, y) - 860) * .56;
    drawHouses(
      canvas,
      random,
      base: (x) => (y - 836) * .56,
      from: from,
      to: to - 34 * size,
      walls: walls,
      window: 0x4F3B34,
      size: size,
      lit: .8,
    );
    if (row % 2 == 1) {
      drawBushes(
        canvas,
        random,
        0x4B7A48,
        5,
        Rect.fromLTRB(from + 12, (y - 838) * .56, to - 16, (y - 830) * .56),
        8 * size + 1,
      );
    }
    if (y >= 494 && y < 524) {
      // The old brick minaret of the great mosque.
      canvas.drawRect(const Rect.fromLTRB(-93, -242, -85, -188), fillOf(0xC98B55));
      canvas.drawRect(const Rect.fromLTRB(-87.6, -242, -85, -188), fillOf(0xA46B3C));
      canvas.drawRect(const Rect.fromLTRB(-94.6, -243, -83.4, -240), fillOf(0x8A5A34));
      canvas.drawRect(const Rect.fromLTRB(-92, -247, -86, -243), fillOf(0xF3E6CE));
      canvas.drawPath(archway(-89, -247, 6, 5), fillOf(0x4B7F86));
    }
    y += 26 + 10 * (y - 172) / 640;
    row++;
  }
  canvas.restore();

  // The steep slope below the rock, wooded, with fallen boulders.
  canvas.save();
  _measured(canvas, 860, 836, .56);
  final slope = _smooth(const [
    (-520, 760), (-200, 720), (0, 690), (96, 690), (150, 752), (230, 850), (330, 892), //
    (440, 880), (520, 936), (590, 934), (640, 868), (740, 790), (800, 800), (860, 830),
    (930, 790), (1000, 752), (1100, 744), (1200, 698), (1330, 688), (1430, 692),
    (1505, 688),
    (1540, 596),
    (1556, 480),
    (1600, 412),
    (1650, 384),
    (1664, 262),
    (1760, 330),
    (1900, 420), (2240, 560),
  ]);
  slope
    ..lineTo(2240, 1100)
    ..lineTo(-520, 1100)
    ..close();
  canvas.drawPath(slope, fillOf(0x2F6B41));
  canvas.save();
  canvas.clipPath(slope);
  canvas.drawPath(
    _smooth(const [
        (-520, 800), (96, 700), (230, 850), (420, 900), (560, 960), (480, 1100), //
      ])
      ..lineTo(-520, 1100)
      ..close(),
    fillOf(0x25572F),
  );
  canvas.drawPath(
    _smooth(const [(1500, 640), (1580, 470), (1680, 330), (1900, 440), (2240, 580)])
      ..lineTo(2240, 760)
      ..quadraticBezierTo(1800, 660, 1500, 640),
    fillOf(0x4B8A4E),
  );
  final trees = Path(), sunny = Path();
  for (var i = 0; i < 520; i++) {
    final x = -500 + random.nextDouble() * 2700, y = 400 + random.nextDouble() * 520;
    final r = 11.0 + random.nextInt(13);
    trees.addOval(Rect.fromCenter(center: Offset(x, y), width: r * 2.2, height: r * 1.8));
    if (i.isEven) {
      sunny.addOval(
        Rect.fromCenter(center: Offset(x - 4, y - 5), width: r * 1.3, height: r),
      );
    }
  }
  canvas.drawPath(trees, fillOf(0x25572F));
  canvas.drawPath(sunny, fillOf(0x3C7D45));
  canvas.restore();
  for (final (x, y, r) in const [
    (770.0, 905.0, 22.0),
    (745.0, 880.0, 13.0),
    (870.0, 868.0, 15.0),
    (690.0, 900.0, 14.0), //
    (940.0, 890.0, 12.0),
    (1640.0, 450.0, 16.0),
    (245.0, 905.0, 13.0),
    (1360.0, 780.0, 12.0),
  ]) {
    canvas.drawPath(
      polygon([
        (x - r, y + r * .6), (x - r * .8, y - r * .3), (x - r * .2, y - r * .8), //
        (x + r * .6, y - r * .6), (x + r, y), (x + r * .8, y + r * .6),
      ]),
      fillOf(0x9A6236),
    );
    canvas.drawPath(
      polygon([
        (x - r * .8, y - r * .3), (x - r * .2, y - r * .8), (x + r * .6, y - r * .6), //
        (x + r * .1, y - r * .2), (x - r * .3, y + r * .2),
      ]),
      fillOf(0xD9A66E),
    );
  }
  canvas.restore();
  // The valley, and the road that winds up to the gate.
  drawLand(canvas, 0x3C7D45, const [
    (-760, 72),
    (-340, 84),
    (60, 72),
    (420, 78),
    (760, 62),
  ]);
  for (final (x, y, h) in const [
    (286.0, 82.0, 78.0), //
    (312.0, 84.0, 92.0), (-520.0, 74.0, 80.0), (560.0, 78.0, 86.0),
  ]) {
    drawPoplar(canvas, x, y, h, 0x25572F);
  }
  drawLand(canvas, 0x5C9A4C, const [
    (-760, 118),
    (-380, 102),
    (20, 124),
    (380, 106),
    (760, 118),
  ]);
  canvas.drawPath(
    Path()
      ..moveTo(-446, -76)
      ..cubicTo(-560, -50, -640, 20, -500, 66)
      ..cubicTo(-340, 104, 160, 74, 150, 112)
      ..cubicTo(130, 138, -190, 134, -100, 172)
      ..cubicTo(20, 204, 130, 222, 60, 300)
      ..lineTo(190, 300)
      ..cubicTo(250, 214, 120, 190, 20, 168)
      ..cubicTo(-60, 142, 200, 148, 210, 108)
      ..cubicTo(210, 58, -320, 84, -474, 52)
      ..cubicTo(-590, 14, -530, -48, -438, -72)
      ..close(),
    fillOf(0xEAD9B4),
  );
  for (final (y, from, to) in const [
    (140.0, -760.0, -270.0), (156.0, -760.0, -250.0), (174.0, -760.0, -210.0), //
    (138.0, 240.0, 760.0), (154.0, 220.0, 760.0), (172.0, 220.0, 760.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(from, y)
        ..quadraticBezierTo((from + to) / 2, y + 16, to, y - 6),
      lineOf(0x4B8A4E, 7)..strokeCap = StrokeCap.round,
    );
  }
  for (final (x, y, h) in const [
    (-338.0, 236.0, 150.0),
    (-296.0, 246.0, 118.0),
    (340.0, 240.0, 170.0),
    (298.0, 250.0, 126.0), //
    (-540.0, 240.0, 150.0), (500.0, 246.0, 140.0),
  ]) {
    drawPoplar(canvas, x, y, h, 0x2F6B41);
  }
  drawBushes(canvas, random, 0x1D4A2B, 60, const Rect.fromLTRB(-760, 238, -30, 290), 34);
  drawBushes(canvas, random, 0x1D4A2B, 50, const Rect.fromLTRB(250, 238, 760, 290), 34);
  drawBushes(canvas, random, 0x3C7D45, 26, const Rect.fromLTRB(-760, 246, -60, 290), 18);
  drawBushes(canvas, random, 0x3C7D45, 22, const Rect.fromLTRB(280, 246, 760, 290), 18);
}

/// Akre: houses climbing to the rock, and the torches of Newroz night on it.
void akre(Canvas canvas) {
  drawSky(canvas, 0x120E2B, 0x2B2150, 0x7A3F5E);
  drawStars(canvas, Random(12), 0xFFE7C2, 170);
  drawMoon(canvas, const Offset(296, -418), 27, 0xFFE7C2);
  // Sparks that rise from the fires.
  final sparks = Random(9);
  for (var i = 0; i < 60; i++) {
    final y = -360 - sparks.nextDouble() * 300;
    canvas.drawCircle(
      Offset(-330 + sparks.nextDouble() * 660, y),
      1.6 + sparks.nextDouble() * 2.4,
      Paint()..color = Color(0xFFFFB02E).withValues(alpha: .9 + (y + 360) / 360),
    );
  }
  // The long range behind, the rocky hill that the old town climbs, the green hill to
  // the right of it, and the next mountain beyond.
  canvas.save();
  _measured(canvas, 500, 730, .9);
  Path land(List<(double, double)> ridge) => _smooth(ridge)
    ..lineTo(ridge.last.$1, 1100)
    ..lineTo(ridge.first.$1, 1100)
    ..close();
  canvas.drawPath(
    land(const [
      (-400, 330),
      (-250, 280),
      (-120, 282),
      (0, 288),
      (110, 289),
      (170, 263),
      (240, 254), //
      (320, 248), (390, 258), (440, 280), (500, 304), (560, 318), (610, 312), (660, 300),
      (700, 303), (800, 320), (870, 310), (1000, 312), (1080, 298), (1150, 289),
      (1200, 290), (1270, 306), (1360, 330),
    ]),
    fillOf(0x34305C),
  );
  // Its ravines.
  for (final (x, y, w, h) in const [
    (60.0, 300.0, 80.0, 200.0),
    (190.0, 268.0, 70.0, 150.0),
    (330.0, 262.0, 60.0, 120.0), //
    (-150.0, 300.0, 90.0, 260.0),
    (470.0, 318.0, 50.0, 110.0),
    (640.0, 312.0, 60.0, 150.0),
    (760.0, 330.0, 60.0, 220.0), (860.0, 322.0, 50.0, 240.0), (960.0, 322.0, 60.0, 250.0),
    (1090.0, 308.0, 60.0, 180.0),
  ]) {
    canvas.drawPath(
      polygon([
        (x, y), (x + w * .5, y + h * .3), (x + w * .4, y + h * .6), (x + w, y + h), //
        (x + w * .1, y + h * .75), (x - w * .1, y + h * .35),
      ]),
      fillOf(0x2C284F),
    );
    canvas.drawPath(
      polygon([
        (x, y),
        (x + w * .5, y + h * .3),
        (x + w * .4, y + h * .6),
        (x + w * 1.1, y + h * .7), //
        (x + w * .9, y + h * .28),
      ]),
      fillOf(0x3D3868),
    );
  }
  final next = land(const [
    (930, 680), (1040, 600), (1090, 556), (1150, 512), (1200, 460), (1240, 420), //
    (1290, 366), (1360, 330),
  ]);
  canvas.drawPath(next, fillOf(0x453A66));
  final hill = land(const [
    (-400, 700), (-260, 640), (-120, 612), (0, 575), (70, 540), (130, 505), (180, 462), //
    (230, 436), (300, 428), (330, 417), (400, 416), (450, 426), (500, 422), (585, 418),
    (610, 440), (650, 474), (700, 516), (740, 556), (800, 588), (880, 620), (960, 690),
  ]);
  canvas.drawPath(hill, fillOf(0x4A3A5E));
  final random = Random(21);
  // Crags: light on the upper edge, dark below it.
  void crags(Path on, Rect area, int count, int light, int shade) {
    canvas.save();
    canvas.clipPath(on);
    for (var i = 0; i < count; i++) {
      final x = area.left + random.nextDouble() * area.width;
      final y = area.top + random.nextDouble() * area.height;
      final w = 9.0 + random.nextInt(22), h = 5.0 + random.nextInt(8);
      canvas.drawPath(
        polygon([(x, y), (x + w * .4, y - h), (x + w, y - h * .3), (x + w * .8, y + h)]),
        fillOf(shade),
      );
      canvas.drawPath(
        polygon([(x, y), (x + w * .4, y - h), (x + w, y - h * .3), (x + w * .5, y)]),
        fillOf(light),
      );
    }
    canvas.restore();
  }

  crags(hill, const Rect.fromLTRB(-360, 430, 860, 680), 330, 0x5E4A72, 0x403256);
  crags(next, const Rect.fromLTRB(960, 350, 1360, 640), 110, 0x574A78, 0x393058);
  // The cliff under its flat summit.
  canvas.drawPath(
    polygon(const [
      (222, 458),
      (262, 444),
      (330, 436),
      (430, 438),
      (500, 440),
      (560, 438),
      (596, 448), //
      (600, 478), (560, 474), (540, 492), (500, 484), (470, 506), (420, 498), (390, 514),
      (340, 500), (310, 508), (280, 486), (240, 484),
    ]),
    fillOf(0x65506F),
  );
  for (final (x, h) in const [
    (258.0, 30.0), (290.0, 42.0), (318.0, 50.0), (352.0, 46.0), (380.0, 60.0), //
    (412.0, 44.0), (446.0, 54.0), (482.0, 38.0), (516.0, 40.0), (552.0, 32.0),
  ]) {
    canvas.drawPath(
      polygon([(x, 440), (x + 10, 442), (x + 12, 440 + h * .7), (x + 4, 440 + h)]),
      fillOf(0x3F3154),
    );
  }
  canvas.restore();

  const walls = [0x8D6A62, 0xA57E68, 0x745468, 0xB68F70, 0x5F4C6A];
  // The town, narrow where it climbs highest and wide in the valley.
  const rows = [
    //
    (606.0, 420.0, 610.0), (626.0, 392.0, 650.0), (648.0, 330.0, 690.0), //
    (670.0, 250.0, 700.0), (694.0, 60.0, 712.0), (718.0, -80.0, 726.0),
    (744.0, -240.0, 742.0), (774.0, -340.0, 790.0),
  ];
  for (final (row, (y, from, to)) in rows.indexed) {
    drawHouses(
      canvas,
      random,
      base: (x) => (y - 730) * .9,
      from: (from - 500) * .9,
      to: (to - 500) * .9,
      walls: walls,
      window: 0xFFD27A,
      size: .42 + row * .035,
      lit: .5,
    );
  }
  canvas.save();
  _measured(canvas, 500, 730, .9);
  // The green hill and the tea house on its back.
  final green = land(const [
    (590, 770),
    (640, 712),
    (720, 672),
    (800, 632),
    (870, 610),
    (940, 600),
    (1000, 590), //
    (1090, 584), (1190, 575), (1260, 577), (1360, 600),
  ]);
  canvas.drawPath(green, fillOf(0x2E3A48));
  crags(green, const Rect.fromLTRB(700, 610, 1000, 690), 60, 0x4F4B66, 0x263040);
  canvas.save();
  canvas.clipPath(green);
  for (final (x, y, w) in const [
    (820.0, 706.0, 330.0), (900.0, 740.0, 300.0), (760.0, 766.0, 260.0), //
    (1020.0, 660.0, 260.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + w * .5, y - 26, x + w, y + 6),
      lineOf(0x435266, 5),
    );
  }
  canvas.restore();
  canvas.drawRect(const Rect.fromLTRB(1256, 572, 1330, 604), fillOf(0xA57E68));
  canvas.drawRect(const Rect.fromLTRB(1244, 566, 1330, 574), fillOf(0x5F4C6A));
  canvas.drawRect(const Rect.fromLTRB(1262, 582, 1324, 592), fillOf(0xFFD27A));

  // Torch bearers coming down the bare rock in sharp bends to the first houses.
  final trail = Path()
    ..moveTo(556, 492)
    ..lineTo(488, 524)
    ..lineTo(554, 543)
    ..lineTo(452, 576)
    ..lineTo(400, 590)
    ..lineTo(500, 607);
  final metric = trail.computeMetrics().first;
  for (var d = 0.0; d <= metric.length; d += 12) {
    drawFlame(canvas, metric.getTangentForOffset(d)!.position, .56);
  }
  for (final (x, y) in const [
    (330.0, 452.0), (440.0, 503.0), (458.0, 503.0), (560.0, 421.0), (574.0, 420.0), //
    (520.0, 421.0), (634.0, 528.0), (1180.0, 574.0), (1100.0, 581.0),
  ]) {
    drawFlame(canvas, Offset(x, y), .42);
  }
  canvas.restore();
  // The great mosque in the middle of it.
  canvas.save();
  _measured(canvas, 500, 730, .9);
  canvas.drawPath(archway(456, 778, 46, 40), fillOf(0xD9CDBE));
  canvas.drawPath(archway(465, 778, 26, 32), fillOf(0xB7A79E));
  canvas.drawRect(const Rect.fromLTRB(430, 776, 484, 800), fillOf(0xA57E68));
  canvas.drawRect(const Rect.fromLTRB(492, 704, 502, 800), fillOf(0xD9CDBE));
  canvas.drawRect(const Rect.fromLTRB(498, 704, 502, 800), fillOf(0xB7A79E));
  for (final y in const [708.0, 734.0]) {
    canvas.drawRect(Rect.fromLTRB(488, y, 506, y + 5), fillOf(0x5FC08A));
  }
  canvas.drawPath(polygon(const [(492, 705), (497, 684), (502, 705)]), fillOf(0x5FC08A));
  canvas.restore();
  for (final (row, (y, from, to)) in const [
    (812.0, -340.0, 900.0),
    (836.0, -340.0, 1350.0),
  ].indexed) {
    drawBushes(
      canvas,
      random,
      0x241C3C,
      34,
      Rect.fromLTRB(-760, (y - 742) * .9, 760, (y - 730) * .9),
      14,
    );
    drawHouses(
      canvas,
      random,
      base: (x) => (y - 730) * .9,
      from: (from - 500) * .9,
      to: (to - 500) * .9,
      walls: walls,
      window: 0xFFD27A,
      size: .74 + row * .1,
      lit: .5,
    );
  }
  // Rooftops, and the crowd that watches from the square with torches.
  drawGround(canvas, 0x2A1C3A, 98);
  for (var row = 0; row < 2; row++) {
    drawHouses(
      canvas,
      random,
      base: (x) => 128 + row * 34,
      from: -770 + row * 17,
      to: 760,
      walls: const [0x6A5060, 0x7E6064, 0x57435E, 0x8A6A66],
      window: 0xFFD27A,
      size: 1 + row * .2,
      lit: .5,
    );
  }
  drawGround(canvas, 0x2A1C3A, 150);
  for (final (y, h, gap, color) in const [
    (206.0, 84.0, 40.0, 0x2A1C3A), (262.0, 118.0, 56.0, 0x160E26), //
  ]) {
    drawLand(canvas, color, [(-760, y - 6), (-200, y - 12), (260, y - 4), (760, y - 10)]);
    var i = 0;
    for (
      var x = sceneLeft + 8;
      x < sceneRight;
      x += gap * (.8 + random.nextDouble() * .5)
    ) {
      final tall = h * (.86 + random.nextDouble() * .22);
      drawPerson(canvas, x, y, tall, color, dress: random.nextInt(3) == 0);
      if (i++ % 3 == 1) {
        final hand = Offset(x + tall * .26, y - tall * 1.02);
        canvas.drawLine(
          Offset(x + tall * .1, y - tall * .68),
          hand,
          lineOf(color, tall * .075)..strokeCap = StrokeCap.round,
        );
        canvas.drawLine(hand, hand - Offset(-3, tall * .2), lineOf(0x8A5A3B, tall * .05));
        drawFlame(canvas, hand - Offset(-3, tall * .24), tall / 62);
      }
    }
  }
}

/// Kirkuk: the Blue Dome in the courtyard of the citadel.
void kirkuk(Canvas canvas) {
  drawSky(canvas, 0x14306B, 0x2B5FA5, 0x8FC1DB);
  drawCloud(canvas, 270, -1018, 255, const Color(0x29FFFFFF));
  drawCloud(canvas, -340, -880, 240, const Color(0x1FFFFFFF));
  drawCloud(canvas, 400, -590, 220, const Color(0x1AFFFFFF));
  drawCloud(canvas, 290, -340, 260, const Color(0x8CFFFFFF));
  drawCloud(canvas, -300, -400, 230, const Color(0x59FFFFFF));
  drawBirds(canvas, const Color(0xFFFFFFFF), const [
    (186, -412, 38), (232, -430, 30), (262, -404, 24), //
    (-262, -1034, 42), (-216, -1056, 32), (-186, -1022, 26),
  ]);
  // The ruined arcade round the courtyard: pointed arches on grey stone columns.
  canvas.drawRect(const Rect.fromLTRB(sceneLeft, -136, sceneRight, 0), fillOf(0xDCC29C));
  canvas.drawRect(
    const Rect.fromLTRB(sceneLeft, -142, sceneRight, -133),
    fillOf(0xB59A74),
  );
  for (var x = -735.0; x < 780; x += 70) {
    canvas.drawPath(archway(x, -30, 61, 86), fillOf(0xA88A64));
    canvas.drawPath(archway(x + 5, -30, 46, 76), fillOf(0x5C4430));
    canvas.drawRect(Rect.fromLTRB(x + 27, -76, x + 43, -28), fillOf(0x9B948A));
    canvas.drawRect(Rect.fromLTRB(x + 36, -76, x + 43, -28), fillOf(0x7C756C));
    canvas.drawRect(Rect.fromLTRB(x + 24, -80, x + 46, -74), fillOf(0xB5AEA2));
    canvas.drawRect(Rect.fromLTRB(x + 30, -112, x + 40, -102), fillOf(0x54301B));
  }

  // The courtyard: grass, and a path of old brick up to the tomb.
  drawGround(canvas, 0x5E8A4A, -30);
  drawLand(canvas, 0x4F7A40, const [(-760, 40), (-300, 26), (300, 34), (760, 22)]);
  canvas.drawPath(
    polygon(const [(-86, -6), (106, -6), (330, 300), (-300, 300)]),
    fillOf(0xB87342),
  );
  canvas.save();
  canvas.clipPath(polygon(const [(-86, -6), (106, -6), (330, 300), (-300, 300)]));
  for (var y = 24.0, course = 9.0; y < 300; y += course, course *= 1.09) {
    canvas.drawLine(Offset(-320, y), Offset(340, y), lineOf(0xA5633A, 2.4));
    final wide = course * 2.7, shift = (y * 7) % 1.0 * wide;
    for (var x = -330 + shift; x < 340; x += wide) {
      canvas.drawLine(Offset(x, y), Offset(x * 1.03, y + course), lineOf(0xA5633A, 2.2));
      if ((x * 13 + y * 7).round() % 9 == 0) {
        canvas.drawRect(Rect.fromLTWH(x, y, wide, course), fillOf(0xC98A58));
      }
    }
  }
  canvas.restore();
  // The basin that rings it, dry but for a dark damp patch.
  canvas.drawPath(
    polygon(const [
      (-250, -26), (-150, -52), (200, -52), (290, -26), (250, 8), (110, 22), (-90, 22), //
      (-220, 8),
    ]),
    fillOf(0xEFC988),
  );
  canvas.drawPath(
    polygon(const [
      (-238, -25), (-146, -48), (196, -48), (278, -25), (240, 3), (106, 15), (-88, 15), //
      (-210, 3),
    ]),
    fillOf(0x8E7A5A),
  );
  canvas.drawPath(
    polygon(const [(150, 6), (170, -26), (240, -25), (262, -18), (236, 0), (190, 7)]),
    fillOf(0x4C4A3A),
  );

  canvas.save();
  _measured(canvas, 965, 1150, .42);
  void face(int color, List<(double, double)> points) =>
      canvas.drawPath(polygon(points), fillOf(color));
  void lines(int color, double width, List<(double, double)> points) =>
      canvas.drawPath(polygon(points), lineOf(color, width));
  // The two steps of brick, eight-sided like the tomb.
  face(0xA87236, const [
    (560, 1090),
    (1390, 1084),
    (1390, 1116),
    (1210, 1150),
    (775, 1152),
    (560, 1122),
  ]);
  face(0xD9A55C, const [
    (575, 1086),
    (780, 1100),
    (1200, 1098),
    (1386, 1082),
    (1340, 1070),
    (600, 1070),
  ]);
  face(0xB9803F, const [(606, 1010), (795, 1008), (795, 1098), (606, 1084)]);
  face(0xD9A55C, const [(795, 1008), (1150, 1004), (1150, 1096), (795, 1098)]);
  face(0xB9803F, const [(1150, 1004), (1342, 1000), (1342, 1080), (1150, 1096)]);
  face(0xEBC27C, const [
    (606, 1010),
    (670, 992),
    (1270, 988),
    (1342, 1000),
    (1150, 1006),
    (795, 1010),
  ]);
  for (var y = 1022.0; y < 1096; y += 14) {
    canvas.drawLine(Offset(606, y - 1), Offset(795, y + 3), lineOf(0x9A6A34, 2.4));
    canvas.drawLine(Offset(795, y + 3), Offset(1150, y + 1), lineOf(0xB9803F, 2.4));
    canvas.drawLine(Offset(1150, y + 1), Offset(1342, y - 4), lineOf(0x9A6A34, 2.4));
  }

  // Three of the eight sides, worn away at the right-hand corner.
  const tile = 0x1FA0A6, dark = 0x3A2216;
  const left = [(674.0, 1006.0), (696.0, 352.0), (826.0, 262.0), (826.0, 1002.0)];
  const front = [(826.0, 1002.0), (826.0, 262.0), (1084.0, 256.0), (1110.0, 998.0)];
  const right = [
    (1110.0, 998.0),
    (1084.0, 256.0),
    (1216.0, 330.0),
    (1222.0, 440.0),
    (1238.0, 560.0), //
    (1248.0, 700.0), (1262.0, 800.0), (1258.0, 850.0), (1240.0, 880.0), (1236.0, 930.0),
    (1264.0, 992.0),
  ];
  for (final (side, color, course) in const [
    (left, 0xC58F4C, 0xAC783A),
    (front, 0xE2B266, 0xCF9B50),
    (right, 0xB9803F, 0x9E6A30),
  ]) {
    final shape = polygon(side);
    canvas.drawPath(shape, fillOf(color));
    canvas.save();
    canvas.clipPath(shape);
    for (var y = 270.0; y < 940; y += 11) {
      canvas.drawLine(Offset(660, y), Offset(1280, y), lineOf(course, 2.4));
    }
    canvas.restore();
  }
  // The foot of old stone blocks, with its little opening.
  face(0x8E5C3A, const [(672, 958), (826, 946), (826, 1002), (671, 1006)]);
  face(0xB07A52, const [(826, 946), (1108, 944), (1110, 998), (826, 1002)]);
  face(0x7E5032, const [(1108, 944), (1236, 940), (1266, 994), (1110, 998)]);
  for (final x in const [725.0, 775.0, 868.0, 915.0, 1004.0, 1052.0, 1160.0, 1210.0]) {
    canvas.drawLine(Offset(x, 952), Offset(x, 1000), lineOf(0x7A4A2C, 3));
  }
  face(dark, const [(954, 948), (976, 948), (976, 992), (954, 992)]);

  // The front, all of it framed by a chequered band.
  void chequers(List<(double, double)> frame) {
    final path = polygon(frame);
    canvas.drawPath(path, lineOf(0xF0CC7A, 17));
    final metric = path.computeMetrics().first;
    for (var d = 0.0; d < metric.length; d += 17) {
      canvas.drawCircle(
        metric.getTangentForOffset(d)!.position,
        4.6,
        fillOf((d ~/ 17).isEven ? dark : tile),
      );
    }
  }

  chequers(const [(868, 306), (1042, 304), (1064, 772), (868, 772)]);
  lines(tile, 6, const [(890, 328), (1020, 328), (1022, 380), (890, 380)]);
  face(0xF3E3BE, const [(900, 338), (1010, 338), (1011, 372), (900, 372)]);
  face(0x9A5F2A, const [(900, 350), (1010, 350), (1011, 372), (900, 372)]);
  lines(tile, 6, const [(890, 396), (1022, 396), (1040, 744), (890, 744)]);
  // A blind arch filled with a star pattern, and the window's arch below it.
  void stars(Path shape, int ground, int line) {
    canvas.drawPath(shape, fillOf(ground));
    canvas.save();
    canvas.clipPath(shape);
    final box = shape.getBounds();
    for (var y = box.top; y < box.bottom + 24; y += 24) {
      for (var x = box.left; x < box.right + 24; x += 24) {
        canvas.drawPath(
          polygon([(x, y - 11), (x + 11, y), (x, y + 11), (x - 11, y)]),
          lineOf(line, 2.6),
        );
        final spot = (x ~/ 24 + y ~/ 24).isEven ? tile : line;
        canvas.drawRect(
          Rect.fromCenter(center: Offset(x + 12, y + 12), width: 7, height: 7),
          fillOf(spot),
        );
      }
    }
    canvas.restore();
  }

  final blind = archway(956, 744, 132, 324);
  canvas.drawPath(blind, fillOf(0xD9A55C));
  stars(archway(956, 528, 110, 88), 0xB57C3C, 0x7E4E22);
  canvas.save();
  canvas.clipRect(const Rect.fromLTRB(860, 390, 1050, 520));
  canvas.drawPath(blind, lineOf(0xF7EDD2, 7));
  canvas.drawPath(archway(956, 744, 146, 338), lineOf(tile, 6));
  canvas.restore();
  canvas.drawRect(const Rect.fromLTRB(900, 534, 1012, 552), fillOf(0xC58F4C));
  canvas.drawRect(const Rect.fromLTRB(898, 530, 1014, 535), fillOf(tile));
  canvas.drawPath(archway(957, 742, 130, 194), fillOf(0xEBC27C));
  canvas.drawPath(archway(957, 742, 130, 194), lineOf(tile, 7));
  canvas.drawPath(archway(957, 740, 92, 158), lineOf(tile, 7));
  canvas.drawPath(archway(957, 736, 80, 144), fillOf(0xA87236));
  canvas.drawPath(archway(955, 736, 70, 134), fillOf(dark));
  // Its lower panel, with a carved knot.
  lines(0xA87236, 4, const [(872, 820), (1070, 816), (1072, 892), (872, 896)]);
  canvas.drawLine(const Offset(876, 822), const Offset(988, 821), lineOf(tile, 6));
  canvas.drawLine(const Offset(896, 892), const Offset(1068, 890), lineOf(tile, 6));
  for (final (x, w, h) in const [
    (972.0, 46.0, 46.0),
    (922.0, 54.0, 30.0),
    (1022.0, 54.0, 30.0),
  ]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, 856), width: w, height: h),
      lineOf(0xB57C3C, 5),
    );
  }

  // The sides, whose tall arches are filled with the same stars.
  for (final (slope, x, w, ground, line) in const [
    (-.62, 756.0, 64.0, 0x8A5528, 0xD9A55C),
    (.42, 1162.0, 72.0, 0xF0D2A0, 0xA9683A),
  ]) {
    canvas.save();
    // A side falls away towards its far edge, more so higher up.
    void lean(double y) => canvas
      ..translate(x, y)
      ..skew(0, slope * (1 - (y - 260) / 620))
      ..translate(-x, -y);
    canvas.save();
    lean(410);
    canvas.drawRect(
      Rect.fromCenter(center: Offset(x, 400), width: w - 8, height: 44),
      fillOf(0xF3E3BE),
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(x, 406), width: w - 8, height: 30),
      fillOf(0x9A5F2A),
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(x, 400), width: w + 4, height: 58),
      lineOf(tile, 5),
    );
    canvas.restore();
    final far = slope < 0 ? -1.0 : 1.0;
    chequers([
      (x - far * (w * .5 + 16), 318),
      (x + far * (w * .5 + 10), 318 + (slope * w).abs()), //
      (x + far * (w * .5 + 26), 796), (x - far * (w * .5 + 17), 778),
    ]);
    stars(archway(x + 4, 764, w, 300), ground, line);
    canvas.drawPath(archway(x + 4, 764, w, 300), lineOf(tile, 6));
    canvas.drawPath(archway(x + 4, 768, w + 14, 314), lineOf(0xF0CC7A, 5));
    canvas.save();
    lean(860);
    canvas.drawRect(
      Rect.fromCenter(center: Offset(x + 4, 866), width: w + 14, height: 66),
      lineOf(slope < 0 ? tile : 0x8A5528, 5),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x + 4, 866), width: w * .8, height: 40),
      lineOf(0xD9A55C, 4),
    );
    canvas.restore();
    canvas.restore();
  }

  // The dark band under the dome, bare where its tiles have come off.
  face(0x3E342C, const [
    (698, 296),
    (828, 206),
    (1078, 202),
    (1206, 262),
    (1216, 330),
    (1084, 254),
    (826, 260),
    (696, 350),
  ]);
  final worn = Random(6);
  for (var x = 706.0; x < 1206; x += 9 + worn.nextInt(7)) {
    final y = x < 828 ? 300 - (x - 700) * .7 : (x < 1078 ? 208.0 : 208 + (x - 1078) * .5);
    canvas.drawLine(
      Offset(x, y),
      Offset(x, y + 34 + worn.nextInt(12)),
      lineOf(worn.nextInt(5) == 0 ? 0xE9D2A0 : 0x6A5A4A, 4),
    );
  }
  for (final (color, width, dy) in const [(0xD9A55C, 9.0, 0.0), (0xD9A55C, 12.0, 54.0)]) {
    canvas.drawPath(
      Path()
        ..moveTo(696, 296 + dy)
        ..lineTo(827, 204 + dy)
        ..lineTo(1080, 200 + dy)
        ..lineTo(1212, 266 + dy),
      lineOf(color, width),
    );
  }
  final dome =
      _smooth(const [
          (700, 292),
          (738, 226),
          (800, 172),
          (870, 142),
          (950, 129),
          (1030, 136),
          (1100, 162), //
          (1160, 208), (1204, 260),
        ])
        ..lineTo(1082, 204)
        ..lineTo(828, 208)
        ..close();
  canvas.drawPath(dome, fillOf(0x2AA5B0));
  canvas.save();
  canvas.clipPath(dome);
  canvas.drawPath(
    _smooth(const [(1030, 120), (1090, 168), (1130, 230)])
      ..lineTo(1230, 290)
      ..lineTo(1230, 120)
      ..close(),
    fillOf(0x187A88),
  );
  for (var y = 142.0; y < 290; y += 15) {
    canvas.drawPath(
      Path()
        ..moveTo(690, y + 56)
        ..quadraticBezierTo(950, y - 40, 1210, y + 50),
      lineOf(0x5CC3C6, 2.6),
    );
  }
  // Where the glazed bricks have fallen.
  for (final patch in const [
    [
      (990.0, 136.0),
      (1040.0, 134.0),
      (1064.0, 150.0),
      (1040.0, 158.0),
      (1046.0, 168.0),
      (1000.0, 166.0),
      (1010.0, 150.0),
    ],
    [(1070.0, 150.0), (1100.0, 160.0), (1120.0, 182.0), (1090.0, 172.0)],
    [(790.0, 184.0), (820.0, 166.0), (832.0, 172.0), (806.0, 192.0)],
  ]) {
    canvas.drawPath(polygon(patch), fillOf(0xA98A62));
  }
  canvas.restore();
  canvas.restore();

  final grass = Random(5);
  for (var i = 0; i < 150; i++) {
    final x = sceneLeft + grass.nextDouble() * sceneWidth;
    final y = 34 + grass.nextDouble() * 240;
    if (x.abs() < 110 + y * .8) continue;
    final h = 5 + y * .05;
    canvas.drawPath(
      polygon([
        (x - h, y - h),
        (x, y),
        (x + h * .2, y - h * 1.5),
        (x + h * .5, y),
        (x + h * 1.3, y - h),
      ]),
      fillOf(i % 4 == 0 ? 0x86AD5A : 0x3C6434),
    );
  }
  for (final (x, y, h, dress) in const [
    (-170.0, 92.0, 62.0, false),
    (-142.0, 94.0, 56.0, true),
    (176.0, 74.0, 54.0, false), //
  ]) {
    drawPerson(canvas, x, y, h, 0x3A2216, dress: dress);
  }
  final random = Random(17);
  drawPalm(canvas, -400, 300, 1.35, 0x3A2216, 0x1C4D30, 0x2A6640);
  drawPalm(canvas, 420, 310, 1.2, 0x3A2216, 0x1C4D30, 0x2A6640);
  drawBushes(canvas, random, 0x1C4D30, 40, const Rect.fromLTRB(-760, 246, -190, 300), 30);
  drawBushes(canvas, random, 0x1C4D30, 40, const Rect.fromLTRB(200, 246, 760, 300), 30);
  drawBushes(canvas, random, 0xE8505B, 26, const Rect.fromLTRB(-760, 236, -200, 290), 6);
  drawBushes(canvas, random, 0xE8505B, 26, const Rect.fromLTRB(210, 236, 760, 290), 6);
}

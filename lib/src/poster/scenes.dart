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

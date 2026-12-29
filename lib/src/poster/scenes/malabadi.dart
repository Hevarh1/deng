import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Malabadi: the bridge near Silvan from the north bank, its one great arch, the road
/// tower, the carved figures and the goats that rest at the foot of its pier.
void malabadi(Canvas canvas) {
  drawSky(canvas, 0x0B5E86, 0x1F8CB2, 0xA6DCDD);
  drawCloud(canvas, 300, -1018, 230, const Color(0x24FFFFFF));
  drawCloud(canvas, -340, -900, 210, const Color(0x1AFFFFFF));
  drawCloud(canvas, 380, -560, 220, const Color(0x1FFFFFFF));
  drawCloud(canvas, 330, -345, 230, const Color(0x80FFFFFF));
  drawCloud(canvas, -560, -430, 200, const Color(0x59FFFFFF));
  drawBirds(canvas, const Color(0xFFFFFFFF), const [
    (150, -424, 36),
    (192, -440, 26),
    (218, -418, 22),
    (-300, -1036, 40),
    (-256, -1056, 28),
  ]);
  final random = Random(1147);

  // Measured on the photograph, whose pixels are the units from here on: the crown of
  // the road is at (685, 115), the arch springs from 462 to 872, water lies at 625.
  canvas
    ..save()
    ..scale(.76)
    ..translate(-560, -625);

  // The bare hill of the south bank, with the dam wall far behind.
  canvas.drawPath(
    polygon(const [
      (440, 380), (760, 372), (1040, 402), (1130, 372), (1200, 330), (1290, 296), //
      (1420, 262), (1600, 240), (1600, 640), (440, 640),
    ]),
    fillOf(0xD9B88A),
  );
  canvas.drawPath(
    polygon(const [
      (1100, 402), (1190, 366), (1290, 330), (1420, 318), (1600, 300), (1600, 640), //
      (1090, 640),
    ]),
    fillOf(0xC39C6A),
  );
  for (var i = 0; i < 150; i++) {
    final x = 1090 + random.nextDouble() * 500, y = 340 + random.nextDouble() * 270;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y + (1250 - x).clamp(0, 200) * .3),
        width: 7 + random.nextDouble() * 16,
        height: 5 + random.nextDouble() * 7,
      ),
      fillOf(i.isEven ? 0xE3C79B : 0xA17C50),
    );
  }
  canvas.drawRect(const Rect.fromLTRB(100, 512, 640, 580), fillOf(0xC6B899));
  for (var x = 110.0; x < 640; x += 19) {
    canvas.drawLine(Offset(x, 514), Offset(x, 562), lineOf(0xAFA184, 1.4));
  }
  canvas.drawPath(
    polygon(const [(140, 552), (170, 536), (200, 550), (214, 566), (140, 566)]),
    fillOf(0x8A8F45),
  );
  // The river.
  canvas.drawRect(const Rect.fromLTRB(-700, 562, 1700, 1100), fillOf(0x2FA39B));
  canvas.drawRect(const Rect.fromLTRB(-700, 562, 1700, 584), fillOf(0x63BDB4));

  _newBridge(canvas);
  _farPier(canvas);
  _bridge(canvas, random);
  _tower(canvas);
  _nearPier(canvas, random);
  _shore(canvas, random);
  canvas.restore();
}

/// The concrete road bridge of the last century, seen through the old arch.
void _newBridge(Canvas canvas) {
  const deck = 0xA98A5C, post = 0x7C6343;
  for (final (x0, x1) in const [
    (498.0, 540.0), (562.0, 584.0), (604.0, 626.0), (646.0, 667.0), (674.0, 686.0),
    (703.0, 714.0), //
  ]) {
    canvas.drawRect(Rect.fromLTRB(x0, 360, x1, 476), fillOf(post));
  }
  canvas.drawRect(const Rect.fromLTRB(660, 423, 716, 432), fillOf(post));
  canvas.drawRect(const Rect.fromLTRB(480, 348, 740, 363), fillOf(deck));
  for (final y in const [333.0, 340.0, 346.0]) {
    canvas.drawLine(Offset(480, y), Offset(740, y), lineOf(0x5E7480, 1.6));
  }
  for (var x = 490.0; x < 740; x += 17) {
    canvas.drawLine(Offset(x, 332), Offset(x, 348), lineOf(0x5E7480, 1.6));
  }
  canvas.drawPath(
    Path()
      ..moveTo(470, 372)
      ..lineTo(484, 372)
      ..quadraticBezierTo(610, 412, 697, 482)
      ..lineTo(690, 508)
      ..quadraticBezierTo(600, 430, 470, 388)
      ..close(),
    fillOf(deck),
  );
  canvas.drawPath(
    Path()
      ..moveTo(470, 388)
      ..quadraticBezierTo(600, 430, 692, 506)
      ..lineTo(672, 542)
      ..lineTo(650, 542)
      ..quadraticBezierTo(620, 466, 470, 406)
      ..close(),
    fillOf(0x5D6B45),
  );
}

/// The rocks the southern foot stands on.
void _farPier(Canvas canvas) {
  canvas.drawPath(
    polygon(const [
      (600, 474),
      (626, 482),
      (690, 484),
      (704, 452),
      (738, 424),
      (764, 430),
      (780, 610), //
      (612, 612), (598, 594), (600, 566), (614, 552), (610, 540), (620, 520), (616, 500),
    ]),
    fillOf(0x8D7657),
  );
  canvas.drawPath(
    polygon(const [
      (642, 542),
      (672, 542),
      (700, 508),
      (722, 520),
      (716, 566),
      (724, 614),
      (640, 614), //
    ]),
    fillOf(0x54432F),
  );
  for (final rock in const [
    [(603.0, 566.0), (620.0, 563.0), (632.0, 584.0), (625.0, 600.0), (604.0, 592.0)],
    [(612.0, 548.0), (640.0, 540.0), (650.0, 552.0), (630.0, 574.0), (616.0, 562.0)],
    [(618.0, 584.0), (636.0, 574.0), (642.0, 610.0), (612.0, 610.0)],
    [(622.0, 506.0), (642.0, 512.0), (650.0, 538.0), (622.0, 536.0)],
    [(722.0, 524.0), (748.0, 512.0), (752.0, 548.0), (738.0, 576.0), (720.0, 586.0)],
    [(730.0, 464.0), (752.0, 446.0), (760.0, 500.0), (734.0, 506.0)],
  ]) {
    canvas.drawPath(polygon(rock), fillOf(0xB59C76));
  }
}

/// Courses of stone between a top and a bottom line, each given by its two ends.
void _courses(
  Canvas canvas,
  Random random,
  (double, double, double) top,
  (double, double, double) low,
  double right,
  int rows,
  int joint,
  List<int> odd, {
  double block = 26,
}) {
  final left = top.$1;
  double at(double x, double row) {
    final t = (x - left) / (right - left);
    final a = lerpDouble(top.$2, top.$3, t)!, b = lerpDouble(low.$2, low.$3, t)!;
    return lerpDouble(a, b, row / rows)!;
  }

  final joints = Path();
  for (var row = 0; row < rows; row++) {
    joints
      ..moveTo(left, at(left, row + 0))
      ..lineTo(right, at(right, row + 0));
    for (var x = left + random.nextDouble() * block; x < right;) {
      final next = x + block * (.7 + random.nextDouble() * .7);
      if (random.nextInt(8) == 0) {
        canvas.drawPath(
          polygon([
            (x, at(x, row + 0)), (next, at(next, row + 0)), (next, at(next, row + 1)), //
            (x, at(x, row + 1)),
          ]),
          fillOf(odd[random.nextInt(odd.length)]),
        );
      }
      joints
        ..moveTo(x, at(x, row + 0))
        ..lineTo(x, at(x, row + 1));
      x = next;
    }
  }
  canvas.drawPath(joints, lineOf(joint, 1.1));
}

/// The great arch: rubble spandrels, the ring with its moulding, the lit vault.
void _bridge(Canvas canvas, Random random) {
  // The outer edge of the ring, from the left springing to the right one.
  Path ring(double grow) => Path()
    ..moveTo(446 - grow, 462)
    ..cubicTo(474 - grow, 360, 520 - grow, 236, 602 - grow * .4, 178 - grow)
    ..cubicTo(630, 156 - grow, 656, 148 - grow, 680, 152 - grow)
    ..cubicTo(716 + grow * .4, 160 - grow, 766 + grow, 202 - grow, 800 + grow, 262)
    ..cubicTo(842 + grow, 336, 868 + grow, 420, 874 + grow, 520)
    ..lineTo(876 + grow, 612);
  final opening = Path()
    ..moveTo(460, 474)
    ..cubicTo(478, 410, 512, 296, 566, 244)
    ..cubicTo(586, 226, 598, 214, 608, 210)
    ..cubicTo(634, 190, 650, 184, 672, 184)
    ..cubicTo(720, 190, 762, 236, 792, 292)
    ..cubicTo(828, 356, 850, 420, 860, 500)
    ..lineTo(866, 640)
    ..lineTo(463, 640)
    ..lineTo(463, 500)
    ..lineTo(742, 424)
    ..cubicTo(728, 370, 710, 316, 690, 284)
    ..cubicTo(666, 246, 638, 218, 608, 210)
    ..cubicTo(574, 236, 540, 268, 512, 306)
    ..cubicTo(494, 344, 480, 410, 466, 480)
    ..close();
  final whole = Path.combine(
    PathOperation.union,
    ring(0)..close(),
    polygon(const [
      (446, 462),
      (466, 480),
      (463, 500),
      (463, 640),
      (876, 640),
      (876, 500),
      (600, 330), //
    ]),
  );
  final spandrel = Path.combine(
    PathOperation.difference,
    polygon(const [
      (420, 129),
      (560, 122),
      (685, 115),
      (740, 143),
      (788, 170),
      (850, 208),
      (912, 247), //
      (912, 520), (890, 560), (880, 612), (420, 612),
    ]),
    whole,
  );
  canvas.save();
  canvas.clipPath(spandrel);
  canvas.drawRect(const Rect.fromLTRB(420, 100, 920, 620), fillOf(0xB98D5C));
  _courses(
    canvas,
    random,
    (476, 124, 128),
    (476, 640, 640),
    916,
    44,
    0x9C7347, //
    const [0xC79C69, 0xA97D4E, 0xD0A674],
    block: 17,
  );
  // The darker, weathered stone along the road.
  canvas.drawPath(
    polygon(const [
      (478, 124),
      (685, 113),
      (912, 245),
      (912, 268),
      (800, 200),
      (690, 136),
      (600, 140), //
      (478, 146),
    ]),
    Paint()..color = const Color(0x40573A1E),
  );
  // The smooth new stone of the northern pier meets it in a ragged line.
  canvas.drawPath(
    polygon(const [
      (420, 100),
      (474, 100),
      (474, 142),
      (479, 160),
      (476, 184),
      (482, 214),
      (480, 240), //
      (476, 262), (476, 300), (484, 302), (470, 340), (452, 420), (446, 480), (420, 480),
    ]),
    fillOf(0xA9A18A),
  );
  canvas.restore();
  // The ring: moulding, face, then the vault seen from below.
  final face = Path.combine(PathOperation.difference, whole, opening);
  canvas.save();
  canvas.clipRect(const Rect.fromLTRB(430, 100, 900, 612));
  canvas.drawPath(ring(6), lineOf(0x7E5F3E, 5));
  canvas.drawPath(ring(2), lineOf(0xD2AF7C, 4));
  canvas.restore();
  final light = Path.combine(
    PathOperation.difference,
    whole,
    Path()
      ..moveTo(460, 474)
      ..cubicTo(478, 410, 512, 296, 566, 244)
      ..cubicTo(586, 226, 598, 214, 608, 210)
      ..cubicTo(638, 218, 666, 246, 690, 284)
      ..cubicTo(710, 316, 728, 370, 742, 424)
      ..lineTo(757, 470)
      ..lineTo(764, 640)
      ..lineTo(463, 640)
      ..close(),
  );
  canvas.drawPath(light, fillOf(0xC6A271));
  // Under the vault: green shade above, sun on the foot.
  final vault = Path()
    ..moveTo(608, 210)
    ..cubicTo(634, 190, 650, 184, 672, 184)
    ..cubicTo(720, 190, 762, 236, 792, 292)
    ..cubicTo(828, 356, 850, 420, 860, 500)
    ..lineTo(866, 604)
    ..lineTo(766, 604)
    ..lineTo(757, 470)
    ..lineTo(742, 424)
    ..cubicTo(728, 370, 710, 316, 690, 284)
    ..cubicTo(666, 246, 638, 218, 608, 210)
    ..close();
  canvas.save();
  canvas.clipPath(vault);
  canvas.drawRect(const Rect.fromLTRB(600, 180, 880, 620), fillOf(0x77703F));
  canvas.drawPath(
    polygon(const [
      (600, 180),
      (690, 180),
      (752, 250),
      (700, 290),
      (640, 236),
      (600, 216),
    ]),
    fillOf(0x59562F),
  );
  _courses(
    canvas,
    random,
    (640, 236, 196),
    (640, 612, 612),
    880,
    34,
    0x666033, //
    const [0x87804C, 0x6A6437],
    block: 20,
  );
  final sunny = polygon(const [
    (740, 498), (798, 510), (814, 540), (842, 562), (858, 590), (868, 608), (740, 612), //
  ]);
  canvas.drawPath(sunny, fillOf(0xE2CE9C));
  for (var y = 520.0; y < 606; y += 11) {
    canvas.drawLine(
      Offset(760, y),
      Offset(792 + (y - 510) * .8, y),
      lineOf(0xC4AD79, 1.1),
    );
  }
  canvas.drawRect(const Rect.fromLTRB(738, 423, 862, 431), fillOf(0x9A9259));
  // Holes for the builders' beams.
  for (var i = 0; i < 6; i++) {
    canvas.drawRect(Rect.fromLTWH(767 + i * 15.6, 511, 5.5, 5.5), fillOf(0x3A3320));
  }
  for (var i = 0; i < 8; i++) {
    canvas.drawRect(Rect.fromLTWH(769 + i * 12, 567, 4.5, 6), fillOf(0x3A3320));
  }
  canvas.restore();
  final stones = Path();
  final edge = ring(0).computeMetrics().first;
  for (var d = 10.0; d < edge.length; d += 15) {
    final at = edge.getTangentForOffset(d)!;
    final inward = Offset(-at.vector.dy, at.vector.dx);
    stones
      ..moveTo(at.position.dx, at.position.dy)
      ..lineTo(at.position.dx + inward.dx * 40, at.position.dy + inward.dy * 40);
  }
  canvas.save();
  canvas.clipPath(face);
  canvas.clipPath(light);
  canvas.drawPath(stones, lineOf(0xA58252, 1.3));
  canvas.restore();

  // The southern end past the joint, going down into the hill.
  final south = polygon(const [
    (909, 246),
    (924, 247),
    (1024, 306),
    (1130, 372),
    (1130, 420),
    (1024, 462),
    (938, 500), //
    (906, 520),
  ]);
  canvas.drawPath(south, fillOf(0xC79A66));
  canvas.save();
  canvas.clipPath(south);
  _courses(
    canvas,
    random,
    (909, 240, 372),
    (909, 520, 470),
    1130,
    24,
    0xA87C4C, //
    const [0xD4AA77, 0xB58857],
    block: 20,
  );
  canvas.restore();
  canvas.drawRect(const Rect.fromLTRB(905, 246, 914, 506), fillOf(0x7B5834));
  canvas.drawPath(
    polygon(const [
      (420, 131),
      (560, 124),
      (685, 117),
      (788, 172),
      (912, 249),
      (924, 249),
      (1130, 374), //
      (1130, 369), (924, 243), (912, 243), (788, 165), (685, 111), (560, 118), (420, 126),
    ]),
    fillOf(0x6B4C2E),
  );
  // The window of the room at the southern end, and the ledge below.
  canvas.drawRect(const Rect.fromLTRB(857, 298, 866, 334), fillOf(0x33291C));
  canvas.drawPath(
    polygon(const [(858, 373), (906, 378), (906, 384), (858, 378)]),
    fillOf(0x7E5F3E),
  );
  // Rocks under the southern end.
  canvas.drawPath(
    polygon(const [
      (878, 616),
      (886, 560),
      (902, 508),
      (938, 498),
      (984, 508),
      (1030, 520),
      (1100, 512), //
      (1180, 540), (1260, 588), (1290, 616),
    ]),
    fillOf(0x8C7B66),
  );
  canvas.drawPath(
    polygon(const [
      (906, 512),
      (938, 500),
      (990, 512),
      (1030, 526),
      (1016, 552),
      (960, 540),
      (916, 532), //
    ]),
    fillOf(0xB3A085),
  );
  canvas.drawPath(
    polygon(const [
      (1050, 528), (1100, 516), (1170, 544), (1210, 574), (1140, 570), (1076, 556), //
    ]),
    fillOf(0xB3A085),
  );
  canvas.drawPath(
    polygon(const [
      (900, 600),
      (960, 580),
      (1040, 592),
      (1120, 600),
      (1100, 616),
      (890, 616),
    ]),
    fillOf(0x6A5A48),
  );
  for (final (x, w, h) in const [
    (760.0, 60.0, 62.0), (792.0, 30.0, 18.0), (832.0, 28.0, 20.0), (872.0, 36.0, 14.0), //
  ]) {
    canvas.drawPath(
      polygon([
        (x - w * .5, 618), (x - w * .4, 618 - h * .55), (x - w * .1, 618 - h), //
        (x + w * .3, 618 - h * .7), (x + w * .5, 618),
      ]),
      fillOf(0xC2AA80),
    );
    canvas.drawPath(
      polygon([
        (x + w * .06, 618), (x + w * .1, 618 - h * .7), (x + w * .3, 618 - h * .7), //
        (x + w * .5, 618),
      ]),
      fillOf(0x937C58),
    );
  }
}

/// What is left of the gate over the road.
void _tower(Canvas canvas) {
  final gate = Path.combine(
    PathOperation.difference,
    polygon(const [
      (273, 60), (362, 44), (362, 36), (376, 35), (384, 40), (396, 42), (398, 38), //
      (421, 45), (420, 152), (274, 152),
    ]),
    Path()
      ..moveTo(332, 152)
      ..lineTo(332, 88)
      ..cubicTo(338, 80, 348, 74, 362, 74)
      ..lineTo(362, 152)
      ..close(),
  );
  canvas.drawPath(gate, fillOf(0xEAD3A0));
  // The thickness of its arch, then the shaded side.
  canvas.drawPath(
    Path()
      ..moveTo(308, 152)
      ..lineTo(308, 88)
      ..cubicTo(318, 72, 342, 62, 362, 72)
      ..lineTo(362, 75)
      ..cubicTo(346, 74, 338, 80, 332, 90)
      ..lineTo(332, 152)
      ..close(),
    fillOf(0xC29F68),
  );
  canvas.drawPath(
    polygon(const [
      (384, 46),
      (396, 42),
      (398, 38),
      (421, 45),
      (420, 152),
      (376, 152),
      (382, 140),
    ]),
    fillOf(0xA9A18A),
  );
  canvas.drawPath(
    polygon(const [(273, 59), (362, 43), (362, 49), (273, 65)]),
    fillOf(0xA98A5C),
  );
  canvas.drawPath(
    polygon(const [
      (361, 35),
      (376, 34),
      (386, 40),
      (396, 41),
      (398, 37),
      (422, 44),
      (421, 48),
      (398, 43), //
      (384, 47), (361, 41),
    ]),
    fillOf(0x6B5739),
  );
  for (final y in const [78.0, 94.0, 110.0, 126.0]) {
    canvas.drawLine(Offset(274, y), Offset(308, y - 2), lineOf(0xD0B47F, 1.2));
    canvas.drawLine(Offset(362, y), Offset(383, y), lineOf(0xD0B47F, 1.2));
    canvas.drawLine(Offset(383, y), Offset(420, y + 2), lineOf(0x918972, 1.2));
  }
  canvas.drawPath(
    polygon(const [(215, 140), (250, 131), (288, 146), (288, 152), (215, 148)]),
    fillOf(0xD9BE8A),
  );
}

/// The northern pier: ledge, carved figures, one open arch between two blind ones, and
/// the rounded cutwater.
void _nearPier(Canvas canvas, Random random) {
  const body = 0xA9A18A, joint = 0x938B74, deep = 0x8A836E, sunny = 0xD8BC88;
  // The long approach, set back behind the corner.
  final approach = polygon(const [
    (-520, 236), (-128, 150), (-128, 640), (-520, 640), //
  ]);
  canvas.drawPath(approach, fillOf(0xBFA67B));
  canvas.save();
  canvas.clipPath(approach);
  _courses(
    canvas,
    random,
    (-520, 236, 150),
    (-520, 650, 640),
    -128,
    26,
    0xA58C62, //
    const [0xCDB58A, 0xAF966C],
  );
  canvas.restore();
  canvas.drawPath(archway(-330, 632, 92, 190), fillOf(0x7A6544));
  canvas.drawPath(archway(-322, 632, 76, 182), fillOf(0x54442D));

  final wall = Path.combine(
    PathOperation.difference,
    polygon(const [
      (-130, 122),
      (0, 133),
      (150, 142),
      (272, 148),
      (374, 151),
      (374, 130),
      (476, 126), //
      (478, 300), (446, 462), (463, 490), (462, 640), (340, 645), (-130, 645),
    ]),
    // The open arch, 48 across inside its 100-wide ring.
    Path()
      ..moveTo(162, 625)
      ..lineTo(162, 476)
      ..cubicTo(164, 456, 188, 436, 212, 436)
      ..cubicTo(238, 438, 254, 462, 254, 492)
      ..lineTo(254, 625)
      ..close(),
  );
  canvas.drawPath(wall, fillOf(body));
  canvas.save();
  canvas.clipPath(wall);
  _courses(
    canvas,
    random,
    (-130, 122, 152),
    (-130, 224, 300),
    476,
    10,
    joint, //
    const [0xB3AB94, 0x9F9780, 0xA9A79A],
    block: 34,
  );
  _courses(
    canvas,
    random,
    (-130, 224, 300),
    (-130, 480, 492),
    476,
    15,
    joint, //
    const [0xB3AB94, 0x9F9780, 0x99927C],
    block: 34,
  );
  // Damp and old plaster below the cornice line.
  canvas.drawRect(const Rect.fromLTRB(-130, 484, 480, 650), fillOf(0x97907B));
  for (var i = 0; i < 90; i++) {
    final x = -130 + random.nextDouble() * 600, y = 490 + random.nextDouble() * 140;
    canvas.drawRect(
      Rect.fromLTWH(x, y, 10 + random.nextDouble() * 26, 5 + random.nextDouble() * 6),
      fillOf(const [0x8A8470, 0xA39C87, 0x7E7966, 0x9FA39A][random.nextInt(4)]),
    );
  }
  for (final (x, y, w, h) in const [
    (110.0, 158.0, 5.0, 24.0), (196.0, 344.0, 30.0, 34.0), (380.0, 170.0, 8.0, 60.0), //
    (216.0, 382.0, 24.0, 28.0), (52.0, 196.0, 20.0, 10.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), fillOf(0x989079));
  }
  canvas.restore();
  // The road's edge.
  canvas.drawPath(
    polygon(const [
      (-130, 119), (0, 130), (150, 139), (374, 149), (374, 153), (150, 145), (0, 136), //
      (-130, 125),
    ]),
    fillOf(0x5E5643),
  );
  // The sloping ledge, and the band of old writing under it, worn to a rough strip.
  canvas.drawPath(
    polygon(const [(36, 239), (396, 293), (392, 301), (36, 247)]),
    fillOf(0xC4B998),
  );
  canvas.drawPath(
    polygon(const [(36, 247), (392, 301), (390, 305), (36, 252)]),
    fillOf(0x6C6550),
  );
  canvas.drawPath(
    polygon(const [(250, 282), (359, 298), (359, 305), (250, 292)]),
    fillOf(0x8F7A50),
  );
  canvas.drawRect(const Rect.fromLTRB(253, 306, 275, 320), fillOf(0x8F7A50));
  canvas.drawRect(const Rect.fromLTRB(138, 266, 160, 280), fillOf(0x938360));

  // The thickness of the open arch, in full sun.
  canvas.drawPath(
    Path()
      ..moveTo(180, 446)
      ..cubicTo(200, 434, 232, 434, 246, 464)
      ..cubicTo(254, 480, 254, 492, 254, 502)
      ..lineTo(254, 625)
      ..lineTo(222, 625)
      ..cubicTo(216, 540, 214, 480, 180, 446)
      ..close(),
    fillOf(0xA98352),
  );
  canvas.drawPath(
    Path()
      ..moveTo(196, 462)
      ..cubicTo(212, 490, 218, 550, 222, 612)
      ..lineTo(204, 612)
      ..lineTo(203, 500)
      ..close(),
    fillOf(0xF0DCAE),
  );
  // Rings of the three arches.
  void ringed(double x, double w, double top, double spring, bool blind) {
    final half = w / 2;
    Path bow(double g) => Path()
      ..moveTo(x - half - g, spring)
      ..cubicTo(x - half - g, spring - 32, x - half * .5, top - g, x, top - g)
      ..cubicTo(x + half * .5, top - g, x + half + g, spring - 32, x + half + g, spring);
    if (blind) {
      final niche = bow(0)
        ..lineTo(x + half, 622)
        ..lineTo(x - half, 622)
        ..close();
      canvas.drawPath(niche, fillOf(deep));
      canvas.save();
      canvas.clipPath(niche);
      canvas.drawRect(Rect.fromLTRB(x - half, top, x - half + 6, 622), fillOf(0x6F6956));
      for (var i = 0; i < 16; i++) {
        canvas.drawOval(
          Rect.fromLTWH(
            x - half + random.nextDouble() * w,
            spring - 10 + random.nextDouble() * 130,
            8 + random.nextDouble() * 12,
            5 + random.nextDouble() * 12,
          ),
          fillOf(i.isEven ? 0x9CA09A : 0x7B7665),
        );
      }
      canvas.restore();
    }
    canvas.drawPath(bow(9), lineOf(0x6C6550, 3));
    canvas.drawPath(bow(4.5), lineOf(0xC9BA94, 8));
    canvas.drawPath(bow(0), lineOf(0x7F775F, 2));
  }

  ringed(96, 62, 428, 478, true);
  ringed(210, 94, 424, 480, false);
  ringed(320, 40, 446, 484, true);
  // The cornice at the springing, and the two stub columns that bear worn figures.
  for (final (x0, x1) in const [(-130.0, 64.0), (122.0, 162.0), (257.0, 301.0)]) {
    canvas.drawRect(Rect.fromLTRB(x0, 480, x1, 485), fillOf(0xC9BA94));
    canvas.drawRect(Rect.fromLTRB(x0 + 2, 485, x1 - 2, 491), fillOf(0x716A54));
  }
  for (final (x0, x1) in const [(124.0, 162.0), (262.0, 300.0)]) {
    canvas.drawRect(Rect.fromLTRB(x0, 491, x1, 624), fillOf(0xB7AF99));
    canvas.drawRect(Rect.fromLTRB(x1 - 11, 491, x1, 624), fillOf(0x948D78));
    for (var y = 508.0; y < 620; y += 17) {
      canvas.drawLine(Offset(x0, y), Offset(x1, y), lineOf(0x9B947E, 1.1));
    }
    final x = (x0 + x1) / 2;
    canvas.drawPath(
      polygon([(x - 16, 480), (x - 9, 462), (x + 9, 462), (x + 16, 480)]),
      fillOf(0x857D66),
    );
    canvas.drawRect(Rect.fromLTRB(x - 4.5, 438, x + 5.5, 462), fillOf(0xBDB398));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x + .5, 432), width: 12, height: 15),
      fillOf(0xBDB398),
    );
  }

  // The cutwater: a stone cone on a round drum, its new blocks toothed into the old.
  canvas.drawPath(
    polygon(const [
      (344, 492), (462, 494), (461, 640), (440, 642), (350, 636), (341, 628), //
    ]),
    fillOf(0xAAA48F),
  );
  canvas.drawPath(
    polygon(const [
      (416, 500),
      (462, 498),
      (461, 641),
      (425, 638),
      (425, 612),
      (416, 612),
      (416, 588), //
      (428, 588), (428, 574), (415, 574), (415, 552), (429, 552), (429, 540), (418, 540),
      (418, 518), (428, 518), (428, 510), (416, 510),
    ]),
    fillOf(0x4F4A3D),
  );
  for (var y = 512.0; y < 632; y += 13) {
    canvas.drawLine(Offset(344, y), Offset(414, y), lineOf(0x928B75, 1.1));
  }
  canvas.drawPath(
    polygon(const [
      (346, 488), (384, 421), (414, 420), (447, 452), (464, 490), //
    ]),
    fillOf(0xBCB39A),
  );
  canvas.drawPath(
    polygon(const [(404, 420), (414, 420), (447, 452), (464, 490), (430, 490)]),
    fillOf(0x9D957E),
  );
  for (final y in const [434.0, 447.0, 460.0, 474.0]) {
    final reach = (y - 420) * .56;
    canvas.drawLine(
      Offset(384 - reach, y),
      Offset(420 + reach * .7, y),
      lineOf(0xA0987F, 1.1),
    );
  }
  canvas.drawPath(
    polygon(const [
      (341, 487), (464, 487), (466, 494), (460, 498), (345, 498), //
    ]),
    fillOf(0x5E5643),
  );
  canvas.drawRect(const Rect.fromLTRB(344, 487, 463, 490), fillOf(0xC9BA94));

  // The carved panel under its little roof: one figure stands and one sits.
  canvas.drawPath(
    polygon(const [
      (379, 312),
      (392, 296),
      (408, 293),
      (428, 314),
      (428, 319),
      (380, 319),
    ]),
    fillOf(0xC4B998),
  );
  canvas.drawRect(const Rect.fromLTRB(380, 317, 427, 322), fillOf(0x5E5643));
  canvas.drawRect(const Rect.fromLTRB(381, 322, 396, 387), fillOf(0x877F69));
  canvas.drawRect(const Rect.fromLTRB(394, 322, 424, 389), fillOf(0xC0B697));
  canvas.drawRect(const Rect.fromLTRB(398, 341, 419, 381), fillOf(0x5F5439));
  for (final (x, y, h) in const [(404.0, 378.0, 32.0), (413.0, 378.0, 24.0)]) {
    drawPerson(canvas, x, y, h, 0xA6986E);
  }
  canvas.drawRect(const Rect.fromLTRB(386, 387, 392, 418), fillOf(0xC4B998));
  // The window of the travellers' room on this side.
  canvas.drawRect(const Rect.fromLTRB(461, 258, 476, 302), fillOf(0x33291C));
  // The sun just catches the corner of the arch.
  canvas.drawPath(
    polygon(const [(447, 450), (461, 474), (463, 488), (456, 480)]),
    fillOf(sunny),
  );
}

/// A black goat, [s] times its first size.
void _goat(Canvas canvas, double x, double y, double s, int coat, {bool left = false}) {
  final paint = fillOf(coat);
  canvas
    ..save()
    ..translate(x, y)
    ..scale(left ? -s : s, s)
    ..drawPath(
      polygon(const [
        (-13, -20), (8, -21), (13, -30), (16, -31), (22, -26), (20, -23), (17, -23), //
        (13, -10), (-10, -9), (-15, -13), (-18, -22),
      ]),
      paint,
    )
    ..drawPath(polygon(const [(14, -30), (9, -37), (8, -36), (11, -29)]), paint);
  for (final leg in const [-11.0, -7.0, 7.0, 11.0]) {
    canvas.drawRect(Rect.fromLTRB(leg - 1.4, -11, leg + 1.4, 0), paint);
  }
  canvas.restore();
}

/// Light on the water, the flat rocks with their goats, and the stony beach.
void _shore(Canvas canvas, Random random) {
  // Reflections: the dark pier, the vault, the pale stone between.
  canvas.drawRect(const Rect.fromLTRB(300, 640, 462, 820), fillOf(0x3C7F74));
  canvas.drawPath(
    polygon(const [
      (640, 616), (1290, 616), (1400, 650), (1180, 672), (930, 664), (720, 640), //
    ]),
    fillOf(0x277C74),
  );
  canvas.drawPath(
    polygon(const [(470, 612), (640, 612), (740, 628), (600, 640), (470, 634)]),
    fillOf(0x8FCBB8),
  );
  for (var i = 0; i < 90; i++) {
    final y = 590 + random.nextDouble() * 200;
    final x = 470 + random.nextDouble() * 1100;
    final w = 24 + random.nextDouble() * 50 + (y - 590) * .3;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + w, y),
      lineOf(const [0x7FD0C2, 0x22877F, 0x54B8AC][i % 3], 1.8 + (y - 590) * .008)
        ..strokeCap = StrokeCap.round,
    );
  }
  // A raft of reeds, as in the photograph.
  canvas.drawPath(
    polygon(const [
      (622, 662),
      (650, 658),
      (690, 662),
      (706, 654),
      (724, 662),
      (772, 666),
      (776, 674), //
      (700, 673), (630, 668),
    ]),
    fillOf(0x5E5A3C),
  );
  canvas.drawLine(const Offset(628, 660), const Offset(770, 667), lineOf(0xA59C68, 2));

  canvas.drawPath(
    polygon(const [
      (-700, 610),
      (-130, 622),
      (60, 620),
      (170, 622),
      (262, 620),
      (340, 628),
      (440, 640), //
      (470, 652), (430, 664), (270, 676), (0, 690), (-700, 760),
    ]),
    fillOf(0x8E8674),
  );
  for (final slab in const [
    [(60.0, 634.0), (110.0, 624.0), (150.0, 640.0), (96.0, 650.0)],
    [(150.0, 652.0), (196.0, 636.0), (236.0, 646.0), (206.0, 660.0)],
    [(226.0, 634.0), (280.0, 630.0), (308.0, 640.0), (262.0, 656.0)],
    [(306.0, 650.0), (340.0, 636.0), (356.0, 648.0), (330.0, 660.0)],
    [(352.0, 648.0), (372.0, 636.0), (412.0, 644.0), (396.0, 660.0), (360.0, 662.0)],
    [(410.0, 652.0), (436.0, 644.0), (464.0, 652.0), (432.0, 662.0)],
    [(-60.0, 640.0), (-10.0, 630.0), (40.0, 642.0), (0.0, 654.0)],
    [(-200.0, 650.0), (-130.0, 634.0), (-80.0, 646.0), (-130.0, 662.0)],
  ]) {
    canvas.drawPath(polygon(slab), fillOf(0xB8AF9B));
  }
  for (final (x, y, s, left) in const [
    (178.0, 618.0, .8, false), (196.0, 622.0, .8, true), (214.0, 620.0, .85, false), //
    (238.0, 618.0, .75, true), (262.0, 638.0, 1.0, true), (324.0, 652.0, 1.0, true),
    (18.0, 640.0, .9, false), (100.0, 634.0, .8, true),
  ]) {
    _goat(canvas, x, y, s, 0x1E1A17, left: left);
  }

  // The beach comes down across the whole foreground.
  Path beach(double drop) => Path()
    ..moveTo(-700, 636 + drop)
    ..lineTo(0, 644 + drop)
    ..cubicTo(70, 652 + drop, 150, 668 + drop, 208, 676 + drop)
    ..cubicTo(236, 706 + drop, 300, 716 + drop, 420, 724 + drop)
    ..cubicTo(600, 738 + drop, 760, 752 + drop, 930, 768 + drop)
    ..cubicTo(1120, 780 + drop, 1300, 776 + drop, 1700, 790 + drop)
    ..lineTo(1700, 1900)
    ..lineTo(-700, 1900)
    ..close();
  canvas.drawPath(beach(-7), fillOf(0x9BD6C6));
  canvas.drawPath(beach(0), fillOf(0xB99A6F));
  canvas.drawPath(beach(18), fillOf(0xCDB083));
  canvas.drawPath(beach(104), fillOf(0xBF9F70));
  canvas.drawPath(beach(190), fillOf(0xA98757));
  for (var i = 0; i < 420; i++) {
    final x = -430 + random.nextDouble() * 1980;
    final shore = x < 208 ? 672.0 : 700 + (x - 208) * .1;
    final deep = random.nextDouble();
    final y = shore + 20 + deep * 290;
    final r = 2.5 + deep * 8 * (.5 + random.nextDouble());
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: r * 2.4, height: r * 1.5),
      fillOf(const [0x8E7450, 0xE6D0A6, 0xA38A64, 0xD9BE92, 0x7F6A4C][i % 5]),
    );
  }
  // Boys fishing where the shore turns, and the goatherd.
  for (final (x, y, h, c, dress) in const [
    (640.0, 792.0, 84.0, 0x4A2C1E, false), (690.0, 800.0, 70.0, 0x7A3B22, false), //
    (120.0, 760.0, 88.0, 0x3B2A20, false),
  ]) {
    canvas.drawOval(
      Rect.fromLTWH(x - 8, y - 4, h * .9, 9),
      Paint()..color = const Color(0x33402A14),
    );
    drawPerson(canvas, x, y, h, c, dress: dress);
  }
  canvas.drawLine(const Offset(696, 752), const Offset(812, 706), lineOf(0x4A2C1E, 2.4));
  canvas.drawLine(const Offset(812, 706), const Offset(818, 740), lineOf(0xE6D0A6, 1));
  canvas.drawLine(const Offset(140, 762), const Offset(134, 676), lineOf(0x5B3C22, 3.6));
  _goat(canvas, 208, 772, 1.7, 0x2A221C, left: true);
  _goat(canvas, 276, 786, 1.9, 0x1E1A17);
  _goat(canvas, 330, 764, 1.5, 0x4A3323, left: true);
  // Tamarisk and grass on the near bank.
  for (final (x, y, n) in const [
    (30.0, 960.0, 26), (930.0, 960.0, 26), (-190.0, 930.0, 20), (1180.0, 940.0, 20), //
    (520.0, 985.0, 18),
  ]) {
    for (var i = 0; i < n; i++) {
      final lean = (i - n / 2) / n;
      final h = 60 + random.nextDouble() * 90;
      canvas.drawPath(
        Path()
          ..moveTo(x + lean * 60 - 4, y)
          ..quadraticBezierTo(x + lean * 90, y - h * .6, x + lean * 230, y - h)
          ..quadraticBezierTo(x + lean * 100, y - h * .5, x + lean * 60 + 5, y)
          ..close(),
        fillOf(const [0x66733A, 0x83904A, 0x4F5C2E][i % 3]),
      );
    }
  }
}

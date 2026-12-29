import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Amed: the black basalt walls and the round Goat Tower on its rock, before a storm,
/// with the Hevsel gardens and the Tigris below.
void amed(Canvas canvas) {
  drawSky(canvas, 0x2A2F3D, 0x515A68, 0xE9BE5B);
  // Storm clouds, and rain that falls far out over the plain.
  drawCloud(canvas, 260, -1010, 300, const Color(0x24FFFFFF));
  drawCloud(canvas, -340, -900, 260, const Color(0x14FFFFFF));
  drawCloud(canvas, -430, -470, 300, const Color(0x40212634));
  drawCloud(canvas, 330, -350, 380, const Color(0xFF454C5B));
  drawCloud(canvas, 520, -330, 330, const Color(0xFF383E4C));
  drawCloud(canvas, 210, -338, 200, const Color(0xFF596171));
  final rain = Random(5);
  for (var i = 0; i < 30; i++) {
    final x = 262 + rain.nextDouble() * 420;
    final from = -334 + rain.nextDouble() * 60;
    canvas.drawLine(
      Offset(x, from),
      Offset(x - (-150 - from) * .2, -150 - rain.nextDouble() * 46),
      Paint()
        ..color = const Color(0x5C454C5B)
        ..strokeWidth = 1.5 + rain.nextInt(3) * 1.6,
    );
  }
  // Swifts that nest in the walls.
  drawBirds(canvas, const Color(0xFF1E2029), const [
    (232, -262, 30),
    (268, -284, 24),
    (300, -250, 26),
    (196, -300, 20),
    (-330, -402, 26), //
    (-296, -420, 20), (290, -1040, 38), (250, -1060, 28),
  ]);
  final random = Random(349);

  // Measured on the photograph, whose pixels are the units from here on: the tower's top
  // is at 79 and its foot at 590; the round part runs from the seam at 405 to 695.
  canvas
    ..save()
    ..scale(.75)
    ..translate(-470, -590);
  _valley(canvas, random);
  _walls(canvas, random);
  _rock(canvas, random);
  canvas.restore();
}

/// The far bank with its bare gullies, the river, and the poplars and plots of Hevsel.
void _valley(Canvas canvas, Random random) {
  canvas.drawRect(const Rect.fromLTRB(-560, 408, 1500, 1800), fillOf(0x8F9A4A));
  canvas.drawRect(const Rect.fromLTRB(-560, 408, 1500, 412), fillOf(0xD8C98A));
  canvas.drawPath(
    polygon(const [
      (680, 434),
      (760, 428),
      (860, 431),
      (960, 425),
      (1120, 430),
      (1300, 424),
      (1500, 430), //
      (1500, 500), (680, 500),
    ]),
    fillOf(0xC29A58),
  );
  for (var i = 0; i < 24; i++) {
    final x = 690 + i * 34.0 + random.nextDouble() * 12;
    final y = 434 + random.nextDouble() * 26;
    canvas.drawPath(
      polygon([
        (x, y), (x + 14, y + 4), (x + 30, y + 26), (x + 8, y + 18), (x - 14, y + 28), //
      ]),
      fillOf(i.isEven ? 0x9C7440 : 0xDDBA76),
    );
  }
  for (var i = 0; i < 130; i++) {
    final at = Offset(690 + random.nextDouble() * 800, 436 + random.nextDouble() * 54);
    canvas.drawOval(Rect.fromCenter(center: at, width: 8, height: 5), fillOf(0x55692F));
  }
  // The Tigris.
  canvas.drawPath(
    polygon(const [
      (680, 497),
      (900, 494),
      (1100, 499),
      (1500, 492),
      (1500, 512),
      (1080, 517),
      (680, 511), //
    ]),
    fillOf(0xD9D9C4),
  );
  canvas.drawPath(
    polygon(const [
      (680, 500),
      (900, 498),
      (1100, 503),
      (1500, 497),
      (1500, 507),
      (1080, 512),
      (680, 507), //
    ]),
    fillOf(0x6E94A0),
  );
  // Rows of poplars, thicker and taller as they come near.
  for (var row = 0; row < 13; row++) {
    final y = 524.0 + row * 17 + row * row * 1.7;
    final h = 15.0 + row * 4.2;
    final tone = const [0x3E6B35, 0x4F8040, 0x2F5A31][row % 3];
    canvas.drawRect(Rect.fromLTRB(680, y - h * .3, 1500, y + 40), fillOf(tone));
    if (row % 3 == 1) {
      // An open plot, striped with vegetables.
      final x = 820.0 + random.nextInt(220);
      final plot = polygon([
        (x, y - 4), (x + 250, y - 6), (x + 280, y + 22), (x - 30, y + 24), //
      ]);
      canvas.drawPath(plot, fillOf(0xA9BC52));
      for (var i = 0; i < 5; i++) {
        final d = y + i * 5.0;
        canvas.drawLine(Offset(x - 20, d), Offset(x + 260, d - 2), lineOf(0x7E9A3E, 2));
      }
    }
    for (var x = 684.0 + random.nextInt(9); x < 1500; x += h * .36) {
      if (random.nextInt(9) == 0) x += h * 1.3;
      final tall = h * (.8 + random.nextDouble() * .5);
      canvas.drawOval(
        Rect.fromLTWH(x - h * .2, y - tall, h * .42, tall * 1.15),
        fillOf(random.nextInt(4) == 0 ? 0x6D9A47 : tone),
      );
    }
  }
}

/// Curtain wall and tower, with every battlement and arrow slit where it stands.
void _walls(Canvas canvas, Random random) {
  const stone = 0x45434A, low = 0x5A5049;
  final low1 = <(double, double)>[(-560, 171)];
  // The lower wall's battlements stand every 46.5 units.
  for (var x = 23.0 - 46.5 * 12; x < 200; x += 46.5) {
    low1.addAll([(x, 171), (x, 142), (x + 26.5, 142), (x + 26.5, 171)]);
  }
  final wall = polygon([
    ...low1, (209, 171), (209, 79), (234, 79), (234, 109), (253, 109), (253, 79), //
    (280, 79), (280, 109), (296, 109), (296, 80), (322, 80), (322, 109), (341, 109),
    (341, 81), (368, 81), (368, 109), (386, 110), (386, 81), (405, 81), (405, 112),
    (405, 600), (-560, 600),
  ]);
  canvas.drawPath(wall, fillOf(stone));
  final tower = polygon(const [
    (404, 112), (418, 110), (418, 81), (448, 81), (448, 111), (466, 110), (466, 79), //
    (492, 79), (492, 109), (513, 109), (513, 78), (542, 78), (542, 109), (558, 109),
    (558, 79), (590, 80), (590, 110), (598, 110), (598, 82), (630, 84), (631, 85),
    (661, 88),
    (661, 90),
    (663, 89),
    (684, 92),
    (684, 94),
    (695, 95),
    (695, 590),
    (404, 600),
  ]);
  canvas.drawPath(tower, fillOf(0x4A484E));

  // Courses of small squared stone above, larger and browner blocks below 300.
  void stones(Path clip, double from, double to, double Function(double) place) {
    canvas.save();
    canvas.clipPath(clip);
    canvas.drawRect(Rect.fromLTRB(-560, 372, 700, 600), fillOf(low));
    final joints = Path();
    var y = 84.0;
    while (y < 600) {
      final big = y > 300;
      final h = big ? 13.0 + random.nextInt(4) : 9.5;
      final blend = ((y - 290) / 90).clamp(0.0, 1.0);
      joints
        ..moveTo(place(from), y)
        ..lineTo(place(to), y);
      for (var u = from + random.nextDouble() * 12; u < to;) {
        final w = (big ? 15.0 : 13.0) + random.nextDouble() * 11;
        final a = place(u), b = place(min(u + w, to));
        final pick = random.nextInt(9);
        final brown = random.nextDouble() < blend;
        if (pick < 3 || (brown && y < 372)) {
          canvas.drawRect(
            Rect.fromLTRB(a, y, b, y + h),
            fillOf(
              brown
                  ? const [0x6E6153, 0x4C443F, 0x645749][pick % 3]
                  : const [0x514F56, 0x3A383F, 0x5A575B][pick % 3],
            ),
          );
        }
        joints
          ..moveTo(a, y)
          ..lineTo(a, y + h);
        u += w;
      }
      y += h;
    }
    canvas.drawPath(joints, lineOf(0x2B292F, 1.3));
    canvas.restore();
  }

  stones(wall, -560, 405, (x) => x);
  // Round the tower the stones crowd together towards its edge.
  stones(tower, 0, 440, (u) => 404 + 291 * sin(u / 440 * pi / 2));

  // The tower turns away from the light, its far edge catching a little of it.
  final shade = Paint()..color = const Color(0x38101018);
  canvas.save();
  canvas.clipPath(tower);
  canvas.drawRect(const Rect.fromLTRB(596, 70, 700, 600), shade);
  canvas.drawRect(const Rect.fromLTRB(642, 70, 700, 600), shade);
  canvas.drawRect(
    const Rect.fromLTRB(684, 70, 700, 600),
    Paint()..color = const Color(0x8CC79B4E),
  );
  canvas.restore();
  canvas.drawRect(const Rect.fromLTRB(403, 111, 407, 598), fillOf(0x28262C));
  // Light along the top of each battlement.
  for (final (x0, x1, y) in const [
    (209.0, 234.0, 79.0),
    (253.0, 280.0, 79.0),
    (296.0, 322.0, 80.0),
    (341.0, 368.0, 81.0), //
    (386.0, 405.0, 81.0),
    (418.0, 448.0, 81.0),
    (466.0, 492.0, 79.0),
    (513.0, 542.0, 78.0),
    (558.0, 590.0, 79.0),
    (598.0, 630.0, 82.0),
    (632.0, 661.0, 86.0),
    (663.0, 684.0, 90.0),
  ]) {
    canvas.drawRect(Rect.fromLTRB(x0, y, x1, y + 3), fillOf(0x7C746B));
  }
  for (var x = 23.0 - 46.5 * 12; x < 200; x += 46.5) {
    canvas.drawRect(Rect.fromLTWH(x, 142, 26.5, 3), fillOf(0x7C746B));
  }
  canvas.drawRect(const Rect.fromLTRB(209, 109, 213, 171), fillOf(0x5F5B5C));
  // Arrow slits.
  for (final (x, y, w, h) in const [
    (18.0, 281.0, 6.0, 15.0), (232.0, 285.0, 6.0, 27.0), (74.0, 445.0, 5.0, 27.0), //
    (641.0, 312.0, 4.5, 28.0), (606.0, 468.0, 5.5, 30.0), (-150.0, 283.0, 6.0, 20.0),
    (-230.0, 446.0, 5.0, 27.0), (-330.0, 284.0, 6.0, 20.0),
  ]) {
    canvas.drawRect(Rect.fromLTWH(x - 2, y - 2, w + 4, h + 3), fillOf(0x6A615A));
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), fillOf(0x121116));
  }
  // The lamps that stand on the walls.
  for (final (x, y) in const [(82.0, 142.0), (431.0, 81.0), (683.0, 92.0)]) {
    canvas.drawLine(Offset(x, y), Offset(x, y - 12), lineOf(0x1E2029, 1.6));
    canvas.drawPath(
      polygon([(x - 3.5, y - 12), (x, y - 17), (x + 3.5, y - 12), (x, y - 7)]),
      fillOf(0x1E2029),
    );
  }
}

/// The rock the walls stand on, its thistles and figs, and a path where people walk.
void _rock(Canvas canvas, Random random) {
  final rim = Path()
    ..moveTo(-560, 580)
    ..lineTo(280, 596)
    ..cubicTo(330, 590, 420, 592, 530, 590)
    ..cubicTo(620, 584, 700, 574, 766, 575)
    ..cubicTo(806, 578, 826, 592, 838, 606)
    ..lineTo(862, 634)
    ..lineTo(872, 676)
    ..lineTo(900, 700)
    ..lineTo(908, 760)
    ..lineTo(950, 790)
    ..lineTo(972, 850)
    ..lineTo(1040, 900)
    ..lineTo(1500, 940)
    ..lineTo(1500, 1900)
    ..lineTo(-560, 1900)
    ..close();
  canvas.drawPath(rim, fillOf(0x4A4038));
  canvas.save();
  canvas.clipPath(rim);
  // Columns of dark rock, broken at the edge.
  for (var i = 0; i < 40; i++) {
    final x = 560 + i * 13.0;
    final y = 600 + max(0, x - 800) * .95 + random.nextInt(18);
    canvas.drawPath(
      polygon([
        (x, y), (x + 9, y + 5), (x + 12, y + 70), (x + 4, y + 110), (x - 3, y + 66), //
      ]),
      fillOf(const [0x352D29, 0x64574A, 0x2B2522][i % 3]),
    );
  }
  // Dry grass on top, with the trodden path across it.
  canvas.drawPath(
    Path()
      ..moveTo(-560, 570)
      ..lineTo(700, 570)
      ..lineTo(790, 572)
      ..cubicTo(800, 610, 700, 626, 640, 640)
      ..cubicTo(620, 700, 700, 740, 760, 790)
      ..cubicTo(830, 850, 900, 880, 1500, 960)
      ..lineTo(1500, 1900)
      ..lineTo(-560, 1900)
      ..close(),
    fillOf(0xA9843F),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-560, 612)
      ..cubicTo(0, 618, 300, 600, 520, 594)
      ..lineTo(760, 580)
      ..cubicTo(740, 606, 560, 612, 440, 632)
      ..cubicTo(300, 660, 420, 720, 470, 770)
      ..cubicTo(520, 830, 480, 900, 420, 1100)
      ..lineTo(180, 1100)
      ..cubicTo(330, 900, 350, 830, 290, 770)
      ..cubicTo(230, 710, 180, 650, -560, 660)
      ..close(),
    fillOf(0xD0B27A),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-560, 800)
      ..cubicTo(-200, 770, 60, 800, 220, 880)
      ..cubicTo(280, 920, 260, 980, 200, 1100)
      ..lineTo(-560, 1100)
      ..close(),
    fillOf(0x8D6C34),
  );
  canvas.drawPath(
    Path()
      ..moveTo(560, 1100)
      ..cubicTo(560, 960, 620, 880, 760, 860)
      ..cubicTo(980, 880, 1100, 930, 1500, 990)
      ..lineTo(1500, 1100)
      ..close(),
    fillOf(0x8D6C34),
  );
  for (var i = 0; i < 260; i++) {
    final x = -540 + random.nextDouble() * 2000, y = 660 + random.nextDouble() * 320;
    if (x > 230 && x < 540) continue;
    if (x > 640 && y < 800 + (x - 640) * .3) continue;
    final h = 10 + (y - 640) * .07;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + h * .35, y - h),
      lineOf(const [0xD9B65C, 0x7A5C2B, 0xC79C48][i % 3], 2.2),
    );
  }
  canvas.restore();
  // Loose basalt.
  for (final (x, y, r) in const [
    (170.0, 690.0, 20.0),
    (206.0, 700.0, 12.0),
    (600.0, 740.0, 24.0),
    (640.0, 760.0, 14.0), //
    (-60.0, 760.0, 26.0), (560.0, 860.0, 30.0), (90.0, 850.0, 24.0), (780.0, 910.0, 34.0),
    (-160.0, 880.0, 32.0), (960.0, 950.0, 30.0),
  ]) {
    canvas.drawPath(
      polygon([
        (x - r, y),
        (x - r * .8, y - r * .6),
        (x - r * .1, y - r),
        (x + r * .7, y - r * .6), //
        (x + r, y),
      ]),
      fillOf(0x3A3638),
    );
    canvas.drawPath(
      polygon([
        (x - r * .8, y - r * .6), (x - r * .1, y - r), (x + r * .7, y - r * .6), //
        (x, y - r * .4),
      ]),
      fillOf(0x6C6462),
    );
  }
  // The bushes that grow against the wall: dry ones to the left, a green one, and the
  // young tree in front of the tower.
  void bush(double x, double y, double w, double h, List<int> tones, int count) {
    for (var i = 0; i < count; i++) {
      final a = random.nextDouble() * pi, d = sqrt(random.nextDouble());
      final r = w * (.07 + random.nextDouble() * .07);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + cos(a) * d * w * .5, y - sin(a) * d * h),
          width: r * 2.2,
          height: r * 1.6,
        ),
        fillOf(tones[i % tones.length]),
      );
    }
  }

  const green = [0x4C6A2C, 0x6F8E37, 0x36501F], dry = [0x8D6F47, 0xB08E5C, 0x6E5637];
  bush(-440, 612, 190, 60, green, 46);
  bush(-280, 610, 160, 46, dry, 40);
  bush(-90, 612, 170, 54, green, 44);
  bush(40, 608, 150, 50, dry, 44);
  bush(136, 606, 150, 56, dry, 44);
  bush(120, 640, 110, 46, green, 40);
  bush(240, 640, 96, 84, green, 48);
  canvas.drawLine(const Offset(640, 640), const Offset(652, 560), lineOf(0x4A3A28, 3));
  canvas.drawLine(const Offset(640, 640), const Offset(622, 570), lineOf(0x4A3A28, 2.4));
  bush(646, 632, 130, 96, const [0x7E9A45, 0x5C7A30, 0x97AE58], 60);

  // Walkers on the path; one leads a donkey laden with melons from the gardens.
  for (final (x, y, h, c, dress) in const [
    (350.0, 700.0, 66.0, 0x1F1C22, false), (380.0, 704.0, 60.0, 0x7A2E24, true), //
    (520.0, 612.0, 34.0, 0x1F1C22, false), (536.0, 612.0, 31.0, 0x5B3422, true),
  ]) {
    drawPerson(canvas, x, y, h, c, dress: dress);
  }
  _donkey(canvas, 392, 832, 1.25);
  drawPerson(canvas, 318, 838, 100, 0x2B2430);
  canvas.drawLine(const Offset(330, 780), const Offset(352, 778), lineOf(0x2B2430, 3));

  bush(-300, 1010, 420, 150, green, 90);
  bush(-20, 1010, 260, 90, const [0x36501F, 0x4C6A2C, 0x24391A], 70);
  bush(860, 1010, 380, 90, const [0x36501F, 0x4C6A2C, 0x24391A], 80);
  bush(1200, 1010, 360, 120, green, 70);
  // Hollyhocks, that flower all along the walls.
  for (final (x, y, h) in const [
    (60.0, 970.0, 150.0),
    (96.0, 976.0, 118.0),
    (22.0, 968.0, 104.0),
    (730.0, 976.0, 120.0), //
    (768.0, 970.0, 160.0), (808.0, 974.0, 126.0), (-180.0, 940.0, 130.0),
    (1030.0, 960.0, 130.0),
  ]) {
    canvas.drawLine(Offset(x, y), Offset(x + 5, y - h), lineOf(0x5C7A30, 4));
    for (var i = 0; i < 9; i++) {
      final r = 11.0 - i * .8;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + (i.isEven ? -7 : 9), y - h * (.3 + i * .08)),
          width: r * 2,
          height: r * 1.8,
        ),
        fillOf(i % 3 == 0 ? 0xE46A7E : 0xC23B5C),
      );
    }
  }
}

/// A donkey with a load of melons, [s] times its first size.
void _donkey(Canvas canvas, double x, double y, double s) {
  canvas
    ..save()
    ..translate(x, y)
    ..scale(s);
  final coat = fillOf(0x6B625C);
  for (final leg in const [-24.0, -18.0, 18.0, 24.0]) {
    canvas.drawRect(Rect.fromLTRB(leg - 2.4, -26, leg + 2.4, 0), coat);
  }
  canvas
    ..drawPath(
      polygon(const [
        (-30, -40),
        (-24, -48),
        (24, -48),
        (30, -40),
        (27, -24),
        (-24, -24),
        (-28, -30), //
      ]),
      coat,
    )
    ..drawPath(
      polygon(const [
        (-20, -44),
        (-32, -62),
        (-46, -52),
        (-48, -46),
        (-40, -44),
        (-33, -50),
        (-25, -30), //
      ]),
      coat,
    )
    ..drawPath(polygon(const [(-32, -60), (-33, -76), (-27, -63)]), coat)
    ..drawPath(polygon(const [(-36, -59), (-40, -74), (-32, -62)]), fillOf(0x564E49))
    ..drawLine(const Offset(30, -40), const Offset(34, -22), lineOf(0x564E49, 2.6))
    ..drawPath(
      polygon(const [(-16, -50), (18, -50), (22, -30), (-20, -30)]),
      fillOf(0x9A6A33),
    );
  for (final (mx, my) in const [(-8.0, -51.0), (4.0, -53.0), (13.0, -49.0)]) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(mx, my), width: 15, height: 11),
      fillOf(0x2F6B34),
    );
    canvas.drawLine(
      Offset(mx - 5, my - 1),
      Offset(mx + 5, my - 1),
      lineOf(0x7DB04C, 1.6),
    );
  }
  canvas.restore();
}

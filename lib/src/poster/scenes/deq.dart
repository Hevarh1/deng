import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

/// Deq, the old tattoo: its dots, combs, chevrons, stars and branches on clay.
void deq(Canvas canvas) {
  canvas.drawRect(
    const Rect.fromLTRB(sceneLeft, -2400, sceneRight, sceneBelow),
    fillOf(0xA9552F),
  );
  final random = Random(41);
  _clay(canvas, random);
  final ink = _Ink();

  // A few dots high up, as on a forehead, well clear of the words.
  for (final (x, y) in const [(-26.0, -1040.0), (26.0, -1040.0), (0.0, -1016.0)]) {
    ink.dot(x, y, 5);
  }
  for (final side in const [-1.0, 1.0]) {
    for (var i = 0; i < 9; i++) {
      ink.chevron(side * 560, -1010 + i * 62, 24, 20);
    }
    for (var i = 0; i < 24; i++) {
      ink
        ..dot(side * 518, -1030 + i * 26, 3.6)
        ..dot(side * 602, -1030 + i * 26, 3.6);
    }
  }

  // The band at the wrist: dots, a zigzag with a dot in every bend, and combs.
  for (var i = -29; i <= 29; i++) {
    ink.dot(i * 26.0, -404, 4.2);
  }
  ink.line([for (var i = -30; i <= 30; i++) Offset(i * 26.0, i.isEven ? -384 : -350)]);
  for (var i = -30; i <= 30; i++) {
    ink.dot(i * 26.0, i.isEven ? -355 : -379, 3.4);
  }
  ink.line([const Offset(-780, -326), const Offset(780, -326)]);
  for (var i = -43; i <= 43; i++) {
    ink.line([Offset(i * 18.0, -326), Offset(i * 18.0, i % 3 == 0 ? -296 : -306)]);
  }

  // The great triangle, toothed inside, that points down the hand.
  ink
    ..line(const [
      Offset(-250, -272),
      Offset(250, -272),
      Offset(0, 74),
      Offset(-250, -272),
    ])
    ..line(const [
      Offset(-190, -240),
      Offset(190, -240),
      Offset(0, 22),
      Offset(-190, -240),
    ]);
  for (var i = 1; i < 15; i++) {
    final t = i / 15;
    for (final side in const [-1.0, 1.0]) {
      final at = Offset(side * 190 * (1 - t), -240 + 262 * t);
      ink.line([at, at + Offset(-side * 15, -11)]);
    }
  }
  for (var i = -10; i <= 10; i++) {
    ink.dot(i * 21.0, -256, 3.4);
  }
  ink
    ..star(const Offset(0, -168), 44)
    ..dot(-92, -204, 6)
    ..dot(92, -204, 6)
    ..dot(-62, -196, 4)
    ..dot(62, -196, 4)
    ..dot(0, -98, 7)
    ..dot(0, -76, 5.4)
    ..dot(0, -58, 4)
    ..dot(0, -44, 3);

  for (final side in const [-1.0, 1.0]) {
    // Branches that climb beside it.
    ink.branch(Offset(side * 196, 62), Offset(side * 312, -262), 9, side);
    // Combs, moons and stars further out.
    ink
      ..comb(Offset(side * 420, -236), 104)
      ..star(Offset(side * 424, -126), 40)
      ..moon(Offset(side * 330, 34), 34)
      ..comb(Offset(side * 550, 14), 104)
      ..star(Offset(side * 566, -96), 36)
      ..diamonds(Offset(side * 566, -232), 2)
      ..diamonds(Offset(side * 440, 30), 3)
      ..star(Offset(side * 170, -84), 25)
      ..comb(Offset(side * 338, -96), 68)
      ..dot(side * 146, -34, 4)
      ..dot(side * 168, -34, 4)
      ..dot(side * 190, -34, 4)
      ..dot(side * 226, 96, 4)
      ..dot(side * 244, 110, 4)
      ..dot(side * 262, 96, 4);
    for (var i = 0; i < 6; i++) {
      ink.dot(side * (296 + i * 15), 84, 3.6);
    }
    for (var i = 0; i < 5; i++) {
      ink.dot(side * (386 + i * 19), -52, 4.4);
    }
    for (var i = 0; i < 4; i++) {
      ink.chevron(side * 118, 24 + i * 24, 26 - i * 4.0, 17);
    }
  }
  ink
    ..dot(0, 98, 6)
    ..dot(-16, 116, 4)
    ..dot(16, 116, 4);

  // Bars of chevrons where the fingers begin, and rings of dots below.
  ink
    ..line([const Offset(-780, 146), const Offset(780, 146)])
    ..line([const Offset(-780, 158), const Offset(780, 158)]);
  for (var i = -8; i <= 8; i++) {
    final x = i * 94.0;
    if (i.isEven) {
      for (var k = 0; k < 4; k++) {
        ink.chevron(x, 200 + k * 24, 26, 18);
      }
    } else {
      ink.diamonds(Offset(x, 208), 2);
      ink.dot(x, 254, 5);
      ink.dot(x, 274, 4);
    }
  }
  ink.draw(canvas);
}

/// Gathers the strokes so that the blur of old ink can go under all of them.
class _Ink {
  final _lines = Path();
  final _dots = <(Offset, double)>[];
  final _random = Random(8);

  void dot(double x, double y, double r) {
    // Pricked by hand: never quite in line.
    final shift = Offset(_random.nextDouble() - .5, _random.nextDouble() - .5) * 2.6;
    _dots.add((Offset(x, y) + shift, r * (.88 + _random.nextDouble() * .3)));
  }

  void line(List<Offset> points) {
    for (final (i, point) in points.indexed) {
      final p =
          point + Offset(_random.nextDouble() - .5, _random.nextDouble() - .5) * 2.4;
      i == 0 ? _lines.moveTo(p.dx, p.dy) : _lines.lineTo(p.dx, p.dy);
    }
  }

  void chevron(double x, double y, double half, double h) =>
      line([Offset(x - half, y - h), Offset(x, y), Offset(x + half, y - h)]);

  /// Eight rays, all of one length, each ending in a dot.
  void star(Offset at, double r) {
    for (var i = 0; i < 8; i++) {
      final a = pi / 8 + i * pi / 4;
      final way = Offset(cos(a), sin(a));
      line([at + way * (r * .3), at + way * (r * .82)]);
      dot(at.dx + way.dx * r * 1.06, at.dy + way.dy * r * 1.06, r * .095);
    }
    dot(at.dx, at.dy, r * .12);
  }

  void comb(Offset at, double w) {
    line([at - Offset(w / 2, 0), at + Offset(w / 2, 0)]);
    line([at + Offset(-w / 2, -9), at + Offset(w / 2, -9)]);
    for (var i = 0; i <= 8; i++) {
      final x = at.dx - w / 2 + w * i / 8;
      line([Offset(x, at.dy), Offset(x, at.dy + 34)]);
    }
  }

  void moon(Offset at, double r) {
    _lines.addArc(Rect.fromCircle(center: at, radius: r), pi, pi);
    line([at - Offset(r, 0), at + Offset(r, 0)]);
    for (var i = -2; i <= 2; i++) {
      dot(at.dx + i * 13, at.dy + 13, 3.4);
    }
    dot(at.dx, at.dy - r * .42, 4.6);
  }

  void branch(Offset from, Offset to, int pairs, double side) {
    line([from, to]);
    final way = (to - from) / (to - from).distance;
    final across = Offset(-way.dy, way.dx);
    for (var i = 1; i <= pairs; i++) {
      final at = Offset.lerp(from, to, i / (pairs + .4))!;
      for (final s in const [-1.0, 1.0]) {
        line([at, at + way * 17 + across * (s * 23)]);
        if (i.isEven) {
          dot(
            (at + way * 25 + across * (s * 33)).dx,
            (at + way * 25 + across * (s * 33)).dy,
            3.6,
          );
        }
      }
    }
    dot(to.dx + way.dx * 13, to.dy + way.dy * 13, 5);
  }

  void diamonds(Offset at, int count) {
    for (var i = 0; i < count; i++) {
      final c = at + Offset(0, i * 36.0);
      line([
        c + const Offset(0, -18),
        c + const Offset(17, 0),
        c + const Offset(0, 18),
        c + const Offset(-17, 0),
        c + const Offset(0, -18),
      ]);
      dot(c.dx, c.dy, 3.8);
    }
  }

  void draw(Canvas canvas) {
    // The ink has spread a little in the skin over the years.
    for (final (color, width, grow) in const [
      (0x8A4A33, 13.0, 4.4),
      (0x5B3F3C, 8.4, 1.9),
      (0x1F3A43, 5.0, 0.0),
    ]) {
      canvas.drawPath(
        _lines,
        lineOf(color, width)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      final paint = fillOf(color);
      for (final (at, r) in _dots) {
        canvas.drawCircle(at, r + grow, paint);
      }
    }
  }
}

/// The ground: broad worn patches and the fine net of lines that skin and dry clay share.
void _clay(Canvas canvas, Random random) {
  for (var i = 0; i < 26; i++) {
    final at = Offset(
      sceneLeft + random.nextDouble() * sceneWidth,
      -1240 + random.nextDouble() * 1540,
    );
    final r = 90 + random.nextDouble() * 150;
    final patch = <(double, double)>[
      for (var k = 0; k < 11; k++)
        (
          at.dx + cos(k * 2 * pi / 11) * r * (.75 + random.nextDouble() * .5) * 1.5,
          at.dy + sin(k * 2 * pi / 11) * r * (.7 + random.nextDouble() * .5) * .7,
        ),
    ];
    canvas.drawPath(polygon(patch), fillOf(i.isEven ? 0xAE5A33 : 0xA4512C));
  }
  // Jittered corners joined to their neighbours make the net.
  const step = 34.0;
  Offset corner(int i, int j) {
    final hash = (i * 73856093) ^ (j * 19349663);
    return Offset(
      sceneLeft + i * step + (hash % 97) / 97 * 24 + (j.isOdd ? 17 : 0),
      -1240 + j * step * .8 + (hash % 89) / 89 * 20,
    );
  }

  final dark = Path(), light = Path();
  for (var j = 0; j < 57; j++) {
    for (var i = -1; i < 46; i++) {
      final a = corner(i, j);
      final path = (i * 7 + j * 3) % 5 == 0 ? light : dark;
      final b = corner(i + 1, j), c = corner(i + (j.isOdd ? 1 : 0), j + 1);
      if ((i * 5 + j * 11) % 7 != 0) {
        path
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy);
      }
      if ((i * 3 + j * 5) % 6 != 0) {
        path
          ..moveTo(a.dx, a.dy)
          ..lineTo(c.dx, c.dy);
      }
    }
  }
  canvas
    ..drawPath(dark, lineOf(0x9C4B28, 1.7))
    ..drawPath(light, lineOf(0xB96640, 1.7));
  for (var i = 0; i < 260; i++) {
    canvas.drawCircle(
      Offset(
        sceneLeft + random.nextDouble() * sceneWidth,
        -1240 + random.nextDouble() * 1540,
      ),
      1.4 + random.nextDouble() * 1.6,
      fillOf(i % 3 == 0 ? 0xC27249 : 0x934525),
    );
  }
}

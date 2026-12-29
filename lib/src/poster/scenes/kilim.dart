import 'dart:math';
import 'dart:ui';

import '../drawing.dart';

const _cell = 6.0;

// Wool: three madders (one dye lot never matches the next), then the rest.
const _wool = [
  0x8C1F26,
  0x94262B,
  0x841A22,
  0x1F2C50,
  0xF1E1C0,
  0xDB9C35,
  0x2F6F74,
  0xC5552E,
  0x36191A, //
];
const _madder = 0, _navy = 3, _ivory = 4, _ochre = 5, _teal = 6, _rust = 7, _brown = 8;

// The right half of a pair of ram's horns on their stem; the left mirrors it.
const _horns = [
  '..####.', //
  '.##..##',
  '##....#',
  '##..#.#',
  '#...###',
  '#......',
  '##.....',
  '###....',
];

/// A kilim from above: a plain madder field over combs, ram's horns, diamonds and stars.
void kilim(Canvas canvas) {
  drawGround(canvas, _wool[_madder], -2400);
  final runs = [for (final _ in _wool) <Offset>[]];
  for (var row = -200; row < 60; row++) {
    var from = -128;
    var wool = _woolAt(from, row);
    for (var column = -127; column <= 128; column++) {
      final next = column == 128 ? -1 : _woolAt(column, row);
      if (next == wool) continue;
      final y = (row + .5) * _cell;
      runs[wool]
        ..add(Offset(from * _cell - .2, y))
        ..add(Offset(column * _cell + .2, y));
      from = column;
      wool = next;
    }
  }
  for (final (i, lines) in runs.indexed) {
    canvas.drawPoints(PointMode.lines, lines, lineOf(_wool[i], _cell + .4));
  }
  _weave(canvas);
}

/// The wefts and the warps under them, and picks where the yarn runs thick.
void _weave(Canvas canvas) {
  final random = Random(3);
  final wefts = <Offset>[], warps = <Offset>[], light = <Offset>[], dark = <Offset>[];
  for (var y = -1200.0; y < 360; y += _cell) {
    wefts.addAll([Offset(sceneLeft, y), Offset(sceneRight, y)]);
  }
  for (var x = sceneLeft; x < sceneRight; x += _cell) {
    warps.addAll([Offset(x, -1200), Offset(x, 360)]);
  }
  for (var i = 0; i < 2600; i++) {
    final x = sceneLeft + random.nextInt(253) * _cell;
    final y = -1200 + (random.nextInt(260) + .5) * _cell;
    (i.isEven ? light : dark).addAll([
      Offset(x, y),
      Offset(x + _cell * (1 + random.nextInt(5)), y),
    ]);
  }
  for (final (points, color, width) in [
    (light, 0x16FFE9C8, _cell),
    (dark, 0x1C1A0508, _cell),
    (wefts, 0x24180408, 1.2),
    (warps, 0x14180408, 1.2),
  ]) {
    canvas.drawPoints(
      PointMode.lines,
      points,
      Paint()
        ..color = Color(color)
        ..strokeWidth = width,
    );
  }
}

/// Bands from the top of the lower part down: where each starts, in rows.
int _woolAt(int column, int row) {
  // Mirrored about the middle, as a weaver counts it.
  final x = column < 0 ? -column - 1 : column;
  if (row < -158) return _border(x, -159 - row);
  if (row < -72) return _field(x, row);
  return _border(x, row + 72);
}

/// The open field: broad streaks of dye, and small signs out by the edges.
int _field(int x, int row) {
  final streak = (row * 7 + (x ~/ 23) * 3) % 19;
  final ground = streak < 4 ? 1 : (streak < 7 ? 2 : 0);
  // Small diamonds kept clear of the words.
  if (x >= 76) {
    final dx = (x - 76) % 20 - 9, dy = (row + 160) % 22 - 11;
    final d = dx.abs() + dy.abs();
    if (d == 5 || d == 6) return _ochre;
    if (d < 5) return max(dx.abs(), dy.abs()) < 2 ? _ivory : _navy;
  }
  return ground;
}

/// The borders, [y] rows in from the field.
int _border(int x, int y) {
  // Comb teeth that bite into the field.
  if (y < 5) return y == 4 ? _ivory : (x % 4 < 2 ? _ivory : _madder);
  if (y < 7) return _brown;
  if (y < 21) return _hornBand(x, y - 7);
  if (y < 23) return _brown;
  if (y < 27) return (x + y) % 8 < 4 ? _ochre : _rust;
  if (y < 29) return _brown;
  if (y < 77) return _medallions(x, y - 29);
  if (y < 79) return _brown;
  if (y < 83) return (x - y) % 8 < 4 ? _ochre : _rust;
  if (y < 85) return _brown;
  if (y < 104) return _stars(x, y - 85);
  if (y < 106) return _brown;
  if (y < 114) return _water(x, y - 106);
  if (y < 116) return _brown;
  return _smallDiamonds(x, y - 116);
}

int _hornBand(int x, int y) {
  // Every other pair hangs upside down.
  final at = (x + 9) ~/ 18, dx = ((x + 9) % 18 - 9).abs();
  final line = at.isEven ? y - 3 : 10 - y;
  if (line >= 0 && line < _horns.length && dx < 7 && _horns[line][dx] == '#') {
    return const [_ivory, _ochre, _ivory, _rust][at % 4];
  }
  return _navy;
}

int _medallions(int x, int y) {
  const reach = 23;
  final cx = (x + 26) % 52 - 26, dy = y - reach;
  final d = cx.abs() + dy.abs();
  final odd = ((x + 26) ~/ 52).isOdd;
  // Stepped outline: two threads across for each one down.
  if (d <= 24) {
    final step = (cx.abs() ~/ 2) * 2 + (dy.abs() ~/ 2) * 2;
    if (step >= 22) return _ivory;
    if (step >= 18) return odd ? _teal : _navy;
    if (step >= 16) return _ochre;
    if (step >= 12) return odd ? _navy : _teal;
    if (step >= 10) return _ivory;
    // Hearts are square, so that nothing reads as a cross.
    final heart = max(cx.abs(), dy.abs());
    if (heart < 2) return _ivory;
    if (heart < 4) return _brown;
    return odd ? _ochre : _rust;
  }
  // Between the great diamonds, ram's horns stand on the band's two edges.
  final gx = (x % 52 - 26).abs();
  final gy = min(y, 46 - y);
  if (gy >= 2 && gy < 2 + _horns.length && gx < 7 && _horns[9 - gy][gx] == '#') {
    return _ivory;
  }
  final e = gx + (dy.abs());
  if (max(gx, dy.abs()) < 2) return _ivory;
  if (e < 5) return _brown;
  if (e < 8) return _ochre;
  if (e < 9) return _brown;
  // A comb along each edge of the diamond.
  if (d > 26 && d < 31 && (cx.abs() - dy.abs()) % 4 == 0) return _ochre;
  return (y * 5 + x ~/ 19) % 13 < 3 ? 2 : _madder;
}

int _stars(int x, int y) {
  const middle = 9;
  final at = (x + 11) ~/ 22;
  final dx = ((x + 11) % 22 - 11).abs(), dy = (y - middle).abs();
  final square = max(dx, dy), diamond = dx + dy;
  if (square <= 5 || diamond <= 8) {
    if (square <= 1) return _ivory;
    if (diamond <= 5) return at % 3 == 1 ? _brown : _ochre;
    return const [_madder, _navy, _teal][at % 3];
  }
  // Dots between, top and bottom.
  final gx = (x % 22 - 11).abs();
  final gy = min(y, 18 - y);
  if (max(gx, (gy - 3).abs()) <= 1) return _rust;
  return _ivory;
}

/// Running water.
int _water(int x, int y) {
  final wave = (x % 16 - 8).abs();
  final d = y - wave * 6 ~/ 8;
  if (d == 0 || d == 1) return _ivory;
  return d < 0 ? _rust : _navy;
}

int _smallDiamonds(int x, int y) {
  final at = (x + 8) ~/ 16;
  final dx = ((x + 8) % 16 - 8).abs(), dy = (y - 7).abs();
  final d = dx + dy;
  if (max(dx, dy) < 2) return _ivory;
  if (d < 5) return at.isEven ? _navy : _teal;
  if (d < 7) return _ochre;
  return y > 15 ? _brown : _madder;
}

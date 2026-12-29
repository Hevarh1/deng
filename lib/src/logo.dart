import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The logo: the word دەنگ written with a wide pen, with a red record button for
/// the dot of its ن. The numbers are those of graphics/logo/icon.svg.
abstract final class Logo {
  static const night = Color(0xFF0B0B0B);
  static const white = Color(0xFFF7F7F5);
  static const red = Color(0xFFFF3B30);

  /// The size of the word, and its middle. All places below are measured from
  /// the start of the line the word stands on.
  static const width = 1040.0, height = 534.6;
  static const middle = Offset(502.3, -223.1);

  /// The record button: a diamond, from its middle to its tip.
  static const dot = Offset(505, -316);
  static const dotTip = 46.0;

  /// The way of the pen, in the order the word is written: for each stroke its
  /// start, and then curves of three points each.
  static const _ways = <List<double>>[
    [890, -235, 960, -185, 1005, -110, 985, -50, 968, 5, 900, 15, 825, -8],
    [
      ...[690, -232, 635, -185, 592, -120, 605, -60, 620, 8, 762, 12, 780, -55],
      ...[792, -115, 745, -190, 690, -232],
    ],
    [505, -190, 530, -90, 530, 0, 460, 0, 410, 0, 385, -20, 362, -60],
    [
      ...[400, -372, 335, -337.3, 270, -302.7, 205, -268, 165, -245, 180, -215],
      ...[225, -185, 310, -128, 400, -70, 365, -22, 335, 12, 160, 14, 95, 2],
      ...[5, -14, 0, -90, 35, -165],
    ],
    [345, -455, 291.7, -426.7, 238.3, -398.3, 185, -370],
  ];

  static final strokes = [for (final way in _ways) PenStroke(way)];

  /// Draws the word with its middle at the origin, [unit] being the size of one
  /// unit of the logo.
  static void paint(
    Canvas canvas,
    double unit, {
    required Color ink,
    required Color dotColor,
    double dotScale = 1,
  }) {
    if (unit <= 0) return;
    canvas
      ..save()
      ..scale(unit)
      ..translate(-middle.dx, -middle.dy);
    for (final stroke in strokes) {
      PenStroke.draw(canvas, stroke.whole, ink);
    }
    paintDot(canvas, dot, dotTip * dotScale, dotColor);
    canvas.restore();
  }

  static void paintDot(Canvas canvas, Offset at, double tip, Color color) {
    if (tip <= 0) return;
    canvas.drawPath(
      Path()..addPolygon([
        at.translate(0, -tip),
        at.translate(tip, 0),
        at.translate(0, tip),
        at.translate(-tip, 0),
      ], true),
      Paint()..color = color,
    );
  }
}

/// One stroke of a wide pen, which is held at the same angle all the way.
class PenStroke {
  PenStroke(List<double> way) {
    var from = Offset(way[0], way[1]);
    points.add(from);
    for (var i = 2; i < way.length; i += 6) {
      final a = Offset(way[i], way[i + 1]), b = Offset(way[i + 2], way[i + 3]);
      final to = Offset(way[i + 4], way[i + 5]);
      for (var step = 1; step <= _steps; step++) {
        final t = step / _steps, u = 1 - t;
        points.add(
          from * (u * u * u) +
              a * (3 * u * u * t) +
              b * (3 * u * t * t) +
              to * (t * t * t),
        );
      }
      from = to;
    }
    for (var i = 1; i < points.length; i++) {
      _reached.add(_reached.last + (points[i] - points[i - 1]).distance);
    }
  }

  static const _steps = 28;

  /// Half the pen's tip, and how round its corners are.
  static final _nib = Offset.fromDirection(-48 * pi / 180, 39);
  static const _round = 13.0;

  final points = <Offset>[];
  final _reached = <double>[0];
  double get length => _reached.last;
  late final Path whole = upTo(length);

  /// Where the pen is after [way].
  Offset at(double way) {
    if (way <= 0) return points.first;
    for (var i = 1; i < points.length; i++) {
      if (_reached[i] < way) continue;
      final share = (way - _reached[i - 1]) / (_reached[i] - _reached[i - 1]);
      return Offset.lerp(points[i - 1], points[i], share)!;
    }
    return points.last;
  }

  /// What has been written after [way].
  Path upTo(double way) {
    final path = Path();
    for (var i = 1; i < points.length && _reached[i - 1] < way; i++) {
      final from = points[i - 1], to = _reached[i] <= way ? points[i] : at(way);
      final step = to - from;
      // All pieces turn the same way round, or they would cut holes in each other.
      final turned = step.dx * _nib.dy - step.dy * _nib.dx < 0;
      final nib = turned ? -_nib : _nib;
      path.addPolygon([from - nib, from + nib, to + nib, to - nib], true);
    }
    return path;
  }

  static void draw(Canvas canvas, Path path, Color ink) {
    final paint = Paint()..color = ink;
    canvas
      ..drawPath(path, paint)
      ..drawPath(
        path,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = _round
          ..strokeJoin = ui.StrokeJoin.round,
      );
  }
}

/// The logo on whatever is behind it. Its dot moves with the voice.
class LogoWord extends StatelessWidget {
  const LogoWord({
    super.key,
    required this.height,
    required this.ink,
    required this.ground,
    this.dot,
    this.repaint,
    this.shown = true,
  });
  final double height;
  final Color ink, ground;

  /// How large the dot is now, as a share of its size at rest. Asked again
  /// whenever [repaint] says so.
  final double Function()? dot;
  final Listenable? repaint;

  /// Whether to draw it, or only to keep its place.
  final bool shown;

  /// Red, unless that would not show on [ground].
  static Color dotOn(Color ground, Color ink) {
    final red = Logo.red;
    final apart =
        (ground.r - red.r).abs() + (ground.g - red.g).abs() + (ground.b - red.b).abs();
    return apart < .7 ? ink : red;
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size(height * Logo.width / Logo.height, height),
      painter: _WordPainter(this),
    ),
  );
}

class _WordPainter extends CustomPainter {
  _WordPainter(this.word) : super(repaint: word.repaint);
  final LogoWord word;

  @override
  void paint(Canvas canvas, Size size) {
    if (!word.shown) return;
    canvas.translate(size.width / 2, size.height / 2);
    Logo.paint(
      canvas,
      size.height / Logo.height,
      ink: word.ink,
      dotColor: LogoWord.dotOn(word.ground, word.ink),
      dotScale: word.dot?.call() ?? 1,
    );
  }

  @override
  bool shouldRepaint(_WordPainter old) =>
      old.word.ink != word.ink ||
      old.word.ground != word.ground ||
      old.word.shown != word.shown ||
      old.word.repaint != word.repaint;
}

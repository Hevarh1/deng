import 'dart:math';

import 'package:flutter/material.dart';

import 'logo.dart';
import 'springs.dart';
import 'tape.dart';

/// The voice of the open note, wherever it is.
class VoicePainter extends CustomPainter {
  VoicePainter(this.draw, Listenable repaint) : super(repaint: repaint);
  final void Function(Canvas canvas) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas);

  @override
  bool shouldRepaint(VoicePainter old) => true;
}

/// Three small diamonds in place of the first words, which move with the voice.
class WaitPainter extends CustomPainter {
  WaitPainter({
    required this.time,
    required this.level,
    required this.alpha,
    required this.color,
    required Listenable repaint,
  }) : super(repaint: repaint);
  final double Function() time, level;
  final double alpha;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 3; i++) {
      final beat = .5 + .5 * sin(time() * 4 - i * .9);
      Logo.paintDot(
        canvas,
        Offset(size.width / 2 + (i - 1) * 20, size.height / 2),
        5 + 1.5 * beat + 3 * level() * beat,
        color.withValues(alpha: alpha * (.45 + .55 * beat)),
      );
    }
  }

  @override
  bool shouldRepaint(WaitPainter old) => true;
}

/// What the record button gives off: a soft ring when it breathes or is touched,
/// and a turning one while the app gets ready.
class HaloPainter extends CustomPainter {
  HaloPainter(this.color, this.strength, {this.busy, required this.share});
  final Color color;
  final double strength, share;
  final double? busy;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero), radius = size.height / 2;
    if (strength > 0) {
      canvas.drawCircle(
        middle,
        radius + 9 * strength,
        Paint()..color = color.withValues(alpha: .2),
      );
    }
    if (busy case final time? when share > .5) {
      canvas.drawArc(
        Rect.fromCircle(center: middle, radius: radius + 5),
        time * 3.4,
        1.5 + .7 * sin(time * 2.6),
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(HaloPainter old) => true;
}

/// A quiet voice across the whole screen, with the logo's dot in its middle.
class WelcomePainter extends CustomPainter {
  WelcomePainter({
    required this.time,
    required this.breath,
    required this.finger,
    required this.here,
    required this.ink,
    required this.dot,
    required Listenable repaint,
  }) : super(repaint: repaint);
  final double Function() time, breath, here;
  final (double, double) Function() finger;
  final Color ink, dot;

  static const pitch = 9.0, thick = 4.0, dotTip = 11.0;

  /// How many bars there are on each side of the dot.
  static int sideOf(double width) => (width / 2 / pitch).floor() - 1;

  /// Half the height of bar [i], counted from the middle, in a wave of [height].
  static double half(int i, int side, double height, [double swell = 1]) {
    final own = quietVoice[(i + side) * 3 % quietVoice.length], away = i.abs() / side;
    return 3 + min(height * .4, 96.0) * own * own * (1 - away * away) * swell;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero), side = sideOf(size.width);
    final now = time();
    final (x, strength) = finger();
    final paint = Paint()
      ..color = ink
      ..strokeWidth = thick
      ..strokeCap = StrokeCap.round;
    for (var i = -side; i <= side; i++) {
      if (i.abs() < 2) continue;
      final away = i.abs() / side;
      final swell = 1 + .3 * breath() * sin(now * 1.7 - i * .33);
      final at = middle.dx + i * pitch;
      final near = exp(-pow((at - x) / 46, 2)) * strength;
      final open = ramp(here(), away * .5, .5 + away * .5);
      final tall = (half(i, side, size.height, swell) + 54 * near) * open;
      canvas.drawLine(Offset(at, middle.dy - tall), Offset(at, middle.dy + tall), paint);
    }
    Logo.paintDot(
      canvas,
      middle,
      dotTip * here().clamp(0, 1) * (1 + .1 * breath() * sin(now * 1.7)),
      dot,
    );
  }

  @override
  bool shouldRepaint(WelcomePainter old) => true;
}

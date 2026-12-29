import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// How a thing moves. Everything in the app that moves is one of these three, so
/// that all of it feels made of the same stuff.
enum Feel {
  /// Large things that come to rest: messages, pages, the button on its way.
  calm(.46, 1),

  /// Small things that answer to a finger, with a trace of give.
  soft(.34, .74),

  /// Things that get out of the way.
  quick(.2, 1);

  /// About how many seconds it takes, and how fully it is damped.
  const Feel(this.time, this.damping);
  final double time, damping;

  double get _pull => pow(2 * pi / time, 2).toDouble();
  double get _drag => 2 * damping * 2 * pi / time;
}

/// One number on a spring. It can be sent somewhere else at any moment, and goes
/// on from the place and the speed it has.
class Spring {
  Spring(this.x, {this.feel = Feel.calm, this.grain = .001}) : to = x;
  double x, to, speed = 0;
  Feel feel;

  /// What is too small to see: a thousandth of a share, or a part of a pixel.
  final double grain;

  bool get rests => x == to && speed == 0;

  /// Between 0 and 1, for colours and such, which cannot swing past their ends.
  double get share => x.clamp(0.0, 1.0);

  void jump(double at) {
    x = to = at;
    speed = 0;
  }

  void _advance(double seconds) {
    if (rests) return;
    final steps = max(1, (seconds * 240).ceil()), step = seconds / steps;
    for (var i = 0; i < steps; i++) {
      speed += (feel._pull * (to - x) - feel._drag * speed) * step;
      x += speed * step;
    }
    if ((x - to).abs() < grain && speed.abs() < grain * 12) jump(to);
  }
}

/// Moves [springs], and rests as soon as they do: then no frames are drawn.
class Motion extends ChangeNotifier {
  Motion(TickerProvider ticking, this.springs, {this.work}) {
    _ticker = ticking.createTicker(_tick);
  }

  final List<Spring> springs;

  /// Anything else that needs time. It says whether it needs more.
  final bool Function(double seconds)? work;

  /// For people who asked for less movement: everything arrives at once.
  bool still = false;

  late final Ticker _ticker;
  var _last = Duration.zero;

  /// Sends [spring] to [to]. Safe to call while building.
  void send(Spring spring, double to, {Feel? feel}) {
    if (feel != null) spring.feel = feel;
    if (spring.to == to) return;
    spring.to = to;
    wake();
  }

  void wake() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    // A late frame slows things down instead of making them skip.
    final seconds = min((elapsed - _last).inMicroseconds / 1e6, .04);
    _last = elapsed;
    var more = work?.call(seconds) ?? false;
    for (final spring in springs) {
      still ? spring.jump(spring.to) : spring._advance(seconds);
      more = more || !spring.rests;
    }
    if (!more) _ticker.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

double mix(double a, double b, double t) => a + (b - a) * t;

/// How far [t] is on its way from [from] to [to], with soft ends.
double ramp(double t, double from, double to) {
  final x = ((t - from) / (to - from)).clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

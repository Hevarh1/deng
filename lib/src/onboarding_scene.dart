import 'dart:math';

import 'package:flutter/widgets.dart';

import 'onboarding_places.dart';
import 'springs.dart';
import 'tape.dart';

/// What can be tried out on the picture, in the order it stands there.
enum Act { share, copy, edit, picture, words }

/// Something that is counted off once in [span] seconds, and then is over.
class Moment {
  Moment(this.span);
  final double span;

  /// Seconds since it began.
  double time = double.infinity;

  bool get on => time < span;
  double get share => on ? time / span : 1;
  void begin() => time = 0;
  void end() => time = double.infinity;
  void _pass(double seconds) => time = on ? time + seconds : double.infinity;
}

/// The introduction in one unbroken shot. Everything in it comes from one number, the
/// place in the shot: 0 when the logo has just landed, 1 to 5 for the steps at rest,
/// and 6 for the home screen. A finger moves that number, a button winds it on.
class OnboardingScene {
  OnboardingScene(TickerProvider ticking) {
    motion = Motion(ticking, [
      ...[shot, turn, breath, pill, ...presses, ...pictures.map((each) => each.open)],
      ...[spotX, spotY, spotTip, leaving],
    ], work: _work);
  }

  /// How many seconds each part of the shot takes when it plays by itself.
  static const pieces = [1.7, 4.7, 4.7, 2.6, 2.5, 1.7];
  static const steps = 5, home = 6;

  /// When somebody speaks in the second step, and when the message is read in the
  /// third, in seconds of their part.
  static const speech = (from: .95, to: 3.65), reading = (from: 1.05, to: 3.55);

  /// How long going straight to the end takes, and the quiet breathing there.
  static const skipping = 1.25, restless = 7.0;

  late final Motion motion;
  final shot = Spring(0, grain: .0004);

  /// 0 for Sorani and 1 for Kurmanji.
  final turn = Spring(0);

  /// The red diamond. It follows its place on springs of its own.
  final spotX = Spring(0, feel: Feel.soft, grain: .05);
  final spotY = Spring(0, feel: Feel.soft, grain: .05);
  final spotTip = Spring(4, feel: Feel.soft, grain: .05);

  final breath = Spring(0), pill = Spring(0, feel: Feel.soft, grain: .05);

  /// The two messages of the first step, under a finger.
  final presses = [for (var i = 0; i < 2; i++) Spring(0, feel: Feel.soft)];

  /// The pictures of the fourth step. Each opens over the one before it.
  static const _names = ['citadel', 'zagros', 'delal', 'nergiz', 'akre'];
  final pictures = [
    for (final (i, name) in _names.indexed)
      (name: '3d_$name', open: Spring(i == 0 ? 1 : 0)),
  ];

  /// Those that can be seen, the topmost last.
  final layers = [0];

  /// How far the whole of it has given way to the home screen.
  final leaving = Spring(0, feel: Feel.quick);

  final ripple = Moment(.8),
      caret = Moment(2.7),
      copied = Moment(1.6),
      chip = Moment(.95);

  /// Both dialects; the one in use is [p].
  late List<IntroPlaces> places;
  late int side;
  IntroPlaces get p => places[side];

  /// Whether the home screen that comes after it has no notes yet.
  var empty = true;

  var started = false;

  /// Seconds since it began, and of breathing.
  double age = 0, time = 0;

  /// Where the shot is being wound to, and how far that has come.
  int goal = 1;
  double _head = 0, _speed = 0, _idle = 0;
  bool _frozen = false;

  /// It has left the last step for the home screen, by itself or by skipping.
  bool get ends => goal == home;

  double get x => shot.x;
  double get d => turn.share;

  double clock(int piece) => (x - piece) * pieces[piece];

  /// How far something is that lasts from second [a] to second [b] of a [piece].
  double at(int piece, double a, double b) => ramp(clock(piece), a, b);

  /// Whether the home screen below it is wholly out of sight, and can keep still.
  bool get covers => x <= steps && goal < home && leaving.to == 0;
  bool get quiet => started && (age > 1.2 || motion.still);

  bool get arrived => x == home && shot.rests && goal == home;

  // -- What the person does.

  void start() {
    if (started) return;
    started = true;
    if (motion.still) {
      _head = 1;
      shot.jump(1);
    }
    motion.wake();
  }

  void go(int to, {bool fast = false}) {
    if (!started) return;
    final next = to.clamp(1, home);
    if (next == goal) return;
    goal = next;
    _speed = fast ? max(1.0, (goal - _head).abs()) / skipping : 0;
    motion.wake();
  }

  void press(int i, bool down) => motion.send(presses[i], down ? 1 : 0);

  /// A wave runs through the voice, as an answer to a finger.
  void wave() {
    if (!motion.still) ripple.begin();
    motion.wake();
  }

  void act(Act act) {
    switch (act) {
      case Act.share:
        wave();
      case Act.copy:
        copied.begin();
      case Act.edit:
        caret.begin();
      case Act.words:
        if (!motion.still) chip.begin();
      case Act.picture:
        final next = (layers.last + 1) % pictures.length;
        layers
          ..remove(next)
          ..add(next);
        pictures[next].open
          ..jump(0)
          ..to = 1;
    }
    motion.wake();
  }

  /// A finger winds the shot, from the place it has now.
  ({double from, double x})? _drag;
  bool get dragged => _drag != null;

  void hold(double x) {
    if (!started || this.x < .98 || leaving.to == 1) return;
    _drag = (from: this.x, x: x);
    _speed = 0;
    motion.wake();
  }

  /// The finger is at [x] now, and moves the shot [by] as much as on the open page.
  void wind(double x, double by) {
    final drag = _drag;
    if (drag == null) return;
    final way = p.rtl ? 1 : -1;
    final to = drag.from + (x - drag.x) * way / (p.screen.width * .85) * by;
    // It gives a little before the first step, where there is nothing.
    shot.jump(to < 1 ? 1 - (1 - to) * .12 : min(to, home.toDouble()));
    motion.wake();
  }

  /// Lets go at [speed], in pixels a second, and goes to the nearest step ahead.
  void letGo(double speed, double by) {
    final drag = _drag;
    if (drag == null) return;
    _drag = null;
    final pace = (speed * (p.rtl ? 1 : -1) / (p.screen.width * .85) * by).clamp(
      -6.0,
      6.0,
    );
    final base = (x + 1e-6).floor(), part = x - base;
    final on = switch (pace) {
      > .5 => true,
      < -.5 => false,
      _ => part > (x < drag.from ? .82 : .18),
    };
    final to = (base + (on ? 1 : 0)).clamp(1, home);
    // It goes on with the speed of the finger, a little behind the shot being wound.
    _head = (x + pace * .146).clamp(min(x, to.toDouble()), max(x, to.toDouble()));
    shot.speed = pace;
    goal = to;
    motion.wake();
  }

  /// Gives way at once, wherever it is.
  void leave() => motion.send(leaving, 1);

  /// Stands still at any [place] in the shot, for tests and pictures.
  @visibleForTesting
  void standAt(double place) {
    started = _frozen = true;
    _head = place;
    shot.jump(place);
    goal = place.ceil().clamp(1, home);
    pill
      ..to = _pillWidth
      ..jump(_pillWidth);
    turn.jump(side.toDouble());
    _follow(now: true);
    motion.wake();
  }

  /// Lets it play on from where it stands.
  @visibleForTesting
  void playOn() => _frozen = false;

  // -- Time.

  bool _work(double seconds) {
    // One frame more than the shot itself needs, for what follows it.
    var more = !shot.rests || !turn.rests || _head != goal && started;
    if (!started) return false;
    age += seconds;
    if (_drag == null && !_frozen) {
      if (motion.still) _head = goal.toDouble();
      _wind(seconds);
      shot.to = _head;
    }
    turn.to = side.toDouble();
    if (motion.still) {
      shot.jump(shot.to);
      turn.jump(turn.to);
    }
    pill.to = _pillWidth;

    _idle = shot.rests && turn.rests ? _idle + seconds : 0;
    final breathes = x >= steps && _idle < restless && !motion.still && !_frozen;
    breath.to = breathes ? 1 : 0;
    if (breath.x > 0 || breathes) {
      time += seconds;
      more = true;
    }
    for (final moment in [ripple, caret, copied, chip]) {
      moment._pass(seconds);
      more = more || moment.on;
    }
    if (layers.length > 1 && pictures[layers.last].open.x == 1) {
      layers.removeRange(0, layers.length - 1);
    }
    _follow(now: motion.still || _frozen);
    if (arrived && !_frozen) leaving.to = 1;
    return more || _drag != null;
  }

  /// The shot is wound at its own speed, and faster through what was already asked
  /// for, or back.
  void _wind(double seconds) {
    if (_head == goal) return;
    final on = goal > _head, away = (goal - _head).abs();
    final piece = (on ? (_head + 1e-6).floor() : (_head - 1e-6).ceil() - 1).clamp(0, 5);
    final speed = _speed > 0
        ? _speed
        : on
        ? (away > 1.0001 ? 2 : 1 / pieces[piece])
        : max(1, away) / .95;
    final step = seconds * speed;
    _head = on ? min(goal.toDouble(), _head + step) : max(goal.toDouble(), _head - step);
    if (_head == goal) _speed = 0;
  }

  double get _pillWidth => goal >= steps ? p.beginWidth : p.nextWidth;

  /// Measured anew: everything that follows is at its place at once.
  void settle() {
    pill.jump(_pillWidth);
    _follow(now: true);
  }

  /// Sends the diamond after its place.
  void _follow({required bool now}) {
    final (:at, :tip) = _lead();
    for (final (spring, to) in [(spotX, at.dx), (spotY, at.dy), (spotTip, tip)]) {
      now ? spring.jump(to) : spring.to = to;
    }
  }

  /// How far the voice message has been read.
  double get read =>
      ((clock(2) - reading.from) / (reading.to - reading.from)).clamp(0, 1);

  /// How much of what is said has been spoken.
  double get spoken => ((clock(1) - speech.from) / (speech.to - speech.from)).clamp(0, 1);

  /// How loud it is just now.
  double get _loud {
    final levels = p.voice.levels, bar = (spoken * levels.length).floor();
    return spoken > 0 && bar < levels.length ? max(0, levels[bar] - .1) : 0;
  }

  /// Where the diamond wants to be, and how large.
  ({Offset at, double tip}) _lead() {
    final p = this.p, arc = sin(pi * d);
    final dot = Offset.lerp(places[0].dot, places[1].dot, turn.x)!;
    final seat = Offset.lerp(p.seats[0], p.seats[1], d)!.translate(0, -34 * arc);
    // It falls: slowly at first, and then faster.
    final t = x < 1 ? clock(0) : pieces[0], fall = ((t - .3) / .62).clamp(0.0, 1.0);
    var to = Offset(
      mix(dot.dx, seat.dx, ramp(t, .22, .95)),
      mix(dot.dy, seat.dy, fall * fall),
    );
    var tip = mix(p.dotTip, 11 + 3 * arc, ramp(t, .1, .6));
    // Where there is nothing to lead to, it goes back into the logo.
    if (x > 1) {
      final go = at(1, .1, .72);
      final next = p.hasTape ? Offset(p.head, p.tape.top) : p.dot;
      to = Offset.lerp(to, next, go)!.translate(0, -40 * sin(pi * go));
      tip = mix(tip, p.hasTape ? 11 + 6 * _loud : p.dotTip, go);
    }
    if (x > 2) {
      final go = at(2, .15, .85), way = p.rtl ? 1 - read : read;
      final past = (p.rtl ? -9 : 9) * ramp(read, .94, 1);
      final head = Offset(p.strip.left + way * p.strip.width + past, p.strip.center.dy);
      to = Offset.lerp(to, p.hasNote ? head : p.dot, go)!;
      final beat = read > 0 && read < 1 ? 2.5 * sin(read * 34).abs() : 0.0;
      tip = mix(tip, p.hasNote ? 8 + beat : p.dotTip, go);
    }
    if (x > 3) {
      if (p.hasPhoto) {
        to = _intoPhoto(to);
        tip = mix(tip, 15, at(3, .8, 1.1));
      } else {
        final go = at(3, .12, .85);
        to = Offset.lerp(to, p.dot, go)!;
        tip = mix(tip, p.dotTip, go);
      }
    }
    if (x > 4) {
      final t = clock(4), drop = ((t - .95) / .45).clamp(0.0, 1.0);
      final from = p.hasPhoto ? p.eye : p.dot;
      to = Offset(
        mix(from.dx, p.button.dx, ramp(t, .9, 1.42)),
        mix(from.dy, p.button.dy, drop * drop),
      );
      tip = p.hasPhoto ? 30 : mix(p.dotTip, 30, ramp(t, .85, 1.3));
    }
    return (at: to, tip: tip);
  }

  /// From the voice message to the middle of the picture, down the side of the message
  /// and in below its words, which it never crosses.
  Offset _intoPhoto(Offset from) {
    final side = p.rtl ? IntroPlaces.edge : p.screen.width - IntroPlaces.edge;
    final out = mix(from.dx, side, at(3, 0, .3));
    return Offset(
      mix(out, p.eye.dx, at(3, .66, 1.02)),
      mix(from.dy, p.eye.dy, at(3, .15, .62)),
    );
  }

  /// How much there is of the message with the words in it, and of the bars of the
  /// voice. They fade where a step has no room for them.
  double get card => _kept([true, p.hasTape, p.hasRead, p.hasRead, false]);
  double get voice => _kept([true, p.hasTape, p.hasNote, p.hasPhoto, true]);

  double _kept(List<bool> has) {
    final piece = x.floor();
    if (piece < 1) return 1;
    if (piece >= has.length) return has.last ? 1 : 0;
    return switch ((has[piece - 1], has[piece])) {
      (true, true) => 1,
      (true, false) => 1 - at(piece, 0, .35),
      (false, true) => at(piece, .5, 1),
      (false, false) => 0,
    };
  }

  /// How wide the picture is open, from its middle to the tips.
  double get opened {
    if (x <= 3 || x >= 5 || !p.hasPhoto) return 0;
    final open = at(3, .95, 1.75);
    return x < 4 ? p.full * open * open : mix(p.full, 30, at(4, .2, .92));
  }

  /// How much taller than at rest a bar at [place] is, from 0 on.
  double swell(double place) => ripple.on ? rippleAt(place, ripple.share) - 1 : 0;

  void dispose() => motion.dispose();
}

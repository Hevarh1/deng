import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

/// The bars of the voice, with the record button in the middle.
abstract final class Wave {
  static const bars = 25;

  /// Bars from the middle one, as a share of the way to the ends.
  static double away(int bar) => (bar - bars ~/ 2).abs() / (bars ~/ 2);
}

/// One syllable: when it starts, how loud it gets, how slowly it dies away, and
/// which bars its vowel is strongest in.
typedef _Syllable = ({double at, double loud, double fall, double color, double lean});

/// Somebody talking, made up from a fixed seed: the microphone is not used. It
/// is worked out from the time alone, so a late frame changes nothing in it.
class Speech {
  Speech({int seed = 21}) {
    final random = Random(seed);
    _Syllable say(double at, double loud, {bool last = false}) => (
      at: at,
      loud: loud,
      fall: last ? .15 : .085,
      color: random.nextDouble() * 2 * pi,
      lean: random.nextDouble() - .5,
    );
    // The part everybody sees: two short words and a longer, quieter one.
    _said = [
      say(.24, .72),
      say(.38, 1, last: true),
      say(.70, .55),
      say(.82, .92),
      say(.97, .62, last: true),
      say(1.27, .85),
      say(1.41, .6, last: true),
    ];
    for (var at = 1.72; at < 12;) {
      final count = 1 + random.nextInt(4), word = .55 + .45 * random.nextDouble();
      for (var i = 0; i < count; i++) {
        _said.add(say(at, word * (.6 + .4 * random.nextDouble()), last: i == count - 1));
        at += .115 + .06 * random.nextDouble();
      }
      at += .1 + .2 * random.nextDouble();
    }
    for (var i = 0; i < _noise.length; i++) {
      _noise[i] = random.nextDouble() * 2 - 1;
    }
  }

  late final List<_Syllable> _said;
  final _noise = Float32List(512);

  /// Seconds the sound takes from the middle to the ends of the wave.
  static const _travel = .13;

  static double _swell(_Syllable syllable, double time) {
    const rise = .05;
    final age = time - syllable.at;
    if (age <= 0) return 0;
    if (age < rise) return sin(age / rise * pi / 2) * syllable.loud;
    return exp(-(age - rise) / syllable.fall) * syllable.loud;
  }

  /// How loud it is, from 0 to 1.
  double loudness(double time) {
    var loud = 0.0;
    for (final syllable in _said) {
      if (syllable.at > time) break;
      loud = max(loud, _swell(syllable, time));
    }
    return loud;
  }

  /// The height of one bar: about .3 while it is quiet, and up to 1.6.
  double height(int bar, double time) {
    final then = time - Wave.away(bar) * _travel;
    final across = (bar - Wave.bars ~/ 2) / (Wave.bars ~/ 2);
    var loud = 0.0;
    for (final syllable in _said) {
      if (syllable.at > then) break;
      // Bars next to each other sound alike, but no two are the same.
      final vowel =
          .84 +
          .26 * sin(across * 4.4 + syllable.color) +
          .22 * syllable.lean * across * 2;
      loud = max(loud, _swell(syllable, then) * vowel);
    }
    final rough = 1 + .5 * _ripple(bar * .9 + 40, time * 9);
    return .3 + .04 * _ripple(bar * .4, time * 3) + 1.3 * loud * rough;
  }

  /// Noise without steps in it, from -1 to 1.
  double _ripple(double x, double y) {
    final column = x.floor(), row = y.floor();
    double at(int i, int j) => _noise[(i * 37 + j * 101) & 511];
    final across = Ease.smooth(x - column), down = Ease.smooth(y - row);
    return lerpDouble(
      lerpDouble(at(column, row), at(column + 1, row), across),
      lerpDouble(at(column, row + 1), at(column + 1, row + 1), across),
      down,
    )!;
  }
}

/// Easing for times given in shares, held at both ends.
abstract final class Ease {
  static double smooth(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  /// Slower at both ends and quicker between them.
  static double swift(double t) {
    final x = t.clamp(0.0, 1.0);
    return x < .5 ? 4 * x * x * x : 1 - pow(2 - 2 * x, 3) / 2;
  }

  static double out(double t) => 1 - pow(1 - t.clamp(0.0, 1.0), 3).toDouble();
}

class _Ripple {
  _Ripple(this.x, this.strength);
  final double x, strength;
  double age = 0;
}

/// The bars as strings under a finger: they rise to it and lean towards it, and
/// every touch sends a wave out to both sides.
class Strings {
  final lift = Float64List(Wave.bars);
  final lean = Float64List(Wave.bars);
  final _liftSpeed = Float64List(Wave.bars);
  final _leanSpeed = Float64List(Wave.bars);
  final _waves = <_Ripple>[];

  static const _speed = 430.0;

  void ripple(double x, double strength) {
    if (_waves.length > 5) _waves.removeAt(0);
    _waves.add(_Ripple(x, strength));
  }

  /// Sets one string swinging.
  void pluck(int bar, double push) {
    _liftSpeed[bar] += 330;
    _leanSpeed[bar] += push;
  }

  /// Moves everything on by [seconds]. [x] is where the bars stand, [up] their
  /// height above the middle line, and [middle] the height of that line.
  void advance(
    double seconds, {
    required Float64List x,
    required Float64List up,
    required double middle,
    required Offset? finger,
  }) {
    final pitch = (x.last - x.first) / (Wave.bars - 1);
    for (var left = seconds; left > 1e-6; left -= 1 / 240) {
      final step = min(left, 1 / 240);
      for (final wave in _waves) {
        wave.age += step;
      }
      _waves.removeWhere((wave) => wave.age > 1.1);
      for (var i = 0; i < Wave.bars; i++) {
        var rise = 0.0, pull = 0.0;
        if (finger != null) {
          final off = (finger.dx - x[i]) / pitch;
          final near = exp(-off * off / 2.6);
          rise = near * max(38, (finger.dy - middle).abs() + 34 - up[i]);
          pull = off.clamp(-1.4, 1.4) * exp(-off * off / 7) * pitch * .34;
        }
        for (final wave in _waves) {
          final off = ((x[i] - wave.x).abs() - wave.age * _speed) / 34;
          rise += 46 * wave.strength * exp(-off * off - wave.age * 2.4);
        }
        _liftSpeed[i] += (260 * (rise - lift[i]) - 17 * _liftSpeed[i]) * step;
        _leanSpeed[i] += (230 * (pull - lean[i]) - 13 * _leanSpeed[i]) * step;
        lift[i] += _liftSpeed[i] * step;
        lean[i] += _leanSpeed[i] * step;
      }
    }
  }
}

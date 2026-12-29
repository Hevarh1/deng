import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'microphone.dart';
import 'recognizer.dart';
import 'springs.dart';
import 'voice_print.dart';

/// How loud a recording has been so far, in steps that are all equally long, no
/// matter in what pieces the microphone hands its sound over.
class Tape extends ChangeNotifier {
  /// Steps in a second.
  static const rate = 15;
  static const _step = Recognizer.sampleRate ~/ rate;

  final levels = <double>[];
  final _piece = Float32List(_step);
  var _filled = 0;
  var _before = 0;

  /// Whole seconds since [begin].
  final seconds = ValueNotifier(0);
  double get level => levels.lastOrNull ?? 0;

  /// How long the sound heard since [begin] is, counted in the sound itself.
  Duration get heard => Duration(
    microseconds:
        ((levels.length - _before) * _step + _filled) *
        Duration.microsecondsPerSecond ~/
        Recognizer.sampleRate,
  );

  /// Starts again, after what the note was made from [before].
  void begin([List<double>? before]) {
    levels
      ..clear()
      ..addAll(before ?? const []);
    _before = levels.length;
    _filled = 0;
    seconds.value = 0;
    notifyListeners();
  }

  void hear(Float32List samples) {
    for (var at = 0; at < samples.length;) {
      final take = min(_step - _filled, samples.length - at);
      _piece.setRange(_filled, _filled + take, samples, at);
      at += take;
      _filled += take;
      if (_filled < _step) break;
      _filled = 0;
      add(loudness(_piece));
    }
  }

  void add(double level) {
    levels.add(level);
    seconds.value = (levels.length - _before) ~/ rate;
    notifyListeners();
  }

  @override
  void dispose() {
    seconds.dispose();
    super.dispose();
  }
}

/// The bars all voices in the app are drawn with.
abstract final class Bars {
  /// A small strip in a message, and the longer one in an open note: from one
  /// bar to the next, and how thick they are.
  static const small = (pitch: 3.0, thick: 1.5), large = (pitch: 6.0, thick: 2.6);

  /// Sums [voice] up in [count] bars.
  static List<double> sum(List<double> voice, int count) => [
    for (var i = 0; i < count; i++)
      if (voice.isEmpty)
        0
      else
        () {
          final from = i * voice.length ~/ count;
          final to = max(from + 1, (i + 1) * voice.length ~/ count);
          var loudest = 0.0;
          for (var j = from; j < to && j < voice.length; j++) {
            loudest = max(loudest, voice[j]);
          }
          return loudest;
        }(),
  ];

  /// Half the height of a bar in a strip of [height].
  static double half(double level, double height) =>
      max(.09, .12 + .88 * level * level) * height / 2;
}

/// The voice of a note, small and quiet, as it stands in its message. It lights up
/// and ripples once whenever [touched] says so.
class VoiceStrip extends StatelessWidget {
  VoiceStrip({
    super.key,
    required List<double> voice,
    required this.accent,
    required this.card,
    this.touched,
  }) : bars = Bars.sum(voice, count);
  static const count = 24;
  static const size = Size(count * 3.0, 16);

  final List<double> bars;
  final Color accent, card;
  final Animation<double>? touched;

  /// The voice's colour, from [lit] 0 in the list to 1 while touched or open.
  static Color shade(Color accent, Color card, double lit) =>
      Color.lerp(accent, card, .45 * (1 - lit))!;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: size, painter: _StripPainter(this)),
  );
}

class _StripPainter extends CustomPainter {
  _StripPainter(this.strip) : super(repaint: strip.touched);
  final VoiceStrip strip;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = VoiceStrip.shade(
        strip.accent,
        strip.card,
        ramp(sin(pi * (strip.touched?.value ?? 0)), 0, .5),
      )
      ..strokeWidth = Bars.small.thick
      ..strokeCap = StrokeCap.round;
    for (final (i, level) in strip.bars.indexed) {
      final x = (i + .5) * Bars.small.pitch;
      final half =
          Bars.half(level, size.height) *
          rippleAt(i / VoiceStrip.count, strip.touched?.value);
      canvas.drawLine(
        Offset(x, size.height / 2 - half),
        Offset(x, size.height / 2 + half),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.strip.accent != strip.accent || old.strip.bars != strip.bars;
}

/// How much taller a bar at [place] is while a ripple that is [time] on its way
/// passes by.
double rippleAt(double place, double? time) {
  if (time == null || time <= 0 || time >= 1) return 1;
  final away = (time * 1.4 - .2 - place) / .16;
  return 1 + .55 * exp(-away * away) * (1 - time * .5);
}

/// Draws the voice of the note on screen, on its way between a strip of [slots]
/// bars in the message and the long tape of a recording that is going on.
class VoiceArt {
  VoiceArt({required this.levels, required this.voice});

  /// The recording, or null when there is only a finished note.
  final List<double>? levels;

  /// The finished note.
  final List<double> voice;

  static const pitch = 6.0, thick = 3.0;

  void paint(
    Canvas canvas, {
    required Rect strip,
    required double large,
    required int slots,
    required Rect tape,
    required double toTape,
    required double at,
    required double head,
    required bool whole,
    required Color ink,
    required Color accent,
    required double alpha,
    double? ripple,
  }) {
    if (alpha <= 0) return;
    final from = min(1.0, max(0.0, toTape));
    final paint = Paint()..strokeCap = StrokeCap.round;
    void bar(double x, double y, double half, double thick, Color color) {
      if (x < -4 || x > tape.right + 4 || half <= 0) return;
      paint
        ..color = color.withValues(alpha: color.a * alpha)
        ..strokeWidth = thick;
      canvas.drawLine(Offset(x, y - half), Offset(x, y + half), paint);
    }

    final pitchNow = mix(Bars.small.pitch, Bars.large.pitch, large);
    final count = strip.width / pitchNow;
    final thin = mix(Bars.small.thick, Bars.large.thick, large);
    if (from == 0 || levels == null) {
      // A strip, which can be growing from the small one to the large one.
      final a = Bars.sum(voice, VoiceStrip.count);
      final b = Bars.sum(voice, slots);
      for (var i = 0; i < count - .01; i++) {
        final place = (i + .5) / count;
        final level = mix(_read(a, place), _read(b, place), large);
        bar(
          strip.left + (i + .5) * pitchNow,
          strip.center.dy,
          Bars.half(level, strip.height) *
              rippleAt(place, ripple) *
              min(1, (count - i).toDouble()),
          thin,
          accent,
        );
      }
      return;
    }

    // The tape, each bar of which has its place in the strip as well.
    final all = whole ? Bars.sum(voice, max(1, tape.width ~/ pitch)) : levels!;
    final heights = Bars.sum(all, slots);
    if (all.isEmpty) return;
    int slotOf(int i) => min(slots - 1, i * slots ~/ all.length);
    void both(double tapeX, double tall, int slot, double fade, Color color) {
      final x = strip.left + (slot + .5) * strip.width / slots;
      bar(
        mix(x, tapeX, from),
        mix(strip.center.dy, tape.center.dy, from),
        mix(Bars.half(heights[slot], strip.height), tall, from) * fade,
        mix(thin, thick, from),
        Color.lerp(accent, color, from)!,
      );
    }

    if (whole) {
      for (final (i, level) in all.indexed) {
        final x = tape.left + (i + .5) * tape.width / all.length;
        both(
          x,
          _tall(level, tape.height),
          slotOf(i),
          1,
          x <= head ? ink : ink.withValues(alpha: .28),
        );
      }
      return;
    }
    final shown = (head / pitch).ceil() + 1;
    final first = max(0, at.floor() - shown);
    if (from < 1) {
      // What has long gone by comes back in from the side.
      for (var slot = 0; slot < slotOf(first); slot++) {
        both(-10.0 - (slotOf(first) - slot) * pitch, 6, slot, 1, ink);
      }
    }
    for (var i = first; i < all.length; i++) {
      final past = at - i;
      // Each bar grows out of the playhead.
      final grown = mix(1, ramp(past, 0, 2), from);
      both(head - (past - .5) * pitch, _tall(all[i], tape.height), slotOf(i), grown, ink);
    }
  }

  static double _tall(double level, double height) =>
      max(.02, .03 + .97 * pow(level, 1.5)) * height / 2;

  static double _read(List<double> bars, double place) {
    final at = (place * bars.length - .5).clamp(0.0, bars.length - 1.0);
    final i = at.floor(), next = min(i + 1, bars.length - 1);
    return mix(bars[i], bars[next], at - i);
  }
}

/// A voice for the welcome, which nobody has spoken.
final quietVoice = VoicePrint.from('Deng');

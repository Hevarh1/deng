import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'microphone.dart';
import 'pcm.dart';
import 'recognizer.dart';

/// The shape of a voice: how loud it was at each step of a recording. Every note
/// keeps its own.
abstract final class VoicePrint {
  static const length = 105;

  /// Sums up any number of loudness [levels], from 0 to 1.
  static List<double> of(List<double> levels) {
    if (levels.isEmpty) return List.filled(length, 0);
    return [
      for (var i = 0; i < length; i++)
        () {
          final from = i * levels.length ~/ length;
          final to = max(from + 1, (i + 1) * levels.length ~/ length);
          var loudest = 0.0;
          for (var j = from; j < to; j++) {
            loudest = max(loudest, levels[j]);
          }
          return loudest;
        }(),
    ];
  }

  /// A print for a note that was typed, or made before prints were kept. The same
  /// [id] always gives the same one.
  static List<double> from(String id) {
    var seed = 0x811c9dc5;
    for (final unit in id.codeUnits) {
      seed = ((seed ^ unit) * 0x01000193) & 0x7fffffff;
    }
    final random = Random(seed);
    final phase = random.nextDouble() * 7;
    return [
      for (var i = 0; i < length; i++)
        (.1 + .9 * random.nextDouble() * (.35 + .65 * sin(i * .18 + phase).abs())),
    ];
  }

  /// The print of a decoded recording.
  static Future<List<double>> ofFile(String path) => Isolate.run(() {
    final file = File(path).openSync();
    try {
      // A tenth of a second at a time.
      const step = Recognizer.sampleRate ~/ 10 * 2;
      final decoder = Pcm16Decoder();
      final levels = <double>[];
      while (true) {
        final bytes = file.readSync(step);
        if (bytes.isEmpty) return of(levels);
        levels.add(loudness(decoder.decode(bytes)));
      }
    } finally {
      file.closeSync();
    }
  });

  static String encode(List<double> print) => base64Encode(
    Uint8List.fromList([for (final level in print) (level * 255).round().clamp(0, 255)]),
  );

  static List<double>? decode(Object? text) {
    if (text is! String) return null;
    final bytes = base64Decode(text);
    return bytes.length == length ? [for (final byte in bytes) byte / 255] : null;
  }
}

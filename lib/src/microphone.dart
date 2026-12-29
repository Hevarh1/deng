import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:record/record.dart';

import 'recognizer.dart';

/// Stops the screen going dark, which would end a recording.
Future<void> keepScreenOn(bool on) =>
    const MethodChannel('deng/screen').invokeMethod('keepOn', on);

/// Mono 16-bit audio at the recognizer's sample rate.
class Microphone {
  final _recorder = AudioRecorder();

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<Stream<Uint8List>> start() async {
    final audio = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: Recognizer.sampleRate,
        numChannels: 1,
      ),
    );
    await keepScreenOn(true);
    return audio;
  }

  Future<void> stop() async {
    await keepScreenOn(false);
    await _recorder.stop();
  }

  Future<void> dispose() => _recorder.dispose();
}

/// How loud [samples] sound: 0 for a quiet room, 1 for a raised voice.
double loudness(Float32List samples) {
  if (samples.isEmpty) return 0;
  var sum = 0.0;
  for (final s in samples) {
    sum += s * s;
  }
  final decibels = 10 * log(sum / samples.length + 1e-10) / ln10;
  return ((decibels + 58) / 36).clamp(0, 1);
}

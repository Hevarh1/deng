import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Recordings from outside the app: voice notes shared from a messenger, or
/// files the user picks. The phone's own decoders open them, so nothing is sent
/// anywhere.
abstract final class AudioImport {
  static const _channel = MethodChannel('deng/audio');

  /// Calls [listener] whenever another app shares audio while this one is open.
  static void onShared(Future<void> Function()? listener) =>
      _channel.setMethodCallHandler(listener == null ? null : (call) async => listener());

  /// Whether shared audio is waiting. It stays there for [takeShared].
  static Future<bool> hasShared() async =>
      await _channel.invokeMethod<bool>('hasShared') ?? false;

  /// The audio last shared with the app, if it has not been taken yet.
  static Future<String?> takeShared() => _channel.invokeMethod('takeShared');

  /// Lets the user choose an audio file; null if they choose none.
  static Future<String?> pick() => _channel.invokeMethod('pick');

  /// Converts [source] to the samples the recognizer reads, and returns the path
  /// of the converted file.
  static Future<String> decode(String source) async {
    final path = '${(await getTemporaryDirectory()).path}/import.pcm';
    await _channel.invokeMethod<void>('decode', {'source': source, 'path': path});
    return path;
  }
}

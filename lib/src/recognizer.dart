import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'pcm.dart';
import 'tinyasr_bindings.dart' as native;

class ModelPaths {
  const ModelPaths({required this.asr, required this.vad, required this.para});
  final String asr;
  final String vad;
  final String para;
}

class RecognizerException implements Exception {
  RecognizerException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Runs tinyasr on its own isolate: its calls block while they compute, and its
/// objects must not be used from several threads at once.
class Recognizer {
  Recognizer._(this._commands, this._messages);

  static const sampleRate = 16000;

  final SendPort _commands;
  final ReceivePort _messages;
  final _events = StreamController<String>.broadcast(sync: true);
  final _progress = StreamController<double>.broadcast(sync: true);
  Completer<void>? _pending;

  /// JSON event arrays, for `Transcript.apply`.
  Stream<String> get events => _events.stream;

  /// How far [transcribe] has got, from 0 to 1.
  Stream<double> get progress => _progress.stream;

  static Future<Recognizer> load(ModelPaths paths) async {
    final messages = ReceivePort();
    final ready = Completer<Recognizer>();
    late final Recognizer recognizer;
    messages.listen((message) {
      switch (message) {
        case SendPort port:
          recognizer = Recognizer._(port, messages);
          ready.complete(recognizer);
        case String events:
          recognizer._events.add(events);
        case double progress:
          recognizer._progress.add(progress);
        case _Done(:final error):
          if (!ready.isCompleted) {
            messages.close();
            ready.completeError(RecognizerException(error ?? 'Could not start'));
            return;
          }
          final pending = recognizer._pending;
          recognizer._pending = null;
          error == null
              ? pending?.complete()
              : pending?.completeError(RecognizerException(error));
        // An uncaught error in the isolate: [error, stack trace].
        case [final Object error, _]:
          final failure = RecognizerException('$error');
          if (!ready.isCompleted) {
            ready.completeError(failure);
          } else {
            recognizer._pending?.completeError(failure);
            recognizer._pending = null;
          }
      }
    });
    await Isolate.spawn(
      _worker,
      (messages.sendPort, paths),
      onError: messages.sendPort,
      debugName: 'tinyasr',
    );
    return ready.future;
  }

  /// Starts a recording in [lang]: `ku-Sorani` or `ku-Kurmanji`. The recognizer
  /// leans towards [words] when it is unsure what it heard.
  Future<void> start(String lang, {List<String> words = const []}) =>
      _request(_Start(lang, favoured(words)));

  /// Transcribes a finished recording: a file of 16-bit mono samples at
  /// [sampleRate]. Its text arrives as [events], piece by piece.
  Future<void> transcribe(String path, String lang, {List<String> words = const []}) =>
      _request(_Transcribe(path, lang, favoured(words)));

  /// Ends [transcribe] early; what was already recognized stays.
  void cancel() => _commands.send(const _Cancel());

  /// Adds mono 16 kHz samples in [-1, 1].
  void push(Float32List samples) => _commands.send(samples);

  /// Ends the recording; its last events arrive before this completes.
  Future<void> finish() => _request(const _Finish());

  Future<void> close() async {
    await _request(const _Close());
    _messages.close();
    await _events.close();
    await _progress.close();
  }

  Future<void> _request(Object command) {
    if (_pending != null) throw StateError('The recognizer is busy.');
    final pending = _pending = Completer<void>();
    _commands.send(command);
    return pending.future;
  }
}

class _Start {
  const _Start(this.lang, this.favoured);
  final String lang;
  final String favoured;
}

class _Transcribe {
  const _Transcribe(this.path, this.lang, this.favoured);
  final String path;
  final String lang;
  final String favoured;
}

class _Cancel {
  const _Cancel();
}

class _Finish {
  const _Finish();
}

class _Close {
  const _Close();
}

class _Done {
  const _Done([this.error]);
  final String? error;
}

const _errorLength = 512;

/// tinyasr leans towards at most this many words and two-word names at once.
const _favouredLimit = 32;

/// The start of [words] that tinyasr has room for, as the text it takes them from.
String favoured(List<String> words) {
  final kept = <String>[];
  var used = 0;
  for (final word in words) {
    // Each word counts, and so does each pair of neighbours in a longer name.
    used += 2 * word.split(' ').length - 1;
    if (used > _favouredLimit) break;
    kept.add(word);
  }
  // Without the dashes, neighbouring entries would be taken for one name.
  return kept.join(' - ');
}

/// How strongly to lean, per piece of a word.
const _lean = 3.0;

/// Lets tinyasr time its correction passes and run fewer of them on slow phones.
final _stopwatch = Stopwatch()..start();
double _seconds() => _stopwatch.elapsedMicroseconds / 1e6;

void _worker((SendPort, ModelPaths) args) {
  final (out, paths) = args;
  final error = calloc<Uint8>(_errorLength).cast<Utf8>();

  final models = using(
    (arena) => native.loadFile(
      paths.asr.toNativeUtf8(allocator: arena),
      paths.vad.toNativeUtf8(allocator: arena),
      error,
      _errorLength,
    ),
  );
  if (models == nullptr) {
    out.send(_Done(error.toDartString()));
    calloc.free(error);
    return;
  }
  final paragraphs = using(
    (arena) => native.setParaFile(
      models,
      paths.para.toNativeUtf8(allocator: arena),
      error,
      _errorLength,
    ),
  );
  if (paragraphs != 1) {
    out.send(_Done(error.toDartString()));
    native.freeModels(models);
    calloc.free(error);
    return;
  }
  // More threads than fast cores makes it slower (see tinyasr.h).
  native.setThreads(models, Platform.isMacOS ? 4 : 2);

  var session = nullptr.cast<native.Session>();
  void endSession() {
    native.sessionFree(session); // Accepts null.
    session = nullptr;
  }

  var cancelled = false;
  Future<void> transcribe(_Transcribe job) async {
    final recording = using(
      (arena) => native.fileNew(
        models,
        job.lang.toNativeUtf8(allocator: arena),
        0,
        error,
        _errorLength,
      ),
    );
    if (recording == nullptr) throw RecognizerException(error.toDartString());
    const chunk = 5 * Recognizer.sampleRate;
    final buffer = malloc<Float>(chunk);
    RandomAccessFile? file;
    try {
      using(
        (arena) => native.fileSetContext(
          recording,
          job.favoured.toNativeUtf8(allocator: arena),
          nullptr,
          nullptr,
          _lean,
        ),
      );
      file = await File(job.path).open();
      final seconds = await file.length() / 2 / Recognizer.sampleRate;
      final decoder = Pcm16Decoder();
      var ended = false;
      while (!ended) {
        final bytes = await file.read(chunk * 2);
        ended = bytes.isEmpty;
        if (ended) {
          native.fileFinish(recording);
        } else {
          final samples = decoder.decode(bytes);
          buffer.asTypedList(samples.length).setAll(0, samples);
          native.filePush(recording, buffer, samples.length);
        }
        while (true) {
          // Lets a cancel come in between pieces.
          await Future<void>.delayed(Duration.zero);
          if (cancelled) return;
          final words = native.fileNext(recording);
          if (words == nullptr) break;
          out.send('[{"type":"commit","words":${words.toDartString()}}]');
          if (seconds > 0) {
            out.send((native.filePosition(recording) / seconds).clamp(0.0, 1.0));
          }
        }
      }
    } finally {
      await file?.close();
      malloc.free(buffer);
      native.fileFree(recording);
    }
  }

  final clock = Pointer.fromFunction<Double Function()>(_seconds, 0.0);
  final commands = ReceivePort();
  out.send(commands.sendPort);
  commands.listen((command) {
    switch (command) {
      case _Start(:final lang, :final favoured):
        endSession();
        session = using(
          (arena) => native.sessionNew(
            models,
            lang.toNativeUtf8(allocator: arena),
            clock,
            0,
            0,
            error,
            _errorLength,
          ),
        );
        if (session == nullptr) return out.send(_Done(error.toDartString()));
        using(
          (arena) => native.sessionSetContext(
            session,
            favoured.toNativeUtf8(allocator: arena),
            nullptr,
            nullptr,
            _lean,
          ),
        );
        out.send(const _Done());
      case _Transcribe():
        cancelled = false;
        transcribe(command).then(
          (_) => out.send(const _Done()),
          onError: (Object e) => out.send(_Done('$e')),
        );
      case _Cancel():
        cancelled = true;
      case Float32List samples:
        if (session == nullptr || samples.isEmpty) return;
        final buffer = malloc<Float>(samples.length);
        buffer.asTypedList(samples.length).setAll(0, samples);
        final events = native.sessionPush(session, buffer, samples.length).toDartString();
        malloc.free(buffer);
        if (events != '[]') out.send(events);
      case _Finish():
        if (session != nullptr) {
          out.send(native.sessionFinish(session).toDartString());
          endSession();
        }
        out.send(const _Done());
      case _Close():
        endSession();
        native.freeModels(models);
        calloc.free(error);
        commands.close();
        out.send(const _Done());
    }
  });
}

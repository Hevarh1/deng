/// Bindings for third_party/tinyasr/include/tinyasr.h.
/// The library itself is built and bundled by hook/build.dart.
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';

final class Models extends Opaque {}

final class Session extends Opaque {}

@Native<Pointer<Models> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Size)>(
  symbol: 'tinyasr_load_file',
)
external Pointer<Models> loadFile(
  Pointer<Utf8> asrPath,
  Pointer<Utf8> vadPath,
  Pointer<Utf8> err,
  int errLen,
);

@Native<Int Function(Pointer<Models>, Pointer<Utf8>, Pointer<Utf8>, Size)>(
  symbol: 'tinyasr_set_para_file',
)
external int setParaFile(
  Pointer<Models> models,
  Pointer<Utf8> path,
  Pointer<Utf8> err,
  int errLen,
);

@Native<Void Function(Pointer<Models>, Uint32)>(symbol: 'tinyasr_set_threads')
external void setThreads(Pointer<Models> models, int threads);

@Native<Void Function(Pointer<Models>)>(symbol: 'tinyasr_free')
external void freeModels(Pointer<Models> models);

@Native<
  Pointer<Session> Function(
    Pointer<Models>,
    Pointer<Utf8>,
    Pointer<NativeFunction<Double Function()>>,
    Uint32,
    Int,
    Pointer<Utf8>,
    Size,
  )
>(symbol: 'tinyasr_session_new')
external Pointer<Session> sessionNew(
  Pointer<Models> models,
  Pointer<Utf8> lang,
  Pointer<NativeFunction<Double Function()>> clock,
  int beam,
  int lowCpu,
  Pointer<Utf8> err,
  int errLen,
);

@Native<Pointer<Utf8> Function(Pointer<Session>, Pointer<Float>, Size)>(
  symbol: 'tinyasr_session_push',
)
external Pointer<Utf8> sessionPush(Pointer<Session> session, Pointer<Float> pcm, int n);

@Native<Pointer<Utf8> Function(Pointer<Session>)>(symbol: 'tinyasr_session_finish')
external Pointer<Utf8> sessionFinish(Pointer<Session> session);

@Native<Void Function(Pointer<Session>)>(symbol: 'tinyasr_session_free')
external void sessionFree(Pointer<Session> session);

@Native<
  Void Function(Pointer<Session>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Float)
>(symbol: 'tinyasr_session_set_context')
external void sessionSetContext(
  Pointer<Session> session,
  Pointer<Utf8> title,
  Pointer<Utf8> description,
  Pointer<Utf8> caption,
  double score,
);

final class Recording extends Opaque {}

@Native<
  Pointer<Recording> Function(Pointer<Models>, Pointer<Utf8>, Uint32, Pointer<Utf8>, Size)
>(symbol: 'tinyasr_file_new')
external Pointer<Recording> fileNew(
  Pointer<Models> models,
  Pointer<Utf8> lang,
  int beam,
  Pointer<Utf8> err,
  int errLen,
);

@Native<
  Void Function(Pointer<Recording>, Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>, Float)
>(symbol: 'tinyasr_file_set_context')
external void fileSetContext(
  Pointer<Recording> file,
  Pointer<Utf8> title,
  Pointer<Utf8> description,
  Pointer<Utf8> caption,
  double score,
);

@Native<Void Function(Pointer<Recording>, Pointer<Float>, Size)>(
  symbol: 'tinyasr_file_push',
)
external void filePush(Pointer<Recording> file, Pointer<Float> pcm, int n);

@Native<Void Function(Pointer<Recording>)>(symbol: 'tinyasr_file_finish')
external void fileFinish(Pointer<Recording> file);

@Native<Pointer<Utf8> Function(Pointer<Recording>)>(symbol: 'tinyasr_file_next')
external Pointer<Utf8> fileNext(Pointer<Recording> file);

@Native<Float Function(Pointer<Recording>)>(symbol: 'tinyasr_file_position')
external double filePosition(Pointer<Recording> file);

@Native<Void Function(Pointer<Recording>)>(symbol: 'tinyasr_file_free')
external void fileFree(Pointer<Recording> file);

import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'recognizer.dart';

/// Change this whenever the files in assets/models change.
const _modelVersion = '39021c5';

/// Unpacks the bundled models on first launch: tinyasr reads them from disk so
/// that it never holds a whole model file in memory.
Future<ModelPaths> installModels() async {
  final support = await getApplicationSupportDirectory();
  final root = Directory('${support.path}/models');
  final dir = Directory('${root.path}/$_modelVersion');

  Future<String> install(String name) async {
    final file = File('${dir.path}/$name');
    if (!await file.exists()) {
      final asset = await rootBundle.load('assets/models/$name.gzbin');
      final packed = Uint8List.sublistView(asset);
      await _unpack(packed, file.path);
    }
    return file.path;
  }

  // Remove models left by an earlier version of the app.
  if (!await dir.exists() && await root.exists()) {
    await root.delete(recursive: true);
  }
  await dir.create(recursive: true);
  return ModelPaths(
    asr: await install('ku.tzf'),
    vad: await install('silero_vad.onnx'),
    para: await install('tinypar.tpar'),
  );
}

Future<void> _unpack(Uint8List packed, String path) => Isolate.run(() {
  // Rename last, so an interrupted install is never mistaken for a full one.
  final partial = File('$path.part');
  partial.writeAsBytesSync(gzip.decode(packed), flush: true);
  partial.renameSync(path);
});

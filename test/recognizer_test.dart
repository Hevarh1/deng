import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/pcm.dart';
import 'package:deng/src/recognizer.dart';
import 'package:deng/src/transcript.dart';

/// Runs the real native library and Kurdish model on a recorded sentence.
void main() {
  late Directory dir;
  late ModelPaths paths;

  setUpAll(() {
    dir = Directory.systemTemp.createTempSync('deng');
    String unpack(String name) {
      final packed = File('assets/models/$name.gzbin').readAsBytesSync();
      return (File('${dir.path}/$name')..writeAsBytesSync(gzip.decode(packed))).path;
    }

    paths = ModelPaths(
      asr: unpack('ku.tzf'),
      vad: unpack('silero_vad.onnx'),
      para: unpack('tinypar.tpar'),
    );
  });
  tearDownAll(() => dir.deleteSync(recursive: true));

  test('transcribes Sorani speech streamed in small chunks', () async {
    final recognizer = await Recognizer.load(paths);
    var transcript = const Transcript();
    recognizer.events.listen((e) => transcript = transcript.apply(e));

    final wav = File('test/fixtures/sorani.wav').readAsBytesSync();
    final decoder = Pcm16Decoder();
    final dataStart = String.fromCharCodes(wav).indexOf('data') + 8;
    await recognizer.start('ku-Sorani');
    for (var i = dataStart; i < wav.length; i += 3200) {
      final end = i + 3200 < wav.length ? i + 3200 : wav.length;
      recognizer.push(decoder.decode(Uint8List.sublistView(wav, i, end)));
    }
    await recognizer.finish();

    printOnFailure(transcript.text);
    final expected = File(
      'test/fixtures/sorani.txt',
    ).readAsStringSync().trim().split(' ');
    final heard = transcript.text.split(RegExp(r'\s+')).toSet();
    expect(expected.where(heard.contains).length, greaterThan(expected.length / 2));

    await expectLater(recognizer.start('xx'), throwsA(isA<RecognizerException>()));
    await recognizer.start('ku-Kurmanji');
    await recognizer.finish();
    await recognizer.close();
  });

  test('transcribes a recorded file, reports progress, and can be cancelled', () async {
    final recognizer = await Recognizer.load(paths);
    var transcript = const Transcript();
    var progress = 0.0;
    recognizer.events.listen((e) => transcript = transcript.apply(e));
    recognizer.progress.listen((p) => progress = p);

    final wav = File('test/fixtures/sorani.wav').readAsBytesSync();
    final dataStart = String.fromCharCodes(wav).indexOf('data') + 8;
    final pcm = File('${dir.path}/audio.pcm')
      ..writeAsBytesSync(Uint8List.sublistView(wav, dataStart));
    await recognizer.transcribe(pcm.path, 'ku-Sorani', words: ['گەشتیار']);
    expect(transcript.text, contains('گەشتیار'));
    expect(progress, greaterThan(.9));

    transcript = const Transcript();
    final cancelled = recognizer.transcribe(pcm.path, 'ku-Sorani');
    recognizer.cancel();
    await cancelled;
    expect(transcript.isEmpty, isTrue);

    await expectLater(
      recognizer.transcribe('/none', 'ku-Sorani'),
      throwsA(isA<RecognizerException>()),
    );
    await recognizer.close();
  });

  test('reports a missing model instead of crashing', () {
    expect(
      Recognizer.load(ModelPaths(asr: '/none', vad: paths.vad, para: paths.para)),
      throwsA(isA<RecognizerException>()),
    );
  });
}

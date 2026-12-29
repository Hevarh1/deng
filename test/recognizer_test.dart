import 'dart:convert';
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

  // The engine used to give nothing at all for whole stretches of clear speech.
  group('writes down all of a voice that hardly stops', () {
    late Uint8List speech;
    late Recognizer recognizer;
    late Transcript transcript;

    setUp(() async {
      final wav = File('test/fixtures/sorani.wav').readAsBytesSync();
      final dataStart = String.fromCharCodes(wav).indexOf('data') + 8;
      final sentence = Uint8List.sublistView(wav, dataStart);
      speech = Uint8List.fromList([...sentence, ...sentence, ...sentence]);
      recognizer = await Recognizer.load(paths);
      transcript = const Transcript();
      var from = 0.0;
      recognizer.events.listen((events) {
        transcript = transcript.apply(events);
        for (final event in jsonDecode(events) as List) {
          if (event['type'] != 'commit') continue;
          for (final word in event['words'] as List) {
            expect(word['start'], greaterThanOrEqualTo(from), reason: 'out of order');
            from = (word['start'] as num).toDouble();
          }
        }
      });
    });
    tearDown(() => recognizer.close());

    // Words of the sentence that it hears well, in the order they are said.
    const said = ['شێوەیەکی', 'کاتێک', 'گەشتیار', 'چیرۆکی', 'کتێبی'];
    List<String> heard() {
      printOnFailure(transcript.text);
      return transcript.text.split(RegExp(r'[\s.،]+')).where(said.contains).toList();
    }

    test('from a file', () async {
      final pcm = File('${dir.path}/long.pcm')..writeAsBytesSync(speech);
      await recognizer.transcribe(pcm.path, 'ku-Sorani');
      expect(heard(), [...said, ...said, ...said]);
    });

    test('live', () async {
      await recognizer.start('ku-Sorani');
      final decoder = Pcm16Decoder();
      for (var i = 0; i < speech.length; i += 3200) {
        final end = (i + 3200).clamp(0, speech.length);
        recognizer.push(decoder.decode(Uint8List.sublistView(speech, i, end)));
      }
      await recognizer.finish();
      // How often it looks again depends on the speed of the computer, so a word may
      // differ; but each of the three sentences is there.
      expect(heard().length, greaterThan(2 * said.length));
    });
  });

  test('reports a missing model instead of crashing', () {
    expect(
      Recognizer.load(ModelPaths(asr: '/none', vad: paths.vad, para: paths.para)),
      throwsA(isA<RecognizerException>()),
    );
  });
}

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/home_page.dart';
import 'package:deng/src/home_view.dart';
import 'package:deng/src/microphone.dart';
import 'package:deng/src/theme.dart';

class _Silent implements Microphone {
  @override
  Future<bool> hasPermission() async => false;
  @override
  Future<Stream<Uint8List>> start() async => const Stream.empty();
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

/// Voice messages that arrive from another app at awkward moments, with the real
/// recognizer. The phone's side of the channels is played by the test.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const audio = MethodChannel('deng/audio');

  testWidgets('shared audio is read one at a time, and can be stopped', (tester) async {
    final folder = Directory.systemTemp.createTempSync('deng_shared');
    addTearDown(() => folder.deleteSync(recursive: true));
    final wav = File('test/fixtures/sorani.wav').readAsBytesSync();
    final speech = Uint8List.sublistView(
      wav,
      String.fromCharCodes(wav).indexOf('data') + 8,
    );

    final shared = <String>[];
    final decoded = <String>[];
    final takes = <Completer<void>>[];
    Completer<void>? screen;
    var decoding = 0;
    var most = 0;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => folder.path,
    );
    messenger.setMockMethodCallHandler(const MethodChannel('deng/screen'), (call) async {
      if (call.arguments == true) await screen?.future;
      return null;
    });
    messenger.setMockMethodCallHandler(audio, (call) async {
      switch (call.method) {
        case 'takeShared':
          // As on the phone, it is taken at once, and the answer comes a moment later.
          final source = shared.isEmpty ? null : shared.removeAt(0);
          if (source != null) {
            final answer = Completer<void>();
            takes.add(answer);
            await answer.future;
          }
          return source;
        case 'decode':
          most = ++decoding > most ? decoding : most;
          decoded.add((call.arguments as Map)['source'] as String);
          await Future<void>.delayed(const Duration(milliseconds: 100));
          File((call.arguments as Map)['path'] as String).writeAsBytesSync(speech);
          decoding--;
      }
      return null;
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: kurdishTheme(Brightness.light),
        home: HomePage(microphone: _Silent()),
      ),
    );
    HomeView view() => tester.widget<HomeView>(find.byType(HomeView));
    Future<void> until(bool Function() ready) async {
      for (var i = 0; i < 600 && !ready(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(ready(), isTrue, reason: '${view().status} ${view().error}');
    }

    /// What the phone calls when another app shares something.
    void share(String source) {
      shared.add(source);
      unawaited(
        messenger.handlePlatformMessage(
          audio.name,
          audio.codec.encodeMethodCall(const MethodCall('shared')),
          (_) {},
        ),
      );
    }

    await until(() => view().status == Status.ready);

    // Two, before the first has been handed over.
    share('first');
    share('second');
    await until(() => takes.isNotEmpty);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < takes.length; i++) {
      takes[i].complete();
    }
    await until(() => takes.length == 2);
    if (!takes.last.isCompleted) takes.last.complete();
    await until(() => view().status == Status.ready && decoded.length == 2);
    expect(most, 1, reason: 'both were written into one file at once');
    expect(decoded, ['first', 'second']);
    expect(view().error, isNull);
    final whole = view().text.text;
    expect(whole, contains('گەشتیار'));
    expect(view().store!.notes.where((note) => note.text == whole), hasLength(1));

    // Stopped just before the recognizer begins.
    screen = Completer();
    share('third');
    await until(() => takes.length == 3);
    takes.last.complete();
    await until(() => decoded.length == 3 && decoding == 0 && view().voice != null);
    // While it is being read, its dialect stays.
    view().onDialect(Dialect.kurmanji);
    await tester.pump();
    expect(view().dialect, Dialect.sorani);
    view().onStop();
    screen.complete();
    await until(() => view().status == Status.ready);
    expect(view().text.text, isEmpty);
    expect(view().open, isFalse);
    expect(view().store!.notes.where((note) => note.text == whole), hasLength(1));

    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await tester.pump();
    }
  });
}

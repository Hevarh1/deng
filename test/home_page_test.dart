import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/home_page.dart';
import 'package:deng/src/home_view.dart';
import 'package:deng/src/message.dart';
import 'package:deng/src/microphone.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/theme.dart';
import 'package:deng/src/voice_print.dart';

/// The sound of the recording, without its header.
Uint8List _samples() {
  final wav = File('test/fixtures/sorani.wav').readAsBytesSync();
  return Uint8List.sublistView(wav, String.fromCharCodes(wav).indexOf('data') + 8);
}

/// How long it is: two bytes a sample, 16000 samples a second.
Duration _long() => Duration(microseconds: _samples().length ~/ 2 * 1000000 ~/ 16000);

/// The whole home screen with the real recognizer, listening to a recording.
class _Recording implements Microphone {
  late StreamController<Uint8List> _sound;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<Stream<Uint8List>> start() async {
    _sound = StreamController<Uint8List>();
    final sound = _samples();
    for (var i = 0; i < sound.length; i += 3200) {
      _sound.add(Uint8List.sublistView(sound, i, (i + 3200).clamp(0, sound.length)));
    }
    return _sound.stream;
  }

  @override
  Future<void> stop() => _sound.close();

  @override
  Future<void> dispose() async {}
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final strings = Dialect.sorani.strings;

  testWidgets('a recording is written down, saved, deleted and brought back', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('deng_home');
    addTearDown(() => folder.deleteSync(recursive: true));
    final messenger = binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => folder.path,
    );
    messenger.setMockMethodCallHandler(const MethodChannel('deng/audio'), (_) async {
      return null;
    });
    tester.view
      ..physicalSize = const Size(400, 860)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: kurdishTheme(Brightness.light),
        home: HomePage(microphone: _Recording()),
      ),
    );
    HomeView view() => tester.widget<HomeView>(find.byType(HomeView));

    /// Lets the recognizer work, which is not on the clock of the test.
    Future<void> until(bool Function() ready) async {
      for (var i = 0; i < 600 && !ready(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(ready(), isTrue, reason: '${view().status} ${view().error}');
    }

    Future<void> run(int milliseconds) async {
      for (var t = 0; t < milliseconds; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    await until(() => view().status == Status.ready);
    await run(600);
    await tester.tap(find.bySemanticsLabel(strings.start));
    await until(() => view().status == Status.recording);
    await until(() => view().tape.levels.length > 20);
    await run(600);
    await tester.tap(find.bySemanticsLabel(strings.stop));
    await until(() => view().status == Status.ready);
    await run(900);
    final NoteStore store = view().store!;
    expect(view().open, isTrue);
    expect(store.notes, hasLength(1));
    expect(store.notes.first.text, isNotEmpty);
    expect(store.notes.first.recorded, isNotNull);

    // Changed by hand.
    await tester.enterText(find.byType(TextField), 'سڵاو');
    await run(700);
    await tester.tap(find.bySemanticsLabel(strings.back));
    await run(900);
    expect(view().open, isFalse);
    expect(store.notes.single.text, 'سڵاو');

    // Deleted, brought back, and deleted for good.
    for (final undo in [true, false]) {
      await tester.tap(find.byType(MessageText));
      await run(900);
      await tester.tap(find.bySemanticsLabel(strings.delete));
      await run(900);
      expect(store.notes, isEmpty);
      final bar = tester.getRect(
        find.descendant(of: find.byType(SnackBar), matching: find.byType(Material)).first,
      );
      final button = tester.getRect(find.bySemanticsLabel(strings.start));
      expect(bar.bottom, lessThanOrEqualTo(button.top));
      if (undo) {
        await tester.tap(find.text(strings.undo));
        await run(900);
        expect(store.notes.single.text, 'سڵاو');
      }
    }
    // Leaving does not save it again.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(store.notes, isEmpty);
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await tester.pump();
    }
  });

  testWidgets('the length of a voice is kept: imported, spoken and added to', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('deng_length');
    addTearDown(() => folder.deleteSync(recursive: true));
    // A note from before lengths were kept.
    File('${folder.path}/notes.json').writeAsStringSync(
      jsonEncode({
        'dialect': 'ku-Sorani',
        'notes': [
          Note(
            id: DateTime(2026, 1, 1).toIso8601String(),
            created: DateTime(2026, 1, 1),
            dialect: Dialect.sorani,
            text: 'کۆن',
            recorded: VoicePrint.from('old'),
          ),
        ],
      }),
    );
    final messenger = binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => folder.path,
    );
    messenger.setMockMethodCallHandler(const MethodChannel('deng/screen'), (_) async {
      return null;
    });
    messenger.setMockMethodCallHandler(const MethodChannel('deng/audio'), (call) async {
      if (call.method == 'pick') return 'a file';
      if (call.method == 'decode') {
        final path = (call.arguments as Map)['path'] as String;
        File(path).writeAsBytesSync(_samples());
      }
      return null;
    });
    // Tall, so that no note here has more words than fit.
    tester.view
      ..physicalSize = const Size(400, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: kurdishTheme(Brightness.light),
        home: HomePage(microphone: _Recording()),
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

    Future<void> run(int milliseconds) async {
      for (var t = 0; t < milliseconds; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    /// Speaks all of the recording into the open note, or into a new one.
    Future<void> speak(String button) async {
      await tester.tap(find.bySemanticsLabel(button));
      await until(() => view().status == Status.recording);
      await until(() => view().tape.heard >= _long());
      await tester.tap(find.bySemanticsLabel(strings.stop));
      await until(() => view().status == Status.ready);
      await run(900);
    }

    Future<void> back() async {
      await tester.tap(find.bySemanticsLabel(strings.back));
      await run(900);
    }

    await until(() => view().status == Status.ready);
    await run(600);
    final NoteStore store = view().store!;
    final old = DateTime(2026, 1, 1).toIso8601String();

    await tester.tap(find.text(strings.openAudio));
    await until(() => view().status == Status.ready && store.notes.length == 2);
    await run(900);
    expect(store.notes.first.length, _long());
    await back();

    await speak(strings.start);
    final spoken = store.notes.first;
    expect(spoken.length, _long());
    await speak(strings.resume);
    expect(store.notes.first.id, spoken.id);
    expect(store.notes.first.length, _long() * 2);
    await back();

    // More of a voice of unknown length stays unknown.
    await tester.tap(find.text('کۆن'));
    await run(900);
    await speak(strings.resume);
    expect(store.find(old)!.text, isNot('کۆن'));
    expect(store.find(old)!.length, isNull);
    await back();

    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await tester.pump();
    }
  });
}

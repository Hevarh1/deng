import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/grammar.dart';
import 'package:deng/src/home_view.dart';
import 'package:deng/src/message.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/poster/poster_studio.dart';
import 'package:deng/src/tape.dart';
import 'package:deng/src/theme.dart';
import 'package:deng/src/voice_print.dart';
import 'package:deng/src/words_page.dart';

import 'home_harness.dart';

/// Lays out every screen, in both dialects and brightnesses and on a small phone,
/// to catch anything that does not fit. Set DENG_SHOTS to a folder for pictures.
void main() {
  setUpAll(loadFonts);
  const sorani = 'کوردستان خاکی باپیرانمانە و هەموو ڕۆژێک خۆشترمان دەوێت.';
  const kurmanji = 'Kurdistan welatê bav û kalên me ye û em her roj jê hez dikin.';

  String textOf(Dialect dialect) => dialect == Dialect.sorani ? sorani : kurmanji;

  NoteStore notes() {
    final store = empty(), today = DateUtils.dateOnly(DateTime.now());
    DateTime at(int days, int hour, int minute) =>
        DateTime(today.year, today.month, today.day - days, hour, minute);
    for (final each in [
      note(at(5, 16, 42), kurmanji, dialect: Dialect.kurmanji),
      note(at(1, 9, 40), List.filled(5, sorani).join(' ')),
      note(at(1, 21, 5), 'کوردستان خاکی باپیرانمانە.'),
      note(at(0, 0, 20), 'ناو و وشەکانی خۆت لێرە زیاد بکە.'),
      note(at(0, 0, 41), 'هەموو ڕۆژێک خۆشترمان دەوێت.'),
      note(at(0, 1, 20), sorani),
    ]) {
      store.put(each);
    }
    for (final word in ['هێمن', 'دیاربەکر', 'ڕۆژاوا', 'Zagros', 'قەڵای هەولێر']) {
      store.addWord(word);
    }
    return store;
  }

  /// Lets somebody speak for a while, as loud as people do.
  Future<void> speak(WidgetTester tester, int steps, {int from = 0}) async {
    for (var i = from; i < from + steps; i++) {
      final word = i % 13 < 9;
      final level = word ? .55 + .4 * sin(i * 1.9).abs() * (i % 3 == 1 ? .6 : 1) : .06;
      fake(tester).tape.add(level);
      await run(tester, 64);
    }
  }

  Finder record() => find.bySemanticsLabel(Dialect.sorani.strings.start);
  Finder stop() => find.bySemanticsLabel(Dialect.sorani.strings.stop);
  Finder back() => find.bySemanticsLabel(Dialect.sorani.strings.back);

  testWidgets('a voice becomes a message, and goes to its place', (tester) async {
    final store = notes();
    await show(tester, FakeHome(store: store));
    await run(tester, 1000);
    await shoot(tester, 'film_a0');
    await tester.tap(record());
    var at = 0;
    for (final next in [64, 144, 240, 360]) {
      await run(tester, next - at);
      at = next;
      await shoot(tester, 'film_a${'$at'.padLeft(3, '0')}');
    }
    await speak(tester, 20);
    await shoot(tester, 'film_b1');
    fake(tester).hear('', 'کوردستان');
    await run(tester, 120);
    await shoot(tester, 'film_b2');
    await speak(tester, 12, from: 20);
    fake(tester).hear('کوردستان خاکی باپیرانمانە و ', 'هەموو ڕۆژێک');
    await run(tester, 120);
    await shoot(tester, 'film_b3');
    await speak(tester, 24, from: 32);
    await shoot(tester, 'film_b4');

    await tester.tap(stop());
    at = 0;
    for (final next in [64, 144, 224, 320, 460]) {
      await run(tester, next - at);
      at = next;
      await shoot(tester, 'film_c${'$at'.padLeft(3, '0')}');
    }
    fake(tester).finish(sorani);
    await run(tester, 160);
    await shoot(tester, 'film_c600');
    await run(tester, 1500);
    await shoot(tester, 'film_c900');
    expect(store.notes, hasLength(7));
    await rest(tester);

    await tester.tap(back());
    at = 0;
    for (final next in [80, 160, 240, 340, 1400]) {
      await run(tester, next - at);
      at = next;
      await shoot(tester, 'film_d${'$at'.padLeft(4, '0')}');
    }
    // By itself, so that a phone left alone stays cool.
    await rest(tester);
  });

  testWidgets('a note can turn back while it opens and closes', (tester) async {
    final store = notes();
    await show(tester, FakeHome(store: store));
    await run(tester, 900);
    final message = find.text('کوردستان خاکی باپیرانمانە.');
    final place = tester.getRect(message.first);
    double height() => tester
        .getSize(
          find.ancestor(
            of: find.byType(TextField).last,
            matching: find.byType(ClipRRect),
          ),
        )
        .height;
    await tester.tap(message);
    var at = 0;
    for (final next in [80, 160, 240]) {
      await run(tester, next - at);
      at = next;
      await shoot(tester, 'film_e$at');
    }
    final open = height();
    await tester.tap(back());
    await tester.pump(const Duration(milliseconds: 16));
    // It goes on from where it was.
    expect((height() - open).abs(), lessThan(20));
    await run(tester, 80);
    await shoot(tester, 'film_f1');
    // Caught again on its way.
    await tester.tapAt(tester.getCenter(find.byType(ClipRRect).last));
    await run(tester, 1400);
    expect(fake(tester).opened, isTrue);
    await shoot(tester, 'film_f2');
    await tester.tap(back());
    await run(tester, 1400);
    expect(tester.getRect(message.first), place);
    await rest(tester);
  });

  testWidgets('starting and stopping at once leaves nothing behind', (tester) async {
    final store = notes();
    await show(tester, FakeHome(store: store));
    await run(tester, 700);
    for (var i = 0; i < 4; i++) {
      await tester.tap(record());
      await run(tester, 48);
      fake(tester).tape.add(.7);
      await run(tester, 32);
      await tester.tap(stop());
      await run(tester, 32);
      if (i == 0) await shoot(tester, 'film_g1');
      fake(tester).finish('');
      await run(tester, 64);
      if (i == 0) await shoot(tester, 'film_g2');
    }
    expect(fake(tester).records, 4);
    await run(tester, 1200);
    await shoot(tester, 'film_g3');
    expect(store.notes, hasLength(6));
    await rest(tester);
  });

  testWidgets('an audio file is read along its own voice', (tester) async {
    await show(tester, FakeHome(store: notes()));
    await run(tester, 700);
    final print = VoicePrint.from('a file');
    fake(tester).read(0, print);
    await run(tester, 700);
    fake(tester)
      ..read(.55, print)
      ..hear(sorani, '');
    await run(tester, 900);
    await shoot(tester, 'film_h1');
    await rest(tester);
    fake(tester).finish(sorani);
    await run(tester, 200);
    await shoot(tester, 'film_h2');
    await rest(tester);
  });

  testWidgets('the open note can be deleted and come back', (tester) async {
    final store = notes();
    await show(tester, FakeHome(store: store));
    await run(tester, 700);
    final message = find.text('هەموو ڕۆژێک خۆشترمان دەوێت.');
    await tester.tap(message);
    await run(tester, 900);
    await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.delete));
    await run(tester, 900);
    expect(store.notes, hasLength(5));
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text(Dialect.sorani.strings.undo));
    await run(tester, 900);
    expect(message, findsOneWidget);
    await rest(tester);
  });

  testWidgets('the grammar of a note is handed to the assistant that is chosen', (
    tester,
  ) async {
    final asked = <Map<Object?, Object?>>[];
    final copied = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    const channel = MethodChannel('deng/assistant');
    messenger
      ..setMockMethodCallHandler(channel, (call) async {
        asked.add(call.arguments as Map<Object?, Object?>);
        return null;
      })
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
    addTearDown(
      () => messenger
        ..setMockMethodCallHandler(channel, null)
        ..setMockMethodCallHandler(SystemChannels.platform, null),
    );
    for (final (kind, dark, size, scale) in [
      ('light', false, const Size(400, 860), 1.0),
      ('tight', true, const Size(320, 600), 1.4),
    ]) {
      for (final dialect in Dialect.values) {
        final open = note(DateTime(2026, 12, 28), textOf(dialect), dialect: dialect);
        for (final assistant in Assistant.values) {
          await show(
            tester,
            FakeHome(store: notes(), open: open),
            dark: dark,
            size: size,
            scale: scale,
          );
          await run(tester, 900);
          await tester.tap(find.text(dialect.strings.grammar));
          await run(tester, 600);
          if (assistant == Assistant.chatGpt) {
            await shoot(tester, 'grammar_${kind}_${dialect.name}');
          }
          await tester.ensureVisible(find.text(assistant.label));
          await tester.tap(find.text(assistant.label));
          await run(tester, 600);
          expect(asked.last['package'], assistant.package);
          expect(asked.last['text'], grammarPrompt(open.text, dialect));
          expect(copied.last, asked.last['text']);
          expect(find.text(assistant.label), findsNothing);
        }
      }
    }
  });

  test('a page is asked in its address only where that works', () {
    final short = grammarPrompt('سڵاو & ?', Dialect.sorani);
    final page = Assistant.claude.pageFor(short);
    expect(Uri.parse(page).queryParameters['q'], short);
    expect(Assistant.gemini.pageFor(short), Assistant.gemini.page);
    expect(Assistant.chatGpt.pageFor('سڵاو ' * 900), Assistant.chatGpt.page);
  });

  test('the link into an iPhone app has the whole question', () {
    final long = grammarPrompt('سڵاو & ?\n' * 900, Dialect.sorani);
    for (final assistant in [Assistant.chatGpt, Assistant.claude]) {
      expect(Uri.parse(assistant.linkFor(long)).queryParameters['q'], long);
    }
    expect(Assistant.gemini.linkFor(long), 'https://gemini.google.com/chat');
  });

  testWidgets(
    'an assistant that cannot be opened brings up no share menu',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MethodChannel('deng/assistant');
      messenger
        ..setMockMethodCallHandler(channel, (_) => throw PlatformException(code: 'ask'))
        ..setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
      addTearDown(
        () => messenger
          ..setMockMethodCallHandler(channel, null)
          ..setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final open = note(DateTime(2026, 12, 28), textOf(Dialect.sorani));
      await show(
        tester,
        FakeHome(store: notes(), open: open),
        size: const Size(400, 860),
      );
      await run(tester, 900);
      await tester.tap(find.text(Dialect.sorani.strings.grammar));
      await run(tester, 600);
      expect(find.text(Dialect.sorani.strings.pasteThere), findsOneWidget);
      await shoot(tester, 'grammar_iphone');
      await tester.tap(find.text(Assistant.gemini.label));
      await run(tester, 900);
      expect(
        find.widgetWithText(SnackBar, Dialect.sorani.strings.copied),
        findsOneWidget,
      );
      await rest(tester);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  test('no more than a page address can hold is put in it', () {
    expect(Assistant.claude.pageFor('سڵاو ' * 900), Assistant.claude.page);
  });

  testWidgets('searching, writing and going back', (tester) async {
    final store = notes();
    await show(tester, FakeHome(store: store));
    await run(tester, 700);
    await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.search));
    await run(tester, 600);
    await tester.enterText(find.byType(TextField), 'باپیرانمانە');
    await run(tester, 96);
    await shoot(tester, 'film_j1');
    await run(tester, 700);
    await shoot(tester, 'film_j2');
    expect(find.textContaining('ناو و'), findsNothing);
    await tester.enterText(find.byType(TextField), 'xyz');
    await run(tester, 700);
    expect(find.text(Dialect.sorani.strings.nothingFound), findsOneWidget);
    // Back ends the search first.
    await tester.binding.handlePopRoute();
    await run(tester, 700);
    expect(find.textContaining('ناو و'), findsOneWidget);

    // A new note that is typed.
    await tester.tap(find.text('هەموو ڕۆژێک خۆشترمان دەوێت.'));
    await run(tester, 900);
    await tester.tap(find.text(Dialect.sorani.strings.newNote));
    await run(tester, 120);
    await shoot(tester, 'film_k1');
    await run(tester, 900);
    await shoot(tester, 'film_k2');
    await tester.enterText(find.byType(TextField), 'سڵاو');
    await run(tester, 700);
    await shoot(tester, 'film_k3');
    await tester.binding.handlePopRoute();
    await run(tester, 900);
    final typed = store.notes.singleWhere((note) => note.text == 'سڵاو');
    expect(typed.recorded, isNull);
    await shoot(tester, 'film_k4');
    fake(tester).focus.unfocus();
    await rest(tester);
  });

  testWidgets('the check mark ends the writing', (tester) async {
    await show(tester, FakeHome(store: notes()));
    await run(tester, 700);
    await tester.tap(find.text('هەموو ڕۆژێک خۆشترمان دەوێت.'));
    await run(tester, 700);
    await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.editText));
    await run(tester, 300);
    expect(fake(tester).focus.hasFocus, isTrue);
    // A finger stays down for a few frames.
    final finger = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel(Dialect.sorani.strings.done)),
    );
    await run(tester, 100);
    await finger.up();
    await run(tester, 100);
    expect(fake(tester).focus.hasFocus, isFalse);
  });

  testWidgets('a note in the other dialect opens before the notes turn round', (
    tester,
  ) async {
    await show(tester, FakeHome(store: notes()));
    await run(tester, 700);
    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await run(tester, 1200);
    await tester.tap(find.text(kurmanji));
    var at = 0;
    for (final next in [48, 120, 200, 900]) {
      await run(tester, next - at);
      at = next;
      await shoot(tester, 'film_n$at');
    }
    await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.strings.back));
    at = 0;
    for (final next in [120, 220, 900]) {
      await run(tester, next - at);
      at = next;
      await shoot(tester, 'film_o$at');
    }
    // Then the notes themselves cross over.
    await tester.tap(find.text('Kurmancî'));
    await run(tester, 96);
    await shoot(tester, 'film_p1');
    await rest(tester);
    expect(find.text('سۆرانی'), findsOneWidget);
    expect(find.text('Kurmancî'), findsNothing);
    // And a tap in the same place on the word brings the other one back.
    await tester.tap(find.text('سۆرانی'));
    await rest(tester);
    expect(find.text('Kurmancî'), findsOneWidget);
  });

  testWidgets('the words open out of their button', (tester) async {
    final store = notes();
    await show(tester, FakeHome(store: store));
    await run(tester, 700);
    await tester.tap(find.text(Dialect.sorani.strings.myWords));
    await run(tester, 240);
    await shoot(tester, 'film_l1');
    await run(tester, 900);
    // The keyboard waits until it is asked for.
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.enterText(find.byType(TextField), 'سلێمانی');
    await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.add));
    await run(tester, 80);
    await shoot(tester, 'film_l2');
    await run(tester, 700);
    expect(store.words.first, 'سلێمانی');
    await tester.tap(find.bySemanticsLabel('${Dialect.sorani.strings.delete} Zagros'));
    await run(tester, 700);
    expect(store.words, isNot(contains('Zagros')));
    await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.back).last);
    await run(tester, 160);
    await shoot(tester, 'film_l3');
    await run(tester, 900);
    expect(find.byType(WordsPage), findsNothing);
    await rest(tester);
  });

  testWidgets('two hundred notes scroll, and only those in sight are built', (
    tester,
  ) async {
    final store = empty();
    for (var i = 0; i < 200; i++) {
      final text = i % 3 == 0 ? sorani : 'هەموو ڕۆژێک خۆشترمان دەوێت. $i';
      store.put(note(DateTime(2026, 11, 1 + i ~/ 7, i % 7 + 8, i % 60), text));
    }
    await show(tester, FakeHome(store: store));
    await run(tester, 900);
    expect(find.text('هەموو ڕۆژێک خۆشترمان دەوێت. 199'), findsOneWidget);
    expect(find.byType(MessageRow).evaluate().length, lessThan(24));
    await tester.fling(find.byType(ListView), const Offset(0, 900), 5000);
    await run(tester, 900);
    await shoot(tester, 'film_m1');
    await run(tester, 3000);
    // One far up opens and goes back to where it was.
    final row = find.byType(MessageRow).at(4);
    final id = tester.widget<MessageRow>(row).note.id;
    await tester.tap(find.descendant(of: row, matching: find.byType(MessageText)));
    await run(tester, 900);
    expect(fake(tester).id, id);
    await tester.tap(back());
    await run(tester, 900);
    await rest(tester);
  });

  testWidgets('with less movement everything is simply there', (tester) async {
    await show(tester, FakeHome(store: notes()), still: true);
    await run(tester, 64);
    await tester.tap(record());
    await run(tester, 64);
    fake(tester)
      ..tape.add(.8)
      ..hear(sorani, '');
    await run(tester, 64);
    await shoot(tester, 'still_live');
    await tester.tap(stop());
    fake(tester).finish(sorani);
    await run(tester, 64);
    await shoot(tester, 'still_note');
    await tester.tap(back());
    await run(tester, 64);
    await shoot(tester, 'still_home');
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('every screen fits, light and dark, large and small', (tester) async {
    for (final (kind, dark, size, scale) in [
      ('light', false, const Size(400, 860), 1.0),
      ('dark', true, const Size(400, 860), 1.0),
      ('small', false, const Size(320, 600), 1.0),
      ('large', false, const Size(400, 860), 1.4),
      ('tight', true, const Size(320, 600), 1.4),
    ]) {
      for (final dialect in Dialect.values) {
        final text = textOf(dialect), failed = dialect.strings.recordingFailed;
        final long = List.filled(9, text).join(' ');
        Note of(String text) =>
            note(DateTime(2026, 12, 28, 23, 20), text, dialect: dialect);
        for (final (name, screen) in [
          ('first', FakeHome(store: empty(), dialect: dialect)),
          ('home', FakeHome(store: notes(), dialect: dialect)),
          (
            'failed',
            FakeHome(
              store: notes(),
              dialect: dialect,
              status: Status.failed,
              error: failed,
            ),
          ),
          ('loading', FakeHome(store: notes(), dialect: dialect, status: Status.loading)),
          ('note', FakeHome(store: notes(), open: of(text))),
          ('long', FakeHome(store: notes(), open: of(long), error: failed)),
          ('live', FakeHome(store: notes(), dialect: dialect)),
          ('words', WordsPage(store: notes(), dialect: dialect)),
          ('studio', PosterStudio(text: text, dialect: dialect)),
        ]) {
          await show(tester, screen, dark: dark, size: size, scale: scale);
          await run(tester, 900);
          if (name == 'live') {
            fake(tester).record();
            await run(tester, 300);
            final said = kind == 'light' || kind == 'dark' ? text : long;
            final last = said.lastIndexOf(' ') + 1;
            fake(tester).hear(said.substring(0, last), said.substring(last));
            await speak(tester, 60);
          }
          // How the pictures look is not looked at here, only that they open.
          if (name == 'studio') {
            expect(tester.takeException(), isNull);
          } else {
            await shoot(tester, '${kind}_${name}_${dialect.name}');
          }
        }
      }
    }
  });

  test('all text can be read on what is behind it', () {
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance() + .05, b.computeLuminance() + .05);
      return x > y ? x / y : y / x;
    }

    for (final brightness in Brightness.values) {
      final bar = kurdishTheme(brightness).snackBarTheme;
      expect(contrast(bar.actionTextColor!, bar.backgroundColor!), greaterThan(4.5));
    }
    for (final tone in [Tone.sand, Tone.graphite]) {
      for (final (text, ground) in [
        (tone.ink, tone.ground),
        (tone.ink, tone.card),
        (tone.faded, tone.ground),
        (tone.faded, tone.card),
        for (final color in [tone.accent, tone.share, tone.fresh]) (tone.onAccent, color),
        (Colors.white, tone.deleteFill),
        for (final color in [
          ...[tone.share, tone.copy, tone.picture, tone.resume],
          ...[tone.fresh, tone.delete, tone.grammar],
        ])
          for (final ground in [tone.ground, tone.card]) (color, ground),
        (tone.ground, tone.ink),
        (Color.lerp(tone.ground, tone.accent, .07)!, tone.ink),
      ]) {
        expect(contrast(text, ground), greaterThan(4.5), reason: '$text on $ground');
      }
    }
  });

  test('the tape keeps even steps, however the sound comes in', () {
    final whole = Tape(), pieces = Tape();
    final sound = Float32List.fromList([
      for (var i = 0; i < 16000; i++) sin(i * .07) * (i / 16000),
    ]);
    whole.hear(sound);
    for (var at = 0; at < sound.length; at += 700) {
      pieces.hear(sound.sublist(at, min(at + 700, sound.length)));
    }
    expect(whole.levels, hasLength(Tape.rate));
    expect(pieces.levels, whole.levels);
    expect(whole.seconds.value, 1);
    whole.begin([.1, .2]);
    expect(whole.levels, [.1, .2]);
    expect(whole.seconds.value, 0);
  });

  test('a voice print survives saving, and an old note always gets the same one', () {
    final print = VoicePrint.of([for (var i = 0; i < 1000; i++) i / 1000]);
    expect(print, hasLength(VoicePrint.length));
    expect(print.first, lessThan(print.last));
    final back = VoicePrint.decode(VoicePrint.encode(print))!;
    for (final (i, level) in print.indexed) {
      expect(back[i], closeTo(level, .01));
    }
    expect(VoicePrint.of([.5]), everyElement(.5));
    expect(VoicePrint.from('a'), VoicePrint.from('a'));
    expect(VoicePrint.from('a'), isNot(VoicePrint.from('b')));
  });
}

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/theme.dart';
import 'package:deng/src/words_page.dart';

import 'home_harness.dart';

void main() {
  setUpAll(loadFonts);

  NoteStore notes([List<String>? words]) {
    final store = empty(), today = DateUtils.dateOnly(DateTime.now());
    for (final (i, text) in [
      'کوردستان خاکی باپیرانمانە و هەموو ڕۆژێک خۆشترمان دەوێت.',
      'Kurdistan welatê bav û kalên me ye û em her roj jê hez dikin.',
      'ناو و وشەکانی خۆت لێرە زیاد بکە.',
      'هەموو ڕۆژێک خۆشترمان دەوێت.',
    ].indexed) {
      store.put(note(DateTime(today.year, today.month, today.day - 1, 9 + i), text));
    }
    for (final word
        in words ??
            [
              ...['هێمن', 'دیاربەکر', 'ڕۆژاوا', 'Zagros', 'قەڵای هەولێر', 'Şêrîn'],
              ...['ئازاد', 'Zerya', 'سلێمانی', 'پەروین', 'Cizîra Botan', 'شاهۆ'],
            ]) {
      store.addWord(word);
    }
    return store;
  }

  Finder button(Dialect dialect) => find.text(dialect.strings.myWords).last;
  Finder back(Dialect dialect) => find.bySemanticsLabel(dialect.strings.back).last;

  /// A picture at each of [times], in milliseconds from now.
  Future<void> film(WidgetTester tester, String name, List<int> times) async {
    var at = 0;
    for (final time in times) {
      await run(tester, time - at);
      at = time;
      await shoot(tester, '${name}_${'$time'.padLeft(4, '0')}');
    }
  }

  /// What is on the screen now, two pixels wide for each of the layout.
  Future<Uint8List> seen(WidgetTester tester) async => (await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }))!;

  /// Where the round is in what is [seen], and how much there is of it, in rounds.
  ({Offset center, double much})? round(WidgetTester tester, Uint8List seen) {
    final color = Tone.sand.fresh, wide = tester.view.physicalSize.width ~/ 1;
    final (r, g, b) = (color.r * 255, color.g * 255, color.b * 255);
    var x = 0.0, y = 0.0, count = 0.0;
    for (var i = 0; i < seen.length; i += 4) {
      if ((seen[i] - r).abs() + (seen[i + 1] - g).abs() + (seen[i + 2] - b).abs() > 6) {
        continue;
      }
      x += i ~/ 4 % wide;
      y += i ~/ 4 ~/ wide;
      count++;
    }
    // Only words and icons in its colour are left.
    if (count < 2000) return null;
    return (center: Offset(x, y) / count / 2, much: count / (3.1416 * 54 * 54));
  }

  /// Follows the round frame by frame: there is one, and it never jumps.
  Future<void> follow(WidgetTester tester, int frames, {Offset? from}) async {
    var last = from;
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final now = round(tester, await seen(tester));
      if (now == null) continue;
      expect(now.much, inInclusiveRange(.45, 1.15), reason: 'frame $i');
      if (last != null) {
        expect((now.center - last).distance, lessThan(12), reason: 'frame $i');
      }
      last = now.center;
    }
  }

  const steps = [16, 64, 112, 160, 208, 256, 320, 400, 512, 640, 1008];

  testWidgets('the button becomes the round that adds, and back', (tester) async {
    for (final (kind, dialect, dark, words, size, scale) in [
      ('sorani', Dialect.sorani, false, null, const Size(400, 860), 1.0),
      ('dark', Dialect.kurmanji, true, null, const Size(400, 860), 1.0),
      ('none', Dialect.sorani, false, <String>[], const Size(400, 860), 1.0),
      ('tight', Dialect.kurmanji, false, null, const Size(320, 600), 1.4),
      (
        'short',
        Dialect.sorani,
        false,
        ['هێمن', 'نا', 'Zagros'],
        const Size(400, 860),
        1.0,
      ),
    ]) {
      final store = notes(words);
      await show(
        tester,
        FakeHome(store: store, dialect: dialect),
        dark: dark,
        size: size,
        scale: scale,
      );
      await run(tester, 900);
      await tester.tap(button(dialect));
      await film(tester, 'words_${kind}_in', steps);
      expect(find.byType(WordsPage), findsOneWidget);
      await tester.tap(back(dialect));
      await film(tester, 'words_${kind}_out', steps);
      expect(find.byType(WordsPage), findsNothing);
      await rest(tester);
    }
  });

  testWidgets('it ends as a page that was always there, and so does the way back', (
    tester,
  ) async {
    final store = notes();
    await show(tester, FakeHome(store: store));
    await rest(tester);
    final home = await seen(tester);
    await tester.tap(button(Dialect.sorani));
    var time = 0;
    while (tester.binding.hasScheduledFrame && time < 3000) {
      await tester.pump(const Duration(milliseconds: 16));
      time += 16;
    }
    // The last tenth of a second is too little to see.
    expect(time, inInclusiveRange(550, 850));
    final page = await seen(tester);
    await tester.binding.handlePopRoute();
    time = 0;
    while (find.byType(WordsPage).evaluate().isNotEmpty && time < 3000) {
      await tester.pump(const Duration(milliseconds: 16));
      time += 16;
    }
    expect(time, inInclusiveRange(550, 850));
    await rest(tester);
    expect(listEquals(await seen(tester), home), isTrue);
    await show(tester, WordsPage(store: store, dialect: Dialect.sorani));
    await rest(tester);
    expect(listEquals(await seen(tester), page), isTrue);
  });

  testWidgets('there is one round, which can turn round at any moment', (tester) async {
    await show(tester, FakeHome(store: notes()));
    await rest(tester);
    final home = await seen(tester);
    for (final frames in [1, 6, 11, 20, 60]) {
      await tester.tap(button(Dialect.sorani));
      await follow(tester, frames);
      final at = round(tester, await seen(tester))?.center;
      await tester.binding.handlePopRoute();
      await follow(tester, 12, from: at);
      // And once more towards the page, before it is home.
      if (frames < 60) {
        final at = round(tester, await seen(tester))?.center;
        await tester.tapAt(const Offset(58, 806));
        await follow(tester, 8, from: at);
        expect(find.byType(WordsPage), findsOneWidget);
        await tester.binding.handlePopRoute();
      }
      await run(tester, 1200);
      expect(find.byType(WordsPage), findsNothing);
    }
    await rest(tester);
    expect(listEquals(await seen(tester), home), isTrue);
  });

  testWidgets('rapid taps neither break it nor open the keyboard', (tester) async {
    await show(tester, FakeHome(store: notes()));
    await run(tester, 900);
    final at = tester.getCenter(button(Dialect.sorani));
    // Two at once, before there is a page to take the second.
    await tester.tapAt(at);
    await tester.tapAt(at);
    for (var i = 0; i < 4; i++) {
      await run(tester, 64);
      await tester.tapAt(at);
    }
    await run(tester, 1000);
    expect(find.byType(WordsPage), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.binding.handlePopRoute();
    await run(tester, 1000);
    expect(find.byType(WordsPage, skipOffstage: false), findsNothing);
    for (var i = 0; i < 9; i++) {
      await tester.binding.handlePopRoute();
      await run(tester, 80);
      await tester.tapAt(at);
      await run(tester, 48);
    }
    await run(tester, 1000);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(tester.takeException(), isNull);
    expect(find.byType(WordsPage).evaluate().length, lessThan(2));
  });

  testWidgets('the keyboard goes without dragging the words along', (tester) async {
    await show(tester, FakeHome(store: notes()));
    await rest(tester);
    final home = await seen(tester);
    await tester.tap(button(Dialect.sorani));
    await run(tester, 1000);
    await tester.tap(find.byType(TextField));
    for (var up = 0; up <= 600; up += 60) {
      tester.view.viewInsets = FakeViewPadding(bottom: up.toDouble());
      await run(tester, 16);
    }
    await run(tester, 200);
    await shoot(tester, 'words_keyboard_out_0000');
    final at = round(tester, await seen(tester))!.center;
    expect(at.dy, lessThan(560));
    await tester.tap(back(Dialect.sorani));
    var last = at;
    for (var i = 1; i < 60; i++) {
      tester.view.viewInsets = FakeViewPadding(bottom: (600 - 40.0 * i).clamp(0, 600));
      await tester.pump(const Duration(milliseconds: 16));
      if (i % 4 == 0 && i < 41) {
        await shoot(tester, 'words_keyboard_out_${'${i * 16}'.padLeft(4, '0')}');
      }
      final now = round(tester, await seen(tester));
      if (now == null) continue;
      expect((now.center - last).distance, lessThan(48));
      last = now.center;
    }
    await rest(tester);
    expect(listEquals(await seen(tester), home), isTrue);
  });

  testWidgets('it can turn round while the keyboard goes', (tester) async {
    await show(tester, FakeHome(store: notes()));
    await run(tester, 900);
    final at = tester.getCenter(button(Dialect.sorani));
    await tester.tapAt(at);
    await run(tester, 1000);
    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 600);
    await run(tester, 200);
    await tester.binding.handlePopRoute();
    Offset? last;
    for (var i = 1; i < 70; i++) {
      tester.view.viewInsets = FakeViewPadding(bottom: (600 - 30.0 * i).clamp(0, 600));
      if (i == 8) await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 16));
      final now = round(tester, await seen(tester));
      if (now == null) continue;
      if (last != null) expect((now.center - last).distance, lessThan(40), reason: '$i');
      last = now.center;
    }
    expect(find.byType(WordsPage), findsOneWidget);
    expect(
      (last! - tester.getCenter(find.byIcon(Icons.add_rounded))).distance,
      lessThan(1),
    );
  });

  testWidgets('a short list pulled aside stays inside its edges', (tester) async {
    await show(tester, FakeHome(store: notes()));
    await run(tester, 900);
    await tester.tap(button(Dialect.sorani));
    await run(tester, 1000);
    for (final (name, by) in [('up', -160.0), ('down', 160.0)]) {
      final finger = await tester.startGesture(const Offset(200, 600));
      await finger.moveBy(Offset(0, by / 4));
      await finger.moveBy(Offset(0, by));
      await run(tester, 32);
      await shoot(tester, 'words_pulled_$name');
      await finger.up();
      await run(tester, 1200);
    }
  });

  testWidgets('of two hundred words only those in sight fly', (tester) async {
    final store = notes([for (var i = 0; i < 200; i++) 'وشەی ژمارە $i']);
    await show(tester, FakeHome(store: store));
    await run(tester, 900);
    await tester.tap(button(Dialect.sorani));
    await film(tester, 'words_many_in', steps);
    expect(tester.binding.hasScheduledFrame, isFalse);
    final list = find.byType(SingleChildScrollView);
    await tester.drag(list, const Offset(0, 1200));
    await run(tester, 1200);
    expect(find.text(store.words.first).hitTestable(), findsNothing);
    expect(find.text(store.words[30]).hitTestable(), findsOneWidget);
    await shoot(tester, 'words_many_out_0000');
    await tester.tap(back(Dialect.sorani));
    await film(tester, 'words_many_out', steps);
    expect(find.byType(WordsPage), findsNothing);
    await rest(tester);
  });

  testWidgets('with less movement the page is simply there', (tester) async {
    await show(tester, FakeHome(store: notes()), still: true);
    await run(tester, 64);
    final home = await seen(tester);
    await tester.tap(button(Dialect.sorani));
    await run(tester, 32);
    expect(tester.binding.hasScheduledFrame, isFalse);
    final page = await seen(tester);
    await tester.tap(back(Dialect.sorani));
    await run(tester, 32);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.byType(WordsPage), findsNothing);
    expect(listEquals(await seen(tester), home), isTrue);
    await show(tester, WordsPage(store: notes(), dialect: Dialect.sorani), still: true);
    await run(tester, 32);
    expect(listEquals(await seen(tester), page), isTrue);
  });

  testWidgets('a screen reader finds everything once, all the way', (tester) async {
    final handle = tester.ensureSemantics();
    final strings = Dialect.sorani.strings, store = notes();
    await show(tester, FakeHome(store: store));
    await run(tester, 900);
    void once(List<String> labels, String when) {
      for (final label in labels) {
        expect(
          find.semantics.byLabel(label).evaluate(),
          hasLength(1),
          reason: '$label $when',
        );
      }
    }

    final onPage = [
      ...[strings.myWords, strings.back, strings.add, strings.wordsHelp],
      for (final word in store.words) ...[word, '${strings.delete} $word'],
    ];
    once([strings.myWords, strings.start], 'at home');
    await tester.tap(button(Dialect.sorani));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      once(onPage, 'opening, frame $i');
      expect(find.semantics.byLabel(strings.start), findsNothing);
    }
    // And where it is seen.
    final add = tester.getSemantics(find.bySemanticsLabel(strings.add));
    expect(add.rect.size, const Size(54, 54));
    await tester.tap(back(Dialect.sorani));
    for (var i = 0; i < 70; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      once([strings.myWords], 'going back, frame $i');
    }
    once([strings.myWords, strings.start], 'at home again');
    expect(find.semantics.byLabel(strings.add), findsNothing);
    handle.dispose();
  });

  testWidgets('nothing is laid out anew while they fly', (tester) async {
    await show(tester, FakeHome(store: notes()));
    await run(tester, 900);
    final print = debugPrint, laid = <String>[];
    Future<void> watch() async {
      await run(tester, 48);
      debugPrintLayouts = true;
      debugPrint = (line, {wrapWidth}) => laid.add('$line');
      await run(tester, 480);
      debugPrintLayouts = false;
      debugPrint = print;
      await run(tester, 1000);
    }

    await tester.tap(button(Dialect.sorani));
    await watch();
    await tester.tap(back(Dialect.sorani));
    await watch();
    expect(laid, isEmpty);
  });

  testWidgets('a word can be added and taken away once it is open', (tester) async {
    final store = notes([]), strings = Dialect.sorani.strings;
    await show(tester, FakeHome(store: store));
    await run(tester, 900);
    await tester.tap(button(Dialect.sorani));
    await run(tester, 1000);
    for (final word in ['هێمن', 'Zagros']) {
      await tester.enterText(find.byType(TextField), word);
      await tester.tap(find.bySemanticsLabel(strings.add));
      await run(tester, 700);
    }
    expect(store.words, ['Zagros', 'هێمن']);
    await tester.tap(find.bySemanticsLabel('${strings.delete} هێمن'));
    await run(tester, 700);
    expect(store.words, ['Zagros']);
    await shoot(tester, 'words_added');
    // The new one goes home with the round as well.
    await tester.tap(back(Dialect.sorani));
    await run(tester, 200);
    await shoot(tester, 'words_added_out');
    await run(tester, 1000);
    expect(find.byType(WordsPage), findsNothing);
    await rest(tester);
  });

  testWidgets('words there is no room for wait, until one is tapped', (tester) async {
    for (final (kind, dialect, dark, size, scale) in [
      ('light', Dialect.sorani, false, const Size(400, 860), 1.0),
      ('dark', Dialect.kurmanji, true, const Size(400, 860), 1.0),
      ('small', Dialect.sorani, false, const Size(320, 600), 1.0),
      ('tight', Dialect.kurmanji, false, const Size(320, 600), 1.4),
    ]) {
      final strings = dialect.strings;
      final store = notes([
        ...['هێمن', 'نا', 'Zagros'],
        for (var i = 10; i < 42; i++) 'nav$i',
      ]);
      await show(
        tester,
        WordsPage(store: store, dialect: dialect),
        dark: dark,
        size: size,
        scale: scale,
      );
      await rest(tester);
      expect(find.text('${strings.wordsWaiting} ${strings.wordsShort}'), findsOneWidget);
      // Too short to be used, so there is nothing to tap.
      expect(find.bySemanticsLabel('${strings.useAgain} نا'), findsNothing);
      final zagros = find.bySemanticsLabel('${strings.useAgain} Zagros');
      await tester.ensureVisible(zagros);
      await rest(tester);
      await shoot(tester, 'words_waiting_${kind}_${dialect.name}');
      await tester.tap(zagros);
      await run(tester, 900);
      expect(store.words.first, 'Zagros');
      expect(zagros, findsNothing);
      expect(find.bySemanticsLabel('${strings.useAgain} nav10'), findsOneWidget);
      await shoot(tester, 'words_used_${kind}_${dialect.name}');
      await rest(tester);
    }
  });
}

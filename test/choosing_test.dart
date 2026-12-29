import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/message.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/voice_print.dart';

import 'home_harness.dart';

/// Deleting and sharing notes from the list: with a swipe, and many at once.
void main() {
  setUpAll(loadFonts);
  final sorani = Dialect.sorani.strings;

  /// Whatever was given to the share menu.
  final shared = <String>[];
  setUp(() {
    shared.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/share'),
          (call) async {
            shared.add((call.arguments as Map)['text'] as String);
            return 'dev.fluttercommunity.plus/share/unavailable';
          },
        );
  });

  final now = DateTime.now();
  DateTime ago(int days, int hour, int minute) =>
      DateTime(now.year, now.month, now.day - days, hour, minute);

  /// Notes as people have them: short and long, in both dialects, spoken and typed.
  NoteStore notes() {
    final store = empty();
    void add(DateTime at, String text, {bool typed = false, bool kurmanji = false}) =>
        store.put(
          Note(
            id: at.toIso8601String(),
            created: at,
            dialect: kurmanji ? Dialect.kurmanji : Dialect.sorani,
            text: text,
            recorded: typed ? null : VoicePrint.from('$at'),
          ),
        );
    add(ago(64, 11, 20), 'کتێبەکە بگەڕێنەوە بۆ کتێبخانە.');
    add(
      ago(47, 18, 2),
      'Navnîşana nû: kolana sêyemîn, li pişt dibistanê.',
      kurmanji: true,
    );
    add(ago(12, 9, 30), 'وەرزش سبەی کاتژمێر حەوت.', typed: true);
    add(ago(4, 20, 14), 'Sibê bi Rojda re li ser projeyê biaxive.', kurmanji: true);
    add(ago(4, 21, 40), 'نان، شیر، هێلکە، پیاز', typed: true);
    add(ago(1, 8, 55), 'باشە.');
    add(
      ago(1, 13, 8),
      'ئەمڕۆ لەگەڵ مامۆستا قسەم کرد سەبارەت بە وتارەکە، گوتی بەشی یەکەم باشە بەڵام '
      'پێویستە بەشی دووەم کورتتر بکەمەوە و دوو سەرچاوەی نوێ زیاد بکەم پێش پێنجشەممە.',
    );
    add(
      ago(1, 19, 26),
      'Ez îro çûm bazarê û min hinek fêkî û sebze kirîn, paşê ez li mala dapîra xwe '
      'rûniştim û me heta êvarê çay vexwar.',
      kurmanji: true,
    );
    add(ago(0, 0, 5), 'بیرم بخەرەوە تەلەفون بۆ دایکم بکەم.');
    add(ago(0, 0, 12), 'سڵاو، گەیشتیتەوە ماڵەوە؟', typed: true);
    add(
      ago(0, 0, 31),
      'کۆبوونەوەکە کەوتە کاتژمێر دە، شوێنەکەی هەمان شوێنی پێشووە و پێویستە لاپتۆپەکەم '
      'لەگەڵ خۆم ببەم.',
    );
    return store;
  }

  Finder row(String id) =>
      find.byWidgetPredicate((widget) => widget is MessageRow && widget.note.id == id);
  Finder first(NoteStore store) => row(store.notes.first.id);
  Finder span(String name) => find.textContaining(name, findRichText: true);
  int chosen(WidgetTester tester) => tester
      .widgetList<MessageRow>(find.byType(MessageRow))
      .where((r) => r.chosen)
      .length;
  Finder deletes(int n, [Strings? strings]) =>
      find.bySemanticsLabel('${(strings ?? sorani).delete} $n');

  Future<void> open(
    WidgetTester tester,
    NoteStore store, {
    Dialect dialect = Dialect.sorani,
    bool still = false,
    bool dark = false,
  }) async {
    await show(
      tester,
      FakeHome(store: store, dialect: dialect),
      still: still,
      dark: dark,
    );
    await run(tester, 900);
  }

  Future<void> select(WidgetTester tester, [Strings? strings]) async {
    await tester.tap(find.bySemanticsLabel((strings ?? sorani).select));
    await run(tester, 700);
  }

  /// Pulls a message [by] pixels, in steps, and holds it there.
  Future<TestGesture> pull(WidgetTester tester, Finder row, double by) async {
    final finger = await tester.startGesture(tester.getCenter(row));
    await finger.moveBy(Offset(20 * by.sign, 0));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(Offset(by / 10, 0));
      await run(tester, 16);
    }
    return finger;
  }

  testWidgets('all messages stand in one grid', (tester) async {
    final store = notes();
    await open(tester, store);
    final rows = [
      for (final row in find.byType(MessageRow).evaluate())
        tester.getRect(find.byWidget(row.widget)),
    ];
    expect(rows.length, greaterThan(5));
    for (final rect in rows) {
      expect((rect.left, rect.right), (22, 378));
      expect(rect.height, lessThan(110));
    }
    for (final text in tester.widgetList<Text>(
      find.descendant(of: find.byType(MessageText), matching: find.byType(Text)),
    )) {
      expect(text.maxLines, 2);
    }
    await rest(tester);
  });

  for (final dialect in Dialect.values) {
    // To delete, a message goes back to where its line starts.
    final way = dialect.direction == TextDirection.rtl ? 1.0 : -1.0;
    final strings = dialect.strings;

    testWidgets('a swipe deletes one way and shares the other, ${dialect.name}', (
      tester,
    ) async {
      final store = notes(), gone = store.notes.first;
      await open(tester, store, dialect: dialect);

      // Not far enough: it springs back.
      var finger = await pull(tester, first(store), 50 * way);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
      await finger.up();
      await run(tester, 900);
      expect(store.notes, hasLength(11));
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);

      // Far enough, but taken back.
      finger = await pull(tester, first(store), 130 * way);
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(Offset(-10 * way, 0));
        await run(tester, 16);
      }
      await finger.up();
      await run(tester, 900);
      expect(store.notes, hasLength(11));

      finger = await pull(tester, first(store), -130 * way);
      await finger.up();
      await run(tester, 900);
      expect(shared, [gone.text]);
      expect(store.notes, hasLength(11));

      finger = await pull(tester, first(store), 130 * way);
      await finger.up();
      await run(tester, 900);
      expect(store.notes, hasLength(10));
      expect(row(gone.id), findsNothing);
      // For long enough to be read and reached.
      await run(tester, 5200);
      await tester.tap(find.text(strings.undo));
      await run(tester, 900);
      expect(store.notes.first.id, gone.id);
      expect(store.notes.first.recorded, gone.recorded);
      await rest(tester);
    });
  }

  testWidgets('scrolling up and down never swipes', (tester) async {
    final store = notes();
    await open(tester, store);
    final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
    final finger = await tester.startGesture(tester.getCenter(first(store)));
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(7, 14));
      await run(tester, 16);
    }
    expect(list.position.pixels, greaterThan(100));
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    await finger.up();
    await run(tester, 1500);
    expect(store.notes, hasLength(11));
  });

  testWidgets('a message goes even if the page does before it', (tester) async {
    final store = notes();
    await open(tester, store);
    final finger = await pull(tester, first(store), 130);
    await finger.up();
    await run(tester, 32);
    await tester.pumpWidget(const SizedBox());
    await run(tester, 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each quick choice shows what it is about', (tester) async {
    final store = notes();
    await open(tester, store);
    await select(tester);
    expect(find.text('0 هەڵبژێردراوە'), findsOneWidget);
    // Nothing can be deleted yet.
    await tester.tap(deletes(0), warnIfMissed: false);
    await run(tester, 200);
    expect(find.byType(AlertDialog), findsNothing);

    for (final (name, n) in [
      (sorani.today, 3),
      (sorani.yesterday, 3),
      (sorani.pastWeek, 8),
      (sorani.olderThanMonth, 2),
      (sorani.all, 11),
    ]) {
      final choice = span('$name  $n').last;
      await tester.ensureVisible(choice);
      await run(tester, 300);
      await tester.tap(choice);
      await run(tester, 900);
      expect(find.text('$n هەڵبژێردراوە'), findsOneWidget, reason: name);
      expect(deletes(n), findsOneWidget);
      expect(chosen(tester), greaterThan(0), reason: '$name is not in sight');
      await tester.tap(choice);
      await run(tester, 300);
      expect(find.text('0 هەڵبژێردراوە'), findsOneWidget);
    }

    // They add up, and a message can be left out.
    await tester.tap(span(sorani.today).last);
    await run(tester, 100);
    await tester.tap(span(sorani.yesterday).last);
    await run(tester, 900);
    expect(deletes(6), findsOneWidget);
    await tester.tap(find.byType(MessageRow).first);
    await run(tester, 300);
    expect(deletes(5), findsOneWidget);
    await rest(tester);

    // Back leaves it, and only then the app.
    await tester.binding.handlePopRoute();
    await run(tester, 1000);
    expect(deletes(5), findsNothing);
    expect(find.bySemanticsLabel(sorani.cancel), findsNothing);
    expect(find.bySemanticsLabel(sorani.start), findsOneWidget);
    expect(store.notes, hasLength(11));
    await rest(tester);
  });

  testWidgets('choices without notes are not there', (tester) async {
    final store = empty();
    store.put(note(ago(9, 10, 0), 'سڵاو'));
    await open(tester, store);
    await select(tester);
    expect(span(sorani.all), findsOneWidget);
    for (final name in [
      ...[sorani.today, sorani.yesterday, sorani.pastWeek, sorani.olderThanMonth],
    ]) {
      expect(span(name), findsNothing);
    }
    // One alone goes without a question, and with it the choosing.
    await tester.tap(find.byType(MessageRow));
    await run(tester, 200);
    await tester.tap(deletes(1));
    await run(tester, 1200);
    expect(find.byType(AlertDialog), findsNothing);
    expect(store.notes, isEmpty);
    expect(find.bySemanticsLabel(sorani.select), findsNothing);
    await tester.tap(find.text(sorani.undo));
    await run(tester, 900);
    expect(find.byType(MessageRow), findsOneWidget);
    await rest(tester);
  });

  testWidgets('many are deleted after one question, and all come back', (tester) async {
    final store = notes(), before = store.notes;
    await open(tester, store);
    // Holding a message chooses it.
    await tester.longPress(first(store));
    await run(tester, 700);
    expect(deletes(1), findsOneWidget);
    await tester.tap(span(sorani.pastWeek).last);
    await run(tester, 700);

    // In the order they were made.
    await tester.tap(find.bySemanticsLabel(sorani.share).last);
    await run(tester, 100);
    expect(shared.single.split('\n\n'), [
      for (final note in before.take(8).toList().reversed) note.text,
    ]);

    await tester.tap(deletes(8));
    await run(tester, 500);
    expect(find.text('سڕینەوەی 8 نووسین؟'), findsOneWidget);
    await tester.tap(find.text(sorani.cancel));
    await run(tester, 500);
    expect(store.notes, hasLength(11));

    await tester.tap(deletes(8));
    await run(tester, 500);
    var saves = 0;
    store.addListener(() => saves++);
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text(sorani.delete)),
    );
    await run(tester, 480);
    expect(store.notes, hasLength(3));
    expect(saves, 1);
    expect(fake(tester).deletions, [8]);
    expect(find.text('8 نووسین سڕایەوە'), findsOneWidget);
    await run(tester, 5400);
    await tester.tap(find.text(sorani.undo));
    await run(tester, 900);
    expect(saves, 2);
    expect(store.notes.map((n) => n.id), before.map((n) => n.id));
    for (final (i, note) in store.notes.indexed) {
      expect(note.recorded, before[i].recorded);
    }
    await rest(tester);
  });

  testWidgets('only what was found can be chosen', (tester) async {
    final store = notes();
    await open(tester, store);
    await tester.tap(find.bySemanticsLabel(sorani.search));
    await run(tester, 500);
    await tester.enterText(find.byType(TextField), 'ez');
    await run(tester, 700);
    final found = [
      for (final note in store.notes)
        if (note.text.toLowerCase().contains('ez')) note,
    ];
    expect(found, isNotEmpty);
    await select(tester);
    await tester.tap(span('${sorani.all}  ${found.length}').last);
    await run(tester, 500);
    expect(deletes(found.length), findsOneWidget);

    // Back goes to what was found, and then to all.
    await tester.binding.handlePopRoute();
    await run(tester, 700);
    expect(find.byType(MessageRow), findsNWidgets(found.length));
    await select(tester);
    await tester.tap(span(sorani.all).last);
    await run(tester, 300);
    await tester.tap(deletes(found.length));
    await run(tester, 1200);
    expect(store.notes, hasLength(11 - found.length));
    expect(find.text(sorani.nothingFound), findsOneWidget);
    await tester.binding.handlePopRoute();
    await run(tester, 700);
    expect(find.byType(MessageRow), findsWidgets);
    fake(tester).focus.unfocus();
    await rest(tester);
  });

  testWidgets('two hundred go as fast as three', (tester) async {
    final store = empty();
    store.putAll([
      for (var i = 0; i < 200; i++)
        note(ago(1 + i ~/ 9, 8 + i % 9, i % 60), 'هەموو ڕۆژێک خۆشترمان دەوێت. $i'),
    ]);
    await open(tester, store);
    await select(tester);
    await tester.tap(span(sorani.all).last);
    await run(tester, 500);
    expect(find.byType(MessageRow).evaluate().length, lessThan(24));
    await tester.tap(deletes(200));
    await run(tester, 500);
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text(sorani.delete)),
    );
    await run(tester, 480);
    expect(store.notes, isEmpty);
    await run(tester, 500);
    await tester.tap(find.text(sorani.undo));
    await run(tester, 900);
    expect(store.notes, hasLength(200));
    await rest(tester);
  });

  testWidgets('with less movement they are simply gone', (tester) async {
    final store = notes();
    await open(tester, store, still: true);
    await select(tester);
    await tester.tap(span(sorani.today).last);
    await run(tester, 32);
    await tester.tap(deletes(3));
    await run(tester, 400);
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text(sorani.delete)),
    );
    await run(tester, 48);
    expect(store.notes, hasLength(8));
    final finger = await pull(tester, first(store), 130);
    await finger.up();
    await run(tester, 48);
    expect(store.notes, hasLength(7));
  });

  testWidgets('pictures of the movement', (tester) async {
    final store = notes();
    Future<void> film(String name, List<int> times) async {
      var at = 0;
      for (final (i, next) in times.indexed) {
        await run(tester, next - at);
        at = next;
        await shoot(tester, 'move_$name$i');
      }
    }

    await open(tester, store);
    final finger = await pull(tester, row(store.notes[1].id), 110);
    await shoot(tester, 'move_a');
    await finger.up();
    await film('b', [48, 128, 208, 288, 600]);
    await run(tester, 600);
    await tester.tap(find.text(sorani.undo));
    await film('c', [80, 700]);
    await tester.longPress(row(store.notes[2].id));
    await film('d', [48, 112, 700]);
    await tester.tap(span(sorani.pastWeek).last);
    await film('e', [64, 600]);
    await tester.tap(deletes(8));
    await run(tester, 500);
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text(sorani.delete)),
    );
    await film('f', [96, 192, 288, 384, 464, 560, 1200]);
    await tester.tap(find.text(sorani.undo));
    await run(tester, 900);

    // One in the other dialect opens, and one is spoken and saved.
    await run(tester, 7000);
    await tester.tap(row(store.notes[3].id));
    await film('g', [64, 128, 208, 320, 900]);
    await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.strings.back));
    await film('h', [96, 208, 900]);
    fake(tester).record();
    await run(tester, 700);
    for (var i = 0; i < 40; i++) {
      fake(tester).tape.add(.2 + .7 * (i % 5) / 5);
      await run(tester, 48);
    }
    fake(tester).hear('Em sibê diçin çiyê.', '');
    await run(tester, 600);
    fake(tester).stop();
    await film('i', [0, 80, 160, 260, 400]);
    fake(tester).finish('Em sibê diçin çiyê.');
    await film('j', [120, 1200]);
    await rest(tester);
  });

  testWidgets('pictures of the list, light and dark, large and small', (tester) async {
    for (final (kind, dark, size, scale) in [
      ('light', false, const Size(400, 860), 1.0),
      ('dark', true, const Size(400, 860), 1.0),
      ('small', false, const Size(320, 600), 1.0),
      ('large', false, const Size(400, 860), 1.4),
      ('tight', true, const Size(320, 600), 1.4),
    ]) {
      for (final dialect in Dialect.values) {
        final strings = dialect.strings, name = '${kind}_${dialect.name}';
        final way = dialect.direction == TextDirection.rtl ? 1.0 : -1.0;
        final store = notes();
        Future<void> home([Note? open]) async {
          await show(
            tester,
            FakeHome(store: store, dialect: dialect, open: open),
            dark: dark,
            size: size,
            scale: scale,
          );
          await run(tester, 900);
        }

        await home();
        await shoot(tester, 'tidy_home_$name');
        await tester.drag(find.byType(ListView), const Offset(0, 230));
        await run(tester, 1500);
        await shoot(tester, 'tidy_older_$name');
        await home();
        final second = row(store.notes[1].id);
        var finger = await pull(tester, second, 60 * way);
        await shoot(tester, 'tidy_delete_$name');
        await finger.up();
        await run(tester, 900);
        finger = await pull(tester, second, -96 * way);
        await shoot(tester, 'tidy_share_$name');
        await finger.up();
        await run(tester, 900);
        await select(tester, strings);
        await shoot(tester, 'tidy_none_$name');
        await tester.ensureVisible(span(strings.pastWeek).last);
        await run(tester, 300);
        await tester.tap(span(strings.pastWeek).last);
        await run(tester, 700);
        await shoot(tester, 'tidy_week_$name');
        await tester.tap(deletes(8, strings));
        await run(tester, 600);
        await shoot(tester, 'tidy_ask_$name');
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(strings.delete),
          ),
        );
        await run(tester, 1500);
        await shoot(tester, 'tidy_undo_$name');
        await tester.tap(find.text(strings.undo));
        await run(tester, 900);
        for (final (what, open) in [
          ('short', store.notes.firstWhere((n) => n.dialect == dialect)),
          ('typed', store.notes[1]),
          ('long', store.notes[dialect == Dialect.sorani ? 4 : 3]),
        ]) {
          await home(open);
          await shoot(tester, 'tidy_${what}_$name');
        }
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}

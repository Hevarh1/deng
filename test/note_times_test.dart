import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/message.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/voice_print.dart';

import 'home_harness.dart';

/// The length and the time of day of a note, in the list and when it is open.
void main() {
  setUpAll(loadFonts);

  Note made(int hour, String text, {Duration? length, bool typed = false}) {
    final at = DateTime(2026, 1, 1, hour, 5);
    return Note(
      id: at.toIso8601String(),
      created: at,
      dialect: Dialect.sorani,
      text: text,
      recorded: typed ? null : VoicePrint.from(text),
      length: length,
    );
  }

  NoteStore three() => empty()
    ..put(made(9, 'نامە', length: const Duration(seconds: 102)))
    ..put(made(13, 'کۆن'))
    ..put(made(0, 'نووسراو', typed: true));

  Finder row(String text) =>
      find.ancestor(of: find.text(text), matching: find.byType(MessageRow));
  Finder within(String text, Type type) =>
      find.descendant(of: row(text), matching: find.byType(type));

  for (final dialect in Dialect.values) {
    testWidgets('only a voice of known length shows one, ${dialect.name}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(tester, FakeHome(store: three(), dialect: dialect));
      await run(tester, 900);
      expect(within('نامە', NoteLength), findsOneWidget);
      expect(within('کۆن', NoteLength), findsNothing);
      expect(within('نووسراو', NoteLength), findsNothing);
      expect(find.text('1:42'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(MessageRow),
          matching: find.textContaining(RegExp(r'^0:00')),
        ),
        findsNothing,
      );
      expect(find.byType(NoteTime), findsNWidgets(3));
      // A screen reader hears the words in full.
      final said = dialect.strings;
      expect(
        find.bySemanticsLabel(RegExp('9:05 ${said.beforeNoonSpoken}')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(said.voiceLength.replaceFirst('{n}', '1:42'))),
        findsOneWidget,
      );

      // The wave leads, its length follows, and the time ends the line.
      final way = dialect == Dialect.sorani ? -1 : 1;
      double middle(Type type) => tester.getCenter(within('نامە', type)).dx * way;
      expect(middle(NoteLength), lessThan(middle(NoteTime)));
      // Times end at one edge, with a length or without.
      final ends = [
        for (final text in ['نامە', 'کۆن', 'نووسراو'])
          switch (tester.getRect(within(text, NoteTime))) {
            final time => way == 1 ? time.right : time.left,
          },
      ];
      expect(ends.toSet(), hasLength(1));
      // And every row is as high as the next.
      expect({
        for (final text in ['نامە', 'کۆن', 'نووسراو']) tester.getSize(row(text)).height,
      }, hasLength(1));
      semantics.dispose();
    });
  }

  testWidgets('the open note shows the same two, and keeps them when brought back', (
    tester,
  ) async {
    final store = three();
    await show(tester, FakeHome(store: store));
    await run(tester, 900);
    for (final (text, lengths) in [('نامە', 1), ('کۆن', 0), ('نووسراو', 0)]) {
      await tester.tap(find.text(text));
      await run(tester, 1200);
      final open = find.ancestor(
        of: find.byType(TextField),
        matching: find.byType(ClipRRect),
      );
      expect(
        find.descendant(of: open, matching: find.byType(NoteLength)),
        findsNWidgets(lengths),
      );
      expect(find.descendant(of: open, matching: find.byType(NoteTime)), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.back));
      await run(tester, 1200);
    }
    await tester.tap(find.text('نامە'));
    await run(tester, 1200);
    await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.delete));
    await run(tester, 900);
    await tester.tap(find.text(Dialect.sorani.strings.undo));
    await run(tester, 900);
    expect(store.notes, hasLength(3));
    expect(
      store.notes.singleWhere((note) => note.text == 'نامە').length,
      const Duration(seconds: 102),
    );
    await rest(tester);
  });

  testWidgets('it all fits a small phone with large letters', (tester) async {
    for (final dialect in Dialect.values) {
      final store = empty()
        ..put(made(12, 'نامە', length: const Duration(hours: 10, seconds: 5)));
      await show(
        tester,
        FakeHome(store: store, dialect: dialect),
        size: const Size(320, 600),
        scale: 1.4,
      );
      await run(tester, 900);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('نامە'));
      await run(tester, 1200);
      expect(tester.takeException(), isNull);
      // Beside the long wave there is room for both, apart from each other.
      final open = find.ancestor(
        of: find.byType(TextField),
        matching: find.byType(ClipRRect),
      );
      Rect part(Type type) =>
          tester.getRect(find.descendant(of: open, matching: find.byType(type)));
      final length = part(NoteLength), time = part(NoteTime);
      expect(length.overlaps(time), isFalse, reason: dialect.name);
    }
  });

  testWidgets('a note with more words than fit opens and closes', (tester) async {
    const line = 'کوردستان خاکی باپیرانمانە.';
    final store = empty()..put(note(DateTime.now(), List.filled(30, line).join(' ')));
    await show(tester, FakeHome(store: store));
    await run(tester, 900);
    await tester.tap(find.textContaining('کوردستان').first);
    await run(tester, 1500);
    expect(tester.takeException(), isNull);
    await tester.binding.handlePopRoute();
    await run(tester, 1500);
    expect(tester.takeException(), isNull);
  });
}

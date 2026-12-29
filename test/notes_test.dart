import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/voice_print.dart';

void main() {
  late Directory dir;
  late File file;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('kurd_notes');
    file = File('${dir.path}/notes.json');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Note note(int day, String text, [Dialect dialect = Dialect.sorani]) =>
      Note(id: '$day', created: DateTime(2026, 1, day), dialect: dialect, text: text);

  test('notes are saved newest first and survive a restart', () async {
    final store = NoteStore(file)
      ..put(note(1, 'یەک'))
      ..put(note(2, 'du', Dialect.kurmanji))
      ..put(note(1, 'یەکەم'))
      ..dialect = Dialect.kurmanji;
    await store.saved;

    final reopened = NoteStore(file);
    await reopened.load();
    expect(reopened.dialect, Dialect.kurmanji);
    expect(reopened.notes.map((n) => n.text), ['du', 'یەکەم']);
    expect(reopened.notes.first.dialect, Dialect.kurmanji);
  });

  test('an emptied note is removed, and a deleted one can be put back', () async {
    final store = NoteStore(file)
      ..put(note(1, 'a'))
      ..put(note(2, 'b'))
      ..put(note(1, ' '));
    expect(store.notes.map((n) => n.text), ['b']);
    store.remove('2');
    expect(store.notes, isEmpty);
    store.put(note(2, 'b'));
    expect(store.notes, hasLength(1));
    await store.saved;
  });

  test('a damaged file is kept aside, not overwritten', () async {
    file.writeAsStringSync('{broken');
    final store = NoteStore(file);
    await store.load();
    expect(store.notes, isEmpty);
    expect(File('${file.path}.damaged').readAsStringSync(), '{broken');
  });

  test('many notes go and come back with their voices, in one go', () async {
    final store = NoteStore(file);
    final notes = [
      for (var day = 1; day <= 20; day++)
        Note(
          id: '$day',
          created: DateTime(2026, 1, day),
          dialect: Dialect.sorani,
          text: '$day',
          recorded: VoicePrint.from('$day'),
        ),
    ];
    store.putAll(notes);
    var changes = 0;
    store.addListener(() => changes++);
    store.removeAll([for (final note in notes.skip(5)) note.id]);
    expect(changes, 1);
    expect(store.notes.map((n) => n.id), ['5', '4', '3', '2', '1']);
    store.putAll(notes.skip(5));
    expect(changes, 2);
    await store.saved;
    final reopened = NoteStore(file);
    await reopened.load();
    expect(reopened.notes.map((n) => n.id), [for (var i = 20; i > 0; i--) '$i']);
    expect(reopened.notes.every((n) => n.recorded != null), isTrue);
  });

  group('days', () {
    Set<Span> spans(DateTime time, DateTime now) => {
      for (final span in Span.values)
        if (span.holds(time, now)) span,
    };

    test('end at midnight', () {
      final now = DateTime(2026, 5, 14, 0, 1);
      expect(spans(DateTime(2026, 5, 14), now), {Span.all, Span.today, Span.pastWeek});
      expect(spans(DateTime(2026, 5, 13, 23, 59), now), {
        ...{Span.all, Span.yesterday, Span.pastWeek},
      });
      expect(spans(DateTime(2026, 5, 12, 23, 59), now), {Span.all, Span.pastWeek});
    });

    test('a week is today and the six days before', () {
      final now = DateTime(2026, 3, 3, 23, 59);
      expect(spans(DateTime(2026, 2, 25), now), contains(Span.pastWeek));
      expect(spans(DateTime(2026, 2, 24, 23, 59), now), {Span.all});
      // From a phone whose clock was wrong.
      expect(spans(DateTime(2026, 3, 4), now), {Span.all});
    });

    test('a month goes back to the same day, or the last there is', () {
      bool old(DateTime time, DateTime now) => Span.olderThanMonth.holds(time, now);
      for (final day in [29, 30, 31]) {
        final now = DateTime(2026, 3, day, 12);
        expect(old(DateTime(2026, 2, 28), now), isFalse);
        expect(old(DateTime(2026, 2, 27, 23, 59), now), isTrue);
      }
      expect(old(DateTime(2025, 12, 10), DateTime(2026, 1, 10)), isFalse);
      expect(old(DateTime(2025, 12, 9, 23, 59), DateTime(2026, 1, 10)), isTrue);
      expect(old(DateTime(2028, 2, 29), DateTime(2028, 3, 31)), isFalse);
    });

    test('are counted through a change of the clock', () {
      // In Europe and America alike, one of these days has 23 or 25 hours.
      for (final month in [3, 10, 11]) {
        for (var day = 2; day <= 31; day++) {
          expect(
            daysAgo(DateTime(2026, month, day - 1, 23, 30), DateTime(2026, month, day)),
            1,
          );
        }
      }
    });
  });
}

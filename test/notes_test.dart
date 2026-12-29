import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/tape.dart';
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

  group('the time of day is in twelve hours', () {
    for (final (hour, minute, shown, morning) in [
      (0, 0, '12:00', true),
      (0, 5, '12:05', true),
      (11, 59, '11:59', true),
      (12, 0, '12:00', false),
      (12, 30, '12:30', false),
      (13, 0, '1:00', false),
      (23, 59, '11:59', false),
    ]) {
      test('at $hour:$minute', () {
        final time = DateTime(2026, 12, 29, hour, minute);
        // Each isolated: the line in the direction of the dialect, the figures
        // from left to right within it.
        expect(
          clockOf(time, Dialect.sorani),
          '\u2067\u2066$shown\u2069 ${morning ? 'پ.ن' : 'د.ن'}\u2069',
        );
        expect(
          clockOf(time, Dialect.kurmanji),
          '\u2066\u2066$shown\u2069 ${morning ? 'BN' : 'PN'}\u2069',
        );
        expect(
          spokenClockOf(time, Dialect.sorani),
          '$shown ${morning ? 'پێش نیوەڕۆ' : 'دوای نیوەڕۆ'}',
        );
        expect(
          spokenClockOf(time, Dialect.kurmanji),
          '$shown ${morning ? 'berî nîvro' : 'piştî nîvro'}',
        );
      });
    }
  });

  test('the length of a voice is never none', () {
    for (final (milliseconds, shown) in [
      (0, '0:01'),
      (200, '0:01'),
      (7000, '0:07'),
      (59600, '0:59'),
      (60000, '1:00'),
      (102000, '1:42'),
      (725000, '12:05'),
      (3599000, '59:59'),
      (3599999, '59:59'),
      (3600000, '1:00:00'),
      (3725000, '1:02:05'),
    ]) {
      expect(lengthOf(Duration(milliseconds: milliseconds)), shown);
    }
  });

  Note voiced(String text, Duration? length) => Note(
    id: '1',
    created: DateTime(2026, 1, 1),
    dialect: Dialect.sorani,
    text: text,
    recorded: VoicePrint.from('1'),
    length: length,
  );

  Future<NoteStore> again(NoteStore store) async {
    await store.saved;
    final reopened = NoteStore(file);
    await reopened.load();
    return reopened;
  }

  test('the length is kept with a note, also when only it is new', () async {
    final store = NoteStore(file)..put(voiced('a', const Duration(milliseconds: 1234)));
    var reopened = await again(store);
    expect(reopened.notes.single.length, const Duration(milliseconds: 1234));
    var changes = 0;
    store.addListener(() => changes++);
    store.put(voiced('a', const Duration(milliseconds: 1234)));
    expect(changes, 0, reason: 'nothing new, nothing written');
    store.put(voiced('a', const Duration(seconds: 9)));
    expect(changes, 1);
    reopened = await again(store);
    expect(reopened.notes.single.length, const Duration(seconds: 9));
  });

  test('a note from before lengths were kept loads and saves as it was', () async {
    final store = NoteStore(file)..put(voiced('a', null));
    await store.saved;
    final before = file.readAsStringSync();
    expect(before, isNot(contains('"length"')));
    final reopened = await again(store);
    expect(reopened.notes.single.length, isNull);
    expect(reopened.notes.single.recorded, isNotNull);
    reopened.dialect = reopened.dialect;
    await reopened.saved;
    expect(file.readAsStringSync(), before);
  });

  test('a length that makes no sense is no length', () {
    for (final length in [0, -5, 1.5, '12', null]) {
      final note = Note.fromJson({...voiced('a', null).toJson(), 'length': length});
      expect(note.length, isNull, reason: '$length');
    }
  });

  test('the tape knows how long what it heard is', () {
    final tape = Tape()..begin(VoicePrint.from('before'));
    expect(tape.heard, Duration.zero);
    // Pieces that do not fit its steps.
    for (var i = 0; i < 10; i++) {
      tape.hear(Float32List(1600 + 7));
    }
    expect(tape.heard, const Duration(microseconds: 16070 * 1000000 ~/ 16000));
    tape.begin();
    expect(tape.heard, Duration.zero);
    tape.dispose();
  });
}

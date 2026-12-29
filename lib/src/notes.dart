import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' show TextDirection;

import 'package:flutter/foundation.dart';

import 'dialect.dart';
import 'voice_print.dart';

class Note {
  const Note({
    required this.id,
    required this.created,
    required this.dialect,
    required this.text,
    this.recorded,
    this.length,
  });

  Note.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      created = DateTime.parse(json['created'] as String),
      dialect = Dialect.fromCode(json['dialect']),
      text = json['text'] as String,
      recorded = VoicePrint.decode(json['voice']),
      length = switch (json['length']) {
        final int ms when ms > 0 => Duration(milliseconds: ms),
        _ => null,
      };

  final String id;
  final DateTime created;
  final Dialect dialect;
  final String text;

  /// The shape of the voice it was made from; null if none was kept.
  final List<double>? recorded;

  /// How long that voice is; null if it was typed, or saved before this was kept.
  final Duration? length;

  /// For pictures, which always have one: a typed note gets a voice of its own.
  List<double> get voice => recorded ?? voiceOf(id);
  static List<double> voiceOf(String id) => VoicePrint.from(id);

  Map<String, dynamic> toJson() => {
    'id': id,
    'created': created.toIso8601String(),
    'dialect': dialect.code,
    'text': text,
    if (recorded case final recorded?) 'voice': VoicePrint.encode(recorded),
    if (length case final length?) 'length': length.inMilliseconds,
  };
}

/// The saved notes and the user's own words, both newest first, and the last
/// dialect used. Kept in one file
/// on the phone.
class NoteStore extends ChangeNotifier {
  NoteStore(this._file);

  final File _file;
  List<Note> _notes = [];
  List<String> _words = [];
  Dialect _dialect = Dialect.sorani;
  Future<void> _writing = Future.value();

  List<Note> get notes => List.unmodifiable(_notes);
  List<String> get words => List.unmodifiable(_words);
  Dialect get dialect => _dialect;

  Future<void> load() async {
    if (!await _file.exists()) return;
    try {
      final json = jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
      _dialect = Dialect.fromCode(json['dialect']);
      _notes = [
        for (final note in json['notes'] as List)
          Note.fromJson(note as Map<String, dynamic>),
      ];
      _words = [...?(json['words'] as List?)?.cast<String>()];
      notifyListeners();
    } catch (e) {
      // Keep the unreadable file: the next save would otherwise replace it.
      debugPrint('Could not read the notes: $e');
      await _file.rename('${_file.path}.damaged');
    }
  }

  set dialect(Dialect value) {
    _dialect = value;
    _save();
  }

  Note? find(String id) => _notes.where((note) => note.id == id).firstOrNull;

  /// Adds the note, or replaces the one with its id. An empty note is removed.
  void put(Note note) {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (note.text.trim().isEmpty) {
      if (index < 0) return;
      _notes.removeAt(index);
    } else if (index < 0) {
      _notes.add(note);
      _notes.sort((a, b) => b.created.compareTo(a.created));
    } else {
      final old = _notes[index];
      if (old.text == note.text && old.length == note.length) return;
      _notes[index] = note;
    }
    _save();
  }

  void remove(String id) => removeAll([id]);

  /// Removes them all at once, and writes the file once.
  void removeAll(Iterable<String> ids) {
    final gone = ids.toSet();
    _notes.removeWhere((n) => gone.contains(n.id));
    _save();
  }

  /// Brings deleted notes back, and writes the file once.
  void putAll(Iterable<Note> notes) {
    final back = {for (final note in notes) note.id: note};
    _notes = [
      for (final note in _notes)
        if (!back.containsKey(note.id)) note,
      ...back.values,
    ]..sort((a, b) => b.created.compareTo(a.created));
    _save();
  }

  /// Adds a word or name for the recognizer to listen for. Returns whether there
  /// was anything to add.
  bool addWord(String text) {
    final word = text
        .replaceAll(RegExp(r'''[.,،؛:;!?؟"“”«»()\[\]]'''), ' ')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    if (word.isEmpty) return false;
    _words
      ..remove(word)
      ..insert(0, word);
    _save();
    return true;
  }

  void removeWord(String word) {
    _words.remove(word);
    _save();
  }

  /// Completes when every change so far is on disk.
  Future<void> get saved => _writing;

  void _save() {
    notifyListeners();
    final json = jsonEncode({'dialect': _dialect.code, 'words': _words, 'notes': _notes});
    _writing = _writing.then((_) async {
      try {
        final partial = File('${_file.path}.part');
        await partial.writeAsString(json, flush: true);
        await partial.rename(_file.path);
      } catch (e) {
        debugPrint('Could not save the notes: $e');
      }
    });
  }
}

/// How many calendar days before [now] it was, on the clock of the phone. Counted
/// in days of 24 hours, which those with a change of the clock are not.
int daysAgo(DateTime time, DateTime now) {
  final (from, to) = (time.toLocal(), now.toLocal());
  return DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}

/// The notes that can be chosen together.
enum Span {
  all,
  today,
  yesterday,
  pastWeek,
  olderThanMonth;

  /// Whether a note of [time] is one of them.
  bool holds(DateTime time, DateTime now) => switch (this) {
    all => true,
    today => daysAgo(time, now) == 0,
    yesterday => daysAgo(time, now) == 1,
    pastWeek => switch (daysAgo(time, now)) {
      >= 0 && < 7 => true,
      _ => false,
    },
    olderThanMonth => daysAgo(time, now) > daysAgo(_monthBefore(now.toLocal()), now),
  };

  String name(Strings strings) => switch (this) {
    all => strings.all,
    today => strings.today,
    yesterday => strings.yesterday,
    pastWeek => strings.pastWeek,
    olderThanMonth => strings.olderThanMonth,
  };

  /// The same day of the month before, or its last day if it has no such day.
  static DateTime _monthBefore(DateTime now) {
    final last = DateTime(now.year, now.month, 0);
    return DateTime(last.year, last.month, min(now.day, last.day));
  }
}

/// The day a note was made.
String dayOf(DateTime time, Strings strings) {
  return switch (daysAgo(time, DateTime.now())) {
    0 => strings.today,
    1 => strings.yesterday,
    _ => '\u2068${time.year}/${_two(time.month)}/${_two(time.day)}\u2069',
  };
}

/// The time of day in twelve hours, with the mark of the dialect. Each is kept
/// together, so that the two stay in order in a line of either direction.
String clockOf(DateTime time, Dialect dialect) {
  final strings = dialect.strings;
  final mark = time.hour < 12 ? strings.beforeNoon : strings.afterNoon;
  final line = dialect.direction == TextDirection.rtl ? '\u2067' : '\u2066';
  return '$line\u2066${_hourAndMinute(time)}\u2069 $mark\u2069';
}

/// The same with the words in full, for a screen reader.
String spokenClockOf(DateTime time, Dialect dialect) {
  final strings = dialect.strings;
  final words = time.hour < 12 ? strings.beforeNoonSpoken : strings.afterNoonSpoken;
  return '${_hourAndMinute(time)} $words';
}

String _hourAndMinute(DateTime time) =>
    '${(time.hour + 11) % 12 + 1}:${_two(time.minute)}';

/// How long a voice is, as a player shows it: 0:07, 12:05, 1:00:00. Whole
/// seconds that have passed, and never none.
String lengthOf(Duration length) {
  final all = max(1, length.inSeconds);
  final hours = all ~/ 3600, minutes = all ~/ 60 % 60, seconds = _two(all % 60);
  return hours == 0 ? '$minutes:$seconds' : '$hours:${_two(minutes)}:$seconds';
}

String _two(int n) => '$n'.padLeft(2, '0');

import 'dart:convert';

/// The text of one recording, built up from the recognizer's JSON events.
class Transcript {
  const Transcript({this.committed = '', this.partial = ''});

  /// Text that will not change until the recording ends.
  final String committed;

  /// The recognizer's current guess for the sentence being spoken.
  final String partial;

  String get text => _append(committed, partial);
  bool get isEmpty => committed.isEmpty && partial.isEmpty;

  /// Applies a JSON array of events (documented in tinyasr.h).
  Transcript apply(String eventsJson) {
    var committed = this.committed;
    var partial = this.partial;
    for (final event in jsonDecode(eventsJson) as List) {
      switch (event['type']) {
        case 'commit':
          committed = _addWords(committed, event['words'] as List);
          partial = '';
        case 'replace':
          committed = _addWords('', event['words'] as List);
          partial = '';
        case 'partial':
          partial = _addWords(
            _addWords('', event['open'] as List),
            event['tail'] as List,
          );
      }
    }
    return Transcript(committed: committed, partial: partial);
  }

  static String _addWords(String text, List words) {
    for (final word in words) {
      final value = word['text'] as String;
      text = word['join'] == true ? text + value : _append(text, value);
    }
    return text;
  }

  static String _append(String a, String b) =>
      a.isEmpty || b.isEmpty || a.endsWith('\n') ? a + b : '$a $b';
}

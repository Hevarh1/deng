import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/recognizer.dart';

void main() {
  test('words are tidied, kept once, newest first, and saved', () async {
    final dir = Directory.systemTemp.createTempSync('kurd_words');
    final file = File('${dir.path}/notes.json');
    final store = NoteStore(file)
      ..addWord('هێمن')
      ..addWord('  ڕاهول   دراڤید، ')
      ..addWord('هێمن');
    expect(store.addWord(' ؟ '), isFalse);
    expect(store.words, ['هێمن', 'ڕاهول دراڤید']);
    await store.saved;
    final reopened = NoteStore(file);
    await reopened.load();
    expect(reopened.words, store.words);
    dir.deleteSync(recursive: true);
  });

  test('notes saved before there were words still open', () async {
    final dir = Directory.systemTemp.createTempSync('kurd_words');
    final file = File('${dir.path}/notes.json')
      ..writeAsStringSync('{"dialect":"ku-Sorani","notes":[]}');
    final store = NoteStore(file);
    await store.load();
    expect(store.words, isEmpty);
    expect(file.existsSync(), isTrue);
    dir.deleteSync(recursive: true);
  });

  test('only as many words are used as the recognizer has room for', () {
    expect(favoured(['a', 'b c']), 'a - b c');
    expect(favoured([for (var i = 0; i < 50; i++) 'w$i']).split(' - '), hasLength(32));
  });
}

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
    expect(favoured(['Zagros', 'Cizîra Botan']), 'Zagros - Cizîra Botan');
    final many = [for (var i = 10; i < 60; i++) 'nav$i'];
    final (:heard, :waiting) = sortWords(many);
    expect(heard, many.take(32));
    expect(waiting, many.skip(32));
    // A name of two words needs three places, and nothing older takes the rest.
    final name = [...many.take(30), 'Cizîra Botan', 'Zagros'];
    expect(sortWords(name).waiting, ['Cizîra Botan', 'Zagros']);
  });

  test('words that are too short wait, and take no room', () {
    final many = [for (var i = 10; i < 42; i++) 'nav$i'];
    final sorted = sortWords(['نا', '2024', ...many]);
    expect(sorted.heard, many);
    expect(sorted.waiting, ['نا', '2024']);
    expect(canBeHeard('نا'), isFalse);
    expect(canBeHeard('ئا سۆران'), isTrue);
  });

  test('words from an Arabic keyboard are given in the letters of the model', () {
    expect(
      favoured(['\u0643\u0648\u0631\u062F\u064A']),
      '\u06A9\u0648\u0631\u062F\u06CC',
    );
    expect(favoured(['\u0646\u0627\u0645\u0647\u200C']), '\u0646\u0627\u0645\u06D5');
  });
}

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/pcm.dart';
import 'package:deng/src/transcript.dart';

void main() {
  test('partials are replaced, commits kept, and the final pass wins', () {
    var t = const Transcript().apply(
      '[{"type":"partial","open":[{"text":"a"}],"tail":[{"text":"b"}]}]',
    );
    expect(t.text, 'a b');
    t = t.apply(
      '[{"type":"commit","words":[{"text":"A"}]},'
      '{"type":"partial","open":[],"tail":[{"text":"c"}]}]',
    );
    expect((t.committed, t.partial, t.text), ('A', 'c', 'A c'));
    t = t.apply(
      '[{"type":"replace","words":[{"text":"A."},'
      '{"text":"\\n\\n","join":true},{"text":"C."}]}]',
    );
    expect(t.text, 'A.\n\nC.');
  });

  test('samples split across chunks are decoded correctly', () {
    final d = Pcm16Decoder();
    expect(d.decode(Uint8List.fromList([0x00, 0x40, 0x00])), [0.5]);
    expect(d.decode(Uint8List.fromList([0x80])), [-1.0]);
  });
}

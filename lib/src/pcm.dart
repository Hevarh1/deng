import 'dart:typed_data';

/// Turns a stream of little-endian 16-bit audio bytes into float samples,
/// allowing for a chunk that ends halfway through a sample.
class Pcm16Decoder {
  int? _leftover;

  Float32List decode(Uint8List bytes) {
    final leftover = _leftover;
    if (leftover != null) bytes = Uint8List.fromList([leftover, ...bytes]);
    _leftover = bytes.length.isOdd ? bytes.last : null;
    final data = ByteData.sublistView(bytes);
    final samples = Float32List(bytes.length ~/ 2);
    for (var i = 0; i < samples.length; i++) {
      samples[i] = data.getInt16(i * 2, Endian.little) / 32768;
    }
    return samples;
  }
}

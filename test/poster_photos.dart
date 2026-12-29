import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:deng/src/poster/poster.dart';

/// Photos made up for the tests, of no one and nowhere.
Future<ui.Image> makeImage(Size size, void Function(Canvas canvas, Size size) paint) {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder), size);
  return recorder.endRecording().toImage(size.width.round(), size.height.round());
}

Future<PosterPhoto> makePhoto(
  Size size,
  void Function(Canvas canvas, Size size) paint,
) async {
  final image = await makeImage(size, paint);
  return PosterPhoto(image, await LightMap.of(image));
}

void _hills(Canvas canvas, Size size, List<Color> colors) {
  canvas.drawColor(colors.first, BlendMode.src);
  for (var i = 1; i < colors.length; i++) {
    final y = size.height * (.25 + .17 * i);
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width; x += size.width / 40) {
      path.lineTo(x, y + sin(x / size.width * 7 + i * 2) * size.height * .05);
    }
    canvas.drawPath(
      path..lineTo(size.width, size.height),
      Paint()
        ..color = colors[i]
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
  }
}

/// A snowy field.
void paintBright(Canvas canvas, Size size) => _hills(canvas, size, const [
  Color(0xFFDCE9F2),
  Color(0xFFC9DAE6),
  Color(0xFFE8EEF2),
  Color(0xFFF7F8F8),
  Color(0xFFFFFFFF),
]);

/// Hills at night.
void paintDark(Canvas canvas, Size size) => _hills(canvas, size, const [
  Color(0xFF27324A),
  Color(0xFF1E2A3C),
  Color(0xFF17202E),
  Color(0xFF10161F),
  Color(0xFF0A0D12),
]);

/// A market of every colour, light and dark side by side.
void paintBusy(Canvas canvas, Size size) {
  final random = Random(2);
  canvas.drawColor(const Color(0xFF6A5A4A), BlendMode.src);
  final step = size.shortestSide / 9;
  for (var i = 0; i < 900; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        width: step * (.4 + random.nextDouble()),
        height: step * (.4 + random.nextDouble()),
      ),
      Paint()
        ..color = HSVColor.fromAHSV(
          1,
          random.nextDouble() * 360,
          .2 + random.nextDouble() * .6,
          .1 + random.nextDouble() * .9,
        ).toColor(),
    );
  }
}

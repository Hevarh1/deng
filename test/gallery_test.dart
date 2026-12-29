import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/poster/poster.dart';
import 'package:deng/src/theme.dart';

import 'home_harness.dart';

void main() {
  test('every picture has its own id and a name in both dialects', () {
    expect({for (final picture in gallery) picture.id}, hasLength(gallery.length));
    for (final picture in gallery) {
      expect(picture.sorani, matches(RegExp(r'^[\u0600-\u06FF\u200C ]+$')));
      expect(picture.kurmanji, matches(RegExp(r"^[A-Za-zÇçÊêÎîŞşÛû' ]+$")));
      // Letters that look right but are Arabic, not Kurdish.
      expect(picture.sorani, isNot(matches(RegExp('[يكىةهـ]\u200C?\$'))));
    }
    for (final shelf in Shelf.values) {
      expect(gallery.where((picture) => picture.shelf == shelf), isNotEmpty);
    }
  });

  testWidgets('every picture fills each format, and words can be read on it', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final gaps = <String>[], weak = <String>[];
      for (final picture in gallery) {
        final scenery = picture is Render ? await picture.open() : picture;
        for (final format in PosterFormat.values) {
          // A quarter of the size, which shows the same.
          final stage = scenery.stageIn(format);
          final recorder = ui.PictureRecorder();
          scenery.paint(Canvas(recorder)..scale(.25), stage);
          final width = format.size.width ~/ 4, height = format.size.height ~/ 4;
          final drawn = recorder.endRecording();
          final image = await drawn.toImage(width, height);
          drawn.dispose();
          final data = (await image.toByteData())!;
          image.dispose();
          var clear = 0;
          for (var i = 3; i < data.lengthInBytes; i += 4) {
            if (data.getUint8(i) != 255) clear++;
          }
          if (clear > 0) gaps.add('${picture.id} ${format.name} $clear');
          final (:ink, :shade, area: _) = readingFor(
            scenery: scenery,
            format: format,
            dialect: Dialect.sorani,
            page: PosterPage.blank,
          );
          final box = stage.words;
          final lights = <double>[
            for (var y = box.top ~/ 4; y < box.bottom ~/ 4; y += 3)
              for (var x = box.left ~/ 4; x < box.right ~/ 4; x += 3)
                Color.lerp(
                  Color.fromARGB(
                    255,
                    data.getUint8((y * width + x) * 4),
                    data.getUint8((y * width + x) * 4 + 1),
                    data.getUint8((y * width + x) * 4 + 2),
                  ),
                  shade.withValues(alpha: 1),
                  shade.a,
                )!.computeLuminance(),
          ]..sort();
          final own = ink.computeLuminance() + .05;
          // What is hardest to read on, but for a twentieth of it.
          final behind =
              (own > .3
                  ? lights[lights.length * 19 ~/ 20]
                  : lights[lights.length ~/ 20]) +
              .05;
          final contrast = max(own, behind) / min(own, behind);
          if (contrast < 3) {
            weak.add('${picture.id} ${format.name} ${contrast.toStringAsFixed(1)}');
          }
        }
        if (scenery is OpenRender) scenery.image.dispose();
      }
      expect(gaps, isEmpty);
      expect(weak, isEmpty);
    });
  });

  test('the rendered pictures are there, large and small, and not too heavy', () {
    var bytes = 0;
    for (final render in renders) {
      for (final path in [render.asset, render.small]) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: path);
        bytes += file.lengthSync();
        final head = file.openSync().readSync(16);
        expect(String.fromCharCodes(Uint8List.sublistView(head, 8, 12)), 'WEBP');
      }
    }
    expect(bytes, lessThan(9 << 20));
  });

  testWidgets('the whole gallery on one sheet', (tester) async {
    await tester.runAsync(() async {
      await loadFonts();
      const columns = 10, wide = 324.0, high = 405.0, gap = 20.0, foot = 64.0;
      final rows = (gallery.length / columns).ceil();
      const width = columns * (wide + gap) + gap;
      final height = rows * (high + foot + gap) + gap;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..drawRect(Offset.zero & Size(width, height), Paint()..color = Tone.sand.ground);
      for (final (i, picture) in gallery.indexed) {
        final scenery = picture is Render ? await picture.open() : picture;
        final stage = scenery.stageIn(PosterFormat.post);
        final at = Offset(
          gap + i % columns * (wide + gap),
          gap + i ~/ columns * (high + foot + gap),
        );
        canvas
          ..save()
          ..clipRRect(
            RRect.fromRectAndRadius(
              at & const Size(wide, high),
              const Radius.circular(20),
            ),
          )
          ..translate(at.dx, at.dy)
          ..scale(wide / stage.size.width);
        scenery.paint(canvas, stage);
        canvas.restore();
        final name = TextPainter(
          text: TextSpan(
            text: '${picture.sorani}\n${picture.kurmanji}',
            style: body(19, weight: 600, color: Tone.sand.ink, height: 1.4),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
        )..layout(minWidth: wide, maxWidth: wide);
        name.paint(canvas, at + const Offset(0, high + 6));
      }
      final image = await recorder.endRecording().toImage(width.round(), height.round());
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/gallery.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }, skip: shots == null);

  testWidgets('the 3D pictures with words on', (tester) async {
    await tester.runAsync(() async {
      await loadFonts();
      const text = 'کوردستان خاکی باپیرانمانە و هەموو ڕۆژێک خۆشترمان دەوێت';
      for (final render in renders) {
        final scenery = await render.open();
        for (final format in PosterFormat.values) {
          final png = await renderPoster(
            scenery: scenery,
            format: format,
            dialect: Dialect.sorani,
            pages: layOutPages(text, format, Dialect.sorani, on: scenery, wave: false),
          );
          File('$shots/words_${format.name}_${render.id}.png').writeAsBytesSync(png);
        }
      }
    });
  }, skip: shots == null);
}

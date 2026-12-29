import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/poster/poster.dart';
import 'package:deng/src/poster/word_style.dart';

import 'poster_photos.dart';

void main() {
  setUpAll(() async {
    final font = File('assets/fonts/NotoKufiArabic.ttf').readAsBytesSync();
    await (FontLoader(
      'NotoKufiArabic',
    )..addFont(Future.value(ByteData.sublistView(font)))).load();
  });

  test('long text is carried over to more images without losing a word', () {
    final words = [for (var i = 0; i < 300; i++) 'وشە$i'];
    for (final format in PosterFormat.values) {
      final pages = layOutPages(words.join(' '), format, Dialect.sorani);
      expect(pages.length, greaterThan(1));
      expect(pages.expand((p) => p.text.split(RegExp(r'\s+'))), words);
    }
    expect(layOutPages('سڵاو', PosterFormat.post, Dialect.sorani), hasLength(1));
  });

  testWidgets('every city renders at the full size of each format', (tester) async {
    await tester.runAsync(() async {
      for (final city in City.values) {
        for (final format in PosterFormat.values) {
          final png = await renderPoster(
            scenery: city,
            format: format,
            dialect: Dialect.kurmanji,
            pages: layOutPages('Bijî Kurdistan', format, Dialect.kurmanji),
          );
          // A PNG gives its width and height at bytes 16 and 20.
          final header = ByteData.sublistView(png);
          expect(
            (header.getUint32(16), header.getUint32(20)),
            (format.size.width, format.size.height),
          );
        }
      }
    });
  });

  test('the last image of a long post is not left nearly bare', () {
    final text = [for (var i = 0; i < 60; i++) 'وشەیەک'].join(' ');
    for (final format in PosterFormat.values) {
      final lengths = [
        for (final page in layOutPages(text, format, Dialect.sorani)) page.text.length,
      ];
      expect(lengths.reduce(min) / lengths.reduce(max), greaterThan(.6));
    }
    // Nor does an image end with a lone "and".
    final joined = [for (var i = 0; i < 60; i++) 'وشەیەک و'].join(' ');
    final pages = layOutPages(joined, PosterFormat.story, Dialect.sorani);
    expect(pages.length, greaterThan(1));
    for (final page in pages.take(pages.length - 1)) {
      expect(page.text.endsWith(' و'), isFalse);
    }
  });

  test('a note of some sentences stays on one image', () {
    const line = 'کوردستان خاکی باپیرانمانە و هەموو ڕۆژێک خۆشترمان دەوێت. ';
    for (final format in PosterFormat.values) {
      expect(layOutPages(line * 5, format, Dialect.sorani), hasLength(1));
    }
  });

  test('"and" is kept with the word after it', () {
    final painter = layOutPages(
      'کوردستان خاکی باپیرانمانە و هەموو ڕۆژێک خۆشترمان دەوێت',
      PosterFormat.story,
      Dialect.sorani,
    );
    expect(painter.single.fontSize, greaterThan(100));
    expect(painter.single.width, lessThanOrEqualTo(920));
  });

  testWidgets('a photo never shows an edge', (tester) async {
    await tester.runAsync(() async {
      final random = Random(1);
      for (final size in const [Size(2400, 300), Size(300, 2400), Size(900, 900)]) {
        final photo = await makePhoto(size, paintBusy);
        final whole = Offset.zero & size;
        for (final format in PosterFormat.values) {
          var moved = photo;
          for (var i = 0; i < 60; i++) {
            Offset point() =>
                Offset(random.nextDouble() * 6 - 3, random.nextDouble() * 6 - 3);
            moved = moved.pulled(format.size, point(), point(), random.nextDouble() * 7);
            for (final other in PosterFormat.values) {
              final crop = moved.crop(other.size);
              expect(whole.inflate(.01).contains(crop.topLeft), isTrue);
              expect(whole.inflate(.01).contains(crop.bottomRight), isTrue);
              expect(crop.size.aspectRatio, closeTo(other.size.aspectRatio, .001));
            }
          }
        }
      }
    });
  });

  testWidgets('a photo follows the finger and grows around it', (tester) async {
    await tester.runAsync(() async {
      final photo = await makePhoto(const Size(1600, 1200), paintBusy);
      const frame = Size(1080, 1920);
      Offset under(PosterPhoto photo, Offset at) {
        final crop = photo.crop(frame);
        return crop.topLeft + Offset(at.dx * crop.width, at.dy * crop.height);
      }

      const from = Offset(.4, .5), to = Offset(.45, .52);
      final pulled = photo.pulled(frame, from, to, 2.5);
      expect((under(photo, from) - under(pulled, to)).distance, lessThan(.01));
      expect(pulled.zoom, 2.5);
    });
  });

  testWidgets('words can be read on any photo', (tester) async {
    await tester.runAsync(() async {
      double seen(double light, Color shade) {
        final one = pow(light, 1 / 2.2).toDouble();
        final to = shade.r > .5 ? 1.0 : 0.0;
        return pow(one + (to - one) * shade.a, 2.2).toDouble();
      }

      for (final (paint, light) in [
        (paintBright, false),
        (paintDark, true),
        (paintBusy, true),
      ]) {
        final photo = await makePhoto(const Size(1600, 1200), paint);
        for (final format in PosterFormat.values) {
          for (final text in ['سڵاو', List.filled(24, 'وشەیەک').join(' ')]) {
            final page = layOutPages(text, format, Dialect.sorani, on: photo).first;
            final (:ink, :shade, :area) = readingFor(
              scenery: photo,
              format: format,
              dialect: Dialect.sorani,
              page: page,
            );
            expect(ink.computeLuminance() > .5, light, reason: '$format');
            final behind = photo.lightBehind(area, format.size);
            final own = ink.computeLuminance() + .05;
            final other = seen(light ? behind.bright : behind.dark, shade) + .05;
            expect(max(own, other) / min(own, other), greaterThan(3.4));
            expect(shade.a, lessThanOrEqualTo(.5));
          }
        }
      }
    });
  });

  testWidgets('what is saved is what was shown', (tester) async {
    final photo = (await tester.runAsync(
      () => makePhoto(const Size(1600, 1200), paintBusy),
    ))!.pulled(PosterFormat.story.size, const Offset(.5, .5), const Offset(.3, .6), 1.7);
    const style = WordStyle(offset: Offset(.05, -.1), angle: .2, scale: .8, wave: true);
    final voice = [for (var i = 0; i < 105; i++) (sin(i / 6) + 1) / 2];
    for (final (scenery, format) in [
      (photo, PosterFormat.story),
      (photo, PosterFormat.square),
      (City.duhok, PosterFormat.post),
    ]) {
      final pages = layOutPages('سڵاو کوردستان', format, Dialect.sorani, on: scenery);
      tester.view
        ..physicalSize = format.size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: RepaintBoundary(
            key: key,
            child: PosterView(
              key: UniqueKey(),
              scenery: scenery,
              format: format,
              dialect: Dialect.sorani,
              pages: pages,
              style: style,
              voice: voice,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final shown = (await (await boundary.toImage()).toByteData())!;
        final png = await renderPoster(
          scenery: scenery,
          format: format,
          dialect: Dialect.sorani,
          pages: pages,
          style: style,
          voice: voice,
        );
        final frame = await (await ui.instantiateImageCodec(png)).getNextFrame();
        final saved = (await frame.image.toByteData())!;
        expect(shown.lengthInBytes, saved.lengthInBytes);
        var different = 0;
        for (var i = 0; i < saved.lengthInBytes; i++) {
          if ((shown.getUint8(i) - saved.getUint8(i)).abs() > 6) different++;
        }
        expect(different / saved.lengthInBytes, lessThan(.002));
        // Nothing but the picture: only these parts are in the file.
        final parts = String.fromCharCodes(png);
        for (final tag in ['eXIf', 'tEXt', 'iTXt', 'zTXt']) {
          expect(parts.contains(tag), isFalse);
        }
      });
    }
  });

  // Set DENG_SHOTS to a folder to look at the results.
  final shots = Platform.environment['DENG_SHOTS'];
  testWidgets('pictures to look at', (tester) async {
    await tester.runAsync(() async {
      const medium = {
        Dialect.sorani: 'کوردستان خاکی باپیرانمانە و هەموو ڕۆژێک خۆشترمان دەوێت',
        Dialect.kurmanji: 'Kurdistan welatê bav û kalên me ye û em her roj jê hez dikin.',
      };
      const short = {Dialect.sorani: 'سڵاو کوردستان', Dialect.kurmanji: 'Bijî Kurdistan'};
      final photos = [
        await makePhoto(const Size(1600, 1200), paintBright),
        await makePhoto(const Size(1200, 1600), paintDark),
        await makePhoto(const Size(1600, 1200), paintBusy),
        await makePhoto(const Size(2400, 500), paintBusy),
        await makePhoto(const Size(500, 2400), paintBright),
      ];
      final voice = [for (var i = 0; i < 105; i++) (sin(i / 5) * sin(i * 1.7)).abs()];
      for (final dialect in Dialect.values) {
        for (final (length, text) in [
          ('1short', short[dialect]!),
          ('2medium', medium[dialect]!),
          ('3long', List.filled(5, medium[dialect]!).join(' ')),
        ]) {
          for (final format in PosterFormat.values) {
            for (final (i, scenery) in <Scenery>[...City.values, ...photos].indexed) {
              final wave = scenery is PosterPhoto && i.isEven;
              final pages = layOutPages(text, format, dialect, on: scenery, wave: wave);
              final png = await renderPoster(
                scenery: scenery,
                format: format,
                dialect: dialect,
                pages: pages,
                style: WordStyle(wave: wave),
                voice: voice,
              );
              final name = scenery is City ? scenery.name : 'photo$i';
              File(
                '$shots/pic_${format.name}_${dialect.name}_${length}_$name.png',
              ).writeAsBytesSync(png);
            }
          }
        }
      }
    });
  }, skip: shots == null);
}

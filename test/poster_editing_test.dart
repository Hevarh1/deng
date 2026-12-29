import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/moves.dart';
import 'package:deng/src/poster/gallery_page.dart';
import 'package:deng/src/poster/poster.dart';
import 'package:deng/src/poster/poster_studio.dart';
import 'package:deng/src/poster/studio_parts.dart';
import 'package:deng/src/poster/word_style.dart';
import 'package:deng/src/poster/word_tools.dart';
import 'package:deng/src/theme.dart';

import 'poster_photos.dart';

void main() {
  const long = 'کوردستان خاکی باپیرانمانە و هەموو ڕۆژێک خۆشترمان دەوێت';

  setUpAll(() async {
    for (final font in PosterFont.values) {
      final name = font.family;
      final file = name == 'Amiri' ? 'Amiri-Bold' : name;
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      await (FontLoader(name)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
    final sdk = Platform.environment['FLUTTER_ROOT'];
    final icons = File(
      '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final font = ByteData.sublistView(icons.readAsBytesSync());
      await (FontLoader('MaterialIcons')..addFont(Future.value(font))).load();
    }
  });

  PosterView shown(WidgetTester tester) =>
      tester.widgetList<PosterView>(find.byType(PosterView)).first;

  Future<void> open(
    WidgetTester tester,
    String text, {
    Dialect dialect = Dialect.sorani,
    bool dark = false,
    bool still = false,
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: kurdishTheme(dark ? Brightness.dark : Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: still),
          child: child!,
        ),
        home: PosterStudio(
          text: text,
          dialect: dialect,
          voice: [for (var i = 0; i < 105; i++) (i % 9) / 9],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// What the phone's picker answers with.
  void answer(WidgetTester tester, Future<Object?> Function() path) {
    const channel = MethodChannel('deng/photo');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) => path(),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
    );
  }

  final photoTile = find.byType(SceneryTile).first;

  /// Lets real files be read, then lets the screen settle.
  Future<void> settleFiles(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 25)));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.pumpAndSettle();
  }

  Future<void> pickPhoto(
    WidgetTester tester,
    void Function(Canvas, Size) paint, [
    Size size = const Size(1600, 1200),
  ]) async {
    final path = await tester.runAsync(() async {
      final image = await makeImage(size, paint);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('${Directory.systemTemp.createTempSync('deng').path}/photo.png');
      file.writeAsBytesSync(data!.buffer.asUint8List());
      return file.path;
    });
    answer(tester, () async => path);
    await tester.tap(photoTile);
    await settleFiles(tester);
  }

  testWidgets('words can be moved, resized, turned and reset', (tester) async {
    await open(tester, long);
    final poster = tester.getRect(find.byType(PosterView).first);
    final words = poster.topCenter + Offset(0, poster.height * .27);

    await tester.dragFrom(words, Offset(0, poster.height * .3));
    await tester.pump();
    expect(shown(tester).style.offset.dy, closeTo(.3, .02));
    expect(shown(tester).style.offset.dx, 0);

    final at = words + Offset(0, poster.height * .3);
    final one = await tester.startGesture(at - const Offset(30, 0), pointer: 7);
    final two = await tester.startGesture(at + const Offset(30, 0), pointer: 8);
    await one.moveTo(at - const Offset(0, 50));
    await two.moveTo(at + const Offset(0, 50));
    await one.up();
    await two.up();
    await tester.pump();
    expect(shown(tester).style.scale, greaterThan(1.3));
    expect(shown(tester).style.angle.abs(), greaterThan(1));

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.restart_alt));
    await tester.pumpAndSettle();
    expect(shown(tester).style, const WordStyle());
  });

  testWidgets('dragging words does not swipe, swiping beside them does', (tester) async {
    await open(tester, [for (var i = 0; i < 80; i++) 'وشەیەک'].join(' '));
    final poster = tester.getRect(find.byType(PosterView).first);
    await tester.dragFrom(
      poster.topCenter + Offset(0, poster.height * .27),
      const Offset(90, 0),
    );
    await tester.pumpAndSettle();
    expect(shown(tester).style.offset.dx, greaterThan(.1));
    await tester.tap(find.byIcon(Icons.restart_alt));
    await tester.pumpAndSettle();
    expect(find.textContaining('1/'), findsOneWidget);
    await tester.dragFrom(
      poster.bottomCenter - const Offset(100, 40),
      const Offset(250, 0),
    );
    await tester.pumpAndSettle();
    expect(shown(tester).style.offset, Offset.zero);
    expect(find.textContaining('2/'), findsOneWidget);
  });

  testWidgets('only one picture is seen, and only its words are moved', (tester) async {
    await open(tester, List.filled(12, long).join('. '));
    final strings = Dialect.sorani.strings;
    expect(find.byType(PosterView), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);
    final poster = tester.getRect(find.byType(PosterView));
    final words = poster.topCenter + Offset(0, poster.height * .27);
    await tester.dragFrom(words, Offset(0, poster.height * .3));
    await tester.pumpAndSettle();
    expect(shown(tester).style.offset.dy, closeTo(.3, .02));

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('2/4'), findsOneWidget);
    expect(find.byType(PosterView), findsOneWidget);
    expect(shown(tester).style, const WordStyle());
    // The look is shared.
    await tester.tap(find.text(strings.background));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('${strings.color} 1'));
    await tester.pumpAndSettle();
    final backdrop = shown(tester).style.backdropColor;

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(shown(tester).style.offset.dy, closeTo(.3, .02));
    expect(shown(tester).style.backdropColor, backdrop);
    // Going on while the words slide home leaves neither picture half way.
    await tester.tap(find.byIcon(Icons.restart_alt));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(shown(tester).style.offset, Offset.zero);
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(shown(tester).style.offset, Offset.zero);
    // A short text needs none of this.
    await open(tester, long);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('every tool changes the words', (tester) async {
    await open(tester, long);
    final strings = Dialect.sorani.strings;
    await tester.tap(find.byIcon(Icons.palette_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('${strings.color} 3'));
    await tester.tap(find.byIcon(Icons.format_color_fill));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('${strings.color} 1'));
    await tester.pumpAndSettle();
    expect(shown(tester).style.color, sunflower);
    expect(shown(tester).style.backdrop, Backdrop.box);
    await tester.tap(find.bySemanticsLabel(strings.lines));
    await tester.tap(find.byIcon(Icons.text_fields).last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(strings.left));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(strings.shadow));
    await tester.pumpAndSettle();
    expect(shown(tester).style.backdrop, Backdrop.lines);
    expect(shown(tester).style.align, TextAlign.left);
    expect(shown(tester).style.shadow, isTrue);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'سڵاو');
    await tester.tap(find.text(strings.done));
    await tester.pumpAndSettle();
    expect(shown(tester).pages.single.text, 'سڵاو');
    expect(tester.takeException(), isNull);
  });

  testWidgets('changes can be undone and done again', (tester) async {
    await open(tester, long);
    final strings = Dialect.sorani.strings;
    final undo = find.byIcon(Icons.undo), redo = find.byIcon(Icons.redo);
    bool can(Finder icon) =>
        tester
            .widget<IconButton>(
              find.ancestor(of: icon, matching: find.byType(IconButton)),
            )
            .onPressed !=
        null;
    expect(can(undo) || can(redo), isFalse);

    // A whole look, a move of the words made of many small steps, and a format.
    await tester.tap(find.text(strings.looks));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('${strings.looks} 2'));
    await tester.pumpAndSettle();
    final look = shown(tester).style;
    expect(look.font, PosterFont.marhey);
    final poster = tester.getRect(find.byType(PosterView).first);
    final hand = await tester.startGesture(
      poster.topCenter + Offset(0, poster.height * .27),
    );
    for (var i = 0; i < 8; i++) {
      await hand.moveBy(const Offset(0, 12));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await hand.up();
    await tester.pumpAndSettle();
    final moved = shown(tester).style;
    expect(moved.offset.dy, greaterThan(.1));
    await tester.tap(find.text(strings.story));
    await tester.pumpAndSettle();

    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(shown(tester).format, PosterFormat.post);
    expect(shown(tester).style, moved);
    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(shown(tester).style, look);
    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(shown(tester).style, const WordStyle());
    expect(can(undo), isFalse);
    for (var i = 0; i < 3; i++) {
      await tester.tap(redo);
      await tester.pumpAndSettle();
    }
    expect(shown(tester).style, moved);
    expect(shown(tester).format, PosterFormat.story);
    expect(can(redo), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tap on the words opens them, a drag does not', (tester) async {
    await open(tester, long);
    final poster = tester.getRect(find.byType(PosterView).first);
    final words = poster.topCenter + Offset(0, poster.height * .27);
    await tester.dragFrom(words, const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    await tester.tapAt(words + const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    await tester.tap(find.text(Dialect.sorani.strings.cancel));
    await tester.pumpAndSettle();
    await tester.tapAt(poster.bottomCenter - const Offset(0, 20));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('every picture can be chosen in the gallery', (tester) async {
    for (final dialect in Dialect.values) {
      await open(tester, long, dialect: dialect, size: const Size(320, 600));
      final ids = {for (final picture in gallery) picture.id};
      expect(ids, hasLength(gallery.length));
      await tester.tap(find.bySemanticsLabel(dialect.strings.allPictures));
      await settleFiles(tester);
      final scroll = find
          .descendant(of: find.byType(GalleryPage), matching: find.byType(Scrollable))
          .last;
      final last = gallery.last;
      final tile = find.descendant(
        of: find.byType(GalleryPage),
        matching: find.byWidgetPredicate((w) => w is SceneryTile && w.scenery == last),
      );
      await tester.scrollUntilVisible(tile, 300, scrollable: scroll);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await settleFiles(tester);
      expect(find.byType(GalleryPage), findsNothing);
      expect(switch (shown(tester).scenery) {
        OpenRender(:final render) => render.id,
        final GalleryPicture picture => picture.id,
        _ => null,
      }, last.id);
      // The row has moved to it.
      expect(
        find.byWidgetPredicate(
          (w) => w is SceneryTile && w.chosen && w.name == last.nameIn(dialect),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a photo can be picked, moved apart from the words, and left', (
    tester,
  ) async {
    await open(tester, long);
    expect(shown(tester).scenery, City.erbil);

    answer(tester, () async => null);
    await tester.tap(photoTile);
    await tester.pumpAndSettle();
    expect(shown(tester).scenery, City.erbil);

    await pickPhoto(tester, paintBusy);
    PosterPhoto photo() => shown(tester).scenery as PosterPhoto;
    final before = photo();
    final poster = tester.getRect(find.byType(PosterView).first);
    Offset at(double x, double y) =>
        poster.topLeft + Offset(poster.width * x, poster.height * y);

    // Beside the words: the photo, and only that.
    await tester.dragFrom(at(.5, .2), Offset(poster.width * .1, 0));
    await tester.pumpAndSettle();
    expect(photo().focus.dx, lessThan(before.focus.dx));
    expect(shown(tester).style.offset, Offset.zero);

    // On the words: the words, and only those.
    final moved = photo();
    await tester.dragFrom(at(.5, .7), Offset(0, -poster.height * .2));
    await tester.pumpAndSettle();
    expect(shown(tester).style.offset.dy, closeTo(-.2, .02));
    expect(photo(), moved);

    // Two fingers beside the words.
    final one = await tester.startGesture(at(.4, .12), pointer: 7);
    final two = await tester.startGesture(at(.6, .12), pointer: 8);
    await one.moveTo(at(.2, .12));
    await two.moveTo(at(.8, .12));
    await tester.pump();
    expect(shown(tester).grip, Grip.photo);
    await one.up();
    await two.up();
    await tester.pumpAndSettle();
    expect(shown(tester).grip, isNull);
    expect(photo().zoom, greaterThan(1.8));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);

    // A city, and back to the photo as it was, without asking again.
    final kept = photo();
    answer(tester, () async => fail('Asked for a photo that is there'));
    await tester.tap(
      find.byWidgetPredicate((w) => w is Pressable && w.label == City.erbil.sorani),
    );
    await tester.pumpAndSettle();
    expect(shown(tester).scenery, City.erbil);
    await tester.tap(photoTile);
    await tester.pumpAndSettle();
    expect(photo(), kept);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a photo that cannot be read is said so', (tester) async {
    await open(tester, long);
    answer(tester, () async => throw PlatformException(code: 'photo'));
    await tester.tap(photoTile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(Dialect.sorani.strings.photoFailed), findsOneWidget);
    expect(shown(tester).scenery, City.erbil);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('pages can still be swiped over a photo', (tester) async {
    await open(tester, [for (var i = 0; i < 80; i++) 'وشەیەک'].join(' '));
    await pickPhoto(tester, paintDark);
    final strings = Dialect.sorani.strings;
    double page() => tester.widget<PageView>(find.byType(PageView)).controller!.page!;
    final poster = tester.getRect(find.byType(PosterView).first);
    final beside = poster.topCenter + Offset(0, poster.height * .15);
    await tester.dragFrom(beside, const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(page(), 0);
    await tester.tap(find.text(strings.color));
    await tester.pumpAndSettle();
    await tester.dragFrom(beside, const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(page(), 1);
  });

  testWidgets('everything can be interrupted, and comes to rest', (tester) async {
    await open(tester, long);
    final strings = Dialect.sorani.strings;
    for (final name in [strings.story, strings.square, strings.post, strings.story]) {
      await tester.tap(find.text(name));
      await tester.pump(const Duration(milliseconds: 90));
    }
    for (final tool in [
      Icons.palette_outlined,
      Icons.text_fields,
      Icons.image_outlined,
    ]) {
      await tester.tap(find.byIcon(tool).last);
      await tester.pump(const Duration(milliseconds: 70));
    }
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(
      tester.getSize(find.byType(PosterView).first).aspectRatio,
      closeTo(1080 / 1920, .01),
    );
    // Leaving in the middle of a change.
    await tester.tap(find.text(strings.post));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing moves by itself when movement is off', (tester) async {
    await open(tester, long, still: true);
    await tester.tap(find.text(Dialect.sorani.strings.story));
    await tester.pump();
    await tester.pump();
    expect(
      tester.getSize(find.byType(PosterView).first).aspectRatio,
      closeTo(1080 / 1920, .01),
    );
  });

  testWidgets('the studio fits a small phone with large letters', (tester) async {
    for (final dialect in Dialect.values) {
      for (final (size, scale) in const [(Size(320, 600), 1.0), (Size(320, 600), 1.4)]) {
        await open(tester, long, dialect: dialect, size: size, textScale: scale);
        for (final tool in [
          Icons.palette_outlined,
          Icons.format_color_fill,
          Icons.text_fields,
          Icons.style_outlined,
          Icons.image_outlined,
        ]) {
          await tester.tap(find.byIcon(tool).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$dialect $scale $tool');
        }
        await pickPhoto(tester, paintBright);
        expect(tester.takeException(), isNull);
        final handle = tester.ensureSemantics();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      }
    }
  });

  // Set DENG_SHOTS to a folder to look at the results.
  final shots = Platform.environment['DENG_SHOTS'];
  testWidgets('styled words are drawn', (tester) async {
    await tester.runAsync(() async {
      for (final (i, style) in const [
        WordStyle(
          backdrop: Backdrop.box,
          backdropColor: sunflower,
          offset: Offset(0, .2),
        ),
        WordStyle(
          backdrop: Backdrop.lines,
          align: TextAlign.right,
          angle: -.15,
          font: PosterFont.vazirmatn,
        ),
        WordStyle(color: sunflower, shadow: true, scale: 1.2, offset: Offset(0, .35)),
      ].indexed) {
        final png = await renderPoster(
          scenery: City.values[i],
          format: PosterFormat.story,
          dialect: Dialect.sorani,
          pages: layOutPages(long, PosterFormat.story, Dialect.sorani, font: style.font),
          style: style,
        );
        expect(png.length, greaterThan(1000));
        if (shots != null) File('$shots/edit$i.png').writeAsBytesSync(png);
      }
    });
  });

  testWidgets('the studio to look at', (tester) async {
    Future<void> shoot(String name) async {
      await tester.runAsync(() async {
        final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
        final image = await layer.toImage(
          Offset.zero & tester.view.physicalSize,
          pixelRatio: .5,
        );
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    for (final dark in [false, true]) {
      final look = dark ? 'dark' : 'light';
      final strings = (dark ? Dialect.kurmanji : Dialect.sorani).strings;
      await open(
        tester,
        dark ? 'Kurdistan welatê bav û kalên me ye.' : long,
        dialect: dark ? Dialect.kurmanji : Dialect.sorani,
        dark: dark,
        size: const Size(400, 860),
      );
      await settleFiles(tester);
      await shoot('studio_${look}_1');
      await tester.tap(find.bySemanticsLabel(strings.allPictures));
      await settleFiles(tester);
      await shoot('studio_${look}_2_gallery');
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      Future<void> look2(String name, String tool) async {
        await tester.tap(find.text(tool));
        await settleFiles(tester);
        await shoot('studio_${look}_$name');
      }

      await look2('3_looks', strings.looks);
      await tester.tap(find.bySemanticsLabel('${strings.looks} 2'));
      await tester.pumpAndSettle();
      await look2('4_font', strings.font);
      await look2('5_color', strings.color);
      await look2('6_background', strings.background);
      await tester.tap(find.bySemanticsLabel(strings.lines));
      await tester.pumpAndSettle();
      await shoot('studio_${look}_7_lines');
      await tester.tap(find.text(strings.story));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.picture));
      await tester.pumpAndSettle();
      await pickPhoto(tester, dark ? paintDark : paintBusy);
      await shoot('studio_${look}_8_photo');
    }
    await open(tester, long, size: const Size(320, 600), textScale: 1.4);
    await shoot('studio_small');
    for (final (name, count) in [('longer', 5), ('longest', 12)]) {
      await open(tester, List.filled(count, long).join('. '), size: const Size(400, 860));
      await shoot('studio_$name');
    }
  }, skip: shots == null);
}

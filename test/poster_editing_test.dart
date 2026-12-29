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
import 'package:deng/src/poster/tool_desk.dart';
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

  final photoTile = find.byType(OwnPhotoTile);
  final ownPhoto = find.widgetWithIcon(ToolMark, Icons.add_photo_alternate_outlined);

  /// Goes back to the tools, if one of them is open.
  Future<void> close(WidgetTester tester) async {
    final check = find.descendant(
      of: find.byType(ToolHead),
      matching: find.byIcon(Icons.check),
    );
    if (check.evaluate().isEmpty) return;
    await tester.tap(check);
    await tester.pumpAndSettle();
  }

  /// Opens the tool with [icon], and one of its parts.
  Future<void> use(WidgetTester tester, IconData icon, [String? part]) async {
    await close(tester);
    await tester.tap(find.widgetWithIcon(ToolMark, icon));
    await tester.pumpAndSettle();
    if (part == null) return;
    await tester.tap(
      find.descendant(of: find.byType(StrokeTabs), matching: find.text(part)),
    );
    await tester.pumpAndSettle();
  }

  const pictures = Icons.image_outlined, looksTool = Icons.style_outlined;
  const fonts = Icons.text_fields, colors = Icons.palette_outlined;

  Future<void> reset(WidgetTester tester, Dialect dialect) async {
    await use(tester, fonts, dialect.strings.size);
    await tester.tap(find.byIcon(Icons.restart_alt));
  }

  /// Takes another size for the picture, from the menu at the top.
  Future<void> resize(WidgetTester tester, String name) async {
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
  }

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
    // From the tile where there is one, or else from the tools.
    await tester.tap(photoTile.evaluate().isEmpty ? ownPhoto : photoTile);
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
    await reset(tester, Dialect.sorani);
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
    await reset(tester, Dialect.sorani);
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
    await use(tester, colors, strings.background);
    await tester.tap(find.bySemanticsLabel('${strings.color} 1'));
    await tester.pumpAndSettle();
    final backdrop = shown(tester).style.backdropColor;

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(shown(tester).style.offset.dy, closeTo(.3, .02));
    expect(shown(tester).style.backdropColor, backdrop);
    // Going on while the words slide home leaves neither picture half way.
    await reset(tester, Dialect.sorani);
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
    await use(tester, colors);
    await tester.tap(find.bySemanticsLabel('${strings.color} 3'));
    await use(tester, colors, strings.background);
    await tester.tap(find.bySemanticsLabel('${strings.color} 1'));
    await tester.pumpAndSettle();
    expect(shown(tester).style.color, sunflower);
    expect(shown(tester).style.backdrop, Backdrop.box);
    await tester.tap(find.bySemanticsLabel(strings.lines));
    await use(tester, fonts, strings.align);
    await tester.tap(find.bySemanticsLabel(strings.left));
    await use(tester, fonts, strings.shadow);
    await tester.tap(find.byIcon(Icons.filter_drama_outlined));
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
    expect(undo, findsNothing);
    expect(redo, findsNothing);

    // A whole look, a move of the words made of many small steps, and a format.
    await use(tester, looksTool);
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
    await resize(tester, strings.story);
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
      await use(tester, pictures);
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
    await tester.tap(ownPhoto);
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
    await use(tester, pictures);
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

  testWidgets('the own photo is asked for in words, and stays in reach', (tester) async {
    for (final dialect in Dialect.values) {
      for (final (size, scale) in const [
        (Size(400, 860), 1.0),
        (Size(320, 600), 1.0),
        (Size(320, 600), 1.4),
      ]) {
        await open(tester, long, dialect: dialect, size: size, textScale: scale);
        // Among the tools, before anything is opened.
        final offered = tester.getRect(ownPhoto);
        expect(offered.width, greaterThanOrEqualTo(48));
        expect(offered.height, greaterThanOrEqualTo(48));
        expect(
          find.descendant(of: ownPhoto, matching: find.text(dialect.strings.ownPicture)),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(dialect.strings.addPhoto), findsOneWidget);
        await use(tester, pictures);
        final words = find.text(dialect.strings.addPhoto);
        expect(words, findsOneWidget);
        final place = tester.getRect(photoTile);
        expect(place.width, greaterThanOrEqualTo(92));
        // All of the words are inside it.
        final said = tester.getRect(words);
        expect(place.expandToInclude(said), place, reason: '$dialect $size $scale');
        // Beside it at least one of the gallery's pictures is there whole.
        final strip = tester.getRect(find.byType(ListView));
        expect(
          find.byType(SceneryTile).evaluate().where((element) {
            final box = element.renderObject! as RenderBox;
            final rect = box.localToGlobal(Offset.zero) & box.size;
            return rect.left >= strip.left && rect.right <= strip.right;
          }),
          isNotEmpty,
        );
        await tester.drag(find.byType(ListView), const Offset(400, 0));
        await tester.drag(find.byType(ListView), const Offset(-900, 0));
        await tester.pumpAndSettle();
        expect(tester.getRect(photoTile), place);
        final shelf = find.bySemanticsLabel(Shelf.nature.nameIn(dialect.strings));
        await tester.ensureVisible(shelf);
        await tester.pumpAndSettle();
        await tester.tap(shelf);
        await tester.pumpAndSettle();
        expect(tester.getRect(photoTile), place);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('the photo says what a tap on it will do', (tester) async {
    final strings = Dialect.sorani.strings;
    await open(tester, long);
    await use(tester, pictures);
    Finder says(String words) =>
        find.descendant(of: photoTile, matching: find.text(words));
    expect(says(strings.addPhoto), findsOneWidget);

    await pickPhoto(tester, paintBusy);
    final kept = shown(tester).scenery as PosterPhoto;
    expect(says(strings.change), findsOneWidget);
    expect(find.bySemanticsLabel(strings.changePhoto), findsOneWidget);

    await use(tester, pictures);
    expect(says(strings.change), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(City.erbil.sorani));
    await tester.pumpAndSettle();
    expect(says(strings.ownPicture), findsOneWidget);

    var asked = 0;
    answer(tester, () async {
      asked++;
      return null;
    });
    await tester.tap(photoTile);
    await tester.pumpAndSettle();
    expect((shown(tester).scenery, asked), (kept, 0));
    expect(says(strings.change), findsOneWidget);

    // Asking for another and then changing one's mind keeps the one there is.
    await tester.tap(photoTile);
    await tester.pumpAndSettle();
    expect((shown(tester).scenery, asked), (kept, 1));
    expect(find.byType(SnackBar), findsNothing);

    await pickPhoto(tester, paintDark);
    expect(shown(tester).scenery, isNot(kept));
  });

  testWidgets('a picked photo is seen in its tile, above one line', (tester) async {
    for (final dialect in Dialect.values) {
      for (final (size, scale) in const [
        (Size(400, 860), 1.0),
        (Size(320, 600), 1.0),
        (Size(320, 600), 1.4),
      ]) {
        await open(tester, long, dialect: dialect, size: size, textScale: scale);
        await pickPhoto(tester, paintBusy);
        void look(String words) {
          final tile = tester.getRect(photoTile);
          final photo = tester.getRect(
            find.descendant(of: photoTile, matching: find.byType(Thumbnail)),
          );
          final said = find.descendant(of: photoTile, matching: find.text(words));
          final reason = '$dialect $size $scale $words';
          expect(photo.height, greaterThan(tile.height * .5), reason: reason);
          expect(tile.expandToInclude(tester.getRect(said)), tile, reason: reason);
          final line = tester.renderObject<RenderParagraph>(said);
          expect(line.size.height, lessThan(30), reason: reason);
        }

        look(dialect.strings.change);
        await use(tester, pictures);
        look(dialect.strings.change);
        await tester.tap(find.bySemanticsLabel(City.erbil.nameIn(dialect)));
        await tester.pumpAndSettle();
        look(dialect.strings.ownPicture);
      }
    }
  });

  testWidgets('the gallery offers the own photo above everything', (tester) async {
    for (final dialect in Dialect.values) {
      final strings = dialect.strings;
      await open(tester, long, dialect: dialect, size: const Size(320, 600));
      var asked = 0;
      answer(tester, () async {
        asked++;
        return null;
      });
      Future<void> gallery() async {
        await use(tester, pictures);
        await tester.tap(find.bySemanticsLabel(strings.allPictures));
        await settleFiles(tester);
      }

      Finder offer(String words) => find.descendant(
        of: find.byType(GalleryPage),
        matching: find.bySemanticsLabel(words),
      );

      await gallery();
      await tester.tap(offer(strings.addPhoto));
      await tester.pumpAndSettle();
      expect((find.byType(GalleryPage).evaluate().length, asked), (0, 1));
      expect(shown(tester).scenery, City.erbil);

      await pickPhoto(tester, paintBusy);
      final kept = shown(tester).scenery;
      await use(tester, pictures);
      await tester.tap(find.bySemanticsLabel(City.erbil.nameIn(dialect)));
      await tester.pumpAndSettle();
      // From here it is another photo, not the one that waits.
      answer(tester, () async {
        asked++;
        return null;
      });
      await gallery();
      await tester.tap(offer(strings.changePhoto));
      await tester.pumpAndSettle();
      expect(asked, 2);
      expect(shown(tester).scenery, City.erbil);
      await tester.tap(photoTile);
      await tester.pumpAndSettle();
      expect((shown(tester).scenery, asked), (kept, 2));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a photo that cannot be read is said so', (tester) async {
    await open(tester, long);
    answer(tester, () async => throw PlatformException(code: 'photo'));
    await tester.tap(ownPhoto);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(Dialect.sorani.strings.photoFailed), findsOneWidget);
    expect(shown(tester).scenery, City.erbil);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('pages can still be swiped over a photo', (tester) async {
    await open(tester, [for (var i = 0; i < 80; i++) 'وشەیەک'].join(' '));
    await pickPhoto(tester, paintDark);
    double page() => tester.widget<PageView>(find.byType(PageView)).controller!.page!;
    final poster = tester.getRect(find.byType(PosterView).first);
    final beside = poster.topCenter + Offset(0, poster.height * .15);
    await tester.dragFrom(beside, const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(page(), 0);
    await use(tester, colors);
    await tester.dragFrom(beside, const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(page(), 1);
  });

  testWidgets('everything can be interrupted, and comes to rest', (tester) async {
    await open(tester, long);
    final strings = Dialect.sorani.strings;
    for (final name in [strings.story, strings.square, strings.post, strings.story]) {
      await resize(tester, name);
      await tester.pump(const Duration(milliseconds: 90));
    }
    await tester.pumpAndSettle();
    for (final tool in [colors, fonts, pictures]) {
      await tester.tap(find.widgetWithIcon(ToolMark, tool));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 70));
      // Closed again while it is still opening.
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 70));
    }
    expect(find.byType(PosterStudio), findsOneWidget);
    // In small steps, for a spring takes no large ones.
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(
      tester.getSize(find.byType(PosterView).first).aspectRatio,
      closeTo(1080 / 1920, .01),
    );
    // Leaving in the middle of a change.
    await resize(tester, strings.post);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing moves by itself when movement is off', (tester) async {
    await open(tester, long, still: true);
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text(Dialect.sorani.strings.story));
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(
      tester.getSize(find.byType(PosterView).first).aspectRatio,
      closeTo(1080 / 1920, .01),
    );
    await tester.tap(find.widgetWithIcon(ToolMark, fonts));
    await tester.pump();
    await tester.pump();
    expect(find.byType(FontTools).hitTestable(), findsOneWidget);
    expect(find.byType(ToolMark), findsNothing);
  });

  testWidgets('the studio fits a small phone with large letters', (tester) async {
    for (final dialect in Dialect.values) {
      for (final (size, scale) in const [
        (Size(320, 600), 1.0),
        (Size(320, 600), 1.4),
        (Size(320, 600), 2.0),
        (Size(360, 640), 1.4),
      ]) {
        await open(tester, long, dialect: dialect, size: size, textScale: scale);
        final strings = dialect.strings;
        final handle = tester.ensureSemantics();
        Future<void> fits(String what) async {
          expect(tester.takeException(), isNull, reason: '$dialect $scale $what');
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }

        await fits('tools');
        for (final (icon, parts) in [
          (pictures, <String>[]),
          (looksTool, <String>[]),
          (fonts, [for (final part in FontPart.values) part.nameIn(strings)]),
          (colors, [strings.words, strings.background]),
        ]) {
          await use(tester, icon);
          await fits('$icon');
          for (final part in parts) {
            await use(tester, icon, part);
            await fits(part);
          }
        }
        await close(tester);
        await tester.tap(find.byIcon(Icons.expand_more));
        await tester.pumpAndSettle();
        await fits('sizes');
        await tester.tapAt(const Offset(4, 500));
        await tester.pumpAndSettle();
        await pickPhoto(tester, paintBright);
        await fits('photo');
        handle.dispose();
      }
    }
  });

  testWidgets('a tool opens and closes without the picture moving', (tester) async {
    for (final dialect in Dialect.values) {
      for (final size in const [Size(400, 860), Size(360, 640), Size(320, 600)]) {
        await open(tester, long, dialect: dialect, size: size);
        final place = tester.getRect(find.byType(PosterView));
        final desk = tester.getRect(find.byType(ToolDesk));
        // Also half way.
        Future<void> watch() async {
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 30));
            expect(tester.getRect(find.byType(PosterView)), place);
            expect(tester.getRect(find.byType(ToolDesk)), desk);
          }
          await tester.pumpAndSettle();
        }

        for (final icon in [pictures, looksTool, fonts, colors]) {
          await tester.tap(find.widgetWithIcon(ToolMark, icon));
          await watch();
          expect(find.byType(ToolHead), findsOneWidget);
          expect(find.byType(ToolMark), findsNothing);
          expect(tester.getRect(find.byType(ToolHead)).top, greaterThan(place.bottom));
          await tester.tap(find.bySemanticsLabel(dialect.strings.done));
          await watch();
          expect(find.byType(ToolHead), findsNothing);
          expect(find.byType(ToolMark), findsNWidgets(5));
        }
      }
    }
  });

  testWidgets('going back closes the open tool, then the studio', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: kurdishTheme(Brightness.light),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PosterStudio(text: long, dialect: Dialect.sorani),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    Future<void> enter() async {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    await enter();
    await use(tester, fonts);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PosterStudio), findsOneWidget);
    expect(find.byType(ToolHead), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PosterStudio), findsNothing);

    // The arrow at the top does the same.
    await enter();
    await use(tester, colors);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(PosterStudio), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(PosterStudio), findsNothing);
  });

  testWidgets('everything there was is still in reach', (tester) async {
    for (final dialect in Dialect.values) {
      final strings = dialect.strings;
      await open(tester, long, dialect: dialect, size: const Size(360, 640));
      Finder says(String label) => find.bySemanticsLabel(label);
      WordStyle style() => shown(tester).style;
      Future<void> tap(String label) async {
        await tester.ensureVisible(says(label).last);
        await tester.pumpAndSettle();
        await tester.tap(says(label).last);
        await tester.pumpAndSettle();
      }

      for (final label in [strings.saveImage, strings.share]) {
        expect(says(label).hitTestable(), findsOneWidget);
      }
      for (final label in [strings.back, strings.editText, strings.size]) {
        expect(find.byTooltip(label).hitTestable(), findsOneWidget);
      }
      for (final format in PosterFormat.values.reversed) {
        await resize(tester, switch (format) {
          PosterFormat.post => strings.post,
          PosterFormat.square => strings.square,
          PosterFormat.story => strings.story,
        });
        await tester.pumpAndSettle();
        expect(shown(tester).format, format);
      }

      await use(tester, pictures);
      for (final shelf in ShelfNames.filled) {
        await tap(shelf.nameIn(strings));
      }
      expect(says(strings.addPhoto), findsOneWidget);
      expect(says(strings.allPictures), findsOneWidget);

      await use(tester, looksTool);
      for (var i = looks.length; i > 0; i--) {
        final tile = says('${strings.looks} $i');
        await tester.scrollUntilVisible(
          tile,
          i == looks.length ? 200 : -100,
          scrollable: find
              .descendant(of: find.byType(LookTools), matching: find.byType(Scrollable))
              .first,
        );
        await tap('${strings.looks} $i');
        expect(style().font, looks[i - 1].font);
      }

      await use(tester, fonts, strings.font);
      for (final font in PosterFont.values) {
        final tile = says('${strings.font} ${font.nameIn(dialect)}');
        await tester.scrollUntilVisible(
          tile,
          100,
          scrollable: find
              .descendant(of: find.byType(FontTools), matching: find.byType(Scrollable))
              .first,
        );
        await tap('${strings.font} ${font.nameIn(dialect)}');
        expect(style().font, font);
      }
      await use(tester, fonts, strings.align);
      for (final (label, align) in [
        (strings.left, TextAlign.left),
        (strings.right, TextAlign.right),
        (strings.centre, TextAlign.center),
      ]) {
        await tap(label);
        expect(style().align, align);
      }
      await use(tester, fonts, strings.shadow);
      for (final icon in [
        Icons.filter_drama_outlined,
        Icons.border_color_outlined,
        Icons.graphic_eq,
      ]) {
        await tester.tap(find.byIcon(icon));
        await tester.pumpAndSettle();
      }
      expect((style().shadow, style().outline, style().wave), (true, true, true));

      await settleFiles(tester);
      await use(tester, colors, strings.words);
      await tap('${strings.fromPicture} 1');
      expect(style().color, isNotNull);
      await tap(strings.automatic);
      expect(style().color, isNull);
      await tap(strings.otherColor);
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text(strings.cancel));
      await tester.pumpAndSettle();
      await use(tester, colors, strings.background);
      Slider slider() => tester.widget(find.byType(Slider));
      expect(slider().onChanged, isNull);
      await tap(strings.box);
      expect(style().backdrop, Backdrop.box);
      await tester.drag(find.byType(Slider), const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(style().opacity, isNot(const WordStyle().opacity));
      expect(says(strings.otherColor), findsOneWidget);
      await tap(strings.none);
      expect(style().backdrop, Backdrop.none);

      await use(tester, fonts, strings.size);
      await tester.drag(find.byType(Slider), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(style().scale, isNot(1));
      await tap(strings.reset);
      expect(style(), const WordStyle());

      // The photo's own tool is open as soon as there is a photo, and later again.
      await close(tester);
      await pickPhoto(tester, paintBusy);
      PosterPhoto photo() => shown(tester).scenery as PosterPhoto;
      for (final again in [false, true]) {
        if (again) {
          await close(tester);
          await tester.tap(ownPhoto);
          await tester.pumpAndSettle();
        }
        final before = photo();
        expect(find.byType(Slider), findsNWidgets(2));
        await tester.drag(find.byType(Slider).first, const Offset(30, 0));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(Slider).last, const Offset(-30, 0));
        await tester.pumpAndSettle();
        expect(photo().zoom, isNot(before.zoom));
        expect(photo().shade, isNot(before.shade));
        expect(says(strings.changePhoto), findsOneWidget);
      }
      // Undoing the photo leaves its tool.
      while (shown(tester).scenery is PosterPhoto) {
        await tester.tap(find.byIcon(Icons.undo));
        await tester.pumpAndSettle();
      }
      expect(find.byType(SceneryTile), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('what fingers can do is said for a while, and never over words', (
    tester,
  ) async {
    final strings = Dialect.sorani.strings;
    double seen() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.text(strings.moveHint),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    for (final size in const [Size(400, 860), Size(360, 640), Size(320, 600)]) {
      await open(tester, long, size: size);
      final place = tester.getRect(find.byType(PosterView));
      expect(seen(), 1);
      final hint = tester.getRect(find.text(strings.moveHint));
      expect(hint.top, greaterThan(place.top + place.height * .5));
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
      expect(seen(), 0);
      expect(tester.getRect(find.byType(PosterView)), place);

      // Moving the words is enough.
      await open(tester, long, size: size);
      final words = place.topCenter + Offset(0, place.height * .27);
      await tester.dragFrom(words, const Offset(0, 40));
      await tester.pumpAndSettle();
      expect(seen(), 0);
      expect(tester.getRect(find.byType(PosterView)), place);
    }
  });

  testWidgets('undo and redo stand together and point apart', (tester) async {
    for (final dialect in Dialect.values) {
      await open(tester, long, dialect: dialect);
      await use(tester, looksTool);
      await tester.tap(find.bySemanticsLabel('${dialect.strings.looks} 2'));
      await tester.pumpAndSettle();
      final undo = tester.getCenter(find.byIcon(Icons.undo)).dx;
      final redo = tester.getCenter(find.byIcon(Icons.redo)).dx;
      final back = tester.getCenter(find.byIcon(Icons.arrow_back)).dx;
      // Undo is on the side of going back, and both arrows turn with the language.
      expect((undo - redo).sign, (back - undo).sign);
      expect(Icons.undo.matchTextDirection && Icons.redo.matchTextDirection, isTrue);
      expect(find.byTooltip(dialect.strings.undo), findsOneWidget);
      expect(find.byTooltip(dialect.strings.redo), findsOneWidget);
    }
  });

  testWidgets('the bars of the phone cover nothing', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 40 * 3, bottom: 48 * 3);
    tester.view.viewPadding = const FakeViewPadding(top: 40 * 3, bottom: 48 * 3);
    for (final size in const [Size(400, 860), Size(360, 640), Size(320, 600)]) {
      await open(tester, long, size: size);
      final bottom = size.height - 48;
      expect(tester.getRect(find.byIcon(Icons.arrow_back)).top, greaterThan(40));
      expect(tester.getRect(find.byIcon(Icons.share)).bottom, lessThan(bottom));
      await use(tester, colors, Dialect.sorani.strings.background);
      expect(
        tester.getRect(find.bySemanticsLabel('${Dialect.sorani.strings.color} 1')).bottom,
        lessThanOrEqualTo(bottom),
      );
      expect(tester.takeException(), isNull);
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
      await tester.tap(find.byIcon(Icons.expand_more));
      await tester.pumpAndSettle();
      await shoot('studio_${look}_1_sizes');
      await tester.tap(find.text(strings.post).last);
      await tester.pumpAndSettle();
      await use(tester, pictures);
      await settleFiles(tester);
      await shoot('studio_${look}_2');
      await tester.tap(find.bySemanticsLabel(strings.allPictures));
      await settleFiles(tester);
      await shoot('studio_${look}_2_gallery');
      final shelf = Shelf.real.nameIn(strings);
      await tester.tap(find.text(shelf).hitTestable().first);
      await settleFiles(tester);
      await shoot('studio_${look}_2_real');
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      Future<void> look2(String name, IconData tool, [String? part]) async {
        await use(tester, tool, part);
        await settleFiles(tester);
        await shoot('studio_${look}_$name');
      }

      await look2('3_looks', looksTool);
      await tester.tap(find.bySemanticsLabel('${strings.looks} 2'));
      await tester.pumpAndSettle();
      for (final part in FontPart.values) {
        await look2('4_${part.name}', fonts, part.nameIn(strings));
      }
      await look2('5_color', colors, strings.words);
      await look2('6_background', colors, strings.background);
      await tester.tap(find.bySemanticsLabel(strings.lines));
      await tester.pumpAndSettle();
      await shoot('studio_${look}_7_lines');
      for (final (name, format) in [
        ('square', strings.square),
        ('story', strings.story),
      ]) {
        await resize(tester, format);
        await tester.pumpAndSettle();
        await shoot('studio_${look}_8_$name');
      }
      await close(tester);
      await pickPhoto(tester, dark ? paintDark : paintBusy);
      await shoot('studio_${look}_9_photo');
    }
    for (final (look, size, scale) in const [
      ('360', Size(360, 640), 1.0),
      ('320', Size(320, 600), 1.0),
      ('tight', Size(320, 600), 1.4),
    ]) {
      for (final dialect in Dialect.values) {
        final strings = dialect.strings;
        final name = 'small_${look}_${dialect.name}';
        await open(
          tester,
          dialect == Dialect.sorani ? long : 'Kurdistan welatê bav û kalên me ye.',
          dialect: dialect,
          size: size,
          textScale: scale,
        );
        await settleFiles(tester);
        await shoot('${name}_1');
        for (final (step, tool, part) in [
          ('2_pictures', pictures, null),
          ('3_looks', looksTool, null),
          for (final part in FontPart.values)
            ('4_${part.name}', fonts, part.nameIn(strings)),
          ('5_color', colors, strings.words),
          ('6_background', colors, strings.background),
        ]) {
          await use(tester, tool, part);
          await settleFiles(tester);
          await shoot('${name}_$step');
        }
      }
    }
    for (final (name, count) in [('longer', 5), ('longest', 12)]) {
      for (final (look, size) in const [
        ('', Size(400, 860)),
        ('_small', Size(360, 640)),
      ]) {
        await open(tester, List.filled(count, long).join('. '), size: size);
        await shoot('studio_$name$look');
      }
    }
    // With the bars of the phone.
    tester.view.padding = const FakeViewPadding(top: 40 * 3, bottom: 24 * 3);
    tester.view.viewPadding = const FakeViewPadding(top: 40 * 3, bottom: 24 * 3);
    await open(tester, long, size: const Size(400, 860));
    await shoot('studio_bars_1');
    await use(tester, fonts);
    await shoot('studio_bars_2');
  }, skip: shots == null);

  testWidgets('the own photo to look at', (tester) async {
    Future<void> shoot(String name) async {
      expect(tester.takeException(), isNull, reason: name);
      await tester.runAsync(() async {
        final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
        final image = await layer.toImage(
          Offset.zero & tester.view.physicalSize,
          pixelRatio: 2 / 3,
        );
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    for (final (look, dark, size, scale) in const [
      ('light', false, Size(400, 860), 1.0),
      ('dark', true, Size(400, 860), 1.0),
      ('small', false, Size(320, 600), 1.0),
      ('tight', true, Size(320, 600), 1.4),
    ]) {
      for (final dialect in Dialect.values) {
        final strings = dialect.strings;
        final name = '${look}_${dialect.name}';
        await open(
          tester,
          dialect == Dialect.sorani ? long : 'Kurdistan welatê bav û kalên me ye.',
          dialect: dialect,
          dark: dark,
          size: size,
          textScale: scale,
        );
        await settleFiles(tester);
        await shoot('photo_${name}_1_add');
        await use(tester, pictures);
        await tester.tap(find.bySemanticsLabel(strings.allPictures));
        await settleFiles(tester);
        await shoot('photo_${name}_2_gallery');
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        await pickPhoto(tester, paintBusy);
        await shoot('photo_${name}_3_chosen');
        await use(tester, pictures);
        await tester.tap(find.bySemanticsLabel(City.erbil.nameIn(dialect)));
        await settleFiles(tester);
        await shoot('photo_${name}_4_kept');
      }
    }
  }, skip: shots == null);
}

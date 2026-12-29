import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/licences_page.dart';
import 'package:deng/src/moves.dart';
import 'package:deng/src/privacy_page.dart';
import 'package:deng/src/settings.dart';
import 'package:deng/src/settings_page.dart';
import 'package:deng/src/theme.dart';

import 'home_harness.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
    registerLicences();
  });

  /// The app as main.dart puts it together, on [first].
  Future<void> open(
    WidgetTester tester,
    Settings settings,
    Widget first, {
    Size size = const Size(400, 860),
    double scale = 1,
    Brightness phone = Brightness.light,
  }) async {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2
      ..padding = const FakeViewPadding(top: 64, bottom: 40);
    tester.platformDispatcher.platformBrightnessTestValue = phone;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      SettingsScope(
        key: UniqueKey(),
        settings: settings,
        child: Builder(
          builder: (context) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: kurdishTheme(Brightness.light),
            darkTheme: kurdishTheme(Brightness.dark),
            themeMode: SettingsScope.of(context).theme,
            builder: (context, app) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
              child: app!,
            ),
            home: first,
          ),
        ),
      ),
    );
    await run(tester, 900);
  }

  test('the theme is kept, and a damaged file does no harm', () async {
    final folder = Directory.systemTemp.createTempSync('deng_settings');
    final file = File('${folder.path}/settings.json');
    final settings = Settings(file);
    await settings.load();
    expect(settings.theme, ThemeMode.system);
    settings.theme = ThemeMode.dark;
    await settings.saved;
    final again = Settings(file);
    await again.load();
    expect(again.theme, ThemeMode.dark);
    for (final text in [
      '{',
      '[]',
      '{"theme":"purple"}',
      jsonEncode({'theme': 4}),
    ]) {
      file.writeAsStringSync(text);
      final damaged = Settings(file);
      await damaged.load();
      expect(damaged.theme, ThemeMode.system);
    }
    folder.deleteSync(recursive: true);
  });

  test('only a first launch still has to be introduced to the app', () async {
    expect(Settings().introduced, isTrue);
    final folder = Directory.systemTemp.createTempSync('deng_settings');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/settings.json');
    Future<Settings> read() async {
      final settings = Settings(file);
      await settings.load();
      return settings;
    }

    final first = await read();
    expect(first.introduced, isFalse);
    // Changing something else does not count as having seen it, nor lose it.
    first.theme = ThemeMode.dark;
    await first.saved;
    final second = await read();
    expect(second.introduced, isFalse);
    second.introduced = true;
    await second.saved;
    final third = await read();
    expect((third.introduced, third.theme), (true, ThemeMode.dark));

    // A file from before there was an introduction, and damaged ones.
    file.writeAsStringSync('{"theme":"light"}');
    final old = await read();
    expect((old.introduced, old.theme), (true, ThemeMode.light));
    for (final text in ['{', '[]', '{"theme":"light","introduced":3}']) {
      file.writeAsStringSync(text);
      expect((await read()).introduced, isTrue, reason: text);
    }
  });

  test('the version shown is the version built', () {
    final built = RegExp(
      r'^version: ([\d.]+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!;
    expect(appVersion, built[1]);
  });

  testWidgets('settings open from home, and change the app at once', (tester) async {
    final settings = Settings();
    final store = empty()
      ..put(note(DateTime(2026, 12, 28, 9), 'کوردستان خاکی باپیرانمانە'));
    await open(tester, settings, FakeHome(store: store));
    final ckb = Dialect.sorani.strings, ku = Dialect.kurmanji.strings;
    await tester.tap(find.bySemanticsLabel(ckb.settings));
    await run(tester, 160);
    await shoot(tester, 'settings_opening');
    await run(tester, 1200);
    Tone tone() => Tone.of(tester.element(find.byType(SettingsPage)));
    expect(tone().dark, isFalse);
    await tester.tap(find.bySemanticsLabel(ckb.darkMode));
    await run(tester, 600);
    expect(tone().dark, isTrue);
    await tester.tap(find.bySemanticsLabel(ckb.likePhone));
    await run(tester, 600);
    expect(tone().dark, isFalse);

    await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.label).last);
    await run(tester, 600);
    expect(find.text(ku.settings), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(ku.back).last);
    await run(tester, 1200);
    expect(find.byType(SettingsPage), findsNothing);
    expect(fake(tester).dialect, Dialect.kurmanji);
    await rest(tester);
  });

  /// Lets the licences be read from their files.
  Future<void> readFiles(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 25)));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await run(tester, 900);
  }

  testWidgets('everything in the app has its licence there', (tester) async {
    // Two that share a text, as many packages do.
    LicenseRegistry.addLicense(
      () => Stream.fromIterable(const [
        LicenseEntryWithLineBreaks(['zz_second'], 'A shared licence.'),
        LicenseEntryWithLineBreaks(['aa_first'], 'A shared licence.'),
      ]),
    );
    final (all, found) = (await tester.runAsync(
      () async => (await LicenseRegistry.licenses.toList(), await gatherLicences()),
    ))!;
    String textOf(LicenseEntry entry) =>
        [for (final one in entry.paragraphs) '${one.indent} ${one.text}'].join('\n');

    // Nothing is dropped, under any of its names.
    final shown = {
      for (final licence in [found.engine, ...found.others])
        for (final entry in licence.entries)
          for (final name in licence.names) (name, textOf(entry)),
    };
    for (final entry in all) {
      for (final name in entry.packages) {
        expect(shown, contains((name, textOf(entry))), reason: name);
      }
    }
    // And no text is there twice.
    final texts = [
      for (final licence in found.others)
        for (final entry in licence.entries) textOf(entry),
    ];
    expect(texts.toSet(), hasLength(texts.length));
    final headings = [for (final licence in found.others) licence.names.join(', ')];
    expect(headings, contains('aa_first, zz_second'));

    // The engine has its own row, so it is not among the others.
    expect(found.engine.entries, isNotEmpty);
    expect(headings.join(), isNot(contains('tinyasr')));
    // Own ones first, then by name.
    const own = [
      'Silero VAD',
      'Noto Kufi Arabic',
      'Vazirmatn',
      'Marhey',
      'Playpen Sans Arabic',
      'Reem Kufi',
      'Noto Naskh Arabic',
      'Amiri',
      'Katibeh',
    ];
    expect(headings.take(own.length), own);
    final rest = [
      for (final licence in found.others.skip(own.length))
        licence.names.first.toLowerCase(),
    ];
    expect(rest, [...rest]..sort());

    // Every font of the app comes with its licence.
    int files(String ending) => Directory(
      'assets/fonts',
    ).listSync().where((file) => file.path.endsWith(ending)).length;
    expect(files('.txt'), files('.ttf'));
  });

  test('the way to the code of the app is among the other licences', () async {
    final (:engine, :others) = await gatherLicences();
    String textOf(Licence one) =>
        [for (final entry in one.entries) ...entry.paragraphs.map((p) => p.text)].join();
    final own = others.indexWhere((one) => one.names.contains('Deng: source code'));
    expect(textOf(others[own]), contains('Source code: https://github.com/'));
    expect(textOf(engine), isNot(contains('Hevarh1')));
    // After the fonts and the voice detector, by its name.
    expect(own, greaterThanOrEqualTo(9));
  });

  testWidgets('two rows, and each leads to all of its licences', (tester) async {
    // One that comes last, after more than a screen of others.
    LicenseRegistry.addLicense(
      () => Stream.value(
        LicenseEntryWithLineBreaks(const [
          'zzz_last',
        ], '${List.filled(60, 'A paragraph.').join('\n\n')}\n\nThe very end.'),
      ),
    );
    for (final (name, dialect, size, scale, phone) in const [
      ('light', Dialect.sorani, Size(400, 860), 1.0, Brightness.light),
      ('dark', Dialect.kurmanji, Size(400, 860), 1.0, Brightness.dark),
      ('small', Dialect.sorani, Size(320, 600), 1.0, Brightness.light),
      ('small', Dialect.kurmanji, Size(320, 600), 1.0, Brightness.light),
      ('tight', Dialect.sorani, Size(320, 600), 1.4, Brightness.dark),
      ('tight', Dialect.kurmanji, Size(320, 600), 1.4, Brightness.dark),
    ]) {
      final strings = dialect.strings;
      await open(
        tester,
        Settings(),
        LicencesPage(dialect: dialect),
        size: size,
        scale: scale,
        phone: phone,
      );
      await readFiles(tester);
      // The way back, and the two.
      expect(find.byType(Pressable), findsNWidgets(3));
      await shoot(tester, 'licences_${name}_${dialect.name}');
      final handle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();

      await tester.tap(find.text('tinyasr'));
      await readFiles(tester);
      expect(find.textContaining('GNU GENERAL PUBLIC LICENSE'), findsWidgets);
      await shoot(tester, 'licence_engine_${name}_${dialect.name}');
      await tester.tap(find.bySemanticsLabel(strings.back).last);
      await run(tester, 1200);

      await tester.tap(find.text(strings.others));
      await readFiles(tester);
      expect(find.text('Silero VAD'), findsOneWidget);
      await shoot(tester, 'licence_others_${name}_${dialect.name}');
      expect(tester.takeException(), isNull);
    }

    // To the very end of the long one. How long it is becomes known only there.
    final position = tester.state<ScrollableState>(find.byType(Scrollable).last).position;
    for (var i = 0; i < 400 && find.text('The very end.').evaluate().isEmpty; i++) {
      position.jumpTo(min(position.pixels + 400, position.maxScrollExtent));
      await tester.pump();
    }
    expect(find.text('The very end.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the privacy policy opens from settings, whole and on every phone', (
    tester,
  ) async {
    for (final dialect in Dialect.values) {
      for (final (name, size, scale, phone) in const [
        ('light', Size(400, 860), 1.0, Brightness.light),
        ('dark', Size(400, 860), 1.0, Brightness.dark),
        ('small', Size(320, 600), 1.0, Brightness.light),
        ('tight', Size(320, 600), 1.4, Brightness.dark),
      ]) {
        final strings = dialect.strings;
        await open(
          tester,
          Settings(),
          SettingsPage(dialect: dialect, onDialect: (_) {}),
          size: size,
          scale: scale,
          phone: phone,
        );
        final row = find.text(strings.privacy);
        await tester.scrollUntilVisible(
          row,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(row);
        await run(tester, 600);
        await tester.tap(row);
        await run(tester, 1200);
        expect(find.byType(PrivacyPage), findsOneWidget);
        expect(find.text(strings.privacyText), findsOneWidget);
        await shoot(tester, 'privacy_${name}_${dialect.name}');
        await tester.scrollUntilVisible(
          find.text(strings.privacyParts.last.$2),
          200,
          scrollable: find
              .descendant(of: find.byType(PrivacyPage), matching: find.byType(Scrollable))
              .first,
        );
        expect(find.textContaining('github', skipOffstage: false), findsNothing);
        expect(tester.takeException(), isNull, reason: '$dialect $name');
      }
    }
  });

  testWidgets('settings fit every phone, light and dark', (tester) async {
    for (final dialect in Dialect.values) {
      for (final (name, size, scale, phone) in const [
        ('light', Size(400, 1180), 1.0, Brightness.light),
        ('dark', Size(400, 1180), 1.0, Brightness.dark),
        ('small', Size(320, 600), 1.4, Brightness.light),
      ]) {
        await open(
          tester,
          Settings(),
          SettingsPage(dialect: dialect, onDialect: (_) {}, onIntro: () {}),
          size: size,
          scale: scale,
          phone: phone,
        );
        await shoot(tester, 'settings_${name}_${dialect.name}');
        final list = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text(dialect.strings.licences),
          200,
          scrollable: list,
        );
        await run(tester, 600);
        expect(find.textContaining('github', skipOffstage: false), findsNothing);
        expect(tester.takeException(), isNull, reason: '$dialect $name');
        final handle = tester.ensureSemantics();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      }
    }
  });
}

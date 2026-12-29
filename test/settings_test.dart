import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/licences_page.dart';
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

  testWidgets('everything in the app has its licence there', (tester) async {
    await open(
      tester,
      Settings(),
      const LicencesPage(dialect: Dialect.sorani),
      size: const Size(400, 1400),
    );
    for (var i = 0; i < 40 && find.text('tinyasr').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 25)));
      await tester.pump();
    }
    for (final name in ['tinyasr', 'Silero VAD', 'Vazirmatn', 'Marhey', 'Katibeh']) {
      expect(find.text(name), findsOneWidget);
    }
    await shoot(tester, 'settings_licences');
    // Every font of the app comes with its licence.
    final fonts = [
      for (final file in Directory('assets/fonts').listSync())
        if (file.path.endsWith('.ttf')) file,
    ];
    final licences = [
      for (final file in Directory('assets/fonts').listSync())
        if (file.path.endsWith('.txt')) file,
    ];
    expect(licences, hasLength(fonts.length));
    await tester.tap(find.text('tinyasr'));
    await run(tester, 1000);
    expect(find.textContaining('GNU GENERAL PUBLIC LICENSE'), findsWidgets);
    await shoot(tester, 'settings_licence');
    expect(tester.takeException(), isNull);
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
        expect(find.text(appSource, skipOffstage: false), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$dialect $name');
        final handle = tester.ensureSemantics();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      }
    }
  });
}

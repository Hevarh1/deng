import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/audio_import.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/home_view.dart';
import 'package:deng/src/logo.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/opening.dart';
import 'package:deng/src/opening_voice.dart';
import 'package:deng/src/theme.dart';
import 'package:deng/src/voice_print.dart';

import 'home_harness.dart';

/// Plays the opening and looks at its frames. Set DENG_SHOTS to a folder for
/// pictures of them.
void main() {
  final shots = Platform.environment['DENG_SHOTS'];

  setUpAll(() async {
    Future<void> load(String family, String path) async {
      final font = File(path).readAsBytesSync();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(font)))).load();
    }

    await load('NotoKufiArabic', 'assets/fonts/NotoKufiArabic.ttf');
    await load('Vazirmatn', 'assets/fonts/Vazirmatn.ttf');
    final sdk = Platform.environment['FLUTTER_ROOT'];
    final icons = '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(icons).existsSync()) await load('MaterialIcons', icons);
  });

  Future<void> run(WidgetTester tester, int milliseconds) async {
    for (var t = 0; t < milliseconds; t += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<ui.Image> picture(WidgetTester tester) {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    return layer.toImage(Offset.zero & tester.view.physicalSize);
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    expect(tester.takeException(), isNull, reason: name);
    if (shots == null) return;
    await tester.runAsync(() async {
      final png = await (await picture(
        tester,
      )).toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(400, 860),
    bool shared = false,
    bool still = false,
    bool opening = true,
    bool dark = false,
  }) async {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2
      ..padding = const FakeViewPadding(top: 64, bottom: 40);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: kurdishTheme(dark ? Brightness.dark : Brightness.light),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: app!,
        ),
        home: opening ? Opening(shared: () async => shared, child: child) : child,
      ),
    );
  }

  /// A few notes, or none.
  NoteStore notes(int count) {
    final folder = Directory.systemTemp.createTempSync('deng_opening');
    addTearDown(() => folder.deleteSync(recursive: true));
    final store = NoteStore(File('${folder.path}/notes.json'));
    for (var i = 0; i < count; i++) {
      final at = DateTime(2026, 12, 20 + i ~/ 3, 9 + i);
      store.put(
        Note(
          id: at.toIso8601String(),
          created: at,
          dialect: Dialect.sorani,
          text: 'کوردستان خاکی باپیرانمانە و هەموو ڕۆژێک خۆشترمان دەوێت.',
          recorded: VoicePrint.from('$i'),
        ),
      );
    }
    return store;
  }

  Widget home({Dialect dialect = Dialect.sorani, bool ready = true, int count = 7}) =>
      FakeHome(
        store: notes(count),
        dialect: dialect,
        status: ready ? Status.ready : Status.loading,
      );

  FakeHomeState fake(WidgetTester tester) =>
      tester.state<FakeHomeState>(find.byType(FakeHome));

  OpeningScene scene(WidgetTester tester) =>
      tester.state<OpeningState>(find.byType(Opening)).scene;

  const ends = Opening.voice + Opening.writing + Opening.reading + Opening.landing;

  final painted = find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_OpeningPainter',
  );

  testWidgets('it plays through by itself and goes away', (tester) async {
    await show(tester, home());
    expect(painted, findsOneWidget);
    var at = 0;
    for (final next in [
      ...[0, 128, 256, 400, 560, 720, 880, 1040], // The voice.
      ...[1200, 1328, 1456, 1584, 1712, 1840, 1968, 2096, 2224], // The writing.
      ...[2320, 2400, 2640, 2720, 2800, 2880, 2960, 3040, 3120, 3216], // The way in.
      ...[3376, 3664, 4096, 4800],
    ]) {
      await run(tester, next - at);
      at = next;
      await shoot(tester, 'open_${'$at'.padLeft(4, '0')}');
    }
    expect(scene(tester).over, isTrue);
    expect(painted, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('it is short when left alone', (tester) async {
    await show(tester, const SizedBox());
    expect(ends, inInclusiveRange(2.6, 3.3));
    await run(tester, (ends * 1000).round() - 100);
    expect(scene(tester).over, isFalse);
    await run(tester, 200);
    expect(scene(tester).over, isTrue);
    // Nothing of it goes on using the battery.
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('home is built once, and cannot be tapped through it', (tester) async {
    var built = 0;
    await show(tester, _Counted(() => built++, home()));
    await run(tester, 320);
    final button = find.bySemanticsLabel(Dialect.sorani.strings.start);
    final at = tester.getCenter(button);
    await tester.tapAt(at);
    await run(tester, 200);
    expect(fake(tester).records, 0);
    await run(tester, 5000);
    expect(built, 1);
    await tester.tapAt(at);
    expect(fake(tester).records, 1);
    await run(tester, 100);
  });

  testWidgets('a finger raises the wave and keeps the voice going', (tester) async {
    final clicks = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') clicks.add(call.arguments);
        return null;
      },
    );
    await show(tester, home());
    await run(tester, 640);
    double tall(int bar) => 2 * scene(tester).up[bar];
    final finger = await tester.startGesture(Offset(scene(tester).x[19], 330));
    await run(tester, 400);
    expect(tall(19), greaterThan(180));
    expect(tall(19), greaterThan(tall(4) * 1.6));
    await shoot(tester, 'touch_hold');
    for (var i = 0; i < 24; i++) {
      await finger.moveBy(const Offset(-9, -2));
      await run(tester, 16);
      if (i == 11) await shoot(tester, 'touch_drag');
    }
    await shoot(tester, 'touch_drag2');
    // It clicks now and then, but not for every bar of a quick stroke.
    expect(clicks.length, inInclusiveRange(2, 7));
    await run(tester, 1200);
    expect(scene(tester).writeAt, isNull);
    await finger.up();
    await run(tester, 300);
    expect(scene(tester).writeAt, isNull);
    await run(tester, 400);
    expect(scene(tester).writeAt, isNotNull);
    await run(tester, 4000);
    expect(scene(tester).over, isTrue);
  });

  testWidgets('a tap makes the record button jump', (tester) async {
    await show(tester, home());
    await run(tester, 480);
    final before = scene(tester).tip;
    await tester.tapAt(scene(tester).button);
    await run(tester, 96);
    expect(scene(tester).tip, greaterThan(before + 3));
    await shoot(tester, 'touch_button');
    await run(tester, 6000);
  });

  testWidgets('nobody can hold it for ever', (tester) async {
    await show(tester, home());
    final finger = await tester.startGesture(const Offset(150, 400));
    await run(tester, ((Opening.longest + 2.4) * 1000).round());
    expect(scene(tester).over, isTrue);
    await finger.up();
    await run(tester, 100);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with less movement it is a still logo, then home', (tester) async {
    await show(tester, home(), still: true);
    await run(tester, 400);
    await shoot(tester, 'still_logo');
    expect(scene(tester).over, isFalse);
    await run(tester, 160);
    await shoot(tester, 'still_fade');
    await run(tester, 240);
    expect(scene(tester).over, isTrue);
    await shoot(tester, 'still_home');
  });

  testWidgets('a shared recording goes nearly straight in', (tester) async {
    await show(tester, home(ready: false), shared: true);
    await run(tester, 400);
    await shoot(tester, 'shared_0400');
    await run(tester, 480);
    expect(scene(tester).over, isTrue);
    expect(scene(tester).writeAt, isNull);
    await run(tester, 600);
    await shoot(tester, 'shared_1500');
  });

  test('looking for a shared recording does not take it', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final calls = <String>[];
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('deng/audio');
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return call.method == 'hasShared';
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    expect(await AudioImport.hasShared(), isTrue);
    expect(calls, ['hasShared']);
  });

  testWidgets('it can be left at any moment', (tester) async {
    for (final moment in [0, 48, 700, 1500, 2100, 2800, 3200]) {
      await show(tester, home());
      await run(tester, moment);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$moment');
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
  });

  testWidgets('late frames do not break it', (tester) async {
    await show(tester, home());
    for (var i = 0; i < 90; i++) {
      await tester.pump(Duration(milliseconds: i % 7 == 3 ? 700 : 60));
    }
    expect(scene(tester).over, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('it ends as the logo, dot and all', (tester) async {
    for (final size in [const Size(400, 860), const Size(320, 600)]) {
      await show(tester, home(), size: size);
      await run(tester, ((Opening.voice + Opening.writing + .3) * 1000).round());
      final now = scene(tester);
      expect(now.landAt, isNull);
      expect(now.dotted, isTrue);
      expect(now.up.every((up) => up < .4), isTrue, reason: 'all bars are written');
      final wanted = now.wordAt + (Logo.dot - Logo.middle) * now.unit;
      expect((now.button - wanted).distance, lessThan(.01));
      expect(Logo.width * now.unit, lessThan(size.width * .8));
      while (!now.over) {
        await run(tester, 16);
        expect(now.up.every((up) => up < .4), isTrue, reason: 'and stay away');
      }
      await run(tester, 2000);
    }
  });

  testWidgets('the day comes out of the dot, light or dark, with notes or none', (
    tester,
  ) async {
    for (final (name, dark, count) in [
      ('light', false, 7),
      ('dark', true, 7),
      ('first', false, 0),
    ]) {
      await show(tester, home(count: count), dark: dark);
      var at = 0;
      for (final next in [2720, 2800, 2880, 2960, 3040, 3200, 3600]) {
        await run(tester, next - at);
        at = next;
        await shoot(tester, '${name}_$at');
      }
      expect(scene(tester).over, isTrue);
      await run(tester, 12000);
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
  });

  test('the word drawn here is the one in the icon', () {
    final icon = File('android/app/src/main/res/drawable/ic_logo.xml').readAsStringSync();
    final path = RegExp('pathData="([^"]+)').firstMatch(icon)!.group(1)!;
    final points = [
      for (final m in RegExp('(-?[0-9.]+),(-?[0-9.]+)').allMatches(path))
        Offset(double.parse(m[1]!), double.parse(m[2]!)) + Logo.middle,
    ];
    expect(points.length, greaterThan(100));
    // Just inside or outside of the line, the round pen edge being 6.5 wide.
    for (final point in points) {
      final near = [
        for (var i = 0; i < 96; i++) point + Offset.fromDirection(i * pi / 48, 8),
      ];
      final inside = near.where((p) => Logo.strokes.any((s) => s.whole.contains(p)));
      expect(inside, isNotEmpty, reason: '$point');
      // The line itself is never inside of what the pen has covered.
      final covered = Logo.strokes.any((s) => s.whole.contains(point));
      expect(covered, isFalse, reason: '$point');
    }
  });

  testWidgets('it lands on a small phone, in either dialect, ready or not', (
    tester,
  ) async {
    for (final (name, dialect, ready, size) in [
      ('ku', Dialect.kurmanji, true, const Size(320, 600)),
      ('ckb', Dialect.sorani, true, const Size(320, 600)),
      ('loading', Dialect.kurmanji, false, const Size(400, 860)),
    ]) {
      await show(
        tester,
        home(dialect: dialect, ready: ready),
        size: size,
      );
      var at = 0;
      for (final next in [0, 720, 1300, 1700, 2100, 2500, 2800, 3040, 3216, 4500]) {
        await run(tester, next - at);
        at = next;
        await shoot(tester, 'small_${name}_${'$at'.padLeft(4, '0')}');
      }
      expect(scene(tester).over, isTrue);
    }
  });

  testWidgets('the logo in the header fits and shows on every ground', (tester) async {
    for (final (kind, dark, size) in [
      ('light', false, const Size(400, 860)),
      ('dark', true, const Size(400, 860)),
      ('small', false, const Size(320, 600)),
      ('middle', false, const Size(360, 780)),
    ]) {
      for (final dialect in Dialect.values) {
        await show(
          tester,
          home(dialect: dialect),
          opening: false,
          dark: dark,
          size: size,
        );
        await run(tester, 900);
        await shoot(tester, 'header_${kind}_${dialect.name}');
        final mark = tester.getRect(find.byType(LogoWord));
        // Only the dialect in use is named, by the button and not up here, in letters
        // of the size they are meant to have.
        final word = find.text(dialect.label);
        expect(tester.getRect(word).top, greaterThan(mark.bottom + 200));
        final drawn = tester.getRect(word).width, wanted = tester.getSize(word).width;
        expect(drawn, greaterThan(wanted * .9), reason: '$kind ${dialect.label}');
        final other = Dialect.values.firstWhere((each) => each != dialect);
        expect(find.text(other.label), findsNothing);
      }
    }
  });

  testWidgets('the dot goes along with the voice, and comes back to the logo', (
    tester,
  ) async {
    await show(tester, home(), opening: false);
    double dot() => tester.widget<LogoWord>(find.byType(LogoWord)).dot!();
    await run(tester, 12000);
    expect(dot(), 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
    fake(tester).record();
    await run(tester, 200);
    expect(dot(), 0, reason: 'it is on the playhead');
    fake(tester)
      ..tape.add(.9)
      ..hear('سڵاو', '')
      ..stop()
      ..finish();
    await run(tester, 900);
    fake(tester).close();
    await run(tester, 12000);
    expect(dot(), 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  test('the launch screen draws the button as large as the first frame', () {
    const res = 'android/app/src/main/res';
    final launch = File('$res/drawable/ic_launch.xml').readAsStringSync();
    // Android 12 draws a launch icon on 288 dp.
    expect(launch, contains('android:width="288dp"'));
    expect(launch, contains('android:viewportWidth="288"'));
    expect(launch, contains('M144,${(144 - Opening.seed).round()}'));
    for (final file in ['values-v31/styles', 'values-night-v31/styles']) {
      expect(File('$res/$file.xml').readAsStringSync(), contains('@drawable/ic_launch'));
    }
  });

  test('the voice starts quietly, and speaks in syllables', () {
    final speech = Speech();
    for (var i = 0; i < Wave.bars; i++) {
      expect(speech.height(i, 0), closeTo(.3, .05));
    }
    final loud = [for (var t = 0.0; t < 12; t += .01) speech.loudness(t)];
    expect(loud.reduce((a, b) => a > b ? a : b), inInclusiveRange(.8, 1));
    // Quiet between the words, and never for long.
    expect(loud.where((l) => l < .12).length, greaterThan(60));
    var silence = 0;
    for (final l in loud.skip(30)) {
      silence = l < .05 ? silence + 1 : 0;
      expect(silence, lessThan(40));
    }
    // The ends hear a word after the middle does.
    expect(speech.height(12, .29), greaterThan(speech.height(0, .29)));
    expect(Speech().height(3, 1.1), speech.height(3, 1.1));
  });
}

class _Counted extends StatefulWidget {
  const _Counted(this.onInit, this.child);
  final VoidCallback onInit;
  final Widget child;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/home_page.dart';
import 'package:deng/src/home_view.dart';
import 'package:deng/src/microphone.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/logo.dart';
import 'package:deng/src/onboarding.dart';
import 'package:deng/src/onboarding_paint.dart';
import 'package:deng/src/onboarding_places.dart';
import 'package:deng/src/onboarding_scene.dart';
import 'package:deng/src/opening.dart';
import 'package:deng/src/settings.dart';
import 'package:deng/src/settings_page.dart';
import 'package:deng/src/theme.dart';

import 'home_harness.dart';

/// The introduction over a stand-in for the app. Set DENG_SHOTS to a folder for
/// pictures of it.
class _Host extends StatefulWidget {
  const _Host({required this.store, this.dialect = Dialect.sorani, required this.status});
  final NoteStore store;
  final Dialect dialect;
  final Status status;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final home = GlobalKey<FakeHomeState>();
  late var dialect = widget.dialect;
  var on = true, done = 0;

  void end() => setState(() => on = false);

  @override
  Widget build(BuildContext context) => Onboarding(
    on: on,
    dialect: dialect,
    status: widget.status,
    empty: widget.store.notes.isEmpty,
    onDialect: (to) {
      setState(() => dialect = to);
      // As the button on the home screen does it.
      home.currentState!.widgetDialect(to);
    },
    onDone: () => setState(() {
      on = false;
      done++;
    }),
    child: FakeHome(
      key: home,
      store: widget.store,
      dialect: widget.dialect,
      status: widget.status,
    ),
  );
}

extension on FakeHomeState {
  // ignore: invalid_use_of_protected_member
  void widgetDialect(Dialect to) => setState(() => dialect = to);
}

Rect nextRect(WidgetTester tester) {
  final label = RegExp(
    '^(${[for (final d in Dialect.values) d.strings.next].join('|')})\$',
  );
  return tester.getRect(find.bySemanticsLabel(label));
}

void main() {
  setUpAll(loadFonts);

  Future<void> open(
    WidgetTester tester, {
    NoteStore? store,
    Dialect dialect = Dialect.sorani,
    Status status = Status.ready,
    bool dark = false,
    bool still = false,
    double scale = 1,
    Size size = const Size(400, 860),
  }) => show(
    tester,
    _Host(store: store ?? empty(), dialect: dialect, status: status),
    dark: dark,
    still: still,
    scale: scale,
    size: size,
  );

  OnboardingState state(WidgetTester tester) =>
      tester.state<OnboardingState>(find.byType(Onboarding));
  OnboardingScene scene(WidgetTester tester) => state(tester).scene!;

  /// Reads the first picture, which is not on the clock of the test.
  Future<void> pictures(WidgetTester tester) async {
    for (var i = 0; i < 200 && state(tester).read.isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump();
    }
    expect(state(tester).read, contains(0));
  }

  const kinds = [
    ('light', false, Size(400, 860), 1.0),
    ('dark', true, Size(400, 860), 1.0),
    ('small', false, Size(320, 600), 1.0),
    ('tight', true, Size(320, 600), 1.4),
  ];

  /// The words of the screen as they are read out.
  Finder says(String label) => find.bySemanticsLabel(RegExp('^${RegExp.escape(label)}'));

  /// How many of the pixels of two screens are not alike.
  Future<double> apart(WidgetTester tester, Uint8List a, Uint8List b) async {
    var other = 0;
    for (var i = 0; i < a.length; i += 4) {
      final by = max(
        (a[i] - b[i]).abs(),
        max((a[i + 1] - b[i + 1]).abs(), (a[i + 2] - b[i + 2]).abs()),
      );
      if (by > 24) other++;
    }
    return other / (a.length / 4);
  }

  Future<Uint8List> pixels(WidgetTester tester) async => (await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
    return (await image.toByteData())!.buffer.asUint8List();
  }))!;

  testWidgets('it plays step by step, comes to rest at each, and ends at home', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(HomeView), findsNothing, reason: 'it is offstage');
    await run(tester, 2500);
    final strings = Dialect.sorani.strings;
    for (final (i, title) in [
      strings.chooseDialect,
      strings.speakTitle,
      strings.fileTitle,
      strings.useTitle,
      strings.worksOffline,
    ].indexed) {
      expect(scene(tester).x, i + 1);
      expect(says(title), findsOneWidget);
      await rest(tester);
      expect(scene(tester).x, i + 1, reason: 'it waits for the person');
      await tester.tap(find.bySemanticsLabel(i == 4 ? strings.begin : strings.next));
      await run(tester, i == 4 ? 1200 : 6000);
    }
    await run(tester, 1500);
    expect(state(tester).scene, isNull);
    expect(tester.state<_HostState>(find.byType(_Host)).done, 1);
    expect(find.byType(HomeView), findsOneWidget);
    await rest(tester);
    // It never listened, and now the button does.
    expect(fake(tester).records, 0);
    await tester.tap(find.bySemanticsLabel(strings.start));
    expect(fake(tester).records, 1);
    await run(tester, 100);
  });

  testWidgets('it can be skipped at any moment', (tester) async {
    for (final moment in [1000, 1700, 3000, 5200]) {
      await open(tester);
      await run(tester, moment);
      if (moment == 5200) {
        await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.next));
        await run(tester, 2600);
      }
      await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.skip));
      await run(tester, 2400);
      expect(state(tester).scene, isNull, reason: '$moment');
      expect(tester.state<_HostState>(find.byType(_Host)).done, 1);
      expect(fake(tester).records, 0);
      await rest(tester);
    }
  });

  testWidgets('it can be left at any moment', (tester) async {
    for (final moment in [0, 48, 700, 2100, 2800, 4200]) {
      await open(tester);
      await run(tester, min(moment, 2100));
      if (moment > 2100) {
        await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.next));
        await run(tester, moment - 2100);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$moment');
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
  });

  testWidgets('the back button of the phone goes one step back', (tester) async {
    final left = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') left.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await open(tester);
    await run(tester, 2500);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.next));
      await run(tester, 300);
    }
    // Also in the middle of a movement.
    expect(scene(tester).goal, 3);
    for (final step in [2, 1]) {
      await tester.binding.handlePopRoute();
      await run(tester, 100);
      expect(scene(tester).goal, step);
      expect(left, isEmpty);
    }
    await run(tester, 2500);
    expect(scene(tester).x, 1);
    // From the first step it leaves the app, as from the home screen.
    await tester.binding.handlePopRoute();
    await run(tester, 100);
    expect(left, hasLength(1));
  });

  testWidgets('a finger winds it on and back, the way the dialect is read', (
    tester,
  ) async {
    for (final dialect in Dialect.values) {
      final way = dialect == Dialect.sorani ? 1.0 : -1.0;
      await open(tester, dialect: dialect);
      await run(tester, 2500);
      Future<TestGesture> pull(double by) async {
        final finger = await tester.startGesture(const Offset(200, 400));
        for (var i = 0; i < 10; i++) {
          await finger.moveBy(
            Offset(by / 10, 0),
            timeStamp: Duration(milliseconds: 16 * (i + 1)),
          );
          await tester.pump(const Duration(milliseconds: 16));
        }
        return finger;
      }

      var finger = await pull(150 * way);
      expect(scene(tester).x, inExclusiveRange(1.2, 1.7));
      await finger.up(timeStamp: const Duration(milliseconds: 170));
      final speed = scene(tester).shot.speed, x = scene(tester).x;
      expect(speed, greaterThan(0), reason: 'it goes on with the speed of the finger');
      await run(tester, 16);
      expect(scene(tester).x, inExclusiveRange(x, x + .2));
      await run(tester, 6000);
      expect(scene(tester).x, 2);
      finger = await pull(-150 * way);
      await finger.up(timeStamp: const Duration(milliseconds: 170));
      await run(tester, 3000);
      expect(scene(tester).x, 1);
      // There is nothing before the first step.
      finger = await pull(-190 * way);
      expect(scene(tester).x, inInclusiveRange(.9, 1));
      await finger.up(timeStamp: const Duration(milliseconds: 170));
      await run(tester, 2000);
      expect(scene(tester).x, 1);
      await rest(tester);
    }
  });

  testWidgets('choosing a dialect turns everything round', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    await run(tester, 2500);
    final before = nextRect(tester);
    await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.label));
    for (final at in [96, 192, 288]) {
      await run(tester, 96);
      await shoot(tester, 'intro_turn_$at');
    }
    await run(tester, 1200);
    await shoot(tester, 'intro_turned');
    final host = tester.state<_HostState>(find.byType(_Host));
    expect(host.home.currentState!.dialect, Dialect.kurmanji);
    expect(says(Dialect.kurmanji.strings.chooseDialect), findsOneWidget);
    expect(says(Dialect.sorani.strings.chooseDialect), findsNothing);
    expect(nextRect(tester).center.dx, closeTo(400 - before.center.dx, 12));
    expect(
      tester.getSemantics(find.bySemanticsLabel(Dialect.kurmanji.label)),
      containsSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    // And back again, before it is there.
    await tester.tap(find.bySemanticsLabel(Dialect.sorani.label));
    await run(tester, 80);
    await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.label));
    await run(tester, 1500);
    expect(scene(tester).turn.x, 1);
    await rest(tester);
    semantics.dispose();
  });

  testWidgets('it ends on the very screen that takes over', (tester) async {
    for (final (name, dark, size, scale) in kinds) {
      for (final dialect in Dialect.values) {
        for (final status in [Status.ready, Status.loading]) {
          await open(
            tester,
            dialect: dialect,
            status: status,
            dark: dark,
            size: size,
            scale: scale,
            // Without the breathing, which is never the same.
            still: true,
          );
          await run(tester, 500);
          scene(tester).standAt(6);
          await run(tester, 64);
          final last = await pixels(tester);
          final host = tester.state<_HostState>(find.byType(_Host));
          host.end();
          await run(tester, 500);
          expect(state(tester).scene, isNull);
          final home = await pixels(tester);
          // Only the turning ring around the button is not there while it loads.
          final most = status == Status.loading ? .002 : .0004;
          final by = await apart(tester, last, home);
          printOnFailure('$name $dialect $status $by');
          expect(by, lessThan(most), reason: '$name $dialect $status');
        }
      }
    }
  });

  testWidgets('it does not wait for the speech model, nor move at rest', (tester) async {
    await open(tester, status: Status.loading);
    await run(tester, 2500);
    for (var i = 0; i < 4; i++) {
      await rest(tester);
      await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.next));
      await run(tester, 6000);
    }
    expect(scene(tester).x, 5);
    await rest(tester);
    expect(find.text(Dialect.sorani.strings.loading), findsOneWidget);
    await shoot(tester, 'intro_loading_5');
  });

  testWidgets('with less movement every step is simply there', (tester) async {
    await open(tester, still: true);
    await run(tester, 48);
    final strings = Dialect.sorani.strings;
    for (var step = 1; step <= 5; step++) {
      expect(scene(tester).x, step);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await shoot(tester, 'intro_still_$step');
      await tester.tap(find.bySemanticsLabel(step == 5 ? strings.begin : strings.next));
      await run(tester, 64);
    }
    expect(state(tester).scene, isNull);
    expect(find.byType(HomeView), findsOneWidget);
    await rest(tester);
  });

  testWidgets('with less movement nothing ripples under a finger', (tester) async {
    await open(tester, still: true);
    await run(tester, 48);
    await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.label));
    for (var i = 0; i < 20; i++) {
      await run(tester, 16);
      expect(scene(tester).swell(i / 20), 0);
    }
    expect(scene(tester).turn.x, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.strings.next));
      await run(tester, 64);
    }
    await tester.tap(find.text(Dialect.kurmanji.strings.share));
    for (var i = 0; i < 20; i++) {
      await run(tester, 16);
      expect(scene(tester).swell(i / 20), 0);
    }
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('the voice is only white where the picture is behind it', (tester) async {
    for (final size in const [Size(400, 860), Size(320, 600)]) {
      for (final dialect in Dialect.values) {
        await open(tester, dialect: dialect, size: size);
        await run(tester, 32);
        for (final place in [4.38, 4.42, 4.5, 4.6, 4.7, 4.75]) {
          scene(tester).standAt(place);
          await run(tester, 48);
          final p = scene(tester).p, all = await pixels(tester);
          final wide = (size.width * 2).round();
          var white = 0;
          for (var y = 2 * p.photo.top.round(); y < 2 * (p.foot - 12); y++) {
            for (var x = 0; x < wide; x++) {
              final at = (y * wide + x) * 4;
              if (min(all[at], min(all[at + 1], all[at + 2])) > 235) white++;
            }
          }
          expect(white, 0, reason: '$size ${dialect.name} $place');
        }
      }
    }
  });

  testWidgets('nothing crosses the words on their way into the picture', (tester) async {
    for (final (name, dark, size, scale) in kinds) {
      for (final dialect in Dialect.values) {
        await open(tester, dialect: dialect, dark: dark, size: size, scale: scale);
        await run(tester, 32);
        scene(tester).standAt(3);
        await run(tester, 48);
        final shot = scene(tester)
          ..playOn()
          ..go(4);
        var seen = 0;
        while (shot.opened <= shot.spotTip.x) {
          await run(tester, 16);
          seen++;
          final spot = Offset(shot.spotX.x, shot.spotY.x), sent = shot.p.sent;
          for (final (n, word) in sent.all.indexed) {
            final (:middle, scale: by) = sentAt(shot, n);
            final x = max(0, (spot.dx - middle.dx).abs() - word.wide * by / 2);
            final y = max(0, (spot.dy - middle.dy).abs() - sent.em * .55 * by);
            expect(x + y, greaterThan(shot.spotTip.x + 3), reason: '$name $dialect');
          }
        }
        expect(seen, greaterThan(50));
      }
    }
  });

  /// Half a screen, and the largest letters a phone has.
  const cramped = [
    (Size(320, 600), 2.0),
    (Size(360, 640), 2.0),
    (Size(360, 740), 2.0),
    (Size(400, 860), 2.0),
    (Size(400, 430), 1.0),
    (Size(400, 430), 1.4),
    (Size(400, 430), 2.0),
    (Size(320, 480), 1.0),
  ];

  testWidgets('where there is little room, only what fits is shown', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (size, scale) in cramped) {
      for (final dialect in Dialect.values) {
        final at =
            '${size.width.round()}x${size.height.round()}_${scale}_${dialect.name}';
        await open(tester, dialect: dialect, size: size, scale: scale);
        await run(tester, 32);
        await pictures(tester);
        for (var step = 1; step <= 5; step++) {
          scene(tester).standAt(step.toDouble());
          await run(tester, 64);
          await shoot(tester, 'intro_cramped_${at}_$step');
          final p = scene(tester).p, heading = p.headings[step - 1];
          final low = heading.top + heading.big.height + 5 + heading.small.height;
          expect(low, lessThan(p.foot), reason: '$at $step');
          final shown = [
            if (step == 1) ...p.bubbles,
            if (step == 2 && p.hasTape) ...[p.live(p.said.height), p.tape],
            if (step == 3 && p.hasNote) p.note,
            if (step == 3 && p.hasRead) p.read(p.sent.height),
            if (step == 4 && p.hasPhoto) p.photo,
            if (step == 4 && p.hasActs)
              for (var i = 0; i < 5; i++) p.act(i),
          ];
          for (final (i, place) in shown.indexed) {
            expect(place.top, greaterThan(low), reason: '$at $step');
            expect(place.bottom, lessThanOrEqualTo(p.foot), reason: '$at $step');
            expect(place.height, greaterThanOrEqualTo(48), reason: '$at $step');
            for (final other in shown.skip(i + 1)) {
              expect(place.deflate(.1).overlaps(other), isFalse, reason: '$at $step');
            }
          }
          if (step == 4 && p.hasPhoto) {
            expect(p.photo.height, greaterThanOrEqualTo(100), reason: at);
          }
          if (step == 1) {
            for (final each in Dialect.values) {
              final own = tester.getRect(find.bySemanticsLabel(each.label));
              expect(own.overlaps(nextRect(tester)), isFalse, reason: at);
            }
          }
          expect(tester.takeException(), isNull, reason: '$at $step');
        }
        // What it leaves out does not come by on the way either.
        for (final place in [1.3, 1.6, 2.1, 2.3, 2.8, 3.2, 3.6, 4.1, 4.3, 4.6]) {
          scene(tester).standAt(place);
          await run(tester, 48);
          await shoot(tester, 'intro_cramped_${at}_$place');
        }
      }
    }
    semantics.dispose();
  });

  testWidgets('what can be done with a text can be tried out', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await open(tester);
    await run(tester, 32);
    await pictures(tester);
    await run(tester, 2500);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.next));
      await run(tester, 6000);
    }
    final strings = Dialect.sorani.strings;
    for (var i = 0; i < 200 && state(tester).read.length < 2; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump();
    }
    for (final (name, text, at) in [
      ('share', strings.share, 320),
      ('copy', strings.copy, 480),
      ('edit', strings.editText, 160),
      ('words', strings.myWords, 480),
      ('picture', strings.picture, 240),
    ]) {
      await tester.tap(find.text(text));
      await run(tester, at);
      await shoot(tester, 'intro_try_$name');
      await rest(tester);
      await shoot(tester, 'intro_tried_$name');
    }
    // They only show what they would do.
    expect(calls, isNot(contains('Clipboard.setData')));
    expect(scene(tester).x, 4);
  });

  testWidgets('every step fits every phone, and says what it shows', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (name, dark, size, scale) in kinds) {
      for (final dialect in Dialect.values) {
        final reason = '$name ${dialect.name}', strings = dialect.strings;
        await open(tester, dialect: dialect, dark: dark, size: size, scale: scale);
        await run(tester, 2500);
        final p = scene(tester).p, screen = Offset.zero & size;
        final shown = [
          (p.bubbles[0].expandToInclude(p.bubbles[1]), 0),
          (p.live(p.said.height), 1),
          (p.note.expandToInclude(p.read(p.sent.height)), 2),
          (p.photo, 3),
        ];
        for (final (place, step) in shown) {
          final heading = p.headings[step];
          final low = heading.top + heading.big.height + 5 + heading.small.height;
          expect(place.top, greaterThan(low + 4), reason: '$reason $step');
          expect(place.bottom, lessThan(p.foot), reason: '$reason $step');
          expect(place.expandToInclude(screen), screen, reason: '$reason $step');
        }
        for (final words in [
          for (final each in p.headings) ...[each.big, each.small],
          p.said,
          p.sent,
        ]) {
          // No word is wider than its line, or lies on another one.
          final most = words == p.said || words == p.sent ? p.wide - 44 : p.wide;
          for (final word in words.all) {
            expect(
              word.wide,
              lessThanOrEqualTo(most + .5),
              reason: '$reason ${words.text}',
            );
            expect(word.at.dy, lessThan(words.height));
          }
          expect(words.height, closeTo(words.rows * words.line, 1.5));
        }
        expect(p.live(p.said.height).bottom, lessThan(p.tape.top - 12), reason: reason);
        expect(p.tape.height, greaterThan(50), reason: reason);
        expect(p.photo.height, greaterThan(110), reason: reason);
        for (var i = 0; i < 5; i++) {
          expect(p.act(i).top, greaterThan(p.photo.bottom), reason: reason);
          expect(p.act(i).bottom, lessThanOrEqualTo(p.foot), reason: reason);
        }
        final half = p.waveHeight / 2;
        expect(p.wave - half * p.waveScale, greaterThan(0), reason: reason);
        // The words beside the record button, and the button beside them.
        final beside = p.size + p.speak.width + p.beginWidth;
        expect(beside, lessThanOrEqualTo(p.wide + .5), reason: reason);

        for (var step = 1; step <= 5; step++) {
          expect(scene(tester).x, step);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          expect(tester.takeException(), isNull, reason: reason);
          final examples = find.bySemanticsLabel(RegExp('^${strings.thisIsExample}'));
          expect(examples, step == 1 || step == 5 ? findsNothing : findsOneWidget);
          if (step == 5) break;
          await tester.tap(find.bySemanticsLabel(strings.next));
          await run(tester, 5200);
        }
      }
    }
    semantics.dispose();
  });

  testWidgets('over notes it ends on the notes', (tester) async {
    final store = empty()
      ..put(note(DateTime(2026, 12, 28, 9), 'کوردستان خاکی باپیرانمانە'));
    await open(tester, store: store);
    await run(tester, 2500);
    await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.skip));
    for (var at = 0; at < 1500; at += 160) {
      await run(tester, 160);
      await shoot(tester, 'intro_notes_${'$at'.padLeft(4, '0')}');
    }
    await run(tester, 1200);
    expect(state(tester).scene, isNull);
    await shoot(tester, 'intro_notes_end');
    await rest(tester);
  });

  // -- The app as main.dart puts it together, with the real home page.

  Future<({Directory folder, Settings settings})> launch(
    WidgetTester tester, {
    Directory? again,
    bool shared = false,
    void Function(Directory folder)? before,
    Future<Object?>? Function(MethodCall call)? audio,
  }) async {
    final folder = again ?? Directory.systemTemp.createTempSync('deng_intro');
    if (again == null) addTearDown(() => folder.deleteSync(recursive: true));
    before?.call(folder);
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => folder.path,
      )
      ..setMockMethodCallHandler(const MethodChannel('deng/audio'), (call) async {
        if (audio?.call(call) case final answer?) return answer;
        return call.method == 'hasShared' ? shared : null;
      });
    addTearDown(
      () => messenger.setMockMethodCallHandler(const MethodChannel('deng/audio'), null),
    );
    final settings = Settings(File('${folder.path}/settings.json'));
    await tester.runAsync(settings.load);
    tester.view
      ..physicalSize = const Size(800, 1720)
      ..devicePixelRatio = 2
      ..padding = const FakeViewPadding(top: 64, bottom: 40);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SettingsScope(
        key: UniqueKey(),
        settings: settings,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: kurdishTheme(Brightness.light),
          home: Opening(
            shared: () async => shared,
            child: HomePage(microphone: _Deaf()),
          ),
        ),
      ),
    );
    return (folder: folder, settings: settings);
  }

  /// Lets files and the recognizer work, which are not on the clock of the test.
  Future<void> until(WidgetTester tester, bool Function() ready, [String? why]) async {
    for (var i = 0; i < 600 && !ready(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(ready(), isTrue, reason: why);
  }

  HomeView home(WidgetTester tester) =>
      tester.widget<HomeView>(find.byType(HomeView, skipOffstage: false));
  bool introduces(WidgetTester tester) => state(tester).scene != null;

  Future<void> close(WidgetTester tester) async {
    await until(tester, () => home(tester).status == Status.ready, 'the model');
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await tester.pump();
    }
  }

  testWidgets('the first launch shows it once, and keeps the dialect', (tester) async {
    final app = await launch(tester);
    await until(tester, () => home(tester).store != null);
    expect(app.settings.introduced, isFalse);
    // It waits below the opening, and goes on from its last frame.
    while (tester.state<OpeningState>(find.byType(Opening)).scene.over == false) {
      expect(state(tester).scene!.started, isFalse);
      await run(tester, 16);
    }
    final logo = find.descendant(
      of: find.byType(Onboarding),
      matching: find.byType(LogoWord),
    );
    expect(logo, findsOneWidget, reason: 'in the same frame, not in the next');
    await shoot(tester, 'intro_first_0000');
    for (final at in [160, 320, 480, 640, 960]) {
      await run(tester, 160);
      await shoot(tester, 'intro_first_${'$at'.padLeft(4, '0')}');
    }
    await run(tester, 2500);
    expect(scene(tester).x, 1);
    await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.label));
    await run(tester, 900);
    expect(home(tester).dialect, Dialect.kurmanji);
    await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.strings.skip));
    await run(tester, 2600);
    expect(introduces(tester), isFalse);
    expect(app.settings.introduced, isTrue);
    await until(tester, () => home(tester).status == Status.ready);
    expect(find.bySemanticsLabel(Dialect.kurmanji.strings.start), findsOneWidget);
    await tester.runAsync(() async {
      await app.settings.saved;
      await home(tester).store!.saved;
    });
    final notes = jsonDecode(File('${app.folder.path}/notes.json').readAsStringSync());
    expect((notes as Map)['dialect'], Dialect.kurmanji.code);
    await close(tester);

    // Not a second time.
    final again = await launch(tester, again: app.folder);
    expect(again.settings.introduced, isTrue);
    expect(introduces(tester), isFalse);
    await until(tester, () => home(tester).store != null);
    expect(home(tester).dialect, Dialect.kurmanji);
    await run(tester, 4000);
    expect(introduces(tester), isFalse);
    await close(tester);
  });

  testWidgets('closed before its end, it is there again', (tester) async {
    final app = await launch(tester);
    await until(tester, () => home(tester).store != null);
    await run(tester, 6000);
    expect(introduces(tester), isTrue);
    await tester.tap(find.bySemanticsLabel(Dialect.kurmanji.label));
    await run(tester, 900);
    await close(tester);
    await launch(tester, again: app.folder);
    await until(tester, () => home(tester).store != null);
    await run(tester, 6000);
    expect(introduces(tester), isTrue);
    expect(says(Dialect.kurmanji.strings.chooseDialect), findsOneWidget);
    await close(tester);
  });

  testWidgets('it begins in the dialect that was chosen before', (tester) async {
    await launch(
      tester,
      before: (folder) {
        File('${folder.path}/settings.json').writeAsStringSync('{"introduced":false}');
        File('${folder.path}/notes.json').writeAsStringSync(
          jsonEncode({
            'dialect': Dialect.kurmanji.code,
            'words': <String>[],
            'notes': <Object>[],
          }),
        );
      },
    );
    await until(tester, () => home(tester).store != null);
    while (!tester.state<OpeningState>(find.byType(Opening)).scene.over) {
      await run(tester, 16);
    }
    final p = scene(tester).p;
    expect(p.dialect, Dialect.kurmanji);
    for (var i = 0; i < 8; i++) {
      expect(scene(tester).turn.x, 1);
      final logo = find.descendant(
        of: find.byType(Onboarding),
        matching: find.byType(LogoWord),
      );
      expect(tester.getRect(logo).left, closeTo(IntroPlaces.edge, 2));
      expect(scene(tester).spotX.x, closeTo(p.dot.dx, 1));
      await run(tester, 16);
    }
    await close(tester);
  });

  testWidgets('skipped, it counts as seen before it is gone', (tester) async {
    final app = await launch(tester);
    await until(tester, () => home(tester).store != null);
    await run(tester, 6000);
    await tester.tap(find.bySemanticsLabel(Dialect.sorani.strings.skip));
    await run(tester, 48);
    expect(introduces(tester), isTrue);
    expect(app.settings.introduced, isTrue);
    await run(tester, 2600);
    await close(tester);
  });

  testWidgets('somebody who has notes or words never gets it', (tester) async {
    for (final (notes, words) in [(1, 0), (0, 1)]) {
      final app = await launch(
        tester,
        before: (folder) => File('${folder.path}/notes.json').writeAsStringSync(
          jsonEncode({
            'dialect': 'ku-Sorani',
            'words': [if (words > 0) 'هێمن'],
            'notes': [if (notes > 0) note(DateTime(2026, 12, 28), 'سڵاو').toJson()],
          }),
        ),
      );
      await until(tester, () => home(tester).store != null);
      expect(introduces(tester), isFalse);
      expect(app.settings.introduced, isTrue, reason: 'nor after deleting them all');
      await run(tester, 4000);
      expect(introduces(tester), isFalse);
      await close(tester);
    }
  });

  testWidgets('it does not hide that the notes could not be read', (tester) async {
    final app = await launch(
      tester,
      before: (folder) {
        File('${folder.path}/notes.json').writeAsStringSync('damaged');
        // Something is in the way of putting the damaged file aside.
        Directory('${folder.path}/notes.json.damaged/x').createSync(recursive: true);
      },
    );
    await until(tester, () => home(tester).status == Status.failed);
    await run(tester, 4000);
    expect(home(tester).store, isNull);
    expect(introduces(tester), isFalse);
    expect(app.settings.introduced, isFalse, reason: 'it is for the next time');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a shared recording comes first, and it waits for the next time', (
    tester,
  ) async {
    final app = await launch(tester, shared: true);
    await until(tester, () => home(tester).store != null);
    await run(tester, 2500);
    expect(introduces(tester), isFalse);
    expect(app.settings.introduced, isFalse);
    await close(tester);
    await tester.runAsync(() => app.settings.saved);
    // By then the recording has become a note.
    await launch(
      tester,
      again: app.folder,
      before: (folder) => File('${folder.path}/notes.json').writeAsStringSync(
        jsonEncode({
          'dialect': 'ku-Sorani',
          'words': <String>[],
          'notes': [note(DateTime(2026, 12, 28), 'سڵاو').toJson()],
        }),
      ),
    );
    await until(tester, () => home(tester).store != null);
    await run(tester, 4000);
    expect(introduces(tester), isTrue);
    await close(tester);
  });

  testWidgets('it gives way to a recording that is shared while it is there', (
    tester,
  ) async {
    var given = false;
    final app = await launch(
      tester,
      audio: (call) {
        if (call.method != 'takeShared' || !given) return null;
        given = false;
        return Future.value('content://voice');
      },
    );
    await until(tester, () => home(tester).status == Status.ready);
    await run(tester, 5000);
    expect(introduces(tester), isTrue);
    given = true;
    // Not awaited: the answer comes only once it has been read.
    unawaited(
      tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'deng/audio',
        const StandardMethodCodec().encodeMethodCall(const MethodCall('shared')),
        (_) {},
      ),
    );
    await until(tester, () => !introduces(tester));
    expect(find.byType(HomeView), findsOneWidget);
    expect((app.settings.introduced, app.settings.postponed), (false, true));
    await close(tester);
  });

  testWidgets('it can be seen again from the settings', (tester) async {
    final strings = Dialect.sorani.strings;
    await launch(
      tester,
      before: (folder) {
        File('${folder.path}/settings.json').writeAsStringSync('{"theme":"light"}');
      },
    );
    await until(tester, () => home(tester).status == Status.ready);
    await run(tester, 5000);
    expect(introduces(tester), isFalse, reason: 'settings from before there was one');
    await tester.tap(find.bySemanticsLabel(strings.settings));
    await run(tester, 1500);
    await tester.scrollUntilVisible(
      find.text(strings.showIntro),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await run(tester, 600);
    await shoot(tester, 'intro_row');
    await tester.tap(find.text(strings.showIntro));
    for (final at in [96, 192, 288, 480]) {
      await run(tester, at == 480 ? 192 : 96);
      await shoot(tester, 'intro_again_${'$at'.padLeft(4, '0')}');
    }
    await run(tester, 3000);
    expect(find.byType(SettingsPage), findsNothing);
    expect(scene(tester).x, 1);
    // Back from its first step is back home, where it was asked for.
    final left = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        left.add(call.method);
        return null;
      });
    await tester.binding.handlePopRoute();
    await run(tester, 600);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    expect(left, isNot(contains('SystemNavigator.pop')));
    expect(introduces(tester), isFalse);
    expect(find.bySemanticsLabel(strings.start), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(strings.settings));
    await run(tester, 1500);
    await tester.scrollUntilVisible(
      find.text(strings.showIntro),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await run(tester, 600);
    await tester.tap(find.text(strings.showIntro));
    await run(tester, 3500);
    await tester.tap(find.bySemanticsLabel(strings.skip));
    await run(tester, 2600);
    expect(introduces(tester), isFalse);
    expect(find.bySemanticsLabel(strings.start), findsOneWidget);
    await close(tester);
  });

  testWidgets('pictures of all of it', (tester) async {
    for (final (name, dark, size, scale) in kinds) {
      for (final dialect in Dialect.values) {
        await open(tester, dialect: dialect, dark: dark, size: size, scale: scale);
        await run(tester, 32);
        await pictures(tester);
        for (final place in [
          ...[.3, .6, 1.0, 1.05, 1.1, 1.2, 1.4, 1.7, 2.0, 2.07, 2.13, 2.25, 2.4, 2.7],
          ...[3.0, 3.15, 3.3, 3.45, 3.6, 3.75, 4.0, 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.75],
          ...[5.0, 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7, 5.85, 6.0],
        ]) {
          scene(tester).standAt(place);
          await run(tester, 48);
          await shoot(
            tester,
            'intro_${name}_${dialect.name}_${place.toStringAsFixed(2)}',
          );
        }
      }
    }
  }, skip: shots == null);
}

/// A microphone nobody may ask for yet.
class _Deaf implements Microphone {
  @override
  Future<bool> hasPermission() => throw StateError('It asked for the microphone');

  @override
  Future<Stream<Uint8List>> start() => throw StateError('It listened');

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

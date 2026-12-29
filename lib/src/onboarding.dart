import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dialect.dart';
import 'home_view.dart';
import 'logo.dart';
import 'moves.dart';
import 'note_actions.dart';
import 'onboarding_paint.dart';
import 'onboarding_places.dart';
import 'onboarding_scene.dart';
import 'opening.dart';
import 'poster/poster.dart';
import 'springs.dart';
import 'theme.dart';

/// Shows what the app does, once, over [child], which is the home screen. It goes on
/// from where the opening ends, and turns into the home screen at its own end. The
/// [child] is built and loading beneath it from the start.
class Onboarding extends StatefulWidget {
  const Onboarding({
    super.key,
    required this.on,
    this.ready = true,
    required this.dialect,
    required this.status,
    required this.empty,
    required this.onDialect,
    this.asked = false,
    this.onSeen,
    required this.onDone,
    required this.child,
  });

  /// Whether it is there. It gives way at once when it no longer is.
  final bool on;

  /// Whether it can begin; until then it only covers the home screen.
  final bool ready;
  final Dialect dialect;
  final Status status;

  /// Whether there are no notes on the home screen.
  final bool empty;
  final ValueChanged<Dialect> onDialect;

  /// Whether the person asked to see it. Then going back from its first step leads to
  /// the home screen they came from, and not out of the app.
  final bool asked;

  /// It is on its way to its end, and need not be shown again.
  final VoidCallback? onSeen;

  /// It was seen or skipped, and is gone.
  final VoidCallback onDone;
  final Widget child;

  @override
  State<Onboarding> createState() => OnboardingState();
}

@visibleForTesting
class OnboardingState extends State<Onboarding> with TickerProviderStateMixin {
  OnboardingScene? _scene;
  OpeningCue? _opening;
  List<IntroPlaces>? _places;
  Object? _measured;

  /// The pictures as they are needed, no larger than they are shown.
  final _images = <int, ui.Image>{};
  final _asked = <int>{};

  // What was built last, to build it again only when it changes.
  var _covers = true, _quiet = false, _goal = 1;
  var _seen = false;

  @visibleForTesting
  OnboardingScene? get scene => _scene;

  @visibleForTesting
  Set<int> get read => _images.keys.toSet();

  Strings get _strings => widget.dialect.strings;

  @override
  void initState() {
    super.initState();
    if (widget.on) _come();
  }

  void _come() {
    _scene = OnboardingScene(this)
      ..side = widget.dialect.index
      ..turn.jump(widget.dialect.index.toDouble())
      ..motion.addListener(_onScene);
    _covers = true;
    _quiet = _seen = false;
    _goal = 1;
    _measured = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final opening = OpeningCue.of(context);
    if (opening != _opening) {
      _opening?.removeListener(_onOpening);
      _opening = opening?..addListener(_onOpening);
    }
    _prepare();
  }

  @override
  void didUpdateWidget(Onboarding oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.on && !oldWidget.on) {
      _drop();
      _come();
    } else if (!widget.on && oldWidget.on) {
      final scene = _scene;
      // Where nobody has seen it, there is nothing to give way.
      if (scene != null && !scene.started) {
        _drop();
      } else {
        scene?.leave();
      }
    }
    _scene?.side = widget.dialect.index;
    if (oldWidget.dialect != widget.dialect) _scene?.motion.wake();
    _prepare();
  }

  /// Measures what has changed, and begins once it can.
  void _prepare() {
    final scene = _scene;
    if (scene == null) return;
    final media = MediaQuery.of(context), tone = Tone.of(context);
    scene
      ..empty = widget.empty
      ..motion.still =
          media.disableAnimations || MediaQuery.accessibleNavigationOf(context);
    final measured = (media.size, media.padding, media.viewPadding, media.textScaler);
    if (_measured != (measured, tone)) {
      final old = _places;
      _measured = (measured, tone);
      scene.places = _places = [
        for (final dialect in Dialect.values)
          IntroPlaces(
            screen: media.size,
            padding: EdgeInsets.only(
              top: media.padding.top,
              bottom: media.viewPadding.bottom,
            ),
            dialect: dialect,
            tone: tone,
            scaler: media.textScaler,
          ),
      ];
      scene.settle();
      for (final each in old ?? const <IntroPlaces>[]) {
        each.dispose();
      }
    }
    // The dialect is only known once the notes have been read: nothing turns for that.
    if (!scene.started) {
      scene.turn.jump(scene.side.toDouble());
      scene.settle();
    }
    _begin();
  }

  /// The logo is this one's in the very frame in which the opening lets go of it.
  void _onOpening() => setState(_begin);

  bool get _opened => (_opening?.stage ?? OpeningStage.over) == OpeningStage.over;

  /// Only from where it is built anew right after.
  void _begin() {
    final scene = _scene;
    if (scene == null || scene.started || !widget.on || !widget.ready || !_opened) return;
    scene.start();
    unawaited(_open(0));
  }

  Future<void> _open(int i) async {
    final scene = _scene;
    if (scene == null || !_asked.add(i)) return;
    final stage = scene.pictures[i].city.stageIn(PosterFormat.post);
    final width = max(
      1,
      (scene.p.photo.width * MediaQuery.devicePixelRatioOf(context)).ceil(),
    );
    final scale = width / stage.size.width;
    try {
      final recorder = ui.PictureRecorder();
      scene.pictures[i].city.paint(Canvas(recorder)..scale(scale), stage);
      final drawn = recorder.endRecording();
      final image = await drawn.toImage(width, (stage.size.height * scale).round());
      drawn.dispose();
      if (!mounted || _scene != scene) return image.dispose();
      _images[i] = image;
      scene.motion.wake();
    } catch (e) {
      debugPrint('Could not open the picture: $e');
    }
  }

  void _onScene() {
    final scene = _scene!;
    if (scene.ends && !_seen) {
      _seen = true;
      widget.onSeen?.call();
    }
    if (scene.leaving.x == 1) {
      final seen = widget.on;
      setState(_drop);
      if (seen) widget.onDone();
      return;
    }
    if (scene.x > 2.5) unawaited(_open(0));
    if (scene.x > 3.5) unawaited(_open((scene.layers.last + 1) % scene.pictures.length));
    final covers = scene.covers, quiet = scene.quiet;
    if (covers == _covers && quiet == _quiet && scene.goal == _goal) return;
    setState(() {
      _covers = covers;
      _quiet = quiet;
      _goal = scene.goal;
    });
  }

  void _drop() {
    final scene = _scene;
    _scene = null;
    // Its motion may be what is calling just now.
    if (scene != null) scheduleMicrotask(scene.dispose);
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
    _asked.clear();
  }

  @override
  void dispose() {
    _opening?.removeListener(_onOpening);
    _scene?.dispose();
    _scene = null;
    _drop();
    for (final each in _places ?? const <IntroPlaces>[]) {
      each.dispose();
    }
    super.dispose();
  }

  // -- What the person does.

  void _choose(Dialect dialect) {
    final scene = _scene!;
    if (scene.x > 1.1 || scene.goal > 1) return;
    HapticFeedback.selectionClick();
    scene.wave();
    if (dialect != widget.dialect) widget.onDialect(dialect);
  }

  void _act(Act act) {
    final scene = _scene!;
    act == Act.copy ? HapticFeedback.lightImpact() : HapticFeedback.selectionClick();
    scene.act(act);
    setState(() {});
  }

  /// How much more the shot moves with a finger on the strip that shows it.
  double _by = 1;

  void _dragStart(DragStartDetails drag) {
    final scene = _scene!;
    final strip = winder(scene).rect;
    _by = scene.x < 4.5 && strip.contains(drag.localPosition) ? -2.2 : 1;
    scene.hold(drag.localPosition.dx);
  }

  void _dragEnd(double speed) => _scene!.letGo(speed, _by);

  void _wound(TapUpDetails tap) {
    final scene = _scene!, strip = winder(scene).rect;
    final place = tap.localPosition.dx / strip.width;
    scene.go(
      ((scene.p.rtl ? 1 - place : place) * OnboardingScene.steps).ceil().clamp(
        1,
        OnboardingScene.steps,
      ),
    );
  }

  // -- Building.

  @override
  Widget build(BuildContext context) {
    final scene = _scene, covered = scene != null && _covers;
    return Stack(
      fit: StackFit.expand,
      children: [
        // It is laid out all the while, but neither drawn nor moving out of sight.
        TickerMode(
          enabled: !covered || !_quiet,
          child: Offstage(
            offstage: covered,
            child: ExcludeFocus(excluding: covered, child: widget.child),
          ),
        ),
        if (scene != null) _over(scene),
      ],
    );
  }

  Widget _over(OnboardingScene scene) {
    final tone = Tone.of(context), goal = scene.goal;
    final leaves = goal == OnboardingScene.home || !widget.on;
    return PopScope(
      canPop: goal == 1 && !widget.asked || leaves,
      onPopInvokedWithResult: (popped, _) {
        if (popped || leaves) return;
        goal == 1 ? scene.leave() : scene.go(goal - 1);
      },
      child: AnnotatedRegion(
        value: systemBars(tone),
        child: Directionality(
          textDirection: widget.dialect.direction,
          child: IgnorePointer(
            ignoring: !widget.on || !scene.started,
            child: ExcludeSemantics(
              excluding: leaves || !scene.started,
              child: ListenableBuilder(
                listenable: scene.motion,
                builder: (_, child) => Opacity(
                  opacity:
                      (1 - scene.leaving.share) *
                      (scene.empty ? 1 : 1 - scene.at(5, 1, 1.65)),
                  child: child,
                ),
                child: Material(
                  type: MaterialType.transparency,
                  // Below the opening there is no logo yet: that is still landing.
                  child: _opened ? _page(scene, tone) : ColoredBox(color: tone.ground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(OnboardingScene scene, Tone tone) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onHorizontalDragStart: _dragStart,
    onHorizontalDragUpdate: (drag) => scene.wind(drag.localPosition.dx, _by),
    onHorizontalDragEnd: (drag) => _dragEnd(drag.velocity.pixelsPerSecond.dx),
    onHorizontalDragCancel: () => _dragEnd(0),
    child: Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: BackPainter(scene))),
        ListenableBuilder(
          listenable: scene.motion,
          builder: (_, _) => Stack(children: [..._header(scene, tone), ..._acts(scene)]),
        ),
        ListenableBuilder(
          listenable: scene.motion,
          builder: (_, _) => Stack(children: _homeParts(scene, tone)),
        ),
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(painter: FrontPainter(scene, _images)),
          ),
        ),
        ListenableBuilder(
          listenable: scene.motion,
          builder: (_, _) =>
              Stack(children: [..._front(scene, tone), ..._touched(scene)]),
        ),
        ..._read(scene),
      ],
    ),
  );

  /// [child] in [place], as it comes and goes.
  Widget _at(Rect place, double here, Widget child, {double from = 1, Offset? shift}) =>
      Positioned.fromRect(
        rect: place,
        child: Opacity(
          opacity: here.clamp(0, 1),
          child: Transform.translate(
            offset: (shift ?? Offset.zero) * (1 - here),
            child: Transform.scale(scale: mix(from, 1, here), child: child),
          ),
        ),
      );

  /// A word of the page itself, which grows less with the letters of the phone.
  Widget _word(OnboardingScene scene, String text, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, textScaler: scene.p.large, maxLines: 1, style: style),
  );

  List<Widget> _header(OnboardingScene scene, Tone tone) {
    final p = scene.p, places = scene.places, away = scene.at(5, 0, .35);
    final here = scene.at(0, .5, .9) * (1 - away), d = scene.d;
    final width = mix(places[0].skipWidth, places[1].skipWidth, d);
    final end = p.narrow ? 6.0 : 10.0;
    return [
      Positioned.fromRect(
        rect: mixRect(places[0].logo, places[1].logo, scene.turn.x),
        // Its dot is the diamond.
        child: LogoWord(
          height: p.logo.height,
          ink: tone.ink,
          ground: tone.ground,
          dot: () => 0,
        ),
      ),
      // Skip goes round to the other side with the dialect.
      if (here > 0)
        _at(
          Rect.fromLTWH(
            mix(end, p.screen.width - end - width, scene.turn.x),
            p.middle - 24,
            width,
            48,
          ),
          here,
          IgnorePointer(
            ignoring: away > 0,
            child: Pressable(
              label: _strings.skip,
              onTap: () => scene.go(OnboardingScene.home, fast: true),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  for (final (i, each) in places.indexed)
                    _turned(
                      i == 0 ? 1 - ramp(d, 0, .5) : ramp(d, .5, 1),
                      _word(scene, each.strings.skip, label(15, color: tone.faded)),
                    ),
                ],
              ),
            ),
          ),
          shift: const Offset(0, 10),
        ),
    ];
  }

  Widget _turned(double here, Widget child) => here == 0
      ? const SizedBox()
      : Opacity(
          opacity: here,
          child: Transform.translate(offset: Offset(0, 10 * (1 - here)), child: child),
        );

  /// What can be done with the text, from under the picture and later back into it.
  List<Widget> _acts(OnboardingScene scene) {
    final p = scene.p, tone = p.tone, t = scene.clock(4);
    if (scene.clock(3) < 1.55 || t > .4 || !p.hasActs) return const [];
    final marks = [
      (Act.share, Icons.share_outlined, tone.share),
      (Act.copy, scene.copied.on ? Icons.check_rounded : Icons.copy_rounded, tone.copy),
      (Act.edit, Icons.edit_outlined, tone.ink),
      (Act.picture, Icons.image_outlined, tone.picture),
      (Act.words, Icons.playlist_add_rounded, tone.fresh),
    ];
    return [
      for (final (i, (act, icon, color)) in marks.indexed)
        _at(
          p.act(i),
          scene.at(3, 1.55 + i * .07, 2.05 + i * .07) *
              (1 - scene.at(4, i * .03, .24 + i * .03)),
          IgnorePointer(
            ignoring: (scene.x - 4).abs() > .05,
            // Only to be tried out on the example, so it is not offered to those who
            // listen to the screen: they hear what can be done in the sentence.
            child: ExcludeSemantics(
              child: ActionMark(
                icon: icon,
                label: p.actNames[i],
                color: color,
                width: p.actLine[i],
                tall: p.actTall[i],
                onTap: () => _act(act),
              ),
            ),
          ),
          from: .6,
          shift: const Offset(0, -74),
        ),
    ];
  }

  /// What the home screen has that was not there before.
  List<Widget> _homeParts(OnboardingScene scene, Tone tone) {
    final p = scene.p, strings = _strings;
    final free = widget.status == Status.ready;
    final speaks = scene.at(4, 1.6, 2.1), there = scene.at(5, .55, 1.15);
    final (:tool, :gap) = SpeakWords.measures(p.screen);
    return [
      if (speaks > 0)
        _at(
          p.speak,
          speaks,
          IgnorePointer(
            child: SpeakWords(
              said: SpeakWords.of(widget.status, strings),
              tall: p.size,
              gap: gap,
              onSpeak: free || widget.status == Status.failed ? () {} : null,
              swap: SwapWord(
                widget.dialect.label,
                onTap: () {},
                ink: tone.ink.withValues(alpha: .78),
                mark: tone.resume,
              ),
            ),
          ),
          shift: Offset(p.rtl ? 26 : -26, 0),
        ),
      if (scene.empty) ...[
        for (final (i, icon) in const [
          Icons.settings_outlined,
          Icons.search_rounded,
        ].indexed)
          if (scene.at(5, .5 + i * .1, .95 + i * .1) case final here when here > 0)
            _at(
              p.from(
                p.screen.width - (p.narrow ? 6 : 10) - 48.0 * (i + 1),
                p.middle - 24,
                48,
                48,
              ),
              here,
              Center(child: MorphIcon(icon, size: 25, color: tone.ink)),
              from: .6,
              shift: const Offset(0, -12),
            ),
        // The first message comes out of the button.
        if (there > 0)
          Positioned.fromRect(
            rect: p.message,
            child: Opacity(
              opacity: ramp(there, 0, .25),
              child: Transform.scale(
                scale: there,
                origin: Offset(p.button.dx, p.message.bottom) - p.message.center,
                child: FirstMessage(strings.noNotes),
              ),
            ),
          ),
      ],
    ];
  }

  /// What lies over the diamond and the bars: the button that goes on, and the tools
  /// that it becomes.
  List<Widget> _front(OnboardingScene scene, Tone tone) {
    final p = scene.p, split = scene.clock(5) > .08;
    final (:tool, gap: _) = SpeakWords.measures(p.screen);
    final begin = scene.at(4, 1, 1.5), before = 1 - ramp(begin, 0, .6);
    final d = scene.d;
    return [
      for (final (i, (icon, name, color)) in [
        (Icons.graphic_eq_rounded, _strings.openAudio, tone.resume),
        (Icons.playlist_add_rounded, _strings.myWords, tone.fresh),
      ].indexed)
        if (scene.at(5, .55 + i * .08, 1 + i * .08) case final here when here > 0)
          _at(
            p.tools[i],
            here,
            IgnorePointer(
              child: ActionMark(
                icon: icon,
                label: name,
                color: color,
                width: tool - 10,
                tall: p.size,
                onTap: i == 1 || widget.status == Status.ready ? () {} : null,
              ),
            ),
          ),
      // Its word leaves as it parts.
      if (split && scene.at(5, .08, .35) < 1)
        _at(
          nextRect(scene),
          1 - scene.at(5, .08, .35),
          IgnorePointer(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: _word(
                  scene,
                  _strings.begin,
                  label(p.nextSize, color: tone.ground),
                ),
              ),
            ),
          ),
        ),
      if (!split && scene.at(0, .85, 1.4) > 0)
        Positioned.fromRect(
          rect: nextRect(scene),
          child: Pressable(
            label: scene.goal >= OnboardingScene.steps ? _strings.begin : _strings.next,
            onTap: () => scene.go(scene.goal + 1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tone.ink,
                borderRadius: BorderRadius.circular(p.nextTall / 2),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (final (here, text) in [
                      ((1 - ramp(d, 0, .5)) * before, Dialect.sorani.strings.next),
                      (ramp(d, .5, 1) * before, Dialect.kurmanji.strings.next),
                      (ramp(begin, .4, 1), _strings.begin),
                    ])
                      _turned(
                        here,
                        _word(scene, text, label(p.nextSize, color: tone.ground)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ];
  }

  /// What can be touched, but is drawn with the rest.
  List<Widget> _touched(OnboardingScene scene) {
    final p = scene.p;
    return [
      if (scene.x < 1.1 && scene.goal == 1)
        for (final (i, dialect) in Dialect.values.indexed)
          Positioned.fromRect(
            rect: p.bubbles[i],
            child: Semantics(
              button: true,
              inMutuallyExclusiveGroup: true,
              selected: dialect == widget.dialect,
              label: dialect.label,
              onTap: () => _choose(dialect),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapDown: (_) => scene.press(i, true),
                onTapUp: (_) => scene.press(i, false),
                onTapCancel: () => scene.press(i, false),
                onTap: () => _choose(dialect),
              ),
            ),
          ),
      if ((scene.x - 4).abs() < .05 && p.hasPhoto)
        Positioned.fromRect(
          rect: p.photo,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => _act(Act.picture),
          ),
        ),
      if (scene.x >= 1 && scene.clock(4) < 1.2)
        Positioned.fromRect(
          rect: winder(scene).rect,
          child: Semantics(
            slider: true,
            label: _strings.appName,
            value: '${min(scene.goal, OnboardingScene.steps)}',
            increasedValue: '${min(scene.goal + 1, OnboardingScene.steps)}',
            decreasedValue: '${max(scene.goal - 1, 1)}',
            onIncrease: () => scene.go(min(scene.goal + 1, OnboardingScene.steps)),
            onDecrease: () => scene.go(scene.goal - 1),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: _wound,
            ),
          ),
        ),
      // It does not listen here yet: it goes to where it does.
      if (scene.x > 4.8 && scene.goal == OnboardingScene.steps)
        Positioned.fromRect(
          rect: p.from(IntroPlaces.edge, p.foot, p.size + p.speak.width, p.size),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => scene.go(OnboardingScene.home),
          ),
        ),
      // A name on its way to the user's own words.
      if (scene.chip.on) _chip(scene),
    ];
  }

  Widget _chip(OnboardingScene scene) {
    final p = scene.p, t = scene.chip.share, tone = p.tone;
    final to = p.act(Act.words.index).topCenter.translate(0, 20);
    final at = Offset.lerp(p.photoWords.first, to, ramp(t, .3, .9))!;
    return Positioned(
      left: at.dx - 100,
      top: at.dy - 40,
      width: 200,
      height: 80,
      child: IgnorePointer(
        child: Center(
          child: Transform.scale(
            scale: ramp(t, 0, .25) * (1 - .8 * ramp(t, .75, 1)),
            child: DecoratedBox(
              decoration: BoxDecoration(color: tone.card, borderRadius: _corners),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  p.sent.all.first.ink.plainText,
                  textScaler: p.large,
                  style: body(16.5, weight: 600, color: tone.ink, height: 1.4),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _corners = BorderRadiusDirectional.only(
    topStart: Radius.circular(5),
    topEnd: Radius.circular(19),
    bottomStart: Radius.circular(19),
    bottomEnd: Radius.circular(19),
  );

  /// For those who listen to the screen: what the drawn titles and examples say.
  List<Widget> _read(OnboardingScene scene) {
    if (scene.goal > OnboardingScene.steps) return const [];
    final p = scene.p, step = scene.goal - 1, heading = p.headings[step];
    final (Rect place, String example)? shown = switch (step) {
      1 when p.hasTape => (p.live(p.said.height), p.strings.exampleSaid),
      2 when p.hasRead => (p.read(p.sent.height), p.strings.exampleSent),
      3 when p.hasPhoto => (p.photo, p.strings.exampleSent),
      _ => null,
    };
    return [
      Positioned(
        key: ValueKey(step),
        left: IntroPlaces.edge,
        right: IntroPlaces.edge,
        top: heading.top,
        height: heading.big.height + 5 + heading.small.height,
        child: IgnorePointer(
          child: Semantics(
            container: true,
            header: true,
            liveRegion: true,
            label:
                '${heading.big.text}\n'
                '${step == 0 ? p.strings.dialectHelp : heading.small.text}',
          ),
        ),
      ),
      if (shown case (final place, final example))
        Positioned.fromRect(
          rect: place,
          child: IgnorePointer(
            child: Semantics(
              container: true,
              label: '${p.strings.thisIsExample}: $example',
            ),
          ),
        ),
    ];
  }
}

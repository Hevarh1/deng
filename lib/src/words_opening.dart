import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';

import 'dialect.dart';
import 'note_actions.dart';
import 'notes.dart';
import 'springs.dart';
import 'theme.dart';
import 'words_page.dart';

/// Opens the words out of their button on the home screen. The round of that button
/// goes along and becomes the one that adds a word, and on its way it hands out the
/// words. Going back they gather in it, and it goes home.
///
/// [tapped] is somewhere in the [WordsDoor] that the button stands in.
Future<void> openWords(
  BuildContext tapped, {
  required NoteStore store,
  required Dialect dialect,
}) {
  final door = tapped.findAncestorStateOfType<_WordsDoorState>()!;
  // Tapped again while they were still going back: they turn round where they are.
  final leaving = door._route;
  if (leaving != null && !leaving._flight._leaving) return leaving.popped;
  final flight = leaving?._flight ?? WordsFlight._(door._place);
  final route = door._route = _WordsRoute(store, dialect, door, flight);
  final closed = Navigator.of(tapped).push(route);
  leaving?._giveWay();
  return closed;
}

// -- Time.

/// One thing on its way between home, 0, and its place on the page, 1. It has the
/// springs of the app and can be sent back at any moment.
class _Leg {
  _Leg([this.x = 0]) : to = x;
  double x, to, speed = 0;
  var _wait = 0.0, _time = 0.0;
  var _feel = Feel.calm;
  SpringSimulation? _spring;

  bool get rests => x == to && speed == 0;
  double get share => x.clamp(0.0, 1.0);

  void jump(double at) {
    x = to = at;
    speed = 0;
    _spring = null;
  }

  /// What is moving already turns at once, without waiting for its turn.
  void send(double to, {double after = 0, Feel feel = Feel.calm}) {
    if (this.to == to) return;
    this.to = to;
    _wait = speed == 0 ? after : 0;
    _feel = feel;
    _spring = null;
    if (x == to) jump(to);
  }

  void _advance(double seconds) {
    if (rests) return;
    if (_wait > 0) {
      _wait -= seconds;
      if (_wait > 0) return;
      seconds = -_wait;
    }
    if (_spring == null) {
      _spring = SpringSimulation(
        SpringDescription.withDurationAndBounce(
          duration: Duration(milliseconds: (_feel.time * 1000).round()),
          bounce: 1 - _feel.damping,
        ),
        x,
        to,
        speed,
      );
      _time = 0;
    }
    _time += seconds;
    x = _spring!.x(_time);
    speed = _spring!.dx(_time);
    if ((x - to).abs() < .001 && speed.abs() < .012) jump(to);
  }
}

/// Everything that moves between the home screen and the words, on one clock.
class WordsFlight extends ChangeNotifier {
  WordsFlight._(this._door);

  /// A page that is simply there.
  WordsFlight.landed() : _door = null {
    _finish(1);
  }

  final Rect? Function()? _door;
  final _round = _Leg(), _ground = _Leg(), _page = _Leg(), _field = _Leg();
  final _words = <String, _Leg>{};
  final _parts = <_RenderInFlight>{};
  _RenderWindow? _window;
  _RenderRound? _add;

  /// Where the round is on the home screen.
  Rect? _home;

  /// Whether the words have been told when to go.
  var _told = true;

  /// Whether it goes back to the home screen.
  var _leaving = false;

  /// Whether everything is in its place, and the page is an ordinary one.
  final inPlace = ValueNotifier(false);

  Iterable<_Leg> get _legs => [
    ...[_round, _ground, _page, _field, _caughtUp],
    ..._words.values,
  ];
  bool get _rests => _told && _legs.every((leg) => leg.rests);

  /// Whether a touch is meant for the page, and not one too many for the button.
  bool get _ready => !_leaving && _round.x > .97;

  /// A word that comes later is simply there.
  _Leg _leg(String word) => _words.putIfAbsent(word, () => _Leg(_told ? 1 : 0));

  void _finish(double at) {
    for (final leg in _legs) {
      leg.jump(at);
    }
    _told = true;
    inPlace.value = at == 1;
    notifyListeners();
  }

  void _open() {
    _leaving = inPlace.value = false;
    _told = false;
    _home = _door?.call();
    _ground.send(1);
    _round.send(1);
    _caughtUp.send(1);
    // Their places are known once the page has been laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_told) return;
      _told = true;
      final words = _inSight(), none = words.isEmpty;
      for (final (i, word) in words.indexed) {
        word._leg.send(1, after: .02 + .09 * i / max(5, words.length));
      }
      _field.send(1, after: none ? .02 : .06);
      _page.send(1, after: .1);
    });
  }

  void _close() {
    _leaving = true;
    inPlace.value = false;
    _told = true;
    _keyboard = _media?.viewInsets.bottom ?? 0;
    _caughtUp.jump(0);
    final words = _inSight(), none = words.isEmpty;
    for (final (i, word) in words.reversed.indexed) {
      word._leg.send(0, after: .07 * i / max(5, words.length));
    }
    _page.send(0, feel: Feel.quick);
    _field.send(0, after: .02, feel: Feel.quick);
    // The round waits for the words, and the notes for the way to be clear.
    _ground.send(0, after: none ? .08 : .11);
    _round.send(0, after: none ? .08 : .12);
    // The home screen is laid out again only now, and may have another size.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_leaving) _home = _door?.call() ?? _home;
    });
  }

  /// What the page knows of the screen. It stays as it was when it began to leave:
  /// the keyboard goes at the same time, and would drag the words along. Should the
  /// page come back after all, it catches up.
  MediaQueryData _seen(MediaQueryData now) {
    if (_media case final kept? when _leaving) return kept;
    var seen = now;
    if (_caughtUp.x < 1) {
      final low = max(0.0, mix(_keyboard, now.viewInsets.bottom, _caughtUp.x));
      seen = now.copyWith(
        viewInsets: now.viewInsets.copyWith(bottom: low),
        padding: now.padding.copyWith(bottom: max(0, now.viewPadding.bottom - low)),
      );
    }
    if (seen.viewInsets != _media?.viewInsets) _lookAgain();
    return _media = seen;
  }

  MediaQueryData? _media;
  var _keyboard = 0.0;
  final _caughtUp = _Leg(1);

  /// For when everything has moved.
  void _lookAgain() {
    for (final part in _parts) {
      part._place = null;
    }
    _at = null;
  }

  /// Looks where everything is now, and finds the words that fly, the nearest to the
  /// round first. The others are simply there.
  List<_RenderHanded> _inSight() {
    _lookAgain();
    final window = _window?.place, to = _add?.place.center;
    if (window == null || to == null) return const [];
    final flying = <_RenderHanded>[];
    for (final word in _parts.whereType<_RenderHanded>()) {
      final place = word.place;
      word._low = place.bottom > window.bottom + .5;
      if (word._low || place.bottom <= window.top) {
        word._leg.jump(1);
      } else {
        flying.add(word);
      }
    }
    double far(_RenderHanded word) => (word.place.center - to).distanceSquared;
    return flying..sort((a, b) => far(a).compareTo(far(b)));
  }

  void _advance(double seconds) {
    for (final leg in _legs) {
      leg._advance(seconds);
    }
    _at = null;
    if (!_leaving && _rests) inPlace.value = true;
    notifyListeners();
  }

  /// Where the round is. It lifts off, leans in and is set down from above.
  Offset get _center => _at ??= _wayOf(_round.x);
  Offset? _at;

  Offset _wayOf(double t) {
    final to = _add!.place.center, from = _home?.center ?? to;
    final u = 1 - t, way = _add!.back ? 1.0 : -1.0;
    return from * (u * u * u) +
        (from + Offset(22 * way, -58)) * (3 * u * u * t) +
        (to + Offset(4 * way, -58)) * (3 * u * t * t) +
        to * (t * t * t);
  }
}

/// The route's clock: it runs until the last of them has come to rest.
class _Clock extends Simulation {
  _Clock(this._flight);
  final WordsFlight _flight;
  var _last = 0.0;

  @override
  double x(double time) {
    // A late frame slows things down instead of making them skip.
    _flight._advance((time - _last).clamp(0, .04));
    _last = time;
    return _flight._ground.share;
  }

  @override
  double dx(double time) => 0;

  @override
  bool isDone(double time) => _flight._rests;
}

/// Not a [PageRoute]: those are hidden for a frame, to look for heroes in them, and
/// the round would blink.
class _WordsRoute extends ModalRoute<void> {
  _WordsRoute(this._store, this._dialect, this._door, this._flight);
  final NoteStore _store;
  final Dialect _dialect;
  final _WordsDoorState _door;
  final WordsFlight _flight;

  bool get _still => navigator!.context
      .getInheritedWidgetOfExactType<MediaQuery>()!
      .data
      .disableAnimations;

  @override
  bool get opaque => true;
  @override
  bool get barrierDismissible => false;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  bool get maintainState => true;
  @override
  Duration get transitionDuration =>
      _still ? Duration.zero : const Duration(milliseconds: 700);

  @override
  Simulation? createSimulation({required bool forward}) {
    if (_still) {
      _flight._leaving = !forward;
      _flight._finish(forward ? 1 : 0);
      return null;
    }
    forward ? _flight._open() : _flight._close();
    return _Clock(_flight);
  }

  @override
  void install() {
    super.install();
    _door._away.value = true;
    controller!.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) _arrived();
    });
  }

  @override
  void dispose() {
    _arrived();
    super.dispose();
  }

  /// The round is back in its button.
  void _arrived() {
    if (_door._route != this) return;
    _door._route = null;
    if (_door.mounted) _door._away.value = false;
  }

  /// Another one has taken over everything that was on its way.
  void _giveWay() => controller!.value = 0;

  @override
  Widget buildPage(BuildContext context, Animation<double> _, Animation<double> _) =>
      _Kept(
        flight: _flight,
        child: WordsPage(store: _store, dialect: _dialect, flight: _flight),
      );

  @override
  DelegatedTransitionBuilder get delegatedTransition => _behind;

  Widget _behind(
    BuildContext context,
    Animation<double> _,
    Animation<double> _,
    bool _,
    Widget? home,
  ) => InFlight._behind(_flight, child: home);
}

/// Gives the page the keyboard that the flight wants it to see.
class _Kept extends StatelessWidget {
  const _Kept({required this.flight, required this.child});
  final WordsFlight flight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final now = MediaQuery.of(context);
    return ListenableBuilder(
      listenable: flight,
      builder: (_, child) => MediaQuery(data: flight._seen(now), child: child!),
      child: child,
    );
  }
}

// -- At home.

/// Stands around the button of the words, and leaves its round out while that is
/// away.
class WordsDoor extends StatefulWidget {
  const WordsDoor({super.key, required this.builder});
  final WidgetBuilder builder;

  @override
  State<WordsDoor> createState() => _WordsDoorState();
}

class _WordsDoorState extends State<WordsDoor> {
  final _away = ValueNotifier(false);
  _WordsRoute? _route;

  /// Where the round is at rest, however much of the screen moves just now: by
  /// what was laid out, and not by where it is painted.
  Rect? _place([RenderObject? within]) {
    if (!mounted) return null;
    RenderBox? round;
    void look(Element element) {
      if (element.widget is IconRound) round = element.renderObject as RenderBox?;
      if (round == null) element.visitChildElements(look);
    }

    context.visitChildElements(look);
    if (round == null || !round!.hasSize) return null;
    var at = Offset.zero;
    for (RenderObject? box = round; box != null && box != within; box = box.parent) {
      if (box.parentData case BoxParentData(:final offset)) at += offset;
    }
    return at & round!.size;
  }

  @override
  void dispose() {
    _away.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _Doorway(this, child: Builder(builder: widget.builder));
}

class _Doorway extends SingleChildRenderObjectWidget {
  const _Doorway(this.door, {super.child});
  final _WordsDoorState door;

  @override
  _RenderDoorway createRenderObject(BuildContext context) => _RenderDoorway(door);
}

class _RenderDoorway extends RenderProxyBox {
  _RenderDoorway(this.door);
  final _WordsDoorState door;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    door._away.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    door._away.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final round = door._away.value ? door._place(this) : null;
    if (round == null) return super.paint(context, offset);
    context.pushClipPath(
      needsCompositing,
      offset,
      Offset.zero & size,
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(40))
        ..addOval(round.inflate(1)),
      super.paint,
    );
  }
}

// -- What moves. It is only painted elsewhere: everything is laid out, found and read
// aloud where it will be.

/// Something that has its part in the opening.
class InFlight extends SingleChildRenderObjectWidget {
  const InFlight._(this._flight, this._make, {super.key, super.child});

  /// The home screen behind the words.
  InFlight._behind(WordsFlight flight, {Widget? child})
    : this._(flight, _RenderBehind.new, key: ObjectKey(flight), child: child);

  /// The sand of the page, which comes over the home screen.
  const InFlight.ground(WordsFlight flight, {Key? key, Widget? child})
    : this._(flight, _RenderGround.new, key: key, child: child);

  /// Where the words are to be seen once they are in their places.
  const InFlight.window(WordsFlight flight, {Key? key, Widget? child})
    : this._(flight, _RenderWindow.new, key: key, child: child);

  /// Something that just comes in softly.
  const InFlight.softly(WordsFlight flight, {Key? key, Widget? child})
    : this._(flight, _RenderSoftly.new, key: key, child: child);

  /// One word, which the round hands out.
  InFlight.word(WordsFlight flight, String word, {Key? key, Widget? child})
    : this._(
        flight,
        (flight, tone) => _RenderHanded(flight, tone, word),
        key: key,
        child: child,
      );

  /// Where new words are written: a line drawn out of the round, which opens.
  const InFlight.field(WordsFlight flight, {Key? key, Widget? child})
    : this._(flight, _RenderField.new, key: key, child: child);

  /// The round itself, once the button of the home screen.
  const InFlight.round(WordsFlight flight, {Key? key, Widget? child})
    : this._(flight, _RenderRound.new, key: key, child: child);

  final WordsFlight _flight;
  final _RenderInFlight Function(WordsFlight flight, Tone tone) _make;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _make(_flight, Tone.of(context))
        ..back = _isBack(context)
        ..pixels = MediaQuery.devicePixelRatioOf(context);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderInFlight)
        ..tone = Tone.of(context)
        ..back = _isBack(context)
        ..pixels = MediaQuery.devicePixelRatioOf(context);

  static bool _isBack(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;
}

abstract class _RenderInFlight extends RenderProxyBox {
  _RenderInFlight(this.flight, this._tone);
  final WordsFlight flight;

  Tone get tone => _tone;
  Tone _tone;
  set tone(Tone tone) {
    if (_tone == tone) return;
    _tone = tone;
    markNeedsPaint();
  }

  /// Whether the lines run from right to left.
  bool get back => _back;
  var _back = false;
  set back(bool back) {
    if (_back == back) return;
    _back = back;
    markNeedsPaint();
  }

  /// How many of them the screen has for each of ours.
  var pixels = 1.0;

  /// Where it is on the screen. That is looked up once for every way it goes.
  Rect get place => _place ??= localToGlobal(Offset.zero) & size;
  Rect? _place;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    flight
      .._parts.add(this)
      ..addListener(markNeedsPaint);
  }

  @override
  void detach() {
    flight
      .._parts.remove(this)
      ..removeListener(markNeedsPaint);
    super.detach();
  }
}

/// It sinks a little while it pales.
class _RenderBehind extends _RenderInFlight {
  _RenderBehind(super.flight, super.tone);

  @override
  void paint(PaintingContext context, Offset offset) {
    context.canvas.drawRect(offset & size, Paint()..color = tone.ground);
    // By whole pixels, or what the edges of the list cover would shine through them.
    final down = (18 * flight._ground.share * pixels).round() / pixels;
    super.paint(context, offset + Offset(0, down));
  }
}

class _RenderGround extends _RenderInFlight {
  _RenderGround(super.flight, super.tone);

  @override
  void paint(PaintingContext context, Offset offset) {
    final here = ramp(flight._ground.x, 0, .75);
    if (here > 0) {
      context.canvas.drawRect(
        offset & size,
        Paint()..color = tone.ground.withValues(alpha: here),
      );
    }
    super.paint(context, offset);
  }
}

class _RenderWindow extends _RenderInFlight {
  _RenderWindow(super.flight, super.tone);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    flight._window = this;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // The list has its own edges again, or is not full and needs none.
    if (flight.inPlace.value || size.height < constraints.maxHeight) {
      return super.paint(context, offset);
    }
    context.pushClipRect(
      needsCompositing,
      offset,
      // The words come from below it. None ever comes from above.
      const Rect.fromLTRB(-1e4, 0, 1e4, 1e4),
      super.paint,
    );
  }
}

class _RenderSoftly extends _RenderInFlight {
  _RenderSoftly(super.flight, super.tone);

  @override
  void paint(PaintingContext context, Offset offset) {
    final here = flight._page.share;
    if (here == 1) return super.paint(context, offset);
    if (here == 0) return;
    context.pushOpacity(
      offset + Offset(0, 14 * (1 - here)),
      (255 * ramp(here, .1, 1)).round(),
      super.paint,
    );
  }
}

class _RenderHanded extends _RenderInFlight {
  _RenderHanded(super.flight, super.tone, this.word);
  final String word;
  late final _leg = flight._leg(word);

  /// Whether the list goes on below the window here, and hides some of it.
  var _low = false;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      _leg.x > .9 && super.hitTest(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_low && !flight.inPlace.value) return _paintLow(context, offset);
    if (_leg.x == 1) return super.paint(context, offset);
    // It is inside the round before it has quite stopped, and leaves nothing there.
    final t = (_leg.x - .04) / .96;
    if (t <= 0) return;
    final from = flight._center - place.topLeft, to = size.center(Offset.zero);
    // Up first, and then out to its side.
    final turn = Offset(mix(from.dx, to.dx, .32), mix(from.dy, to.dy, .8)), u = 1 - t;
    final at = from * (u * u) + turn * (2 * u * t) + to * (t * t);
    final tilt = .1 * u * ((to.dx - from.dx) / 160).clamp(-1, 1);
    final large = mix(.1, 1, t * mix(t, 1, .5));
    context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.translationValues(at.dx, at.dy, 0)
        ..rotateZ(tilt)
        ..scaleByDouble(large, large, 1, 1)
        ..translateByDouble(-to.dx, -to.dy, 0, 1),
      super.paint,
    );
  }

  /// It only pales, behind the edge that it had.
  void _paintLow(PaintingContext context, Offset offset) {
    final window = flight._window?.place;
    if (window == null || flight._page.share == 0) return;
    context.pushClipRect(
      needsCompositing,
      offset,
      window.shift(-place.topLeft),
      (context, offset) =>
          context.pushOpacity(offset, (255 * flight._page.share).round(), super.paint),
    );
  }
}

class _RenderField extends _RenderInFlight {
  _RenderField(super.flight, super.tone);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      flight._ready && super.hitTest(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    final open = flight._field.x;
    if (open == 1) return super.paint(context, offset);
    if (open < .01) return;
    final round = flight._center - place.topLeft;
    final near = back ? 0.0 : size.width, far = size.width - near;
    final out = ramp(open, 0, .7), tall = mix(3, size.height, ramp(open, .35, 1));
    final a = mix(round.dx, near, out), b = mix(round.dx, far, out);
    final y = mix(round.dy, size.height / 2, ramp(open, 0, .8));
    final shape = RRect.fromLTRBR(
      min(a, b),
      y - tall / 2,
      max(a, b),
      y + tall / 2,
      Radius.circular(min(24, tall / 2)),
    );
    context.canvas.drawRRect(shape.shift(offset), Paint()..color = tone.card);
    final said = ramp(open, .6, 1);
    if (said == 0) return;
    context.pushClipRRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      shape,
      (context, offset) => context.pushOpacity(offset, (255 * said).round(), super.paint),
    );
  }
}

class _RenderRound extends _RenderInFlight {
  _RenderRound(super.flight, super.tone);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    flight._add = this;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      flight._ready && super.hitTest(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    final way = flight._round, here = way.share;
    if (way.x == 1) return super.paint(context, offset);
    final home = flight._home?.width ?? 40;
    final center = offset + flight._center - place.topLeft;
    final wide = mix(home, size.width, here) * (1 + .3 * here * (1 - here));
    final full = ramp(here, 0, .22);
    // Its tint is mixed with the ground, so that no word shows through.
    final pale = Color.alphaBlend(Tone.tint(tone.fresh), tone.ground);
    final canvas = context.canvas
      ..drawCircle(center, wide / 2, Paint()..color = Color.lerp(pale, tone.fresh, full)!)
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(back ? -1 : 1, 1);
    _paintIcon(
      canvas,
      mix(22, 27, here) / 24,
      here,
      // Quickly, where it can be seen on neither of the two for a moment.
      Color.lerp(tone.fresh, tone.onAccent, ramp(here, .06, .12))!,
    );
    canvas.restore();
  }

  /// [Icons.playlist_add_rounded] turning into [Icons.add_rounded], [unit] being a
  /// 24th of its size: the lines go, and its small plus grows.
  void _paintIcon(Canvas canvas, double unit, double t, Color color) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = 2 * unit
      ..strokeCap = StrokeCap.round;
    Offset at(double x, double y) => Offset(x - 12, y - 12) * unit;
    for (final (i, (y, end)) in const [(7.0, 13.0), (11.0, 13.0), (15.0, 9.0)].indexed) {
      final left = 1 - ramp(t, .1 + .08 * i, .4 + .08 * i);
      if (left > 0) canvas.drawLine(at(3, y), at(mix(3, end, left), y), pen);
    }
    final grown = ramp(t, .15, .95), arm = mix(4, 6, grown) * unit;
    canvas
      ..save()
      ..translate(mix(5, 0, grown) * unit, mix(3, 0, grown) * unit)
      ..rotate(pi / 2 * grown)
      ..drawLine(Offset(-arm, 0), Offset(arm, 0), pen)
      ..drawLine(Offset(0, -arm), Offset(0, arm), pen)
      ..restore();
  }
}

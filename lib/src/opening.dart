import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'audio_import.dart';
import 'logo.dart';
import 'opening_voice.dart';
import 'theme.dart';

enum OpeningStage {
  /// The home screen is there and working, but not seen yet.
  covered,

  /// The home screen is seen, and the word is on its way to its header.
  landing,
  over,
}

/// What the opening and the home screen under it tell each other, so that one can
/// turn into the other without a cut.
class OpeningCue extends ChangeNotifier {
  OpeningStage _stage = OpeningStage.covered;
  OpeningStage get stage => _stage;

  /// Given by the home screen: its logo's key and the colours there.
  GlobalKey? mark;
  ({Color ink, Color dot}) Function()? colors;

  void _to(OpeningStage stage) {
    if (stage == _stage) return;
    _stage = stage;
    notifyListeners();
  }

  /// The opening above [context], if there is one.
  static OpeningCue? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Scope>()?.cue;
}

class _Scope extends InheritedWidget {
  const _Scope({required this.cue, required super.child});
  final OpeningCue cue;

  @override
  bool updateShouldNotify(_Scope old) => old.cue != cue;
}

/// Opens the app in one unbroken shot over [child]: the red record button that the
/// phone shows first begins to beat, a voice comes out of it, the button writes that
/// voice down as the word دەنگ, and the word becomes the logo in the header.
/// [child] is built and loading
/// from the start, and nothing here ever makes it wait.
class Opening extends StatefulWidget {
  const Opening({super.key, required this.child, this.shared = AudioImport.hasShared});
  final Widget child;

  /// Whether the app was opened to read a shared recording. Then only the last
  /// step is played.
  final Future<bool> Function() shared;

  /// From the middle of the button to its tip, in pixels: as large as the phone's
  /// launch screen draws it, in res/drawable/ic_launch.xml.
  static const seed = 15.0;

  // The story in seconds: how long the voice lasts if left alone and at most, and
  // how long it goes on after a touch; then the writing, a moment to read it, and
  // the way into the app.
  static const voice = 1.1, longest = 7.0, linger = .5;
  static const writing = 1.2, reading = .34, landing = .56;

  @override
  State<Opening> createState() => OpeningState();
}

@visibleForTesting
class OpeningState extends State<Opening> with SingleTickerProviderStateMixin {
  final _cue = OpeningCue();
  final scene = OpeningScene();
  Ticker? _ticker;
  var _last = Duration.zero;
  var _begun = false, _still = false;
  int? _finger;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    widget.shared().then((shared) => scene.hurry = shared, onError: (_) {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    scene.screen = MediaQuery.sizeOf(context);
    if (_begun) return;
    _begun = true;
    // People who asked for less movement, or who listen to the screen, get the
    // home screen at once, under a still logo that soon fades.
    _still =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    if (_still) _cue._stage = OpeningStage.over;
    scene.pose();
  }

  void _tick(Duration elapsed) {
    // A frame that comes very late slows the story down instead of skipping it.
    final seconds = min((elapsed - _last).inMicroseconds / 1e6, .05);
    _last = elapsed;
    final dotted = scene.dotted;
    if (_still) {
      scene.fade(seconds);
    } else {
      final landing = scene.landAt != null;
      if (scene.landsAt case final at? when scene.time + seconds >= at && !landing) {
        _land();
      }
      if (scene.landAt != null) {
        scene
          ..target = _mark()
          ..home = _cue.colors?.call();
      }
      scene.advance(seconds);
    }
    if (scene.dotted && !dotted) HapticFeedback.lightImpact();
    if (scene.over) setState(_end);
  }

  void _land() {
    scene.land();
    _cue._to(OpeningStage.landing);
  }

  void _end() {
    _ticker?.dispose();
    _ticker = null;
    _cue._to(OpeningStage.over);
  }

  /// Where the logo in the header is. It can move, as the language may only be
  /// known once the notes have been read.
  Rect? _mark() {
    final box = _cue.mark?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _cue.dispose();
    scene.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent event) {
    if (_finger != null) return;
    _finger = event.pointer;
    switch (scene.touch(event.localPosition)) {
      case Touched.button:
        HapticFeedback.mediumImpact();
      case Touched.bar:
        HapticFeedback.selectionClick();
      case null:
    }
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _finger) return;
    if (scene.drag(event.localPosition)) HapticFeedback.selectionClick();
  }

  void _up(PointerEvent event) {
    if (event.pointer != _finger) return;
    _finger = null;
    scene.release();
  }

  @override
  Widget build(BuildContext context) => _Scope(
    cue: _cue,
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!scene.over)
          ExcludeSemantics(
            child: AnnotatedRegion(
              // Light icons, which show on black.
              value: systemBars(Tone.graphite),
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _down,
                onPointerMove: _move,
                onPointerUp: _up,
                onPointerCancel: _up,
                child: RepaintBoundary(
                  child: CustomPaint(painter: _OpeningPainter(scene)),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

enum Touched { button, bar }

/// Everything in the opening that moves, apart from any widget: it is told the
/// time and where the finger is, and works out where the bars, the pen and the
/// word are.
class OpeningScene extends ChangeNotifier {
  final _speech = Speech();
  final _strings = Strings();

  /// The bars: where they stand, and how far each goes up and down from there.
  final x = Float64List(Wave.bars);
  final up = Float64List(Wave.bars);
  final _said = Float64List(Wave.bars);
  double _half = 0;

  Size screen = Size.zero;
  double time = 0;

  /// When the pen set off, and when the word left for the header.
  double? writeAt, landAt;

  /// Set when there is a recording to read: goes to the last step at once.
  bool hurry = false;
  bool over = false;

  /// 1 until the still logo fades, for those who get no movement.
  double ink = 1;
  bool _still = false;

  Offset? _finger;
  var _touchedAt = double.negativeInfinity, _clickedAt = double.negativeInfinity;
  int? _bar;
  double _kick = 0, _kickSpeed = 0;

  /// The record button, from its middle to its tip.
  Offset button = Offset.zero;
  double tip = Opening.seed;

  /// The word: its middle, the size of its unit, and how much of it is written.
  Offset wordAt = Offset.zero;
  double unit = 0, written = 0;
  double _wordInk = 1;

  /// How far the home screen has opened out of the dot of the word.
  double _open = 0;

  /// The logo in the header, where the word is going.
  Rect? target;

  /// The colours the word has there, as the home screen need not be black.
  ({Color ink, Color dot})? home;
  Offset _fromButton = Offset.zero;
  double _fromTip = 0, _fromWritten = 0;

  /// When to set off for the home screen, if that is known yet.
  double? get landsAt => writeAt != null
      ? writeAt! + Opening.writing + Opening.reading
      : hurry
      ? .12
      : null;

  /// Whether the button has come down as the dot of the word.
  bool get dotted => !_still && writeAt != null && _since >= Opening.writing;
  double get _since => time - writeAt!;

  Offset get _middle => screen.center(Offset.zero);
  double get _wordUnit => min(screen.width * .72, 400) / Logo.width;

  /// Where a place in the word is on the screen.
  Offset _place(Offset at) => wordAt + (at - Logo.middle) * unit;

  // -- Touch.

  Touched? touch(Offset at) {
    _finger = at;
    _touchedAt = time;
    if (writeAt != null || landAt != null) return null;
    if ((at - button).distance < 34) {
      _kickSpeed += 15;
      _strings.ripple(button.dx, 1.5);
      _bar = null;
      return Touched.button;
    }
    _bar = _nearest(at.dx);
    _strings
      ..ripple(at.dx, .8)
      ..pluck(_bar!, 0);
    _clickedAt = time;
    return Touched.bar;
  }

  /// Moves the finger, and says whether it plucked another bar just now. Quick
  /// strokes do not click for every one, as that would only buzz.
  bool drag(Offset at) {
    final before = _finger;
    _finger = at;
    _touchedAt = time;
    if (writeAt != null || landAt != null) return false;
    final bar = _nearest(at.dx);
    if (bar == _bar) return false;
    _bar = bar;
    _strings
      ..pluck(bar, (at.dx - (before ?? at).dx).clamp(-12, 12) * 16)
      ..ripple(at.dx, .3);
    if (time - _clickedAt < .08) return false;
    _clickedAt = time;
    return true;
  }

  void release() {
    _finger = null;
    _bar = null;
    _touchedAt = time;
  }

  int _nearest(double at) {
    var best = 0;
    for (var i = 1; i < Wave.bars; i++) {
      if ((x[i] - at).abs() < (x[best] - at).abs()) best = i;
    }
    return best;
  }

  // -- Time.

  void fade(double seconds) {
    _still = true;
    time += seconds;
    ink = 1 - Ease.smooth((time - .45) / .22);
    over = ink <= 0;
    wordAt = _middle;
    unit = _wordUnit;
    notifyListeners();
  }

  void advance(double seconds) {
    time += seconds;
    final free = _finger == null && time >= _touchedAt + Opening.linger;
    if (writeAt == null &&
        landAt == null &&
        (time >= Opening.voice && free || time >= Opening.longest)) {
      writeAt = time;
    }
    for (var left = seconds; left > 1e-6; left -= 1 / 240) {
      final step = min(left, 1 / 240);
      _kickSpeed += (-170 * _kick - 10 * _kickSpeed) * step;
      _kick += _kickSpeed * step;
    }
    _strings.advance(
      seconds,
      x: x,
      up: _said,
      middle: _middle.dy,
      finger: writeAt == null ? _finger : null,
    );
    if (landAt != null && time >= landAt! + Opening.landing) over = true;
    pose();
    notifyListeners();
  }

  /// Leaves for the home screen from wherever everything is now.
  void land() {
    landAt = time;
    _fromButton = button;
    _fromTip = tip;
    _fromWritten = written;
  }

  // -- Places.

  /// Works out where everything is at this [time].
  void pose() {
    wordAt = _middle;
    unit = _wordUnit;
    final beat = _speech.loudness(time);
    button = _middle;
    tip = Opening.seed * (1 + .4 * beat + _kick.clamp(-.4, 1.2) * .5);
    if (writeAt != null) _write();
    _speak();
    if (landAt != null) _leave();
  }

  void _speak() {
    final width = screen.width, scale = min(1.4, width / 400);
    final pitch = width / (Wave.bars + 2.5);
    _half = pitch * .2;
    for (var i = 0; i < Wave.bars; i++) {
      final away = Wave.away(i), place = i - Wave.bars ~/ 2;
      // The bars come out of the button, those next to it first.
      final open = Ease.out((time - .1 - .16 * away) / .38);
      x[i] = _middle.dx + place * pitch * open + _strings.lean[i] * open;
      _said[i] = 62 * scale * (1 - .72 * away * away) * _speech.height(i, time);
      final tall = min(screen.height * .4, max(_half, _said[i] + _strings.lift[i]));
      // No bar where the button is, and none that the pen has been past.
      up[i] = place.abs() <= 1 ? 0 : tall * open * _unread(x[i]);
    }
  }

  /// How far to the left the pen has been, and how much is still to be seen of a
  /// bar at [at] on the screen. It sinks as the pen comes near.
  double _pen = double.infinity;
  double _unread(double at) {
    if (writeAt == null) {
      return landAt == null ? 1 : 1 - Ease.smooth((time - landAt!) / .16);
    }
    // What stands further out than the word goes first or last.
    final calm = 1 - .45 * Ease.smooth(_since / .3);
    final done = 1 - Ease.smooth((_since - Opening.writing * .62) / .22);
    return calm * done * Ease.smooth((_pen - at - 6) / 46);
  }

  static const _hop = 150.0, _setOff = .15, _drop = .2;
  static final _far = Logo.strokes.fold(
    _hop * (Logo.strokes.length - 1),
    (sum, stroke) => sum + stroke.length,
  );

  /// The button as a pen: it flies to the start of the word, writes it stroke by
  /// stroke, and then drops into its place as the dot.
  void _write() {
    const first = Opening.writing * _setOff, last = Opening.writing * (1 - _drop);
    final small = Logo.dotTip * unit;
    final start = _place(Logo.strokes.first.points.first);
    final off = Ease.smooth(_since / first);
    tip = _lerp(tip, small, off);
    if (_since < first) {
      button = Offset.lerp(_middle, start, off)! + Offset(0, -46 * sin(pi * off));
      _pen = double.infinity;
      written = 0;
      return;
    }
    // A hand starts and stops gently, but does not wait between.
    final share = ((_since - first) / (last - first)).clamp(0.0, 1.0);
    written = _far * (share + Ease.smooth(share)) / 2;
    var left = written, at = Logo.strokes.last.points.last;
    for (var i = 0; i < Logo.strokes.length; i++) {
      final stroke = Logo.strokes[i];
      if (left <= stroke.length) {
        at = stroke.at(left);
        break;
      }
      left -= stroke.length;
      if (i + 1 == Logo.strokes.length) break;
      if (left < _hop) {
        final next = Logo.strokes[i + 1].points.first, over = left / _hop;
        at =
            Offset.lerp(stroke.points.last, next, over)! +
            Offset(0, -50 * sin(pi * over));
        break;
      }
      left -= _hop;
    }
    button = _place(at);
    _pen = min(_pen, button.dx);
    if (_since > last) {
      final fall = Ease.smooth((_since - last) / (Opening.writing - last));
      button =
          Offset.lerp(button, _place(Logo.dot), fall)! +
          Offset(0, -70 * sin(pi * fall) * (1 - .3 * fall));
    }
    // It lands with a small bounce.
    final after = _since - Opening.writing;
    if (after > 0) tip = small * (1 + .5 * exp(-11 * after) * cos(26 * after));
  }

  void _leave() {
    final past = (time - landAt!) / Opening.landing, fly = Ease.swift(past);
    final to =
        target ??
        Rect.fromCenter(center: Offset(screen.width / 2, -40), width: 78, height: 40);
    wordAt = Offset.lerp(_middle, to.center, fly)!;
    unit = _lerp(_wordUnit, to.height / Logo.height, fly);
    // The day comes out of the dot, and the ink turns where it has been.
    _open = Ease.smooth((past - .1) / .8) * _farthest(_place(Logo.dot));
    // Without the writing, the word comes up on the way.
    final whole = _fromWritten >= _far;
    written = _far;
    _wordInk = whole ? 1 : Ease.smooth(past / .5);
    final dot = _place(Logo.dot), small = Logo.dotTip * unit;
    button = whole ? dot : Offset.lerp(_fromButton, dot, Ease.smooth(past / .8))!;
    tip = _lerp(_fromTip, small, Ease.smooth(past / .4));
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  /// From [at] to the corner of the screen that is furthest away.
  double _farthest(Offset at) => Offset(
    max(at.dx, screen.width - at.dx),
    max(at.dy, screen.height - at.dy),
  ).distance;

  // -- Drawing.

  final _paint = Paint();

  void paint(Canvas canvas, Size size) {
    if (_open <= 0) {
      canvas.drawColor(Logo.night, BlendMode.srcOver);
    } else {
      final day = Path()..addOval(Rect.fromCircle(center: button, radius: _open));
      canvas
        ..save()
        ..clipPath(day);
      _paintWord(canvas, home?.ink ?? Logo.white);
      canvas
        ..restore()
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(Offset.zero & size)
            ..addPath(day, Offset.zero),
        )
        ..drawColor(Logo.night, BlendMode.srcOver);
    }
    if (_still) {
      canvas
        ..save()
        ..translate(wordAt.dx, wordAt.dy);
      Logo.paint(canvas, unit, ink: Logo.white, dotColor: Logo.red);
      return canvas.restore();
    }
    _paint.color = Logo.white;
    for (var i = 0; i < Wave.bars; i++) {
      if (up[i] < .4) continue;
      final half = min(_half, up[i]);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x[i], _middle.dy),
            width: 2 * half,
            height: 2 * up[i],
          ),
          Radius.circular(half),
        ),
        _paint,
      );
    }
    if (written > 0) _paintWord(canvas, Logo.white);
    if (_open > 0) canvas.restore();
    Logo.paintDot(canvas, button, tip, home?.dot ?? Logo.red);
  }

  void _paintWord(Canvas canvas, Color ink) {
    canvas.save();
    if (_wordInk < 1) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, _wordInk));
    }
    canvas
      ..translate(wordAt.dx, wordAt.dy)
      ..scale(unit)
      ..translate(-Logo.middle.dx, -Logo.middle.dy);
    var left = written;
    for (final stroke in Logo.strokes) {
      if (left <= 0) break;
      PenStroke.draw(
        canvas,
        left >= stroke.length ? stroke.whole : stroke.upTo(left),
        ink,
      );
      left -= stroke.length + _hop;
    }
    if (_wordInk < 1) canvas.restore();
    canvas.restore();
  }
}

class _OpeningPainter extends CustomPainter {
  _OpeningPainter(this.scene) : super(repaint: scene);
  final OpeningScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    if (scene.ink >= 1) return scene.paint(canvas, size);
    // Only for the short fade of those who asked for no movement.
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = Color.fromRGBO(0, 0, 0, scene.ink.clamp(0, 1)),
    );
    scene.paint(canvas, size);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OpeningPainter old) => true;
}

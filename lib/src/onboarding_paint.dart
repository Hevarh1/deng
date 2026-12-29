import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'home_paint.dart';
import 'logo.dart';
import 'message.dart';
import 'onboarding_places.dart';
import 'onboarding_scene.dart';
import 'springs.dart';
import 'tape.dart';
import 'theme.dart';
import 'voice_print.dart';

/// The voices that are drawn in the messages: one for each dialect, that of the
/// voice message, and the strip that shows how far the shot is.
final _voices = [
  for (final name in const ['a', 'b', 'c', 'd']) VoicePrint.from(name),
];

/// One bar of a voice: its middle, how far it goes up and down from there, and its look.
typedef VoiceBar = ({double x, double y, double half, double thick, Color color});

/// What both layers of the introduction are drawn with.
abstract class _ShotPainter extends CustomPainter {
  _ShotPainter(this.scene) : super(repaint: scene.motion);
  final OnboardingScene scene;

  IntroPlaces get p => scene.p;
  Tone get tone => p.tone;
  int get side => scene.side;
  double get x => scene.x;
  double at(int piece, double a, double b) => scene.at(piece, a, b);
  double clock(int piece) => scene.clock(piece);

  late Canvas canvas;
  final _line = Paint()..strokeCap = StrokeCap.round;

  /// How much there is of the bars that are being drawn.
  double strength = 1;

  void bar(double x, double y, double half, double thick, Color color, [double a = 1]) {
    a *= strength;
    if (half <= .05 || a <= .01 || x < -5 || x > p.screen.width + 5) return;
    _line
      ..color = color.withValues(alpha: color.a * a)
      ..strokeWidth = thick;
    canvas.drawLine(Offset(x, y - half), Offset(x, y + half), _line);
  }

  void diamond(Offset at, double tip, Color color, [double alpha = 1]) {
    if (alpha <= 0) return;
    Logo.paintDot(canvas, at, tip, color.withValues(alpha: color.a * alpha));
  }

  void text(
    TextPainter text,
    Offset middle, {
    double scale = 1,
    double squash = 1,
    double alpha = 1,
  }) {
    if (alpha <= .01 || scale <= 0) return;
    final from = Offset(-text.width / 2, -text.height / 2);
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..scale(scale, scale * squash);
    if (alpha < 1) {
      canvas.saveLayer(
        (from & text.size).inflate(4),
        Paint()..color = Color.fromRGBO(0, 0, 0, alpha),
      );
    }
    text.paint(canvas, from);
    if (alpha < 1) canvas.restore();
    canvas.restore();
  }

  /// A word that comes up out of its line, and leaves over the top of it. It is pale
  /// at first, like a word that was just heard.
  void rising(TextPainter word, Offset middle, double em, double here, double gone) {
    if (here <= 0 || gone >= 1) return;
    final box = Rect.fromCenter(center: middle, width: word.width, height: word.height);
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          box.left - .3 * em,
          box.top - .16 * em,
          box.right + .3 * em,
          box.bottom + .12 * em,
        ),
      );
    text(
      word,
      middle.translate(0, ((1 - here) * 1.55 - gone * 1.6) * em),
      alpha: mix(.4, 1, ramp(here, .7, 1)),
    );
    canvas.restore();
  }

  void message(Rect place, bool rtl, {double open = 1, double? round}) {
    final corners = round == null
        ? Message.corners(
            open,
          ).resolve(rtl ? TextDirection.rtl : TextDirection.ltr).toRRect(place)
        : RRect.fromRectAndRadius(place, Radius.circular(round));
    canvas.drawRRect(corners, Paint()..color = tone.card);
  }

  void icon(IconData icon, Offset middle, double size, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size,
          height: 1,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, middle - painter.size.center(Offset.zero))
      ..dispose();
  }

  /// The bar of the tape that holds [level].
  double tapeHalf(double level) =>
      max(.02, .03 + .97 * pow(level, 1.5)) * p.tape.height / 2;

  /// When word [n] of [count] flies off, and when it is certain: once the next is
  /// there. The last one stays pale.
  static ({double flies, double? sure}) times(
    List<double> ends,
    int n,
    ({double from, double to}) within,
  ) {
    double when(int n) => mix(within.from, within.to, ends[n]);
    return (flies: when(n), sure: n + 1 < ends.length ? when(n + 1) + .28 : null);
  }

  late final List<double> saidEnds = [
    for (final (_, end) in p.voice.bursts) end / p.voice.levels.length,
  ];
  late final List<double> sentEnds = () {
    final letters = [for (final word in p.sent.all) word.ink.plainText.length + 1];
    final all = letters.reduce((a, b) => a + b);
    var sum = 0;
    return [for (final count in letters) (sum += count) / all];
  }();

  /// The bars of the voice message, on their way from there onto the picture.
  List<VoiceBar> stripBars() {
    final strip = p.strip, wave = p.photoWave, read = scene.read, to = at(3, .3, 1.05);
    final bars = <VoiceBar>[];
    for (var b = 0; b < p.slots; b++) {
      final place = (b + .5) / p.slots, passed = p.rtl ? 1 - place : place;
      final going = read > 0 && read < 1;
      final near = going ? exp(-pow((read - passed) / .05, 2)) : 0.0;
      final go = ramp(to * 1.35 - .7 * (place - .5).abs(), 0, 1);
      final half = mix(
        stripHalf(_voices[2], b, strip.height) * (1 + .4 * near),
        stripHalf(_voices[2], b, wave.height) * (1 + 1.6 * scene.swell(place)),
        go,
      );
      final lit = ramp(read, passed - .01, passed + .02);
      bars.add((
        x: mix(
          strip.left + place * strip.width,
          p.photo.center.dx + (b + .5 - p.slots / 2) * wave.pitch,
          go,
        ),
        y: mix(strip.center.dy, wave.y, go),
        half: half * (1 - .55 * sin(pi * go)),
        thick: mix(Bars.large.thick, 2.2, go),
        color: VoiceStrip.shade(tone.accent, tone.card, lit),
      ));
    }
    return bars;
  }

  /// Where on its way out of the voice a word is, from 0 to 1.
  double saidFlies(int n) =>
      ((clock(1) - times(saidEnds, n, OnboardingScene.speech).flies) / .62).clamp(0, 1);
  double sentFlies(int n) =>
      ((clock(2) - times(sentEnds, n, OnboardingScene.reading).flies) / .6).clamp(0, 1);

  /// How high the text is so far: it grows by a line when that gets its first word.
  double grown(Words words, double Function(int n) flies) {
    var height = words.line;
    for (var row = 1; row < words.rows; row++) {
      final first = words.all.indexWhere((word) => word.row == row);
      height += words.line * ramp(flies(first), 0, .5);
    }
    return height;
  }

  @override
  void paint(Canvas canvas, Size size) {
    this.canvas = canvas;
    draw();
  }

  void draw();

  @override
  bool shouldRepaint(_ShotPainter old) => old.scene != scene || old.p != p;
}

/// The ground, the titles, and the messages with their words.
class BackPainter extends _ShotPainter {
  BackPainter(super.scene);

  @override
  void draw() {
    final listening = at(1, .2, .8) * (1 - at(2, .1, .7));
    // Warmer while it listens, as on the home screen.
    final ground = Color.lerp(tone.ground, tone.accent, .07 * listening)!;
    canvas.drawRect(Offset.zero & p.screen, Paint()..color = ground);
    for (var i = 0; i < 2; i++) {
      _titles(i);
    }
    // On its way onto the picture the voice passes below the message, and so leaves its
    // words alone. The picture then opens over it.
    final over = x > 3;
    if (over) _passing();
    final card = scene.card;
    if (card > 0) {
      if (card < 1) {
        canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, card));
      }
      for (var i = 0; i < 2; i++) {
        _bubble(i);
      }
      _said();
      _sent();
      _wait();
      if (card < 1) canvas.restore();
    }
    _seats();
    if (!over) _voiceMessage();
  }

  void _passing() {
    _voiceMessage();
    if (x >= 4) return;
    strength = scene.voice;
    for (final each in stripBars()) {
      bar(each.x, each.y, each.half, each.thick, each.color);
    }
    strength = 1;
  }

  /// When the title of each step comes in, in seconds of the part before it.
  static const _comes = [(.6, 1.3), (.4, 1.3), (.4, 1.3), (.45, 1.4), (.95, 1.7)];

  void _titles(int dialect) {
    final mine = dialect == 0 ? 1 - ramp(scene.d, 0, .55) : ramp(scene.d, .45, 1);
    if (mine <= 0) return;
    for (final (k, heading) in scene.places[dialect].headings.indexed) {
      final out = clock(k + 1);
      if (x <= k || out >= .6) continue;
      final (a, b) = _comes[k];
      final span = b - a;
      void each(Words words, double top, double late) {
        final count = words.all.length;
        for (final (n, word) in words.all.indexed) {
          final from = a + late + span * .45 * n / count;
          final here = min(ramp(clock(k), from, from + span * .55), mine);
          final gone = ramp(out, .16 * n / count, .16 * n / count + .24);
          rising(
            word.ink,
            word.at.translate(IntroPlaces.edge, top),
            words.em,
            here,
            gone,
          );
        }
      }

      each(heading.big, heading.top, 0);
      each(heading.small, heading.top + heading.big.height + 5, .22);
    }
  }

  /// One of the two messages of the first step. The chosen one stays, until it has
  /// become a picture.
  void _bubble(int i) {
    final chosen = i == side, right = i == 0, home = p.bubbles[i];
    if (chosen && (x >= 4 || clock(3) > 1.55)) return;
    final here = at(0, right ? .45 : .62, right ? .95 : 1.12);
    final open = here * (chosen ? 1 : 1 - at(1, 0, .42));
    if (open <= .005) return;
    var place = home;
    double? round;
    if (chosen && x > 1) {
      place = mixRect(home, p.live(grown(p.said, saidFlies)), at(1, .1, .68));
      if (x > 2) {
        place = mixRect(place, p.read(grown(p.sent, sentFlies)), at(2, .06, .58));
      }
      if (x > 3) {
        final go = at(3, .2, .9);
        place = mixRect(place, p.photo, go);
        if (go > .5) round = mix(28, 22, go);
      }
    }
    // It grows out of the corner where its line begins, and gives under a finger.
    final corner = right ? place.topRight : place.topLeft;
    canvas
      ..save()
      ..translate(corner.dx, corner.dy)
      ..scale(open)
      ..translate(-corner.dx, -corner.dy);
    final press = 1 - .05 * scene.presses[i].x, middle = place.center;
    canvas
      ..translate(middle.dx, middle.dy)
      ..scale(press)
      ..translate(-middle.dx, -middle.dy);
    message(place, right, round: round);
    if (!chosen || clock(1) < .5) {
      final name = p.names[i];
      rising(
        name,
        Offset(
          right ? place.right - 22 - name.width / 2 : place.left + 22 + name.width / 2,
          place.top + p.nameAt(i),
        ),
        name.height / 1.5,
        1,
        chosen ? at(1, 0, .3) : 0,
      );
    }
    if (!p.slim && (!chosen || x <= 1)) _voiceOf(i, chosen);
    canvas.restore();
  }

  static ({double left, int count, double y}) stripIn(IntroPlaces p, int i) {
    final home = p.bubbles[i], count = (home.width - 44) ~/ IntroPlaces.pitch;
    return (
      left: home.left + (home.width - count * IntroPlaces.pitch) / 2,
      count: count,
      y: home.bottom - (p.tight ? 32 : 38),
    );
  }

  void _voiceOf(int i, bool chosen) {
    final lit = i == 0 ? 1 - scene.d : scene.d;
    final (:left, :count, :y) = stripIn(p, i);
    final color = VoiceStrip.shade(tone.accent, tone.card, lit), wide = at(0, .9, 1.4);
    for (var b = 0; b < count; b++) {
      final place = b / count;
      final half =
          stripHalf(_voices[i], b, 34) *
          ramp(wide * 1.6 - place * .6, 0, 1) *
          (.72 + .28 * lit) *
          (1 + (chosen ? scene.swell(place) : 0));
      bar(left + (b + .5) * IntroPlaces.pitch, y, half, Bars.large.thick, color);
    }
  }

  /// Where the diamond is not, there is room for it.
  void _seats() {
    if (x <= 0 || x >= 1.3) return;
    final alpha = .55 * at(0, 1.1, 1.45) * (1 - at(1, 0, .2));
    if (alpha <= 0) return;
    for (final seat in p.seats) {
      canvas.drawPath(
        diamondAt(seat, 10),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = tone.faded.withValues(alpha: alpha),
      );
    }
  }

  /// A message that somebody sent, with only a voice in it.
  void _voiceMessage() {
    final open = at(2, .36, .88) * (1 - at(3, .12, .6)), note = p.note;
    if (open <= .005 || !p.hasNote) return;
    // Out of the corner at the side of whoever sent it.
    final corner = p.rtl ? note.topLeft : note.topRight;
    final seconds = (scene.read * 6.99).floor(), clock = p.clocks[seconds];
    final low = note.bottom - (p.tight ? 17 : 20);
    canvas
      ..save()
      ..translate(corner.dx, corner.dy)
      ..scale(open)
      ..translate(-corner.dx, -corner.dy);
    message(note, !p.rtl);
    canvas.drawCircle(p.play, 20, Paint()..color = Tone.tint(tone.resume));
    icon(Icons.play_arrow_rounded, p.play, 24, tone.resume);
    double along(double width, bool start) =>
        start == p.rtl ? p.strip.right - width / 2 : p.strip.left + width / 2;
    text(p.file, Offset(along(p.file.width, true), low));
    text(clock, Offset(along(clock.width, false), low));
    canvas.restore();
  }

  void _said() {
    if (x <= 1 || clock(2) >= .6) return;
    final from = p.live(0).topLeft + const Offset(Message.bigSide, Message.bigTop);
    for (final (n, word) in p.said.all.indexed) {
      final come = ramp(saidFlies(n), .5, 1) * (1 - ramp(clock(2) - n * .01, 0, .2));
      final sure = _ShotPainter.times(saidEnds, n, OnboardingScene.speech).sure;
      final certain = sure == null ? 0.0 : ramp(clock(1), sure, sure + .35);
      text(
        word.ink,
        from + word.at,
        squash: mix(.35, 1, come),
        alpha: come * mix(.5, 1, certain),
      );
    }
  }

  void _sent() {
    if (x <= 2 || x >= 4 || clock(3) >= 1.55) return;
    for (final (n, word) in p.sent.all.indexed) {
      final come = ramp(sentFlies(n), .5, 1);
      final sure = _ShotPainter.times(sentEnds, n, OnboardingScene.reading).sure;
      final certain = max(
        sure == null ? 0.0 : ramp(clock(2), sure, sure + .35),
        at(3, 0, .3),
      );
      final (:middle, :scale) = sentAt(scene, n);
      text(
        word.ink,
        middle,
        scale: scale,
        squash: mix(.35, 1, come),
        alpha: come * mix(.5, 1, certain),
      );
    }
  }

  /// Three small diamonds while there are no words yet, as in the app.
  void _wait() {
    final second = x >= 2, flies = second ? sentFlies(0) : saidFlies(0);
    final wait = (second ? at(2, .7, .95) : at(1, .55, .8)) * (1 - ramp(flies, .15, .6));
    if (wait <= 0) return;
    final place = second ? p.read(0) : p.live(0), words = second ? p.sent : p.said;
    final time = clock(second ? 2 : 1), way = p.rtl ? -1 : 1;
    final start = p.rtl ? place.right - 52 : place.left + 52;
    for (var i = 0; i < 3; i++) {
      final beat = .5 + .5 * sin(time * 6 - i * .9);
      diamond(
        Offset(start + (i - 1) * 20 * way, place.top + Message.bigTop + words.line / 2),
        (5 + 1.5 * beat) * wait,
        tone.accent,
        .45 + .55 * beat,
      );
    }
  }
}

Path diamondAt(Offset at, double tip) => Path()
  ..addPolygon([
    at.translate(0, -tip),
    at.translate(tip, 0),
    at.translate(0, tip),
    at.translate(-tip, 0),
  ], true);

/// Where word [n] of the voice message is on its way into the picture.
({Offset middle, double scale}) sentAt(OnboardingScene scene, int n) {
  final p = scene.p, word = p.sent.all[n];
  final go = scene.at(3, .18 + word.row * .03, .8 + word.row * .03);
  final from = p.read(0).topLeft + const Offset(Message.bigSide, Message.bigTop);
  return (
    middle: Offset.lerp(from + word.at, p.photoWords[n], go)!,
    scale: mix(1, p.photoScale, go),
  );
}

/// The picture, every bar of the voice, the button that goes on, and the diamond that
/// leads through all of it.
class FrontPainter extends _ShotPainter {
  FrontPainter(super.scene, this.images);

  /// The pictures that have been read so far, by their place in the scene.
  final Map<int, ui.Image> images;

  @override
  void draw() {
    strength = scene.voice;
    if (strength > 0) {
      _intoTape();
      _tape();
      _saidBars();
      _sentBars();
      _voice();
    }
    strength = 1;
    _foot();
    _picture();
    _lead();
  }

  // -- The picture.

  void _picture() {
    final tip = scene.opened, box = p.photo;
    // Later it is wholly behind the diamond that it has become.
    if (tip <= 0 || clock(4) > .92) return;
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(box, const Radius.circular(22)));
    if (tip < p.full) canvas.clipPath(diamondAt(p.eye, tip));
    // Never waited for: until a picture has been read there is only its sky.
    canvas.drawRect(box, Paint()..color = Tone.sand.fresh);
    for (final i in scene.layers) {
      final image = images[i], open = scene.pictures[i].open.share;
      if (image == null || open == 0) continue;
      canvas.save();
      if (open < 1) canvas.clipPath(diamondAt(p.eye, open * p.full));
      final size = Size(image.width.toDouble(), image.height.toDouble());
      final shown = applyBoxFit(BoxFit.cover, size, box.size).source;
      canvas
        ..drawImageRect(
          image,
          Alignment.center.inscribe(shown, Offset.zero & size),
          box,
          Paint()..filterQuality = FilterQuality.medium,
        )
        ..restore();
    }
    // It opens out of the diamond, whose red leaves it below the words.
    if (x < 4 && tip > scene.spotTip.x) {
      final red = LogoWord.dotOn(tone.ground, tone.ink);
      diamond(p.eye, tip, red, 1 - ramp(tip, 14, p.full * .5));
    }
    for (final (n, word) in p.sent.all.indexed) {
      final (:middle, :scale) = sentAt(scene, n);
      text(word.other!, middle, scale: scale);
    }
    // The voice is white as far as the picture is open behind it.
    for (final each in x > 4 ? _spreading() : stripBars()) {
      bar(each.x, each.y, each.half, each.thick, Colors.white);
    }
    if (scene.caret.on && x == 4) _caret();
    canvas.restore();
  }

  /// A cursor behind the last word.
  void _caret() {
    final time = scene.caret.time;
    if (!scene.motion.still && time % .9 > .55 && time < 2.2) return;
    final last = p.sent.all.last, half = last.wide * p.photoScale / 2 + 5;
    final at = p.photoWords.last.translate(p.rtl ? -half : half, 0);
    bar(at.dx, at.dy, p.sent.em * p.photoScale * .6, 2.5, Colors.white);
  }

  // -- The voice.

  /// The voice of the chosen message goes down onto the tape.
  void _intoTape() {
    if (x <= 1) return;
    final leave = at(1, .12, .75);
    if (leave >= 1) return;
    final (:left, :count, :y) = BackPainter.stripIn(p, side);
    const all = 60;
    final color = Color.lerp(tone.accent, tone.ink, leave)!;
    if (p.slim) strength *= ramp(leave, 0, .4);
    for (var b = 0; b < all; b++) {
      final slot = b * count ~/ all;
      bar(
        mix(left + (slot + .5) * IntroPlaces.pitch, p.head - (all - b - .5) * 6, leave),
        mix(y, p.tape.center.dy, leave),
        mix(stripHalf(_voices[side], slot, 34), 6, leave),
        mix(Bars.large.thick, VoiceArt.thick, leave),
        color,
      );
    }
    strength = scene.voice;
  }

  double get _reached => scene.spoken * p.voice.levels.length;

  void _tape() {
    if (x <= 1 || x >= 3) return;
    const pitch = VoiceArt.pitch;
    final tape = p.tape, y = tape.center.dy, to = at(2, .16, .9), head = p.head;
    final ahead = at(1, .6, .95) * (1 - at(2, .1, .5));
    for (var px = head + 8; px < p.screen.width; px += 8) {
      if (ahead <= 0) break;
      canvas.drawCircle(
        Offset(px, y),
        1,
        Paint()..color = tone.ink.withValues(alpha: .35 * ahead * strength),
      );
    }
    final reached = _reached, seen = head / pitch;
    final levels = p.voice.levels, first = (reached - seen).floor() - 1;
    if (to < 1) {
      for (var b = max(-60, first); b < levels.length; b++) {
        final past = reached - b;
        if (past <= 0) break;
        if (b < 0 && at(1, .12, .75) < 1) continue;
        final slot = (((b - first) / seen).clamp(0.0, .999) * p.slots).floor();
        // Each bar grows out of the playhead.
        final half = b < 0 ? 6.0 : tapeHalf(levels[b]) * ramp(past, 0, 2);
        bar(
          mix(head - (past - .5) * pitch, p.strip.left + (slot + .5) * pitch, to),
          mix(y, p.strip.center.dy, to),
          mix(half, stripHalf(_voices[2], slot, p.strip.height), to),
          mix(VoiceArt.thick, Bars.large.thick, to),
          Color.lerp(tone.ink, VoiceStrip.shade(tone.accent, tone.card, 0), to)!,
        );
      }
    }
    final line = at(1, .55, .95) * (1 - at(2, 0, .22));
    if (line > 0) {
      final half = tape.height * line / 2;
      bar(head, tape.top + half, half, 3, tone.accent, min(1, line * 4));
    }
  }

  /// The words fly out of the tape, and later turn back into a voice.
  void _saidBars() {
    final back = clock(2);
    if (x <= 1 || back >= .95 || !p.hasTape) return;
    final from = p.live(0).topLeft + const Offset(Message.bigSide, Message.bigTop);
    final y = p.tape.center.dy, reached = _reached;
    for (final (n, word) in p.said.all.indexed) {
      final fly = saidFlies(n), at = from + word.at;
      if (fly <= 0 || fly >= 1 && back <= 0) continue;
      final (first, last) = p.voice.bursts[n];
      final count = (word.wide / 8).round().clamp(3, 12);
      for (var k = 0; k < count; k++) {
        final own = p.said.em * (.2 + .22 * sin(k * 1.9 + n).abs());
        final tx = at.dx + (k + .5 - count / 2) * word.wide / count;
        if (back <= 0) {
          final go = ramp(fly, k / count * .22, .55 + k / count * .18);
          final b = mix(first.toDouble(), last - 1.0, k / max(1, count - 1));
          final sx = min(p.head, p.head - (reached - b - .5) * VoiceArt.pitch);
          final lift = sin(pi * go) * 14 * (k.isOdd ? 1 : -1);
          bar(
            mix(sx, tx, go) + lift,
            mix(y, at.dy, go),
            mix(tapeHalf(p.voice.levels[b.round()]) * .8, own, go) *
                (1 - ramp(fly, .62, 1)),
            3,
            Color.lerp(tone.accent, tone.ink, ramp(go, .5, 1))!,
            ramp(fly, .04, .16),
          );
        } else {
          final go = ramp(back, .14 + n * .012, .9), slot = (n * 5 + k * 3) % p.slots;
          bar(
            mix(tx, p.strip.left + (slot + .5) * IntroPlaces.pitch, go),
            mix(at.dy, p.strip.center.dy, go),
            mix(
              own * ramp(back - n * .01, 0, .2),
              stripHalf(_voices[2], slot, p.strip.height),
              go,
            ),
            Bars.large.thick,
            Color.lerp(tone.ink, VoiceStrip.shade(tone.accent, tone.card, 0), go)!,
            ramp(back, 0, .1) * (1 - ramp(go, .6, 1)),
          );
        }
      }
    }
  }

  /// The words of the voice message, out of the part of it that was just read.
  void _sentBars() {
    if (x <= 2 || x >= 3 || !p.hasRead) return;
    final from = p.read(0).topLeft + const Offset(Message.bigSide, Message.bigTop);
    final strip = p.strip, way = p.rtl ? -1 : 1;
    for (final (n, word) in p.sent.all.indexed) {
      final fly = sentFlies(n), at = from + word.at;
      if (fly <= 0 || fly >= 1) continue;
      final start = n == 0 ? 0.0 : sentEnds[n - 1];
      final count = (word.wide / 9).round().clamp(3, 10);
      for (var k = 0; k < count; k++) {
        final place = mix(start, sentEnds[n], (k + .5) / count);
        final slot = min(p.slots - 1, (place * p.slots).floor());
        final go = ramp(fly, k / count * .2, .6 + k / count * .15);
        bar(
          mix(
            p.rtl ? strip.right - strip.width * place : strip.left + strip.width * place,
            at.dx + way * (k + .5 - count / 2) * word.wide / count,
            go,
          ),
          mix(strip.center.dy, at.dy, go),
          mix(
                stripHalf(_voices[2], slot, strip.height),
                p.sent.em * (.2 + .2 * sin(k * 1.9 + n).abs()),
                go,
              ) *
              (1 - ramp(fly, .62, 1)),
          Bars.large.thick,
          tone.accent,
          ramp(fly, 0, .12),
        );
      }
    }
  }

  /// The bars after the tape: in the voice message, on the picture, and across the
  /// home screen.
  void _voice() {
    if (x >= 5) {
      final sink = scene.empty ? 1.0 : 1 - at(5, 0, .7);
      for (final each in _homeWave()) {
        bar(each.x, each.y, each.half * sink, WelcomePainter.thick, tone.ink);
      }
      return;
    }
    // Between the two messages and the picture it passes behind them.
    if (x <= 2 || at(2, .16, .9) < 1 || x > 3 && x <= 4) return;
    for (final each in x > 4 ? _spreading() : stripBars()) {
      bar(each.x, each.y, each.half, each.thick, each.color);
    }
  }

  /// From the picture across the whole screen.
  List<VoiceBar> _spreading() {
    final bars = stripBars();
    final spread = at(4, .25, 1.15), home = _homeWave();
    return [
      for (final (n, each) in home.indexed)
        () {
          final from = bars[n * bars.length ~/ home.length];
          final far = ramp(spread * 1.3 - .3 * each.away, 0, 1);
          return (
            x: mix(from.x, each.x, far),
            y: mix(from.y, each.y, far),
            half: mix(from.half, each.half, far),
            thick: mix(from.thick, WelcomePainter.thick, far),
            color: tone.ink,
          );
        }(),
    ];
  }

  /// Where the wave across the screen is, in the last step and on the home screen.
  double get _waveY => mix(p.wave, p.waveHome, at(5, .1, .8));

  List<({double x, double y, double half, double away})> _homeWave() {
    final side = p.waveSide, scale = mix(p.waveScale, 1, at(5, .1, .8));
    // The voice runs to the edges of the phone, and comes back: it does not leave it.
    final run = ((clock(4) - 1.15) / 1.3).clamp(0.0, 1.0);
    final front = 1 - (2 * run - 1).abs();
    return [
      for (var i = -side; i <= side; i++)
        if (i.abs() >= 2)
          () {
            final away = i.abs() / side;
            final near = run > 0 && run < 1
                ? exp(-pow((front * 1.05 - away) / .16, 2)) * (1 - run * .5)
                : 0.0;
            final swell = 1 + .3 * scene.breath.share * sin(scene.time * 1.7 - i * .33);
            final own = WelcomePainter.half(i, side, p.waveHeight, swell);
            return (
              x: p.screen.width / 2 + i * WelcomePainter.pitch,
              y: _waveY,
              half: (own + 26 * near) * scale,
              away: away,
            );
          }(),
    ];
  }

  // -- The foot of the page.

  void _foot() {
    final come = at(0, .85, 1.4), taken = at(4, 1, 1.55);
    final split = at(5, .08, .7);
    if (split > 0) {
      final pill = nextRect(scene);
      for (final i in [0, 1]) {
        // The button parts into the two tools of the home screen.
        final place = mixRect(pill, p.rounds[i], split), late = i * .08;
        final color = i == 0 ? tone.resume : tone.fresh;
        final soft = Color.alphaBlend(Tone.tint(color), tone.ground);
        final gone = at(5, .55 + late, 1 + late);
        canvas.drawRRect(
          RRect.fromRectAndRadius(place, Radius.circular(place.height / 2)),
          Paint()
            ..color = Color.lerp(
              tone.ink,
              soft,
              ramp(split, .45, 1),
            )!.withValues(alpha: 1 - gone),
        );
      }
    }
    if (taken >= 1 || come <= 0) return;
    // How far the shot has been wound. At the end the record button takes it in.
    final (:rect, :count) = winder(scene);
    final turned = scene.turn.x;
    final cross = ramp((2 * scene.d - 1).abs(), .4, .95);
    for (var b = 0; b < count; b++) {
      final place = (b + .5) / count, off = place * count * 3.6;
      final go = ramp(taken * 1.5 - place * .5, 0, 1);
      final from = mix(
        p.screen.width - IntroPlaces.edge - off,
        IntroPlaces.edge + off,
        turned,
      );
      final played = ramp(x / 5, place - .012, place + .012);
      bar(
        mix(from, p.button.dx, go),
        rect.center.dy,
        stripHalf(_voices[3], b, 22) *
            cross *
            ramp(come * 1.6 - place * .6, 0, 1) *
            (1 - ramp(go, .8, 1)),
        1.8,
        Color.lerp(Color.lerp(tone.ground, tone.ink, .28), tone.accent, played)!,
      );
    }
  }

  // -- The diamond.

  void _lead() {
    final at_ = Offset(scene.spotX.x, scene.spotY.x), open = scene.opened;
    final red = LogoWord.dotOn(tone.ground, tone.ink);
    if (x <= 4) {
      final voice = Color.lerp(red, tone.accent, at(1, .1, .6))!;
      final color = Color.lerp(voice, red, at(3, .2, .8))!;
      // Then it opens, and is part of the picture.
      if (open <= scene.spotTip.x) diamond(at_, scene.spotTip.x, color);
    } else if (open > 30.5) {
      final color = Color.lerp(red, tone.accent, at(4, .8, 1.4))!;
      diamond(p.eye, open, color, 1 - ramp(open, 34, p.full * .55));
    } else {
      _record(at_, Color.lerp(red, tone.accent, at(4, .8, 1.4))!);
    }
    if (x > 5) _last(red);
  }

  /// The diamond becomes the record button.
  void _record(Offset at_, Color color) {
    final round = at(4, 1.2, 1.6), beat = .5 - .5 * cos(scene.time * 1.9);
    final breath = scene.breath.share * beat;
    final half = mix(scene.spotTip.x / sqrt2, p.size / 2, round) * (1 + .022 * breath);
    if (breath > 0 && round == 1) {
      canvas.drawCircle(
        at_,
        half + 9 * .35 * breath,
        Paint()..color = tone.accent.withValues(alpha: .2),
      );
    }
    canvas
      ..save()
      ..translate(at_.dx, at_.dy)
      ..rotate(pi / 4)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: Offset.zero, radius: half),
          Radius.circular(half * round),
        ),
        Paint()..color = color,
      )
      ..restore();
    final mic = at(4, 1.5, 1.95);
    if (mic <= 0) return;
    canvas
      ..save()
      ..translate(at_.dx, at_.dy)
      ..scale(mic);
    icon(Icons.mic_none_rounded, Offset.zero, 32, tone.onAccent);
    canvas.restore();
  }

  /// At the end one comes out of the button, stays in the wave, and closes the logo.
  void _last(Color red) {
    final t = clock(5);
    if (!scene.empty) {
      final go = ramp(t, .15, .95);
      final to = Offset.lerp(p.button, p.dot, go)!;
      diamond(to, mix(11 * ramp(t, .1, .35), p.dotTip, go), red);
      return;
    }
    final up = ramp(t, .15, .75), on = ramp(t, .85, 1.45);
    final middle = Offset(p.screen.width / 2, _waveY);
    const tip = WelcomePainter.dotTip;
    if (up == 1) {
      final swell = 1 + .1 * scene.breath.share * sin(scene.time * 1.7);
      diamond(middle, tip * swell, red);
    }
    final from = Offset.lerp(p.button, middle, up)!;
    diamond(
      Offset.lerp(from, p.dot, on)!.translate(0, -30 * sin(pi * on)),
      mix(tip * ramp(t, .1, .35), p.dotTip, on),
      red,
    );
  }
}

/// Where the button that goes on is now: at the end of the line, in either dialect.
Rect nextRect(OnboardingScene scene) {
  final p = scene.p, width = scene.pill.x, rise = 1 - scene.at(0, .85, 1.4);
  const edge = IntroPlaces.edge;
  return Rect.fromLTWH(
    mix(edge, p.screen.width - edge - width, scene.turn.x),
    p.button.dy - p.nextTall / 2 + rise * (p.nextTall + 60),
    width,
    p.nextTall,
  );
}

/// The strip beside it, and how many bars that has.
({Rect rect, int count}) winder(OnboardingScene scene) {
  final p = scene.p, room = p.wide - scene.pill.x - 18;
  final count = min(36, (room / 3.6).floor());
  return (
    rect: p.from(IntroPlaces.edge, p.button.dy - 24, count * 3.6, 48),
    count: count,
  );
}

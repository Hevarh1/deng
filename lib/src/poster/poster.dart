import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../dialect.dart';
import 'gallery.dart';
import 'scenery.dart';
import 'word_style.dart';

export 'catalogue.dart';
export 'gallery.dart';
export 'scenery.dart';

/// One image of a post: its share of the text, the type size that fits it, and
/// the width to break its lines at.
@immutable
class PosterPage {
  const PosterPage(this.text, this.fontSize, this.width);
  static const blank = PosterPage('', 0, 0);
  final String text;
  final double fontSize, width;

  Object get _all => (text, fontSize, width);

  @override
  bool operator ==(Object other) => other is PosterPage && other._all == _all;

  @override
  int get hashCode => _all.hashCode;
}

/// The type size below which a text goes on to another image, and the smaller one
/// it may have if that keeps it on a single image.
const _smallest = 52.0, _smallestAlone = 36.0;

/// "And" belongs with the word after it, not at the end of a line.
final _and = RegExp(r'(^|\s)(و|û)[ \t]+(?=\S)');

TextPainter _words(
  String text,
  double size,
  double width,
  Dialect dialect, {
  WordStyle style = const WordStyle(),
  Color color = Colors.black,
  Color? halo,
  Paint? edge,
}) => TextPainter(
  text: TextSpan(
    text: text.replaceAllMapped(_and, (m) => '${m[1]}${m[2]}\u00A0'),
    style: style.font
        .style(size, color: edge == null ? color : null)
        .copyWith(
          height: (size > 90 ? 1.36 : 1.46) / style.font.growth,
          foreground: edge,
          shadows: [
            if (halo != null)
              for (final blur in const [.12, .34])
                Shadow(color: halo, blurRadius: size * blur),
            if (style.shadow)
              Shadow(
                color: const Color(0xB3000000),
                blurRadius: max(14, size * .16),
                offset: Offset(0, max(4, size * .04)),
              ),
          ],
        ),
  ),
  textAlign: style.align,
  textDirection: dialect.direction,
  // No wider than the words, so that they turn and align around their middle.
  textWidthBasis: TextWidthBasis.longestLine,
)..layout(maxWidth: width);

/// The voice under the words: bars of [_bar] pixels, [_barStep] apart.
const _bars = 42, _bar = 5.0, _barStep = 11.0, _waveHeight = 58.0, _waveGap = 30.0;

/// Sets [text] as large as it will go, in lines of much the same length. Text too
/// long for one image is shared out over more of them, for a swipeable post.
List<PosterPage> layOutPages(
  String text,
  PosterFormat format,
  Dialect dialect, {
  Scenery on = City.erbil,
  PosterFont font = PosterFont.kufi,
  bool wave = false,
}) {
  text = text.trim();
  if (text.isEmpty) return const [PosterPage.blank];
  final whole = on.stageIn(format).words;
  final box = wave
      ? Size(whole.width, whole.height - _waveHeight - _waveGap)
      : whole.size;
  final style = WordStyle(font: font);
  bool fits(String part, double size) {
    final painter = _words(part, size, box.width, dialect, style: style);
    final result = painter.height <= box.height && painter.minIntrinsicWidth <= box.width;
    painter.dispose();
    return result;
  }

  double? largest(String part, [double smallest = _smallest]) {
    if (!fits(part, smallest)) return null;
    var low = 0, high = 66;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      fits(part, smallest + middle * 4) ? low = middle : high = middle - 1;
    }
    return smallest + low * 4;
  }

  PosterPage page(String part, double size) {
    final painter = _words(part, size, box.width, dialect, style: style);
    final lines = painter.computeLineMetrics().length;
    var low = min(painter.minIntrinsicWidth, box.width), high = box.width;
    while (high - low > 6) {
      final middle = (low + high) / 2;
      painter.layout(maxWidth: middle);
      painter.computeLineMetrics().length > lines ? low = middle : high = middle;
    }
    painter.dispose();
    return PosterPage(part, size, high);
  }

  if (largest(text) ?? largest(text, _smallestAlone) case final size?) {
    return [page(text, size)];
  }
  // Where an image may end: after any word but "and".
  final ends = [
    for (final word in RegExp(r'(?:(?:و|û)\s+)*\S+').allMatches(text)) word.end,
  ];

  // An even share for each image, if that fits: the last one is not left bare.
  List<String>? share(int count, [double detour = .24]) {
    final parts = <String>[];
    var start = 0;
    for (var i = 1; i <= count; i++) {
      final goal = text.length * i / count;
      // The end of a sentence is worth going a little out of the way for.
      double off(int end) =>
          (end - goal).abs() -
          ('.؟?!،,؛;:'.contains(text[end - 1]) ? text.length / count * detour : 0);
      final end = i == count
          ? text.length
          : ends.reduce((a, b) => off(a) <= off(b) ? a : b);
      if (end <= start) return null;
      parts.add(text.substring(start, end).trim());
      start = end;
    }
    return parts.every((part) => fits(part, _smallest)) ? parts : null;
  }

  // The most words that fit, image by image; always at least one.
  final parts = <String>[];
  var start = 0;
  var word = 0;
  while (word < ends.length) {
    var low = word, high = ends.length - 1;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (fits(text.substring(start, ends[middle]).trim(), _smallest)) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    parts.add(text.substring(start, ends[low]).trim());
    start = ends[low];
    word = low + 1;
  }
  final even =
      share(parts.length) ?? share(parts.length, 0) ?? share(parts.length + 1) ?? parts;
  // One size for all of them, so that swiping reads as one text.
  final size = even.map((part) => largest(part) ?? _smallest).reduce(min);
  return [for (final part in even) page(part, size)];
}

/// How the words read on what is behind them: their colour, and the even shade
/// that is laid over a photo.
typedef _Reading = ({Color ink, Color shade, Color halo});

const _clear = Color(0x00000000);

/// Contrast to reach between large letters and what is behind them.
const _contrast = 3.6;

_Reading _readingOf(Scenery scenery, Stage stage, Rect words, WordStyle style) {
  if (scenery is! Lit) {
    final ink = scenery is Drawn ? scenery.ink : const Color(0xFFFFFFFF);
    return (ink: style.inkOver(ink), shade: _clear, halo: _clear);
  }
  const light = Color(0xFFFFFFFF), dark = Color(0xFF1C1613);
  final behind = scenery.lightBehind(words, stage.size);

  /// How much black, or white under dark letters, brings [ink] out.
  double needed(Color ink) {
    final own = ink.computeLuminance() + .05;
    double seen(double light) => pow(light.clamp(0, 1), 1 / 2.2).toDouble();
    if (own > .23) {
      final goal = seen(own / _contrast - .05), now = seen(behind.bright);
      return now <= goal ? 0 : 1 - goal / now;
    }
    final goal = seen(own * _contrast - .05), now = seen(behind.dark);
    return now >= goal ? 0 : (goal - now) / (1 - now);
  }

  final held = style.backdrop != Backdrop.none && style.opacity >= .5;
  // White on a darkened photo looks better than black on a paled one.
  final ink = style.inkOver(needed(light) <= needed(dark) * 1.3 + .12 ? light : dark);
  final under = ink.computeLuminance() > .18
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  final shade = scenery.shade ?? (held ? 0.0 : min(needed(ink), .5));
  return (
    ink: ink,
    shade: under.withValues(alpha: shade),
    // The more restless the photo, the more the letters are set off from it.
    halo: held ? _clear : under.withValues(alpha: .16 + shade * .6),
  );
}

/// The words of one image, laid out, with the voice under them if it is shown.
class _Block {
  _Block(
    this.page,
    this.style,
    Dialect dialect,
    Stage stage, {
    Color ink = Colors.black,
    Color? halo,
  }) : painter = _words(
         page.text,
         page.fontSize,
         page.width,
         dialect,
         style: style,
         color: ink,
         halo: halo,
       ) {
    final size = stage.size;
    final moved =
        stage.words.center +
        Offset(style.offset.dx * size.width, style.offset.dy * size.height);
    // The middle always stays on the image, so the words can't be lost.
    centre = Offset(moved.dx.clamp(0, size.width), moved.dy.clamp(0, size.height));
  }
  final PosterPage page;
  final WordStyle style;
  final TextPainter painter;
  late final Offset centre;

  Size get size => style.wave
      ? Size(
          max(painter.width, _bars * _barStep),
          painter.height + _waveGap + _waveHeight,
        )
      : painter.size;

  /// The upright box around the words as they are turned and sized.
  Rect get bounds {
    final Size(:width, :height) = size * style.scale;
    final c = cos(style.angle).abs(), s = sin(style.angle).abs();
    return Rect.fromCenter(
      center: centre,
      width: width * c + height * s,
      height: width * s + height * c,
    );
  }

  /// Whether [point] is on the words or near enough for a finger that means to
  /// move them.
  bool touches(Offset point) {
    if (page.text.isEmpty) return false;
    final reach = size.center(Offset.zero) * style.scale + const Offset(60, 60);
    final from = point - centre;
    final across = from.dx * cos(style.angle) + from.dy * sin(style.angle);
    final down = from.dy * cos(style.angle) - from.dx * sin(style.angle);
    return across.abs() <= reach.dx && down.abs() <= reach.dy;
  }

  void dispose() => painter.dispose();
}

const _padding = Size(40, 20);

/// Paints the words. [grow], [fade], [lean] and [lift] are only for a preview that
/// is changing or being held.
void _paintWords(
  Canvas canvas, {
  required Stage stage,
  required Dialect dialect,
  required PosterPage page,
  required WordStyle style,
  required _Reading reading,
  List<double>? voice,
  double grow = 1,
  double fade = 1,
  double lean = 0,
  double lift = 0,
}) {
  if (page.text.isEmpty || fade <= 0) return;
  final block = _Block(
    page,
    style,
    dialect,
    stage,
    ink: reading.ink,
    halo: style.backdrop == Backdrop.none && reading.halo.a > 0 ? reading.halo : null,
  );
  final painter = block.painter;
  final size = block.size;
  if (fade < 1) {
    canvas.saveLayer(null, Paint()..color = Colors.black.withValues(alpha: fade));
  } else {
    canvas.save();
  }
  canvas
    ..translate(block.centre.dx, block.centre.dy)
    ..rotate(style.angle + lean)
    ..scale(style.scale * grow * (1 + lift * .025))
    ..translate(-size.width / 2, -size.height / 2);
  if (lift > 0) {
    // Shows what the finger has hold of.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-46, -26, size.width + 46, size.height + 26),
        const Radius.circular(36),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 / style.scale
        ..color = reading.ink.withValues(alpha: lift.clamp(0, 1) * .55),
    );
  }
  canvas.save();
  canvas.translate((size.width - painter.width) / 2, 0);
  if (style.backdrop != Backdrop.none) {
    const corner = Radius.circular(24);
    var path = Path();
    if (style.backdrop == Backdrop.box) {
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            -_padding.width,
            -_padding.height,
            painter.width + _padding.width,
            painter.height + _padding.height,
          ),
          corner,
        ),
      );
    } else {
      for (final line in painter.computeLineMetrics()) {
        if (line.width == 0) continue;
        path = Path.combine(
          PathOperation.union,
          path,
          Path()..addRRect(
            RRect.fromLTRBR(
              line.left - _padding.width,
              line.baseline - line.ascent - 1,
              line.left + line.width + _padding.width,
              line.baseline + line.descent + 1,
              corner,
            ),
          ),
        );
      }
    }
    canvas.drawPath(
      path,
      Paint()..color = style.backdropColor.withValues(alpha: style.opacity),
    );
  }
  if (style.outline) {
    final edge = _words(
      page.text,
      page.fontSize,
      page.width,
      dialect,
      style: style.copyWith(shadow: false),
      edge: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = page.fontSize * .16
        ..strokeJoin = StrokeJoin.round
        ..color = WordStyle.edgeOf(reading.ink),
    );
    edge
      ..paint(canvas, Offset.zero)
      ..dispose();
  }
  painter.paint(canvas, Offset.zero);
  canvas.restore();
  if (style.wave && voice != null && voice.isNotEmpty) {
    // On a text background the words take its opposite; the voice stays outside.
    final paint = Paint()..color = reading.ink.withValues(alpha: .85);
    final left = (size.width - (_bars - 1) * _barStep - _bar) / 2;
    final middle = painter.height + _waveGap + _waveHeight / 2;
    for (var i = 0; i < _bars; i++) {
      final from = i * voice.length ~/ _bars;
      final to = max(from + 1, (i + 1) * voice.length ~/ _bars);
      final level = voice.sublist(from, to).reduce(max).clamp(0.0, 1.0);
      final half = max(_bar / 2, level * _waveHeight / 2);
      // The voice starts where the line does.
      final at = dialect.direction == TextDirection.rtl ? _bars - 1 - i : i;
      canvas.drawRRect(
        RRect.fromLTRBR(
          left + at * _barStep,
          middle - half,
          left + at * _barStep + _bar,
          middle + half,
          const Radius.circular(_bar / 2),
        ),
        paint,
      );
    }
  }
  canvas.restore();
  block.dispose();
}

/// Which image of several this is.
void _paintDots(
  Canvas canvas,
  Stage stage,
  Dialect dialect,
  int page,
  int count,
  Color color,
) {
  if (count < 2) return;
  final gap = min(26.0, 700 / count);
  for (var i = 0; i < count; i++) {
    final along = (i - (count - 1) / 2) * gap;
    canvas.drawCircle(
      Offset(
        stage.size.width / 2 + (dialect.direction == TextDirection.rtl ? -along : along),
        stage.dots,
      ),
      i == page ? 8 : 5,
      Paint()..color = color.withValues(alpha: i == page ? 1 : .5),
    );
  }
}

/// Whether [point], in the image's own pixels, is on the words.
bool wordsAt(
  Offset point, {
  required Scenery scenery,
  required PosterFormat format,
  required Dialect dialect,
  required PosterPage page,
  required WordStyle style,
}) {
  final block = _Block(page, style, dialect, scenery.stageIn(format));
  final result = block.touches(point);
  block.dispose();
  return result;
}

_Reading _read(
  Scenery scenery,
  Stage stage,
  Dialect dialect,
  PosterPage page,
  WordStyle style,
) {
  final block = _Block(page, style, dialect, stage);
  final reading = _readingOf(
    scenery,
    stage,
    page.text.isEmpty ? stage.words : block.bounds,
    style,
  );
  block.dispose();
  return reading;
}

/// The colour the words are given, the shade over the photo, and the [area] they
/// take up, which is what both are measured from.
({Color ink, Color shade, Rect area}) readingFor({
  required Scenery scenery,
  required PosterFormat format,
  required Dialect dialect,
  required PosterPage page,
  WordStyle style = const WordStyle(),
}) {
  final stage = scenery.stageIn(format);
  final block = _Block(page, style, dialect, stage);
  final area = block.bounds;
  block.dispose();
  final (:ink, :shade, halo: _) = _read(scenery, stage, dialect, page, style);
  return (ink: ink, shade: shade, area: area);
}

/// Renders one image at full size, as PNG. It holds nothing but the picture.
Future<Uint8List> renderPoster({
  required Scenery scenery,
  required PosterFormat format,
  required Dialect dialect,
  required List<PosterPage> pages,
  int page = 0,
  WordStyle style = const WordStyle(),
  List<double>? voice,
}) async {
  final recorder = ui.PictureRecorder();
  final stage = scenery.stageIn(format);
  final reading = _read(scenery, stage, dialect, pages[page], style);
  final canvas = Canvas(recorder)..clipRect(Offset.zero & stage.size);
  scenery.paint(canvas, stage);
  canvas.drawRect(Offset.zero & stage.size, Paint()..color = reading.shade);
  _paintDots(canvas, stage, dialect, page, pages.length, reading.ink);
  _paintWords(
    canvas,
    stage: stage,
    dialect: dialect,
    page: pages[page],
    style: style,
    reading: reading,
    voice: voice,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    format.size.width.round(),
    format.size.height.round(),
  );
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// What a finger has hold of.
enum Grip { words, photo }

/// A poster scaled to fit the space it is given. It moves smoothly from one
/// format, background or text to the next, and can be interrupted at any point.
class PosterView extends StatefulWidget {
  const PosterView({
    super.key,
    required this.scenery,
    required this.format,
    required this.dialect,
    required this.pages,
    this.page = 0,
    this.style = const WordStyle(),
    this.voice,
    this.grip,
  });
  final Scenery scenery;
  final PosterFormat format;
  final Dialect dialect;
  final List<PosterPage> pages;
  final int page;
  final WordStyle style;
  final List<double>? voice;
  final Grip? grip;

  @override
  State<PosterView> createState() => _PosterViewState();
}

class _PosterViewState extends State<PosterView> with TickerProviderStateMixin {
  static const _curve = Cubic(.3, 1.12, .45, 1);
  static const _settle = SpringDescription(mass: 1, stiffness: 190, damping: 13);

  late final AnimationController _morph, _lean, _lift;
  late var _from = _target;
  late var _fromPage = _page;

  Stage get _target => widget.scenery.stageIn(widget.format);
  PosterPage get _page => widget.pages[widget.page];
  Stage get _stage => Stage.lerp(_from, _target, _curve.transform(_morph.value));
  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _morph = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: 1,
    );
    _lean = AnimationController.unbounded(vsync: this, value: 0);
    _lift = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      reverseDuration: const Duration(milliseconds: 340),
    );
  }

  @override
  void didUpdateWidget(PosterView old) {
    super.didUpdateWidget(old);
    final before = old.scenery.stageIn(old.format);
    // The last page may have gone while this one was still on its way out.
    final page = old.pages[old.page];
    if (before != _target || page != _page) {
      final now = Stage.lerp(_from, before, _curve.transform(_morph.value));
      _from = now;
      _fromPage = page;
      _still ? _morph.value = 1 : _morph.forward(from: 0);
    }
    if (_still) {
      _lean.value = 0;
      _lift.value = 0;
      return;
    }
    if (widget.grip != old.grip) {
      widget.grip == Grip.words ? _lift.forward() : _lift.reverse();
    }
    // The words trail a little behind the finger, and settle upright.
    final across = widget.style.offset.dx - old.style.offset.dx;
    if (widget.grip == Grip.words && across != 0) {
      final lean = (_lean.value * .8 + across * .9).clamp(-.07, .07);
      _lean.animateWith(SpringSimulation(_settle, lean, 0, 0));
    }
  }

  @override
  void dispose() {
    _morph.dispose();
    _lean.dispose();
    _lift.dispose();
    super.dispose();
  }

  Duration _lasting(int milliseconds) =>
      _still ? Duration.zero : Duration(milliseconds: milliseconds);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _morph,
    builder: (context, _) {
      final stage = _stage;
      final t = _morph.value;
      final reading = _read(widget.scenery, stage, widget.dialect, _page, widget.style);
      final shape = (stage, widget.dialect, _page, _fromPage, t, widget.voice);
      return AspectRatio(
        aspectRatio: stage.size.aspectRatio,
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Apart from the words, so that moving them does not draw it again.
              RepaintBoundary(
                child: AnimatedSwitcher(
                  duration: _lasting(560),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: const Threshold(.01),
                  layoutBuilder: (current, previous) =>
                      Stack(fit: StackFit.expand, children: [...previous, ?current]),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 1.12, end: 1).animate(animation),
                      child: child,
                    ),
                  ),
                  child: SceneryView(
                    key: ValueKey(switch (widget.scenery) {
                      Lit(:final image) => image,
                      final other => other,
                    }),
                    scenery: widget.scenery,
                    stage: stage,
                  ),
                ),
              ),
              IgnorePointer(
                child: AnimatedOpacity(
                  duration: _lasting(180),
                  opacity: widget.grip == Grip.photo ? 1 : 0,
                  child: const CustomPaint(painter: _Thirds()),
                ),
              ),
              RepaintBoundary(
                child: TweenAnimationBuilder(
                  tween: _ReadingTween(end: reading),
                  duration: _lasting(260),
                  builder: (_, reading, _) => CustomPaint(
                    painter: _Painter(
                      stage.size,
                      (shape, widget.pages.length, widget.style, reading),
                      (canvas) {
                        final frame = Offset.zero & stage.size;
                        canvas.drawRect(frame, Paint()..color = reading.shade);
                        _paintDots(
                          canvas,
                          stage,
                          widget.dialect,
                          widget.page,
                          widget.pages.length,
                          reading.ink,
                        );
                        final grown = _page.text.isEmpty || _fromPage.text.isEmpty
                            ? 1.0
                            : _fromPage.fontSize / _page.fontSize;
                        final eased = _curve.transform(t);
                        void words(PosterPage page, double grow, double fade) =>
                            _paintWords(
                              canvas,
                              stage: stage,
                              dialect: widget.dialect,
                              page: page,
                              style: widget.style,
                              reading: reading,
                              voice: widget.voice,
                              grow: grow,
                              fade: fade.clamp(0, 1),
                              lean: _lean.value,
                              lift: _lift.value,
                            );
                        if (_fromPage == _page) return words(_page, 1, 1);
                        words(
                          _fromPage,
                          ui.lerpDouble(1, 1 / grown, eased)!,
                          1 - t * 2.4,
                        );
                        words(_page, ui.lerpDouble(grown, 1, eased)!, t * 2.4);
                      },
                      repaint: Listenable.merge([_lean, _lift]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// A background without words, as in the choice between them.
class SceneryView extends StatelessWidget {
  const SceneryView({super.key, required this.scenery, required this.stage});
  final Scenery scenery;
  final Stage stage;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(
      size: Size.infinite,
      painter: _Painter(stage.size, (
        scenery,
        stage,
      ), (canvas) => scenery.paint(canvas, stage)),
    ),
  );
}

class _ReadingTween extends Tween<_Reading> {
  _ReadingTween({super.end});

  @override
  _Reading lerp(double t) => (
    ink: Color.lerp(begin!.ink, end!.ink, t)!,
    shade: Color.lerp(begin!.shade, end!.shade, t)!,
    halo: Color.lerp(begin!.halo, end!.halo, t)!,
  );
}

/// Lines across a photo while it is being moved.
class _Thirds extends CustomPainter {
  const _Thirds();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x99FFFFFF)
      ..strokeWidth = 1;
    for (final part in const [1 / 3, 2 / 3]) {
      final x = size.width * part, y = size.height * part;
      canvas
        ..drawLine(Offset(x, 0), Offset(x, size.height), paint)
        ..drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_Thirds old) => false;
}

/// Draws in the image's own pixels, again only when [_shows] changes.
class _Painter extends CustomPainter {
  const _Painter(this._size, this._shows, this._draw, {super.repaint});
  final Size _size;
  final Object _shows;
  final void Function(Canvas canvas) _draw;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(max(size.width / _size.width, size.height / _size.height));
    _draw(canvas);
  }

  @override
  bool shouldRepaint(_Painter old) => old._shows != _shows;
}

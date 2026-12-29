import 'package:flutter/material.dart';

import '../dialect.dart';

/// What is drawn behind the words.
enum Backdrop { none, box, lines }

/// The fonts for the words. Each has every letter of Sorani and of Kurmanji.
enum PosterFont {
  kufi('NotoKufiArabic', 'کوفی', 'Kufî'),
  vazirmatn('Vazirmatn', 'وەزیر', 'Vezîr'),
  marhey('Marhey', 'شاد', 'Şad'),
  playpen('PlaypenSansArabic', 'دەستنووس', 'Destnivîs'),
  reem('ReemKufi', 'ڕیم', 'Rîm'),
  naskh('NotoNaskhArabic', 'نەسخ', 'Nesx'),
  amiri('Amiri', 'کتێب', 'Pirtûk', growth: 1.12),
  katibeh('Katibeh', 'خۆشنووس', 'Xweşnivîs', growth: 1.24);

  const PosterFont(this.family, this.sorani, this.kurmanji, {this.growth = 1});
  final String family, sorani, kurmanji;

  /// How much larger it is set, to look as large as the others.
  final double growth;

  String nameIn(Dialect dialect) => dialect == Dialect.sorani ? sorani : kurmanji;

  TextStyle style(double size, {Color? color}) => TextStyle(
    fontFamily: family,
    fontSize: size * growth,
    height: 1.4,
    color: color,
    letterSpacing: 0,
    fontWeight: FontWeight.w700,
    fontVariations: const [FontVariation.weight(700)],
  );
}

/// How the user has set the words of a poster. All its images share the look; the
/// size, turn and place are each image's own.
@immutable
class WordStyle {
  const WordStyle({
    this.color,
    this.backdrop = Backdrop.none,
    this.backdropColor = const Color(0xFFB3202C),
    this.opacity = .85,
    this.font = PosterFont.kufi,
    this.align = TextAlign.center,
    this.shadow = false,
    this.outline = false,
    this.wave = false,
    this.scale = 1,
    this.angle = 0,
    this.offset = Offset.zero,
  });

  static const minScale = .3;
  static const maxScale = 3.0;

  /// Null picks one that reads well on what is behind the words.
  final Color? color;
  final Backdrop backdrop;
  final Color backdropColor;
  final double opacity;
  final PosterFont font;
  final TextAlign align;
  final bool shadow;

  /// Whether the letters have an edge, light or dark, against what is behind them.
  final bool outline;

  /// Whether the voice of the note is drawn under its words.
  final bool wave;
  final double scale;

  /// Clockwise, in radians.
  final double angle;

  /// How far the words are from their usual place, as a share of the image's
  /// width and height, so that it carries over between formats.
  final Offset offset;

  /// The colour to draw the words in, given the [ink] that suits the sky.
  Color inkOver(Color ink) {
    if (color case final color?) return color;
    if (backdrop == Backdrop.none || opacity < .5) return ink;
    return backdropColor.computeLuminance() > .4
        ? const Color(0xFF231815)
        : const Color(0xFFFFFFFF);
  }

  WordStyle copyWith({
    Color? Function()? color,
    Backdrop? backdrop,
    Color? backdropColor,
    double? opacity,
    PosterFont? font,
    TextAlign? align,
    bool? shadow,
    bool? outline,
    bool? wave,
    double? scale,
    double? angle,
    Offset? offset,
  }) => WordStyle(
    color: color == null ? this.color : color(),
    backdrop: backdrop ?? this.backdrop,
    backdropColor: backdropColor ?? this.backdropColor,
    opacity: opacity ?? this.opacity,
    font: font ?? this.font,
    align: align ?? this.align,
    shadow: shadow ?? this.shadow,
    outline: outline ?? this.outline,
    wave: wave ?? this.wave,
    scale: scale ?? this.scale,
    angle: angle ?? this.angle,
    offset: offset ?? this.offset,
  );

  /// The colour of the edge around letters of [ink].
  static Color edgeOf(Color ink) =>
      ink.computeLuminance() > .3 ? const Color(0xFF1C1613) : const Color(0xFFFFFFFF);

  /// The [look] of another, with the size, turn and place of this.
  WordStyle placing(WordStyle look) =>
      look.copyWith(scale: scale, angle: angle, offset: offset);

  /// This look, with the words [t] of the way to where [to] has them.
  WordStyle glide(WordStyle to, double t) => copyWith(
    scale: scale + (to.scale - scale) * t,
    angle: angle + (to.angle - angle) * t,
    offset: Offset.lerp(offset, to.offset, t),
  );

  Object get _all => (
    color,
    backdrop,
    backdropColor,
    opacity,
    font,
    align,
    shadow,
    outline,
    wave,
    scale,
    angle,
    offset,
  );

  @override
  bool operator ==(Object other) => other is WordStyle && other._all == _all;

  @override
  int get hashCode => _all.hashCode;
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dialect.dart';
import '../moves.dart';
import '../theme.dart';
import 'poster.dart';
import 'studio_parts.dart';
import 'word_style.dart';

const sunflower = Color(0xFFF6B221);

/// Colours that sit well on the cities, light to dark.
const _swatches = [
  Color(0xFFFFFFFF),
  Color(0xFFFFF6E3),
  sunflower,
  Color(0xFFF08A24),
  Color(0xFFE8505B),
  Color(0xFFB3202C),
  Color(0xFFE58FB1),
  Color(0xFF7A3F8F),
  Color(0xFF6CB6E8),
  Color(0xFF2B5FA5),
  Color(0xFF223A6B),
  Color(0xFF7CC08A),
  Color(0xFF1E6B3F),
  Color(0xFF8A5A3B),
  Color(0xFF231815),
  Color(0xFF000000),
];

const _dark = Color(0xFF231815), _cream = Color(0xFFFFF6E3), _white = Color(0xFFFFFFFF);
const _red = Color(0xFFB3202C);

/// Ready-made looks. The first is the plain one.
const looks = [
  WordStyle(),
  WordStyle(font: PosterFont.marhey, color: sunflower, shadow: true),
  WordStyle(
    font: PosterFont.vazirmatn,
    backdrop: Backdrop.lines,
    backdropColor: _white,
    opacity: 1,
  ),
  WordStyle(
    font: PosterFont.amiri,
    color: _cream,
    backdrop: Backdrop.box,
    backdropColor: _dark,
    opacity: .72,
  ),
  WordStyle(color: _white, outline: true),
  WordStyle(
    font: PosterFont.playpen,
    color: _dark,
    backdrop: Backdrop.lines,
    backdropColor: sunflower,
    opacity: 1,
  ),
  WordStyle(font: PosterFont.reem, color: _cream, shadow: true),
  WordStyle(
    font: PosterFont.katibeh,
    color: _red,
    backdrop: Backdrop.box,
    backdropColor: _cream,
    opacity: .94,
  ),
  WordStyle(
    font: PosterFont.naskh,
    color: _white,
    backdrop: Backdrop.lines,
    backdropColor: _red,
    opacity: 1,
  ),
  WordStyle(font: PosterFont.marhey, color: Color(0xFFD13B47), outline: true),
];

/// The first word or two of [text], enough to see a style by.
String sampleOf(String text) {
  final words = text.trim().split(RegExp(r'\s+'));
  if (words.first.isEmpty) return '';
  final two = words.take(2).join(' ');
  return two.length <= 9
      ? two
      : words.first.length <= 11
      ? words.first
      : words.first.characters.take(9).string;
}

/// Some words as they would look in [style], small.
class WordSample extends StatelessWidget {
  const WordSample(
    this.text, {
    super.key,
    required this.style,
    required this.ink,
    this.size = 17,
  });
  final String text;
  final WordStyle style;

  /// The colour that suits the picture, for a style that has none of its own.
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = style.inkOver(ink);
    final letters = style.font.style(size, color: color);
    Widget words = Text(
      text,
      maxLines: 1,
      textScaler: TextScaler.noScaling,
      style: letters.copyWith(
        shadows: [
          if (style.shadow)
            const Shadow(color: Color(0xB3000000), blurRadius: 5, offset: Offset(0, 1.5)),
        ],
      ),
    );
    if (style.outline) {
      words = Stack(
        children: [
          Text(
            text,
            maxLines: 1,
            textScaler: TextScaler.noScaling,
            style: style.font
                .style(size)
                .copyWith(
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = size * .2
                    ..strokeJoin = StrokeJoin.round
                    ..color = WordStyle.edgeOf(color),
                ),
          ),
          words,
        ],
      );
    }
    if (style.backdrop == Backdrop.none) return words;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.backdropColor.withValues(alpha: style.opacity),
        borderRadius: BorderRadius.circular(style.backdrop == Backdrop.box ? 7 : 4),
      ),
      child: Padding(
        padding: style.backdrop == Backdrop.box
            ? const EdgeInsets.symmetric(horizontal: 9, vertical: 7)
            : const EdgeInsets.symmetric(horizontal: 6),
        child: words,
      ),
    );
  }
}

/// A row of cards to choose from, each with its name under it.
class _Cards extends StatelessWidget {
  const _Cards({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView.separated(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    itemCount: children.length,
    separatorBuilder: (_, _) => const SizedBox(width: 8),
    itemBuilder: (_, i) => children[i],
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
    this.name,
    this.width = 92,
  });
  final String label;

  /// Written under it.
  final String? name;
  final bool selected;
  final VoidCallback onTap;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    selected: selected,
    onTap: () {
      HapticFeedback.selectionClick();
      onTap();
    },
    child: SizedBox(
      width: width,
      child: Column(
        children: [
          Expanded(
            child: Raised(chosen: selected, child: child),
          ),
          if (name case final name?) ...[
            const SizedBox(height: 2),
            TileName(name, chosen: selected),
          ],
        ],
      ),
    ),
  );
}

/// Whole looks to start from, each shown on the picture that is in use.
class LookTools extends StatelessWidget {
  const LookTools({
    super.key,
    required this.style,
    required this.onChanged,
    required this.strings,
    required this.sample,
    required this.ink,
    required this.scenery,
  });
  final WordStyle style;
  final ValueChanged<WordStyle> onChanged;
  final Strings strings;
  final String sample;
  final Color ink;
  final Scenery scenery;

  /// A look says nothing of where the words are or what is under them.
  WordStyle _with(WordStyle look) =>
      style.placing(look.copyWith(align: style.align, wave: style.wave));

  @override
  Widget build(BuildContext context) => _Cards(
    children: [
      for (final (i, look) in looks.indexed)
        _Card(
          label: '${strings.looks} ${i + 1}',
          selected: style == _with(look),
          onTap: () => onChanged(_with(look)),
          width: 92,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Thumbnail(scenery),
              Align(
                alignment: const Alignment(0, -.35),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: WordSample(sample, style: look, ink: ink, size: 22),
                  ),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// The colour of the words.
class ColorTools extends StatelessWidget {
  const ColorTools({
    super.key,
    required this.style,
    required this.onChanged,
    required this.strings,
    required this.found,
  });
  final WordStyle style;
  final ValueChanged<WordStyle> onChanged;
  final Strings strings;

  /// Colours of the picture itself.
  final List<Color> found;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _Found(
        found: found,
        selected: style.color,
        onPicked: (color) => onChanged(style.copyWith(color: () => color)),
        strings: strings,
      ),
      _Swatches(
        selected: style.color,
        known: found,
        automatic: () => onChanged(style.copyWith(color: () => null)),
        onPicked: (color) => onChanged(style.copyWith(color: () => color)),
        strings: strings,
      ),
    ],
  );
}

/// What is behind the words: its shape, colour, and how solid it is.
class BackdropTools extends StatelessWidget {
  const BackdropTools({
    super.key,
    required this.style,
    required this.onChanged,
    required this.strings,
    required this.found,
  });
  final WordStyle style;
  final ValueChanged<WordStyle> onChanged;
  final Strings strings;
  final List<Color> found;

  /// Two lines of letters, with what would be behind them.
  Widget _shape(BuildContext context, Backdrop backdrop) {
    final tone = Tone.of(context);
    final none = backdrop == Backdrop.none;
    final fill = style.backdrop == Backdrop.none ? _red : style.backdropColor;
    final ink = none
        ? tone.ink
        : fill.computeLuminance() > .4
        ? _dark
        : _white;
    Widget line(double width) => Container(
      width: width,
      height: 15,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backdrop == Backdrop.lines ? fill : null,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Container(
        width: width - 12,
        height: 4.5,
        decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(2)),
      ),
    );
    return ColoredBox(
      color: tone.ground,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          margin: const EdgeInsets.all(3),
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          decoration: BoxDecoration(
            color: backdrop == Backdrop.box ? fill : null,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [line(58), line(40)]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final height = box.maxHeight - _Swatches.height;
      // Where it is low, the names are only for screen readers.
      final named = height >= 64;
      return Column(
        children: [
          SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final (backdrop, label) in [
                    (Backdrop.none, strings.none),
                    (Backdrop.box, strings.box),
                    (Backdrop.lines, strings.lines),
                  ]) ...[
                    _Card(
                      label: label,
                      name: named ? label : null,
                      width: (box.maxWidth * .17).clamp(50, 84),
                      selected: style.backdrop == backdrop,
                      onTap: () => onChanged(style.copyWith(backdrop: backdrop)),
                      child: _shape(context, backdrop),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: IconSlider(
                      icon: Icons.opacity,
                      label: strings.opacity,
                      value: style.opacity,
                      min: .1,
                      max: 1,
                      onChanged: style.backdrop == Backdrop.none
                          ? null
                          : (value) => onChanged(style.copyWith(opacity: value)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _Swatches(
            selected: style.backdrop == Backdrop.none ? null : style.backdropColor,
            known: found,
            // Choosing a colour is enough to ask for a background.
            onPicked: (color) => onChanged(
              style.copyWith(
                backdropColor: color,
                backdrop: style.backdrop == Backdrop.none ? Backdrop.box : null,
              ),
            ),
            strings: strings,
          ),
        ],
      );
    },
  );
}

/// The parts of [FontTools].
enum FontPart {
  font,
  size,
  align,
  shadow;

  String nameIn(Strings strings) => switch (this) {
    font => strings.font,
    size => strings.size,
    align => strings.align,
    shadow => strings.shadow,
  };
}

/// Font, size, alignment, shadow, edge, and the voice: one [part] at a time.
class FontTools extends StatelessWidget {
  const FontTools({
    super.key,
    required this.part,
    required this.style,
    required this.onChanged,
    required this.onReset,
    required this.dialect,
    required this.sample,
    this.voiced = false,
  });
  final FontPart part;
  final WordStyle style;
  final ValueChanged<WordStyle> onChanged;

  /// Puts the words back as they were at first; null while they are.
  final VoidCallback? onReset;
  final Dialect dialect;
  final String sample;

  /// Whether there is a voice to draw under the words.
  final bool voiced;

  @override
  Widget build(BuildContext context) => switch (part) {
    FontPart.font => _fonts(context),
    FontPart.size => _size(context),
    FontPart.align => _align(),
    FontPart.shadow => _shadow(),
  };

  Widget _fonts(BuildContext context) {
    final tone = Tone.of(context);
    return _Cards(
      children: [
        for (final font in PosterFont.values)
          _Card(
            label: '${dialect.strings.font} ${font.nameIn(dialect)}',
            name: font.nameIn(dialect),
            selected: style.font == font,
            onTap: () => onChanged(style.copyWith(font: font)),
            child: ColoredBox(
              color: tone.ground,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    sample,
                    style: font.style(21, color: tone.ink),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _size(BuildContext context) {
    final tone = Tone.of(context);
    final strings = dialect.strings;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NamedSlider(
            icon: Icons.format_size,
            label: strings.size,
            value: style.scale,
            min: WordStyle.minScale,
            max: WordStyle.maxScale,
            onChanged: (value) => onChanged(style.copyWith(scale: value)),
          ),
          Pressable(
            label: strings.reset,
            onTap: onReset,
            child: SizedBox(
              height: 48,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.restart_alt, size: 22, color: tone.ink),
                    const SizedBox(width: 8),
                    Text(strings.reset, style: label(14.5, color: tone.ink)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _align() {
    final strings = dialect.strings;
    // In the order they have on the screen, in either direction.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: _Choices([
        for (final (align, icon, name) in [
          (TextAlign.left, Icons.format_align_left, strings.left),
          (TextAlign.center, Icons.format_align_center, strings.centre),
          (TextAlign.right, Icons.format_align_right, strings.right),
        ])
          (
            icon: icon,
            name: name,
            on: style.align == align,
            onTap: () => onChanged(style.copyWith(align: align)),
          ),
      ]),
    );
  }

  Widget _shadow() {
    final strings = dialect.strings;
    return _Choices([
      (
        icon: Icons.filter_drama_outlined,
        name: strings.shadow,
        on: style.shadow,
        onTap: () => onChanged(style.copyWith(shadow: !style.shadow)),
      ),
      (
        icon: Icons.border_color_outlined,
        name: strings.outline,
        on: style.outline,
        onTap: () => onChanged(style.copyWith(outline: !style.outline)),
      ),
      if (voiced)
        (
          icon: Icons.graphic_eq,
          name: strings.voiceWave,
          on: style.wave,
          onTap: () => onChanged(style.copyWith(wave: !style.wave)),
        ),
    ]);
  }
}

typedef _Choice = ({IconData icon, String name, bool on, VoidCallback onTap});

/// A few things that are on or off, side by side over the whole width.
class _Choices extends StatelessWidget {
  const _Choices(this.choices);
  final List<_Choice> choices;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 10,
        children: [
          for (final choice in choices)
            Expanded(
              child: _Card(
                label: choice.name,
                name: choice.name,
                selected: choice.on,
                onTap: choice.onTap,
                child: ColoredBox(
                  color: tone.ground,
                  child: Icon(choice.icon, size: 26, color: tone.ink),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The colours that were found in the picture, which always go with it.
class _Found extends StatelessWidget {
  const _Found({
    required this.found,
    required this.selected,
    required this.onPicked,
    required this.strings,
  });
  final List<Color> found;
  final Color? selected;
  final ValueChanged<Color> onPicked;
  final Strings strings;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      children: [
        Center(
          child: Text(
            strings.fromPicture,
            style: body(13, weight: 600, color: Tone.of(context).faded, height: 1.4),
            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
          ),
        ),
        const SizedBox(width: 8),
        for (final (i, color) in found.indexed)
          _Dot(
            label: '${strings.fromPicture} ${i + 1}',
            on: color == selected,
            onTap: () => onPicked(color),
            color: color,
          ),
      ],
    ),
  );
}

class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.selected,
    required this.onPicked,
    required this.strings,
    this.automatic,
    this.known = const [],
  });
  final Color? selected;
  final ValueChanged<Color> onPicked;
  final Strings strings;

  /// Colours that can be chosen elsewhere, and so are not mixed ones.
  final List<Color> known;

  /// Goes back to the colour the app would choose; null if there is none.
  final VoidCallback? automatic;

  static const height = 52.0;

  Future<void> _mix(BuildContext context) async {
    final color = await showDialog<Color>(
      context: context,
      builder: (_) => _Mixer(from: selected ?? sunflower, strings: strings),
    );
    if (color != null) onPicked(color);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        if (automatic case final automatic?)
          _Dot(
            label: strings.automatic,
            on: selected == null,
            onTap: automatic,
            child: const Icon(Icons.auto_awesome, size: 20),
          ),
        _Dot(
          label: strings.otherColor,
          on:
              selected != null &&
              !_swatches.contains(selected) &&
              !known.contains(selected),
          onTap: () => _mix(context),
          gradient: const SweepGradient(
            colors: [
              Color(0xFFFF4040),
              Color(0xFFFFE040),
              Color(0xFF40D060),
              Color(0xFF40C0FF),
              Color(0xFF8050FF),
              Color(0xFFFF4040),
            ],
          ),
        ),
        for (final (i, color) in _swatches.indexed)
          _Dot(
            label: '${strings.color} ${i + 1}',
            on: color == selected,
            onTap: () => onPicked(color),
            color: color,
          ),
      ],
    ),
  );
}

/// A colour to choose.
class _Dot extends StatelessWidget {
  const _Dot({
    required this.label,
    required this.on,
    required this.onTap,
    this.color,
    this.gradient,
    this.child,
  });
  final String label;
  final bool on;
  final VoidCallback onTap;
  final Color? color;
  final Gradient? gradient;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final color = this.color ?? tone.ground;
    return Pressable(
      label: label,
      selected: on,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: AnimatedContainer(
            duration: lasting(context, 260),
            curve: Curves.easeOutBack,
            width: on ? 44 : 36,
            height: on ? 44 : 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gradient == null ? color : null,
              gradient: gradient,
              border: Border.all(color: tone.card, width: 3),
              boxShadow: [
                BoxShadow(
                  color: on ? tone.accent : tone.ink.withValues(alpha: .3),
                  spreadRadius: on ? 2.5 : 1,
                ),
              ],
            ),
            child:
                child ??
                (on && gradient == null
                    ? Icon(
                        Icons.check,
                        size: 20,
                        color: color.computeLuminance() > .4 ? _dark : _white,
                      )
                    : null),
          ),
        ),
      ),
    );
  }
}

/// Mixes any colour from its hue, strength and brightness.
class _Mixer extends StatefulWidget {
  const _Mixer({required this.from, required this.strings});
  final Color from;
  final Strings strings;

  @override
  State<_Mixer> createState() => _MixerState();
}

class _MixerState extends State<_Mixer> {
  late var _color = HSVColor.fromColor(widget.from).withAlpha(1);

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.strings.otherColor, style: label(20)),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 64,
          decoration: BoxDecoration(
            color: _color.toColor(),
            borderRadius: const BorderRadius.all(Radius.circular(24)),
          ),
        ),
        const SizedBox(height: 12),
        _slider(_color.hue / 360, [
          for (var hue = 0.0; hue <= 360; hue += 60)
            HSVColor.fromAHSV(1, hue % 360, 1, 1),
        ], (value) => _color.withHue(value * 360)),
        _slider(_color.saturation, [
          _color.withSaturation(0),
          _color.withSaturation(1),
        ], _color.withSaturation),
        _slider(_color.value, [
          _color.withValue(0),
          _color.withValue(1),
        ], _color.withValue),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.strings.cancel, style: label(16)),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _color.toColor()),
        child: Text(widget.strings.done, style: label(16)),
      ),
    ],
  );

  Widget _slider(double value, List<HSVColor> track, HSVColor Function(double) change) =>
      Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 14,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [for (final color in track) color.toColor()],
              ),
            ),
          ),
          Slider(
            value: value,
            activeColor: Colors.transparent,
            inactiveColor: Colors.transparent,
            thumbColor: Theme.of(context).colorScheme.onSurface,
            onChanged: (value) => setState(() => _color = change(value)),
          ),
        ],
      );
}

/// Asks for new words for the poster; null if the user changes their mind.
Future<String?> editWords(BuildContext context, String text, Dialect dialect) =>
    showDialog<String>(
      context: context,
      builder: (_) => _WordEditor(text: text, dialect: dialect),
    );

class _WordEditor extends StatefulWidget {
  const _WordEditor({required this.text, required this.dialect});
  final String text;
  final Dialect dialect;

  @override
  State<_WordEditor> createState() => _WordEditorState();
}

class _WordEditorState extends State<_WordEditor> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.dialect.direction,
    child: AlertDialog(
      title: Text(widget.dialect.strings.editText, style: label(20)),
      content: SizedBox(
        width: double.maxFinite,
        child: TextField(
          controller: _controller,
          autofocus: true,
          minLines: 2,
          maxLines: 7,
          style: body(18),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.dialect.strings.cancel, style: label(16)),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(widget.dialect.strings.done, style: label(16)),
        ),
      ],
    ),
  );
}

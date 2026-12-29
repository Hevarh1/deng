import 'dart:math';

import 'package:flutter/material.dart';

import '../moves.dart';
import '../theme.dart';
import 'poster.dart';

/// The studio's own colours for the app's controls, by day and in dark mode.
ThemeData studioTheme(BuildContext context) {
  final theme = Theme.of(context);
  final tone = Tone.of(context);
  const corners = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(18)),
  );
  return theme.copyWith(
    colorScheme: theme.colorScheme.copyWith(
      primary: tone.accent,
      onPrimary: tone.onAccent,
      surface: tone.card,
      onSurface: tone.ink,
      onSurfaceVariant: tone.faded,
      outline: tone.ink.withValues(alpha: .22),
    ),
    iconTheme: IconThemeData(color: tone.ink),
    dialogTheme: DialogThemeData(
      backgroundColor: tone.card,
      titleTextStyle: label(20, color: tone.ink),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: tone.ink,
        minimumSize: const Size(48, 50),
        shape: corners,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: tone.accent,
        foregroundColor: tone.onAccent,
        minimumSize: const Size(48, 50),
        shape: corners,
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: tone.accent,
      selectionColor: tone.accent.withValues(alpha: .3),
      selectionHandleColor: tone.accent,
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      activeTrackColor: tone.accent,
      inactiveTrackColor: tone.ink.withValues(alpha: .16),
      disabledActiveTrackColor: tone.ink.withValues(alpha: .1),
      disabledInactiveTrackColor: tone.ink.withValues(alpha: .1),
      thumbColor: tone.accent,
      disabledThumbColor: tone.faded,
      overlayColor: tone.accent.withValues(alpha: .14),
    ),
  );
}

/// How long a change takes; none for those who have turned movement off.
Duration lasting(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

/// A choice between words, underlined by a stroke that slides to it. All words are
/// equally large, however long the longest one is.
class StrokeTabs extends StatelessWidget {
  const StrokeTabs({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.labels,
  });
  final int selected;
  final ValueChanged<int> onSelected;
  final List<String> labels;

  static const _size = 15.5, _side = 4.0;

  static TextStyle _style(double size, double on, Color color) =>
      body(size, color: color, height: 1.4).copyWith(
        // The font's own weight axis, so it thickens smoothly.
        fontVariations: [FontVariation.weight(500 + 250 * on)],
      );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
      var widest = 0.0;
      for (final text in labels) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: _style(_size, 1, Colors.black)),
          textDirection: Directionality.of(context),
          textScaler: scaler,
        )..layout();
        widest = max(widest, painter.width);
        painter.dispose();
      }
      final room = box.maxWidth / labels.length - 2 * _side;
      return _tabs(context, _size * min(1, room / widest), scaler);
    },
  );

  Widget _tabs(BuildContext context, double size, TextScaler scaler) {
    final tone = Tone.of(context);
    return Stack(
      children: [
        Row(
          children: [
            for (final (i, text) in labels.indexed)
              Expanded(
                child: Pressable(
                  label: text,
                  selected: i == selected,
                  onTap: () => onSelected(i),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.only(bottom: 4),
                    alignment: Alignment.center,
                    child: TweenAnimationBuilder(
                      tween: Tween<double>(end: i == selected ? 1 : 0),
                      duration: lasting(context, 280),
                      curve: Curves.easeOutCubic,
                      builder: (_, on, _) => Text(
                        text,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        textScaler: scaler,
                        style: _style(size, on, Color.lerp(tone.faded, tone.ink, on)!),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Positioned.fill(
          bottom: 3,
          child: IgnorePointer(
            child: AnimatedAlign(
              duration: lasting(context, 380),
              curve: const Cubic(.3, 1.25, .5, 1),
              alignment: AlignmentDirectional(2 * selected / (labels.length - 1) - 1, 1),
              child: FractionallySizedBox(
                widthFactor: 1 / labels.length,
                child: Center(
                  heightFactor: 1,
                  child: Container(
                    width: 26,
                    height: 3,
                    decoration: BoxDecoration(
                      color: tone.accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A small picture of [scenery], drawn once and kept.
class Thumbnail extends StatelessWidget {
  const Thumbnail(this.scenery, {super.key});
  final Scenery scenery;

  @override
  Widget build(BuildContext context) => switch (scenery) {
    Render(:final small) || OpenRender(render: Render(:final small)) => Image.asset(
      small,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    ),
    final Drawn picture => FutureBuilder(
      future: Thumbnails.of(picture),
      initialData: Thumbnails.ready(picture),
      builder: (_, made) => RawImage(image: made.data, fit: BoxFit.cover),
    ),
    final other => RepaintBoundary(
      child: SceneryView(scenery: other, stage: other.stageIn(PosterFormat.post)),
    ),
  };
}

/// The mark on the choice that is made.
class ChosenMark extends StatelessWidget {
  const ChosenMark({super.key, required this.on, this.size = 22});
  final bool on;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return AnimatedScale(
      scale: on ? 1 : 0,
      duration: lasting(context, 320),
      curve: on ? Curves.easeOutBack : Curves.easeIn,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tone.accent,
          border: Border.all(color: tone.card, width: 2),
        ),
        child: Icon(Icons.check, size: size * .62, color: tone.onAccent),
      ),
    );
  }
}

/// Something to choose, raised from the sheet, in a ring and with a mark when it is
/// [chosen].
class Raised extends StatelessWidget {
  const Raised({super.key, required this.chosen, required this.child, this.corner = 15});
  final bool chosen;
  final double corner;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: lasting(context, 300),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.all(chosen ? 0 : 3),
          padding: EdgeInsets.all(chosen ? 4.5 : 0),
          decoration: BoxDecoration(
            color: tone.card,
            borderRadius: BorderRadius.circular(chosen ? corner + 4 : corner),
            border: Border.all(
              color: tone.accent.withValues(alpha: chosen ? 1 : 0),
              width: chosen ? 2.5 : 0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: tone.dark ? .4 : .16),
                blurRadius: chosen ? 12 : 5,
                offset: Offset(0, chosen ? 5 : 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(chosen ? corner - 2 : corner),
            child: child,
          ),
        ),
        PositionedDirectional(top: 0, end: 0, child: ChosenMark(on: chosen)),
      ],
    );
  }
}

/// One background to choose, with its [name] under it.
class SceneryTile extends StatelessWidget {
  const SceneryTile({
    super.key,
    required this.name,
    required this.chosen,
    required this.onTap,
    required this.scenery,
    this.busy = false,
  });
  final String name;
  final bool chosen, busy;
  final VoidCallback? onTap;
  final Scenery scenery;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return Pressable(
      label: name,
      selected: chosen,
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Raised(
              chosen: chosen,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: tone.ground),
                  Thumbnail(scenery),
                  if (busy) const _Busy(Colors.white),
                ],
              ),
            ),
          ),
          const SizedBox(height: 3),
          TileName(name, chosen: chosen),
        ],
      ),
    );
  }
}

class _Busy extends StatelessWidget {
  const _Busy(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.square(
      dimension: 24,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
    ),
  );
}

/// The user's own photo, before all other backgrounds. Its [words] say what a tap does:
/// add one, go back to the one that was added, or take another.
class OwnPhotoTile extends StatelessWidget {
  const OwnPhotoTile({
    super.key,
    required this.words,
    required this.photo,
    required this.chosen,
    required this.onTap,
    this.label,
    this.busy = false,
  });
  final String words;

  /// What a screen reader says, where [words] are too few for it.
  final String? label;

  /// Null until one has been picked.
  final Scenery? photo;
  final bool chosen, busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final photo = this.photo;
    final text = Text(
      words,
      textAlign: TextAlign.center,
      style: body(12.5, weight: 700, color: tone.ink, height: 1.3),
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
    );
    return Pressable(
      label: label ?? words,
      selected: chosen,
      onTap: onTap,
      child: Raised(
        chosen: chosen,
        child: ColoredBox(
          color: tone.ground,
          child: photo == null
              ? Padding(
                  padding: const EdgeInsets.all(5),
                  // Made smaller, never cut off, where there is little room.
                  child: LayoutBuilder(
                    builder: (_, box) => FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: box.maxWidth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox.square(
                              dimension: 30,
                              child: busy
                                  ? _Busy(tone.accent)
                                  : Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 28,
                                      color: tone.accent,
                                    ),
                            ),
                            const SizedBox(height: 2),
                            text,
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Thumbnail(photo),
                          if (busy)
                            const _Busy(Colors.white)
                          else if (chosen)
                            const Center(
                              child: Icon(
                                Icons.cached,
                                size: 26,
                                color: Colors.white,
                                shadows: [
                                  Shadow(color: Color(0x99000000), blurRadius: 10),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    // One line, so that most of the tile is left to the photo.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                      child: FittedBox(fit: BoxFit.scaleDown, child: text),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The name under something to choose.
class TileName extends StatelessWidget {
  const TileName(this.name, {super.key, required this.chosen});
  final String name;
  final bool chosen;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: body(
        12,
        weight: chosen ? 700 : 500,
        color: chosen ? tone.ink : tone.faded,
        height: 1.4,
      ),
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
    );
  }
}

/// The outline of a picture of [format], small.
class FormatShape extends StatelessWidget {
  const FormatShape(this.format, {super.key, required this.on});
  final PosterFormat format;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final size = switch (format) {
      PosterFormat.post => const Size(18, 22),
      PosterFormat.square => const Size(20, 20),
      PosterFormat.story => const Size(14, 25),
    };
    return SizedBox.square(
      dimension: 26,
      child: Center(
        child: Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: on ? tone.accent : tone.faded, width: 2.2),
          ),
        ),
      ),
    );
  }
}

/// A tool among the others: its icon with its name under it.
class ToolMark extends StatelessWidget {
  const ToolMark({
    super.key,
    required this.icon,
    required this.name,
    required this.onTap,
    this.label,
    this.strong = false,
    this.busy = false,
  });
  final IconData icon;
  final String name;

  /// What a screen reader says, where the [name] is too short for it.
  final String? label;
  final VoidCallback? onTap;

  /// Whether it stands out from the others.
  final bool strong, busy;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return Pressable(
      label: label ?? name,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 28,
              child: busy
                  ? _Busy(tone.accent)
                  : Icon(icon, size: 27, color: strong ? tone.accent : tone.ink),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name,
                style: body(13, weight: strong ? 700 : 600, color: tone.ink, height: 1.4),
                // Five of them share the width; so all stay equally large.
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A slider that says what it changes, and how much there is of it.
class NamedSlider extends StatelessWidget {
  const NamedSlider({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.max,
    this.min = 0,
    required this.onChanged,
  });
  final IconData icon;
  final String label;
  final double value, min, max;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    return Row(
      children: [
        Icon(icon, size: 19, color: tone.faded),
        const SizedBox(width: 6),
        Text(
          label,
          style: body(12.5, weight: 600, color: tone.ink, height: 1.4),
          textScaler: scaler,
        ),
        Expanded(
          child: SizedBox(
            height: 48,
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              semanticFormatterCallback: (value) => '$label ${(value * 100).round()}%',
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            '${(value * 100).round()}%',
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: body(12, weight: 600, color: tone.faded, height: 1.4),
            textScaler: scaler,
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}

/// A small slider with an icon before it.
class IconSlider extends StatelessWidget {
  const IconSlider({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.max,
    this.min = 0,
    required this.onChanged,
  });
  final IconData icon;
  final String label;
  final double value, min, max;

  /// Null while there is nothing to change.
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: Tone.of(context).faded),
      Expanded(
        child: SizedBox(
          height: 48,
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            // The names are left out for the sake of a longer track.
            padding: const EdgeInsets.symmetric(horizontal: 12),
            semanticFormatterCallback: (value) => '$label ${(value * 100).round()}%',
            onChanged: onChanged,
          ),
        ),
      ),
    ],
  );
}

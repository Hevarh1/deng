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

/// A choice between words, underlined by a stroke that slides to it.
class StrokeTabs extends StatelessWidget {
  const StrokeTabs({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.labels,
    this.icons,
  });
  final int selected;
  final ValueChanged<int> onSelected;
  final List<String> labels;
  final List<IconData>? icons;

  @override
  Widget build(BuildContext context) {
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
                    constraints: BoxConstraints(minHeight: icons == null ? 48 : 58),
                    padding: const EdgeInsets.fromLTRB(3, 0, 3, 6),
                    alignment: Alignment.center,
                    child: TweenAnimationBuilder(
                      tween: Tween<double>(end: i == selected ? 1 : 0),
                      duration: lasting(context, 280),
                      curve: Curves.easeOutCubic,
                      builder: (_, on, _) {
                        final color = Color.lerp(tone.faded, tone.ink, on)!;
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (icons case final icons?)
                                Icon(
                                  icons[i],
                                  size: 24,
                                  color: Color.lerp(tone.faded, tone.accent, on),
                                ),
                              Text(
                                text,
                                // The font's own weight axis, so it thickens smoothly.
                                style:
                                    body(
                                      icons == null ? 16 : 13,
                                      color: color,
                                      height: 1.4,
                                    ).copyWith(
                                      fontVariations: [
                                        FontVariation.weight(500 + 250 * on),
                                      ],
                                    ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedAlign(
              duration: lasting(context, 440),
              curve: const Cubic(.3, 1.35, .5, 1),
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
    this.icon,
    this.busy = false,
  });
  final String name;
  final bool chosen, busy;
  final VoidCallback? onTap;

  /// Null for the photo that is yet to be picked.
  final Scenery? scenery;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final scenery = this.scenery;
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
                  if (scenery == null)
                    ColoredBox(color: tone.accent)
                  else ...[
                    ColoredBox(color: tone.ground),
                    Thumbnail(scenery),
                  ],
                  if (busy)
                    Center(
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: scenery == null ? tone.onAccent : Colors.white,
                        ),
                      ),
                    )
                  else if (icon case final icon?)
                    Center(
                      child: Icon(
                        icon,
                        size: 28,
                        color: scenery == null ? tone.onAccent : Colors.white,
                        shadows: [
                          if (scenery != null)
                            const Shadow(color: Color(0x99000000), blurRadius: 10),
                        ],
                      ),
                    ),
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
  final ValueChanged<double> onChanged;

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
            semanticFormatterCallback: (value) => '$label ${(value * 100).round()}%',
            onChanged: onChanged,
          ),
        ),
      ),
    ],
  );
}

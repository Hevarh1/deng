import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Both fonts are variable, so the weight has to be set on the font's own axis.
TextStyle kufi(double size, {int weight = 600, Color? color}) =>
    _style('NotoKufiArabic', size, weight, color, 1.4);

TextStyle body(double size, {int weight = 400, Color? color, double height = 1.6}) =>
    _style('Vazirmatn', size, weight, color, height);

TextStyle _style(String family, double size, int weight, Color? color, double height) =>
    TextStyle(
      fontFamily: family,
      fontSize: size,
      height: height,
      color: color,
      letterSpacing: 0,
      fontWeight: FontWeight.values[weight ~/ 100 - 1],
      fontVariations: [FontVariation.weight(weight.toDouble())],
    );

/// Buttons, tabs and titles.
TextStyle label(double size, {int weight = 700, Color? color}) =>
    body(size, weight: weight, color: color, height: 1.4);

/// The few colours the app is made of.
@immutable
class Tone {
  const Tone({
    required this.ground,
    required this.ink,
    required this.faded,
    required this.accent,
    required this.share,
    required this.copy,
    required this.picture,
    required this.resume,
    required this.fresh,
    required this.delete,
    required this.grammar,
    this.deleteFill = const Color(0xFFC2182B),
    this.card = const Color(0xFFFFFAF2),
    this.onAccent = const Color(0xFFFFFFFF),
  });

  /// The app by day: sand, cream messages and orange.
  static const sand = Tone(
    ground: Color(0xFFF1E1CD),
    card: Color(0xFFFFFAF2),
    ink: Color(0xFF1C1613),
    faded: Color(0xFF6C5F54),
    accent: Color(0xFFD3410B),
    onAccent: Color(0xFFFFFFFF),
    share: Color(0xFF1B6E45),
    copy: Color(0xFF2A5FBE),
    picture: Color(0xFF8A3FB5),
    resume: Color(0xFFB83606),
    fresh: Color(0xFF0C6B77),
    delete: Color(0xFFC2182B),
    grammar: Color(0xFF7D5700),
  );

  /// The app while the phone is in dark mode.
  static const graphite = Tone(
    ground: Color(0xFF1A1B1E),
    card: Color(0xFF292B30),
    ink: Color(0xFFF6F3EE),
    faded: Color(0xFFA5A29D),
    accent: Color(0xFFFF6A4D),
    onAccent: Color(0xFF1A1B1E),
    share: Color(0xFF5FCB93),
    copy: Color(0xFF8AB4FF),
    picture: Color(0xFFD19BF5),
    resume: Color(0xFFFF8C4A),
    fresh: Color(0xFF4CC3D0),
    delete: Color(0xFFFF6078),
    grammar: Color(0xFFE6C04E),
    deleteFill: Color(0xFFD42A41),
  );

  static Tone of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? graphite : sand;

  final Color ground, ink, faded, accent;

  /// Messages, and what is written on [accent].
  final Color card, onAccent;

  /// What an action does, by its colour. Orange is always the voice: [accent] as a
  /// surface, and [resume] where an icon has to stand out from the ground.
  final Color share, copy, picture, resume, fresh, delete, grammar;

  /// The red of large surfaces, with white on it.
  final Color deleteFill;

  /// The soft round behind an icon of [color].
  static Color tint(Color color) => color.withValues(alpha: .14);

  bool get dark => ground.computeLuminance() < .3;
}

ThemeData kurdishTheme(Brightness brightness) {
  final tone = brightness == Brightness.dark ? Tone.graphite : Tone.sand;
  final scheme = ColorScheme.fromSeed(
    seedColor: Tone.sand.accent,
    brightness: brightness,
    primary: tone.accent,
    onPrimary: tone.onAccent,
    surface: tone.card,
    onSurface: tone.ink,
    onSurfaceVariant: tone.faded,
    outline: tone.faded.withValues(alpha: .4),
    error: tone.delete,
  );
  final button = ButtonStyle(
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
    textStyle: WidgetStatePropertyAll(label(17)),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: tone.ground,
    fontFamily: 'Vazirmatn',
    splashFactory: InkSparkle.splashFactory,
    filledButtonTheme: FilledButtonThemeData(style: button),
    textButtonTheme: TextButtonThemeData(
      style: button.copyWith(foregroundColor: WidgetStatePropertyAll(tone.ink)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tone.dark ? tone.card : tone.ground,
      titleTextStyle: label(22, weight: 800, color: tone.ink),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tone.card,
      hintStyle: body(17, color: tone.faded),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      activeTrackColor: tone.accent,
      inactiveTrackColor: tone.ink.withValues(alpha: .2),
      disabledActiveTrackColor: tone.ink.withValues(alpha: .14),
      disabledInactiveTrackColor: tone.ink.withValues(alpha: .1),
      thumbColor: tone.accent,
      overlayColor: tone.accent.withValues(alpha: .2),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: tone.accent,
      selectionColor: tone.accent.withValues(alpha: .3),
      selectionHandleColor: tone.accent,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: tone.ink,
      contentTextStyle: body(16, weight: 600, color: tone.ground),
      // Each tone's own accent is too close to its ink to be read there.
      actionTextColor: brightness == Brightness.dark
          ? const Color(0xFFB83606)
          : Tone.graphite.accent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
  );
}

/// Clear system bars, with icons that show up on [top] and [bottom].
SystemUiOverlayStyle systemBars(Tone top, [Tone? bottom]) {
  Brightness icons(Tone tone) => tone.dark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons(top),
    // iOS names the background instead.
    statusBarBrightness: top.dark ? Brightness.dark : Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons(bottom ?? top),
    systemNavigationBarContrastEnforced: false,
  );
}

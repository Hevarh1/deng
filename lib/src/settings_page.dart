import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dialect.dart';
import 'licences_page.dart';
import 'logo.dart';
import 'moves.dart';
import 'note_actions.dart' show IconRound;
import 'poster/studio_parts.dart' show Raised, TileName, lasting;
import 'privacy_page.dart';
import 'settings.dart';
import 'theme.dart';

/// How the app looks, the dialect, and what the app is.
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.dialect,
    required this.onDialect,
    this.onIntro,
  });
  final Dialect dialect;

  /// Null while the dialect can't be changed.
  final ValueChanged<Dialect>? onDialect;

  /// Lets the introduction begin again on the home screen, below this page. Null
  /// where there is none.
  final VoidCallback? onIntro;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late var _dialect = widget.dialect;

  Strings get _strings => _dialect.strings;

  void _choose(Dialect dialect) {
    if (dialect == _dialect) return;
    HapticFeedback.selectionClick();
    setState(() => _dialect = dialect);
    widget.onDialect!(dialect);
  }

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final parts = [
      _look(tone),
      _speech(tone),
      _about(tone),
      if (widget.onIntro != null) _intro(tone),
      _privacy(tone),
      _licences(tone),
    ];
    return AnnotatedRegion(
      value: systemBars(tone),
      child: Directionality(
        textDirection: _dialect.direction,
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                PageHeader(title: _strings.settings, back: _strings.back),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      22,
                      8,
                      22,
                      28 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      for (final (i, part) in parts.indexed)
                        Appear(
                          after: Duration(milliseconds: 60 + 55 * i),
                          from: const Offset(0, 26),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: part,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(String text, Tone tone) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
    child: Semantics(
      header: true,
      child: Text(text, style: label(16, color: tone.ink)),
    ),
  );

  Widget _look(Tone tone) {
    final settings = SettingsScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title(_strings.appearance, tone),
        SizedBox(
          height: 172,
          child: Row(
            children: [
              for (final (i, (mode, name)) in [
                (ThemeMode.system, _strings.likePhone),
                (ThemeMode.light, _strings.lightMode),
                (ThemeMode.dark, _strings.darkMode),
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: Pressable(
                    label: name,
                    selected: settings.theme == mode,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      settings.theme = mode;
                    },
                    child: Column(
                      children: [
                        Expanded(
                          child: Raised(
                            chosen: settings.theme == mode,
                            corner: 18,
                            child: CustomPaint(
                              painter: _SmallHome(
                                mode,
                                _dialect.direction,
                                tone.ink.withValues(alpha: .16),
                                settings.theme == mode ? 16 : 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        TileName(name, chosen: settings.theme == mode),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _speech(Tone tone) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _title(_strings.dialect, tone),
      Row(
        children: [
          for (final dialect in Dialect.values) ...[
            if (dialect.index > 0) const SizedBox(width: 10),
            Expanded(
              child: Pressable(
                label: dialect.label,
                selected: dialect == _dialect,
                onTap: widget.onDialect == null ? null : () => _choose(dialect),
                child: AnimatedContainer(
                  duration: lasting(context, 240),
                  curve: Curves.easeOutCubic,
                  constraints: const BoxConstraints(minHeight: 56),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: dialect == _dialect ? tone.ink : tone.card,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    dialect.label,
                    style: label(17, color: dialect == _dialect ? tone.ground : tone.ink),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
        child: Text(
          _strings.dialectHelp,
          style: body(14, weight: 500, color: tone.faded, height: 1.6),
        ),
      ),
    ],
  );

  Widget _about(Tone tone) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _title(_strings.about, tone),
      DecoratedBox(
        decoration: BoxDecoration(
          color: tone.card,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Semantics(
                    label: _strings.appName,
                    child: LogoWord(height: 58, ink: tone.ink, ground: tone.card),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '${_strings.version} \u2068$appVersion\u2069',
                      textAlign: TextAlign.end,
                      style: body(14, weight: 600, color: tone.faded, height: 1.4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _strings.aboutText,
                style: body(16, weight: 500, color: tone.ink, height: 1.7),
              ),
              const SizedBox(height: 10),
              for (final (icon, color, text) in [
                (Icons.airplanemode_active_rounded, tone.copy, _strings.worksOffline),
                (Icons.lock_outline_rounded, tone.share, _strings.staysHere),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      IconRound(icon, color: color),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          text,
                          style: body(15, weight: 600, color: tone.ink, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _intro(Tone tone) => Pressable(
    label: _strings.showIntro,
    onTap: () {
      // It is there before this page has gone back into its button.
      widget.onIntro!();
      Navigator.maybePop(context);
    },
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: tone.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(_strings.showIntro, style: label(16, color: tone.ink)),
            ),
            const SizedBox(width: 10),
            Icon(Icons.replay_rounded, size: 21, color: tone.faded),
          ],
        ),
      ),
    ),
  );

  Widget _privacy(Tone tone) => Builder(
    builder: (context) => Pressable(
      label: _strings.privacy,
      onTap: () =>
          reveal<void>(context, PrivacyPage(dialect: _dialect), color: tone.card),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone.card,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(_strings.privacy, style: label(16, color: tone.ink)),
              ),
              const SizedBox(width: 10),
              Icon(Icons.arrow_forward_rounded, size: 21, color: tone.faded),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _licences(Tone tone) => Builder(
    builder: (context) => Pressable(
      label: '${_strings.licences}. ${_strings.licencesHelp}',
      onTap: () => reveal<void>(
        context,
        LicencesPage(dialect: _dialect),
        // The colour it already has: it opens, it does not flash.
        color: tone.card,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone.card,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_strings.licences, style: label(16, color: tone.ink)),
                    Text(
                      _strings.licencesHelp,
                      style: body(14, weight: 500, color: tone.faded, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.arrow_forward_rounded, size: 21, color: tone.faded),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The way back and the name of a page.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, required this.back});
  final String title, back;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 10),
          Pressable(
            label: back,
            onTap: () => Navigator.maybePop(context),
            child: SizedBox.square(
              dimension: 48,
              child: Icon(Icons.arrow_back_rounded, size: 25, color: tone.ink),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              header: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(title, style: label(22, color: tone.ink)),
              ),
            ),
          ),
          const SizedBox(width: 22),
        ],
      ),
    );
  }
}

/// The home screen, small, as it looks in one theme; in both for the phone's own.
class _SmallHome extends CustomPainter {
  const _SmallHome(this.mode, this.direction, this.edge, this.corner);
  final Color edge;
  final double corner;
  final ThemeMode mode;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (mode != ThemeMode.dark) _home(canvas, size, Tone.sand);
    if (mode == ThemeMode.light) return _edge(canvas, size);
    canvas.save();
    if (mode == ThemeMode.system) {
      canvas.clipPath(
        Path()
          ..moveTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
      );
    }
    _home(canvas, size, Tone.graphite);
    canvas.restore();
    _edge(canvas, size);
  }

  /// So that it stands out from a page of its own colour.
  void _edge(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius((Offset.zero & size).deflate(.75), Radius.circular(corner)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = edge,
  );

  void _home(Canvas canvas, Size size, Tone tone) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = tone.ground);
    // Drawn from left to right, and turned round for the other direction.
    canvas.save();
    if (direction == TextDirection.rtl) canvas.translate(w, 0);
    if (direction == TextDirection.rtl) canvas.scale(-1, 1);
    void bar(double x, double y, double width, double height, Color color) =>
        canvas.drawRRect(
          RRect.fromLTRBR(
            w * x,
            h * y,
            w * (x + width),
            h * (y + height),
            Radius.circular(h * height / 2),
          ),
          Paint()..color = color,
        );
    bar(.12, .1, .3, .05, tone.ink);
    for (final (y, tall, lines) in const [(.21, .16, 1), (.4, .23, 2)]) {
      canvas.drawRRect(
        RRect.fromLTRBR(w * .1, h * y, w * .9, h * (y + tall), Radius.circular(w * .08)),
        Paint()..color = tone.card,
      );
      for (var i = 0; i < lines; i++) {
        bar(.18, y + .055 + i * .065, i == 0 ? .56 : .4, .026, tone.ink);
      }
      for (var i = 0; i < 6; i++) {
        final tallest = .012 + .02 * (i * 5 % 4) / 3;
        bar(.62 + i * .035, y + tall - .045 - tallest / 2, .014, tallest, tone.accent);
      }
    }
    canvas
      ..restore()
      ..drawCircle(Offset(w / 2, h * .82), w * .115, Paint()..color = tone.accent);
  }

  @override
  bool shouldRepaint(_SmallHome old) =>
      old.mode != mode ||
      old.direction != direction ||
      old.edge != edge ||
      old.corner != corner;
}

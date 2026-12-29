import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';

import 'springs.dart';
import 'theme.dart';

/// Brings [child] in with a small rise, and takes it away again. It is gone, not
/// just unseen, when it is not [shown].
class Appear extends StatefulWidget {
  const Appear({
    super.key,
    this.shown = true,
    this.after = Duration.zero,
    this.from = const Offset(0, 26),
    required this.child,
  });
  final bool shown;
  final Duration after;

  /// Where it comes from, in pixels; across is towards the end of the line.
  final Offset from;
  final Widget child;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  final _here = Spring(0);
  late final Motion _motion;
  late var _wait = widget.after.inMicroseconds / 1e6;

  @override
  void initState() {
    super.initState();
    _motion = Motion(
      this,
      [_here],
      work: (seconds) {
        if (_wait <= 0 || !widget.shown) return false;
        _wait -= seconds;
        if (_wait <= 0 || _motion.still) _here.to = 1;
        return true;
      },
    );
    if (widget.shown) _come();
  }

  void _come() => _wait > 0 ? _motion.wake() : _motion.send(_here, 1, feel: Feel.calm);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion.still = MediaQuery.disableAnimationsOf(context);
    if (_motion.still && widget.shown) {
      _wait = 0;
      _here.jump(1);
    }
  }

  @override
  void didUpdateWidget(Appear old) {
    super.didUpdateWidget(old);
    if (old.shown == widget.shown) return;
    if (!widget.shown) return _motion.send(_here, 0, feel: Feel.quick);
    if (_here.x == 0) _wait = widget.after.inMicroseconds / 1e6;
    _come();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final across = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return ListenableBuilder(
      listenable: _motion,
      builder: (_, child) {
        if (_here.x == 0 && !widget.shown) return const SizedBox.shrink();
        final left = 1 - _here.x;
        return IgnorePointer(
          ignoring: !widget.shown,
          child: ExcludeSemantics(
            excluding: !widget.shown,
            child: Opacity(
              opacity: _here.share,
              child: Transform.translate(
                offset: Offset(widget.from.dx * across * left, widget.from.dy * left),
                child: child,
              ),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Gives a little under the finger, and comes back.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.selected,
  });
  final VoidCallback? onTap;
  final Widget child;

  /// What a screen reader says, if [child] does not say it.
  final String? label;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  final _down = Spring(0, feel: Feel.soft);
  late final _on = Spring(widget.onTap == null ? 0 : 1);
  late final Motion _motion;

  @override
  void initState() {
    super.initState();
    _motion = Motion(this, [_down, _on]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion.still = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(Pressable old) {
    super.didUpdateWidget(old);
    _motion.send(_on, widget.onTap == null ? 0 : 1);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _press(double down) => _motion.send(_down, down);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    label: widget.label,
    selected: widget.selected,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: widget.onTap == null ? null : (_) => _press(1),
      onTapUp: (_) => _press(0),
      onTapCancel: () => _press(0),
      child: ListenableBuilder(
        listenable: _motion,
        builder: (_, child) => Transform.scale(
          scale: 1 - .07 * _down.x,
          child: Opacity(opacity: .4 + .6 * _on.share, child: child),
        ),
        child: widget.child,
      ),
    ),
  );
}

/// The one of two choices that is on, as a word. A tap changes to the other one.
class SwapWord extends StatelessWidget {
  const SwapWord(
    this.text, {
    super.key,
    required this.onTap,
    required this.ink,
    required this.mark,
  });
  final String text;
  final VoidCallback? onTap;
  final Color ink, mark;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              transitionBuilder: (child, on) => FadeTransition(
                opacity: on,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, .5),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(parent: on, curve: Curves.easeOutCubic)),
                  child: child,
                ),
              ),
              child: Text(
                text,
                key: ValueKey(text),
                style: body(15.5, weight: 600, color: ink, height: 1.4),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.swap_horiz_rounded, size: 17, color: mark),
          ],
        ),
      ),
    ),
  );
}

/// Knows where a few things on the screen are, so that they can glide to their
/// new places when the list they are in changes.
class Places {
  final _things = <_RenderGlide>{};
  var changing = false;

  /// Call just before the change.
  void hold() {
    for (final thing in _things) {
      thing.hold();
    }
    changing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => changing = false);
  }
}

class Glide extends StatefulWidget {
  const Glide({
    super.key,
    required this.places,
    this.arrives = true,
    required this.child,
  });
  final Places places;

  /// Whether it comes in softly when it is new.
  final bool arrives;
  final Widget child;

  @override
  State<Glide> createState() => _GlideState();
}

class _GlideState extends State<Glide> with SingleTickerProviderStateMixin {
  final _x = Spring(0, grain: .1), _y = Spring(0, grain: .1);
  late final _here = Spring(widget.arrives && widget.places.changing ? 0 : 1);
  late final Motion _motion;

  @override
  void initState() {
    super.initState();
    _motion = Motion(this, [_x, _y, _here]);
    _motion.send(_here, 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion.still = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GlideBox(this, child: widget.child);
}

class _GlideBox extends SingleChildRenderObjectWidget {
  const _GlideBox(this.state, {super.child});
  final _GlideState state;

  @override
  _RenderGlide createRenderObject(BuildContext context) => _RenderGlide(state);
}

class _RenderGlide extends RenderProxyBox {
  _RenderGlide(this.state);
  final _GlideState state;
  Offset? _from;

  Offset get _shift => Offset(state._x.x, state._y.x + 22 * (1 - state._here.x));

  void hold() {
    if (!attached || !hasSize) return;
    _from = localToGlobal(Offset.zero) + _shift;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    state.widget.places._things.add(this);
    state._motion.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    state._motion.removeListener(markNeedsPaint);
    state.widget.places._things.remove(this);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_from case final from?) {
      _from = null;
      final by = from - localToGlobal(Offset.zero);
      // From further away than this it would only be a blur.
      if (by.distance > .5 && by.distance < 900 && !state._motion.still) {
        state._x.x = by.dx;
        state._y.x = by.dy;
        state._motion.wake();
      }
    }
    final share = state._here.share;
    if (share == 1) return super.paint(context, offset + _shift);
    layer = context.pushOpacity(
      offset + _shift,
      (share * 255).round(),
      super.paint,
      oldLayer: layer as OpacityLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_shift.dx, _shift.dy, 0, 1);
}

/// An icon that turns into another one.
class MorphIcon extends StatelessWidget {
  const MorphIcon(this.icon, {super.key, required this.size, required this.color});
  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 380),
    switchInCurve: const Interval(.3, 1, curve: Curves.easeOutBack),
    switchOutCurve: const Interval(.5, 1, curve: Curves.easeIn),
    transitionBuilder: (child, animation) => ScaleTransition(
      scale: animation,
      child: RotationTransition(
        turns: Tween<double>(begin: -.2, end: 0).animate(animation),
        child: child,
      ),
    ),
    child: Icon(icon, key: ValueKey(icon), size: size, color: color),
  );
}

/// A choice between words. A line under the chosen one stretches over to the next.
class GlideTabs extends StatefulWidget {
  const GlideTabs({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.labels,
    required this.ink,
    required this.mark,
    this.icons,
  });
  final int selected;
  final ValueChanged<int>? onSelected;
  final List<String> labels;
  final List<IconData>? icons;
  final Color ink, mark;

  @override
  State<GlideTabs> createState() => _GlideTabsState();
}

class _GlideTabsState extends State<GlideTabs> with SingleTickerProviderStateMixin {
  // The end of the line in front is quicker than the one behind.
  late final _first = Spring(widget.selected.toDouble());
  late final _last = Spring(widget.selected.toDouble());
  late final Motion _motion;

  @override
  void initState() {
    super.initState();
    _motion = Motion(this, [_first, _last]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion.still = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(GlideTabs old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    final to = widget.selected.toDouble(), on = to > _first.to;
    _motion
      ..send(_first, to, feel: on ? Feel.calm : Feel.soft)
      ..send(_last, to, feel: on ? Feel.soft : Feel.calm);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  double get _room => widget.icons == null ? 4 : 0;

  TextStyle _style(double on) {
    final color = widget.ink.withValues(alpha: widget.ink.a * (.7 + .3 * on));
    return body(widget.icons == null ? 16 : 14, color: color, height: 1.4)
    // The font's own weight axis, so it thickens smoothly.
    .copyWith(fontVariations: [FontVariation.weight(450 + 300 * on)]);
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final widths = [
      for (final text in widget.labels)
        () {
          final painter = TextPainter(
            text: TextSpan(text: text, style: _style(1)),
            textDirection: TextDirection.ltr,
            textScaler: scaler,
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        }(),
    ];
    // A longer word gets more of the line; below icons they stand evenly.
    final cells = [
      for (final width in widths)
        widget.icons == null ? ((width + 2 * _room) * 10).round() : 1,
    ];
    return ListenableBuilder(
      listenable: _motion,
      builder: (_, _) => CustomPaint(
        painter: _LinePainter(
          from: _first.x,
          to: _last.x,
          widths: widths,
          cells: cells,
          color: widget.mark,
          back: Directionality.of(context) == TextDirection.rtl,
          below: widget.icons == null ? 15 : 24,
          room: _room,
        ),
        child: Row(
          children: [
            for (final (i, text) in widget.labels.indexed)
              Expanded(
                flex: cells[i],
                child: Pressable(
                  selected: i == widget.selected,
                  onTap: widget.onSelected == null ? null : () => widget.onSelected!(i),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: _word(
                      i,
                      text,
                      (1 - ((_first.x + _last.x) / 2 - i).abs()).clamp(0.0, 1.0),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _word(int i, String text, double on) => Column(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (widget.icons case final icons?)
        Icon(icons[i], size: 24, color: _style(on).color),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: _room),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(text, style: _style(on)),
        ),
      ),
    ],
  );
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.from,
    required this.to,
    required this.widths,
    required this.cells,
    required this.color,
    required this.back,
    required this.below,
    required this.room,
  });
  final double from, to, below;

  /// Beside each word, so that two never touch.
  final double room;
  final List<double> widths;

  /// How the line is shared out between them.
  final List<int> cells;
  final Color color;
  final bool back;

  @override
  void paint(Canvas canvas, Size size) {
    final all = cells.fold(0, (sum, cell) => sum + cell);
    double wide(int i) => size.width * cells[i] / all;
    double middle(int i) =>
        [for (var j = 0; j < i; j++) wide(j)].fold(wide(i) / 2, (a, b) => a + b);
    double word(int i) => min(wide(i) - 2 * room, widths[i]);
    double end(double at, int side) {
      final i = at.floor().clamp(0, widths.length - 1);
      final next = min(i + 1, widths.length - 1);
      final share = (at - i).clamp(0.0, 1.0);
      return mix(middle(i), middle(next), share) +
          side * mix(word(i), word(next), share) / 2;
    }

    var left = end(min(from, to), -1), right = end(max(from, to), 1);
    if (back) (left, right) = (size.width - right, size.width - left);
    canvas.drawRRect(
      RRect.fromLTRBR(
        left,
        size.height / 2 + below,
        right,
        size.height / 2 + below + 2.5,
        const Radius.circular(2),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) => true;
}

/// Where the widget that [context] belongs to is on the screen.
Rect? placeOf(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  return box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
}

/// Opens [page] out of whatever was tapped, and lets it shrink back into it. It
/// starts in the [color] of what was tapped, so that it stands out from the page it
/// grows over, which goes darker behind it.
Future<T?> reveal<T>(BuildContext tapped, Widget page, {required Color color}) =>
    Navigator.of(tapped).push<T>(_Reveal(placeOf(tapped), page, color));

class _Reveal<T> extends PageRouteBuilder<T> {
  _Reveal(this.origin, Widget page, this.color)
    : super(
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (context, animation, _, child) =>
            MediaQuery.disableAnimationsOf(context)
            ? child
            : CustomPaint(
                painter: _SheetShade(animation, origin),
                // It melts out of what was tapped, and back into it.
                child: FadeTransition(
                  opacity: animation.drive(CurveTween(curve: const Interval(0, .16))),
                  child: ClipPath(
                    clipper: _SheetClipper(animation, origin),
                    child: CustomPaint(
                      foregroundPainter: _SheetColor(animation, color),
                      child: child,
                    ),
                  ),
                ),
              ),
      );
  final Rect? origin;
  final Color color;

  // It goes back from wherever it is, at the speed it has.
  @override
  Simulation createSimulation({required bool forward}) => SpringSimulation(
    SpringDescription.withDurationAndBounce(
      duration: Duration(milliseconds: (Feel.calm.time * 1000).round()),
    ),
    controller!.value,
    forward ? 1 : 0,
    controller!.velocity,
    snapToEnd: true,
  );
}

/// How much of the screen a page has that is [open] this far.
RRect _sheet(Size size, Rect? origin, double open) {
  final whole = Offset.zero & size;
  final from = origin ?? Rect.fromCenter(center: whole.center, width: 60, height: 60);
  return RRect.fromRectAndRadius(
    Rect.lerp(from, whole, open)!,
    Radius.circular(mix(26, 40, open)),
  );
}

class _SheetClipper extends CustomClipper<Path> {
  _SheetClipper(this.open, this.origin) : super(reclip: open);
  final Animation<double> open;
  final Rect? origin;

  @override
  Path getClip(Size size) => open.value >= 1
      ? (Path()..addRect(Offset.zero & size))
      : (Path()..addRRect(_sheet(size, origin, open.value)));

  @override
  bool shouldReclip(_SheetClipper old) => old.open != open || old.origin != origin;
}

/// Darkens what is behind the page, and gives the page a shadow on it.
class _SheetShade extends CustomPainter {
  _SheetShade(this.open, this.origin) : super(repaint: open);
  final Animation<double> open;
  final Rect? origin;

  @override
  void paint(Canvas canvas, Size size) {
    if (open.value >= 1) return;
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()..color = Color.fromRGBO(0, 0, 0, .42 * ramp(open.value, 0, .5)),
      )
      ..drawRRect(
        _sheet(size, origin, open.value).shift(const Offset(0, 6)),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, .35 * ramp(open.value, 0, .2))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
  }

  @override
  bool shouldRepaint(_SheetShade old) => old.open != open || old.origin != origin;
}

/// The colour that the page comes out of.
class _SheetColor extends CustomPainter {
  _SheetColor(this.open, this.color) : super(repaint: open);
  final Animation<double> open;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final left = 1 - ramp(open.value, .35, .92);
    if (left <= 0) return;
    canvas.drawRect(Offset.zero & size, Paint()..color = color.withValues(alpha: left));
  }

  @override
  bool shouldRepaint(_SheetColor old) => old.open != open || old.color != color;
}

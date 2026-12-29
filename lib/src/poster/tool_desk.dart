import 'package:flutter/material.dart';

import '../moves.dart';
import '../springs.dart';
import '../theme.dart';

/// The place under the picture. It holds the tools, and in that same place the choices
/// of the [tool] that is open, which rise over them. It keeps its [height], so that the
/// picture stays where it is.
class ToolDesk extends StatefulWidget {
  const ToolDesk({
    super.key,
    required this.height,
    required this.tools,
    required this.tool,
  });
  final double height;
  final Widget tools;

  /// The choices of the open tool; null while none is.
  final Widget? tool;

  @override
  State<ToolDesk> createState() => _ToolDeskState();
}

class _ToolDeskState extends State<ToolDesk> with SingleTickerProviderStateMixin {
  late final _open = Spring(widget.tool == null ? 0 : 1);
  late final Motion _motion;

  /// Still seen while it goes down.
  late Widget? _last = widget.tool;

  @override
  void initState() {
    super.initState();
    _motion = Motion(this, [_open]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion.still = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(ToolDesk old) {
    super.didUpdateWidget(old);
    final open = widget.tool != null;
    if (open) _last = widget.tool;
    if (_motion.still) _open.jump(open ? 1 : 0);
    _motion.send(_open, open ? 1 : 0, feel: open ? Feel.calm : Feel.quick);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final open = widget.tool != null;
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: tone.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: tone.dark ? .36 : .1),
            blurRadius: 22,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: _last,
    );
    return SizedBox(
      height: widget.height,
      child: ListenableBuilder(
        listenable: _motion,
        builder: (_, _) {
          final t = _open.share;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (!open || t < 1)
                IgnorePointer(
                  ignoring: open,
                  child: ExcludeSemantics(
                    excluding: open,
                    child: Opacity(
                      opacity: 1 - ramp(t, 0, .7),
                      child: Transform.translate(
                        offset: Offset(0, 14 * t),
                        child: widget.tools,
                      ),
                    ),
                  ),
                ),
              if (open || t > 0)
                IgnorePointer(
                  ignoring: !open,
                  child: ExcludeSemantics(
                    excluding: !open,
                    child: Transform.translate(
                      offset: Offset(0, widget.height * (1 - t)),
                      child: card,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The top of an open tool: its parts or its name, and the way back.
class ToolHead extends StatelessWidget {
  const ToolHead({
    super.key,
    required this.child,
    required this.done,
    required this.onDone,
  });

  /// For a tool that has no parts.
  ToolHead.named(String name, {super.key, required this.done, required this.onDone})
    : child = _Name(name);
  final Widget child;
  final String done;
  final VoidCallback onDone;

  static const height = 48.0;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return Container(
      height: height,
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: Row(
        children: [
          Expanded(child: child),
          const SizedBox(width: 4),
          Pressable(
            label: done,
            onTap: onDone,
            child: SizedBox.square(
              dimension: height,
              child: Center(
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: tone.ink, shape: BoxShape.circle),
                  child: Icon(Icons.check, size: 24, color: tone.card),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name(this.name);
  final String name;

  @override
  Widget build(BuildContext context) => Container(
    height: ToolHead.height,
    alignment: AlignmentDirectional.centerStart,
    padding: const EdgeInsets.symmetric(horizontal: 22),
    child: Text(
      name,
      maxLines: 1,
      style: label(16, weight: 800, color: Tone.of(context).ink),
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
    ),
  );
}

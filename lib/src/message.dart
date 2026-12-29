import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'dialect.dart';
import 'moves.dart';
import 'notes.dart';
import 'springs.dart';
import 'tape.dart';
import 'theme.dart';

/// The shape and the measures of a message, small in the list and large when it
/// is open.
abstract final class Message {
  static const edge = 22.0, top = 13.0, side = 18.0, lines = 2;

  /// Between two messages.
  static const gap = 8.0;
  static const bigTop = 18.0, bigSide = 22.0;

  static double sizeOf(Size screen) => screen.width < 350 ? 22 : 26;

  static TextStyle small(Color ink) => body(16.5, weight: 500, color: ink, height: 1.55);
  static TextStyle big(Color ink, Size screen) =>
      body(sizeOf(screen), weight: 600, color: ink, height: 1.68);
  static TextStyle clock(Color color, [double size = 13, int weight = 600]) => body(
    size,
    weight: weight,
    color: color,
    height: 1.4,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// The time of day says less than the length of the voice, and is quieter.
  static TextStyle time(Color color, [double size = 12]) => clock(color, size, 500);

  /// Between the wave and its length.
  static const beside = 8.0;

  /// All messages are as wide as the screen allows, and start at the same edge.
  static double width(Size screen) => screen.width - 2 * edge;

  static BorderRadiusDirectional corners([double open = 0]) {
    final round = Radius.circular(mix(22, 28, open));
    return BorderRadiusDirectional.only(
      topStart: Radius.circular(mix(5, 6, open)),
      topEnd: round,
      bottomStart: round,
      bottomEnd: round,
    );
  }
}

/// The text of a message as it stands in the list, from its own side of the line.
class MessageText extends StatelessWidget {
  const MessageText(this.text, {super.key, required this.dialect});
  final String text;
  final Dialect dialect;

  @override
  Widget build(BuildContext context) => Text(
    text.trim(),
    maxLines: Message.lines,
    overflow: TextOverflow.ellipsis,
    textDirection: dialect.direction,
    style: Message.small(Tone.of(context).ink),
  );
}

/// How long the voice of a note is, beside its wave.
class NoteLength extends StatelessWidget {
  const NoteLength(this.length, {super.key, required this.strings, required this.style});
  final Duration length;
  final Strings strings;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final shown = lengthOf(length);
    return Text(
      shown,
      semanticsLabel: strings.voiceLength.replaceFirst('{n}', shown),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
      style: style,
    );
  }
}

/// The time of day a note was made.
class NoteTime extends StatelessWidget {
  const NoteTime(this.time, {super.key, required this.dialect, required this.style});
  final DateTime time;
  final Dialect dialect;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text(
    clockOf(time, dialect),
    semanticsLabel: spokenClockOf(time, dialect),
    textDirection: dialect.direction,
    textScaler: TextScaler.noScaling,
    style: style,
  );
}

/// One note in the list. It can be opened, swiped to one side to delete it and to
/// the other to share it, and chosen together with others.
class MessageRow extends StatefulWidget {
  const MessageRow({
    super.key,
    required this.note,
    required this.strings,
    required this.facing,
    required this.hidden,
    required this.picking,
    required this.chosen,
    required this.sweep,
    required this.leaves,
    required this.places,
    required this.onPlace,
    required this.onTap,
    required this.onHold,
    required this.onDelete,
    required this.onShare,
  });
  final Note note;
  final Strings strings;

  /// The dialect the list is shown in, which the one in use can be ahead of.
  final Dialect facing;

  /// Whether it is open, or on its way: then only its place is kept.
  final bool hidden;

  /// Whether notes are being chosen, and this is one of them.
  final bool picking, chosen;

  /// The going away of many notes together, and at what part of it this one goes.
  final Animation<double> sweep;
  final double? leaves;
  final Places places;

  /// Tells where to find the message, and that it is gone with null.
  final void Function(RenderBox? message) onPlace;
  final VoidCallback onTap, onHold, onDelete;
  final void Function(BuildContext context) onShare;

  /// How far it is pulled aside before letting go does something.
  static const far = 88.0;

  /// How long one of many takes to go, as a part of the whole.
  static const going = .5;

  /// The room a check mark takes beside the message.
  static const check = 40.0;

  @override
  State<MessageRow> createState() => _MessageRowState();
}

class _MessageRowState extends State<MessageRow> with TickerProviderStateMixin {
  final _down = Spring(0, feel: Feel.soft);

  /// How far it is pulled aside, towards the end of the line, and whether that is
  /// far enough.
  final _pull = Spring(0, feel: Feel.soft, grain: .1);
  final _far = Spring(0, feel: Feel.soft);
  late final _pick = Spring(widget.picking ? 1 : 0, feel: Feel.soft);
  late final _on = Spring(widget.chosen ? 1 : 0, feel: Feel.soft);
  late final Motion _motion;
  late final AnimationController _ripple;
  final _message = GlobalKey();
  var _pulled = 0.0;
  var _deleting = false;

  double get _width => Message.width(MediaQuery.sizeOf(context));

  /// Which way the line goes on the screen.
  double get _way => Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  @override
  void initState() {
    super.initState();
    _motion = Motion(this, [_down, _pull, _far, _pick, _on])..addListener(_onMove);
    _ripple = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onPlace(_message.currentContext?.findRenderObject() as RenderBox?);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion.still = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(MessageRow old) {
    super.didUpdateWidget(old);
    _motion
      ..send(_pick, widget.picking ? 1 : 0)
      ..send(_on, widget.chosen ? 1 : 0);
  }

  @override
  void dispose() {
    if (_deleting) {
      // Let go of, but out of sight before it was quite gone.
      final delete = widget.onDelete;
      WidgetsBinding.instance.addPostFrameCallback((_) => delete());
    }
    widget.onPlace(null);
    _motion.dispose();
    _ripple.dispose();
    super.dispose();
  }

  void _onMove() {
    if (!_deleting || _pull.x > -_width) return;
    _deleting = false;
    widget.onDelete();
  }

  void _drag(DragUpdateDetails drag) {
    if (_deleting) return;
    _pulled += drag.delta.dx * _way;
    // Sharing leaves it where it is, so it only goes a little further than it must.
    const far = MessageRow.far;
    _pull.jump(_pulled <= far ? _pulled : far + (_pulled - far) * .3);
    final reached = _pull.x.abs() >= far;
    if (reached != (_far.to == 1)) HapticFeedback.mediumImpact();
    _motion
      ..send(_far, reached ? 1 : 0)
      ..wake();
  }

  void _letGo(double speed) {
    if (_deleting || _pull.x == 0) return;
    final side = _pull.x.sign;
    // A quick flick is enough, and one back takes it back.
    final does = _far.to == 1
        ? speed * side > -300
        : speed * side > 900 && _pull.x.abs() > 24;
    _pull.speed = speed;
    _motion.send(_far, 0);
    if (does && side < 0) {
      _deleting = true;
      _motion.send(_pull, -_width - 40, feel: Feel.calm);
    } else {
      _pull.to = 0;
      _pull.feel = Feel.soft;
      _motion.wake();
      if (does) widget.onShare(context);
    }
  }

  void _dragStart(DragStartDetails _) {
    if (!_deleting) _pulled = _pull.x;
  }

  void _dragEnd(DragEndDetails drag) => _letGo(drag.velocity.pixelsPerSecond.dx * _way);

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final going = widget.leaves != null;
    final swipes = !widget.picking && !widget.hidden && !going;
    return Glide(
      places: widget.places,
      child: Visibility.maintain(
        visible: !widget.hidden,
        child: IgnorePointer(
          ignoring: going,
          child: MergeSemantics(
            child: Semantics(
              button: true,
              selected: widget.picking ? widget.chosen : null,
              customSemanticsActions: {
                if (swipes) ...{
                  CustomSemanticsAction(label: widget.strings.share): () =>
                      widget.onShare(context),
                  CustomSemanticsAction(label: widget.strings.delete): widget.onDelete,
                },
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) {
                  _motion.send(_down, 1);
                  if (!_motion.still && !widget.picking) _ripple.forward(from: 0);
                },
                onTapUp: (_) => _motion.send(_down, 0),
                onTapCancel: () => _motion.send(_down, 0),
                onTap: widget.onTap,
                onLongPress: widget.onHold,
                onHorizontalDragStart: swipes ? _dragStart : null,
                onHorizontalDragUpdate: swipes ? _drag : null,
                onHorizontalDragEnd: swipes ? _dragEnd : null,
                onHorizontalDragCancel: swipes ? () => _letGo(0) : null,
                child: ListenableBuilder(
                  listenable: Listenable.merge([_motion, widget.sweep]),
                  builder: (context, child) => _moved(tone, child!),
                  child: _content(tone),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The message where it is now, with what comes out beside it.
  Widget _moved(Tone tone, Widget content) {
    final end = AlignmentDirectional.centerEnd.resolve(Directionality.of(context));
    final gone = switch (widget.leaves) {
      final at? => ramp(widget.sweep.value, at, at + MessageRow.going),
      null => 0.0,
    };
    final row = Stack(
      children: [
        if (_pull.x.abs() > 8) _uncovered(tone),
        if (_pick.x > 0) _check(tone),
        Transform.translate(
          offset: Offset(_pull.x * _way, 0),
          child: Transform.scale(
            // It gives way as a whole, so that no line breaks anew.
            scale: (1 - MessageRow.check / _width * _pick.x) * (1 - .03 * _down.x),
            alignment: end,
            child: DecoratedBox(
              decoration: BoxDecoration(
                // Those that stay behind step back.
                color: Color.lerp(
                  tone.card,
                  tone.ground,
                  .55 * _pick.share * (1 - _on.share),
                ),
                borderRadius: Message.corners(),
              ),
              child: content,
            ),
          ),
        ),
      ],
    );
    if (gone == 0) return row;
    return Opacity(
      opacity: 1 - gone,
      child: Transform.translate(
        offset: Offset(-70 * gone * _way, 0),
        child: Transform.scale(scale: 1 - .06 * gone, child: row),
      ),
    );
  }

  Widget _content(Tone tone) {
    final note = widget.note;
    return Container(
      key: _message,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(Message.side, Message.top, Message.side, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MessageText(note.text, dialect: note.dialect),
          const SizedBox(height: 5),
          SizedBox(height: 20, child: _foot(tone)),
        ],
      ),
    );
  }

  /// The voice and how long it is where the line starts, and the time of day
  /// where it ends. A typed note has only the time.
  Widget _foot(Tone tone) {
    final note = widget.note;
    Widget glides(Widget child) =>
        Glide(places: widget.places, arrives: false, child: child);
    return Row(
      children: [
        if (note.recorded case final voice?) ...[
          glides(
            VoiceStrip(
              voice: voice,
              accent: tone.accent,
              card: tone.card,
              touched: _ripple,
            ),
          ),
          if (note.length case final length?) ...[
            const SizedBox(width: Message.beside),
            glides(
              NoteLength(
                length,
                strings: widget.facing.strings,
                style: Message.clock(tone.faded),
              ),
            ),
          ],
        ],
        const Spacer(),
        glides(
          NoteTime(note.created, dialect: widget.facing, style: Message.time(tone.faded)),
        ),
      ],
    );
  }

  /// What pulling it aside does, in the room that this leaves.
  Widget _uncovered(Tone tone) {
    final delete = _pull.x < 0, room = _pull.x.abs() - 8;
    return PositionedDirectional(
      start: delete ? null : 0,
      end: delete ? 0 : null,
      top: 0,
      bottom: 0,
      width: min(room, _width),
      child: ExcludeSemantics(
        child: Opacity(
          opacity: 1 - ramp(room / _width, .5, .95),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: delete ? tone.deleteFill : tone.share,
              borderRadius: BorderRadius.circular(min(22, room / 2)),
            ),
            child: Center(
              child: Transform.scale(
                scale: ramp(room, 12, 56) * (1 + .28 * _far.x),
                child: Icon(
                  delete ? Icons.delete_outline_rounded : Icons.share_outlined,
                  size: 25,
                  color: delete ? Colors.white : tone.onAccent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _check(Tone tone) => PositionedDirectional(
    start: -34 * (1 - _pick.x),
    top: 0,
    bottom: 0,
    width: 27,
    child: Opacity(
      opacity: _pick.share,
      child: Center(
        child: Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            color: tone.ink.withValues(alpha: _on.share),
            border: Border.all(
              color: Color.lerp(tone.faded, tone.ink, _on.share)!,
              width: 2,
            ),
            shape: BoxShape.circle,
          ),
          child: Transform.scale(
            scale: max(0, _on.x),
            child: Icon(Icons.check_rounded, size: 18, color: tone.ground),
          ),
        ),
      ),
    ),
  );
}

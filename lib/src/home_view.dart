import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dialect.dart';
import 'home_paint.dart';
import 'live_words.dart';
import 'logo.dart';
import 'message.dart';
import 'moves.dart';
import 'note_actions.dart';
import 'notes.dart';
import 'opening.dart';
import 'springs.dart';
import 'tape.dart';
import 'theme.dart';
import 'words_opening.dart';

enum Status { loading, failed, ready, starting, recording, finishing, transcribing }

/// How the home screen looks: the notes as messages to oneself, and one message
/// that can come out of them to be read, written or spoken.
class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.dialect,
    required this.status,
    required this.error,
    required this.store,
    required this.open,
    required this.id,
    required this.created,
    required this.text,
    required this.focus,
    required this.heard,
    required this.voice,
    required this.length,
    required this.tape,
    required this.progress,
    required this.rereads,
    required this.onDialect,
    required this.onRecord,
    required this.onStop,
    required this.onRetry,
    required this.onOpen,
    required this.onClose,
    required this.onNew,
    required this.onDelete,
    required this.onAudio,
    required this.onWords,
    required this.onSettings,
    required this.onEdited,
    required this.textMenu,
  });

  final Dialect dialect;
  final Status status;
  final String? error;

  /// Null until the notes have been read from the phone.
  final NoteStore? store;

  /// Whether a note is open, or being made, and which one that is or last was.
  final bool open;
  final String id;
  final DateTime created;
  final TextEditingController text;
  final FocusNode focus;

  /// What has been heard so far, while listening: the part that is certain, and
  /// the part that may still change.
  final ({String settled, String unsure})? heard;

  /// The voice of the open note; null if it was typed.
  final List<double>? voice;

  /// How long it is, where that is known.
  final Duration? length;
  final Tape tape;

  /// How much of an audio file has been read.
  final ValueListenable<double> progress;

  /// Whether the open note can be read again in the other dialect.
  final bool rereads;

  final ValueChanged<Dialect> onDialect;
  final VoidCallback onRecord, onStop, onRetry, onClose, onNew, onAudio;
  final ValueChanged<Note> onOpen;

  /// Deletes them together.
  final ValueChanged<List<Note>> onDelete;

  /// Gets the context of what was tapped, for the page to grow out of.
  final void Function(BuildContext tapped) onWords, onSettings;
  final ValueChanged<String> onEdited;
  final EditableTextContextMenuBuilder textMenu;

  @override
  State<HomeView> createState() => _HomeViewState();
}

enum _Pose { home, live, note }

/// Where things are on a screen of one size.
class _Places {
  _Places(MediaQueryData media)
    : screen = media.size,
      top = media.padding.top,
      bottom = media.size.height - max(media.viewPadding.bottom, 14) - 8,
      keyboard = media.size.height - media.viewInsets.bottom;

  final Size screen;
  final double top, bottom, keyboard;

  static const header = 56.0, edge = Message.edge, choices = 60.0;
  bool get tight => screen.height < 700;
  double get button => tight ? 66 : 74;
  double get pill => tight ? 54 : 62;
  double get cardTop => top + header + (tight ? 6 : 14);
  double get actsTop => bottom - pill - (tight ? 8 : 14) - ActionMark.height;

  Rect get tape {
    final low = bottom - button - (tight ? 14 : 26);
    return Rect.fromLTRB(0, low - (tight ? 116 : 190), screen.width, low);
  }

  double get cardWidth => screen.width - 2 * edge;
  double get textWidth => cardWidth - 2 * Message.bigSide;
}

/// The message that is gone once another one takes its place.
typedef _Gone = ({Rect place, String text, TextDirection direction});

/// A new day among the notes, and how many of them are from it.
class _Day {
  _Day(this.name);
  final String name;
  final notes = <Note>[];
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  // How much the screen is each of its three poses. They have the same spring, so
  // they always add up to one, and going from one to another never touches the
  // third.
  final _home = Spring(1), _live = Spring(0), _note = Spring(0);

  /// How far the message on screen has come out of the list.
  final _card = Spring(0);

  /// The height of its text, and whether there are any words in it yet.
  final _tall = Spring(0, grain: .1), _wide = Spring(1);

  /// What stands below the open note, which makes room for the keyboard.
  final _foot = Spring(1), _base = Spring(0, grain: .1);

  /// Where the open note ends, and how much taller its voice is while its words
  /// leave room for that.
  final _low = Spring(0, feel: Feel.quick, grain: .1), _more = Spring(0, grain: .1);
  final _gone = Spring(1), _arrived = Spring(1);
  final _read = Spring(0), _pressed = Spring(0, feel: Feel.soft);
  final _blank = Spring(0);

  /// How much the header and the foot are about choosing notes.
  final _pick = Spring(0);
  late final Motion _scene;

  // What moves with the voice, or breathes at rest, apart from all the rest.
  final _loud = Spring(0, feel: Feel.quick), _breath = Spring(0);
  final _finger = Spring(0, feel: Feel.soft);
  late final Motion _pulse;
  late final Listenable _both;
  late final AnimationController _ripple;
  var _time = 0.0, _awake = 0.0;
  double _at = 0, _atSpeed = 0;
  double _fingerX = 0;

  /// Seconds of quiet breathing after the last touch.
  static const _restless = 7.0;

  final _stack = GlobalKey(), _mark = GlobalKey();
  final _rows = <String, RenderBox>{};
  final _order = <String, int>{};
  final _messages = Places();
  final _list = ScrollController();
  var _scroll = _WordsScroll();
  final _query = TextEditingController();
  final _searchFocus = FocusNode();
  var _searching = false;

  /// Whether notes are being chosen, and those that are.
  var _picking = false;

  /// Whether what belongs to choosing is still on the screen.
  var _pickShown = false;
  final _chosen = <String>{};

  /// Notes that are going away together, and at what part of the [_sweep] each of
  /// those in sight does.
  var _going = <Note>[];
  final _leaves = <String, double>{};
  late final AnimationController _sweep;

  /// The notes there were before the last change.
  var _known = <String>{};

  /// Whether the message is out of the list; it stays so until it is back.
  var _out = false;

  /// Whether the logo's dot went along with the voice.
  var _dotAway = false;
  var _whole = false;
  _Gone? _ghost;
  var _lastText = '';
  late _Places _p;
  OpeningCue? _opening;

  /// The dialect the notes are shown in. A note in the other one opens before they
  /// turn round, so that nobody sees them do it.
  late var _homeDialect = widget.dialect;

  Strings get _strings => widget.dialect.strings;

  _Pose get _pose => _poseOf(widget);
  static _Pose _poseOf(HomeView view) => switch (view.status) {
    Status.starting || Status.recording || Status.transcribing => _Pose.live,
    _ => view.open ? _Pose.note : _Pose.home,
  };

  bool get _recording => widget.status == Status.recording;
  bool get _free => widget.status == Status.ready;
  bool get _editable =>
      widget.heard == null &&
      widget.store != null &&
      switch (widget.status) {
        Status.ready || Status.loading || Status.failed => true,
        _ => false,
      };
  bool get _empty => widget.heard == null && widget.text.text.trim().isEmpty;
  bool get _typing => widget.focus.hasFocus;
  bool get _covered => _opening?.stage == OpeningStage.covered;
  bool get _landed => (_opening?.stage ?? OpeningStage.over) == OpeningStage.over;

  @override
  void initState() {
    super.initState();
    _scene = Motion(this, [
      ...[_home, _live, _note, _card, _tall, _wide, _foot, _base],
      ...[_gone, _arrived, _read, _pressed, _blank, _pick, _low, _more],
    ])..addListener(_onScene);
    _pulse = Motion(this, [_loud, _breath, _finger], work: _beat);
    _both = Listenable.merge([_scene, _pulse]);
    _ripple = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 400))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _swept();
      });
    widget.focus.addListener(_rebuild);
    widget.tape.addListener(_onTape);
    widget.progress.addListener(_onProgress);
    widget.store?.addListener(_onStore);
    _known = _ids;
    if (_pose != _Pose.home) {
      _out = true;
      _card.jump(1);
      _home.jump(0);
      (_pose == _Pose.live ? _live : _note).jump(1);
    }
    _dotAway = _pose == _Pose.live;
    _whole = widget.status == Status.transcribing;
    _at = widget.tape.levels.length.toDouble();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    _scene.still = _pulse.still = still;
    final opening = OpeningCue.of(context);
    if (opening != _opening) {
      _opening?.removeListener(_onOpening);
      _opening = opening?..addListener(_onOpening);
      if (opening != null && opening.stage != OpeningStage.over) {
        _arrived.jump(0);
        opening
          ..mark = _mark
          ..colors = () {
            final tone = Tone.of(context);
            return (ink: tone.ink, dot: LogoWord.dotOn(tone.ground, tone.ink));
          };
      }
    }
    if (_opening == null) _wake();
  }

  @override
  void didUpdateWidget(HomeView old) {
    super.didUpdateWidget(old);
    if (old.focus != widget.focus) {
      old.focus.removeListener(_rebuild);
      widget.focus.addListener(_rebuild);
    }
    if (old.store != widget.store) {
      old.store?.removeListener(_onStore);
      widget.store?.addListener(_onStore);
      _known = _ids;
    }
    if (old.tape != widget.tape) {
      old.tape.removeListener(_onTape);
      widget.tape.addListener(_onTape);
    }
    if (old.progress != widget.progress) {
      old.progress.removeListener(_onProgress);
      widget.progress.addListener(_onProgress);
    }
    final from = _poseOf(old), pose = _pose;
    if (pose == _Pose.home && _homeDialect != widget.dialect) {
      _messages.hold();
      _homeDialect = widget.dialect;
    }
    if (old.id != widget.id && _out) {
      // Another note takes the place of the one on screen, which leaves.
      _ghost = (
        place: _cardRect(old.id),
        text: _lastText,
        direction: old.dialect.direction,
      );
      _gone.jump(0);
      _scene.send(_gone, 1);
      _card.jump(0);
      _tall.jump(0);
      _low.jump(0);
    }
    if (pose != _Pose.home && (!_out || old.id != widget.id)) {
      _out = true;
      _tall.jump(0);
      _low.jump(0);
      _wide.jump(_nothingHeard ? 0 : 1);
      if (!_scene.still) _ripple.forward(from: 0);
      _setScroll(0);
    }
    if ((old.heard == null) != (widget.heard == null) && old.id == widget.id) {
      // The words stay where they are while they can be edited, or no longer.
      _setScroll(_scroll.now?.pixels ?? 0);
    }
    if (pose == _Pose.live && from != _Pose.live) {
      _dotAway = true;
      _read.jump(0);
      _at = widget.tape.levels.length.toDouble();
      _atSpeed = 0;
    }
    if (pose == _Pose.live) _whole = widget.status == Status.transcribing;
    if (pose != from) {
      _wake();
      if (pose != _Pose.home) {
        _picking = false;
        _endSearch();
      }
    }
    if (widget.status == Status.loading) _wake();
  }

  @override
  void dispose() {
    widget.focus.removeListener(_rebuild);
    widget.tape.removeListener(_onTape);
    widget.progress.removeListener(_onProgress);
    widget.store?.removeListener(_onStore);
    _opening?.removeListener(_onOpening);
    _sweep.dispose();
    _scene.dispose();
    _pulse.dispose();
    _ripple.dispose();
    _list.dispose();
    _scroll.dispose();
    _query.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  void _setScroll(double at) {
    final old = _scroll;
    _scroll = _WordsScroll(initialScrollOffset: at);
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _onOpening() {
    setState(() {});
    if (_covered) return;
    _scene.send(_arrived, 1);
    _wake();
  }

  Set<String> get _ids => {...?widget.store?.notes.map((note) => note.id)};

  /// When notes go or come back, the others glide to their new places.
  void _onStore() {
    final ids = _ids;
    if (setEquals(ids, _known)) return;
    _known = ids;
    if (_pose == _Pose.home && !_out) _messages.hold();
    setState(() {
      _chosen.retainAll(ids);
      if (ids.isEmpty) _picking = false;
    });
  }

  bool get _nothingHeard => switch (widget.heard) {
    final heard? => (heard.settled + heard.unsure).trim().isEmpty,
    null => false,
  };

  // -- Time.

  void _wake() {
    _awake = _restless;
    if (_pulse.still) return;
    _pulse.send(_breath, 1);
    _pulse.wake();
  }

  void _onTape() {
    _pulse
      ..send(_loud, _recording ? widget.tape.level : 0)
      ..wake();
  }

  void _onProgress() => _scene.send(_read, widget.progress.value);

  bool _beat(double seconds) {
    final live = _live.to == 1 && !_whole;
    if (!_recording) _loud.to = 0;
    // The tape follows the recording evenly, however its pieces come in.
    final end = widget.tape.levels.length.toDouble();
    if (_pulse.still) {
      _at = end;
      return false;
    }
    if (live || _live.x > 0) {
      const pull = 12.0;
      final step = seconds / 4;
      for (var i = 0; i < 4; i++) {
        _atSpeed += (pull * pull * (end - _at) - 2 * pull * _atSpeed) * step;
        _at += _atSpeed * step;
      }
    }
    _awake -= seconds;
    final busy = widget.status == Status.loading && _landed;
    if (_awake <= 0 && !busy && _breath.to == 1) _breath.to = 0;
    if (!_breath.rests || _breath.x > 0 || _recording) _time += seconds;
    return _recording ||
        busy ||
        _awake > 0 ||
        _breath.x > 0 ||
        _live.x > 0 && (end - _at).abs() > .01;
  }

  void _onScene() {
    if (_home.share == 0 && _homeDialect != widget.dialect) {
      setState(() => _homeDialect = widget.dialect);
    }
    if (_out && _pose == _Pose.home && _card.rests && _home.rests) {
      setState(() {
        _out = false;
        _dotAway = false;
      });
    }
    if (_pickShown && !_picking && _pick.x == 0) setState(() => _pickShown = false);
    if (_ghost != null && _gone.rests) setState(() => _ghost = null);
    if ((widget.heard, _scroll.now) case (_?, final position?)) {
      // The newest line stays in sight as the message outgrows its room.
      final to = (_tall.x - position.viewportDimension).clamp(
        0.0,
        position.maxScrollExtent,
      );
      if ((to - position.pixels).abs() > .2 && !position.isScrollingNotifier.value) {
        position.jumpTo(to);
      }
    }
  }

  /// How much of the notes there is while the app opens: they come once the word
  /// has nearly left their place.
  double get _here => ramp(_arrived.x, .82, .995);

  // -- Places.

  bool get _rtl => widget.dialect.direction == TextDirection.rtl;
  bool get _homeRtl => _homeDialect.direction == TextDirection.rtl;

  /// A place measured from the start of the line, as it is on the screen.
  Rect _from(double start, double top, double width, double height) => Rect.fromLTWH(
    _homeRtl ? _p.screen.width - start - width : start,
    top,
    width,
    height,
  );

  Rect? _rowRect(String id) {
    final box = _rows[id];
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize || stack == null) return null;
    return box.localToGlobal(Offset.zero, ancestor: stack) & box.size;
  }

  bool get _striped => widget.voice != null || widget.heard != null;
  static const _stripFoot = 62.0;
  double get _bigFoot => _striped ? _stripFoot + _more.x : 40;

  static final _errorStyle = body(15, weight: 600, height: 1.5);

  /// The room that is kept for what went wrong.
  double get _errorHeight {
    final error = widget.error;
    if (error == null) return 0;
    final painter = TextPainter(
      text: TextSpan(text: error, style: _errorStyle),
      textDirection: widget.dialect.direction,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: _p.cardWidth - 40);
    final height = painter.height + 24 + 10;
    painter.dispose();
    return height;
  }

  /// The most room there is for the words, listening and reading.
  double get _liveRoom => _p.tape.top - 18 - _p.cardTop - Message.bigTop - 16;
  double get _noteRoom =>
      max(60, _noteLow - _p.cardTop - Message.bigTop - (_striped ? _stripFoot : 40));

  /// Where the open note ends: right above what can be done with it, next to the
  /// thumb, as the newest message does in the list.
  double get _noteLow {
    if (_empty) return min(_p.bottom, _p.keyboard - 12) - _p.pill - 14;
    final low = _p.actsTop - (_p.tight ? 12 : 20) - _errorHeight;
    return _typing ? min(low, _p.keyboard - 12) : low;
  }

  /// Where the open message is once it has come to rest, for the words so far.
  Rect _openRect() {
    final live = _live.share;
    final room = mix(_noteRoom, _liveRoom, live);
    final height =
        Message.bigTop + min(max(24.0, _tall.x), room) + mix(_bigFoot, 16, live);
    return _from(
      _Places.edge,
      mix(_low.x - height, _p.cardTop, live),
      mix(104, _p.cardWidth, _wide.share),
      height,
    );
  }

  Rect _cardRect([String? id]) {
    final open = _openRect();
    final home = _rowRect(id ?? widget.id) ?? _deflated(open);
    return Rect.lerp(home, open, _card.x)!;
  }

  /// Where a message comes from that has no place in the list: a new one from
  /// where the newest stand, next to the button.
  Rect _deflated(Rect open) => _lastText.trim().isEmpty
      ? _from(_Places.edge, _p.bottom - _p.button - 24 - 48, 84, 48)
      : Rect.fromCenter(
          center: open.center + const Offset(0, 70),
          width: open.width * .86,
          height: open.height * .86,
        );

  int get _slots =>
      ((_p.cardWidth - 2 * Message.bigSide - _besideStrip) / Bars.large.pitch).floor();

  /// The room the length and the time take beside the strip of the open note.
  var _besideStrip = 0.0;

  double _roomBeside() {
    double wide(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: widget.dialect.direction,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    // The widest of each, so that the strip is as long in one note as in the next.
    final color = Tone.sand.faded;
    double length(String text) => wide(text, Message.clock(color, 15));
    double time(int hour) => wide(
      clockOf(DateTime(2000, 1, 1, hour, 0), widget.dialect),
      Message.time(color, 13),
    );
    return max(length('00:00'), length(lengthOf(widget.length ?? Duration.zero))) +
        Message.beside +
        max(time(10), time(22)) +
        // Apart, so that the two are not read as two times of day.
        22;
  }

  /// The strip in the message, wherever that is now: where the line starts, with its
  /// length after it.
  Rect _stripRect() {
    final card = _cardRect();
    Rect at(bool rtl, double side, double low, Size size) => Rect.fromLTWH(
      rtl ? card.right - side - size.width : card.left + side,
      card.bottom - low - size.height / 2,
      size.width,
      size.height,
    );
    return Rect.lerp(
      at(_homeRtl, Message.side, 21, VoiceStrip.size),
      at(
        _rtl,
        Message.bigSide,
        33 + _more.x / 2,
        Size(_slots * Bars.large.pitch, 34 + _more.x),
      ),
      _card.x,
    )!;
  }

  Rect _buttonRect() {
    final size = _p.button, low = _base.x;
    final home = _from(_Places.edge, _p.bottom - size, size, size);
    final live = Rect.fromLTWH(
      (_p.screen.width - size) / 2,
      _p.bottom - size,
      size,
      size,
    );
    final note = Rect.fromLTWH(_Places.edge, low - _p.pill, _p.cardWidth, _p.pill);
    double sum(double Function(Rect) of) =>
        of(home) * _home.x + of(live) * _live.x + of(note) * _note.x;
    return Rect.fromCenter(
      center: Offset(sum((r) => r.center.dx), sum((r) => r.center.dy)),
      width: max(1, sum((r) => r.width)),
      height: max(1, sum((r) => r.height)),
    );
  }

  double get _headX => _whole
      ? _Places.edge + _read.share * (_p.screen.width - 2 * _Places.edge)
      : _p.screen.width * .72;

  // -- Building.

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context), pose = _pose, tone = Tone.of(context);
    _p = _Places(media);
    _besideStrip = _roomBeside();
    _lastText = widget.heard == null
        ? widget.text.text
        : widget.heard!.settled + widget.heard!.unsure;
    double on(bool yes) => yes ? 1 : 0;
    final blank = pose == _Pose.note && _empty;
    final base = blank ? min(_p.bottom, _p.keyboard - 12) : _p.bottom;
    if (_base.to == 0) _base.jump(base);
    if (_tall.to == 0) _tall.jump(_textHeight(context));
    if (_low.to == 0) _low.jump(_noteLow);
    _scene
      ..send(_home, on(pose == _Pose.home))
      ..send(_live, on(pose == _Pose.live))
      ..send(_note, on(pose == _Pose.note))
      ..send(_card, on(pose != _Pose.home))
      ..send(_base, base)
      ..send(_blank, on(blank))
      ..send(_pick, on(_picking))
      ..send(_foot, on(!_typing || blank));
    if (pose != _Pose.home) {
      _scene
        ..send(_tall, _textHeight(context))
        ..send(_wide, on(!_nothingHeard))
        ..send(_low, _noteLow)
        ..send(
          _more,
          _striped && !_typing ? (.3 * (_noteRoom - _tall.to)).clamp(0, 64) : 0,
        );
    }

    return PopScope(
      canPop: pose == _Pose.home && !_searching && !_picking,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        if (pose == _Pose.live) return widget.onStop();
        if (pose == _Pose.note) return _close();
        if (_picking) return setState(() => _picking = false);
        setState(_endSearch);
      },
      child: AnnotatedRegion(
        value: systemBars(tone),
        child: Directionality(
          textDirection: widget.dialect.direction,
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => _wake(),
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              body: ListenableBuilder(
                listenable: _scene,
                builder: (_, child) => ColoredBox(
                  // Warmer while it listens.
                  color: Color.lerp(tone.ground, tone.accent, .07 * _live.share)!,
                  child: child,
                ),
                child: Stack(
                  key: _stack,
                  fit: StackFit.expand,
                  children: [
                    _stream(pose, tone),
                    _homeFoot(pose, tone),
                    _pickFoot(pose, tone),
                    _choices(pose, tone),
                    _headers(pose, tone),
                    if (_ghost case final ghost?) _leavingCard(ghost, tone),
                    if (_out) ...[_openDay(tone), _openCard(pose, tone)],
                    _acts(pose, tone),
                    _button(pose, tone),
                    if (_out) _voice(tone),
                    if (widget.error case final error?) _error(error, pose, tone),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _facingHome(Widget child) =>
      Directionality(textDirection: _homeDialect.direction, child: child);

  /// Something that belongs to one pose: it comes with it and goes with it.
  Widget _of(
    Spring pose,
    bool now,
    Widget child, {
    double from = .35,
    double Function()? also,
    Offset rise = Offset.zero,
  }) => ListenableBuilder(
    listenable: _scene,
    builder: (_, child) {
      final here = ramp(pose.x, from, 1) * (also?.call() ?? 1);
      return Visibility.maintain(
        visible: here > 0,
        child: IgnorePointer(
          ignoring: !now,
          child: ExcludeSemantics(
            excluding: !now,
            child: Opacity(
              opacity: here,
              child: Transform.translate(offset: rise * (1 - pose.x), child: child),
            ),
          ),
        ),
      );
    },
    child: ExcludeFocus(excluding: !now, child: child),
  );

  // -- The notes.

  List<Note> get _shown {
    final notes = widget.store?.notes ?? const <Note>[];
    final query = _query.text.trim().toLowerCase();
    if (query.isEmpty) return notes;
    return [
      for (final note in notes)
        if (note.text.toLowerCase().contains(query)) note,
    ];
  }

  Widget _stream(_Pose pose, Tone tone) {
    final store = widget.store;
    if (store == null) return const SizedBox();
    final top = _p.top + _Places.header;
    final low = max(
      _p.screen.height - _p.bottom + _p.button + 14,
      _p.screen.height - _p.keyboard + 8,
    );
    return Positioned.fill(
      top: top,
      child: _facingHome(
        _of(
          _home,
          pose == _Pose.home,
          ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final items = _items(_shown);
              _order
                ..clear()
                ..addAll({for (final (i, item) in items.indexed) _nameOf(item): i});
              if (items.isEmpty) {
                return Padding(
                  padding: EdgeInsets.only(bottom: low),
                  child: store.notes.isEmpty ? _welcome(tone) : _nothing(tone),
                );
              }
              return Stack(
                children: [
                  ListView.builder(
                    controller: _list,
                    reverse: true,
                    // Soft at both ends, on every phone.
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(
                      _Places.edge,
                      _picking ? _Places.choices : 4,
                      _Places.edge,
                      low + _errorHeight,
                    ),
                    itemCount: items.length,
                    findChildIndexCallback: (key) => _order[(key as ValueKey).value],
                    itemBuilder: (context, i) => _item(items[i], i, tone),
                  ),
                  // The messages go under the header and the button without an edge.
                  for (final (up, height) in [(true, 18.0), (false, low + 8)])
                    Align(
                      alignment: up ? Alignment.topCenter : Alignment.bottomCenter,
                      child: IgnorePointer(
                        child: Container(
                          height: height,
                          decoration: _soft(tone, up, up ? 1 : 20 / height),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          from: .25,
          also: () => _here,
        ),
      ),
    );
  }

  /// Covers what goes by below it, without an edge: the last [part] of it lets more
  /// and more through.
  BoxDecoration _soft(Tone tone, bool up, double part) => BoxDecoration(
    gradient: LinearGradient(
      begin: up ? Alignment.topCenter : Alignment.bottomCenter,
      end: up ? Alignment.bottomCenter : Alignment.topCenter,
      colors: [tone.ground, tone.ground, tone.ground.withValues(alpha: 0)],
      stops: [0, 1 - part, 1],
    ),
  );

  /// The notes with their days, from the newest up. A day stands above its notes.
  List<Object> _items(List<Note> notes) {
    final items = <Object>[];
    _Day? day;
    for (final note in notes) {
      final name = dayOf(note.created, _homeDialect.strings);
      if (name != day?.name) {
        if (day != null) items.add(day);
        day = _Day(name);
      }
      day!.notes.add(note);
      items.add(note);
    }
    return [...items, ?day];
  }

  /// What an item is known by while the list changes around it.
  static String _nameOf(Object item) => switch (item) {
    Note(:final id) => id,
    _Day(:final notes) => 'day ${DateUtils.dateOnly(notes.first.created)}',
    _ => '',
  };

  Widget _item(Object item, int i, Tone tone) {
    final name = _nameOf(item);
    return KeyedSubtree(
      key: ValueKey(name),
      child: ListenableBuilder(
        listenable: _scene,
        builder: (_, child) =>
            Transform.translate(offset: Offset(0, _yield(name, i)), child: child),
        child: switch (item) {
          final Note note => _row(note),
          final _Day day => _heading(day, tone),
          _ => const SizedBox(),
        },
      ),
    );
  }

  Widget _heading(_Day day, Tone tone) => Glide(
    places: _messages,
    child: ListenableBuilder(
      listenable: _sweep,
      builder: (_, child) => Opacity(
        // It goes along with the last of its notes.
        opacity: day.notes.every((note) => _leaves.containsKey(note.id))
            ? 1 - ramp(_sweep.value, .3, 1)
            : 1,
        child: child,
      ),
      child: Padding(
        // Together with the gap of the message above it, this makes 22.
        padding: const EdgeInsets.only(top: 22 - Message.gap, bottom: 9),
        child: Semantics(
          header: true,
          child: Row(
            children: [
              Flexible(
                child: Text(day.name, style: label(15.5, color: tone.ink)),
              ),
              const SizedBox(width: 9),
              Text(
                '${day.notes.length}',
                style: body(14, weight: 500, color: tone.faded, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _row(Note note) => Padding(
    padding: const EdgeInsets.only(bottom: Message.gap),
    child: MessageRow(
      note: note,
      strings: _strings,
      facing: _homeDialect,
      hidden: _out && note.id == widget.id,
      picking: _picking,
      chosen: _chosen.contains(note.id),
      sweep: _sweep,
      leaves: _leaves[note.id],
      places: _messages,
      onPlace: (message) =>
          message == null ? _rows.remove(note.id) : _rows[note.id] = message,
      onTap: () {
        HapticFeedback.selectionClick();
        _picking ? _choose([note]) : widget.onOpen(note);
      },
      onHold: () {
        HapticFeedback.mediumImpact();
        if (!_picking) _startPicking();
        _choose([note]);
      },
      onDelete: () {
        if (mounted) widget.onDelete([note]);
      },
      onShare: (context) => shareText(context, note.text),
    ),
  );

  // -- Choosing notes.

  /// The chosen notes, newest first.
  List<Note> get _picked => [
    for (final note in _shown)
      if (_chosen.contains(note.id)) note,
  ];

  void _startPicking() => setState(() {
    _picking = _pickShown = true;
    _chosen.clear();
    _searchFocus.unfocus();
  });

  /// Chooses [notes], or none of them if they all were.
  void _choose(List<Note> notes) => setState(() {
    final ids = notes.map((note) => note.id);
    _chosen.containsAll(ids) ? _chosen.removeAll(ids) : _chosen.addAll(ids);
  });

  void _chooseSpan(List<Note> notes) {
    HapticFeedback.selectionClick();
    _choose(notes);
    if (!_chosen.contains(notes.first.id) || !_list.hasClients) return;
    // They have to be seen, or at least the newest of them.
    final view = Offset.zero & _p.screen;
    if (notes.any((note) => _rowRect(note.id)?.overlaps(view) ?? false)) return;
    final share = _order[notes.first.id]! / _order.length;
    final to = _list.position.maxScrollExtent * share;
    _scene.still
        ? _list.jumpTo(to)
        : _list.animateTo(
            to,
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeInOutCubic,
          );
  }

  Future<void> _deletePicked() async {
    final notes = _picked;
    if (notes.length > 1 && await _confirm(notes.length) != true) return;
    if (!mounted) return;
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _picking = false);
    _remove(notes);
  }

  Future<bool?> _confirm(int n) {
    final strings = _strings, tone = Tone.of(context);
    return showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: widget.dialect.direction,
        child: AlertDialog(
          title: Text(strings.deleteMany.replaceFirst('{n}', '$n')),
          content: Row(
            children: [
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(strings.cancel)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: tone.deleteFill,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        const Icon(Icons.delete_outline_rounded, size: 22),
                        const SizedBox(width: 8),
                        Text(strings.delete),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lets [notes] go one after another, all of them within the [_sweep], and then
  /// deletes them at once.
  void _remove(List<Note> notes) {
    _swept();
    _going = notes;
    final view = Offset.zero & _p.screen;
    final seen = [
      for (final note in notes)
        if (_rowRect(note.id) case final place? when place.overlaps(view))
          (id: note.id, top: place.top),
    ]..sort((a, b) => b.top.compareTo(a.top));
    if (seen.isEmpty || _scene.still) return _swept();
    setState(() {
      _leaves.addAll({
        for (final note in notes) note.id: 0,
        for (final (i, row) in seen.indexed)
          row.id: (1 - MessageRow.going) * i / max(5, seen.length - 1),
      });
    });
    _sweep.forward(from: 0);
  }

  void _swept() {
    final gone = _going;
    _going = [];
    _leaves.clear();
    _sweep.reset();
    if (gone.isNotEmpty) widget.onDelete(gone);
  }

  /// The quick choices below the header.
  Widget _choices(_Pose pose, Tone tone) {
    if (!_pickShown) return const SizedBox();
    final now = DateTime.now(), notes = _shown;
    final spans = [
      for (final span in Span.values)
        (
          span,
          [
            for (final note in notes)
              if (span.holds(note.created, now)) note,
          ],
        ),
    ];
    return Positioned(
      top: _p.top + _Places.header,
      left: 0,
      right: 0,
      height: _Places.choices,
      child: _facingHome(
        _of(
          _pick,
          _picking,
          DecoratedBox(
            decoration: _soft(tone, true, 14 / _Places.choices),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: _Places.edge),
              child: Row(
                children: [
                  for (final (span, notes) in spans)
                    if (notes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: _choice(span, notes, tone),
                      ),
                ],
              ),
            ),
          ),
          from: 0,
          also: () => _home.share,
          rise: const Offset(0, -16),
        ),
      ),
    );
  }

  Widget _choice(Span span, List<Note> notes, Tone tone) {
    final on = _chosen.containsAll(notes.map((note) => note.id));
    final color = on ? tone.ground : tone.ink;
    return Pressable(
      selected: on,
      onTap: () => _chooseSpan(notes),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tone.ink.withValues(alpha: on ? 1 : .07),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text.rich(
            TextSpan(
              text: span.name(_homeDialect.strings),
              children: [
                TextSpan(
                  text: '  ${notes.length}',
                  style: TextStyle(color: color.withValues(alpha: .72)),
                ),
              ],
            ),
            style: body(15, weight: 600, color: color, height: 1.3),
          ),
        ),
      ),
    );
  }

  /// What can be done with the chosen notes, in place of the button that records.
  Widget _pickFoot(_Pose pose, Tone tone) {
    if (!_pickShown) return const SizedBox();
    final notes = _picked, strings = _homeDialect.strings;
    final size = _p.pill;
    Widget button(Color color, Widget child) => Container(
      height: size,
      constraints: BoxConstraints(minWidth: size),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: child,
    );
    return Positioned(
      left: _Places.edge,
      right: _Places.edge,
      top: _p.bottom - (_p.button + size) / 2,
      height: size,
      child: _facingHome(
        _of(
          _pick,
          _picking,
          Row(
            children: [
              Expanded(
                child: Pressable(
                  label: '${strings.delete} ${notes.length}',
                  onTap: notes.isEmpty ? null : _deletePicked,
                  child: button(
                    tone.deleteFill,
                    _wideLabel(
                      Icons.delete_outline_rounded,
                      '${strings.delete} ${notes.length}',
                      Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Builder(
                builder: (context) => Pressable(
                  label: strings.share,
                  onTap: notes.isEmpty
                      ? null
                      : () => shareText(
                          context,
                          [
                            for (final note in notes.reversed) note.text.trim(),
                          ].join('\n\n'),
                        ),
                  child: button(
                    tone.share,
                    Icon(Icons.share_outlined, size: 25, color: tone.onAccent),
                  ),
                ),
              ),
            ],
          ),
          from: .3,
          also: () => _home.share,
          rise: const Offset(0, 34),
        ),
      ),
    );
  }

  /// How far a message gives way to the one that is opening, and how far it still
  /// is from its place while the app opens.
  double _yield(String id, int i) {
    var by = 90 * (1 - ramp(_arrived.x, .78 + i.clamp(0, 8) * .012, .99));
    if (_out && id != widget.id) {
      final open = _order[widget.id] ?? -1;
      final near = 1 / (1 + (i - open).abs() * .25);
      by += (i > open ? -1 : 1) * _card.x * (34 + 46 * near);
    }
    return by;
  }

  Widget _nothing(Tone tone) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Text(
        _strings.nothingFound,
        textAlign: TextAlign.center,
        style: body(18, weight: 600, color: tone.faded),
      ),
    ),
  );

  /// Before there are any notes: a voice nobody has spoken yet, which plays with a
  /// finger, and the first message, which can be written into.
  Widget _welcome(Tone tone) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Listener(
          onPointerDown: (e) => _touchWave(e.localPosition.dx),
          onPointerMove: (e) => _touchWave(e.localPosition.dx),
          onPointerUp: (_) => _pulse.send(_finger, 0),
          onPointerCancel: (_) => _pulse.send(_finger, 0),
          child: RepaintBoundary(
            child: CustomPaint(
              painter: WelcomePainter(
                time: () => _time,
                breath: () => _breath.share,
                finger: () => (_fingerX, _finger.x),
                here: () => _here,
                ink: tone.ink,
                dot: LogoWord.dotOn(tone.ground, tone.ink),
                repaint: _both,
              ),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(_Places.edge, 0, _Places.edge, 14),
        child: Appear(
          shown: !_covered,
          after: const Duration(milliseconds: 160),
          child: Pressable(
            onTap: _editable ? widget.onNew : null,
            child: FirstMessage(_strings.noNotes),
          ),
        ),
      ),
    ],
  );

  void _touchWave(double x) {
    _fingerX = x;
    _pulse
      ..send(_finger, 1)
      ..wake();
  }

  // -- The headers.

  Widget _headers(_Pose pose, Tone tone) => Positioned(
    top: _p.top,
    left: 0,
    right: 0,
    height: _Places.header,
    child: Stack(
      fit: StackFit.expand,
      children: [
        _facingHome(
          _of(
            _home,
            pose == _Pose.home && !_picking,
            _homeHeader(tone),
            also: () => 1 - ramp(_pick.x, 0, .6),
          ),
        ),
        if (_pickShown)
          _facingHome(
            _of(
              _pick,
              _picking,
              _pickHeader(tone),
              from: .4,
              also: () => _home.share,
              rise: const Offset(0, -10),
            ),
          ),
        _of(_live, pose == _Pose.live, _liveHeader(tone), from: .5),
        _of(_note, pose == _Pose.note, _noteHeader(tone), from: .5),
      ],
    ),
  );

  Widget _homeHeader(Tone tone) {
    final narrow = _p.screen.width < 350;
    final height = narrow ? 33.0 : 45.0;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: _Places.edge, end: narrow ? 6 : 10),
      child: Row(
        children: [
          Semantics(
            label: _strings.appName,
            child: LogoWord(
              key: _mark,
              height: height,
              ink: tone.ink,
              ground: tone.ground,
              shown: _landed,
              repaint: _both,
              // While it is away with the voice, the dot is drawn on its way.
              dot: () =>
                  _dotAway && _out ? 0 : 1 + .16 * _breath.share * sin(_time * 2.1),
            ),
          ),
          SizedBox(width: narrow ? 5 : 10),
          Expanded(
            child: Appear(
              shown: !_covered,
              from: const Offset(0, -12),
              child: Appear(
                shown: _searching,
                from: const Offset(30, 0),
                child: TextField(
                  controller: _query,
                  focusNode: _searchFocus,
                  onChanged: (_) => _changeList(() {}),
                  style: body(16, weight: 600, color: tone.ink),
                  decoration: InputDecoration(isDense: true, hintText: _strings.search),
                ),
              ),
            ),
          ),
          Appear(
            shown: !_covered && _known.isNotEmpty,
            from: const Offset(0, -12),
            child: _icon(
              Icons.checklist_rounded,
              _strings.select,
              _shown.isEmpty ? null : _startPicking,
              tone,
            ),
          ),
          Appear(
            shown: !_covered,
            from: const Offset(0, -12),
            child: _icon(
              _searching ? Icons.close_rounded : Icons.search_rounded,
              _searching ? _strings.cancel : _strings.search,
              widget.store == null
                  ? null
                  : () {
                      if (_searching) {
                        _changeList(_endSearch);
                      } else {
                        setState(() => _searching = true);
                        _searchFocus.requestFocus();
                      }
                    },
              tone,
            ),
          ),
          // Out of the way while searching, which needs the room.
          if (!_searching)
            Appear(
              shown: !_covered,
              from: const Offset(0, -12),
              child: Builder(
                builder: (context) => _icon(
                  Icons.settings_outlined,
                  _strings.settings,
                  () => widget.onSettings(context),
                  tone,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _pickHeader(Tone tone) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 10, end: _Places.edge),
    child: Row(
      children: [
        _icon(
          Icons.close_rounded,
          _strings.cancel,
          () => setState(() => _picking = false),
          tone,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                _homeDialect.strings.selected.replaceFirst('{n}', '${_picked.length}'),
                style: label(19, color: tone.ink),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _tabs(Tone tone, bool on) => GlideTabs(
    selected: widget.dialect.index,
    onSelected: on ? (i) => widget.onDialect(Dialect.values[i]) : null,
    labels: [for (final dialect in Dialect.values) dialect.label],
    ink: tone.ink,
    mark: tone.accent,
  );

  /// The dialect that will be listened for. A tap changes to the other one.
  Widget _swap(Dialect dialect, Tone tone) => SwapWord(
    dialect.label,
    onTap: _editable
        ? () => widget.onDialect(
            Dialect.values[(widget.dialect.index + 1) % Dialect.values.length],
          )
        : null,
    ink: tone.ink.withValues(alpha: .78),
    mark: tone.resume,
  );

  /// Lets the messages glide to where the change puts them.
  void _changeList(VoidCallback change) {
    _messages.hold();
    if (_list.hasClients) _list.jumpTo(0);
    setState(change);
  }

  void _endSearch() {
    _searching = false;
    _query.clear();
    _searchFocus.unfocus();
  }

  Widget _icon(
    IconData icon,
    String name,
    VoidCallback? onTap,
    Tone tone, {
    Color? color,
  }) =>
      // Touching it does not count as leaving the text: its own action decides.
      TextFieldTapRegion(
        child: Pressable(
          label: name,
          onTap: onTap,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: color == null
                  ? MorphIcon(icon, size: 25, color: tone.ink)
                  : IconRound(icon, color: color),
            ),
          ),
        ),
      );

  Widget _liveHeader(Tone tone) {
    final style = label(17, color: tone.ink);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _Places.edge + 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  _whole ? _strings.readingAudio : _strings.listening,
                  style: style,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          ListenableBuilder(
            listenable: Listenable.merge([widget.progress, widget.tape.seconds]),
            builder: (_, _) {
              final seconds = widget.tape.seconds.value;
              return Text(
                _whole
                    ? '${(widget.progress.value * 100).round()}%'
                    : '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}',
                textDirection: TextDirection.ltr,
                style: style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _noteHeader(Tone tone) {
    final settling = widget.status == Status.finishing;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          _icon(Icons.arrow_back_rounded, _strings.back, settling ? null : _close, tone),
          const SizedBox(width: 8),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Appear(
                  shown: settling && _pose == _Pose.note,
                  from: const Offset(0, 8),
                  child: Semantics(
                    liveRegion: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _strings.finishing,
                        style: body(15, weight: 600, color: tone.ink),
                      ),
                    ),
                  ),
                ),
                Appear(
                  shown: widget.rereads && _free && _pose == _Pose.note,
                  from: const Offset(0, 8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 172),
                    child: _tabs(tone, _free),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Appear(
            shown: !_empty,
            from: Offset.zero,
            child: _icon(
              Icons.delete_outline_rounded,
              _strings.delete,
              _editable ? _deleteOpen : null,
              tone,
              color: tone.delete,
            ),
          ),
          _icon(
            _typing ? Icons.check_rounded : Icons.edit_outlined,
            _typing ? _strings.done : _strings.editText,
            !_editable
                ? null
                : _typing
                ? widget.focus.unfocus
                : () {
                    widget.text.selection = TextSelection.collapsed(
                      offset: widget.text.text.length,
                    );
                    widget.focus.requestFocus();
                  },
            tone,
          ),
        ],
      ),
    );
  }

  void _close() {
    if (widget.status == Status.finishing) return;
    widget.focus.unfocus();
    widget.onClose();
  }

  void _deleteOpen() {
    HapticFeedback.lightImpact();
    widget.focus.unfocus();
    widget.onDelete([
      Note(
        id: widget.id,
        created: widget.created,
        dialect: widget.dialect,
        text: widget.text.text,
        recorded: widget.voice,
        length: widget.length,
      ),
    ]);
  }

  // -- The open message.

  TextStyle _bigStyle(Tone tone) => Message.big(tone.ink, _p.screen);
  StrutStyle get _strut =>
      StrutStyle.fromTextStyle(_bigStyle(Tone.sand), forceStrutHeight: true);

  double _textHeight(BuildContext context) {
    if (_nothingHeard) return 24;
    final painter = TextPainter(
      text: TextSpan(
        text: _lastText.isEmpty ? ' ' : _lastText,
        style: _bigStyle(Tone.sand),
      ),
      strutStyle: _strut,
      textDirection: widget.dialect.direction,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: _p.textWidth);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  /// The day of the open note, above it as in the list, where there is room.
  Widget _openDay(Tone tone) => ListenableBuilder(
    listenable: _scene,
    builder: (_, child) {
      final top = _cardRect().top, room = top - _p.top - _Places.header;
      return Positioned(
        left: _Places.edge,
        right: _Places.edge,
        bottom: _p.screen.height - top + 9,
        child: Opacity(
          opacity: ramp(_card.x, .5, 1) * ramp(_note.x, .5, 1) * ramp(room, 34, 60),
          child: child,
        ),
      );
    },
    child: Text(dayOf(widget.created, _strings), style: label(15.5, color: tone.ink)),
  );

  Widget _openCard(_Pose pose, Tone tone) {
    final heard = widget.heard;
    final style = _bigStyle(tone);
    final note = widget.store?.find(widget.id);
    final small = note?.text ?? _lastText;
    // The room the words have once everything has come to rest.
    final room = min(
      max(_tall.to, 24.0),
      pose == _Pose.live ? _liveRoom : max(60.0, _noteRoom),
    );
    final words = heard != null
        ? SingleChildScrollView(
            controller: _scroll,
            child: SizedBox(
              width: double.infinity,
              child: LiveWords(
                key: ValueKey(widget.id),
                settled: heard.settled,
                unsure: heard.unsure,
                style: style,
                pale: tone.ink.withValues(alpha: .5),
                strut: _strut,
              ),
            ),
          )
        : TextField(
            controller: widget.text,
            focusNode: widget.focus,
            scrollController: _scroll,
            onChanged: widget.onEdited,
            contextMenuBuilder: widget.textMenu,
            onTapOutside: (_) => widget.focus.unfocus(),
            // Off only for the hand: it keeps its colour.
            readOnly: !_editable,
            autofocus: _empty && pose == _Pose.note,
            expands: true,
            maxLines: null,
            textAlignVertical: TextAlignVertical.top,
            style: style,
            strutStyle: _strut,
            cursorWidth: 2,
            decoration: const InputDecoration.collapsed(hintText: ''),
          );
    // An editable text keeps this much for the cursor at its end.
    final caret = heard == null ? 3.0 : 0.0;
    return ListenableBuilder(
      listenable: _scene,
      builder: (_, child) {
        final open = _card.x, share = _card.share;
        final place = _cardRect();
        final size = Message.sizeOf(_p.screen) / 16.5;
        final direction = widget.dialect.direction;
        final corner = AlignmentDirectional.topStart.resolve(direction);
        final homely = _rowRect(widget.id) != null;
        // In the list a message faces the way of the others, and not its own.
        final corners = BorderRadius.lerp(
          Message.corners().resolve(_homeDialect.direction),
          Message.corners(1).resolve(direction),
          share,
        )!;
        final turns = _homeDialect.direction != direction;
        return Positioned.fromRect(
          rect: place,
          child: Opacity(
            opacity: homely ? 1 : ramp(open, 0, .6),
            child: GestureDetector(
              // On its way back it can be caught.
              onTap: pose == _Pose.home && note != null
                  ? () => widget.onOpen(note)
                  : null,
              child: DecoratedBox(
                decoration: BoxDecoration(color: tone.card, borderRadius: corners),
                child: ClipRRect(
                  borderRadius: corners,
                  child: Stack(
                    children: [
                      if (homely && share < .5)
                        PositionedDirectional(
                          start: mix(Message.side, Message.bigSide, open),
                          top: mix(Message.top, Message.bigTop, open),
                          width: _p.cardWidth - 2 * Message.side,
                          child: ExcludeSemantics(
                            child: Opacity(
                              opacity: 1 - ramp(open, .1, .55),
                              child: Transform.scale(
                                alignment: corner,
                                scale: mix(1, size, open),
                                child: MessageText(small, dialect: widget.dialect),
                              ),
                            ),
                          ),
                        ),
                      PositionedDirectional(
                        start:
                            mix(Message.side, Message.bigSide, open) - (_rtl ? caret : 0),
                        top: mix(Message.top, Message.bigTop, open),
                        width: _p.textWidth + caret,
                        height: room,
                        child: IgnorePointer(
                          ignoring: pose == _Pose.home,
                          child: Opacity(
                            opacity: (homely ? ramp(open, .35, .85) : 1) * _wide.share,
                            child: Transform.scale(
                              alignment: corner,
                              scale: mix(1 / size, 1, open),
                              child: child,
                            ),
                          ),
                        ),
                      ),
                      if (_tall.to > room + 1)
                        for (final up in [true, false])
                          _edge(
                            up,
                            top: up ? Message.bigTop : Message.bigTop + room - 22,
                            tone: tone,
                          ),
                      if (pose == _Pose.note && _striped)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 58 + _more.x,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (_) {
                              HapticFeedback.selectionClick();
                              if (!_scene.still) _ripple.forward(from: 0);
                            },
                          ),
                        ),
                      ..._openFoot(tone, open, share, turns),
                      if (_wide.x < 1)
                        PositionedDirectional(
                          start: 0,
                          width: 104,
                          top: 0,
                          height: 58,
                          child: CustomPaint(
                            painter: WaitPainter(
                              time: () => _time,
                              level: () => _loud.x,
                              alpha: 1 - _wide.share,
                              color: tone.accent,
                              repaint: _pulse,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: ExcludeFocus(excluding: pose == _Pose.home, child: words),
    );
  }

  /// The length and the time of the open note: the one stays beside the wave on
  /// its way, the other goes to the end of the line.
  List<Widget> _openFoot(Tone tone, double open, double share, bool turns) {
    // They face the way of the list until half way, out of sight as they turn.
    final facing = share < .5 ? _homeDialect : widget.dialect;
    final rtl = facing.direction == TextDirection.rtl;
    final shown = 1 - ramp(_live.x, 0, .5);
    // The length goes with the wave. The time has to wait until the wave has
    // nearly arrived, or it would be run into on the way across.
    final turning = turns ? ramp((2 * share - 1).abs(), .4, 1) : 1.0;
    final timed = turns && share >= .5 ? ramp(share, .8, 1) : turning;
    Widget fading(double opacity, Widget child) => Opacity(
      opacity: shown * opacity,
      child: Align(widthFactor: 1, child: child),
    );
    final card = _cardRect(), strip = _stripRect().shift(-card.topLeft);
    return [
      if (_striped)
        if (widget.length case final length?)
          Positioned(
            left: rtl ? null : strip.right + Message.beside,
            right: rtl ? card.width - strip.left + Message.beside : null,
            top: strip.center.dy - 11,
            height: 22,
            child: fading(
              turning,
              NoteLength(
                length,
                strings: facing.strings,
                style: Message.clock(tone.faded, mix(13, 15, share)),
              ),
            ),
          ),
      Positioned.directional(
        textDirection: facing.direction,
        end: mix(Message.side, Message.bigSide, open),
        bottom: mix(21, _striped ? 33 + _more.x / 2 : 24, open) - 11,
        height: 22,
        child: fading(
          timed,
          NoteTime(
            widget.created,
            dialect: facing,
            style: Message.time(tone.faded, mix(12, 13, share)),
          ),
        ),
      ),
    ];
  }

  /// Lets the words go soft where they go on out of sight.
  Widget _edge(bool up, {required double top, required Tone tone}) => Positioned(
    left: 0,
    right: 0,
    top: top,
    height: 22,
    child: IgnorePointer(
      child: ListenableBuilder(
        listenable: _scroll,
        builder: (_, _) {
          final position = _scroll.now;
          final more = position == null || !position.hasContentDimensions
              ? (up ? 0.0 : 22.0)
              : up
              ? position.extentBefore
              : position.extentAfter;
          return Opacity(
            opacity: _card.share * (more / 22).clamp(0, 1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: up ? Alignment.topCenter : Alignment.bottomCenter,
                  end: up ? Alignment.bottomCenter : Alignment.topCenter,
                  colors: [tone.card, tone.card.withValues(alpha: 0)],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _leavingCard(_Gone ghost, Tone tone) => ListenableBuilder(
    listenable: _scene,
    builder: (_, child) => Positioned.fromRect(
      rect: ghost.place.shift(Offset(0, -60 * _gone.x)),
      child: IgnorePointer(
        child: Opacity(opacity: 1 - ramp(_gone.x, 0, .8), child: child),
      ),
    ),
    child: ExcludeSemantics(
      child: Container(
        clipBehavior: Clip.hardEdge,
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
        decoration: BoxDecoration(color: tone.card, borderRadius: Message.corners(1)),
        child: Text(
          ghost.text,
          overflow: TextOverflow.fade,
          textDirection: ghost.direction,
          strutStyle: _strut,
          style: _bigStyle(tone),
        ),
      ),
    ),
  );

  /// The voice: a strip in the message, or the tape of a recording with the logo's
  /// dot on top of its playhead.
  Widget _voice(Tone tone) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: VoicePainter(
          (canvas) => _paintVoice(canvas, tone),
          Listenable.merge([_scene, _pulse, _ripple]),
        ),
      ),
    ),
  );

  void _paintVoice(Canvas canvas, Tone tone) {
    final live = _live.share, tape = _p.tape, strip = _stripRect();
    final button = _buttonRect().center;
    final homely = _rowRect(widget.id) != null;
    // From the button to the tape, and from there into the message.
    Offset sum(Offset home, Offset at, Offset note) =>
        home * _home.x + at * _live.x + note * _note.x;
    final end = Offset(strip.right, strip.center.dy);
    final head = sum(button, Offset(_headX, tape.center.dy), end);

    if (live > 0 && !_whole) {
      final paint = Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = tone.ink.withValues(alpha: .3 * ramp(live, .3, 1));
      for (var x = head.dx + 8; x < _p.screen.width; x += 8) {
        canvas.drawCircle(Offset(x, head.dy), 1, Paint()..color = paint.color);
      }
    }
    final striped = widget.voice != null || widget.heard != null || live > 0;
    if (striped) {
      VoiceArt(
        levels: live > 0
            ? (_whole ? widget.voice ?? const [] : widget.tape.levels)
            : null,
        voice: widget.voice ?? (_whole ? const [] : widget.tape.levels),
      ).paint(
        canvas,
        strip: _pose == _Pose.home && live > 0 && !homely
            ? Rect.fromCenter(center: button, width: strip.width * .4, height: 10)
            : strip,
        large: _card.share,
        slots: _slots,
        tape: _whole
            ? Rect.fromLTRB(
                _Places.edge,
                tape.top,
                _p.screen.width - _Places.edge,
                tape.bottom,
              )
            : tape,
        toTape: _live.x,
        at: _at,
        head: _headX,
        whole: _whole,
        ink: tone.ink,
        accent: VoiceStrip.shade(tone.accent, tone.card, _card.share),
        alpha: homely || live > 0 ? 1 : ramp(_card.x, 0, .6),
        ripple: _ripple.isAnimating ? _ripple.value : null,
      );
    }

    if (live > 0) {
      final half = tape.height / 2 * ramp(live, .1, 1);
      canvas.drawLine(
        head - Offset(0, half),
        head + Offset(0, half),
        Paint()
          ..color = tone.accent.withValues(alpha: ramp(live, 0, .25))
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    if (!_dotAway) return;
    // The dot of the logo goes along, and speaks.
    final logo = _logoDot();
    if (logo == null) return;
    final at = sum(logo.$1, Offset(_headX, tape.top), end);
    final beat = 1 + .75 * _loud.x.clamp(0, 1.2);
    final tip = logo.$2 * _home.share + 7.5 * beat * live;
    final red = LogoWord.dotOn(tone.ground, tone.ink);
    Logo.paintDot(canvas, at, tip, Color.lerp(tone.accent, red, _home.share)!);
  }

  /// Where the dot is in the logo in the header, and how large.
  (Offset, double)? _logoDot() {
    final box = _mark.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || stack == null) return null;
    final unit = box.size.height / Logo.height;
    final middle = box.localToGlobal(box.size.center(Offset.zero), ancestor: stack);
    return (middle + (Logo.dot - Logo.middle) * unit, Logo.dotTip * unit);
  }

  // -- Below.

  /// One button for everything: it records from its corner, becomes the ring that
  /// stops, and then widens to share what was said.
  Widget _button(_Pose pose, Tone tone) {
    final blank = pose == _Pose.note && _empty;
    final text = widget.text.text.trim();
    final (String name, VoidCallback? action) = switch (pose) {
      _Pose.live => (
        _strings.stop,
        widget.status == Status.starting ? null : widget.onStop,
      ),
      _Pose.note when blank => (_strings.speak, _free ? widget.onRecord : null),
      _Pose.note => (
        _strings.share,
        widget.heard != null ? null : () => shareText(_buttonKey.currentContext!, text),
      ),
      _Pose.home => switch (widget.status) {
        Status.failed => (_strings.retry, widget.onRetry),
        Status.ready => (_strings.start, widget.onRecord),
        _ => (_strings.loading, null),
      },
    };
    final gone = _picking || pose == _Pose.note && _typing && !blank;
    final failed = widget.status == Status.failed;
    return ListenableBuilder(
      listenable: _scene,
      builder: (_, _) {
        final live = _live.share, home = _home.share, note = _note.share;
        final rect = _buttonRect();
        final still =
            max(0.0, _arrived.x) * (1 - .08 * _pressed.x) * (1 - ramp(_pick.x, 0, .8));
        final foot = mix(1, _foot.share, note);
        // Orange is the voice, and green is sharing: it turns on its way.
        final color = Color.lerp(
          tone.accent,
          tone.share,
          ramp(note, .2, .6) * (1 - _blank.share),
        )!;
        final paint = color.withValues(alpha: 1 - live);
        Widget face(double share, Widget child) => Opacity(
          opacity: ramp(share, .45, 1),
          child: Transform.scale(scale: mix(.7, 1, share), child: child),
        );
        return Positioned.fromRect(
          rect: rect,
          child: IgnorePointer(
            ignoring: gone,
            child: ExcludeSemantics(
              excluding: gone,
              child: Opacity(
                opacity: foot,
                child: Transform.translate(
                  offset: Offset(0, 40 * (1 - foot)),
                  child: Semantics(
                    key: _buttonKey,
                    button: true,
                    enabled: action != null,
                    label: name,
                    excludeSemantics: true,
                    onTap: action,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: action,
                      onTapDown: (_) => _scene.send(_pressed, 1),
                      onTapUp: (_) => _scene.send(_pressed, 0),
                      onTapCancel: () => _scene.send(_pressed, 0),
                      child: ListenableBuilder(
                        // What breathes and speaks is only drawn again, not built.
                        listenable: _pulse,
                        builder: (_, child) {
                          final breath = _breath.share * (.5 - .5 * cos(_time * 1.9));
                          return Transform.scale(
                            scale:
                                still * (1 + .022 * breath * home + .03 * _loud.x * live),
                            child: CustomPaint(
                              painter: HaloPainter(
                                tone.accent,
                                home * (.35 * breath + .65 * _pressed.x.clamp(0, 1)),
                                busy: widget.status == Status.loading ? _time : null,
                                share: home,
                              ),
                              child: child,
                            ),
                          );
                        },
                        child: RepaintBoundary(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: paint,
                              border: Border.all(color: color, width: 3),
                              borderRadius: BorderRadius.circular(rect.height / 2),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                if (home > 0)
                                  face(
                                    home,
                                    MorphIcon(
                                      failed
                                          ? Icons.refresh_rounded
                                          : Icons.mic_none_rounded,
                                      size: 32,
                                      color: tone.onAccent,
                                    ),
                                  ),
                                if (live > 0)
                                  Transform.scale(
                                    scale: ramp(live, .3, 1),
                                    child: Container(
                                      width: rect.height * .35,
                                      height: rect.height * .35,
                                      decoration: BoxDecoration(
                                        color: color,
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                    ),
                                  ),
                                if (note > 0) ...[
                                  face(
                                    note * (1 - _blank.share),
                                    _wideLabel(
                                      Icons.share_outlined,
                                      _strings.share,
                                      tone.onAccent,
                                    ),
                                  ),
                                  face(
                                    note * _blank.share,
                                    _wideLabel(
                                      Icons.mic_none_rounded,
                                      _strings.speak,
                                      tone.onAccent,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  final _buttonKey = GlobalKey();

  Widget _wideLabel(IconData icon, String text, Color color) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(width: 12),
          Text(text, style: label(19, color: color)),
        ],
      ),
    ),
  );

  /// The words beside the button, and the two other ways to begin.
  Widget _homeFoot(_Pose pose, Tone tone) {
    final strings = _homeDialect.strings;
    final said = SpeakWords.of(widget.status, strings);
    final action = switch (widget.status) {
      Status.failed => widget.onRetry,
      Status.ready => widget.onRecord,
      _ => null,
    };
    final (:tool, :gap) = SpeakWords.measures(_p.screen);
    return Positioned(
      left: _Places.edge,
      right: _Places.edge,
      top: _p.bottom - _p.button,
      height: _p.button,
      child: _facingHome(
        _of(
          _home,
          pose == _Pose.home && !_picking,
          Appear(
            shown: !_covered,
            after: const Duration(milliseconds: 120),
            child: Row(
              children: [
                SizedBox(width: _p.button),
                Expanded(
                  child: SpeakWords(
                    said: said,
                    tall: _p.button,
                    gap: gap,
                    onSpeak: action,
                    swap: _swap(_homeDialect, tone),
                  ),
                ),
                SizedBox(
                  width: tool,
                  child: ActionMark(
                    icon: Icons.graphic_eq_rounded,
                    label: strings.openAudio,
                    color: tone.resume,
                    width: tool - 10,
                    tall: _p.button,
                    onTap: _free ? widget.onAudio : null,
                  ),
                ),
                SizedBox(
                  width: tool,
                  child: WordsDoor(
                    builder: (context) => ActionMark(
                      icon: Icons.playlist_add_rounded,
                      label: strings.myWords,
                      color: tone.fresh,
                      width: tool - 10,
                      tall: _p.button,
                      onTap: widget.store == null ? null : () => widget.onWords(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          from: .5,
          also: () => 1 - ramp(_pick.x, 0, .6),
          rise: const Offset(0, 24),
        ),
      ),
    );
  }

  /// What can be done with the open note, above the button that shares it.
  Widget _acts(_Pose pose, Tone tone) {
    final settled = widget.heard == null;
    final actions = NoteActions(
      text: widget.text.text.trim(),
      dialect: widget.dialect,
      voice: widget.voice ?? Note.voiceOf(widget.id),
    );
    final now = pose == _Pose.note && settled && !_empty && !_typing;
    final items = [
      actions.copy(),
      actions.picture(),
      actions.grammar(),
      ActionMark(
        icon: Icons.mic_none_rounded,
        label: _strings.resume,
        color: tone.resume,
        onTap: _free ? widget.onRecord : null,
      ),
      ActionMark(
        icon: Icons.add_rounded,
        label: _strings.newNote,
        color: tone.fresh,
        onTap: widget.onNew,
      ),
    ];
    return Positioned(
      left: _Places.edge,
      right: _Places.edge,
      top: _p.actsTop,
      height: ActionMark.height,
      child: Row(
        children: [
          for (final (i, item) in items.indexed)
            Expanded(
              child: Appear(
                shown: now,
                after: Duration(milliseconds: 60 + 45 * i),
                child: item,
              ),
            ),
        ],
      ),
    );
  }

  Widget _error(String error, _Pose pose, Tone tone) => Positioned(
    left: _Places.edge,
    right: _Places.edge,
    bottom:
        _p.screen.height -
        (pose == _Pose.home
            ? _p.bottom - _p.button - 12
            : _typing
            ? _p.keyboard - 12
            : _p.actsTop - 8),
    child: Appear(
      key: ValueKey(error),
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.ink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(error, style: _errorStyle.copyWith(color: tone.ground)),
          ),
        ),
      ),
    ),
  );
}

/// What stands beside the record button: what it does, and the dialect below that.
class SpeakWords extends StatelessWidget {
  const SpeakWords({
    super.key,
    required this.said,
    required this.tall,
    required this.gap,
    required this.onSpeak,
    required this.swap,
  });
  final String said;
  final double tall, gap;
  final VoidCallback? onSpeak;
  final Widget swap;

  static String of(Status status, Strings strings) => switch (status) {
    Status.loading => strings.loading,
    Status.failed => strings.retry,
    _ => strings.speak,
  };

  /// How wide each of the two tools after the words is, and the gap before them.
  static ({double tool, double gap}) measures(Size screen) =>
      screen.width < 350 ? (tool: 60, gap: 8) : (tool: 72, gap: 13);

  @override
  Widget build(BuildContext context) {
    final ink = Tone.of(context).ink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Pressable(
              onTap: onSpeak,
              child: Container(
                height: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: gap),
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  layoutBuilder: (current, previous) => Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [...previous, ?current],
                  ),
                  child: LayoutBuilder(
                    key: ValueKey(said),
                    builder: (_, room) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: said.length <= 9
                          ? Text(said, style: label(20, color: ink))
                          : SizedBox(
                              // Room for the longest word, or it would be cut.
                              width: max(
                                room.maxWidth,
                                MediaQuery.textScalerOf(context).scale(98),
                              ),
                              child: Text(said, style: label(15, color: ink)),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: tall * .52,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: gap),
              child: swap,
            ),
          ),
        ),
      ],
    );
  }
}

/// The message on a home screen that has no notes yet.
class FirstMessage extends StatelessWidget {
  const FirstMessage(this.text, {super.key});
  final String text;

  static const padding = EdgeInsets.symmetric(horizontal: Message.side, vertical: 14);

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: tone.card, borderRadius: Message.corners()),
      child: Row(
        children: [
          Expanded(child: Text(text, style: Message.small(tone.ink))),
          const SizedBox(width: 14),
          IconRound(Icons.edit_outlined, color: tone.fresh),
        ],
      ),
    );
  }
}

/// Scrolls the words of the open message. As they become editable, the old place and
/// the new one are both there for a moment, which `position` does not allow.
class _WordsScroll extends ScrollController {
  _WordsScroll({super.initialScrollOffset});

  /// The newest place; null while there is none.
  ScrollPosition? get now => positions.lastOrNull;
}

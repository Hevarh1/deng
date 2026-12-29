import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Words as they are being heard. Each one fades in, pale while it may still
/// change, and darkens once it is certain.
class LiveWords extends StatefulWidget {
  const LiveWords({
    super.key,
    required this.settled,
    required this.unsure,
    required this.style,
    required this.pale,
    this.strut,
  });
  final String settled, unsure;
  final TextStyle style;
  final Color pale;
  final StrutStyle? strut;

  @override
  State<LiveWords> createState() => _LiveWordsState();
}

class _LiveWordsState extends State<LiveWords> with SingleTickerProviderStateMixin {
  static final _word = RegExp(r'\s*\S+\s*');
  static const _fade = .5;

  late final Ticker _ticker;
  var _now = 0.0;
  var _started = 0.0;

  /// When each word came, and when it became certain.
  final _came = <double>[];
  final _settled = <double>[];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      setState(() => _now = _started + elapsed.inMicroseconds / 1e6);
      final latest = [..._came, ..._settled].fold(-1.0, (a, b) => a > b ? a : b);
      if (_now - latest > _fade) _ticker.stop();
    });
    // What was there before this recording does not come in again.
    final before = _word.allMatches(widget.settled).length;
    _came.addAll(List.filled(before, -9));
    _settled.addAll(List.filled(before, -9));
    _note();
  }

  @override
  void didUpdateWidget(LiveWords old) {
    super.didUpdateWidget(old);
    if (old.settled != widget.settled || old.unsure != widget.unsure) _note();
  }

  void _note() {
    final certain = _word.allMatches(widget.settled).length;
    final all = certain + _word.allMatches(widget.unsure).length;
    if (_came.length > all) _came.removeRange(all, _came.length);
    if (_settled.length > certain) _settled.removeRange(certain, _settled.length);
    var next = _now;
    // One after another, even when several come at once, but never for long.
    final step = min(.05, .4 / max(1, all - _came.length));
    while (_came.length < all) {
      _came.add(next);
      next += step;
    }
    while (_settled.length < certain) {
      _settled.add(_now);
    }
    if (!_ticker.isActive && all > 0 && _came.last > _now - _fade ||
        !_ticker.isActive && _settled.isNotEmpty && _settled.last > _now - _fade) {
      _started = _now;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  double _since(double time) => ((_now - time) / _fade).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final words = [
      ..._word.allMatches(widget.settled).map((m) => m[0]!),
      ..._word.allMatches(widget.unsure).map((m) => m[0]!),
    ];
    final still = MediaQuery.disableAnimationsOf(context);
    final spans = <TextSpan>[];
    final done = StringBuffer();
    void flush() {
      if (done.isEmpty) return;
      spans.add(TextSpan(text: done.toString()));
      done.clear();
    }

    for (final (i, word) in words.indexed) {
      final certain = i < _settled.length ? (still ? 1.0 : _since(_settled[i])) : 0.0;
      final here = still ? 1.0 : Curves.easeOut.transform(_since(_came[i]));
      if (certain == 1 && here == 1) {
        done.write(word);
        continue;
      }
      flush();
      final color = Color.lerp(widget.pale, widget.style.color, certain)!;
      spans.add(
        TextSpan(
          text: word,
          style: TextStyle(color: color.withValues(alpha: color.a * here)),
        ),
      );
    }
    flush();
    return Text.rich(
      TextSpan(children: spans),
      style: widget.style,
      strutStyle: widget.strut,
    );
  }
}

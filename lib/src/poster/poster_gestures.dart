import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'poster.dart';
import 'word_style.dart';

/// Lets a finger drag the words of the poster in [child], and two fingers resize
/// and turn them. A touch beside the words moves and zooms the [photo], if there is
/// one to move, and is left to the page swipe if there is not.
class PosterGestures extends StatefulWidget {
  const PosterGestures({
    super.key,
    required this.style,
    required this.onChanged,
    required this.touchesWords,
    required this.format,
    required this.photo,
    required this.onPhoto,
    required this.onGrip,
    required this.onTapWords,
    required this.child,
  });
  final WordStyle style;
  final ValueChanged<WordStyle> onChanged;

  /// Whether a point, as a share of the poster's width and height, is on the words.
  final bool Function(Offset point) touchesWords;
  final PosterFormat format;
  final PosterPhoto? photo;
  final ValueChanged<PosterPhoto> onPhoto;

  /// Called with what the fingers have hold of, and null when they let go.
  final ValueChanged<Grip?> onGrip;

  /// Called when the words are touched and let go without being moved.
  final VoidCallback onTapWords;
  final Widget child;

  @override
  State<PosterGestures> createState() => _PosterGesturesState();
}

class _PosterGesturesState extends State<PosterGestures> {
  /// How near to the middle, or to level, the words are pulled into place.
  static const _snapDistance = .015;
  static const _snapAngle = 4 * pi / 180;

  /// Decided by the first finger, and kept until the last one is lifted.
  Grip? _grip;
  late WordStyle _from;
  PosterPhoto? _fromPhoto;
  late Offset _touched;

  /// When the words were touched; null once they have been moved.
  Duration? _tapped;
  final _clock = Stopwatch()..start();

  Offset _share(Offset local) {
    final size = context.size!;
    return Offset(local.dx / size.width, local.dy / size.height);
  }

  bool _accepts(Offset local) {
    // A second finger may land anywhere, also beside small words.
    if (_grip != null) {
      _tapped = null;
      return true;
    }
    if (widget.touchesWords(_share(local))) {
      _grip = Grip.words;
      _tapped = _clock.elapsed;
    } else if (widget.photo != null) {
      _grip = Grip.photo;
    }
    return _grip != null;
  }

  void _start(ScaleStartDetails details) {
    _from = widget.style;
    _fromPhoto = widget.photo;
    _touched = _share(details.localFocalPoint);
    widget.onGrip(_grip);
  }

  void _update(ScaleUpdateDetails details) {
    final at = _share(details.localFocalPoint);
    if (_grip == Grip.photo) {
      if (_fromPhoto case final photo?) {
        widget.onPhoto(
          photo.pulled(widget.format.size, _touched, at, photo.zoom * details.scale),
        );
      }
      return;
    }
    if ((at - _touched).distance > .008) _tapped = null;
    if (_tapped != null) return;
    double snap(double value, double reach) => value.abs() < reach ? 0 : value;
    final moved = _from.offset + at - _touched;
    final turned = (_from.angle + details.rotation + pi) % (2 * pi) - pi;
    final next = widget.style.copyWith(
      offset: Offset(snap(moved.dx, _snapDistance), snap(moved.dy, _snapDistance)),
      angle: snap(turned, _snapAngle),
      scale: (_from.scale * details.scale).clamp(WordStyle.minScale, WordStyle.maxScale),
    );
    final centred = next.offset.dx == 0 && widget.style.offset.dx != 0;
    final levelled = next.angle == 0 && widget.style.angle != 0;
    if (centred || levelled) HapticFeedback.selectionClick();
    widget.onChanged(next);
  }

  void _end(ScaleEndDetails details) {
    if (details.pointerCount == 0) _letGo();
  }

  void _letGo() {
    if (_grip == null) return;
    _grip = null;
    widget.onGrip(null);
    if (_tapped case final since?) {
      _tapped = null;
      if (_clock.elapsed - since < const Duration(milliseconds: 260)) widget.onTapWords();
    }
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    gestures: {
      _GripRecognizer: GestureRecognizerFactoryWithHandlers<_GripRecognizer>(
        _GripRecognizer.new,
        (recognizer) => recognizer
          ..accepts = _accepts
          ..onStart = _start
          ..onUpdate = _update
          ..onEnd = _end
          ..onLeft = _letGo,
      ),
    },
    child: widget.child,
  );
}

/// Claims a touch at once, before the page view can take it for a swipe.
class _GripRecognizer extends ScaleGestureRecognizer {
  late bool Function(Offset local) accepts;

  /// Called when no finger is left, however that came about.
  late VoidCallback onLeft;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      super.isPointerAllowed(event) && accepts(event.localPosition);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    super.didStopTrackingLastPointer(pointer);
    onLeft();
  }
}

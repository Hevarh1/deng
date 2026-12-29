import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'dialect.dart';
import 'grammar.dart';
import 'moves.dart';
import 'notes.dart';
import 'poster/poster_studio.dart';
import 'theme.dart';

/// Where the share menu points to; iOS requires one.
Rect? shareOrigin(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
}

void shareText(BuildContext context, String text) => SharePlus.instance.share(
  ShareParams(text: text, sharePositionOrigin: shareOrigin(context)),
);

/// Deletes [notes] at once, and offers to bring all of them back.
void deleteNotes(
  BuildContext context,
  NoteStore store,
  List<Note> notes,
  Dialect dialect,
) {
  final strings = dialect.strings;
  store.removeAll([for (final note in notes) note.id]);
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(
          notes.length == 1
              ? strings.deleted
              : strings.deletedMany.replaceFirst('{n}', '${notes.length}'),
          textDirection: dialect.direction,
        ),
        duration: const Duration(seconds: 7),
        // Above the record button, which can be used all the while.
        margin: const EdgeInsets.fromLTRB(22, 0, 22, 108),
        persist: false,
        action: SnackBarAction(label: strings.undo, onPressed: () => store.putAll(notes)),
      ),
    );
}

/// What can be done with the [text] of a note. Copying is off while there is none.
class NoteActions {
  const NoteActions({required this.text, required this.dialect, required this.voice});
  final String text;
  final Dialect dialect;
  final List<double> voice;

  Strings get _strings => dialect.strings;

  Widget copy() => _Copy(text: text, strings: _strings);

  Widget picture() => Builder(
    builder: (context) => ActionMark(
      icon: Icons.image_outlined,
      label: _strings.picture,
      color: Tone.of(context).picture,
      onTap: () => reveal<void>(
        context,
        PosterStudio(text: text, dialect: dialect, voice: voice),
        color: Tone.of(context).picture,
      ),
    ),
  );

  Widget grammar() => Builder(
    builder: (context) => ActionMark(
      icon: Icons.spellcheck_rounded,
      label: _strings.grammar,
      color: Tone.of(context).grammar,
      onTap: text.isEmpty ? null : () => fixGrammar(context, text, dialect),
    ),
  );
}

/// An icon in a soft round of its [color], with its word below.
class ActionMark extends StatelessWidget {
  const ActionMark({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    this.width = 104,
    this.tall = height,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  /// The widest its word can be on one line.
  final double width;

  /// The room it has, for a word that may need a second line.
  final double tall;

  static const height = 64.0;

  @override
  Widget build(BuildContext context) {
    final ink = Tone.of(context).ink;
    return Pressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48),
        child: SizedBox(
          height: tall,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconRound(icon, color: color),
              const SizedBox(height: 5),
              // Only the word shrinks for want of room: the rounds stay alike.
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.textScalerOf(context).scale(width),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          label,
                          key: ValueKey(label),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          style: body(13, weight: 600, color: ink, height: 1.35),
                        ),
                      ),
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
}

class IconRound extends StatelessWidget {
  const IconRound(this.icon, {super.key, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: Tone.tint(color), shape: BoxShape.circle),
    child: MorphIcon(icon, size: 22, color: color),
  );
}

class _Copy extends StatefulWidget {
  const _Copy({required this.text, required this.strings});
  final String text;
  final Strings strings;

  @override
  State<_Copy> createState() => _CopyState();
}

class _CopyState extends State<_Copy> {
  Timer? _copied;

  @override
  void didUpdateWidget(_Copy old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _copied?.cancel();
  }

  @override
  void dispose() {
    _copied?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    unawaited(HapticFeedback.lightImpact());
    if (!mounted) return;
    _copied?.cancel();
    setState(
      () => _copied = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() {});
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copied = _copied?.isActive ?? false;
    return ActionMark(
      icon: copied ? Icons.check_rounded : Icons.copy_rounded,
      label: copied ? widget.strings.copied : widget.strings.copy,
      color: Tone.of(context).copy,
      onTap: widget.text.isEmpty ? null : _copy,
    );
  }
}

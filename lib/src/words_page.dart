import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dialect.dart';
import 'message.dart';
import 'moves.dart';
import 'notes.dart';
import 'recognizer.dart';
import 'theme.dart';
import 'words_opening.dart';

/// The names and words the user has taught the app to listen for, as messages of
/// one word each, the newest next to where it was written.
class WordsPage extends StatefulWidget {
  const WordsPage({super.key, required this.store, required this.dialect, this.flight});
  final NoteStore store;
  final Dialect dialect;

  /// What brings it in and takes it away; without one it is simply there.
  final WordsFlight? flight;

  @override
  State<WordsPage> createState() => _WordsPageState();
}

class _WordsPageState extends State<WordsPage> {
  final _word = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _places = Places();
  late final _flight = widget.flight ?? WordsFlight.landed();

  /// Those that came with the page, which the round hands out.
  late final _handed = {...widget.store.words};

  Strings get _strings => widget.dialect.strings;

  @override
  void dispose() {
    _word.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _add() {
    _places.hold();
    if (widget.store.addWord(_word.text)) HapticFeedback.lightImpact();
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _word.clear();
    _focus.requestFocus();
  }

  /// Makes a waiting word the newest, so that it is listened for.
  void _useAgain(String word) {
    _places.hold();
    HapticFeedback.lightImpact();
    widget.store.addWord(word);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _remove(String word) {
    _places.hold();
    _handed.remove(word);
    HapticFeedback.lightImpact();
    widget.store.removeWord(word);
  }

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return AnnotatedRegion(
      value: systemBars(tone),
      child: Directionality(
        textDirection: widget.dialect.direction,
        child: InFlight.ground(
          _flight,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InFlight.softly(_flight, child: _header(tone)),
                  Expanded(child: _words(tone)),
                  _writing(tone),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(Tone tone) => SizedBox(
    height: 56,
    child: Row(
      children: [
        const SizedBox(width: 10),
        Pressable(
          label: _strings.back,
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
              child: Text(_strings.myWords, style: label(22, color: tone.ink)),
            ),
          ),
        ),
        const SizedBox(width: 22),
      ],
    ),
  );

  Widget _words(Tone tone) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) => Align(
      alignment: Alignment.bottomCenter,
      child: InFlight.window(
        _flight,
        child: ValueListenableBuilder(
          valueListenable: _flight.inPlace,
          builder: (_, inPlace, child) => SingleChildScrollView(
            controller: _scroll,
            reverse: true,
            // On their way the words come in from below it.
            clipBehavior: inPlace ? Clip.hardEdge : Clip.none,
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
            child: child,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: InFlight.softly(
                  _flight,
                  child: Text(
                    _strings.wordsHelp,
                    style: body(16, weight: 500, color: tone.faded, height: 1.7),
                  ),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                verticalDirection: VerticalDirection.up,
                children: _sorted(tone),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// One list for both kinds, so that a word glides from one to the other.
  List<Widget> _sorted(Tone tone) {
    final (:heard, :waiting) = sortWords(widget.store.words);
    return [
      for (final word in heard) _place(word, tone),
      if (waiting.isNotEmpty) ...[
        // The two kinds never share a line.
        const SizedBox(key: ValueKey(#apart), width: double.infinity, height: 6),
        for (final word in waiting) _place(word, tone, waits: true),
        _why(waiting, tone),
      ],
    ];
  }

  /// Why some words wait, above them.
  Widget _why(List<String> waiting, Tone tone) => SizedBox(
    key: const ValueKey(#why),
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InFlight.softly(
        _flight,
        child: Glide(
          places: _places,
          child: Text(
            [
              if (waiting.any(canBeHeard)) _strings.wordsWaiting,
              if (!waiting.every(canBeHeard)) _strings.wordsShort,
            ].join(' '),
            style: body(14.5, weight: 500, color: tone.faded, height: 1.6),
          ),
        ),
      ),
    ),
  );

  Widget _place(String word, Tone tone, {bool waits = false}) {
    final chip = Glide(places: _places, child: _chip(word, tone, waits));
    return InFlight.word(
      _flight,
      word,
      key: ValueKey(word),
      child: _handed.contains(word) ? chip : Appear(child: chip),
    );
  }

  Widget _chip(String word, Tone tone, bool waits) => DecoratedBox(
    decoration: BoxDecoration(
      color: waits
          ? Color.alphaBlend(tone.card.withValues(alpha: .45), tone.ground)
          : tone.card,
      borderRadius: Message.corners(),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(start: 17),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: waits && canBeHeard(word)
                ? Pressable(
                    label: '${_strings.useAgain} $word',
                    onTap: () => _useAgain(word),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      child: Align(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: _name(word, tone.faded),
                      ),
                    ),
                  )
                : _name(word, waits ? tone.faded : tone.ink),
          ),
          Pressable(
            label: '${_strings.delete} $word',
            onTap: () => _remove(word),
            child: SizedBox.square(
              dimension: 48,
              child: Icon(Icons.close_rounded, size: 18, color: tone.faded),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _name(String word, Color color) =>
      Text(word, style: body(17, weight: 600, color: color));

  Widget _writing(Tone tone) => Padding(
    padding: EdgeInsets.fromLTRB(22, 6, 22, 12 + MediaQuery.paddingOf(context).bottom),
    child: Row(
      children: [
        Expanded(
          child: InFlight.field(
            _flight,
            child: TextField(
              controller: _word,
              focusNode: _focus,
              maxLength: 40,
              onSubmitted: (_) => _add(),
              style: body(17, weight: 600, color: tone.ink),
              decoration: InputDecoration(counterText: '', hintText: _strings.wordHint),
            ),
          ),
        ),
        const SizedBox(width: 10),
        InFlight.round(
          _flight,
          child: Pressable(
            label: _strings.add,
            onTap: _add,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(color: tone.fresh, shape: BoxShape.circle),
              child: Icon(Icons.add_rounded, size: 27, color: tone.onAccent),
            ),
          ),
        ),
      ],
    ),
  );
}

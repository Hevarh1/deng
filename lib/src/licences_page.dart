import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dialect.dart';
import 'moves.dart';
import 'settings_page.dart';
import 'theme.dart';

/// The engine that has a row of its own.
const _engine = 'tinyasr';

/// The licences of what is not from Flutter itself, which come first.
const _own = {
  'tinyasr': 'assets/licences/tinyasr.txt',
  'Silero VAD': 'assets/licences/silero.txt',
  'Noto Kufi Arabic': 'assets/fonts/OFL-NotoKufiArabic.txt',
  'Vazirmatn': 'assets/fonts/OFL-Vazirmatn.txt',
  'Marhey': 'assets/fonts/OFL-Marhey.txt',
  'Playpen Sans Arabic': 'assets/fonts/OFL-PlaypenSansArabic.txt',
  'Reem Kufi': 'assets/fonts/OFL-ReemKufi.txt',
  'Noto Naskh Arabic': 'assets/fonts/OFL-NotoNaskhArabic.txt',
  'Amiri': 'assets/fonts/OFL-Amiri.txt',
  'Katibeh': 'assets/fonts/OFL-Katibeh.txt',
};

/// Tells Flutter of the licences that it does not know of by itself.
void registerLicences() => LicenseRegistry.addLicense(() async* {
  for (final MapEntry(key: name, value: path) in _own.entries) {
    yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(path));
  }
  yield const LicenseEntryWithLineBreaks(['Deng: source code'], _source);
});

/// Of the app itself. The GPL wants whoever has the app to be told where its code is.
/// It stands among the others by its name.
const _source =
    'Deng is free software under the GNU General Public License, version 3 or later. '
    'It comes without any warranty.\n\n'
    'Source code: https://github.com/Hevarh1/deng';

/// Licence texts, and everything that they are the licence of.
typedef Licence = ({List<String> names, List<LicenseEntry> entries});

/// The engine's licence, and all the others: a text that several things share is there
/// once, under all of their names. Own ones first, then by name.
Future<({Licence engine, List<Licence> others})> gatherLicences() async {
  final engine = <LicenseEntry>[];
  final texts = <String, (LicenseEntry, Set<String>)>{};
  await for (final entry in LicenseRegistry.licenses) {
    final names = entry.packages.toSet();
    if (names.remove(_engine)) engine.add(entry);
    if (names.isEmpty) continue;
    // The text as it is, which costs less than laying out its paragraphs.
    final text = switch (entry) {
      LicenseEntryWithLineBreaks(:final text) => text,
      _ => [for (final one in entry.paragraphs) one.text].join('\n\n'),
    };
    texts.putIfAbsent(text, () => (entry, {})).$2.addAll(names);
  }

  final first = _own.keys.toList();
  int order(String a, String b) {
    final (x, y) = (first.indexOf(a), first.indexOf(b));
    if (x >= 0 || y >= 0) return (x < 0 ? first.length : x) - (y < 0 ? first.length : y);
    return a.toLowerCase().compareTo(b.toLowerCase());
  }

  // Texts under the very same names share a heading.
  final others = <String, Licence>{};
  for (final (entry, names) in texts.values) {
    final sorted = names.toList()..sort(order);
    others
        .putIfAbsent(sorted.join(', '), () => (names: sorted, entries: []))
        .entries
        .add(entry);
  }
  int byNames(Licence a, Licence b) {
    for (var i = 0; i < a.names.length && i < b.names.length; i++) {
      final found = order(a.names[i], b.names[i]);
      if (found != 0) return found;
    }
    return a.names.length - b.names.length;
  }

  return (
    engine: (names: [_engine], entries: engine),
    others: others.values.toList()..sort(byNames),
  );
}

/// What the app is made with: the engine, and behind one row everything else.
class LicencesPage extends StatefulWidget {
  const LicencesPage({super.key, required this.dialect});
  final Dialect dialect;

  @override
  State<LicencesPage> createState() => _LicencesPageState();
}

class _LicencesPageState extends State<LicencesPage> {
  late final Future<({Licence engine, List<Licence> others})> _all = gatherLicences();

  @override
  Widget build(BuildContext context) {
    final strings = widget.dialect.strings;
    final all = _all;
    return Directionality(
      textDirection: widget.dialect.direction,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(title: strings.licences, back: strings.back),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    22,
                    8,
                    22,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    _row(
                      _engine,
                      quiet: false,
                      licences: all.then((all) => [all.engine]),
                    ),
                    _row(
                      strings.others,
                      quiet: true,
                      licences: all.then((all) => all.others),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A way to some licences; [quiet] for all those that are not the engine's.
  Widget _row(
    String name, {
    required bool quiet,
    required Future<List<Licence>> licences,
  }) => Builder(
    builder: (context) {
      final tone = Tone.of(context);
      return Pressable(
        label: name,
        onTap: () => reveal<void>(
          context,
          _LicencePage(name, licences, widget.dialect, named: quiet),
          color: tone.card,
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: quiet ? null : tone.card,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: body(
                    16,
                    weight: quiet ? 500 : 700,
                    color: quiet ? tone.faded : tone.ink,
                    height: 1.4,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_rounded, size: 19, color: tone.faded),
            ],
          ),
        ),
      );
    },
  );
}

/// The licences themselves, which are in English, as one text.
class _LicencePage extends StatefulWidget {
  const _LicencePage(this.title, this.licences, this.dialect, {required this.named});
  final String title;
  final Future<List<Licence>> licences;
  final Dialect dialect;

  /// Whether each has its names above it.
  final bool named;

  @override
  State<_LicencePage> createState() => _LicencePageState();
}

class _LicencePageState extends State<_LicencePage> {
  /// Headings and paragraphs, as far as they have been needed: laying out the
  /// paragraphs of everything at once would hold up the opening of the page.
  final _lines = <Object>[];
  var _taken = 0;

  Object? _line(List<Licence> licences, int i) {
    while (i >= _lines.length && _taken < licences.length) {
      final (:names, :entries) = licences[_taken++];
      if (widget.named) _lines.add(names.join(', '));
      for (final (j, entry) in entries.indexed) {
        if (j > 0) _lines.add(const LicenseParagraph('', 0));
        _lines.addAll(entry.paragraphs);
      }
    }
    return i < _lines.length ? _lines[i] : null;
  }

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return Directionality(
      textDirection: widget.dialect.direction,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(title: widget.title, back: widget.dialect.strings.back),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: FutureBuilder(
                    future: widget.licences,
                    builder: (context, found) => ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        22,
                        8,
                        22,
                        24 + MediaQuery.paddingOf(context).bottom,
                      ),
                      itemBuilder: (_, i) => switch (_line(found.data ?? const [], i)) {
                        final String names => _heading(names, tone, first: i == 0),
                        final LicenseParagraph paragraph => _paragraph(paragraph, tone),
                        _ => null,
                      },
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

  Widget _heading(String names, Tone tone, {required bool first}) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 22, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(names, style: label(15, weight: 800, color: tone.ink)),
    ),
  );

  Widget _paragraph(LicenseParagraph paragraph, Tone tone) {
    final centred = paragraph.indent == LicenseParagraph.centeredIndent;
    return Padding(
      padding: EdgeInsets.only(left: centred ? 0 : 14.0 * paragraph.indent, bottom: 10),
      child: Text(
        paragraph.text,
        textAlign: centred ? TextAlign.center : TextAlign.start,
        style: body(13.5, weight: centred ? 700 : 400, color: tone.ink, height: 1.55),
      ),
    );
  }
}

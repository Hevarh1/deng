import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dialect.dart';
import 'moves.dart';
import 'settings_page.dart';
import 'theme.dart';

/// The licences of what is not from Flutter itself, first on the page.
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
});

/// What the app is made with, and the licence of each.
class LicencesPage extends StatefulWidget {
  const LicencesPage({super.key, required this.dialect});
  final Dialect dialect;

  @override
  State<LicencesPage> createState() => _LicencesPageState();
}

class _LicencesPageState extends State<LicencesPage> {
  late final Future<List<(String, List<LicenseEntry>)>> _all = _read();

  static Future<List<(String, List<LicenseEntry>)>> _read() async {
    final found = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        (found[package] ??= []).add(entry);
      }
    }
    final others = found.keys.where((name) => !_own.containsKey(name)).toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [
      for (final name in [..._own.keys, ...others])
        if (found[name] case final entries?) (name, entries),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final strings = widget.dialect.strings;
    return Directionality(
      textDirection: widget.dialect.direction,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(title: strings.licences, back: strings.back),
              Expanded(
                child: FutureBuilder(
                  future: _all,
                  builder: (context, all) => ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      22,
                      8,
                      22,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: all.data?.length ?? 0,
                    itemBuilder: (context, i) {
                      final (name, entries) = all.data![i];
                      return Builder(
                        builder: (context) => Pressable(
                          label: name,
                          onTap: () => reveal<void>(
                            context,
                            _LicencePage(name, entries, strings),
                            color: tone.card,
                          ),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 54),
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: tone.card,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            // The names are in Latin letters in either dialect.
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: body(
                                      16,
                                      weight: _own.containsKey(name) ? 700 : 500,
                                      color: tone.ink,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 19,
                                  color: tone.faded,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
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

/// The licences themselves, which are in English.
class _LicencePage extends StatelessWidget {
  const _LicencePage(this.name, this.entries, this.strings);
  final String name;
  final List<LicenseEntry> entries;
  final Strings strings;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final paragraphs = [for (final entry in entries) ...entry.paragraphs];
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(title: name, back: strings.back),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    22,
                    8,
                    22,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: paragraphs.length,
                  itemBuilder: (_, i) {
                    final paragraph = paragraphs[i];
                    final centred = paragraph.indent == LicenseParagraph.centeredIndent;
                    return Padding(
                      padding: EdgeInsets.only(
                        left: centred ? 0 : 14.0 * paragraph.indent,
                        bottom: 10,
                      ),
                      child: Text(
                        paragraph.text,
                        textAlign: centred ? TextAlign.center : TextAlign.start,
                        style: body(
                          13.5,
                          weight: centred ? 700 : 400,
                          color: tone.ink,
                          height: 1.55,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

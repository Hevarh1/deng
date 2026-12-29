import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dialect.dart';
import 'moves.dart';
import 'theme.dart';

/// The assistants a text can be handed to, by the name of their Android app and
/// the page to open where that is not installed.
enum Assistant {
  chatGpt('ChatGPT', 'com.openai.chatgpt', 'https://chatgpt.com/', asks: true),
  gemini(
    'Gemini',
    'com.google.android.apps.bard',
    'https://gemini.google.com/app',
    opens: 'https://gemini.google.com/chat',
  ),
  claude('Claude', 'com.anthropic.claude', 'https://claude.ai/new', asks: true);

  const Assistant(this.label, this.package, this.page, {this.asks = false, String? opens})
    : _opens = opens ?? page;
  final String label, package, page;

  /// The address that an iPhone opens in the app itself. Which ones do is in each
  /// site's apple-app-site-association file.
  final String _opens;

  /// Whether [page] can be given the question in its address.
  final bool asks;

  /// The address that opens the iPhone app with [prompt] in it, where it takes one.
  /// It never reaches a website, so it can be as long as the text.
  String linkFor(String prompt) =>
      asks ? '$_opens?q=${Uri.encodeComponent(prompt)}' : _opens;

  /// The page to open for [prompt]. One that is too long for an address is left
  /// out: it is on the clipboard.
  String pageFor(String prompt) {
    final address = '$page?q=${Uri.encodeComponent(prompt)}';
    return asks && address.length <= 8000 ? address : page;
  }
}

/// What an assistant is asked to do with [text]. The instructions are in English: small
/// models then keep closer to what was said, and it takes less of a page's address. The
/// examples are general mistakes in the dialect, never words of one text.
String grammarPrompt(String text, Dialect dialect) => switch (dialect) {
  Dialect.sorani =>
    '''
The text below is Sorani Kurdish. A phone turned speech into this text, so it misheard some words.

Check it word by word. Is it a real Sorani word that people use? Does it make sense in this sentence? If not, replace it with the real Sorani word that sounds closest and makes sense. Never invent a word that does not exist in Sorani.

Common mistakes:
1. «گ» became «ج», and «ک» became «چ»: جەورە → گەورە, چەس → کەس.
2. The «ئە» at the start of a verb became «مە»: من مەزانم → من ئەزانم. «مە» is only for telling someone not to do something: مەڕۆ.
3. Words were joined or split: پێمخۆشە → پێم خۆشە.
4. Similar letters: ر/ڕ, ل/ڵ, و/ۆ/وو, ی/ێ, ب/پ, د/ت, س/ز.

Do not change correct words, names of people and places, or everyday English words. Keep the speaker's dialect: do not turn «ئەچم» into «دەچم», or «دەچم» into «ئەچم». Add nothing and do not translate.
Write only the corrected Sorani text, with no explanation.

The text:
$text''',
  Dialect.kurmanji =>
    '''
The text below is Kurmanji Kurdish. A phone turned speech into this text, so it misheard some words.

Check it word by word. Is it a real Kurmanji word that people use? Does it make sense in this sentence? If not, replace it with the real Kurmanji word that sounds closest and makes sense. Never invent a word that does not exist in Kurmanji.

Common mistakes:
1. Similar letters: e/ê, i/î, u/û, c/ç, s/ş, k/q/x, f/v, b/p, d/t, z/s: sepze → sebze.
2. The start of a verb (di-, bi-, na-, ne-) is wrong or missing: ez tizanim → ez dizanim.
3. Words were joined or split: jibote → ji bo te.
4. Names of people and places were written in lower case. A word after a greeting, or before «jî», is often a name: silav azad → silav Azad. Keep the name and only give it a capital letter. Never turn a name into another word.

If you are not sure about a word, leave it as it is. Do not change correct words, swap them for synonyms, or change everyday English words. Keep the speaker's dialect. Add nothing and do not translate.
Write only the corrected Kurmanji text, with no explanation.

The text:
$text''',
};

/// Lets the user choose an assistant and hands it the text with the question. The
/// app itself stays offline: the other app does the sending.
Future<void> fixGrammar(BuildContext context, String text, Dialect dialect) async {
  final assistant = await showModalBottomSheet<Assistant>(
    context: context,
    backgroundColor: Tone.of(context).ground,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _Assistants(dialect),
  );
  if (assistant == null || !context.mounted) return;
  final prompt = grammarPrompt(text, dialect);
  // An app may open without taking the text, so it can always be pasted.
  await Clipboard.setData(ClipboardData(text: prompt));
  try {
    await const MethodChannel('deng/assistant').invokeMethod<void>('ask', {
      'package': assistant.package,
      'text': prompt,
      'link': assistant.linkFor(prompt),
      'page': assistant.pageFor(prompt),
      'hint': dialect.strings.pasteHint,
    });
  } catch (e) {
    debugPrint('Could not open ${assistant.label}: $e');
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(dialect.strings.copied, textDirection: dialect.direction),
          margin: const EdgeInsets.fromLTRB(22, 0, 22, 108),
        ),
      );
  }
}

class _Assistants extends StatelessWidget {
  const _Assistants(this.dialect);
  final Dialect dialect;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return Directionality(
      textDirection: dialect.direction,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  dialect.strings.fixGrammar,
                  style: label(21, weight: 800, color: tone.ink),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dialect.strings.grammarHelp,
                style: body(14.5, weight: 500, color: tone.faded),
              ),
              const SizedBox(height: 16),
              for (final assistant in Assistant.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Pressable(
                    label: assistant.label,
                    onTap: () => Navigator.pop(context, assistant),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 60),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: tone.card,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(assistant.label, style: label(18, color: tone.ink)),
                                // An iPhone can only open this one, not hand it a text.
                                if (!assistant.asks &&
                                    Theme.of(context).platform == TargetPlatform.iOS)
                                  Text(
                                    dialect.strings.pasteThere,
                                    style: body(13.5, weight: 500, color: tone.faded),
                                  ),
                              ],
                            ),
                          ),
                          Icon(Icons.open_in_new_rounded, size: 21, color: tone.grammar),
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
}

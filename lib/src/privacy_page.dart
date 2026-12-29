import 'package:flutter/material.dart';

import 'dialect.dart';
import 'settings_page.dart';
import 'theme.dart';

/// The privacy policy, in the words of PRIVACY.md. Google Play wants it in the app
/// too, and it has to be there without the internet.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key, required this.dialect});
  final Dialect dialect;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context), strings = dialect.strings;
    return Directionality(
      textDirection: dialect.direction,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(title: strings.privacy, back: strings.back),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    26,
                    8,
                    26,
                    28 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    Text(
                      strings.privacyText,
                      style: body(16, weight: 500, color: tone.ink, height: 1.7),
                    ),
                    for (final (title, text) in strings.privacyParts) ...[
                      const SizedBox(height: 22),
                      Semantics(
                        header: true,
                        child: Text(title, style: label(16, color: tone.ink)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        text,
                        style: body(15, weight: 500, color: tone.ink, height: 1.7),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

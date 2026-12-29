import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'src/home_page.dart';
import 'src/licences_page.dart';
import 'src/microphone.dart';
import 'src/opening.dart';
import 'src/settings.dart';
import 'src/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  registerLicences();
  final settings = await _settings();
  runApp(DengApp(microphone: Microphone(), settings: settings));
}

Future<Settings> _settings() async {
  try {
    final directory = await getApplicationSupportDirectory();
    final settings = Settings(File('${directory.path}/settings.json'));
    await settings.load();
    return settings;
  } catch (e) {
    debugPrint('Could not find where the settings are: $e');
    return Settings();
  }
}

class DengApp extends StatelessWidget {
  const DengApp({super.key, required this.microphone, required this.settings});
  final Microphone microphone;
  final Settings settings;

  @override
  Widget build(BuildContext context) => SettingsScope(
    settings: settings,
    child: Builder(
      builder: (context) => MaterialApp(
        title: 'Deng',
        debugShowCheckedModeBanner: false,
        theme: kurdishTheme(Brightness.light),
        darkTheme: kurdishTheme(Brightness.dark),
        themeMode: SettingsScope.of(context).theme,
        home: Opening(child: HomePage(microphone: microphone)),
      ),
    ),
  );
}

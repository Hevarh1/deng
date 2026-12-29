import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

/// As in pubspec.yaml; a test compares them.
const appVersion = '0.1.0';

/// Where its source is, which its licence asks to be told to whoever has the app.
const appSource = 'github.com/Hevarh1/deng';

/// What the user has set for the whole app. It is read before the first frame, so
/// that the app never starts in one look and changes to another.
class Settings extends ChangeNotifier {
  Settings([this._file]);

  /// Where they are kept; null keeps them only until the app closes.
  final File? _file;
  var _theme = ThemeMode.system;
  var _introduced = true, _postponed = false;
  Future<void> _writing = Future.value();

  ThemeMode get theme => _theme;

  set theme(ThemeMode value) {
    if (value == _theme) return;
    _theme = value;
    _save();
  }

  /// Whether the app has introduced itself, or never has to: only the first launch
  /// finds no file at all.
  bool get introduced => _introduced;

  set introduced(bool value) {
    if (value == _introduced) return;
    _introduced = value;
    _save();
  }

  /// Whether the introduction had to wait for something else. Then it is still to
  /// come, even for somebody who has notes by now.
  bool get postponed => _postponed;

  void postpone() {
    if (_introduced || _postponed) return;
    _postponed = true;
    _save();
  }

  void _save() {
    notifyListeners();
    final json = jsonEncode({'theme': _theme.name, 'introduced': _introduced});
    _writing = _writing.then((_) async {
      try {
        await _file?.writeAsString(json, flush: true);
      } catch (e) {
        debugPrint('Could not save the settings: $e');
      }
    });
  }

  /// Completes when every change so far is on disk.
  Future<void> get saved => _writing;

  /// Whatever goes wrong here, the app still has to open.
  Future<void> load() async {
    try {
      if (_file == null) return;
      if (!await _file.exists()) {
        _introduced = false;
        return;
      }
      final json = jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
      // Files from before there was an introduction do not say.
      _introduced = json['introduced'] != false;
      _postponed = !_introduced;
      _theme = ThemeMode.values.asNameMap()[json['theme']] ?? ThemeMode.system;
      notifyListeners();
    } catch (e) {
      debugPrint('Could not read the settings: $e');
    }
  }
}

/// Hands the [Settings] to the whole app.
class SettingsScope extends InheritedNotifier<Settings> {
  const SettingsScope({super.key, required Settings settings, required super.child})
    : super(notifier: settings);

  static Settings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;

  /// Only read once, and null where there is no app around it.
  static Settings? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SettingsScope>()?.notifier;
}

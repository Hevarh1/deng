import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'audio_import.dart';
import 'dialect.dart';
import 'home_view.dart';
import 'microphone.dart';
import 'model_store.dart';
import 'moves.dart';
import 'note_actions.dart';
import 'notes.dart';
import 'onboarding.dart';
import 'pcm.dart';
import 'recognizer.dart';
import 'tape.dart';
import 'transcript.dart';
import 'voice_print.dart';
import 'theme.dart';
import 'settings.dart';
import 'settings_page.dart';
import 'words_opening.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.microphone});
  final Microphone microphone;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _tape = Tape();
  final _progress = ValueNotifier<double>(0);
  late final AppLifecycleListener _lifecycle;

  Recognizer? _recognizer;
  NoteStore? _store;
  Completer<void>? _audioEnded;
  Timer? _saveSoon;

  var _status = Status.loading;
  var _dialect = Dialect.sorani;
  var _transcript = const Transcript();
  var _created = DateTime.now();
  String? _error;

  /// Whether a note is open, or being made: the one that was [_created] then.
  var _opened = false;

  /// The shape of the voice this note was made from.
  List<double>? _voice;

  /// How long it is; null if the note was typed, or saved before this was kept.
  Duration? _length;

  /// The audio file this note was made from, ready to be read again in the other
  /// dialect, and the text that came out of it.
  String? _imported;
  var _importedText = '';
  var _cancelled = false;

  /// Audio on its way from another app, and audio that came while the app was busy.
  Future<String?>? _taking;
  String? _waiting;

  /// Whether the app is introducing itself, or may be about to: that is known once
  /// the notes have been read.
  late var _introducing = _settings?.introduced == false;

  /// Whether that is because somebody asked for it in the settings.
  var _asked = false;
  late final _settings = SettingsScope.maybeOf(context);

  Strings get _strings => _dialect.strings;
  bool get _capturing => switch (_status) {
    Status.starting ||
    Status.recording ||
    Status.finishing ||
    Status.transcribing => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    // Android silences the microphone in the background, so end cleanly instead.
    _lifecycle = AppLifecycleListener(
      onPause: () {
        _save();
        _stop();
      },
    );
    AudioImport.onShared(_checkShared);
    _load();
  }

  @override
  void dispose() {
    _save();
    AudioImport.onShared(null);
    _lifecycle.dispose();
    widget.microphone.dispose();
    _recognizer?.close();
    _text.dispose();
    _focus.dispose();
    _tape.dispose();
    _progress.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _update(Status.loading);
    try {
      if (_store == null) {
        final directory = await getApplicationSupportDirectory();
        final store = NoteStore(File('${directory.path}/notes.json'));
        await store.load();
        final introduces = await _introduces(store);
        if (!mounted) return;
        setState(() {
          _store = store;
          _dialect = store.dialect;
          _introducing = introduces;
        });
      }
      final recognizer = await Recognizer.load(await installModels());
      if (!mounted) return recognizer.close();
      recognizer.events.listen(_onEvents);
      recognizer.progress.listen((progress) {
        if (mounted) _progress.value = progress;
      });
      _recognizer = recognizer;
      _update(Status.ready);
      unawaited(_checkShared());
    } catch (e) {
      debugPrint('Could not load the speech model: $e');
      // Without the notes it cannot begin, and would hide the way to try again.
      if (_store == null) _introducing = false;
      _update(Status.failed, _strings.loadingFailed);
    }
  }

  /// Whether to show what the app does: only once, and not to somebody who has used
  /// it already. A recording that waits to be read comes first; then it is for the
  /// next time.
  Future<bool> _introduces(NoteStore store) async {
    if (!_introducing) return false;
    final used = store.notes.isNotEmpty || store.words.isNotEmpty;
    if (used && _settings?.postponed != true) {
      _settings?.introduced = true;
      return false;
    }
    try {
      if (!await AudioImport.hasShared()) return true;
      _settings?.postpone();
      return false;
    } catch (_) {
      return true; // Not every phone can tell.
    }
  }

  void _onEvents(String events) {
    if (!mounted) return;
    setState(() => _transcript = _transcript.apply(events));
  }

  /// Records a new note, or more of the one that is open.
  Future<void> _record() async {
    if (_status != Status.ready) return;
    final fresh = !_opened;
    if (fresh) _open(null);
    await _start();
    if (fresh && mounted && _status == Status.ready && _text.text.isEmpty) {
      setState(() => _opened = false); // It could not begin.
    }
  }

  Future<void> _start() async {
    _focus.unfocus();
    _transcript = const Transcript();
    _tape.begin(_voice);
    _update(Status.starting);
    try {
      if (!await widget.microphone.hasPermission()) {
        return _update(Status.ready, _strings.microphoneOff);
      }
      await _recognizer!.start(_dialect.code, words: _store!.words);
      final audio = await widget.microphone.start();
      final decoder = Pcm16Decoder();
      final ended = _audioEnded = Completer<void>();
      audio.listen(
        (bytes) {
          final samples = decoder.decode(bytes);
          _recognizer!.push(samples);
          if (mounted) _tape.hear(samples);
        },
        onError: (Object e) {
          debugPrint('The microphone stopped: $e');
          _error = _strings.recordingFailed;
          _stop();
        },
        onDone: ended.complete,
      );
      unawaited(HapticFeedback.mediumImpact());
      _update(Status.recording);
    } catch (e) {
      debugPrint('Could not start recording: $e');
      _update(Status.ready, _strings.recordingFailed);
    }
  }

  Future<void> _stop() async {
    if (_status != Status.recording) return;
    var error = _error;
    _update(Status.finishing, error);
    unawaited(HapticFeedback.mediumImpact());
    try {
      await widget.microphone.stop();
      // Let the last audio through before asking for the final text.
      await _audioEnded?.future.timeout(const Duration(seconds: 1), onTimeout: () {});
      await _recognizer!.finish();
    } catch (e) {
      debugPrint('Could not finish the recording: $e');
      error = _strings.recordingFailed;
    }
    if (!mounted) return;
    if (_transcript.text.trim().isNotEmpty) {
      // More of a voice of unknown length is still of unknown length.
      _length = _voice == null
          ? _tape.heard
          : switch (_length) {
              final before? => before + _tape.heard,
              null => null,
            };
      _voice = VoicePrint.of(_tape.levels);
    }
    _text.text = (_before + _transcript.text).trimRight();
    _transcript = const Transcript();
    _save();
    if (_text.text.isEmpty) _opened = false; // Nothing was said.
    _update(Status.ready, error);
    unawaited(_checkShared());
  }

  /// Takes audio that another app has shared with this one, once there is time.
  Future<void> _checkShared() async {
    if (_status == Status.recording) return _stop(); // Comes back here after.
    if (_status == Status.transcribing) return _cancel(); // So does this.
    if (_status != Status.ready) return;
    // Two at once would be decoded into the same file, and mixed.
    if (_taking case final taking?) {
      await taking;
      return _checkShared();
    }
    var source = _waiting;
    _waiting = null;
    if (source == null) {
      try {
        source = await (_taking = AudioImport.takeShared());
      } finally {
        _taking = null;
      }
    }
    if (source == null || !mounted) return;
    if (_status != Status.ready) {
      _waiting = source; // Something else began while it was fetched.
      return _checkShared();
    }
    await _import(source);
  }

  Future<void> _pickAudio() async {
    _focus.unfocus();
    final source = await AudioImport.pick();
    if (source != null && mounted && _status == Status.ready) await _import(source);
  }

  /// Turns an audio file into a new note.
  Future<void> _import(String source) async {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _save();
    if (_introducing) _settings?.postpone();
    _introducing = _asked = false;
    _open(null);
    _tape.begin();
    _cancelled = false;
    _progress.value = 0;
    _transcript = const Transcript();
    _update(Status.transcribing);
    try {
      final path = _imported = await AudioImport.decode(source);
      final voice = await VoicePrint.ofFile(path);
      if (!mounted) return;
      // Two bytes for each sample of the decoded sound.
      final samples = File(path).lengthSync() ~/ 2;
      final length = Duration(microseconds: samples * 1000000 ~/ Recognizer.sampleRate);
      setState(() {
        _voice = voice;
        _length = length;
      });
    } catch (e) {
      debugPrint('Could not open the audio: $e');
      _opened = false;
      _update(Status.ready, _strings.audioFailed);
      return _checkShared();
    }
    if (_cancelled) {
      _opened = false;
      _update(Status.ready);
      return _checkShared();
    }
    await _transcribe();
  }

  Future<void> _transcribe() async {
    _cancelled = false;
    _progress.value = 0;
    _transcript = const Transcript();
    _opened = true;
    _update(Status.transcribing);
    String? error;
    try {
      await keepScreenOn(true);
      // The recognizer would forget a cancel that comes before its work.
      if (!_cancelled) {
        await _recognizer!.transcribe(_imported!, _dialect.code, words: _store!.words);
      }
      await keepScreenOn(false);
    } catch (e) {
      debugPrint('Could not transcribe the audio: $e');
      error = _strings.audioFailed;
    }
    if (!mounted) return;
    _importedText = _text.text = _transcript.text.trim();
    _transcript = const Transcript();
    _save();
    if (_importedText.isEmpty) {
      _opened = false;
      if (!_cancelled) error ??= _strings.noSpeech;
    }
    _update(Status.ready, error);
    unawaited(_checkShared());
  }

  void _cancel() {
    _cancelled = true;
    _recognizer?.cancel();
  }

  /// The note's text from before this recording, ready to be added to.
  String get _before {
    final text = _text.text.trimRight();
    return text.isEmpty ? '' : '$text\n';
  }

  void _update(Status status, [String? error]) {
    if (!mounted) return;
    setState(() {
      _status = status;
      _error = error;
    });
  }

  void _save() {
    _saveSoon?.cancel();
    if (!_opened) return; // It is saved, or was deleted.
    _store?.put(
      Note(
        id: _created.toIso8601String(),
        created: _created,
        dialect: _dialect,
        text: _text.text,
        recorded: _voice,
        length: _length,
      ),
    );
  }

  void _onEdited(String _) {
    setState(() {});
    _saveSoon?.cancel();
    _saveSoon = Timer(const Duration(milliseconds: 600), _save);
  }

  void _open(Note? note, {Dialect? dialect}) {
    _focus.unfocus();
    setState(() {
      _opened = true;
      _created = note?.created ?? DateTime.now();
      _dialect = note?.dialect ?? dialect ?? _dialect;
      _text.text = note?.text ?? '';
      _voice = note?.recorded;
      _length = note?.length;
      _error = null;
      _imported = null;
    });
    _store?.dialect = _dialect;
  }

  /// Puts the note back among the others.
  void _close() {
    _save();
    setState(() {
      _opened = false;
      _error = null;
      _imported = null;
    });
  }

  void _chooseDialect(Dialect dialect) {
    // A recording is heard, and saved, in the dialect it began with.
    if (dialect == _dialect || _capturing) return;
    if (_imported != null && _text.text == _importedText) {
      // An untouched voice note was probably in the other dialect: read it again.
      _dialect = dialect;
      _store!.dialect = dialect;
      _text.clear();
      unawaited(_transcribe());
      return;
    }
    setState(() => _dialect = dialect);
    _store!.dialect = dialect;
  }

  void _delete(List<Note> notes) {
    if (_opened && notes.any((note) => note.id == _id)) {
      _saveSoon?.cancel();
      setState(() => _opened = false);
    }
    deleteNotes(context, _store!, notes, _dialect);
  }

  Future<void> _showWords(BuildContext tapped) async {
    _focus.unfocus();
    await openWords(tapped, store: _store!, dialect: _dialect);
  }

  Future<void> _showSettings(BuildContext tapped) async {
    _focus.unfocus();
    await reveal<void>(
      tapped,
      SettingsPage(
        dialect: _dialect,
        onDialect: _store == null ? null : _chooseDialect,
        onIntro: _store == null
            ? null
            : () => setState(() => _introducing = _asked = true),
      ),
      color: Tone.of(context).ground,
    );
  }

  /// The usual text menu, plus a way to teach the selected word.
  Widget _textMenu(BuildContext context, EditableTextState field) {
    final selected = field.textEditingValue.selection.textInside(_text.text).trim();
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: field.contextMenuAnchors,
      buttonItems: [
        if (selected.isNotEmpty && selected.length <= 40)
          ContextMenuButtonItem(
            label: _strings.addToWords,
            onPressed: () {
              field.hideToolbar();
              if (!_store!.addWord(selected)) return;
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(
                  SnackBar(
                    content: Text(_strings.wordAdded, textDirection: _dialect.direction),
                  ),
                );
            },
          ),
        ...field.contextMenuButtonItems,
      ],
    );
  }

  String get _id => _created.toIso8601String();

  @override
  Widget build(BuildContext context) => Onboarding(
    on: _introducing,
    ready: _store != null,
    dialect: _dialect,
    status: _status,
    empty: _store?.notes.isEmpty ?? true,
    onDialect: _chooseDialect,
    asked: _asked,
    // Already before its end, or closing the app there would bring it back.
    onSeen: () => _settings?.introduced = true,
    onDone: () {
      setState(() => _introducing = _asked = false);
      _settings?.introduced = true;
    },
    child: _home(),
  );

  Widget _home() => HomeView(
    dialect: _dialect,
    status: _status,
    error: _error,
    store: _store,
    open: _opened,
    id: _id,
    created: _created,
    text: _text,
    focus: _focus,
    heard: _capturing
        ? (
            settled: _before + _transcript.committed,
            unsure: _transcript.text.substring(_transcript.committed.length),
          )
        : null,
    voice: _voice,
    length: _length,
    tape: _tape,
    progress: _progress,
    rereads: _imported != null && _text.text == _importedText,
    onDialect: _chooseDialect,
    onRecord: _record,
    onStop: _status == Status.transcribing ? _cancel : _stop,
    onRetry: _load,
    onOpen: _open,
    onClose: _close,
    onNew: () {
      _save();
      _open(null);
    },
    onDelete: _delete,
    onAudio: _pickAudio,
    onWords: _showWords,
    onSettings: _showSettings,
    onEdited: _onEdited,
    textMenu: _textMenu,
  );
}

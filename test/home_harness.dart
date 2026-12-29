import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deng/src/dialect.dart';
import 'package:deng/src/home_view.dart';
import 'package:deng/src/moves.dart';
import 'package:deng/src/note_actions.dart';
import 'package:deng/src/notes.dart';
import 'package:deng/src/settings_page.dart';
import 'package:deng/src/tape.dart';
import 'package:deng/src/theme.dart';
import 'package:deng/src/voice_print.dart';
import 'package:deng/src/words_opening.dart';

/// The home screen with a stand-in for the microphone and the recognizer: it
/// records, saves, opens and deletes as the app does.
class FakeHome extends StatefulWidget {
  const FakeHome({
    super.key,
    required this.store,
    this.dialect = Dialect.sorani,
    this.status = Status.ready,
    this.error,
    this.open,
  });
  final NoteStore? store;
  final Dialect dialect;
  final Status status;
  final String? error;

  /// A note that is open from the start.
  final Note? open;

  @override
  State<FakeHome> createState() => FakeHomeState();
}

class FakeHomeState extends State<FakeHome> {
  final text = TextEditingController();
  final focus = FocusNode();
  final tape = Tape();
  final progress = ValueNotifier(0.0);
  late var dialect = widget.open?.dialect ?? widget.dialect;
  late var status = widget.status;
  late var opened = widget.open != null;
  late var created = widget.open?.created ?? DateTime(2026, 12, 29, 9);
  late List<double>? voice = widget.open?.recorded;
  late Duration? length = widget.open?.length;
  ({String settled, String unsure})? heard;
  var records = 0, stops = 0;

  /// How many notes went, each time some did.
  final deletions = <int>[];

  String get id => created.toIso8601String();

  @override
  void initState() {
    super.initState();
    text.text = widget.open?.text ?? '';
  }

  @override
  void dispose() {
    text.dispose();
    focus.dispose();
    tape.dispose();
    progress.dispose();
    super.dispose();
  }

  void save() => widget.store?.put(
    Note(
      id: id,
      created: created,
      dialect: dialect,
      text: text.text,
      recorded: voice,
      length: length,
    ),
  );

  void open(Note? note) => setState(() {
    opened = true;
    created = note?.created ?? DateTime.now();
    dialect = note?.dialect ?? dialect;
    text.text = note?.text ?? '';
    voice = note?.recorded;
    length = note?.length;
  });

  void record() {
    records++;
    if (!opened) open(null);
    tape.begin(voice);
    setState(() {
      status = Status.recording;
      heard = (settled: text.text.isEmpty ? '' : '${text.text}\n', unsure: '');
    });
  }

  void hear(String settled, String unsure) =>
      setState(() => heard = (settled: settled, unsure: unsure));

  void stop() {
    stops++;
    setState(() => status = Status.finishing);
  }

  void finish([String? words]) => setState(() {
    text.text = words ?? (heard!.settled + heard!.unsure).trim();
    if (text.text.isEmpty) {
      opened = false;
    } else {
      if (tape.levels.isNotEmpty) {
        length = voice == null
            ? tape.heard
            : switch (length) {
                final before? => before + tape.heard,
                null => null,
              };
        voice = VoicePrint.of(tape.levels);
      }
      save();
    }
    heard = null;
    status = Status.ready;
  });

  /// Reads an audio file, up to [share] of it.
  void read(double share, List<double> print) {
    if (!opened) open(null);
    progress.value = share;
    setState(() {
      voice = print;
      status = Status.transcribing;
      heard ??= (settled: '', unsure: '');
    });
  }

  void close() {
    save();
    setState(() => opened = false);
  }

  void delete(List<Note> notes) {
    deletions.add(notes.length);
    setState(() => opened = false);
    deleteNotes(context, widget.store!, notes, dialect);
  }

  @override
  Widget build(BuildContext context) => HomeView(
    dialect: dialect,
    status: status,
    error: widget.error,
    store: widget.store,
    open: opened,
    id: id,
    created: created,
    text: text,
    focus: focus,
    heard: heard,
    voice: voice,
    length: length,
    tape: tape,
    progress: progress,
    rereads: false,
    onDialect: (to) => setState(() => dialect = to),
    onRecord: record,
    onStop: stop,
    onRetry: () {},
    onOpen: open,
    onClose: close,
    onNew: () {
      save();
      open(null);
    },
    onDelete: delete,
    onAudio: () {},
    onWords: (tapped) => openWords(tapped, store: widget.store!, dialect: dialect),
    onSettings: (tapped) => reveal<void>(
      tapped,
      SettingsPage(dialect: dialect, onDialect: (to) => setState(() => dialect = to)),
      color: Tone.of(context).ground,
    ),
    onEdited: (_) => setState(() {}),
    textMenu: (_, _) => const SizedBox(),
  );
}

/// Where pictures of the screens go, if anywhere.
final shots = Platform.environment['DENG_SHOTS'];

/// The app's own fonts, for true sizes.
Future<void> loadFonts() async {
  Future<void> load(String family, String path) async {
    final font = File(path).readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(font)))).load();
  }

  await load('NotoKufiArabic', 'assets/fonts/NotoKufiArabic.ttf');
  await load('Vazirmatn', 'assets/fonts/Vazirmatn.ttf');
  final sdk = Platform.environment['FLUTTER_ROOT'];
  final icons = '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(icons).existsSync()) await load('MaterialIcons', icons);
}

Future<void> run(WidgetTester tester, int milliseconds) async {
  for (var t = 0; t < milliseconds; t += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> shoot(WidgetTester tester, String name) async {
  expect(tester.takeException(), isNull, reason: name);
  if (shots == null) return;
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> show(
  WidgetTester tester,
  Widget screen, {
  bool dark = false,
  bool still = false,
  double scale = 1,
  Size size = const Size(400, 860),
}) async {
  tester.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2
    ..padding = const FakeViewPadding(top: 64, bottom: 40);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: kurdishTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: still, textScaler: TextScaler.linear(scale)),
        child: app!,
      ),
      home: screen,
    ),
  );
}

Note note(DateTime at, String text, {Dialect dialect = Dialect.sorani}) => Note(
  id: at.toIso8601String(),
  created: at,
  dialect: dialect,
  text: text,
  recorded: VoicePrint.from('$at'),
);

NoteStore empty() {
  final folder = Directory.systemTemp.createTempSync('deng_screens');
  addTearDown(() => folder.deleteSync(recursive: true));
  return NoteStore(File('${folder.path}/notes.json'));
}

FakeHomeState fake(WidgetTester tester) =>
    tester.state<FakeHomeState>(find.byType(FakeHome));

/// By itself, so that a phone left alone stays cool.
Future<void> rest(WidgetTester tester) async {
  await run(tester, 12000);
  expect(tester.binding.hasScheduledFrame, isFalse);
}

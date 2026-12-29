import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../dialect.dart';
import '../moves.dart';
import '../photo_import.dart';
import '../theme.dart';
import 'poster.dart';
import 'picture_strip.dart';
import 'poster_gestures.dart';
import 'studio_parts.dart';
import 'word_style.dart';
import 'word_tools.dart';

enum _Tool { picture, looks, font, color, background }

/// Everything about the picture that a change can alter, to go back to.
typedef _Moment = ({
  Scenery scenery,
  PosterFormat format,
  String text,
  int page,
  WordStyle look,
  Map<int, WordStyle> places,
});

/// Puts a note on a picture of the gallery or a photo of the user's own, to save or
/// share as an image.
class PosterStudio extends StatelessWidget {
  const PosterStudio({super.key, required this.text, required this.dialect, this.voice});
  final String text;
  final Dialect dialect;

  /// The voice of the note, which can be drawn under its words.
  final List<double>? voice;

  @override
  Widget build(BuildContext context) => Theme(
    data: studioTheme(context),
    child: Directionality(
      textDirection: dialect.direction,
      child: _Studio(text, dialect, voice),
    ),
  );
}

class _Studio extends StatefulWidget {
  const _Studio(this.text, this.dialect, this.voice);
  final String text;
  final Dialect dialect;
  final List<double>? voice;

  @override
  State<_Studio> createState() => _StudioState();
}

class _StudioState extends State<_Studio> with SingleTickerProviderStateMixin {
  final _swipe = PageController();
  Scenery _picture = City.erbil;
  PosterPhoto? _photo;
  var _onPhoto = false;
  var _picking = false;

  /// Photos that may still be on screen; the older ones are let go.
  final _held = <PosterPhoto>[];

  /// Pictures of the gallery that are open; the oldest are let go.
  final _open = <OpenRender>[];

  /// The picture that is being opened, by its id.
  String? _opening;

  /// What the picture was before each change, and what was undone.
  final _before = <_Moment>[], _after = <_Moment>[];
  Object? _lastChange;
  final _sinceChange = Stopwatch();

  var _colors = const <Color>[];
  var _format = PosterFormat.post;
  late var _text = widget.text;
  late var _pages = _layOut();
  var _page = 0;

  /// How the words look on every picture, and where they are on each that they were
  /// moved on.
  var _look = const WordStyle();
  final _places = <int, WordStyle>{};
  var _tool = _Tool.picture;
  Grip? _grip;
  var _working = false;
  var _saved = false;
  Timer? _savedFor;

  late final AnimationController _glide;
  WordStyle? _glideFrom;

  @override
  void initState() {
    super.initState();
    _glide = AnimationController(vsync: this, duration: const Duration(milliseconds: 520))
      ..addListener(() {
        final t = _glide.value;
        _setStyle(
          t == 1
              ? const WordStyle()
              : _glideFrom!.glide(const WordStyle(), Curves.easeOutBack.transform(t)),
        );
      });
    _findColors();
  }

  Strings get _strings => widget.dialect.strings;
  WordStyle _styleOf(int page) => (_places[page] ?? const WordStyle()).placing(_look);
  WordStyle get _style => _styleOf(_page);
  Scenery get _scenery => _onPhoto ? _photo! : _picture;

  /// The gallery's picture in use; null while it is a photo.
  GalleryPicture? get _chosen => _onPhoto
      ? null
      : switch (_picture) {
          OpenRender(:final render) => render,
          final GalleryPicture picture => picture,
          _ => null,
        };

  _Moment get _now => (
    scenery: _scenery,
    format: _format,
    text: _text,
    page: _page,
    look: _look,
    places: {..._places},
  );

  /// Keeps how things are before a change. Changes of one [kind] that follow each
  /// other closely, as under a moving finger, are undone together.
  void _keep(Object kind) {
    final same = kind == _lastChange && _sinceChange.elapsedMilliseconds < 700;
    _lastChange = kind;
    _sinceChange
      ..reset()
      ..start();
    if (same) return;
    _before.add(_now);
    if (_before.length > 60) _before.removeAt(0);
    _after.clear();
  }

  void _travel(List<_Moment> from, List<_Moment> to) {
    if (from.isEmpty) return;
    unawaited(HapticFeedback.selectionClick());
    _glide.stop();
    _lastChange = null;
    to.add(_now);
    final moment = from.removeLast();
    _relay(() {
      switch (moment.scenery) {
        case final PosterPhoto photo:
          _photo = photo;
          _onPhoto = true;
        case final other:
          _picture = other;
          _onPhoto = false;
      }
      _format = moment.format;
      _text = moment.text;
      _page = moment.page;
      _look = moment.look;
      _places
        ..clear()
        ..addAll(moment.places);
    });
    _findColors();
  }

  /// Forgets the moments that show an image which is being let go.
  void _forget(Lit gone) {
    bool shows(_Moment moment) =>
        moment.scenery is Lit && (moment.scenery as Lit).image == gone.image;
    _before.removeWhere(shows);
    _after.removeWhere(shows);
    gone.image.dispose();
  }

  Future<void> _findColors() async {
    final scenery = _scenery;
    final colors = await coloursOf(scenery);
    if (mounted && identical(scenery, _scenery)) setState(() => _colors = colors);
  }

  @override
  void dispose() {
    _savedFor?.cancel();
    _glide.dispose();
    _swipe.dispose();
    for (final Lit held in [..._held, ..._open]) {
      held.image.dispose();
    }
    super.dispose();
  }

  List<PosterPage> _layOut() => layOutPages(
    _text,
    _format,
    widget.dialect,
    on: _scenery,
    font: _look.font,
    wave: _look.wave,
  );

  /// Makes a change that may set the words anew.
  void _relay(VoidCallback change) {
    setState(() {
      change();
      _pages = _layOut();
      if (_page >= _pages.length) _page = 0;
      _places.removeWhere((page, _) => page >= _pages.length);
    });
    if (_swipe.hasClients && _swipe.page?.round() != _page) _swipe.jumpToPage(_page);
  }

  /// Colours and letters change on all pictures; the place only on this one.
  void _setStyle(WordStyle style) {
    void change() {
      _look = style;
      _places[_page] = style;
    }

    style.font == _look.font && style.wave == _look.wave
        ? setState(change)
        : _relay(change);
  }

  void _turned(int page) {
    // Words still on their way home arrive before the page is left.
    if (_glide.isAnimating) {
      _glide.stop();
      _setStyle(const WordStyle());
    }
    setState(() => _page = page);
  }

  /// Puts the words back as they were, sliding them home.
  void _reset() {
    _keep(Object());
    _glideFrom = _style;
    if (MediaQuery.disableAnimationsOf(context)) {
      _glide.value = 1;
      _setStyle(const WordStyle());
    } else {
      _glide.forward(from: 0);
    }
  }

  /// A change made by hand, which stops the words from sliding home.
  void _change(WordStyle style) {
    final now = _style;
    if (style == now) return;
    _keep(switch (style) {
      _ when style.placing(now) == style.placing(style) => 'place',
      _ when style.copyWith(color: () => null) == now.copyWith(color: () => null) =>
        'color',
      _ when style.copyWith(opacity: 1) == now.copyWith(opacity: 1) => 'opacity',
      _ => Object(),
    });
    _glide.stop();
    _setStyle(style);
  }

  Future<void> _choose(GalleryPicture picture) async {
    unawaited(HapticFeedback.selectionClick());
    if (picture.id == _chosen?.id) return;
    Scenery scenery = picture;
    if (picture is Render) {
      setState(() => _opening = picture.id);
      try {
        final open = _open.where((one) => one.render.id == picture.id).firstOrNull;
        if (open != null) {
          scenery = open;
        } else {
          final opened = await picture.open();
          if (!mounted) return opened.image.dispose();
          _open.add(opened);
          // The one before is still on its way out of the picture.
          if (_open.length > 4) {
            final old = _open.firstWhere((one) => one != _picture && one != opened);
            _open.remove(old);
            _forget(old);
          }
          scenery = opened;
        }
      } catch (e) {
        debugPrint('Could not open the picture: $e');
        if (mounted) setState(() => _opening = null);
        return _tell(_strings.photoFailed);
      }
      // Another one was chosen meanwhile.
      if (_opening != picture.id) return;
    }
    _keep(Object());
    void change() {
      _opening = null;
      _onPhoto = false;
      _picture = scenery;
    }

    _onPhoto ? _relay(change) : setState(change);
    unawaited(_findColors());
  }

  /// Goes back to the photo that was picked, or picks one: the first, or another.
  Future<void> _choosePhoto() async {
    unawaited(HapticFeedback.selectionClick());
    _opening = null;
    if (_photo != null && !_onPhoto) {
      _keep(Object());
      _relay(() => _onPhoto = true);
      return _findColors();
    }
    setState(() => _picking = true);
    try {
      final path = await PhotoImport.pick();
      if (path == null) return;
      final PosterPhoto photo;
      try {
        photo = await PosterPhoto.open(path);
      } finally {
        unawaited(File(path).delete().then<void>((_) {}, onError: (_) {}));
      }
      if (!mounted) return photo.image.dispose();
      // The one before is still on its way out of the picture.
      _keep(Object());
      _held.add(photo);
      if (_held.length > 2) _forget(_held.removeAt(0));
      _relay(() {
        _photo = photo;
        _onPhoto = true;
      });
      unawaited(_findColors());
    } catch (e) {
      debugPrint('Could not open the photo: $e');
      _tell(_strings.photoFailed);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _editText() async {
    final text = await editWords(context, _text, widget.dialect);
    if (text == null || text == _text || !mounted) return;
    _keep(Object());
    _page = 0;
    _relay(() => _text = text);
  }

  /// Every image of the post, written as PNG files ready to hand over.
  Future<List<String>> _export() async {
    final directory = Directory('${(await getTemporaryDirectory()).path}/posters');
    if (await directory.exists()) await directory.delete(recursive: true);
    await directory.create();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final paths = <String>[];
    for (var i = 0; i < _pages.length; i++) {
      final png = await renderPoster(
        scenery: _scenery,
        format: _format,
        dialect: widget.dialect,
        pages: _pages,
        page: i,
        style: _styleOf(i),
        voice: widget.voice,
      );
      final file = File(
        '${directory.path}/deng_${_chosen?.id ?? 'photo'}_${stamp}_${i + 1}.png',
      );
      await file.writeAsBytes(png);
      paths.add(file.path);
    }
    return paths;
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _working = true);
    try {
      await action();
    } catch (e) {
      debugPrint('Could not export the image: $e');
      _tell(_strings.saveFailed);
    }
    if (mounted) setState(() => _working = false);
  }

  Future<void> _save() async {
    if (Platform.isIOS && !await Gal.requestAccess()) {
      return _tell(_strings.saveFailed);
    }
    for (final path in await _export()) {
      if (!await PhotoImport.save(path)) return; // They changed their mind.
    }
    unawaited(HapticFeedback.mediumImpact());
    if (!mounted) return;
    setState(() => _saved = true);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        _strings.imageSaved,
        widget.dialect.direction,
      ),
    );
    _savedFor?.cancel();
    _savedFor = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  Future<void> _share() async {
    // Where the share menu points to; iOS requires one.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final paths = await _export();
    await SharePlus.instance.share(
      ShareParams(
        sharePositionOrigin: origin,
        files: [for (final path in paths) XFile(path, mimeType: 'image/png')],
      ),
    );
  }

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(message, textDirection: widget.dialect.direction)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return AnnotatedRegion(
      value: systemBars(tone),
      child: Scaffold(
        backgroundColor: tone.ground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _top(tone),
              _count(tone),
              Expanded(child: _preview()),
              Appear(
                after: const Duration(milliseconds: 160),
                from: const Offset(0, 90),
                child: _desk(tone),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _setFormat(int i) {
    if (i == _format.index) return;
    _keep(Object());
    _relay(() => _format = PosterFormat.values[i]);
  }

  Widget _top(Tone tone) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: _strings.back,
          color: tone.ink,
          icon: const Icon(Icons.arrow_back),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 246),
              child: StrokeTabs(
                selected: _format.index,
                onSelected: _setFormat,
                labels: [_strings.post, _strings.square, _strings.story],
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: _editText,
          tooltip: _strings.editText,
          color: tone.ink,
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    ),
  );

  /// Says why there is more than one picture and which this is, and leads to the others.
  Widget _count(Tone tone) => AnimatedSize(
    duration: lasting(context, 300),
    curve: Curves.easeOutCubic,
    child: _pages.length == 1
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _toPage(_page - 1, Icons.chevron_left, tone),
                Flexible(
                  child: Text(
                    _strings.manyPictures.replaceFirst('{n}', '${_pages.length}'),
                    textAlign: TextAlign.center,
                    style: body(13.5, weight: 500, color: tone.faded, height: 1.35),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${_page + 1}/${_pages.length}',
                  textDirection: TextDirection.ltr,
                  style: label(14, color: tone.ink),
                ),
                _toPage(_page + 1, Icons.chevron_right, tone),
              ],
            ),
          ),
  );

  Widget _toPage(int page, IconData icon, Tone tone) {
    final there = page >= 0 && page < _pages.length;
    return IconButton(
      onPressed: there
          ? () => MediaQuery.disableAnimationsOf(context)
                ? _swipe.jumpToPage(page)
                : _swipe.animateToPage(
                    page,
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeOutCubic,
                  )
          : null,
      tooltip: there ? '${_strings.picture} ${page + 1}' : null,
      color: tone.ink,
      disabledColor: tone.ink.withValues(alpha: .2),
      icon: Icon(icon),
    );
  }

  Widget _preview() => PageView.builder(
    controller: _swipe,
    physics: _pages.length == 1 ? const NeverScrollableScrollPhysics() : null,
    onPageChanged: _turned,
    itemCount: _pages.length,
    itemBuilder: (_, page) => Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 4, 26, 14),
        child: Semantics(
          image: true,
          label:
              '${_chosen?.nameIn(widget.dialect) ?? _strings.ownPicture}. '
              '${_pages[page].text}',
          child: PosterGestures(
            style: _styleOf(page),
            onChanged: _change,
            touchesWords: (point) =>
                page == _page &&
                wordsAt(
                  Offset(point.dx * _format.size.width, point.dy * _format.size.height),
                  scenery: _scenery,
                  format: _format,
                  dialect: widget.dialect,
                  page: _pages[page],
                  style: _styleOf(page),
                ),
            format: _format,
            // With more pages than one, a swipe beside the words turns the page,
            // except while the picture is what is being worked on.
            photo:
                _onPhoto &&
                    page == _page &&
                    (_pages.length == 1 || _tool == _Tool.picture)
                ? _photo
                : null,
            onPhoto: (photo) {
              _keep('photo');
              setState(() => _photo = photo);
            },
            onGrip: (grip) => setState(() => _grip = grip),
            onTapWords: _editText,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: Tone.of(context).dark ? .5 : .22,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: PosterView(
                  scenery: _scenery,
                  format: _format,
                  dialect: widget.dialect,
                  pages: _pages,
                  page: page,
                  style: _styleOf(page),
                  voice: widget.voice,
                  grip: page == _page ? _grip : null,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  /// The tools and what to do with the picture, on a sheet of their own.
  Widget _desk(Tone tone) => DecoratedBox(
    decoration: BoxDecoration(
      color: tone.card,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: tone.dark ? .36 : .1),
          blurRadius: 22,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _bar(tone),
          SizedBox(
            // A small phone keeps more of itself for the picture; there it scrolls.
            height: (MediaQuery.sizeOf(context).height * .235).clamp(136, 188),
            child: _panel(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: StrokeTabs(
              selected: _tool.index,
              onSelected: (i) => setState(() => _tool = _Tool.values[i]),
              icons: const [
                Icons.image_outlined,
                Icons.style_outlined,
                Icons.text_fields,
                Icons.palette_outlined,
                Icons.format_color_fill,
              ],
              labels: [
                _strings.picture,
                _strings.looks,
                _strings.font,
                _strings.color,
                _strings.background,
              ],
            ),
          ),
          _buttons(tone),
        ],
      ),
    ),
  );

  /// Back and forth through the changes, and what can be done with a finger.
  Widget _bar(Tone tone) {
    final moved = _style != const WordStyle();
    Widget button(IconData icon, String label, VoidCallback? onTap) => IconButton(
      onPressed: onTap,
      tooltip: label,
      color: tone.ink,
      disabledColor: tone.ink.withValues(alpha: .24),
      icon: Icon(icon, size: 23),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          button(
            Icons.undo,
            _strings.undo,
            _before.isEmpty ? null : () => _travel(_before, _after),
          ),
          button(
            Icons.redo,
            _strings.redo,
            _after.isEmpty ? null : () => _travel(_after, _before),
          ),
          Expanded(
            // Said until it has been done.
            child: Text(
              _places.values.every(
                    (at) => at.placing(const WordStyle()) == const WordStyle(),
                  )
                  ? _strings.moveHint
                  : '',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
              style: body(11.5, color: tone.faded, height: 1.35),
            ),
          ),
          SizedBox(
            width: 48,
            child: moved ? button(Icons.restart_alt, _strings.reset, _reset) : null,
          ),
        ],
      ),
    );
  }

  /// The choices for one tool. They grow out of the tab that was touched.
  Widget _panel() => AnimatedSwitcher(
    duration: lasting(context, 420),
    reverseDuration: lasting(context, 130),
    transitionBuilder: (child, animation) {
      final tool = (child.key! as ValueKey<_Tool>).value;
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: const Interval(0, .6)),
        child: ScaleTransition(
          alignment: AlignmentDirectional(
            -.8 + tool.index * .4,
            1.3,
          ).resolve(widget.dialect.direction),
          scale: Tween<double>(begin: .72, end: 1).animate(
            CurvedAnimation(parent: animation, curve: const Cubic(.25, 1.3, .45, 1)),
          ),
          child: child,
        ),
      );
    },
    child: KeyedSubtree(
      key: ValueKey(_tool),
      child: _tool == _Tool.picture
          ? PictureStrip(
              dialect: widget.dialect,
              chosen: _chosen?.id,
              photo: _photo,
              onPhoto: _onPhoto,
              picking: _picking,
              busy: _opening,
              onChoose: _choose,
              onChoosePhoto: _choosePhoto,
              photoTools: _photoTools(),
            )
          : LayoutBuilder(
              builder: (_, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: _wordTools(),
                ),
              ),
            ),
    ),
  );

  Widget _wordTools() {
    final sample = sampleOf(_text).isEmpty ? _strings.appName : sampleOf(_text);
    return switch (_tool) {
      _Tool.looks => LookTools(
        style: _style,
        onChanged: _change,
        strings: _strings,
        sample: sample,
        scenery: _scenery,
        ink: readingFor(
          scenery: _scenery,
          format: _format,
          dialect: widget.dialect,
          page: _pages[_page],
        ).ink,
      ),
      _Tool.color => ColorTools(
        style: _style,
        onChanged: _change,
        strings: _strings,
        found: _colors,
      ),
      _Tool.background => BackdropTools(
        style: _style,
        onChanged: _change,
        strings: _strings,
        found: _colors,
      ),
      _ => FontTools(
        style: _style,
        onChanged: _change,
        dialect: widget.dialect,
        sample: sample,
        voiced: widget.voice != null,
      ),
    };
  }

  /// How large the photo is, and how much it is shaded.
  Widget _photoTools() {
    final photo = _photo;
    if (photo == null) return const SizedBox(height: 48);
    void change(PosterPhoto to) {
      _keep('photo');
      setState(() => _photo = to);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: IconSlider(
              icon: Icons.zoom_in,
              label: _strings.zoom,
              value: photo.zoom,
              min: 1,
              max: PosterPhoto.maxZoom,
              onChanged: (zoom) {
                const middle = Offset(.5, .5);
                change(photo.pulled(_format.size, middle, middle, zoom));
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: IconSlider(
              icon: Icons.brightness_4_outlined,
              label: _strings.brightness,
              value:
                  photo.shade ??
                  readingFor(
                    scenery: photo,
                    format: _format,
                    dialect: widget.dialect,
                    page: _pages[_page],
                    style: _style,
                  ).shade.a,
              max: PosterPhoto.maxShade,
              onChanged: (shade) => change(photo.shaded(shade)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buttons(Tone tone) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
    child: Row(
      children: [
        Expanded(
          child: Pressable(
            label: _saved ? _strings.imageSaved : _strings.saveImage,
            onTap: _working ? null : () => _run(_save),
            child: Container(
              height: 54,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: tone.accent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MorphIcon(
                      _saved ? Icons.check : Icons.download,
                      size: 24,
                      color: tone.onAccent,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _saved ? _strings.imageSaved : _strings.saveImage,
                      style: label(18, color: tone.onAccent),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Pressable(
          label: _strings.share,
          onTap: _working ? null : () => _run(_share),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: tone.ground,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.share, color: tone.ink, size: 24),
          ),
        ),
      ],
    ),
  );
}

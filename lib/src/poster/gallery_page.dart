import 'dart:math';

import 'package:flutter/material.dart';

import '../dialect.dart';
import '../moves.dart';
import '../theme.dart';
import 'poster.dart';
import 'studio_parts.dart';

/// The names of the shelves in a row, the one in sight marked.
class ShelfNames extends StatelessWidget {
  const ShelfNames({
    super.key,
    required this.shelf,
    required this.onTap,
    required this.strings,
    this.first,
  });
  final Shelf? shelf;
  final ValueChanged<Shelf> onTap;
  final Strings strings;

  /// Before the names, and moving with them.
  final Widget? first;

  /// The shelves that have a picture.
  static final filled = [
    for (final shelf in Shelf.values)
      if (gallery.any((picture) => picture.shelf == shelf)) shelf,
  ];

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    return SizedBox(
      height: 48,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            ?first,
            for (final one in filled)
              Pressable(
                label: one.nameIn(strings),
                selected: one == shelf,
                onTap: () => onTap(one),
                child: Container(
                  height: 48,
                  constraints: const BoxConstraints(minWidth: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  child: AnimatedDefaultTextStyle(
                    duration: lasting(context, 220),
                    style: body(
                      14,
                      weight: one == shelf ? 800 : 500,
                      color: one == shelf ? tone.ink : tone.faded,
                      height: 1.4,
                    ),
                    child: Text(
                      one.nameIn(strings),
                      textScaler: MediaQuery.textScalerOf(
                        context,
                      ).clamp(maxScaleFactor: 1.2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Every picture at once, shelf by shelf, after the way to the user's own photo. Gives
/// back the [GalleryPicture] that is chosen, or [ownPhoto].
class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.dialect,
    required this.chosen,
    this.hasPhoto = false,
  });
  final Dialect dialect;

  /// Whether a photo of their own has been picked already.
  final bool hasPhoto;

  /// Chosen instead of a picture: a photo is to be picked.
  static const ownPhoto = #ownPhoto;

  /// The id of the picture in use, if it is one of these.
  final String? chosen;

  static Future<Object?> open(
    BuildContext context, {
    required Dialect dialect,
    required String? chosen,
    required bool hasPhoto,
  }) => showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Tone.of(context).ground,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => Theme(
      data: studioTheme(context),
      child: Directionality(
        textDirection: dialect.direction,
        child: GalleryPage(dialect: dialect, chosen: chosen, hasPhoto: hasPhoto),
      ),
    ),
  );

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  static const _side = 16.0, _gap = 10.0, _title = 52.0, _name = 24.0;
  final _scroll = ScrollController();
  var _shelf = ShelfNames.filled.first;

  /// Where each shelf starts, which the grid's even rows make known beforehand.
  var _starts = <Shelf, double>{};

  static List<GalleryPicture> _on(Shelf shelf) => [
    for (final picture in gallery)
      if (picture.shelf == shelf) picture,
  ];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_look);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _look() {
    final position = _scroll.position;
    final at = position.pixels + 80;
    var shelf = ShelfNames.filled.lastWhere(
      (shelf) => (_starts[shelf] ?? 0) <= at,
      orElse: () => ShelfNames.filled.first,
    );
    if (position.pixels >= position.maxScrollExtent - 1) shelf = ShelfNames.filled.last;
    if (shelf != _shelf) setState(() => _shelf = shelf);
  }

  void _go(Shelf shelf) {
    final to = min(_starts[shelf] ?? 0, _scroll.position.maxScrollExtent);
    MediaQuery.disableAnimationsOf(context)
        ? _scroll.jumpTo(to)
        : _scroll.animateTo(
            to,
            duration: const Duration(milliseconds: 460),
            curve: Curves.easeOutCubic,
          );
  }

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final strings = widget.dialect.strings;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  strings.gallery,
                  style: label(22, weight: 800, color: tone.ink),
                ),
              ),
              IconButton(
                onPressed: () =>
                    Navigator.pop(context, gallery[Random().nextInt(gallery.length)]),
                tooltip: strings.anyPicture,
                color: tone.ink,
                icon: const Icon(Icons.shuffle),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: strings.back,
                color: tone.ink,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        _ownPhoto(tone, strings),
        ShelfNames(shelf: _shelf, onTap: _go, strings: strings),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final columns = max(3, box.maxWidth ~/ 150);
              final width = (box.maxWidth - _side * 2 - _gap * (columns - 1)) / columns;
              final height = width / .8 + _name;
              var at = 0.0;
              _starts = {
                for (final shelf in ShelfNames.filled)
                  shelf: () {
                    final start = at;
                    final rows = (_on(shelf).length / columns).ceil();
                    at += _title + rows * height + (rows - 1) * _gap;
                    return start;
                  }(),
              };
              return CustomScrollView(
                controller: _scroll,
                slivers: [
                  for (final shelf in ShelfNames.filled) ...[
                    SliverToBoxAdapter(
                      child: Container(
                        height: _title,
                        alignment: AlignmentDirectional.bottomStart,
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: Text(
                          shelf.nameIn(strings),
                          style: label(16, color: tone.ink),
                          textScaler: MediaQuery.textScalerOf(
                            context,
                          ).clamp(maxScaleFactor: 1.3),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: _side),
                      sliver: SliverGrid.builder(
                        itemCount: _on(shelf).length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: _gap,
                          crossAxisSpacing: _gap,
                          mainAxisExtent: height,
                        ),
                        itemBuilder: (context, i) {
                          final picture = _on(shelf)[i];
                          return SceneryTile(
                            name: picture.nameIn(widget.dialect),
                            chosen: picture.id == widget.chosen,
                            onTap: () => Navigator.pop(context, picture),
                            scenery: picture,
                          );
                        },
                      ),
                    ),
                  ],
                  SliverPadding(
                    padding: EdgeInsets.only(
                      bottom: 24 + MediaQuery.paddingOf(context).bottom,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  /// Above the shelves and staying there, so that it is not looked for.
  Widget _ownPhoto(Tone tone, Strings strings) {
    final words = widget.hasPhoto ? strings.changePhoto : strings.addPhoto;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_side, 6, _side, 2),
      child: Pressable(
        label: words,
        onTap: () => Navigator.pop(context, GalleryPage.ownPhoto),
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: tone.accent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.hasPhoto ? Icons.cached : Icons.add_photo_alternate_outlined,
                size: 24,
                color: tone.onAccent,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  words,
                  textAlign: TextAlign.center,
                  style: label(17, color: tone.onAccent),
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:math';

import 'package:flutter/material.dart';

import '../dialect.dart';
import '../moves.dart';
import '../theme.dart';
import 'gallery_page.dart';
import 'poster.dart';
import 'studio_parts.dart';
import 'tool_desk.dart';

/// The backgrounds in a row: the user's own photo, which stays where it is, then the
/// gallery's pictures, which scroll. Above them are the names of the shelves.
class PictureStrip extends StatefulWidget {
  const PictureStrip({
    super.key,
    required this.dialect,
    required this.chosen,
    required this.photo,
    required this.onPhoto,
    required this.busy,
    required this.picking,
    required this.onChoose,
    required this.onChoosePhoto,
    required this.onNewPhoto,
    required this.onDone,
  });
  final Dialect dialect;

  /// The id of the gallery's picture in use; null while the photo is.
  final String? chosen;
  final PosterPhoto? photo;
  final bool onPhoto, picking;

  /// The id of a picture that is being opened.
  final String? busy;
  final ValueChanged<GalleryPicture> onChoose;

  /// Goes back to the photo there is, or picks one; and always picks one.
  final VoidCallback onChoosePhoto, onNewPhoto;

  /// Leaves the pictures for the other tools.
  final VoidCallback onDone;

  @override
  State<PictureStrip> createState() => _PictureStripState();
}

class _PictureStripState extends State<PictureStrip> {
  static const _side = 4.0;
  late final ScrollController _scroll;
  var _tile = 0.0;
  Shelf? _shelf = ShelfNames.filled.first;

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController()..addListener(_look);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(false));
  }

  @override
  void didUpdateWidget(PictureStrip old) {
    super.didUpdateWidget(old);
    if (widget.chosen != old.chosen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(true));
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _look() {
    if (_tile == 0) return;
    final position = _scroll.position;
    var i = ((position.pixels + _tile * .6) / _tile).floor();
    if (position.pixels >= position.maxScrollExtent - 1) i = gallery.length - 1;
    final shelf = gallery[i.clamp(0, gallery.length - 1)].shelf;
    if (shelf != _shelf) setState(() => _shelf = shelf);
  }

  void _to(double offset, bool moving) {
    offset = offset.clamp(0, _scroll.position.maxScrollExtent);
    moving && !MediaQuery.disableAnimationsOf(context)
        ? _scroll.animateTo(
            offset,
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
          )
        : _scroll.jumpTo(offset);
  }

  /// Brings the chosen picture into sight, if it is not.
  void _reveal(bool moving) {
    if (!mounted || !_scroll.hasClients) return;
    final i = gallery.indexWhere((picture) => picture.id == widget.chosen);
    if (i < 0) return;
    final position = _scroll.position;
    final start = _side + i * _tile;
    if (start < position.pixels || start + _tile > position.pixels + _view) {
      _to(start - (_view - _tile) / 2, moving);
    }
  }

  double get _view => _scroll.position.viewportDimension;

  Future<void> _openGallery() async {
    final choice = await GalleryPage.open(
      context,
      dialect: widget.dialect,
      chosen: widget.chosen,
      hasPhoto: widget.photo != null,
    );
    if (!mounted) return;
    switch (choice) {
      case final GalleryPicture picture:
        widget.onChoose(picture);
      case GalleryPage.ownPhoto:
        widget.onNewPhoto();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final strings = widget.dialect.strings;
    return Column(
      children: [
        ToolHead(
          done: strings.done,
          onDone: widget.onDone,
          child: ShelfNames(
            shelf: _shelf,
            strings: strings,
            onTap: (shelf) =>
                _to(_tile * gallery.indexWhere((one) => one.shelf == shelf), true),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              // Outside the row that scrolls, so that it is always there.
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 0, 6),
                child: SizedBox(
                  width: (MediaQuery.sizeOf(context).width * .3).clamp(92, 116),
                  height: double.infinity,
                  child: _own(strings),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    _tile = max(56, (box.maxHeight - 27) * .82) + 8;
                    return ListView.builder(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(_side, 0, _side, 6),
                      itemExtent: _tile,
                      itemCount: gallery.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _picture(gallery[i]),
                      ),
                    );
                  },
                ),
              ),
              // Always in reach, however far the row has been moved.
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 12, 6),
                child: Pressable(
                  label: strings.allPictures,
                  onTap: _openGallery,
                  child: SizedBox(
                    width: 62,
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: tone.ground,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.grid_view_rounded, color: tone.ink, size: 24),
                                Text(
                                  '${gallery.length}',
                                  style: label(13, color: tone.ink),
                                  textScaler: TextScaler.noScaling,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        TileName(strings.gallery, chosen: true),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _own(Strings strings) => OwnPhotoTile(
    words: widget.photo == null
        ? strings.addPhoto
        : widget.onPhoto
        ? strings.change
        : strings.ownPicture,
    label: widget.onPhoto ? strings.changePhoto : null,
    photo: widget.photo,
    chosen: widget.onPhoto,
    busy: widget.picking,
    onTap: widget.picking ? null : widget.onChoosePhoto,
  );

  Widget _picture(GalleryPicture picture) => SceneryTile(
    name: picture.nameIn(widget.dialect),
    chosen: picture.id == widget.chosen,
    busy: picture.id == widget.busy,
    onTap: () => widget.onChoose(picture),
    scenery: picture,
  );
}

import 'dart:math';

import 'package:flutter/material.dart';

import '../dialect.dart';
import '../moves.dart';
import '../theme.dart';
import 'gallery_page.dart';
import 'poster.dart';
import 'studio_parts.dart';

/// The backgrounds in a row: the user's own photo, then the gallery. Above them are
/// the names of the shelves, or the tools for the photo while it is in use.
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
    required this.photoTools,
  });
  final Dialect dialect;

  /// The id of the gallery's picture in use; null while the photo is.
  final String? chosen;
  final PosterPhoto? photo;
  final bool onPhoto, picking;

  /// The id of a picture that is being opened.
  final String? busy;
  final ValueChanged<GalleryPicture> onChoose;
  final VoidCallback onChoosePhoto;
  final Widget photoTools;

  @override
  State<PictureStrip> createState() => _PictureStripState();
}

class _PictureStripState extends State<PictureStrip> {
  static const _side = 16.0;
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
    var i = ((position.pixels + _tile * .6) / _tile).floor() - 1;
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
    final i = gallery.indexWhere((picture) => picture.id == widget.chosen) + 1;
    if (i == 0) return;
    final position = _scroll.position;
    final start = _side + i * _tile;
    if (start < position.pixels || start + _tile > position.pixels + _view) {
      _to(start - (_view - _tile) / 2, moving);
    }
  }

  double get _view => _scroll.position.viewportDimension;

  Future<void> _openGallery() async {
    final picture = await GalleryPage.open(
      context,
      dialect: widget.dialect,
      chosen: widget.chosen,
    );
    if (picture != null) widget.onChoose(picture);
  }

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context);
    final strings = widget.dialect.strings;
    return Column(
      children: [
        AnimatedSwitcher(
          duration: lasting(context, 260),
          child: widget.onPhoto
              ? widget.photoTools
              : ShelfNames(
                  shelf: _shelf,
                  strings: strings,
                  onTap: (shelf) => _to(
                    _tile * (1 + gallery.indexWhere((one) => one.shelf == shelf)),
                    true,
                  ),
                ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    _tile = max(56, (box.maxHeight - 27) * .82) + 8;
                    return ListView.builder(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(_side, 0, _side, 6),
                      itemExtent: _tile,
                      itemCount: gallery.length + 1,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: i == 0 ? _own(strings) : _picture(gallery[i - 1]),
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
                              color: tone.ink,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.grid_view_rounded, color: tone.card, size: 24),
                                Text(
                                  '${gallery.length}',
                                  style: label(13, color: tone.card),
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

  Widget _own(Strings strings) => SceneryTile(
    name: strings.ownPicture,
    chosen: widget.onPhoto,
    busy: widget.picking,
    onTap: widget.picking ? null : widget.onChoosePhoto,
    scenery: widget.photo,
    icon: widget.photo == null
        ? Icons.add_photo_alternate_outlined
        : widget.onPhoto
        ? Icons.cached
        : null,
  );

  Widget _picture(GalleryPicture picture) => SceneryTile(
    name: picture.nameIn(widget.dialect),
    chosen: picture.id == widget.chosen,
    busy: picture.id == widget.busy,
    onTap: () => widget.onChoose(picture),
    scenery: picture,
  );
}

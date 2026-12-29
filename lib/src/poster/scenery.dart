import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'gallery.dart';
import 'scenes.dart' as scenes;

/// Image sizes that Instagram and Facebook show without cropping.
enum PosterFormat {
  post(Size(1080, 1350)),
  square(Size(1080, 1080)),
  story(Size(1080, 1920));

  const PosterFormat(this.size);
  final Size size;
}

/// Where things go on a poster, in the image's own pixels: its size, the scale
/// and ground line of a city, the box of the words, and the row of page dots.
@immutable
class Stage {
  const Stage(this.size, this.scale, this.horizon, this.words, this.dots);
  final Size size;
  final double scale, horizon, dots;
  final Rect words;

  static Stage lerp(Stage a, Stage b, double t) => t <= 0
      ? a
      : t >= 1
      ? b
      : Stage(
          Size.lerp(a.size, b.size, t)!,
          ui.lerpDouble(a.scale, b.scale, t)!,
          ui.lerpDouble(a.horizon, b.horizon, t)!,
          Rect.lerp(a.words, b.words, t)!,
          ui.lerpDouble(a.dots, b.dots, t)!,
        );

  Object get _all => (size, scale, horizon, words, dots);

  @override
  bool operator ==(Object other) => other is Stage && other._all == _all;

  @override
  int get hashCode => _all.hashCode;
}

/// What a poster is made on: a picture of the gallery, or the user's own photo.
abstract interface class Scenery {
  Stage stageIn(PosterFormat format);
  void paint(Canvas canvas, Stage stage);
}

/// Light and dark in a picture made of pixels, from which the words get their colour.
abstract interface class Lit implements Scenery {
  ui.Image get image;

  /// How much it is shaded; null for as much as the words need.
  double? get shade;

  /// How bright the dark and the bright parts are behind [area] of [frame].
  ({double dark, double bright}) lightBehind(Rect area, Size frame);
}

enum City with Drawn implements GalleryPicture {
  erbil('هەولێر', 'Hewlêr', scenes.erbil),
  sulaymaniyah('سلێمانی', 'Silêmanî', scenes.sulaymaniyah),
  duhok('دهۆک', 'Dihok', scenes.duhok, lightSky: true),
  halabja('هەڵەبجە', 'Helebce', scenes.halabja),
  zakho('زاخۆ', 'Zaxo', scenes.zakho),
  amedi('ئامێدی', 'Amêdî', scenes.amedi, lightSky: true),
  akre('ئاکرێ', 'Akrê', scenes.akre),
  kirkuk('کەرکووک', 'Kerkûk', scenes.kirkuk);

  const City(this.sorani, this.kurmanji, this.draw, {this.lightSky = false});
  @override
  final String sorani, kurmanji;
  @override
  final void Function(Canvas canvas) draw;
  @override
  final bool lightSky;

  @override
  String get id => name;
  @override
  Shelf get shelf => Shelf.places;
}

/// A photo of the user's own, which fills the frame. It never leaves the phone.
@immutable
class PosterPhoto implements Lit {
  const PosterPhoto(
    this.image,
    this.light, {
    this.focus = const Offset(.5, .5),
    this.zoom = 1,
    this.shade,
  });

  static const maxZoom = 5.0;
  static const maxShade = .7;

  @override
  final ui.Image image;
  final LightMap light;

  /// The point of the photo at the middle of the frame, as a share of its size.
  final Offset focus;

  /// How much larger it is than it must be to fill the frame.
  final double zoom;

  @override
  final double? shade;

  /// Reads the photo at [path].
  static Future<PosterPhoto> open(String path) async {
    final bytes = await File(path).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      final image = (await codec.getNextFrame()).image;
      return PosterPhoto(image, await LightMap.of(image));
    } finally {
      codec.dispose();
    }
  }

  @override
  Stage stageIn(PosterFormat format) => switch (format) {
    // In the lower part, as faces and skies are mostly above.
    PosterFormat.post => Stage(
      format.size,
      1.13,
      1130,
      const Rect.fromLTRB(80, 640, 1000, 1260),
      58,
    ),
    PosterFormat.square => Stage(
      format.size,
      .9,
      900,
      const Rect.fromLTRB(80, 500, 1000, 1010),
      40,
    ),
    PosterFormat.story => Stage(
      format.size,
      1.45,
      1560,
      const Rect.fromLTRB(80, 860, 1000, 1560),
      266,
    ),
  };

  Size get _size => Size(image.width.toDouble(), image.height.toDouble());

  /// The part of the photo that shows in [frame], in the photo's pixels. It is
  /// always inside the photo.
  Rect crop(Size frame) {
    final part = _part(frame, zoom);
    return _inside(focus.dx * _size.width, focus.dy * _size.height, part);
  }

  Size _part(Size frame, double zoom) {
    final cover = max(frame.width / _size.width, frame.height / _size.height);
    return frame / (cover * zoom);
  }

  Rect _inside(double x, double y, Size part) => Rect.fromCenter(
    center: Offset(
      _between(x, part.width / 2, _size.width),
      _between(y, part.height / 2, _size.height),
    ),
    width: part.width,
    height: part.height,
  );

  static double _between(double at, double half, double whole) =>
      half * 2 >= whole ? whole / 2 : at.clamp(half, whole - half);

  /// The photo after a hand has pulled the point under [from] to [to], both a
  /// share of [frame], and has made it [zoom] large.
  PosterPhoto pulled(Size frame, Offset from, Offset to, double zoom) {
    zoom = zoom.clamp(1.0, maxZoom);
    final before = crop(frame);
    final part = _part(frame, zoom);
    final middle = _inside(
      before.left + from.dx * before.width - (to.dx - .5) * part.width,
      before.top + from.dy * before.height - (to.dy - .5) * part.height,
      part,
    ).center;
    return PosterPhoto(
      image,
      light,
      focus: Offset(middle.dx / _size.width, middle.dy / _size.height),
      zoom: zoom,
      shade: shade,
    );
  }

  PosterPhoto shaded(double? shade) =>
      PosterPhoto(image, light, focus: focus, zoom: zoom, shade: shade);

  @override
  ({double dark, double bright}) lightBehind(Rect area, Size frame) =>
      light.behind(area, frame, crop(frame), _size);

  @override
  void paint(Canvas canvas, Stage stage) => canvas.drawImageRect(
    image,
    crop(stage.size),
    Offset.zero & stage.size,
    Paint()..filterQuality = FilterQuality.medium,
  );

  Object get _all => (image, focus, zoom, shade);

  @override
  bool operator ==(Object other) => other is PosterPhoto && other._all == _all;

  @override
  int get hashCode => _all.hashCode;
}

/// How bright a photo is from place to place, on a coarse grid.
class LightMap {
  const LightMap(this.columns, this.rows, this.cells);
  final int columns, rows;

  /// Relative luminance, 0 to 1, row by row.
  final Float32List cells;

  static const _longest = 72;

  static Future<LightMap> of(ui.Image image) async {
    final scale = _longest / max(image.width, image.height);
    final columns = max(1, (image.width * scale).round());
    final rows = max(1, (image.height * scale).round());
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(0, 0, columns.toDouble(), rows.toDouble()),
      Paint()..filterQuality = FilterQuality.medium,
    );
    final picture = recorder.endRecording();
    final small = await picture.toImage(columns, rows);
    picture.dispose();
    final data = (await small.toByteData())!;
    small.dispose();
    return LightMap(
      columns,
      rows,
      Float32List.fromList([
        for (var i = 0; i < columns * rows; i++)
          Color.fromARGB(
            255,
            data.getUint8(i * 4),
            data.getUint8(i * 4 + 1),
            data.getUint8(i * 4 + 2),
          ).computeLuminance(),
      ]),
    );
  }

  /// The darkest and brightest tenth behind [area] of a [frame] that shows the
  /// [part] of an image of [size].
  ({double dark, double bright}) behind(Rect area, Size frame, Rect part, Size size) {
    final seen = area.intersect(Offset.zero & frame);
    double x(double at) => (part.left + at / frame.width * part.width) / size.width;
    double y(double at) => (part.top + at / frame.height * part.height) / size.height;
    return within(
      Rect.fromLTRB(x(seen.left), y(seen.top), x(seen.right), y(seen.bottom)),
    );
  }

  /// The darkest and brightest tenth within [area], a share of the photo.
  ({double dark, double bright}) within(Rect area) {
    int cell(double at, int count) => (at * count).floor().clamp(0, count - 1);
    final values = [
      for (var y = cell(area.top, rows); y <= cell(area.bottom, rows); y++)
        for (var x = cell(area.left, columns); x <= cell(area.right, columns); x++)
          cells[y * columns + x],
    ]..sort();
    return (
      dark: values[values.length ~/ 10],
      bright: values[values.length - 1 - values.length ~/ 10],
    );
  }
}

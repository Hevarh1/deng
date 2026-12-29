import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../dialect.dart';
import 'catalogue.dart';
import 'scenery.dart';

/// The parts of the gallery, in the order they are shown.
enum Shelf {
  places,
  real,
  nature,
  crafts,
  occasions;

  String nameIn(Strings strings) => switch (this) {
    real => strings.realPictures,
    places => strings.places,
    nature => strings.nature,
    crafts => strings.crafts,
    occasions => strings.occasions,
  };
}

/// A picture that comes with the app.
abstract interface class GalleryPicture implements Scenery {
  String get id;
  String get sorani;
  String get kurmanji;
  Shelf get shelf;
}

extension GalleryNames on GalleryPicture {
  String nameIn(Dialect dialect) => dialect == Dialect.sorani ? sorani : kurmanji;
}

/// Every picture of the gallery, shelf by shelf.
final List<GalleryPicture> gallery = [
  for (final shelf in Shelf.values)
    for (final picture in <GalleryPicture>[...renders, ...City.values, ...drawings])
      if (picture.shelf == shelf) picture,
];

/// Where a landmark and the words are. The landmark stands just under the words. A
/// story keeps clear of the buttons that Instagram lays over its top and bottom; the
/// picture runs on below them.
Stage galleryStage(PosterFormat format) => switch (format) {
  PosterFormat.post => Stage(
    format.size,
    1.13,
    1130,
    const Rect.fromLTRB(80, 90, 1000, 610),
    58,
  ),
  PosterFormat.square => Stage(
    format.size,
    .9,
    900,
    const Rect.fromLTRB(80, 66, 1000, 480),
    40,
  ),
  PosterFormat.story => Stage(
    format.size,
    1.45,
    1560,
    const Rect.fromLTRB(80, 290, 1000, 900),
    266,
  ),
};

/// A picture made of shapes, as `drawing.dart` says.
mixin Drawn implements GalleryPicture {
  void Function(Canvas canvas) get draw;

  /// Whether the words need to be dark.
  bool get lightSky;

  static final _drawn = <String, ui.Picture>{};

  Color get ink => lightSky ? const Color(0xFF3A1518) : const Color(0xFFFFF6E3);

  @override
  Stage stageIn(PosterFormat format) => galleryStage(format);

  @override
  void paint(Canvas canvas, Stage stage) {
    final drawn = _drawn[id] ??= () {
      final recorder = ui.PictureRecorder();
      draw(Canvas(recorder));
      return recorder.endRecording();
    }();
    canvas
      ..save()
      ..translate(stage.size.width / 2, stage.horizon)
      ..scale(stage.scale)
      ..drawPicture(drawn)
      ..restore();
  }
}

class Drawing with Drawn {
  const Drawing(
    this.id,
    this.sorani,
    this.kurmanji,
    this.shelf,
    this.draw, {
    this.lightSky = false,
  });
  @override
  final String id, sorani, kurmanji;
  @override
  final Shelf shelf;
  @override
  final void Function(Canvas canvas) draw;
  @override
  final bool lightSky;
}

/// A picture that was modelled and rendered beforehand, kept as an image of 1440 x
/// 1920. It has to be [open]ed before it can be painted.
class Render implements GalleryPicture {
  const Render(this.id, this.sorani, this.kurmanji, {this.shelf = Shelf.real});
  @override
  final String id, sorani, kurmanji;
  @override
  final Shelf shelf;

  String get asset => 'assets/scenes/$id.webp';
  String get small => 'assets/scenes/small/$id.webp';

  Future<OpenRender> open() async {
    final buffer = await rootBundle.loadBuffer(asset);
    final codec = await ui.instantiateImageCodecFromBuffer(buffer);
    try {
      final image = (await codec.getNextFrame()).image;
      return OpenRender(this, image, await LightMap.of(image));
    } finally {
      codec.dispose();
    }
  }

  @override
  Stage stageIn(PosterFormat format) => galleryStage(format);

  @override
  void paint(Canvas canvas, Stage stage) => throw StateError('$id is not open');
}

@immutable
class OpenRender implements Lit {
  const OpenRender(this.render, this.image, this.light);
  final Render render;
  @override
  final ui.Image image;
  final LightMap light;

  @override
  double? get shade => null;

  static const _size = Size(1440, 1920);

  /// What each format shows of it, by the height of the format.
  static const _square = Rect.fromLTRB(0, 300, 1440, 1740);
  static const _post = Rect.fromLTRB(0, 60, 1440, 1860);
  static const _story = Rect.fromLTRB(180, 0, 1260, 1920);

  static Rect crop(Size frame) {
    final height = frame.height;
    final part = height <= 1350
        ? Rect.lerp(_square, _post, max(0, (height - 1080) / 270))!
        : Rect.lerp(_post, _story, min(1, (height - 1350) / 570))!;
    return part;
  }

  @override
  Stage stageIn(PosterFormat format) => galleryStage(format);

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

  @override
  bool operator ==(Object other) => other is OpenRender && other.image == image;

  @override
  int get hashCode => image.hashCode;
}

/// Small images of the drawn pictures, so that a page full of them scrolls smoothly.
abstract final class Thumbnails {
  static const size = Size(216, 270);
  static final _made = <String, ui.Image>{};
  static final _making = <String, Future<ui.Image>>{};

  static ui.Image? ready(Drawn picture) => _made[picture.id];

  static Future<ui.Image> of(Drawn picture) => _making[picture.id] ??= () async {
    final recorder = ui.PictureRecorder();
    final stage = picture.stageIn(PosterFormat.post);
    final canvas = Canvas(recorder)..scale(size.width / stage.size.width);
    picture.paint(canvas, stage);
    final drawn = recorder.endRecording();
    final image = await drawn.toImage(size.width.round(), size.height.round());
    drawn.dispose();
    return _made[picture.id] = image;
  }();
}

/// Up to [count] colours that stand out in [scenery], unlike each other.
Future<List<Color>> coloursOf(Scenery scenery, {int count = 7}) async {
  const width = 36, height = 45;
  final stage = scenery.stageIn(PosterFormat.post);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(width / stage.size.width);
  scenery.paint(canvas, stage);
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  final data = (await image.toByteData())!;
  image.dispose();
  // Like colours are counted together, and strong ones count for more.
  final found = <int, (double, double, double, double)>{};
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    final r = data.getUint8(i), g = data.getUint8(i + 1), b = data.getUint8(i + 2);
    final strength = 1 + (max(r, max(g, b)) - min(r, min(g, b))) / 40;
    final (n, sr, sg, sb) = found[r >> 5 << 6 | g >> 5 << 3 | b >> 5] ?? (0, 0, 0, 0);
    found[r >> 5 << 6 | g >> 5 << 3 | b >> 5] = (
      n + strength,
      sr + r * strength,
      sg + g * strength,
      sb + b * strength,
    );
  }
  final ranked = found.values.toList()..sort((a, b) => b.$1.compareTo(a.$1));
  final chosen = <Color>[];
  for (final (n, r, g, b) in ranked) {
    final color = Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
    final own = chosen.every(
      (other) =>
          (color.r - other.r).abs() +
              (color.g - other.g).abs() +
              (color.b - other.b).abs() >
          .42,
    );
    if (own) chosen.add(color);
    if (chosen.length == count) break;
  }
  return chosen..sort((a, b) => b.computeLuminance().compareTo(a.computeLuminance()));
}

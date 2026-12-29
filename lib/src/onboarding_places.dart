import 'dart:math';

import 'package:flutter/material.dart';

import 'dialect.dart';
import 'home_paint.dart';
import 'home_view.dart' show FirstMessage, SpeakWords;
import 'logo.dart';
import 'message.dart';
import 'springs.dart';
import 'tape.dart';
import 'theme.dart';

/// A text on its lines, of which each word can move by itself.
class Words {
  Words(
    this.text, {
    required TextStyle style,
    required TextDirection direction,
    required double width,
    required TextScaler scaler,
    TextAlign align = TextAlign.start,
    Color? other,
  }) : em = scaler.scale(style.fontSize!) {
    TextPainter lay(String text, TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textAlign: align,
      textScaler: scaler,
    );
    final whole = lay(text, style)..layout(minWidth: width, maxWidth: width);
    height = whole.height;
    line = height / whole.computeLineMetrics().length;
    var from = 0, row = -1;
    var top = double.negativeInfinity;
    for (final word in text.split(' ')) {
      final boxes = whole.getBoxesForSelection(
        TextSelection(baseOffset: from, extentOffset: from + word.length),
      );
      from += word.length + 1;
      if (boxes.isEmpty) continue;
      final place = boxes
          .map((box) => box.toRect())
          .reduce((a, b) => a.expandToInclude(b));
      if (place.center.dy > top + line / 2) {
        row++;
        top = place.center.dy;
      }
      all.add((
        ink: lay(word, style)..layout(),
        other: other == null ? null : (lay(word, style.copyWith(color: other))..layout()),
        at: Offset(place.center.dx, (row + .5) * line),
        wide: place.width,
        row: row,
      ));
    }
    whole.dispose();
  }

  final String text;

  /// The size of the letters, and of a line.
  final double em;
  late final double line, height;
  final all = <Word>[];
  int get rows => all.last.row + 1;

  void dispose() {
    for (final word in all) {
      word.ink.dispose();
      word.other?.dispose();
    }
  }
}

/// One of them: how it is drawn, its middle, and its line.
typedef Word = ({TextPainter ink, TextPainter? other, Offset at, double wide, int row});

/// A title with its sentence, and where the rest of the screen begins below them.
typedef Heading = ({Words big, Words small, double top, double end});

/// Where everything of the introduction is on one screen, in one dialect.
class IntroPlaces {
  IntroPlaces({
    required this.screen,
    required EdgeInsets padding,
    required this.dialect,
    required this.tone,
    required this.scaler,
  }) : top = padding.top,
       bottom = screen.height - max(padding.bottom, 14) - 8 {
    _header();
    _headings();
    _choosing();
    _listening();
    _reading();
    _picture();
    _home();
    _button();
  }

  static const edge = Message.edge, pitch = 6.0;

  final Size screen;
  final double top, bottom;
  final Dialect dialect;
  final Tone tone;
  final TextScaler scaler;

  /// Letters that are large already grow less, or there would be no room for what
  /// they are about.
  late final large = scaler.clamp(maxScaleFactor: 1.2);

  Strings get strings => dialect.strings;
  bool get rtl => dialect.direction == TextDirection.rtl;
  bool get tight => screen.height < 700;
  bool get narrow => screen.width < 350;
  double get wide => screen.width - 2 * edge;

  /// The record button of the home screen, and where the foot of the page begins.
  double get size => tight ? 66 : 74;
  double get foot => bottom - size;
  double get middle => top + 28;

  Rect from(double start, double top, double width, double height) =>
      Rect.fromLTWH(rtl ? screen.width - start - width : start, top, width, height);

  // -- The header, as on the home screen.

  late final Rect logo;
  late final Offset dot;
  late final double dotTip;

  void _header() {
    final height = narrow ? 33.0 : 45.0, unit = height / Logo.height;
    logo = from(edge, middle - height / 2, Logo.width * unit, height);
    dot = logo.center + (Logo.dot - Logo.middle) * unit;
    dotTip = Logo.dotTip * unit;
  }

  // -- The titles.

  late final List<Heading> headings;

  void _headings() {
    final other = Dialect.values[1 - dialect.index];
    final start = rtl ? TextAlign.right : TextAlign.left;
    final top = this.top + 56 + (tight ? 8 : 20);
    headings = [
      for (final (i, (title, sentence)) in [
        // The question is in both dialects until one is chosen.
        (strings.chooseDialect, other.strings.chooseDialect),
        (strings.speakTitle, strings.speakText),
        (strings.fileTitle, strings.fileText),
        (strings.useTitle, strings.useText),
        (strings.worksOffline, strings.staysHere),
      ].indexed)
        () {
          Heading lay(double less) {
            final big = Words(
              title,
              style: body(
                (narrow
                        ? 24
                        : tight
                        ? 26
                        : 30) *
                    (i == 0 ? less : 1),
                weight: 800,
                color: tone.ink,
                height: 1.38,
              ),
              direction: dialect.direction,
              width: wide,
              scaler: large,
            );
            final (size, weight) = i == 0
                ? (narrow ? 20.0 : 24.0, 700)
                : (narrow ? 14.0 : 16.0, 500);
            final small = Words(
              sentence,
              style: body(size * less, weight: weight, color: tone.faded, height: 1.55),
              direction: i == 0 ? other.direction : dialect.direction,
              align: start,
              width: wide,
              scaler: i == 0 ? large : scaler,
            );
            final end = top + big.height + 5 + small.height + (tight ? 10 : 22);
            return (big: big, small: small, top: top, end: end);
          }

          // What has to stand below: the two messages, or a little of the wave.
          final need = switch (i) {
            0 => 2 * 56 + 12 + 6,
            4 => 40,
            _ => 0,
          };
          // Only on half a screen do they not fit as large as the phone wants them.
          var less = 1.0, heading = lay(less);
          while (foot - heading.end < need && less > .5) {
            heading.big.dispose();
            heading.small.dispose();
            heading = lay(less -= .06);
          }
          return heading;
        }(),
    ];
  }

  // -- 1. Two messages, one from each side.

  late final List<Rect> bubbles;
  late final List<Offset> seats;
  late final List<TextPainter> names;

  /// Whether they only have room for the name, and none for a voice below it.
  late final bool slim;

  void _choosing() {
    final width = wide - (narrow ? 34 : 52), end = headings[0].end;
    final height = min(tight ? 98.0 : 118.0, max(48.0, (foot - end - 12 - 6) / 2));
    slim = height < 90;
    final y = end + max(0, (foot - end - 2 * height - 12) * .42);
    bubbles = [
      Rect.fromLTWH(screen.width - edge - width, y, width, height),
      Rect.fromLTWH(edge, y + height + 12, width, height),
    ];
    final seat = slim ? height / 2 : 36.0;
    seats = [
      bubbles[0].topLeft + Offset(34, seat),
      bubbles[1].topRight + Offset(-34, seat),
    ];
    names = [
      for (final each in Dialect.values)
        TextPainter(
          text: TextSpan(
            text: each.label,
            style: body(tight ? 23 : 26, weight: 600, color: tone.ink, height: 1.5),
          ),
          textDirection: each.direction,
          textScaler: large,
        )..layout(),
    ];
  }

  /// How far below the top of its message the middle of a name is.
  double nameAt(int i) =>
      slim ? bubbles[i].height / 2 : (tight ? 12 : 15) + names[i].height / 2;

  // What is shown below a title. Where very large letters leave no room for it, it is
  // left out, for the sentence says the same.
  late final bool hasTape, hasNote, hasRead, hasPhoto, hasActs;

  // -- 2. Listening, where the app does it.

  late final Words said;
  late final Voice voice;
  late final Rect tape;
  late final double head = screen.width * .72;

  /// The message around words that are [height] high.
  Rect live(double height) => from(edge, headings[1].end, wide, 34 + height);

  void _listening() {
    final end = headings[1].end, low = foot - (tight ? 14 : 26);
    final least = tight ? 64.0 : 130.0;
    double high(Words words) =>
        max(low - (tight ? 116 : 190), end + words.height + 34 + 22);
    var words = _fit(
      strings.exampleSaid,
      narrow
          ? const [21, 18, 16.5]
          : tight
          ? const [22, 19, 17]
          : const [26, 23, 20],
      low - least - 22 - 34 - end,
    );
    if (low - high(words) < 56) {
      words.dispose();
      words = _fit(strings.exampleSaid, const [16.5], low - 56 - 22 - 34 - end);
    }
    said = words;
    hasTape = low - high(said) > 55;
    voice = Voice(said.all.map((word) => word.ink.plainText.length), 11 + dialect.index);
    tape = Rect.fromLTRB(0, min(high(said), low - 55), screen.width, low);
  }

  /// The example in the largest letters that leave room for the rest, and only the
  /// first part of it where even the smallest do not.
  Words _fit(String text, List<double> sizes, double room) {
    for (var part = text; ;) {
      final less = _shorter(part);
      for (final size in sizes) {
        final words = Words(
          part,
          style: body(size, weight: 600, color: tone.ink, height: 1.68),
          other: Colors.white,
          direction: dialect.direction,
          width: wide - 2 * Message.bigSide,
          scaler: large,
        );
        if (words.height <= room || less == null && size == sizes.last) return words;
        words.dispose();
      }
      part = less!;
    }
  }

  /// [text] without its last clause, which starts after a comma or with an "and". Not
  /// every "and" starts one: "bav û kalên" has to stay whole.
  static String? _shorter(String text) {
    final at = [' و ', ' û min ', ' û em ', '، '].map(text.lastIndexOf).reduce(max);
    return at < 0 ? null : '${text.substring(0, at)}.';
  }

  // -- 3. A voice message of somebody else, and below it what it says.

  late final Words sent;
  late final Rect note, strip;
  late final Offset play;
  late final int slots;
  late final TextPainter file;
  late final List<TextPainter> clocks;

  Rect read(double height) => from(edge, note.bottom + 12, wide, 34 + height);

  void _reading() {
    final end = headings[2].end, height = tight ? 78.0 : 88.0;
    final low = foot - (tight ? 8 : 18), room = low - end - height - 12 - 34;
    var words = _fit(
      strings.exampleSent,
      narrow
          ? const [18, 16.5, 15]
          : tight
          ? const [19, 17]
          : const [23, 20, 18],
      room,
    );
    if (words.height > room) {
      words.dispose();
      words = _fit(strings.exampleSent, const [15], room);
    }
    sent = words;
    hasRead = sent.height <= room;
    hasNote = low - end >= height;
    final width = wide - (narrow ? 34 : 52);
    final spare = hasRead ? room - sent.height : low - end - height;
    final y = end + max(0, spare * .36);
    note = from(screen.width - edge - width, y, width, height);
    const side = 16.0, round = 40.0, before = side + round + side;
    final line = note.top + (height - 26) / 2 + 4;
    play = Offset(
      rtl ? note.right - side - round / 2 : note.left + side + round / 2,
      line,
    );
    slots = (width - before - 22) ~/ pitch;
    strip = Rect.fromLTWH(
      rtl ? note.right - before - slots * pitch : note.left + before,
      line - 18,
      slots * pitch,
      36,
    );
    final style = Message.clock(tone.faded);
    TextPainter lay(String text, TextDirection direction) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textScaler: large,
      maxLines: 1,
    )..layout(maxWidth: strip.width - 44);
    file = lay(strings.openAudio, dialect.direction);
    clocks = [for (var i = 0; i < 7; i++) lay('0:0$i', TextDirection.ltr)];
  }

  // -- 4. A picture, and what can be done with the text.

  late final Rect photo;

  /// Where the picture opens: in its middle, or lower where the words are there.
  late final Offset eye;

  /// From there to the tips of the diamond that covers it all.
  late final double full;
  late final double actTop, actWidth;

  /// How high each of the five is: one or two lines of words below its icon; and how
  /// wide a line can be, so that no word is broken.
  late final List<double> actTall, actLine;

  /// How much larger the words are there than in the message, and their middles.
  late final double photoScale;
  late final List<Offset> photoWords;
  late final ({double y, double height, double pitch}) photoWave;

  List<String> get actNames => [
    strings.share,
    strings.copy,
    strings.editText,
    strings.picture,
    strings.myWords,
  ];

  void _picture() {
    actWidth = (wide + 12) / 5;
    actLine = [
      for (final name in actNames)
        () {
          final longest = name.split(' ').map((word) => _markWord(word, 999, 999).width);
          var line = actWidth - 8;
          while (scaler.scale(line) < longest.reduce(max) + 1) {
            line += 2;
          }
          return line;
        }(),
    ];
    actTall = [
      for (final (i, name) in actNames.indexed)
        45 + min(36, _markWord(name, actLine[i], actWidth - 6).height),
    ];
    final gap = tight ? 8.0 : 12.0, end = headings[3].end;
    final deep = foot - (tight ? 6 : 18) - end, acts = actTall.reduce(max) + gap;
    hasActs = deep - acts >= 100;
    hasPhoto = deep >= 100;
    final height = min(max(100.0, hasActs ? deep - acts : deep), wide * 1.25);
    // Of 4 by 5 as in a post, and wider where there is little height for it.
    final width = max(height * .8, min(wide, 200.0));
    photo = Rect.fromLTWH((screen.width - width) / 2, end, width, height);
    actTop = photo.bottom + gap;

    // The same lines as in the message, only in the middle: no word crosses another.
    final lines = [
      for (var row = 0; row < sent.rows; row++)
        () {
          final own = sent.all.where((word) => word.row == row);
          final left = own.map((word) => word.at.dx - word.wide / 2).reduce(min);
          final right = own.map((word) => word.at.dx + word.wide / 2).reduce(max);
          return (middle: (left + right) / 2, wide: right - left);
        }(),
    ];
    final waveHeight = height < 160
        ? 12.0
        : tight
        ? 14.0
        : 26.0;
    final head = height * .075;
    photoScale = [
      width * .86 / lines.map((line) => line.wide).reduce(max),
      26 / sent.em,
      height * .5 / sent.height,
    ].reduce(min);
    photoWords = [
      for (final word in sent.all)
        photo.topCenter +
            Offset(0, head) +
            Offset(word.at.dx - lines[word.row].middle, word.at.dy) * photoScale,
    ];
    final below = photo.top + head + sent.height * photoScale + 18;
    eye = Offset(photo.center.dx, max(photo.center.dy, below));
    full = width / 2 + max(eye.dy - photo.top, photo.bottom - eye.dy) + 2;
    photoWave = (
      y: photo.top + head + sent.height * photoScale + (tight ? 12 : 24),
      height: waveHeight,
      pitch: width > 260 ? 4.5 : 3.4,
    );
  }

  /// The size that the word of an `ActionMark` takes, no larger than [room].
  Size _markWord(String text, double width, double room) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: body(13, weight: 600, height: 1.35)),
      textDirection: dialect.direction,
      textScaler: scaler,
      maxLines: 2,
    )..layout(maxWidth: scaler.scale(width));
    final size = painter.size * min(1, room / painter.width);
    painter.dispose();
    return size;
  }

  Rect act(int i) => from(edge - 6 + actWidth * i, actTop, actWidth, actTall[i]);

  // -- 5 and 6. The home screen before there are notes.

  late final Offset button;
  late final Rect message;

  /// The wave there and, in the last step, a little lower.
  late final double waveHome, wave, waveHeight, waveScale;
  late final int waveSide;

  /// Its two tools, and the soft rounds behind their icons.
  late final List<Rect> tools, rounds;
  late final Rect speak;

  void _home() {
    button = from(edge, foot, size, size).center;
    final width = wide - FirstMessage.padding.horizontal - 14 - 40;
    final text = TextPainter(
      text: TextSpan(text: strings.noNotes, style: Message.small(tone.ink)),
      textDirection: dialect.direction,
      textScaler: scaler,
    )..layout(maxWidth: width);
    final height = max(40.0, text.height) + FirstMessage.padding.vertical;
    text.dispose();
    message = from(edge, foot - 28 - height, wide, height);

    final above = top + 56;
    waveHeight = message.top - above;
    waveHome = above + waveHeight / 2;
    waveSide = WelcomePainter.sideOf(screen.width);
    var tallest = 0.0;
    for (var i = 2; i <= waveSide; i++) {
      for (final each in [i, -i]) {
        tallest = max(tallest, WelcomePainter.half(each, waveSide, waveHeight));
      }
    }
    final room = foot - 12 - headings[4].end;
    waveScale = min(1, room / 2 / tallest);
    final half = tallest * waveScale;
    wave = max(waveHome, headings[4].end + half + (room - 2 * half) * .36);

    final (:tool, gap: _) = SpeakWords.measures(screen);
    speak = from(edge + size, foot, wide - size - 2 * tool, size);
    tools = [
      for (final i in [2, 1]) from(screen.width - edge - i * tool, foot, tool, size),
    ];
    rounds = [
      for (final (i, name) in [strings.openAudio, strings.myWords].indexed)
        () {
          final word = _markWord(name, tool - 10, tool - 6);
          final tall = 45 + min(word.height, size - 45);
          return Rect.fromLTWH(
            tools[i].center.dx - 20,
            tools[i].center.dy - tall / 2,
            40,
            40,
          );
        }(),
    ];
  }

  // -- The button that goes on.

  double get nextSize => narrow ? 16 : 17;
  double get nextTall => tight ? 54 : 58;

  /// As wide as it is with *next* on it, and with *begin*.
  late final double nextWidth, beginWidth, skipWidth;

  void _button() {
    double width(String text, double size) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: label(size)),
        textDirection: dialect.direction,
        textScaler: large,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width.ceilToDouble();
    }

    final side = narrow ? 32 : 52;
    nextWidth = max(72, width(strings.next, nextSize) + side);
    // It becomes the two tools, and has no more room than they do.
    beginWidth = min(width(strings.begin, nextSize) + side, 2 * tools.first.width);
    skipWidth = max(48, width(strings.skip, 15) + 24);
  }

  void dispose() {
    for (final heading in headings) {
      heading.big.dispose();
      heading.small.dispose();
    }
    said.dispose();
    sent.dispose();
    for (final painter in [...names, file, ...clocks]) {
      painter.dispose();
    }
  }
}

/// A made up recording: a burst of bars for every word, with quiet between them.
class Voice {
  Voice(Iterable<int> letters, int seed) {
    final random = Random(seed);
    for (final count in letters) {
      final long = ((count * 1.25).round() + 2).clamp(4, 12), from = levels.length;
      for (var i = 0; i < long; i++) {
        final swell = .55 + .45 * sin(pi * (i + .5) / long);
        levels.add(.52 + .48 * random.nextDouble() * swell);
      }
      bursts.add((from, levels.length));
      levels.addAll(const [.1, .1, .1]);
    }
  }

  final levels = <double>[];
  final bursts = <(int, int)>[];
}

/// The bars of a voice in a message, which are the same every time.
double stripHalf(List<double> voice, int slot, double height) =>
    Bars.half(voice[slot % voice.length], height);

Rect mixRect(Rect a, Rect b, double t) => Rect.fromLTRB(
  mix(a.left, b.left, t),
  mix(a.top, b.top, t),
  mix(a.right, b.right, t),
  mix(a.bottom, b.bottom, t),
);

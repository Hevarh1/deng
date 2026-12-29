import 'package:flutter/widgets.dart';

enum Dialect {
  sorani('ku-Sorani', 'سۆرانی', TextDirection.rtl, Strings.sorani),
  kurmanji('ku-Kurmanji', 'Kurmancî', TextDirection.ltr, Strings.kurmanji);

  const Dialect(this.code, this.label, this.direction, this.strings);

  /// The recognizer's language code.
  final String code;
  final String label;
  final TextDirection direction;
  final Strings strings;

  static Dialect fromCode(Object? code) =>
      values.firstWhere((d) => d.code == code, orElse: () => sorani);
}

/// The interface text. It follows the dialect being transcribed.
class Strings {
  const Strings({
    required this.appName,
    required this.loading,
    required this.listening,
    required this.finishing,
    required this.start,
    required this.resume,
    required this.stop,
    required this.share,
    required this.copy,
    required this.copied,
    required this.newNote,
    required this.noNotes,
    required this.delete,
    required this.deleted,
    required this.undo,
    required this.microphoneOff,
    required this.recordingFailed,
    required this.loadingFailed,
    required this.retry,
    required this.saveImage,
    required this.imageSaved,
    required this.saveFailed,
    required this.post,
    required this.square,
    required this.story,
    required this.openAudio,
    required this.readingAudio,
    required this.audioFailed,
    required this.noSpeech,
    required this.myWords,
    required this.wordsHelp,
    required this.wordsWaiting,
    required this.wordsShort,
    required this.useAgain,
    required this.wordHint,
    required this.add,
    required this.addToWords,
    required this.wordAdded,
    required this.color,
    required this.background,
    required this.font,
    required this.size,
    required this.none,
    required this.box,
    required this.lines,
    required this.opacity,
    required this.shadow,
    required this.right,
    required this.centre,
    required this.left,
    required this.automatic,
    required this.otherColor,
    required this.editText,
    required this.reset,
    required this.done,
    required this.cancel,
    required this.moveHint,
    required this.speak,
    required this.picture,
    required this.today,
    required this.yesterday,
    required this.beforeNoon,
    required this.afterNoon,
    required this.beforeNoonSpoken,
    required this.afterNoonSpoken,
    required this.voiceLength,
    required this.search,
    required this.nothingFound,
    required this.back,
    required this.photoFailed,
    required this.select,
    required this.selected,
    required this.all,
    required this.pastWeek,
    required this.olderThanMonth,
    required this.deleteMany,
    required this.deletedMany,
    required this.grammar,
    required this.fixGrammar,
    required this.grammarHelp,
    required this.pasteHint,
    required this.pasteThere,
    required this.ownPicture,
    required this.addPhoto,
    required this.changePhoto,
    required this.change,
    required this.manyPictures,
    required this.looks,
    required this.gallery,
    required this.allPictures,
    required this.anyPicture,
    required this.words,
    required this.realPictures,
    required this.places,
    required this.nature,
    required this.crafts,
    required this.occasions,
    required this.redo,
    required this.align,
    required this.outline,
    required this.voiceWave,
    required this.fromPicture,
    required this.brightness,
    required this.zoom,
    required this.settings,
    required this.appearance,
    required this.likePhone,
    required this.lightMode,
    required this.darkMode,
    required this.dialect,
    required this.dialectHelp,
    required this.about,
    required this.aboutText,
    required this.worksOffline,
    required this.staysHere,
    required this.version,
    required this.privacy,
    required this.privacyText,
    required this.privacyParts,
    required this.licences,
    required this.licencesHelp,
    required this.others,
    required this.chooseDialect,
    required this.speakTitle,
    required this.speakText,
    required this.fileTitle,
    required this.fileText,
    required this.useTitle,
    required this.useText,
    required this.next,
    required this.skip,
    required this.begin,
    required this.showIntro,
    required this.thisIsExample,
    required this.exampleSaid,
    required this.exampleSent,
  });

  final String appName, loading, listening, finishing, start, resume, stop;
  final String share, copy, copied, newNote, noNotes, delete, deleted, undo;
  final String microphoneOff, recordingFailed, loadingFailed, retry;
  final String openAudio, readingAudio, audioFailed, noSpeech;
  final String myWords, wordsHelp, wordHint, add, addToWords, wordAdded;

  /// Above the words that are not listened for: why not, for want of room or of
  /// letters, and what a tap on one does.
  final String wordsWaiting, wordsShort, useAgain;
  final String saveImage, imageSaved, saveFailed, post, square, story;
  final String color, background, font, size, none, box, lines, opacity, shadow;
  final String right, centre, left, automatic, otherColor;
  final String editText, reset, done, cancel, moveHint;
  final String speak, picture, today, yesterday, search, nothingFound, back;
  final String photoFailed;

  /// The marks of a time of day, and the words they stand for.
  final String beforeNoon, afterNoon, beforeNoonSpoken, afterNoonSpoken;

  /// With `{n}` for how long, as a screen reader says it.
  final String voiceLength;
  final String select, all, pastWeek, olderThanMonth;
  final String grammar, fixGrammar, grammarHelp, pasteHint, pasteThere;

  /// The user's own photo behind the words: what it is called, and what to do.
  final String ownPicture, addPhoto, changePhoto;

  /// [changePhoto] in one word, for under the photo itself.
  final String change;

  final String looks, gallery, allPictures, anyPicture, realPictures;

  /// What is written on a picture, against what is behind it.
  final String words;
  final String places, nature, crafts, occasions;
  final String redo, align, outline, voiceWave, fromPicture, brightness, zoom;
  final String settings, appearance, likePhone, lightMode, darkMode;
  final String dialect, dialectHelp, about, aboutText, worksOffline, staysHere;
  final String version, licences, licencesHelp, others;

  /// The privacy policy: what comes first, and then each part under its title. It says
  /// what PRIVACY.md says.
  final String privacy, privacyText;
  final List<(String, String)> privacyParts;

  /// The introduction: a title and a sentence for each of its steps.
  final String chooseDialect, speakTitle, speakText, fileTitle, fileText;
  final String useTitle, useText, next, skip, begin, showIntro;

  /// What is spoken there, and what a voice message says. Where a phone has no room
  /// for all of a sentence, only its first part is shown.
  final String thisIsExample, exampleSaid, exampleSent;

  /// With `{n}` for how many pictures a long text became.
  final String manyPictures;

  /// With `{n}` for how many notes.
  final String selected, deleteMany, deletedMany;

  static const sorani = Strings(
    appName: 'دەنگ',
    loading: 'ئامادە دەکرێت…',
    listening: 'گوێ دەگرم…',
    finishing: 'دەقەکە ڕاست دەکرێتەوە…',
    start: 'تۆمارکردن',
    resume: 'درێژەپێدان',
    stop: 'وەستاندن',
    share: 'هاوبەشکردن',
    copy: 'کۆپی',
    copied: 'کۆپی کرا',
    newNote: 'نوێ',
    noNotes: 'هێشتا هیچ نووسینێک نییە. هەر شتێک تۆمار بکەیت لێرە هەڵدەگیرێت.',
    delete: 'سڕینەوە',
    deleted: 'سڕایەوە',
    undo: 'گەڕاندنەوە',
    microphoneOff: 'ڕێگە بە مایکرۆفۆن نەدراوە. لە ڕێکخستنەکانی مۆبایلەکەت چالاکی بکە.',
    recordingFailed: 'تۆمارکردن سەرکەوتوو نەبوو. دووبارە هەوڵ بدەوە.',
    loadingFailed: 'مۆدێلی دەنگ نەکرایەوە.',
    retry: 'دووبارە هەوڵ بدەوە',
    saveImage: 'هەڵگرتنی وێنە',
    imageSaved: 'لە گەلەری هەڵگیرا',
    saveFailed: 'وێنەکە هەڵنەگیرا. دووبارە هەوڵ بدەوە.',
    post: 'پۆست',
    square: 'چوارگۆشە',
    story: 'ستۆری',
    openAudio: 'فایلی دەنگ',
    readingAudio: 'دەنگەکە دەخوێنرێتەوە…',
    audioFailed: 'ئەم فایلە نەکرایەوە. فایلێکی دەنگی تر تاقی بکەوە.',
    noSpeech: 'هیچ قسەیەک نەبیسترا.',
    myWords: 'وشەکانم',
    wordsHelp:
        'ئەگەر ناوێک یان وشەیەک بە هەڵە دەنووسرێت، لێرە زیادی بکە. '
        'جاری داهاتوو باشتر دەناسرێتەوە.',
    wordsWaiting:
        'تەنها نوێترین وشەکان بەکاردێن. '
        'دەست لە وشەیەکی کاڵ بدە بۆ ئەوەی دیسان بەکاربێت.',
    wordsShort: 'وشەی کەمتر لە سێ پیت بەکارنایەت.',
    useAgain: 'دیسان بەکاری بهێنە:',
    wordHint: 'ناو یان وشەیەک بنووسە',
    add: 'زیادکردن',
    addToWords: 'زیادکردن بۆ وشەکانم',
    wordAdded: 'بۆ وشەکانم زیاد کرا',
    color: 'ڕەنگ',
    background: 'پاشبنەما',
    font: 'فۆنت',
    size: 'قەبارە',
    none: 'هیچ',
    box: 'چوارگۆشە',
    lines: 'هێڵ بە هێڵ',
    opacity: 'تۆخی',
    shadow: 'سێبەر',
    right: 'ڕاست',
    centre: 'ناوەڕاست',
    left: 'چەپ',
    automatic: 'خۆکار',
    otherColor: 'ڕەنگێکی تر',
    editText: 'دەستکاری دەق',
    reset: 'وەک خۆی لێ بکەوە',
    done: 'تەواو',
    cancel: 'پاشگەزبوونەوە',
    moveHint: 'دەقەکە بە پەنجە بجووڵێنە. بە دوو پەنجە گەورەی بکە و بیسووڕێنە.',
    speak: 'قسە بکە',
    picture: 'وێنە',
    today: 'ئەمڕۆ',
    yesterday: 'دوێنێ',
    beforeNoon: 'پ.ن',
    afterNoon: 'د.ن',
    beforeNoonSpoken: 'پێش نیوەڕۆ',
    afterNoonSpoken: 'دوای نیوەڕۆ',
    voiceLength: 'درێژیی دەنگ {n}',
    search: 'گەڕان',
    nothingFound: 'هیچ نەدۆزرایەوە.',
    back: 'گەڕانەوە',
    photoFailed: 'ئەم وێنەیە نەکرایەوە. وێنەیەکی تر تاقی بکەوە.',
    select: 'هەڵبژاردن',
    selected: '{n} هەڵبژێردراوە',
    all: 'هەموو',
    pastWeek: 'حەفتەی ڕابردوو',
    olderThanMonth: 'کۆنتر لە مانگێک',
    deleteMany: 'سڕینەوەی {n} نووسین؟',
    deletedMany: '{n} نووسین سڕایەوە',
    grammar: 'ڕێزمان',
    fixGrammar: 'ڕاستکردنەوەی ڕێزمان',
    grammarHelp: 'دەقەکە بۆ ئەو بەرنامەیە دەنێردرێت کە هەڵیدەبژێریت.',
    pasteHint: 'دەقەکە کۆپیش کرا. ئەگەر دەرنەکەوت، لێرە دایبنێ.',
    pasteThere: 'دەقەکە کۆپی دەکرێت، لەوێ دایبنێ.',
    ownPicture: 'وێنەی خۆت',
    addPhoto: 'وێنەی خۆت زیاد بکە',
    changePhoto: 'وێنەکە بگۆڕە',
    change: 'بیگۆڕە',
    manyPictures: 'دەقەکە درێژە، بۆیە بووە بە {n} وێنە',
    looks: 'شێواز',
    gallery: 'گەلەری',
    allPictures: 'هەموو وێنەکان',
    anyPicture: 'بە هەڵکەوت',
    words: 'دەق',
    realPictures: 'ڕاستەقینە',
    places: 'شوێنەکان',
    nature: 'سروشت و ژیان',
    crafts: 'کەلتوور',
    occasions: 'بۆنەکان',
    redo: 'دووبارەکردنەوە',
    align: 'ڕیزکردن',
    outline: 'لێوار',
    voiceWave: 'شەپۆلی دەنگ',
    fromPicture: 'لە وێنەکەوە',
    brightness: 'تاریکی',
    zoom: 'نزیککردنەوە',
    settings: 'ڕێکخستنەکان',
    appearance: 'ڕووکار',
    likePhone: 'وەک مۆبایلەکە',
    lightMode: 'ڕووناک',
    darkMode: 'تاریک',
    dialect: 'زاراوە',
    dialectHelp: 'ئەو زاراوەیەی کە قسەی پێ دەکەیت. زمانی بەرنامەکەش لەگەڵیدا دەگۆڕێت.',
    about: 'دەربارەی دەنگ',
    aboutText:
        'دەنگ قسەی کوردیت بۆ دەکاتە دەق، بە سۆرانی و کورمانجی. دواتر دەتوانیت دەقەکە هاوبەش بکەیت یان بیخەیتە سەر وێنەیەک.',
    worksOffline: 'بێ ئینتەرنێت کار دەکات',
    staysHere: 'دەنگ و نووسینەکانت لە مۆبایلەکەتدا دەمێننەوە',
    version: 'وەشانی',
    privacy: 'پاراستنی نهێنی',
    privacyText:
        'دەنگ لەسەر مۆبایلەکەت قسە دەکاتە دەق. مۆڵەتی ئینتەرنێت و هەژمار و ڕیکلامی نییە، و چاودێریت ناکات. '
        'هیچ زانیارییەکت بۆ دروستکەری بەرنامەکە نانێردرێت.',
    privacyParts: [
      (
        'مایکرۆفۆن',
        'تەنها کاتێک تۆمار دەکەیت بەکاردێت. قسەکەت لەسەر مۆبایلەکە دەکرێتە دەق، و دەنگەکە هەڵناگیرێت.',
      ),
      (
        'نووسینەکانت',
        'دەقەکان، شەپۆلێکی بچووکی دەنگی هەر نووسینێک، وشەکانت و ڕێکخستنەکانت تەنها لە مۆبایلەکەتدا هەڵدەگیرێن. '
            'بە سڕینەوەی نووسینێک یان بەرنامەکە، ئەوانیش دەسڕێنەوە.',
      ),
      (
        'فایل و وێنە',
        'بەرنامەکە تەنها ئەوانە دەخوێنێتەوە کە خۆت هەڵیاندەبژێریت یان لەگەڵ دەنگ هاوبەشیان دەکەیت. '
            'لەوانەیە کۆپییەکی کاتی لە مۆبایلەکەدا بمێنێتەوە، تا یەکێکی تر جێگەی دەگرێتەوە یان دەسڕێتەوە.',
      ),
      (
        'هاوبەشکردن',
        'دەق یان وێنە تەنها کاتێک لە بەرنامەکە دەردەچێت کە خۆت هاوبەشی بکەیت، کۆپی بکەیت یان هەڵیبگریت. '
            'ئەگەر ڕێزمان بە ChatGPT یان Gemini یان Claude ڕاست بکەیتەوە، دەقەکە دەدرێتە ئەو بەرنامەیە یان ماڵپەڕەکەی، و مەرجەکانی ئەو کاری پێ دەکرێت.',
      ),
      ('پرسیار', 'لە لاپەڕەی دەنگ لە Google Play ئیمەیڵێک هەیە بۆ پەیوەندی.'),
    ],
    licences: 'مۆڵەتەکان',
    licencesHelp: 'ئەو نەرمەکاڵا و فۆنتانەی کە ئەم بەرنامەیەیان پێ دروست کراوە',
    others: 'ئەوانی تر',
    chooseDialect: 'بە کام زاراوە قسە دەکەیت؟',
    speakTitle: 'قسە بکە، دەنگ دەینووسێت',
    speakText: 'وشەکان لەگەڵ قسەکردنتدا دەردەکەون، ئەوانەی کاڵترن هێشتا لەوانەیە بگۆڕێن.',
    fileTitle: 'نامەی دەنگیش دەبێتە دەق',
    fileText:
        'نامەکە لە بەرنامەی نامەکانەوە لەگەڵ دەنگ هاوبەش بکە، یان فایلی دەنگ هەڵبژێرە.',
    useTitle: 'دەقەکە هی خۆتە',
    useText:
        'لەوانەیە هەڵەی تێدا بێت: ڕاستی بکەوە، و ئەو ناوانەی بە هەڵە دەنووسرێن لە وشەکانم زیاد بکە.',
    next: 'دواتر',
    skip: 'تێپەڕاندن',
    begin: 'دەستپێکردن',
    showIntro: 'بینینەوەی ناساندن',
    thisIsExample: 'ئەمە نموونەیە',
    exampleSaid: 'کۆبوونەوەکە کەوتە کاتژمێر دە، شوێنەکەی هەمان شوێنی پێشووە.',
    exampleSent: 'کوردستان خاکی باپیرانمانە و ڕۆژ بە ڕۆژ خۆشترمان دەوێت.',
  );

  static const kurmanji = Strings(
    appName: 'Deng',
    loading: 'Tê amadekirin…',
    listening: 'Guhdarî dikim…',
    finishing: 'Nivîs tê rastkirin…',
    start: 'Tomar bike',
    resume: 'Bidomîne',
    stop: 'Rawestîne',
    share: 'Parve bike',
    copy: 'Kopî bike',
    copied: 'Hat kopîkirin',
    newNote: 'Nû',
    noNotes: 'Hîn nivîs tune. Her tiştê ku tu tomar bikî li vir tê parastin.',
    delete: 'Jê bibe',
    deleted: 'Hat jêbirin',
    undo: 'Vegerîne',
    microphoneOff: 'Destûra mîkrofonê tune. Di mîhengên telefonê de veke.',
    recordingFailed: 'Tomarkirin bi ser neket. Dîsa biceribîne.',
    loadingFailed: 'Modela deng venebû.',
    retry: 'Dîsa biceribîne',
    saveImage: 'Wêneyê hilîne',
    imageSaved: 'Di galeriyê de hat hilanîn',
    saveFailed: 'Wêne nehat hilanîn. Dîsa biceribîne.',
    post: 'Post',
    square: 'Çargoşe',
    story: 'Story',
    openAudio: 'Dosyeya deng',
    readingAudio: 'Deng tê xwendin…',
    audioFailed: 'Ev dosye venebû. Dosyeyeke din a deng biceribîne.',
    noSpeech: 'Tu axaftin nehat bihîstin.',
    myWords: 'Peyvên min',
    wordsHelp:
        'Heke navek an peyvek şaş tê nivîsandin, li vir zêde bike. '
        'Cara din wê baştir bê naskirin.',
    wordsWaiting:
        'Tenê peyvên herî nû tên bikaranîn. '
        'Li peyveke kal bixe da ku dîsa bê bikaranîn.',
    wordsShort: 'Peyvên ji sê tîpan kurttir nayên bikaranîn.',
    useAgain: 'Dîsa bi kar bîne:',
    wordHint: 'Navek an peyvekê binivîse',
    add: 'Zêde bike',
    addToWords: 'Li peyvên min zêde bike',
    wordAdded: 'Li peyvên min hat zêdekirin',
    color: 'Reng',
    background: 'Paşxane',
    font: 'Font',
    size: 'Mezinahî',
    none: 'Tune',
    box: 'Çargoşe',
    lines: 'Rêz bi rêz',
    opacity: 'Tîrî',
    shadow: 'Sî',
    right: 'Rast',
    centre: 'Navend',
    left: 'Çep',
    automatic: 'Xweber',
    otherColor: 'Rengekî din',
    editText: 'Nivîsê biguherîne',
    reset: 'Wekî berê lê bike',
    done: 'Temam',
    cancel: 'Betal bike',
    moveHint: 'Nivîsê bi tiliyekê bilivîne. Bi du tiliyan mezin bike û bizivirîne.',
    speak: 'Biaxive',
    picture: 'Wêne',
    today: 'Îro',
    yesterday: 'Duh',
    beforeNoon: 'BN',
    afterNoon: 'PN',
    beforeNoonSpoken: 'berî nîvro',
    afterNoonSpoken: 'piştî nîvro',
    voiceLength: 'Dirêjiya dengê {n}',
    search: 'Bigere',
    nothingFound: 'Tiştek nehat dîtin.',
    back: 'Vegere',
    photoFailed: 'Ev wêne venebû. Wêneyekî din biceribîne.',
    select: 'Hilbijêre',
    selected: '{n} hatin hilbijartin',
    all: 'Hemû',
    pastWeek: 'Hefteya borî',
    olderThanMonth: 'Ji mehekê kevntir',
    deleteMany: '{n} nivîs bên jêbirin?',
    deletedMany: '{n} nivîs hatin jêbirin',
    grammar: 'Rêziman',
    fixGrammar: 'Rêzimanê rast bike',
    grammarHelp: 'Nivîs ji sepana ku tu hildibijêrî re tê şandin.',
    pasteHint: 'Nivîs hat kopîkirin jî. Heke xuya nebe, li vir pê ve bike.',
    pasteThere: 'Nivîs tê kopîkirin, li wir pê ve bike.',
    ownPicture: 'Wêneyê te',
    addPhoto: 'Wêneyê xwe zêde bike',
    changePhoto: 'Wêneyê biguherîne',
    change: 'Biguherîne',
    manyPictures: 'Nivîs dirêj e, loma bû {n} wêne',
    looks: 'Şêwaz',
    gallery: 'Galerî',
    allPictures: 'Hemû wêne',
    anyPicture: 'Bi rasthatinê',
    words: 'Nivîs',
    realPictures: 'Rastîn',
    places: 'Cih',
    nature: 'Xweza û jiyan',
    crafts: 'Çand',
    occasions: 'Bone',
    redo: 'Dîsa bike',
    align: 'Rêzkirin',
    outline: 'Kenar',
    voiceWave: 'Pêla deng',
    fromPicture: 'Ji wêneyê',
    brightness: 'Tarîtî',
    zoom: 'Nêzîkkirin',
    settings: 'Mîheng',
    appearance: 'Xuyang',
    likePhone: 'Wek telefonê',
    lightMode: 'Ronahî',
    darkMode: 'Tarî',
    dialect: 'Zarava',
    dialectHelp: 'Zaravayê ku tu pê diaxivî. Zimanê sepanê jî pê re diguhere.',
    about: 'Derbarê Deng de',
    aboutText:
        'Deng axaftina te ya kurdî dike nivîs, bi soranî û kurmancî. Paşê tu dikarî nivîsê parve bikî an jî deynî ser wêneyekî.',
    worksOffline: 'Bê înternet dixebite',
    staysHere: 'Deng û nivîsên te di telefona te de dimînin',
    version: 'Guhertoya',
    privacy: 'Nepenî',
    privacyText:
        'Deng li ser telefona te axaftinê dike nivîs. Destûra înternetê, hesab û reklam tê de tune ne, û ew te naşopîne. '
        'Tu agahiyên te ji çêkerê sepanê re nayên şandin.',
    privacyParts: [
      (
        'Mîkrofon',
        'Tenê dema ku tu tomar dikî tê bikaranîn. Axaftina te li ser telefonê dibe nivîs, û deng nayê hilanîn.',
      ),
      (
        'Nivîsên te',
        'Nivîs, pêleke biçûk a dengê her nivîsê, peyvên te û mîhengên te tenê di telefona te de tên hilanîn. '
            'Dema ku tu nivîsekê an sepanê jê bibî, ew jî jê diçin.',
      ),
      (
        'Dosye û wêne',
        'Sepan tenê yên ku tu hildibijêrî an bi Deng re parve dikî dixwîne. '
            'Dibe ku kopiyeke demkî di telefonê de bimîne, heta ku yeke din cihê wê bigire an ew were jêbirin.',
      ),
      (
        'Parvekirin',
        'Nivîs an wêne tenê dema ku tu parve bikî, kopî bikî an tomar bikî ji sepanê derdikeve. '
            'Heke tu rêzimanê bi ChatGPT, Gemini an Claude rast bikî, nivîs ji wê sepanê an malpera wê re tê dayîn, û mercên wê derbas dibin.',
      ),
      ('Pirs', 'Li ser rûpela Deng a Google Play e-nameyek ji bo têkiliyê heye.'),
    ],
    licences: 'Lîsans',
    licencesHelp: 'Nermalav û fontên ku ev sepan pê hatiye çêkirin',
    others: 'Yên din',
    chooseDialect: 'Tu bi kîjan zaravayî diaxivî?',
    speakTitle: 'Biaxive, Deng dinivîse',
    speakText: 'Peyv dema ku tu diaxivî xuya dibin, yên kêmreng hîn dikarin biguherin.',
    fileTitle: 'Peyama dengî jî dibe nivîs',
    fileText:
        'Peyamê ji sepana peyaman bi Deng re parve bike, an jî dosyeyeke deng hilbijêre.',
    useTitle: 'Nivîs ya te ye',
    useText:
        'Dibe ku şaşî tê de hebin: rast bike, û navên ku şaş tên nivîsandin li Peyvên min zêde bike.',
    next: 'Pêşve',
    skip: 'Derbas bike',
    begin: 'Dest pê bike',
    showIntro: 'Danasînê dîsa nîşan bide',
    thisIsExample: 'Ev mînakek e',
    exampleSaid: 'Ez îro çûm bazarê û min hinek fêkî û sebze kirîn.',
    exampleSent: 'Kurdistan welatê bav û kalên me ye û em her roj jê hez dikin.',
  );
}

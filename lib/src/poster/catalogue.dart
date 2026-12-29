import 'gallery.dart';
import 'scenes/agiri.dart';
import 'scenes/amed.dart';
import 'scenes/autumn.dart';
import 'scenes/bazid.dart';
import 'scenes/cizir.dart';
import 'scenes/condolence.dart';
import 'scenes/congratulations.dart';
import 'scenes/daf.dart';
import 'scenes/deq.dart';
import 'scenes/dukan.dart';
import 'scenes/efrin.dart';
import 'scenes/geliyeli.dart';
import 'scenes/harvest.dart';
import 'scenes/heskif.dart';
import 'scenes/hewraman.dart';
import 'scenes/khayat.dart';
import 'scenes/kilim.dart';
import 'scenes/love.dart';
import 'scenes/malabadi.dart';
import 'scenes/merdin.dart';
import 'scenes/narcissus.dart';
import 'scenes/newroz.dart';
import 'scenes/nightsky.dart';
import 'scenes/palangan.dart';
import 'scenes/partridge.dart';
import 'scenes/pomegranate.dart';
import 'scenes/rain.dart';
import 'scenes/ramadan.dart';
import 'scenes/rawanduz.dart';
import 'scenes/sine.dart';
import 'scenes/snow.dart';
import 'scenes/spring.dart';
import 'scenes/tea.dart';
import 'scenes/tent.dart';
import 'scenes/wan.dart';

/// The rendered pictures.
const renders = [
  Render('3d_delal', 'پردی دەلال', 'Pira Delal'),
  Render('3d_nergiz', 'گوڵی نێرگز', 'Gula nêrgiz'),
  Render('3d_malabadi', 'پردی مەلابادێ', 'Pira Malabadê'),
  Render('3d_citadel', 'قەڵای هەولێر', 'Keleha Hewlêrê'),
  Render('3d_pomegranates', 'هەنار', 'Hinar'),
  Render('3d_akre', 'ئاکرێ', 'Akrê'),
  Render('3d_zagros', 'هەڵگورد', 'Helgurd'),
  Render('3d_teaglass', 'چای کوردی', 'Çaya kurdî'),
  Render('3d_village', 'پاڵنگان', 'Palingan'),
  Render('3d_poppies', 'گوڵاڵە سوورە', 'Gulebûk'),
  Render('3d_lantern', 'فانۆس', 'Fanos'),
  Render('3d_lake', 'دەریاچەی دووکان', 'Deryaçeya Dûkan'),
  Render('3d_drum', 'دەف', 'Def'),
  Render('3d_stars', 'ڕەشماڵ', 'Konê reş'),
  Render('3d_canyon', 'ڕەواندز', 'Rewandiz'),
  Render('3d_wall', 'دیواری قوڕ', 'Dîwarê heriyê'),
  Render('3d_weave', 'بەڕە', 'Kilîm'),
];

/// The drawn pictures, besides the cities.
const drawings = [
  Drawing('kilim', 'بەڕە', 'Kilîm', Shelf.crafts, kilim),
  Drawing('tea', 'چا', 'Çay', Shelf.crafts, tea, lightSky: true),
  Drawing('daf', 'دەف و تەمبوور', 'Def û tembûr', Shelf.crafts, daf),
  Drawing('pomegranate', 'هەنار', 'Hinar', Shelf.crafts, pomegranate),
  Drawing('narcissus', 'نێرگز', 'Nêrgiz', Shelf.crafts, narcissus),
  Drawing('deq', 'خاڵکوتان', 'Deq', Shelf.crafts, deq),
  Drawing('ramadan', 'ڕەمەزان', 'Remezan', Shelf.occasions, ramadan),
  Drawing(
    'congratulations',
    'پیرۆزبایی',
    'Pîrozbahî',
    Shelf.occasions,
    congratulations,
    lightSky: true,
  ),
  Drawing('love', 'خۆشەویستی', 'Evîn', Shelf.occasions, love),
  Drawing('condolence', 'پرسە', 'Sersaxî', Shelf.occasions, condolence),
  Drawing('newroz', 'نەورۆز', 'Newroz', Shelf.nature, newroz),
  Drawing('tent', 'ڕەشماڵ', 'Konê reş', Shelf.nature, tent, lightSky: true),
  Drawing('spring', 'بەهار', 'Bihar', Shelf.nature, spring),
  Drawing('harvest', 'دروێنە', 'Pale', Shelf.nature, harvest, lightSky: true),
  Drawing('autumn', 'پاییز', 'Payîz', Shelf.nature, autumn, lightSky: true),
  Drawing('snow', 'زستان', 'Zivistan', Shelf.nature, snow, lightSky: true),
  Drawing('partridge', 'کەو', 'Kew', Shelf.nature, partridge, lightSky: true),
  Drawing('nightsky', 'شەو', 'Şev', Shelf.nature, nightsky),
  Drawing('rain', 'باران', 'Baran', Shelf.nature, rain),
  Drawing('malabadi', 'پردی مەلابادێ', 'Pira Malabadê', Shelf.places, malabadi),
  Drawing('amed', 'ئامەد', 'Amed', Shelf.places, amed),
  Drawing('heskif', 'حەسکیف', 'Heskîf', Shelf.places, heskif, lightSky: true),
  Drawing('merdin', 'مێردین', 'Mêrdîn', Shelf.places, merdin),
  Drawing('bazid', 'بازید', 'Bazîd', Shelf.places, bazid),
  Drawing('wan', 'قەڵای وان', 'Keleha Wanê', Shelf.places, wan),
  Drawing('agiri', 'چیای ئاگری', 'Çiyayê Agirî', Shelf.places, agiri, lightSky: true),
  Drawing('cizir', 'پردی جزیر', 'Pira Cizîrê', Shelf.places, cizir, lightSky: true),
  Drawing('rawanduz', 'ڕەواندز', 'Rewandiz', Shelf.places, rawanduz, lightSky: true),
  Drawing('geliyeli', 'گەلیی عەلی بەگ', 'Geliyê Elî Beg', Shelf.places, geliyeli),
  Drawing('sine', 'سنە', 'Sine', Shelf.places, sine),
  Drawing('palangan', 'پاڵنگان', 'Palingan', Shelf.places, palangan, lightSky: true),
  Drawing('dukan', 'دووکان', 'Dûkan', Shelf.places, dukan, lightSky: true),
  Drawing(
    'khayat',
    'مزگەوتی جەلیل خەیات',
    'Mizgefta Celîl Xeyat',
    Shelf.places,
    khayat,
    lightSky: true,
  ),
  Drawing('hewraman', 'هەورامان', 'Hewraman', Shelf.places, hewraman),
  Drawing('efrin', 'عەفرین', 'Efrîn', Shelf.places, efrin),
];

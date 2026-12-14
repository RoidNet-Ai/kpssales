import '../models/question.dart';

/// Topic tracker. Questions carry no topic field, so the topic is derived
/// from the question text with simple keyword rules. First match wins and
/// anything unmatched falls into "Genel".
class TopicRule {
  const TopicRule(this.name, this.keywords);
  final String name;
  final List<String> keywords;
}

const _general = 'Genel';

/// Arabic labels for every topic name. Question stems, options and
/// explanations stay Turkish on purpose (the exam is Turkish), but a topic
/// name is a label on a screen and is read in the app language.
const Map<String, String> topicNamesAr = {
  'Genel': 'عام',
  'Anayasa ve temel haklar': 'الدستور والحقوق الأساسية',
  'Dil bilgisi': 'قواعد اللغة',
  'Diziler ve sayı örüntüleri': 'المتتابعات والأنماط العددية',
  'Geometri': 'الهندسة',
  'Hız ve zaman problemleri': 'مسائل السرعة والزمن',
  'Konum ve harita': 'الموقع والخريطة',
  'Kurtuluş Savaşı ve inkılaplar': 'حرب الاستقلال والإصلاحات',
  'Nüfus ve ekonomi': 'السكان والاقتصاد',
  'Olasılık ve sayma': 'الاحتمال والعد',
  'Oran ve orantı': 'النسبة والتناسب',
  'Osmanlı Devleti': 'الدولة العثمانية',
  'Paragraf': 'الفقرة',
  'Paragraf ve anlam': 'الفقرة والمعنى',
  'Sayılar ve denklemler': 'الأعداد والمعادلات',
  'Sayısal mantık': 'المنطق العددي',
  'Sözcük ve anlam': 'الكلمة والمعنى',
  'Sıralama ve mantık': 'الترتيب والمنطق',
  'Sıralama ve yerleşim': 'الترتيب والتوزيع',
  'Yasama, yürütme, yargı': 'السلطات التشريعية والتنفيذية والقضائية',
  'Yazım ve noktalama': 'الإملاء وعلامات الترقيم',
  'Yer şekilleri ve akarsu-göl': 'التضاريس والأنهار والبحيرات',
  'Yüzde, faiz ve kâr-zarar': 'النسبة المئوية والفائدة والربح والخسارة',
  'Önermeler ve çıkarım': 'القضايا والاستدلال',
  'İdare hukuku ve uluslararası kuruluşlar':
      'القانون الإداري والمنظمات الدولية',
  'İklim': 'المناخ',
  'İslam öncesi ve Türk-İslam devletleri':
      'دول ما قبل الإسلام والدول التركية الإسلامية',
};

/// The topic name to show for [name] in [localeCode]: Arabic gets the Arabic
/// label, every other language keeps the Turkish one.
String topicLabel(String name, String localeCode) =>
    localeCode == 'ar' ? (topicNamesAr[name] ?? name) : name;

const Map<String, List<TopicRule>> topicRules = {
  'matematik': _math,
  'ales_sayisal': _math,
  'tarih': [
    TopicRule('İslam öncesi ve Türk-İslam devletleri', [
      'hun',
      'göktürk',
      'uygur',
      'karahan',
      'gazne',
      'selçuk',
      'malazgirt',
      'kutadgu',
      'orhun',
      'talas',
      'dandanakan',
      'türkiye selçuklu',
      'kök türk',
      'kağan',
      'kurultay',
      'töre',
      'kurgan',
      'balbal',
      'avar',
      'bulgar',
      'hazar',
      'macar',
      'peçenek',
      'kıpçak',
      'oğuz',
      'kırgız',
      'karluk',
      'attila',
      'mete',
      'danişment',
      'saltuk',
      'mengücek',
      'artuk',
      'çaka',
      'miryokefalon',
      'yassıçemen',
      'kösedağ',
      'ikta',
      'ahi ',
      'atabey',
      'subaşı',
      'kavimler',
      'bozkır',
      'darüşşifa',
      'mevlânâ',
      'sabir',
      'türgiş',
      'iskit',
      'kültür merkezi',
      'göç',
      'yabgu',
      'hatun',
      'tonyukuk',
      'kültigin',
      'balamir',
      'uldız',
      'kut ',
    ]),
    TopicRule('Kurtuluş Savaşı ve inkılaplar', [
      'atatürk',
      'kurtuluş',
      'sakarya',
      'lozan',
      'mudanya',
      'erzurum',
      'sivas kongre',
      'inkılap',
      'cumhuriyet',
      'tbmm',
      'amasya',
      'harf',
      'soyadı',
      'halifeliğ',
      'saltanat',
      'misak',
      'ilke',
      'devrim',
    ]),
    TopicRule('Osmanlı Devleti', [
      'osmanlı',
      'fatih',
      'yavuz',
      'kanuni',
      'lale devri',
      'tanzimat',
      'islahat',
      'padişah',
      'çaldıran',
      'mohaç',
      'istanbul\'un fethi',
      'sened-i',
      'kanun-i esasi',
      'meşrutiyet',
      'karlofça',
      'küçük kaynarca',
    ]),
  ],
  'cografya': [
    TopicRule('İklim', [
      'iklim',
      'yağış',
      'sıcaklık',
      'rüzgâr',
      'rüzgar',
      'mevsim',
      'nem',
      'basınç',
      'bitki örtüsü',
    ]),
    TopicRule('Konum ve harita', [
      'enlem',
      'boylam',
      'yerel saat',
      'konum',
      'koordinat',
      'paralel',
      'meridyen',
      'harita',
      'ölçek',
      'başlangıç meridyeni',
    ]),
    TopicRule('Yer şekilleri ve akarsu-göl', [
      'dağ',
      'ova',
      'plato',
      'göl',
      'akarsu',
      'nehir',
      'deprem',
      'fay',
      'volkan',
      'çöküntü',
      'delta',
      'kıyı',
      'yarımada',
      'boğaz',
      'jeolojik',
      'masif',
      'orojenez',
      'epirojenez',
      'horst',
      'graben',
      'paleozoik',
      'mezozoik',
      'senozoik',
      'kuaterner',
      'levha',
      'kıvrım',
      'vadi',
      'karst',
      'dolin',
      'uvala',
      'polye',
      'traverten',
      'peribacası',
      'menderes',
      'kırgıbayır',
      'buzul',
      'sirk',
      'dev kazanı',
      'dış kuvvet',
      'birikinti',
      'alüvyon',
      'mağara',
      'taban seviyesi',
      'talveg',
    ]),
    TopicRule('Nüfus ve ekonomi', [
      'nüfus',
      'göç',
      'tarım',
      'maden',
      'sanayi',
      'ulaşım',
      'turizm',
      'enerji',
      'hayvancılık',
      'yerleşme',
      'ürün',
    ]),
  ],
  'vatandaslik': [
    TopicRule('Anayasa ve temel haklar', [
      'anayasa',
      'temel hak',
      'hürriyet',
      'özgürlük',
      'madde',
      'm.',
    ]),
    TopicRule('Yasama, yürütme, yargı', [
      'tbmm',
      'cumhurbaşkan',
      'yargıtay',
      'danıştay',
      'mahkeme',
      'yasama',
      'yürütme',
      'yargı',
      'bakan',
      'seçim',
      'milletvekili',
      'hsk',
      'hâkim',
    ]),
    TopicRule('İdare hukuku ve uluslararası kuruluşlar', [
      'idare',
      'belediye',
      'vali',
      'kaymakam',
      'bm',
      'birleşmiş',
      'nato',
      'avrupa',
      'kamu',
      'memur',
      'il özel',
    ]),
  ],
  'turkce': [
    TopicRule('Yazım ve noktalama', [
      'yazım',
      'noktalama',
      'imla',
      'büyük harf',
      'virgül',
      'ayrı yazılır',
      'bitişik',
    ]),
    TopicRule('Sözcük ve anlam', [
      'anlam',
      'eş anlam',
      'zıt',
      'deyim',
      'atasözü',
      'sözcük',
      'kelime',
      'mecaz',
      'ses olayı',
    ]),
    TopicRule('Dil bilgisi', [
      'fiil',
      'isim',
      'sıfat',
      'zarf',
      'ek',
      'cümle',
      'ögesi',
      'zamir',
      'edat',
      'bağlaç',
      'kip',
      'çatı',
    ]),
    TopicRule('Paragraf', ['paragraf', 'parçaya', 'parçanın', 'metin']),
  ],
  'ales_sozel': [
    TopicRule('Sayısal mantık', [
      'sayı dizisi',
      'gün sonra',
      '%',
      'tl',
      'kaçı',
      'yaş',
      'kaç',
    ]),
    TopicRule('Sıralama ve yerleşim', [
      'sırada',
      'yan yana',
      'daha sağda',
      'daha solda',
      'büyük',
      'küçük',
      'hızlı',
      'yavaş',
      'uzun',
      'kısa',
      'sıralama',
      'kardeş',
    ]),
    TopicRule('Paragraf ve anlam', [
      'paragraf',
      'parçaya',
      'parçanın',
      'metin',
      'atasözü',
      'deyim',
      'anlamı',
      'cümlelerin',
      'ilişkisi',
      'oysa',
      'sürecini',
      'insanlar',
    ]),
    TopicRule('Önermeler ve çıkarım', [
      'kesinlikle',
      'önerme',
      'buna göre',
      'her ',
      'hiçbir',
      'bazı',
      'yalnızca',
    ]),
  ],
};

const List<TopicRule> _math = [
  TopicRule('Geometri', [
    'üçgen',
    'cm',
    'dikdörtgen',
    'çember',
    'daire',
    'kare',
    'alan',
    'çevre',
    'açı',
    'hacim',
    'prizma',
  ]),
  TopicRule('Hız ve zaman problemleri', [
    'km',
    'hız',
    'saatte',
    'durgun su',
    'tren',
    'yol',
    'havuz',
    'musluk',
  ]),
  TopicRule('Yüzde, faiz ve kâr-zarar', [
    'yüzde',
    '%',
    'anapara',
    'faiz',
    'etiket',
    'indirim',
    'ürün',
    'zam',
    'kâr',
    'zarar',
    'tl',
  ]),
  TopicRule('Oran ve orantı', ['oran', 'orantı', 'a/b', 'x/']),
  TopicRule('Diziler ve sayı örüntüleri', [
    'ilk terim',
    'ardışık',
    'dizi',
    'ortak fark',
    'ortak çarpan',
    'toplamı',
  ]),
  TopicRule('Olasılık ve sayma', [
    'torba',
    'olasılık',
    'zar',
    'madeni',
    'kaç farklı',
    'sıralama sayısı',
  ]),
  TopicRule('Sıralama ve mantık', ['uzundur', 'kısadır', 'büyüktür', 'önce']),
  TopicRule('Sayılar ve denklemler', [
    'sayı',
    'x +',
    'x -',
    'x =',
    'denklem',
    'kesir',
    'bölü',
    'ebob',
    'ekok',
    'asal',
  ]),
];

String topicOf(Question q) {
  final text = q.question.toLowerCase();
  for (final r in topicRules[q.categoryId] ?? const <TopicRule>[]) {
    for (final k in r.keywords) {
      if (text.contains(k)) return r.name;
    }
  }
  return _general;
}

class TopicStat {
  TopicStat(this.categoryId, this.topic);
  final String categoryId;
  final String topic;
  int total = 0;
  int attempts = 0;
  int correct = 0;
  int answered = 0;

  double get accuracy => attempts == 0 ? 0 : correct / attempts;
}

/// Groups questions by (category, topic) and folds in the progress maps.
List<TopicStat> computeTopicStats(
  List<Question> all,
  Map<String, int> attempts,
  Map<String, int> correct,
) {
  final map = <String, TopicStat>{};
  for (final q in all) {
    final t = topicOf(q);
    final s = map.putIfAbsent(
      '${q.categoryId}|$t',
      () => TopicStat(q.categoryId, t),
    );
    s.total++;
    final a = attempts[q.id] ?? 0;
    if (a > 0) s.answered++;
    s.attempts += a;
    s.correct += correct[q.id] ?? 0;
  }
  return map.values.toList();
}

import 'package:material_ui/material_ui.dart';

/// String table. The app is Turkish only; all user-facing text goes
/// through here so another language can be added as one more map.
class Strings {
  Strings(this.code);
  final String code;

  static Strings of(BuildContext context) =>
      Strings(Localizations.localeOf(context).languageCode);

  String t(String key, [Map<String, String> args = const {}]) {
    var value = (_table[code] ?? _table['tr']!)[key] ?? _table['tr']![key] ?? key;
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return value;
  }

  /// Keys of the Turkish table, for the full-table test.
  static Set<String> get trKeys => _table['tr']!.keys.toSet();

  static const Map<String, Map<String, String>> _table = {
    'tr': {
      'appName': 'KPSS ALES Deneme',
      'tabHome': 'Ana sayfa',
      'tabPractice': 'Konular',
      'tabExam': 'Deneme',
      'tabReview': 'Tekrar',
      'tabSettings': 'Ayarlar',
      'pressBackAgain': 'Çıkmak için tekrar geri tuşuna bas',

      // Onboarding
      'welcomeTitle': 'KPSS ve ALES için düzenli çalışma',
      'welcomeSub':
          'Konu konu soru bankası, süreli denemeler, hata defteri ve aralıklı tekrar. Her sorunun açıklaması var.',
      'welcomeB1': 'Özgün sorular, her biri açıklamalı ve kaynaklı',
      'welcomeB2': 'Süreli denemeler ve net hesabı',
      'welcomeB3': 'Hata defteri ve aralıklı tekrar ile eksik konuları kapat',
      'onboardingTitle': 'Hangi sınava hazırlanıyorsun?',
      'onboardingSubtitle':
          'Çalışma planını buna göre sıralarız. İstediğin zaman tüm konulara girebilirsin.',
      'onboardingDone': 'Planımı oluştur',
      'exam_lisans': 'KPSS Lisans',
      'exam_lisansDesc': 'Genel yetenek ve genel kültür',
      'exam_onlisans': 'KPSS Önlisans',
      'exam_onlisansDesc': 'Genel yetenek ve genel kültür',
      'exam_ortaogretim': 'KPSS Ortaöğretim',
      'exam_ortaogretimDesc': 'Genel yetenek ve genel kültür',
      'exam_ales': 'ALES',
      'exam_alesDesc': 'Sayısal ve sözel yetenek',
      'dateTitle': 'Sınava ne kadar var?',
      'dateSub': 'Çalışma temposunu buna göre ayarlarız.',
      'date_soon': '2 hafta içinde',
      'date_month': 'Bir ay içinde',
      'date_later': '1 ila 3 ay',
      'date_none': 'Henüz tarih yok',
      'goalTitle': 'Günlük hedefini seç',
      'goalSub': 'Her gün küçük bir çalışma, son haftaya yığılmaktan iyidir.',
      'goalPlan': 'Günde {n} soru ile {total} sorunun tamamını yaklaşık {days} günde bitirirsin.',
      'back': 'Geri',
      'continue': 'Devam',

      // Home
      'homeGreeting': 'Bugün hangi konuyu çalışıyorsun?',
      'homeReadiness': 'Banka ilerlemesi',
      'homeBankSplit': 'El yazımı {hand} soru, şablonla üretilen {gen} sayısal soru',
      'homeOfBank': '{total} sorudan {done} tanesi çözüldü',
      'homeContinue': 'Devam et',
      'homeDailyProgress': 'Bugün {done} / {goal}',
      'homeStreak': '{n} günlük seri',
      'homeCategories': 'Konulara göre çalış',
      'homeQuickExam': 'Deneme sınavı',
      'homeQuickMissed': 'Bugünün tekrarı',
      'homeDue': '{n} soru tekrar zamanı geldi',
      'homeDueNone': 'Bugün tekrar edilecek soru yok',
      'comingSoon': 'Yakında',
      'questionsCount': '{n} soru',
      'doneSuffix': '{n} çözüldü',
      'notesTitle': 'Konu özeti',
      'notesOpen': 'Konu özetini aç',

      // Practice
      'practiceTitle': 'Konular',
      'smartModes': 'Hızlı çalışma',
      'smartRandom': 'Karışık 20 soru',
      'smartRandomSub': 'Tüm konulardan karışık sorular',
      'smartHard': 'Zorlandığım sorular',
      'smartHardSub': 'En çok yanlış yaptığın sorular',
      'smartSaved': 'Kaydettiklerim',
      'smartSavedSub': 'Yer imi koyduğun sorular',
      'smartDiagnostic': 'Seviye belirleme',
      'smartDiagnosticSub': '30 karışık soru, süreli, sonuç en sonda',
      'smartEmpty': 'Burada henüz bir şey yok. Önce biraz soru çöz.',
      'practiceStart': 'Çalışmaya başla',
      'practiceAll': 'Tüm sorular',
      'practiceUnseen': 'Çözmediklerim',
      'practiceMissed': 'Yanlışlarım',
      'practiceProgress': '{total} soru  ·  {done} çözüldü  ·  {missed} yanlış',
      'suffixNew': 'yeni',
      'suffixMissed': 'yanlışlar',
      'examSuffix': 'denemesi',

      // Quiz
      'questionOf': 'Soru {current} / {total}',
      'checkAnswer': 'Kontrol et',
      'nextQuestion': 'Sonraki',
      'finishQuiz': 'Bitir',
      'correctAnswer': 'Doğru',
      'wrongAnswer': 'Yanlış',
      'explanation': 'Açıklama',
      'sourceLabel': 'Kaynak',
      'quitQuiz': 'Oturum bitsin mi?',
      'quitQuizBody': 'Bu oturumdaki ilerlemen kaybolur.',
      'keepGoing': 'Devam et',
      'endSession': 'Oturumu bitir',

      // Exam
      'examTitle': 'Deneme sınavı',
      'examSubtitle':
          'Süreli, sonuçlar en sonda. Sorular özgündür; gerçek sınavın soru sayısı ve süresiyle birebir aynı değildir. Net = doğru − yanlış / 4.',
      'examQuestions': '{n} soru',
      'examMinutes': '~{n} dk',
      'examAllMixed': 'Tüm konular karışık',
      'examGY': 'Genel Yetenek (Türkçe + Matematik)',
      'examGK': 'Genel Kültür (Tarih + Coğrafya + Vatandaşlık)',
      'examALES': 'ALES (Sayısal + Sözel)',

      // Results
      'resultsGoalMet': 'Hedefin üzerindesin',
      'resultsGoalMissed': 'Biraz daha çalış',
      'resultsScore': '{correct} / {total} doğru',
      'resultsPct': '%{pct}',
      'resultsNet': 'Net: {net}',
      'resultsBreakdown': 'Doğru {c}  ·  Yanlış {w}  ·  Boş {b}',
      'resultsTime': 'Kullanılan süre: {time}',
      'resultsReview': 'Yanlışlarını incele',
      'resultsRetryMissed': 'Yanlışları tekrar çöz',
      'resultsBackHome': 'Ana sayfaya dön',

      // Review (error notebook and spaced repetition)
      'reviewDue': 'Bugün tekrar',
      'reviewMissed': 'Hata defteri',
      'reviewBookmarks': 'Kaydedilenler',
      'reviewEmptyDue': 'Bugün tekrar zamanı gelen soru yok. Soru çözdükçe tekrar takvimin oluşur.',
      'reviewEmptyMissed': 'Hata defterin boş. Güzel.',
      'reviewEmptyBookmarks': 'Henüz yer imi yok. Sorunun üstündeki yer imi simgesine dokun.',
      'reviewDueNote': 'Doğru bildikçe tekrar aralığı uzar: 1, 3, 7, 14, 30 gün. Yanlışta başa döner.',
      'reviewCleared': 'Üst üste iki doğru cevaptan sonra hata defterinden çıkar',

      // Search
      'searchHint': 'Soru, konu veya kavram ara...',
      'searchEmpty': 'Sonuç yok. Başka bir kelime dene.',

      // Stats
      'statsTitle': 'İstatistikler',
      'statsAnswered': 'Çözülen',
      'statsAccuracy': 'Doğruluk',
      'topicsTitle': 'Konu takibi',
      'topicsHint': 'Zayıf konular üstte. Bir konuya dokunarak 20 soruluk çalışma başlat.',
      'topicsCovered': '{a}/{t} soru çözüldü',
      'topicsLink': 'Konu takibi',
      'statsByCategory': 'Konulara göre doğruluk',
      'statsExams': 'Deneme geçmişi',
      'statsNoExams': 'Henüz deneme çözülmedi.',
      'statsPassed': 'Hedef üstü',
      'statsFailed': 'Hedef altı',
      'statsBestCategory': 'En güçlü konu',
      'statsWorstCategory': 'Çalışılacak konu',

      // Settings
      'settingsTitle': 'Ayarlar',
      'settingsTheme': 'Tema',
      'themeSystem': 'Sistem',
      'themeLight': 'Açık',
      'themeDark': 'Koyu',
      'settingsDailyGoal': 'Günlük hedef',
      'settingsDailyGoalSub': 'Günde {n} soru',
      'settingsReset': 'Tüm ilerlemeyi sıfırla',
      'settingsResetConfirm': 'Tüm cevapların, serin ve deneme sonuçların silinir. Emin misin?',
      'settingsResetYes': 'Hepsini sıfırla',
      'cancel': 'Vazgeç',
      'settingsShare': 'Uygulamayı paylaş',
      'settingsRate': 'Uygulamayı puanla',
      'reminderTitle': 'Günlük hatırlatma',
      'reminderSub': 'Her gün {t} saatinde çalışma hatırlatması',
      'reminderOff': 'Kapalı',
      'reminderDenied': 'Bildirim izni verilmedi. Telefon ayarlarından izin verebilirsin.',
      'reminderNotifTitle': 'Çalışma zamanı',
      'reminderNotifBody': 'Bugünkü sorularını ve tekrar listeni çözmeye ne dersin?',
      'reminderChannel': 'Günlük hatırlatma',
      'settingsTerms': 'Kullanım koşulları',
      'updateTitle': 'Yeni sürüm var',
      'updateMsg': 'Yeni bir sürüm ({v}) yayınlandı. Güncellemek için mağazayı aç.',
      'updateLatest': 'Uygulamanın son sürümünü kullanıyorsun.',
      'updateLater': 'Sonra',
      'updateNow': 'Güncelle',
      'settingsAbout': 'Hakkında ve uyarı',
      'settingsPrivacy': 'Gizlilik',
      'settingsPrivacyBody':
          'Sorular, cevaplar ve ilerleme telefonunda saklanır, sunucuya yüklenmez. Hesap gerekmez. Uygulama Google AdMob ile reklam gösterebilir; AdMob cihaz tanımlayıcıları kullanabilir ve izin verirsen kişiselleştirilmiş reklam gösterebilir. İlgili bölgelerde reklam tercihlerini sorulduğunda değiştirebilirsin. Satın almalar mağaza ve RevenueCat üzerinden yapılır; ödeme bilgilerini görmeyiz.',
      'developedBy': 'RoidNet tarafından geliştirildi',
      'customAppPitch': 'İşletmeniz için özel mobil uygulama isteyin',
      'contactWhatsapp': 'WhatsApp',
      'website': 'Web sitesi',
      'version': 'Sürüm {v}',

      // Disclaimer
      'disclaimerTitle': 'Hakkında ve uyarı',
      'disclaimerBody':
          'Bu uygulamadaki sorular RoidNet tarafından özgün olarak hazırlanmıştır. ÖSYM sorularından alınmamıştır ve resmî sınav soruları değildir. '
          'Gerçek sınavda hangi soruların çıkacağını kimse bilemez.\n\n'
          'Uygulama bir başarı veya puan garantisi vermez. Hukuki ve resmî bilgiler zamanla değişebilir; '
          'kesin bilgi için her zaman ÖSYM, mevzuat ve resmî kaynakları kontrol et.\n\n'
          'Her sorunun açıklaması ve kaynağı gösterilir; kendin doğrulayabilirsin.\n\n'
          'Bu uygulama bağımsızdır; ÖSYM, Cumhurbaşkanlığı İdari İşler Başkanlığı veya herhangi bir kamu kurumu ile bağlantısı ya da onayı yoktur.',
      'disclaimerAccept': 'Anladım',

      // Misc
      'ok': 'Tamam',
      'close': 'Kapat',
      'retry': 'Tekrar dene',
      'emptyCategoryBody': 'Bu konunun soruları hazırlanıyor, bir güncellemeyle gelecek.',

      // Billing
      'paywallTitle': 'Sınav hazırlığın için her şeyin kilidini aç',
      'paywallLimitTitle': 'Bugünkü ücretsiz denemeni kullandın',
      'paywallResultTitle': 'Sıradaki denemeye hazır mısın?',
      'paywallSub': 'Ücretsiz sürümde temel çalışma ve günde bir deneme var. Pro sınırları kaldırır.',
      'paywallB1': 'Sınırsız deneme sınavı',
      'paywallB2': 'Hatalarından oluşan eksik konu çalışması',
      'paywallB3': 'Geliştirmeye destek olur',
      'paywallB4': 'Her şey çevrimdışı çalışır',
      'plansUnavailable': 'Planlar yüklenemedi. Bağlantını kontrol edip tekrar dene.',
      'perWeek': 'Haftada {price}',
      'perMonth': 'Ayda {price}',
      'plan_pro_weekly': 'Haftalık',
      'plan_pro_monthly': 'Aylık',
      'plan_pro_yearly': 'Yıllık',
      'plan_pro_lifetime': 'Ömür boyu',
      'planLifetimeNote': 'Tek ödeme, sonsuza kadar senin',
      'planRenewNote': 'Otomatik yenilenir, istediğin zaman iptal et',
      'planRecommended': 'Önerilen',
      'ctaTrial': 'Ücretsiz denemeyi başlat',
      'ctaContinue': 'Devam',
      'purchaseFailed': 'Satın alma tamamlanmadı. Hesabından ücret alınmadı.',
      'restorePurchases': 'Satın alımları geri yükle',
      'restoreOk': 'Satın alımlar geri yüklendi',
      'restoreNone': 'Geri yüklenecek satın alım bulunamadı',
      'legalSub':
          'Haftalık, aylık ve yıllık planlar, sen iptal edene kadar gösterilen fiyatla otomatik yenilenir. Ücretsiz deneme içeriyorsa, deneme bitmeden iptal etmezsen deneme sonunda ücret alınır. Deneme süresi ve ücret tarihi onaydan önce mağazada gösterilir. İstediğin zaman mağaza hesap ayarlarından yönetebilir veya iptal edebilirsin.',
      'legalOneOff': 'Ömür boyu plan tek seferlik ödemedir, mağaza hesabından alınır ve yenilenmez.',
      'welcomeOffer': 'Tek seferlik karşılama teklifi',
      'proUpgrade': "Pro'ya geç",
      'proActive': 'Pro etkin',
    },
  };
}

extension Tr on BuildContext {
  /// Category titles come straight from the manifest.
  String cat(String id, String fallback) => fallback;

  String tr(String key, [Map<String, String> args = const {}]) =>
      Strings.of(this).t(key, args);
}

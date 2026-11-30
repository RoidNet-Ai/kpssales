# Fact verification ledger (KPSS ALES Deneme ve Soru)

Only items listed as verified below were checked against a source that was opened. Everything else is unverified and must not be described as verified.

## Verified against opened official sources
- T.C. Anayasası full text (TBMM Basımevi, Ağustos 2020 edition PDF, https://cdn.tbmm.gov.tr/TbmmWeb/Yayinlar/Dosya/0e96a18f-24e8-41dd-ae87-18e19e3f4eb9.pdf): every "Anayasa m. N" question in the vatandaşlık bank was compared with the article text (m. 1-10, 13, 17, 20, 21, 25, 33, 35, 42, 48, 56, 60, 66, 67, 73-77, 83, 87-89, 94, 101, 104, 106, 117-119, 146-148, 150, 154, 155, 159, 160, 175).
- Türk Medeni Kanunu (TBMM publication of Law 4721, https://www5.tbmm.gov.tr/tutanaklar/KANUNLAR_KARARLAR/kanuntbmmc086/kanuntbmmc086/kanuntbmmc08604721.pdf): m. 11, 28, 124. Note: this is the enactment-era text, not a current consolidated version.
- MEB Atatürk chronology (https://meb.gov.tr/ataturk/Hayati/Kronoloji): Samsun, Havza, Amasya, Erzurum, Sivas, TBMM 23 Nisan 1920, Misak-ı Millî, Büyük Taarruz, Mudanya, saltanat, Lozan, Cumhuriyet, halifelik, şapka, Medeni Kanun, harf, kadın hakları 1934, soyadı, TDK, Montrö, Atatürk's death.
- T.C. Dışişleri Bakanlığı: BM (https://www.mfa.gov.tr/birlesmis-milletler-teskilati-ve-turkiye.tr.mfa), AİHS bireysel başvuru 1987 (https://www.mfa.gov.tr/insan-haklari-ve-avrupa-konseyi.tr.mfa), NATO 1952 (https://www.mfa.gov.tr/nato.tr.mfa).
- TBMM speech page for Hatay 1939 and Kıbrıs 20 Temmuz 1974 (https://www.tbmm.gov.tr/milletvekili/UyeGenelKurulKonusmalariDetay?eid=126358).
- TDV İslâm Ansiklopedisi: Mohaç 1526, Küçük Kaynarca 1774, Ankara 1402, Preveze 1538, Karlofça 1699, Çaldıran 1514, Dandanakan 1040, Miryokefalon 1176, Kösedağ 1243, Yaya ve Müsellem under Orhan Bey. Edirne's conquest date is disputed there (1361-1369).
- TDK Yazım Kuralları pages (de/da, ki, mi, bitişik ve ayrı birleşik kelimeler) and the TDK sözlük (herkes, şoför, her şey, hiçbir).

- Coğrafya, opened official pages: Van Gölü as largest lake and 3712 km2 (MEB OGM Coğrafya 10 ders kitabı page, https://ogmmateryal.eba.gov.tr/panel/upload/etkilesimli/kitap/cografya/10/unite1/files/basic-html/page76.html); Beyşehir as largest freshwater lake (Kültür Portalı, https://www.kulturportali.gov.tr/turkiye/konya/gezilecekyer/beysehir-golu); Ağrı Dağı 5137 m highest mountain (Kültür Portalı, https://www.kulturportali.gov.tr/turkiye/agri/gezilecekyer/agri-dagi); Gökçeada largest island, about 290 km2 (Gökçeada Kaymakamlığı, https://www.gokceada.gov.tr/turkiyenin-en-buyuk-adasi); Türkiye area 780,043 km2 (Harita Genel Müdürlüğü, https://www.harita.gov.tr/il-ve-ilce-yuzolcumleri).

## Corrections made in this pass
- TMK m. 124: marriage age is 17 (16 only by court permission). The bank said 18. Fixed.
- Başkomutanlık: Anayasa m. 117, not m. 104. Fixed.
- İptal davası (m. 150): Cumhurbaşkanı, the two largest party groups in TBMM, and one fifth of members. Fixed.
- CBK limits (m. 104) and Sayıştay scope (m. 160) wording corrected to match the text.

- Coğrafya removed because no opened source backed it: "yüzölçümü en büyük bölge", "yüzölçümü en küçük bölge" (the stored answer, Marmara, looked wrong: Güneydoğu Anadolu is usually given as the smallest), and "depremlerin en yoğun yaşandığı fay hattı". One question reworded (Kızılırmak: now "tamamı Türkiye sınırları içinde akan en uzun akarsu"; kıta question).

## Not verified
- Türkçe items "yalnız", "bir şey" (sözlük lookup failed).
- The remaining coğrafya items (about 90: climate, vegetation, agriculture, mining, regions, provinces, maps, coordinates) are written from general knowledge and not source-checked.
- Most other tarih items (early Turkish states, many Osmanlı items, many Atatürk-era items not in the chronology), coğrafya items, ALES Sözel reasoning items, general Türkçe grammar items. They are written from general knowledge.
- Maths and ALES Sayısal answers are computed by code and recomputed by gen/verify.py. That checks arithmetic, not the wording of the question.

## Pass 2 (tarih, Türkçe, ALES Sözel)
Opened and confirmed: Talas 751 (islamansiklopedisi.org.tr/talas-savasi), Sened-i İttifak 7 Ekim 1808 (islamansiklopedisi.org.tr/sened-i-ittifak), Süleyman Şah I, İznik 1075, Anadolu Selçuklu başşehri (islamansiklopedisi.org.tr/suleyman-sah-i), Thomsen 1893 Orhon çözümü (turkdunyasiansiklopedisi.gov.tr/detay/8439/Vilhelm-Thomsen), kapitülasyon Fransa 1535/1536 (ataturkansiklopedisi.gov.tr/detay/520/Kapitülasyonlar), TDK sözlük (şoför, herkes, yalnız; sozluk.gov.tr).
Changed: kapitülasyon sorusu "1535" kesin tarihi kaldırıldı (kaynaklar 1535/1536 veriyor); "ilk yazı sistemi" sorusu "bilinen en eski Türk yazı sistemi" olarak yumuşatıldı.
ALES Sözel: mantık/sıralama/dizi maddeleri yerelde çözüm denetiminden geçti (oturma düzeni üreteci permütasyonla doğrulanır); metin maddeleri yazar kurgusu.
Hâlâ resmi kaynakla açılmamış: tarih maddelerinin çoğu (Lale Devri sayfası ve Müteferrika sayfası tarih satırı okunamadı), coğrafya'nın ~90 maddesi, Türkçe dil bilgisi maddeleri (kural bilgisi TDK sayfalarıyla uyumlu, tek tek açılmadı).

## Pass 3
Confirmed (opened): Küçük Kaynarca 26 Temmuz 1774, Lale Devri 1718-1730, ilk Türk matbaası 1727, Yeniçeri Ocağı'nın kaldırılması 17 Haziran 1826, Tevhid-i Tedrisat/1924 (all islamansiklopedisi.org.tr); I. Kosova 1389 (islamansiklopedisi.org.tr/kosova-savaslari); 93 Harbi (islamansiklopedisi.org.tr/93-harbi); Türkiye 36°-42° K ve yerel saat farkı 76 dk (orgm.meb.gov.tr/ekpssmebozel/content/magazines/pdf/cografya1.pdf); fındıkta Türkiye birinci (turktarim.gov.tr/Haber/98); Atatürk Barajı Fırat üzerinde (suski.gov.tr/sayfa/ataturk-baraji).
Removed: "en az yağış alan bölge" ve "en çok yağış alan bölge" soruları (kaynakla doğrulanamadı).
Opened but not matched in text: Edirne'nin fethi (kaynak 1361 civarı, tartışmalı; soru bu belirsizliğe dayanıyorsa gözden geçirilmeli), TÜİK il nüfus sıralaması (2025 bülteni açıldı, il sırası satırı okunamadı).
Hâlâ tek tek açılmamış: kalan coğrafya ve tarih maddeleri, Türkçe dil bilgisi maddeleri (TDK kural sayfalarıyla uyumlu).

## Release gate: not source-checked
Removed: "en kalabalık ikinci il" (TÜİK sıralama satırı okunamadı). Softened: Edirne açıklaması (kesin yıl tartışmalı). Hâlâ kaynakla tek tek açılmamış ve yayın öncesi kapıda duran gruplar: kalan tarih maddeleri, kalan coğrafya maddeleri, Türkçe dil bilgisi maddeleri, ALES Sözel metin maddeleri. Yayın bu liste kapanana kadar açılmaz.

## Pass 4 (kaynak taraması: tarih, coğrafya, Türkçe, ALES Sözel)
Yöntem: her madde grubu için resmi alan adlarında (TDV İslâm Ansiklopedisi, MEB, TBMM, Atatürk Ansiklopedisi, Türk Dünyası Ansiklopedisi, TDK, Dışişleri, TÜBİTAK, Kültür Portalı, valilik/kaymakamlık siteleri) arama yapıldı, sayfa açıldı ve maddenin anahtar ifadeleri sayfa metninde tarandı. Kullanılan sayfa ve bulunan cümle parçası docs/evidence_pass4.json içindedir. Her sorunun `source` alanına sayfanın adresi eklendi (uygulamada "Kaynak" olarak görünür). Bu tarama sayfada anahtar ifadelerin bulunduğunu gösterir; ifadeler aynı sayfada birlikte geçtiği için tam cümle düzeyinde eşleşme değildir.

Atatürk dönemi maddeleri (MEB Kronoloji, https://meb.gov.tr/ataturk/Hayati/Kronoloji) anahtar tarih/olay ifadeleriyle tarandı. Açılan ek kaynaklar: Mete (turkdunyasiansiklopedisi.gov.tr), Kanun-ı Esasî (tbmm.gov.tr/anayasa/yetmis-alti-kanuni-esasi), 1921 Teşkilat-ı Esasiye (tbmm.gov.tr/anayasa/yirmi-bir-teskilati-esasiye-kanunu), Cumhurbaşkanlığı sayfası (tccb.gov.tr: ilk hükümet 30 Ekim 1923, İsmet İnönü), Ankara başkent 13 Ekim 1923 (meb.gov.tr), Tekâlif-i Millîye 7-8 Ağustos 1921 (nutuk.gov.tr), Avrupa Konseyi üyeliği 8 Ağustos 1949 (trdizin kaydı), Demokrat Parti 7 Ocak 1946 (ataturkansiklopedisi.gov.tr), bor rezervinin %72'si (sbb.gov.tr), Konya il yüzölçümü 41.001 km2 en büyük il (konyadayatirim.gov.tr), Avlaka Burnu en batı uç (islamansiklopedisi.org.tr/turkiye), TDK sözlük: yüreği ağzına gelmek, göz boyamak, taşıma su ile değirmen dönmez, sakla samanı gelir zamanı, ayağını yorganına göre uzat; EBA/MEB atasözü ve deyim sözlükleri: damlaya damlaya göl olur, kulak vermek, ağlamayan çocuğa meme vermezler.

Değiştirilen: th-020 (soru "ilk kez sınırlandı" iddiasından çıkarıldı, kaynağın desteklediği "padişah ile ayanlar arasında imzalanan belge" biçimine çevrildi), th-117 ("ilk Başbakan" yerine "30 Ekim 1923'te ilk hükümeti kuran kişi"), th-121 (fetih yılı iddiası yok, "başkent yapılması"), cg-054 (Aksaray Valiliği'nin %40 verisine bağlandı), sz-012 (belirsiz küme ifadesi netleştirildi).
Çıkarılan (kaynak bulunamadı): th-051 (Kanuni sorusu, kaynak sayfası okunamadı), cg-006 (en büyük ova Konya Ovası), cg-051 (en kalabalık il, TÜİK tablosu okunamadı), cg-032 (izohiyet), cg-035, cg-048, cg-076, cg-077 (en büyük okyanus ve kıta, resmi sayfa bulunamadı).
Bulunamadı ama tutuldu: tr-076 "Komşu komşunun külüne muhtaçtır" TDK sözlüğünde yok, yalnızca Diyanet sayfasında geçiyor; deyim anlamı soruda güvenle kullanılıyor ama TDK kaydı yok.

ALES Sözel: tüm oturma düzeni maddeleri (4-5 kişi) yerelde izin verilen tüm sıralamalar denenerek çözüldü: her biri tek çözüme sahip, doğru seçenek ve açıklamadaki dizilim eşleşiyor. Paragraf ve mantık maddeleri özgün yazı; harici bir gerçek iddiası yok. ÖSYM'nin güncel kılavuz metni sayfası okunamadı (sayfa JavaScript ile yükleniyor), bu yüzden ALES Sözel için resmi bölüm dağılımı doğrulanmadı.

Hâlâ kaynakla açılmamış: Türkçe'de anlam/paragraf/cümle maddeleri (özgün yazı, harici iddia yok), tr-029/041/082-086/013/032 gibi sözcük türü maddeleri (sınıf kitabı sayfası eşleşmesi zayıf), coğrafya'dan yalnızca MEB ders kitabı düzeyinde taranmış maddeler.

## Pass 5 (kendi kendine denetim, 27 Kasım gecesi)
Otomatik denetim (1526 soru): yinelenen kimlik 0, yinelenen soru metni 0, 5 seçenek dışı 0, yinelenen seçenek 0, geçersiz cevap indeksi 0, boş açıklama/kaynak 0. "Hiçbiri/Belirlenemez" içeren sz-008 ve tr-048 tek savunulabilir cevaba sahip, değişiklik gerekmedi.
Cevap konumu dengesi: el yazımı gruplarda (tarih, coğrafya, Türkçe, ALES Sözel, vatandaşlık) doğru cevap %54 oranında A şıkkındaydı. Sıralı sayı/tarih seçenekleri, "hiçbiri/hepsi/belirlenemez" ve I-II türü seçenekler hariç 366 sorunun doğru seçeneği tohumlu rastgele ile yer değiştirildi (79 soru olduğu gibi bırakıldı). Yeni dağılım A 106, B 104, C 120, D 92, E 104.
Eklenen sorular (th-156, cg-096, cg-097 ve 16 soru daha): sayfa Vikipedi'den açıldı, anahtar ifadeler sayfada tarandı; kaynak alanında "Vikipedi" yazıyor (resmi kaynak değil).

## Pass 5b (Türkçe ve ALES Sözel elle okuma)
173 özgün soru tek tek okundu. Düzeltilen 6 Türkçe maddesi: tr-002 (açıklama "üçüncü cümle" gibi konuma bağlıydı), tr-008 (açıklama), tr-016 ("sabah erkenden" de pekiştirme sayılabildiği için seçenek değişti), tr-035 (iki şıkta yumuşama vardı: ağaca), tr-048 (arkadaşlarımla zarf/dolaylı tümleç tartışması olduğundan soru sadeleştirildi), tr-082 (açıklamada yanlış terim). Çıkarılan 5 ALES Sözel maddesi: sz-013 (sz-047 ile aynı mantık), sz-014 (yalancı paradoksu, tek savunulabilir cevap yok), sz-048 ve sz-064 (başka maddelerle aynı dizi), sz-065 (harf dizisi Türk alfabesinde tutmuyor).

## Pass 5c (konu özetleri ve yeni sorular, resmi kaynak taraması)
Yöntem: her olgu için resmi alan adlarında (gov.tr, edu.tr, TDV İslâm Ansiklopedisi, TÜBİTAK Ansiklopedi, MEB, TTK, Türk Dünyası Ansiklopedisi) arama yapıldı; sayfa özetinde olgunun anahtar ifadeleri birlikte arandı. Bu anahtar ifade eşleşmesidir, tam cümle karşılaştırması değildir.
Vatandaşlık notları: TBMM Anayasa metni (cdn.tbmm.gov.tr/TbmmWeb/Yayinlar/Dosya/0e96a18f-24e8-41dd-ae87-18e19e3f4eb9.pdf), anayasa.gov.tr/tr/mevzuat/anayasa/ ve 6771 sayılı değişiklik metni (cdn.tbmm.gov.tr/KKBSPublicFile/D26/Y2/T2/KanunMetni/9514a8c7-c301-4b45-90d5-2e87a66ec5cd.html) açıldı. Doğrulanan: m.1-4, 7, 8, 9, 25, 35, 48, 72, 73, 75 (600 milletvekili), 76 (seçilme yaşı 18), 77 (5 yıl), 101 (40 yaş, yükseköğrenim, 5 yıl, en fazla iki defa), 104 (kararname), Sayıştay m.160 (TBMM adına denetim, tbmm.gov.tr Genel Kurul tutanağı), Anayasa Mahkemesi 15 üye (anayasa.gov.tr yıllık rapor). Not metninden çıkarılan cümleler (ilk bakışta açılan metinde yoktu): atama yetkisi, "devletin başı", HSK, Yargıtay/Danıştay, AYM bireysel başvuru. Sonradan 6771 sayılı değişiklik metninde m.104 ("Cumhurbaşkanı Devletin başıdır. Yürütme yetkisi Cumhurbaşkanına aittir."), m.106 (Cumhurbaşkanı yardımcısı atar), m.87, m.119 açıldı ve doğrulandı; vatandaşlık sorularındaki bu maddeler geçerlidir.
Tarih ve coğrafya notları ve yeni sorular: bulunan sayfa adresleri aşağıdadır. "BULUNAMADI" yazan madde yoktur; izohips/izoterm/izobar tek tek ayrı aramada bulundu.
Yeni 19 sorunun kaynakları Vikipedi'den resmi kurum sayfalarına çevrildi (soru başına tek adres, source alanında).
Not: Beyşehir "en büyük tatlı su gölü" (kulturportali.gov.tr) ve Gökçeada "en büyük ada" (gokceada.gov.tr) resmi sayfalarda bulundu.

Not kaynakları:
t1: bulundu http://ogmmateryal.eba.gov.tr/panel/upload/etkilesimli/kitap/turkdiliveedebiyati/12/unite7/files/basic-html/page14.html
t2: bulundu https://ogmmateryal.eba.gov.tr/panel/upload/files/f1wutriyvqt.pdf
t3: bulundu https://www.turkdunyasiansiklopedisi.gov.tr/detay/6832/Uygurlar
t4: bulundu https://www.kulturportali.gov.tr/portal/anadolu-selcuklu-devleti--1077-1308-
t5: bulundu https://islamansiklopedisi.org.tr/kilicarslan-ii
t6: bulundu https://islamansiklopedisi.org.tr/kosedag-savasi
t7: bulundu https://islamansiklopedisi.org.tr/kosova-savaslari
t8: bulundu https://islamansiklopedisi.org.tr/nigbolu-savasi
t9: bulundu https://islamansiklopedisi.org.tr/memlukler
t10: bulundu https://islamansiklopedisi.org.tr/preveze-deniz-muharebesi
t11: bulundu https://islamansiklopedisi.org.tr/lale-devri
t12: bulundu https://ansiklopedi.tubitak.gov.tr/ansiklopedi/islahat_fermani
t13: bulundu https://islamansiklopedisi.org.tr/kanun-i-esasi
t14: bulundu https://ansiklopedi.tubitak.gov.tr/ansiklopedi/mesrutiyet
t15: bulundu https://ttk.gov.tr/osmanli-imparatorlugunun-i-dunya-harbine-girisi-ve-carpistigi-cepheler/
t16: bulundu https://islamansiklopedisi.org.tr/canakkale-muharebeleri
t17: bulundu https://islamansiklopedisi.org.tr/mondros-mutarekesi
t18: bulundu https://img.eba.gov.tr/871/9f8/9ba/b65/6a7/d84/66e/913/606/a9f/d88/a0e/6c7/6b8/036/8719f89bab656a7d8466e913606a9fd88a0e6c76b8036.pdf
t19: bulundu https://islamansiklopedisi.org.tr/mudanya-mutarekesi
t20: bulundu https://ansiklopedi.tubitak.gov.tr/ansiklopedi/lozan_antlasmasi
t21: bulundu https://ansiklopedi.tubitak.gov.tr/ansiklopedi/tevhid_i_tedrisat_kanunu
t22: bulundu https://ataturkansiklopedisi.gov.tr/detay/298/Soyad%C4%B1-Kanunu
t23: bulundu https://islamansiklopedisi.org.tr/vaka-i-hayriyye
t24: bulundu https://bilecik.gov.tr/osman-gazi
t25: bulundu https://bulanik.meb.gov.tr/www/26-agustos-malazgirt-zaferimiz/icerik/5866
g1: bulundu https://ogmmateryal.eba.gov.tr/kitap/mebi-konu-ozetleri/tyt-cografya/files/basic-html/page23.html
g2: bulundu https://ogmmateryal.eba.gov.tr/panel/upload/etkilesimli/kitap/cografya/10/unite1/files/basic-html/page49.html
g3: bulundu https://ogmmateryal.eba.gov.tr/kitap/mebi-konu-ozetleri/tyt-cografya/files/basic-html/page23.html
g4: bulundu https://www.ktu.edu.tr/dosyalar/15_01_01_c4417.pdf
g5: bulundu https://www.mta.gov.tr/api/files/view/cms-files/folders/160/suphan-dagi.pdf
g6: bulundu https://www.mgm.gov.tr/FILES/genel/sss/iklimsiniflandirmalariturkiye.pdf
g7: bulundu https://ogmmateryal.eba.gov.tr/panel/upload/etkilesimli/kitap/kazanim_kavrama/9/cog/files/basic-html/page29.html
g8: bulundu http://bilimgenc.tubitak.gov.tr/makale/mevsimler-nasil-olusur
g9: bulundu https://acikders.ankara.edu.tr/pluginfile.php/85523/mod_resource/content/1/2_T%C3%BCrkiyenin%20Jeomorfolojik%20%C3%96zellikleri.pdf
g10: bulundu https://dergi.mta.gov.tr/files/articles/2715/tr/20230823103731_2715_2243_eb55ec33.pdf
g11: bulundu https://www.sbb.gov.tr/wp-content/uploads/2022/08/Dokuzuncu-Kalkinma-Plani-Kimya-Sanayii-Bor-Soda-Kulu-Krom-Kimyasallari-Calisma-Grubu-Raporu.pdf
g12: bulundu http://www.ibb.gov.tr/tr-TR/kurumsal/Birimler/StratejikPlanlamaMd/Documents/performans2008/pdf/f.kente%20iliskin%20bilgi.pdf
g13: BULUNAMADI 
g14: bulundu https://ogmmateryal.eba.gov.tr/panel/upload/etkilesimli/kitap/cografya/10/unite1/files/basic-html/page39.html
g13a: BULUNAMADI 
g13b: bulundu https://web.itu.edu.tr/~ozgerme/Hidroloji/Hidroloji_uygulama3.pdf
g13c: bulundu https://ogmmateryal.eba.gov.tr/kitap/mebi-konu-ozetleri/tyt-cografya/files/basic-html/page30.html
izohips: bulundu https://ogmmateryal.eba.gov.tr/panel/panel/EKitapUygulamaGoster.aspx?Id=58224
izoterm: bulundu https://ogmmateryal.eba.gov.tr/panel/upload/etkilesimli/kitap/cografya/9/usak/unite1/bolum345/files/basic-html/page55.html
izobar: bulundu https://ogmmateryal.eba.gov.tr/panel/upload/etkilesimli/kitap/cografya/9/usak/unite1/bolum345/files/basic-html/page60.html
beys: bulundu https://www.kulturportali.gov.tr/turkiye/konya/gezilecekyer/beysehir-golu
gokce: bulundu https://www.gokceada.gov.tr/turkiyenin-en-buyuk-adasi
kizil: bulundu https://bilimcocuk.tubitak.gov.tr/wp-content/uploads/sites/157/2026/03/24-27_akarsu_mart_2026.pdf
van: bulundu https://www.tatvan.gov.tr/turkiyenin-en-buyuk-golu-van-golu

Vatandaşlık soruları (vt-001..vt-093) denetimi: Anayasa metni TBMM ve anayasa.gov.tr kopyalarında m.1-68, 73, 75-77, 87, 101, 104, 106, 119 açıkça okundu. Kalan maddeler (m.74, 83, 88, 89, 94, 101 ilk tur, 117, 118, 127, 146, 147, 150, 154, 155, 159, 160, 175) için resmi alan adlarında anahtar ifade taraması yapıldı (TBMM, anayasa.gov.tr, tccb.gov.tr, hsk.gov.tr, TÜBİTAK Ansiklopedi, Atatürk Ansiklopedisi); tam madde metni açılamadı (sayfa 55 bin karakterde kesiliyor), bu yüzden bu maddeler ders kitabı düzeyinde doğrulanmış sayılır, cümle düzeyinde değil.

## Pass 5d (yinelenen soruların temizliği, yeni resmi kaynaklı sorular)
Aynı cevaplı ve benzer sorulu madde çiftleri tarandı. Soru metni farklı yazılmış ama aynı bilgiyi soran 40 madde bulundu ve çıkarıldı (tarih 31, coğrafya 4, Türkçe 1, vatandaşlık 8, ALES Sözel 1 dahil önceki turlar). Kalan her çiftte kaynaklı/tarihli olan sürüm tutuldu. Oturma düzeni bulmacaları farklı bulmaca olduğu için yinelenen sayılmadı.
Yeni eklenen 13 tarih ve coğrafya sorusu (Büyük Taarruz, Başkomutanlık, Sakarya, Erzurum/Sivas Kongresi, Harf Devrimi vb.) resmi kurum sayfalarına dayanır; her sorunun source alanında sayfa adresi vardır. Doğrulama anahtar ifade eşleşmesidir.

## Pass 5e (Nov 28)
- Turkce: 39 original grammar and paragraph questions (tr-102 onward). No external claims; each hand-audited for a single defensible answer.
- Vatandaslik vt-084..091 checked against the opened Anayasa text (m. 11, 12, 15, 38, 54, 55, 57, 66). vt-092..094 (m. 74, 83) checked against the opened TBMM English article pages (www5.tbmm.gov.tr anayasaeng.maddeler p3=74 and 83).
- Cografya cg-109..114: pages opened via search: igdir.ktb.gov.tr (Kucuk Agri 3896 m), MEB EBA 10. sinif cografya (Akdeniz kiyisi 1577 km), mfa.gov.tr (Iran siniri 560 km), trade.gov.tr (8 komsu), csb.gov.tr (2025 su yili yagis: Rize en fazla, Sanliurfa en az; yila ozgu veri).

## Pass 5f (Nov 28, tarih th-181..190, Turkce tr-143..156)
Tarih items use official pages opened via search results: kulturportali.gov.tr kronoloji4 (Erzurum/Sivas/Misak-i Milli dates), ktb.gov.tr 1920 kronoloji, nutuk.gov.tr bolum 300, TBMM kanun 2587, meb.gov.tr harf page, mevzuat.gov.tr 743, tccb.gov.tr, EBA Inkilap Tarihi. Turkce: original grammar/meaning items, no external claims; the yazim item (bircok) is from TDK rules not opened here.

## Pass 5g (cografya cg-115..120)
Opened official pages: samsun.gov.tr and samsun.csb.gov.tr (Kizilirmak), bursa.afad.gov.tr deprem sozlugu (KAF), dsi.gov.tr Haber 13076 (Ataturk Baraji 1992), veriportali.tuik.gov.tr press 53899 (nufus 2025, zamana bagli).

## Pass 5h (vatandaslik vt-095..100)
Opened: TBMM Anayasa 2020 baski (m.80, via search excerpt), ysk.gov.tr YSK Tanitim Kitabi (YSK uye sayisi, 7062/4), anayasa.gov.tr genel-kurul page (7 gun / 15 gun), TBMM English m.79 page. Note: the English TBMM page can predate 2017 changes, so only the YSK composition and no-appeal rule were used from it,.

## Pass 5i (tarih th-191..210)
All items from the opened MEB Ataturk kronolojisi page (meb.gov.tr/ataturk/Hayati/Kronoloji), read in full for 1920-1938. Dropped one item (Gumru) because the page and Kars 1921 made the answer ambiguous. Removed explanatory details that the page does not state.

## Pass 5j (tarih th-211..230)
20 items from the opened MEB Ataturk kronolojisi page, 1881-1919 section (read in full). Spelling of the Minber newspaper follows common usage; the page writes Mimber.

## Pass 5k (cografya cg-121..130)
All from the opened MGM page Turkiye Iklim Siniflandirmasi (mgm.gov.tr/FILES/genel/sss/iklimsiniflandirmalariturkiye.pdf). The PDF text extraction is out of order, so each climate type was matched to its paragraph by the stated temperatures and rainfall.

## Pass 5l
11 vatandaşlık (vt-106..116) written from the opened anayasa.gov.tr Üyelerin Seçimi page; each fact checked against its text (composition, 2/3 and absolute majority, age 45, 20 yrs lawyer, 4-year Başkan, one election, retirement 65, 3 candidates).

## Pass 5m
11 vatandaşlık (vt-117..127) on AYM norm denetimi/iptal davası/bireysel başvuru, each fact read in the opened anayasa.gov.tr pages (norm-denetimi, 6216 sayılı Kanun m.3,35-38, İçtüzük m.64).

## Pass 5n
14 cografya (cg-117+ range) from opened DSİ page (dsi.gov.tr/sayfa/detay/754) and MEB ders notu PDF (orgm.meb.gov.tr cografya2.pdf): basins, river outlets, extreme points, standard meridian. The MEB PDF is a teaching note, not a legal text.

## Pass 5o
10 tarih on 1921/1924 Teşkilat-ı Esasiye from opened tbmm.gov.tr/anayasa pages and the TBMM 1921 book. Note: the TBMM page gives 21.1.1921 for the 1921 law while the TBMM book says 20 Ocak 1921, so no question asks that date.

## Pass 5p
12 Türkçe (tr-156+ range) on yazım kuralları, each rule read on the opened tdk.gov.tr pages: ki and da/de, büyük harf, kısaltmalar.
## Pass 5q (vatandaşlık vt-133..156, Nov 28 night)
24 questions on Anayasa m. 10, 13, 17, 21, 23, 24, 30, 33, 34, 36, 40, 42, 46, 50, 51, 58, 59, 61, 62, 63, 67, 68. Each fact was read in the opened Anayasa text at anayasa.gov.tr/tr/mevzuat/anayasa/ (the page text was cut at about m. 68 by the fetch limit, so nothing beyond it was used). Dedupe: checked exact question text and ID against the existing 122 items; ID and choice uniqueness audited by script. Answers are Turkish constitution text as printed there; questions avoid details the text does not state.

## Pass 6a (tarih, Atatürk ilkeleri, Nov 29)
45 items from the opened MEB page orgm.meb.gov.tr/ekpssmebozel/.../ataturkilkeleri.pdf (read in full). Two items I drafted were dropped because the page gives no single year for them (Teşvik-i Sanayi appears under two years; the 'Devletin dini İslam'dır' removal has no year).
## Flashcards
New screen lib/features/flashcards: Leitner boxes (0/1/3/7/14/30 days) over non-generated questions, state in SharedPreferences. Puan calculator not built: no official ÖSYM coefficient table found on osym.gov.tr pages opened (KPSS puan türleri duyuru and 2026 kılavuz page list no formulas).

## Pass 6b (cografya cg-145.., Nov 29)
34 items from the opened MGM page mgm.gov.tr/FILES/iklim/yayinlar/turkiye_iklimi.pdf (hava kütleleri, karasal alt tipleri, Akdeniz, Marmara; sıcaklık, yağış ve oran değerleri as printed there, 'MGM metnine göre').

## Pass 6c (tarih, Nov 29)
15 definitional items from the opened MEB page orgm.meb.gov.tr/ekpssmebozel/.../ataturkilkeleri2.pdf (prose only; its bullet lists are column-scrambled in text extraction so no list-position facts were used).

## Pass 6d (cografya, Nov 29)
41 items from the opened MEB EKPSS Coğrafya book (orgm.meb.gov.tr/ekpssmebozel/content/magazines/pdf/cografya1.pdf, first ~55k characters: matematik konum, özel konum, meridyen/boylam, yerel saat, 21 Mart/21 Haziran/23 Eylül). 21 Aralık items were not written because that part of the text was not read.

## Pass 6e (vatandaşlık, anayasa tarihi)
+34 questions from the MEB EKPSS Vatandaşlık (Lisans) book, orgm.meb.gov.tr/ekpssmebozel/content/magazines/pdf/vatandaslik2.pdf (sections: anayasa çeşitleri, iktidar çeşitleri, Türk anayasa tarihi). Every fact is stated on the pages read (first ~55k chars of the PDF).

## Pass 6f (vatandaşlık, 1961-1982 karşılaştırma ve değişiklikler)
+33 questions from the same MEB EKPSS Vatandaşlık (Lisans) PDF: 1971-73 değişiklikleri, 1982 Anayasası özellikleri, 1961-1982 farkları, 1995-2007 değişiklikleri, m.1-3. Facts stated on the pages read.

## Pass 6g (vatandaşlık, MEB Ortaöğretim ve Ön Lisans kitabı)
Questions from orgm.meb.gov.tr/ekpssmebozel/content/magazines/pdf/vatandaslik1.pdf (numbered fact list: anayasa tarihi, TBMM, Cumhurbaşkanlığı, yargı organları, yerel yönetim). Facts the book states; items that contradict other items in the book (e.g. belediye kuruluşu) were skipped.

## Pass 6h (tarih, Türk-İslam tarihi)
+49 questions from the MEB EKPSS Türk-İslam Tarihi PDF (orgm.meb.gov.tr/ekpssmebozel/content/magazines/flipbook/tar/turkislamtarihi/files/downloads/turkislamtarihi.pdf): Talas, Karahanlı, Gazneli, ilk eserler, Büyük Selçuklu devlet teşkilatı. Facts stated on the pages read; the ambiguous "kurucu" question was dropped.

## Pass 6i (tarih, Osmanlı Yükselme Dönemi)
+44 questions from the MEB EKPSS Osmanlı Yükselme Dönemi PDF (orgm.meb.gov.tr/ekpssmebozel/content/magazines/flipbook/tar/odyukselmedonemi2/files/downloads/odyukselmedonemi2.pdf): Fatih dönemi, İstanbul fethi, II. Bayezid, Cem Sultan, Osmanlı-Memlük. Facts stated on the pages read.

## Pass 6j (tarih, XVIII. yüzyıl)
+44 questions from the MEB EKPSS XVIII. Yüzyılda Osmanlı Devleti PDF (orgm.meb.gov.tr/ekpssmebozel/content/magazines/flipbook/tar/odgerilemedonemi2/files/downloads/odgerilemedonemi2.pdf): antlaşmalar, Lale Devri, III. Mustafa ve I. Mahmut ıslahatları, Napolyon Mısır. Facts stated on the pages read.

## Pass 6k (tarih, Avrupa gelişmeleri)
+36 questions from the MEB EKPSS Avrupa gelişmelerinin Osmanlı etkileri PDF (orgm.meb.gov.tr/ekpssmebozel/content/magazines/flipbook/tar/avrupadakigelismelerinodetkileri/files/downloads/avrupadakigelismelerinodetkileri.pdf): coğrafi keşifler, Rönesans, Reform, Aydınlanma, Sanayi İnkılabı. Facts stated on the pages read.

## Dedupe pass
Removed 241 duplicate stems (238 ales_sayisal copies of matematik stems, 2 turkce, 1 matematik; earliest kept in file order matematik, ales_sayisal, turkce, ...). Replaced 238 in ales_sayisal and 1 in matematik with new generated (tagged) unique computed items from new templates (ortalama, yas, EKOK/EBOB, ardisik toplam, cember, kare, yamuk, isci, yuzde) and 2 turkce questions from yazim.tdk.gov.tr/content/06-birlesik-kelimelerin-yazilisi.html. Guard test: no duplicate stems.

## Pass 6l
40 tarih questions from MEB EKPSS tarih1.pdf (Islamiyet oncesi Turk tarihi: Hun, Kok Turk, Orhun). Facts only from opened page text.

## Pass 6m
57 tarih questions from MEB EKPSS tarih1.pdf (Uygur, ilk Turk devletlerinde yonetim/sosyal hayat, Avar/Bulgar/Hazar/Macar/Pecenek/Kipcak/Oguz). Facts only from opened page text.

## Pass 6n
52 tarih questions from MEB EKPSS tarih1.pdf (Turgis/Kirgiz/Karluk, Anadolu goc ve ilk beylikler, Turkiye Selcuklulari savaslari). Facts only from opened page text.

## Pass 6o
34 tarih questions from MEB EKPSS tarih1.pdf (Turkiye Selcuklu devlet yonetimi, ordu, sosyal ve ekonomik hayat, kultur). Facts only from opened page text.

## Pass 6p
38 tarih questions from MEB EKPSS tarih2.pdf (Lisans: Turk adi, Orta Asya kultur merkezleri, goc tablosu). Facts only from opened page text.

## Pass 6q
34 tarih questions from MEB EKPSS tarih2.pdf (Asya Hun, Kavimler Gocu, Avrupa Hun, Kok Turk). Note tarih1 names Bumin as most brilliant I. Kok Turk ruler while tarih2 names Mukan; the tarih2 item is worded as per tarih2 and the tarih1 item as per tarih1.

## Pass 6r
20 tarih questions from MEB EKPSS tarih2.pdf (kurultay, tore, Uygur, test items). Facts only from opened page text.

## Pass 6s
40 cografya questions from MEB EKPSS cografya2.pdf (Lisans: Turkiye cografi konumu, ozel tarihlerde durum). Facts only from opened page text. Ambiguous neighbour item dropped.

## Pass 6t
44 cografya questions from MEB EKPSS cografya2.pdf (jeolojik zamanlar, ic kuvvetler). Facts only from opened page text; book-internal contradictions (Toros/Anadolu bugunku gorunum) avoided.

## Pass 6u
47 cografya questions from MEB EKPSS cografya2.pdf (dis kuvvetler: akarsu, karst, buzul sekilleri). Facts only from opened page text.

## Pass 6v
32 cografya questions from MEB EKPSS cografya2.pdf (buzul, ruzgar, dalga ve akinti sekilleri, kiyi tipleri, kutle hareketleri). Facts only from opened page text.

## Pass 6w
Türkçe: sözcükte anlam ve anlam ilişkileri soruları, kaynak MEB EKPSS Lisans Türkçe (turkce2.pdf).

## Pass 6x
Türkçe: nicel-nitel, deyim, atasözü soruları, kaynak MEB EKPSS Lisans Türkçe (turkce2.pdf).

## Pass 6y
Türkçe: vecize, ikileme, yansıma, öznel-nesnel soruları, kaynak MEB EKPSS Lisans Türkçe (turkce2.pdf).

## Pass 6z
Türkçe: sözcükte anlam ve cümlede anlam soruları, kaynak MEB EKPSS Türkçe (turkce1.pdf).

## Pass 7a
Türkçe: cümlede anlam ilişkileri (neden/amaç/koşul, anlatım türleri), kaynak MEB EKPSS Türkçe (turkce1.pdf).

## Pass 7b
Vatandaşlık: yasama (TBMM, milletvekilliği, YSK), kaynak MEB EKPSS Lisans Vatandaşlık (vatandaslik2.pdf).

## Pass 7c
Matematik: temel kavramlar (rakam, tam sayı, tek-çift, ardışık, çözümleme), konu MEB matematik1.pdf; sorular özgün, sayılar hesaplandı, generated etiketli.

## Pass 7d
Matematik: asal sayılar, EBOB-EKOK, bölünebilme; konu MEB matematik1.pdf, sorular özgün, sayılar hesaplandı, generated etiketli.

## Pass 7e
Matematik: rasyonel, üslü, köklü, mutlak değer, denklem; konu MEB matematik1.pdf, sorular özgün, sayılar hesaplandı, generated etiketli.

## Pass 7f
Matematik: geometri (açı, üçgen, dörtgen, çember, prizma); konu başlıkları MEB matematik1.pdf içindekilerden, sorular özgün, sayılar hesaplandı, generated etiketli.

## Pass 7g
Vatandaşlık: 20 madde MEB vatandaslik1.pdf değerlendirme testinden (yargı, idare, güncel). Testin cevap anahtarında bazı maddeler güncel mevzuatla çelişiyor (örn. Cumhurbaşkanı görev süresi, Meclis Başkanı tur sayısı, AYM üye sayısı 15 ile 17 farkı); yalnızca doğrulanabilir olanlar alındı, AYM üye sayısı soru metninde kitaba atıfla belirtildi.

## Pass 7h
Vatandaşlık: siyasi partiler, temel hak sınırlama, yasama ilkeleri ve milletvekili sayısı; kaynak MEB vatandaslik2.pdf.

## Pass 7i
Vatandaşlık: 1961-1982 farkları, anayasanın ilk maddeleri, devletin nitelikleri, hak kategorileri; kaynak MEB vatandaslik2.pdf. Kitabın çelişkili anlatımları (2007 seçim süresi, 1995 seçmen yaşı) alınmadı.

## Pass 7j
Vatandaşlık: hukukun temel kavramları, anayasa çeşitleri, Türk anayasa tarihi; kaynak MEB vatandaslik2.pdf. Kitaptaki Islahat Fermanı yılı (1859) gerçek tarihle (1856) uyuşmadığı için alınmadı.

## Pass 7k
Vatandaşlık: güncel/genel kültür maddeleri (vatandaslik1.pdf Güncel bilgiler), kitaptaki hatalı/tarihli satırlar atlandı.

## Pass 7l
Matematik: 40 computed items (yüzde, EKOK, dizi, denklem, hız), tagged generated.

## Pass 7m
Matematik: 40 computed items (EBOB, çevre, geometrik dizi, indirim, toplam yaş), tagged generated.

## Release readiness pass
See docs/RELEASE_READINESS.md: answer slots rebalanced, store/in-app originality claims corrected, screenshots regenerated.

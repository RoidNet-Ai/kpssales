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

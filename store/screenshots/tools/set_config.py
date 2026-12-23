# -*- coding: utf-8 -*-
"""The KPSS/ALES store set's copy, in one place.

Moved here from tool/make_store_images.py, which drew the frames but kept the
captions in a dict beside its drawing code: copy a gate cannot read. The
compositor now reads this file and the copy gates run before a frame is drawn.

Captions state only verifiable facts. No price, no free claim, no ranking
claim: the tier belongs in the listing text, where a reader can check it.
"""

# Per locale, one (title, subtitle) per frame, in the order the compositor's
# `order` list puts them.
CAPTIONS = {'tr-TR': [('Doğru cevabı gör, nedenini öğren', 'Her soruda açıklama'),
           ('Açıklamalı sorular', 'Kaynak bilgisiyle birlikte'),
           ('Süreli deneme sınavı', 'Gerçek sınav gibi çalış'),
           ('Hata defterin', 'Yanlışlarını yeniden çöz'),
           ('Konu ve kelime ara', 'Aradığın soruya hızlı ulaş'),
           ('Konuya göre çalış', 'Türkçe, matematik, tarih ve daha fazlası'),
           ('Günlük hedef ve ilerleme', 'Her gün biraz çalış'),
           ('Koyu tema', 'Gece çalışmak için rahat')],
 'en-US': [('See the answer, learn why', 'An explanation on every question'),
           ('Explained questions', 'With source notes'),
           ('Timed mock exams', 'Practice like the real test'),
           ('Your mistake notebook', 'Redo the questions you missed'),
           ('Search topics and terms', 'Find a question fast'),
           ('Study by topic', 'Turkish, math, history and more'),
           ('Daily goal and progress', 'A little every day'),
           ('Dark theme', 'Comfortable for night study')],
 'ar': [('اعرف الإجابة وافهم السبب', 'شرح لكل سؤال'),
        ('أسئلة مع الشرح', 'مع ذكر المصدر'),
        ('اختبارات تجريبية موقوتة', 'تدرب كأنه الامتحان الحقيقي'),
        ('دفتر أخطائك', 'أعد حل الأسئلة التي أخطأت فيها'),
        ('ابحث في المواضيع والمصطلحات', 'صل إلى السؤال بسرعة'),
        ('ادرس حسب الموضوع', 'التركية والرياضيات والتاريخ وغيرها'),
        ('هدف يومي وتقدم', 'قليل كل يوم'),
        ('الوضع الداكن', 'مريح للدراسة ليلاً')]}

# The feature graphic's two lines, per locale.
FEATURE = {'tr-TR': ('KPSS ALES Deneme', 'Açıklamalı sorular ve süreli denemeler'),
 'en-US': ('KPSS ALES Practice', 'Explained questions and timed mock exams'),
 'ar': ('تدريب KPSS وALES', 'أسئلة بالشرح واختبارات تجريبية موقوتة')}


def as_frames():
    """The copy in the shape sheet.gates.no_price_claims reads."""
    frames = []
    for lang, caps in CAPTIONS.items():
        for title, sub in caps:
            frames.append({"lang": lang, "pill": "", "sub": sub,
                           "lines": [[(title, True)]]})
        t, s = FEATURE[lang]
        frames.append({"lang": lang, "pill": "", "sub": s, "lines": [[(t, True)]]})
    return frames


def as_brand():
    """No brand block: this set's header art is not made by the compositor."""
    return {"brand": {}}

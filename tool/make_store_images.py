import sys,os
_HERE=os.path.dirname(os.path.abspath(__file__))
R=os.path.dirname(_HERE)
sys.path.insert(0,_HERE)
from frame_lib import *
pal=dict(bg1=(48,26,16),bg2=(150,86,52),accent=(255,204,102),fg=(255,255,255),fg2=(246,230,216))
LAT=f'{R}/assets/fonts/ptserif/PTSerif-Bold.ttf'; LATR=f'{R}/assets/fonts/ptserif/PTSerif-Regular.ttf'
ARB=f'{R}/assets/fonts/almarai/Almarai-ExtraBold.ttf'; ARR=f'{R}/assets/fonts/almarai/Almarai-Regular.ttf'
S=f'{R}/test/screenshots'
files=['02_quiz_answered','03_explanation','04_exam','07_review','09_search','06_practice','01_home','10_home_dark']
caps={
'tr-TR':[('Doğru cevabı gör, nedenini öğren','Her soruda açıklama'),('Açıklamalı sorular','Kaynak bilgisiyle birlikte'),('Süreli deneme sınavı','Gerçek sınav gibi çalış'),('Hata defterin','Yanlışlarını yeniden çöz'),('Konu ve kelime ara','Aradığın soruya hızlı ulaş'),('Konuya göre çalış','Türkçe, matematik, tarih ve daha fazlası'),('Günlük hedef ve ilerleme','Her gün biraz çalış'),('Koyu tema','Gece çalışmak için rahat')],
'en-US':[('See the answer, learn why','An explanation on every question'),('Explained questions','With source notes'),('Timed mock exams','Practice like the real test'),('Your mistake notebook','Redo the questions you missed'),('Search topics and terms','Find a question fast'),('Study by topic','Turkish, math, history and more'),('Daily goal and progress','A little every day'),('Dark theme','Comfortable for night study')],
'ar':[('اعرف الإجابة وافهم السبب','شرح لكل سؤال'),('أسئلة مع الشرح','مع ذكر المصدر'),('اختبارات تجريبية موقوتة','تدرب كأنه الامتحان الحقيقي'),('دفتر أخطائك','أعد حل الأسئلة التي أخطأت فيها'),('ابحث في المواضيع والمصطلحات','صل إلى السؤال بسرعة'),('ادرس حسب الموضوع','التركية والرياضيات والتاريخ وغيرها'),('هدف يومي وتقدم','قليل كل يوم'),('الوضع الداكن','مريح للدراسة ليلاً')]}
ft={'tr-TR':('KPSS ALES Deneme','Açıklamalı sorular ve süreli denemeler'),'en-US':('KPSS ALES Practice','Explained questions and timed mock exams'),'ar':('تدريب KPSS وALES','أسئلة بالشرح واختبارات تجريبية موقوتة')}
order=[6,0,1,2,3,4,5,7]
files=[files[i] for i in order]
for k in caps: caps[k]=[caps[k][i] for i in order]
for loc in ('tr-TR','en-US','ar'):
    rtl=loc=='ar'; raw={'tr-TR':'tr','en-US':'en','ar':'ar'}[loc]; src=S if raw=='tr' else f'{S}/{raw}'; od=f'{R}/fastlane/metadata/android/{loc}/images'; os.makedirs(od+'/phoneScreenshots',exist_ok=True)
    f_list, c_list = files, caps[loc]
    if loc == 'ar':
        # The Arabic set has no explanation frame: the harness does not capture
        # it, because the explanation under an Arabic chrome is Turkish prose.
        keep = [i for i, f in enumerate(f_list) if f != '03_explanation']
        f_list = [f_list[i] for i in keep]
        c_list = [c_list[i] for i in keep]
    for i,(f,(t,s)) in enumerate(zip(f_list,c_list),1):
        frame(f'{src}/{f}.png',t,s,f'{od}/phoneScreenshots/{i:02d}.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None,crop_top=0)
    feature(f'{R}/assets/icon/icon.png',ft[loc][0],ft[loc][1],[f'{src}/01_home.png',f'{src}/02_quiz_answered.png'],f'{od}/featureGraphic.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None)

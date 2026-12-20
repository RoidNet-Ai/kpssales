#!/usr/bin/env python3
"""Top Apple screenshot sets up to 10 per locale/size, append-only.

Generates the missing frames in the repo's notebook style from the real
test renders (test/screenshots/<lang>) plus a dark-theme frame and a hero
frame, then POSTs them to the existing screenshot sets of version 1.2.2.
Never deletes or replaces existing screenshots. If App Store Connect
rejects changes while the version is WAITING_FOR_REVIEW, the exact error
is printed and the script stops before any further change.
Auth from env only: ASC_KEY_P8, ASC_KEY_ID, ASC_ISSUER_ID, BUNDLE_ID.
"""
import json
import os
import sys
import time

import jwt
import requests
from PIL import Image, ImageDraw, ImageFilter, ImageFont

API = 'https://api.appstoreconnect.apple.com'
PAPER, GRID, INK, RED = (244, 234, 211), (226, 214, 188), (27, 42, 65), (200, 55, 45)
TARGET = 10
SIZES = {'APP_IPHONE_67': (1290, 2796), 'APP_IPAD_PRO_3GEN_129': (2064, 2752)}
LOCALES = {'tr': 'tr', 'en-US': 'en', 'ar-SA': 'ar'}
# frame number -> (render name, headlines per lang)
FRAMES = {
    '03': ('03_explanation', {'tr': 'Konu konu, her soruda\nkaynak ve açıklama',
                              'en': 'Topic by topic,\nsource and explanation',
                              'ar': 'موضوعًا موضوعًا\nمع المصدر والشرح'}),
    '04': ('04_exam', {'tr': 'Süreli deneme,\nnet sonuç ekranında',
                       'en': 'Timed mock exam,\nnet score on screen',
                       'ar': 'اختبار مؤقت\nوالنتيجة أمامك'}),
    '06': ('06_practice', {'tr': 'Hızlı çalışma modları\nve konu listesi',
                           'en': 'Quick study modes\nand topic list',
                           'ar': 'أوضاع دراسة سريعة\nوقائمة مواضيع'}),
    '07': ('07_review', {'tr': 'Yanlışlar hata\ndefterinde birikir',
                         'en': 'Mistakes collect\nin your notebook',
                         'ar': 'أخطاؤك تتجمع\nفي دفترك'}),
    '08': ('09_search', {'tr': 'Konu ya da kelimeyle\nsoru ara',
                         'en': 'Search questions\nby topic or word',
                         'ar': 'ابحث عن سؤال\nبالموضوع أو الكلمة'}),
    '09': ('10_home_dark', {'tr': 'İstersen koyu tema',
                            'en': 'Dark theme,\nif you prefer',
                            'ar': 'الوضع الداكن\nإن فضّلته'}),
}
HERO = {'tr': 'Soru, deneme,\nhata defteri',
        'en': 'Questions, mock exams,\nmistake notebook',
        'ar': 'أسئلة واختبارات\nودفتر أخطاء'}
NOTE = {'tr': 'Ekranlar örnek ilerleme verisiyle gösterilmiştir.',
        'en': 'Screens shown with sample progress data.',
        'ar': 'تظهر الشاشات ببيانات تقدم تجريبية.'}


def shape(text, lang):
    if lang != 'ar':
        return text
    try:
        import arabic_reshaper
        from bidi.algorithm import get_display
        return '\n'.join(get_display(arabic_reshaper.reshape(line))
                         for line in text.split('\n'))
    except Exception:
        return text


def font(lang, size, bold=True):
    path = ('assets/fonts/almarai/Almarai-Bold.ttf' if lang == 'ar' and bold
            else 'assets/fonts/almarai/Almarai-Regular.ttf' if lang == 'ar'
            else 'assets/fonts/Inter.ttf')
    f = ImageFont.truetype(path, size)
    if lang != 'ar':
        try:
            f.set_variation_by_name('Bold' if bold else 'Regular')
        except Exception:
            pass
    return f


def canvas(W, H):
    u = W / 1080
    im = Image.new('RGB', (W, H), PAPER)
    d = ImageDraw.Draw(im)
    step = int(54 * u)
    for y in range(int(300 * u), H, step):
        d.line([(0, y), (W, y)], fill=GRID, width=max(1, int(2 * u)))
    d.line([(int(84 * u), 0), (int(84 * u), H)], fill=RED, width=max(2, int(4 * u)))
    d.rectangle([0, 0, W, int(18 * u)], fill=RED)
    return im, d, u


def headline(d, text, lang, u):
    f = font(lang, int(70 * u))
    y = int(95 * u)
    for line in shape(text, lang).split('\n'):
        d.text((int(130 * u), y), line, font=f, fill=INK)
        y += int(88 * u)
    d.rectangle([int(130 * u), y + int(10 * u),
                 int(130 * u) + int(180 * u), y + int(22 * u)], fill=RED)
    return y


def make_frame(src, text, lang, W, H, out):
    im, d, u = canvas(W, H)
    y = headline(d, text, lang, u)
    top = max(y + int(70 * u), int(360 * u))
    note_h = int(70 * u)
    ph = H - top - note_h
    pw = int(ph * 1170 / 2532)
    if pw > int(700 * u):
        pw = int(700 * u)
        ph = int(pw * 2532 / 1170)
    s = Image.open(src).convert('RGB').resize((pw, ph), Image.LANCZOS)
    r, b = int(46 * u), int(10 * u)
    x = (W - pw) // 2 + int(30 * u)
    sh = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle(
        [x + int(14 * u), top + int(18 * u), x + pw + int(14 * u),
         top + ph + int(18 * u)], r, fill=(27, 42, 65, 90))
    sh = sh.filter(ImageFilter.GaussianBlur(int(16 * u)))
    im.paste(sh, (0, 0), sh)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([x - b, top - b, x + pw + b, top + ph + b], r + b, fill=INK)
    mask = Image.new('L', (pw, ph), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, pw, ph], r, fill=255)
    im.paste(s, (x, top), mask)
    d.text((int(130 * u), H - int(52 * u)), shape(NOTE[lang], lang),
           font=font(lang, int(26 * u), bold=False), fill=(90, 80, 60))
    im.save(out)
    return out


def make_hero(lang, W, H, out):
    im, d, u = canvas(W, H)
    y = headline(d, HERO[lang], lang, u)
    icon = Image.open('assets/icon/icon.png').convert('RGB')
    side = int(560 * u)
    icon = icon.resize((side, side), Image.LANCZOS)
    x, top = (W - side) // 2 + int(30 * u), max(y + int(160 * u), int(700 * u))
    mask = Image.new('L', (side, side), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, side, side], int(110 * u), fill=255)
    im.paste(icon, (x, top), mask)
    d = ImageDraw.Draw(im)
    name = 'KPSS ALES Deneme 2027'
    f = font('en', int(64 * u))
    tw = d.textlength(name, font=f)
    d.text(((W - tw) / 2 + int(30 * u), top + side + int(90 * u)), name,
           font=f, fill=INK)
    im.save(out)
    return out


def token():
    now = int(time.time())
    return jwt.encode(
        {'iss': os.environ['ASC_ISSUER_ID'], 'iat': now, 'exp': now + 900,
         'aud': 'appstoreconnect-v1'},
        os.environ['ASC_KEY_P8'], algorithm='ES256',
        headers={'kid': os.environ['ASC_KEY_ID'], 'typ': 'JWT'})


def call(method, path, body=None, **params):
    headers = {'Authorization': 'Bearer ' + token()}
    if body is not None:
        headers['Content-Type'] = 'application/json'
    r = requests.request(method, API + path, headers=headers, params=params,
                         data=None if body is None else json.dumps(body))
    print(method, path, '->', r.status_code)
    if r.status_code >= 300:
        print('ERROR_BODY', r.text[:3000])
        raise SystemExit(2)
    return r.json() if r.content else {}


def all_pages(path, **params):
    out, url, first = [], path, True
    while url:
        if first:
            body = call('GET', url, **params)
            first = False
        else:
            r = requests.get(url, headers={'Authorization': 'Bearer ' + token()})
            print('GET', url, '->', r.status_code)
            body = r.json() if r.status_code < 300 else {}
        out += body.get('data', [])
        url = (body.get('links') or {}).get('next')
    return out


def upload(set_id, path):
    size = os.path.getsize(path)
    body = call('POST', '/v1/appScreenshots', {
        'data': {'type': 'appScreenshots',
                 'attributes': {'fileName': os.path.basename(path),
                                'fileSize': size},
                 'relationships': {'appScreenshotSet': {
                     'data': {'type': 'appScreenshotSets', 'id': set_id}}}}})
    shot_id = body['data']['id']
    with open(path, 'rb') as fh:
        data = fh.read()
    for op in body['data']['attributes']['uploadOperations']:
        headers = {h['name']: h['value'] for h in op.get('requestHeaders', [])}
        r = requests.request(op['method'], op['url'], headers=headers,
                             data=data[op['offset']:op['offset'] + op['length']])
        if r.status_code >= 300:
            print('UPLOAD_PART_ERROR', r.status_code, r.text[:1000])
            raise SystemExit(2)
    call('PATCH', '/v1/appScreenshots/%s' % shot_id,
         {'data': {'type': 'appScreenshots', 'id': shot_id,
                   'attributes': {'uploaded': True}}})
    print('UPLOADED', path, size)


def main():
    apps = all_pages('/v1/apps',
                     **{'filter[bundleId]': os.environ['BUNDLE_ID'], 'limit': 5})
    app = apps[0]
    versions = all_pages('/v1/apps/%s/appStoreVersions' % app['id'],
                         **{'filter[platform]': 'IOS', 'limit': 50})
    ver = [v for v in versions
           if v['attributes']['versionString'] == '1.2.2'][0]
    print('VERSION', ver['id'], ver['attributes'].get('appStoreState'))
    locs = {x['attributes']['locale']: x for x in all_pages(
        '/v1/appStoreVersions/%s/appStoreVersionLocalizations' % ver['id'],
        limit=50)}
    os.makedirs('/tmp/topup', exist_ok=True)
    for locale, lang in LOCALES.items():
        loc = locs[locale]
        sets = {s['attributes']['screenshotDisplayType']: s for s in all_pages(
            '/v1/appStoreVersionLocalizations/%s/appScreenshotSets' % loc['id'],
            limit=50)}
        render_dir = 'test/screenshots' if lang == 'tr' else 'test/screenshots/' + lang
        for dtype, (W, H) in SIZES.items():
            s = sets.get(dtype)
            if not s:
                print('NO_SET', locale, dtype)
                continue
            shots = all_pages('/v1/appScreenshotSets/%s/appScreenshots' % s['id'],
                              limit=50)
            have = {x['attributes'].get('fileName', '')[:2] for x in shots}
            need = TARGET - len(shots)
            print('SET', locale, dtype, 'have', len(shots), 'need', need,
                  'files', sorted(have))
            candidates = [n for n in ('03', '04', '06', '07', '08', '09')
                          if n not in have] + ['10']
            for n in candidates[:need]:
                out = '/tmp/topup/%s_%s_%s.png' % (locale, dtype, n)
                if n == '10':
                    make_hero(lang, W, H, out)
                else:
                    render, heads = FRAMES[n]
                    src = os.path.join(render_dir, render + '.png')
                    if not os.path.exists(src):
                        # Arabic does not capture its explanation frame, so a
                        # candidate pointing at one has nothing to draw from.
                        print('SKIP', locale, dtype, n, 'no render at', src)
                        continue
                    make_frame(src, heads[lang], lang, W, H, out)
                # Rename to plain NN.png so set ordering/naming stays uniform.
                final = '/tmp/topup/%s.png' % n
                os.replace(out, final)
                upload(s['id'], final)
            print('SET_DONE', locale, dtype)
    print('TOPUP_COMPLETE')
    return 0


if __name__ == '__main__':
    sys.exit(main())

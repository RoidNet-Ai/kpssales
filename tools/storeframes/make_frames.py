# Store frames: notebook identity (cream paper, red margin line, ink navy, red pencil).
# Input: test/screenshots/*.png (real renders, seeded demo progress). Output: store/screenshots/{play,ios}/
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FONT = os.path.join(ROOT, 'assets/fonts/Inter.ttf')
PAPER, GRID, INK, RED = (244, 234, 211), (226, 214, 188), (27, 42, 65), (200, 55, 45)
FRAMES = [
 ('01_home', 'Her gün birkaç soru,\ndüzenli ilerle'),
 ('02_quiz_answered', 'Yanlış yaptığında\naçıklama hemen altında'),
 ('03_explanation', 'Konu konu, her soruda\nkaynak ve açıklama'),
 ('04_exam', 'Süreli deneme,\nnet sonuç ekranında'),
 ('05_stats', 'Hangi konuda\nne kadar doğru, gör'),
 ('06_practice', 'Hızlı çalışma modları\nve konu listesi'),
 ('07_review', 'Yanlışlar hata\ndefterinde birikir'),
 ('09_search', 'Konu ya da kelimeyle\nsoru ara'),
 ('10_home_dark', 'İstersen koyu tema'),
]
NOTE = 'Ekranlar örnek ilerleme verisiyle gösterilmiştir.'
def font(sz, wght='Bold'):
    f = ImageFont.truetype(FONT, sz)
    try: f.set_variation_by_name(wght)
    except Exception: pass
    return f
def make(src, headline, W, H):
    u = W / 1080
    im = Image.new('RGB', (W, H), PAPER); d = ImageDraw.Draw(im)
    step = int(54 * u)
    for y in range(int(300*u), H, step): d.line([(0, y), (W, y)], fill=GRID, width=max(1, int(2*u)))
    d.line([(int(84*u), 0), (int(84*u), H)], fill=RED, width=max(2, int(4*u)))
    d.rectangle([0, 0, W, int(18*u)], fill=RED)
    f = font(int(70*u)); y = int(95*u)
    for line in headline.split('\n'):
        d.text((int(130*u), y), line, font=f, fill=INK); y += int(88*u)
    d.rectangle([int(130*u), y + int(10*u), int(130*u) + int(180*u), y + int(22*u)], fill=RED)
    top = max(y + int(70*u), int(360*u))
    note_h = int(70*u)
    ph = H - top - note_h
    pw = int(ph * 1170 / 2532)
    if pw > int(700*u): pw = int(700*u); ph = int(pw * 2532 / 1170)
    s = Image.open(src).convert('RGB').resize((pw, ph), Image.LANCZOS)
    r = int(46*u); b = int(10*u)
    x = (W - pw)//2 + int(30*u)
    sh = Image.new('RGBA', (W, H), (0, 0, 0, 0)); sd = ImageDraw.Draw(sh)
    sd.rounded_rectangle([x+int(14*u), top+int(18*u), x+pw+int(14*u), top+ph+int(18*u)], r, fill=(27, 42, 65, 90))
    sh = sh.filter(ImageFilter.GaussianBlur(int(16*u)))
    im.paste(sh, (0, 0), sh); d = ImageDraw.Draw(im)
    d.rounded_rectangle([x-b, top-b, x+pw+b, top+ph+b], r+b, fill=INK)
    mask = Image.new('L', (pw, ph), 0); ImageDraw.Draw(mask).rounded_rectangle([0, 0, pw, ph], r, fill=255)
    im.paste(s, (x, top), mask)
    d.text((int(130*u), H - int(52*u)), NOTE, font=font(int(26*u), 'Regular'), fill=(90, 80, 60))
    return im
for name, (W, H) in {'play': (1080, 1920), 'ios': (1290, 2796)}.items():
    out = os.path.join(ROOT, 'store/screenshots', name); os.makedirs(out, exist_ok=True)
    for i, (n, h) in enumerate(FRAMES, 1):
        make(os.path.join(ROOT, 'test/screenshots', n + '.png'), h, W, H).save(os.path.join(out, '%02d_%s.png' % (i, n.split('_', 1)[1])))
print('ok')

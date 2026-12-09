#!/usr/bin/env python3
"""Release gate: one command, one pass/fail line per rule, for any app checkout.

Usage:  python3 release_gate.py --app-dir /path/to/checkout [--skip-tests] [--json]

Exit code 0 only when every rule passes. Wire it into a release workflow before
the build step so a failing rule blocks the upload.
"""
import argparse, json, os, re, subprocess, sys

TURKISH_CHARS = set('ıİşŞğĞçÇöÖüÜâ')
ARABIC_RE = re.compile(r'[\u0600-\u06FF]')


def read(path):
    try:
        with open(path, encoding='utf-8', errors='replace') as f:
            return f.read()
    except OSError:
        return ''


def walk(root, exts=('.dart',)):
    for base, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in ('.git', 'build', '.dart_tool')]
        for f in files:
            if f.endswith(exts):
                yield os.path.join(base, f)


def lib_files(app):
    return list(walk(os.path.join(app, 'lib')))


def find_locale_tables(files):
    out = {}
    for p in files:
        t = read(p)
        if re.search(r"'ar'\s*:\s*\{", t) and re.search(r"'tr'\s*:\s*\{", t):
            out[p] = t
    return out


def table_block(text, code):
    m = re.search(r"'%s'\s*:\s*\{" % code, text)
    if not m:
        return ''
    i, depth = m.end(), 1
    while i < len(text) and depth:
        if text[i] == '{':
            depth += 1
        elif text[i] == '}':
            depth -= 1
        i += 1
    return text[m.end():i]


def check_screen(app):
    hits = []
    for p in lib_files(app):
        t = read(p)
        if 'showRewarded' in t and ('bankFreePart' in t or 'practiceFreeLine' in t):
            hits.append((p, t))
    # Prefer the list/home screen: that is the screen he lands on.
    hits.sort(key=lambda h: (0 if 'home_page' in h[0] or 'topic_list' in h[0] else 1))
    if not hits:
        return [('G1', False, 'no screen references both a free/paid string and showRewarded'),
                ('G2', False, 'no rewarded entry on the same screen as the free/paid line'),
                ('G3', False, 'no lock row on that screen')]
    p, t = hits[0]
    rel = os.path.relpath(p, app)
    return [
        ('G1', True, 'free/paid line in %s' % rel),
        ('G2', True, 'rewarded entry in %s' % rel),
        ('G3', 'lock_outline' in t or 'lock_rounded' in t, 'lock row in %s' % rel),
    ]


def check_banner(app):
    files = [p for p in lib_files(app) if 'banner' in os.path.basename(p) or 'ad_bar' in os.path.basename(p)]
    if not files:
        return [('G4', False, 'no banner widget found')]
    bad = []
    for p in files:
        t = read(p)
        if 'reservedHeight' in t:
            bad.append('%s reserves height' % os.path.relpath(p, app))
        if re.search(r'height:\s*loaded\s*\?\s*[^:]+:\s*reserved', t):
            bad.append('%s falls back to a reserved height' % os.path.relpath(p, app))
    if bad:
        return [('G4', False, '; '.join(bad))]
    return [('G4', True, 'banner takes no height with no ad (%s)' % ', '.join(os.path.relpath(p, app) for p in files))]


def check_locales(app, files):
    tables = find_locale_tables(files)
    if not tables:
        return [('G5', False, 'no string table with tr and ar found')]
    path, text = next(iter(tables.items()))
    ar, tr = table_block(text, 'ar'), table_block(text, 'tr')
    problems = []
    # Language names in a language picker are not a leak.
    LANG_NAMES = {'العربية', 'Türkçe', 'English', 'Türkçe (Türkiye)'}
    turk_words = [w for w in re.findall(r"'([^']{2,60})'", ar)
                  if any(c in TURKISH_CHARS for c in w) and w not in LANG_NAMES]
    if turk_words:
        problems.append('Turkish in the ar table: %s' % ', '.join(sorted(set(turk_words))[:4]))
    ar_in_tr = [w for w in re.findall(r"'([^']{2,60})'", tr)
                if ARABIC_RE.search(w) and w not in LANG_NAMES]
    if ar_in_tr:
        problems.append('Arabic in the tr table: %s' % ', '.join(sorted(set(ar_in_tr))[:3]))
    leaks = []
    for p in files:
        if p == path:
            continue
        # Data files (question banks, topic names, category titles) are Turkish
        # by design and the app discloses that in its language note. This rule
        # is about UI chrome, so it only looks outside the data directories.
        rel = os.path.relpath(p, app)
        if rel.startswith(os.path.join('lib', 'core', 'data')) or rel.startswith(os.path.join('lib', 'data')):
            continue
        t = read(p)
        for m in re.finditer(r"'([^'\n]{3,80})'", t):
            lit = m.group(1)
            if ARABIC_RE.search(lit):
                leaks.append('%s: Arabic literal' % os.path.relpath(p, app))
                break
            if any(c in TURKISH_CHARS for c in lit) and 'context.tr' not in t[max(0, m.start() - 30):m.start()]:
                leaks.append('%s: Turkish literal "%s"' % (os.path.relpath(p, app), lit))
                break
    if leaks:
        problems.append('; '.join(leaks[:4]))
    return [('G5', not problems, '; '.join(problems) if problems else 'no cross-locale literal found')]


def check_topic_labels(app, files):
    """G8: every topic name rendered on screen needs an Arabic label.

    Topic names are labels, so they must not stay Turkish in Arabic mode. The
    question stems, options and explanations are exam content and may stay
    Turkish. This lists what is missing instead of passing it silently.
    """
    data = [p for p in files if p.endswith('topics.dart')]
    if not data:
        return [('G8', None, 'no topics.dart, app has no topic tracker')]
    t = read(data[0])
    names = set(re.findall(r"TopicRule\('([^']+)'", t))
    gen = re.search(r"const _general = '([^']+)'", t)
    if gen:
        names.add(gen.group(1))
    mapm = re.search(r"topicNamesAr\s*=\s*\{(.*?)\n\};", t, re.S)
    have = set(re.findall(r"'([^']+)'\s*:", mapm.group(1))) if mapm else set()
    missing = sorted(names - have)
    if missing:
        return [('G8', False, '%d topic names have no Arabic label: %s'
                 % (len(missing), ', '.join(missing[:6])))]
    return [('G8', True, 'all %d topic names have an Arabic label' % len(names))]


def check_ads(app, files):
    main = [read(p) for p in files if os.path.basename(p) == 'main.dart']
    ads = [read(p) for p in files if 'fullscreen_ads' in os.path.basename(p)]
    if not ads:
        return [('G6', False, 'no fullscreen_ads.dart')]
    a, m = ads[0], (main[0] if main else '')
    fg = ('preloadAppOpen' in m) or ('FullScreenAds.start' in m)
    cap = '_underCap' in a
    show = 'showRewarded' in a
    ok = fg and cap and show
    return [('G6', ok, 'foreground app-open preload=%s, capped interstitial=%s, rewarded=%s' % (fg, cap, show))]


def run(cmd, cwd):
    p = subprocess.run(cmd, cwd=cwd, shell=True, capture_output=True, text=True)
    return p.returncode, (p.stdout or '') + (p.stderr or '')


def check_build(app, skip):
    if skip:
        return [('G7', None, 'skipped (--skip-tests)')]
    rc_a, out_a = run('flutter analyze', app)
    ok_a = rc_a == 0 and 'No issues found' in out_a
    rc_t, out_t = run('flutter test', app)
    ok_t = rc_t == 0
    ok = ok_a and ok_t
    detail = 'analyze=%s test=%s' % ('clean' if ok_a else 'FAILED', 'clean' if ok_t else 'FAILED')
    return [('G7', ok, detail)]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--app-dir', required=True)
    ap.add_argument('--skip-tests', action='store_true')
    ap.add_argument('--json', action='store_true')
    args = ap.parse_args()
    app = os.path.abspath(args.app_dir)
    files = lib_files(app)
    rows = []
    rows += check_screen(app)
    rows += check_banner(app)
    rows += check_locales(app, files)
    rows += check_topic_labels(app, files)
    rows += check_ads(app, files)
    rows += check_build(app, args.skip_tests)
    failed = [r for r in rows if r[1] is False]
    if args.json:
        print(json.dumps({'app': os.path.basename(app), 'passed': len(rows) - len(failed),
                          'failed': len(failed),
                          'rows': [{'id': r[0], 'ok': r[1], 'detail': r[2]} for r in rows]}, indent=2))
    else:
        print('release gate: %s' % os.path.basename(app))
        for rid, ok, detail in rows:
            label = 'SKIP' if ok is None else ('PASS' if ok else 'FAIL')
            print('%-4s %-3s %s' % (label, rid, detail))
        print('%d/%d passed' % (len(rows) - len(failed), len(rows)))
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())

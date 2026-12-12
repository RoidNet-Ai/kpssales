#!/usr/bin/env python3
"""Stage the framed App Store screenshots where asc_publish.py expects them.

Source frames live in store/frames/apple/<lang> (1290x2796, the 6.7-inch
display type APP_IPHONE_67). asc_publish.py reads
store/ios/screenshots/<locale>/<DISPLAY_TYPE>/*.png. This copies, never
moves, so the framed assets stay the source of truth.
"""
import os
import shutil
import sys

MAP = {'tr': 'tr', 'en': 'en-US', 'ar': 'ar-SA'}
DISPLAY_TYPE = 'APP_IPHONE_67'


def main():
    total = 0
    for lang, locale in MAP.items():
        src = os.path.join('store/frames/apple', lang)
        if not os.path.isdir(src):
            print('shots: no %s, skipped' % src)
            continue
        dst = os.path.join('store/ios/screenshots', locale, DISPLAY_TYPE)
        os.makedirs(dst, exist_ok=True)
        for name in sorted(os.listdir(src)):
            if name.lower().endswith('.png'):
                shutil.copyfile(os.path.join(src, name),
                                os.path.join(dst, name))
                total += 1
        print('shots: %s -> %s' % (src, dst))
    print('shots: %d file(s) staged' % total)
    return 0


if __name__ == '__main__':
    sys.exit(main())

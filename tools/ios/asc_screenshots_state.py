#!/usr/bin/env python3
"""Read-only App Store Connect screenshot/preview state for the current version.

Auth from env only: ASC_KEY_P8, ASC_KEY_ID, ASC_ISSUER_ID, BUNDLE_ID.
Reports, per version localization: screenshot sets (display type), each
screenshot's file name/size, image dimensions and asset delivery state, and
app preview sets. Writes nothing.
"""
import json
import os
import sys
import time

import jwt
import requests

API = 'https://api.appstoreconnect.apple.com'


def token():
    now = int(time.time())
    return jwt.encode(
        {'iss': os.environ['ASC_ISSUER_ID'], 'iat': now, 'exp': now + 900,
         'aud': 'appstoreconnect-v1'},
        os.environ['ASC_KEY_P8'], algorithm='ES256',
        headers={'kid': os.environ['ASC_KEY_ID'], 'typ': 'JWT'})


def get(path, **params):
    r = requests.get(API + path,
                     headers={'Authorization': 'Bearer ' + token()},
                     params=params)
    print(path, '->', r.status_code)
    if r.status_code >= 300:
        print(r.text[:1000])
        return {}
    return r.json()


def all_pages(path, **params):
    out, url, first = [], path, True
    while url:
        if first:
            body = get(url, **params)
            first = False
        else:
            r = requests.get(url, headers={'Authorization': 'Bearer ' + token()})
            print(url, '->', r.status_code)
            body = r.json() if r.status_code < 300 else {}
        out += body.get('data', [])
        url = (body.get('links') or {}).get('next')
    return out


def main():
    bundle = os.environ['BUNDLE_ID']
    apps = all_pages('/v1/apps', **{'filter[bundleId]': bundle, 'limit': 5})
    if not apps:
        print('APP NOT FOUND for bundle', bundle)
        return 1
    app = apps[0]
    print('APP', app['id'], app['attributes'].get('bundleId'),
          app['attributes'].get('name'),
          'primaryLocale=', app['attributes'].get('primaryLocale'))

    versions = all_pages('/v1/apps/%s/appStoreVersions' % app['id'],
                         **{'filter[platform]': 'IOS', 'limit': 50})
    summary = {}
    for v in versions:
        a = v['attributes']
        print('VERSION', v['id'], a.get('versionString'),
              'state=', a.get('appStoreState'),
              'releaseType=', a.get('releaseType'),
              'created=', a.get('createdDate'))
        build = get('/v1/appStoreVersions/%s/build' % v['id']).get('data')
        if build:
            ba = build['attributes']
            print('  BUILD', build['id'], 'version=', ba.get('version'),
                  'processing=', ba.get('processingState'),
                  'uploaded=', ba.get('uploadedDate'))
        else:
            print('  BUILD none attached')

        locs = all_pages(
            '/v1/appStoreVersions/%s/appStoreVersionLocalizations' % v['id'],
            limit=50)
        vsummary = {}
        for loc in locs:
            locale = loc['attributes'].get('locale')
            print('  LOCALE', locale, loc['id'])
            sets = all_pages(
                '/v1/appStoreVersionLocalizations/%s/appScreenshotSets'
                % loc['id'], limit=50)
            lsummary = {}
            if not sets:
                print('    SCREENSHOT_SETS none')
            for s in sets:
                dtype = s['attributes'].get('screenshotDisplayType')
                shots = all_pages(
                    '/v1/appScreenshotSets/%s/appScreenshots' % s['id'],
                    limit=50)
                print('    SET', dtype, s['id'], 'count=', len(shots))
                states = []
                for shot in shots:
                    sa = shot['attributes']
                    img = sa.get('imageAsset') or {}
                    delivery = (sa.get('assetDeliveryState') or {})
                    states.append(delivery.get('state'))
                    print('      SHOT', sa.get('fileName'),
                          'size=', sa.get('fileSize'),
                          'dims=%sx%s' % (img.get('width'), img.get('height')),
                          'delivery=', delivery.get('state'),
                          'errors=', delivery.get('errors'))
                lsummary[dtype] = {'count': len(shots), 'states': states}
            previews = all_pages(
                '/v1/appStoreVersionLocalizations/%s/appPreviewSets'
                % loc['id'], limit=50)
            if not previews:
                print('    PREVIEW_SETS none')
            psum = {}
            for p in previews:
                ptype = p['attributes'].get('previewType')
                items = all_pages(
                    '/v1/appPreviewSets/%s/appPreviews' % p['id'], limit=50)
                print('    PREVIEW_SET', ptype, p['id'], 'count=', len(items))
                for item in items:
                    ia = item['attributes']
                    print('      PREVIEW', ia.get('fileName'),
                          'size=', ia.get('fileSize'),
                          'delivery=', (ia.get('assetDeliveryState') or {})
                          .get('state'))
                psum[ptype] = len(items)
            lsummary['_previews'] = psum
            vsummary[locale] = lsummary
        summary[a.get('versionString')] = {
            'state': a.get('appStoreState'), 'locales': vsummary}
    print('SUMMARY_JSON', json.dumps(summary, ensure_ascii=False, sort_keys=True))
    return 0


if __name__ == '__main__':
    sys.exit(main())

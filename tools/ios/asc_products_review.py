#!/usr/bin/env python3
"""Inspect/submit kpssales product versions without touching app version.
Modes: inspect | apply | resubmit
apply: fix product availability to all territories (never prices), try adding
product version items to the existing WAITING_FOR_REVIEW submission; if Apple
rejects that, create a separate products-only review submission and submit it.
Never cancels/withdraws the app version. Stops on Apple 429.
"""
import os, sys, time, json
import jwt, requests
MODE = sys.argv[1] if len(sys.argv) > 1 else 'inspect'
VERSION = '1.2.2'
API = 'https://api.appstoreconnect.apple.com'
BUNDLE = os.environ['BUNDLE_ID']
def token():
    now = int(time.time())
    return jwt.encode({'iss': os.environ['ASC_ISSUER_ID'], 'iat': now,
                       'exp': now + 900, 'aud': 'appstoreconnect-v1'},
                      os.environ['ASC_KEY_P8'], algorithm='ES256',
                      headers={'kid': os.environ['ASC_KEY_ID'], 'typ': 'JWT'})
def call(method, path, body=None, **params):
    h = {'Authorization': 'Bearer ' + token()}
    if body is not None: h['Content-Type'] = 'application/json'
    r = requests.request(method, API + path, headers=h, params=params or None,
                         json=body, timeout=60)
    if r.status_code == 429:
        print('RATE_LIMIT_429', method, path, r.text[:1000], flush=True); sys.exit(42)
    d = r.json() if r.content else {}
    print(method, path, '->', r.status_code, flush=True)
    if r.status_code >= 300:
        print('ERROR_BODY', json.dumps(d)[:4000], flush=True)
    return r.status_code, d
def getall(path, **params):
    out, url, p = [], path, dict(params, limit=200)
    while url:
        if url.startswith('http'):
            r = requests.get(url, headers={'Authorization': 'Bearer ' + token()}, timeout=60)
            if r.status_code == 429:
                print('RATE_LIMIT_429', url, flush=True); sys.exit(42)
            d = r.json() if r.content else {}
            print('GET next ->', r.status_code, flush=True)
            if r.status_code >= 300:
                print('ERROR_BODY', json.dumps(d)[:2000], flush=True); break
        else:
            s, d = call('GET', url, **p)
            if s >= 300: break
        out += d.get('data', [])
        url = (d.get('links') or {}).get('next')
        p = {}
    return out

def snapshot(label):
    apps = getall('/v1/apps', **{'filter[bundleId]': BUNDLE})
    app = apps[0]['id']
    print(label, 'APP', app, BUNDLE, flush=True)
    ver = None
    for v in getall(f'/v1/apps/{app}/appStoreVersions', **{'filter[platform]': 'IOS'}):
        a = v['attributes']
        print(label, 'VERSION', a.get('versionString'), a.get('appStoreState'),
              a.get('appVersionState'), a.get('releaseType'), v['id'], flush=True)
        if a.get('versionString') == VERSION: ver = v
    st, bd = call('GET', f"/v1/appStoreVersions/{ver['id']}/build")
    b = bd.get('data') or {}
    print(label, 'BUILD', b.get('id'), (b.get('attributes') or {}).get('version'),
          (b.get('attributes') or {}).get('processingState'), flush=True)
    st, rd = call('GET', f"/v1/appStoreVersions/{ver['id']}/appStoreReviewDetail")
    ra = (rd.get('data') or {}).get('attributes') or {}
    print(label, 'REVIEW_NOTES_LEN', len(ra.get('notes') or ''),
          'contactEmail set=', bool(ra.get('contactEmail')), flush=True)
    st, av = call('GET', f'/v2/appAvailabilities/{app}')
    avail_n = None
    if (av.get('data') or {}).get('id'):
        tas = getall(f"/v2/appAvailabilities/{av['data']['id']}/territoryAvailabilities",
                     include='territory')
        avail_n = sum(1 for ta in tas if (ta.get('attributes') or {}).get('available'))
        print(label, 'APP_TERRITORIES', avail_n, '/', len(tas), flush=True)
    subs = getall(f'/v1/apps/{app}/reviewSubmissions', **{'filter[platform]': 'IOS'})
    sub_items = {}
    for rs in subs:
        items = getall(f"/v1/reviewSubmissions/{rs['id']}/items", include='appStoreVersion,inAppPurchaseVersion,subscriptionVersion,subscriptionGroupVersion')
        rels = []
        for it in items:
            for rel, rv in (it.get('relationships') or {}).items():
                dd = rv.get('data') or {}
                if dd.get('id'): rels.append((rel, dd.get('type'), dd['id']))
        sub_items[rs['id']] = rels
        print(label, 'REVIEW_SUBMISSION', rs['id'], rs['attributes'].get('state'),
              'submittedDate=', rs['attributes'].get('submittedDate'),
              'items=', rels, flush=True)
    products = []  # (pid, state, rel, type, version_id, avail_kind, avail_id, avail_count)
    for g in getall(f'/v1/apps/{app}/subscriptionGroups'):
        for gv in getall(f"/v1/subscriptionGroups/{g['id']}/versions"):
            print(label, 'GROUP_VERSION', gv['id'], gv['attributes'].get('state'), flush=True)
            if gv['attributes'].get('state') not in ('APPROVED', 'REJECTED'):
                products.append(('subscription-group', gv['attributes'].get('state'),
                                 'subscriptionGroupVersion', 'subscriptionGroupVersions',
                                 gv['id'], None, None, None))
        for sub in getall(f"/v1/subscriptionGroups/{g['id']}/subscriptions"):
            pid, state = sub['attributes']['productId'], sub['attributes'].get('state')
            locs = getall(f"/v1/subscriptions/{sub['id']}/subscriptionLocalizations")
            st, shot = call('GET', f"/v1/subscriptions/{sub['id']}/appStoreReviewScreenshot")
            shot_state = (((shot.get('data') or {}).get('attributes') or {})
                          .get('assetDeliveryState') or {}).get('state')
            st, pr = call('GET', f"/v1/subscriptions/{sub['id']}/prices",
                          include='subscriptionPricePoint,territory')
            inc = {i['id']: i for i in pr.get('included', [])}
            usa = None
            for p in pr.get('data', []):
                rel = p.get('relationships', {})
                if (rel.get('territory', {}).get('data') or {}).get('id') == 'USA':
                    pp = inc.get((rel.get('subscriptionPricePoint', {}).get('data') or {}).get('id'), {})
                    usa = (pp.get('attributes') or {}).get('customerPrice')
            st, avd = call('GET', f"/v1/subscriptions/{sub['id']}/subscriptionAvailability")
            av_id = (avd.get('data') or {}).get('id')
            av_n = len(getall(f'/v1/subscriptionAvailabilities/{av_id}/availableTerritories')) if av_id else 0
            print(label, 'PRODUCT', pid, state, 'locs=', [l['attributes'].get('locale') for l in locs],
                  'reviewScreenshot=', shot_state, 'priceTerritories=', len(pr.get('data', [])),
                  'USA=', usa, 'availTerritories=', av_n, flush=True)
            for sv in getall(f"/v1/subscriptions/{sub['id']}/versions"):
                print(label, ' PRODUCT_VERSION', pid, sv['id'], sv['attributes'].get('state'), flush=True)
                if sv['attributes'].get('state') not in ('APPROVED', 'REJECTED'):
                    products.append((pid, state, 'subscriptionVersion', 'subscriptionVersions',
                                     sv['id'], 'subscriptionAvailabilities', av_id, av_n))
    for iap in getall(f'/v1/apps/{app}/inAppPurchasesV2'):
        pid, state = iap['attributes']['productId'], iap['attributes'].get('state')
        locs = getall(f"/v2/inAppPurchases/{iap['id']}/inAppPurchaseLocalizations")
        st, shot = call('GET', f"/v2/inAppPurchases/{iap['id']}/appStoreReviewScreenshot")
        shot_state = (((shot.get('data') or {}).get('attributes') or {})
                      .get('assetDeliveryState') or {}).get('state')
        st, sched = call('GET', f"/v2/inAppPurchases/{iap['id']}/iapPriceSchedule")
        sched_id = (sched.get('data') or {}).get('id')
        usa = None; manual_n = 0
        if sched_id:
            mps = getall(f'/v1/inAppPurchasePriceSchedules/{sched_id}/manualPrices',
                         include='inAppPurchasePricePoint,territory')
            manual_n = len(mps)
            # included price points are on first page response only via call; refetch page 1
            st, page = call('GET', f'/v1/inAppPurchasePriceSchedules/{sched_id}/manualPrices',
                            include='inAppPurchasePricePoint,territory')
            inc = {i['id']: i for i in page.get('included', [])}
            for p in page.get('data', []):
                rel = p.get('relationships', {})
                if (rel.get('territory', {}).get('data') or {}).get('id') == 'USA':
                    pp = inc.get((rel.get('inAppPurchasePricePoint', {}).get('data') or {}).get('id'), {})
                    usa = (pp.get('attributes') or {}).get('customerPrice')
        st, avd = call('GET', f"/v2/inAppPurchases/{iap['id']}/inAppPurchaseAvailability")
        av_id = (avd.get('data') or {}).get('id')
        av_n = len(getall(f'/v1/inAppPurchaseAvailabilities/{av_id}/availableTerritories')) if av_id else 0
        print(label, 'PRODUCT', pid, state, 'locs=', [l['attributes'].get('locale') for l in locs],
              'reviewScreenshot=', shot_state, 'priceSchedule=', sched_id,
              'manualPrices=', manual_n, 'USA=', usa, 'availTerritories=', av_n, flush=True)
        for iv in getall(f"/v2/inAppPurchases/{iap['id']}/versions"):
            print(label, ' PRODUCT_VERSION', pid, iv['id'], iv['attributes'].get('state'), flush=True)
            if iv['attributes'].get('state') not in ('APPROVED', 'REJECTED'):
                products.append((pid, state, 'inAppPurchaseVersion', 'inAppPurchaseVersions',
                                 iv['id'], 'inAppPurchaseAvailabilities', av_id, av_n))
    return app, ver, subs, sub_items, products

app, ver, subs, sub_items, products = snapshot('BEFORE')
if MODE == 'inspect':
    print('DONE inspect'); sys.exit(0)

def add_items(rs_id, items):
    ok, failed = [], []
    for pid, state, rel, typ, vid, *_ in items:
        st, d = call('POST', '/v1/reviewSubmissionItems', {'data': {
            'type': 'reviewSubmissionItems',
            'relationships': {
                'reviewSubmission': {'data': {'type': 'reviewSubmissions', 'id': rs_id}},
                rel: {'data': {'type': typ, 'id': vid}}}}})
        print('ADD_ITEM', rs_id, rel, pid, st, flush=True)
        (ok if st < 300 else failed).append(pid)
    return ok, failed

if MODE == 'resubmit':
    # Muhammad chose: cancel current submission, combine version+products+group, resubmit MANUAL.
    for rs in subs:
        state = rs['attributes'].get('state')
        if state in ('WAITING_FOR_REVIEW', 'IN_REVIEW'):
            st, d = call('PATCH', f"/v1/reviewSubmissions/{rs['id']}", {'data': {
                'type': 'reviewSubmissions', 'id': rs['id'],
                'attributes': {'canceled': True}}})
            print('CANCEL_SUBMISSION', rs['id'], state, st,
                  (d.get('data') or {}).get('attributes'), flush=True)
            if st >= 300:
                print('BLOCKER cancel failed'); snapshot('AFTER'); sys.exit(1)
    time.sleep(5)
    app, ver, subs, sub_items, products = snapshot('AFTER_CANCEL')
    draft = None
    for rs in subs:
        if rs['attributes'].get('state') == 'READY_FOR_REVIEW':
            draft = rs['id']; print('REUSE_READY_DRAFT', draft, flush=True); break
    if not draft:
        st, d = call('POST', '/v1/reviewSubmissions', {'data': {
            'type': 'reviewSubmissions', 'attributes': {'platform': 'IOS'},
            'relationships': {'app': {'data': {'type': 'apps', 'id': app}}}}})
        if st >= 300:
            print('BLOCKER cannot create combined submission'); snapshot('AFTER'); sys.exit(1)
        draft = d['data']['id']
        print('CREATED_COMBINED', draft, flush=True)
    present = {rid for _, _, rid in sub_items.get(draft, [])}
    items = [('app-version', None, 'appStoreVersion', 'appStoreVersions', ver['id'], None, None, None)] + products
    items = [it for it in items if it[4] not in present]
    print('COMBINED_TODO', [it[0] for it in items], flush=True)
    ok, failed = add_items(draft, items)
    print('COMBINED_ADD_RESULT ok=', ok, 'failed=', failed, flush=True)
    if failed:
        print('BLOCKER some combined items rejected'); snapshot('AFTER'); sys.exit(1)
    st, d = call('PATCH', f'/v1/reviewSubmissions/{draft}', {'data': {
        'type': 'reviewSubmissions', 'id': draft, 'attributes': {'submitted': True}}})
    print('SUBMIT_COMBINED', st, (d.get('data') or {}).get('attributes'), flush=True)
    snapshot('AFTER')
    sys.exit(0 if st < 300 else 1)

# 1) Availability only: all territories for products short of full count. No prices.
territories = [t['id'] for t in getall('/v1/territories')]
print('ALL_TERRITORIES', len(territories), flush=True)
for pid, state, rel, typ, vid, av_kind, av_id, av_n in products:
    if av_kind and av_id and av_n is not None and av_n < len(territories):
        st, _ = call('PATCH', f'/v1/{av_kind}/{av_id}', {'data': {
            'type': av_kind, 'id': av_id,
            'attributes': {'availableInNewTerritories': True},
            'relationships': {'availableTerritories': {
                'data': [{'type': 'territories', 'id': t} for t in territories]}}}})
        print('AVAIL_PATCH', pid, av_n, '->', len(territories), st, flush=True)

in_submission = {rid for rels in sub_items.values() for _, _, rid in rels}
todo = [p for p in products if p[4] not in in_submission]
print('TODO_ITEMS', [(p[0], p[2]) for p in todo], flush=True)
if not todo:
    print('ALL_PRODUCTS_ALREADY_IN_SUBMISSION'); snapshot('AFTER'); sys.exit(0)

# 2) Try the existing WAITING_FOR_REVIEW submission first (no withdrawal).
waiting = [rs for rs in subs if rs['attributes'].get('state') == 'WAITING_FOR_REVIEW']
added_to_waiting = []
if waiting:
    ok, failed = add_items(waiting[0]['id'], todo)
    added_to_waiting = ok
    print('WAITING_ADD_RESULT ok=', ok, 'failed=', failed, flush=True)
    todo = [p for p in todo if p[0] not in ok]
if not todo:
    print('ADDED_TO_WAITING_SUBMISSION'); snapshot('AFTER'); sys.exit(0)

# 3) Separate products-only submission.
draft = None
for rs in subs:
    if rs['attributes'].get('state') == 'READY_FOR_REVIEW':
        draft = rs['id']; print('REUSE_DRAFT', draft, flush=True); break
if not draft:
    st, d = call('POST', '/v1/reviewSubmissions', {'data': {
        'type': 'reviewSubmissions', 'attributes': {'platform': 'IOS'},
        'relationships': {'app': {'data': {'type': 'apps', 'id': app}}}}})
    if st >= 300:
        print('BLOCKER cannot create products submission'); snapshot('AFTER'); sys.exit(1)
    draft = d['data']['id']
    print('CREATED_DRAFT', draft, d['data']['attributes'], flush=True)
ok, failed = add_items(draft, todo)
print('DRAFT_ADD_RESULT ok=', ok, 'failed=', failed, flush=True)
if failed:
    print('BLOCKER some items rejected'); snapshot('AFTER'); sys.exit(1)
st, d = call('PATCH', f'/v1/reviewSubmissions/{draft}', {'data': {
    'type': 'reviewSubmissions', 'id': draft, 'attributes': {'submitted': True}}})
print('SUBMIT_PRODUCTS', st, (d.get('data') or {}).get('attributes'), flush=True)
snapshot('AFTER')
sys.exit(0 if st < 300 else 1)

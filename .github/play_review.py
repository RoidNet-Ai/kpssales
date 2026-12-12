import json, sys
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession
pkg = "com.roidnet.kpssales"
mode = sys.argv[1] if len(sys.argv) > 1 else "probe"
c = service_account.Credentials.from_service_account_file('play-sa.json', scopes=['https://www.googleapis.com/auth/androidpublisher'])
s = AuthorizedSession(c)
B = f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{pkg}'

def show(label, r):
    print(label, r.status_code, r.text[:3000], flush=True)
    try:
        return r.json()
    except Exception:
        return {}

e = s.post(B + '/edits', json={})
ed = show('EDIT_CREATE', e)
eid = ed.get('id')
if not eid:
    sys.exit(1)

# --- probe ---
show('DETAILS', s.get(B + f'/edits/{eid}/details'))
lst = show('LISTINGS', s.get(B + f'/edits/{eid}/listings'))
for l in lst.get('listings', []):
    print('LISTING', l.get('language'), 'title=', repr(l.get('title')), 'short_len=', len(l.get('shortDescription') or ''), 'full_len=', len(l.get('fullDescription') or ''), 'video=', l.get('video'))
    for img_type in ['icon', 'featureGraphic', 'phoneScreenshots', 'sevenInchScreenshots', 'tenInchScreenshots', 'tvBanner', 'tvScreenshots', 'wearScreenshots']:
        r = s.get(B + f'/edits/{eid}/listings/{l.get("language")}/{img_type}')
        try:
            n = len(r.json().get('images', []))
        except Exception:
            n = -1
        print('IMAGE', l.get('language'), img_type, r.status_code, n)
show('TRACKS', s.get(B + f'/edits/{eid}/tracks'))
show('BUNDLES', s.get(B + f'/edits/{eid}/bundles'))
show('APKS', s.get(B + f'/edits/{eid}/apks'))
show('TESTERS_INTERNAL', s.get(B + f'/edits/{eid}/testers/internal'))
# app-level endpoints that may expose declarations
show('DATA_SAFETY_GET', s.get(B + '/dataSafety'))
show('APP_DETAILS', s.get(B))

if mode != 'send':
    show('EDIT_DELETE', s.delete(B + f'/edits/{eid}'))
    print('PROBE_DONE')
    sys.exit(0)

# --- send: production release draft -> completed, validate, commit sent for review ---
tr = s.get(B + f'/edits/{eid}/tracks/production')
track = show('TRACK_PRODUCTION_BEFORE', tr)
releases = track.get('releases', [])
for rel in releases:
    if '18' in [str(v) for v in rel.get('versionCodes', [])]:
        pass  # keep draft: mandatory for first release on draft app; send via commit flag
        rel.pop('userFraction', None)
        rel.pop('countryTargeting', None)
track['releases'] = releases
show('TRACK_PRODUCTION_PUT', s.put(B + f'/edits/{eid}/tracks/production', json=track))
show('EDIT_VALIDATE', s.post(B + f'/edits/{eid}:validate', json={}))
show('EDIT_COMMIT_SENT_FOR_REVIEW', s.post(B + f'/edits/{eid}:commit', params={'changesNotSentForReview': 'false'}, json={}))
# verify fresh
e2 = s.post(B + '/edits', json={})
ed2 = show('EDIT_CREATE_VERIFY', e2)
if ed2.get('id'):
    show('TRACKS_VERIFY', s.get(B + f"/edits/{ed2['id']}/tracks"))
    show('EDIT_DELETE_VERIFY', s.delete(B + f"/edits/{ed2['id']}"))
print('SEND_DONE')

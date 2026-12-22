#!/usr/bin/env python3
"""Sweep every app on the ASC account for a manual release that never shipped.

Rule (Muhammad, 2026-12-21, all apps): NEVER set MANUAL release. Every
submission uses AFTER_APPROVAL, an in-review MANUAL version is converted where
Apple allows, and an already-MANUAL/pending-developer-release version is
released by the agent as soon as it is approved.

    python3 asc_release_sweep.py inspect
    python3 asc_release_sweep.py apply

inspect prints every app whose current version is MANUAL or waiting for a
developer release. apply releases the approved-and-waiting ones and converts
the in-review ones, then reads each back. Nothing else is touched.
"""
import json
import os
import sys
import time

import jwt
import requests

MODE = sys.argv[1] if len(sys.argv) > 1 else "inspect"
API = "https://api.appstoreconnect.apple.com"


def token():
    now = int(time.time())
    return jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 900,
         "aud": "appstoreconnect-v1"},
        os.environ["ASC_KEY_P8"], algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})


def call(method, path, body=None, **params):
    h = {"Authorization": "Bearer " + token()}
    if body is not None:
        h["Content-Type"] = "application/json"
    r = requests.request(method, API + path, headers=h, params=params,
                         json=body, timeout=60)
    if r.status_code == 429:
        print("RATE_LIMIT_429", flush=True)
        sys.exit(42)
    data = r.json() if r.content else {}
    if r.status_code >= 300:
        print("HTTP", r.status_code, method, path, json.dumps(data)[:800], flush=True)
    return r.status_code, data


def getall(path, **params):
    out, url = [], API + path
    while url:
        h = {"Authorization": "Bearer " + token()}
        r = requests.get(url, headers=h, params=params, timeout=60)
        if r.status_code != 200:
            print("HTTP", r.status_code, url, r.text[:500], flush=True)
            break
        d = r.json()
        out.extend(d.get("data", []))
        url = (d.get("links") or {}).get("next")
        params = None
    return out


def main():
    apps = getall("/v1/apps", limit=200, **{"fields[apps]": "name,bundleId,sku"})
    print("apps_on_account", len(apps), flush=True)
    found = []
    for a in apps:
        aid, name = a["id"], a["attributes"].get("name", "")
        bundle = a["attributes"].get("bundleId", "")
        vers = getall("/v1/apps/%s/appStoreVersions" % aid, limit=50,
                      **{"fields[appStoreVersions]": "versionString,appStoreState,releaseType,platform,createdDate"})
        for v in vers:
            at = v["attributes"]
            state = at.get("appStoreState")
            rel = at.get("releaseType")
            manual = rel == "MANUAL"
            inreview = state in ("WAITING_FOR_REVIEW", "IN_REVIEW", "PREPARE_FOR_SUBMISSION") and manual
            if not (manual or state == "PENDING_DEVELOPER_RELEASE"):
                continue
            row = {"app": name, "bundle": bundle, "version": at.get("versionString"),
                   "platform": at.get("platform"), "state": state, "releaseType": rel,
                   "versionId": v["id"], "appId": aid,
                   "action": ("release" if state == "PENDING_DEVELOPER_RELEASE"
                              else "convert" if inreview else "none")}
            found.append(row)
    print(json.dumps(found, indent=1), flush=True)
    print("manual_or_waiting", len(found), flush=True)
    if MODE != "apply":
        return
    for row in found:
        if row["action"] == "release":
            code, d = call("POST", "/v1/appStoreVersionReleaseRequests",
                           {"data": {"type": "appStoreVersionReleaseRequests",
                                     "relationships": {"appStoreVersion": {
                                         "data": {"type": "appStoreVersions",
                                                  "id": row["versionId"]}}}}})
        elif row["action"] == "convert":
            code, d = call("PATCH", "/v1/appStoreVersions/" + row["versionId"],
                           {"data": {"type": "appStoreVersions", "id": row["versionId"],
                                     "attributes": {"releaseType": "AFTER_APPROVAL"}}})
        else:
            continue
        code2, d2 = call("GET", "/v1/appStoreVersions/" + row["versionId"],
                         **{"fields[appStoreVersions]": "versionString,appStoreState,releaseType"})
        at = (d2.get("data") or {}).get("attributes", {})
        print("RESULT", json.dumps({"app": row["app"], "version": row["version"],
                                    "action": row["action"], "http": code,
                                    "state_now": at.get("appStoreState"),
                                    "releaseType_now": at.get("releaseType")}), flush=True)


if __name__ == "__main__":
    main()

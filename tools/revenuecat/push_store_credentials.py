#!/usr/bin/env python3
"""Push store credentials from CI secrets into RevenueCat (values never logged)."""
import json, os, sys, urllib.request, urllib.error

API = "https://api.revenuecat.com/v2"
PROJECT = os.environ.get("RC_PROJECT_ID", "proj33f1397c")
IOS_APP = os.environ.get("RC_IOS_APP_ID", "app087a82bb7d")
ANDROID_APP = os.environ.get("RC_ANDROID_APP_ID", "app0406d4d600")

def env(name, required=True):
    v = os.environ.get(name, "").strip()
    if required and not v:
        raise SystemExit("missing env " + name)
    return v

def call(method, path, body=None):
    req = urllib.request.Request(API + path, method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={"Authorization": "Bearer " + env("REVENUECAT_DEV_KEY"),
                 "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.status, json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read() or b"{}")

def flags():
    st, body = call("GET", "/projects/%s/apps" % PROJECT)
    out = {}
    for a in body.get("items", []):
        if a["type"] == "app_store":
            s = a.get("app_store", {})
            out["ios"] = {k: s.get(k) for k in (
                "app_store_connect_api_key_configured",
                "subscription_key_configured",
                "app_store_connect_vendor_number")}
        if a["type"] == "play_store":
            out["android"] = {"play_service_account_credentials_configured":
                a.get("play_store", {}).get(
                    "play_service_account_credentials_configured")}
    print("flags", st, json.dumps(out))
    return out

def main():
    before = flags()
    app_store = {
        "bundle_id": "com.roidnet.kpssales",
        "app_store_connect_api_key": env("ASC_KEY_P8"),
        "app_store_connect_api_key_id": env("ASC_KEY_ID"),
        "app_store_connect_api_key_issuer": env("ASC_ISSUER_ID"),
        "subscription_private_key": env("ASC_SUBSCRIPTION_KEY_P8"),
        "subscription_key_id": env("ASC_SUBSCRIPTION_KEY_ID"),
        "subscription_key_issuer": env("ASC_SUBSCRIPTION_ISSUER_ID"),
    }
    vendor = env("ASC_VENDOR_NUMBER", required=False)
    if vendor:
        app_store["app_store_connect_vendor_number"] = vendor
    st, body = call("POST", "/projects/%s/apps/%s" % (PROJECT, IOS_APP),
                    {"app_store": app_store})
    print("update ios app", st, body.get("type"), body.get("id"),
          "" if st < 300 else json.dumps(body)[:800])
    if st >= 300:
        return 1
    after = flags()
    ok = (after.get("ios", {}).get("app_store_connect_api_key_configured")
          and after.get("ios", {}).get("subscription_key_configured"))
    print("RESULT", "OK" if ok else "FLAGS STILL FALSE")
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())

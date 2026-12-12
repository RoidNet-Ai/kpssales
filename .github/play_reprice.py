#!/usr/bin/env python3
"""Reprice Play products to competitor-study USD targets, all regions.

Uses pricing:convertRegionPrices for local prices, patches subscription
base-plan regional configs and one-time-product purchase options.
Modes: inspect (print US/TR prices) | apply.
"""
import json, sys
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession

PKG = "com.roidnet.kpssales"
TARGETS = {
    "com.roidnet.kpssales.pro_weekly": 1.99,
    "com.roidnet.kpssales.pro_monthly": 3.99,
    "com.roidnet.kpssales.pro_yearly": 29.99,
    "com.roidnet.kpssales.pro_yrdisc": 19.99,
    "com.roidnet.kpssales.pro_lifetime": 49.99,
    "com.roidnet.kpssales.pro_lifetime_discount": 34.99,
}
MODE = sys.argv[1] if len(sys.argv) > 1 else "inspect"
# Explicit TR store tiers from competitor study (convertRegionPrices
# overprices TRY vs local market bands).
TR_TRY = {"com.roidnet.kpssales.pro_weekly": 99.99,
          "com.roidnet.kpssales.pro_monthly": 199.99,
          "com.roidnet.kpssales.pro_yearly": 1499.99,
          "com.roidnet.kpssales.pro_yrdisc": 999.99,
          "com.roidnet.kpssales.pro_lifetime": 2499.99,
          "com.roidnet.kpssales.pro_lifetime_discount": 1749.99}

def tr_money(v):
    units = int(v); nanos = int(round((v - units) * 1e9))
    return {"currencyCode": "TRY", "units": str(units), "nanos": nanos}
c = service_account.Credentials.from_service_account_file(
    "play-sa.json", scopes=["https://www.googleapis.com/auth/androidpublisher"])
s = AuthorizedSession(c)
B = "https://androidpublisher.googleapis.com/androidpublisher/v3/applications/" + PKG

def money(v):
    units = int(v); nanos = int(round((v - units) * 1e9))
    return {"currencyCode": "USD", "units": str(units), "nanos": nanos}

def fmt(p):
    if not p: return None
    return "%s %s.%09d" % (p.get("currencyCode"), p.get("units", "0"),
                           p.get("nanos", 0))

def converted(usd):
    r = s.post(B + "/pricing:convertRegionPrices", json={"price": money(usd)})
    print("convert", usd, r.status_code)
    d = r.json()
    out = {k: v["price"] for k, v in d.get("convertedRegionPrices", {}).items()}
    return out, d.get("convertedOtherRegionsPrice", {}).get("price")

subs = s.get(B + "/subscriptions").json().get("subscriptions", [])
for sub in subs:
    pid = sub["productId"]
    if pid not in TARGETS: continue
    for bp in sub.get("basePlans", []):
        for rc in bp.get("regionalConfigs", []):
            if rc["regionCode"] in ("US", "TR"):
                print(pid, bp["basePlanId"], rc["regionCode"],
                      fmt(rc.get("price")), "-> target USD", TARGETS[pid])
    if MODE == "apply":
        conv, other = converted(TARGETS[pid])
        for bp in sub.get("basePlans", []):
            for rc in bp.get("regionalConfigs", []):
                p = (tr_money(TR_TRY[pid]) if rc["regionCode"] == "TR"
                     else conv.get(rc["regionCode"]) or other)
                if p: rc["price"] = p
        r = s.patch(B + "/subscriptions/" + pid,
                    params={"updateMask": "basePlans",
                            "regionsVersion.version": "2026/01"},
                    json=sub)
        print("patch sub", pid, r.status_code, r.text[:300] if r.status_code >= 300 else "")

otps = s.get(B + "/oneTimeProducts").json().get("oneTimeProducts", [])
for otp in otps:
    pid = otp["productId"]
    if pid not in TARGETS: continue
    for po in otp.get("purchaseOptions", []):
        for rc in po.get("regionalPricingAndAvailabilityConfigs", []):
            if rc["regionCode"] in ("US", "TR"):
                print(pid, po.get("purchaseOptionId"), rc["regionCode"],
                      fmt(rc.get("price")), "-> target USD", TARGETS[pid])
    if MODE == "apply":
        conv, other = converted(TARGETS[pid])
        for po in otp.get("purchaseOptions", []):
            for rc in po.get("regionalPricingAndAvailabilityConfigs", []):
                p = (tr_money(TR_TRY[pid]) if rc["regionCode"] == "TR"
                     else conv.get(rc["regionCode"]) or other)
                if p: rc["price"] = p
        for params in ({"updateMask": "purchaseOptions"},
                       {"updateMask": "purchaseOptions",
                        "regionsVersion.version": "2026/01"},
                       {"updateMask": "purchaseOptions.regionalPricingAndAvailabilityConfigs"}):
            r = s.patch(B + "/onetimeproducts/" + pid, params=params, json=otp)
            print("patch otp", pid, params, r.status_code,
                  r.text[:200] if r.status_code >= 300 else "")
            if r.status_code < 300:
                break
print("done", MODE)

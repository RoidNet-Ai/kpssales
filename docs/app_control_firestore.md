# Firestore `config/app_control`: content for this app (NOT written yet)

The app reads the shared document `config/app_control` in Firebase project `roidnet-ai`. Nothing has been written to it. The document is shared by all apps, so add this app under its own package key only, after the owner approves.

Resolution order the app uses: package-keyed map (`com_roidnet_kpssales`, `com.roidnet.kpssales`, or `kpssales`), then `android`/`ios` map, then root fields.

Suggested content to merge (first release, no update prompt):

```json
{
  "com_roidnet_kpssales": {
    "latest_version": "1.0.0",
    "min_version": "",
    "force_update": false,
    "update_title_tr": "Yeni sürüm var",
    "update_msg_tr": "Yeni bir sürüm yayınlandı. Güncellemek için mağazayı aç.",
    "store_url_android": "https://play.google.com/store/apps/details?id=com.roidnet.kpssales",
    "store_url_ios": ""
  }
}
```

Rules in the app: a mandatory update happens only when `force_update` is true or `min_version` is set and higher than the installed version; `force_update: false` always wins. `min_version` stays empty by default. The check runs from the home shell after the first frame.
Note: Firestore security rules must allow reads of `config/app_control` for unauthenticated clients, or the check silently does nothing (errors are caught).

"""Yüklenen derlemeyi App Store Connect'teki düzenlenebilir sürüme bağlar.

Apple derlemeyi işleyene (VALID) kadar bekler (en çok 40 dk), sonra APP_VERSION sürümüne BUILD_NUMBER
derlemesini seçer. Şifreleme sorusu (ITSAppUsesNonExemptEncryption = NO) Info.plist'te yanıtlıdır.
İncelemeye GÖNDERMEZ.

Ortam: APP_STORE_APP_ID, APP_VERSION, BUILD_NUMBER ve App Store Connect API anahtarı (next_version.py ile aynı).
"""

import os
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from next_version import API, EDITABLE, token  # noqa: E402


def call(method, path, body=None, params=None):
    import requests

    url = path if path.startswith("http") else API + path
    for attempt in range(5):
        r = requests.request(method, url, params=params, json=body,
                             headers={"Authorization": f"Bearer {token()}"}, timeout=60)
        if r.status_code == 429 or r.status_code >= 500:
            time.sleep(3 + attempt * 4)
            continue
        if r.status_code >= 300:
            raise SystemExit(f"::error::{method} {path}: {r.status_code} {r.text[:500]}")
        return r.json() if r.text else {}
    raise SystemExit(f"::error::{method} {path}: {r.status_code}")


def latest():
    """App Store Connect'e en son yüklenen derleme: "sürüm numara"."""
    j = call("GET", "/v1/builds", params={"filter[app]": os.environ["APP_STORE_APP_ID"], "sort": "-uploadedDate",
                                          "include": "preReleaseVersion", "limit": 1})
    if not j.get("data"):
        raise SystemExit("::error::App Store Connect'te derleme yok (yeni yüklendiyse birkaç dakika sonra dene).")
    print(j["included"][0]["attributes"]["version"], j["data"][0]["attributes"]["version"])


def main():
    app, ver, num = os.environ["APP_STORE_APP_ID"], os.environ["APP_VERSION"], os.environ["BUILD_NUMBER"]
    build = None
    for _ in range(80):
        data = call("GET", "/v1/builds", params={"filter[app]": app, "filter[version]": num,
                                                  "filter[preReleaseVersion.version]": ver, "limit": 5}).get("data", [])
        states = [b["attributes"]["processingState"] for b in data]
        if any(s in ("FAILED", "INVALID") for s in states):
            raise SystemExit(f"::error::Apple derlemeyi reddetti: {states}. App Store Connect'teki e-postaya bak.")
        valid = [b for b in data if b["attributes"]["processingState"] == "VALID"]
        if valid:
            build = valid[0]
            break
        print(f"  Apple derlemeyi işliyor: {ver} ({num}) {states or 'henüz görünmüyor'}", flush=True)
        time.sleep(30)
    if build is None:
        print(f"::warning::{ver} ({num}) 40 dakikada işlenmedi; derlemeyi App Store Connect'te elle seç.")
        return

    versions = call("GET", f"/v1/apps/{app}/appStoreVersions", params={"filter[platform]": "IOS", "limit": 50})["data"]
    editable = [v for v in versions
                if (v["attributes"].get("appStoreState") or v["attributes"].get("appVersionState")) in EDITABLE]
    if not editable:
        print("::warning::Düzenlenebilir sürüm yok (incelemede olabilir); derleme bağlanmadı.")
        return
    v = editable[0]
    if v["attributes"]["versionString"] != ver:
        call("PATCH", f"/v1/appStoreVersions/{v['id']}",
             {"data": {"type": "appStoreVersions", "id": v["id"], "attributes": {"versionString": ver}}})
    call("PATCH", f"/v1/appStoreVersions/{v['id']}/relationships/build", {"data": {"type": "builds", "id": build["id"]}})
    print(f"Sürüm {ver} -> derleme {num} bağlandı. İncelemeye göndermek App Store Connect'te.")


if __name__ == "__main__":
    latest() if sys.argv[1:] == ["son"] else main()

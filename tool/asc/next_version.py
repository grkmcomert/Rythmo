"""App Store Connect'e yüklenecek sürüm numarasını bulur.

Kural: App Store Connect'te çıkmış (incelemeye gönderilmiş, onaylanmış ya da yayınlanmış) en yüksek
iOS sürümünün son hanesi 1 artırılır: 1.0.4 -> 1.0.5. Hiç çıkmış sürüm yoksa 1.0.1.

Henüz gönderilmemiş, düzenlenebilir bir sürüm (ör. "Gönderime hazırlanıyor" ya da reddedilmiş) sayılmaz:
Apple aynı anda tek düzenlenebilir sürüme izin verir. Yeni yüklemeler o sürüme, numarası bu kurala göre
güncellenerek gider; böylece gönderilmeden yapılan her yükleme yeni bir derleme numarasıyla aynı sürüme düşer.

Kullanım:  python3 tool/asc/next_version.py            sürümü yazdırır; GitHub Actions'ta çıktıya version ve
                                                     first_release (uygulama hiç yayınlanmadıysa true) yazar
Ortam:     APP_STORE_APP_ID, APP_STORE_CONNECT_ISSUER_ID, APP_STORE_CONNECT_KEY_IDENTIFIER, APP_STORE_CONNECT_PRIVATE_KEY
"""

import os
import re
import sys
import time

API = "https://api.appstoreconnect.apple.com"
FIRST = "1.0.1"

# Apple'ın "henüz gönderilmedi, düzenlenebilir" saydığı durumlar.
EDITABLE = {"PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED", "INVALID_BINARY"}
# Bu durumlardan biri varsa uygulama en az bir kez yayınlanmıştır: "Bu sürümde neler var" alanı yazılabilir.
RELEASED = {"READY_FOR_SALE", "READY_FOR_DISTRIBUTION", "REPLACED_WITH_NEW_VERSION", "REMOVED_FROM_SALE",
            "DEVELOPER_REMOVED_FROM_SALE", "ACCEPTED"}


def private_key() -> str:
    # Codemagic bağlantısı anahtarı '@file:yol' ya da '@env:AD' biçiminde de verebilir.
    raw = os.environ["APP_STORE_CONNECT_PRIVATE_KEY"].strip()
    if raw.startswith("@file:"):
        raw = open(os.path.expanduser(raw[6:]), encoding="utf-8").read()
    elif raw.startswith("@env:"):
        raw = os.environ[raw[5:]]
    raw = raw.strip().strip('"').replace("\\n", "\n")
    body = re.sub(r"-----(BEGIN|END)[A-Z ]*-----", "", raw)
    body = re.sub(r"\s+", "", body)
    lines = "\n".join(body[i:i + 64] for i in range(0, len(body), 64))
    return f"-----BEGIN PRIVATE KEY-----\n{lines}\n-----END PRIVATE KEY-----\n"


def token() -> str:
    import jwt

    now = int(time.time())
    return jwt.encode(
        {"iss": os.environ["APP_STORE_CONNECT_ISSUER_ID"], "iat": now, "exp": now + 900, "aud": "appstoreconnect-v1"},
        private_key(),
        algorithm="ES256",
        headers={"kid": os.environ["APP_STORE_CONNECT_KEY_IDENTIFIER"], "typ": "JWT"},
    )


def versions(app_id: str):
    import requests

    out, url = [], f"{API}/v1/apps/{app_id}/appStoreVersions"
    params = {"filter[platform]": "IOS", "limit": 200}
    headers = {"Authorization": f"Bearer {token()}"}
    while url:
        for attempt in range(5):
            r = requests.get(url, params=params, headers=headers, timeout=60)
            if r.status_code == 429 or r.status_code >= 500:
                time.sleep(3 + attempt * 4)
                continue
            break
        if r.status_code != 200:
            raise SystemExit(f"::error::App Store Connect sürümleri okunamadı ({r.status_code}): {r.text[:400]}")
        j = r.json()
        out += j.get("data", [])
        url, params = j.get("links", {}).get("next"), None
    return out


def as_tuple(s: str):
    parts = [int(x) for x in re.findall(r"\d+", s)][:3]
    return tuple(parts + [0] * (3 - len(parts)))


def main():
    app_id = os.environ["APP_STORE_APP_ID"]
    shipped, editable, released = [], [], False
    for v in versions(app_id):
        a = v["attributes"]
        state = a.get("appStoreState") or a.get("appVersionState") or ""
        (editable if state in EDITABLE else shipped).append((a["versionString"], state))
        released = released or state in RELEASED
    for s, st in sorted(shipped + editable, key=lambda x: as_tuple(x[0]), reverse=True):
        print(f"  {s:10} {st}", file=sys.stderr)
    if shipped:
        top = max(shipped, key=lambda x: as_tuple(x[0]))[0]
        a, b, c = as_tuple(top)
        target = f"{a}.{b}.{c + 1}"
        print(f"En son çıkan sürüm {top} -> yeni sürüm {target}", file=sys.stderr)
    else:
        target = FIRST
        print(f"Çıkmış sürüm yok -> {target}", file=sys.stderr)
    if editable:
        print(f"Düzenlenebilir sürüm {editable[0][0]} bu numaraya güncellenecek", file=sys.stderr)
    # Etiket (v1.2.1) ya da elle girilen sürüm kuralın önüne geçer.
    override = os.environ.get("VERSION_OVERRIDE", "").strip().lstrip("vV")
    if override:
        if not re.fullmatch(r"\d+\.\d+\.\d+", override):
            raise SystemExit(f"::error::Geçersiz sürüm: {override}")
        print(f"İstenen sürüm {override} kullanılıyor (kural: {target})", file=sys.stderr)
        target = override
    out = os.environ.get("GITHUB_OUTPUT")
    if out:
        with open(out, "a", encoding="utf-8") as f:
            f.write(f"version={target}\n")
            f.write(f"first_release={'false' if released else 'true'}\n")
    print(target)


if __name__ == "__main__":
    main()

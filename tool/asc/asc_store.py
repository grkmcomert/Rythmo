"""Rhythmo: App Store Connect mağaza sayfasını günceller (App Store Connect API).

fastlane/metadata/<yerel>/*.txt  -> ad, alt başlık, açıklama, anahtar kelimeler, tanıtım metni,
                                    sürüm notları, destek / pazarlama / gizlilik bağlantıları
fastlane/screenshots/<yerel>/<n>.jpg      -> 6,9" iPhone ekran görüntüleri (1290×2796, var olanların yerine)
fastlane/screenshots/<yerel>/ipad_<n>.jpg -> 13" iPad ekran görüntüleri (2048×2732, var olanların yerine)

Tekrar çalıştırılabilir: var olanı günceller, eksik dili ekler. İncelemeye GÖNDERMEZ.
Gizli değerler ortam değişkeninden okunur, ekrana yazılmaz.

Kullanım (GitHub Actions > "App Store mağaza sayfası"):
  python tool/asc/asc_store.py [adım ...]      adımlar: check info text shots  (boşsa info text shots)
  python tool/asc/asc_store.py check           yalnızca yerel dosyaları denetler, API'ye dokunmaz
  python tool/asc/asc_store.py version         pubspec sürümü App Store'daki onaylı sürümlerden büyük mü (build öncesi)
"""

import hashlib
import json
import os
import re
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
META = ROOT / "fastlane/metadata"
SHOTS = ROOT / "fastlane/screenshots"
API = "https://api.appstoreconnect.apple.com"
APP_ID = os.environ.get("APP_STORE_APP_ID", "6826685675")
# Ekran görüntüsü türü -> dosya adı kalıbı. iPad'i destekleyen uygulamada 13" iPad görselleri zorunludur.
SHOT_SETS = {
    "APP_IPHONE_67": "[0-9]*.jpg",       # 1290×2796
    "APP_IPAD_PRO_3GEN_129": "ipad_*.jpg",  # 2048×2732
}
LIMITS = {"name": 30, "subtitle": 30, "keywords": 100, "promotional_text": 170, "description": 4000, "release_notes": 4000}

_token = {"value": "", "exp": 0}


def locales():
    return sorted(p.name for p in META.iterdir() if p.is_dir())


def read(loc, key):
    f = META / loc / f"{key}.txt"
    return f.read_text(encoding="utf-8").strip() if f.exists() else ""


def shot_files(loc, pattern):
    d = SHOTS / loc
    return sorted(d.glob(pattern), key=lambda f: int(re.sub(r"\D", "", f.stem) or 0)) if d.exists() else []


def pubspec_version():
    """Mağazaya gidecek sürüm. GitHub Actions bunu APP_VERSION ile verir (tool/asc/next_version.py: son çıkan + 0.0.1)."""
    if os.environ.get("APP_VERSION"):
        return os.environ["APP_VERSION"]
    m = re.search(r"^version:\s*([0-9.]+)", (ROOT / "pubspec.yaml").read_text(encoding="utf-8"), re.M)
    return m.group(1) if m else "1.0.0"


# ── yerel denetim ──────────────────────────────────────────────


def check():
    print("\n=== Yerel denetim ===", flush=True)
    bad = 0
    for loc in locales():
        for key, mx in LIMITS.items():
            v = read(loc, key)
            if not v:
                print(f"  ! {loc}: {key} boş")
                bad += 1
            elif len(v) > mx:
                print(f"  ! {loc}: {key} {len(v)}/{mx} karakter")
                bad += 1
        counts = []
        for kind, pattern in SHOT_SETS.items():
            n = len(shot_files(loc, pattern))
            if not 1 <= n <= 10:
                print(f"  ! {loc}: {kind} {n} ekran görüntüsü (1-10 olmalı)")
                bad += 1
            counts.append(f"{kind} {n}")
        print(f"  {loc}: '{read(loc, 'name')}' · {', '.join(counts)}")
    if bad:
        raise SystemExit(f"{bad} sorun var, yükleme yapılmadı.")
    print("  tamam")


# ── API ────────────────────────────────────────────────────────


def private_key() -> str:
    """API anahtarını PEM'e çevirir. Codemagic bağlantısı anahtarı bazen satır sonları kaybolmuş,
    '\\n' kaçışlı ya da '@file:yol' / '@env:AD' biçiminde verir; hepsi kabul edilir."""
    raw = os.environ["APP_STORE_CONNECT_PRIVATE_KEY"].strip()
    if raw.startswith("@file:"):
        raw = Path(os.path.expanduser(raw[6:])).read_text(encoding="utf-8")
    elif raw.startswith("@env:"):
        raw = os.environ[raw[5:]]
    raw = raw.strip().strip('"').replace("\\n", "\n")
    body = re.sub(r"-----(BEGIN|END)[A-Z ]*-----", "", raw)
    body = re.sub(r"\s+", "", body)
    lines = "\n".join(body[i:i + 64] for i in range(0, len(body), 64))
    return f"-----BEGIN PRIVATE KEY-----\n{lines}\n-----END PRIVATE KEY-----\n"


def token() -> str:
    import jwt

    if time.time() < _token["exp"] - 60:
        return _token["value"]
    now = int(time.time())
    _token["value"] = jwt.encode(
        {"iss": os.environ["APP_STORE_CONNECT_ISSUER_ID"], "iat": now, "exp": now + 1100, "aud": "appstoreconnect-v1"},
        private_key(),
        algorithm="ES256",
        headers={"kid": os.environ["APP_STORE_CONNECT_KEY_IDENTIFIER"], "typ": "JWT"},
    )
    _token["exp"] = now + 1100
    return _token["value"]


class ApiError(Exception):
    def __init__(self, status, body):
        super().__init__(f"{status}: {body[:900]}")
        self.status = status
        self.body = body


def call(method, path, body=None, params=None, ok=(200, 201, 204)):
    import requests

    url = path if path.startswith("http") else API + path
    for attempt in range(5):
        r = requests.request(method, url, params=params, data=json.dumps(body) if body is not None else None,
                             headers={"Authorization": f"Bearer {token()}", "Content-Type": "application/json"}, timeout=90)
        if r.status_code == 429 or r.status_code >= 500:
            time.sleep(3 + attempt * 4)
            continue
        if r.status_code not in ok:
            raise ApiError(r.status_code, r.text)
        return r.json() if r.text else {}
    raise ApiError(r.status_code, r.text)


def get_all(path, params=None):
    out, url, p = [], path, dict(params or {})
    p.setdefault("limit", 200)
    while url:
        j = call("GET", url, params=p)
        out += j.get("data", [])
        url = j.get("links", {}).get("next")
        p = None
    return out


def soft(label, fn):
    try:
        return fn()
    except ApiError as e:
        print(f"  ! {label}: {e}")
        return None


def editable_app_info():
    infos = get_all(f"/v1/apps/{APP_ID}/appInfos")
    for i in infos:
        if i["attributes"].get("appStoreState") not in ("READY_FOR_DISTRIBUTION", "READY_FOR_SALE"):
            return i
    return infos[0]


EDITABLE = ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED", "INVALID_BINARY")


def editable_version():
    """Düzenlenebilir sürüm; yoksa pubspec.yaml'daki sürüm numarasıyla yenisi açılır."""
    vs = get_all(f"/v1/apps/{APP_ID}/appStoreVersions", {"filter[platform]": "IOS"})
    for v in vs:
        if v["attributes"]["appStoreState"] in EDITABLE:
            return v
    busy = [v for v in vs if v["attributes"]["appStoreState"] in ("WAITING_FOR_REVIEW", "IN_REVIEW", "READY_FOR_REVIEW")]
    if busy:
        raise SystemExit(f"Sürüm {busy[0]['attributes']['versionString']} incelemede; metinler şu an değiştirilemez.")
    ver = pubspec_version()
    print(f"  düzenlenebilir sürüm yok, {ver} açılıyor")
    return call("POST", "/v1/appStoreVersions", {"data": {"type": "appStoreVersions",
                "attributes": {"platform": "IOS", "versionString": ver},
                "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}})["data"]


def is_first_release():
    vs = get_all(f"/v1/apps/{APP_ID}/appStoreVersions", {"filter[platform]": "IOS"})
    return not any(v["attributes"]["appStoreState"] in ("READY_FOR_SALE", "READY_FOR_DISTRIBUTION", "REMOVED_FROM_SALE",
                                                        "DEVELOPER_REMOVED_FROM_SALE", "REPLACED_WITH_NEW_VERSION") for v in vs)


# ── adımlar ────────────────────────────────────────────────────

# Bu durumlardaki sürüm "kapalı" sayılır: Apple o sürüm numarasına yeni derleme yüklemeyi reddeder (hata 90062 / 90186).
CLOSED_STATES = ("READY_FOR_SALE", "READY_FOR_DISTRIBUTION", "PENDING_DEVELOPER_RELEASE", "PENDING_APPLE_RELEASE",
                 "PROCESSING_FOR_APP_STORE", "REPLACED_WITH_NEW_VERSION", "REMOVED_FROM_SALE", "DEVELOPER_REMOVED_FROM_SALE")


def _ver_tuple(s):
    return tuple(int(x) for x in re.findall(r"\d+", s))


def version_guard():
    """Derlemeden önce: pubspec sürümü, App Store'da onaylanmış en yüksek sürümden büyük olmalı.
    Değilse 11 dakikalık derleme yüklemede patlamadan burada net bir mesajla durur.
    API'ye ulaşılamazsa uyarır ama derlemeyi engellemez."""
    print("\n=== Sürüm denetimi ===", flush=True)
    ver = pubspec_version()
    try:
        vs = get_all(f"/v1/apps/{APP_ID}/appStoreVersions", {"filter[platform]": "IOS"})
    except Exception as e:  # ağ ya da yetki sorunu derlemeyi durdurmasın
        print(f"  ! App Store sürümleri okunamadı, denetim atlandı: {str(e)[:200]}")
        return
    closed = sorted(((_ver_tuple(v["attributes"]["versionString"]), v["attributes"]["versionString"])
                     for v in vs if v["attributes"]["appStoreState"] in CLOSED_STATES), reverse=True)
    if not closed:
        print(f"  onaylı sürüm yok, {ver} uygun")
        return
    top_t, top = closed[0]
    if _ver_tuple(ver) <= top_t:
        nxt = ".".join(str(x) for x in (top_t + (0, 0, 0))[:2] + ((top_t + (0, 0, 0))[2] + 1,))
        raise SystemExit(f"pubspec.yaml sürümü {ver}, ama App Store'da {top} zaten onaylı (kapalı). "
                         f"pubspec.yaml'daki version satırını en az {nxt} yap, sonra yeniden derle.")
    print(f"  tamam: pubspec {ver} > App Store'daki en yüksek onaylı sürüm {top}")



def setup_info():
    print("\n=== Ad, alt başlık, gizlilik bağlantısı ===", flush=True)
    iid = editable_app_info()["id"]
    have = {l["attributes"]["locale"]: l for l in get_all(f"/v1/appInfos/{iid}/appInfoLocalizations")}
    for loc in locales():
        attrs = {"name": read(loc, "name"), "subtitle": read(loc, "subtitle"), "privacyPolicyUrl": read(loc, "privacy_url")}
        def run(loc=loc, attrs=attrs):
            if loc in have:
                call("PATCH", f"/v1/appInfoLocalizations/{have[loc]['id']}",
                     {"data": {"type": "appInfoLocalizations", "id": have[loc]["id"], "attributes": attrs}})
            else:
                call("POST", "/v1/appInfoLocalizations", {"data": {"type": "appInfoLocalizations",
                     "attributes": {"locale": loc, **attrs},
                     "relationships": {"appInfo": {"data": {"type": "appInfos", "id": iid}}}}})
            print(f"  {loc}: {attrs['name']} / {attrs['subtitle']}")
        soft(loc, run)


def setup_text():
    print("\n=== Açıklama, anahtar kelimeler, tanıtım metni, sürüm notları ===", flush=True)
    v = editable_version()
    vid = v["id"]
    print(f"  sürüm {v['attributes']['versionString']} ({v['attributes']['appStoreState']})")
    # Mağazadaki sürüm numarası pubspec.yaml ile aynı olmalı; yoksa yeni derleme bu sayfaya bağlanamaz.
    want = pubspec_version()
    if v["attributes"]["versionString"] != want:
        if soft("sürüm numarası", lambda: call("PATCH", f"/v1/appStoreVersions/{vid}", {"data": {
                "type": "appStoreVersions", "id": vid, "attributes": {"versionString": want}}})) is not None:
            print(f"  sürüm numarası {v['attributes']['versionString']} -> {want}")
    first = is_first_release()
    have = {l["attributes"]["locale"]: l for l in get_all(f"/v1/appStoreVersions/{vid}/appStoreVersionLocalizations")}
    for loc in locales():
        attrs = {
            "description": read(loc, "description"),
            "keywords": read(loc, "keywords"),
            "promotionalText": read(loc, "promotional_text"),
            "supportUrl": read(loc, "support_url"),
            "marketingUrl": read(loc, "marketing_url"),
        }
        # İlk sürümde "Bu sürümde neler var" alanı yoktur; Apple yazılmasına izin vermez.
        if not first:
            attrs["whatsNew"] = read(loc, "release_notes")
        def run(loc=loc, attrs=attrs):
            if loc in have:
                call("PATCH", f"/v1/appStoreVersionLocalizations/{have[loc]['id']}",
                     {"data": {"type": "appStoreVersionLocalizations", "id": have[loc]["id"], "attributes": attrs}})
            else:
                have[loc] = call("POST", "/v1/appStoreVersionLocalizations", {"data": {"type": "appStoreVersionLocalizations",
                                 "attributes": {"locale": loc, **attrs},
                                 "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": vid}}}}})["data"]
            print(f"  {loc}: açıklama {len(attrs['description'])} kr, anahtar kelime {len(attrs['keywords'])} kr")
        soft(loc, run)


def upload_shot(sid, f: Path, reservation=None):
    import requests

    data = f.read_bytes()
    a = reservation or call("POST", "/v1/appScreenshots", {"data": {"type": "appScreenshots",
             "attributes": {"fileName": f.name, "fileSize": len(data)},
             "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": sid}}}}})["data"]
    for op in a["attributes"]["uploadOperations"]:
        requests.request(op["method"], op["url"], data=data[op["offset"]: op["offset"] + op["length"]],
                         headers={h["name"]: h["value"] for h in op["requestHeaders"]}, timeout=120).raise_for_status()
    call("PATCH", f"/v1/appScreenshots/{a['id']}", {"data": {"type": "appScreenshots", "id": a["id"],
         "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})


def setup_shots():
    print("\n=== Ekran görüntüleri (iPhone 6,9\" + iPad 13\") ===", flush=True)
    v = editable_version()
    have = {l["attributes"]["locale"]: l for l in get_all(f"/v1/appStoreVersions/{v['id']}/appStoreVersionLocalizations")}
    for loc in locales():
        if not any(shot_files(loc, p) for p in SHOT_SETS.values()):
            continue
        if loc not in have:
            print(f"  ! {loc}: dil sürümde yok, önce 'text' adımı çalışmalı")
            continue
        lid = have[loc]["id"]
        sets = soft(loc, lambda lid=lid: {s["attributes"]["screenshotDisplayType"]: s for s in
                    get_all(f"/v1/appStoreVersionLocalizations/{lid}/appScreenshotSets")}) or {}
        for kind, pattern in SHOT_SETS.items():
            files = shot_files(loc, pattern)
            if files and soft(f"{loc} {kind}", lambda kind=kind, files=files, lid=lid: replace_set(lid, sets, kind, files) or True):
                print(f"  {loc}: {kind} {len(files)} görüntü")


def replace_set(lid, sets, kind, files):
    """Bir dilin tek bir ekran görüntüsü setini (ör. iPad 13") verilen dosyalarla değiştirir."""
    if kind in sets:
        sid = sets[kind]["id"]
        for old in get_all(f"/v1/appScreenshotSets/{sid}/appScreenshots"):
            call("DELETE", f"/v1/appScreenshots/{old['id']}")
    else:
        sid = call("POST", "/v1/appScreenshotSets", {"data": {"type": "appScreenshotSets",
                   "attributes": {"screenshotDisplayType": kind},
                   "relationships": {"appStoreVersionLocalization": {"data": {
                       "type": "appStoreVersionLocalizations", "id": lid}}}}})["data"]["id"]
    for f in files:
        upload_shot(sid, f)


def setup_build():
    """pubspec sürümünün işlenmiş (VALID) en yeni derlemesini bekler ve düzenlenebilir sürüme bağlar."""
    print("\n=== Derleme seçimi ===", flush=True)
    ver = pubspec_version()
    want = os.environ.get("BUILD_NUMBER", "")
    for _ in range(60):
        builds = get_all("/v1/builds", {"filter[app]": APP_ID, "filter[preReleaseVersion.version]": ver,
                                        "sort": "-uploadedDate", "limit": 20})
        ok = [b for b in builds if b["attributes"]["processingState"] == "VALID" and not b["attributes"].get("expired")
              and (not want or b["attributes"]["version"] == want)]
        if ok:
            ok.sort(key=lambda b: int(b["attributes"]["version"]), reverse=True)
            b = ok[0]
            break
        print(f"  bekleniyor: {[(x['attributes']['version'], x['attributes']['processingState']) for x in builds]}", flush=True)
        time.sleep(30)
    else:
        raise SystemExit("İşlenmiş derleme yok")
    vid = editable_version()["id"]
    call("PATCH", f"/v1/appStoreVersions/{vid}/relationships/build", {"data": {"type": "builds", "id": b["id"]}})
    print(f"  sürüm {ver} -> derleme {b['attributes']['version']}")


def setup_contact():
    """İnceleme iletişim bilgisi yoksa uygulamanın önceki sürümlerinden kopyalanır (değerler yazdırılmaz)."""
    print("\n=== İnceleme bilgisi ===", flush=True)
    fields = ("contactFirstName", "contactLastName", "contactPhone", "contactEmail")
    vid = editable_version()["id"]
    rd = call("GET", f"/v1/appStoreVersions/{vid}/appStoreReviewDetail").get("data")
    if rd and all(rd["attributes"].get(f) for f in fields):
        print("  iletişim bilgisi zaten var")
        return
    src = None
    for v in get_all(f"/v1/apps/{APP_ID}/appStoreVersions", {"filter[platform]": "IOS"}):
        if v["id"] == vid:
            continue
        r = call("GET", f"/v1/appStoreVersions/{v['id']}/appStoreReviewDetail").get("data")
        if r and all(r["attributes"].get(f) for f in fields):
            src = {f: r["attributes"][f] for f in fields}
            src["notes"] = r["attributes"].get("notes") or ""
            break
    if not src:
        print("  ! kopyalanacak iletişim bilgisi bulunamadı; App Store Connect'te mevcut olan kullanılır")
        return
    attrs = {**src, "demoAccountRequired": False}
    if rd:
        call("PATCH", f"/v1/appStoreReviewDetails/{rd['id']}", {"data": {"type": "appStoreReviewDetails", "id": rd["id"], "attributes": attrs}})
    else:
        call("POST", "/v1/appStoreReviewDetails", {"data": {"type": "appStoreReviewDetails", "attributes": attrs,
             "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": vid}}}}})
    print("  iletişim bilgisi önceki sürümden kopyalandı")


def submit():
    print("\n=== İncelemeye gönderim ===", flush=True)
    v = editable_version()
    vid = v["id"]
    existing = get_all(f"/v1/apps/{APP_ID}/reviewSubmissions", {"filter[platform]": "IOS"})
    rs = next((r for r in existing if r["attributes"]["state"] == "READY_FOR_REVIEW"), None)
    if not rs:
        rs = call("POST", "/v1/reviewSubmissions", {"data": {"type": "reviewSubmissions", "attributes": {"platform": "IOS"},
                  "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}})["data"]
    soft("sürüm ekleme", lambda: call("POST", "/v1/reviewSubmissionItems", {"data": {"type": "reviewSubmissionItems",
         "relationships": {"reviewSubmission": {"data": {"type": "reviewSubmissions", "id": rs["id"]}},
                           "appStoreVersion": {"data": {"type": "appStoreVersions", "id": vid}}}}}))
    call("PATCH", f"/v1/reviewSubmissions/{rs['id']}", {"data": {"type": "reviewSubmissions", "id": rs["id"],
         "attributes": {"submitted": True}}})
    print(f"  GÖNDERİLDİ: sürüm {v['attributes']['versionString']} incelemede")


STEPS = {"version": version_guard, "check": check, "info": setup_info, "text": setup_text, "shots": setup_shots,
         "build": setup_build, "contact": setup_contact, "submit": submit}

if __name__ == "__main__":
    chosen = sys.argv[1:] or ["info", "text", "shots"]
    unknown = [s for s in chosen if s not in STEPS]
    if unknown:
        raise SystemExit(f"Bilinmeyen adım: {unknown}. Adımlar: {' '.join(STEPS)}")
    if "check" not in chosen and any(s in ("info", "text", "shots") for s in chosen):
        check()  # yerel dosyalarda sorun varsa hiçbir şey yüklenmez
    for s in chosen:
        STEPS[s]()
    print("\nBitti. İncelemeye göndermek App Store Connect'te senin onayınla yapılır.")

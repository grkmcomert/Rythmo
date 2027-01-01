"""Düzenlenebilir iOS sürümüne eksik ekran görüntülerini ekler. Tamamlanan dosyaları korur."""
import hashlib
import time
from concurrent.futures import ThreadPoolExecutor

from asc_store import APP_ID, EDITABLE, SHOT_SETS, ApiError, call, get_all, pubspec_version, shot_files, upload_shot


def manifest(locale, pattern):
    files = shot_files(locale, pattern)
    prefix = "ipad_" if pattern.startswith("ipad_") else ""
    if [f.name for f in files] != [f"{prefix}{i:02}.jpg" for i in range(1, 11)]:
        raise ValueError(f"{locale}: eksik veya beklenmeyen dosya ({pattern})")
    return {f.name: hashlib.md5(f.read_bytes()).hexdigest() for f in files}


def check_remote(rows, expected):
    names = []
    ready = True
    for row in rows:
        a = row["attributes"]
        name = a["fileName"]
        state = (a.get("assetDeliveryState") or {}).get("state")
        if name in names or name not in expected:
            raise ValueError(f"Farklı veya yinelenen görsel korunuyor: {name}")
        names.append(name)
        if state != "COMPLETE":
            ready = False
        elif (a.get("sourceFileChecksum") or "").lower() != expected[name]:
            raise ValueError(f"{name}: Apple'daki içerik farklı, üzerine yazılmadı")
    return names, ready and len(names) == len(expected)


def restore_set(lid, kind, sid, locale, pattern, expected):
    if not sid:
        sid = call("POST", "/v1/appScreenshotSets", {"data": {"type": "appScreenshotSets",
                   "attributes": {"screenshotDisplayType": kind},
                   "relationships": {"appStoreVersionLocalization": {"data": {
                       "type": "appStoreVersionLocalizations", "id": lid}}}}})["data"]["id"]
    path = f"/v1/appScreenshotSets/{sid}/appScreenshots"
    rows = get_all(path, {"limit": 10})
    present, ready = check_remote(rows, expected)
    if ready and present == list(expected):
        return
    by_name = {r["attributes"]["fileName"]: r for r in rows}
    for f in shot_files(locale, pattern):
        if f.name not in present:
            upload_shot(sid, f)
            continue
        row = by_name[f.name]
        if (row["attributes"].get("assetDeliveryState") or {}).get("state") not in ("AWAITING_UPLOAD", "FAILED"):
            continue
        # Kesilen aktarım da Apple'da bir yer tutar. Tamamlanmış dosyaya dokunma.
        url = f"/v1/appScreenshots/{row['id']}"
        reservation = call("GET", url)["data"]
        a = reservation["attributes"]
        state = a["assetDeliveryState"]["state"]
        if state not in ("AWAITING_UPLOAD", "FAILED"):
            continue
        if a["fileName"] != f.name or a["fileSize"] != f.stat().st_size or (
                a.get("sourceFileChecksum") and a["sourceFileChecksum"].lower() != expected[f.name]):
            raise ValueError(f"{f.name}: başka bir yüklemeye ait kayıt korunuyor")
        print(f"{locale} {f.name}: {state} yeniden deneniyor")
        if state == "AWAITING_UPLOAD" and a.get("uploadOperations"):
            upload_shot(sid, f, reservation)
        else:
            call("DELETE", url)
            upload_shot(sid, f)
    for attempt in range(30):
        rows = get_all(path, {"limit": 10})
        names, ready = check_remote(rows, expected)
        if any((r["attributes"].get("assetDeliveryState") or {}).get("state") == "FAILED" for r in rows):
            raise RuntimeError("Apple görseli işleyemedi")
        if ready:
            if names == list(expected):
                return
            if attempt == 0 or attempt % 5 == 0:
                ids = {r["attributes"]["fileName"]: r["id"] for r in rows}
                call("PATCH", f"/v1/appScreenshotSets/{sid}/relationships/appScreenshots",
                     {"data": [{"type": "appScreenshots", "id": ids[name]} for name in expected]})
        time.sleep(4)
    raise ValueError(f"{locale} {kind}: işlem veya sıralama tamamlanmadı")


def restore(job):
    locale, lid, kind, pattern, sid, expected = job
    for attempt in range(3):
        try:
            restore_set(lid, kind, sid, locale, pattern, expected)
            print(f"DOĞRULANDI {locale} {kind}: 10/10")
            return True
        except ValueError as exc:
            print(f"HATA {locale} {kind}: {exc}")
            return False
        except Exception as exc:
            # Yükleme URL'lerini günlüğe yazma. Tekrarda Apple'daki listeyi yeniden oku.
            print(f"{locale} {kind} deneme {attempt+1}: {exc if isinstance(exc, ApiError) else type(exc).__name__}")
            if isinstance(exc, ApiError) and exc.status in (400, 401, 403):
                break
            time.sleep(5 * (attempt + 1))
            sid = sets_for(lid).get(kind)
    return False


def sets_for(lid):
    return {s["attributes"]["screenshotDisplayType"]: s["id"] for s in
            get_all(f"/v1/appStoreVersionLocalizations/{lid}/appScreenshotSets")}


def main():
    version = pubspec_version()
    versions = get_all(f"/v1/apps/{APP_ID}/appStoreVersions", {"filter[platform]": "IOS", "limit": 50})
    matches = [v for v in versions if v["attributes"]["versionString"] == version
               and (v["attributes"].get("appStoreState") or v["attributes"].get("appVersionState")) in EDITABLE]
    if len(matches) != 1:
        raise SystemExit(f"Düzenlenebilir iOS sürümü bulunamadı: {version}")
    locs = get_all(f"/v1/appStoreVersions/{matches[0]['id']}/appStoreVersionLocalizations")
    if not locs:
        raise SystemExit("Apple dil listesi boş")
    print(f"iOS {version}: {len(locs)} dil, {len(locs) * 20} görsel")
    jobs = []
    for loc in locs:
        locale, lid = loc["attributes"]["locale"], loc["id"]
        sets = sets_for(lid)
        for kind, pattern in SHOT_SETS.items():
            jobs.append((locale, lid, kind, pattern, sets.get(kind), manifest(locale, pattern)))
    with ThreadPoolExecutor(max_workers=6) as pool:
        count = sum(pool.map(restore, jobs))
    if count != len(jobs):
        raise SystemExit(f"Eksik set var: {count}/{len(jobs)} doğrulandı")
    print(f"Apple doğrulaması tamamlandı: {len(locs)} dil, {count*10} görsel, dosya içeriği ve sıra doğru.")


if __name__ == "__main__":
    main()

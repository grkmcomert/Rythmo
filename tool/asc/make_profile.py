"""Codemagic: anahtarlıktaki dağıtım sertifikasıyla Rhythmo App Store profilini hazırlar.

Codemagic'in ios_signing adımı ekipte kayıtlı dağıtım sertifikasını (özel anahtarıyla) anahtarlığa kurar.
Bu betik o sertifikanın App Store Connect'teki karşılığını SHA-1 parmak iziyle bulur, Rhythmo için bu
sertifikayı içeren etkin bir App Store profili varsa onu, yoksa yenisini oluşturur ve profili
~/Library/MobileDevice/Provisioning Profiles altına kaydeder. Ardından `xcode-project use-profiles`.
Yeni sertifika oluşturmaz (Apple'daki dağıtım sertifikası sınırı dolu).
"""

import base64
import hashlib
import os
import re
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from asc_store import call, get_all  # noqa: E402

BUNDLE = os.environ.get("BUNDLE_ID", "com.grkmcomert.rythmo")


def main():
    out = subprocess.run(["security", "find-identity", "-v", "-p", "codesigning"], capture_output=True, text=True).stdout
    hashes = {h.upper() for h in re.findall(r"\b([0-9A-Fa-f]{40})\b", out)}
    print(f"Anahtarlıkta {len(hashes)} imzalama kimliği")
    certs = get_all("/v1/certificates", {"filter[certificateType]": "DISTRIBUTION,IOS_DISTRIBUTION"})
    mine = [c for c in certs if hashlib.sha1(base64.b64decode(c["attributes"]["certificateContent"])).hexdigest().upper() in hashes]
    if not mine:
        raise SystemExit("Anahtarlıktaki sertifika App Store Connect'te bulunamadı (ios_signing sertifikayı kurdu mu?)")
    cert = mine[0]
    print(f"Sertifika: {cert['attributes'].get('displayName') or cert['attributes'].get('name')} ({cert['id']})")

    bids = [b for b in get_all("/v1/bundleIds", {"filter[identifier]": BUNDLE}) if b["attributes"]["identifier"] == BUNDLE]
    if not bids:
        raise SystemExit(f"{BUNDLE} Bundle ID bulunamadı")
    bid = bids[0]["id"]

    profile = None
    for p in get_all(f"/v1/bundleIds/{bid}/profiles"):
        a = p["attributes"]
        if a.get("profileType") != "IOS_APP_STORE" or a.get("profileState") != "ACTIVE":
            continue
        if any(c["id"] == cert["id"] for c in get_all(f"/v1/profiles/{p['id']}/certificates")):
            profile = call("GET", f"/v1/profiles/{p['id']}")["data"]
            print(f"Var olan profil kullanılıyor: {a.get('name')}")
            break
    if profile is None:
        name = f"Rhythmo App Store {time.strftime('%Y%m%d%H%M')}"
        profile = call("POST", "/v1/profiles", {"data": {"type": "profiles",
                       "attributes": {"name": name, "profileType": "IOS_APP_STORE"},
                       "relationships": {
                           "bundleId": {"data": {"type": "bundleIds", "id": bid}},
                           "certificates": {"data": [{"type": "certificates", "id": cert["id"]}]}}}})["data"]
        print(f"Yeni profil oluşturuldu: {name}")

    a = profile["attributes"]
    target = Path.home() / "Library/MobileDevice/Provisioning Profiles"
    target.mkdir(parents=True, exist_ok=True)
    f = target / f"{a['uuid']}.mobileprovision"
    f.write_bytes(base64.b64decode(a["profileContent"]))
    print(f"Profil kaydedildi: {f}")


if __name__ == "__main__":
    main()

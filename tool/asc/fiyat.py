"""Rhythmo: bölgesel abonelik fiyatları ve win-back teklifi (App Store Connect API).

fiyat_tablosu.json içindeki "mode": "plan" yalnızca okur ve ne yapacağını yazar, "apply" uygular.
Kurallar: ABD değişmez, hiçbir ülkede zam yapılmaz, yalnızca geçerli Apple fiyat noktaları kullanılır.
Gizli değerler ortam değişkeninden okunur, ekrana yazılmaz.
"""
import json, sys, time, threading
from concurrent.futures import ThreadPoolExecutor
from datetime import date, timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
API = "https://api.appstoreconnect.apple.com"
APP = "6826685675"
T = json.loads((Path(__file__).parent / "fiyat_tablosu.json").read_text(encoding="utf8"))
APPLY = T["mode"] == "apply"
START = (date.today() + timedelta(days=2)).isoformat()  # onaylı abonelikte fiyat ancak ileri tarihle değişir
_tok, _lock, _next = [None, 0], threading.Lock(), [0.0]


def call(method, url, params=None, body=None):
    import requests
    from next_version import token
    for n in range(7):
        with _lock:
            # Apple dakikalık sınırı: istekler arası en az 0,22 sn.
            at = max(time.time(), _next[0]); _next[0] = at + .22
            if time.time() - _tok[1] > 600:
                _tok[:] = [token(), time.time()]
        time.sleep(max(0, at - time.time()))
        r = requests.request(method, url if url.startswith("http") else API + url, params=params, json=body,
                             headers={"Authorization": "Bearer " + _tok[0]}, timeout=60)
        # POST yalnızca 429'da yinelenir: 5xx'te kayıt oluşmuş olabilir.
        if r.status_code == 429 or (r.status_code >= 500 and method == "GET"):
            if r.status_code == 429: print("sınır", r.headers.get("X-Rate-Limit"), flush=True)
            time.sleep(min(60, 5 * 2 ** n))
            continue
        break
    if r.status_code >= 400:
        raise RuntimeError(f"{method} {url.split('?')[0]} {r.status_code} "
                           + "; ".join(e.get("detail", "") for e in r.json().get("errors", []))[:400])
    return r.json() if r.content else {}


def pages(url, **params):
    data, inc = [], {}
    while url:
        j = call("GET", url, params)
        data += j["data"]
        inc.update({(i["type"], i["id"]): i for i in j.get("included", [])})
        url, params = j.get("links", {}).get("next"), None
    return data, inc


def rel(o, name):
    return ((o.get("relationships", {}).get(name) or {}).get("data") or {}).get("id")


def nice(x):
    """Küçük puan = daha düzgün görünen fiyat."""
    s = f"{x:.2f}"
    if s.endswith(("9.99", "99.00", "900.00")): return 0
    if s.endswith((".99", "9.00", "90.00", "000.00", "500.00")): return 1
    if s.endswith((".49", ".90", ".95", ".00")): return 2
    return 3


def pick(points, target, below=None):
    """points: {fiyat: kimlik}. Hedefe en yakın, mümkünse düzgün görünen geçerli fiyat."""
    ok = [p for p in points if p > 0 and (below is None or p < below)]
    return min(ok, key=lambda p: abs(p / target - 1) + .03 * nice(p)) if ok else None


def target(terr, cur, usd, pid=None):
    if pid and terr in T["sabit"]:
        return T["sabit"][terr][pid]
    m = T["carpan"].get(terr)
    return usd * m * T["kur"][cur] if m and cur in T["kur"] else None


def winback(subs, final, cur, points, wins):
    """Yıllık plana, her ülkenin yeni yıllık fiyatının %10 altında 1 yıllık teklif açar; eskisini yarın bitirir."""
    pid, oid = "rythmo.yearly", "winback_year_regional"
    old = [w for p, w, _ in wins if p == pid and w["attributes"]["offerId"] != oid]
    if not any(w["attributes"]["offerId"] == oid for p, w, _ in wins):
        terr = sorted(final[pid])
        with ThreadPoolExecutor(4) as ex: list(ex.map(lambda t: points(pid, t), terr))
        pr = {t: 8.99 if t == "USA" else pick(points(pid, t), final[pid][t] * .9, below=final[pid][t]) for t in terr}
        bad = [t for t in terr if not pr[t] or pr[t] not in points(pid, t)]
        if bad: sys.exit(f"win-back fiyatı bulunamadı: {bad}")
        print("win-back yeni: " + " | ".join(f"{t} {cur[t]} {pr[t]:g}" for t in terr), flush=True)
        ids = {t: "${p-%s}" % t for t in terr}
        call("POST", "/v1/winBackOffers", body={"data": {"type": "winBackOffers", "attributes": {
            "referenceName": "Win-Back 1 yil bolgesel", "offerId": oid, "duration": "ONE_YEAR", "offerMode": "PAY_UP_FRONT",
            "periodCount": 1, "customerEligibilityPaidSubscriptionDurationInMonths": 1,
            "customerEligibilityTimeSinceLastSubscribedInMonths": {"minimum": 1, "maximum": 24},
            "startDate": START, "priority": "NORMAL", "promotionIntent": "NOT_PROMOTED"},
            "relationships": {"subscription": {"data": {"type": "subscriptions", "id": subs[pid]}},
                              "prices": {"data": [{"type": "winBackOfferPrices", "id": ids[t]} for t in terr]}}},
            "included": [{"type": "winBackOfferPrices", "id": ids[t], "relationships": {"subscriptionPricePoint": {
                "data": {"type": "subscriptionPricePoints", "id": points(pid, t)[pr[t]]}}}} for t in terr]})
        print("WIN-BACK AÇILDI", len(terr), "ülke", flush=True)
    for w in old:
        if not w["attributes"].get("endDate"):
            end = (date.today() + timedelta(days=2)).isoformat()
            call("PATCH", f"/v1/winBackOffers/{w['id']}", body={"data": {"type": "winBackOffers", "id": w["id"], "attributes": {"endDate": end}}})
            print("ESKİ WIN-BACK BİTİŞ", end)


def main():
    cur = {t["id"]: t["attributes"]["currency"] for t in pages("/v1/territories", limit=200)[0]}
    subs = {}
    for g in pages(f"/v1/apps/{APP}/subscriptionGroups", limit=50)[0]:
        for s in pages(f"/v1/subscriptionGroups/{g['id']}/subscriptions", limit=50)[0]:
            subs[s["attributes"]["productId"]] = s["id"]
            print("ürün", s["attributes"]["productId"], s["attributes"]["state"], s["attributes"]["subscriptionPeriod"])
    missing = set(T["abd"]) - set(subs)
    if missing: sys.exit(f"ürün yok: {missing}")
    today, now, final, jobs, pts, problems = date.today().isoformat(), {}, {}, [], {}, []

    def points(pid, terr):
        if (pid, terr) not in pts:
            d, _ = pages(f"/v1/subscriptions/{subs[pid]}/pricePoints", **{"filter[territory]": terr, "limit": 8000})
            pts[pid, terr] = {float(x["attributes"]["customerPrice"]): x["id"] for x in d}
        return pts[pid, terr]

    for pid, usd in T["abd"].items():
        data, inc = pages(f"/v1/subscriptions/{subs[pid]}/prices", include="territory,subscriptionPricePoint", limit=200)
        best, sched = {}, {}
        for x in data:
            a, t = x["attributes"], rel(x, "territory")
            if a.get("preserved"): continue
            if (a.get("startDate") or "") > today:
                sched[t] = float(inc[("subscriptionPricePoints", rel(x, "subscriptionPricePoint"))]["attributes"]["customerPrice"])
                continue
            if t not in best or (a.get("startDate") or "") >= best[t][0]:
                pp = inc[("subscriptionPricePoints", rel(x, "subscriptionPricePoint"))]
                best[t] = (a.get("startDate") or "", float(pp["attributes"]["customerPrice"]))
        now[pid] = {t: v[1] for t, v in best.items()}
        if now[pid].get("USA") != usd: sys.exit(f"{pid} ABD fiyatı {now[pid].get('USA')}, tabloda {usd}: durdum")
        final[pid] = dict(now[pid])
        todo = [(t, x) for t in now[pid] if t != "USA" and (x := target(t, cur[t], usd, pid)) and x < now[pid][t] * .97]
        with ThreadPoolExecutor(6) as ex: list(ex.map(lambda z: points(pid, z[0]), todo))
        for t, x in todo:
            new = pick(points(pid, t), x)
            if new and new < now[pid][t]:
                final[pid][t] = new
                if sched.get(t) != new: jobs.append((pid, t, new))
        print(pid, "KONTROL hedefle farklı:", [t for t in final[pid] if sched.get(t, now[pid][t]) != final[pid][t]],
              "zam:", [t for t in sched if sched[t] >= now[pid][t]])
        print(pid, "planlanmış", len(sched), {k: sched.get(k) for k in ("TUR", "KOR", "DEU", "IND")}, flush=True)

    # Uzun dönem daha ucuza gelmeli: haftalık < aylık < yıllık < 12 aylık.
    for t in final["rythmo.yearly"]:
        w, m, y = (final[p].get(t) for p in ("rythmo.weekly", "rythmo.monthly", "rythmo.yearly"))
        if None not in (w, m, y) and not w < m < y < 12 * m: problems.append(f"sıra bozuk {t} {w}/{m}/{y}")
    # Tanıtım teklifi yeni normal fiyattan pahalı kalmamalı.
    for pid in T["abd"]:
        d, inc = pages(f"/v1/subscriptions/{subs[pid]}/introductoryOffers", include="territory,subscriptionPricePoint", limit=200)
        for o in d:
            a, pp, t = o["attributes"], inc.get(("subscriptionPricePoints", rel(o, "subscriptionPricePoint"))), rel(o, "territory")
            if pp and (not a.get("endDate") or a["endDate"] >= today):
                v = float(pp["attributes"]["customerPrice"])
                if t in ("USA", "KOR", "TUR"): print("tanıtım", pid, t, a["offerMode"], a["duration"], v)
                if (pid, t) in {(j[0], j[1]) for j in jobs} and v >= final[pid][t]: problems.append(f"tanıtım {pid} {t} {v} >= {final[pid][t]}")

    wins = []
    for pid in T["abd"]:
        for w in pages(f"/v1/subscriptions/{subs[pid]}/winBackOffers", limit=50)[0]:
            d, inc = pages(f"/v1/winBackOffers/{w['id']}/prices", include="territory,subscriptionPricePoint", limit=200)
            pr = {rel(x, "territory"): float(inc[("subscriptionPricePoints", rel(x, "subscriptionPricePoint"))]["attributes"]["customerPrice"])
                  for x in d if rel(x, "subscriptionPricePoint")}
            print("win-back", pid, w["id"], json.dumps(w["attributes"]), {k: pr.get(k) for k in ("USA", "KOR", "TUR")}, len(pr), "ülke")
            wins.append((pid, w, pr))

    for pid in T["abd"]:
        js = [j for j in jobs if j[0] == pid]
        print(f"\n{pid}: {len(js)} ülkede iner, {len(now[pid]) - len(js)} aynı")
        print("  " + " | ".join(f"{t} {cur[t]} {now[pid][t]:g}>{n:g}" for _, t, n in sorted(js)))
    for p in problems: print("SORUN", p)
    if not APPLY or problems: return print("\nPLAN: hiçbir şey değişmedi")

    def put(j):
        pid, t, n = j
        body = {"data": {"type": "subscriptionPrices", "attributes": {"preserveCurrentPrice": False, "startDate": START},
                "relationships": {"subscription": {"data": {"type": "subscriptions", "id": subs[pid]}},
                                  "territory": {"data": {"type": "territories", "id": t}},
                                  "subscriptionPricePoint": {"data": {"type": "subscriptionPricePoints", "id": points(pid, t)[n]}}}}}
        try: call("POST", "/v1/subscriptionPrices", body=body)
        except Exception as e: return f"{pid} {t}: {e}"
    # Önce tek ülke: istek biçimi yanlışsa gerisine hiç geçilmez.
    jobs.sort(key=lambda j: j[1] != "TUR")
    print("tek deneme:", jobs[0] if jobs else "yok", flush=True)
    if jobs and (e := put(jobs[0])): sys.exit("ilk istek reddedildi, durdum: " + e)
    with ThreadPoolExecutor(4) as ex: errs = [e for e in ex.map(put, jobs[1:]) if e]
    print(f"\nUYGULANDI {len(jobs) - len(errs)}/{len(jobs)}"); [print("HATA", e) for e in errs]
    if errs: sys.exit("fiyatlarda hata var, win-back'e geçilmedi")
    winback(subs, final, cur, points, wins)


if __name__ == "__main__":
    main()

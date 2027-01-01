"""Hatalı kurulmuş eski win-back teklifini (1 aylık, kimlik 6854429872) siler; yenisi yoksa dokunmaz."""
import json, sys
import fiyat as f

OLD, NEW = ("6854429872", "winback"), "winback_year_regional"
sid = next(s["id"] for g in f.pages(f"/v1/apps/{f.APP}/subscriptionGroups", limit=50)[0]
           for s in f.pages(f"/v1/subscriptionGroups/{g['id']}/subscriptions", limit=50)[0]
           if s["attributes"]["productId"] == "rythmo.yearly")
offers = lambda: {(w["id"], w["attributes"]["offerId"]) for w in f.pages(f"/v1/subscriptions/{sid}/winBackOffers", limit=50)[0]}
before = offers()
print("önce", sorted(before))
if NEW not in {o for _, o in before}: sys.exit("yeni teklif yok, silmedim")
if OLD in before:
    f.call("DELETE", f"/v1/winBackOffers/{OLD[0]}")
    print("SİLİNDİ", OLD)
print("sonra", sorted(offers()))

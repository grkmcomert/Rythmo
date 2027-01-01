"""App Store metin ve görsellerinden Google Play mağaza paketini (fastlane/play) üretir."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'fastlane/play'
SHOTS = (1, 2, 3, 4, 5, 6, 7, 8)  # Play dil başına en çok 8 görsel alır


def fit(src, dst, w, h):
    """Kırpmadan ve ezmeden w:h oranına getirir: kenar piksellerini dışa uzatır (düz geçişli zemin)."""
    im = Image.open(src).convert('RGB')
    k = min(w / im.width, h / im.height)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    x, y = (w - im.width) // 2, (h - im.height) // 2
    out = Image.new('RGB', (w, h))
    out.paste(im, (x, y))
    r, b = x + im.width, y + im.height
    if x:
        out.paste(im.crop((0, 0, 1, im.height)).resize((x, im.height)), (0, y))
        out.paste(im.crop((im.width - 1, 0, im.width, im.height)).resize((w - r, im.height)), (r, y))
    if y:
        out.paste(im.crop((0, 0, im.width, 1)).resize((im.width, y)), (x, 0))
        out.paste(im.crop((0, im.height - 1, im.width, im.height)).resize((im.width, h - b)), (x, b))
    dst.parent.mkdir(parents=True, exist_ok=True)
    out.save(dst, quality=92)


rows = [l.split('|') for l in (ROOT / 'tool/play/texts.txt').read_text('utf-8').splitlines() if l and l[0] != '#']
stores = {p.name for p in (ROOT / 'fastlane/metadata').iterdir() if p.is_dir()}
assert {r[0] for r in rows} == stores, stores ^ {r[0] for r in rows}
jobs = []
for src, loc, short, warn in rows:
    meta, d = ROOT / 'fastlane/metadata' / src, OUT / loc
    d.mkdir(parents=True, exist_ok=True)
    # Android'de kullanım koşulları Google Play'inkidir
    text = (meta / 'description.txt').read_text('utf-8').strip()
    lines = text.replace('https://www.apple.com/legal/internet-services/itunes/dev/stdeula/', 'https://play.google.com/about/play-terms/').splitlines()
    i = next(i for i, l in enumerate(lines) if 'privacy.html' in l)
    full = '\n'.join(lines[:i] + [warn, ''] + lines[i:]).strip()
    title = (meta / 'name.txt').read_text('utf-8').strip()
    assert len(title) <= 30 and len(short) <= 80 and len(full) <= 4000, (loc, len(title), len(short), len(full))
    for name, text in (('title', title), ('short_description', short), ('full_description', full)):
        (d / f'{name}.txt').write_text(text, 'utf-8')
    (d / 'changelogs').mkdir(exist_ok=True)
    (d / 'changelogs/default.txt').write_text((meta / 'release_notes.txt').read_text('utf-8').strip(), 'utf-8')
    for n, s in enumerate(SHOTS, 1):
        shot = ROOT / 'fastlane/screenshots' / src
        jobs.append((shot / f'{s:02d}.jpg', d / f'images/phoneScreenshots/{n}.jpg', 1080, 1920))
        jobs.append((shot / f'ipad_{s:02d}.jpg', d / f'images/tenInchScreenshots/{n}.jpg', 1440, 2560))
with ThreadPoolExecutor(4) as ex:
    list(ex.map(lambda j: fit(*j), jobs))
en = OUT / 'en-US/images'
Image.open(ROOT / 'assets/icon/icon.png').convert('RGB').resize((512, 512), Image.LANCZOS).save(en / 'icon.png')
h = Image.open(ROOT / 'tanitim/store/header_3840x1646.png').convert('RGB')
cw = round(h.height * 1024 / 500)
x = round((h.width - cw) * 0.85)
h.crop((x, 0, x + cw, h.height)).resize((1024, 500), Image.LANCZOS).save(en / 'featureGraphic.png')
print(len(rows), 'dil hazır')

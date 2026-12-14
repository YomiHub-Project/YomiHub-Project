#!/usr/bin/env python3
"""YomiHub 0.7.2 – sinh mọi icon/logo theo PHƯƠNG ÁN A (chủ dự án chốt 14/12/2026 15:49).

Nguồn: Yomi-Logo/Yomi-Icon/PNG/YomiHub.png (2048², tấm trắng bo góc + huy hiệu tròn).
Phương án A:
  * Cắt riêng HUY HIỆU TRÒN (bỏ tấm trắng).
  * Android 8+ adaptive: nền = gradient màu logo (mipmap launcher_background),
    foreground = huy hiệu vừa khít vùng hiển thị 72/108 dp; monochrome giữ glyph.
  * Android 6/7 legacy (ic_launcher, launcher_icon), splash, TV, Tizen, Windows .ico/Appx,
    ảnh trong app, README: huy hiệu chiếm ~92% khung, nền trong suốt
    (bảng chuẩn "logo_sizes": Android 92%, Appx 44 ≈95%, 50 ≈96%, 150/310 ≈76%).
Ghi kèm scripts/media/icon_hashes_072.json (SHA256) và audit/audit-0.7.2/logo/LOGO_REPORT_072.md.

Dùng: python3 scripts/media/make_icons_072.py --root <gốc dự án> --logo <YomiHub.png>
"""
import argparse, hashlib, io, json, math, os, struct
from PIL import Image, ImageDraw, ImageFont

ap = argparse.ArgumentParser()
ap.add_argument('--root', required=True)
ap.add_argument('--logo', required=True)
ap.add_argument('--font', default='')
a = ap.parse_args()
ROOT = a.root
OV = os.path.join(ROOT, 'overlay')
RES = os.path.join(OV, 'android', 'app', 'src', 'main', 'res')
written = []

C_PURPLE, C_BLUE, C_TEAL = (0x5B, 0x2E, 0xC9), (0x1E, 0x6F, 0xE8), (0x0E, 0xB5, 0xC4)

# ---------- cắt huy hiệu ----------
src = Image.open(a.logo).convert('RGBA')
W = src.size[0]
px = src.load()

def dark(x, y):
    r, g, b, al = px[x, y]
    return al > 200 and r + g + b < 640

cy = W // 2
row = [x for x in range(W) if dark(x, cy)]
col = [y for y in range(W) if dark(W // 2, y)]
x0, x1, y0, y1 = row[0], row[-1], col[0], col[-1]
cx, cyy = (x0 + x1 + 1) / 2, (y0 + y1 + 1) / 2
rad = max(x1 - x0 + 1, y1 - y0 + 1) / 2 + 1  # +1 px giữ trọn viền chống răng cưa
box = (round(cx - rad), round(cyy - rad), round(cx + rad), round(cyy + rad))
badge = src.crop(box)
B = badge.size[0]
m = Image.new('L', (B * 4, B * 4), 0)
ImageDraw.Draw(m).ellipse((0, 0, B * 4 - 1, B * 4 - 1), fill=255)
m = m.resize((B, B), Image.LANCZOS)
alpha = Image.composite(badge.split()[3], Image.new('L', (B, B), 0), m)
badge.putalpha(alpha)
glyph_path = os.path.join(OV, 'assets', 'app_icons', 'icon-glyph.png')
glyph = Image.open(glyph_path).convert('RGBA') if os.path.exists(glyph_path) else None


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, 'PNG')
    written.append(path)


def square(img, size, fill):
    c = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = max(1, round(size * fill))
    r = img.resize((d, d), Image.LANCZOS)
    o = (size - d) // 2
    c.alpha_composite(r, (o, o))
    return c


def rect(img, w, h, fill_h):
    c = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = max(1, round(min(w, h) * fill_h))
    r = img.resize((d, d), Image.LANCZOS)
    c.alpha_composite(r, ((w - d) // 2, (h - d) // 2))
    return c


def gradient(w, h):
    """Chéo từ dưới-trái (teal) lên trên-phải (tím), qua xanh – giống huy hiệu."""
    g = Image.new('RGBA', (w, h))
    d = g.load()
    for y in range(h):
        for x in range(w):
            t = (x / max(1, w - 1) + (1 - y / max(1, h - 1))) / 2
            if t < 0.5:
                aa, bb, u = C_TEAL, C_BLUE, t / 0.5
            else:
                aa, bb, u = C_BLUE, C_PURPLE, (t - 0.5) / 0.5
            d[x, y] = tuple(int(aa[i] + (bb[i] - aa[i]) * u) for i in range(3)) + (255,)
    return g


def write_ico(sizes, path, fill_small=0.94, fill=0.92):
    pngs = []
    for s in sizes:
        b = io.BytesIO()
        square(badge, s, fill_small if s <= 48 else fill).save(b, 'PNG')
        pngs.append(b.getvalue())
    out = io.BytesIO()
    out.write(struct.pack('<HHH', 0, 1, len(sizes)))
    off = 6 + 16 * len(sizes)
    for s, p in zip(sizes, pngs):
        wb = 0 if s >= 256 else s
        out.write(struct.pack('<BBBBHHII', wb, wb, 0, 0, 1, 32, len(p), off))
        off += len(p)
    for p in pngs:
        out.write(p)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'wb').write(out.getvalue())
    written.append(path)


# ---------- Android ----------
dens = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0}
FG = 0.68  # đường kính huy hiệu / 108 dp (vùng hiển thị 72 dp = 0.667) – vừa khít, không lộ nền ở mặt nạ tròn
for k, f in dens.items():
    d = os.path.join(RES, f'mipmap-{k}')
    save(square(badge, int(48 * f), 0.92), os.path.join(d, 'launcher_icon.png'))
    save(square(badge, int(48 * f), 0.92), os.path.join(d, 'ic_launcher.png'))
    save(square(badge, int(108 * f), FG), os.path.join(d, 'launcher_foreground.png'))
    save(gradient(int(108 * f), int(108 * f)), os.path.join(d, 'launcher_background.png'))
    if glyph is not None:
        save(square(glyph, int(108 * f), 0.46), os.path.join(d, 'launcher_monochrome.png'))
    save(square(badge, int(200 * f), 0.92), os.path.join(RES, f'drawable-{k}', 'splash_logo.png'))
adaptive = '''<?xml version="1.0" encoding="utf-8"?>
<!-- YomiHub 0.7.2 (phương án A, chủ dự án 14/12/2026): huy hiệu tròn phủ kín vùng hiển thị,
     nền gradient màu logo (không còn tấm trắng); monochrome = biểu tượng theo chủ đề (Android 13+). -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/launcher_background" />
    <foreground android:drawable="@mipmap/launcher_foreground" />
    <monochrome android:drawable="@mipmap/launcher_monochrome" />
</adaptive-icon>
'''
for n in ('launcher_icon.xml', 'ic_launcher.xml'):
    p = os.path.join(RES, 'mipmap-anydpi-v26', n)
    open(p, 'w', encoding='utf-8', newline='\n').write(adaptive)
    written.append(p)


# ---------- TV banner (YumiHub Android TV) ----------
def banner(w, h, path):
    g = Image.new('RGBA', (w, h))
    d = g.load()
    for y in range(h):
        for x in range(w):
            t = x / max(1, w - 1)
            if t < 0.55:
                aa, bb, u = C_PURPLE, C_BLUE, t / 0.55
            else:
                aa, bb, u = C_BLUE, C_TEAL, (t - 0.55) / 0.45
            d[x, y] = tuple(int(aa[i] + (bb[i] - aa[i]) * u) for i in range(3)) + (255,)
    ls = int(h * 0.70)
    g.alpha_composite(badge.resize((ls, ls), Image.LANCZOS), (int(h * 0.12), (h - ls) // 2))
    if a.font and os.path.exists(a.font):
        font = ImageFont.truetype(a.font, int(h * 0.185))
        dr = ImageDraw.Draw(g)
        tx = h * 0.12 + ls + h * 0.04
        tw = dr.textlength('YomiHub', font=font)
        x = tx + (w - tx - tw) / 2
        dr.text((x, h / 2), 'YomiHub', font=font, fill=(255, 255, 255, 255), anchor='lm',
                stroke_width=max(1, h // 180), stroke_fill=(255, 255, 255, 255))
    save(g, path)


banner(320, 180, os.path.join(RES, 'drawable-xhdpi', 'tv_banner.png'))
banner(640, 360, os.path.join(RES, 'drawable', 'tv_banner.png'))

# ---------- ảnh trong app ----------
for n in ('icon.png', 'icon-red.png', 'icon-black.png'):
    save(square(badge, 1024, 0.92), os.path.join(OV, 'assets', 'app_icons', n))
save(square(badge, 512, 0.92), os.path.join(OV, 'assets', 'app_icons', 'yomihub_splash.png'))
save(square(badge, 1024, 1.0), os.path.join(OV, 'assets', 'app_icons', 'icon-badge.png'))

# ---------- Windows ----------
write_ico([16, 20, 24, 32, 40, 48, 64, 96, 128, 256], os.path.join(OV, 'windows', 'runner', 'resources', 'app_icon.ico'))
appx_dir = os.path.join(OV, 'windows', 'runner', 'Assets')
appx = {  # tên: (w, h, tỉ lệ hình theo cạnh ngắn)
    'Square44x44Logo': (44, 44, 0.95),
    'StoreLogo': (50, 50, 0.96),
    'Square71x71Logo': (71, 71, 0.92),
    'Square150x150Logo': (150, 150, 0.76),
    'Square310x310Logo': (310, 310, 0.76),
    'Wide310x150Logo': (310, 150, 0.80),
    'SplashScreen': (620, 300, 0.80),
}
for name, (bw, bh, fl) in appx.items():
    save(rect(badge, bw, bh, fl), os.path.join(appx_dir, f'{name}.png'))
    for sc in (100, 125, 150, 200, 400):
        sw, sh = math.ceil(bw * sc / 100), math.ceil(bh * sc / 100)
        save(rect(badge, sw, sh, fl), os.path.join(appx_dir, f'{name}.scale-{sc}.png'))
for ts in (16, 24, 32, 48, 256):
    save(square(badge, ts, 0.95), os.path.join(appx_dir, f'Square44x44Logo.targetsize-{ts}.png'))
    save(square(badge, ts, 0.95), os.path.join(appx_dir, f'Square44x44Logo.altform-unplated_targetsize-{ts}.png'))

# ---------- Tizen + README ----------
save(square(badge, 117, 0.92), os.path.join(ROOT, 'tizen', 'assets', 'icon.png'))
save(square(badge, 1024, 0.92), os.path.join(ROOT, 'tizen', 'assets', 'icon-red.png'))
save(square(badge, 1024, 0.92), os.path.join(ROOT, 'assets', 'logo', 'yomihub_logo_1024.png'))
banner(640, 360, os.path.join(ROOT, 'assets', 'logo', 'tv_banner.png'))

# ---------- băm + báo cáo đo ----------
hashes = {}
for p in written:
    rel = os.path.relpath(p, ROOT).replace(os.sep, '/')
    hashes[rel] = hashlib.sha256(open(p, 'rb').read()).hexdigest().upper()
json.dump(hashes, open(os.path.join(ROOT, 'scripts', 'media', 'icon_hashes_072.json'), 'w'), indent=1, ensure_ascii=False)


def fill_ratio(path):
    im = Image.open(path).convert('RGBA')
    bb = im.split()[3].point(lambda v: 255 if v > 16 else 0).getbbox()
    return (bb[2] - bb[0]) / im.size[0] if bb else 0, im.size


rep = ['# Logo 0.7.2 – phương án A – đo sau khi sinh', '',
       f'Nguồn `{a.logo}` {W}², huy hiệu tâm ({cx:.1f}, {cyy:.1f}) bán kính {rad:.1f} px ({2 * rad / W:.1%} cạnh ảnh gốc).', '',
       '| Tệp | Cỡ | Hình chiếm (rộng) |', '|---|---|---|']
for p in written:
    if p.endswith('.png'):
        r, sz = fill_ratio(p)
        rep.append(f'| `{os.path.relpath(p, ROOT)}` | {sz[0]}×{sz[1]} | {r:.0%} |')
os.makedirs(os.path.join(ROOT, 'audit', 'audit-0.7.2', 'logo'), exist_ok=True)
open(os.path.join(ROOT, 'audit', 'audit-0.7.2', 'logo', 'LOGO_REPORT_072.md'), 'w', encoding='utf-8').write('\n'.join(rep) + '\n')
print(f'{len(written)} tệp; huy hiệu bán kính {rad:.1f}px tại ({cx:.1f},{cyy:.1f})')

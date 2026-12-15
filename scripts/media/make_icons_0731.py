#!/usr/bin/env python3
"""YomiHub 0.7.3.1 – sinh mọi icon/logo từ ĐÚNG 2 ảnh gốc (chủ dự án 15/12/2026 15:13).

Thay phương án A (0.7.2: cắt riêng huy hiệu, bỏ tấm trắng, nền gradient tự vẽ) –
chủ dự án: "sửa lại logo thành 2 hình ảnh sau ... chứ không phải vẽ logo mới rồi xoá luôn cái nền trắng đi".

Nguồn (repo YomiHub-Project/Yomi-Logo):
  * Yomi-Icon/PNG/YomiHub.png      – 2048², tấm trắng bo góc (alpha bbox 203..1845) + huy hiệu.
  * Yomi-Icon/ICO/YomiHub_result.ico – 1 ảnh BMP 32-bit 307² (mục khai sai 51×51), tấm trắng ở 28..279.
Không vẽ lại, không cắt huy hiệu, không bỏ nền trắng: chỉ cắt sát tấm trắng (bỏ lề trong suốt)
rồi thu phóng theo bảng "logo_sizes":
  Assets 1024/512/192/128/48 phủ 100 %; Android legacy 48/72/96/144/192 phủ 92 %;
  adaptive 108 dp: nền trắng + cả tấm làm foreground, huy hiệu nằm trong vùng an toàn 66 dp;
  Appx 44 ≈95 %, 50 ≈96 %, 71 92 %, 150/310 76 %, Wide 310×150 / Splash 620×300,
  + scale-100/125/150/200/400 + targetsize-16/24/32/48/256;
  ICO 16/20/24/32 (BMP) + 40/48/64/96/128/256 (PNG) – vẽ từ ảnh trong YomiHub_result.ico
  (cỡ 256 lấy từ YomiHub.png vì ảnh ICO chỉ 251 px tấm).
Ghi scripts/media/icon_hashes_0731.json và audit/audit-0.7.3.1/logo/LOGO_REPORT_0731.md.

Dùng: python3 make_icons_0731.py --root <gốc dự án> --logo <YomiHub.png> --ico <YomiHub_result.ico> [--font <ttf>]
"""
import argparse, hashlib, io, json, math, os, struct
from PIL import Image, ImageDraw, ImageFont

ap = argparse.ArgumentParser()
ap.add_argument('--root', required=True)
ap.add_argument('--logo', required=True)
ap.add_argument('--ico', required=True)
ap.add_argument('--font', default='')
a = ap.parse_args()
ROOT = a.root
OV = os.path.join(ROOT, 'overlay')
RES = os.path.join(OV, 'android', 'app', 'src', 'main', 'res')
written = []


def tile_of(img):
    """Cắt sát phần không trong suốt rồi đệm thành hình vuông (không đổi nội dung)."""
    img = img.convert('RGBA')
    bb = img.split()[3].point(lambda v: 255 if v > 8 else 0).getbbox()
    t = img.crop(bb)
    s = max(t.size)
    c = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    c.alpha_composite(t, ((s - t.size[0]) // 2, (s - t.size[1]) // 2))
    return c, bb


# ---------- nguồn 1: PNG ----------
SRC = Image.open(a.logo).convert('RGBA')
TILE, PNG_BB = tile_of(SRC)


# ---------- nguồn 2: ICO (đọc thô vì mục khai sai kích thước) ----------
def read_ico_images(path):
    raw = open(path, 'rb').read()
    _, typ, n = struct.unpack_from('<HHH', raw, 0)
    out = []
    for i in range(n):
        w, h, cc, _, planes, bpp, size, off = struct.unpack_from('<BBBBHHII', raw, 6 + 16 * i)
        blob = raw[off:off + size]
        if blob[:8] == b'\x89PNG\r\n\x1a\n':
            out.append(Image.open(io.BytesIO(blob)).convert('RGBA'))
            continue
        hs, bw, bh2, _, bbit = struct.unpack_from('<IiiHH', blob, 0)
        bh = bh2 // 2
        if bbit != 32:
            raise SystemExit(f'ICO: chỉ hỗ trợ BMP 32-bit, gặp {bbit}')
        stride = bw * 4
        px = blob[hs:hs + stride * bh]
        im = Image.frombuffer('RGBA', (bw, bh), px, 'raw', 'BGRA', stride, -1)
        out.append(im.copy())
    return out


ico_imgs = read_ico_images(a.ico)
ICO_SRC = max(ico_imgs, key=lambda i: i.size[0])
ICO_TILE, ICO_BB = tile_of(ICO_SRC)

glyph_path = os.path.join(OV, 'assets', 'app_icons', 'icon-glyph.png')
glyph = Image.open(glyph_path).convert('RGBA') if os.path.exists(glyph_path) else None


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, 'PNG')
    written.append(path)


def square(img, size, fill, bg=None):
    c = Image.new('RGBA', (size, size), bg or (0, 0, 0, 0))
    d = max(1, round(size * fill))
    r = img.resize((d, d), Image.LANCZOS)
    o = (size - d) // 2
    c.alpha_composite(r, (o, o))
    return c


def rect(img, w, h, fill_h):
    c = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = max(1, round(min(w, h) * fill_h))
    c.alpha_composite(img.resize((d, d), Image.LANCZOS), ((w - d) // 2, (h - d) // 2))
    return c


# ---------- Windows .ico (BMP ≤32, PNG ≥40 – đúng sheet ICO) ----------
ICO_FILL = 0.92


def bmp_entry(im):
    w, h = im.size
    pix = im.transpose(Image.FLIP_TOP_BOTTOM).tobytes('raw', 'BGRA')
    mask_stride = ((w + 31) // 32) * 4
    mask = bytearray(mask_stride * h)  # AND mask: 0 = dùng alpha
    hdr = struct.pack('<IiiHHIIiiII', 40, w, h * 2, 1, 32, 0, len(pix) + len(mask), 0, 0, 0, 0)
    return hdr + pix + bytes(mask)


def write_ico(sizes, path):
    blobs = []
    for s in sizes:
        src = TILE if s > ICO_TILE.size[0] else ICO_TILE
        im = square(src, s, ICO_FILL)
        if s <= 32:
            blobs.append(bmp_entry(im))
        else:
            b = io.BytesIO(); im.save(b, 'PNG'); blobs.append(b.getvalue())
    out = io.BytesIO()
    out.write(struct.pack('<HHH', 0, 1, len(sizes)))
    off = 6 + 16 * len(sizes)
    for s, p in zip(sizes, blobs):
        wb = 0 if s >= 256 else s
        out.write(struct.pack('<BBBBHHII', wb, wb, 0, 0, 1, 32, len(p), off))
        off += len(p)
    for p in blobs:
        out.write(p)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'wb').write(out.getvalue())
    written.append(path)


# ---------- Android ----------
dens = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0}
# Huy hiệu chiếm ~83,5 % cạnh tấm trắng → tấm 73 % của 108 dp = huy hiệu ≈ 66 dp (vùng an toàn sheet).
FG = 0.73
WHITE = (255, 255, 255, 255)
for k, f in dens.items():
    d = os.path.join(RES, f'mipmap-{k}')
    save(square(TILE, int(48 * f), 0.92), os.path.join(d, 'launcher_icon.png'))
    save(square(TILE, int(48 * f), 0.92), os.path.join(d, 'ic_launcher.png'))
    save(square(TILE, int(108 * f), FG), os.path.join(d, 'launcher_foreground.png'))
    save(Image.new('RGBA', (int(108 * f), int(108 * f)), WHITE), os.path.join(d, 'launcher_background.png'))
    if glyph is not None:
        save(square(glyph, int(108 * f), 0.46), os.path.join(d, 'launcher_monochrome.png'))
    save(square(TILE, int(200 * f), 0.92), os.path.join(RES, f'drawable-{k}', 'splash_logo.png'))
adaptive = '''<?xml version="1.0" encoding="utf-8"?>
<!-- YomiHub 0.7.3.1 (chủ dự án 15/12/2026): logo gốc YomiHub.png giữ nguyên tấm trắng bo góc;
     nền trắng + cả tấm làm foreground, huy hiệu nằm trong vùng an toàn 66 dp;
     monochrome = biểu tượng theo chủ đề (Android 13+). -->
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

# ---------- TV banner: nền tối + logo gốc + chữ ----------
NAVY = (0x0E, 0x14, 0x28, 255)  # màu nền Wide/Splash trong sheet logo_sizes


def banner(w, h, path):
    g = Image.new('RGBA', (w, h), NAVY)
    ls = int(h * 0.72)
    g.alpha_composite(TILE.resize((ls, ls), Image.LANCZOS), (int(h * 0.12), (h - ls) // 2))
    if a.font and os.path.exists(a.font):
        font = ImageFont.truetype(a.font, int(h * 0.20))
        dr = ImageDraw.Draw(g)
        tx = h * 0.12 + ls + h * 0.04
        tw = dr.textlength('YomiHub', font=font)
        dr.text((tx + (w - tx - tw) / 2, h / 2), 'YomiHub', font=font, fill=WHITE, anchor='lm')
    save(g, path)


banner(320, 180, os.path.join(RES, 'drawable-xhdpi', 'tv_banner.png'))
banner(640, 360, os.path.join(RES, 'drawable', 'tv_banner.png'))

# ---------- ảnh trong app (sheet Assets: phủ 100 %, 4 góc bo trong suốt) ----------
for n in ('icon.png', 'icon-red.png', 'icon-black.png', 'icon-badge.png'):
    save(square(TILE, 1024, 1.0), os.path.join(OV, 'assets', 'app_icons', n))
save(square(TILE, 512, 1.0), os.path.join(OV, 'assets', 'app_icons', 'yomihub_splash.png'))

# ---------- Windows ----------
write_ico([16, 20, 24, 32, 40, 48, 64, 96, 128, 256], os.path.join(OV, 'windows', 'runner', 'resources', 'app_icon.ico'))
appx_dir = os.path.join(OV, 'windows', 'runner', 'Assets')
appx = {
    'Square44x44Logo': (44, 44, 0.95),
    'StoreLogo': (50, 50, 0.96),
    'Square71x71Logo': (71, 71, 0.92),
    'Square150x150Logo': (150, 150, 0.76),
    'Square310x310Logo': (310, 310, 0.76),
    'Wide310x150Logo': (310, 150, 0.76),
    'SplashScreen': (620, 300, 0.76),
}
for name, (bw, bh, fl) in appx.items():
    save(rect(TILE, bw, bh, fl), os.path.join(appx_dir, f'{name}.png'))
    for sc in (100, 125, 150, 200, 400):
        sw, sh = math.ceil(bw * sc / 100), math.ceil(bh * sc / 100)
        save(rect(TILE, sw, sh, fl), os.path.join(appx_dir, f'{name}.scale-{sc}.png'))
for ts in (16, 24, 32, 48, 256):
    save(square(TILE, ts, 0.95), os.path.join(appx_dir, f'Square44x44Logo.targetsize-{ts}.png'))
    save(square(TILE, ts, 0.95), os.path.join(appx_dir, f'Square44x44Logo.altform-unplated_targetsize-{ts}.png'))

# ---------- Tizen + README ----------
save(square(TILE, 117, 0.92), os.path.join(ROOT, 'tizen', 'assets', 'icon.png'))
save(square(TILE, 1024, 1.0), os.path.join(ROOT, 'tizen', 'assets', 'icon-red.png'))
for s in (1024, 512, 192, 128, 48):
    save(square(TILE, s, 1.0), os.path.join(ROOT, 'assets', 'logo', f'yomihub_logo_{s}.png'))
banner(640, 360, os.path.join(ROOT, 'assets', 'logo', 'tv_banner.png'))

# ---------- băm + báo cáo ----------
hashes = {}
for p in written:
    rel = os.path.relpath(p, ROOT).replace(os.sep, '/')
    hashes[rel] = hashlib.sha256(open(p, 'rb').read()).hexdigest()
json.dump(hashes, open(os.path.join(ROOT, 'scripts', 'media', 'icon_hashes_0731.json'), 'w'), indent=1, ensure_ascii=False)


def fill_ratio(path):
    im = Image.open(path).convert('RGBA')
    bb = im.split()[3].point(lambda v: 255 if v > 16 else 0).getbbox()
    return (bb[2] - bb[0]) / im.size[0] if bb else 0, im.size


rep = ['# Logo 0.7.3.1 – logo gốc giữ tấm trắng – đo sau khi sinh', '',
       f'- PNG `{os.path.basename(a.logo)}` {SRC.size[0]}², tấm trắng bbox {PNG_BB} → tấm {TILE.size[0]}².',
       f'- ICO `{os.path.basename(a.ico)}`: {len(ico_imgs)} ảnh, lớn nhất {ICO_SRC.size[0]}², tấm bbox {ICO_BB} → {ICO_TILE.size[0]}²; '
       f'app_icon.ico 16–128 vẽ từ ảnh ICO, 256 từ PNG; tấm chiếm {ICO_FILL:.0%}; 16/20/24/32 BMP, còn lại PNG.',
       f'- Adaptive Android: nền trắng, foreground = tấm {FG:.0%} của 108 dp (huy hiệu ≈ {FG * 0.835 * 108:.0f} dp).', '',
       '| Tệp | Cỡ | Hình chiếm (rộng) |', '|---|---|---|']
for p in written:
    if p.endswith('.png'):
        r, sz = fill_ratio(p)
        rep.append(f'| `{os.path.relpath(p, ROOT)}` | {sz[0]}×{sz[1]} | {r:.0%} |')
os.makedirs(os.path.join(ROOT, 'audit', 'audit-0.7.3.1', 'logo'), exist_ok=True)
open(os.path.join(ROOT, 'audit', 'audit-0.7.3.1', 'logo', 'LOGO_REPORT_0731.md'), 'w', encoding='utf-8').write('\n'.join(rep) + '\n')
print(f'{len(written)} tệp; tấm PNG {TILE.size[0]}², tấm ICO {ICO_TILE.size[0]}²')

"""Tạo tệp mẫu tự làm cho kiểm thử (không nội dung bản quyền). Dùng: python make_samples_077.py <thư mục ra>"""
import io, math, os, struct, sys, wave, zipfile
from PIL import Image, ImageDraw, ImageFont
o = sys.argv[1]; os.makedirs(o, exist_ok=True)
F = lambda n: ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf', n)
def page(t, c):
    i = Image.new('RGB', (1080, 1600), c); d = ImageDraw.Draw(i)
    d.rectangle((40, 40, 1040, 1560), outline='white', width=8)
    d.multiline_text((540, 800), t, font=F(90), fill='white', anchor='mm', align='center'); return i
C = ['#1d4e89', '#7b2d26', '#2d6a4f', '#5a189a']
P = [page(f'YomiHub Test\nTrang {k + 1} / 4', C[k]) for k in range(4)]
for ch in (1, 2):
    with zipfile.ZipFile(f'{o}/yh_test_077_ch{ch}.cbz', 'w') as z:
        for k, i in enumerate(P):
            b = io.BytesIO(); i.save(b, 'PNG'); z.writestr(f'{k + 1:03}.png', b.getvalue())
P[0].save(f'{o}/yh_test_077.pdf', save_all=True, append_images=P[1:]); P[0].save(f'{o}/yh_test_077.png')
with zipfile.ZipFile(f'{o}/yh_test_077.epub', 'w') as z:
    z.writestr('mimetype', 'application/epub+zip', zipfile.ZIP_STORED)
    z.writestr('META-INF/container.xml', '<?xml version="1.0"?><container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="c.opf" media-type="application/oebps-package+xml"/></rootfiles></container>')
    n = (1, 2, 3)
    z.writestr('c.opf', '<?xml version="1.0"?><package xmlns="http://www.idpf.org/2007/opf" version="2.0" unique-identifier="i"><metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>YomiHub Test 0.7.7</dc:title><dc:language>vi</dc:language><dc:identifier id="i">yh-077</dc:identifier></metadata><manifest><item id="ncx" href="t.ncx" media-type="application/x-dtbncx+xml"/>' + ''.join(f'<item id="c{k}" href="c{k}.xhtml" media-type="application/xhtml+xml"/>' for k in n) + '</manifest><spine toc="ncx">' + ''.join(f'<itemref idref="c{k}"/>' for k in n) + '</spine></package>')
    z.writestr('t.ncx', '<?xml version="1.0"?><ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1"><navMap>' + ''.join(f'<navPoint id="n{k}" playOrder="{k}"><navLabel><text>Chương {k}</text></navLabel><content src="c{k}.xhtml"/></navPoint>' for k in n) + '</navMap></ncx>')
    for k in n:
        z.writestr(f'c{k}.xhtml', f'<?xml version="1.0"?><html xmlns="http://www.w3.org/1999/xhtml"><head><title>Chương {k}</title></head><body><h1>Chương {k}</h1>' + '<p>Đây là đoạn chữ thử của YomiHub, dùng để kiểm cỡ chữ, giãn dòng và đọc to.</p>' * 12 + '</body></html>')
W = lambda n, s, **k: open(f'{o}/{n}', 'w', encoding='utf-8', newline='\n', **k).write(s)
W('yh_test_077.srt', ''.join(f'{k + 1}\n00:00:{k * 3:02},000 --> 00:00:{k * 3 + 2:02},500\nPhụ đề thử số {k + 1}\n\n' for k in range(10)))
W('tusach_vi_cu.csv', 'Tên bộ,Tập\nBộ thử A,1-3\nBộ thử B,2\n'); W('tusach_khong_tieu_de.csv', '"Tên bộ lạc,1-5"\n'.replace('"', '') + 'Bộ thử C,1\n')
with wave.open(f'{o}/yh_test_077.wav', 'wb') as w:
    w.setparams((1, 2, 22050, 0, 'NONE', '')); w.writeframes(b''.join(struct.pack('<h', int(9000 * math.sin(k * .1254))) for k in range(22050 * 5)))
print(*[(f, os.path.getsize(f'{o}/{f}')) for f in sorted(os.listdir(o))], sep='\n')

#!/usr/bin/env python3
"""Tạo trang Yomi-Website 0.7.4 (download + index VI/EN) từ bản 0.7.3.1 đang chạy, ghi vào audit-0.7.4/release/web_074."""
import hashlib, os, re
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
web = os.path.join(os.path.dirname(root), 'Yomi-Website')
out = os.path.join(root, 'output', '0.7.4')
dst = os.path.join(root, 'audit', 'audit-0.7.4', 'release', 'web_074')
sha = {f: hashlib.sha256(open(os.path.join(out, f), 'rb').read()).hexdigest() for f in os.listdir(out)}
size = {f: os.path.getsize(os.path.join(out, f)) for f in os.listdir(out)}
def human(n, vi):
    s = f'{n/1048576:.1f} MB' if n >= 1048576 else f'{n/1024:.1f} KB'
    return s.replace('.', ',') if vi else s
def rd(r): return open(os.path.join(web, r), encoding='utf-8', newline='').read()
def wr(r, s):
    p = os.path.join(dst, r); os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, 'w', encoding='utf-8', newline='').write(s)
def one(s, a, b):
    assert s.count(a) == 1, (s.count(a), a); return s.replace(a, b)

def download(r, vi):
    s = rd(r).replace('0.7.3.1', '0.7.4')
    s = one(s, 'v0.7.4 (15/12/2026)' if vi else 'v0.7.4 (December 15, 2026)', 'v0.7.4 (24/12/2026)' if vi else 'v0.7.4 (December 24, 2026)')
    items = s.split('<li class="dl-item">'); n = 0
    for i in range(1, len(items)):
        m = re.search(r'/releases/download/v0\.7\.4/([^"]+)"', items[i])
        if not m: print('khong phai tep tai:', re.search(r'href="([^"]+)', items[i]).group(1)); continue
        assert m.group(1) in sha, m.group(1)
        f = m.group(1); n += 1
        items[i] = re.sub(r'(<span class="dl-size">)[^<]*(</span>)', lambda x: x.group(1) + human(size[f], vi) + x.group(2), items[i], count=1)
        items[i] = re.sub(r'\b[0-9a-f]{64}\b', sha[f], items[i])
    wr(r, '<li class="dl-item">'.join(items)); return n

def block(title, date, h1, h2, a, b):
    li = lambda L: '\n'.join('        <li>' + x + '</li>' for x in L)
    return f'''        <h2 id="moi">{title} 0.7.4 <small>· {date}</small></h2>
  <div class="whatsnew-grid">
    <div class="card new">
      <h3><span>✨ {h1}</span><span class="badge">0.7.4</span></h3>
      <ul>
{li(a)}
      </ul>
    </div>
    <div class="card fix">
      <h3><span>🐛 {h2}</span><span class="badge">0.7.4</span></h3>
      <ul>
{li(b)}
      </ul>
    </div>
  </div>
'''
VI = block('Có gì mới trong', '24/12/2026', 'Cải tiến &amp; tính năng mới', 'Lỗi đã sửa', [
 '<strong>Nhanh hơn</strong>: 40 giây đầu sau khi mở app không còn khựng; trang Cập nhật không còn treo khi có nhiều chương.',
 '<strong>Giữ đúng chỗ đang xem</strong> khi đổi máy chủ hoặc khi phim lỗi giữa chừng. YouTube bị ngắt thì mở tiếp bằng trang YouTube, đúng giây đang xem.',
 '<strong>Shader</strong>: app hỏi "Giữ shader này?" và tự tắt sau 10 giây nếu không trả lời.',
 '<strong>Android TV</strong>: viền tiêu điểm rõ hơn; điều khiển từ xa dùng được trong trang YouTube và Shorts.',
 'Bổ sung bản dịch còn thiếu cho 66 ngôn ngữ.'], [
 '<strong>Phim có tiếng nhưng đen hình</strong> do cấu hình mpv đi kèm.',
 '<strong>Tải phim</strong>: hết lỗi "Failed to load m3u8 body"; không còn cần gấp đôi bộ nhớ; phim NguonC tải về là phim thật.',
 '<strong>Android</strong>: mở lại app sau khi bấm Back không còn kẹt ở logo.',
 '<strong>Android 6</strong>: nguồn phim, truyện không còn quay mãi.',
 '<strong>RoPhim</strong> xem lại được khi chọn tên miền <code>rophim.mobile</code> trong Cài đặt của tiện ích.'])
EN = block('What’s new in', 'December 24, 2026', 'Improvements &amp; new features', 'Fixes', [
 '<strong>Faster</strong>: no more stutter in the first 40 seconds after launch; the Updates page no longer freezes with many chapters.',
 '<strong>Your place is kept</strong> when switching servers or when a video fails midway. If YouTube cuts playback, the app continues on the YouTube page at the same second.',
 '<strong>Shaders</strong>: the app asks "Keep this shader?" and turns it off after 10 seconds without an answer.',
 '<strong>Android TV</strong>: clearer focus outline; the remote works in the YouTube page and Shorts.',
 'Missing translations added for 66 languages.'], [
 '<strong>Sound but a black picture</strong>, caused by the bundled mpv config.',
 '<strong>Film downloads</strong>: no more "Failed to load m3u8 body"; no longer needs twice the storage; NguonC downloads are real films.',
 '<strong>Android</strong>: reopening the app after Back no longer gets stuck on the logo.',
 '<strong>Android 6</strong>: film and comic sources no longer load forever.',
 '<strong>RoPhim</strong> plays again once you choose <code>rophim.mobile</code> in the extension settings.'])

def index(r, vi):
    s = rd(r)
    if vi: s = one(s, '<meta name="description" content="YomiHub 0.7.3.1', '<meta name="description" content="YomiHub 0.7.4')
    else: s = one(s, 'content="YomiHub 0.7.1 brings', 'content="YomiHub 0.7.4 brings')
    a = '<p class="shelf-note">' + ('Bản' if vi else 'Version') + ' 0.7.3.1: <a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.3.1">'
    s = one(s, a, a.replace('0.7.3.1', '0.7.4'))
    s = one(s, 'Các mục 0.7.3, 0.7.2,' if vi else 'Items from 0.7.2,', 'Các mục 0.7.3.1, 0.7.3, 0.7.2,' if vi else 'Items from 0.7.3.1, 0.7.3, 0.7.2,')
    h = '        <h2 id="moi">' + ('Có gì mới trong' if vi else 'What’s new in') + ' 0.7.3.1 <small>'
    s = one(s, h, (VI if vi else EN) + h.replace('id="moi"', 'id="moi-0731"'))
    wr(r, s)
print('download', download('download.html', True), download('en/download.html', False))
index('index.html', True); index('en/index.html', False)
for r in ('download.html', 'en/download.html'):
    t = open(os.path.join(dst, r), encoding='utf-8').read()
    print(r, 'con 0.7.3:', t.count('0.7.3'), '| sha la:', set(re.findall(r'\b[0-9a-f]{64}\b', t)) - set(sha.values()))

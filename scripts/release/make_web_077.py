#!/usr/bin/env python3
"""Tạo trang Yomi-Website 0.7.7 (download + index VI/EN) từ bản 0.7.6 đang chạy, ghi vào audit-0.7.7/release/web_077."""
import hashlib, os, re
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
web = os.path.join(os.path.dirname(root), 'Yomi-Website')
out = os.path.join(root, 'output', '0.7.7')
dst = os.path.join(root, 'audit', 'audit-0.7.7', 'release', 'web_077')
files = [f for f in os.listdir(out) if os.path.isfile(os.path.join(out, f))]
sha = {f: hashlib.sha256(open(os.path.join(out, f), 'rb').read()).hexdigest() for f in files}
size = {f: os.path.getsize(os.path.join(out, f)) for f in files}
# Ngày phát hành: thay <<CHO_CLAUDE>> trước khi đăng chính thức.
DAY_VI, DAY_EN = '31/12/2026', 'December 31, 2026'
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
    s = rd(r).replace('0.7.6', '0.7.7')
    s = one(s, 'v0.7.7 (28/12/2026)' if vi else 'v0.7.7 (December 28, 2026)', f'v0.7.7 ({DAY_VI})' if vi else f'v0.7.7 ({DAY_EN})')
    items = s.split('<li class="dl-item">'); n = 0
    for i in range(1, len(items)):
        m = re.search(r'/releases/download/v0\.7\.6/([^"]+)"', items[i])
        if not m: print('khong phai tep tai:', re.search(r'href="([^"]+)', items[i]).group(1)); continue
        assert m.group(1) in sha, m.group(1)
        f = m.group(1); n += 1
        items[i] = re.sub(r'(<span class="dl-size">)[^<]*(</span>)', lambda x: x.group(1) + human(size[f], vi) + x.group(2), items[i], count=1)
        items[i] = re.sub(r'\b[0-9a-f]{64}\b', sha[f], items[i])
    wr(r, '<li class="dl-item">'.join(items)); return n

def block(title, date, h1, h2, a, b):
    li = lambda L: '\n'.join('        <li>' + x + '</li>' for x in L)
    return f'''        <h2 id="moi">{title} 0.7.7 <small>· {date}</small></h2>
  <div class="whatsnew-grid">
    <div class="card new">
      <h3><span>✨ {h1}</span><span class="badge">0.7.7</span></h3>
      <ul>
{li(a)}
      </ul>
    </div>
    <div class="card fix">
      <h3><span>🐛 {h2}</span><span class="badge">0.7.7</span></h3>
      <ul>
{li(b)}
      </ul>
    </div>
  </div>
'''
VI = block('Có gì mới trong', DAY_VI, 'Cải tiến &amp; tính năng mới', 'Lỗi đã sửa', [
 'Phim ở trang web phát ngay trong trình phát của ứng dụng, cùng nút và cài đặt với máy chủ thường.',
 'Trang web được giấu sau vòng xoay cho tới khi phim sẵn sàng.',
 'Chặn quảng cáo trong trang phim bằng đủ danh sách AdBlock, uBlock và ABPVN.',
 'Hình trong hình cho phim nhúng trên Windows.',
 'Tải được thêm phim HLS dạng fMP4 và phim DASH.',
 'Tiện ích 0.1.6.2: AVSub và Anime47 chạy lại.'], [
 'Tải xuống lấy đúng mức nét cao nhất.',
 'Thanh điều khiển hiện đủ 3 giây khi dùng bút S Pen hoặc chuột trên Android.',
 'Phim xem dở hiện hình ngay khi chạy, không phải chờ thêm.',
 'Khôi phục kiểu Thay thế giữ lịch sử của bộ ngoài Thư viện.',
 'Bato.to không còn bị cài lại liên tục.',
 'Bộ cài Windows xoá tệp cũ còn sót, bớt khoảng 100 MB.'])
EN = block('What’s new in', DAY_EN, 'Improvements &amp; new features', 'Fixes', [
 'Films from web pages now play in the app player, with the same buttons and settings as direct servers.',
 'The web page stays hidden behind the spinner until the film is ready.',
 'Ads on film pages are blocked with the full AdBlock, uBlock and ABPVN lists.',
 'Picture-in-Picture for embedded films on Windows.',
 'More films can be downloaded: HLS in fMP4 format and DASH.',
 'Extensions 0.1.6.2: AVSub and Anime47 work again.'], [
 'Downloads now pick the highest quality.',
 'Player controls stay up for 3 seconds with an S Pen or a mouse on Android.',
 'Films you resume show their picture as soon as they run.',
 'A Replace restore keeps the history of titles outside the Library.',
 'Bato.to is no longer reinstalled over and over.',
 'The Windows installer removes an old leftover file, freeing about 100 MB.'])

def index(r, vi):
    s = rd(r)
    if vi: s = one(s, '<meta name="description" content="YomiHub 0.7.6', '<meta name="description" content="YomiHub 0.7.7')
    else: s = one(s, 'content="YomiHub 0.7.6 brings', 'content="YomiHub 0.7.7 brings')
    a = '<p class="shelf-note">' + ('Bản' if vi else 'Version') + ' 0.7.6: <a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.6">'
    s = one(s, a, a.replace('0.7.6', '0.7.7'))
    s = one(s, 'Các mục 0.7.4, 0.7.3.1,' if vi else 'Items from 0.7.4, 0.7.3.1,', 'Các mục 0.7.6, 0.7.4, 0.7.3.1,' if vi else 'Items from 0.7.6, 0.7.4, 0.7.3.1,')
    h = '        <h2 id="moi">' + ('Có gì mới trong' if vi else 'What’s new in') + ' 0.7.6 <small>'
    s = one(s, h, (VI if vi else EN) + h.replace('id="moi"', 'id="moi-076"'))
    wr(r, s)
print('download', download('download.html', True), download('en/download.html', False))
index('index.html', True); index('en/index.html', False)
for r in ('download.html', 'en/download.html'):
    t = open(os.path.join(dst, r), encoding='utf-8').read()
    print(r, 'con 0.7.6:', t.count('0.7.6'), '| con <<CHO_CLAUDE>>:', t.count('<<CHO_CLAUDE>>'), '| sha la:', set(re.findall(r'\b[0-9a-f]{64}\b', t)) - set(sha.values()))
for r in ('index.html', 'en/index.html'):
    t = open(os.path.join(dst, r), encoding='utf-8').read()
    print(r, 'con <<CHO_CLAUDE>>:', t.count('<<CHO_CLAUDE>>'))

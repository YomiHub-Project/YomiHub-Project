#!/usr/bin/env python3
"""Tạo trang Yomi-Website 0.7.6 (download + index VI/EN) từ bản 0.7.4 đang chạy, ghi vào audit-0.7.6/release/web_076."""
import hashlib, os, re
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
web = os.path.join(os.path.dirname(root), 'Yomi-Website')
out = os.path.join(root, 'output', '0.7.6')
dst = os.path.join(root, 'audit', 'audit-0.7.6', 'release', 'web_076')
sha = {f: hashlib.sha256(open(os.path.join(out, f), 'rb').read()).hexdigest() for f in os.listdir(out)}
size = {f: os.path.getsize(os.path.join(out, f)) for f in os.listdir(out)}
# Ngày phát hành: sửa ở đây nếu đăng sang ngày khác.
DAY_VI, DAY_EN = '28/12/2026', 'December 28, 2026'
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
    s = rd(r).replace('0.7.4', '0.7.6')
    s = one(s, 'v0.7.6 (24/12/2026)' if vi else 'v0.7.6 (December 24, 2026)', f'v0.7.6 ({DAY_VI})' if vi else f'v0.7.6 ({DAY_EN})')
    items = s.split('<li class="dl-item">'); n = 0
    for i in range(1, len(items)):
        m = re.search(r'/releases/download/v0\.7\.5/([^"]+)"', items[i])
        if not m: print('khong phai tep tai:', re.search(r'href="([^"]+)', items[i]).group(1)); continue
        assert m.group(1) in sha, m.group(1)
        f = m.group(1); n += 1
        items[i] = re.sub(r'(<span class="dl-size">)[^<]*(</span>)', lambda x: x.group(1) + human(size[f], vi) + x.group(2), items[i], count=1)
        items[i] = re.sub(r'\b[0-9a-f]{64}\b', sha[f], items[i])
    wr(r, '<li class="dl-item">'.join(items)); return n

def block(title, date, h1, h2, a, b):
    li = lambda L: '\n'.join('        <li>' + x + '</li>' for x in L)
    return f'''        <h2 id="moi">{title} 0.7.6 <small>· {date}</small></h2>
  <div class="whatsnew-grid">
    <div class="card new">
      <h3><span>✨ {h1}</span><span class="badge">0.7.6</span></h3>
      <ul>
{li(a)}
      </ul>
    </div>
    <div class="card fix">
      <h3><span>🐛 {h2}</span><span class="badge">0.7.6</span></h3>
      <ul>
{li(b)}
      </ul>
    </div>
  </div>
'''
# Chỉ ghi mục đã kiểm; đối chiếu lại với changelog trước khi đăng.
VI = block('Có gì mới trong', DAY_VI, 'Cải tiến &amp; tính năng mới', 'Lỗi đã sửa', [
 '<strong>Mẫu Thư Viện và Mẫu Extension</strong>: chỉnh được kích thước lưới ngay tại chỗ; nút chính không còn đè lên danh sách.',
 '<strong>Trang Thống kê</strong> và <strong>Lập chỉ mục tải xuống</strong> chạy nhanh với thư viện lớn.',
 '<strong>Nguồn cục bộ</strong>: kéo xuống để làm mới, tự nhận tệp mới, có nút cấp quyền khi app chưa đọc được bộ nhớ.',
 '<strong>Android TV</strong>: giữ nút OK để thêm nhanh vào thư viện ở Đề xuất và Tìm kiếm toàn cục.',
 '<strong>Samsung TV</strong> (bản xem trước): chạy tiện ích phim ngay trên TV.',
 'Bổ sung bản dịch còn thiếu cho 66 ngôn ngữ.'], [
 '<strong>Phụ đề TheSubtitleDB</strong> hoạt động trở lại, ưu tiên tiếng Việt và tiếng Anh.',
 '<strong>Phim trên tên miền bị nhà mạng chặn</strong> mở được cả khi vài địa chỉ máy chủ không trả lời.',
 '<strong>Ảnh bìa từ máy chủ hỏng</strong> không còn làm chậm app mỗi lần mở lại.',
 '<strong>Android TV</strong>: cửa sổ phim thu nhỏ không còn che nút trong Shorts; đóng ô tìm kiếm không còn nhảy sang nút "Xoá tất cả".',
 '<strong>Tải xuống</strong>: báo rõ khi thư mục tải không còn (thẻ nhớ đã tháo hoặc đổi).'])
EN = block('What’s new in', DAY_EN, 'Improvements &amp; new features', 'Fixes', [
 '<strong>Library and Extension template layouts</strong>: adjust the grid size in place; main buttons no longer cover lists.',
 '<strong>Statistics</strong> and <strong>download indexing</strong> are fast with large libraries.',
 '<strong>Local source</strong>: pull to refresh, new files are picked up automatically, and a grant button appears when the app cannot read storage.',
 '<strong>Android TV</strong>: hold OK to quickly add to the library in Suggestions and Global Search.',
 '<strong>Samsung TV</strong> (preview): film extensions run directly on the TV.',
 'Missing translations added for 66 languages.'], [
 '<strong>TheSubtitleDB subtitles</strong> work again, with Vietnamese and English first.',
 '<strong>Films on ISP-blocked domains</strong> open even when some server addresses do not answer.',
 '<strong>Covers from broken hosts</strong> no longer slow the app down on every launch.',
 '<strong>Android TV</strong>: the mini player no longer covers buttons in Shorts; closing search no longer jumps to "Delete all".',
 '<strong>Downloads</strong>: a clear message when the download folder is gone (memory card removed or replaced).'])

def index(r, vi):
    s = rd(r)
    if vi: s = one(s, '<meta name="description" content="YomiHub 0.7.4', '<meta name="description" content="YomiHub 0.7.6')
    else: s = one(s, 'content="YomiHub 0.7.4 brings', 'content="YomiHub 0.7.6 brings')
    a = '<p class="shelf-note">' + ('Bản' if vi else 'Version') + ' 0.7.4: <a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.5">'
    s = one(s, a, a.replace('0.7.4', '0.7.6'))
    s = one(s, 'Các mục 0.7.3.1,' if vi else 'Items from 0.7.3.1,', 'Các mục 0.7.4, 0.7.3.1,' if vi else 'Items from 0.7.4, 0.7.3.1,')
    h = '        <h2 id="moi">' + ('Có gì mới trong' if vi else 'What’s new in') + ' 0.7.4 <small>'
    s = one(s, h, (VI if vi else EN) + h.replace('id="moi"', 'id="moi-074"'))
    wr(r, s)
print('download', download('download.html', True), download('en/download.html', False))
index('index.html', True); index('en/index.html', False)
for r in ('download.html', 'en/download.html'):
    t = open(os.path.join(dst, r), encoding='utf-8').read()
    print(r, 'con 0.7.4:', t.count('0.7.4'), '| sha la:', set(re.findall(r'\b[0-9a-f]{64}\b', t)) - set(sha.values()))

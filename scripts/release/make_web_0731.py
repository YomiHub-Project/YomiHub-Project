#!/usr/bin/env python3
"""Tạo trang Yomi-Website 0.7.3.1 (download + index VI/EN) từ bản 0.7.3 đang chạy."""
import hashlib, os, re
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
web = os.path.join(os.path.dirname(root), 'Yomi-Website')
out = os.path.join(root, 'output', '0.7.3.1')
dst = os.path.join(root, 'audit', 'audit-0.7.3.1', 'release', 'web_0731')
OLD = re.compile(r'0\.7\.3(?!\d|\.\d)')
sha = {f: hashlib.sha256(open(os.path.join(out, f), 'rb').read()).hexdigest() for f in os.listdir(out)}
size = {f: os.path.getsize(os.path.join(out, f)) for f in os.listdir(out)}
def human(n, vi):
    s = f'{n/1048576:.1f} MB' if n >= 1048576 else f'{n/1024:.1f} KB'
    return s.replace('.', ',') if vi else s

def download(rel, vi):
    s = open(os.path.join(web, rel), encoding='utf-8').read()
    s = OLD.sub('0.7.3.1', s)
    items = s.split('<li class="dl-item">'); n = 0
    for i in range(1, len(items)):
        m = re.search(r'/releases/download/v0\.7\.3\.1/([^"]+)"', items[i])
        if not m or m.group(1) not in sha: continue
        f = m.group(1); n += 1
        items[i] = re.sub(r'(<span class="dl-size">)[^<]*(</span>)', lambda x: x.group(1) + human(size[f], vi) + x.group(2), items[i], count=1)
        items[i] = re.sub(r'\b[0-9a-f]{64}\b', sha[f], items[i])
    s = '<li class="dl-item">'.join(items)
    os.makedirs(os.path.dirname(os.path.join(dst, rel)), exist_ok=True)
    open(os.path.join(dst, rel), 'w', encoding='utf-8').write(s)
    return n

NEW_VI = '''        <h2 id="moi">Có gì mới trong 0.7.3.1 <small>· 15/12/2026</small></h2>
  <div class="whatsnew-grid">
    <div class="card new">
      <h3><span>✨ Cải tiến &amp; tính năng mới</span><span class="badge">0.7.3.1</span></h3>
      <ul>
        <li><strong>Logo trở về đúng ảnh gốc</strong> <code>YomiHub.png</code> / <code>YomiHub_result.ico</code> (kho Yomi-Logo) ở mọi nơi – icon Android, Android TV, Windows, Samsung TV và bên trong ứng dụng (thanh bên TV, màn Thêm, Giới thiệu, màn chào, màn chờ): giữ tấm nền trắng bo góc, không vẽ lại, không tô màu.</li>
        <li><strong>Thông báo nằm trong Hoạt động</strong> (giao diện Mới): một mục "Hoạt động" ngay sau Thư viện với tab Thông báo · Cập nhật · Lịch sử; huy hiệu cộng cả thông báo chưa đọc.</li>
        <li><strong>Trang tiện ích theo mẫu mới có lại nút</strong> Cài đặt tiện ích, Mở trong trình duyệt và <strong>Short</strong> cho tiện ích có Short Video (ví dụ YouTube).</li>
      </ul>
    </div>
    <div class="card fix">
      <h3><span>🐛 Lỗi đã sửa</span><span class="badge">0.7.3.1</span></h3>
      <ul>
        <li><strong>Android TV</strong>: huy hiệu Cập nhật không còn đếm chương mới của Truyện tranh/Tiểu thuyết (2 thư viện này không có trên TV).</li>
        <li><strong>Màn chờ khởi động</strong> không còn phóng to cắt mép logo – vẫn bo tròn dần (vuông → tròn) nhưng hiện trọn ảnh gốc.</li>
      </ul>
    </div>
  </div>
'''
NEW_EN = '''        <h2 id="moi">What’s new in 0.7.3.1 <small>· December 15, 2026</small></h2>
  <div class="whatsnew-grid">
    <div class="card new">
      <h3><span>✨ Improvements &amp; new features</span><span class="badge">0.7.3.1</span></h3>
      <ul>
        <li><strong>Logo restored to the original artwork</strong> <code>YomiHub.png</code> / <code>YomiHub_result.ico</code> (Yomi-Logo repo) everywhere – Android, Android TV, Windows, Samsung TV icons and inside the app (TV side rail, More, About, welcome, splash): white rounded tile kept, nothing redrawn or tinted.</li>
        <li><strong>Notifications live in Activity</strong> (Modern layout): one "Activity" entry right after Library with Notifications · Updates · History tabs; its badge includes unread notifications.</li>
        <li><strong>The new extension page gets its buttons back</strong>: extension Settings, Open in browser and <strong>Short</strong> for extensions with Short Video (e.g. YouTube).</li>
      </ul>
    </div>
    <div class="card fix">
      <h3><span>🐛 Fixes</span><span class="badge">0.7.3.1</span></h3>
      <ul>
        <li><strong>Android TV</strong>: the Updates badge no longer counts new comic/novel chapters (those libraries are not on TV).</li>
        <li><strong>Launch splash</strong> no longer zooms in and crops the logo – it still rounds (square → circle) but shows the whole original artwork.</li>
      </ul>
    </div>
  </div>
'''
def index(rel, vi):
    s = open(os.path.join(web, rel), encoding='utf-8').read()
    s = re.sub(r'(<meta name="description" content="YomiHub )0\.7\.3(?!\d|\.\d)', r'\g<1>0.7.3.1', s)
    if vi:
        s = s.replace('<p class="shelf-note">Bản 0.7.3: <a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.3">ghi chú phát hành</a> · <a href="download.html">tải về</a>. Các mục 0.7.2,',
                      '<p class="shelf-note">Bản 0.7.3.1: <a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.3.1">ghi chú phát hành</a> · <a href="download.html">tải về</a>. Các mục 0.7.3, 0.7.2,', 1)
        h = '        <h2 id="moi">Có gì mới trong 0.7.3 <small>'
        new = NEW_VI
    else:
        s = re.sub(r'<p class="shelf-note">Version 0\.7\.3: <a href="https://github\.com/YomiHub-Project/YomiHub-Project/releases/tag/v0\.7\.3">',
                   '<p class="shelf-note">Version 0.7.3.1: <a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.3.1">', s, count=1)
        h = '        <h2 id="moi">What’s new in 0.7.3 <small>'
        new = NEW_EN
    assert s.count(h) == 1, rel
    s = s.replace(h, new + h.replace('id="moi"', 'id="moi-073"'))
    os.makedirs(os.path.dirname(os.path.join(dst, rel)), exist_ok=True)
    open(os.path.join(dst, rel), 'w', encoding='utf-8').write(s)

print('download VI', download('download.html', True), 'tệp; EN', download(os.path.join('en', 'download.html'), False), 'tệp')
index('index.html', True); index(os.path.join('en', 'index.html'), False)
for r in ('download.html', 'en/download.html', 'index.html', 'en/index.html'):
    t = open(os.path.join(dst, r), encoding='utf-8').read()
    print(r, 'con 0.7.3 (khong .1):', len(OLD.findall(t)), '| 0.7.3.1:', t.count('0.7.3.1'))

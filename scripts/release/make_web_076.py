#!/usr/bin/env python3
"""Tạo trang Yomi-Website 0.7.6 (download + index VI/EN) từ bản 0.7.5 đang chạy, ghi vào audit-0.7.6/release/web_076."""
import hashlib, os, re
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
web = os.path.join(os.path.dirname(root), 'Yomi-Website')
out = os.path.join(root, 'output', '0.7.6')
dst = os.path.join(root, 'audit', 'audit-0.7.6', 'release', 'web_076')
files = [f for f in os.listdir(out) if os.path.isfile(os.path.join(out, f))]
sha = {f: hashlib.sha256(open(os.path.join(out, f), 'rb').read()).hexdigest() for f in files}
size = {f: os.path.getsize(os.path.join(out, f)) for f in files}
# Ngày phát hành: thay <<CHO_CLAUDE>> trước khi đăng chính thức.
DAY_VI, DAY_EN = '<<CHO_CLAUDE>>', '<<CHO_CLAUDE>>'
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
    s = rd(r).replace('0.7.5', '0.7.6')
    s = one(s, 'v0.7.6 (28/12/2026)' if vi else 'v0.7.6 (December 28, 2026)', f'v0.7.6 ({DAY_VI})' if vi else f'v0.7.6 ({DAY_EN})')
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
# Chỉ ghi mục đã kiểm; điền <<CHO_CLAUDE>> theo changelog 0.7.6 trước khi đăng.
VI = block('Có gì mới trong', DAY_VI, 'Cải tiến &amp; tính năng mới', 'Lỗi đã sửa', [
 '<<CHO_CLAUDE>>'], [
 '<<CHO_CLAUDE>>'])
EN = block('What’s new in', DAY_EN, 'Improvements &amp; new features', 'Fixes', [
 '<<CHO_CLAUDE>>'], [
 '<<CHO_CLAUDE>>'])

def index(r, vi):
    s = rd(r)
    if vi: s = one(s, '<meta name="description" content="YomiHub 0.7.5', '<meta name="description" content="YomiHub 0.7.6')
    else: s = one(s, 'content="YomiHub 0.7.5 brings', 'content="YomiHub 0.7.6 brings')
    a = '<p class="shelf-note">' + ('Bản' if vi else 'Version') + ' 0.7.5: <a href="https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.5">'
    s = one(s, a, a.replace('0.7.5', '0.7.6'))
    s = one(s, 'Các mục 0.7.4, 0.7.3.1,' if vi else 'Items from 0.7.4, 0.7.3.1,', 'Các mục 0.7.5, 0.7.4, 0.7.3.1,' if vi else 'Items from 0.7.5, 0.7.4, 0.7.3.1,')
    h = '        <h2 id="moi">' + ('Có gì mới trong' if vi else 'What’s new in') + ' 0.7.5 <small>'
    s = one(s, h, (VI if vi else EN) + h.replace('id="moi"', 'id="moi-075"'))
    wr(r, s)
print('download', download('download.html', True), download('en/download.html', False))
index('index.html', True); index('en/index.html', False)
for r in ('download.html', 'en/download.html'):
    t = open(os.path.join(dst, r), encoding='utf-8').read()
    print(r, 'con 0.7.5:', t.count('0.7.5'), '| con <<CHO_CLAUDE>>:', t.count('<<CHO_CLAUDE>>'), '| sha la:', set(re.findall(r'\b[0-9a-f]{64}\b', t)) - set(sha.values()))
for r in ('index.html', 'en/index.html'):
    t = open(os.path.join(dst, r), encoding='utf-8').read()
    print(r, 'con <<CHO_CLAUDE>>:', t.count('<<CHO_CLAUDE>>'))

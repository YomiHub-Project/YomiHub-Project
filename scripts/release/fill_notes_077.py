#!/usr/bin/env python3
"""Đưa mục 0.7.7 vào TECHNICAL_UPDATE_NOTES.md (dưới "## 1. Trạng thái hiện tại"). Chạy lại được: mục 0.7.7 cũ bị thay."""
import json, os, re, sys
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); os.chdir(root)
A = 'audit/audit-0.7.7/'
K = json.load(open(A + 'release/ket_qua_077.json', encoding='utf-8'))['vi']
s = open(A + 'antigravity/docs/TECHNICAL_NOTES_077.md', encoding='utf-8').read().replace('\r\n', '\n')
m077 = re.search(r'^- \*\*\d{2}/\d{2}/\d{4} – 0\.7\.6\b', s, re.M)
assert m077, 'Khong thay tieu de 0.7.7 trong TECHNICAL_NOTES_077.md'
s = s[m077.start():].rstrip()
H = '`<<CHỜ CLAUDE ĐIỀN>>`'
def rep(old, new):
    global s
    assert s.count(old) == 1, (s.count(old), old)
    s = s.replace(old, new)
rep(f'*Phát hành:* Release id {H}, số tệp {H}, đối chiếu SHA-256 {H}, thời gian dựng {H}.',
    f'*Phát hành:* id Release, số tệp và giờ đăng ở Brain tệp 11 và 16; kiểm SHA-256 từng tệp bằng `scripts/release/verify_release_077.py`. Thời gian dựng bản cuối: {K["build"]}.')
rep(f'`flutter analyze` các tệp đổi: {H}', K['unit'].split('; ')[1])
rep(f'Máy ảo Android 14: {H}.', K['android'][K['android'].index('Máy ảo Android 14'):] + '.')
i = s.index('    - Android TV (máy ảo / TV thật):'); j = s.index('  - *Giới hạn & bước tiếp theo:*')
s = s[:i] + f'''    - Android TV: {K['tv']}.
    - Windows: {K['win']}. <<CHO_CLAUDE>>
    - Samsung TV: {K['tizen']}. Lệnh: `node tizen/tools/test/tv_e2e.mjs` (chạy trên nhân Chrome hiện hành, chưa chạy trên Chromium 47 và Node 4.4.3).
''' + s[j:]
s = re.sub(r'\n    - Trước khi phát hành: xử lý phát hiện của Nhóm F.*', '', s)
s += '''
    - Để sang bản sau: <<CHO_CLAUDE>>
  - *Tệp khác có đổi trong 0.7.7 (lấy từ `git diff v0.7.6`):*'''
L = open(A + 'antigravity/LIST_077_T.md', encoding='utf-8').read()
if '### 3.2.' in L: L = L[L.index('### 3.2.'):]
g = {}
for f, st, d in re.findall(r'^\| `([^`]+)` \| `([AM])` \| `([^`]+)` \|', L, re.M):
    if f.endswith('.pyc'): continue
    g.setdefault(os.path.dirname(f), []).append(f'`{os.path.basename(f)}` ({"mới, " if st == "A" else ""}{d})')
for k, v in g.items(): s += f'\n    - `{k}/`: ' + ', '.join(v) + '.'
assert '<<' not in s, re.findall('.{40}<<.{20}', s)
p = 'TECHNICAL_UPDATE_NOTES.md'; t = open(p, encoding='utf-8', newline='').read(); nl = '\r\n' if '\r\n' in t else '\n'
t = t.replace('\r\n', '\n'); m = '## 1. Trạng thái hiện tại\n\n'; assert t.count(m) == 1
a, b = t.split(m)
if re.match(r'- \*\*\d{2}/\d{2}/\d{4} – 0\.7\.6\b', b): b = b[b.index('\n- **28/12/2026 – 0.7.6') + 1:]
open(p, 'w', encoding='utf-8', newline='').write((a + m + s + '\n\n' + b).replace('\n', nl))
print('dong them:', s.count('\n') + 1)

#!/usr/bin/env python3
"""Mẫu bản vá sau phát hành: thay gói Samsung TV đã sửa vào output/0.7.7, cập nhật changelog, mã SHA-256, README và website. Chạy lại được."""
import hashlib, os, shutil, sys
sys.stdout.reconfigure(encoding='utf-8')
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
O = os.path.join(R, 'output', '0.7.7'); N = 'YumiHub-SamsungTV-0.7.7.wgt'
C, S = 'YomiHub-0.7.7-changelog.md', 'SHA256SUMS-0.7.7.txt'
EDITS = [
 # Chỉ điền khi phát hành bản vá Samsung TV cho 0.7.7 (thay cả hai vế <<CHO_CLAUDE>>).
 ('<<CHO_CLAUDE>>', '<<CHO_CLAUDE>>'),
]
assert all('<<CHO_CLAUDE>>' not in x for pair in EDITS for x in pair), 'Chua dien EDITS (<<CHO_CLAUDE>>)'
SRC = os.path.join(R, 'output', '0.7.7_samsungtv_sua1', N)
assert os.path.isfile(SRC), f'Khong thay ban va: {SRC}'
sha = lambda p: hashlib.sha256(open(p, 'rb').read()).hexdigest()
old = {f: sha(os.path.join(O, f)) for f in (N, N + '.sha256', C, S)}
updated_changelogs = {}
for p in (os.path.join(O, C), os.path.join(R, 'audit', 'audit-0.7.7', 'release', C)):
    s = open(p, encoding='utf-8', newline='').read(); nl = '\r\n' if '\r\n' in s else '\n'
    for a, b in EDITS:
        b = b.replace('\n', nl)
        if b in s: continue
        assert s.count(a) == 1, (p, s.count(a), a)
        s = s.replace(a, b)
    updated_changelogs[p] = s
shutil.copyfile(SRC, os.path.join(O, N))
open(os.path.join(O, N + '.sha256'), 'wb').write(f'{sha(os.path.join(O, N))}  {N}\r\n'.encode())
for p, s in updated_changelogs.items():
    open(p, 'w', encoding='utf-8', newline='').write(s)
def swap(p, names):
    s = open(p, encoding='utf-8', newline='').read(); n = 0
    for f in names:
        n += s.count(old[f]); s = s.replace(old[f], sha(os.path.join(O, f)))
    open(p, 'w', encoding='utf-8', newline='').write(s); print(n, os.path.relpath(p, R))
swap(os.path.join(O, S), (N, N + '.sha256', C))
W = os.path.join(os.path.dirname(R), 'Yomi-Website')
for p in (os.path.join(R, 'README.md'), os.path.join(R, 'audit', 'audit-0.7.7', 'release', 'README_077.md'), os.path.join(W, 'download.html'), os.path.join(W, 'en', 'download.html')):
    swap(p, (N, N + '.sha256', C, S))

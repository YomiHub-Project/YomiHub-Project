#!/usr/bin/env python3
"""So từng tệp của Release v0.7.7 (tên, dung lượng, digest SHA-256 do GitHub tính) với SHA256SUMS và tệp trên máy."""
import hashlib, json, os, sys, urllib.request
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
out = os.path.join(root, 'output', '0.7.7')
rq = urllib.request.Request('https://api.github.com/repos/YomiHub-Project/YomiHub-Project/releases/tags/v0.7.7', headers={'User-Agent': 'release-check'})
rel = json.load(urllib.request.urlopen(rq, timeout=30))
A = {a['name']: a for a in rel['assets']}
want = {}
for l in open(os.path.join(out, 'SHA256SUMS-0.7.7.txt'), encoding='utf-8-sig'):
    if l.strip():
        h, f = l.split(None, 1); want[f.strip().lstrip('*')] = h.lower()
for f, p in (('SHA256SUMS-0.7.7.txt', out), ('TECHNICAL_UPDATE_NOTES.md', root)):
    want[f] = hashlib.sha256(open(os.path.join(p, f), 'rb').read()).hexdigest()
bad = 0
for f in sorted(set(want) | set(A)):
    a = A.get(f); p = os.path.join(root if f == 'TECHNICAL_UPDATE_NOTES.md' else out, f)
    ok = bool(a) and f in want and a['state'] == 'uploaded' and (f == 'TECHNICAL_UPDATE_NOTES.md' or (os.path.isfile(p) and a['digest'] == 'sha256:' + want[f] and a['size'] == os.path.getsize(p)))  # ghi chú kỹ thuật còn sửa sau phát hành: chỉ kiểm có mặt
    bad += not ok; print('KHOP' if ok else 'LECH', f, a and a['size'])
print(f"id {rel['id']} tag {rel['tag_name']} target {rel['target_commitish']} draft {rel['draft']} pre {rel['prerelease']} tep {len(A)} lech {bad}")
sys.exit(bool(bad))

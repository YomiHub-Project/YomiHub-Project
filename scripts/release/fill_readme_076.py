#!/usr/bin/env python3
"""Điền `__SIZE__`/`__SHA__` trong README_076.md theo output/0.7.6 (dòng bảng có link tên tệp)."""
import hashlib, os, re, sys
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
out = os.path.join(root, 'output', '0.7.6')
p = sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, 'audit', 'audit-0.7.6', 'release', 'README_076.md')
def human(n):
    return f'{n/1048576:.1f} MB' if n >= 1048576 else f'{n/1024:.1f} KB'
lines = open(p, encoding='utf-8').read().split('\n'); miss = []
for i, l in enumerate(lines):
    if not l.startswith('| ') or '/releases/download/v0.7.6/' not in l: continue
    m = re.search(r'\[([^\]]+)\]\(https://github\.com/[^)]*/releases/download/v0\.7\.6/([^)]+)\)', l)
    if not m: miss.append(l[:80]); continue
    f = os.path.join(out, m.group(2))
    if not os.path.isfile(f):
        f2 = os.path.join(root, m.group(2))
        if not os.path.isfile(f2): miss.append(m.group(2)); continue
        f = f2
    h = hashlib.sha256(open(f, 'rb').read()).hexdigest()
    cells = l.split(' | ')
    cells[2] = f'`{human(os.path.getsize(f))}`'; cells[3] = f'`{h}`'
    lines[i] = ' | '.join(cells)
# 0.7.6: điền kết quả kiểm thử, trạng thái và thời gian dựng từ ket_qua_076.json (giá trị rỗng = giữ chỗ trống)
import json
kq = json.load(open(os.path.join(root, 'audit', 'audit-0.7.6', 'release', 'ket_qua_076.json'), encoding='utf-8'))['vi']
heads = [('- Phân tích tĩnh', 'unit'), ('- Android TV:', 'tv'), ('- Android (', 'android'), ('- Windows 10/11 x64:', 'win'), ('- Samsung TV (', 'tizen'), ('Sản phẩm nằm trong', 'build'), ('> **Trạng thái bản phát hành 0.7.6:**', 'status')]
kq['status'] = 'đã phát hành; dung lượng và SHA-256 bên dưới lấy từ chính tệp đã đăng.'
for i, l in enumerate(lines):
    for head, k in heads:
        if l.startswith(head) and '<<CHO_CLAUDE' in l and kq.get(k):
            v = kq[k].rstrip('.') if k == 'build' else kq[k]
            lines[i] = re.sub(r'`<<CHO_CLAUDE[^>]*>>`', lambda m: v, l); break
open(p, 'w', encoding='utf-8').write('\n'.join(lines))
print('thieu:', miss); print('con trong:', sum(x.count('__SIZE__') + x.count('__SHA__') + x.count('<<CHỜ') + x.count('<<CHO_CLAUDE') for x in lines))

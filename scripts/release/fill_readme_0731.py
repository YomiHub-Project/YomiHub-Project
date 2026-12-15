#!/usr/bin/env python3
"""Điền `__SIZE__`/`__SHA__` trong README_0731.md theo output/0.7.3.1 (dòng bảng có link tên tệp)."""
import hashlib, os, re, sys
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
out = os.path.join(root, 'output', '0.7.3.1')
p = os.path.join(root, 'audit', 'audit-0.7.3.1', 'release', 'README_0731.md')
def human(n):
    return f'{n/1048576:.1f} MB'.replace('.', ',') if n >= 1048576 else f'{n/1024:.1f} KB'.replace('.', ',')
lines = open(p, encoding='utf-8').read().split('\n'); miss = []
for i, l in enumerate(lines):
    if '__SIZE__' not in l and '__SHA__' not in l: continue
    m = re.search(r'\[([^\]]+)\]\(https://github\.com/[^)]*/releases/download/v0\.7\.3\.1/([^)]+)\)', l)
    if not m: miss.append(l[:80]); continue
    f = os.path.join(out, m.group(2))
    if not os.path.isfile(f):
        f2 = os.path.join(root, m.group(2))
        if not os.path.isfile(f2): miss.append(m.group(2)); continue
        f = f2
    h = hashlib.sha256(open(f, 'rb').read()).hexdigest()
    lines[i] = l.replace('`__SIZE__`', f'`{human(os.path.getsize(f))}`').replace('__SIZE__', human(os.path.getsize(f))).replace('`__SHA__`', f'`{h[:16]}…`').replace('__SHA__', h[:16] + '…')
open(p, 'w', encoding='utf-8').write('\n'.join(lines))
print('thieu:', miss); print('con trong:', sum(x.count('__SIZE__') + x.count('__SHA__') for x in lines))

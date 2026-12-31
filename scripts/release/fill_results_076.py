#!/usr/bin/env python3
"""Điền "Kết quả kiểm thử" vào changelog và nội dung Release từ ket_qua_076.json.

Dùng: python scripts/release/fill_results_076.py [--thu]   (--thu: chỉ báo chỗ còn trống)
JSON: {"vi": {"unit","android","tv","win","tizen","build"}, "en": {...}}; giá trị rỗng = chưa có, không điền.
Đếm số tệp test yh_076_* lúc chạy để câu chữ không lệch với mã nguồn."""
import glob, json, os, re, sys
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
rel = os.path.join(root, 'audit', 'audit-0.7.6', 'release')
kq = json.load(open(os.path.join(rel, 'ket_qua_076.json'), encoding='utf-8'))
O = '`<<CHỜ CLAUDE ĐIỀN>>`'
n = len(glob.glob(os.path.join(root, 'overlay', 'test', 'yh_076_*_test.dart')))
KEYS = [('unit', ('- Phân tích tĩnh', '- Static analysis')), ('tv', ('- Android TV',)),
        ('android', ('- Android (',)), ('win', ('- Windows 10/11 x64:',)),
        ('tizen', ('- Samsung TV (Tizen 3.0+):',)), ('build', ('- Thời gian dựng', '- Build timings'))]
con = 0
for f in (os.path.join(rel, 'YomiHub-0.7.6-changelog.md'),
          os.path.join(root, 'audit', 'audit-0.7.6', 'antigravity', 'docs', 'RELEASE_BODY_076.md')):
    t = open(f, encoding='utf-8', newline='').read(); crlf = '\r\n' in t
    L = t.replace('\r\n', '\n').split('\n'); en = False
    for i, l in enumerate(L):
        if '## English' in l or l.startswith('# English') or 'What\'s new' in l: en = True
        l = re.sub(r'\b\d+( tệp test mới `yh_076_\*`)', rf'{n}\1', l)
        l = re.sub(r'\b\d+( new `yh_076_\*` test files)', rf'{n}\1', l)
        if O in l and l.startswith('- '):
            lang = 'en' if ('unit tests' in l or 'emulator)' in l or 'Build timings' in l or en) else 'vi'
            for k, heads in KEYS:
                if l.startswith(heads) and kq[lang].get(k):
                    l = l.replace(O, kq[lang][k]); break
        if ('<<CHỜ' in l or '<<CHO_CLAUDE' in l) and not l.startswith('| '):
            con += 1; print('CON TRONG', os.path.basename(f), i + 1, l[:90])
        L[i] = l
    if '--thu' not in sys.argv:
        t = '\n'.join(L); open(f, 'w', encoding='utf-8', newline='').write(t.replace('\n', '\r\n') if crlf else t)
print('con trong:', con)

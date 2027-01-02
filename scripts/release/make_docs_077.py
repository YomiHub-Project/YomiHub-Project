#!/usr/bin/env python3
"""0.7.7: README_077.md và phần kết quả thử của changelog. Kết quả thử lấy từ ket_qua_077.json.
Chạy: python -X utf8 scripts/release/make_docs_077.py changelog   (trước bước verify)
      python -X utf8 scripts/release/make_docs_077.py readme      (sau khi output/0.7.7 đủ tệp)"""
import hashlib, json, os, re, sys
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); os.chdir(root)
R = 'audit/audit-0.7.7/release/'; OUT = 'output/0.7.7/'
K = json.load(open(R + 'ket_qua_077.json', encoding='utf-8'))
NAMES = {'vi': [('unit', 'Phân tích tĩnh và kiểm thử đơn vị'), ('android', 'Android'), ('tv', 'Android TV'), ('win', 'Windows'), ('tizen', 'Samsung TV'), ('build', 'Thời gian dựng')],
         'en': [('unit', 'Static analysis and unit tests'), ('android', 'Android'), ('tv', 'Android TV'), ('win', 'Windows'), ('tizen', 'Samsung TV'), ('build', 'Build timings')]}
def results(lang):
    for k, _ in NAMES[lang]: assert K[lang].get(k), (lang, k)
    return '\n'.join(f'- {n}: {K[lang][k]}' for k, n in NAMES[lang])
def save(p, s): open(p, 'w', encoding='utf-8', newline='\n').write(s)

if sys.argv[1] == 'changelog':
    p = R + 'YomiHub-0.7.7-changelog.md'; s = open(p, encoding='utf-8').read()
    for lang, head, nxt in (('vi', '### Kết quả kiểm thử\n', '\n\n### Giới hạn'), ('en', '### Verification results\n', '\n\n### Known limits')):
        a = s.index(head) + len(head); b = s.index(nxt, a); s = s[:a] + results(lang) + s[b:]
    assert '@@' not in s and '<<' not in s
    save(p, s); print('changelog', len(s)); sys.exit()

c = open(R + 'YomiHub-0.7.7-changelog.md', encoding='utf-8').read()
vi = c[c.index('## Tiếng Việt'):c.index('### Kết quả kiểm thử')]
pick = lambda n: re.sub(r'^\d+\. ', '- ', re.search(rf'^{n}\. .*$', vi, re.M).group(0))
s = open('README.md', encoding='utf-8').read().replace('\r\n', '\n')
a = s.index('**Có gì mới ở 0.7.6**'); b = s.index('**Có gì mới ở 0.7.5**'); e = s.index('Các bản cũ hơn: xem changelog')
base = 'https://github.com/YomiHub-Project/YomiHub-Project/releases/download/'
new = (f'**Có gì mới ở 0.7.7** (bản dựng `0.7.7+10072`, chi tiết: [YomiHub-0.7.7-changelog.md]({base}v0.7.7/YomiHub-0.7.7-changelog.md)):\n\n'
       + '\n'.join(pick(n) for n in (1, 2, 3, 4, 7, 8, 9, 13, 16, 17, 18, 20, 24)) + '\n\n')
old = s[a:b].split('\n'); old76 = '\n'.join(old[:2] + [re.sub(r'\*\*(.+?):?\*\*.*', r'\1.', l).replace(':.', '.') for l in old[2:] if l.startswith('- ') and 'Giới hạn và lưu ý' not in l]) + '\n\n'
pre, post = s[:a], s[e:]
post = post.replace('YomiHub-0.7.6', 'YomiHub-0.7.7').replace('YomiHub-Android-TV-0.7.6', 'YomiHub-Android-TV-0.7.7').replace('YomiHub-SamsungTV-0.7.6', 'YomiHub-SamsungTV-0.7.7').replace('/v0.7.6/', '/v0.7.7/')
post = (post.replace('SHA256SUMS-0.7.6', 'SHA256SUMS-0.7.7').replace('YomiHub v0.7.6', 'YomiHub v0.7.7').replace('bản phát hành 0.7.6', 'bản phát hành 0.7.7')
        .replace('kiểm thử bản 0.7.6', 'kiểm thử bản 0.7.7').replace('run_076_', 'run_077_').replace('_076.ps1', '_077.ps1'))
s = pre.replace('download-v0.7.6', 'download-v0.7.7') + new + old76 + post
h = '### Trạng thái kiểm thử bản 0.7.7\n'; i = s.index(h) + len(h); j = s.index('\n### ', i)
s = s[:i] + results('vi') + '\n- Chi tiết: `tests/0.7.7/TEST_PLAN_077.md`.\n' + s[j:]
n = 0; L = s.split('\n')
for k, l in enumerate(L):
    m = re.search(r'/releases/download/v0\.7\.7/([^)]+)\)', l)
    if not (l.startswith('| ') and m): continue
    d = open(OUT + m.group(1), 'rb').read(); z = len(d)
    cells = l.split(' | '); cells[2] = '`' + (f'{z/1048576:.1f} MB' if z >= 1048576 else f'{z/1024:.1f} KB') + '`'; cells[3] = f'`{hashlib.sha256(d).hexdigest()}`'
    L[k] = ' | '.join(cells); n += 1
save(R + 'README_077.md', '\n'.join(L)); print('README', n, 'tep'); 
for k, l in enumerate(L):
    if '0.7.6' in l or '076' in re.sub(r'`[0-9a-f]{64}`', '', l): print(k + 1, l[:150])

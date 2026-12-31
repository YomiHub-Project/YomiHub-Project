#!/usr/bin/env python3
"""Thay 4 tệp (gói Samsung TV, .sha256, SHA256SUMS, changelog) trên Release v0.7.6 và nội dung Release. Tải tệp mới lên tên tạm trước,
kiểm digest rồi mới đổi tên, nên Release không lúc nào thiếu tệp lâu. Token lấy từ Git Credential Manager, không in ra."""
import hashlib, json, os, subprocess, sys, urllib.parse, urllib.request
sys.stdout.reconfigure(encoding='utf-8')
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); O = os.path.join(R, 'output', '0.7.6')
c = subprocess.run(['git', 'credential', 'fill'], input='protocol=https\nhost=github.com\n\n', capture_output=True, text=True, env={**os.environ, 'GCM_INTERACTIVE': 'never', 'GIT_TERMINAL_PROMPT': '0'}).stdout
tok = next(l[9:] for l in c.splitlines() if l.startswith('password='))
API = 'https://api.github.com/repos/YomiHub-Project/YomiHub-Project'
def call(m, u, data=None, ct='application/json'):
    rq = urllib.request.Request(u, data=data, method=m, headers={'Authorization': 'token ' + tok, 'User-Agent': 'YomiHub-release', 'Accept': 'application/vnd.github+json', 'Content-Type': ct})
    b = urllib.request.urlopen(rq, timeout=50).read(); return json.loads(b) if b else None
rel = call('GET', API + '/releases/tags/v0.7.6'); assert rel['tag_name'] == 'v0.7.6' and not rel['draft']
up = rel['upload_url'].split('{')[0]
for f in ('YumiHub-SamsungTV-0.7.6.wgt', 'YumiHub-SamsungTV-0.7.6.wgt.sha256', 'YomiHub-0.7.6-changelog.md', 'SHA256SUMS-0.7.6.txt'):
    data = open(os.path.join(O, f), 'rb').read(); want = 'sha256:' + hashlib.sha256(data).hexdigest()
    A = {a['name']: a for a in call('GET', f"{API}/releases/{rel['id']}/assets?per_page=100")}
    if f in A and A[f]['digest'] == want: print('da dung', f); continue
    tmp = 'moi-' + f
    if tmp in A: call('DELETE', f"{API}/releases/assets/{A[tmp]['id']}")
    n = call('POST', up + '?name=' + urllib.parse.quote(tmp), data, 'application/octet-stream')
    assert n['digest'] == want and n['size'] == len(data), 'tai len lech ' + f
    if f in A: call('DELETE', f"{API}/releases/assets/{A[f]['id']}")
    call('PATCH', f"{API}/releases/assets/{n['id']}", json.dumps({'name': f}).encode()); print('da thay', f, len(data))
body = open(os.path.join(O, 'YomiHub-0.7.6-changelog.md'), encoding='utf-8-sig').read()
call('PATCH', f"{API}/releases/{rel['id']}", json.dumps({'body': body}).encode()); print('da cap nhat noi dung Release')

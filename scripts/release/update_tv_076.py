#!/usr/bin/env python3
"""28/12/2026: thay gói Samsung TV đã sửa vào output/0.7.6, cập nhật changelog, mã SHA-256, README và website. Chạy lại được."""
import hashlib, os, shutil, sys
sys.stdout.reconfigure(encoding='utf-8')
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
O = os.path.join(R, 'output', '0.7.6'); N = 'YumiHub-SamsungTV-0.7.6.wgt'
C, S = 'YomiHub-0.7.6-changelog.md', 'SHA256SUMS-0.7.6.txt'
sha = lambda p: hashlib.sha256(open(p, 'rb').read()).hexdigest()
old = {f: sha(os.path.join(O, f)) for f in (N, N + '.sha256', C, S)}
shutil.copyfile(os.path.join(R, 'output', '0.7.6_samsungtv_sua1', N), os.path.join(O, N))
open(os.path.join(O, N + '.sha256'), 'wb').write(f'{sha(os.path.join(O, N))}  {N}\r\n'.encode())
EDITS = [
 ('chặn hoặc không kết nối được. Chưa đo trên TV thật.', 'chặn hoặc không kết nối được. Trên TV thật (UA55MU6500, Tizen 3.0): cả 41 nguồn nạp được.\n16. **Cập nhật gói Samsung TV ngày 28/12/2026** (cùng số phiên bản 0.7.6, mã SHA-256 mới): sửa lỗi TV thật chặn toàn bộ 41 nguồn phim, lỗi có tiếng mà không có hình, và lỗi chờ mãi khi một địa chỉ của máy chủ phim không phản hồi. Ai đã tải gói Samsung TV trước đó nên tải lại.'),
 ('blocked by the site or unreachable. Not measured on a real TV.', 'blocked by the site or unreachable. On a real TV (UA55MU6500, Tizen 3.0) all 41 sources load.\n16. **Samsung TV package updated on 28 December 2026** (same version 0.7.6, new SHA-256): fixes a real TV blocking all 41 film sources, films with sound but no picture, and endless waiting when one address of a film host does not answer. Download the Samsung TV package again if you already have it.'),
 ('14/14 bước đạt; cầu mạng 19/19; 22/31 nguồn phim lấy được phim. Chưa thử trên TV thật', 'tất cả bước đạt; cầu mạng 20/20; 22/31 nguồn phim lấy được phim. TV thật UA55MU6500 (Tizen 3.0): cài đè được, 41/41 nguồn nạp được, kênh trực tiếp có hình và tiếng'),
 ('14/14 steps pass; network bridge 19/19; 22 of 31 film sources return a film. Not tested on a real TV', 'all steps pass; network bridge 20/20; 22 of 31 film sources return a film. Real TV UA55MU6500 (Tizen 3.0): installs over the old version, all 41 sources load, live channels play with picture and sound'),
 ('đã ký; chưa thử trên TV thật (AVPlay và quyền cài dịch vụ).', 'đã ký; mới thử trên một TV thật (UA55MU6500, Tizen 3.0).'),
 ('and has not been verified on real TV hardware (AVPlay and web-service install policy).', 'and has been tried on one real TV only (UA55MU6500, Tizen 3.0).'),
]
for p in (os.path.join(O, C), os.path.join(R, 'audit', 'audit-0.7.6', 'release', C)):
    s = open(p, encoding='utf-8', newline='').read(); nl = '\r\n' if '\r\n' in s else '\n'
    for a, b in EDITS:
        b = b.replace('\n', nl)
        if b in s: continue
        assert s.count(a) == 1, (p, s.count(a), a)
        s = s.replace(a, b)
    open(p, 'w', encoding='utf-8', newline='').write(s)
def swap(p, names):
    s = open(p, encoding='utf-8', newline='').read(); n = 0
    for f in names:
        n += s.count(old[f]); s = s.replace(old[f], sha(os.path.join(O, f)))
    open(p, 'w', encoding='utf-8', newline='').write(s); print(n, os.path.relpath(p, R))
swap(os.path.join(O, S), (N, N + '.sha256', C))
W = os.path.join(os.path.dirname(R), 'Yomi-Website')
for p in (os.path.join(R, 'README.md'), os.path.join(R, 'audit', 'audit-0.7.6', 'release', 'README_076.md'), os.path.join(W, 'download.html'), os.path.join(W, 'en', 'download.html')):
    swap(p, (N, N + '.sha256', C, S))

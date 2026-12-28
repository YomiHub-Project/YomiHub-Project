#!/usr/bin/env python3
"""Cập nhật A.I Brain 11, 12, 16 sau khi Release v0.7.5 đã công khai. Đọc id, số tệp, giờ đăng từ GitHub API. Chạy lại được."""
import glob, json, os, re, sys, urllib.request, datetime
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); os.chdir(root)
web, main, apkpure, clean = sys.argv[1:5]
q = urllib.request.Request('https://api.github.com/repos/YomiHub-Project/YomiHub-Project/releases/tags/v0.7.5', headers={'User-Agent': 'release-check'})
r = json.load(urllib.request.urlopen(q, timeout=30)); assert not r['draft']
t = datetime.datetime.fromisoformat(r['published_at'].replace('Z', '+00:00')).astimezone(datetime.timezone(datetime.timedelta(hours=7)))
rid, n, when = r['id'], len(r['assets']), t.strftime('%H:%M %d/%m/%Y')
K = json.load(open('audit/audit-0.7.5/release/ket_qua_075.json', encoding='utf-8'))['vi']
def brain(k): return glob.glob(f'A.I Brain - Second Brain/{k}_*')[0]
def edit(p, f):
    s = open(p, encoding='utf-8', newline='').read(); nl = '\r\n' if '\r\n' in s else '\n'
    s = f(s.replace('\r\n', '\n')); assert '<<' not in s[-9000:]; open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', nl))
row = f'| [0.7.5](https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.5) | 10070 | {t:%d/%m/%Y} | {n} | Thống kê và Lập chỉ mục nhanh với thư viện lớn; mở được phim trên tên miền bị chặn; chỉnh cỡ lưới; nút không còn bị che; Samsung TV chạy tiện ích phim trên TV |\n'
def b16(s):
    s = re.sub(r'## Đang làm\n.*?\n\n', '## Đang làm\n- Chưa có. Việc để sang 0.7.6: xem Brain tệp 11.\n\n', s, count=1, flags=re.S)
    if '[0.7.5](' not in s: s = s.replace('chính thức (33 bản)', 'chính thức (34 bản)').replace('| [0.7.4](', row + '| [0.7.4](', 1)
    return s
edit(brain(16), b16)
B11 = f'''## Trạng thái bàn giao {t:%d/%m/%Y} – YomiHub 0.7.5 ĐÃ PHÁT HÀNH
- Release `v0.7.5` (0.7.5+10070, id {rid}, {n} tệp, đăng {when}, commit `{main}`). Kiểm lại: `python -X utf8 scripts/release/verify_release_075.py`.
- Web: `scripts/release/make_web_075.py`, commit `{web}`. README, TODO, CONTRIBUTING theo mẫu Standard, sinh bằng `make_readme_standard.py`. Kết quả kiểm công khai: `tests/0.7.5/` (chỉ máy ảo).
- 7 kho plugin đã đồng bộ mã nguồn 0.7.5. APKPure: {apkpure}.
- Khi đẩy mã: `.gitignore` có `**/build/` nên cần `git add -f` cho `scripts/build/*075*.ps1`.
- **Để sang 0.7.6:** dấu "đã tải" cập nhật chậm (`library_badge_stats.dart:79`); trình phát màn đen khi tệp trên máy thiếu quyền; khôi phục "Thay thế" bỏ lịch sử của bộ ngoài Thư viện; YouTube trên Android 6 cần chạm Phát; bắt tay TLS khi thử nhiều địa chỉ (`doh_fallback.dart`); huỷ yêu cầu quá giờ (`chunk_proxy.dart`). Ngoài phạm vi 0.7.5 theo chủ dự án: Isar 4, tách hẳn 7 tính năng, thay toàn bộ giao diện Mangayomi 0.9.96.
- **Chưa thử:** tải ngoại tuyến trên Note 9, cài appxbundle, quét QR, WARP/WireGuard/OpenVPN, TV Android và Samsung thật, Windows ARM64.
- **Chủ dự án làm:** cài chứng chỉ gốc nếu dùng appxbundle (quyền quản trị); bật chế độ nhà phát triển trên Samsung TV; chọn lại thư mục tải trên Note 9 (đang trỏ thẻ nhớ đã tháo).
- Dọn máy: {clean}
- Dữ liệu trên máy trước 0.7.5: `D:\\yh\\sao_luu_may_truoc_075_20261228` (không xoá, không đưa lên GitHub).
'''
def b11(s):
    i = s.find('## Trạng thái bàn giao 28/12/2026 – YomiHub 0.7.5')
    return (s if i < 0 else s[:i]).rstrip() + '\n\n' + B11
edit(brain(11), b11)
d = open('audit/audit-0.7.5/antigravity/docs/BRAIN_12_075.md', encoding='utf-8').read().replace('\r\n', '\n')
d = d[:d.index('- Kết thúc dựng (')] + f'''- 15:18-20:26: sửa Lập chỉ mục tải xuống, phim bị chặn tên miền, trình phát web; dựng lại toàn bộ. {K['build']}.
- 17:40-20:50: kiểm bản cuối trên Note 9, Windows, Android 14, Android 6, Android TV và Samsung TV giả lập. {K['unit']}. Chi tiết: `tests/0.7.5/RESULTS_075.md`.
- {when}: Release `v0.7.5` (id {rid}, {n} tệp), README, web `{web}`, 7 kho plugin. APKPure: {apkpure}. Dọn máy: {clean}
'''
def b12(s):
    i = s.find('## 28/12/2026 - YomiHub 0.7.5')
    return (s if i < 0 else s[:i]).rstrip() + '\n\n' + d
edit(brain(12), b12)
print(rid, n, when)

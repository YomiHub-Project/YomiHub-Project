#!/usr/bin/env python3
"""Cập nhật A.I Brain 11, 12, 16 sau khi Release v0.7.7 đã công khai. Đọc id, số tệp, giờ đăng từ GitHub API. Chạy lại được."""
import glob, json, os, re, sys, urllib.request, datetime
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); os.chdir(root)
web, main, apkpure, clean = sys.argv[1:5]
q = urllib.request.Request('https://api.github.com/repos/YomiHub-Project/YomiHub-Project/releases/tags/v0.7.7', headers={'User-Agent': 'release-check'})
r = json.load(urllib.request.urlopen(q, timeout=30)); assert not r['draft']
t = datetime.datetime.fromisoformat(r['published_at'].replace('Z', '+00:00')).astimezone(datetime.timezone(datetime.timedelta(hours=7)))
rid, n, when = r['id'], len(r['assets']), t.strftime('%H:%M %d/%m/%Y')
build_no = re.search(r'^version:\s*[\d.]+\+(\d+)', open('overlay/pubspec.yaml', encoding='utf-8').read(), re.M).group(1)
K = json.load(open('audit/audit-0.7.7/release/ket_qua_077.json', encoding='utf-8'))['vi']
def brain(k): return glob.glob(f'A.I Brain - Second Brain/{k}_*')[0]
def edit(p, f):
    s = open(p, encoding='utf-8', newline='').read(); nl = '\r\n' if '\r\n' in s else '\n'
    s = f(s.replace('\r\n', '\n')); assert '<<CHO_CLAUDE>>' not in s and '<<' not in s[-9000:]; open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', nl))
row = f'| [0.7.7](https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.7) | {build_no} | {t:%d/%m/%Y} | {n} | Một trình phát chung cho máy chủ web và thường, giấu trang web khi mở phim; chặn quảng cáo AdBlock/uBlock; Hình trong hình; tải đúng mức nét, HLS fMP4 và DASH; sửa thanh điều khiển với S Pen/chuột |\n'
def b16(s):
    s = re.sub(r'## Đang làm\n.*?\n\n', '## Đang làm\n- Chưa có. Việc để sang bản sau: xem Brain tệp 11.\n\n', s, count=1, flags=re.S)
    if '[0.7.7](' not in s:
        s = re.sub(r'chính thức \((\d+) bản\)', lambda m: f'chính thức ({int(m.group(1)) + 1} bản)', s, count=1)
        s = s.replace('| [0.7.6](', row + '| [0.7.6](', 1)
    return s
edit(brain(16), b16)
B11 = f'''## Trạng thái bàn giao {t:%d/%m/%Y} – YomiHub 0.7.7 ĐÃ PHÁT HÀNH
- Release `v0.7.7` (0.7.7+{build_no}, id {rid}, {n} tệp, đăng {when}, commit `{main}`). Kiểm lại: `python -X utf8 scripts/release/verify_release_077.py`.
- Web: `scripts/release/make_web_077.py`, commit `{web}`. README, TODO, CONTRIBUTING theo mẫu Standard, sinh bằng `make_readme_standard.py`. Kết quả kiểm công khai: `tests/0.7.7/` (chỉ máy ảo).
- 7 kho plugin đã đồng bộ mã nguồn 0.7.7. APKPure: {apkpure}.
- Khi đẩy mã: `.gitignore` có `**/build/` nên cần `git add -f` cho `scripts/build/*077*.ps1`.
- **Để sang bản sau:** các điểm rà mã `A8-06a/b`, `A8-09`, `A8-11`, `B8-06`, `B8-07`, `B8-09b`, `C9-04`, `C9-06` (ca hiếm, mô tả trong TECHNICAL_UPDATE_NOTES); giao diện Mangayomi 0.9.96, Isar 4, tách hẳn 7 plugin; bản Microsoft Store (tạm dừng, chỉ làm khi được yêu cầu).
- **Chưa thử:** cài trực tiếp `.appxbundle` (chủ dự án nói không cần), Windows 10, Windows ARM64, TV Android thật, bản 0.7.7 trên Samsung TV thật, quét QR, WARP/WireGuard/OpenVPN, tải ngoại tuyến trên Note 9.
- **Chủ dự án làm:** cài chứng chỉ gốc nếu dùng `.appxbundle`; bật chế độ nhà phát triển trên Samsung TV để cài `.wgt`.
- Dọn máy: {clean}
- Bản sao thư viện Windows (chụp 31/12/2026, ngay sau khi lên 0.7.7): `D:\\yh\\sao_luu_may_truoc_077_20261231` (không xoá, không đưa lên GitHub).
'''
def b11(s):
    m = re.search(r'^## Trạng thái bàn giao \d{2}/\d{2}/\d{4} – YomiHub 0\.7\.6\b', s, re.M)
    return (s if not m else s[:m.start()]).rstrip() + '\n\n' + B11
edit(brain(11), b11)
d = open('audit/audit-0.7.7/antigravity/docs/BRAIN_12_077.md', encoding='utf-8').read().replace('\r\n', '\n')
d = d[:d.index('- Kết thúc dựng (')] + f'''- Kết thúc dựng 31/12/2026. {K['build']}
- Kiểm thử: {K['unit']} Chi tiết: `tests/0.7.7/RESULTS_077.md`.
- {when}: Release `v0.7.7` (id {rid}, {n} tệp), README, web `{web}`, 7 kho plugin. APKPure: {apkpure}. Dọn máy: {clean}
'''
def b12(s):
    m = re.search(r'^## \d{2}/\d{2}/\d{4} - YomiHub 0\.7\.6\b', s, re.M)
    return (s if not m else s[:m.start()]).rstrip() + '\n\n' + d
edit(brain(12), b12)
print(rid, n, when)

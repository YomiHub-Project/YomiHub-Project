#!/usr/bin/env python3
"""Đo độ mượt khi vuốt trên máy Android thật: python n9_khung_hinh.py <adb> <serial> <x> <y1> <y2> [số lượt]
Chỉ vuốt khi YomiHub đang ở trước. Đọc mốc khung hình từ SurfaceFlinger (tối đa 127 khung mỗi lượt)."""
import subprocess, sys
adb, ser, x, y1, y2 = sys.argv[1:6]; n = int(sys.argv[6]) if len(sys.argv) > 6 else 6
def sh(c): return subprocess.run([adb, '-s', ser, 'shell', c], capture_output=True, text=True, encoding='utf-8', errors='replace').stdout
lay = [l.strip() for l in sh('dumpsys SurfaceFlinger --list').splitlines() if 'com.yomihub.app' in l and 'SurfaceView' in l]
best = None; gaps = []; nghi = 0
for k in range(n):
    if 'com.yomihub.app/' not in sh('dumpsys window | grep mCurrentFocus'): sys.exit('APP KHONG O TRUOC')
    a, b = (y1, y2) if k % 2 == 0 else (y2, y1)
    if best: sh(f"dumpsys SurfaceFlinger --latency-clear '{best}'")
    else: [sh(f"dumpsys SurfaceFlinger --latency-clear '{l}'") for l in lay]
    sh(f'input swipe {x} {a} {x} {b} 250; sleep 1.5')
    for l in ([best] if best else lay):
        d = sh(f"dumpsys SurfaceFlinger --latency '{l}'").split('\n')
        t = [int(v.split()[1]) for v in d[1:] if len(v.split()) == 3 and v.split()[1] not in ('0', '9223372036854775807')]
        if len(t) > 8:
            best = l
            g = [(q - p) / 1e6 for p, q in zip(t, t[1:])]
            # Danh sách dừng hẳn rồi thanh cuộn mới mờ đi sau 600 ms: khoảng đứng yên đó không phải là giật. Chỉ bỏ khi sau nó còn rất ít khung.
            for i in range(len(g) - 1, max(len(g) - 25, -1), -1):
                if 560 <= g[i] <= 680: g = g[:i]; nghi += 1; break
            gaps += g; break
if not gaps: sys.exit('khong co so lieu: ' + repr(lay))
g = sorted(gaps); f = lambda p: g[int(len(g) * p)]
print(f'khung {len(g)} | giua {f(.5):.1f} ms | 90% {f(.9):.1f} | 99% {f(.99):.1f} | dai nhat {g[-1]:.0f} | tren 32 ms: {sum(v > 32 for v in g) * 100 / len(g):.1f}% | tren 100 ms: {sum(v > 100 for v in g)} | bo {nghi} khoang dung yen')

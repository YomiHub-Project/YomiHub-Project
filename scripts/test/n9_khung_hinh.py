#!/usr/bin/env python3
"""Đo độ mượt khi vuốt trên máy Android thật: python n9_khung_hinh.py <adb> <serial> <x> <y1> <y2> [số lượt]
Chỉ vuốt khi YomiHub đang ở trước. Đọc mốc khung hình từ SurfaceFlinger (tối đa 127 khung mỗi lượt)."""
import subprocess, sys
adb, ser, x, y1, y2 = sys.argv[1:6]; n = int(sys.argv[6]) if len(sys.argv) > 6 else 6
def sh(c): return subprocess.run([adb, '-s', ser, 'shell', c], capture_output=True, text=True, encoding='utf-8', errors='replace').stdout
lay = [l.strip() for l in sh('dumpsys SurfaceFlinger --list').splitlines() if 'com.yomihub.app' in l and 'SurfaceView' in l]
best = None; gaps = []
for k in range(n):
    if 'com.yomihub.app/' not in sh('dumpsys window | grep mCurrentFocus'): sys.exit('APP KHONG O TRUOC')
    a, b = (y1, y2) if k % 2 == 0 else (y2, y1)
    sh(f'input swipe {x} {a} {x} {b} 250; sleep 0.9')
    for l in ([best] if best else lay):
        d = sh(f"dumpsys SurfaceFlinger --latency '{l}'").split('\n')
        t = [int(v.split()[1]) for v in d[1:] if len(v.split()) == 3 and v.split()[1] not in ('0', '9223372036854775807')]
        if len(t) > 20:
            best = l; t = t[-50:]  # phần cuối = lượt vuốt vừa rồi
            gaps += [(q - p) / 1e6 for p, q in zip(t, t[1:]) if q - p < 1.2e9]; break
if not gaps: sys.exit('khong co so lieu: ' + repr(lay))
g = sorted(gaps); f = lambda p: g[int(len(g) * p)]
print(f'khung {len(g)} | giua {f(.5):.1f} ms | 90% {f(.9):.1f} | 99% {f(.99):.1f} | dai nhat {g[-1]:.0f} | tren 32 ms: {sum(v > 32 for v in g) * 100 / len(g):.1f}% | tren 100 ms: {sum(v > 100 for v in g)}')

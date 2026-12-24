# -*- coding: utf-8 -*-
"""Đưa librust_lib_mangayomi.so của APK chính vào jnilibs23 (bản Android 6).

Bản Android 6 tắt cargokit, nên lấy thư viện Rust đã dựng cho APK Android 7+.
Chỉ thay khi thư viện mới không cần hàm hệ thống nào mà bản đang dùng không cần:
hàm mới có thể thiếu trên Android 6. Bản cũ được giữ trong jnilibs23/_rust_cu/.

  python -I update_rust_a6.py <jnilibs23> <apk> [<apk> ...]
"""
import hashlib, os, re, struct, sys, time, zipfile

LIB = 'librust_lib_mangayomi.so'


def needs(b):
    """(thư viện NEEDED, hàm chưa định nghĩa) của một tệp ELF little-endian."""
    if b[:4] != b'\x7fELF':
        raise SystemExit('không phải ELF')
    w = b[4] == 2
    shoff = struct.unpack_from('<Q' if w else '<I', b, 0x28 if w else 0x20)[0]
    es, n = struct.unpack_from('<HH', b, 0x3A if w else 0x2E)
    secs = []
    for i in range(n):
        f = struct.unpack_from('<IIQQQQIIQQ' if w else '<IIIIIIIIII', b, shoff + i * es)
        secs.append(f)  # name type flags addr off size link info align entsize

    def s(tab, o):
        p = tab[4] + o
        return b[p:b.index(b'\0', p)].decode()

    und, need = set(), set()
    for f in secs:
        if f[1] == 11:  # SHT_DYNSYM
            for o in range(f[4], f[4] + f[5], 24 if w else 16):
                nm = struct.unpack_from('<I', b, o)[0]
                shndx = struct.unpack_from('<H', b, o + (6 if w else 14))[0]
                if nm and shndx == 0:
                    und.add(s(secs[f[6]], nm))
        elif f[1] == 6:  # SHT_DYNAMIC
            z = 16 if w else 8
            for o in range(f[4], f[4] + f[5], z):
                tag, val = struct.unpack_from('<QQ' if w else '<II', b, o)
                if tag == 0:
                    break
                if tag == 1:
                    need.add(s(secs[f[6]], val))
    if not und or not need:
        raise SystemExit('không đọc được bảng hàm')
    return need, und


def main():
    root, apks = sys.argv[1], sys.argv[2:]
    man = os.path.join(root, 'MANIFEST.txt')
    text = open(man, encoding='utf-8-sig').read()
    plan = []
    for apk in apks:
        with zipfile.ZipFile(apk) as z:
            for name in z.namelist():
                m = re.fullmatch(r'lib/([\w-]+)/' + re.escape(LIB), name)
                if m:
                    plan.append((m.group(1), z.read(name), os.path.basename(apk)))
    if not plan:
        raise SystemExit('APK không có ' + LIB)
    out = []
    for abi, new, src in plan:
        path = os.path.join(root, abi, LIB)
        old = open(path, 'rb').read()
        if old == new:
            print(abi, 'giữ nguyên, đã đúng bản')
            continue
        (n1, u1), (n0, u0) = needs(new), needs(old)
        extra = sorted(n1 - n0) + sorted(u1 - u0)
        if extra:
            raise SystemExit('%s: cần thêm %s, phải xem lại cho Android 6' % (abi, ', '.join(extra)))
        line = re.compile(r'^%s %s \d+ [0-9a-f]{64}$' % (re.escape(abi), re.escape(LIB)), re.M)
        if len(line.findall(text)) != 1:
            raise SystemExit('MANIFEST không có đúng một dòng cho ' + abi)
        sha = hashlib.sha256(new).hexdigest()
        text = line.sub('%s %s %d %s' % (abi, LIB, len(new), sha), text)
        out.append((abi, path, old, new, sha, src))
    # Kiểm hết mọi ABI rồi mới ghi.
    for abi, path, old, new, sha, src in out:
        bak = os.path.join(root, '_rust_cu', abi + '_' + hashlib.sha256(old).hexdigest()[:12] + '.so')
        os.makedirs(os.path.dirname(bak), exist_ok=True)
        if not os.path.exists(bak):
            open(bak, 'wb').write(old)
        open(path, 'wb').write(new)
        print(abi, 'đã thay từ', src, sha[:12], '| bản cũ:', bak)
    if out:
        with open(man, 'w', encoding='utf-8', newline='\n') as f:
            f.write(text.rstrip('\n') + '\n# %s: %s lấy từ APK chính: %s\n' % (time.strftime('%d/%m/%Y %H:%M'), LIB, ', '.join(o[0] for o in out)))


main()

#!/bin/bash
# Thu mot mpv.conf tren Note 9: $1 = ten, $2 = x cua the phim o Lich su xem, cac tham so sau = tung dong mpv.conf. In do sang 3 lan chup (0.0 = den).
. scripts/test/n9_074.sh; n=$1; x=$2; shift 2
$A shell "am force-stop com.yomihub.app; printf '%s\n' '# thu $n' 'log-file=/sdcard/YomiHub/mpv/yh_test.log' 'msg-level=all=v' $(printf "'%s' " "$@") > /sdcard/YomiHub/mpv/mpv.conf"
exitplayer 9 >/dev/null; tap 530 172; sleep 2.5; tap $x 890; sleep 14; shot c1 >/dev/null; sleep 2; shot c2 >/dev/null; sleep 2; shot c3 >/dev/null
python -c "
from PIL import Image,ImageStat
print('$n:',' / '.join('%.1f'%ImageStat.Stat(Image.open('$EV/PRIVATE_c%d.png'%i).convert('L').crop((0,1000,1440,1900))).mean[0] for i in (1,2,3)))"
cp "$EV/PRIVATE_c2.png" "$EV/PRIVATE_conf_$n.png"
$A shell "grep -aE 'dumb mode|Using FBO format|\]\[e\]\[vo|glsl-shaders=|OpenGL error' /sdcard/YomiHub/mpv/yh_test.log | cut -c1-140 | sort -u -k3 | head -6"

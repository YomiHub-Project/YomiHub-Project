#!/bin/bash
# Phat lan luot cac the o Lich su xem (x = 200 560 910 1240), do do sang vung hinh 2 lan. Ghi ca bo giai ma dung that.
. scripts/test/n9_074.sh; ten=$1; shift
for x in "$@"; do exitplayer 12 >/dev/null; tap 530 172; sleep 2.5; $A logcat -c; tap $x 890; sleep 17; shot p1_$x >/dev/null; sleep 3; shot p2_$x >/dev/null
hw=$($A logcat -d | grep -oE 'OMX\.[A-Za-z.]*(avc|hevc|vp9)\.dec' | sort -u | tr '\n' ' ')
python -c "
from PIL import Image,ImageStat,ImageChops
a,b=[Image.open('$EV/PRIVATE_p%d_$x.png'%i).convert('L').crop((0,1000,1440,1900)) for i in (1,2)]
print('$ten x=$x sang %.1f / %.1f, khac nhau %.1f'%(ImageStat.Stat(a).mean[0],ImageStat.Stat(b).mean[0],ImageStat.Stat(ImageChops.difference(a,b)).mean[0]),'giai ma: ${hw:-phan mem}')"; done

# tv_076_lib.sh - ham dung chung thu D-pad tren may ao TV (source file nay). Chi dung emulator-5554.
export MSYS_NO_PATHCONV=1
ADB="$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe"; EV="audit/audit-0.7.6/evidence/tv"
tv(){ "$ADB" -s emulator-5554 shell "$@"; }
key(){ for k in "$@"; do front || return 1; case $k in U)c=19;;D)c=20;;L)c=21;;R)c=22;;OK)c=23;;B)c=4;;esac; tv input keyevent $c; sleep 0.7; done; }
snap(){ "$ADB" -s emulator-5554 exec-out screencap -p > "$EV/PRIVATE_$1.png"; }
# ghep luoi: sheet ten_ra cot anh1 anh2 ...
sheet(){ python - "$EV" "$@" <<'PY'
import sys
from PIL import Image,ImageDraw
ev,out,cols,*n=sys.argv[1:]; cols=int(cols); w,h=(1800//cols),int(1800/cols*9/16)
c=Image.new('RGB',(w*cols,(h+16)*((len(n)+cols-1)//cols)))
d=ImageDraw.Draw(c)
for k,x in enumerate(n):
    i=Image.open(f'{ev}/PRIVATE_{x}.png').convert('RGB').resize((w-6,h)); p=((k%cols)*w,(k//cols)*(h+16)); c.paste(i,(p[0],p[1]+16)); d.text(p,x,fill='yellow')
c.save(f'{ev}/PRIVATE_{out}.png')
PY
}
# cat dai tren cung (thanh tieu de + hang nut) cua nhieu anh, xep doc: strip ten_ra anh...
strip(){ python - "$EV" "$@" <<'PY'
import sys
from PIL import Image,ImageDraw
ev,out,*n=sys.argv[1:]
c=Image.new('RGB',(1500,116*len(n))); d=ImageDraw.Draw(c)
for k,x in enumerate(n):
    i=Image.open(f'{ev}/PRIVATE_{x}.png').convert('RGB')
    c.paste(i.crop((0,0,700,200)).resize((390,112)),(40,k*116)); c.paste(i.crop((1560,0,1920,200)).resize((202*5,560)).crop((0,100,1010,212)) if 0 else i.crop((1580,20,1920,132)).resize((1020,336)).crop((0,60,1020,172)),(460,k*116)); d.text((2,k*116+40),x,fill='yellow')
c.save(f'{ev}/PRIVATE_{out}.png')
PY
}
# 0.7.4: chi bam khi YomiHub dang o truoc
front(){ tv "dumpsys window | grep mCurrentFocus" | grep -q "com.yomihub.app/" || { echo "APP KHONG O TRUOC"; return 1; }; }
mo(){ tv "am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity" >/dev/null; sleep ${1:-4}; front; }
# di: moi phim roi chup, dung neu app khong con o truoc. di tien_to phim...
di(){ local p=$1 n=0; shift; for k in "$@"; do front || return 1; key $k; [ $k = OK ] && sleep 2; [ $k = B ] && sleep 1; sleep .3; n=$((n+1)); snap $p$n; done; }
# 0.7.4: "adb input keyevent" gui phim co deviceId=-1, Flutter khong bat che do tieu diem ban phim (focus_manager.dart _isKeyMessageFromAndroidIME)
# -> cac o Material trong nhu mat tieu diem. Ham "that" gui phim qua ban phim cua may ao (co deviceId that, nhu remote).
that(){ for k in "$@"; do case $k in U)c=KEY_UP;;D)c=KEY_DOWN;;L)c=KEY_LEFT;;R)c=KEY_RIGHT;;OK)c=KEY_ENTER;;B)c=KEY_ESC;;esac; "$ADB" -s emulator-5554 emu event send EV_KEY:$c:1 EV_SYN:0:0 >/dev/null; "$ADB" -s emulator-5554 emu event send EV_KEY:$c:0 EV_SYN:0:0 >/dev/null; sleep .7; done; }
dit(){ local p=$1 n=0; shift; for k in "$@"; do front || return 1; that $k; [ $k = OK ] && sleep 2; [ $k = B ] && sleep 1; sleep .2; n=$((n+1)); snap $p$n; done; }
rc(){ python scripts/test/tv_remote_074.py "$ADB" "$EV" "$@"; }

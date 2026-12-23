# tv_074_lib.sh - ham dung chung thu D-pad tren may ao TV (source file nay). Chi dung emulator-5554.
export MSYS_NO_PATHCONV=1
ADB="$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe"; EV="audit/audit-0.7.4/evidence/tv"
tv(){ "$ADB" -s emulator-5554 shell "$@"; }
key(){ for k in "$@"; do case $k in U)c=19;;D)c=20;;L)c=21;;R)c=22;;OK)c=23;;B)c=4;;esac; tv input keyevent $c; sleep 0.7; done; }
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

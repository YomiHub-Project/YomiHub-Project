# n9_074_play.sh <ten> <x> <y> [giay_cho]: tu tab Thu vien Phim, cham the (x,y), doi, do do sang cac anh. Chi dung khi app dang o truoc.
export MSYS_NO_PATHCONV=1; A="$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe -s ${NOTE9_SERIAL:?}"; EV="audit/audit-0.7.4/evidence/note9"
fg(){ $A shell "dumpsys window | grep mCurrentFocus" | grep -q "com.yomihub.app/" || { echo "APP KHONG O TRUOC - DUNG"; exit 1; }; }
fg; $A logcat -c; $A shell "input tap $2 $3"; sleep ${4:-15}
for i in 1 2 3 4; do fg; $A exec-out screencap -p > "$EV/PRIVATE_$1_$i.png"; sleep 1.5; done
$A logcat -d -v time > "$TEMP/b074/$1.log"
python - "$EV" "$1" <<'PY'
import sys
from PIL import Image,ImageStat
ev,n=sys.argv[1:]; ims=[]
for i in range(1,5):
    im=Image.open(f'{ev}/PRIVATE_{n}_{i}.png').convert('RGB'); s=ImageStat.Stat(im.convert('L')); print(n,i,im.size,'sang TB %.1f max %d'%(s.mean[0],s.extrema[0][1])); ims.append(im)
w=0; c=Image.new('RGB',(1500,760))
for im in ims:
    im.thumbnail((370,750)); c.paste(im,(w,0)); w+=375
c.save(f'{ev}/PRIVATE_nho_op.png')
PY

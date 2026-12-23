# ham bash cho Note 9 (source). fg = dung neu app khong o truoc; tap/swipe deu kiem truoc.
export MSYS_NO_PATHCONV=1; A="$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe -s 281038ac31217ece"; EV="audit/audit-0.7.4/evidence/note9"
fg(){ $A shell "dumpsys window | grep mCurrentFocus" | grep -q "com.yomihub.app/" || { echo "APP KHONG O TRUOC - DUNG"; exit 1; }; }
tap(){ fg; $A shell "input tap $1 $2"; }
back(){ fg; $A shell "input keyevent 4"; }
shot(){ $A exec-out screencap -p > "$EV/PRIVATE_$1.png"; }
join(){ python - "$EV" "$@" <<'PY'
import sys
from PIL import Image,ImageStat
ev,*n=sys.argv[1:]; w=1500//max(len(n),2); c=Image.new('RGB',(w*len(n),900))
for k,x in enumerate(n):
    i=Image.open(f'{ev}/PRIVATE_{x}.png').convert('RGB'); print(x,i.size,'sang TB %.1f'%ImageStat.Stat(i.convert('L')).mean[0]); i.thumbnail((w-6,895)); c.paste(i,(k*w,0))
c.save(f'{ev}/PRIVATE_nho_op.png')
PY
}
sang(){ shot _s; python -c "
import sys
from PIL import Image,ImageStat
i=Image.open(sys.argv[1]).convert('L'); print('%.1f'%ImageStat.Stat(i).mean[0])" "$EV/PRIVATE__s.png"; }
# man: 'player' (goc duoi den) hay 'app' (nen sang o dai duoi) - khong dung do sang trung binh vi phim cung sang; 'nut' = trinh phat dang hien nut
man(){ shot _s; python -c "
import sys
from PIL import Image,ImageStat
i=Image.open(sys.argv[1]).convert('L'); b=ImageStat.Stat(i.crop((0,2800,1440,2950))).mean[0]; t=ImageStat.Stat(i.crop((40,40,130,140))).extrema[0][1]
print('app' if b>150 else 'nut' if t>200 else 'player')" "$EV/PRIVATE__s.png"; }
# thoat trinh phat: dung han app roi mo lai (vuot trong trinh phat co the doi am luong/do sang)
exitplayer(){ $A shell "am force-stop com.yomihub.app; sleep 1; am start -W -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity" >/dev/null; sleep ${1:-6}; fg; echo "man: $(man)"; }
# tu Thu vien: mo Cai dat > Trinh phat > muc y ($1: 1720 Bo giai ma, 2250 Nang cao)
opencfg(){ tap 1250 2660; sleep 2; $A shell "input swipe 720 2200 720 900 200"; sleep 1.2; tap 330 2273; sleep 1.5; tap 330 1385; sleep 1.5; tap 400 $1; sleep 1.5; }
# ve tab Thu vien Phim tu man cai dat con
tolib(){ for i in 1 2 3; do back; sleep 0.8; done; tap 185 2660; sleep 1.5; tap 530 172; sleep 2; }
# trong trinh phat: mo bang Cai dat > Shader, cuon xuong cuoi (nut dieu khien an/hien thay phien nen phai thu lai)
openshader(){ for i in 1 2 3; do fg; $A shell "sleep 5; input tap 720 700; sleep 1.1; input tap 1210 2774; sleep 1.5; input tap 400 2532; sleep 1.3"; $A exec-out screencap -p > "$EV/PRIVATE_os.png"; if python -c "
import sys; from PIL import Image,ImageStat
sys.exit(0 if ImageStat.Stat(Image.open(sys.argv[1]).convert('L').crop((0,2300,1440,2900))).mean[0]>200 else 1)" "$EV/PRIVATE_os.png"; then echo "bang shader (lan $i)"; return; fi; done; echo "KHONG mo duoc bang shader"; }

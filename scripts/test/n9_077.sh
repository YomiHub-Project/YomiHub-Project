# ham bash cho Note 9 (source). fg = dung neu app khong o truoc; tap/swipe deu kiem truoc.
export MSYS_NO_PATHCONV=1; A="$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe -s ${NOTE9_SERIAL:?}"; EV="audit/audit-0.7.7/evidence/note9"
fg(){ $A shell "dumpsys window | grep mCurrentFocus" | grep -q "com.yomihub.app/" || { echo "APP KHONG O TRUOC - DUNG"; exit 1; }; }
tap(){ fg; $A shell "input tap $1 $2"; }
back(){ fg; $A shell "input keyevent 4"; }
shot(){ local i f="$EV/PRIVATE_$1.png"; for i in 1 2 3; do timeout -k 1 8 $A shell "screencap -p /data/local/tmp/yh.png" && MSYS_NO_PATHCONV=1 timeout -k 1 8 $A pull /data/local/tmp/yh.png "$(cygpath -w "$f")" >/dev/null 2>&1 && return; echo "chup lai ($i)"; done; } # exec-out tung ket giua chung (01/01/2027)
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
openshader(){ fg; $A shell "sleep 7; input tap 720 700; sleep 0.7; input tap 1205 2766; sleep 1.3; input tap 400 2532; sleep 1.3; input swipe 720 2700 720 1700 250; sleep 1"; }
# chup lien tuc: loat <so anh> [so cot]; ghep nho vao PRIVATE_nho_op.png, in gio cua tung anh va do sang vung hinh
loat(){ rm -f "$TEMP"/b077/s*.png; for i in $(seq -w 1 $1); do timeout -k 1 15 $A exec-out screencap -p > "$TEMP/b077/s$i.png"; echo -n "$i=$($A shell date +%M:%S | tr -d '\r') "; sleep ${3:-0.7}; done; echo; python - "$TEMP/b077" "$(cygpath -w "$EV")" ${2:-9} <<'P'
import sys,glob
from PIL import Image,ImageStat
fs=sorted(glob.glob(sys.argv[1]+'/s*.png')); n=int(sys.argv[3]); w=1485//n; h=int(w*2.05); c=Image.new('RGB',(n*w,((len(fs)+n-1)//n)*(h+7)))
for k,f in enumerate(fs):
    i=Image.open(f).convert('RGB'); print('%.0f'%ImageStat.Stat(i.convert('L').crop((0,1000,1440,1900))).mean[0],end=' '); c.paste(i.resize((w-3,h)),((k%n)*w,k//n*(h+7)))
print(); c.save(sys.argv[2]+'/PRIVATE_nho_op.png')
P
}

# nhan <chu>: cham vao o co nhan chua chu do (uiautomator). nhans: liet ke nhan + tam
nhans(){ $A shell "uiautomator dump /data/local/tmp/yhu.xml >/dev/null 2>&1; cat /data/local/tmp/yhu.xml; rm /data/local/tmp/yhu.xml" > "$TEMP/b077/u.xml"; python -X utf8 - "$TEMP/b077/u.xml" "$1" <<'P'
import sys,re,html
s=open(sys.argv[1],encoding='utf-8',errors='replace').read()
for m in re.finditer(r'<node [^>]*>',s):
    t=m.group(0); g=lambda k:html.unescape((re.search(k+r'="([^"]*)"',t) or [0,''])[1]); d=(g('content-desc') or g('text')).replace('\n',' | ')
    if d and sys.argv[2].lower() in d.lower():
        a=list(map(int,re.findall(r'\d+',g('bounds')))); print((a[0]+a[2])//2,(a[1]+a[3])//2,('[x]' if g('checked')=='true' else '[ ]') if g('checkable')=='true' else '-',d[:90])
P
}
nhan(){ R=$(nhans "$1" | head -1); [ -z "$R" ] && { echo "KHONG THAY: $1"; return 1; }; echo "cham: $R"; tap $(echo $R | cut -d' ' -f1,2); }

# tim <chu cu: so ky tu> <tu khoa>: doi tu khoa trong o tim cua nguon (ban phim Telex: tranh tu co s/f/r/x/j/w sau nguyen am)
tim(){ tap 800 181; sleep 1; fg; nhans "" | head -2 | grep -q "181 -" || { echo "O TIM KHONG MO - DUNG"; return 1; }; $A shell "input keyevent 123; for i in \$(seq 1 30); do input keyevent 67; done; input text $1; sleep 0.4; input keyevent 66"; sleep ${2:-8}; nhans "" | sed -n '1p;7,16p' | cut -c1-110; }

# xemtap <x> <y> <ten>: bam vao tap, cho phim chay, chup 2 anh cach 6 giay, mo trang web trong trinh phat (nut qua dia cau) roi cuon toi danh sach tap
xemtap(){ tap $1 $2; sleep 20; shot "$3_1"; sleep 5; shot "$3_2"; fg; }
trangweb(){ # $1 x cua nut qua dia cau (hang nut o day, y=1250) $2 ten
  fg; $A shell "input tap 2400 700; sleep 0.6; input tap $1 1250"; sleep 7; $A shell "input swipe 1480 1200 1480 300 250; sleep 0.8; input swipe 1480 1200 1480 300 250; sleep 0.8; input swipe 1480 1200 1480 300 250"; sleep 1.5; shot "$2_3"; }

# thoat: roi trinh phat bang nut mui ten tren man hinh (phim Back he thong co the vao hinh trong hinh); thu toi da 3 lan vi cham dau co the an nut
thoat(){ for i in 1 2 3; do fg; $A shell "input tap 2400 700; sleep 0.5; input tap 84 88"; sleep 2.5; nhans "" > "$TEMP/b077/o.txt"; grep -q "182 - Quay lại" "$TEMP/b077/o.txt" && { echo "da thoat ($i)"; return 0; }; done; echo "CHUA THOAT"; return 1; }

# --- Man hinh DUNG (1440x2960), them 01/01/2027 ---
# ghepdoc a b …  : ghep anh dung canh nhau -> PRIVATE_nho_op.png
ghepdoc() { python - "$@" <<'P'
import sys
from PIL import Image
e='audit/audit-0.7.7/evidence/note9/PRIVATE_'; a=sys.argv[1:]
c=Image.new('RGB',(430*len(a),880))
for k,n in enumerate(a):
    i=Image.open(e+n+'.png').convert('RGB'); i.thumbnail((428,880)); c.paste(i,(k*430,0))
c.save(e+'nho_op.png')
P
}
# webdoc : trong trinh phat (man dung) keo hang nut ve dau roi bam nut dia cau
webdoc() { fg && $A shell "input tap 1000 2300; sleep 0.6; input swipe 700 2770 1350 2770 150; input swipe 700 2770 1350 2770 150; sleep 0.4; input tap 853 2770"; }
# timdoc "<chu>" : dang o trang nguon AVSub, xoa o tim va tim chu moi
timdoc() { fg && tap 552 181 && sleep 1 && $A shell "input keyevent 123; for i in \$(seq 1 20); do input keyevent 67; done; input text '$1'; sleep 0.4; input keyevent 66"; }

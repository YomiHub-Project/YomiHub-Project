# avd_077.sh - ham thu tren may ao dien thoai (source). Chi dung emulator-5554, khong dung may that.
export MSYS_NO_PATHCONV=1; SER=emulator-5554; EVA="audit/audit-0.7.7/evidence/avd"; TMPA="$TEMP/b077/avd"
A(){ "$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe" -s $SER "$@"; }
fg(){ A shell "dumpsys window | grep mCurrentFocus" | grep -q "com.yomihub.app/" || { echo "APP KHONG O TRUOC: $(A shell 'dumpsys window | grep mCurrentFocus' | tr -d '\r')"; return 1; }; }
tap(){ fg && A shell "input tap $1 $2"; }
back(){ fg && A shell "input keyevent 4"; }
mo(){ A shell "am start -W -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity" | grep -E "TotalTime|Error"; sleep ${1:-5}; fg; }
shot(){ A exec-out screencap -p > "$EVA/$1.png"; }
nhans(){ A shell "uiautomator dump /data/local/tmp/yhu.xml >/dev/null 2>&1; cat /data/local/tmp/yhu.xml; rm /data/local/tmp/yhu.xml" > "$TMPA/u.xml"; python -X utf8 - "$TMPA/u.xml" "$1" <<'P'
import sys,re,html
s=open(sys.argv[1],encoding='utf-8',errors='replace').read()
for m in re.finditer(r'<node [^>]*>',s):
    t=m.group(0); g=lambda k:html.unescape((re.search(k+r'="([^"]*)"',t) or [0,''])[1]); d=(g('content-desc') or g('text')).replace('\n',' | ')
    if d and sys.argv[2].lower() in d.lower():
        a=list(map(int,re.findall(r'\d+',g('bounds')))); print((a[0]+a[2])//2,(a[1]+a[3])//2,('[x]' if g('checked')=='true' else '[ ]') if g('checkable')=='true' else '-',d[:90])
P
}
nhan(){ R=$(nhans "$1" | head -1); [ -z "$R" ] && { echo "KHONG THAY: $1"; return 1; }; echo "cham: $R"; tap $(echo $R | cut -d' ' -f1,2); }
# ghep <ten_ra> <cot> anh...: anh nho xep luoi
ghep(){ python - "$EVA" "$@" <<'P'
import sys
from PIL import Image,ImageDraw
ev,out,n,*x=sys.argv[1:]; n=int(n); w=1500//n; I=[Image.open(f'{ev}/{k}.png').convert('RGB') for k in x]; h=max(int(i.height*(w-6)/i.width) for i in I)+16
c=Image.new('RGB',(w*n,h*((len(I)+n-1)//n))); d=ImageDraw.Draw(c)
for k,i in enumerate(I):
    p=(k%n*w,k//n*h); c.paste(i.resize((w-6,int(i.height*(w-6)/i.width))),(p[0],p[1]+15)); d.text(p,x[k],fill='yellow')
c.save(f'{ev}/{out}.png')
P
}
log(){ A shell "cat /sdcard/YomiHub/YomiHub-log.txt 2>/dev/null || cat /sdcard/Android/data/com.yomihub.app/files/YomiHub-log.txt" | tr -d '\r'; }
# quet <tien to> <bo qua..>: mo lan luot tung muc cua man dang dung, chup, quay lai
# ve_tab: quay lai toi khi thay thanh tab duoi; tab <1..7>
ve_tab(){ for k in 1 2 3 4 5; do nhans "Tab 7 trong" | grep -q . && return 0; back || return 1; sleep 1.5; done; return 1; }
tab(){ ve_tab && tap $((77+(${1}-1)*154)) 1752; sleep 2; }
# mo <ten PRIVATE> <ten ra> [y1 y2]: lam mo manh vung hinh y1..y2 (ty le 0-1) roi luu anh nho de xem
lammo(){ python - "$EVA" "$@" <<'P'
import sys
from PIL import Image,ImageFilter
ev,a,b,*r=sys.argv[1:]; i=Image.open(f'{ev}/{a}.png').convert('RGB'); w,h=i.size; z=[float(x) for x in r] or [0,1]
for k in range(0,len(z),2):
    q=(0,int(h*z[k]),w,int(h*z[k+1])); p=i.crop(q); s=p.resize((max(1,p.width//60),max(1,p.height//60))).resize(p.size).filter(ImageFilter.GaussianBlur(30)); i.paste(s,q)
i.save(f'{ev}/{b}.png'); i.thumbnail((700,900)); i.save(f'{ev}/nho.png')
P
}

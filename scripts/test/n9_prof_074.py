# Lay CPU samples cua ban PROFILE tren Note 9 qua VM service (HTTP). Chi ghi ten ham, khong ghi du lieu nguoi dung.
#   python scripts/test/n9_prof_074.py <ten lan do> [giay dau] [giay cuoi]
import subprocess,sys,time,re,json,os,urllib.request
from collections import Counter,defaultdict
ADB=[os.path.expandvars(r'%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe'),'-s',os.environ['NOTE9_SERIAL']]
def adb(*a): return subprocess.run(ADB+list(a),capture_output=True).stdout.decode('utf-8','replace')
name=sys.argv[1]; A=float(sys.argv[2]) if len(sys.argv)>2 else 2; B=float(sys.argv[3]) if len(sys.argv)>3 else 45
ACT='com.yomihub.app/com.kodjodevf.mangayomi.MainActivity'
adb('shell','am force-stop com.yomihub.app'); time.sleep(1); adb('logcat','-c')
t0=time.time(); adb('shell',f'am start -n {ACT} --ez enable-dart-profiling true --ez profile-startup true --ez start-paused false')
url=None
while time.time()-t0<30 and not url:
    m=re.search(r'Dart VM service is listening on (http://127\.0\.0\.1:(\d+)/\S*)',adb('logcat','-d','-s','flutter:I'))
    if m: url,port=m.group(1),m.group(2)
    else: time.sleep(.3)
if not url: sys.exit('khong thay VM service')
lp=adb('forward','tcp:0','tcp:'+port).strip(); base=url.replace(':'+port,':'+lp)
def call(m,**p):
    q='&'.join(f'{k}={v}' for k,v in p.items())
    r=json.load(urllib.request.urlopen(base+m+('?'+q if q else ''),timeout=120)); return r.get('result',r)
st=defaultdict(dict); names={}; info={}
def grab():
    vm=call('getVM')
    for iso in vm['isolates']:
        try: r=call('getCpuSamples',isolateId=iso['id'].replace('/','%2F'),timeOriginMicros=0,timeExtentMicros=2**50)
        except Exception as e: print('loi',iso['name'],e); continue
        if 'samples' not in r: print(iso['name'],str(r)[:200]); continue
        fn=[]
        for f in r['functions']:
            g=f['function']; o=g.get('owner') or {}; c=o.get('name','') if o.get('type')=='@Class' else ''
            u=f.get('resolvedUrl') or ''; u=re.sub(r'^.*?build/mangayomi/lib/','package:mangayomi/',u); u=re.sub(r'^org-dartlang-sdk:.*/lib/','dart:',u); u=re.sub(r'^file:.*/(pub\.dev|flutter/packages)/','',u)
            fn.append((c+'.' if c else '')+re.sub(r'/data/app/\S*/','',g.get('name','?'))+(' ['+u.replace('package:mangayomi/','mg:')+']' if u else ' [native]'))
        names[iso['id']]=iso['name']; info[iso['id']]=r.get('samplePeriod')
        for s in r['samples']: st[iso['id']][(s['tid'],s['timestamp'])]=(tuple(fn[i] for i in s['stack']),s.get('vmTag',''))
now=lambda: call('getVMTimelineMicros')['timestamp']
k0=now()-int((time.time()-t0)*1e6)   # luc bam mo app theo dong ho VM
for t in ((B+2,) if len(sys.argv)<5 else tuple(float(x) for x in sys.argv[4].split(','))):
    time.sleep(max(0,t-(time.time()-t0))); c=time.time(); grab(); print('lay o %.0fs, mat %.1fs'%(t,time.time()-c))
out=[f'# {name}: {A:.0f}-{B:.0f} s sau khi mo, so mau theo isolate']
for i in sorted(st,key=lambda i:-len(st[i])):
    S=[(ts-k0)/1e6 for _,ts in st[i]]; sel=[(k,v) for k,v in st[i].items() if A<=(k[1]-k0)/1e6<=B]
    out.append(f'\n## {names[i]} – {len(sel)} mau trong khung, chu ky {info[i]} us'); 
    if not sel: continue
    sec=Counter(int((k[1]-k0)/1e6)//5*5 for k,_ in sel); out.append('mau moi 5 giay: '+' '.join(f'{a}s:{sec[a]}' for a in sorted(sec)))
    for w in sys.argv[5].split(',') if len(sys.argv)>5 else ('_sourceDeserialize','_mangaDeserialize','_chapterDeserialize','_historyDeserialize','_updateDeserialize'):
        cc=Counter(int((k[1]-k0)/1e6)//5*5 for k,v in sel if any(w in f for f in v[0]))
        if cc: out.append(f'  {w}: {sum(cc.values())} mau = '+' '.join(f'{a}s:{cc[a]}' for a in sorted(cc)))
    tt=Counter(k[0] for k,_ in sel); out.append('  theo luong (tid): '+' '.join(f'{a}:{b}' for a,b in tt.most_common(6)))
    ex,inc,ch=Counter(),Counter(),Counter()
    for _,(s,tag) in sel:
        if not s: ex[f'<{tag}>']+=1; continue
        ex[s[0]]+=1
        for f in set(s): inc[f]+=1
        mg=[f for f in s if '[mg:' in f]; ch[' <- '.join(mg[:6]) or '(khong co ma mangayomi) '+' <- '.join(s[:4])]+=1
    n=len(sel)
    for title,c,m in (('inclusive',inc,30),('exclusive',ex,30),('chuoi goi mangayomi (trong ra ngoai)',ch,25)):
        out.append(f'### {title}'); out+= [f'{100*v/n:5.1f}%  {f}' for f,v in c.most_common(m)]
p=f'audit/audit-0.7.4/evidence/note9/cpu_{name}.txt'; open(p,'w',encoding='utf-8').write('\n'.join(out)); print(p, {names[i]:len(st[i]) for i in st})
adb('forward','--remove','tcp:'+lp)

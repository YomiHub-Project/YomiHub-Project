# Do thoi gian thanh dieu khien hien sau mot cu cham (trinh phat, man dung). adb input tap gui ca su kien re nhu but/chuot.
# python n9_do_thanh_dk.py [x y]  -> in do sang dai nut tren cung theo thoi gian. Can NOTE9_SERIAL.
import subprocess,sys,os
ADB=[os.path.expandvars(r'%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe'),'-s',os.environ['NOTE9_SERIAL']]
x,y=(sys.argv[1:3]+['720','800'])[:2] if len(sys.argv)>2 else ('720','800'); N=34; R=(60,80); D='/data/local/tmp/yhd'
if 'com.yomihub.app/' not in subprocess.run(ADB+['shell','dumpsys window | grep mCurrentFocus'],capture_output=True,text=True).stdout: sys.exit('APP KHONG O TRUOC')
sh=f'mkdir -p {D}; i=0; date +%s.%N; (sleep 1.5; date +%s.%N > {D}/tap; input tap {x} {y}) & while [ $i -lt {N} ]; do date +%s.%N; screencap > {D}/f; dd if={D}/f of={D}/$i bs=5760 skip={R[0]} count={R[1]} 2>/dev/null; i=$((i+1)); done; wait; echo T $(cat {D}/tap)'
o=subprocess.run(ADB+['shell',sh],capture_output=True,text=True).stdout.split('\n'); ts=[float(l) for l in o if l.strip().replace('.','').isdigit()][1:]; tap=float([l for l in o if l.startswith('T ')][0][2:])
for i,t in enumerate(ts[:N]):
    b=subprocess.run(ADB+['exec-out','cat',f'{D}/{i}'],capture_output=True).stdout
    g=b[0::4]; s=sum(1 for v in g if v>200); print(f'{t-tap:+.2f}s  diem sang {s:5d}', 'HIEN' if s>300 else '-')
subprocess.run(ADB+['shell',f'rm -r {D}'])

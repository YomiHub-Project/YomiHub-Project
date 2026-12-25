# Chay mot chuoi lenh tren Note 9, chen 'C' = chup raw nhanh; ghep thanh anh nho. python n9_chup_nhanh.py "sleep 5; input tap 720 700; C; ..."
import subprocess,sys,os
from PIL import Image
ADB=[os.path.expandvars(r'%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe'),'-s',os.environ['NOTE9_SERIAL']]; T='/data/local/tmp/yhc'
n=0; parts=[]
for s in sys.argv[1].split(';'):
    if s.strip()=='C': parts.append(f'screencap {T}{n}.raw'); n+=1
    else: parts.append(s)
f=subprocess.run(ADB+['shell','dumpsys window | grep mCurrentFocus'],capture_output=True,text=True).stdout
if 'com.yomihub.app/' not in f: sys.exit('APP KHONG O TRUOC')
subprocess.run(ADB+['shell',';'.join(parts)]); c=Image.new('RGB',(250*n,510))
for i in range(n):
    b=subprocess.run(ADB+['exec-out','cat',f'{T}{i}.raw'],capture_output=True).stdout
    im=Image.frombytes('RGBA',(1440,2960),b[-1440*2960*4-(len(b)-1440*2960*4-16 if len(b)>1440*2960*4+16 else 0):][:1440*2960*4] if len(b)<1440*2960*4+16 else b[16:16+1440*2960*4]).convert('RGB'); c.paste(im.resize((245,503)),(250*i,0))
subprocess.run(ADB+['shell',f'rm {T}*.raw']); c.save('audit/audit-0.7.4/evidence/note9/PRIVATE_nho_op.png'); print(n,'anh')

# tv_remote_074.py <adb> <ev> <tien_to> phim... : dieu khien ao co deviceId that (uinput), chup sau moi phim.
# "adb input keyevent" gui deviceId=-1 nen Flutter khong hien tieu diem Material (focus_manager.dart).
import subprocess,sys,json,time
adb,ev,pre,*keys=sys.argv[1:]; S=[adb,'-s','emulator-5554']
K={'U':103,'D':108,'L':105,'R':106,'OK':353,'B':158}
def front(): return b'com.yomihub.app/' in subprocess.run(S+['shell','dumpsys window | grep mCurrentFocus'],capture_output=True).stdout
if not front(): sys.exit('APP KHONG O TRUOC')
p=subprocess.Popen(S+['shell','uinput','-'],stdin=subprocess.PIPE)
def w(o): p.stdin.write((json.dumps({"id":1,**o})+'\n').encode()); p.stdin.flush()
w({"command":"register","name":"YH test remote","vid":6353,"pid":11277,"bus":"usb","configuration":[{"type":100,"data":[1]},{"type":101,"data":list(K.values())}]}); time.sleep(2.5)
for n,k in enumerate(keys,1):
    k,_,t=k.partition(':')
    if not front(): print('APP KHONG O TRUOC sau',n-1,'phim'); break
    w({"command":"inject","events":[1,K[k],1,0,0,0]}); time.sleep(.05); w({"command":"inject","events":[1,K[k],0,0,0,0]})
    time.sleep(float(t) if t else 2.2 if k in('OK','B') else .8)
    open(f'{ev}/PRIVATE_{pre}{n}.png','wb').write(subprocess.run(S+['exec-out','screencap','-p'],capture_output=True).stdout)
p.stdin.close(); p.wait(10)

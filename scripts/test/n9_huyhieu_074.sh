#!/bin/bash
# Chup the dau Thu vien + so tren nut Cap nhat $1 lan, cach nhau ~3-4 s (xem huy hieu sau khi mot truyen vua cap nhat)
. scripts/test/n9_074.sh; fg; n=${1:-10}
for i in $(seq 1 $n); do $A exec-out screencap -p > "$EV/PRIVATE_t$i.png"; echo -n "$(date +%T) "; sleep 2; done; echo
python -c "
from PIL import Image
n=$n; c=Image.new('RGB',(2000,500*((n+4)//5)))
for i in range(n):
    im=Image.open('$EV/PRIVATE_t%d.png'%(i+1)).convert('RGB'); a=im.crop((0,1260,1440,2560)).resize((395,357)); b=im.crop((100,2600,700,2760)).resize((395,105))
    x=(i%5)*400; y=(i//5)*500; c.paste(a,(x,y)); c.paste(b,(x,y+360))
c.save('$EV/PRIVATE_nho_op.png')"

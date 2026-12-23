# tv_diff_074.py <ev> anh0 anh1 ... : vung diem anh doi giua hai anh lien tiep (None = khong co dau hieu tieu diem)
import sys
from PIL import Image,ImageChops
ev,*n=sys.argv[1:]; I=[Image.open(f'{ev}/PRIVATE_{x}.png').convert('RGB') for x in n]
for k in range(1,len(n)):
    d=ImageChops.difference(I[k-1],I[k]); print(n[k-1],'->',n[k],d.getbbox(),[e[1] for e in d.getextrema()])

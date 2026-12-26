"""python tools/launcher_pic.py <screenshot> <version id>   Cuts a launcher picture out of a screenshot, without the numbers round the edge."""
import sys
from PIL import Image
def cut(f,o,box=(.14,.13,.86,.85)):
    a=Image.open(f).convert('RGB'); w,h=a.size; a=a.crop(tuple(int(v) for v in (box[0]*w,box[1]*h,box[2]*w,box[3]*h))); w,h=a.size
    if w*9>h*16: n=h*16//9; a=a.crop(((w-n)//2,0,(w-n)//2+n,h))
    else: n=w*9//16; a=a.crop((0,(h-n)//2,w,(h-n)//2+n))
    a.resize((960,540),Image.LANCZOS).save(o,quality=88)
if __name__=='__main__': cut(sys.argv[1],f'launcher/pics/{sys.argv[2]}.jpg'); print('launcher/pics/%s.jpg'%sys.argv[2])

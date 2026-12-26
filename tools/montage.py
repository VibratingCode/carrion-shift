import sys,glob
from PIL import Image,ImageDraw
out,cols,w=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); fs=[f for a in sys.argv[4:] for f in sorted(glob.glob(a))]
ims=[Image.open(f).convert('RGB') for f in fs]; h=int(w*ims[0].height/ims[0].width); s=Image.new('RGB',(cols*w,-(-len(ims)//cols)*h))
for i,m in enumerate(ims): m=m.resize((w,h)); ImageDraw.Draw(m).text((6,6),fs[i].replace('\\','/').split('/')[-1],fill=(255,255,0)); s.paste(m,(i%cols*w,i//cols*h))
s.save(out)

"""python tools/blender/pairs.py <out png> names...   Old on the left, new on the right: whole body and head of each."""
import sys
from PIL import Image
n=sys.argv[2:]; o=Image.new('RGB',(1800,450*((len(n)+1)//2+0)*1))
for i,k in enumerate(n):
    for j,t in enumerate(('old','new')):
        a=Image.open(f'shots/beast_{k}_{t}.jpg'); X=(i%2)*900+j*450; Y=i//2*450
        o.paste(a.crop((0,0,900,900)).resize((225,225),Image.LANCZOS),(X,Y)); o.paste(a.crop((900,0,1800,900)).resize((225,225),Image.LANCZOS),(X,Y+225)); o.paste(a.crop((2025,0,2475,900)).resize((225,450),Image.LANCZOS),(X+225,Y))
o.save(sys.argv[1])

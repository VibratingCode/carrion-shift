"""Shows the material sheets as lit squares: python tools/blender/look.py <sheet png> <out png>"""
import sys,numpy as np
from PIL import Image
a=np.asarray(Image.open(sys.argv[1])).astype(float)/255; n=a.shape[1]; k=a.shape[0]//n; o=Image.new('RGB',(4*420,(k+3)//4*420))
for i in range(k):
    q=a[i*n:i*n+840,:840]; x=(q[...,0]-.5)*2; y=(q[...,1]-.5)*2; z=np.sqrt(np.clip(1-x*x-y*y,.01,1)); d=np.clip(-.5*x-.55*y+.67*z,0,1); c=(d*.5+.08)*(q[...,2]*.9+.4)+np.clip(-.28*x-.3*y+.91*z,0,1)**(2/(q[...,3]**4+.004))*(1.1-q[...,3])*.8
    o.paste(Image.fromarray((np.clip(c,0,1)**.6*255).astype(np.uint8)).resize((420,420)),((i%4)*420,i//4*420))
o.save(sys.argv[2])

"""python hinge.py   Moves the hinge of the husk's jaw to where a jaw has one, in the baked animation. Reads build/husk/old, writes tools/bake/raw/husk.tex and both meta.json"""
import numpy as np,json,os,sys,shutil; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from head import HINGE,EYES
raw='tools/bake/raw/husk.tex'; keep='build/husk/old/husk.tex'; os.path.exists(keep) or shutil.copy(raw,keep); meta=json.load(open('models/meta.json',encoding='utf8'))['husk']; n=len(meta['names']); d=np.fromfile(keep,np.float32).reshape(-1,n,3,4).copy(); H,J=meta['names'].index('head'),meta['names'].index('jaw'); sq=lambda m:np.concatenate([m,np.tile([[[0,0,0,1]]],(len(m),1,1))],1).astype(float); h,j=sq(d[:,H]),sq(d[:,J]); L=np.linalg.inv(h)@j; out=np.zeros_like(L); worst=0
for i,m in enumerate(L):
    a=np.arctan2(m[2,1],m[1,1]); worst=max(worst,abs(a)); a*=.62; c,s=np.cos(a),np.sin(a); R=np.eye(4); R[1:3,1:3]=[[c,-s],[s,c]]; T=np.eye(4); T[:3,3]=HINGE; U=np.eye(4); U[:3,3]=-HINGE; out[i]=T@R@U
d[:,J]=(h@out)[:,:3]; d.astype(np.float32).tofile(raw); print('hinge',d.shape,'widest',worst)
for p in('models/meta.json','tools/bake/raw/meta.json'): m=json.loads(open(p,encoding='utf8').read()); m['husk']['piv'][J]=[round(float(q),4) for q in HINGE]; m['husk']['eyes']=[[round(float(x),4) for j,x in enumerate(e)] for e in EYES]; open(p,'w',encoding='utf8',newline='').write(json.dumps(m,separators=(',',':'),ensure_ascii=False))

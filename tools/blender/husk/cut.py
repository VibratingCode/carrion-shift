"""blender -b -P cut.py   The body the game draws: the coarse sculpt with everything nobody can ever see taken out, then thinned."""
import bpy,sys,os,numpy as np,time
sys.path.insert(0,'tools/blender/husk'); from common import *
from head import EYES
def balls(v,f):
    """Real round eyes: the coarse ones out, the lids kept clear of them, two smooth ones in."""
    v=v.copy()
    for x,y,z_,r,*g in EYES:
        c=np.array([x,y,z_]); g=np.array(g); d=v-c; l=np.linalg.norm(d,axis=1); s=l-r*1.045; m=(s[f]<0).sum(1); keep=[f[m==0]]; new={}; add=[] # the lids are cut along the ball
        def at(i,j):
            k=(min(i,j),max(i,j))
            if k not in new: t=s[i]/(s[i]-s[j]); new[k]=len(v)+len(add); add.append(v[i]+(v[j]-v[i])*t)
            return new[k]
        F=[]
        for q in f[(m>0)&(m<3)]:
            n=(s[q]<0).sum(); j=int(np.argmax(s[q]<0) if n==1 else np.argmax(s[q]>=0)); p0,p1,p2=(int(q[(j+w)%3]) for w in range(3))
            if n==1: x_,y_=at(p1,p0),at(p2,p0); F+=[[x_,p1,p2],[x_,p2,y_]]
            else: F.append([p0,at(p0,p1),at(p0,p2)])
        f=np.vstack(keep+[np.array(F,int).reshape(-1,3)]); v=np.vstack([v,np.array(add).reshape(-1,3)])
        a=np.cross([0,1,0],g); a/=np.linalg.norm(a); b=np.cross(g,a); R,N=14,32; t=np.linspace(0,2.0,R+1)[1:]; w=np.arange(N)*2*np.pi/N; P=c+r*np.concatenate([[g],(np.cos(t)[:,None,None]*g+np.sin(t)[:,None,None]*(np.cos(w)[:,None]*a+np.sin(w)[:,None]*b)).reshape(-1,3)]); n=np.roll(np.arange(N),-1); F=[np.column_stack([np.zeros(N,int),1+np.arange(N),1+n])]
        for i in range(R-1): p,q=1+i*N,1+(i+1)*N; F+=[np.column_stack([p+np.arange(N),q+np.arange(N),q+n]),np.column_stack([p+np.arange(N),q+n,p+n])]
        f=np.vstack([f,np.vstack(F)+len(v)]); v=np.vstack([v,P])
    u,i=np.unique(f,return_inverse=True); return v[u],i.reshape(-1,3)
start(); z=np.load('build/husk/low.npz'); o=quads('low',z['v'],z['q']); shrink(o,.0014); modify(o,'TRIANGULATE'); n=len(o.data.polygons); modify(o,'DECIMATE',ratio=620000/n,use_collapse_triangulate=True); print('thin',n,len(o.data.polygons),flush=True)
ao=vertex_ao(o,.6,96); v,f=arrays(o); hid=ao<.0035; keep=~hid[f].all(1); print('hidden faces',(~keep).sum())
# a ring of margin, then crumbs away
at=np.zeros(len(v),bool); at[f[keep]]=True
for _ in range(2): k=at[f].any(1); at[f[k]]=True
f=f[at[f].all(1)]; L=np.arange(len(v))
while True:
    m=L[f].min(1); N=L.copy()
    for j in range(3): np.minimum.at(N,f[:,j],m)
    N=N[N]
    if (N==L).all(): break
    L=N
c=np.bincount(L[f[:,0]],minlength=len(v)); f=f[c[L[f[:,0]]]>90]; u,i=np.unique(f,return_inverse=True); v=v[u]; f=i.reshape(-1,3); print('left',len(f),flush=True)
v,f=part_ways(v,f); q=tris('body',v,f); modify(q,'DECIMATE',ratio=min(1,172000/len(f)),use_collapse_triangulate=True); v,f=arrays(q); v,f=part_ways(v,f); v,f=balls(v,f); np.savez('build/husk/body_low.npz',v=v,f=f); print('CUT',len(v),len(f))
q=tris('t',v,f); modify(q,'DECIMATE',ratio=11000/len(f),use_collapse_triangulate=True); print('CUT light',len(q.data.polygons))

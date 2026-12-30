"""python tools/blender/husk/sculpt.py <cell in mm> [x0 y0 z0 x1 y1 z1]   Writes build/husk/clay.npz"""
import sys,os,time; os.environ['OMP_NUM_THREADS']='1'; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from field import *
from multiprocessing import Pool
def look(a):
    p,L=a; m,s,w=layers(p,L,True); k,t=skin(p,s); out=np.zeros((len(p),4)); out[:,0]=np.where(cloth(p)<np.minimum(m,k),-2,np.where(k<m,-1,w)); out[:,3]=np.minimum(t,.2); own=np.where(k<m)[0]
    for o in L:
        c=(w==o.i)
        if c.any() and not o.sub: _,S,TH=dist(o,p[c],True); out[c,1]=S; out[c,2]=TH
    return out
def look_block(a): i,p=a; c=(p.min(0)+p.max(0))/2; return i,look((p,near(P,c,np.linalg.norm(p.max(0)-p.min(0))/2+.01)))
def seen(v,pool,step=.03):
    k=np.floor(v/step).astype(int); k-=k.min(0); k=(k[:,0]*999+k[:,1])*999+k[:,2]; od=np.argsort(k,kind='stable'); cut=np.flatnonzero(np.diff(k[od]))+1; out=np.zeros((len(v),4))
    for i,r in pool.imap_unordered(look_block,[(i,v[i]) for i in np.split(od,cut)],chunksize=16): out[i]=r
    return out
if __name__=='__main__':
    t0=time.time(); a=[float(q) for q in sys.argv[1:]]; cell=a[0]/1000; lo,hi=(a[1:4],a[4:7]) if len(a)>6 else (None,None)
    with Pool(18) as pool:
        v,q=mesh(fat if os.environ.get('PART')=='low' else field,P,cell,pool,lo,hi); print('mesh',len(v),len(q),f'{time.time()-t0:.0f}s',flush=True); i=seen(v,pool); print('seen',f'{time.time()-t0:.0f}s')
    np.savez(f"build/husk/{os.environ.get('PART','clay')}.npz",v=v.astype(np.float32),q=q.astype(np.int32),i=i.astype(np.float32),cell=cell)

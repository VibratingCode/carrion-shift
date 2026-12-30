"""python fit.py   Which bone carries what, a flat layout for the skin, and the plain colours the far crowd falls back on."""
import sys,os,time; os.environ['OMP_NUM_THREADS']='1'; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.path.insert(1,os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from paint import *
from sculpt import seen
import sheet,json
NAMES=json.load(open('models/meta.json'))['husk']['names']; PAR=[int(q) for q in json.load(open('models/meta.json'))['husk']['parents']]
def bones(a):
    p,i=a; c=(p.min(0)+p.max(0))/2; L=near(P,c,np.linalg.norm(p.max(0)-p.min(0))/2+.05); D=np.full((len(p),len(NAMES)),9.)
    for o in L:
        if o.sub: continue
        d=np.maximum(dist(o,p),0); b=NAMES.index(o.b); D[:,b]=np.minimum(D[:,b],d)
    W=np.exp(-(D-D.min(1,keepdims=True))/.020); w=i[:,0].astype(int); s=i[:,1]
    for k in np.unique(w[w>=0]): # a tooth, a buckle or a finger belongs to one bone; what is strung from one to another is shared
        o=P[k]; z=w==k
        if o.m in('tooth','gum','claw','eye','metal','badge','lace','tongue') or o.b[0]=='k' and o.m in('leather','rubber'): W[z]=0; W[z,NAMES.index(o.b)]=1
        if o.m=='sinew' and o.P[0][1]>1.66 or (o.b=='head' and o.m=='muscle' and o.t==0 and o.P[-1][1]<1.64): W[z]=0; g=st(s[z],.10,.92); W[z,NAMES.index('jaw')]=g; W[z,NAMES.index('head')]=1-g
    y=p[:,1]; shaft=(p[:,0]>.05)&(np.abs(p[:,0]-.176)<.09)&(y<.30)&(y>.10)
    for S_,sd in(('L',1),('R',-1)):
        z=(w==-2)&(p[:,0]*sd>0)
        if z.any(): W[z]=0; t=st(y[z],.46,.62); u=st(y[z],.86,1.0)*(1-0*t); W[z,NAMES.index('s'+S_)]=(1-t); W[z,NAMES.index('t'+S_)]=t*(1-u); W[z,NAMES.index('root')]=t*u
    z=shaft&(w>=0)&np.array([P[max(k,0)].b=='kL' for k in w])
    if z.any(): W[z]=0; g=st(y[z],.09,.17); W[z,NAMES.index('sL')]=g; W[z,NAMES.index('kL')]=1-g
    b0=W.argmax(1); r=np.arange(len(p)); best=np.zeros(len(p)); b1=b0.copy()
    for j in range(len(NAMES)):
        ok=(np.array(PAR)[b0]==j)|(PAR[j]==b0); ok&=(j!=b0); q=np.where(ok,W[:,j],0); g=q>best; best[g]=q[g]; b1[g]=j
    return np.column_stack([b0,b1,W[r,b0]/(W[r,b0]+best+1e-12)])
if __name__=='__main__':
    t0=time.time(); z=np.load('build/husk/body_low.npz'); v,f=z['v'],z['f']; f=f[~np.isnan(v[f]).any((1,2))]; u,i=np.unique(f,return_inverse=True); v=v[u]; f=i.reshape(-1,3)
    n=np.zeros_like(v); e=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
    for j in range(3):
        for k in range(3): n[:,k]+=np.bincount(f[:,j],e[:,k],len(v))
    n=unit(n)
    with Pool(18) as pool:
        i=seen(v,pool); cut=np.array_split(np.argsort(np.floor(v[:,1]/.04)*50+np.floor(v[:,0]/.04)),max(1,len(v)//900)); W=np.zeros((len(v),3)); C_=np.zeros((len(v),3)); R=np.zeros(len(v)); S=np.zeros((len(v),4))
        for c,b in zip(cut,pool.map(bones,[(v[c],i[c]) for c in cut])): W[c]=b
        for c,(h,cc,r,s) in zip(cut,pool.map(work,[(v[c],n[c],i[c]) for c in cut])): C_[c]=cc;R[c]=r;S[c]=s
    print('bones',f'{time.time()-t0:.0f}s',np.bincount(W[:,0].astype(int),minlength=15),flush=True)
    a,b=sheet.pairs(f); fn=unit(e); so=fn.copy()
    for _ in range(14): so=unit(so+sum(np.stack([np.bincount(x,so[y,k],len(f)) for k in range(3)],1) for x,y in((a,b),(b,a))))
    G=np.vstack([np.eye(3),-np.eye(3)]); own=(so@G.T).argmax(1); I=sheet.joined(own,a,b)
    for turn in range(40): # crumbs go to the neighbour they share the longest border with
        n_=I.max()+1; cnt=np.bincount(I); d=unit(np.stack([np.bincount(I,e[:,k]) for k in range(3)],1)); x=np.r_[I[a],I[b]]; y=np.r_[I[b],I[a]]; w=(x!=y)&(cnt[x]<160)&((cnt[y]>cnt[x])|((cnt[y]==cnt[x])&(y>x)))&((d[x]*d[y]).sum(1)>(-.25 if turn<25 else -.75)); 
        if not w.any(): break
        k,c=np.unique(x[w].astype(np.int64)*n_+y[w],return_counts=True); od=np.argsort(c); to=np.arange(n_); to[(k//n_)[od]]=(k%n_)[od]
        for _ in range(12): to=to[to]
        I=np.unique(to[I],return_inverse=True)[1].ravel()
    for turn in range(3): # nothing may close up on itself: a tooth is cut into a front and a back
        n_=I.max()+1; rim=np.bincount(I[a[I[a]!=I[b]]],minlength=n_)+np.bincount(I[b[I[a]!=I[b]]],minlength=n_); x=np.bincount(I,fn@A(1,0,0)*0+1,n_); d=np.linalg.norm(np.stack([np.bincount(I,e[:,k],n_) for k in range(3)],1),axis=1)/np.bincount(I,np.linalg.norm(e,axis=1),n_); shut=(rim<2.2*np.sqrt(x))&(d<.45); print('closed pieces',shut.sum())
        if not shut.any(): break
        ax=[so@A(.25,.05,1),so@A(1,.05,.2),so@A(.1,1,.1)][turn]; I=sheet.joined(I*2+np.where(shut[I],ax>0,0),a,b)
    cnt=np.bincount(I); mid=v[f].mean(1); cy=np.stack([np.bincount(I,mid[:,k])/cnt for k in range(3)],1); print(f'layout {len(cnt)} pieces, {(cnt<30).sum()} tiny, {time.time()-t0:.0f}s')
    big=np.where((cy[:,1]>1.53)&(np.abs(cy[:,0])<.1)&(cy[:,2]>.04),1.75,np.where((cy[:,1]<.80)&(np.abs(cy[:,0])>.34),1.25,np.where((cy[:,1]<1.0),.85,1.)))
    np.savez('build/husk/fit.npz',v=v,f=f,piece=I,big=big,w=W,c=C_,r=R,s=S)

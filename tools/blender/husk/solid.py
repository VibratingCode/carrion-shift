"""A small sculpting engine. Bones, muscles and skin are swept shapes; blocks near the surface are measured by all cores at once and joined into one mesh."""
import numpy as np,copy
A=lambda *a:np.array(a,float)
def unit(v): v=np.asarray(v,float); return v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-12)
def _h(i,j,k):
    h=(i*374761393+j*668265263+k*1274126177)&0xffffffff; h=((h^(h>>13))*1103515245)&0xffffffff; return ((h^(h>>16))&0xffffff)/16777216.
def noise(p,f=1.,o=0.):
    """0 to 1, smooth. f may be a number or one per axis."""
    q=p*np.asarray(f,float)+o+100.; i=np.floor(q).astype(np.int64); t=q-i; t=t*t*t*(t*(t*6-15)+10); x,y,z=i.T; u,v,w=t.T; g=lambda a,b,c:_h(x+a,y+b,z+c)
    a=g(0,0,0)*(1-u)+g(1,0,0)*u; b=g(0,1,0)*(1-u)+g(1,1,0)*u; c=g(0,0,1)*(1-u)+g(1,0,1)*u; d=g(0,1,1)*(1-u)+g(1,1,1)*u
    return (a*(1-v)+b*v)*(1-w)+(c*(1-v)+d*v)*w
ROT=np.array([[.36,.48,-.8],[-.8,.6,0],[.48,.64,.6]])
def fbm(p,f,n=4,o=0.,g=.5):
    r=0; a=1; s=0; f=np.asarray(f,float)
    for i in range(n): r=r+a*noise(p@ROT.T if i%2 else p,f,o+i*17.3); s+=a; a*=g; f=f*2.03
    return r/s
def ridge(p,f,n=3,o=0.):
    r=0; a=1; s=0; f=np.asarray(f,float)
    for i in range(n): r=r+a*(1-np.abs(2*noise(p@ROT.T if i%2 else p,f,o+i*9.1)-1)); s+=a; a*=.5; f=f*2.1
    return r/s
def spline(P,n):
    P=np.asarray(P,float)
    if len(P)==2: return P[0]+(P[1]-P[0])*np.linspace(0,1,2)[:,None],np.linspace(0,1,2)
    Q=np.vstack([2*P[0]-P[1],P,2*P[-1]-P[-2]]); out=[];at=[]; m=len(P)-1
    for i in range(m):
        a,b,c,d=Q[i:i+4]
        for t in np.arange(n)/n: out.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)); at.append((i+t)/m)
    out.append(P[-1]); at.append(1.); return np.array(out),np.array(at)
class Prim: pass
class Model:
    def __init__(s): s.p=[]
    def add(s,o,bone,mat,k,ks,off,sub,seed,fib,layer):
        o.b=bone;o.m=mat;o.k=k;o.ks=ks;o.off=off;o.sub=sub;o.i=len(s.p);o.seed=seed if seed is not None else len(s.p)*1.37;o.fib=fib;o.layer=layer;s.p.append(o);return o
    def tube(s,bone,pts,ra,rb=None,n=None,mat='muscle',k=.003,ks=.02,off=.003,sub=False,seed=None,fib=0,layer=0,steps=4,prof=None):
        """pts: control points. ra: half width at them, rb: half thickness, n: which way the thickness points (one, or one each)."""
        o=Prim(); o.t=0; Q,at=spline(pts,steps); c=np.linspace(0,1,len(pts)); f=lambda r:np.interp(at,np.linspace(0,1,len(np.atleast_1d(r))),np.atleast_1d(r)) if np.ndim(r) else np.full(len(at),float(r))
        o.round=rb is None and prof is None; a=f(ra); b=a.copy() if rb is None else f(rb)
        if prof is not None: w=prof(at); a=a*w; b=b*w
        T=unit(np.gradient(Q,axis=0)); N=np.asarray(n if n is not None else [.3,.2,.93],float)
        N=np.stack([np.interp(at,np.linspace(0,1,len(N)),N[:,j]) for j in range(3)],1) if N.ndim==2 else np.tile(N,(len(Q),1)); N=unit(N-T*(N*T).sum(1,keepdims=True))
        o.P=Q;o.a=np.maximum(a,2e-4);o.bb=np.maximum(b,2e-4);o.N=N;o.at=at; o.len=np.linalg.norm(np.diff(Q,axis=0),axis=1).sum(); r=max(o.a.max(),o.bb.max()); o.lo=Q.min(0)-r;o.hi=Q.max(0)+r; return s.add(o,bone,mat,k,ks,off,sub,seed,fib,layer)
    def ball(s,bone,c,r,mat='muscle',rot=None,k=.006,ks=.02,off=.003,sub=False,seed=None,fib=0,layer=0,box=None):
        o=Prim(); o.t=1 if box is None else 2; o.c=np.asarray(c,float); o.r=np.asarray(r,float)*np.ones(3); o.box=box; o.R=np.eye(3) if rot is None else euler(*rot); m=np.abs(o.R.T)@o.r if box else np.sqrt((o.R.T**2)@(o.r**2)); o.lo=o.c-m;o.hi=o.c+m;o.len=2*o.r.max(); return s.add(o,bone,mat,k,ks,off,sub,seed,fib,layer)
def euler(x=0,y=0,z=0):
    c,s=np.cos,np.sin; X=np.array([[1,0,0],[0,c(x),s(x)],[0,-s(x),c(x)]]);Y=np.array([[c(y),0,-s(y)],[0,1,0],[s(y),0,c(y)]]);Z=np.array([[c(z),s(z),0],[-s(z),c(z),0],[0,0,1]]); return X@Y@Z
def part(o,c,r):
    """The same shape with only the stretches of it that come anywhere near."""
    if o.t: return o
    a=o.P[:-1];e=o.P[1:]-a; h=np.clip(((c-a)*e).sum(1)/((e*e).sum(1)+1e-12),0,1); d=np.linalg.norm(c-a-e*h[:,None],axis=1)-np.maximum(np.maximum(o.a[:-1],o.a[1:]),np.maximum(o.bb[:-1],o.bb[1:])); at=np.flatnonzero(d<r)
    if not len(at): return None
    q=copy.copy(o); q.use=at; return q
def dist(o,p,full=False):
    """How far p is from the shape; with full also how far along it and which way round."""
    if o.t:
        q=(p-o.c)@o.R.T
        if o.t==2: w=np.abs(q)-o.r+o.box; d=np.linalg.norm(np.maximum(w,0),axis=1)+np.minimum(w.max(1),0)-o.box
        else: a=q/o.r; k0=np.linalg.norm(a,axis=1); d=k0*(k0-1)/(np.linalg.norm(a/o.r,axis=1)+1e-9)
        if not full: return d
        return d,np.clip(q[:,1]/o.r[1]*.5+.5,0,1),np.arctan2(q[:,0],q[:,2])
    best=np.full(len(p),1e3); S=np.zeros(len(p)); TH=np.zeros(len(p))
    for i in getattr(o,'use',range(len(o.P)-1)):
        a=o.P[i];e=o.P[i+1]-a;L=e@e;v=p-a;h=(v@e)/L; hc=np.clip(h,0,1);v=v-hc[:,None]*e;ax=e/np.sqrt(L); N=o.N[i]+(o.N[i+1]-o.N[i])*hc[:,None]; w=v@ax; nn=(v*N).sum(1); W=np.cross(ax,N); u=(v*W).sum(1)
        ra=o.a[i]+(o.a[i+1]-o.a[i])*hc; rb=o.bb[i]+(o.bb[i+1]-o.bb[i])*hc; m=np.minimum(ra,rb); x,y,z=u/ra,nn/rb,w/m; k0=np.sqrt(x*x+y*y+z*z); d=k0*(k0-1)/(np.sqrt((x/ra)**2+(y/rb)**2+(z/m)**2)+1e-9)
        if o.round: d=np.sqrt((v*v).sum(1))-ra # the same all round, whichever way it is said to face
        if full: c=d<best; S=np.where(c,o.at[i]+(o.at[i+1]-o.at[i])*hc,S); TH=np.where(c,np.arctan2(x,y),TH)
        best=np.minimum(best,d)
    return (best,S,TH) if full else best
def smin(a,b,k): h=np.maximum(k-np.abs(a-b),0)/k; return np.minimum(a,b)-h*h*k*.25
def smax(a,b,k): return -smin(-a,-b,k)
def near(prims,c,r): return [q for q in (part(o,c,r+max(o.k,o.ks)*2.+.012) for o in prims if (np.maximum(np.maximum(o.lo-c,c-o.hi),0)**2).sum()**.5<r+max(o.k,o.ks)*2.+.012) if q is not None]
N=24
def _block(a):
    field,prims,key,lo,cell=a; g=np.arange(N+1); I=np.stack(np.meshgrid(g,g,g,indexing='ij'),-1).reshape(-1,3); G=I+np.array(key)*N; p=lo+G*cell; L=near(prims,p.mean(0),cell*N*.9)
    if not L: return None
    c9=(I%8==0).all(1); f=field(p[c9],L)
    if np.abs(f).min()>cell*11: return None
    f=field(p,L).reshape((N+1,)*3); s=f<0
    if s.all() or not s.any(): return None
    c=[f[i:N+i,j:N+j,k:N+k] for i in(0,1) for j in(0,1) for k in(0,1)]; m=sum((q<0).astype(int) for q in c); at=(m>0)&(m<8); C=[q[at] for q in c]; X=np.zeros((at.sum(),3)); n=np.zeros(at.sum()); off=[(i,j,k) for i in(0,1) for j in(0,1) for k in(0,1)]
    for a_ in range(8):
        for ax in range(3):
            if off[a_][ax]: continue
            b_=a_|(4>>ax); u,v=C[a_],C[b_]; x=(u<0)!=(v<0); t=np.where(x,u/np.where(x,u-v,1),0); e=np.array(off[a_],float)[None].repeat(len(t),0); e[:,ax]+=t; X+=e*x[:,None]; n+=x
    cells=np.argwhere(at)+np.array(key)*N; pos=lo+(cells+X/n[:,None])*cell; E=[]
    for ax in range(3):
        sl=[slice(0,N)]*3; s2=list(sl); s2[ax]=slice(1,N+1); a0=s[tuple(sl)];b0=s[tuple(s2)]; q=np.argwhere(a0!=b0); E.append((q+np.array(key)*N,a0[tuple(q.T)]))
    return cells,pos,E
def mesh(field,prims,cell,pool,lo=None,hi=None):
    lo=np.min([o.lo for o in prims if not o.sub],0)-.03 if lo is None else A(*lo); hi=np.max([o.hi for o in prims if not o.sub],0)+.03 if hi is None else A(*hi); n=np.ceil((hi-lo)/cell/N).astype(int); K=np.stack(np.meshgrid(*[np.arange(q) for q in n],indexing='ij'),-1).reshape(-1,3); c=lo+(K+.5)*N*cell; R=cell*N*.87
    ok=np.zeros(len(K),bool)
    for i in range(0,len(K),4000):
        q=np.full(len(c[i:i+4000]),1e3)
        for o in prims:
            if not o.sub: q=np.minimum(q,(np.maximum(np.maximum(o.lo-c[i:i+4000],c[i:i+4000]-o.hi),0)**2).sum(1)**.5)
        ok[i:i+4000]=q<R+.02
    r=[q for q in pool.imap_unordered(_block,[(field,prims,tuple(int(z) for z in k),lo,cell) for k in K[ok]],chunksize=8) if q]
    cells=np.concatenate([q[0] for q in r]); pos=np.concatenate([q[1] for q in r]); D=(n+2)*N; key=lambda q:((q[:,0]+1)*D[1]+q[:,1]+1)*D[2]+q[:,2]+1; ck=key(cells); od=np.argsort(ck); ck=ck[od]; pos=pos[od]; F=[]
    for ax in range(3):
        q=np.concatenate([z[2][ax][0] for z in r]); s=np.concatenate([z[2][ax][1] for z in r]); u=np.eye(3,dtype=int)[(ax+1)%3]; v=np.eye(3,dtype=int)[(ax+2)%3]; ids=[]; good=np.ones(len(q),bool)
        for w in(-u-v,-v,0*u,-u): k=key(q+w); i=np.minimum(np.searchsorted(ck,k),len(ck)-1); good&=ck[i]==k; ids.append(i)
        Q=np.stack(ids,1); Q=np.where(s[:,None],Q,Q[:,::-1])[good]; F.append(Q)
    return pos,np.concatenate(F)
def normals(v,q):
    e=np.cross(v[q[:,2]]-v[q[:,0]],v[q[:,3]]-v[q[:,1]]); n=np.zeros_like(v)
    for j in range(4):
        for k in range(3): n[:,k]+=np.bincount(q[:,j],e[:,k],len(v))
    return unit(n)

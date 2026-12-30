"""Cuts a sculpt into flat pieces and packs them on one square sheet. Plain numpy, so it can be tested without Blender."""
import numpy as np
def unit(a): return a/(np.linalg.norm(a,axis=-1,keepdims=True)+1e-12)
def pairs(f):
    ed=np.sort(np.concatenate([f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]]),1); fi=np.tile(np.arange(len(f)),3); o=np.lexsort((ed[:,1],ed[:,0])); ed=ed[o]; fi=fi[o]; s=np.all(ed[1:]==ed[:-1],1); return fi[:-1][s],fi[1:][s]
def joined(key,a,b): # pieces that really hang together
    n=len(key); L=np.arange(n); s=key[a]==key[b]; a=a[s]; b=b[s]
    while True:
        m=np.minimum(L[a],L[b]); N=L.copy(); np.minimum.at(N,L[a],m); np.minimum.at(N,L[b],m); N=N[N]; N=N[N]
        if (N==L).all(): break
        L=N
    return np.unique(L,return_inverse=True)[1].ravel()
def cut(v,f,own):
    a,b=pairs(f); n=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); area=np.linalg.norm(n,axis=1); un=unit(n); nb=[(a,b),(b,a)]
    soft=un.copy()
    for _ in range(4): soft=unit(soft+sum(np.stack([np.bincount(x,soft[y,k],len(f)) for k in range(3)],1) for x,y in nb))
    face=lambda I:unit(np.stack([np.bincount(I,n[:,k]) for k in range(3)],1)+1e-9)
    I=joined(own,a,b)
    for turn in range(7):
        d=face(I); bad=(un*d[I]).sum(1)<.12
        if turn==6 or not bad.any(): break
        k=np.argmax(np.abs(soft),1); k=k*2+(soft[np.arange(len(f)),k]>0); I=joined(np.where(bad,len(f)+I*6+k,I),a,b)
        for _ in range(12): # crumbs go to a neighbour that sees them from the front
            size=np.bincount(I,area); small=(np.bincount(I)[I]<110)|(size[I]<size.sum()*2e-5); d=face(I); new=I.copy(); best=np.full(len(f),.22)
            for x,y in nb:
                w=small[x]&(I[x]!=I[y])&(size[I[y]]>size[I[x]]); x=x[w]; y=y[w]; q=(un[x]*d[I[y]]).sum(1); o=np.argsort(q); x=x[o]; y=y[o]; q=q[o]; g=q>best[x]; new[x[g]]=I[y[g]]; best[x[g]]=q[g]
            if (new==I).all(): break
            I=joined(new,a,b)
    tall=np.ptp(v,0).max(); mid=v[f].mean(1)
    for turn in range(4): # where a piece lies over itself, the far layer becomes a piece of its own
        d=face(I); m=flat(v,f,I,d).mean(1); cell=(m/(np.sqrt(area.sum()/2)/700)).astype(np.int64); depth=(mid*d[I]).sum(1); o=np.lexsort((depth,cell[:,1],cell[:,0],I)); same=(I[o][1:]==I[o][:-1])&(cell[o][1:]==cell[o][:-1]).all(1)&(np.diff(depth[o])>tall*.006); bad=np.zeros(len(f),bool); bad[o[:-1][same]]=True
        if not bad.any(): break
        for _ in range(4):
            q=bad.copy()
            for p_,q_ in nb: w=bad[p_]&(I[p_]==I[q_])&(np.abs(depth[p_]-depth[q_])<tall*.004); q[q_[w]]=True
            bad=q
        I=joined(np.where(bad,len(f)+I,I),a,b)
    return I,face(I)
def flat(v,f,I,d):
    t1=unit(np.cross(d,[.31,.9,.2])); t2=np.cross(d,t1); q=v[f]; uv=np.stack([(q*t1[I][:,None]).sum(2),(q*t2[I][:,None]).sum(2)],-1)
    for i in np.split(np.argsort(I,kind='stable'),np.cumsum(np.bincount(I))[:-1]): # stand every piece up straight
        p=uv[i].reshape(-1,2); c=p.mean(0); w=np.linalg.eigh(np.cov((p-c).T)+np.eye(2)*1e-15)[1]; p=(p-c)@w; uv[i]=(p-p.min(0)).reshape(-1,3,2)
    return uv
def pack(uv,I,G=512,gap=1):
    n=I.max()+1; e1=uv[:,1]-uv[:,0]; e2=uv[:,2]-uv[:,0]; ar=np.abs(e1[:,0]*e2[:,1]-e1[:,1]*e2[:,0]).sum()/2; groups=np.split(np.argsort(I,kind='stable'),np.cumsum(np.bincount(I))[:-1]); box=np.array([uv[g].reshape(-1,2).max(0) for g in groups]); order=np.argsort(-box.max(1)); s=G*np.sqrt(.52/ar); bary=np.array([(i,j,6-i-j) for i in range(7) for j in range(7-i)])/6.
    while True:
        s*=.955; occ=np.zeros((G,G),bool); at=np.zeros((n,2)); ok=True; tried={}
        for i in order:
            w,h=np.ceil(box[i]*s).astype(int)+1+gap*2
            if w>G or h>G: ok=False; break
            m=np.zeros((h,w),bool); t=uv[groups[i]]*s; big=np.abs(t-t[:,:1]).max()
            b=bary if big<5 else np.array([(p,q,int(big*1.5)-p-q) for p in range(int(big*1.5)+1) for q in range(int(big*1.5)+1-p)])/int(big*1.5)
            p=(np.einsum('kc,ncd->nkd',b,t).reshape(-1,2)).astype(int)+gap; m[p[:,1],p[:,0]]=True
            for _ in range(gap): e=m.copy(); e[1:]|=m[:-1]; e[:-1]|=m[1:]; e[:,1:]|=m[:,:-1]; e[:,:-1]|=m[:,1:]; m=e
            if max(w,h)<=22 or m.mean()>.93: # small ones just need a free box
                c=np.zeros((G+1,G+1),np.int32); c[1:,1:]=occ.cumsum(0).cumsum(1); hit=c[h:,w:]-c[:-h,w:]-c[h:,:-w]+c[:-h,:-w]
            else: hit=np.fft.irfft2(np.fft.rfft2(occ.astype(np.float32),(G*2,)*2)*np.conj(np.fft.rfft2(m.astype(np.float32),(G*2,)*2)),(G*2,)*2)[:G-h+1,:G-w+1]>.5
            free=np.flatnonzero(~(hit>0) if hit.dtype!=bool else ~hit)
            if not len(free): ok=False; break
            y,x=divmod(int(free[0]),hit.shape[1]); occ[y:y+h,x:x+w]|=m; at[i]=(x+gap,y+gap)
        if ok: return (uv*s+at[I][:,None])/G,ar*s*s/G/G

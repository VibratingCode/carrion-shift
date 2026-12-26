"""Turns a built data pack into a version the launcher can install.
python tools/release.py <pack.pck> <id> <title> <notes.txt> [--date YYYY-MM-DD]
Writes dist/<id>/: the pack, <id>.full (whole, gzipped) and <previous>-<id>.patch (only what changed), and dist/versions.json."""
import sys,os,json,gzip,hashlib,struct,shutil,datetime
import numpy as np
N=1024; L=8; B=np.uint64(0x9E3779B97F4A7C15|1)
def powers(b,n):
    p=np.empty(n,np.uint64); p[0]=1
    with np.errstate(over='ignore'): p[1:]=np.multiply.accumulate(np.full(n-1,b,np.uint64)) if n>1 else 0
    return p
INV=np.uint64(pow(int(B),-1,1<<64))
def rolling(d):
    """Hash of every N-byte window that starts on an 8-byte step. Files in a pack start on 32, so moved files still match."""
    a=np.frombuffer(d[:len(d)//L*L],np.uint64); k=N//L
    if len(a)<k: return np.zeros(0,np.uint64)
    with np.errstate(over='ignore'):
        c=np.concatenate(([np.uint64(0)],np.cumsum((a^(a>>np.uint64(29)))*powers(B,len(a)),dtype=np.uint64))); return (c[k:]-c[:-k])*powers(INV,len(a)-k+1)
def same(a,i,b,j):
    """How many bytes agree from a[i], b[j] on."""
    n=0; lim=min(len(a)-i,len(b)-j); step=1<<16
    while n<lim:
        m=min(step,lim-n); x=np.frombuffer(a,np.uint8,m,i+n)!=np.frombuffer(b,np.uint8,m,j+n)
        if x.any(): return n+int(x.argmax())
        n+=m
    return n
def diff(old,new):
    ho=rolling(old); at=np.arange(0,len(ho),4); order=np.argsort(ho[at],kind='stable'); keys=ho[at][order]; hn=rolling(new); pos=np.searchsorted(keys,hn); pos[pos==len(keys)]=0; hit=keys[pos]==hn; idx=np.nonzero(hit)[0]
    ops=[]; lit=[]; done=0; p=0
    def raw(a,b):
        if b>a: ops.append((0xFFFFFFFFFFFFFFFF,b-a)); lit.append(new[a:b])
    while p<len(idx):
        i=int(idx[p]); j=i*L; o=int(at[order[pos[i]]])*L; n=same(old,o,new,j)
        if n<N: p+=1; continue
        while j>done and o>0 and old[o-1]==new[j-1]: j-=1; o-=1; n+=1
        raw(done,j); ops.append((o,n)); done=j+n; p=int(np.searchsorted(idx,(done+L-1)//L))
    raw(done,len(new)); body=gzip.compress(b''.join(lit),9,mtime=0)
    return b'CSP1'+struct.pack('<I',len(ops))+b''.join(struct.pack('<QQ',*q) for q in ops)+struct.pack('<Q',len(body))+body
def join(old,p):
    n=struct.unpack('<I',p[4:8])[0]; lit=gzip.decompress(p[16+16*n:]); out=[]; k=0
    for i in range(n):
        o,l=struct.unpack('<QQ',p[8+16*i:24+16*i])
        if o==0xFFFFFFFFFFFFFFFF: out.append(lit[k:k+l]); k+=l
        else: out.append(old[o:o+l])
    return b''.join(out)
sha=lambda b: hashlib.sha256(b).hexdigest()
def main():
    a=sys.argv[1:]; date=datetime.date.today().isoformat()
    if '--date' in a: i=a.index('--date'); date=a[i+1]; del a[i:i+2]
    pack,vid,title,notes=a; new=open(pack,'rb').read(); d='dist/'+vid; os.makedirs(d,exist_ok=True); f='dist/versions.json'
    m=json.load(open(f,encoding='utf8')) if os.path.exists(f) else dict(format=1,versions=[]); vs=[v for v in m['versions'] if v['id']!=vid]
    shutil.copyfile(pack,f'{d}/CarrionShift.pck'); full=gzip.compress(new,6,mtime=0); open(f'{d}/{vid}.full','wb').write(full)
    v=dict(id=vid,title=title,date=date,notes=[l.strip() for l in open(notes,encoding='utf8') if l.strip()],size=len(new),sha256=sha(new),full=dict(file=f'{vid}/{vid}.full',size=len(full)))
    if vs:
        old=vs[-1]['id']; o=open(f'dist/{old}/CarrionShift.pck','rb').read(); p=diff(o,new); assert join(o,p)==new,'the patch does not rebuild the pack'; open(f'{d}/{old}-{vid}.patch','wb').write(p); v['patch']={'from':old,'file':f'{vid}/{old}-{vid}.patch','size':len(p)}
    m['versions']=vs+[v]; json.dump(m,open(f,'w',encoding='utf8'),ensure_ascii=False,indent=1); print(vid,'pack %.1f MB, whole %.1f MB, update %s'%(len(new)/1e6,len(full)/1e6,'%.2f MB from %s'%(v['patch']['size']/1e6,v['patch']['from']) if vs else '-'))
if __name__=='__main__': main()

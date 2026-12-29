"""blender -b --factory-startup -P tools/blender/remaster.py -- <raw dir> <out dir> <size> names...
Gives every sculpt a skin of its own. Lays the mesh out flat, carves pores, folds, scars, plates or weave into it by what each spot is made of,
bakes that into textures (n: which way the surface looks in the bind pose + how rough, c: colour + how deep in a crease), and makes the lighter meshes from the same layout."""
import bpy,sys,os,time,math
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import recipes,sheet
raw,out,size=sys.argv[sys.argv.index('--')+1:][:3]; names=sys.argv[sys.argv.index('--')+4:]; size=int(size); os.makedirs(out,exist_ok=True)
def read(f):
    d=open(f,'rb').read(); n,ni=np.frombuffer(d,np.uint32,2); o=8; r=[]
    for t,c in((np.float32,3),(np.float32,3),(np.float32,4),(np.uint8,4)): r.append(np.frombuffer(d,t,n*c,o).reshape(n,c)); o+=n*c*np.dtype(t).itemsize
    ix=np.frombuffer(d,np.uint32,ni,o).reshape(-1,3).astype(np.int64); o+=ni*4; st=np.frombuffer(d,np.uint8,n*4,o).reshape(n,4) if len(d)>=o+n*4 else np.zeros((n,4),np.uint8)
    return *r,ix,st
def gpu():
    p=bpy.context.preferences.addons['cycles'].preferences
    for k in('OPTIX','CUDA'):
        try: p.compute_device_type=k; p.get_devices()
        except Exception: continue
        if any(d.type==k for d in p.devices):
            for d in p.devices: d.use=d.type==k
            bpy.context.scene.cycles.device='GPU'; return k
    return 'CPU'
def mesh(name,v,f):
    m=bpy.data.meshes.new(name); m.from_pydata(v,[],f); m.update(); o=bpy.data.objects.new(name,m); bpy.context.scene.collection.objects.link(o); return o
def only(o): bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
def attr(m,n,a,dom='POINT'):
    q=m.attributes.new(n,'FLOAT_COLOR',dom); b=np.ones((len(a),4),np.float32); b[:,:a.shape[1]]=a; q.data.foreach_set('color',b.ravel())
def modify(o,t,**k):
    q=o.modifiers.new('x',t)
    for a,b in k.items(): setattr(q,a,b)
    only(o); bpy.ops.object.modifier_apply(modifier='x')
def weld(v): # the sculpts are already joined up; this only finds doubles
    k=np.round(v*20000).astype(np.int64); u,i,inv=np.unique(k,axis=0,return_index=True,return_inverse=True); return i,inv.ravel()
def layout(v,f,name):
    """Flat layout: cut on a light copy, then carried over to the full sculpt, one island at a time."""
    keep=f'{out}/cache/{name}.npz'; mark=np.array([len(v),len(f),float(np.abs(v).sum())])
    if os.path.exists(keep):
        z=np.load(keep)
        if np.allclose(z['mark'],mark): return z['uv']
    lo=mesh(name+'_cut',v.tolist(),f.tolist()); modify(lo,'DECIMATE',ratio=min(1,5200/len(f)),use_collapse_triangulate=True); modify(lo,'SMOOTH',factor=.5,iterations=7)
    only(lo); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(70),island_margin=.0,area_weight=.6,correct_aspect=False,scale_to_bounds=False); bpy.ops.object.mode_set(mode='OBJECT')
    m=lo.data; lv=np.empty(len(m.vertices)*3,np.float32); m.vertices.foreach_get('co',lv); lv=lv.reshape(-1,3).astype(float); nl=len(m.polygons); lf=np.empty(nl*3,np.int32); m.polygons.foreach_get('vertices',lf); lf=lf.reshape(-1,3)
    uv=np.empty(nl*6,np.float32); m.uv_layers.active.data.foreach_get('uv',uv); uv=uv.reshape(-1,3,2).astype(float)
    # islands: faces that share an edge and both its uvs
    par=list(range(nl))
    def root(a):
        while par[a]!=a: par[a]=par[par[a]]; a=par[a]
        return a
    seen={}
    for i in range(nl):
        for e in range(3):
            a,b=e,(e+1)%3; k=tuple(sorted([(int(lf[i,a]),*np.round(uv[i,a],5)),(int(lf[i,b]),*np.round(uv[i,b],5))]))
            if k in seen: par[root(i)]=root(seen[k])
            else: seen[k]=i
    isl=np.array([root(i) for i in range(nl)])
    P=lv[lf]; e1=P[:,1]-P[:,0]; e2=P[:,2]-P[:,0]; ln=np.cross(e1,e2); ln/=np.linalg.norm(ln,axis=1,keepdims=True)+1e-12
    tree=BVHTree.FromPolygons([Vector(q) for q in lv],lf.tolist()); c=v[f].mean(1); fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); fn/=np.linalg.norm(fn,axis=1,keepdims=True)+1e-12; own=np.empty(len(f),np.int64); far=np.ptp(v,0).max()*.03
    for i in range(len(f)):
        _,_,k,d=tree.find_nearest(c[i])
        if ln[k]@fn[i]<-.1: # the far side of something thin
            best=[q for q in tree.find_nearest_range(c[i],far) if ln[q[2]]@fn[i]>.1]
            if best: k=min(best,key=lambda q:q[3])[2]
        own[i]=k
    I,d=sheet.cut(v,f,isl[own]); t,used=sheet.pack(sheet.flat(v,f,I,d),I); bpy.data.objects.remove(lo)
    print(f"  layout {I.max()+1} islands, {used*100:.0f}% of the sheet used"); os.makedirs(out+'/cache',exist_ok=True); np.savez(keep,mark=mark,uv=t.reshape(-1,2)); return t.reshape(-1,2)
def anatomy(name,v,f,b,st):
    """The first sculpts were smooth tubes with noise on them. This takes the noise off the skin and lays muscle along every limb: bellies that swell between the joints, grooves between them, cords at the ends."""
    M=META[name]; how=recipes.WHO.get(name,{}).get('flesh',1.); tall=np.ptp(v,0).max()
    if how<=0: return v
    ed=np.unique(np.sort(np.concatenate([f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]]),1),axis=0); n=len(v); deg=np.bincount(ed.ravel(),minlength=n)+1e-9
    lap=lambda x:np.stack([np.bincount(ed[:,0],x[ed[:,1],k],n)+np.bincount(ed[:,1],x[ed[:,0],k],n) for k in range(x.shape[1])],1)/deg[:,None]
    m=1-np.clip(st.max(1)/255.*2.5,0,1)
    for q in M.get('eyes',[]): d=np.linalg.norm(v-np.array(q[:3]),axis=1); m*=np.clip((d/q[3]-2.2)/2.5,0,1)
    m=m[:,None]
    for _ in range(3): m=np.minimum(m,lap(m)*.5+m*.5)
    x=v.copy(); calm=recipes.WHO.get(name,{}).get('calm',.7)
    for i in range(16): x+=(lap(x)-x)*(.5 if i%2==0 else -.505)*m*calm*1. # evens out bumps without shrinking
    fn=np.cross(x[f[:,1]]-x[f[:,0]],x[f[:,2]]-x[f[:,0]]); no=np.stack([sum(np.bincount(f[:,j],fn[:,k],n) for j in range(3)) for k in range(3)],1); no/=np.linalg.norm(no,axis=1,keepdims=True)+1e-12
    piv=np.array(M['piv'],float); par=[int(q) for q in M['parents']]; cen=np.array(M['cen'],float); add=np.zeros(n)
    for i,nm in enumerate(M['names']):
        w=b[:,2]*(np.round(b[:,0])==i)+(1-b[:,2])*(np.round(b[:,1])==i); at=w>.02
        if at.sum()<60: continue
        kids=[j for j,p in enumerate(par) if p==i]; end=piv[kids].mean(0) if len(kids)==1 else 2*cen[i]-piv[i]; ax=end-piv[i]; ln=np.linalg.norm(ax)
        if ln<tall*.03: continue
        ax/=ln; q=x[at]-piv[i]; t=q@ax/ln; rad=q-np.outer(q@ax,ax); r=np.linalg.norm(rad,axis=1); u=np.cross(ax,[.21,.1,.97]); u/=np.linalg.norm(u); th=np.arctan2(rad@np.cross(ax,u),rad@u); R=np.median(r)
        slim=ln/(R+1e-9); amp=np.clip(slim/3.2,0,1)*R*.17*how # only what is long and round has bellies
        sd=sum(map(ord,nm.rstrip('LR'))); k=3+sd%2; belly=np.sin(np.pi*np.clip(t,0,1))**.7; tw=th+(t-.5)*(.9 if sd%3 else -.8)+sd; g1=np.abs(np.cos(tw*k/2)); lobes=g1**.55-.72 # sharp grooves, round tops
        fine=np.abs(np.cos(tw*k*2.5+t*2))**.6-.7; cord=(1-belly)*(np.abs(np.cos(tw*k))**5-.3)
        add[at]+=w[at]*amp*(belly*(lobes*1.25+fine*.22+.12)+cord*.55)
    for _ in range(2): add=lap(add[:,None])[:,0]*.5+add*.5
    return x+no*(add*m[:,0])[:,None]
def bake(o,kind,name,colour=False):
    im=bpy.data.images.new(name,size,size,alpha=False,float_buffer=True); im.colorspace_settings.name='Non-Color'; nt=o.data.materials[0].node_tree; t=nt.nodes.new('ShaderNodeTexImage'); t.image=im; nt.nodes.active=t; t.select=True; only(o)
    kw=dict(type=kind,margin=max(4,size//170),margin_type='EXTEND',use_clear=True)
    if kind=='NORMAL': kw.update(normal_space='OBJECT',normal_r='POS_X',normal_g='POS_Y',normal_b='POS_Z')
    bpy.ops.object.bake(**kw); a=np.empty(size*size*4,np.float32); im.pixels.foreach_get(a); nt.nodes.remove(t); bpy.data.images.remove(im); return a.reshape(size,size,4)[::-1,:,:3]
def write(o,f,bones):
    """Same order of numbers as the sculpting tool writes, with the layout at the end."""
    m=o.data; m.calc_loop_triangles(); nt=len(m.loop_triangles); L=np.empty(nt*3,np.int32); m.loop_triangles.foreach_get('loops',L); vi=np.empty(len(m.loops),np.int32); m.loops.foreach_get('vertex_index',vi)
    uv=np.empty(len(m.loops)*2,np.float32); m.uv_layers['uv'].data.foreach_get('uv',uv); uv=uv.reshape(-1,2); V=vi[L]; T=uv[L]; key=np.column_stack([V,np.round(T*65535).astype(np.int64)]); _,first,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); V=V[first]; T=T[first]; ix=inv.ravel().reshape(-1,3)
    co=np.empty(len(m.vertices)*3,np.float32); m.vertices.foreach_get('co',co); co=co.reshape(-1,3); no=np.empty(len(m.vertices)*3,np.float32); m.vertices.foreach_get('normal',no); no=no.reshape(-1,3)
    g=lambda n:(lambda a:(m.attributes[n].data.foreach_get('color',a),a.reshape(-1,4))[1])(np.empty(len(m.vertices)*4,np.float32))
    W=np.zeros((len(m.vertices),bones),np.float32)
    for i,q in enumerate(m.vertices):
        for e in q.groups: W[i,e.group]=e.weight
    top=np.argsort(-W,1)[:,:2]; r=np.arange(len(W)); w0=W[r,top[:,0]]; w1=W[r,top[:,1]]; w=np.where(w0+w1>0,w0/(w0+w1+1e-9),1); b1=np.where(w1>1e-4,top[:,1],top[:,0]); aux=g('aux'); col=np.clip(g('col')*255+.5,0,255).astype(np.uint8); st=np.clip(g('stuff')*255+.5,0,255).astype(np.uint8); col[:,3]=np.clip(aux[:,1]*255+.5,0,255)
    b=np.column_stack([top[:,0],b1,w,aux[:,0]]).astype(np.float32)
    with open(f,'wb') as h:
        np.array([len(V),ix.size],np.uint32).tofile(h)
        for a in(co[V],no[V],b[V],col[V]): a.tofile(h)
        ix[:, ::1].astype(np.uint32).tofile(h); st[V].tofile(h); (T*[1,-1]+[0,1]).astype(np.float32).tofile(h)
    return len(V),len(ix)
import json; META=json.load(open(raw+'/meta.json'))
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.context.scene.render.engine='CYCLES'; bpy.ops.preferences.addon_enable(module='cycles') if 'cycles' not in bpy.context.preferences.addons else None; print('device',gpu())
sc=bpy.context.scene; sc.cycles.use_denoising=False; w=bpy.data.worlds.new('w'); sc.world=w; w.light_settings.distance=.25
for name in names:
    t0=time.time(); p,nr,b,c,ix,st=read(f'{raw}/{name}_0.bin'); first,inv=weld(p); f=inv[ix]; f=f[(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2])]; v=p[first].astype(float); b=b[first]; c=c[first]; st=st[first]; nr=nr[first]
    fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); flip=(fn*nr[f].mean(1)).sum()<0
    if flip: f=f[:,::-1]
    v=anatomy(name,v,f,b,st)
    o=mesh(name,v.tolist(),f.tolist()); m=o.data
    if len(m.polygons)!=len(f): print('  dropped',len(f)-len(m.polygons))
    uv=layout(v,f,name); u=m.uv_layers.new(name='uv'); u.data.foreach_set('uv',uv.astype(np.float32).ravel()); attr(m,'col',c[:,:3]/255.); attr(m,'stuff',st/255.); attr(m,'aux',np.column_stack([b[:,3],c[:,3]/255.,np.zeros(len(b))])); m.shade_smooth()
    bones=int(max(b[:,0].max(),b[:,1].max()))+1
    for i in range(bones): o.vertex_groups.new(name=str(i))
    for i in range(bones):
        for k,wt in((0,b[:,2]),(1,1-b[:,2])):
            at=np.nonzero((np.round(b[:,k])==i)&(wt>1e-4))[0]
            for lv in np.unique(np.round(wt[at]*32)): o.vertex_groups[i].add(at[np.round(wt[at]*32)==lv].tolist(),max(lv/32,.004),'ADD')
    t1=time.time(); tall=float(np.ptp(v,0).max()); mat,parts=recipes.make(name,tall); m.materials.append(mat); nt=mat.node_tree; end=[q for q in nt.nodes if q.type=='OUTPUT_MATERIAL'][0]
    sc.cycles.samples=4; N=bake(o,'NORMAL','n'); sc.cycles.samples=1; em=nt.nodes.new('ShaderNodeEmission'); nt.links.new(em.outputs[0],end.inputs[0]); res={}
    for k in('albedo','rough','cavity'): nt.links.new(parts[k],em.inputs[0]); res[k]=bake(o,'EMIT',k)
    # every face must find its own spot again
    low=v.min(0); g=nt.nodes.new('ShaderNodeNewGeometry'); nt.links.new(g.outputs[0],em.inputs[0]); w3=nt.nodes.new('ShaderNodeVectorMath'); w3.operation='MULTIPLY_ADD'; nt.links.new(g.outputs[0],w3.inputs[0]); w3.inputs[1].default_value=(1/tall,)*3; w3.inputs[2].default_value=tuple(-low/tall); nt.links.new(w3.outputs[0],em.inputs[0]); P=bake(o,'EMIT','where'); mid=uv.reshape(-1,3,2).mean(1); xy=np.clip((mid*size).astype(int),0,size-1); off=np.linalg.norm(P[size-1-xy[:,1],xy[:,0]]-(v[f].mean(1)-low)/tall,axis=1); wrong=(off>.012).mean()*100
    nt.links.new(parts['shader'],end.inputs[0]); sc.cycles.samples=48; w.light_settings.distance=tall*.09; ao=bake(o,'AO','ao')[...,0]
    alb=np.clip(res['albedo'],0,1)*(.42+.58*ao[...,None]**.9); from_lin=lambda a:np.where(a<.0031308,a*12.92,1.055*np.maximum(a,1e-9)**(1/2.4)-.055)
    A=np.dstack([N,res['rough'][...,:1]]); B=np.dstack([from_lin(alb),np.clip(res['cavity'][...,0]*ao,0,1)])
    for q,k in((A,'n'),(B,'c')): (np.clip(q,0,1)*255+.5).astype(np.uint8).tofile(f'{out}/{name}_{k}.rgba')
    n0=write(o,f'{out}/{name}_0.bin',bones); info=[n0]
    for l,want in recipes.levels(name,len(f)):
        q=o.copy(); q.data=m.copy(); sc.collection.objects.link(q); modify(q,'DECIMATE',ratio=min(1,want/len(q.data.polygons)),use_collapse_triangulate=True); info.append(write(q,f'{out}/{name}_{l}.bin',bones)); bpy.data.objects.remove(q)
    bpy.data.objects.remove(o); print(f'DONE {name} wrong {wrong:.2f}% {info} layout {t1-t0:.0f}s all {time.time()-t0:.0f}s',flush=True)

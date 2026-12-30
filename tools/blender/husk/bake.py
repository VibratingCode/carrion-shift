"""blender -b -P bake.py -- <size>   Everything the fine sculpt knows, pressed into the pictures the game body wears."""
import bpy,sys,os,numpy as np,time,types
sys.path.insert(0,'tools/blender/husk'); from common import *
from wear import BADGE; BADGE0=BADGE[0]; size=int(sys.argv[-1]); t0=time.time(); sc=start(); src=open('tools/blender/remaster.py',encoding='utf8').read(); a=src.index('def write('); b=src.index('import json; META'); exec(src[a:b])
z=np.load('build/husk/fit.npz'); f=z['f']; o=tris('husk',z['v'],f); m=o.data; m.uv_layers.new(name='uv'); I=z['piece']; only(o); nl=len(m.loops); le=np.empty(nl,np.int32); m.loops.foreach_get('edge_index',le); L=len(m.edges); lo=np.full(L,1<<30); hi_=np.full(L,-1); p3=np.repeat(I,3); np.minimum.at(lo,le,p3); np.maximum.at(hi_,le,p3); q=m.attributes.new('uv_seam','BOOLEAN','EDGE') if 'uv_seam' not in m.attributes else m.attributes['uv_seam']; q.data.foreach_set('value',lo!=hi_)
def getuv(): u=np.empty(nl*2,np.float32); m.uv_layers['uv'].data.foreach_get('uv',u); return u.reshape(-1,3,2)
def put(u): m.uv_layers['uv'].data.foreach_set('uv',u.astype(np.float32).ravel())
area2=lambda u:(u[:,1,0]-u[:,0,0])*(u[:,2,1]-u[:,0,1])-(u[:,1,1]-u[:,0,1])*(u[:,2,0]-u[:,0,0])
sys.path.insert(1,'tools/blender'); import sheet; pa,pb=sheet.pairs(f); v=z['v']; e=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); A3=np.linalg.norm(e,axis=1); I=I.copy(); big_=z['big'][I]; md=v[f].mean(1); keep=np.zeros((len(f),3,2)); done=np.zeros(len(f),bool)
def laps(u,I,cell=.0007):
    """Which faces lie over another of their own piece. u in metres."""
    hit=np.zeros(len(u),bool); u=u/cell; lo=np.floor(u.min(1)).astype(int); hi=np.ceil(u.max(1)).astype(int); own={}; od=np.argsort(I,kind='stable')
    for i in od:
        w=hi[i]-lo[i]
        if w.max()>400: continue
        X,Y=np.meshgrid(np.arange(lo[i,0],hi[i,0]+1)+.5,np.arange(lo[i,1],hi[i,1]+1)+.5); a,b,c=u[i]; d=(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
        if abs(d)<1e-9: continue
        s=((X-a[0])*(c[1]-a[1])-(Y-a[1])*(c[0]-a[0]))/d; t=((b[0]-a[0])*(Y-a[1])-(b[1]-a[1])*(X-a[0]))/d; y,x=np.nonzero((s>.03)&(t>.03)&(s+t<.97)); p=I[i]
        for q in zip((x+lo[i,0]).tolist(),(y+lo[i,1]).tolist()):
            k=(p,*q); j=own.get(k)
            if j is not None: hit[i]=hit[j]=True
            own[k]=i
    return hit
TURNS=12
for turn in range(TURNS): # what will not lie flat is halved until it does
    p3=np.repeat(I,3); lo=np.full(L,1<<30); hi_=np.full(L,-1); np.minimum.at(lo,le,p3); np.maximum.at(hi_,le,p3); q.data.foreach_set('value',lo!=hi_); m.update()
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.unwrap(method='ANGLE_BASED',margin=.001); bpy.ops.object.mode_set(mode='OBJECT'); q=m.attributes['uv_seam']; u=getuv(); nan=np.isnan(u).any((1,2)); u=np.nan_to_num(u); a2=area2(u); n=I.max()+1; cnt=np.bincount(I,minlength=n)
    sg=np.sign(np.bincount(I,a2,n)); sc_=np.sqrt(np.bincount(I,A3,n)/(np.bincount(I,np.abs(a2),n)+1e-15)); rel=a2*sg[I]*sc_[I]**2/(A3+1e-15); rel=np.where(nan,-1,rel); poor=np.bincount(I,((rel<.10)|(rel>9))*A3,n)/np.bincount(I,A3,n); lap=np.bincount(I,laps(u*np.minimum(sc_,1e4)[I][:,None,None],I),n); cut_=((poor>.10)&(cnt>30))|((lap>3)&(cnt>8)); print(f'left turn {turn}: {n} pieces, {cut_.sum()} will not lie flat, {int(lap.sum())} over one another, {cnt[cut_].sum()} faces, {time.time()-t0:.0f}s',flush=True)
    if turn==TURNS-1 or not cut_.any(): break
    J=I*2
    for k in np.flatnonzero(cut_): at=np.flatnonzero(I==k); c=md[at]-md[at].mean(0); w=np.linalg.eigh(c.T@c)[1][:,2]; s=c@w; J[at]+=s>np.median(s)
    I=sheet.joined(J,pa,pb)
no_=np.stack([np.bincount(I,e[:,k],n) for k in range(3)],1); no_/=np.linalg.norm(no_,axis=1,keepdims=True)+1e-12
t1=np.cross(no_,[.31,.9,.2]); t1/=np.linalg.norm(t1,axis=1,keepdims=True)+1e-12; t2=np.cross(no_,t1); P3=v[f]; pl=np.stack([(P3*t1[I][:,None]).sum(2),(P3*t2[I][:,None]).sum(2)],-1); bad=(poor>.25)[I]; pl=np.nan_to_num(pl)
def span(a,k): lo_=np.full((n,k),1e9); h_=np.full((n,k),-1e9); [(np.minimum.at(lo_[:,j],I,a[...,j].min(1)),np.maximum.at(h_[:,j],I,a[...,j].max(1))) for j in range(k)]; return np.linalg.norm(h_-lo_,axis=1)
wild=span(u*np.minimum(sc_,1e4)[I][:,None,None],2)>3*span(P3,3)+1e-4; print('left wild pieces',wild.sum()); bad|=wild[I]; u=np.where(bad[:,None,None],pl,u*np.minimum(sc_,1e4)[I][:,None,None]); mn=np.full((n,2),1e9); mx=np.full((n,2),-1e9)
sc_=np.minimum(sc_,1e4); u*=big_[:,None,None]; g=int(np.ceil(np.sqrt(n)))
for k in range(2): np.minimum.at(mn[:,k],I,u[...,k].min(1)); np.maximum.at(mx[:,k],I,u[...,k].max(1))
print('left check',np.isnan(u).sum(),np.isnan(big_).sum(),np.isnan(pl).sum(),np.isnan(sc_).sum(),mn.max(),mx.min(),u.shape); w_=(mx-mn).max()*1.05; put((u-mn[I][:,None]+np.stack([I%g,I//g],1)[:,None]*w_)/(w_*g))
only(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); print('left before',np.isnan(getuv_()).sum()) if 0 else None; bpy.ops.uv.pack_islands(rotate=True,scale=True,shape_method='CONCAVE',margin_method='FRACTION',margin=.0009); bpy.ops.object.mode_set(mode='OBJECT'); print(f'left {np.isnan(getuv()).sum()} broken, {np.abs(area2(getuv())).sum()*50:.0f}% of the sheet used, {time.time()-t0:.0f}s',flush=True)
if 'STOP' in os.environ: sys.exit()
srgb=lambda a:np.where(a<.0031308,a*12.92,1.055*np.maximum(a,1e-9)**(1/2.4)-.055)
ao=vertex_ao(o,.12,64); m.attributes.remove(m.attributes['ao']); attr(m,'col',np.sqrt(z['c']*(.45+.55*ao[:,None]))); attr(m,'stuff',z['s']); attr(m,'aux',np.column_stack([1-z['r'],np.zeros(len(ao)),np.zeros(len(ao))])); W=z['w']
for i in range(15): o.vertex_groups.new(name=str(i))
for i in range(15):
    for k,wt in((0,W[:,2]),(1,1-W[:,2])):
        at=np.nonzero((W[:,k]==i)&(wt>1e-3))[0]; q=np.round(wt[at]*32)
        for lv in np.unique(q): o.vertex_groups[i].add(at[q==lv].tolist(),max(lv/32,.004),'ADD')
m.polygons.foreach_set('use_smooth',np.linalg.norm(md-np.array(BADGE0),axis=1)>.045); m.materials.clear(); lm=bpy.data.materials.new('low'); lm.use_nodes=True; m.materials.append(lm); im=bpy.data.images.new('b',size,size,alpha=False,float_buffer=True); im.colorspace_settings.name='Non-Color'; t=lm.node_tree.nodes.new('ShaderNodeTexImage'); t.image=im; lm.node_tree.nodes.active=t
hi=[]
for p in('body','head'):
    y=np.load(f'build/husk/{p}_skin.npz'); v=y['v']; q=y['q']
    if p=='body': IN=lambda c,e:(np.abs(c[:,0])<.11-e)&(c[:,1]>1.41+e)&(c[:,2]>.03+e)&(c[:,2]<.36-e)&(c[:,1]<1.9-e); q=q[~IN(v[q].mean(1),.004)]
    h=quads(p,v,q); A_=vertex_ao(h,.12,48); print('ao',p,f'{time.time()-t0:.0f}s',flush=True); attr(h.data,'c',y['c']); attr(h.data,'x',np.column_stack([y['r'],A_,0*A_])); h.data.attributes['x'].name='x'; hi.append(h)
hm=bpy.data.materials.new('hi'); hm.use_nodes=True; nt=hm.node_tree; nt.nodes.clear(); out=nt.nodes.new('ShaderNodeOutputMaterial'); em=nt.nodes.new('ShaderNodeEmission'); at=nt.nodes.new('ShaderNodeAttribute'); nt.links.new(at.outputs[0],em.inputs[0]); bs=nt.nodes.new('ShaderNodeBsdfDiffuse')
for h in hi: h.data.materials.clear(); h.data.materials.append(hm)
def bake(kind,out_=.0035,own=False):
    bpy.ops.object.select_all(action='DESELECT')
    for h in hi: h.select_set(not own); h.hide_render=own
    o.select_set(True); bpy.context.view_layer.objects.active=o; kw=dict(type=kind,use_selected_to_active=not own,cage_extrusion=out_,max_ray_distance=.010,margin=size//256,margin_type='EXTEND',use_clear=True)
    if kind=='NORMAL': kw.update(normal_space='OBJECT',normal_r='POS_X',normal_g='POS_Y',normal_b='POS_Z')
    bpy.ops.object.bake(**kw); a=np.empty(size*size*4,np.float32); im.pixels.foreach_get(a); print(kind,f'{time.time()-t0:.0f}s',flush=True); return a.reshape(size,size,4)[::-1,:,:3].copy()
sc.cycles.samples=6; nt.links.new(bs.outputs[0],out.inputs[0]); N,N2=bake('NORMAL'),bake('NORMAL',.0010); geo=nt.nodes.new('ShaderNodeNewGeometry'); mixb=nt.nodes.new('ShaderNodeCombineXYZ'); nt.links.new(geo.outputs['Backfacing'],mixb.inputs[2]); add=nt.nodes.new('ShaderNodeVectorMath'); nt.links.new(at.outputs[0],add.inputs[0]); nt.links.new(mixb.outputs[0],add.inputs[1])
nt.links.new(em.outputs[0],out.inputs[0]); at.attribute_name='c'; C,C2=bake('EMIT'),bake('EMIT',.0010); nt.links.new(add.outputs[0],em.inputs[0]); at.attribute_name='x'; X,X2=bake('EMIT'),bake('EMIT',.0010)
# what the plain body itself knows, for wherever a ray met the wrong side of a neighbouring sheet
attr(m,'own_c',z['c']); attr(m,'own_x',np.column_stack([z['r'],ao,0*ao])); ln=lm.node_tree; lo_=ln.nodes.new('ShaderNodeOutputMaterial'); lb=ln.nodes.new('ShaderNodeBsdfDiffuse'); la=ln.nodes.new('ShaderNodeAttribute'); le_=ln.nodes.new('ShaderNodeEmission'); ln.links.new(la.outputs[0],le_.inputs[0]); lo_.is_active_output=True; ln.nodes.active=t
ln.links.new(lb.outputs[0],lo_.inputs[0]); No=bake('NORMAL',own=True); ln.links.new(le_.outputs[0],lo_.inputs[0]); la.attribute_name='own_c'; Co=bake('EMIT',own=True); la.attribute_name='own_x'; Xo=bake('EMIT',own=True)
for q in('own_c','own_x'): m.attributes.remove(m.attributes[q])
wrong=lambda n_,x_:(np.linalg.norm(n_*2-1,axis=2)<.5)|(((n_*2-1)*(No*2-1)).sum(2)<.30)|(x_[...,2]>.5)|((x_[...,1]<.35*Xo[...,1])&(Xo[...,1]>.12)); b1=wrong(N,X); b2=wrong(N2,X2); k=b1&~b2; N[k],C[k],X[k]=N2[k],C2[k],X2[k]; k=b1&b2; N[k],C[k],X[k]=No[k],Co[k],Xo[k]; on=np.linalg.norm(No*2-1,axis=2)>.5; print('no hit',f'{(b1&on).sum()/on.sum()*100:.1f}% at first, {(k&on).sum()/on.sum()*100:.1f}% taken from the body itself')
A=np.dstack([N,X[...,:1]]); B=np.dstack([srgb(np.clip(C*(.40+.60*X[...,1:2]**.9),0,1)),X[...,1]])
os.makedirs('build/remaster',exist_ok=True)
for q,k in((A,'n'),(B,'c')): (np.clip(q,0,1)*255+.5).astype(np.uint8).tofile(f'build/remaster/husk_{k}.rgba')
np.save('build/husk/uv.npy',getuv()); m.attributes.remove(m.attributes['uv_seam']); info=[write(o,'build/remaster/husk_0.bin',15)]
for l,want in((2,42000),(1,11000)):
    q=o.copy(); q.data=m.copy(); sc.collection.objects.link(q); modify(q,'DECIMATE',ratio=want/len(f),use_collapse_triangulate=True); info.append(write(q,f'build/remaster/husk_{l}.bin',15))
print('BAKED',info,f'{time.time()-t0:.0f}s')

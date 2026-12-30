import bpy,numpy as np
def start():
    bpy.ops.wm.read_factory_settings(use_empty=True); s=bpy.context.scene; s.render.engine='CYCLES'; p=bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type='OPTIX'; p.get_devices()
    for d in p.devices: d.use=d.type=='OPTIX'
    s.cycles.device='GPU'; s.cycles.use_denoising=False; s.world=bpy.data.worlds.new('w'); return s
def _mesh(name,v,f,k):
    m=bpy.data.meshes.new(name); m.vertices.add(len(v)); m.vertices.foreach_set('co',np.asarray(v,np.float32).ravel()); m.loops.add(f.size); m.loops.foreach_set('vertex_index',f.astype(np.int32).ravel()); m.polygons.add(len(f)); m.polygons.foreach_set('loop_start',np.arange(len(f),dtype=np.int32)*k); m.update(calc_edges=True); m.shade_smooth(); o=bpy.data.objects.new(name,m); bpy.context.scene.collection.objects.link(o); return o
def quads(n,v,q): return _mesh(n,v,q,4)
def tris(n,v,f): return _mesh(n,v,f,3)
def only(o): bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
def modify(o,t,**k):
    q=o.modifiers.new('x',t)
    for a,b in k.items(): setattr(q,a,b)
    only(o); bpy.ops.object.modifier_apply(modifier='x')
def arrays(o):
    m=o.data; v=np.empty(len(m.vertices)*3,np.float32); m.vertices.foreach_get('co',v); f=np.empty(len(m.loops),np.int32); m.loops.foreach_get('vertex_index',f); return v.reshape(-1,3).astype(float),f.reshape(len(m.polygons),-1)
def attr(m,n,a):
    q=m.attributes.new(n,'FLOAT_COLOR','POINT'); b=np.ones((len(a),4),np.float32); b[:,:a.shape[1]]=a; q.data.foreach_set('color',b.ravel())
def vertex_ao(o,far,samples):
    s=bpy.context.scene; s.world.light_settings.distance=far; s.cycles.samples=samples; m=o.data; q=m.color_attributes.new('ao','FLOAT_COLOR','POINT'); m.color_attributes.active_color=q
    if not m.materials: t=bpy.data.materials.new('p'); t.use_nodes=True; m.materials.append(t)
    for x in bpy.context.scene.objects: x.hide_render=x!=o
    only(o); bpy.ops.object.bake(type='AO',target='VERTEX_COLORS'); r=np.empty(len(m.vertices)*4,np.float32); m.attributes['ao'].data.foreach_get('color',r)
    for x in bpy.context.scene.objects: x.hide_render=False
    return r.reshape(-1,4)[:,0]
def shrink(o,d):
    m=o.data; v=np.empty(len(m.vertices)*3,np.float32); n=v.copy(); m.vertices.foreach_get('co',v); m.vertices.foreach_get('normal',n); m.vertices.foreach_set('co',v-n*d); m.update()
def part_ways(v,f):
    """Where two sheets of skin touch along a line they share points there, and nothing can thin them. This gives each sheet its own."""
    n=len(f); f=f[(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2])]; n=len(f); nr=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); a=np.concatenate([f[:,0],f[:,1],f[:,2]]).astype(np.int64); b=np.concatenate([f[:,1],f[:,2],f[:,0]]).astype(np.int64); fi=np.tile(np.arange(n),3); c0=np.concatenate([np.arange(n)*3+j for j in range(3)]); c1=np.concatenate([np.arange(n)*3+(j+1)%3 for j in range(3)])
    k=np.minimum(a,b)*len(v)+np.maximum(a,b); d=a<b; o=np.lexsort((d,k)); k_=k[o]; st=np.flatnonzero(np.r_[True,k_[1:]!=k_[:-1]]); ct=np.diff(np.r_[st,len(k_)]); A=[];B=[]
    two=st[ct==2]; A.append(o[two]); B.append(o[two+1])
    for s,c in zip(st[ct>2],ct[ct>2]): # one going each way, the two that lie flattest together
        e=o[s:s+c]; up=[x for x in e if d[x]]; dn=[x for x in e if not d[x]]
        while up and dn:
            q=max(((nr[fi[x]]@nr[fi[y]]/(np.linalg.norm(nr[fi[x]])*np.linalg.norm(nr[fi[y]])+1e-20),x,y) for x in up for y in dn),key=lambda t:t[0]); A.append([q[1]]); B.append([q[2]]); up.remove(q[1]); dn.remove(q[2])
    A=np.concatenate(A); B=np.concatenate(B); same=a[A]==a[B]; x=np.r_[c0[A],c1[A]]; y=np.r_[np.where(same,c0[B],c1[B]),np.where(same,c1[B],c0[B])]; L=np.arange(n*3)
    while True:
        m=np.minimum(L[x],L[y]); N=L.copy(); np.minimum.at(N,x,m); np.minimum.at(N,y,m); N=N[N]; N=N[N]
        if (N==L).all(): break
        L=N
    u,i=np.unique(L,return_inverse=True); print('left apart',len(v),'->',len(u)); return v[f.ravel()[u]],i.reshape(-1,3)

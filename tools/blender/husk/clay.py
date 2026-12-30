"""blender -b -P clay.py -- <npz> <out png> <views: front,back,side,head,torso,hand,...> [size] [colour: 0 clay, 1 by material]"""
import os,bpy,sys,numpy as np,math
from mathutils import Vector
a=sys.argv[sys.argv.index('--')+1:]; z=np.load(a[0]); size=int(a[3]) if len(a)>3 else 800; paint=len(a)>4 and a[4]=='1'
bpy.ops.wm.read_factory_settings(use_empty=True); s=bpy.context.scene; s.render.engine='CYCLES'; p=bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type='OPTIX'; p.get_devices()
for d in p.devices: d.use=d.type=='OPTIX'
s.cycles.device='GPU'; s.cycles.samples=48; s.cycles.use_denoising=True; s.view_settings.view_transform='AgX'
v=z['v'][:,[0,2,1]]*np.array([1,-1,1],np.float32); q=z['q']; m=bpy.data.meshes.new('h'); m.vertices.add(len(v)); m.vertices.foreach_set('co',v.ravel()); m.loops.add(q.size); m.loops.foreach_set('vertex_index',q.ravel()); m.polygons.add(len(q)); m.polygons.foreach_set('loop_start',np.arange(len(q))*4); m.update(calc_edges=True); m.validate(); m.shade_smooth(); o=bpy.data.objects.new('h',m); s.collection.objects.link(o)
mt=bpy.data.materials.new('m'); mt.use_nodes=True; b=mt.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(.42,.38,.35,1); b.inputs['Roughness'].default_value=.45
if 'c' in z.files or paint:
    if 'c' in z.files: C=z['c']
    else:
        w=z['i'][:,0].astype(int); H=np.random.RandomState(2).rand(4000,3)*.7+.15; C=H[w%4000]; C[w<0]=(.55,.45,.36)
    at=m.attributes.new('c','FLOAT_COLOR','POINT'); r=np.ones((len(C),4),np.float32); r[:,:3]=C[:,:3]; at.data.foreach_set('color',r.ravel()); n=mt.node_tree.nodes.new('ShaderNodeAttribute'); n.attribute_name='c'; mt.node_tree.links.new(n.outputs[0],b.inputs['Base Color'])
    if 'r' in z.files: at=m.attributes.new('r','FLOAT','POINT'); at.data.foreach_set('value',z['r'].astype(np.float32)); n=mt.node_tree.nodes.new('ShaderNodeAttribute'); n.attribute_name='r'; mt.node_tree.links.new(n.outputs[2],b.inputs['Roughness'])
m.materials.append(mt); w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.05,.055,.065,1); w.node_tree.nodes['Background'].inputs[1].default_value=1.
def area(p,t,e,sz,c): l=bpy.data.lights.new('l','AREA'); l.energy=e; l.size=sz; l.color=c; q=bpy.data.objects.new('l',l); q.location=p; q.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler(); s.collection.objects.link(q); return q
V=dict(waist=((-.55,-.55,1.22),(-.14,-.02,1.12),.22),sac=((-.1,.9,1.15),(0,.1,1.02),.3),foot=((-.6,-.6,.35),(-.17,-.06,.08),.24),boot=((.6,-.75,.35),(.17,-.05,.12),.28),big=((.95,-.75,.75),(.47,-.26,.66),.36),front=((.5,-3.6,1.25),(0,0,.96),1.0),back=((-.9,3.5,1.3),(0,0,.96),1.0),side=((3.6,-.4,1.1),(0,0,.96),1.0),left=((-3.4,-1.2,1.1),(0,0,.96),1.0),head=((.26,-.78,1.74),(0,-.20,1.70),.30),face=((-.30,-.74,1.68),(0,-.20,1.68),.30),torso=((.35,-1.5,1.35),(.03,0,1.32),.62),hand=((.75,-1.0,.75),(.46,-.24,.66),.42),handr=((-.8,-1.0,.72),(-.46,-.24,.68),.36),rear=((-.4,1.5,1.55),(0,0,1.4),.62),feet=((-.55,-.9,.35),(-.0,-.02,.10),.55),arm=((1.4,-.9,1.35),(.34,0,1.25),.8),profile=((.95,-.35,1.70),(0,-.17,1.69),.32))
c=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',c); s.collection.objects.link(co); s.camera=co; L=[]
s.render.resolution_x=size; s.render.resolution_y=size
ims=[]
for n in a[2].split(','):
    p,t,h=V[n]; p,t=Vector(p),Vector(t); co.location=p; co.rotation_euler=(t-p).to_track_quat('-Z','Y').to_euler(); c.type='PERSP'; c.angle=2*math.atan(h/(p-t).length)
    for l in L: bpy.data.objects.remove(l)
    d=(p-t).normalized(); r=d.cross(Vector((0,0,1))).normalized(); k=h; L=[area(t+d*2*k-r*1.8*k+Vector((0,0,2.0*k)),t,95*k*k,.9*k,(1,.94,.86)),area(t+d*.6*k+r*2.6*k+Vector((0,0,.3*k)),t,30*k*k,1.6*k,(.7,.8,1)),area(t-d*2.2*k+r*1.0*k+Vector((0,0,1.8*k)),t,110*k*k,.8*k,(.8,.88,1))]
    s.render.filepath=bpy.app.tempdir+n+'.png'; bpy.ops.render.render(write_still=True); im=bpy.data.images.load(s.render.filepath); e=np.empty(size*size*4,np.float32); im.pixels.foreach_get(e); ims.append(e.reshape(size,size,4))
al=np.concatenate(ims,1); o=bpy.data.images.new('o',al.shape[1],size); o.pixels.foreach_set(al.ravel()); o.filepath_raw=os.path.abspath(a[1]); o.file_format='PNG'; o.save(); print('SHOT')

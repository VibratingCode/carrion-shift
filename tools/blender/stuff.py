"""blender -b --factory-startup -P tools/blender/stuff.py -- <out png> <size>
Sheets of real material for everything that was built rather than born: guns, props, walls, floors. Each one repeats without a seam, because the pattern is drawn on a ring in four dimensions.
Kept the same way as textures/skins.png: slope in red and green, how deep in blue, how rough in alpha; one below the other."""
import bpy,sys,os,math
import numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from recipes import G
out,size=sys.argv[sys.argv.index('--')+1:][:2]; size=int(size)
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=16
p=bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type='OPTIX'; p.get_devices()
for d in p.devices: d.use=d.type=='OPTIX'
if any(d.use for d in p.devices): sc.cycles.device='GPU'
bpy.ops.mesh.primitive_plane_add(size=1); o=bpy.context.object
class R(G):
    """How many features fit across (a) and down (b) one sheet."""
    def ring(s,a,b,seed=0.,push=None):
        uv=s.n('TexCoord',2); sep=s.n('SeparateXYZ',0,Vector=uv).node; u,v=sep.outputs[0],sep.outputs[1]
        if push is not None: u=s.add(u,push[0]); v=s.add(v,push[1])
        c=lambda op,x,r:s.mul(s.m(op,s.mul(x,2*math.pi)),r/(2*math.pi)); q=s.n('CombineXYZ',0,X=s.add(c('COSINE',u,a),seed),Y=s.add(c('SINE',u,a),seed*.37),Z=c('COSINE',v,b)); return q,c('SINE',v,b)
    def ns(s,a,b=None,d=4.,r=.55,w=0.,seed=0.,push=None): q,k=s.ring(a,b or a,seed,push); return s.n('TexNoise',0,{'noise_dimensions':'4D'},Vector=q,W=k,Scale=1.,Detail=d,Roughness=r,Distortion=w)
    def vo(s,a,b=None,edge=False,seed=0.,push=None,out=0): q,k=s.ring(a,b or a,seed,push); return s.n('TexVoronoi',out,{'voronoi_dimensions':'4D','feature':'DISTANCE_TO_EDGE' if edge else 'F1'},Vector=q,W=k,Scale=1.)
    def rd(s,a,b=None,k=9.,d=2.,seed=0.,push=None): return s.m('SUBTRACT',1.,s.m('MULTIPLY',s.m('ABSOLUTE',s.m('SUBTRACT',s.ns(a,b,d,.5,0,seed,push),.5)),k,clamp=True),clamp=True)
    def push(s,a,k,seed=0.): return [s.mul(s.m('SUBTRACT',s.ns(a,a,3,.5,0,seed+t),.5),k) for t in(0,5.3)]
    def uv(s): q=s.n('SeparateXYZ',0,Vector=s.n('TexCoord',2)).node; return q.outputs[0],q.outputs[1]
# every one returns height, roughness 0..1 around .5
def steel(g): # turned and ground: long fine lines, a few real scratches, handling marks
    l=g.ns(5,260,3,.7,0,1); l2=g.ns(9,90,3,.6,0,2); d=g.step(g.vo(16,16,seed=12),.2,.05); hand=g.ns(3.5,3.5,6,.65,.4,14)
    return g.add(g.mul(l,.35),g.mul(l2,.2),g.mul(d,-.35)),g.add(.2,g.mul(l,.25),g.mul(hand,.45))
def cast(g): # sand cast: grain, pits, a ground patch here and there
    a=g.ns(70,70,4,.7,0,1); b=g.ns(18,18,5,.6,0,2); pit=g.mul(g.step(g.vo(34,34,seed=3),.34,.12),g.step(g.ns(7,7,3,.5,0,4),.45,.6)); flat=g.step(g.ns(5,5,5,.6,.5,6),.56,.62); return g.add(g.mul(a,g.m('SUBTRACT',1.,g.mul(flat,.75)),.8),g.mul(b,.6),g.mul(pit,-1.),g.mul(flat,.12)),g.add(.62,g.mul(b,.2),g.mul(flat,-.3))
def chipped(g): # thick paint: orange peel, chips with a clean step, hairline scratches, runs
    peel=g.ns(48,48,2,.5,0,1); q=g.push(9,.05,2); c=g.add(g.mul(g.ns(6,6,7,.72,.3,3,q),.75),g.mul(g.vo(22,22,seed=4,push=q),.25)); chip=g.step(c,.565,.578); rim=g.mul(g.step(c,.535,.562),g.m('SUBTRACT',1.,chip)); dust=g.ns(8,8,6,.7,.2,12)
    return g.add(g.mul(peel,.22),g.mul(chip,-1.3),g.mul(rim,.22),g.mul(chip,g.ns(80,80,3,.6,0,13),.4)),g.add(.22,g.mul(dust,.4),g.mul(chip,.3))
def polymer(g): # moulded grain, polished where hands go
    e=g.vo(58,58,True,1,g.push(14,.02,2)); peb=g.step(e,.0,.35); fine=g.ns(190,190,2,.6,0,3); hand=g.step(g.ns(4,4,5,.6,.3,4),.42,.66); return g.add(g.mul(peb,g.lerp(.75,.35,hand)),g.mul(fine,.25)),g.add(.68,g.mul(hand,-.35))
def leather(g): # creased hide
    q=g.push(7,.09,1); e=g.vo(24,24,True,2,q); e2=g.vo(75,75,True,3,q); cr=g.rd(7,9,11,3,4,q); pore=g.step(g.vo(60,60,seed=6),.25,.05); worn=g.step(g.ns(4,4,6,.6,.4,7),.48,.68); return g.add(g.mul(g.step(e,.0,.22),.9),g.mul(g.step(e2,.0,.2),.4),g.mul(cr,-.9),g.mul(pore,-.35)),g.add(.58,g.mul(worn,-.3),g.mul(cr,.2))
def wood(g): # figure, open grain, dents under the oil
    q=g.push(3,.12,1); f=g.ns(3,30,4,.6,.6,2,q); gr=g.rd(7,120,8,2,3,q); po=g.mul(g.step(g.ns(12,190,2,.6,0,4,q),.6,.7),1.); d=g.step(g.vo(9,9,seed=5),.2,.02); fig=g.m('SINE',g.mul(f,46.)); return g.add(g.mul(fig,.3),g.mul(gr,-.4),g.mul(po,-.8),g.mul(d,-.4)),g.add(.36,g.mul(po,.3),g.mul(fig,.07),g.mul(g.ns(4,4,5,.6,0,8),.2))
def weave(g): # heavy cloth: real over and under, pulled threads, creases
    u,v=g.uv(); n=64; q=g.push(6,.006,1); U=g.mul(g.add(u,q[0]),n); V=g.mul(g.add(v,q[1]),n); over=g.m('GREATER_THAN',g.mul(g.m('SINE',g.mul(U,math.pi)),g.m('SINE',g.mul(V,math.pi))),0.); a=g.m('ABSOLUTE',g.m('SINE',g.mul(U,math.pi))); b=g.m('ABSOLUTE',g.m('SINE',g.mul(V,math.pi))); th=g.lerp(g.mul(g.m('POWER',a,.5),g.add(.55,g.mul(b,.45))),g.mul(g.m('POWER',b,.5),g.add(.55,g.mul(a,.45))),over); fib=g.lerp(g.ns(300,40,2,.6,0,2),g.ns(40,300,2,.6,0,3),over); cr=g.rd(5,7,7,4,4); fuzz=g.ns(16,16,6,.7,0,6)
    return g.add(g.mul(th,1.),g.mul(fib,.35),g.mul(cr,-.5),g.mul(fuzz,.5)),g.add(.78,g.mul(fuzz,.2),g.mul(th,-.08))
def concrete(g): # cast in boards: bubbles, hairline cracks, damp
    a=g.ns(9,9,8,.68,.2,1); s=g.ns(110,110,3,.7,0,2); bub=g.mul(g.step(g.vo(26,26,seed=3),.3,.16),g.step(g.vo(26,26,seed=3,out=1),.62,.66)); q=g.push(12,.05,5); cr=g.mul(g.step(g.vo(4,4,True,6,q),.012,.0),g.step(g.ns(4,4,3,.5,0,7),.44,.54)); wear=g.step(g.ns(5,5,7,.7,.3,8),.54,.6); return g.add(g.mul(a,1.4),g.mul(s,.4),g.mul(bub,-1.3),g.mul(cr,-1.5),g.mul(wear,-.4),g.mul(wear,g.ns(60,60,3,.6,0,9),.6)),g.add(.72,g.mul(a,.2),g.mul(g.step(g.ns(4,4,5,.6,0,10),.5,.7),-.2))
def rust(g): # layers coming off layers
    q=g.push(10,.06,1); a=g.ns(7,7,9,.72,.5,2,q); f=g.step(a,.47,.49); f2=g.step(a,.57,.585); g1=g.ns(90,90,4,.75,0,4); bl=g.step(g.vo(38,38,seed=5,push=q),.5,.1); return g.add(g.mul(f,-.8),g.mul(f2,-.7),g.mul(g1,.7),g.mul(bl,.6)),g.add(.7,g.mul(g1,.25),g.mul(f2,-.1))
def rubber(g): # ribs of a hose or tyre side, bloom, small cuts
    fine=g.ns(120,120,3,.6,0,1); bloom=g.ns(5,5,6,.65,.3,2); return g.add(g.mul(fine,.45),g.mul(bloom,.3)),g.add(.62,g.mul(bloom,.3))
def glaze(g): # tile and enamel: a wavy skin, crazing, chips
    w=g.ns(4,4,2,.5,0,1); q=g.push(8,.04,2); cz=g.mul(g.step(g.vo(17,17,True,3,q),.018,.0),g.step(g.ns(4,4,3,.5,0,4),.42,.58)); chip=g.step(g.ns(9,9,6,.7,.2,5),.68,.69); lime=g.ns(7,7,6,.7,.2,6); return g.add(g.mul(w,1.6),g.mul(cz,-.45),g.mul(chip,-1.3)),g.add(.1,g.mul(lime,.3),g.mul(chip,.5),g.mul(cz,.2))
def stone(g): # split rock and asphalt: stones in tar
    e=g.vo(30,30,True,1,g.push(16,.03,2)); st=g.step(e,.0,.16); top=g.vo(30,30,seed=1,push=g.push(16,.03,2),out=1); s=g.ns(120,120,4,.7,0,3); return g.add(g.mul(st,1.1),g.mul(st,top,.6),g.mul(s,.5),g.mul(g.ns(6,6,5,.6,0,4),.6)),g.add(.86,g.mul(st,-.22),g.mul(top,.1))
ALL=[steel,cast,chipped,polymer,leather,wood,weave,concrete,rust,rubber,glaze,stone]; DEEP=[1.6,3,2.6,2.2,3,1.8,2.6,3.2,4,2,1.4,3.6]
mat=bpy.data.materials.new('m'); mat.use_nodes=True; o.data.materials.append(mat); im=bpy.data.images.new('i',size,size,float_buffer=True); im.colorspace_settings.name='Non-Color'; sheet=np.zeros((size*len(ALL),size,4),np.uint8)
MARKS=dict(steel=(260,.5,.35),chipped=(170,.6,.45),polymer=(70,.4,.25),rubber=(60,.7,.3),glaze=(90,.25,.35),wood=(45,.5,.3),cast=(60,.4,.3))
def scratch(H,r,name):
    """Real scratches: straight, tapered, a hair apart in little families, thrown up at the edges."""
    n,deep,ro=MARKS[name]; g=np.random.default_rng(7+len(name)); s=np.ptp(H)
    while n>0:
        x,y=g.random(2)*size; a=g.choice([.35,2.6,1.2])+g.normal(0,.35); L=size*.05*(1+g.pareto(2.2)); k=g.integers(1,5)
        for j in range(k):
            m=int(L*2)+4; t=np.linspace(0,1,m); bend=g.normal(0,.04); px=x+np.cos(a)*L*t-np.sin(a)*(j*g.uniform(2,6)+bend*L*t*t); py=y+np.sin(a)*L*t+np.cos(a)*(j*g.uniform(2,6)+bend*L*t*t); w=np.sin(np.pi*t)**.5*g.uniform(.2,1)*(t>g.random()*.2); wide=g.choice([.6,.6,1.1])
            for o in range(-3,4):
                d=np.exp(-(o/wide)**2)-.3*np.exp(-((abs(o)-2*wide)/.7)**2); X=np.round(px-np.sin(a)*o).astype(int)%size; Y=np.round(py+np.cos(a)*o).astype(int)%size; H[Y,X]-=s*deep*.2*w*d*.5; r[Y,X]+=ro*w*max(d,0)*.5
        n-=k
def bake(k):
    t=mat.node_tree; e=t.nodes.new('ShaderNodeEmission'); (t.links.new(k,e.inputs[0]) if not isinstance(k,float) else None); q=t.nodes.new('ShaderNodeOutputMaterial'); t.links.new(e.outputs[0],q.inputs[0]); i=t.nodes.new('ShaderNodeTexImage'); i.image=im; t.nodes.active=i; i.select=True
    bpy.ops.object.bake(type='EMIT',margin=0); a=np.empty(size*size*4,np.float32); im.pixels.foreach_get(a)
    for z in(e,q,i): t.nodes.remove(z)
    return a.reshape(size,size,4)[::-1,:,0].astype(np.float64)
f=np.fft.fftfreq(size)*size; K=np.exp(-2*(np.pi*np.hypot(*np.meshgrid(f,f))/size)**2*(size/90)**2)
for i,fn in enumerate(ALL):
    mat.node_tree.nodes.clear(); h,r=fn(R(mat.node_tree)); H=bake(h); r=bake(r); scratch(H,r,fn.__name__) if fn.__name__ in MARKS else None; H-=H.mean(); k=DEEP[i]*size/1024
    gx=(np.roll(H,-1,1)-np.roll(H,1,1))*k; gy=(np.roll(H,-1,0)-np.roll(H,1,0))*k; s=np.sqrt(1+gx*gx+gy*gy); low=np.fft.ifft2(np.fft.fft2(H)*K).real; c=(H-low)/(H-low).std()*.14+(low-low.mean())/(low.std()+1e-9)*.06+.55
    a=np.dstack([.5-gx/s*.5,.5-gy/s*.5,c,r]); sheet[i*size:(i+1)*size]=np.clip(a*255+.5,0,255).astype(np.uint8); edge=np.abs(H[:,0]-H[:,-1]).mean()/np.abs(H[:,0]-H[:,1]).mean(); print(f'SHEET {i} {fn.__name__} seam {edge:.2f} rough {r.mean():.2f}',flush=True)
q=bpy.data.images.new('o',size,size*len(ALL),alpha=True); q.alpha_mode='CHANNEL_PACKED'; q.colorspace_settings.name='Non-Color'; q.pixels.foreach_set((sheet[::-1].astype(np.float32)/255).ravel()); q.filepath_raw=os.path.abspath(out); q.file_format='PNG'; q.save()

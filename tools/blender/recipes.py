"""What every creature is made of, as Cycles materials. Colours come from the sculpt; everything here is what a finger would feel."""
import bpy
class G:
    """A small way of writing node graphs: every call returns a socket."""
    def __init__(s,t): s.t=t
    def n(s,k,out=0,props={},**inp):
        q=s.t.nodes.new('ShaderNode'+k)
        for a,b in props.items(): setattr(q,a,b)
        for a,b in inp.items(): s.put(q,a.replace('_',' '),b)
        return q.outputs[out]
    def put(s,q,a,b):
        i=q.inputs[int(a)] if a.isdigit() else q.inputs[a]
        if isinstance(b,bpy.types.NodeSocket): s.t.links.new(b,i)
        else: i.default_value=b
    def m(s,op,a,b=0.,c=0.,clamp=False):
        q=s.t.nodes.new('ShaderNodeMath'); q.operation=op; q.use_clamp=clamp
        for i,x in enumerate((a,b,c)): s.put(q,str(i),x)
        return q.outputs[0]
    def add(s,*a):
        r=a[0]
        for x in a[1:]: r=s.m('ADD',r,x)
        return r
    def mul(s,*a):
        r=a[0]
        for x in a[1:]: r=s.m('MULTIPLY',r,x)
        return r
    def step(s,x,a,b,lo=0.,hi=1.): return s.n('MapRange',0,{'interpolation_type':'SMOOTHSTEP'},Value=x,From_Min=a,From_Max=b,To_Min=lo,To_Max=hi) if a<b else s.n('MapRange',0,{'interpolation_type':'SMOOTHSTEP'},Value=x,From_Min=b,From_Max=a,To_Min=hi,To_Max=lo)
    def noise(s,p,f,d=6.,r=.55,w=0.,seed=0.): return s.n('TexNoise',0,{'noise_dimensions':'4D'},Vector=p,W=seed,Scale=f,Detail=d,Roughness=r,Distortion=w)
    def ridge(s,p,f,d=3.,w=0.,seed=0.,k=9.): # thin raised lines
        a=s.m('ABSOLUTE',s.m('SUBTRACT',s.noise(p,f,d,.5,w,seed),.5)); return s.m('SUBTRACT',1.,s.m('MULTIPLY',a,k,clamp=True),clamp=True)
    def cell(s,p,f,edge=False,smooth=False,rnd=1.,out=0): return s.n('TexVoronoi',out,{'feature':'DISTANCE_TO_EDGE' if edge else 'SMOOTH_F1' if smooth else 'F1'},Vector=p,Scale=f,Randomness=rnd)
    def stretch(s,p,x,y,z,turn=(0,0,0)): return s.n('Mapping',0,Vector=p,Scale=(x,y,z),Rotation=turn)
    def warp(s,p,f,k,seed=0.): # pushes the pattern about, so nothing lies on a grid
        c=s.n('TexNoise',1,{'noise_dimensions':'4D'},Vector=p,W=seed+3.,Scale=f,Detail=3.); o=s.t.nodes.new('ShaderNodeVectorMath'); o.operation='MULTIPLY_ADD'; s.t.links.new(c,o.inputs[0]); o.inputs[1].default_value=(k,)*3
        q=s.t.nodes.new('ShaderNodeVectorMath'); q.operation='SUBTRACT'; s.t.links.new(p,q.inputs[0]); q.inputs[1].default_value=(k*.5,)*3; s.t.links.new(q.outputs[0],o.inputs[2]); return o.outputs[0]
    def mix(s,a,b,t,mode='MIX'):
        q=s.t.nodes.new('ShaderNodeMix'); q.data_type='RGBA'; q.blend_type=mode; q.clamp_factor=True
        for i,x in((0,t),(6,a),(7,b)):
            if isinstance(x,bpy.types.NodeSocket): s.t.links.new(x,q.inputs[i])
            else: q.inputs[i].default_value=x if i==0 else (*x,1)
        return q.outputs[2]
    def lerp(s,a,b,t): return s.m('ADD',s.m('MULTIPLY',a,s.m('SUBTRACT',1.,t)),s.m('MULTIPLY',b,t))
# Each: height in "pores", roughness -1..1, tint and how much of it. p is in units of the body's own pore size.
def skin(g,p,s,R):
    q=g.warp(p,.35,1.1,s); pores=g.step(g.cell(q,11.),.34,.02); pores=g.mul(pores,g.step(g.noise(p,.9,2,seed=s),.35,.6,.35,1.)); fine=g.step(g.cell(g.warp(p,1.6,.35,s+1),5.2,edge=True),.0,.14)
    part=g.step(g.noise(p,.5,3,seed=s+6),.4,.62); fold=g.mul(g.ridge(g.stretch(q,1,.6,1),2.6,4,1.4,s+2,9),part); fold2=g.mul(g.ridge(g.stretch(q,.6,1,.8,(.5,.3,.2)),4.2,4,.9,s+5,9),g.m('SUBTRACT',1.15,part)); vein=g.ridge(g.warp(p,.3,2.2,s+8),.42,2,1.5,s+9,26); vein=g.mul(vein,g.step(g.noise(p,.18,2,seed=s+4),.42,.58)); wart=g.mul(g.step(g.cell(q,.95),.23,.05),g.step(g.cell(q,.95,out=1),.66,.7))
    h=g.add(g.mul(fine,.16),g.mul(pores,-.42),g.mul(fold,-.55),g.mul(fold2,-.4),g.mul(vein,1.0*R.get('veins',1)),g.mul(wart,1.0*R.get('warts',1)),g.mul(g.noise(p,.6,4,seed=s),.8),g.mul(g.noise(p,15,3,.7,seed=s+12),.42),g.mul(g.noise(p,4,3,.6,seed=s+13),.35)); return h,g.add(g.mul(pores,.5),g.mul(fold,-.25),g.mul(wart,-.4)),vein,wart
def hide(g,p,s,R):
    q=g.warp(p,.5,.9,s); e=g.cell(q,1.5,edge=True); scale=g.step(e,.0,.17); e2=g.cell(g.warp(p,1.5,.4,s+3),6.5,edge=True); small=g.step(e2,.0,.16); fold=g.ridge(g.stretch(q,1,.4,1),.55,3,1.4,s+2,7); wart=g.mul(g.step(g.cell(q,.7),.36,.06),g.step(g.cell(q,.7,out=1),.6,.64)); vein=g.ridge(g.warp(p,.2,2.5,s+8),.3,2,1.,s+9,30)
    h=g.add(g.mul(scale,1.15),g.mul(small,.55),g.mul(fold,-1.3),g.mul(wart,1.5*R.get('warts',1)),g.mul(g.noise(p,16,3,.7,seed=s),.5),g.mul(g.noise(p,4,4,.65,seed=s+7),.5),g.mul(vein,.35*R.get('veins',1))); return h,g.add(g.mul(scale,-.35),g.mul(fold,.3)),g.mul(vein,.5),wart
def shell(g,p,s,R):
    q=g.warp(p,.3,1.6,s); line=g.n('TexWave',1,{'wave_type':'RINGS','rings_direction':'SPHERICAL'},Vector=q,Scale=.62,Distortion=5.,Detail=3.); e0=g.cell(q,.55,edge=True); e1=g.cell(g.warp(p,.9,.8,s+9),2.6,edge=True); plate=g.step(e0,.0,.09); sub=g.step(e1,.0,.07); pit=g.mul(g.step(g.cell(p,6.5),.3,.08),g.step(g.cell(p,6.5,out=1),.45,.5)); scr=g.ridge(g.stretch(p,1,.06,.5,(.4,.9,.2)),2.2,2,.3,s+1,34); scr2=g.ridge(g.stretch(p,.07,1,.4,(.2,.3,.9)),1.8,2,.3,s+6,34)
    chip=g.mul(g.step(g.noise(p,1.4,5,.7,seed=s+3),.62,.66),g.step(e0,.2,.04)); h=g.add(g.mul(plate,1.9),g.mul(sub,.7),g.mul(line,.3),g.mul(g.noise(p,16,3,.7,seed=s),.5),g.mul(g.noise(p,4,4,.65,seed=s+7),.5),g.mul(pit,-.6),g.mul(scr,-.5),g.mul(scr2,-.4),g.mul(chip,-.9)); return h,g.add(g.mul(scr,.9),g.mul(scr2,.8),g.mul(chip,1.),g.mul(pit,.5),g.mul(g.m('SUBTRACT',1.,g.mul(plate,sub)),1.6),g.mul(g.noise(p,2.5,5,.7,seed=s+2),.9),.1),g.mul(chip,.0),chip
def crust(g,p,s,R):
    q=g.warp(p,.6,1.3,s); a=g.cell(q,.62,edge=True); b=g.cell(q,2.1,edge=True); plate=g.step(a,.0,.13); small=g.step(b,.0,.1); ash=g.noise(p,9,5,.75,seed=s); flake=g.step(g.noise(p,1.6,4,.6,1.,s+2),.52,.56)
    h=g.add(g.mul(plate,2.2),g.mul(small,.55),g.mul(ash,.9),g.mul(flake,.45)); return h,g.add(g.mul(plate,.5),.2),g.mul(g.step(a,.05,.0),.0),flake
def strands(g,p,s,R):
    q=g.warp(p,.35,1.5,s); a=g.ridge(g.stretch(q,1.6,.1,1.6),3.2,3,.5,s,6); b=g.ridge(g.stretch(q,1.6,.07,1.6),13.,2,.4,s+2,5); clump=g.noise(g.stretch(q,1,.14,1),1.2,3,.6,.5,s+4); h=g.add(g.mul(a,.9),g.mul(b,.5),g.mul(clump,2.0)); return h,g.add(g.mul(a,-.3),.2),g.mul(a,.0),clump
def bone(g,p,s):
    q=g.warp(p,.4,.8,s); grain=g.ridge(g.stretch(q,2.2,.16,2.2),4.6,3,.4,s,6); crack=g.mul(g.step(g.cell(g.warp(g.stretch(p,1.5,.3,1.5),.9,1.6,s+3),.7,edge=True),.02,.0),g.step(g.noise(p,.5,2,seed=s+8),.5,.62)); pit=g.mul(g.step(g.cell(p,5.),.3,.06),g.step(g.noise(p,.7,2,seed=s),.45,.62)); chip=g.step(g.noise(p,.9,5,.65,seed=s+6),.64,.67)
    return g.add(g.mul(grain,-.35),g.mul(crack,-1.),g.mul(pit,-.6),g.mul(chip,-.7),g.mul(g.noise(p,.8,3,seed=s),.5)),g.add(g.mul(grain,.3),g.mul(crack,.8),g.mul(chip,.6)),g.add(g.mul(crack,.45),g.mul(pit,.5),g.mul(grain,.3))
def muscle(g,p,s):
    q=g.warp(p,.3,1.6,s); bund=g.ridge(g.stretch(q,1.2,.1,1.2),1.6,2,.5,s,5); fib=g.ridge(g.stretch(q,1.4,.05,1.4),8.,2,.3,s+1,4); fib2=g.ridge(g.stretch(q,1.4,.06,1.4),3.4,2,.4,s+7,5); fat=g.step(g.noise(p,.8,4,.6,.6,s+2),.58,.66); web=g.mul(g.ridge(p,1.1,2,1.,s+4,20),.6)
    return g.add(g.mul(bund,-.7),g.mul(fib,-.75),g.mul(fib2,-.7),g.mul(fat,.9),g.mul(web,.5)),g.add(g.mul(fat,.4),-.35),fat,g.add(g.mul(bund,.7),g.mul(fib2,.6),g.mul(fib,.5))
def cloth(g,p,s):
    nap=g.noise(p,17,3,.7,seed=s+1); pill=g.noise(p,6,4,.65,seed=s+4); soft=g.noise(g.stretch(g.warp(p,.3,1.2,s+6),1,.4,1),.55,3,.5,.6,s+7); c2=g.ridge(g.stretch(g.warp(p,.5,1.,s+8),1,.35,1),1.1,2,1.,s+9,8); crease=g.ridge(g.stretch(g.warp(p,.3,1.4,s),1,.45,1),.5,2,1.2,s,6); fray=g.step(g.noise(p,1.1,5,.7,seed=s+2),.62,.66); dirt=g.noise(p,.35,5,.65,.5,s+5)
    return g.add(g.mul(nap,.5),g.mul(pill,.35),g.mul(soft,2.6),g.mul(c2,-.35),g.mul(crease,-.6),g.mul(fray,-.5),g.mul(dirt,.5)),g.add(g.mul(fray,.3),.35),fray,g.step(dirt,.5,.68)
def suit(g,p,s,R): h,r,fray,dirt=cloth(g,p,s); return h,r,g.mul(fray,0.),g.mul(fray,.5)
KIND=dict(suit=suit,skin=skin,hide=hide,shell=shell,crust=crust,strands=strands)
# pore: how many pores to the body's height. deep: how far they go in. scar: gashes. grime, blood: what sticks to it. vein: colour under the skin. blotch: a second colour in patches.
BASE=dict(kind='skin',pore=95.,deep=1.,scar=.6,grime=.45,blood=.35,vein=(.16,.03,.06),blotch=(1.1,.62,.56),blotchy=.62,wet=.25,veins=1.,warts=.6,rag=.7)
WHO=dict(
 husk=dict(scar=1.,blood=.6,blotch=(1.05,.5,.46),wet=.35,flesh=1.9),
 reaver=dict(kind='shell',pore=80,scar=.5,blotch=(.55,.8,1.15),wet=.2,flesh=1.4,calm=.35,blood=.45),
 spitter=dict(kind='hide',pore=85,blotch=(.85,1.2,.55),wet=.6,vein=(.1,.16,.01),warts=1.6,blood=.1),
 brute=dict(kind='hide',flesh=1.6,pore=95,scar=1.2,deep=1.2,blotch=(1.2,.72,.6),blood=.5,warts=.7),
 gnawer=dict(kind='hide',pore=70,scar=.4,blotch=(1.2,.8,.6)),
 skitter=dict(kind='shell',pore=75,scar=.2,blotch=(1.2,.7,1.1),wet=.5),
 marrow=dict(pore=70,scar=.3,blotch=(1.1,.9,.8),veins=.5),
 matriarch=dict(kind='shell',pore=150,scar=.7,blotch=(1.2,.75,.6),wet=.55,blood=.6),
 nest=dict(kind='hide',pore=90,wet=.8,veins=2.,blotch=(1.25,.7,.75),warts=1.4,blood=.6),
 clerk=dict(pore=120,scar=.5,blood=.6,blotch=(1.1,.9,.9)), stocker=dict(pore=115,scar=.9,blood=.7,blotch=(1.1,.85,.85)), hound=dict(pore=95,scar=-1.5,veins=.25,blotch=(1.15,.8,.75)),
 lurk=dict(kind='strands',pore=90,grime=.7,blood=.2), grin=dict(kind='strands',pore=110,blood=.6,grime=.5), landlord=dict(kind='strands',rag=.1,pore=130,blood=.4), moth=dict(kind='strands',pore=95,blood=.1,blotch=(1.2,1.0,.7)),
 maw=dict(kind='hide',pore=170,scar=1.2,wet=.8,blood=.9,blotch=(1.25,.7,.7),deep=1.2), forkman=dict(pore=140,scar=1.2,blood=.8,veins=1.4), drain=dict(pore=130,wet=.9,scar=.8,veins=1.8,blotch=(.8,1.05,.95),vein=(.02,.08,.09)),
 stoker=dict(kind='crust',pore=100,scar=.3,blood=.1,grime=.9,wet=0.), voice=dict(pore=130,scar=.9,veins=1.8,blotch=(.95,.9,1.1),vein=(.05,.02,.12)), firstborn=dict(kind='hide',pore=120,scar=1.,blood=.8,wet=.6,blotch=(1.3,.65,.55)),
 tangle=dict(pore=90,scar=1.,veins=1.6,blotch=(1.1,.85,.9)), bather=dict(pore=100,wet=1.,scar=.3,blood=.1,blotch=(.8,1.,1.05),vein=(.03,.07,.12)), porter=dict(rag=.15,pore=120,scar=.6,blood=.5), guest=dict(rag=.3,pore=115,scar=.5,blood=.5), crush=dict(pore=130,scar=1.2,blood=.9,veins=1.6))
PEOPLE='marine medic engineer quarter guard scout'.split()
for k in PEOPLE: WHO[k]=dict(kind='suit',pore=140,scar=-9.,veins=0.,flesh=0.,blood=.12,grime=.7,wet=0.,blotch=(.8,.78,.76),blotchy=.4,deep=.9)
def levels(name,n): return [(2,min(n*.24,42000)),(1,min(n*.07,11000))]
def make(name,tall):
    R={**BASE,**WHO.get(name,{})}; s=float(sum(ord(c)*(i+3) for i,c in enumerate(name))%97); mat=bpy.data.materials.new(name); mat.use_nodes=True; t=mat.node_tree; t.nodes.clear(); g=G(t)
    pos=g.n('NewGeometry',0); p=g.n('Mapping',0,Vector=pos,Scale=(R['pore']/tall/7.,)*3,Location=(s,s*.7,-s)); col=g.n('Attribute',0,{'attribute_name':'col'}); sep=g.n('SeparateColor',0,Color=g.n('Attribute',0,{'attribute_name':'stuff'})).node; aux=g.n('SeparateColor',0,Color=g.n('Attribute',0,{'attribute_name':'aux'})).node
    rag=g.mul(g.m('SUBTRACT',g.noise(p,1.6,5,.65,seed=s),.5),R['rag']); on=lambda x:g.step(g.add(x,g.mul(rag,g.step(x,.02,.1))),.38,.62)
    kb,km,kc=on(sep.outputs[0]),on(sep.outputs[1]),on(sep.outputs[2]); kx=on(g.n('Attribute',3,{'attribute_name':'stuff'})); own=g.m('SUBTRACT',1.,g.add(kb,km,kc,kx),clamp=True)
    h0,r0,vein,bump=KIND[R['kind']](g,p,s,R); hb,rb,stain=bone(g,p,s+11); hm,rm,fat,deepm=muscle(g,p,s+17); hc,rc,fray,dirtc=cloth(g,p,s+23)
    # gashes: a few long cuts with swollen lips and raw meat in them
    gq=g.warp(g.stretch(p,.2,.5,.34,(.5,.4,1.1)),.6,1.,s+31); cut=g.cell(gq,.8,edge=True); few=g.step(g.noise(p,.3,2,seed=s+33),.7-.1*R['scar'],.8-.1*R['scar']); wound=g.mul(g.step(cut,.035,.0),few,own); lips=g.mul(g.step(cut,.11,.035),few,own)
    h=g.add(g.mul(g.m('SUBTRACT',h0,dict(suit=1.,skin=.1,hide=.2,shell=1.6,crust=2.,strands=1.4)[R['kind']]),own),g.mul(hb,kb),g.mul(hm,km),g.mul(hc,kc),g.mul(lips,1.3),g.mul(wound,-3.4))
    r=g.add(g.mul(r0,own),g.mul(rb,kb),g.mul(rm,km),g.mul(rc,kc)); lin=g.n('Gamma',0,Color=col,Gamma=2.)
    low=g.step(g.n('SeparateXYZ',1,Vector=pos),0.,tall*.55,1.,.0); cav=g.step(h,-1.6,1.4)
    # colour
    c=g.mix(lin,g.mix(lin,R['blotch'],1.,'MULTIPLY'),g.mul(g.step(g.noise(p,.3,6,.68,.8,s+41),.46,.64),R['blotchy'],own)); c=g.mix(c,g.mix(c,(.62,.55,.52),1.,'MULTIPLY'),g.mul(g.step(g.noise(p,1.3,6,.7,seed=s+43),.42,.68),.75,own))
    c=g.mix(c,g.mix(c,(1.75,1.5,1.4),1.,'MULTIPLY'),km); c=g.mix(c,R['vein'],g.mul(vein,own,.6*min(1.5,R['veins']))); c=g.mix(c,g.mix(c,(1.5,1.15,1.0),1.,'MULTIPLY'),g.mul(bump,own,.35)); c=g.mix(c,(.17,.1,.045),g.mul(stain,kb,.62)); c=g.mix(c,(.5,.33,.16),g.mul(fat,km,.55)); c=g.mix(c,(.16,.008,.006),g.mul(deepm,km,.34)); c=g.mix(c,g.mix(c,(.35,.29,.24),1.,'MULTIPLY'),g.mul(dirtc,kc,.75)); c=g.mix(c,g.mix(c,(1.5,1.45,1.35),1.,'MULTIPLY'),g.mul(fray,kc,.35))
    c=g.mix(c,g.mix(c,(.3,.2,.19),1.,'MULTIPLY'),g.step(cav,.62,.2)); c=g.mix(c,(.024,.017,.012),g.mul(g.step(g.add(g.noise(p,.5,6,.7,.5,s+47),g.mul(low,.22)),.6,.84),g.step(cav,.95,.35),R['grime']))
    c=g.mix(c,(.32,.04,.03),g.mul(lips,.55)); c=g.mix(c,(.11,.003,.003),wound); run=g.step(g.noise(g.stretch(p,1.,.16,1.),.6,5,.6,.4,s+53),.68,.76); c=g.mix(c,(.085,.003,.002),g.mul(run,R['blood'],g.step(cav,1.05,.2),g.m('SUBTRACT',.95,g.mul(km,.85))))
    gl=aux.outputs[0]; ro=g.add(g.m('SUBTRACT',.86,g.mul(gl,.5)),g.mul(r,.16),g.mul(g.m('SUBTRACT',.5,cav),.12),g.mul(g.m('SUBTRACT',g.noise(p,3,4,seed=s+57),.5),.25),g.mul(g.step(g.noise(p,.45,4,.6,.4,s+61),.55,.68),-.5*R['wet']),.05); ro=g.m('MAXIMUM',ro,.3); ro=g.lerp(ro,.2,g.m('ADD',wound,g.mul(run,.8*R['blood']),clamp=True)); ro=g.m('ADD',ro,0.,clamp=True)
    size=tall/R['pore']*.34*R['deep']; bmp=g.n('Bump',0,Strength=1.,Distance=size,Height=h); sh=g.n('BsdfPrincipled',0,Normal=bmp,Base_Color=c,Roughness=ro); o=t.nodes.new('ShaderNodeOutputMaterial'); t.links.new(sh,o.inputs[0])
    return mat,dict(shader=sh,albedo=c,rough=ro,cavity=cav)

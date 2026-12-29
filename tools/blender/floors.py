"""python tools/blender/floors.py <fields npz> [names...]   The nine floors, 8 m a side. Same layouts and colours as ever, now with relief: colour and how rough in the picture, slope in _n."""
import sys,os,numpy as np
from PIL import Image,ImageDraw
from concurrent.futures import ProcessPoolExecutor
F=dict(np.load(sys.argv[1])); S=F['big'].shape[0]
for k in('peb','pebid'): q=F[k]; F[k+'3']=(q[(np.arange(S)*3)%S][:,(np.arange(S)*3)%S]); F[k]=q[(np.arange(S)*2)%S][:,(np.arange(S)*2)%S] # smaller stones
M=S/8; y,x=np.mgrid[0:S,0:S].astype(np.float32); C=np.array
sm=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1))
def mix(a,b,k): return a*(1-k[...,None])+C(b)*k[...,None]
st=lambda n:(F[n]-F[n].mean())/F[n].std() # centred, about -2 to 2
roll=lambda n,a,b:np.roll(F[n],(a,b),(0,1))
def ridge(v,k): return np.clip(1-np.abs(v-.5)*k,0,1)
def near(v,p): return np.minimum(v%p,p-v%p)
def draw(f):
    im=Image.new('L',(S*2,S*2)); f(ImageDraw.Draw(im)); return np.asarray(im.resize((S,S),Image.LANCZOS),np.float32)/255
def scratches(n,seed,L=.5,w=1):
    g=np.random.default_rng(seed); im=Image.new('L',(S*2,S*2)); d=ImageDraw.Draw(im)
    for i in range(n):
        a=g.random()*6.283; l=g.exponential(L)*M*2+10; X,Y=g.random(2)*S*2; b=g.normal(0,.15)
        for ox in(-2*S,0,2*S):
            for oy in(-2*S,0,2*S): d.line([(X+ox+np.cos(a+b*t)*l*t,Y+oy+np.sin(a+b*t)*l*t) for t in np.linspace(0,1,8)],fill=int(g.uniform(70,255)),width=w)
    return np.asarray(im.resize((S,S),Image.LANCZOS),np.float32)/255
def out(n,c,h,r,wear=1.): # h in millimetres
    k=M/1000/2; gx=(np.roll(h,-1,1)-np.roll(h,1,1))*k; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*k; s=np.sqrt(1+gx*gx+gy*gy); f=np.fft.rfft2(h); q=np.hypot(np.fft.fftfreq(S)[:,None],np.fft.rfftfreq(S)[None]); deep=h-np.fft.irfft2(f*np.exp(-(q*70)**2),(S,S)); c=c*np.clip(1+deep*.16,.4,1.25)[...,None] # low places are dark
    Image.fromarray(np.dstack([(np.clip(c,0,1)**(1/2.2)*255+.5),np.clip(r,.03,.99)*255]).astype('u1'),'RGBA').save(f'textures/{n}.png'); Image.fromarray((np.dstack([-gx/s,-gy/s,1/s])*127.5+127.5).astype('u1')).save(f'textures/{n}_n.png'); print(n,'relief %.1f mm, rough %.2f'%(np.ptp(h),r.mean()),flush=True)
def crack(n,w,where): return sm(w,0,F[n])*where
def floor():
    T=2*M; i=(x//T).astype(int); j=(y//T).astype(int); u=x%T/T; v=y%T/T; e=np.minimum(np.minimum(u,1-u),np.minimum(v,1-v))*2000; id_=(i*7+j*13)%16; g=np.random.default_rng(3).random(16)[id_]
    grate=((i==1)&(j==0))|((i==0)&(j==2))|((i==2)&(j==3)); haz=(i==2)&(j==1); tread=((i==3)&(j==0))|((i==0)&(j==3))
    c=C([.235,.25,.29])*(.72+.3*g+.16*st('big')*.5+.05*st('mid'))[...,None]; r=.5+.09*st('mid')+.05*st('fine'); h=sm(5,14,e)*3+g*1.2+st('fine')*.05+st('mid')*.12
    # diamond tread, raised lozenges turned every other one
    p=T/16; a=(x/p)%1-.5; b=(y/p)%1-.5; k=((x//p)+(y//p))%2; q=np.where(k==0,a+b,a-b); w=np.where(k==0,a-b,a+b); loz=sm(1.,.72,np.hypot(q/.56,w/.16))*tread*sm(60,75,e); h+=loz*1.8; c=mix(c,[.42,.44,.47],loz*.45); r-=loz*.12
    # paint wearing through to steel, long drag marks, rust from the seams and in pools
    bare=sm(.525,.56,F['big2']*.75+F['fine']*.25+sm(120,10,e)*.03); c=mix(c,C([.30,.31,.33])*1.1,bare*.55); r-=bare*.1; h-=bare*.18; sc=scratches(900,1,.35); c=mix(c,[.42,.43,.46],sc*.5); h-=sc*.35; r-=sc*.08
    ru=sm(.555,.60,F['rust']*.8+F['mid']*.1+F['fine']*.1+sm(160,0,e)*.05)*~haz; tone=(F['rust']*1.4+F['fine']*.9-.7)[...,None]; c=mix(c,0,ru*.93)+(C([.135,.05,.02])*(.35+1.5*np.clip(tone,0,1.4)))*(ru*.93)[...,None]; r=r*(1-ru)+(.86+.05*st('fine'))*ru; h+=ru*(.35*st('fine')+.45)
    # hazard frame
    ins=(e>95)&(e<300); s=sm(-.06,.06,np.sin((x+y)/T*2*np.pi*8)); f=haz*sm(90,96,e)*sm(304,298,e); chip=sm(.60,.575,F['big']*.35+F['mid']*.4+F['fine']*.25+.04)*(1-sc*.8); c=mix(c,0,f*chip)+(C([.62,.36,.02])*s[...,None]+C([.022,.022,.025])*(1-s[...,None]))*(f*chip)[...,None]; h+=f*chip*.25; r=r*(1-f*chip)+.42*f*chip
    # grating you can look down through
    bx=near(x,T/22); by=near(y,T/9); bar=sm(5.2,3.6,bx); tie=sm(4.2,2.8,by); inside=sm(38,44,e); steel=np.maximum(bar,tie*.86); hole=grate*inside*(1-steel); gi=grate*inside; h=h*(1-gi)+gi*(steel*9-9+steel*bar*.8); mt=C([.21,.22,.24])*(.75+.5*F['mid'])[...,None]; mt=mix(mt,[.17,.065,.025],sm(.5,.58,F['rust'])*.7); c=np.where((gi>.5)[...,None],mt*(.03+.97*steel[...,None]),c); r=r*(1-gi)+gi*(.5+.3*(1-steel))
    c*=(1-.93*sm(9,3,e))[...,None]; h-=sm(9,2,e)*6
    for bu in(.065,.935):
        for bv in(.065,.935): d=np.hypot((u-bu)*2000,(v-bv)*2000); hd=sm(27,24,d); ring=sm(40,34,d)*(1-hd); c=mix(c,[.33,.34,.36],hd*.85); c*=(1-.5*ring)[...,None]; h+=hd*3.2*np.sqrt(np.clip(1-(d/34)**2,0,1))-hd*1.6*((np.abs((u-bu)*2000*.8+(v-bv)*2000*.6)<3.2)&(d<20)); r=r*(1-hd)+.36*hd
    c*=(1-.35*sm(.52,.64,F['big'])*(1-ru))[...,None]; r+=.1*sm(.52,.64,F['big']); out('floor',c,h,r)
def back(): # old carpet: pile lying this way and that, trodden paths, and damp
    lie=st('lie'); p=st('pile'); c=C([.44,.355,.15])*(.72+.13*p+.10*lie+.07*st('big'))[...,None]; tuft=(np.random.default_rng(1).random((S,S))-.5); c*=(1+.35*tuft)[...,None]; damp=sm(.55,.6,F['big2']*.9+F['fine']*.1); ringg=ridge(F['big2']*.9+F['fine']*.1-.055,26); c=mix(c,c*C([.42,.38,.33]),damp*.85); c=mix(c,C([.2,.13,.04]),ringg*.35); wornp=sm(.5,.64,F['big']); c=mix(c,C([.36,.31,.19])*(.8+.2*p[...,None]),wornp*.4); out('floor_back',c,p*1.0*(1-.5*wornp)*(1-.4*damp)+lie*.8+tuft*.8,.95-.33*damp+0*p)
def hotel():
    u=x/M+F['fine']*.012; v=y/M+roll('fine',300,700)*.012; a=(u+v)%1; b=(u-v)%1; d=np.minimum(np.minimum(a,1-a),np.minimum(b,1-b)); tre=sm(.075,.062,d); inner=sm(.115,.105,d)-tre; px=a-.5; py=b-.5; r=np.hypot(px,py)*2; th=np.arctan2(py,px); med=sm(.35+.12*np.cos(th*8),.33+.12*np.cos(th*8),r); core=sm(.17,.15,r); ringg=sm(.045,.033,np.abs(r-.62)); vine=sm(.02,.012,np.abs(d-.045-.018*np.sin((x+y)/M*6.283*3)))*tre
    c=np.ones((S,S,3))*C([.155,.018,.02]); 
    for q,k in(([.06,.008,.018],inner),([.40,.235,.06],tre),([.16,.03,.02],vine),([.30,.17,.045],ringg),([.42,.25,.075],med),([.07,.09,.06],core)): c=mix(c,q,k)
    p=st('pile'); kn=np.sin(x*np.pi/2.0)*np.sin(y*np.pi/2.0); c*=(.78+.15*p+.07*st('lie')+.06*st('big'))[...,None]; w=sm(.54,.66,F['big']); c=mix(c,C([.17,.10,.075])*(.8+.25*p[...,None]),w*.42); damp=sm(.57,.62,F['big2']); c*=(1-.52*damp)[...,None]; up=np.maximum(tre,np.maximum(med,ringg)); out('floor_hotel',c,p*.8+up*1.4*(1-w*.6)+st('lie')*.6,.93-.25*damp-.06*up)
def outside_(): # asphalt: stones in tar, patches, crocodile cracks, wet
    st_=sm(.03,.16,F['peb3']); s=F['pebid3']; w=sm(.45,.62,F['big']); c=C([.115,.12,.128])*(.35+.55*st_*(.55+.9*s))[...,None]+C([.05,.048,.045])*(st_*(s>.9))[...,None]; h=st_*(1.1+.9*s)*(.6+.6*w)+st('mid')*.6
    pat=draw(lambda d:[d.rectangle([int(k*S*2) for k in q],fill=255) for q in((.28,.31,.45,.49),(.55,.38,.72,.56),(.75,.39,.97,.53),(.21,.71,.40,.86))]); pe=np.clip(pat+(F['fine']-.5)*.6*((pat>.02)&(pat<.98)),0,1); c=mix(c,C([.052,.054,.058])*(.8+.4*F['fine'][...,None]),pe*.85); h=h*(1-pe*.6)+pe*1.6; ed=np.clip(np.abs(np.roll(pat,3,0)-np.roll(pat,-3,0))+np.abs(np.roll(pat,3,1)-np.roll(pat,-3,1)),0,1); c*=(1-.75*ed)[...,None]; h-=ed*1.2
    cr=np.maximum(crack('crack',.012,sm(.46,.54,F['big2'])),crack('crack2',.02,sm(.56,.62,F['big2']))); c*=(1-.85*cr)[...,None]; h-=cr*4.5; damp=sm(.52,.56,roll('big',500,900)*.9+F['mid']*.1); c=mix(c,c*C([.42,.45,.5]),damp*.85); c=mix(c,[.23,.225,.21],sm(.55,.7,F['mid'])*.18*(1-damp)); out('floor_out',c*1.7,h,.93-.5*damp-.05*s)
def conc(tint,seed=0): # trowelled concrete: swirl, bubbles, stone showing where it has worn
    a=roll('big',seed,seed*2); w=sm(.53,.6,roll('big2',seed*3,seed)*.8+F['fine']*.2); st_=sm(.02,.1,F['peb'])*(F['pebid']>.45); bub=sm(.22,.14,F['pit'])*(F['pits']>.8); c=C(tint)*(.80+.07*((a-a.mean())/a.std())+.05*st('mid')+.05*st('fine')+.03*st('grit'))[...,None]; c=mix(c,C(tint)*(.55+.75*F['pebid'][...,None]),w*st_*.55); c*=(1-.65*bub)[...,None]; return c,st('mid')*.25+st('fine')*.1-w*.5+w*st_*.45-bub*1.8,.74+.06*st('mid')-.05*w
def park():
    c,h,r=conc([.30,.31,.32]); line=draw(lambda d:[d.rectangle([k*S//1024 for k in q],fill=255) for q in((0,20,2048,46),(500,20,526,1100),(1524,20,1550,1100))]); chip=sm(.575,.55,F['big2']*.45+F['mid']*.3+F['fine']*.25); l=line*chip; c=mix(c,C([.74,.72,.62])*(.8+.3*F['mid'][...,None]),l*.92); h+=l*.35; r-=l*.18; cr=crack('crack',.007,sm(.47,.52,F['big'])); c*=(1-.8*cr)[...,None]; h-=cr*3.5
    oil=sm(.565,.6,roll('rust',900,300)*.8+F['mid']*.2); c=mix(c,C([.02,.019,.018]),oil*.8); r-=oil*.5
    for a in(.33,.40,.80,.87): d=np.abs(x/S-a-.012*np.sin(y/S*6.283))*8; t=sm(.13,.09,d)*(.35+.65*sm(.4,.6,F['flow']))*(.65+.35*sm(.2,.6,np.sin(y/M*6.283*14+np.sign(x/S-a)*1.5))); c*=(1-.42*t)[...,None]; r-=t*.08
    out('floor_park',c,h,r)
def pipe():
    c,h,r=conc([.21,.185,.16],333); X=(x/M)%4; gr=X<1.5; bar=sm(.19,.13,near(x/M*14,1)); tie=sm(.075,.045,near(y/M*4,1)); s=np.maximum(bar,tie*.9); mt=C([.24,.19,.15])*(.6+.8*F['mid'])[...,None]; mt=mix(mt,[.19,.07,.022],sm(.48,.58,F['rust'])*.85); c=np.where(gr[...,None],mt*(.04+.96*s[...,None]),c); h=np.where(gr,s*9-9+st('fine')*.15,h); r=np.where(gr,.55+.3*(1-s),r)
    e=np.abs(X-.75); ru=np.exp(-np.maximum(0,e-.75)*2.2)*(e>.75)*sm(.44,.58,F['flow'].T*.5+F['rust']*.5); c=mix(c,C([.2,.075,.025])*(.4+1.2*F['fine'][...,None]),ru*.9); r+=ru*.1; lip=sm(.04,.03,np.abs(e-.77)); c=mix(c,C([.32,.28,.22])*(.7+.6*F['mid'][...,None]),lip); h=h*(1-lip)+lip*2.4; r=r*(1-lip)+.45*lip; wet=sm(.55,.59,F['big']); c*=(1-.4*wet*~gr)[...,None]; r-=.45*wet*~gr; cr=crack('crack',.007,sm(.48,.54,F['big2']))*~gr; c*=(1-.8*cr)[...,None]; h-=cr*3; out('floor_pipe',c,h,r)
def party():
    q=S//8; i=x//q; j=y//q; P=C([[.62,.09,.16],[.72,.47,.05],[.07,.30,.52],[.16,.42,.16]]); old=C(Image.open('textures/floor_party.png').convert('RGB').resize((8,8),Image.BOX)); ii=((i+j*3)%4).astype(int); c=np.where((((i+j)%2)==0)[...,None],C([.62,.58,.48]),P[ii]*.8); g=np.random.default_rng(5).random((8,8))[j.astype(int),i.astype(int)]; c=c*(.82+.14*g+.05*st('big')+.03*st('mid'))[...,None]; swirl=sm(.55,.66,roll('flow',int(300),100)); c=mix(c,c*1.18+.012,swirl*.5); e=np.minimum(near(x,q),near(y,q))/M*1000; c*=(1-.8*sm(4,1.5,e))[...,None]; h=sm(1,7,e)*1.1+g*.7+st('mid')*.05; r=.3+.12*st('mid')*.5+.1*swirl
    sc=scratches(500,9,.25); c*=(1-.3*sc)[...,None]; h-=sc*.12; r+=sc*.2; R=np.random.default_rng(3); K=2; im=Image.new('RGBA',(S*K,S*K)); d=ImageDraw.Draw(im); hi=Image.new('L',(S*K,S*K)); dh=ImageDraw.Draw(hi); COL=[(236,60,80),(250,200,40),(60,150,230),(90,200,90),(240,240,230),(200,90,210)]
    for k in range(560):
        X,Y=R.integers(0,S*K,2); an=R.random()*3.14; f=K*S/1024; w,l=R.uniform(2,4)*f,R.uniform(5,10)*f; co,si=np.cos(an),np.sin(an); n=9; top=[(X+co*l*t-si*(w+.25*l*np.sin(t*2)),Y+si*l*t+co*(w+.25*l*np.sin(t*2))) for t in np.linspace(-1,1,n)]; bot=[(X+co*l*t+si*(w-.25*l*np.sin(t*2)),Y+si*l*t-co*(w-.25*l*np.sin(t*2))) for t in np.linspace(1,-1,n)]; sh=R.uniform(.7,1); d.polygon(top+bot,fill=tuple(int(q_*sh) for q_ in COL[k%6])+(255,)); dh.polygon(top+bot,fill=int(R.uniform(120,255)))
    o=np.asarray(im.resize((S,S),Image.LANCZOS),np.float32)/255; al=o[...,3]; c=c*(1-al[...,None])+(o[...,:3]**2.2)*al[...,None]*.85; h+=np.asarray(hi.resize((S,S),Image.LANCZOS),np.float32)/255*1.3; r=r*(1-al)+.5*al; s=sm(.56,.6,F['big2']*.85+F['fine']*.15); c=mix(c,c*C([.5,.42,.36]),s); r+=.25*s; out('floor_party',c,h,r)
def run(): # waxed sheet flooring: flecks, joins, trolley tracks, wax worn dull down the middle
    q=S//4; fl=(F['pebid']>.72)*sm(.02,.08,F['peb']); fd=(F['pebid']<.22)*sm(.02,.08,F['peb']); c=C([.36,.35,.32])*(.82+.06*st('big'))[...,None]; c=mix(c,[.44,.43,.40],fl*.5); c=mix(c,[.17,.17,.165],fd*.45); e=np.minimum(near(x,q),near(y,q))/M*1000; c*=(1-.7*sm(4.5,1.5,e))[...,None]; h=sm(0,9,e)*.8+st('mid')*.05; dull=sm(.48,.6,F['big2']); r=.24+.22*dull+.03*st('mid'); R=np.random.default_rng(6)
    for a in range(11): X0,Y0=R.integers(0,S,2); rr=R.uniform(120,420)*S/1024; d=np.abs(np.hypot((x-X0+S/2)%S-S/2,(y-Y0+S/2)%S-S/2)-rr); t=sm(8,4,d)*sm(.42,.58,roll('mid',a*150,a*90)); c*=(1-.6*t)[...,None]; r+=t*.2
    sc=scratches(1100,4,.2); c*=(1-.25*sc)[...,None]; r+=sc*.25; h-=sc*.1; dirt=sm(30,4,e)*F['mid']; c*=(1-.5*dirt)[...,None]; b=sm(.585,.61,F['rust']); c=mix(c,C([.13,.018,.012]),b*.55); out('floor_run',c,h,r)
def store(): # polished shop floor with a saw cut every four metres and one arrow
    c,h,r=conc([.52,.525,.53],777); h*=.35; r=.3+.1*st('big')*.6+.05*st('mid'); e=np.minimum(near(x,S//2),near(y,S//2))/M*1000; c*=(1-.75*sm(6,3,e))[...,None]; h-=sm(6,3,e)*4; old=np.asarray(Image.open('textures/kept_store.png').convert('RGB').resize((S,S),Image.LANCZOS),np.float32) if os.path.exists('textures/kept_store.png') else None
    arrow=draw(lambda d:d.polygon([(int(a*S*2),int(b*S*2)) for a,b in((.25,.136),(.323,.225),(.28,.225),(.28,.365),(.222,.365),(.222,.225),(.178,.225))],fill=255)); w=arrow*sm(.6,.565,F['big2']*.4+F['mid']*.35+F['fine']*.25); c=mix(c,C([.72,.55,.08])*(.9+.15*F['mid'][...,None]),w*.95); h+=w*.3; cr=crack('crack',.004,sm(.5,.56,F['big'])); c*=(1-.6*cr)[...,None]; h-=cr*1.5; sc=scratches(700,8,.35); c*=(1-.15*sc)[...,None]; r+=sc*.2; out('floor_store',c,h,r)
ALL=dict(floor=floor,back=back,hotel=hotel,out=outside_,park=park,pipe=pipe,party=party,run=run,store=store)
def go(n): ALL[n]()
if __name__=='__main__':
    with ProcessPoolExecutor(3) as p: list(p.map(go,sys.argv[2:] or ALL))

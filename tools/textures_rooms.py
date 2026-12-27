"""Floors for the deeper Backrooms: car park, pipe tunnels, hotel, party rooms, red corridor. Run from the project folder."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
R=np.random.default_rng(15); S=1024
def noise(n):
    a=R.random((n,n)); a=np.pad(a,((0,1),(0,1)),'wrap'); im=Image.fromarray((a*255).astype('u1')); return np.asarray(im.resize((S+S//n,)*2,Image.BICUBIC),float)[:S,:S]/255
fb=lambda b,o=5:sum(noise(b*2**i)*.5**i for i in range(o))/1.94
def out(n,c,h,k):
    Image.fromarray((np.clip(c,0,1)**(1/2.2)*255).astype('u1')).save(f'textures/{n}.png')
    gx=np.roll(h,-1,1)-np.roll(h,1,1); gy=np.roll(h,-1,0)-np.roll(h,1,0); m=np.dstack((-gx*k,-gy*k,np.ones_like(h))); m/=np.linalg.norm(m,axis=2,keepdims=True)
    Image.fromarray(((m*.5+.5)*255).astype('u1')).save(f'textures/{n}_n.png')
y,x=np.mgrid[0:S,0:S]; M=S/8 # pixels a metre
sm=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1))
mix=lambda a,b,k:a*(1-k[...,None])+np.asarray(b)*k[...,None]
def draw(f,blur=1.0):
    im=Image.new('L',(S*2,S*2)); f(ImageDraw.Draw(im)); return np.asarray(im.resize((S,S),Image.LANCZOS).filter(ImageFilter.GaussianBlur(blur)),float)/255
fibre=np.asarray(Image.fromarray((R.random((S,S))*255).astype('u1')).filter(ImageFilter.GaussianBlur(.9)),float)/255
# car park: old concrete, bay lines, oil, tyre marks, hairline cracks
g=fb(4); f=fb(64,4); c=np.array([.30,.31,.32])*(.55+.7*g[...,None])*(.85+.3*f[...,None]); h=f*.06
line=draw(lambda d:[d.rectangle(q,fill=255) for q in ((0,20,2048,46),(500,20,526,1100),(1524,20,1550,1100))]); worn=line*sm(.36,.5,fb(20)); c=mix(c,[.74,.72,.62],worn*.85); h+=worn*.02
crack=np.exp(-np.abs(fb(3)-.5)*260)*sm(.45,.6,fb(2)); c*=1-.6*crack[...,None]; h-=crack*.12
oil=sm(.62,.74,fb(5)); c*=1-.72*oil[...,None]
for a in(.33,.40,.80,.87): t=np.exp(-((x/S-a-.012*np.sin(y/S*6.283))*60)**2)*(.4+.6*noise(64)); c*=1-.32*t[...,None]
out('floor_park',c,h,5)
# pipe tunnels: poured concrete with a run of steel grating, rust bleeding out from it
g=fb(5); c=np.array([.21,.185,.16])*(.5+.8*g[...,None])*(.8+.4*fb(80,3)[...,None]); h=fb(48,4)*.12
gr=((x/M)%4<1.5); bar=np.minimum((x/M*14)%1,1-(x/M*14)%1)<.17; tie=np.minimum((y/M*4)%1,1-(y/M*4)%1)<.06; steel=gr&(bar|tie); hole=gr&~steel
c[hole]*=.12; c[steel]=np.array([.24,.19,.15])*(.5+.9*fb(30)[steel][:,None]); h=h-hole*.35+steel*.05
edge=np.abs((x/M)%4-.75); rust=np.exp(-np.maximum(0,edge-.75)*2.4)*(edge>.75)*sm(.35,.7,fb(12)); c=mix(c,[.17,.065,.022],rust*.85); lip=(np.abs(edge-.75)<.035); c[lip]=[.3,.26,.2]; h=h+lip*.2
out('floor_pipe',c,h,4)
# hotel carpet: gold trellis on oxblood, a medallion in every diamond
u=x/M; v=y/M; a=(u+v)%1; b=(u-v)%1; da=np.minimum(a,1-a); db=np.minimum(b,1-b); tre=sm(.075,.055,np.minimum(da,db)); inner=sm(.12,.105,np.minimum(da,db))-tre
px=(a-.5); py=(b-.5); r=np.hypot(px,py)*2; th=np.arctan2(py,px); pet=.33+.12*np.cos(th*8); med=sm(pet+.02,pet-.02,r); core=sm(.17,.14,r); ringg=sm(.05,.03,np.abs(r-.62))
c=np.ones((S,S,3))*np.array([.155,.018,.02]); c=mix(c,[.06,.008,.018],inner); c=mix(c,[.40,.235,.06],tre); c=mix(c,[.30,.17,.045],ringg); c=mix(c,[.42,.25,.075],med); c=mix(c,[.07,.09,.06],core)
c*=(.45+1.1*fibre[...,None])*(.72+.5*fb(4)[...,None]); damp=sm(.6,.72,fb(3)); c*=1-.5*damp[...,None]; out('floor_hotel',c,(fibre-.5)*.5+tre*.03,4)
# party floor: big candy squares, scuffed, confetti trodden in
P=np.array([[.62,.09,.16],[.72,.47,.05],[.07,.30,.52],[.16,.42,.16]]); i=((x//(S//8))+(y//(S//8))*3)%4; chk=((x//(S//8))+(y//(S//8)))%2; c=P[i]*.8; c=np.where(chk[...,None]==0,np.array([.62,.58,.48]),c)
c*=(.72+.45*fb(6)[...,None]); q=S//8; seam=(np.minimum(x%q,q-x%q)<1.5)|(np.minimum(y%q,q-y%q)<1.5); c[seam]*=.4; h=seam*-.12+fb(40,3)*.03
im=Image.new('RGBA',(S,S)); d=ImageDraw.Draw(im); C=[(236,60,80),(250,200,40),(60,150,230),(90,200,90),(240,240,230),(200,90,210)]
for k in range(520):
    X,Y=R.integers(0,S,2); an=R.random()*3.14; w,l=R.uniform(2,4),R.uniform(5,10); co,si=np.cos(an),np.sin(an); pts=[(X+co*a1*l-si*b1*w,Y+si*a1*l+co*b1*w) for a1,b1 in((-1,-1),(1,-1),(1,1),(-1,1))]; d.polygon(pts,fill=C[k%6]+(255,))
o=np.asarray(im,float)/255; al=o[...,3]; c=c*(1-al[...,None])+(o[...,:3]**2.2)*al[...,None]*.8; h=h+al*.12; st=sm(.62,.72,fb(4)); c*=1-.45*st[...,None]; out('floor_party',c,h,4)
# the corridor you run down: waxed lino, wheel tracks, a guide stripe down the middle of nothing in particular
g=fb(4); sp=sm(.6,.8,noise(256)); c=np.array([.36,.35,.32])*(.7+.45*g[...,None]); c=mix(c,[.2,.2,.19],sp*.35); q=S//4; seam=(np.minimum(x%q,q-x%q)<1.2)|(np.minimum(y%q,q-y%q)<1.2); c[seam]*=.5
for a in range(7): X0,Y0=R.integers(0,S,2); rr=R.uniform(120,420); t=np.exp(-((np.hypot((x-X0+S/2)%S-S/2,(y-Y0+S/2)%S-S/2)-rr)/3.2)**2)*noise(16); c*=1-.55*t[...,None]
out('floor_run',c,fb(24,4)*.04-seam*.08,4)

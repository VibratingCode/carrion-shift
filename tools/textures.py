"""Makes the floor plates and the blood splat atlas. Run from the project folder."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
R=np.random.default_rng(9); S=2048; T=S//4
def noise(n,s):
    a=R.random((n,n)); a=np.pad(a,((0,1),(0,1)),'wrap'); im=Image.fromarray((a*255).astype('u1')); return np.asarray(im.resize((s+s//n,)*2,Image.BICUBIC),float)[:s,:s]/255
fb=lambda s,b:sum(noise(b*2**i,s)*.5**i for i in range(5))/1.94
h=np.zeros((S,S)); c=np.zeros((S,S,3))
grime=fb(S,4); fine=fb(S,64); yy,xx=np.mgrid[0:T,0:T]
for j in range(4):
    for i in range(4):
        k=[0,1,0,2,0,0,3,0,1,0,0,0,2,0,1,0][j*4+i]; t=np.full((T,T),.6); col=np.array([.30,.31,.33])*R.uniform(.82,1.1); C=np.ones((T,T,3))*col
        e=np.minimum(np.minimum(xx,T-1-xx),np.minimum(yy,T-1-yy))
        if k==1:   # grating
            g=((xx%32<9)|(yy%64<9)); t=np.where(g,.62,.3); C=np.where(g[...,None],col*.8,.07)
        elif k==2: # diamond tread
            u=(xx+yy)%64;v=(xx-yy)%64; d=((u<12)&(v<44)&((xx//32+yy//32)%2==0))|((v<12)&(u<44)&((xx//32+yy//32)%2==1)); t=t+.22*d; C=C*(1+.35*d[...,None])
        elif k==3: # hazard edge
            m=(e>18)&(e<72); s=((xx+yy)//44)%2==0; C=np.where((m&s)[...,None],[.62,.36,.03],np.where(m[...,None],[.05,.05,.05],C))
        else:
            seam=(abs(xx-T//2)<3)|(abs(yy-T//2)<3) if (i+j)%2 else np.zeros((T,T),bool); t=np.where(seam,.42,t)
        for px,py in((34,34),(T-34,34),(34,T-34),(T-34,T-34)):
            r=np.hypot(xx-px,yy-py); b=r<11; t=np.where(b,.8,t); C=np.where(b[...,None],col*1.35,C)
        t=np.where(e<5,.2,t); C=np.where((e<5)[...,None],.035,C)
        h[j*T:j*T+T,i*T:i*T+T]=t; c[j*T:j*T+T,i*T:i*T+T]=C
c*=(.5+.85*grime[...,None])*(.82+.36*fine[...,None])
sc=Image.new('L',(S,S)); d=ImageDraw.Draw(sc)
for _ in range(700):
    x,y=R.random(2)*S; a=R.random()*6.3; l=R.uniform(20,200); d.line((x,y,x+np.cos(a)*l,y+np.sin(a)*l),fill=int(R.uniform(30,130)),width=1)
s=np.asarray(sc,float)/255; c+=s[...,None]*.16; h-=s*.08; h+=fine*.07
rust=np.clip((fb(S,8)-.56)*7,0,1)[...,None]; c=c*(1-rust*.55)+np.array([.2,.085,.035])*rust*.45
Image.fromarray((np.clip(c,0,1)**(1/2.2)*255).astype('u1')).save('textures/floor.png')
hb=np.asarray(Image.fromarray((np.clip(h,0,1)*255).astype('u1')).filter(ImageFilter.GaussianBlur(1.1)),float)/255
gx=np.roll(hb,-1,1)-np.roll(hb,1,1); gy=np.roll(hb,-1,0)-np.roll(hb,1,0); n=np.dstack((-gx*4,-gy*4,np.ones_like(h))); n/=np.linalg.norm(n,axis=2,keepdims=True)
Image.fromarray(((n*.5+.5)*255).astype('u1')).save('textures/floor_n.png')
A=np.zeros((1024,1024)); Q=256; y,x=np.mgrid[0:Q,0:Q]/Q*2-1
for i in range(16):
    r=np.hypot(x,y); a=np.arctan2(y,x); w=sum(np.sin(a*k+R.random()*6.3)*R.uniform(.2,1)/k**.55 for k in(2,3,5,7,11,17,23)); base=.42 if i<10 else .24
    m=np.clip((base+.09*w-r)*9,0,1)
    for _ in range(26 if i<10 else 60):
        an=R.random()*6.3; q=base+abs(R.normal())*.3; s=R.uniform(.012,.06)*(1.2-min(q,1)*.6); dx=x-np.cos(an)*q; dy=y-np.sin(an)*q; u=dx*np.cos(an)+dy*np.sin(an); v=-dx*np.sin(an)+dy*np.cos(an)
        m=np.maximum(m,np.clip((1-np.hypot(u/(s*R.uniform(1,3.5)),v/s))*3,0,1))
    m*=np.clip((.97-r)*20,0,1); j=i//4; A[j*Q:j*Q+Q,i%4*Q:i%4*Q+Q]=m
Image.fromarray(np.dstack([np.full((1024,1024,3),255,'u1'),(A*255).astype('u1')])).save('textures/splats.png')

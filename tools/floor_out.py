"""Wet, cracked asphalt for everything under the open sky. python tools/floor_out.py"""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
R=np.random.default_rng(21); S=2048
def noise(n,s):
    a=R.random((n,n)); a=np.pad(a,((0,1),(0,1)),'wrap'); im=Image.fromarray((a*255).astype('u1')); return np.asarray(im.resize((s+s//n,)*2,Image.BICUBIC),float)[:s,:s]/255
fb=lambda b,k=5:sum(noise(b*2**i,S)*.5**i for i in range(k))/1.94
big=fb(3); mid=fb(12); grit=noise(1024,S); stone=noise(512,S)
h=.5+.3*(grit-.5)+.3*np.clip(stone-.62,0,1)*2
c=np.ones((S,S,3))*np.array([.135,.138,.145]); c*=(.6+.9*mid[...,None])*(.75+.5*grit[...,None]); c+=np.clip(stone-.72,0,1)[...,None]*.5
cr=Image.new('L',(S,S)); d=ImageDraw.Draw(cr)
for _ in range(13):
    x,y=R.random(2)*S; a=R.random()*6.3
    for k in range(int(R.uniform(12,46))):
        nx,ny=x+np.cos(a)*R.uniform(12,34),y+np.sin(a)*R.uniform(12,34)
        for ox in(-S,0,S):
            for oy in(-S,0,S): d.line((x+ox,y+oy,nx+ox,ny+oy),fill=200,width=int(R.integers(2,4)))
        x,y=nx,ny; a+=R.normal()*.45
k=np.asarray(cr.filter(ImageFilter.GaussianBlur(1.2)),float)/255; h-=.25*k; c*=(1-.7*k)[...,None]
patch=np.zeros((S,S)); 
for _ in range(5): x,y=R.integers(0,S-500,2); w,q=R.integers(200,480,2); patch[y:y+q,x:x+w]=1
patch=np.asarray(Image.fromarray((patch*255).astype('u1')).filter(ImageFilter.GaussianBlur(2)),float)/255; c*=(1-.35*patch)[...,None]; h+=.03*patch
pud=np.clip((.47-big)*9,0,1); h=h*(1-pud)+.36*pud; c=c*(1-.7*pud[...,None])+np.array([.02,.024,.03])*pud[...,None]
Image.fromarray((np.clip(c*1.5,0,1)**(1/2.2)*255).astype('u1')).save('textures/floor_out.png')
hb=np.asarray(Image.fromarray((np.clip(h,0,1)*255).astype('u1')).filter(ImageFilter.GaussianBlur(.9)),float)/255
gx=np.roll(hb,-1,1)-np.roll(hb,1,1); gy=np.roll(hb,-1,0)-np.roll(hb,1,0); n=np.dstack((-gx*5,-gy*5,np.ones_like(h))); n/=np.linalg.norm(n,axis=2,keepdims=True)
Image.fromarray(((n*.5+.5)*255).astype('u1')).save('textures/floor_out_n.png')

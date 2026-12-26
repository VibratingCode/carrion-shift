"""Polished showroom concrete with a floor arrow, and damp carpet. Run from the project folder."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
R=np.random.default_rng(4); S=1024
def noise(n):
    a=R.random((n,n)); a=np.pad(a,((0,1),(0,1)),'wrap'); im=Image.fromarray((a*255).astype('u1')); return np.asarray(im.resize((S+S//n,)*2,Image.BICUBIC),float)[:S,:S]/255
fb=lambda b,o=5:sum(noise(b*2**i)*.5**i for i in range(o))/1.94
def out(n,c,h,k):
    Image.fromarray((np.clip(c,0,1)**(1/2.2)*255).astype('u1')).save(f'textures/{n}.png')
    gx=np.roll(h,-1,1)-np.roll(h,1,1); gy=np.roll(h,-1,0)-np.roll(h,1,0); m=np.dstack((-gx*k,-gy*k,np.ones_like(h))); m/=np.linalg.norm(m,axis=2,keepdims=True)
    Image.fromarray(((m*.5+.5)*255).astype('u1')).save(f'textures/{n}_n.png')
g=fb(4); f=fb(64,4); c=np.array([.40,.405,.41])*(.62+.6*g[...,None])*(.9+.2*f[...,None]); h=f*.05
y,x=np.mgrid[0:S,0:S]; seam=(np.minimum(x%512,512-x%512)<2)|(np.minimum(y%512,512-y%512)<2); c[seam]*=.35; h=h-seam*.15
im=Image.new('L',(S,S)); d=ImageDraw.Draw(im); d.polygon([(256,140),(330,230),(284,230),(284,372),(228,372),(228,230),(182,230)],fill=255); a=np.asarray(im.filter(ImageFilter.GaussianBlur(1)),float)/255*(fb(24)>.42)*.85
c=c*(1-a[...,None])+np.array([.75,.6,.06])*a[...,None]; out('floor_store',c,h,5)
g=fb(5); t=R.random((S,S)); t=np.asarray(Image.fromarray((t*255).astype('u1')).filter(ImageFilter.GaussianBlur(1.0)),float)/255; damp=np.clip((fb(3)-.5)*6,0,1)[...,None]
c=np.array([.40,.33,.14])*(.55+.55*g[...,None])*(.35+1.3*t[...,None]); c=c*(1-.55*damp); out('floor_back',c,(t-.5)*.55,5)

"""Makes the creature skin sheets: eight tileable 1024 layers stacked in textures/skins.png.
R,G = slope of the surface, B = cavity (128 is neutral), A = roughness (128 is neutral). Run from the project folder."""
import numpy as np
from PIL import Image
R=np.random.default_rng(41); S=1024; fx=np.fft.fftfreq(S)[None]*S; fy=np.fft.fftfreq(S)[:,None]*S; yy,xx=np.mgrid[0:S,0:S]
def band(f,sx=1.,sy=1.,w=.45): # smooth tileable noise around f waves per sheet, stretched by sx, sy
    r=np.hypot(fx*sx,fy*sy)+1e-6; g=np.exp(-(np.log(r/f)/w)**2/2)/r; a=np.fft.ifft2(np.fft.fft2(R.standard_normal((S,S)))*g).real; return a/a.std()
def warp(a,k,f=5): # push a sheet around by slow noise
    u=(xx+band(f)*k).astype(int)%S; v=(yy+band(f)*k).astype(int)%S; return a[v,u]
def cells(n): # F1, F2 of a jittered n by n lattice, tileable, in cell units, and the cell's own random number
    c=R.random((n,n,2)); idr=R.random((n,n)); X=xx*n/S; Y=yy*n/S; i0=X.astype(int); j0=Y.astype(int); a=np.full((S,S),9.); b=a.copy(); w=np.zeros((S,S))
    for dj in(-1,0,1):
        for di in(-1,0,1):
            i=i0+di; j=j0+dj; p=c[j%n,i%n]; d=np.hypot(i+p[...,0]-X,j+p[...,1]-Y); m=d<a; b=np.where(m,a,np.minimum(b,d)); w=np.where(m,idr[j%n,i%n],w); a=np.where(m,d,a)
    return a,b,w
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
ridge=lambda a:np.exp(-np.abs(a)*3.2)
def blur(a,k): r=np.hypot(fx,fy); return np.fft.ifft2(np.fft.fft2(a)*np.exp(-(r*k/S*np.pi)**2*2)).real
def pack(h,rough,bump,cav=1.):
    h=blur(h,.7); gx=(np.roll(h,-1,1)-np.roll(h,1,1))*bump; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*bump; l=np.sqrt(1+gx*gx+gy*gy)
    c=h-blur(h,26); c=c/(c.std()+1e-6); rough=(rough-rough.mean())/(rough.std()+1e-6)
    return np.dstack([gx/l*.5+.5,gy/l*.5+.5,np.clip(.5+c*.13*cav,0,1),np.clip(.5+rough*.14,0,1)])
L=[]
# 0 skin: pores, crossing wrinkles, a few raised veins and moles
a,b,w=cells(74); pore=sm(.34,.05,a)*(.4+w); wr=warp(ridge(band(26,1,.42)),14)+warp(ridge(band(34,.42,1)),14); f1,f2,_=cells(150); mole=cells(9); mo=sm(.16,.05,mole[0])*(mole[2]>.6)
h=band(10)*.22-pore*.5-wr*.55+sm(0,.25,f2-f1)*.22+mo*1.1+warp(ridge(band(5)),20)*.5; L.append(pack(h,band(16)+pore-wr*.4,1.5))
# 1 hide: cracked leather, big folds, warts
a,b,w=cells(26); e=b-a; a2,b2,_=cells(70); e2=b2-a2; crack=1-sm(.0,.16,warp(e,7,9)); wart=sm(.3,.1,a2)*(cells(24)[2]>.72)
h=sm(0,.5,e)*.8-crack*.9+sm(0,.3,e2)*.4+wart*.5+band(70)*.07-warp(ridge(band(9,1,.5)),24)*.7; L.append(pack(h,band(30)*.6+crack*1.5,1.6))
# 2 shell: smooth plates with growth lines, pits and scratches
a,b,w=cells(11); e=warp(b-a,16,6); line=np.sin((yy/S*2*np.pi*46)+band(6)*2.1)*.5+.5; a2,_,w2=cells(90); pit=sm(.3,.1,a2)*(w2>.7); scr=sum(np.exp(-np.abs(warp(band(30,1,.05+.1*i),6))*26) for i in range(2))
h=sm(0,.14,e)*1.0+line**3*.22-pit*.5-scr*.28+band(12)*.12; L.append(pack(h,scr*1.4+pit+band(20)*.5,1.35))
# 3 muscle: bundles of wet fibre with fat between them
fi=warp(ridge(band(30,.8,.07)),16,4); f2=warp(ridge(band(95,.9,.07)),16,4); bu=warp(band(9,1,.08),20,4); fat=sm(.9,1.9,band(20))
h=bu*.5-fi*1.0-f2*.4+fat*.6; L.append(pack(h,-fi+fat*1.5+band(30)*.3,1.5))
# 4 bone: grain along its length, pores, hairline cracks
gr=warp(ridge(band(44,1,.06)),8,5); a,b,w=cells(80); pit=sm(.36,.12,a)*(w>.55); a2,b2,_=cells(7); hair=np.exp(-np.abs(warp(b2-a2,46,9))*46)
h=band(8,1,.3)*.25-gr*.45-pit*.4-hair*1.0; L.append(pack(h,gr+hair*2+band(12)*.8,1.3))
# 5 cloth: a real over-under weave with fluff and creases
n=96; u=xx*n/S*np.pi; v=yy*n/S*np.pi; k=(np.floor(xx*n/S)+np.floor(yy*n/S))%2; we=np.where(k==0,np.abs(np.sin(u))*(.5+.5*np.abs(np.sin(v))),np.abs(np.sin(v))*(.5+.5*np.abs(np.sin(u))))
h=we*.8+band(150)*.12-warp(ridge(band(5,1,.5)),30)*.9+band(9)*.2; L.append(pack(h,-we+band(60)*.5,1.2,.8))
# 6 crust: split slag over grit
a,b,w=cells(15); e=warp(b-a,14,8); a2,b2,_=cells(60); h=sm(0,.2,e)*1.3+w*.5+sm(0,.3,b2-a2)*.35+band(120)*.16+band(22)*.2; L.append(pack(h,band(40)+(1-sm(0,.2,e))*1.6,1.6))
# 7 strands: matted hair and wire
s1=warp(band(60,1,.035,.35),18,4); s2=warp(band(150,1,.035,.35),18,4); cl=warp(band(14,1,.09),26,4); h=s1*.5+s2*.2+cl*.6; L.append(pack(h,-s1+cl*.5,1.5))
Image.fromarray((np.vstack(L)*255+.5).clip(0,255).astype('u1'),'RGBA').save('textures/skins.png')
prev=np.zeros((1024,2048),'f8')
for i,t in enumerate(L):
    n=np.dstack([t[...,0]*2-1,t[...,1]*2-1]); z=np.sqrt(np.clip(1-(n**2).sum(2),0,1)); lit=np.clip(-n[...,0]*.45-n[...,1]*.55+z*.65,0,1)*(t[...,2]*1.6); prev[i//4*512:i//4*512+512,i%4*512:i%4*512+512]=lit[:512,:512]
Image.fromarray((prev*255).clip(0,255).astype('u1')).save('shots/skins.png')

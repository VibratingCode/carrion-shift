"""Voices of the second issue: laser, rocket, plasma, orb, ion, magma. python tools/synth_energy.py"""
import numpy as np, wave
R=44100; rng=np.random.default_rng(17)
def T(s): return np.arange(int(R*s))/R
def noise(n): return rng.uniform(-1,1,n)
def band(x,lo,hi):
    F=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/R); F*=1/(1+(f/hi)**6)*(1-1/(1+(f/max(lo,1))**6)); return np.fft.irfft(F,len(x))
def sweep(t,a,b,k=6): f=b+(a-b)*np.exp(-t*k); return np.sin(2*np.pi*np.cumsum(f)/R)
def saw(t,f): p=np.cumsum(np.broadcast_to(f,t.shape))/R; return 2*(p%1)-1
def E(t,k,a=.002): return np.minimum(1,t/a)*np.exp(-t*k)
def drive(x,g): return np.tanh(x*g)
def room(x,n=5,g=.35,d=.031):
    y=np.concatenate([x,np.zeros(int(R*.25))]); o=y.copy()
    for i in range(1,n): k=int(R*d*i*(1+.13*i)); o[k:]+=y[:-k]*g**i*(1 if i%2 else -1)
    return o
def save(name,x,i=1,vol=.9):
    x=np.asarray(x,float); x-=x.mean(); x=x/max(1e-6,abs(x).max())*vol; n=min(len(x),int(R*.006)); x[-n:]*=np.linspace(1,0,n)
    with wave.open(f'sounds/it_{name}_{i}.wav','wb') as w: w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes((x*32767).astype('<i2').tobytes())
for i in (1,2,3):
    j=rng.uniform(.95,1.05)
    t=T(.24); n=noise(len(t)); save('laser',room(drive(sweep(t,3400*j,240,30)*E(t,20)+.6*sweep(t,1710*j,118,26)*E(t,16)+band(n,2500,9000)*E(t,70)*.8+sweep(t,160,60,25)*E(t,24),2.2),3),i)
    t=T(1.1); n=noise(len(t)); save('rocket_hit',room(drive(band(n,35,1800)*E(t,5)*1.9+sweep(t,140*j,24,9)*E(t,4.5)*1.7+band(n,1200,8000)*E(t,20)*.8,3),6,.45,.047),i)
    t=T(.9); n=noise(len(t)); save('plasma_hit',room(drive(sweep(t,900*j,38,10)*E(t,6)*1.2+band(n,300,3800)*E(t,9)*(.5+.5*np.sin(2*np.pi*(90*np.exp(-t*3)+14)*t))+band(n,4000,11000)*E(np.maximum(0,t-.12),6)*(t>.12)*.35,2.3),4,.4),i)
    t=T(.2); k=np.repeat(noise(len(t)//70+1),70)[:len(t)]; save('orb_zap',drive(k*E(t,16)*1.2+band(noise(len(t)),3000,12000)*E(t,24)+saw(t,120*j)*E(t,18)*.5,2.4),i)
    t=T(.17); n=noise(len(t)); save('magma',drive(band(n,60,1500)*E(t,24)*1.6+sweep(t,210*j,46,32)*E(t,20)*1.5+band(n,3500,9500)*E(np.maximum(0,t-.03),30)*(t>.03)*.4,3),i)
t=T(1.0); n=noise(len(t)); save('rocket',room(drive(band(n,90,2600)*np.minimum(1,t/.015)*np.exp(-t*4)*1.5+sweep(t,190,50,14)*E(t,10)*1.4+band(n,2500,9000)*np.exp(-((t-.22)/.2)**2)*.5,2.4),4))
t=T(.7); n=noise(len(t)); save('plasma',room(drive(sweep(t,420,58,11)*E(t,7)*1.4+np.sin(2*np.pi*170*t+7*np.sin(2*np.pi*61*t)*np.exp(-t*6))*E(t,7)+band(n,500,4500)*E(t,18)*.8,2.2),4))
t=T(.9); k=np.repeat(noise(len(t)//110+1),110)[:len(t)]; save('orb',room(drive((saw(t,60)*.5+k*.7)*E(t,5)+sweep(t,90,640,4)*E(t,5,.05)*.7+band(noise(len(t)),2500,11000)*E(t,14),2.2),4))
t=T(1.4); n=noise(len(t)); save('ion',room(drive(sweep(t,2600,34,13)*E(t,4)*1.4+band(n,45,2200)*E(t,6)*1.4+np.sin(2*np.pi*74*t)*E(t,2.6)*.8+band(n,3000,12000)*E(t,26),2.8),6,.45,.05))
t=T(.85); e=np.minimum(1,t/.75)**2*np.minimum(1,(.85-t)/.05); save('ion_up',(np.sin(2*np.pi*(120*t+520*t*t))+.5*np.sin(2*np.pi*(241*t+1042*t*t))+saw(t,55+90*t)*.3+band(noise(len(t)),1500,7000)*.25)*e,1,.7)

"""Loops: shop muzak and fluorescent hum. python tools/synth_loops.py"""
import numpy as np, wave
R=44100
def save(p,x,v): x=x-x.mean(); x=x/abs(x).max()*v; w=wave.open(p,'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
n=R*4; t=np.arange(n)/R; r=np.random.default_rng(1); F=np.fft.rfft(r.normal(size=n)); f=np.fft.rfftfreq(n,1/R); hiss=np.fft.irfft(F*((f>2500)&(f<7000)),n)
hum=sum(a*np.sin(2*np.pi*h*t+h) for h,a in ((60,.5),(120,1),(240,.6),(360,.35),(480,.3),(840,.16),(1560,.08)))*(1+.12*np.sin(2*np.pi*.5*t))+hiss/abs(hiss).max()*.35*(1+.6*np.sin(2*np.pi*120*t))
save('music/hum.wav',hum,.5)
beat=60/104; L=int(R*beat*32); out=np.zeros(L); hz=lambda m:440*2**((m-69)/12)
def note(at,m,ln,a,k,warm=False):
    s=int(at*beat*R); q=np.arange(int(ln*R))/R; f0=hz(m); x=(np.sin(2*np.pi*f0*q)+.25*np.sin(2*np.pi*4*f0*q)*np.exp(-q*9))*np.exp(-q*k)*(1+.18*np.sin(2*np.pi*5.5*q))
    if warm: x=(np.sin(2*np.pi*f0*q)+.3*np.sin(4*np.pi*f0*q))*np.exp(-q*k)
    x*=np.minimum(1,q/.004)*np.minimum(1,(ln-q)/.02); i=(s+np.arange(len(q)))%L; np.add.at(out,i,x*a)
ch=[(48,(64,67,71,74)),(45,(64,67,72,76)),(50,(65,69,72,76)),(43,(65,69,71,76))]*2
tune=[76,None,79,76,74,None,72,None,  72,74,76,None,79,None,81,79, 77,None,76,74,72,None,74,None, 71,72,74,None,71,None,67,None]
for b,(root,c) in enumerate(ch):
    for q,o in ((0,0),(1.5,7),(2,0),(3.5,7)): note(b*4+q,root-12+o,.5,.55,5,True)
    for q in (.5,1.5,2.75,3.5):
        for m in c: note(b*4+q,m,.35,.09,9)
for i in range(64):
    m=tune[i%32]
    if m: note(i*.5,m+(0 if i<32 else (2 if i%7==0 else 0)),1.1,.3,3)
for i in range(128):
    s=int(i*.25*beat*R); q=np.arange(int(.05*R)); x=r.normal(size=len(q))*np.exp(-q/R*(90 if i%4 else 50)); np.add.at(out,(s+q)%L,np.diff(x,prepend=0)*.05)
save('music/muzak.wav',out,.6)

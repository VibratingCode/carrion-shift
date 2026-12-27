"""Voices and places of the deeper Backrooms. python tools/synth_rooms.py -> sounds/it_*.wav, music/*.wav"""
import numpy as np, wave
R=44100; rng=np.random.default_rng(15); pi2=2*np.pi
def T(s): return np.arange(int(R*s))/R
def noise(n): return rng.uniform(-1,1,n)
def band(x,lo,hi): F=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/R); F*=1/(1+(f/hi)**6)*(1-1/(1+(f/max(lo,1))**6)); return np.fft.irfft(F,len(x))
def E(t,k,a=.002): return np.where(t<0,0,np.minimum(1,np.maximum(t,0)/a)*np.exp(-np.maximum(t,0)*k))
def ph(f): return pi2*np.cumsum(f)/R
def saw(f): p=np.cumsum(f)/R; return 2*(p%1)-1
def drive(x,g): return np.tanh(x*g)
def room(x,n=6,g=.4,d=.037):
    y=np.concatenate([x,np.zeros(int(R*.35))]); o=y.copy()
    for i in range(1,n): k=int(R*d*i*(1+.13*i)); o[k:]+=y[:-k]*g**i*(1 if i%2 else -1)
    return o
def wav(p,x,v): x=np.asarray(x,float); x=x-x.mean(); x=x/abs(x).max()*v; w=wave.open(p,'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
def one(n,x,i=1,v=.9): x=np.asarray(x,float).copy(); k=int(R*.01); x[-k:]*=np.linspace(1,0,k); wav(f'sounds/it_{n}_{i}.wav',x,v)
def vox(t,f,forms,rough=.15,breath=.12): # a throat: buzz through formants
    x=saw(f*(1+rough*band(noise(len(t)),4,60)*3))+breath*noise(len(t))*3; return sum(a*band(x,c*.82,c*1.2) for c,a in forms)
for i in (1,2,3):
    j=rng.uniform(.92,1.08)
    t=T(1.3); s=np.sin(np.pi*t/1.3)**.6; one('tangle',room(drive(sum(vox(t,j*b*(1+.12*np.sin(pi2*r*t+b)),((500,1),(900,.7),(2300,.3)))*s*np.roll(np.sin(np.pi*t/1.3)**2,int(R*q)) for b,r,q in ((92,3,0),(131,4.4,.1),(174,2.6,.2),(233,5.2,-.1)))*1.6+band(noise(len(t)),60,500)*s*.4,2)),i)
    t=T(.8); flut=(np.sin(pi2*(26+9*t)*t)>0)*.8+.2; one('moth',drive(band(noise(len(t)),900,7000)*flut*np.sin(np.pi*t/.8)+.3*np.sin(ph(4200*j+900*np.sin(pi2*31*t)))*np.sin(np.pi*t/.8)**3,1.6),i,.7)
    t=T(1.1); w=np.sin(np.pi*t/1.1)**.8; g=.5+.5*np.sin(pi2*(11+5*np.sin(pi2*2*t))*t); one('bather',room(drive(vox(t,j*(120-40*t),((420,1),(800,.6)),.3,.4)*g*w*1.6+sum(np.sin(ph(400*j+900*np.maximum(0,t-q)*8))*E(t-q,22) for q in rng.uniform(0,.9,9))*.5,1.8),7,.5),i)
    t=T(1.2); one('porter',room(drive(vox(t,j*(74+6*np.sin(pi2*1.5*t)),((330,1),(640,.8),(2600,.15)),.05,.25)*np.sin(np.pi*t/1.2)**.7*(.75+.25*np.sin(pi2*6*t))*2+np.sin(pi2*1960*t)*E(t,5)*.12,1.6)),i)
    t=T(.95); syl=np.maximum(0,np.sin(pi2*4.2*t))**.6; one('guest',room(drive(vox(t,j*(300-90*t+25*np.sign(np.sin(pi2*8.4*t))),((850,1),(1500,.8),(2900,.4)),.12,.25)*syl*E(t,1.3)*2.2,2.6),4),i)
    t=T(.5); one('splash',band(noise(len(t)),300,6000)*E(t,9,.01)+.5*band(noise(len(t)),90,600)*E(t,14,.01)+sum(np.sin(ph(500+1500*np.maximum(0,t-q)*5))*E(t-q,34) for q in rng.uniform(.05,.35,6))*.3,i)
    t=T(.7); one('knock',room(sum((np.sin(pi2*170*j*(t-q))*E(t-q,28)+np.sin(pi2*410*j*(t-q))*E(t-q,45)*.6+band(noise(len(t)),300,2500)*E(t-q,90)*.8) for q in (0,.2,.4)),5,.35),i)
    t=T(.3); one('valve',drive(band(noise(len(t)),500,2600)*(.4+.6*(np.sin(pi2*17*t)>0))*np.sin(np.pi*t/.3)+np.sin(ph(740*j+140*np.sin(pi2*9*t)))*np.sin(np.pi*t/.3)*.5,2),i,.7)
t=T(7); q=(t%.5)<.25; one('car',np.sign(np.sin(pi2*np.where(q,430,540)*t))*.5*E(t%.25,2)+np.sin(pi2*np.where(q,861,1083)*t)*.4,1,.6)
t=T(2.6); one('gurgle',drive(band(noise(len(t)),80,900)*(.5+.5*np.sin(pi2*(5+4*t)*t))*np.minimum(1,(2.6-t)*2)*np.minimum(1,t*4)+sum(np.sin(ph(140+260*np.maximum(0,t-q)*6))*E(t-q,16) for q in np.sort(rng.uniform(0,2.3,34)))*.6,1.8))
t=T(.9); one('needle',drive(np.sin(ph(900*np.exp(-t*7)+60))*E(t,5)*.8+band(noise(len(t)),600,8000)*np.where(t<.22,np.sin(pi2*13*t)**2,E(t-.22,16)),2.2))
t=T(.7); one('party_on',band(noise(len(t)),1200,8000)*E(t,16)*.3+sum(np.sin(pi2*f*(t-d))*E(t-d,7) for d,f in((0,523),(.09,659),(.18,784),(.27,1046)))*.6)
t=T(1.1); one('blow',band(noise(len(t)),300,2600)*np.sin(np.pi*np.minimum(1,t/.45))*(t<.45)*1.1+np.sign(np.sin(pi2*(390+30*np.sin(pi2*38*t))*t))*((t>.5)&(t<1.0))*.35)
t=T(.25); one('pop',band(noise(len(t)),400,14000)*E(t,55)+np.sin(ph(900*np.exp(-t*40)+90))*E(t,30))
t=T(1.0); one('rip',band(noise(len(t)),900,9000)*(.25+.75*rng.random(400)[(t*400).astype(int)%400]**2)*np.minimum(1,t*6)*np.minimum(1,(1-t)*3)*1.4+band(noise(len(t)),90,500)*E(t,5)*.5)
t=T(1.6); one('creak',room(drive(saw(38+70*t+22*np.sin(pi2*2.1*t))*band(noise(len(t)),5,60)*4*np.sin(np.pi*t/1.6),2)+np.sin(ph(320+190*t+60*np.sin(pi2*3*t)))*np.sin(np.pi*t/1.6)*.25,7,.5))
t=T(2.4); s=np.sin(np.pi*np.minimum(1,t/2.3))**.5; one('boss_crush',room(drive(sum(vox(t,b*(1+.1*np.sin(pi2*r*t+b)),((480,1),(950,.8),(2500,.35)),.25,.3) for b,r in((83,3.1),(110,4.3),(147,2.2),(196,5.0),(262,3.7),(330,4.1)))*s+band(noise(len(t)),30,180)*s*1.2,2.4),7,.45))
t=T(2.8); s=np.sin(np.pi*np.minimum(1,t/2.7))**.6; one('boss_landlord',room(drive(vox(t,46+7*np.sin(pi2*.8*t),((260,1.2),(520,1),(1900,.25)),.1,.5)*s*2+sum(np.sin(pi2*150*(t-q))*E(t-q,20)*1.4+band(noise(len(t)),200,1800)*E(t-q,60) for q in(.0,.35,.7))+sum(np.sin(pi2*f*(t-1.5))*E(t-1.5,7) for f in(2310,3170,4890))*.25,2),8,.5))
# ---- loops: everything wraps
def ring(n): return lambda lo,hi:(lambda F,f:np.fft.irfft(F/(1+(f/hi)**6)*(1-1/(1+(f/lo)**6)),n))(np.fft.rfft(rng.normal(size=n)),np.fft.rfftfreq(n,1/R))
n=R*8; t=np.arange(n)/R; B=ring(n); nz=lambda x:x/abs(x).max()
def drops(n,k,f0,f1,dk,a):
    o=np.zeros(n)
    for _ in range(k): s=rng.integers(0,n); q=np.arange(int(.5*R)); f=rng.uniform(f0,f1); x=np.sin(ph(f*(1+q/R*3)))*np.exp(-q/R*dk)*rng.uniform(.3,1); np.add.at(o,(s+q)%n,x); np.add.at(o,(s+q+int(.19*R))%n,x*.35); np.add.at(o,(s+q+int(.41*R))%n,x*.15)
    return o*a
wav('music/park.wav',nz(B(25,130))*.8+sum(a*np.sin(pi2*f*t) for f,a in((50,.25),(100,.3),(200,.12),(400,.05)))+drops(n,7,900,1500,14,.35),.5)
wav('music/pipes.wav',nz(B(40,240))*(.75+.25*np.sin(pi2*.25*t))+nz(B(2200,7000))*.22*(.5+.5*np.sin(pi2*.375*t))**3+sum(a*np.sin(pi2*f*t)*(.6+.4*np.sin(pi2*.5*t)) for f,a in((58,.4),(116,.25),(174,.12)))+drops(n,9,210,360,9,.5),.5)
wav('music/pools.wav',nz(B(120,700))*.4*(.7+.3*np.sin(pi2*.25*t))+nz(B(500,2200))*.16*(.5+.5*np.sin(pi2*.375*t+1))+drops(n,26,700,1900,12,.4)+sum(a*np.sin(pi2*f*t) for f,a in((60,.1),(120,.12))),.45)
bt=(t%1.0); wav('music/siren.wav',np.sin(ph(420+240*np.abs(((t*.5)%1)*2-1)))*.35+drive(np.sin(ph(np.where(bt<.5,96,64)*np.ones(n)))*3,1)*.12+nz(B(30,160))*.7+sum(np.sin(pi2*55*((t-q)%1))*np.exp(-((t-q)%1)*13) for q in(0,.22))*1.1,.6)
hz=lambda m:440*2**((m-69)/12)
def tune(p,beat,bars,per,mel,ch,kind,v):
    L=int(R*beat*bars*per); o=np.zeros(L)
    def note(at,m,ln,a,k,w):
        s=int(at*beat*R); q=np.arange(int(ln*R))/R; f=hz(m)*(1+.004*np.sin(pi2*4.7*q) if kind=='waltz' else 1); P=ph(f*np.ones(len(q)))
        x={'pipe':np.sin(P)+.35*np.sin(3*P)+.12*np.sin(5*P)+.1*band(noise(len(q)),800,3000),'bass':np.sin(P)+.4*np.sin(2*P),'bell':np.sin(P)+.3*np.sin(4*P)*np.exp(-q*9),'pluck':np.sign(np.sin(P))*.35+np.sin(P)*.6}[w]*np.exp(-q*k)*np.minimum(1,q/.005)*np.minimum(1,(ln-q)/.02); np.add.at(o,(s+np.arange(len(q)))%L,x*a)
    for b in range(bars):
        r,c=ch[b%len(ch)]; note(b*per,r,beat*.9,.6,3,'bass')
        for q in range(1,per):
            if kind=='party' and q%2==0: note(b*per+q,r+7,beat*.8,.5,4,'bass'); continue
            for m in c: note(b*per+q,m,beat*.45,.13,7,'pluck' if kind=='party' else 'bell')
    for a,m,l in mel: note(a,m,l*beat,.32,1.2,'pipe' if kind=='party' else 'bell')
    if kind=='party':
        for i in range(bars*per*2): s=int(i*.5*beat*R); q=np.arange(int(.06*R)); np.add.at(o,(s+q)%L,np.diff(rng.normal(size=len(q))*np.exp(-q/R*(110 if i%2==0 else 50)),prepend=0)*(.07 if i%2==0 else .16))
    else: o=np.convolve(o,np.ones(9)/9,'same')+nz(ring(L)(1500,6000))*.03; q=np.arange(L); o+=((q%int(R*1.8))<60)*rng.normal(size=L)*.1
    wav(p,o,v)
C=(48,(64,67,72)); F=(41,(65,69,72)); G=(43,(62,67,71)); A=(45,(64,69,72)); D=(50,(62,65,69)); Em=(40,(64,67,71))
mel=[];at=0
for m,l in[(76,.5),(79,.5),(84,1),(79,1),(76,1),(77,.5),(81,.5),(84,1),(81,1),(77,1),(74,.5),(79,.5),(83,1),(86,1),(83,1),(84,1),(79,.5),(76,.5),(72,2),(76,.5),(76,.5),(79,1),(76,1),(72,1),(69,.5),(72,.5),(77,1),(76,1),(74,1),(79,.5),(78,.5),(79,1),(83,1),(79,1),(84,1),(83,.5),(84,.5),(72,2)]: mel.append((at,m,l*.9)); at+=l
tune('music/party.wav',60/152,8,4,[q for q in mel if q[0]<32],[C,F,G,C,C,F,G,C],'party',.6)
Am=(45,(60,64,69)); Dm=(50,(62,65,69)); E7=(40,(62,68,71)); mel=[]; at=0
for m,l in[(76,2),(75,1),(76,2),(81,1),(84,3),(81,3),(77,2),(76,1),(77,2),(81,1),(80,3),(76,3),(72,2),(71,1),(72,2),(76,1),(74,3),(69,3),(71,2),(74,1),(77,1),(76,1),(71,1),(69,3),(69,3)]: mel.append((at,m-5,l*1.1)); at+=l
tune('music/waltz.wav',60/96,16,3,[q for q in mel if q[0]<48],[(r-5,tuple(x-5 for x in c)) for r,c in[Am,Am,Am,Am,Dm,Dm,E7,E7,Am,Am,Dm,Dm,E7,E7,Am,Am]],'waltz',.55)

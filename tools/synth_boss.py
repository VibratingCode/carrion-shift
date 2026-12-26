"""Voices of the bosses and the noises of the way out. python tools/synth_boss.py"""
import re
src=open('tools/synth.py',encoding='utf8').read(); exec(src[:src.index('for i in (1,2,3):')]); import numpy as np
rng=np.random.default_rng(77)
def noise(n): return rng.uniform(-1,1,n)
def vox(s,f0,f1,form,grow=.5,rough=30,sub=.5):
    t=T(s); e=np.minimum(1,t/(s*.12))*np.clip((s-t)/(s*.45),0,1)**.8; f=np.linspace(f0,f1,len(t))*(1+.05*np.sin(2*np.pi*5.3*t)+.03*band(noise(len(t)),1,14)*4); p=np.cumsum(f)/R; x=2*(p%1)-1+.7*(2*((p*1.007)%1)-1)+sub*np.sign(np.sin(np.pi*p)); x*=1+grow*np.sin(2*np.pi*rough*t+3*np.sin(2*np.pi*3*t)); x+=band(noise(len(t)),200,5000)*.9
    y=sum(band(x,a*.8,a*1.25)*g for a,g in form); return drive(y/abs(y).max()*2.4,2)*e
def one(n,x,**k): save(n,x,1,**k)
one('boss_maw',room(vox(3.2,46,31,((110,1),(260,.8),(620,.5),(1500,.2)),.7,17),6,.45,.06))
x=vox(2.0,92,70,((300,1),(700,.9),(1700,.4)),.5,34); t=T(2.0); one('boss_forkman',room(x+.5*drive(saw(t,146)+saw(t,185),2)*(t>.25)*(t<1.5)*.5,4))
t=T(2.8); one('boss_drain',room(vox(2.8,60,38,((180,1),(400,.8),(900,.3)),.9,9)*(.6+.4*np.sin(2*np.pi*(7+5*t)*t))+band(noise(len(t)),150,1200)*np.sin(np.pi*t/2.8)*(.5+.5*np.sin(2*np.pi*13*t)),5,.5))
t=T(2.4); one('boss_stoker',room(vox(2.4,64,88,((160,1),(480,.8),(1200,.4)),.6,23)+band(noise(len(t)),60,900)*np.sin(np.pi*t/2.4)*1.1,5))
t=T(2.2); a=vox(2.2,310,190,((800,1),(1300,.9),(2700,.7)),.35,41,.2); b=vox(2.2,150,235,((600,1),(1100,.8),(2400,.4)),.3,7,.1); one('boss_voice',room(a+.7*np.roll(b,900),6,.5,.05))
one('boss_firstborn',room(vox(2.6,78,42,((210,1),(560,.9),(1350,.5),(2600,.2)),.8,27),6,.45,.05)); one('boss_matriarch',room(vox(3.4,54,29,((130,1),(340,.9),(800,.5),(1900,.25)),.6,21),7,.5,.07))
t=T(2.3); one('inhale',band(noise(len(t)),200,2600)*(t/2.3)**1.6*(.7+.3*np.sin(2*np.pi*19*t))+.4*np.sin(2*np.pi*(40+30*t)*t)*(t/2.3))
t=T(1.0); one('horn',drive(sum(saw(t,f) for f in (311,392,466))*.4,2)*np.minimum(1,t/.02)*np.minimum(1,(1-t)/.08),vol=.8)
t=T(.9); one('skid',(band(noise(len(t)),900,3200)*.5+np.sin(2*np.pi*np.cumsum(1150-350*t+60*band(noise(len(t)),5,60)*4)/R))*np.sin(np.pi*t/.9)**.6,vol=.7)
t=T(1.4); one('vent',band(noise(len(t)),1200,9000)*E(t,2.4,.02)+band(noise(len(t)),100,500)*E(t,5)*.6)
t=T(1.2); sq=(np.sin(2*np.pi*3.1*t)>-.2); one('static',band(noise(len(t)),900,4200)*(.35+.65*sq)*np.minimum(1,(1.2-t)/.1)+.3*np.sin(2*np.pi*1800*t)*(t<.07),vol=.6)
t=T(4.6); one('thunder',drive(band(noise(len(t)),18,160)*(np.exp(-t*.9)*(.6+.4*np.sin(2*np.pi*1.7*t)**2))*3+band(noise(len(t)),200,2600)*E(t,9)*1.2,1.8))
for i in (1,2,3):
    j=rng.uniform(.95,1.05); t=T(.34); n=noise(len(t)); save('fifty',room(drive(band(n,90,5200)*E(t,17)*1.7+sweep(t,190*j,38,20)*E(t,11)*1.5+band(n,3000,10000)*E(t,60),3.2),4,.4),i)
    t=T(.12); n=noise(len(t)); save('mini',drive(band(n,300,6500)*E(t,38)*1.4+sweep(t,330*j,85,45)*E(t,30),2.8),i)

# The pistol's magazine going out and in, and the slide going home. Same voice as synth.py.
import io, os
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'synth.py'), encoding='utf8').read()
exec(src[:src.index("def one(")] + "def one(name,x,**k): save(name,x,1,**k)\n")
def clack(t,d,fs): return sum((t>d)*np.sin(2*np.pi*f*(t-d))*E(np.maximum(0,t-d),k) for f,k in fs)+(t>d)*band(noise(len(t)),700,7500)*E(np.maximum(0,t-d),55)*1.2
t=T(.26); one('mag_out',drive(clack(t,0,((1150,70),(2600,90)))*.8+band(noise(len(t)),1200,6000)*np.minimum(1,np.maximum(0,t-.03)/.03)*np.exp(-np.maximum(0,t-.05)*26)*.4,1.6))
t=T(.24); one('mag_in',drive(band(noise(len(t)),1000,5000)*np.minimum(1,t/.05)*(t<.06)*.35+clack(t,.062,((420,42),(980,55),(2300,80))),2.0))
t=T(.24); one('mag_home',drive(clack(t,0,((760,46),(1700,58),(3300,75)))+clack(t,.018,((540,50),))*.6,2.0))

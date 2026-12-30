"""Flesh first, then skin with holes torn in it."""
from wear import *
P=M.p
MATS=['skin','muscle','bone','tendon','gristle','tooth','gum','claw','tongue','throat','lid','ear','eye','vein','gut','organ','lung','growth','sinew','edge','leather','rubber','metal','badge','lace']
# where the skin has gone: centre, reach, how ragged
TEARS=[((.035,1.27,.13),(.105,.165,.10)),((.062,1.12,.10),(.072,.085,.08)),((.215,1.565,-.01),(.075,.05,.05)),((.16,1.56,-.085),(.055,.05,.045)),((.26,1.52,-.06),(.045,.04,.05)),((.33,1.36,.06),(.085,.19,.10)),((.36,1.24,.09),(.05,.13,.06)),((.455,1.0,.13),(.045,.16,.055)),
 ((0,1.36,-.16),(.040,.21,.06)),((0,1.14,-.10),(.050,.10,.06)),((-.115,1.36,-.16),(.055,.05,.05)),((0,1.650,.292),(.043,.033,.050)),((0,1.712,.290),(.0135,.018,.020)),((-.060,1.665,.225),(.034,.046,.050)),((-.050,1.615,.23),(.03,.045,.06)),((.050,1.605,.275),(.026,.040,.045)),((0,1.585,.25),(.05,.045,.07)),
 ((.069,1.655,.180),(.030,.036,.028)),((-.045,1.835,.165),(.034,.030,.045)),((.03,1.52,.10),(.030,.05,.04)),((-.32,1.36,.085),(.030,.075,.035)),((-.45,.93,.16),(.026,.085,.035)),((.47,.70,.25),(.035,.06,.04)),((-.105,1.262,.115),(.028,.034,.045)),((-.17,.36,.06),(.030,.12,.05)),((-.16,.76,.08),(.05,.09,.05)),((.15,.70,.07),(.06,.10,.06)),((-.475,.66,.27),(.022,.03,.03))]
TC=np.array([t[0] for t in TEARS]);TR=np.array([t[1] for t in TEARS])
def tear(p):
    """Below zero there is no skin."""
    q=p+(np.stack([fbm(p,38,3,o) for o in(3,41,77)],1)-.5)*.034; d=np.full(len(p),1.)
    for c,r in zip(TC,TR):
        v=(q-c)/r; near_=(np.abs(v)<2.5).all(1)
        if near_.any(): w=v[near_]; k=np.linalg.norm(w,axis=1); d[near_]=np.minimum(d[near_],(k-1)*r.min())
    return d+(fbm(p,130,2,9)-.5)*.006
def layers(p,L,full=False):
    n=len(p); m=np.full(n,1e3); s=np.full(n,1e3); raw=np.full(n,1e3); who=np.full(n,-1)
    for o in L:
        d=dist(o,p)
        if o.sub: m=smax(m,-d,o.k); s=smax(s,-(d+.002),max(o.ks,.003)); raw=np.maximum(raw,-d); continue
        if full: c=d<raw; who=np.where(c,o.i,who); raw=np.where(c,d,raw)
        m=smin(m,d,o.k)
        if o.off>-.01: s=smin(s,d-o.off,o.ks)
    if full: return m,s,who
    return m,s
def skin(p,s):
    t=np.full(len(p),1.); c=np.abs(s)<.02; t[c]=tear(p[c]); lip=np.exp(-(np.maximum(t,0)/.007)**2)*.0016 # it curls up at the edge
    return smax(s-lip,-t,.0022),t
def fat(p,L): return field(p,L)-.0014 # closes the pinholes, for the bodies the game draws
def field(p,L):
    m,s=layers(p,L); k,_=skin(p,s); return np.minimum(np.minimum(m,k),cloth(p))

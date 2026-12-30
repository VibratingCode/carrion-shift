"""python tools/blender/husk/paint.py   Presses fibres, wrinkles and pores into the sculpt and colours it. build/husk/<PART>.npz -> <PART>_skin.npz"""
import sys,os,time; os.environ['OMP_NUM_THREADS']='1'; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from field import *
from multiprocessing import Pool
C=lambda *a:np.array(a,float)
def mix(a,b,t): t=np.clip(t,0,1)[:,None]; return a*(1-t)+b*t
def st(x,a,b): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
SEED=np.array([o.seed for o in P]);WIDE=np.array([o.a.max() if o.t==0 else o.r.max() for o in P]);LEN=np.array([o.len for o in P]);PM=np.array([MATS.index(o.m) if o.m in MATS else 1 for o in P])
def gate(v,f,o,w): return st(1-np.abs(2*noise(v,f,o)-1),1-w,1) # thin winding lines
def work(a):
    v,n,q=a; N=len(v); w=q[:,0].astype(int); s,th,t=q[:,1],q[:,2],q[:,3]; h=np.zeros(N); c=np.zeros((N,3)); r=np.full(N,.6); stf=np.zeros((N,4)); mt=np.where(w>=0,PM[np.maximum(w,0)],np.where(w==-1,0,99))
    big=fbm(v,7,3,2); mid=fbm(v,26,3,4); fine=fbm(v,160,2,6); speck=noise(v,520,7); lowwarp=v+(np.stack([noise(v,22,1),noise(v,22,11),noise(v,22,21)],1)-.5)*.045
    drip=np.zeros(N)
    # ---- skin
    k=np.flatnonzero(mt==0)
    if len(k):
        p,e,nn=v[k],t[k],n[k]; hd=st(p[:,1],1.62,1.68)*(p[:,2]>0); cr=ridge(p@ROT.T,(150,150,150),2,4); fold=ridge(lowwarp[k],(38,95,38),2,14); net=ridge(p,420,2,5)
        joint=sum(np.exp(-(np.linalg.norm(p-C(*j),axis=1)/.055)**2) for j in[(.42,1.12,.05),(-.42,1.12,.05),(-.17,.1,.0),(.46,.78,.2),(-.46,.78,.2),(0,1.55,.05)])
        brow=np.exp(-((p[:,1]-1.788)/.018)**2)*np.exp(-(p[:,0]/.05)**2)*(p[:,2]>.18); hk=(np.sin((p[:,1]+.006*np.cos(p[:,0]*60)+.004*mid[k])*2*PI/.0082)*.5+.5)**2
        h[k]=(cr-.6)*.0008+(fold-.6)*(.0016+.0022*np.clip(joint,0,1))*(1-hd*.6)+(net-.6)*.00035-brow*hk*.0011+(mid[k]-.5)*.0016
        live=st(big[k],.42,.62); col=mix(C(.400,.325,.240)[None],C(.315,.275,.200)[None],live); col=mix(col,C(.40,.215,.170)[None],st(fbm(p,13,3,40),.50,.68)*.75); col=mix(col,C(.285,.275,.185)[None],st(fbm(p,9,3,50),.55,.70)*.55*(p[:,1]<1.6))
        low=st(p[:,1],.95,.60)*(np.abs(p[:,0])>.33)+st(p[:,1],.40,.10); col=mix(col,C(.235,.115,.135)[None],low*.65*st(mid[k],.25,.65)) # blood settles in what hangs down
        ve=gate(lowwarp[k],19,61,.10)*st(fbm(p,8,2,70),.40,.58); ve2=gate(lowwarp[k],43,64,.13)*st(fbm(p,11,2,71),.45,.6); col=mix(col,C(.150,.135,.185)[None],ve*.55+ve2*.38); h[k]+=ve*.0005
        col=mix(col,C(.25,.13,.075)[None],st(noise(p,95,80),.80,.88)*.6); col*=(.80+.42*fine[k])[:,None]*(.94+.12*speck[k])[:,None]*(1-.13*st(.66-cr,0,.25))[:,None]*(1-.20*st(.60-fold,0,.35))[:,None]
        eye=sum(np.exp(-(np.linalg.norm((p-C(*q[:3]))/C(1.25,1,1.6),axis=1)/.0235)**4) for q in EYES); col=mix(col,C(.135,.050,.050)[None],eye*.85)
        sore=np.exp(-np.maximum(e,0)/.011); col=mix(col,C(.300,.060,.040)[None],sore*.85); crust=np.exp(-np.maximum(e,0)/.0045)*st(fine[k],.35,.6); col=mix(col,C(.085,.012,.010)[None],crust*.9)
        fat=st(e,.0016,-.0002)*(1-.75*(p[:,1]>1.62)); col=mix(col,C(.36,.200,.085)[None]*(.75+.5*noise(p,330,3)[:,None]),fat*.8); h[k]+=(noise(p,330,3)-.5)*.0010*fat
        run=np.zeros(len(k)); reach=0
        for up in(.018,.04,.07,.105,.145): run=np.maximum(run,(tear(p+C(0,up,-.10*up))<.001)*(1-up/.19))
        run*=st(noise(p,(150,5,150),33),.52,.66); wet=np.clip(run*1.3,0,1); col=mix(col,C(.150,.010,.008)[None],wet*.92); h[k]+=wet*.0005
        dirt=st(big[k],.5,.7)*st(p[:,1],.5,.05); col=mix(col,C(.07,.055,.040)[None],dirt*.6); c[k]=col; r[k]=np.clip(.60-.10*hd+.16*(fine[k]-.5)-.34*wet-.22*crust-.10*sore+.12*st(.66-cr,0,.25),.2,.9)
    # ---- meat
    k=np.flatnonzero(np.isin(mt,[MATS.index(q) for q in('muscle','tendon','gristle','tongue','sinew','throat','gum')]))
    if len(k):
        m=mt[k]; o=w[k]; p=v[k]; u=np.sin(th[k])*WIDE[o]; back=np.cos(th[k])>0; l=s[k]*LEN[o]; f=np.stack([u,l,back*3.+SEED[o]],1); wob=(noise(p,55,3)-.5)*.004; f[:,0]+=wob
        F1=noise(f,(620,26,1),1); F2=noise(f,(250,14,1),9); F3=noise(f,(95,8,1),19); mus=m==MATS.index('muscle'); h[k]=np.where(mus,(F1-.5)*.0010+(F2-.5)*.0016+(F3-.5)*.0014,(F1-.5)*.0005+(mid[k]-.5)*.001)
        end=np.maximum(st(s[k],.16,.0),st(s[k],.80,1.)); col=mix(C(.120,.011,.010)[None],C(.265,.036,.027)[None],F2*.75+F1*.45-.1); col=mix(col,C(.060,.007,.010)[None],st(mid[k],.50,.72)*.75)
        fas=np.clip(end*1.05-.25+.6*(F2-.5),0,1); fas=np.maximum(fas,st(F3,.70,.86)*.55*st(big[k],.40,.6)); col=mix(col,C(.420,.235,.175)[None],fas*.75); fb=st(fbm(p,60,3,44),.60,.70)*st(big[k],.50,.62)*.7; col=mix(col,C(.52,.330,.130)[None],fb*.7); h[k]+=fb*mus*.0009
        for nm,a_,b_ in(('tendon',C(.52,.40,.30),C(.34,.12,.09)),('gristle',C(.50,.42,.34),C(.33,.13,.11)),('sinew',C(.42,.16,.11),C(.22,.03,.02)),('throat',C(.060,.006,.006),C(.13,.015,.012)),('gum',C(.20,.045,.040),C(.32,.11,.09))): z=m==MATS.index(nm); col[z]=mix(a_[None],b_[None],F2*.9)[z]
        z=m==MATS.index('tongue'); pap=noise(p,900,3); col[z]=mix(C(.190,.040,.038)[None],C(.105,.032,.052)[None],mid[k]*1.2)[z]*(.8+.4*pap[z])[:,None]; h[k[z]]=((pap-.5)*.0010+(fine[k]-.5)*.0016-.0022*np.exp(-(u/.0016)**2))[z]
        c[k]=col*(.72+.56*F1)[:,None]; r[k]=np.where(mus,.30+.22*fas+.18*(fine[k]-.5),.34); stf[k,1]=mus*(1-fas*.6)
        ex=np.exp(-np.maximum(t[k],0)/.006); c[k]=mix(c[k],C(.10,.008,.008)[None],ex*.0)
    k=np.flatnonzero(np.isin(mt,[MATS.index(q) for q in('bone','tooth','claw')]))
    if len(k):
        m=mt[k];p=v[k]; pit=noise(p,560,3); crk=gate(p,46,91,.035)*st(big[k],.45,.6); base=mix(C(.560,.450,.300)[None],C(.400,.265,.140)[None],mid[k]*1.25-.15); base=mix(base,C(.230,.045,.028)[None],st(fbm(p,34,3,90),.47,.66)*.75); base*=(1-.55*st(pit,.62,.8))[:,None]; base=mix(base,C(.06,.025,.015)[None],crk*.85)
        h[k]=(mid[k]-.5)*.0012-st(pit,.62,.8)*.0005-crk*.0006+(fine[k]-.5)*.0006; r[k]=.46+.2*(fine[k]-.5)
        z=m==MATS.index('tooth')
        if z.any(): S=s[k]; g=np.sin(th[k]*3); base[z]=(mix(C(.155,.050,.025)[None],C(.560,.440,.235)[None],st(S,.30,.72)+.15*(mid[k]-.5))*(1-.35*st(noise(p,(700,90,700),5),.55,.8))[:,None])[z]; h[k[z]]=((noise(p,(1000,120,1000),5)-.5)*.0003)[z]; r[k[z]]=.24
        z=m==MATS.index('claw')
        if z.any(): S=s[k]; f=np.stack([np.sin(th[k])*3,S*3,SEED[w[k]]],1); line=noise(f,(7,1.2,1),2); base[z]=(mix(C(.330,.215,.115)[None],C(.030,.022,.018)[None],st(S,.25,.95)+.25*(line-.5))*(.7+.6*line)[:,None])[z]; h[k[z]]=((line-.5)*.0011)[z]; r[k[z]]=.36
        c[k]=base; stf[k,0]=1
    k=np.flatnonzero(np.isin(mt,[MATS.index(q) for q in('gut','organ','lung','growth','vein','lid','ear')]))
    if len(k):
        m=mt[k];p=v[k]; ve=gate(lowwarp[k],60,3,.13); T={'gut':(C(.42,.190,.150),C(.26,.055,.055),.0010),'organ':(C(.135,.016,.016),C(.075,.012,.018),.0010),'lung':(C(.225,.045,.042),C(.120,.020,.028),.0014),'growth':(C(.260,.085,.065),C(.120,.018,.022),.0030),'vein':(C(.150,.035,.050),C(.090,.030,.060),.0002),'lid':(C(.33,.150,.120),C(.20,.050,.045),.0005),'ear':(C(.41,.290,.215),C(.33,.150,.120),.0006)}
        for nm,(a_,b_,am) in T.items():
            z=m==MATS.index(nm)
            if not z.any(): continue
            x=mix(a_[None],b_[None],mid[k]*1.7-.35); x=mix(x,C(.12,.010,.014)[None],ve*(.65 if nm in('gut','growth','lung','organ') else 0)); 
            if nm=='growth': pus=st(fbm(p,48,2,120),.58,.70); x=mix(x,C(.42,.30,.14)[None],pus*.45); cr=ridge(p,75,3,33); x=mix(x,C(.075,.006,.007)[None],st(cr,.80,.93)*.85); h[k[z]]+=(-st(cr,.80,.93)*.0024)[z]
            c[k[z]]=(x*(.75+.5*fine[k])[:,None])[z]; h[k[z]]+=((mid[k]-.5)*am+(fine[k]-.5)*am*.6+ve*.0003)[z]; r[k[z]]=(.20+.22*fine[k])[z] if nm not in('ear','lid') else .5
    k=np.flatnonzero(mt==MATS.index('eye')); c[k]=C(.50,.42,.30); r[k]=.1
    for q in EYES: a=unit(v[k]-C(*q[:3]))@C(*q[4:]); c[k[a>.86]]=C(.75,.30,.04); c[k[a>.93]]=C(.95,.62,.18); c[k[a>.975]]=C(.01,.01,.01)
    # ---- what he wore
    k=np.flatnonzero(mt==99)
    if len(k):
        p=v[k]; we=np.sin(p[:,1]*2*PI/.0021)*np.sin((p[:,0]*.8+p[:,2]*.6)*2*PI/.0021); wear=st(fbm(p,16,3,130),.45,.68); col=mix(C(.060,.072,.082)[None],C(.120,.125,.120)[None],wear*.9); col=mix(col,C(.070,.052,.034)[None],st(p[:,1]+.12*(big[k]-.5),.75,.25)*.75); y=p[:,1]
        band=((np.abs(y-.415)<.020)&(p[:,0]>0)); col=np.where(band[:,None],mix(C(.40,.42,.36)[None],C(.16,.15,.11)[None],mid[k]*1.4),col); edge=((np.abs(np.abs(y-.415)-.029)<.009)&(p[:,0]>0)); col=np.where(edge[:,None],mix(C(.45,.170,.020)[None],C(.16,.075,.025)[None],mid[k]*1.3),col)
        so=st(fbm(p,11,3,140)+st(y,.70,1.02)*.38+np.exp(-((p[:,0]-.06)/.10)**2)*.10*(p[:,2]>0),.60,.80); col=mix(col,C(.050,.005,.005)[None],so*.92); dr=st(noise(p,(120,4,120),35),.55,.68)*st(y,.35,.95)*(p[:,2]>0)*st(big[k],.38,.55); col=mix(col,C(.060,.006,.005)[None],dr*.85)
        h[k]=we*.00022+(fine[k]-.5)*.0006; c[k]=col*(.85+.3*fine[k])[:,None]*(1+.16*we)[:,None]; r[k]=np.clip(.88-.42*so-.35*dr,.3,1); stf[k,2]=1
    for nm in('leather','rubber','metal','badge','lace'):
        k=np.flatnonzero(mt==MATS.index(nm))
        if not len(k): continue
        p=v[k]; scuff=st(fbm(p,42,3,150),.52,.68)
        if nm=='leather': gr=ridge(p,300,2,6); x=mix(C(.050,.032,.022)[None],C(.155,.105,.070)[None],scuff*.8); x*=(.65+.5*gr)[:,None]; h[k]=(gr-.6)*.0005+(mid[k]-.5)*.0014; r[k]=.52+.2*scuff
        elif nm=='rubber': x=mix(C(.022,.021,.020)[None],C(.080,.062,.045)[None],scuff); h[k]=(fine[k]-.5)*.0006; r[k]=.8
        elif nm=='metal': x=mix(C(.30,.28,.25)[None],C(.14,.055,.022)[None],scuff*1.1); h[k]=(fine[k]-.5)*.0003; r[k]=.38+.3*scuff
        elif nm=='lace': x=np.tile(C(.10,.085,.065),(len(k),1))*(.7+.6*speck[k])[:,None]; r[k]=.9
        else:
            q=(p-BADGE[0])@euler(*BADGE[2]).T; X_,Y_=q[:,0]/.0245,q[:,1]/.034; x=np.tile(C(.62,.60,.54),(len(k),1)); f=q[:,2]>-.0002; x[f&(Y_>.62)]=C(.42,.035,.025); ph=f&(Y_<.50)&(Y_>-.28)&(X_<.62)&(X_>-.62); x[ph]=C(.22,.27,.32); x[ph&(np.hypot(X_/.30,(Y_-.18)/.22)<1)]=C(.50,.33,.24); x[ph&(np.hypot(X_/.30,(Y_-.32)/.16)<1)&(Y_>.27)]=C(.06,.04,.03); x[ph&(np.hypot(X_/.55,(Y_+.30)/.26)<1)]=C(.055,.07,.09)
            for a_,b_,e_ in((-.40,.05,.62),(-.54,.035,.45)): x[f&(np.abs(Y_-a_)<b_)&(np.abs(X_)<e_)]=C(.07,.07,.07)
            x[f&(np.abs(Y_+.78)<.12)&(np.abs(X_)<.7)&(np.sin(X_*37)+.6*np.sin(X_*61)>.1)]=C(.05,.05,.05); r[k]=.25
        x=mix(x,C(.085,.007,.007)[None],st(fbm(p,30,3,160),.55,.68)*.8); c[k]=x
        if nm in('leather','lace'): stf[k,2]=.6
        else: stf[k,3]=1
    return h,np.clip(c,0,1),np.clip(r,.08,1),stf
if __name__=='__main__':
    PART=os.environ.get('PART','clay'); t0=time.time(); z=np.load(f'build/husk/{PART}.npz'); v=z['v'].astype(float); q=z['q']; n=normals(v,q); cut=np.array_split(np.arange(len(v)),max(1,len(v)//20000))
    with Pool(18) as pool: R=pool.map(work,[(v[i],n[i],z['i'][i].astype(float)) for i in cut],chunksize=2)
    h,c,r,s=[np.concatenate([x[j] for x in R]) for j in range(4)]; v+=n*h[:,None]
    np.savez(f'build/husk/{PART}_skin.npz',v=v.astype(np.float32),q=q,c=c.astype(np.float32),r=r.astype(np.float32),s=s.astype(np.float32),i=z['i'],cell=z['cell']); print('painted',f'{time.time()-t0:.0f}s')

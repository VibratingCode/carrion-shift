"""python tools/launcher_update_test.py <godot.sh> <empty folder>   Lets real launchers update themselves from a little local server, in every good and bad way. Muted.
Needs build/launcher (tools/launcher_build.sh). Exports a next launcher and one that quits at once."""
import sys,os,json,gzip,hashlib,shutil,subprocess,threading,http.server,functools,re,time
from concurrent.futures import ThreadPoolExecutor
sh,root=sys.argv[1],os.path.abspath(sys.argv[2]).replace('\\','/'); os.makedirs(root,exist_ok=True); X,P='Carrion Shift.exe','Carrion Shift.pck'
def rd(f):
    with open(f,'rb') as o: return o.read()
sha=lambda b: hashlib.sha256(b).hexdigest(); src=open('launcher/main.gd',encoding='utf8').read(); now=int(re.search(r'const BUILD := (\d+)',src)[1])
def variant(name,f):
    d=f'{root}/src_{name}'; shutil.copytree('launcher',d,ignore=shutil.ignore_patterns('.godot')); open(d+'/main.gd','w',encoding='utf8',newline='\n').write(f(src)); o=f'{root}/{name}.pck'
    for more in (['--import'],['--export-pack','Windows',o]): subprocess.run(['sh',sh,'--headless','--path',d,*more],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=60)
    return rd(o)
up=lambda s: s.replace(f'const BUILD := {now}',f'const BUILD := {now+1}')
with ThreadPoolExecutor(1) as t: # one at a time: two exports at once spoil each other
    a=t.submit(variant,'next',up); b=t.submit(variant,'dud',lambda s: up(s).replace('func _ready() -> void:\n','func _ready() -> void:\n\tif true: get_tree().quit(); return\n',1)); nxt,dud=a.result(),b.result()
exe=rd('build/launcher/'+X); exe2=exe+b'\0'*16; web=root+'/web'; os.makedirs(web,exist_ok=True); vers=json.load(open('dist/versions.json',encoding='utf8'))['versions'][:1]; packed={}
def offer(case,data,engine=exe,edit=lambda q:0):
    q={}
    for n,b in (('data',data),('engine',engine)):
        h=sha(b); f=f'{h[:12]}.{n}'
        if f not in packed: z=gzip.compress(b,1,mtime=0); open(f'{web}/{f}','wb').write(z); packed[f]=len(z)
        q[n]=dict(file=f,size=packed[f],sha256=h)
    q['build']=now+1; edit(q); json.dump(dict(format=1,launcher=q,versions=vers),open(f'{web}/{case}.json','w'))
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(H,directory=web)); threading.Thread(target=srv.serve_forever,daemon=True).start(); U=f'http://127.0.0.1:{srv.server_port}/'
def app(case):
    d=f'{root}/{case}'; os.makedirs(d+'/versions/v1'); [shutil.copyfile('build/launcher/'+f,f'{d}/{f}') for f in (X,P)]; open(d+'/versions/v1/CarrionShift.pck','wb').write(b'mine'); return d
def said_(d):
    f=d+'/said.txt'
    return open(f,encoding='utf8').read().split('\n')[:-1] if os.path.exists(f) else []
os.environ['HIDE_KEEP']='1'
def run(case,times=1):
    d=f'{root}/{case}'
    for i in range(times):
        subprocess.Popen(([os.environ['HIDE']] if 'HIDE' in os.environ else [])+[(d+'/'+X).replace('/','\\'),'--audio-driver','Dummy','--log-file',d+'/l.log','--',f'--list={U}{case}.json',f'--files={U}',f'--once={d}/said.txt'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        for k in range(200):
            if len(said_(d))>i: break
            time.sleep(.2)
        time.sleep(1.5)
    return said_(d)
bad=0
def tell(n,ok,more=''):
    global bad; bad+=not ok; print('PASS' if ok else 'ERROR FAIL',n,more,flush=True)
def left(d): return sorted(f for f in os.listdir(d) if f not in (X,P,'versions','launcher.json','said.txt','l.log'))
def state(d): return rd(f'{d}/{P}'),rd(f'{d}/{X}')
offer('good',nxt); offer('engine',nxt,exe2); offer('same',nxt,edit=lambda q: q.update(build=now)); offer('dud',dud); offer('junk',nxt,edit=lambda q: q['data'].update(sha256='0'*64)); offer('gone',nxt,edit=lambda q: q['data'].update(file='nothing.data')); offer('evil',nxt,edit=lambda q: q['data'].update(file='../../x')); offer('locked',nxt)
old=rd('build/launcher/'+P); cases=['good','engine','same','dud','junk','gone','evil','locked']; ds={c:app(c) for c in cases}; os.makedirs(ds['locked']+'/'+P+'.old/x'); os.link(ds['engine']+'/'+X,ds['engine']+'/versions/v1/CarrionShift.exe')
with ThreadPoolExecutor(3) as t: said=dict(zip(cases,t.map(lambda c: run(c,2 if c in('good','dud') else 1),cases)))
g=said['good']; tell('updates itself',state(ds['good'])==(nxt,exe) and g[:1]!=[] and g[0].startswith(f'{now+1}|The launcher was updated.'),g); tell('starts normally afterwards',len(g)==2 and g[1].startswith(f'{now+1}|') and 'was updated' not in g[1]); tell('no leftovers',left(ds['good'])==[],left(ds['good'])); tell('games untouched',rd(ds['good']+'/versions/v1/CarrionShift.pck')==b'mine')
tell('new engine too',state(ds['engine'])==(nxt,exe2) and left(ds['engine'])==[],[said['engine'],left(ds['engine'])]); tell('same build stays',state(ds['same'])==(old,exe),said['same'])
s=said['dud']; tell('one that will not start is undone',state(ds['dud'])==(old,exe) and s[:1]!=[] and s[0].startswith(f'{now}|The new launcher would not start') and left(ds['dud'])==[],[s[:1],left(ds['dud'])]); tell('and not tried again',len(s)==2 and 'would not' not in s[1],s[1:])
for c,w in (('junk','damaged'),('gone','could not be updated'),('evil',''),('locked','could not be updated')): tell(c+' leaves it alone',state(ds[c])==(old,exe) and len(said[c])==1 and w in said[c][0] and [f for f in left(ds[c]) if c!='locked' or f!=P+'.old']==[],[said[c],left(ds[c])])
print('PART OK launcher update' if not bad else f'{bad} failed')

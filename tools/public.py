"""python tools/public.py <new id> <ids already public...>   Gathers what one GitHub release needs in dist/public: the launcher with the new version inside, the update list, and every file that list names."""
import sys,os,json,shutil,zipfile,gzip,hashlib
new,ids=sys.argv[1],sys.argv[2:]+[sys.argv[1]]; out='dist/public'; os.makedirs(out,exist_ok=True)
for f in os.listdir(out): os.remove(f'{out}/{f}')
m=json.load(open('dist/versions.json',encoding='utf8')); vs=[v for v in m['versions'] if v['id'] in ids]
for v in vs:
    if 'patch' in v and v['patch']['from'] not in ids: del v['patch']
    for q in [v['full']]+([v['patch']] if 'patch' in v else []): n=os.path.basename(q['file']); shutil.copyfile('dist/'+q['file'],f'{out}/{n}'); q['file']=f'{new}/{n}'
# the launcher itself, so that launchers out there can update themselves
b=json.load(open('build/launcher.json'))['build']; own={'build':b}
for k,f,n in [('data','Carrion Shift.pck',f'launcher-{b}.data'),('engine','Carrion Shift.exe','launcher.engine')]:
    raw=open('build/launcher/'+f,'rb').read(); z=gzip.compress(raw,6,mtime=0); open(f'{out}/{n}','wb').write(z); own[k]=dict(file=f'{new}/{n}',size=len(z),sha256=hashlib.sha256(raw).hexdigest())
h='dist/launchers.json'; was=json.load(open(h)) if os.path.exists(h) else {}
if was.setdefault(str(b),own['data']['sha256'])!=own['data']['sha256']: sys.exit(f'The launcher changed but is still build {b}. Raise BUILD in launcher/main.gd and build it again.')
json.dump(was,open(h,'w'))
json.dump(dict(format=1,launcher=own,versions=vs),open(out+'/versions.json','w',encoding='utf8'),ensure_ascii=False,indent=1)
with zipfile.ZipFile(f'{out}/CarrionShift-launcher.zip','w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    for f in ['Carrion Shift.exe','Carrion Shift.pck']: z.write('build/launcher/'+f,'Carrion Shift/'+f)
    z.write(f'dist/{new}/CarrionShift.pck',f'Carrion Shift/versions/{new}/CarrionShift.pck'); z.writestr(f'Carrion Shift/versions/{new}/info.json',json.dumps(vs[-1],ensure_ascii=False))

"""python tools/public.py <new id> <ids already public...>   Gathers what one GitHub release needs in dist/public: the launcher with the new version inside, the update list, and every file that list names."""
import sys,os,json,shutil,zipfile
new,ids=sys.argv[1],sys.argv[2:]+[sys.argv[1]]; out='dist/public'; os.makedirs(out,exist_ok=True)
for f in os.listdir(out): os.remove(f'{out}/{f}')
m=json.load(open('dist/versions.json',encoding='utf8')); vs=[v for v in m['versions'] if v['id'] in ids]
for v in vs:
    if 'patch' in v and v['patch']['from'] not in ids: del v['patch']
    for q in [v['full']]+([v['patch']] if 'patch' in v else []): n=os.path.basename(q['file']); shutil.copyfile('dist/'+q['file'],f'{out}/{n}'); q['file']=f'{new}/{n}'
json.dump(dict(format=1,versions=vs),open(out+'/versions.json','w',encoding='utf8'),ensure_ascii=False,indent=1)
with zipfile.ZipFile(f'{out}/CarrionShift-launcher.zip','w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    for f in ['Carrion Shift.exe','Carrion Shift.pck']: z.write('build/launcher/'+f,'Carrion Shift/'+f)
    z.write(f'dist/{new}/CarrionShift.pck',f'Carrion Shift/versions/{new}/CarrionShift.pck'); z.writestr(f'Carrion Shift/versions/{new}/info.json',json.dumps(vs[-1],ensure_ascii=False))

"""python tools/install.py <id> [launcher folder]   Puts a version made by tools/release.py into the launcher on this computer, with its picture. The last step of every version.
A launcher that is open notices it within two seconds: info.json is written last, and that is what it waits for."""
import sys,os,json,shutil,hashlib
vid=sys.argv[1]; root=sys.argv[2] if len(sys.argv)>2 else os.path.expanduser('~/Desktop/Carrion Shift'); d=f'{root}/versions/{vid}'; exe=f'{root}/Carrion Shift.exe'
v=next(v for v in json.load(open('dist/versions.json',encoding='utf8'))['versions'] if v['id']==vid); pic=f'launcher/pics/{vid}.jpg'
if not os.path.exists(pic): sys.exit(f'{vid} has no picture yet. Make one: python tools/launcher_pic.py <screenshot> {vid}')
sha=lambda f: hashlib.file_digest(open(f,'rb'),'sha256').hexdigest(); os.makedirs(d,exist_ok=True); to=d+'/CarrionShift.pck'
if not os.path.exists(to) or sha(to)!=v['sha256']: shutil.copyfile(f'dist/{vid}/CarrionShift.pck',d+'/new.tmp'); assert sha(d+'/new.tmp')==v['sha256']; os.replace(d+'/new.tmp',to)
if not os.path.exists(d+'/CarrionShift.exe'): os.link(exe,d+'/CarrionShift.exe')
shutil.copyfile(pic,d+'/pic.jpg'); json.dump(v,open(d+'/info.tmp','w',encoding='utf8'),ensure_ascii=False); os.replace(d+'/info.tmp',d+'/info.json'); print(vid,v['title'],'is in the launcher')

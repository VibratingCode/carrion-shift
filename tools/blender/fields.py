"""blender ... -P tools/blender/fields.py -- <out npz> <size>   Raw seamless fields the floors are painted from."""
import bpy,sys,os
import numpy as np
A=sys.argv[sys.argv.index('--')+1:]; sys.argv=[sys.argv[0],'--','-','64']; ns={'__file__':os.path.abspath('tools/blender/stuff.py')}
src=open('tools/blender/stuff.py',encoding='utf8').read(); i=src.index('ALL=['); j=src.index("f=np.fft.fftfreq"); size=int(A[1]); src=src.replace('size=int(size)',f'size={size}'); j=src.index("f=np.fft.fftfreq"); exec(compile(src[:j],'stuff','exec'),ns)
g=ns['R'](ns['mat'].node_tree); t=ns['mat'].node_tree; F=dict(
 big=lambda:g.ns(5,5,9,.62,.4,1),big2=lambda:g.ns(6,6,9,.65,.6,21),mid=lambda:g.ns(18,18,8,.68,.2,3),fine=lambda:g.ns(120,120,4,.7,0,4),grit=lambda:g.ns(420,420,2,.6,0,5),rust=lambda:g.ns(7,7,10,.74,.6,6),flow=lambda:g.ns(40,4,6,.6,.3,7),
 crack=lambda:g.vo(5,5,True,8,g.push(13,.05,9)),crack2=lambda:g.vo(17,17,True,10,g.push(30,.02,11)),peb=lambda:g.vo(110,110,True,12,g.push(60,.004,13)),pebid=lambda:g.vo(110,110,seed=12,push=g.push(60,.004,13),out=1),pit=lambda:g.vo(60,60,seed=14),pits=lambda:g.vo(60,60,seed=14,out=1),pile=lambda:g.ns(330,330,3,.75,1.2,15),lie=lambda:g.ns(9,9,5,.6,1.,16))
r={}
for k,f in F.items(): t.nodes.clear(); r[k]=ns['bake'](f()).astype(np.float32)
np.savez(A[0],**r); print('FIELDS',{k:(round(float(v.min()),2),round(float(v.mean()),2),round(float(v.max()),2)) for k,v in r.items()})

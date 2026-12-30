#!/bin/sh
# try.sh <cell mm> : sculpt, paint, two sheets of pictures
D=tools/blender/husk; python $D/sculpt.py $1 2>&1 | tail -4 && python $D/paint.py 2>&1 | tail -4 && { sh $D/see.sh build/husk/clay_skin.npz shots/husk_a.png front,side,back 850 & sh $D/see.sh build/husk/clay_skin.npz shots/husk_b.png ${2:-head,torso,hand} 850; wait; }

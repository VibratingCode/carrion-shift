"""python tools/sheet.py out.png a b c ...  : pictures from shots/ side by side, two across"""
import sys
from PIL import Image
n=sys.argv[2:]; w,h=960,540; im=Image.new('RGB',(w*2,h*((len(n)+1)//2)))
for i,k in enumerate(n):
    try: im.paste(Image.open(f'shots/{k}.png').convert('RGB').resize((w,h)),(i%2*w,i//2*h))
    except OSError as e: print(e)
im.save(sys.argv[1])

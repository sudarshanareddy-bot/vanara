import sys,glob
from PIL import Image
f=sorted(sum([glob.glob(a) for a in sys.argv[2:]],[]));c=3
W=Image.new('RGB',(c*480,((len(f)+c-1)//c)*270))
for i,p in enumerate(f): W.paste(Image.open(p).resize((480,270)),((i%c)*480,(i//c)*270))
W.save(sys.argv[1],quality=85)

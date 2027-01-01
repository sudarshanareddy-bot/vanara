"""sheet_small.py <out name> <level>_<step>[:most] ... : several scenes of motion.sh on ONE small sheet, at most two pictures a shot (or :1), /tmp/motion/<out>.jpg. About 2,000 tokens for 80 pictures."""
import glob,sys
from PIL import Image,ImageDraw
out=sys.argv[1]; W=240;H=104; rows=[]
cells=[]
for nm in sys.argv[2:]:
    mx=2
    if ':' in nm: nm,mx=nm.split(':'); mx=int(mx)
    pre='/home/user/vanara/shots/scene/%s_'%nm
    fs=sorted(f for f in glob.glob(pre+'[0-9]*.jpg') if f[len(pre):-4].count('_')==1)
    by={}
    for f in fs: by.setdefault(f[len(pre):-4].split('_')[0],[]).append(f)
    for k,v in by.items():
        if k=='00' and len(v)>1: v=v[1:]
        n=min(mx,len(v)); pick=[v[round(i*(len(v)-1)/max(1,n-1))] for i in range(n)] if n>1 else [v[-1] if k=='00' else v[0]]
        for f in pick: cells.append((nm.split('_')[-1][:9],f,pre))
c=6
S=Image.new('RGB',(c*W,-(-len(cells)//c)*H))
for i,(t,f,pre) in enumerate(cells):
    p=Image.open(f).convert('RGB'); w=p.width
    p=p.crop((0,int(w*.039),w,int(w*(.039+.433)))).resize((W,H),Image.LANCZOS)
    a,b=f[len(pre):-4].split('_'); d=ImageDraw.Draw(p); d.rectangle((0,0,76,10),fill=0); d.text((1,-1),'%s %d %.1f'%(t,int(a),int(b)/100),fill=(255,255,0))
    S.paste(p,(i%c*W,i//c*H))
S.save('/tmp/motion/%s.jpg'%out,quality=86); print(len(cells),S.size)

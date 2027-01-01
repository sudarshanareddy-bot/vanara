"""scene_text.py <level> <step> [1,4,7] : a scene or some of its pictures, one short line each."""
import json,sys
L,s=sys.argv[1:3]; only=[int(x) for x in sys.argv[3].split(',')] if len(sys.argv)>3 else None
d=json.load(open(f'slice/levels/{L}.json'))
m=d['epilogue'] if s=='end' else [m for m in d['tasks'] if m['id']==s][0]
j=lambda x:json.dumps(x,ensure_ascii=False,separators=(',',':')).replace('"','')
print(j({k:v for k,v in m.items() if k!='shots'})[:1800])
for i,h in enumerate(m['shots']):
  if only is None or i in only: print(i,j(h)[:1100])

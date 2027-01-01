"""mends.py: helpers to write entries into mends.json from a short script and put them on.
    from mends import *; M(level, step, shot, set={...}, do={who: {...}}); C(level, step, {who: {...}}) the cast; S(level, step, {...}) the scene; done()"""
import json,os,subprocess
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..')
P=ROOT + '/tools/stage/mends.json'
A=json.load(open(P)); N=[]
def lv(l,s):
    d=json.load(open(ROOT + f'/slice/levels/{l}.json'))
    return d['epilogue'] if s=='end' else [m for m in d['tasks'] if m['id']==s][0]
def M(l,s,i,set=None,do=None):
    of=lv(l,s)['shots'][i].get('speaker')
    for x in A:
        if x['level']==l and x['step']==s and x.get('shot')==i and 'swap' not in x:
            x.setdefault('set',{}).update(set or {})
            for w,v in (do or {}).items(): x.setdefault('do',{}).setdefault(w,{}).update(v)
            x['of']=of
            return
    e={'level':l,'step':s,'shot':i,'of':of}
    if set:e['set']=set
    if do:e['do']=do
    A.append(e)
def C(l,s,c):
    for x in A:
        if x['level']==l and x['step']==s and 'cast' in x:
            for w,v in c.items(): x['cast'].setdefault(w,{}).update(v)
            return
    A.append({'level':l,'step':s,'cast':c})
def S(l,s,c):
    for x in A:
        if x['level']==l and x['step']==s and 'scene' in x: x['scene'].update(c); return
    A.append({'level':l,'step':s,'scene':c})
def done():
    A.sort(key=lambda x:(x['level'],x['step'],x.get('shot',-1)))
    open(P,'w').write('[\n'+',\n'.join(' '+json.dumps(x,ensure_ascii=False) for x in A)+'\n]\n')
    print(subprocess.run(['python3','tools/stage/mend.py'],cwd=ROOT,capture_output=True,text=True).stdout)

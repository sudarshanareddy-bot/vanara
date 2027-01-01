"""Small mends of single pictures of the scenes: a camera out of a wall, a movement by its right name. They stand in mends.json, and
put_in.py puts them on again whenever a scene is written anew, so that no recipe loses them.

    python3 tools/stage/mend.py [level ...]   all of them, into the levels
A mend: {"level", "step" (or "end"), "shot", "of": who speaks or acts there, "set": {keys of the picture}, "do": {who: {...}}, "swap": [who, old, new], "scene": {keys of the scene}, "shots": [all pictures anew], "cast": {...}}"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
LEVELS = os.path.join(HERE, "../../slice/levels/")


def names(m, who, old, new):
    places = [m["cast"].get(who, {})]
    for s in m["shots"]:
        places.append((s.get("do") or {}).get(who) or {})
        places += [c[2] for c in s.get("cues") or [] if c[1] == who and isinstance(c[2], dict)]
    for p in places:
        for k in ["clip", "then"]:
            for end in ["", "_Down"]:
                if p.get(k) == old + end:
                    p[k] = new + end


def mend(level, step, m):
    for x in json.load(open(os.path.join(HERE, "mends.json"))):
        if x["level"] != level or x["step"] != step:
            continue
        if "swap" in x:
            names(m, *x["swap"])
            continue
        if "scene" in x: # keys of the whole scene, such as "even"
            m.update(x["scene"])
            continue
        if "shots" in x: # the whole scene told anew in pictures; cast: who comes in or is given otherwise
            m["shots"] = json.loads(json.dumps(x["shots"]))
            m["cast"].update(x.get("cast", {}))
            continue
        if "cast" in x: # where somebody stands, how he begins
            for who, what in x["cast"].items():
                m["cast"][who] = {**(m["cast"].get(who) or {}), **what}
            continue
        s = m["shots"][x["shot"]]
        if x["of"] != s.get("speaker"):
            print("NOT MENDED, the pictures have moved: %s %s %d" % (level, step, x["shot"]))
            continue
        s.update(x.get("set", {}))
        for who, what in x.get("do", {}).items():
            s["do"] = s.get("do") or {}
            s["do"][who] = {**(s["do"].get(who) or {}), **what}


def save(path, text, d):
    if "\n\t" in text[:9]: # two hands wrote the levels, each in its own way: only what changed shall show
        sys.path.insert(0, os.path.join(HERE, "../levels"))
        from kit import dump
        dump(path, d)
    else:
        json.dump(d, open(path, "w"), ensure_ascii=False, indent=1 if "\n" in text[:9] else None)


if __name__ == "__main__":
    for level in sys.argv[1:] or sorted({x["level"] for x in json.load(open(os.path.join(HERE, "mends.json")))}):
        text = open(LEVELS + level + ".json").read()
        d = json.loads(text)
        before = json.dumps(d)
        for m in d["tasks"]:
            if "shots" in m:
                mend(level, m.get("id"), m)
        if d.get("epilogue"):
            mend(level, "end", d["epilogue"])
        if json.dumps(d) != before:
            save(LEVELS + level + ".json", text, d)
            print("mended", level)

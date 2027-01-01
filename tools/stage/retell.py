"""Change pictures of a scene that stands in a level or in a file of slice/stories/scenes, and keep the change in mends.json (so no recipe loses it).

    from retell import scene
    with scene("rw_fire_grove_1", "end") as m:        # or scene("file:the_arrow")
        m.shots[4]["do"]["jatayu"]["clip"] = "Crouch_Idle"; m.cast["sita"]["at"] = [1, 0, 1]"""
import json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "../../slice/")


class scene:
    def __init__(self, level, step=""):
        self.level, self.step = level, step
        self.file = ROOT + ("stories/scenes/%s.json" % level[5:] if level.startswith("file:") else "levels/%s.json" % level)
        self.text = open(self.file).read()
        self.d = json.loads(self.text)
        self.m = self.d if level.startswith("file:") else self.d["epilogue"] if step == "end" else next(t for t in self.d["tasks"] if t.get("id") == step)
        self.shots, self.cast = self.m["shots"], self.m["cast"]

    def __enter__(self):
        return self

    def __exit__(self, kind, *_):
        if kind:
            return
        self.m["shots"] = self.shots
        if self.level.startswith("file:"):
            sys.path.insert(0, HERE)
            from mend import save
            return save(self.file, self.text, self.d)
        path = os.path.join(HERE, "mends.json")
        all_ = [x for x in json.load(open(path)) if not (x["level"] == self.level and x["step"] == self.step)]
        all_.append({"level": self.level, "step": self.step, "shots": self.shots, "cast": self.cast})
        open(path, "w").write("[\n " + ",\n ".join(json.dumps(x, ensure_ascii=False) for x in all_) + "\n]\n")
        subprocess.run([sys.executable, os.path.join(HERE, "mend.py"), self.level], check=True)

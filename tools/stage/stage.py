"""Writes scenes for slice/theatre/scene.gd: it knows where everybody stands and how high his head is,
so a picture is asked for as "over his shoulder at her", not in numbers. Used by tools/stage/ch*.py;
run those again after a change: python3 tools/stage/ch3.py  ->  slice/stories/scenes/ch3_*.json

  s = Stage("name", "what ground it needs", cast)     cast: id -> (look, x, z, face, {more})
  s.shot(secs, camera, say, do, cues, fov)
camera: on(who, angle, dist, drift=, up=, off=)   angle from where he looks, + is his left side
        over(a, b, side)     behind a's shoulder, at b; side -1 his right shoulder, 1 his left
        two(a, b, side, dist)   both in profile
        raw([x, y, z], [x, y, z], to=, till=)
say:    ("rama", "words") or [(1.2, "rama", "words"), ...]
do:     as in scene.gd, and: walk=(x, z) with then=, speed=   at=(x, z)   face=id or (x, z)
"""
import json, math, os

OUT = os.path.join(os.path.dirname(__file__), "../../slice/stories/scenes/")
NAMES = {"r_mother": "Mother", "laghu_lame": "Laghu", "old_man": "Old man", "old_bear": "Old bear", "ocean": "The Ocean", "child": "Girl"}
LOOK = {"rama": "prince", "lakshmana": "prince", "bharata": "prince", "sita": "lady", "hanuman": "hanuman", "jambavan": "jambavan", "sugriva": "king", "vali": "king",
        "tara": "queen", "angada": "runner", "chapala": "chapala", "laghu": "chapala", "laghu_lame": "chapala"}
# where the eyes are when they stand; measured: part=scene ... watch heads
TALL = {"rama": 1.98, "lakshmana": 1.87, "bharata": 1.87, "sita": 1.68, "hanuman": 1.95, "jambavan": 2.05, "sugriva": 1.90, "vali": 2.05, "tara": 1.65, "angada": 1.95, "chapala": 1.61, "laghu": 1.21, "laghu_lame": 1.21,
        "ravana": 2.72, "nila": 1.85, "nala": 1.79, "mainda": 1.81, "dvivida": 1.81, "sushena": 1.67, "gandhamadana": 1.79, "dadhimukha": 1.75, "bear": 1.95, "elder": 1.65, "woman": 1.60, "young": 1.71, "child": 1.08, "guard": 1.75, "shuka": 1.62, "vinata": 1.71, "shatabali": 1.71, "cook": 1.71, "singer": 1.60, "potter": 1.71, "boatwoman": 1.6, "r_mother": 1.42, "vibhishana": 1.88}
LOW = {"Knees_Sunk": 0.55, "Feet": 0.35, "Knee": 0.73, "Kneel": 0.73, "Sit": 0.53, "Veena": 0.53, "Bench": 0.76, "Rail": 0.97, "Wounded": 0.5, "Recline": 0.5, "Shake": 0.7, "Loll_Down": 0.4, "Loll_Sleep": 0.35, "Loll": 0.6, "Strap": 0.8, "Crouch": 0.7}


def r(v):
    return [round(float(x), 3) for x in v]


class Stage:
    def __init__(self, name, about, cast, **more):
        self.d = {"about": about, "at": [0, 0], "turn": 0, **more, "cast": {}, "shots": []}
        spots = {i: c[1:3] for i, c in cast.items() if not isinstance(c, str)}
        self.name, self.p, self.f, self.h, self.clip = name, {}, {}, {}, {}
        for i, c in cast.items():
            if isinstance(c, str):
                self.d["cast"][i] = {"look": c, "hidden": True}
                continue
            more_ = c[-1] if isinstance(c[-1], dict) else {}
            c = [x for x in c if not isinstance(x, dict)]
            look = c[0] or LOOK.get(i, "runner")
            e = {"look": look, "at": r(c[1:3])}
            self.p[i] = (c[1], c[2])
            if len(c) > 3:
                e["face"] = r(spots[c[3]] if isinstance(c[3], str) else c[3]) # a place: that other one may not be there yet
                self.f[i] = c[3]
            elif look.startswith(("thing:", "prop:")): # turned with the scene, not with the land
                e["face"] = r((c[1], c[2] + 50))
            e.update(more_)
            self.d["cast"][i] = e
            self.clip[i] = e.get("clip", "Idle")
            if ":" not in look:
                self.h[i] = TALL.get(i, 1.6) * e.get("size", 1.0)

    def head(self, i):
        low = next((v for k, v in LOW.items() if self.clip.get(i, "").startswith(k) and not self.clip[i].endswith("_Up")), 1.0)
        return self.h.get(i, 0.3) * low

    def way(self, i):
        f = self.f.get(i, (0, 99))
        q = self.p[f] if isinstance(f, str) else f
        x, z = q[0] - self.p[i][0], q[1] - self.p[i][1]
        n = math.hypot(x, z) or 1.0
        return x / n, z / n

    def on(self, i, angle=25, dist=1.9, drift=0.93, up=0.0, off=0.0, high=0.0):
        x, z = self.way(i)
        a = math.radians(angle)
        dx, dz = x * math.cos(a) + z * math.sin(a), -x * math.sin(a) + z * math.cos(a)
        px, pz = self.p[i]
        y = self.head(i)
        at = [px + dz * off, y - 0.06 + up, pz - dx * off]
        fr = lambda k: r([px + dx * dist * k, y + 0.02 + high, pz + dz * dist * k])
        return {"from": fr(1), "to": fr(drift), "at": r(at)}

    def over(self, a, b, side=-1, back=1.1, high=0.06, drift=0.93, apart=None, off=0.35):
        """apart: degrees between the two heads in the picture; off: how far from b towards a it looks, 0..1"""
        ax, az = self.p[a]
        bx, bz = self.p[b]
        n = math.hypot(bx - ax, bz - az)
        x, z = (bx - ax) / n, (bz - az) / n
        want = math.radians(apart or (22 if a in ("hanuman", "jambavan", "vali", "ravana") else 18))
        out = 0.3
        while math.atan2(out, back) - math.atan2(out, back + n) < want and out < 1.6:
            out += 0.02
        y = max(self.head(a) + high, self.head(b) - 0.25)
        fr = lambda k: r([ax - x * back * k + z * out * side, y, az - z * back * k - x * out * side])
        c = [ax - x * back, az - z * back]
        da = math.atan2(out, back)  # the picture's middle lies between the two
        db = math.atan2(out, back + n)
        m = db + (da - db) * off
        far = math.hypot(back + n, out)
        at = [ax - x * back + z * out * side + (x * math.cos(m) - z * math.sin(m) * side) * far, self.head(b) - 0.08, az - z * back - x * out * side + (z * math.cos(m) + x * math.sin(m) * side) * far]
        return {"from": fr(1), "to": fr(drift), "at": r(at)}

    def two(self, a, b, side=1, dist=2.9, drift=0.94, high=0.0, up=-0.16):
        ax, az = self.p[a]
        bx, bz = self.p[b]
        n = math.hypot(bx - ax, bz - az) or 1
        x, z = (bx - ax) / n, (bz - az) / n
        m = ((ax + bx) / 2, (az + bz) / 2)
        y = (self.head(a) + self.head(b)) / 2
        fr = lambda k: r([m[0] + z * side * dist * k, y + 0.05 + high, m[1] - x * side * dist * k])
        return {"from": fr(1), "to": fr(drift), "at": r([m[0], y + up, m[1]])}

    @staticmethod
    def raw(fr, at, to=None, till=None):
        q = lambda v: v if isinstance(v[0], str) else r(v)  # a place in somebody's own directions stays as it is
        out = {"from": q(fr), "to": q(to or fr), "at": q(at)}
        if till:
            out["till"] = q(till)
        return out

    def _do(self, i, w, keep=True):
        w = dict(w)
        out = {}
        at = w.pop("at", None)
        if at is not None:
            out["from"] = r([at[0], at[2] if len(at) > 2 else 0, at[1]])
            self.p[i] = at[:2]
        to = w.pop("walk", None)
        if to is not None:
            far = math.hypot(to[0] - self.p[i][0], to[1] - self.p[i][1])
            speed = w.pop("speed", 1.15)
            out.update({"go": r([to[0], 0, to[1]]), "over": round(w.pop("over", far / speed + 0.35), 2), "steps": True, "soft": w.pop("soft", [0.35, 0.45]), "clip": w.pop("clip", "Walk"), "then": w.pop("then", "Idle")})
            if out["soft"][0] == 0: # he is walking already when the picture begins
                w.setdefault("blend", 0)
            if "face" not in w: # the way he goes
                w["face"] = (to[0] + (to[0] - self.p[i][0]) * 5, to[1] + (to[1] - self.p[i][1]) * 5)
            self.p[i] = to
            self.clip[i] = out["then"]
        if "face" in w:
            f = w.pop("face")
            self.f[i] = f
            out["face"] = f if isinstance(f, str) else r(f)
        if "clip" in w:
            self.clip[i] = w["clip"]
        out.update(w)
        return out

    def shot(self, secs, cam, say=None, do=None, cues=None, fov=34, **more):
        """cam: a function of the stage, asked after `do` has put everybody in his place"""
        s = {"secs": secs}
        done = {i: self._do(i, w) for i, w in (do or {}).items()}
        s.update(cam(self))
        s["fov"] = fov
        late = []
        for c in cues or []:
            late.append([c[0], c[1], self._do(c[1], c[2])] if isinstance(c[2], dict) else list(c))
        if say:
            lines = [(0, *say)] if isinstance(say[0], str) else say
            s["speaker"] = lines[0][1]
            name = lambda w: NAMES.get(w, w.replace("_", " ").capitalize())
            if len(lines) == 1 and lines[0][0] == 0:
                s["says"] = [name(lines[0][1]), lines[0][2]]
            else:
                late += [[t, "says", name(w), x] for t, w, x in lines]
        if done:
            s["do"] = done
        if late:
            s["cues"] = sorted(late, key=lambda c: c[0])
        s.update(more)
        self.d["shots"].append(s)

    def save(self):
        with open(os.path.join(OUT, self.name + ".json"), "w") as f:
            f.write("{" + json.dumps({k: v for k, v in self.d.items() if k != "shots"}, ensure_ascii=False)[1:-1] + ',\n"shots": [\n')
            f.write(",\n".join(json.dumps(s, ensure_ascii=False) for s in self.d["shots"]) + "\n]}\n")
        print(self.name, len(self.d["shots"]), "pictures,", round(sum(s["secs"] for s in self.d["shots"]), 1), "s")


def on(*a, **k): return lambda s: s.on(*a, **k)
def over(*a, **k): return lambda s: s.over(*a, **k)
def two(*a, **k): return lambda s: s.two(*a, **k)
def raw(*a, **k): return lambda s: s.raw(*a, **k)

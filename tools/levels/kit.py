"""Writes the levels of the main story. A level here is a short recipe: a way
through the land (stations), steps that follow each other, and people who talk.
Everything around it (paths, hills to climb, trees, animals, shrines on the
chapter page) is laid out by these functions, the same way for every level.

    python3 tools/levels/make.py            all levels
    python3 tools/levels/make.py c1_06      those whose name begins so

The files it writes (slice/levels, slice/stories) are ordinary level files: the
editor opens them. But a change made there is lost when this runs again, so a
level that has been worked on by hand goes into KEEP in make.py.
"""
import json, math, os, random

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "slice")
CHAPTER = {1: "CHAPTER ONE", 2: "CHAPTER TWO", 3: "CHAPTER THREE", 4: "CHAPTER FOUR", 5: "CHAPTER FIVE", 6: "CHAPTER SIX", 7: "CHAPTER SEVEN", 8: "CHAPTER EIGHT", 9: "CHAPTER NINE", 10: "CHAPTER TEN", 11: "CHAPTER ELEVEN"}
CITY = [["gopuram", -22, -34, -0.8, 2.0], ["tower_b", 16, -52, -0.7, 2.0], ["tower_a", -50, -10, -0.9, 2.2], ["hall", -40, -40, -0.8, 1.7], ["tower_c", 2, -22, -0.8, 2.0], ["stone_temple", 34, -30, -0.8, 1.9]]
GOLD_CITY = [["lanka_tower", -22, -34, -0.8, 2.2], ["lanka_temple", 16, -52, -0.7, 2.0], ["palace_tower", -50, -10, -0.9, 2.0], ["palace_tower", -4, -20, -0.8, 1.7], ["lanka_gate", 36, -28, -0.8, 1.8], ["lanka_tower", -44, -44, -0.8, 1.7]]
KISHKINDHA = {"name": "Kishkindha", "kind": "city", "at": [250, 190], "r": 95, "h": 54, "note": "The cave city of the vanaras", "builds": CITY, "map": [-0.52, -0.44]}
RISHYAMUKHA = {"name": "Rishyamukha", "kind": "hill", "at": [112, 372], "r": 125, "h": 92, "note": "The one hill Vali could never enter", "map": [0.62, -0.56]}
PRASRAVANA = {"name": "Prasravana", "kind": "hill", "at": [330, 340], "r": 170, "h": 120, "note": "The rain hill. Its caves are dry in the monsoon", "map": [0.05, -0.6]}
PAMPA = {"name": "Lake Pampa", "kind": "lake", "at": [64, 264], "r": 52, "note": "Rama and Lakshmana came along its shore"}
VINDHYA = {"name": "The Vindhya hills", "kind": "hill", "at": [270, 330], "r": 180, "h": 130, "note": "Beyond them, the unknown south", "map": [-0.2, -0.6]}
MAHENDRA = {"name": "Mahendra", "kind": "hill", "at": [230, 260], "r": 130, "h": 110, "note": "The hill from which Hanuman leapt", "map": [-0.4, -0.5]}
LANKA = {"name": "Lanka", "kind": "city", "at": [250, 230], "r": 110, "h": 70, "note": "Ravana's city on the three-peaked hill", "builds": GOLD_CITY, "map": [-0.4, -0.5]}
FAR = {1: [KISHKINDHA, RISHYAMUKHA, PRASRAVANA], 2: [RISHYAMUKHA], 3: [MAHENDRA], 4: [MAHENDRA], 5: [LANKA], 6: [LANKA], 9: [LANKA], 10: [LANKA]}
LIFE = {"jungle": ["peacock", "macaque", "macaque", "chital", "chital", "elephant", "blackbuck"], "hills": ["blackbuck", "blackbuck", "macaque", "peacock", "chital"],
        "garden": ["peacock", "peacock", "macaque", "macaque", "chital"], "shore": ["macaque", "peacock", "chital", "macaque"], "isle": ["macaque", "peacock", "macaque"],
        "quarry": ["blackbuck", "macaque", "blackbuck"], "golden": ["peacock", "chital", "macaque"], "lanka": ["peacock", "macaque"]}


def reach(kind, size=1.0):
    """How far a building reaches from its middle, read from its solid blocks."""
    known = {"hall": 13, "gopuram": 8, "hut": 5}
    try:
        b = json.load(open(os.path.join(ROOT, "assets", "build", kind.replace("lanka_house", "house") + ".blocks.json")))
        b = b["blocks"] if isinstance(b, dict) else b
        r = max(math.hypot(abs(q[0]) + q[2], abs(q[1]) + q[3]) for q in b) + 0.8
    except OSError:
        r = 3
    return known.get(kind, max(2.4, r)) * size


def players(cast):
    """Who plays in a scene: names of the story get the look they always have."""
    out = {}
    for who, c in cast.items():
        p = PEOPLE.get(who, {})
        out[who] = {**({"look": p["look"]} if p.get("look") else {}), **({"tint": p["tint"]} if p.get("tint") else {}), **c}
    return out


def shot(secs, frm, at, to=None, till=None, says=None, **k):
    """One picture of a scene. frm, to: the camera; at, till: what it looks at."""
    return {"secs": secs, "from": frm, "at": at, **({"to": to} if to else {}), **({"till": till} if till else {}), **({"says": list(says)} if says else {}), **k}


def dist_seg(p, a, b):
    ab = (b[0] - a[0], b[1] - a[1])
    n = ab[0] ** 2 + ab[1] ** 2
    t = 0 if n < 1e-6 else max(0, min(1, ((p[0] - a[0]) * ab[0] + (p[1] - a[1]) * ab[1]) / n))
    return math.hypot(p[0] - a[0] - ab[0] * t, p[1] - a[1] - ab[1] * t)


def r1(v):
    return round(v, 1)


def off_line(p, a, b):
    """How far p lies from the line a to b (x, z)."""
    dx, dz = b[0] - a[0], b[1] - a[1]
    t = max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / ((dx * dx + dz * dz) or 1)))
    return math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz)


class Level:
    def __init__(s, id, number, chapter, name, way, intro="", goal="", source="Side story", realm="jungle", sky=("day", "clear"), wide=3.2, **more):
        """way: stations (x, z, radius of the clearing); a radius of 0 is only a bend of the path."""
        s.id, s.way = id, list(way)
        s.rng = random.Random(number * 7 + 1)
        s.d = {"about": "Written by tools/levels (ch%d.py). See tools/levels/kit.py before changing it by hand." % chapter, "format": 1, "id": id, "name": name,
               "kicker": CHAPTER[chapter], "intro": intro, "number": number, "chapter": chapter, "source": source, "goal": goal, "seed": 100 + number, "realm": realm,
               "start": [way[0][0], way[0][1]], "trail": [], "sky": {"time": sky[0], "weather": sky[1], "changes": []}, "tasks": [], "lamps": [], "buildings": [],
               "hills": [], "rises": [], "palms": [], "trees": [], "loose": [], "traps": [], "animals": [], "allies": [], "camps": [], "hazards": [], "tides": [], "folk": [],
               "ponds": [], "stakes": [], "burning": [], "fallen": [], "hides": [], "lookouts": [], "places": [], "stones": [], "burnt": []}
        s.d.update(more)
        s.story = {"about": name, "films": {}, "cast": {}, "talks": [], "barks": [], "leaves": [], "earned": []}
        s.last = ""          # the main step before this one
        s.open_cast = {}     # who -> his newest line in the cast
        s.cards = {}
        s.kick = CHAPTER[chapter]
        s.wide = wide
        s.keep = []  # [x, z, r]: nothing is scattered here
        s.wanted, s.sprawl = [], []
        s.meadows = []  # clearings in the wild: open ground, though no path covers it
        a = None
        for w in s.way:
            if a:
                s.d["trail"].append([a[0], a[1], w[0], w[1], wide])
            if w[2]:
                s._floor(w)
            a = w

    # ------------------------------------------------------------ places
    def at(s, i, dx=0.0, dz=0.0):
        w = s.way[i]
        return [r1(w[0] + dx), r1(w[1] + dz)]

    def _floor(s, w):
        """The ground of a clearing. In a town it is a paved square. In the wild it
        is a meadow with the way through it and a few bare, trodden places, no two alike."""
        if s.d.get("paved") or s.d["realm"] in ("lanka", "bridge", "causeway", "cave"):
            s.d["trail"].append([w[0], w[1], w[0], w[1], r1(max(3.4, w[2] * 0.72))])
            return
        rng = random.Random("%s %s %s" % (s.id, w[0], w[1]))
        s.d["trail"].append([w[0], w[1], w[0], w[1], r1(rng.uniform(2.4, 3.2))])
        turn = rng.uniform(0, math.tau)
        for k in range(2 if w[2] < 7 else 3):
            a = turn + k * math.tau / 3 + rng.uniform(-0.5, 0.5)
            far = w[2] * rng.uniform(0.3, 0.6)
            r = rng.uniform(1.3, 2.3)
            x, z = w[0] + math.sin(a) * far, w[1] + math.cos(a) * far
            b = a + rng.uniform(0.8, 2.0)
            s.d["trail"].append([r1(x), r1(z), r1(x + math.sin(b) * r), r1(z + math.cos(b) * r), r1(r)])
        s.meadows.append([w[0], w[1], w[2]])

    def spur(s, i, pts, wide=2.6):
        """A side path from station i. Gives back the numbers of its stations."""
        a, out = s.way[i], []
        for p in pts:
            s.way.append(p)
            out.append(len(s.way) - 1)
            s.d["trail"].append([a[0], a[1], p[0], p[1], wide])
            if p[2]:
                s._floor(p)
            a = p
        return out

    def road(s, i, j):
        """The way on foot from station i to j, with a point about every 9 metres."""
        out = []
        step = 1 if j > i else -1
        for k in range(i, j, step):
            a, b = s.way[k], s.way[k + step]
            n = max(1, round(math.hypot(b[0] - a[0], b[1] - a[1]) / 9))
            out += [[r1(a[0] + (b[0] - a[0]) * (q + 1) / n), r1(a[1] + (b[1] - a[1]) * (q + 1) / n)] for q in range(n)]
        return out

    def around(s, i, n, r=None, turn=0.0, arc=360.0, dx=0, dz=0):
        r = r if r is not None else max(2.0, s.way[i][2] - 1.6)
        c = s.at(i, dx, dz)
        return [[r1(c[0] + r * math.sin(math.radians(turn + arc * k / n))), r1(c[1] + r * math.cos(math.radians(turn + arc * k / n)))] for k in range(n)]

    def foes(s, i, kinds, r=None, turn=30.0, walk=True):
        """"warrior scout archer" standing round station i, for a step's guards."""
        ks = kinds.split()
        out = []
        for k, p in zip(ks, s.around(i, len(ks), r if r is not None else max(2.0, s.way[i][2] * 0.6), turn)):
            g = {"kind": k, "at": p}
            if walk and k == "warrior" and len(out) % 3 == 2:
                c = s.at(i)
                g["beat"] = [p, [r1(c[0] * 2 - p[0]), r1(c[1] * 2 - p[1])]]
            out.append(g)
        return out

    def wave(s, i, kinds, r=None, turn=20.0, arc=360.0):
        ks = kinds.split()
        return [[k] + p for k, p in zip(ks, s.around(i, len(ks), r, turn, arc))]

    # ------------------------------------------------------------ steps
    def step(s, type, id, title, i, goal="", main=True, after=None, r=None, **k):
        if type in ("span", "surge"):  # nothing is built on its way
            yaw = math.radians(k["yaw"])
            for m in range(0, 58 if type == "span" and len(k["decks"]) > 2 else 40, 5):
                s.keep.append([k["at"][0] + math.sin(yaw) * m, k["at"][1] + math.cos(yaw) * m, 6])
        w = s.way[i]
        t = {"type": type, "id": id, "title": title, "kicker": s.kick, "goal": goal, "area": [w[0], w[1], r or max(5.0, w[2])], "entry": [w[0], w[1]]}
        if not goal:
            del t["goal"]
        before = s.last if after is None else after
        if before:
            t["after"] = before
        if main:
            t["main"] = True
            s.last = id
        done = k.pop("done", None)
        if done:
            t["done"] = {"title": done[0], "lore": done[1] if len(done) > 1 else ""}
        sky = k.pop("sky", None)
        if sky:
            s.d["sky"]["changes"].append({"after": id, **sky})
        t.update(k)
        if type == "gift":
            t["entry"] = [t["area"][0], r1(t["area"][1] - 2.4)]
        if "clear" not in t and type != "chase":
            t["clear"] = [[w[0], w[1], max(8.0, w[2] + 1) if type in ("fight", "defend", "line", "stand") else w[2] or 5.0]]
        if type == "line":  # the banner goes straight ahead: no tree stands on its way
            (ax, az), (bx, bz) = t["from"][:2], t["to"][:2]
            n = max(1, round(math.hypot(bx - ax, bz - az) / 5))
            t["clear"] += [[r1(ax + (bx - ax) * m / n), r1(az + (bz - az) * m / n), 4.5] for m in range(n + 1)]
        s.d["tasks"].append(t)
        return t

    def span(s, id, title, i, j, goal="Cross the broken bridge", decks=(5, 5), gaps=(7.6,), high=3.4, **k):
        """An old bridge with open parts too wide to jump, in the middle of the way from station i to j (slice/tasks/span.gd)."""
        a, b = s.way[i], s.way[j]
        long = math.hypot(b[0] - a[0], b[1] - a[1])
        ux, uz = (b[0] - a[0]) / long, (b[1] - a[1]) / long
        whole = 2 * math.ceil(high / 0.42) * 0.62 + sum(decks) + sum(gaps)
        off = max(3.0, (long - whole) / 2)
        at = [round(a[0] + ux * off, 1), round(a[1] + uz * off, 1)]
        return s.step("span", id, title, i, goal, at=at, yaw=round(math.degrees(math.atan2(ux, uz)), 1), decks=list(decks), gaps=list(gaps), high=high, **k)

    def remedy(s, id, title, i, goal="Help the healer", hurt=((-3, 2, 60), (-1.5, 4, 150), (3.5, 3, 250)), plants=(("k_neem", 6, 7, 7.5), ("k_banana", -7, -3, 2.6), ("k_banana2", -7.5, 0, 2.4)), dx=0, dz=0, **k):
        """The healer's stone, the plants of the medicine and the wounded, round station i (slice/tasks/remedy.gd)."""
        c = s.at(i, dx, dz)
        return s.step("remedy", id, title, i, goal, area=c + [5], hurt=[s.at(i, h[0], h[1]) + [h[2]] for h in hurt], plants=[[p[0]] + s.at(i, p[1], p[2]) + [p[3]] for p in plants], **k)

    def bay(s, i, dx, dz, to, half=3):
        """A bay of the sea that reaches into the land: its head by station i (+dx, dz), and out along x to `to`."""
        x, z = s.at(i, dx, dz)
        a, b = sorted([x, to])
        s.d.setdefault("channels", []).append([0, z, 0, half, a, b])

    def surge(s, id, title, i, j, goal="Go through the sea", arms=((11, 4),), off=6.0, **k):
        """Arms of the sea across the way from station i to j, that only the Ocean's gift opens (slice/tasks/surge.gd).
        arms: (metres along the way, half as wide as the bed); on each side comes 7 m of slope."""
        a, b = s.way[i], s.way[j]
        long = math.hypot(b[0] - a[0], b[1] - a[1])
        ux, uz = (b[0] - a[0]) / long, (b[1] - a[1]) / long
        yaw = round(math.degrees(math.atan2(ux, uz)), 1)
        s.d.setdefault("channels", []).extend([[round(a[0] + ux * (off + m), 1), round(a[1] + uz * (off + m), 1), yaw, half] for m, half in arms])
        return s.step("surge", id, title, i, goal, at=[round(a[0] + ux * off, 1), round(a[1] + uz * off, 1)], yaw=yaw, arms=[list(q) for q in arms], **k)

    def fight(s, id, title, i, kinds, goal, **k):
        return s.step("fight", id, title, i, goal, guards=s.foes(i, kinds), **k)

    def escort(s, id, title, i, j, goal, who, waves=(), **k):
        """waves: [(share of the way 0..1, station, "warrior scout"), ...]"""
        path = s.road(i, j)
        ws = [{"at": max(0, min(len(path) - 1, int(w[0] * len(path)))), "guards": s.wave(w[1], w[2])} for w in waves]
        p = PEOPLE[who]
        s.gone(who, "entered:" + id)
        return s.step("escort", id, title, i, goal, name=p["name"], look=p.get("look", "runner"), tint=p.get("tint", "ffffff"), at=s.at(i), path=path, waves=ws, **k)

    # ------------------------------------------------------------ people
    def _fact(s, id):
        return [("said:" + id[2:]) if id.startswith("t_") else "done:" + id] if id else []

    def gone(s, who, fact):
        if who in s.open_cast:
            s.open_cast.pop(who)["when"].append("!" + fact)

    def stand(s, who, i, dx=0.0, dz=0.0, face=None, **more):
        """From now on he stands here."""
        p = s.at(i, dx, dz)
        s.keep.append([p[0], p[1], 2.5])
        if face is None:
            face = s.way[i - 1] if i > 0 and abs(dx) + abs(dz) < 0.5 else (s.way[i] if i > 0 else s.way[0])
        yaw = round(math.degrees(math.atan2(face[0] - p[0], face[1] - p[1]))) % 360
        when = s._fact(s.last)
        if when:
            s.gone(who, when[0])
        line = {"when": when, "at": p, "yaw": yaw, **more}
        s.story["cast"].setdefault(who, []).append(line)
        s.open_cast[who] = line

    def leave(s, *who):
        """Once the newest step is done, he goes."""
        for w in who:
            s.gone(w, s._fact(s.last)[0])

    def talk(s, id, who, i, lines, title="", goal="", calls="", others=(), stay=True, main=True, dx=1.6, dz=1.6, card=None, place=True, near=0, mark=None, **k):
        """Walk up to somebody and hear him out. others: [(who, dx, dz), ...]"""
        if place:
            s.stand(who, i, dx, dz)
        for o in others:
            s.stand(o[0], i, o[1], o[2], face=(s.way[i][0], s.way[i][1]) if i else None)
        t = {"id": id, "who": who, "when": s._fact(s.last) + ["!said:" + id], "lines": [list(l) for l in lines]}
        if calls:
            t["calls"] = calls
        if card:
            t["card"] = card
        if near:
            t["near"] = near
        if mark:
            t["mark"] = mark
        s.story["talks"].append(t)
        n = PEOPLE[who]["name"].split(",")[0]
        spoken = n
        if n.split(" ")[0] in ("Vanara", "Old", "Elder", "Little", "Bear", "Keeper", "The"):  # as in slice/story.gd whom()
            spoken = "the " + n[4:] if n.startswith("The ") else "the " + n[0].lower() + n[1:]
        q = s.step("talk", "t_" + id, title or n, i, goal or "Speak with " + spoken, main=main, say=id, **k)
        if not stay:
            s.leave(who, *[o[0] for o in others])
        return q

    def bark(s, who, says, when=None, now=False):
        s.story["barks"].append({"id": "b%d" % len(s.story["barks"]), "when": when if when is not None else s._fact(s.last), "who": who, "says": says, **({"now": True} if now else {})})

    def film(s, where, *shots):
        """shots: (painting, from [x, y, size], to [x, y, size], tag, words)"""
        s.story["films"][where] = [{"picture": p, "from": a, "to": b, "tag": t, "says": w} for p, a, b, t, w in shots]

    def card(s, id, title, tag, where, text, picture, view, when=None):
        """A leaf of lore, given for the newest step (or for the facts in when)."""
        s.cards[id] = {"title": title, "tag": tag, "where": where, "picture": picture, "view": view, "text": text}
        s.story["earned"].append({"card": id, "when": when or s._fact(s.last)})

    # ------------------------------------------------------------ things
    def lamp(s, id, name, i, dx=2.4, dz=-1.0, **k):
        p = s.at(i, dx, dz)
        s.d["lamps"].append({"id": id, "name": name, "at": p, "wake": s.at(i, dx - 2.0 if dx > 0 else dx + 2.0, dz + 0.2), **k})
        s.keep.append([p[0], p[1], 3])

    def build(s, kind, i, dx, dz, yaw=0.0, size=1.0):
        p = s.at(i, dx, dz)
        s.d["buildings"].append([kind, p[0], p[1], yaw, size])
        s.keep.append([p[0], p[1], 5 * size if kind == "arch" else reach(kind, size)])

    def temples(s, *kinds):
        """Buildings that look for a free place of their own beside a station and
        face it: temples((2, "tank"), (4, "hill_shrine", 1.2)). They like to stand
        up the screen from it, where they hide nothing."""
        s.wanted += [(q + (1.0,))[:3] for q in kinds]

    def roofs(s, first, last, kinds="cac", side=1, size=0.85):
        """A row of houses from the middle of the first to the middle of the last, a leap apart,
        their porches to the left of the way (side=1) or to the right (-1). Returns the points of
        a chase over their roofs (see slice/tasks/chase.gd)."""
        n = math.hypot(last[0] - first[0], last[1] - first[1])
        u = ((last[0] - first[0]) / n, (last[1] - first[1]) / n)
        q = (u[1] * side, -u[0] * side)
        way = []
        for i, k in enumerate(kinds):
            t = n * i / (len(kinds) - 1)
            x, z = first[0] + u[0] * t, first[1] + u[1] * t
            s.d["buildings"].append(["house_" + k, r1(x), r1(z), round(math.atan2(q[0], q[1]), 2), size])
            s.keep.append([r1(x), r1(z), 4.6 * size])
            run = {"a": 2.0, "c": 2.6}[k] * size  # b has a room on its roof
            for m, e in ((1, -run), (2, run)):
                way.append([r1(x + u[0] * e + q[0] * 0.6 * size), r1(z + u[1] * e + q[1] * 0.6 * size), m])
        return way

    def street(s, i, j, half=5.4, gap=0.5, garland=2, rows=0, people=(), when=None, first=0, style="", squares=False):
        """Houses on both sides of the way from station i to j, their porches on the street,
        garlands from balcony to balcony, people in rows before them. Call it last.
        style="lanka": Ravana's dark houses, fire baskets on iron feet instead of garlands. squares: houses round every square too."""
        deep, wide = 3.3, [6.9, 5.7, 8.1]
        doors = []
        for k in range(i, j):
            a, b = s.way[k], s.way[k + 1]
            n = math.hypot(b[0] - a[0], b[1] - a[1])
            u = ((b[0] - a[0]) / n, (b[1] - a[1]) / n)
            for side in (-1, 1):
                q = (-u[1] * side, u[0] * side)
                far = half + (5.0 if q[0] + q[1] < -0.5 else 0.0)  # the camera looks from -x -z: there they leave it room
                t, kind = 1.0, (first + k + (side > 0)) % 3
                while t < n - 1:
                    w = wide[kind]
                    x, z = a[0] + u[0] * (t + w / 2) + q[0] * (far + deep), a[1] + u[1] * (t + w / 2) + q[1] * (far + deep)
                    # its corners stand clear of every way, station and house
                    spots = [(x + u[0] * dx + q[0] * dz, z + u[1] * dx + q[1] * dz) for dx in (-w / 2, 0, w / 2) for dz in (-deep, 0, deep)]
                    free = all(s.far(*c) > (-0.5 if c != spots[4] else 2.0) for c in spots) and all(math.hypot(x - h[0], z - h[1]) > h[2] + 2 for h in s.d["hills"])
                    if free:
                        s.d["buildings"].append([(style + "_" if style else "") + "house_" + "abc"[kind], r1(x), r1(z), round(math.atan2(-q[0], -q[1]), 2), 1.0])
                        s.keep.append([r1(x), r1(z), min(w, 2 * deep) / 2])
                        doors.append((k, side, t + w / 2, x - q[0] * deep, z - q[1] * deep))
                        t += w + gap
                        kind = (kind + 1) % 3
                    else:
                        t += 0.5
        if style == "lanka" or squares:
            for w in s.way[i:j + 1]:  # and round every square, their faces to it
                for m in range(48 if w[2] else 0):
                    g = math.tau * m / 48
                    q, u = (math.sin(g), math.cos(g)), (math.cos(g), -math.sin(g))
                    kind = m // 4 % 3
                    r = w[2] * 1.12 + deep + (4.0 if q[0] + q[1] < -0.5 else 0.2)
                    x, z, h = w[0] + q[0] * r, w[1] + q[1] * r, wide[kind] / 2
                    spots = [(x + u[0] * dx + q[0] * dz, z + u[1] * dx + q[1] * dz) for dx in (-h, 0, h) for dz in (-deep, 0, deep)]
                    if all(s.far(*c) > (-0.8 if c != spots[4] else 2.0) for c in spots) and all(math.hypot(x - o[0], z - o[1]) > o[2] + h - 0.3 for o in s.keep):
                        s.d["buildings"].append([(style + "_" if style else "") + "house_" + "abc"[kind], r1(x), r1(z), round(math.atan2(-q[0], -q[1]), 2), 1.0])
                        s.keep.append([r1(x), r1(z), h])
        if style == "lanka":
            s.sprawl = [w for w in s.way[i:j + 1] if w[2]]
            for n, d in enumerate(doors[::2]):
                a, b = s.way[d[0]], s.way[d[0] + 1]
                n = math.hypot(b[0] - a[0], b[1] - a[1])
                u = ((b[0] - a[0]) / n * 3.0, (b[1] - a[1]) / n * 3.0)
                q = (-u[1] * d[1] / 3.0, u[0] * d[1] / 3.0)
                s.d.setdefault("litter", []).append(["fire_basket", r1(d[3] + u[0] - q[0] * 0.9), r1(d[4] + u[1] - q[1] * 0.9), 0])
            for w in s.way[i:j + 1]:
                for g in (0.2, 1.9, 4.3) if w[2] else ():
                    x, z = w[0] + math.sin(g) * w[2] * 0.95, w[1] + math.cos(g) * w[2] * 0.95
                    if all(math.hypot(x - o[0], z - o[1]) > o[2] + 0.4 for o in s.keep):
                        s.d.setdefault("litter", []).append(["fire_basket", r1(x), r1(z), 0])
        for k in range(i, j) if style == "" and garland else ():  # from balcony to balcony
            left, right = [[d for d in doors if d[0] == k and d[1] == side] for side in (-1, 1)]
            for d in left[::max(1, garland - 1)]:
                near = min(right, key=lambda e: abs(e[2] - d[2]), default=None)
                if near and abs(near[2] - d[2]) < 9 and math.hypot(near[3] - d[3], near[4] - d[4]) < 14:
                    s.d.setdefault("garlands", []).append([r1(d[3]), 4.3, r1(d[4]), r1(near[3]), 4.3, r1(near[4])])
        for a, b in zip(doors, doors[1:]) if style == "" and garland else ():  # and along each row of houses
            if a[:2] == b[:2] and b[2] - a[2] < 9:
                s.d.setdefault("garlands", []).append([r1(a[3]), 3.9, r1(a[4]), r1(b[3]), 3.9, r1(b[4])])
        crowd, m, out = list(people), 0, []
        for k, side, t, x, z in doors:  # they stand before their doors, and look at the street
            a, b = s.way[k], s.way[k + 1]
            n = math.hypot(b[0] - a[0], b[1] - a[1])
            u = ((b[0] - a[0]) / n, (b[1] - a[1]) / n)
            q = (-u[1] * side, u[0] * side)
            out.append({"k": k, "front": [r1(x - q[0] * 2.1), r1(z - q[1] * 2.1)], "seen": q[0] + q[1] > 0})  # a spot before the door; seen: the camera sees its face
            for r in range(rows):
                off = (r - (rows - 1) / 2) * 1.7 + (0.3 if m % 2 else -0.2)
                px, pz = x + u[0] * off - q[0] * (0.7 + 0.35 * (m % 3)), z + u[1] * off - q[1] * (0.7 + 0.35 * (m % 3))
                look = crowd[m % len(crowd)]
                m += 1
                look, _, tint = look.partition(":")
                s.d["folk"].append({"at": [r1(px), r1(pz)], "yaw": round(math.degrees(math.atan2(-q[0], -q[1]))) % 360, "look": look, **({"tint": tint} if tint else {}), "clip": "Idle", "when": when or []})
        return out

    def city(s, wide=5.6):
        """Nothing but stone underfoot: every way is a street, every clearing a paved square."""
        for t in s.d["trail"]:
            t[4] = max(t[4], wide) if t[:2] != t[2:4] else r1(t[4] * 1.5)
        s.d["scatter_hills"] = False
        s.d["town"] = True
        s.d["land_look"] = {"paved": 2.0, "grass": 0.0, "slab": [0.36, 0.2, 0.15]}

    def _roofs(s, around):
        """Behind the streets of Lanka roof after roof, as far as the hills: seen when somebody
        leaps over the city."""
        if not around:
            return
        for gz in range(int(min(w[1] for w in around)) - 40, int(max(w[1] for w in around)) + 50, 8):
            for gx in range(int(min(w[0] for w in around)) - 44, int(max(w[0] for w in around)) + 46, 9):
                m = (gx * 7 + gz * 13) % 97
                x, z, kind = gx + m % 5 * 0.5 - 1, gz + m % 7 * 0.4 - 1, m % 3
                if s.far(x, z) > 7 and min(math.hypot(x - w[0], z - w[1]) - w[2] for w in around) < 36 \
                        and all(math.hypot(x - o[0], z - o[1]) > o[2] + 3.7 for o in s.keep):
                    w = min(around, key=lambda w: math.hypot(x - w[0], z - w[1]))
                    turn = round(math.atan2(w[0] - x, w[1] - z) / (math.pi / 2)) * math.pi / 2 + (m % 9 - 4) * 0.04
                    s.d["buildings"].append(["lanka_house_" + "abc"[kind], r1(x), r1(z), round(turn, 2), 1.0])
                    s.keep.append([r1(x), r1(z), [6.9, 5.7, 8.1][kind] / 2])

    def _settle(s, mid, half):
        for i, kind, size in s.wanted:
            w, r = s.way[i], reach(kind, size)
            best = None
            for k in range(36):
                a = math.tau * k / 36
                for d in range(int(w[2] + r), int(w[2] + r) + 16):
                    x, z = w[0] + math.sin(a) * d, w[1] + math.cos(a) * d
                    if abs(x - mid[0]) + r > half[0] - 4 or abs(z - mid[1]) + r > half[1] - 4 or s.far(x, z) < r + 0.6:
                        continue
                    if any(math.hypot(x - h[0], z - h[1]) < h[2] + r for h in s.d["hills"]):
                        continue
                    cost = d + (0 if math.sin(a) + math.cos(a) > -0.2 else 9 + r)
                    if best is None or cost < best[0]:
                        best = (cost, x, z)
                    break
            if best is None:
                print("   no room for", kind, "at", i, "in", s.id)
                continue
            _, x, z = best
            s.d["buildings"].append([kind, r1(x), r1(z), round(math.atan2(w[0] - x, w[1] - z), 2), size])
            s.keep.append([r1(x), r1(z), r])

    def hill(s, i, dx, dz, r, h):
        p = s.at(i, dx, dz)
        s.d["hills"].append([p[0], p[1], r, h])
        s.keep.append([p[0], p[1], r])

    def rise(s, i, h, r=22, flat=0.0, dx=0, dz=0):
        """The land swells up here, gently enough to walk. h may be less than nought: a hollow."""
        s.d["rises"].append(s.at(i, dx, dz) + [r, h] + ([flat] if flat else []))

    def coast(s, x):
        """The water's edge runs along this x, on every level by the sea; the land lies to the right of it."""
        right = max(w[0] for w in s.way) + 26
        zs = [w[1] for w in s.way]
        s.d["land"] = {"middle": [r1((x - 7 + right) / 2), r1((min(zs) + max(zs)) / 2)], "half": [r1((right - x + 7) / 2), r1((max(zs) - min(zs)) / 2 + 24)]}

    def stacks(s, *rocks):
        """Rocks that stand in the sea: (x, z, radius, metres above the water)."""
        s.d.setdefault("stacks", []).extend([list(q) for q in rocks])

    def trap(s, kind, i, dx=0, dz=0, **k):
        s.d["traps"].append({"kind": kind, "at": s.at(i, dx, dz), **k})

    def loose(s, i, kinds, r=None):
        ks = kinds.split()
        s.d["loose"] += [[k] + p for k, p in zip(ks, s.around(i, len(ks), r or max(3, s.way[i][2] - 1), 75))]

    def ally(s, who, now=True, at=None):
        l = {"who": who}
        f = s._fact(s.last)
        if f:
            l["when"] = f
        s.d["allies"].append(l)
        if f:
            s.gone(who, f[0])

    def hazard(s, kind, i, r, every, dmg=12, when=None, **k):
        s.d["hazards"].append({"kind": kind, "area": s.at(i) + [r], "every": every, "dmg": dmg, "when": when if when is not None else s._fact(s.last), **k})

    def tide(s, level, secs=20, when=None, then=None):
        """then=(level, secs): after that the water creeps on."""
        s.d["tides"].append({"when": when if when is not None else s._fact(s.last), "level": level, "secs": secs, **({"then": list(then)} if then else {})})

    def folk(s, i, looks, r=None, clip="Idle", when=None, turn=0.0, arc=360.0, **k):
        ls = looks.split()
        for l, p in zip(ls, s.around(i, len(ls), r, turn, arc)):
            l, _, who = l.partition("@")  # who he is, where a look alone does not say it
            l, _, tint = l.partition(":")
            c = s.at(i)
            s.d["folk"].append({"at": p, "yaw": round(math.degrees(math.atan2(c[0] - p[0], c[1] - p[1]))) % 360, "look": l, **({"tint": tint} if tint else {}), **({"who": who} if who else {}), "clip": clip, "when": when or [], **k})

    def scene(s, id, title, i, cast, shots, turn=0.0, dx=0, dz=0, goal="", **k):
        """A great moment played by the people themselves (slice/theatre/scene.gd)."""
        return s.step("scene", id, title, i, goal or title, cast=players(cast), shots=shots, turn=turn, at=s.at(i, dx, dz), **k)

    def epilogue(s, i, cast, shots, turn=0.0, dx=0, dz=0):
        """The same, as the very end of the level: after its boss, or its last step."""
        s.d["epilogue"] = {"at": s.at(i, dx, dz), "turn": turn, "cast": players(cast), "shots": shots}

    def boss(s, file, i, goal, lamp="", after=True, **k):
        w = s.way[i]
        s.d["boss"] = {"file": file, "at": [w[0], w[1]], "ring": k.pop("ring", 14.0), "burnt": k.pop("burnt", 15.0), "lamp": lamp, "goal": goal, **k}
        s.d["trail"].append([w[0], w[1], w[0], w[1], 13.0])
        s.last = "boss"

    def ending(s, title, says, kicker=None, quiet=False):
        s.d["ending"] = {"title": title.upper(), "text": says, "page": title, "kicker": kicker or s.d["name"], "says": says}
        if quiet:  # a death: no count of time, kills and falls under the words
            s.d["ending"]["quiet"] = True

    # ------------------------------------------------------------ laying it out
    def far(s, x, z):
        """How far a place is from every path, clearing and step."""
        best = 1e9
        for t in s.d["trail"]:
            best = min(best, dist_seg((x, z), t[:2], t[2:4]) - t[4])
        for q in s.d["tasks"]:
            for c in q.get("clear", []):
                best = min(best, math.hypot(x - c[0], z - c[1]) - c[2])
        for w in s.way:
            if w[2]:
                best = min(best, math.hypot(x - w[0], z - w[1]) - w[2] - 0.5)
        for q in s.keep + s.d["ponds"]:
            best = min(best, math.hypot(x - q[0], z - q[1]) - q[2])
        return best

    def lay(s):
        d, rng = s.d, s.rng
        if s.meadows:
            d["meadows"] = s.meadows
        xs = [w[0] for w in s.way]
        zs = [w[1] for w in s.way]
        mx, mz = (min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2
        d.setdefault("land", {"middle": [r1(mx), r1(mz)], "half": [r1(max(34, (max(xs) - min(xs)) / 2 + 26)), r1(max(34, (max(zs) - min(zs)) / 2 + 24))]})
        half, mid = d["land"]["half"], d["land"]["middle"]
        walled = d["realm"] in ("cave", "golden")
        s._settle(mid, half)
        s._roofs(s.sprawl)
        if d.get("town"):
            d["country"] = {**d.get("country", {}), "hills": 0.1}  # streets, not crags, behind the last house
        if d.pop("scatter_hills", True):
            n = 0
            for _ in range(260):
                if n >= len(s.way) + 3:
                    break
                r = rng.uniform(6, 9)
                x, z = mid[0] + rng.uniform(-1, 1) * (half[0] - 9), mid[1] + rng.uniform(-1, 1) * (half[1] - 9)
                if 1.0 < s.far(x, z) - r < 8 and all(math.hypot(x - h[0], z - h[1]) > r + h[2] + 3 for h in d["hills"]):
                    h = rng.uniform(4, 6.5)
                    d["hills"].append([r1(x), r1(z), r1(r), r1(h)])
                    if rng.random() < 0.6 and not walled:
                        d["hills"].append([r1(x + rng.uniform(-1.5, 1.5)), r1(z + rng.uniform(-1.5, 1.5)), r1(r * 0.52), r1(h * 0.75)])
                    n += 1
        if d["realm"] == "cave":  # spires and columns along the walls, low ones only where the camera looks from
            r3 = random.Random(s.id + "drip")
            stood = []
            for _ in range(900):
                x, z = mid[0] + r3.uniform(-1, 1) * half[0], mid[1] + r3.uniform(-1, 1) * half[1]
                gap = s.far(x, z)
                if not 1.3 < gap < 8 or any(math.hypot(x - q[0], z - q[1]) < 5.2 for q in stood) or any(math.hypot(x - k[0], z - k[1]) < k[2] + 2.5 for k in s.keep):
                    continue
                behind = min(s.way, key=lambda w: math.hypot(w[0] - x, w[1] - z))
                tall = (x - behind[0]) + (z - behind[1]) > 3 and gap > 3
                stood.append((x, z))
                d["buildings"].append(["cave_column" if tall and r3.random() < .5 else "dripstone", r1(x), r1(z), round(r3.uniform(0, 6.28), 2), round(r3.uniform(.8, 1.25) if tall else r3.uniform(.5, .75), 2)])
        if d["realm"] == "field": # the war has been here already
            r2 = random.Random(s.id)
            litter = d.get("litter", [])
            placed = len(litter)
            bag = ["arrows", "arrows", "chariot", "black_banner", "arrows", "wreck", "fire", "banner"]
            for _ in range(500):
                if len(litter) >= placed + 5 * len(s.way):
                    break
                w = r2.choice(s.way)
                a, r = r2.uniform(0, math.tau), r2.uniform(3.5, (w[2] or 4) + 7)
                x, z = w[0] + math.sin(a) * r, w[1] + math.cos(a) * r
                kind = bag[(len(litter) - placed) % len(bag)]
                if any(off_line((x, z), m["at"], m.get("to", m["at"])) < m["wide"] + 1.5 for m in d.get("mounts", [])): # nothing sticks out of a rock face
                    continue
                if s.far(x, z) < (-99 if kind == "arrows" else -1.5) or any(math.hypot(x - q[1], z - q[2]) < 4.5 for q in litter):
                    continue
                if any(math.hypot(x - h[0], z - h[1]) < h[2] + 1 for h in d["hills"]) or any(math.hypot(x - k[0], z - k[1]) < k[2] + 0.8 for k in s.keep):
                    continue
                litter.append([kind, r1(x), r1(z), r2.randrange(360)])
            d["litter"] = litter
        kinds = LIFE.get(d["realm"], [])
        got = 0
        for _ in range(200):
            if got >= len(kinds) * 1.6 or not kinds:
                break
            x, z = mid[0] + rng.uniform(-1, 1) * (half[0] - 10), mid[1] + rng.uniform(-1, 1) * (half[1] - 10)
            if 0.5 < s.far(x, z) < 9 and all(math.hypot(x - h[0], z - h[1]) > h[2] for h in d["hills"] + getattr(s, "no_life", [])):
                d["animals"].append({"kind": kinds[got % len(kinds)], "at": [r1(x), r1(z)]})
                got += 1
        if kinds:
            for k, w in enumerate(s.way[1::2]):
                d["animals"].append({"kind": ["kite", "myna"][k % 2], "at": [w[0], w[1]], "up": -1})
        palms = {"shore": 16, "isle": 14, "garden": 8, "jungle": 6, "lanka": 10, "golden": 5}.get(d["realm"], 0)
        for _ in range(300):
            if len(d["palms"]) >= palms:
                break
            w = rng.choice(s.way)
            x, z = w[0] + rng.uniform(-14, 14), w[1] + rng.uniform(-14, 14)
            if 0.8 < s.far(x, z) < 5 and all(math.hypot(x - h[0], z - h[1]) > h[2] for h in d["hills"]) and all(math.hypot(x - p[0], z - p[1]) > 4 for p in d["palms"]):
                d["palms"].append([r1(x), r1(z)])
        if "country" not in d and not walled:
            d["country"] = {"hills": 1, "places": FAR[d["chapter"]]}
        if not d["places"]:
            d["places"] = [{"id": "start", "name": "The start", "what": d["intro"]}] 

    def write(s):
        s.lay()
        s.d["story"] = s.id
        for q in s.story["talks"]:
            for l in q["lines"]:
                assert l[0] == "?" or l[0] == "angada" or l[0] in PEOPLE, (s.id, l[0])
        for k in [k for k, v in s.d.items() if v in ([], {}) and k not in ("camps", "country")]:
            del s.d[k]
        s.story = {k: v for k, v in s.story.items() if v}
        if "earned" in s.story and not s.story["earned"]:
            del s.story["earned"]
        dump(os.path.join(ROOT, "levels", s.id + ".json"), s.d)
        dump(os.path.join(ROOT, "stories", s.id + ".json"), s.story)


def pretty(v, tab=0):
    one = json.dumps(v, ensure_ascii=False)
    if len(one) + tab * 4 < 150 or not isinstance(v, (dict, list)):
        return one
    pad = "\t" * (tab + 1)
    if isinstance(v, dict):
        body = [pad + json.dumps(k) + ": " + pretty(x, tab + 1) for k, x in v.items()]
        return "{\n" + ",\n".join(body) + "\n" + "\t" * tab + "}"
    return "[\n" + ",\n".join(pad + pretty(x, tab + 1) for x in v) + "\n" + "\t" * tab + "]"


def dump(path, v):
    with open(path, "w") as f:
        f.write(pretty(v) + "\n")


PEOPLE = json.load(open(os.path.join(ROOT, "stories", "people.json")))
LEVELS = []


def level(f):
    """Marks a function that builds one level and gives it back."""
    LEVELS.append(f)
    return f

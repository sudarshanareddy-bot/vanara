"""Shared by the three levels of The Golden Cave. Places are written as the player sees them: u to the right of the
picture, v up the picture (away from the camera), in metres; p() turns them into the x, z of a level's file."""
import json, math, os

S = math.sqrt(0.5)
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "slice")
TURN = -135.0  # a room whose half sizes are given along u and v
FACE = 225.0   # looks towards the camera (down the picture)
AWAY = 45.0
RIGHT = -45.0  # looks to the right of the picture; for doors a way to the right goes through
LEFT = 135.0


def p(u, v):
    return [round((v - u) * S, 2), round((v + u) * S, 2)]


def room(u, v, hu, hv, y):
    return [*p(u, v), hu, hv, TURN, y]


def round_(u, v, r, y):
    return [*p(u, v), r, 0, 0, y]


def way(*pts):
    """(u, v, height, half width) ..."""
    return [[*p(a[0], a[1]), a[2], a[3] if len(a) > 3 else 2.6] for a in pts]


def row(u0, v0, u1, v1, high, deep=14.0, gap=2.45):
    return {"from": p(u0, v0), "to": p(u1, v1), "high": high, "deep": deep, "gap": gap}


def item(k, u, v, turn=FACE, **more):
    return {"k": k, "at": p(u, v), "turn": turn, **more}


def kerbs(u, v, hu, hv, high=0.12, sides="lr", down=16.0):
    """Carved edges along a shaft: l and r are its left and right side, f and n far and near."""
    e = 0.88
    out = []
    ends = {"l": ((u - hu - e, v - hv), (u - hu - e, v + hv)), "r": ((u + hu + e, v - hv), (u + hu + e, v + hv)),
            "f": ((u - hu, v + hv + e), (u + hu, v + hv + e)), "n": ((u - hu, v - hv - e), (u + hu, v - hv - e))}
    for s in sides:
        a, b = ends[s]
        out.append({"k": "kerb", "at": p(*a), "to": p(*b), "high": high, "wide": 1.8, "down": down})
    return out


def land(points, past=16):
    xs = [p(u, v)[0] for u, v in points]
    zs = [p(u, v)[1] for u, v in points]
    return {"middle": [round((min(xs) + max(xs)) / 2), round((min(zs) + max(zs)) / 2)],
            "half": [round((max(xs) - min(xs)) / 2 + past), round((max(zs) - min(zs)) / 2 + past)]}


def write(d):
    base = {"about": "Written by tools/levels/rework/%s.py; change it there." % d["id"], "format": 1, "number": 0, "chapter": 6,
            "kicker": "The Golden Cave", "camps": [], "lamps": [], "tasks": []}
    base.update(d)
    path = os.path.join(ROOT, "levels", base["id"] + ".json")
    json.dump(base, open(path, "w"), indent=1, ensure_ascii=False)
    print(base["id"], len(base["tasks"]), "steps")

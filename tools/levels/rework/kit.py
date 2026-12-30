"""What every recipe of the reworked levels shares. from kit import *; see forbidden_hill.py for a whole level.
A way is a list of [x, z, metres above the plain, half its width]."""
import json, math, os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")


def along(way, step):
    """Points every step metres: x, z, direction x, direction z, half width."""
    out, left = [], 0.0
    for a, b in zip(way, way[1:]):
        n = math.dist(a[:2], b[:2])
        while left < n:
            k = left / n
            wa, wb = (a[3] if len(a) > 3 else 3), (b[3] if len(b) > 3 else 3)
            out.append((a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, (b[0] - a[0]) / n, (b[1] - a[1]) / n, wa + (wb - wa) * k))
            left += step
        left -= n
    return out


def trail(*ways, half=1.8):
    """The trodden path that the ways show: nothing grows on it."""
    return [[a[0], a[1], b[0], b[1], half] for w in ways for a, b in zip(w, w[1:])]


def tree_road(way, step=8.5, kinds=("k_mango", "k_peepal", "k_mango", "k_banyan"), out=0.55, most=5.0, tall=(8.0, 10.5)):
    """Trees left and right of a way in turn, each within a leap of the last (12 m from crown to crown)."""
    r = []
    for i, (x, z, dx, dz, w) in enumerate(along(way, step)):
        s = (1 if i % 2 else -1) * min(w * out, most)
        r.append([kinds[i % len(kinds)], round(x - dz * s, 1), round(z + dx * s, 1), tall[0] + (i * 7 % 5) / 4 * (tall[1] - tall[0])])
    return r


def ring(kind, x, z, r, n, tall, turn=0.2):
    """Trees round a place, for a camp that is looked down into."""
    return [[kind, round(x + r * math.cos(i * math.tau / n + turn), 1), round(z + r * math.sin(i * math.tau / n + turn), 1), tall] for i in range(n)]


def away(trees, places, r):
    """Without those that stand nearer than r to one of the places [x, z]."""
    return [t for t in trees if all(math.dist(t[1:3], p[:2]) > r for p in places)]


def leaps(trees, far=11.5):
    """Prints crowns that no other crown is in reach of."""
    for t in trees:
        if not any(t is not o and math.dist(t[1:3], o[1:3]) < far for o in trees):
            print("alone:", t)


def staged(name, id, title, goal, area, at, turn, **more):
    """A step that plays a scene of tools/stage/ch*.py (slice/stories/scenes/<name>.json) at that place of the level, its +z turned by so many degrees."""
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../slice/stories/scenes", name + ".json")) as f:
        s = json.load(f)
    return {"type": "scene", "id": id, "title": title, "goal": goal, "area": area, "main": True, **{k: v for k, v in s.items() if k != "about"}, "at": at, "turn": turn, **more}


def write(d, story=None):
    d.setdefault("format", 1)
    json.dump(d, open(os.path.join(ROOT, "slice/levels", d["id"] + ".json"), "w"), indent=1, ensure_ascii=False)
    if story is not None:
        d["story"] = d["id"]
        json.dump(d, open(os.path.join(ROOT, "slice/levels", d["id"] + ".json"), "w"), indent=1, ensure_ascii=False)
        json.dump(story, open(os.path.join(ROOT, "slice/stories", d["id"] + ".json"), "w"), indent=1, ensure_ascii=False)

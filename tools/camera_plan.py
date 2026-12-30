## Lists, for every level, how often its camera areas turn the picture: from the usual direction (45) or from the area beside it.
## `python3 tools/camera_plan.py [level id ...]`; `--strict` exits 1 when a named level breaks the rules of docs/MAKING-LEVELS.md, "A calm camera".
import glob, json, math, os, sys

USUAL, SAME, NEAR = 45.0, 20.0, 12.0  # degrees that still count as the same direction; metres between two areas that count as neighbours


def diff(a, b): return abs((a - b + 180) % 360 - 180)


def reach(v): return math.hypot(v["half"][0], v["half"][1])


def gap(a, b):
    """Roughly how far apart two areas lie: each as a rectangle turned by its yaw, tested by the corners of the one against the other."""
    def corners(v):
        y = math.radians(v.get("yaw", 45)); ax, az = math.sin(y), math.cos(y); rx, rz = az, -ax
        return [(v["at"][0] + rx * i * v["half"][0] + ax * j * v["half"][1], v["at"][1] + rz * i * v["half"][0] + az * j * v["half"][1]) for i in (-1, 0, 1) for j in (-1, 0, 1)]
    def out(v, p):
        y = math.radians(v.get("yaw", 45)); ax, az = math.sin(y), math.cos(y); rx, rz = az, -ax
        dx, dz = p[0] - v["at"][0], p[1] - v["at"][1]
        return math.hypot(max(abs(dx * rx + dz * rz) - v["half"][0], 0), max(abs(dx * ax + dz * az) - v["half"][1], 0))
    return min(min(out(b, p) for p in corners(a)), min(out(a, p) for p in corners(b)))


def look(path):
    d = json.load(open(path)); views = d.get("views", [])
    if not views:
        return None
    yaws = sorted({round(v.get("yaw", 45)) % 360 for v in views})
    off = [v for v in views if diff(v.get("yaw", 45), USUAL) > SAME]
    pairs = [(a, b) for i, a in enumerate(views) for b in views[i + 1:] if gap(a, b) < NEAR and diff(a.get("yaw", 45), b.get("yaw", 45)) > SAME]
    lone = [v for v in off if all(gap(v, w) >= NEAR or w is v for w in views)]  # reached only through the usual picture
    return {"id": d.get("id", os.path.basename(path)[:-5]), "areas": len(views), "yaws": yaws, "off": len(off), "pairs": len(pairs), "big": max([diff(v.get("yaw", 45), USUAL) for v in views] + [0])}


if __name__ == "__main__":
    want = [a for a in sys.argv[1:] if not a.startswith("--")]
    root = os.path.join(os.path.dirname(__file__), "..", "slice", "levels")
    bad = 0
    print("level                      areas  directions          not the usual  neighbours that differ  biggest turn")
    for p in sorted(glob.glob(os.path.join(root, "*.json"))):
        r = look(p)
        if r is None or want and r["id"] not in want:
            continue
        broke = r["pairs"] > 0 or r["off"] > 1 or r["big"] > 100
        bad += broke and bool(want)
        print("%-26s %5d  %-19s %13d %23d %13d%s" % (r["id"][:26], r["areas"], " ".join(map(str, r["yaws"]))[:19], r["off"], r["pairs"], r["big"], "  <-- look at it" if broke else ""))
    sys.exit(1 if bad and "--strict" in sys.argv else 0)

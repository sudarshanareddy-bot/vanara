## Can Angada wake a sun stone without the mirrors? Sends Surya's light (the rules of slice/gifts/powers.gd, seen from
## above) from everywhere he can stand, in every direction, and prints the fewest mirrors that must be turned.
##   python3 tools/builder_levels/light_check.py
import math
import numpy as np
from house_of_the_sun import level, ROOMS

P = level["pieces"]
at_eye = [b for b in P if b["kind"] == "block" and b["up"] < 1.35 < b["up"] + b["high"]]   # stops light
at_body = [b for b in P if b["kind"] == "block" and b["up"] < 1.4 and b["up"] + b["high"] > 0.55]  # stops him
edges = lambda bs, m=0.0: np.array([[b["at"][0] - b["wide"] / 2 - m, b["at"][1] - b["deep"] / 2 - m, b["at"][0] + b["wide"] / 2 + m, b["at"][1] + b["deep"] / 2 + m] for b in bs])
EYE, BODY = edges(at_eye), edges(at_body, 0.36)
MIR = {p["id"]: p for p in P if p["kind"] == "mirror"}
SUN = {p["id"]: p for p in P if p["kind"] == "sunstone"}
STEP = 0.25


def solid(p):
    return ((p[:, None, 0] > EYE[None, :, 0]) & (p[:, None, 0] < EYE[None, :, 2]) & (p[:, None, 1] > EYE[None, :, 1]) & (p[:, None, 1] < EYE[None, :, 3])).any(1)


def run(o, d, far, yaws, ids, last):
    """One stretch of light for many rays: where it ends, and which mirror or stone it met."""
    n = len(o)
    best, who = np.full(n, np.inf), np.full(n, -1)
    for k, i in enumerate(ids):
        q = np.array((MIR.get(i) or SUN[i])["at"], float)
        to = q - o
        along = (to * d).sum(1)
        off = np.linalg.norm(to - d * along[:, None], axis=1)
        ok = (off < (0.7 if i in SUN else 0.85)) & (along >= 0.6) & (along <= np.minimum(far + 0.8, best)) & (last != k)
        best[ok], who[ok] = along[ok], k
    aim = np.where(who >= 0, best, far)
    alive, pos = np.ones(n, bool), o.copy()
    for s in range(1, int(22 / STEP) + 2):
        go = alive & (s <= (aim / STEP).astype(int))
        if not go.any():
            break
        q = o[go] + d[go] * s * STEP
        hit = solid(q)
        ix = np.where(go)[0]
        pos[ix[~hit]] = q[~hit]
        alive[ix[hit]] = False
    reached = alive | (np.linalg.norm(pos - o, axis=1) >= aim - 0.3)
    return pos, np.where(reached, who, -1)


def follow(o, d, last, far, yaws, start, ids, left, found):
    """Goes with the light from mirror to mirror; where it meets one not yet set, all eight ways are tried."""
    pos, who = run(o, d, far, yaws, ids, last)
    turned = sum(yaws[m] != start[m] for m in yaws)
    for k, i in enumerate(ids):
        w = who == k
        if i in SUN:
            if w.any() and turned < found.get(i, (99,))[0]:
                found[i] = (turned, {m: round((yaws[m] - start[m]) / 45) for m in yaws})
            continue
        if not w.any() or left == 0:
            continue
        for t in ([None] if i in yaws else range(8)):
            now = yaws if t is None else {**yaws, i: start[i] + 45 * t}
            a = math.radians(now[i])
            n = int(w.sum())
            follow(pos[w], np.tile([[math.sin(a), math.cos(a)]], (n, 1)), np.full(n, k), np.full(n, 22.0), now, start, ids, left - 1, found)


def stand(z0, z1, grid=0.5):
    p = np.array([(x, z) for x in np.arange(-21, 21, grid) for z in np.arange(z0, z1, grid)])
    inside = ((p[:, None, 0] > BODY[None, :, 0]) & (p[:, None, 0] < BODY[None, :, 2]) & (p[:, None, 1] > BODY[None, :, 1]) & (p[:, None, 1] < BODY[None, :, 3])).any(1)
    return p[~inside]


if __name__ == "__main__":
    A = np.radians(np.arange(0, 360, 2.0))
    for name, z0, z1, mirrors, stones in [("hall of mirrors", 58, 84, ["m1", "m2"], ["sun1"]), ("great hall", 106, 137, ["m3", "m4", "m5", "m6", "m7"], ["sun2", "sun3"])]:
        ids = mirrors + stones
        p = stand(z0, z1)
        for q in ROOMS: # no window lets him in
            p = p[~((p[:, 0] > q[0] - 0.36) & (p[:, 0] < q[2] + 0.36) & (p[:, 1] > q[1] - 0.36) & (p[:, 1] < q[3] + 0.36))]
        o = np.repeat(p, len(A), 0)
        d = np.tile(np.stack([np.sin(A), np.cos(A)], 1), (len(p), 1))
        # only light that comes near a mirror or a stone matters: found once, whatever way the mirrors face
        _, who = run(o, d, np.full(len(o), 17.0), {}, ids, np.full(len(o), -1))
        o, d = o[who >= 0], d[who >= 0]
        first = {ids[w] for w in who if w >= 0}
        start = {m: MIR[m]["yaw"] for m in mirrors}
        found = {}
        n = len(o)
        follow(o, d, np.full(n, -1), np.full(n, 17.0), {}, start, ids, 5, found)
        print(name, "| places", len(p), "| his own light first meets", sorted(first), "| fewest mirrors to turn, and how often each:", found)

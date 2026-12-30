"""Draws the sheet of carved stone bands that every ornate building is dressed with (slice/ornate.gd).

python3 tools/look/carve_sheet.py [out folder]     needs numpy, pillow, scipy

One picture is 4 m wide and 4 m high; every band runs on without a seam from its right end to its left.
Writes carved_n.png (bumps) and carved_h.png (red: how deep the shade lies in it, green: height, blue: holes one
looks through). The stone itself is laid on by slice/ornate.gdshader. Names and places of the bands: BANDS below.
"""
import math, os, sys
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image
from scipy.interpolate import CubicSpline
from scipy.ndimage import gaussian_filter

M = 4.0
PX = 1536 if "quick" in sys.argv else 3072  # "quick": half as fine, to look at
OUT = 2048
K = PX / M
BANDS = [("figures", 1.00), ("elephants", .50), ("geese", .28), ("vine", .40), ("kudu", .50), ("petals", .28),
         ("diamonds", .32), ("jali", .42), ("beads", .10), ("dentils", .12), ("plain", .08)]
H = np.zeros((PX, PX), np.float32)      # metres above the ground of the band
HOLE = np.zeros((PX, PX), np.float32)


def grid(w, h):
    nx, ny = int(round(w * K)), int(math.ceil(h * K)) + 1
    x, y = np.meshgrid((np.arange(nx) + .5) / K, (np.arange(ny) + .5) / K)
    return x, h - y  # y upwards


def seg(x, y, a, b, r0, r1=None, deep=None):
    """A rounded limb from a to b: its height."""
    r1 = r0 if r1 is None else r1
    dx, dy = b[0] - a[0], b[1] - a[1]
    l2 = dx * dx + dy * dy + 1e-9
    t = np.clip(((x - a[0]) * dx + (y - a[1]) * dy) / l2, 0, 1)
    d2 = (x - a[0] - t * dx) ** 2 + (y - a[1] - t * dy) ** 2
    r = r0 + (r1 - r0) * t
    k = 1.0 if deep is None else deep / max(r0, r1)
    return np.sqrt(np.maximum(r * r - d2, 0)) * k


def egg(x, y, cx, cy, rx, ry, deep, turn=0.0):
    c, s = math.cos(turn), math.sin(turn)
    u, v = (x - cx) * c + (y - cy) * s, -(x - cx) * s + (y - cy) * c
    return np.sqrt(np.maximum(1 - (u / rx) ** 2 - (v / ry) ** 2, 0)) * deep


def path(x, y, pts, r0, r1, deep=None):
    h = np.zeros_like(x)
    n = len(pts) - 1
    for i in range(n):
        a, b = r0 + (r1 - r0) * i / n, r0 + (r1 - r0) * (i + 1) / n
        h = np.maximum(h, seg(x, y, pts[i], pts[i + 1], a, b, None if deep is None else deep * max(a, b) / r0))
    return h


def curve(pts, n=18):
    t = np.linspace(0, len(pts) - 1, n)
    return list(zip(CubicSpline(range(len(pts)), [p[0] for p in pts])(t), CubicSpline(range(len(pts)), [p[1] for p in pts])(t)))


def blend(*hs, k=.006):
    """The higher one, their seam a little softened."""
    h = hs[0]
    for g in hs[1:]:
        d = np.clip(.5 + .5 * (h - g) / k, 0, 1)
        h = (g * (1 - d) + h * d + k * d * (1 - d)) * ((h > 0) | (g > 0))
    return h


def rims(x, y, h, w=.018, deep=.03):
    e = np.minimum(y, h - y)
    return np.where(e < w, deep * np.sqrt(np.clip(1 - ((e - w / 2) / (w / 2)) ** 2, 0, 1)) + .012, 0)


# ------------------------------------------------------------------ the bands
POSES = [  # hip sway, left hand, right hand, left knee out, right knee out
    (.030, (-.150, .50), (.135, .74), -.02, .055), (-.028, (-.130, .77), (.145, .47), -.06, .02),
    (.020, (-.060, .60), (.060, .60), -.015, .015), (-.034, (-.165, .66), (.150, .66), -.075, .075),
    (.032, (-.120, .40), (.150, .80), -.015, .070)]


def figure(x, y, p):
    """A heavenly dancer or attendant: long pleated cloth, one hip out, hands as in a dance."""
    sway, lh, rh, _, _ = p
    y = y - .115
    k = np.clip(y / .37, 0, 1)
    side = 1 if sway > 0 else -1
    mid = sway * np.sin(k * 1.9) * 1.15 - sway * .55 * (1 - k)
    half = np.interp(k, [0, .10, .45, .78, 1], [.078, .070, .056, .066, .052])
    u = (x - mid) / half
    cloth = np.sqrt(np.clip(1 - u * u, 0, 1)) * np.interp(k, [0, .8, 1], [.040, .058, .046])
    pleat = np.sin((u * 7 + side * (1 - k) * 1.5)) * .5 + .5
    cloth = cloth * (.80 + .20 * pleat ** .6) * (y > .022) * (y < .372)
    split = np.clip(1 - ((u - side * .15 * (1 - k)) / .13) ** 2, 0, 1) * (k < .62)
    cloth -= split * .016 * (cloth > .02)
    hem = np.clip(1 - ((y - .032 - .008 * np.abs(np.sin(u * 5))) / .009) ** 2, 0, 1) ** .5 * .052 * (np.abs(u) < 1)
    feet = np.maximum(egg(x, y, mid.mean() - .034 - sway * .5, .012, .030, .013, .034), egg(x, y, mid.mean() + .036 - sway * .5, .012, .030, .013, .034))
    hx, cx, nx = sway * 1.08, -sway * .35, -sway * .15
    trunk = blend(egg(x, y, hx, .372, .064, .040, .052), egg(x, y, (hx + cx) / 2, .440, .041, .060, .044),
                  egg(x, y, cx, .515, .060, .052, .054), egg(x, y, cx, .562, .078, .026, .040), seg(x, y, (cx, .57), (nx, .635), .021, .018), k=.030)
    limbs = []
    for s, h in ((-1, lh), (1, rh)):
        sh = (cx + s * .070, .562)
        el = ((sh[0] + h[0]) / 2 + s * .040, (sh[1] + h[1]) / 2 - .040)
        limbs.append(blend(seg(x, y, sh, el, .021, .016, .036), seg(x, y, el, h, .0165, .010, .032), k=.012))
        limbs.append(egg(x, y, h[0] + s * .006, h[1] + .014, .012, .022, .030, -s * .4))
        limbs.append(egg(x, y, (sh[0] * .55 + el[0] * .45), (sh[1] * .55 + el[1] * .45), .025, .009, .044))
    scarf = np.maximum.reduce([path(x, y, [(cx + s * .085, .50), (cx + s * .125, .38), (cx + s * .105, .26), (cx + s * .135, .15), (cx + s * .118, .07)], .013, .017, .018) for s in (-1, 1)])
    head = blend(egg(x, y, nx, .668, .031, .040, .050), egg(x, y, nx, .640, .017, .015, .044), k=.01)
    face = np.maximum.reduce([egg(x, y, nx - .012, .672, .008, .0035, .054), egg(x, y, nx + .012, .672, .008, .0035, .054), egg(x, y, nx, .662, .0045, .013, .056), egg(x, y, nx, .646, .009, .004, .053)])
    rings = np.maximum(egg(x, y, nx - .036, .652, .011, .016, .040), egg(x, y, nx + .036, .652, .011, .016, .040))
    crown = np.maximum.reduce([egg(x, y, nx, .700, .038, .012, .054), egg(x, y, nx, .722, .031, .018, .050), egg(x, y, nx, .748, .024, .017, .045), egg(x, y, nx, .771, .016, .015, .038), egg(x, y, nx, .792, .006, .016, .028)])
    r = np.hypot(x - nx, y - .690)
    a = np.arctan2(y - .690, x - nx)
    halo = np.where(r < .088, .010, 0) + np.clip(1 - ((r - .092) / .011) ** 2, 0, 1) ** .5 * (.012 + .006 * np.sign(np.sin(a * 16)))
    belt = np.maximum.reduce([egg(x, y, hx + i * .0165, .362 - .010 * math.cos(i * .42), .0095, .0095, .070 - abs(i) * .005) for i in range(-3, 4)])
    drop = np.maximum.reduce([path(x, y, [(hx + i * .030, .350), (hx + i * .034, .318), (hx + (i + 1) * .030 - .015, .305)], .005, .004, .062) for i in (-1, 0, 1)])
    neck = np.maximum.reduce([egg(x, y, cx * .5 + nx * .5 + i * .0125, .590 - .020 * math.cos(i * .42), .0072, .0072, .058) for i in range(-3, 4)] + [egg(x, y, cx, .545, .009, .012, .064)])
    return np.maximum.reduce([halo, scarf, feet, cloth, hem, trunk, *limbs, head, face, rings, crown, belt, drop, neck])


def figures(w, h):
    x, y = grid(w, h)
    cell = w / 5
    out = np.zeros_like(x)
    for i in range(5):
        cx = (i + .5) * cell
        u = x - cx
        m = np.abs(u) < cell / 2
        a = np.zeros_like(x)
        # two slim pillars, a cusped arch over them, a foot of lotus
        for s in (-1, 1):
            p = s * .30
            a = np.maximum(a, np.where((np.abs(u - p) < .030) & (y > .10) & (y < .74), .050 * np.sqrt(np.clip(1 - ((u - p) / .031) ** 2, 0, 1)) * (1 + .15 * np.sign(np.sin(y * 90))), 0))
            for yy, r in ((.10, .050), (.42, .042), (.70, .046), (.745, .058)):
                a = np.maximum(a, np.where(np.abs(u - p) < r, .062 * np.sqrt(np.clip(1 - ((y - yy) / .022) ** 2, 0, 1)), 0))
        ang = np.arctan2(y - .74, u)
        r = np.hypot(u / 1.0, (y - .74) / .72)
        cusp = .275 + .012 * np.abs(np.sin(ang * 4.5))
        band = np.clip(1 - ((r - cusp - .025) / .028) ** 2, 0, 1)
        a = np.maximum(a, np.where(y > .74, np.sqrt(band) * .058, 0))
        flame = np.clip(1 - ((r - .345) / (.022 + .012 * np.sin(ang * 22))) ** 2, 0, 1)
        a = np.maximum(a, np.where(y > .75, np.sqrt(flame) * .040, 0))
        a = np.maximum(a, egg(u, y, 0, .955, .032, .030, .060))
        inside = (np.abs(u) < .275) & (y > .10) & ((y < .74) | (r < cusp))
        a = np.where(inside & (a < .02), 0, np.where(a > 0, a, .034))
        a = np.where(y < .10, .045 + .018 * np.abs(np.sin(u * 40)) * (y > .035), a)
        a = np.where(inside, np.maximum(a, figure(u, y, POSES[i]) * 1.15), a)
        out = np.where(m, a, out)
    return out


def elephants(w, h):
    x, y = grid(w, h)
    out = np.full_like(x, 0)
    cell = w / 6
    for i in range(6):
        for wrap in (-w, 0, w):
            u = x - (i + .5) * cell - wrap
            if np.abs(u).min() > cell * .7: continue
            st = .035 if i % 2 else -.02
            body = blend(egg(u, y, -.05, .245, .175, .118, .070), egg(u, y, .125, .285, .080, .085, .075), k=.02)
            legs = [seg(u, y, (lx, .20), (lx + st * s, .055), .043, .036, .05) for lx, s in ((-.165, 1), (-.085, -1), (.035, 1), (.105, -1))]
            up = i % 3 == 1
            trunk = path(u, y, curve([(.185, .275), (.232, .21), (.238, .13), (.215, .075), (.185, .07)] if not up else [(.185, .27), (.245, .245), (.268, .30), (.255, .365), (.225, .385)]), .034, .013)
            ear = egg(u, y, .085, .275, .048, .066, .088, .25)
            tusk = path(u, y, [(.180, .235), (.225, .205), (.262, .215)], .011, .005, .05)
            tail = path(u, y, [(-.222, .27), (-.245, .20), (-.238, .13)], .011, .007)
            cloth = np.where((np.abs(u + .055) < .072) & (y > .19) & (y < .37), body + .012 + .004 * np.sign(np.sin(u * 160)) * np.sign(np.sin(y * 160)), 0) * (body > 0)
            man = blend(egg(u, y, -.03, .405, .030, .042, .05), egg(u, y, -.03, .455, .018, .020, .045), seg(u, y, (-.03, .415), (.055, .385), .012, .010), k=.008)
            out = np.maximum(out, np.maximum.reduce([body, *legs, trunk, ear, tusk, tail, cloth, man]))
    return np.maximum(out, rims(x, y, h))


def geese(w, h):
    x, y = grid(w, h)
    out = np.zeros_like(x)
    n = 13
    for i in range(n):
        for wrap in (-w, 0, w):
            u = x - (i + .5) * w / n - wrap
            if np.abs(u).min() > .25: continue
            body = egg(u, y, -.01, .115, .085, .045, .045, -.15)
            neck = path(u, y, [(.055, .125), (.085, .160), (.065, .195), (.080, .215)], .018, .013)
            head = np.maximum(egg(u, y, .088, .218, .020, .016, .030), seg(u, y, (.10, .216), (.125, .207), .007, .003))
            wing = np.maximum.reduce([egg(u, y, -.025 - k * .016, .125 + k * .006, .052 - k * .006, .022, .058 - k * .005, -.35) for k in range(3)])
            tail = np.maximum.reduce([path(u, y, [(-.075, .125), (-.105, .150 + k * .022), (-.095 + k * .010, .180 + k * .020)], .010, .006) for k in range(3)])
            legs = np.maximum(seg(u, y, (.0, .08), (.012, .035), .008), seg(u, y, (-.03, .08), (-.035, .035), .008))
            out = np.maximum.reduce([out, body, neck, head, wing, tail, legs])
    return np.maximum(out, rims(x, y, h))


def vine(w, h):
    x, y = grid(w, h)
    n = 8
    per = w / n * 2
    mid = h / 2
    line = mid + .085 * np.sin(x / per * math.tau)
    slope = np.sqrt(1 + (.085 * math.tau / per * np.cos(x / per * math.tau)) ** 2)
    out = np.sqrt(np.maximum(.016 ** 2 - ((y - line) / slope) ** 2, 0)) * 1.8
    for i in range(n):
        s = 1 if i % 2 else -1
        for wrap in (-w, 0, w):
            u = x - (i + .5) * w / n - wrap
            if np.abs(u).min() > .4: continue
            cy = mid + s * .040
            if abs(s) and True:
                v = (y - cy) * s
                pts = [(.02 + .125 * math.cos(a) * (1 - a / 9.5), .125 * math.sin(a) * (1 - a / 9.5)) for a in np.linspace(-2.6, 5.2, 26)]
                out = np.maximum(out, path(u, v, pts, .013, .009, .026))
                for k in range(8):
                    a = math.tau * k / 8
                    out = np.maximum(out, egg(u, v, .02 + .034 * math.cos(a), .034 * math.sin(a), .024, .013, .032, a))
                out = np.maximum(out, egg(u, v, .02, 0, .016, .016, .044))
                for k in range(13):  # leaves on the outer side of the coil
                    a = -2.5 + k * .47
                    r = .138 * (1 - max(a, 0) / 22)
                    out = np.maximum(out, egg(u, v, .02 + (r + .018) * math.cos(a), (r + .020) * math.sin(a), .030, .016, .026, a + .7))
                for side in (-1, 1):  # and a full one where the stem swings away
                    for q in (-.5, 0, .5):
                        out = np.maximum(out, egg(u, v, side * .20 + q * .05, -.118 + .02 * abs(q), .036, .017, .026, 1.57 + q * 1.3))
    out *= (y > .02) & (y < h - .02)
    return np.maximum(out, rims(x, y, h, .016))


def kudu(w, h):
    x, y = grid(w, h)
    out = np.full_like(x, .010)
    n = 6
    for i in range(n):
        for wrap in (-w, 0, w):
            u = x - (i + .5) * w / n - wrap
            if np.abs(u).min() > .4: continue
            r, a = np.hypot(u, y - .225), np.arctan2(y - .225, u)
            open_ = (r < .125)
            horse = np.clip(1 - ((r - .152) / .030) ** 2, 0, 1) ** .5 * .070 * ((y > .115))
            curls = np.clip(1 - ((r - .205 - .014 * np.abs(np.sin(a * 6))) / .026) ** 2, 0, 1) ** .5 * .045 * (y > .10)
            wings = np.maximum.reduce([path(u * s, y, [(.13, .11), (.20, .075), (.255, .10), (.262, .15), (.225, .165), (.212, .135)], .026, .010, .045) for s in (-1, 1)])
            tip = blend(egg(u, y, 0, .425, .034, .030, .070), egg(u, y, 0, .462, .013, .026, .05), k=.01)
            petal = np.maximum.reduce([egg(u, y, .062 * math.cos(q), .225 + .062 * math.sin(q), .046, .021, .040, q) for q in np.arange(8) * math.tau / 8])
            flower = np.maximum(petal, egg(u, y, 0, .225, .030, .030, .056))
            motif = np.maximum.reduce([horse, curls, wings, tip, flower])
            out = np.where(np.abs(u) < w / n / 2 + .02, np.where(open_, flower, np.maximum(out, motif)), out)
    out = np.maximum(out, np.where(y < .05, .05 * np.sqrt(np.clip(1 - ((y - .025) / .025) ** 2, 0, 1)), 0))
    return out


def petals(w, h):
    x, y = grid(w, h)
    n = 20
    c = w / n
    out = np.zeros_like(x)
    for off, top, up in ((.5, .245, 0.0), (0, .215, .018)):
        u = (x / c + off) % 1 - .5
        t = np.clip(y / top, 0, 1)
        half = .49 * np.sqrt(np.clip(1 - np.maximum((t - .45) / .55, 0) ** 2.2, 0, 1)) * (.82 + .18 * np.minimum(t / .45, 1))
        k = np.clip(1 - (u / np.maximum(half, 1e-3)) ** 2, 0, 1)
        lip = np.clip(1 - ((np.abs(u) / np.maximum(half, 1e-3) - .82) / .14) ** 2, 0, 1) ** .5 * .010
        rib = np.clip(1 - (u / .06) ** 2, 0, 1) * .010
        p = (np.sqrt(k) * (.026 + .036 * t) + lip + rib) * (y < top) * (half > .01) + up * (k > 0) * (y < top)
        out = np.maximum(out, p * (np.abs(u) < half))
    out = np.maximum(out, np.where(y > h - .03, .05 * np.sqrt(np.clip(1 - ((y - h + .015) / .015) ** 2, 0, 1)), 0))
    return np.maximum(out, np.where(y < .022, .055, 0))


def diamonds(w, h):
    x, y = grid(w, h)
    n = 14
    c = w / n
    u, v = (x / c) % 1 - .5, (y - h / 2) / (h * .80)
    d = np.abs(u) + np.abs(v)
    out = np.clip(1 - ((d - .46) / .055) ** 2, 0, 1) ** .5 * .032
    r, a = np.hypot(u * c, y - h / 2), np.arctan2(y - h / 2, u * c)
    four = .072 * (.55 + .45 * np.abs(np.cos(a * 2)))
    out = np.maximum(out, np.where(r < four, .040 * np.sqrt(np.clip(1 - (r / four) ** 2, 0, 1)) + .010, 0))
    out = np.maximum(out, egg(u * c, y, 0, h / 2, .020, .020, .056))
    u2 = (x / c + .5) % 1 - .5
    for yy in (.045, h - .045):
        out = np.maximum(out, egg(u2 * c, y, 0, yy, .055, .030, .036))
    return np.maximum(out, rims(x, y, h, .024, .036))


def jali(w, h):
    x, y = grid(w, h)
    c = .105
    v = y - h / 2
    hole = np.zeros_like(x)
    for ox, oy in ((0, 0), (.5, .5)):
        u, q = ((x / (w / 24)) * .5 + ox) % 1 - .5, ((v / (c * 1.75)) + oy) % 1 - .5
        ux, qy = u * w / 12, q * c * 1.75
        r, a = np.hypot(ux, qy), np.arctan2(qy, ux)
        star = .064 * (.80 + .20 * np.abs(np.cos(a * 3)))
        hole = np.maximum(hole, np.clip((star - r) / .006, 0, 1))
    hole *= (y > .035) & (y < h - .035)
    out = np.where(hole > 0, .06 * (1 - hole), .06)
    edge = gaussian_filter(hole, 5) * (1 - hole)
    return out - edge * .02, hole


def beads(w, h):
    x, y = grid(w, h)
    c = .08
    u = (x / c) % 1 - .5
    out = np.sqrt(np.clip(1 - (u * c / .032) ** 2 - ((y - h / 2) / .032) ** 2, 0, 1)) * .040
    u2 = ((x / c + .5) % 1 - .5) * c
    out = np.maximum(out, np.sqrt(np.clip(1 - (u2 / .006) ** 2, 0, 1)) * np.sqrt(np.clip(1 - ((y - h / 2) / .026) ** 2, 0, 1)) * .028)
    return np.maximum(out, rims(x, y, h, .012, .026))


def dentils(w, h):
    x, y = grid(w, h)
    u = np.abs((x / .125) % 1 - .5)
    return np.where((u < .30) & (y < h * .80), .055 * np.clip((.30 - u) * 14, 0, 1), 0) + (y >= h * .80) * .06


def draw(band):
    name, h = band
    got = np.zeros_like(grid(M, h)[0]) if name == "plain" else globals()[name](M, h)
    got, hole = got if isinstance(got, tuple) else (got, np.zeros_like(got))
    return got.astype(np.float32), hole.astype(np.float32)


def main():
    out = next((a for a in sys.argv[1:] if a != "quick"), None) or os.path.join(os.path.dirname(__file__), "../../slice/assets/env/carved")
    os.makedirs(out, exist_ok=True)
    top = 0.0
    with ProcessPoolExecutor(3) as pool:
        drawn = list(pool.map(draw, BANDS))
    for (name, h), (got, hole) in zip(BANDS, drawn):
        y0, y1 = int(round(top * K)), min(int(round((top + h) * K)), PX)
        H[y0:y1], HOLE[y0:y1] = got[:y1 - y0, :PX], hole[:y1 - y0, :PX]
        top += h
    rough = np.random.default_rng(3).normal(0, 1, (PX, PX)).astype(np.float32)
    worn = gaussian_filter(rough, 7, mode="wrap") * .010 + gaussian_filter(rough, 26, mode="wrap") * .05
    h = gaussian_filter(H, 2.0 * PX / 3072, mode=("nearest", "wrap")) + worn * .6  # hands and rain have rounded it
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * K / 2
    gy = np.gradient(h, axis=0) * K
    n = np.stack([-gx, gy, np.ones_like(h)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    # shade: how far a point lies below what is round it
    dark = np.zeros_like(h)
    for s, k in ((6 * PX / 3072, .35), (18 * PX / 3072, .40), (48 * PX / 3072, .25)):
        dark += k * np.clip((gaussian_filter(h, s, mode=("nearest", "wrap")) - h) / (.010 + s * 1.07 / K), -.35, 1)
    shade = np.clip(.88 - dark * .95, .10, 1) * (1 - .85 * HOLE)
    small = lambda a: np.asarray(Image.fromarray(np.clip(a * 255 + .5, 0, 255).astype(np.uint8)).resize((OUT, OUT), Image.LANCZOS))
    Image.fromarray(np.dstack([small(n[..., i] * .5 + .5) for i in range(3)])).save(os.path.join(out, "carved_n.png"))
    Image.fromarray(np.dstack([small(shade), small(np.clip(h / .10, 0, 1)), small(HOLE)])).save(os.path.join(out, "carved_h.png"))
    # a look at it by itself, lit from above left
    sun = np.array([-.45, .60, .66])
    lit = np.clip((n * sun).sum(-1), 0, 1) * .95 + .25
    see = small(np.clip(lit * shade * .85, 0, 1))
    Image.fromarray(see).save("/tmp/carved_see.png")


if __name__ == "__main__":
    main()

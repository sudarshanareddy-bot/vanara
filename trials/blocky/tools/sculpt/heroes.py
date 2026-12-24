"""The good ones: vanaras, the king of the bears, and the princes in exile, dressed after temple bronzes,
Tanjore painting and the stage. Faces of vanaras are carved out of the same sculpted head as the people's:
a short muzzle, a flat nose, a strong brow, a bare face in a frame of fur. Own designs.
human.py calls ape() on the sculpt; rakshasa.adorn hands its tools on to adorn()."""
import math, numpy as np

RED, CREAM, IVORY, GREEN, BLUE = (.70, .05, .08), (.94, .90, .80), (.90, .84, .68), (.05, .36, .28), (.08, .20, .50)
WOOD = (.40, .15, .07)
H = {"tail": True, "ears": False, "holds": None, "crown": "own", "beard": False, "stache": False}
KEEN = {"head-square": .55, "chin-prominent-incr": .5, "chin-bones-incr": .7, "chin-width-incr": .45, "l-cheek-bones-incr": .8, "r-cheek-bones-incr": .8, "l-cheek-volume-decr": .5, "r-cheek-volume-decr": .5, "eyebrows-trans-forward": .9, "eyebrows-trans-down": .25}
CAST = {
    # the prince: ivory face, dark brown fur, crimson and gold, lions on his shoulders
    "angada": {**H, "buff": .15, "m": 1.5, "wide": 1.03, "skin": (.80, .55, .38), "fur": (.30, .165, .10), "hair": (.20, .105, .065), "cloth": (.62, .035, .075), "trim": (.92, .56, .12), "low": .50, "plate": True, "beads": True,
               "rak": {"hero": True, "crown": "prince", "ear": "ring", "lion": True, "girdle": "bells", "hem": ((.92, .60, .14), (.30, .03, .06)), "pelt": (("lowerarm", 18, .060), ("lowerleg", 26, .060))}},
    # the son of the wind: golden fur, a ruddy face, saffron, a garland and the sacred thread; no armour, he needs none
    "hanuman": {**H, "buff": .15, "m": 1.95, "extra": {"universal-male-young-maxmuscle-maxweight": .15}, "wide": 1.11, "skin": (.80, .49, .31), "fur": (.90, .78, .56), "hair": (.88, .74, .50), "cloth": (.93, .36, .03), "trim": (.74, .05, .07), "low": .44, "plate": False, "collar": True, "thread": False, "beads": False,
                "rak": {"hero": True, "crown": "kirita", "ear": "disc", "girdle": "bells", "garland": "flowers", "hem": ((.90, .66, .18), (.74, .05, .07)), "tilak": True, "janeu": True, "ribbons": (.74, .05, .07), "pelt": (("lowerarm", 18, .060), ("lowerleg", 26, .060))}},
    # the king of the bears, older than all of them: black fur going silver, a white moon on his chest
    "jambavan": {**H, "buff": .15, "tail": False, "m": 1.6, "extra": {"universal-male-young-maxmuscle-maxweight": .95}, "wide": 1.22, "belly": .075, "head": 1.17, "skin": (.215, .165, .145), "fur": (.170, .130, .115), "hair": (.185, .142, .125), "cloth": (.03, .22, .28), "trim": (.86, .60, .18), "low": .36, "plate": False, "collar": False, "beads": False,
                 "rak": {"hero": True, "crown": "bear", "girdle": "face", "garland": "rudraksha", "hem": ((.86, .60, .18), (.50, .06, .07)), "moon": True, "ruff": (.42, .41, .42), "brow": (.46, .42, .40), "pelt": (("shoulder", 26, .080), ("upperarm", 40, .085), ("lowerarm", 30, .085), ("lowerleg", 40, .090), ("back", 46, .120))}},
}
LOOK = {
    "angada": {"male": 1, "face": KEEN, "brow": "firm", "lip": (.50, .22, .16), "ape": {"snout": .013, "wide": .20, "mask": (.90, .67, .49), "fur": (.24, .13, .08), "muzzle": (.93, .72, .55)}, "beard": "fur", "eye": None},
    "hanuman": {"male": 1, "face": {**KEEN, "chin-width-incr": .7, "head-square": .7}, "brow": "calm", "lip": (.62, .16, .12), "ape": {"snout": .018, "wide": .30, "mask": (.86, .36, .22), "fur": (.90, .78, .56), "muzzle": (.90, .44, .30)}, "beard": None, "eye": None},
    "jambavan": {"male": 1, "face": {**KEEN, "head-square": 1.0, "eyebrows-trans-forward": 1.6, "eyebrows-trans-down": .6}, "brow": "firm", "lip": (.14, .09, .08), "ape": {"snout": .012, "wide": .30, "mask": (.27, .205, .175), "fur": (.185, .142, .125), "muzzle": (.27, .205, .175), "bear": True}, "beard": None, "eye": None},
}


def ape(v, L, ex, faces):
    """Carves the muzzle out of a man's head; the eyes stay where they are."""
    a = L["ape"]; x, y, z = v[:, 0].copy(), v[:, 1].copy(), v[:, 2].copy(); f = z > .035; bear = a.get("bear")
    n = np.exp(-(x / .017) ** 2 - ((y + .034) / .020) ** 2) * (z > .085)
    v[:, 2] -= (.010 if not bear else .004) * n; v[:, 0] *= 1 + .42 * n
    h = .030 if not bear else .034; m = np.exp(-(np.abs(x) / .036) ** 3 - (np.abs(y + (.062 if not bear else .054)) / h) ** 3) * f
    v[:, 2] += a["snout"] * m; v[:, 0] *= 1 + a["wide"] * m
    b = np.exp(-((np.abs(x) - ex * .9) / .026) ** 2 - ((y - .019) / .010) ** 2) * (z > .05); v[:, 2] += .0065 * b
    if bear: v[:, 0] *= 1 + .10 * np.clip((.03 - np.abs(y + .02)) / .05 + .4, 0, 1) * (z < .10)
    return v


def tint(M, L, skin):
    """The bare face, the muzzle, and the fur that frames them, by the middle of each triangle."""
    a = L["ape"]; out = []
    for i, (x, y, z) in enumerate(M):
        q = abs(x); heart = (q / .056) ** 2 + ((y + .026) / .070) ** 2 < 1 or (0 < y and q < .054 and not a.get("bear"))
        c = a["muzzle"] if (q / (.037 if not a.get("bear") else .040)) ** 2 + ((y + .060) / .031) ** 2 < 1 else a["mask"] if heart else a["fur"]
        out.append(np.array(c if z > .040 else a["fur"]) * (1 - .10 * (i % 2) * (not heart)))
    return out


def adorn(q):
    """q: everything rakshasa.adorn knows."""
    g, O, r, J, A, F, V, own = (q[k] for k in ("g", "O", "r", "J", "A", "F", "V", "own")); ball, ring, leaf, bind, spine, on, S = (q[k] for k in ("ball", "ring", "leaf", "bind", "spine", "on", "S1"))
    rings, tube, ngon, shard, add, gold, gold2, hair, hair2, lift0 = (q[k] for k in ("rings", "tube", "ngon", "shard", "add", "gold", "gold2", "hair", "hair2", "lift0")); D = lambda *p: A(*p) - A(0, 0, 0)
    import human
    fur = np.array(O.get("fur", hair)); fur2 = tuple(fur * .74); fur = tuple(fur); ape_ = human.LOOK.get(g["WHO"], {}).get("ape"); ym = q["ym"]
    bind("DEF-head")
    if ape_ and not ape_.get("bear"):
        for s in (1, -1):  # ears that stand out a little, pointed, bare inside
            ngon([A(s * .070, .016, .004), A(s * .070, -.030, .006), A(s * .080, -.034, -.010), A(s * .100, -.004, -.018), A(s * .104, .030, -.020), A(s * .084, .024, -.012), A(s * .084, -.002, .004), A(s * .084, -.004, -.024)],
                 [(k, (k + 1) % 6, 6) for k in range(6)] + [(k, (k + 1) % 6, 7) for k in range(6)], [tuple(np.array(ape_["mask"]) * .86)] * 6 + [fur2] * 6)
            for k, (yy, l, zz, o) in enumerate(((.012, .060, .038, .010), (-.014, .066, .044, .014), (-.040, .066, .050, .012), (-.064, .056, .056, .004))):  # whiskers of fur along the cheek, swept back
                b = A(s * (.066 - .004 * k), yy, zz); shard(b, b + D(s * (o + .008), -l * .85, -.030), D(0, .012, .012), D(s * .010, 0, 0), fur if k % 2 else fur2)
    if ape_ and ape_.get("bear"):
        tan, pale = (.47, .35, .25), (.60, .48, .36); m = lambda w, h, yy, zz, k=0: np.array([A(a * w, yy + b * h - k * (a * a), zz - .010 * a * a) for a, b in ((-1, .35), (-1, -.35), (-.62, -1), (.62, -1), (1, -.35), (1, .35), (.55, 1), (-.55, 1))])
        rings([m(.060, .046, -.044, .074), m(.052, .041, -.046, .112), m(.043, .034, -.051, .148), m(.036, .027, -.055, .180), m(.026, .018, -.057, .193)], lambda i, j: pale if j in (1, 2, 3) else tan if (i + j) % 2 else tuple(np.array(tan) * .90))
        n_ = lambda a, b, c: A(a, -.040 + b * 1.2, .189 + c); ngon([n_(-.019, .013, -.004), n_(.019, .013, -.004), n_(.015, -.006, .004), n_(0, -.013, .008), n_(-.015, -.006, .004), n_(0, .004, .017), n_(0, 0, -.02)], [(k, (k + 1) % 5, 5) for k in range(5)] + [(k, (k + 1) % 5, 6) for k in range(5)], [(.045, .038, .042), (.085, .070, .074)] * 5)
        for s in (1, -1): add([A(s * .001, -.0615, .1955), A(s * .001, -.0655, .1955), A(s * .0365, -.0640, .1800), A(s * .0365, -.0685, .1795), A(s * .0465, -.0730, .1380), A(s * .0460, -.0775, .1375)], [t for k in (0, 2) for t in ((k, k + 1, k + 3), (k, k + 3, k + 2), (k, k + 3, k + 1), (k, k + 2, k + 3))], [(.05, .035, .035)] * 8)  # the line of the mouth, level, then down
        for s in (1, -1):  # round ears set low in the fur
            ngon([A(s * .060, .070, -.010), A(s * .078, .036, -.008), A(s * .104, .048, -.014), A(s * .112, .074, -.016), A(s * .096, .094, -.016), A(s * .074, .092, -.014), A(s * .088, .066, .000), A(s * .086, .068, -.034)], [(k, (k + 1) % 6, 6) for k in range(6)] + [(k, (k + 1) % 6, 7) for k in range(6)], [(.26, .20, .18)] * 6 + [hair, hair2] * 3)
            for k in range(4): b = F(s * (.009 + .014 * k), .016 + .004 * k - .007 * (k == 3), -.002); shard(b, b + D(s * .016, .019 - .005 * k, .001), D(s * .009, -.004, 0), D(0, 0, .006), r["brow"] if k % 2 else tuple(np.array(r["brow"]) * .8))  # old silver brows
    if r.get("tilak"):  # the mark of the devotee: a red flame between two pale strokes
        add([F(-.0042, .018, .003), F(.0042, .018, .003), F(.0050, .036, .003), F(0, .052, .003), F(-.0050, .036, .003)], [[0, 1, 2], [0, 2, 4], [4, 2, 3]], [RED] * 3)
        for s in (1, -1): add([F(s * .0066, .016, .003), F(s * .0092, .018, .003), F(s * .0110, .048, .003), F(s * .0080, .046, .003)], [[0, 1, 2], [0, 2, 3]] if s > 0 else [[0, 2, 1], [0, 3, 2]], [CREAM] * 2)
    c = r.get("crown")
    band = lambda y0=.040, k=1: rings([ring(y0, k), ring(y0, 1.12 * k), ring(y0 + .012, 1.16 * k), ring(y0 + .026, 1.12 * k), ring(y0 + .028, k)], lambda i, j: gold2 if i == 2 and j % 2 else gold, 1, False)
    if c == "prince":  # a circlet of standing leaves, tallest in front, over his own hair, which is bound up through a ring
        band()
        for k in range(12): ball(ring(.053, 1.17)[k], .0068, RED if k % 2 else GREEN, 1, 5)
        for a, h, w in ((0, .128, .042), (.62, .098, .034), (-.62, .098, .034), (1.22, .080, .030), (-1.22, .080, .030), (1.85, .062, .030), (-1.85, .062, .030), (2.5, .054, .030), (-2.5, .054, .030), (3.14, .054, .030)): leaf(a, .058, w, h, 1.10)
        for a, yy, rr in ((0, .112, .0115), (.62, .098, .008), (-.62, .098, .008)): p = A(math.sin(a) * .092 * 1.24, yy, -.003 + math.cos(a) * .114 * 1.21); ball(p, rr, RED if a == 0 else GREEN, 1, 6)
        rings([ring(a, b, 10, -.012) for a, b in ((.060, 1.0), (.096, .90), (.118, .62), (.126, .34))], lambda i, j: hair if (i + j) % 2 else hair2)
        rings([ring(a, b, 8, -.016) for a, b in ((.120, .34), (.122, .42), (.140, .42), (.142, .34))], gold, 1, False)
        for k in range(9):  # the knot falls back in locks
            a = math.pi + (k - 4) * .52; b = A(math.sin(a) * .020, .138, -.020 + math.cos(a) * .022); m = A(math.sin(a) * .046, .160, -.024 + math.cos(a) * .048); e = A(math.sin(a) * .062, .104 - .012 * (k % 2), -.030 + math.cos(a) * .074); w = D(math.cos(a) * .023, 0, -math.sin(a) * .023); o = D(0, .012, .010)
            shard(m, b, w, o, hair); shard(m, e, w, o, hair2 if k % 2 else hair)
    if c == "kirita":  # the rounded crown of the temple bronzes, a small wheel behind it, and red ribbons
        band()
        for k in range(12): ball(ring(.053, 1.17)[k], .0068, RED if k % 2 else CREAM, 1, 5)
        rings([ring(a, b, zoff=-.03 * (a - .06)) for a, b in ((.066, 1.00), (.090, 1.02), (.112, .94), (.118, .98), (.126, .95), (.146, .76), (.151, .80), (.158, .76), (.172, .50), (.177, .54), (.183, .48), (.194, .20), (.206, .26), (.222, .03))], lambda i, j: RED if i in (3, 7) and j % 2 else gold2 if i in (2, 6, 9) else gold, 1)
        for a, w, h in ((0, .040, .120), (.78, .030, .078), (-.78, .030, .078)): leaf(a, .054, w, h, 1.10)
        ball(A(0, .100, .134), .0125, RED, 1, 6)
        n = 16; C_ = A(0, .085, -.112); circ = lambda rad, dz, wv=0: np.array([C_ + np.array([math.sin(t) * rad * (1 + wv * (i % 2)), math.cos(t) * rad * (1 + wv * (i % 2)), dz]) for i, t in enumerate(np.arange(n) * 2 * math.pi / n)])
        rings([circ(.012, .014), circ(.060, .010), circ(.066, .016), circ(.074, .010), circ(.100, .002, .13), (circ(.090, -.010, .10)), circ(.012, -.012)], lambda i, j: (gold2, gold, RED if j % 2 else gold, gold, gold2, gold2)[i], 1)
    if c == "bear":  # a plain old band of gold with one leaf, in a shock of silvered fur
        rng = np.random.RandomState(7); sil = r["ruff"]
        band(.040, 1.13); leaf(0, .046, .036, .090, 1.28); leaf(.8, .050, .024, .055, 1.27); leaf(-.8, .050, .024, .055, 1.27); ball(A(0, .078, .160), .012, (.80, .88, .95), 1, 6)
        rings([ring(a, b, 10, -.010) for a, b in ((.066, 1.0), (.098, .84), (.120, .50), (.130, .10))], lambda i, j: hair if (i + j) % 2 else hair2)
        for k in range(16):
            a = math.pi + (k - 7.5) * .36; b = A(math.sin(a) * .066, .092, -.010 + math.cos(a) * .074); e = A(math.sin(a) * .118, .090 + .040 * rng.rand(), -.030 + math.cos(a) * .140); w = D(math.cos(a) * .022, 0, -math.sin(a) * .022); shard(b, e, w, D(0, .016, 0), sil if k % 4 == 0 else hair if k % 2 else hair2)
    if r.get("ribbons"):
        for s in (1, -1):
            pts = [A(s * a, b, d) for a, b, d in ((.020, .070, -.118), (.044, .020, -.150), (.052, -.060, -.152), (.074, -.140, -.170))]
            for a, b, w0, w1 in zip(pts, pts[1:], (.012, .017, .020), (.017, .020, .026)): add([a + D(-w0, 0, 0), a + D(w0, 0, 0), b + D(w1, 0, 0), b + D(-w1, 0, 0)], [[0, 1, 2], [0, 2, 3], [0, 2, 1], [0, 3, 2]], [r["ribbons"], tuple(np.array(r["ribbons"]) * .8)] * 2)
    if r.get("ruff"):  # fur from cheek to shoulder, silver at the tips and under the chin, laid in rows like slates
        sil = np.array(r["ruff"]); rng = np.random.RandomState(3)
        for row, (yy, rr, dn, ln, n) in enumerate(((-.030, .084, .085, 1.20, 12), (-.074, .094, .100, 1.30, 14), (-.118, .108, .100, 1.42, 16))):
            for k in range(n):
                lim = math.radians((56, 34, 0)[row]); a = lim + (2 * math.pi - 2 * lim) * (k + .5 * (row == 2)) / (n - 1 if lim else n); p = lambda m_, y_: A(math.sin(a) * rr * m_, y_, -.012 + math.cos(a) * rr * m_)
                shard(p(.95, yy + .016), p(ln, yy - dn * (.85 + .3 * rng.rand())), D(math.cos(a) * .028, 0, -math.sin(a) * .028), p(1.14, yy + .016) - p(.95, yy + .016), hair if (k + row) % 3 else tuple(sil * .72))
        for k, (a, l) in enumerate(((-.034, .070), (.034, .070), (-.018, .115), (.018, .115), (0, .150))): shard(A(a, -.088, .100), A(a * 1.15, -.080 - l, .100 - .10 * abs(a)), D(.016, 0, 0), D(0, 0, .022), tuple(sil * (1.25 if k % 2 else 1.05)))
    # --- on the body
    top = J["DEF-neck"][1]; bind(spine)
    if r.get("moon"):  # the pale crescent of his kind
        P = [on(.105 * t, top - .125 - .060 * (1 - t * t) - w * (1 - t * t) - .012 * w, .008) for w in (0, .055) for t in np.linspace(-1, 1, 9)]; add(P, [t for a in range(8) for t in ((a, a + 9, a + 10), (a, a + 10, a + 1))], [(.84, .80, .72)] * 16)
    if r.get("janeu"):  # the sacred thread, from the left shoulder to the right hip
        bind(lambda P: np.vstack([q["flesh"]([p]) for p in P])); tube([on(.118 - .27 * t, top - .035 - .42 * t, .006) for t in np.linspace(0, 1, 15)], [.0058] * 15, 5, CREAM)
    bind(q["flesh"])
    if r.get("garland") in ("flowers", "rudraksha"):
        fl = r["garland"] == "flowers"; dep = .36 if fl else .27; way = lambda t: on(.128 * np.sign(t) * abs(t) ** .8, top - .040 - dep * (1 - abs(t) ** 2.0), .016 + .060 * max(0, abs(t) - .45))
        P = np.array([way(t) for t in np.linspace(-1, 1, 81)]); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; n = int(d[-1] / (.0285 if fl else .0262)) // 2 * 2 + 1
        for i in range(n):
            p = np.array([np.interp(d[-1] * i / (n - 1), d, P[:, a]) for a in range(3)])
            if fl: ball(p, .0165 if i % 2 else .0190, ((.96, .62, .06), (.86, .10, .06), (.96, .88, .72), (.86, .10, .06))[i % 4], 0, 6, (1, .8, 1))
            else: ball(p, .0145, WOOD if i % 6 != 3 else gold, int(i % 6 == 3), 6)
        if fl:
            p = on(0, top - .040 - dep, .014); ball(p - [0, .030, 0], .024, (.86, .10, .06), 0, 7); ball(p - [0, .056, 0], .016, (.96, .62, .06), 0, 6)
        else: p = on(0, top - .040 - dep, .014); ball(p + [0, -.032, .018], .022, (.80, .88, .95), 1, 6)
    if r.get("lion"):  # the lions of Kishkindha: a face of gold on each shoulder, its mane laid back in leaves
        for s, sd in ((1, "L"), (-1, "R")):
            bind("DEF-upper_arm." + sd); j = J["DEF-upper_arm." + sd]; nn = np.array([s * .10, .74, .66]); nn /= np.linalg.norm(nn); up = np.array([-s, 0, 0.]); up -= nn * (up @ nn); up /= np.linalg.norm(up); rt = np.cross(up, nn)
            c0 = j + np.array([s * .052, 0, 0]); near = V[own & (np.linalg.norm(V - c0, axis=1) < .17)] - c0; al = near @ nn - 2.2 * np.linalg.norm(near - np.outer(near @ nn, nn), axis=1); d_ = (near[np.argsort(al)[-6:]] @ nn).max() + .002
            e = lambda a, b, d: c0 + rt * a * 1.18 + up * b * 1.18 + nn * (d_ + d * 1.18)
            # the shoulder plate under it, three leaves deep
            for t, (rad, d, col) in enumerate(((.108, -.040, gold2), (.092, -.018, gold), (.074, .000, gold2))):
                n = 12; P = [e(math.sin(a) * rad * (1.10 if k % 2 else .94), math.cos(a) * rad * (1.10 if k % 2 else .94), d - .020 * (rad / .1)) for k, a in enumerate(np.arange(n) * 2 * math.pi / n)] + [e(0, 0, d + .022), e(0, 0, d - .05)]
                ngon(P, [(k, (k + 1) % n, n) for k in range(n)] + [(k, (k + 1) % n, n + 1) for k in range(n)], [col if k % 2 else tuple(np.array(col) * .88) for k in range(2 * n)], 1)
            ngon([e(-.040, .034, .016), e(-.018, .050, .022), e(.018, .050, .022), e(.040, .034, .016), e(.038, -.006, .018), e(.020, -.038, .022), e(-.020, -.038, .022), e(-.038, -.006, .018), e(0, .008, .046), e(0, 0, -.01)], [(a, (a + 1) % 8, 8) for a in range(8)] + [(a, (a + 1) % 8, 9) for a in range(8)], [gold if a % 2 else tuple(np.minimum(1, np.array(gold) * 1.10)) for a in range(16)], 1)
            ngon([e(-.017, -.004, .036), e(.017, -.004, .036), e(.021, -.028, .034), e(0, -.036, .036), e(-.021, -.028, .034), e(0, -.010, .058), e(0, -.026, .054), e(0, -.01, .01)], [(0, 1, 5), (1, 2, 5), (2, 6, 5), (2, 3, 6), (3, 4, 6), (4, 5, 6), (4, 0, 5), (0, 1, 7), (1, 2, 7), (2, 3, 7), (3, 4, 7), (4, 0, 7)], [gold2, gold, gold, gold2, gold2, gold, gold] + [gold2] * 5, 1)
            for t in (1, -1):
                ball(e(t * .018, .016, .034), .0068, RED, 1, 5); shard(e(t * .006, .026, .040), e(t * .034, .034, .026), up * .006, nn * .006, gold2, 1)
                ngon([e(t * .030, .040, .014), e(t * .046, .034, .010), e(t * .046, .056, .012), e(t * .040, .044, .024), e(t * .04, .044, 0)], [(0, 1, 3), (1, 2, 3), (2, 0, 3), (0, 1, 4), (1, 2, 4), (2, 0, 4)], [gold] * 6, 1)
            tube([e(-.018, -.030, .044), e(0, -.040, .050), e(.018, -.030, .044)], [.0035] * 3, 4, gold2, 1)
    if r.get("pelt"):  # shaggy fur, lying along the limb in clumps
        bind(q["flesh"]); rng = np.random.RandomState(11); full = np.array(g["dense"]); wm, idx = g["wm"], {n: i for i, n in enumerate(g["names"])}; x, y, z = g["x"], g["y"], g["z"]
        w = lambda *k: sum(wm[:, i] for n, i in idx.items() if n.startswith(k)); used = g["isin_used"]
        for what, n, l in r["pelt"]:
            for s, sd in ((1, "L"), (-1, "R")):
                a, b = {"shoulder": ("upperarm01.", "lowerarm01."), "upperarm": ("upperarm01.", "lowerarm01."), "lowerarm": ("lowerarm01.", "wrist."), "lowerleg": ("lowerleg01.", "foot."), "back": ("spine01", "spine05")}[what]
                a, b = (g["Hd"][k + sd] if k.endswith(".") else np.array([s * .08, yy, -.02]) for k, yy in ((a, 1.50), (b, 1.05))); ax_ = (b - a) / np.linalg.norm(b - a); t = (full - a) @ ax_ / np.linalg.norm(b - a)
                sel = used & (x * s > .02) & {"shoulder": (w("clavicle", "shoulder") > .25) & (y > 1.36), "upperarm": (w("upperarm") > .6) & (t > .02), "lowerarm": (w("lowerarm") > .6) & (t < .42), "lowerleg": (w("lowerleg") > .6) & (t < .62) & (y < O["low"] + .02), "back": (g["arm"] < .5) & (z < -.05) & (y > 1.08) & (y < 1.45)}[what]
                c = np.where(sel)[0]
                if not len(c): continue
                for i in rng.choice(c, min(n // 2 if what in ("back", "lowerleg") else n, len(c)), False):
                    p = full[i]; o = p - a - ax_ * ((p - a) @ ax_) if what not in ("shoulder", "back") else np.array([0, 1, 0.]) if what == "shoulder" else np.array([0, 0, -1.]); o = o / (np.linalg.norm(o) + 1e-9); sd_ = np.cross(ax_, o); k = l * (.75 + .5 * rng.rand())
                    way_ = ax_ if what != "shoulder" else np.array([s, -.15, 0.]); shard(p - o * .006, p + way_ * k + o * k * .13, sd_ * l * .33, o * .014, fur if rng.rand() < .6 else fur2 if rng.rand() < .8 or not r.get("ruff") else tuple(np.array(r["ruff"]) * .6))

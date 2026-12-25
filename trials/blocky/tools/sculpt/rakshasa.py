"""The rakshasas: bodies from the same sculpt, faces and dress after the demons of Indian art.
Temple door guardians (tusks, great moustache, stacked crown), the red and black beards of Kathakali
(painted eyes, a white frame along the jaw, a crown with a disc behind it), Theyyam (body paint, a skirt
of palm leaf, a tall red headdress), Yakshagana (a flaring turban), and the vetala of the burning ground.
Own designs. angada.py calls dress() while clothes are cut from the body, and adorn() once the head stands."""
import math, numpy as np

GOLD, GOLD2, IVORY, CREAM = (.87, .56, .12), (.70, .38, .07), (.90, .84, .68), (.93, .89, .78)
BLACK, RED, IRON = (.07, .05, .06), (.66, .06, .07), (.23, .22, .25)
MASS = "universal-male-young-maxmuscle-maxweight"
B = {"beard": False, "stache": False, "tail": False, "ears": False, "holds": None, "beads": False, "crown": "own", "plate": False, "collar": True, "low": .42, "mark": None}
CAST = {
    # small ones
    "r_warrior": {**B, "m": 1.75, "wide": 1.08, "skin": (.60, .20, .13), "hair": (.10, .04, .04), "cloth": (.12, .09, .11), "trim": (.88, .52, .10), "low": .50,
                  "rak": {"crown": "disc", "disc": .165, "jaw": True, "stache": 1.0, "tusk": .030, "ear": "ring", "shoulder": .8, "scale": (IRON, (.46, .10, .08)), "girdle": "bells", "hem": (RED, CREAM)}},
    "r_scout": {**B, "m": 1.15, "wide": .97, "skin": (.25, .33, .40), "hair": (.09, .05, .06), "cloth": (.70, .10, .07), "trim": (.95, .66, .14), "low": .66, "collar": False,
                "rak": {"crown": "mudi", "tusk": .024, "ear": "ring", "paint": CREAM, "leaves": True, "girdle": "bells", "garland": "beads", "nape": True}},
    "r_brute": {**B, "m": 1.9, "extra": {MASS: .75}, "wide": 1.17, "belly": .070, "skin": (.20, .30, .24), "hair": (.07, .05, .05), "cloth": (.52, .07, .08), "trim": (.90, .60, .14), "low": .46,
                "rak": {"crown": "stack", "stache": 1.35, "tusk": .058, "ear": "disc", "shoulder": 1.1, "garland": "beads", "girdle": "face", "snake": True, "hem": ((.90, .60, .14), (.08, .20, .20)), "ash": True}},
    "r_archer": {**B, "m": 1.35, "wide": 1.02, "skin": (.46, .30, .42), "hair": (.08, .04, .07), "cloth": (.16, .10, .30), "trim": (.90, .56, .12), "low": .30, "sash": (.66, .06, .16), "quiver": True,
                 "rak": {"crown": "horn", "stache": .85, "tusk": .026, "ear": "ring", "shoulder": .7, "girdle": "bells", "hem": ((.66, .06, .16), GOLD)}},
    "r_sorcerer": {**B, "m": .95, "wide": .98, "skin": (.36, .20, .46), "hair": (.55, .52, .50), "cloth": (.10, .06, .13), "trim": (.72, .10, .12), "low": .14, "sash": (.72, .10, .12), "collar": False,
                   "rak": {"crown": "turban", "stache": .8, "tusk": .020, "ear": "ring", "garland": "skulls", "girdle": "bells", "hem": (GOLD, (.72, .10, .12)), "ash": True, "beard": IVORY}},
    "r_ghoul": {**B, "m": .55, "wide": .93, "gaunt": True, "skin": (.62, .63, .55), "hair": (.16, .13, .13), "cloth": (.30, .20, .16), "trim": (.42, .30, .22), "low": .70, "collar": False, "gold": (.45, .34, .22), "buckle": False,
                "rak": {"crown": "mane", "tusk": .034, "garland": "skulls", "rags": True}},
    # captains and lords
    "r_vikata": {**B, "m": 1.95, "extra": {MASS: .35}, "wide": 1.16, "skin": (.23, .19, .21), "hair": (.05, .03, .04), "cloth": (.40, .04, .05), "trim": (.92, .42, .06), "low": .40,
                 "rak": {"crown": "disc", "disc": .20, "jaw": True, "stache": 1.4, "tusk": .055, "ear": "disc", "shoulder": 1.35, "scale": (BLACK, (.50, .20, .06)), "girdle": "face", "garland": "skulls", "hem": ((.92, .42, .06), BLACK), "tears": True}},
    "r_vikarala": {**B, "m": 1.9, "extra": {MASS: .9}, "wide": 1.20, "belly": .085, "skin": (.52, .30, .15), "hair": (.09, .05, .04), "cloth": (.06, .26, .22), "trim": (.72, .08, .08), "low": .40,
                   "rak": {"crown": "stack", "stache": 1.5, "tusk": .075, "ear": "disc", "shoulder": 1.3, "garland": "skulls", "girdle": "face", "snake": True, "hem": (GOLD, (.72, .08, .08)), "ash": True}},
    "r_asura": {**B, "m": 1.95, "extra": {MASS: .7}, "wide": 1.20, "belly": .04, "skin": (.34, .33, .26), "hair": (.20, .16, .11), "cloth": (.24, .17, .10), "trim": (.40, .34, .16), "low": .52, "collar": False, "gold": (.44, .33, .18),
                "rak": {"crown": "mane", "stache": 1.2, "tusk": .080, "garland": "skulls", "girdle": "face", "leaves": (.36, .30, .14), "beard": (.20, .16, .11)}},
    "r_guardian": {**B, "m": 1.7, "wide": 1.12, "skin": (.66, .42, .13), "hair": (.20, .11, .05), "cloth": (.05, .19, .20), "trim": (.95, .74, .30), "low": .34, "plate": True,
                   "rak": {"crown": "stack", "stache": 1.1, "tusk": .040, "ear": "disc", "shoulder": 1.2, "garland": "beads", "girdle": "face", "hem": ((.95, .74, .30), (.42, .08, .06))}},
    "r_indrajit": {**B, "m": 1.45, "wide": 1.05, "skin": (.44, .36, .42), "hair": (.06, .04, .05), "cloth": (.10, .12, .38), "trim": (.88, .60, .16), "low": .20, "plate": True, "sash": (.60, .05, .12), "beads": True,
                   "rak": {"crown": "tier", "stache": 1.0, "tusk": 0, "ear": "ring", "shoulder": 1.0, "girdle": "bells", "hem": (GOLD, (.60, .05, .12)), "ash": True}},
    "r_mahaparshva": {**B, "m": 1.9, "extra": {MASS: .4}, "wide": 1.15, "belly": .03, "skin": (.16, .36, .20), "hair": (.06, .04, .04), "cloth": (.62, .06, .08), "trim": (.92, .86, .72), "low": .30, "plate": True,
                      "rak": {"crown": "disc", "disc": .19, "jaw": True, "stache": 1.3, "tusk": .040, "ear": "disc", "shoulder": 1.3, "girdle": "face", "hem": ((.92, .86, .72), (.10, .10, .30)), "katti": True}},
    "r_narantaka": {**B, "m": 1.65, "wide": 1.10, "skin": (.62, .13, .12), "hair": (.06, .03, .04), "cloth": (.10, .10, .14), "trim": (.90, .58, .12), "low": .34, "plate": True, "sash": (.90, .46, .08),
                    "rak": {"crown": "turban", "stache": 1.25, "tusk": .036, "ear": "ring", "shoulder": 1.15, "girdle": "bells", "hem": (GOLD, (.62, .13, .12))}},
    "r_vajra": {**B, "m": 1.8, "wide": 1.12, "skin": (.33, .42, .54), "hair": (.10, .11, .16), "cloth": (.12, .16, .34), "trim": (.78, .82, .90), "low": .34, "gold": (.74, .77, .84), "plate": True,
                "rak": {"crown": "stack", "stache": 1.1, "tusk": .085, "gem": (.78, .92, 1.0), "ear": "disc", "shoulder": 1.25, "girdle": "face", "hem": ((.78, .82, .90), (.40, .07, .12))}},
    "r_shuka": {**B, "m": .95, "wide": .98, "skin": (.27, .35, .23), "hair": (.07, .05, .05), "cloth": (.06, .30, .16), "trim": (.50, .06, .09), "low": .22, "sash": (.42, .05, .08), "beads": True,
                "rak": {"crown": "wound", "stache": .35, "trimmed": True, "point": True, "tusk": 0, "ear": "ring", "girdle": "bells", "hem": (GOLD, (.50, .06, .09))}},
    "r_seizer": {**B, "female": True, "m": 1.0, "skin": (.15, .38, .40), "hair": (.05, .10, .13), "cloth": (.05, .16, .24), "trim": (.30, .62, .56), "low": .16, "collar": True, "gold": (.60, .56, .36),
                 "rak": {"crown": "mane", "tusk": .040, "ear": "disc", "garland": "skulls", "girdle": "bells", "paint": (.40, .72, .66)}},
    "r_ten": {**B, "m": 1.8, "wide": 1.14, "skin": (.46, .20, .19), "hair": (.06, .04, .04), "cloth": (.12, .09, .26), "trim": (.88, .56, .12), "low": .32, "plate": True,
              "rak": {"crown": "tier", "stache": 1.2, "tusk": .036, "ear": "disc", "shoulder": 1.2, "girdle": "face", "hem": (GOLD, (.62, .06, .10)), "ash": True}},
    # those who talk
    "r_courtier": {**B, "m": 1.25, "wide": 1.04, "skin": (.50, .32, .27), "hair": (.07, .05, .05), "cloth": (.42, .06, .14), "trim": (.88, .58, .14), "low": .20, "sash": (.12, .22, .34), "beads": True,
                   "rak": {"crown": "tier", "stache": 1.0, "tusk": .018, "ear": "ring", "girdle": "bells", "hem": (GOLD, (.12, .22, .34)), "ash": True}},
    "r_general": {**B, "m": 1.8, "extra": {MASS: .3}, "wide": 1.14, "skin": (.42, .27, .24), "hair": (.06, .04, .04), "cloth": (.10, .20, .18), "trim": (.88, .56, .12), "low": .24, "plate": True,
                  "rak": {"crown": "stack", "stache": 1.3, "tusk": .034, "ear": "disc", "shoulder": 1.25, "girdle": "face", "hem": (GOLD, (.62, .06, .10)), "ash": True}},
    # Ravana's younger brother: the same blood, broad and bearded like him, but a calm brow, white cloth and no weapon
    "vibhishana": {**B, "m": 1.65, "extra": {MASS: .25}, "wide": 1.09, "skin": (.60, .44, .36), "hair": (.09, .06, .06), "cloth": (.90, .86, .76), "trim": (.80, .46, .10), "low": .30, "lie": .006, "slim": True, "plate": True, "sash": (.86, .62, .20), "beads": False,
                   "rak": {"hero": True, "swag": True, "motif": (.90, .62, .16), "garland": "rudraksha", "drop": .24, "crown": "tier", "tusk": 0, "ear": "ring", "girdle": None, "hem": (GOLD, (.62, .10, .10)), "ash": True}},
}
HARD = {"head-square": .8, "chin-prominent-incr": .7, "chin-bones-incr": 1.0, "chin-width-incr": .8, "l-cheek-bones-incr": 1.0, "r-cheek-bones-incr": 1.0, "l-cheek-volume-decr": .7, "r-cheek-volume-decr": .7,
        "eyebrows-trans-down": .7, "eyebrows-trans-forward": 1.3, "eyebrows-angle-down": 1.1, "nose-hump-incr": .6, "mouth-angles-down": 1.0}
WILD = {**HARD, "nose-width1-decr": -.6, "nose-width2-decr": -.9, "nose-width3-decr": -.9, "mouth-scale-horiz-decr": -.5}
THIN = {"head-triangular": .5, "chin-prominent-incr": .7, "chin-bones-incr": .6, "l-cheek-bones-incr": 1.2, "r-cheek-bones-incr": 1.2, "l-cheek-volume-decr": 1.4, "r-cheek-volume-decr": 1.4, "eyebrows-trans-forward": 1.0, "eyebrows-angle-down": 1.0, "nose-hump-incr": .9, "mouth-angles-down": .8}
LIP = (.34, .10, .09)
AMBER = (1.0, .66, .12)
_l = lambda face, eye=AMBER, **k: {"male": 1, "face": face, "brow": "fierce", "lip": LIP, "eye": eye, **k}
LOOK = {"r_warrior": _l(WILD, face_paint="red"), "r_scout": _l(THIN, face_paint="theyyam"), "r_brute": _l(WILD, (1.0, .52, .10)), "r_archer": _l(HARD, face_paint="liner"), "r_sorcerer": _l(THIN, (.80, .45, 1.0), face_paint="liner"),
        "r_ghoul": _l({**THIN, "mouth-scale-horiz-decr": -.8}, (.95, .30, .12), face_paint="hollow"), "r_vikata": _l(WILD, (1.0, .42, .06), face_paint="black"), "r_vikarala": _l(WILD, (1.0, .60, .10), face_paint="liner"),
        "r_asura": _l(WILD, (.90, .70, .20)), "r_guardian": _l(HARD, (1.0, .92, .55)), "r_indrajit": _l({**HARD, "head-square": .3, "chin-width-incr": .3}, None, beard="full"), "r_mahaparshva": _l(WILD, AMBER, face_paint="katti"),
        "r_narantaka": _l(WILD, AMBER, face_paint="liner"), "r_vajra": _l(HARD, (.70, .92, 1.0), face_paint="liner"), "r_shuka": _l({**THIN, "nose-hump-incr": 1.6}, AMBER, face_paint="liner"), "r_seizer": _l(THIN, (.75, 1.0, .75), face_paint="hollow"),
        "r_ten": _l(HARD, AMBER, beard="full"), "r_courtier": _l(HARD, None, beard="full"), "r_general": _l(WILD, None, beard="full"),
        "vibhishana": {"male": 1, "face": {"head-square": .45, "chin-prominent-incr": .6, "chin-bones-incr": .8, "chin-width-incr": .45, "chin-height-incr": .2, "l-cheek-bones-incr": .8, "r-cheek-bones-incr": .8, "l-cheek-volume-decr": .5, "r-cheek-volume-decr": .5,
                                           "eyebrows-trans-forward": .7, "nose-hump-incr": .6}, "brow": "firm", "lip": (.46, .22, .17), "beard": "full"}}


def face(kind, strip, ex, ym, skin, eye, lid, X, s, plane):
    """Paint on the face itself, as a dancer lays it on; called once for each side."""
    m = lambda l: [(s * a, b) for a, b in l]
    if kind in ("red", "black", "katti", "theyyam", "liner", "hollow"):  # kohl round the eye, drawn out to the temple
        c = {"hollow": tuple(np.array(skin) * .45), "liner": tuple(np.array(skin) * .32)}.get(kind, (.055, .03, .035)); w = {"liner": .8, "hollow": 1.15}.get(kind, 1.0)
        strip(m([(ex - .0215, .004), (ex - .010, .0105 * w), (ex + .004, .0140 * w), (ex + .018, .0150 * w), (ex + .031, .0215 * w)]), m([(ex - .0205, -.005), (ex - .010, -.0095 * w), (ex + .004, -.0100 * w), (ex + .018, -.0050 * w), (ex + .031, .0165 * w)]), c, .0021)
    if kind == "red":  # the red beard: black mouth, white strokes on the cheek
        strip(m([(.010, ym + .030), (.024, ym + .026), (.040, ym + .034)]), m([(.010, ym + .0265), (.024, ym + .0215), (.040, ym + .0315)]), CREAM, .0032)
        strip(m([(0, .060), (.006, .052), (.011, .040)]), m([(0, .052), (.004, .044), (.0095, .036)]), CREAM, .0036)
    if kind == "black":  # the black beard: red crescents edged with white
        strip(m([(.016, ym + .034), (.030, ym + .034), (.046, ym + .046)]), m([(.016, ym + .028), (.032, ym + .018), (.050, ym + .036)]), (.78, .10, .05), .0032)
        strip(m([(.016, ym + .0275), (.032, ym + .0175), (.050, ym + .0355)]), m([(.016, ym + .0245), (.033, ym + .0135), (.053, ym + .0330)]), CREAM, .0034)
        strip(m([(0, .064), (.007, .052), (.012, .036)]), m([(0, .046), (.004, .040), (.010, .033)]), (.85, .26, .05), .0036)
    if kind == "katti":  # the knife: red moustache patches with a white edge on a green face
        strip(m([(.006, ym + .026), (.022, ym + .030), (.038, ym + .044), (.052, ym + .066)]), m([(.006, ym + .016), (.024, ym + .012), (.044, ym + .024), (.056, ym + .058)]), (.74, .07, .06), .0030)
        strip(m([(.005, ym + .029), (.021, ym + .0335), (.036, ym + .048), (.050, ym + .070)]), m([(.006, ym + .026), (.022, ym + .030), (.038, ym + .044), (.052, ym + .066)]), CREAM, .0034)
        strip(m([(0, .062), (.008, .054), (.013, .036)]), m([(0, .040), (.004, .036), (.010, .032)]), (.74, .07, .06), .0036)
    if kind == "theyyam":  # orange face paint under fine white lines
        strip(m([(.012, -.022), (.030, -.018), (.050, -.012)]), m([(.016, -.042), (.032, -.046), (.050, -.040)]), (.86, .30, .05), .0024)
        for k in (0, 1, 2): strip(m([(.020, -.025 - .006 * k), (.036, -.023 - .006 * k), (.050, -.019 - .006 * k)]), m([(.020, -.0268 - .006 * k), (.036, -.0248 - .006 * k), (.050, -.0208 - .006 * k)]), CREAM, .0036)
        strip(m([(0, .058), (.010, .054), (.022, .050)]), m([(0, .026), (.008, .030), (.020, .040)]), (.86, .30, .05), .0034)
    if kind == "hollow": strip(m([(.030, -.030), (.040, -.024), (.050, -.026)]), m([(.026, -.058), (.036, -.062), (.046, -.058)]), tuple(np.array(skin) * .66), .0020)
    if eye:  # an ember in a dark socket: no white in it
        strip(X([(-.0125, .0016), (-.005, .0050), (.004, .0056), (.0130, .0042)]), X([(-.0125, -.0006), (-.005, -.0026), (.004, -.0022), (.0130, .0026)]), eye, .0050)
        strip(X([(-.0030, .0050), (.0022, .0054)]), X([(-.0030, -.0024), (.0022, -.0024)]), (.10, .02, .01), .0064)


def dress(g):
    """While the clothes are cut: g is the namespace of angada.py."""
    O, r = g["O"], g["O"]["rak"]; shell, x, y, z, arm, hand, headw, leg, part, bones, v, torso = (g[k] for k in ("shell", "x", "y", "z", "arm", "hand", "headw", "leg", "part", "bones", "v", "torso"))
    along = lambda a, b, s_: (lambda p, q: (v - p) @ ((q - p) / ((q - p) @ (q - p))))(bones[a + s_][0], bones[b + s_][0])
    if r.get("lames"):  # bands of gold over the belly, each riding on the one below, so that he can bend
        for i in range(4): a = 1.040 + i * .042; shell(torso & (y > a - .010) & (y < a + .052), .011 + .0055 * i, 90, g["GOLD"] if i % 2 else tuple(np.array(g["GOLD"]) * .84), True, 3)
    if r.get("scale"):  # a coat of small plates, laid in rows
        c0, c1 = r["scale"]
        for i in range(6):
            a = 1.10 + i * .055; shell(torso & (y > a - .012) & (y < a + .058), .012 + .006 * (i % 2 == 0) + .003 * (5 - i) / 5, 70, c0 if i % 2 else c1, True, 2)
    if r.get("paint"):  # bands of ash or ochre on the limbs and across the chest
        for s, k in ((1, ".L"), (-1, ".R")):
            side = x * s > .1; u, f, t = along("upperarm01", "lowerarm01", k), along("lowerarm01", "wrist", k), along("lowerleg01", "foot", k)
            for lo in (.22, .36, .72, .86): shell(side & (arm > .5) & (hand < .3) & (u > lo) & (u < lo + .085) & (part("lowerarm") < .5), .0035, 26, r["paint"], False, 1, False)
            for lo in (.10, .24): shell(side & (part("lowerarm") > .5) & (hand < .3) & (f > lo) & (f < lo + .08), .0035, 26, r["paint"], False, 1, False)
            for lo in (.20, .36, .52): shell((x * s > .02) & (part("lowerleg") > .5) & (t > lo) & (t < lo + .07), .0035, 24, r["paint"], False, 1, False)
        for a in (1.13, 1.19, 1.25, 1.31): shell(torso & (z > .02) & (np.abs(x) > .025) & (y - .25 * np.abs(x) > a - .05) & (y - .25 * np.abs(x) < a - .022), .0040, 40, r["paint"], False, 1, False)
    if r.get("hem") and not O["sari"] and not r.get("hero"):  # woven borders on the cloth
        c0, c1 = r["hem"]; low = O["low"]; fl = g["flare"]
        for s in (1, -1):
            for lo, hi, c in ((.040, .100, c0),):
                shell((x * s > .035) & (y > low + lo) & (y < low + hi + .014) & (arm < .3) & (hand < .1), fl + .007, 34, c, False, 7, False)
    # a second, broader belt under the first, hung with cloth
    if not O["sari"]: shell((y > .93) & (y < 1.00) & (arm < .3) & (hand < .1), .026, 60, O["trim"], False, 5)


def adorn(g):
    O, r = g["O"], g["O"]["rak"]; J, gi, GB = g["J"], g["gi"], g["GB"]; at, add, rings, tube, ngon, shard, unit = (g[k] for k in ("at", "add", "rings", "tube", "ngon", "shard", "unit"))
    gold, hair = O["gold"], O["hair"]; hair2, gold2 = tuple(np.array(hair) * .7), tuple(np.array(gold) * .78); S1 = lambda fn: [fn(s) for s in (1, -1)]
    bind = lambda b: g.__setitem__("BIND", b)
    A = lambda *q: np.array(at(*q)); bind("DEF-head")
    import human
    ym = human.LAST["ym"] * g["KH"] / g["K"]; HV = np.array(g["V"][g["head_from"][0]:])
    def skinz(q):  # how far forward the face reaches there
        d = (HV[:, 0] - q[0]) ** 2 + (HV[:, 1] - q[1]) ** 2; near = np.argsort(d)[:40]; m = HV[near, 2].max(); near = near[HV[near, 2] > m - .05][:5]; return HV[near, 2].max()
    def F(px, py, lift):
        q = A(px, py, 0); q[2] = skinz(q) + lift * 1.2; return q

    def ball(c, rad, col, metal=0, n=6, sq=(1, 1, 1)):
        c = np.array(c); rs = [np.array([c + np.array([math.cos(a) * rad * k * sq[0], h * rad * sq[1], math.sin(a) * rad * k * sq[2]]) for a in -np.arange(n) * 2 * math.pi / n]) for h, k in ((-1, .30), (-.45, .92), (.35, .96), (1, .30))]
        rings(rs, col, metal)
    # tusks, curving up from the lower lip
    if r.get("tusk"):
        l, col = r["tusk"], r.get("gem", IVORY)
        for s in (1, -1):
            b = F(s * .0200, ym - .008, .001); out_ = lambda dx, dy, dz: b + (A(s * dx, dy, dz) - A(0, 0, 0))
            tube([out_(-.002, -.010, -.010), b, out_(l * .22, l * .45, .010), out_(l * .20, l * .95, .004)], [.0052 + l * .03, .0058 + l * .04, .0040 + l * .025, .0006], 5, col, int("gem" in r))
            if l > .05: tube([out_(-.009, .004, -.004), out_(-.010, -.010, .003), out_(-.010, -.020, .003)], [.004, .0032, .0005], 4, col)
    # the moustache: thick at the lip, swept out past the cheek and curled up
    if r.get("stache"):
        k = r["stache"]
        for s in (1, -1) if r.get("trimmed") else ():  # short and trimmed, ending straight at the corners of the mouth
            tube([F(s * a, b, c) for a, b, c in ((.001, ym + .014, .005), (.012, ym + .013, .007), (.025, ym + .007, .006), (.038, ym + .006, .002), (.046, ym + .011, -.003))], [.0050, .0078, .0074, .0048, .0006], 6, lambda i, j: hair if (i + j) % 2 else hair2)
        for s in () if r.get("trimmed") else (1, -1):
            pts = [F(s * a, b, c) for a, b, c in ((.000, ym + .015, .004), (.014, ym + .013, .008), (.030, ym + .002, .008), (.045, ym - .008, .008))]  # it hangs before it turns up: a hard mouth, never a smile
            e = pts[-1]; pts += [e + (A(s * a, b, c) - A(0, 0, 0)) for a, b, c in ((.018 + .004 * k, -.004, -.010), (.031 + .010 * k, .012 + .006 * k, -.018), (.026 + .014 * k, .032 + .014 * k, -.016), (.012 + .012 * k, .036 + .014 * k, -.010))]
            tube(pts, [q * (.70 + .30 * k) for q in (.0060, .0135, .0160, .0150, .0125, .0090, .0055, .0008)], 6, lambda i, j: hair if (i + j) % 2 else hair2)
    if r.get("point"):  # a short beard, brought to a point
        for a, l_ in ((0, .050), (-.013, .036), (.013, .036)): shard(F(a, ym - .034, -.004), F(a * .4, ym - .050 - l_, .004), A(.013, 0, 0) - A(0, 0, 0), A(0, 0, .011) - A(0, 0, 0), hair if a == 0 else hair2)
    if r.get("beard"):  # a long beard in locks
        for k, (a, l) in enumerate(((-.030, .09), (.030, .09), (-.016, .15), (.016, .15), (0, .20))):
            shard(F(a, ym - .040, -.010), A(a * 1.1, -.085 - l, .115), A(.016, 0, 0) - A(0, 0, 0), A(0, 0, .022) - A(0, 0, 0), tuple(np.array(r["beard"]) * (1 - .12 * (k % 2))))
    # the white frame along the jaw, from ear to ear
    if r.get("jaw"):
        N = 15; a_ = np.linspace(-1.92, 1.92, N)
        edge = lambda rad, dz, wave=0: np.array([A(math.sin(q) * rad * (.90 + .10 * abs(math.sin(q))) * (1 + wave * (i % 2)), -.030 - math.cos(q) * rad * 1.02 * (1 + wave * (i % 2)), .036 + .016 * math.cos(q) + dz) for i, q in enumerate(a_)])
        for r0, r1, z0, z1, c, wv in ((.078, .100, .012, .010, CREAM, 0), (.100, .108, .013, .006, (.70, .08, .07), 0), (.106, .130, .008, -.006, CREAM, .07)):
            P = np.vstack([edge(r0, z0), edge(r1, z1, wv), edge(r0, z0 - .010), edge(r1, z1 - .007, wv)]); T = []
            for i in range(N - 1):
                T += [[i, i + N, i + N + 1], [i, i + N + 1, i + 1], [i + 2 * N, i + 3 * N + 1, i + 3 * N], [i + 2 * N, i + 2 * N + 1, i + 3 * N + 1], [i + N, i + 3 * N, i + 3 * N + 1], [i + N, i + 3 * N + 1, i + N + 1]]
            add(P, T, [tuple(np.array(c) * (1 - .08 * ((t // 6) % 2))) for t in range(len(T))])
    # three lines of ash and a red mark
    if r.get("ash") and O["heads"] == 1:
        for q in (.034, .043, .052):
            P = [F(a, q + b, .0035) for b in (0, .0055) for a in (-.030, -.015, 0, .015, .030)]; add(P, [t for a in range(4) for t in ((a, a + 1, a + 6), (a, a + 6, a + 5))], [CREAM] * 8)
        add([F(-.0045, .026, .004), F(.0045, .026, .004), F(0, .054, .005)], [[0, 1, 2]], [RED])
    # the head as it is, hair and all: what sits on it is measured, not guessed
    O_ = A(0, 0, 0); KU = np.linalg.norm(A(1, 0, 0) - O_); HU = (HV - O_) / KU; lvl = HU[(HU[:, 1] > .030) & (HU[:, 1] < .066) & (np.abs(HU[:, 0]) < .12)]
    mid = lvl[np.abs(lvl[:, 0]) < .025]; zf_, zb_ = mid[:, 2].max(), mid[:, 2].min(); CZ, RZ, RX = (zf_ + zb_) / 2, (zf_ - zb_) / 2 * 1.02 + .002, np.abs(lvl[:, 0]).max() * 1.02 + .001
    if (human.LOOK.get(g["WHO"], {}).get("ape")) or RZ < .09: CZ, RZ, RX = -.003, .114, .092  # the crowns of the vanaras bring their own measure
    lobe = HU[(HU[:, 1] > -.050) & (HU[:, 1] < -.020) & (HU[:, 2] > -.020) & (HU[:, 2] < .025)]; EX = (np.abs(lobe[:, 0]).max() if len(lobe) and not human.LOOK.get(g["WHO"], {}).get("ape") else .084) - .004
    # ears: long lobes with a ring, or a carved disc
    if r.get("ear"):
        for s in (1, -1):
            if r["ear"] == "disc":
                c = A(s * (EX + .004), -.046, .006); n = 10
                rs = [np.array([c + np.array([s * dx, math.cos(q) * rad, math.sin(q) * rad]) for q in np.arange(n) * 2 * math.pi / n]) for rad, dx in ((.010, -.004), (.034, -.002), (.036, .008), (.022, .012), (.012, .010), (.003, .020))]
                rings(rs, lambda i, j: gold if i in (0, 1, 4) else RED if i == 3 else gold2, 1)
            else:
                pts = [A(s * (EX + .007 * (1 - math.cos(q)) / 2), -.054 + .026 * math.cos(q), .004 + .020 * math.sin(q)) for q in np.linspace(0, 2 * math.pi, 9)]; tube(pts, [.0046] * 9, 5, gold, 1); ball(A(s * (EX + .007), -.086, .004), .0085, RED, 1, 5)
    ring = lambda yy, k, n=12, zoff=0.0, wave=0: np.array([A(math.sin(q) * RX * k * (1 + wave * (i % 2)), yy, CZ + zoff + math.cos(q) * RZ * k * (1 + wave * (i % 2))) for i, q in enumerate((np.arange(n) + .5) * 2 * math.pi / n)])
    def leaf(q, yy, w, h, lift=1.14, col=gold):
        c0 = lambda u, t, l_: A(math.sin(q + u) * RX * l_, yy + t, CZ + math.cos(q + u) * RZ * l_); u = w / .1
        ngon([c0(-u, 0, lift), c0(u, 0, lift), c0(u * 1.2, h * .5, lift), c0(0, h, lift * .97), c0(-u * 1.2, h * .5, lift), c0(0, h * .4, lift * 1.10), c0(0, h * .4, lift * .9)],
             [(0, 1, 5), (1, 2, 5), (2, 3, 5), (3, 4, 5), (4, 0, 5), (0, 1, 6), (1, 2, 6), (2, 3, 6), (3, 4, 6), (4, 0, 6)], [col, col, tuple(np.array(col) * .8), tuple(np.array(col) * .8), col] + [tuple(np.array(col) * .7)] * 5, 1)
    c = r.get("crown")
    if c in ("disc", "stack", "tier", "horn"):  # the band all crowns stand on
        rings([ring(.040, 1.0), ring(.040, 1.13), ring(.052, 1.17), ring(.066, 1.13), ring(.068, 1.0)], lambda i, j: gold2 if i == 2 and j % 2 else gold, 1, False)
        for k in range(12): ball(ring(.053, 1.18)[k], .0070, RED if k % 2 else (.05, .34, .28), 1, 5)
    if c == "stack":  # pots of gold set one on another, as door guardians wear them
        prof = [(.066, 1.02), (.086, 1.08), (.104, .98), (.108, .82), (.122, .90), (.140, .84), (.146, .66), (.160, .72), (.176, .66), (.182, .48), (.196, .52), (.210, .44), (.216, .26), (.232, .28), (.250, .04)]
        rings([ring(a, b, zoff=-.05 * (a - .06)) for a, b in prof], lambda i, j: gold2 if i % 3 == 2 else gold, 1)
        for q, w, h in ((0, .036, .110), (.95, .028, .080), (-.95, .028, .080), (1.9, .026, .07), (-1.9, .026, .07)): leaf(q, .050, w, h)
    if c == "tier":  # a prince's tall crown
        prof = [(.066, 1.0), (.100, .98), (.106, 1.04), (.114, 1.02), (.150, .80), (.156, .86), (.164, .84), (.196, .56), (.202, .62), (.210, .58), (.234, .28), (.242, .34), (.262, .04)]
        rings([ring(a, b, zoff=-.08 * (a - .06)) for a, b in prof], lambda i, j: gold2 if i in (0, 3, 6, 9) and j % 2 else gold, 1)
        for q, w, h in ((0, .034, .120), (.80, .026, .075), (-.80, .026, .075)): leaf(q, .046, w, h)
    if c == "disc":  # a dome, and behind it the great wheel of a Kathakali crown
        rings([ring(a, b, zoff=.004) for a, b in ((.066, 1.02), (.095, 1.00), (.122, .80), (.130, .86), (.138, .60), (.165, .36), (.172, .42), (.200, .05))], lambda i, j: RED if i in (0, 3) else gold, 1)
        R_, n = r.get("disc", .15), 20; C_ = A(0, .040 + R_ * .62, -.050)
        circ = lambda rad, dz, wave=0: np.array([C_ + np.array([math.sin(q) * rad * (1 + wave * (i % 2)), math.cos(q) * rad * (1 + wave * (i % 2)), dz + .10 * rad * 0]) for i, q in enumerate(np.arange(n) * 2 * math.pi / n)])
        rings([circ(R_ * a, b, w) for a, b, w in ((.10, .034, 0), (.34, .028, 0), (.38, .036, 0), (.44, .030, 0), (.66, .018, 0), (.70, .028, 0), (.76, .022, 0), (.92, .010, 0), (1.02, .002, .09), (.96, -.012, .06), (.10, -.016, 0))],
              lambda i, j: (gold, (.05, .30, .20), gold, RED if j % 2 else gold2, gold2, gold, (.05, .12, .30) if j % 2 else RED, gold, gold2, gold2)[i], 1)
        for k in range(n // 2): ball(circ(R_ * .55, .030)[k * 2], .010 * R_ / .15, CREAM, 0, 5)
    if c == "horn":  # a band with two gold horns and a crest
        rings([ring(a, b) for a, b in ((.066, 1.02), (.100, .92), (.126, .62), (.136, .10))], lambda i, j: RED if i == 0 and j % 2 else gold, 1)
        for s in (1, -1): tube([A(s * .070, .066, .012), A(s * .112, .090, .012), A(s * .134, .130, .008), A(s * .128, .178, .004), A(s * .108, .212, .004)], [.017, .016, .012, .007, .0008], 6, lambda i, j: gold if i % 2 else gold2, 1)
        leaf(0, .050, .034, .115)
    if c == "mudi":  # Theyyam: an arch of red cloth and silver bosses, with leaves of young palm
        rings([ring(.034, 1.0), ring(.034, 1.12), ring(.058, 1.14), ring(.060, 1.0)], RED, 0, False)
        n = 11; q_ = np.linspace(-1.50, 1.50, n)
        def arc(rad, dz, w=0): return np.array([A(math.sin(q) * rad * .82 * (1 + w * (i % 2)), .050 + math.cos(q) * rad * (1 + w * (i % 2)), .020 + dz) for i, q in enumerate(q_)])
        for r0, r1, c0, dz, wv in ((.03, .088, (.80, .13, .06), .012, 0), (.088, .098, CREAM, .018, 0), (.098, .128, (.62, .05, .05), .010, 0), (.128, .136, gold, .016, 0), (.134, .200, (.93, .66, .16), .004, .13)):
            P = np.vstack([arc(r0, dz), arc(r1, dz - .004, wv), arc(r0, dz - .014), arc(r1, dz - .012, wv)]); T = []
            for i in range(n - 1): T += [[i, i + n + 1, i + n], [i, i + 1, i + n + 1], [i + 2 * n, i + 3 * n, i + 3 * n + 1], [i + 2 * n, i + 3 * n + 1, i + 2 * n + 1], [i + n, i + n + 1, i + 3 * n + 1], [i + n, i + 3 * n + 1, i + 3 * n]]
            add(P, T, [tuple(np.array(c0) * (1 - .14 * ((t // 6) % 2))) for t in range(len(T))])
        for k in range(1, n - 1, 1): ball(arc(.112, .012)[k], .0085, (.82, .82, .84), 1, 5)
    if c == "turban":  # Yakshagana: a black turban flaring like a lotus bud, crossed by gold
        prof = [(.036, 1.10), (.060, 1.24), (.100, 1.42), (.140, 1.44), (.180, 1.20), (.214, .80), (.240, .30), (.246, .04)]
        dark = (.10, .05, .08)
        rings([ring(a, b, 14, -.05 * (a - .03)) for a, b in prof], lambda i, j: gold if j % 7 == 0 else RED if j % 7 in (1, 6) else dark)
        rings([ring(.030, 1.02), ring(.030, 1.16), ring(.050, 1.24), ring(.054, 1.10)], gold, 1, False)
        leaf(0, .040, .042, .150, 1.36)
        for s in (1, -1): leaf(s * .9, .046, .026, .080, 1.34)
    if c == "wound":  # a cloth wound close about the head, its folds crossing over the brow, one end hanging behind
        lit = tuple(g["O"]["trim"]); deep = tuple(np.array(lit) * .74)
        prof = [(.040, 1.05), (.052, 1.17), (.070, 1.20), (.080, 1.12), (.092, 1.15), (.108, 1.04), (.118, .92), (.130, .70), (.138, .40), (.142, .05)]
        rings([ring(a, b, 14, -.30 * (a - .040)) for a, b in prof], lambda i, j: lit if ((j + i) // 2) % 2 else deep)
        rings([ring(.034, 1.01), ring(.034, 1.09), ring(.045, 1.13), ring(.048, 1.05)], gold2, 1, False)
        leaf(0, .044, .022, .060, 1.18)
        for a, l_, c_ in ((-.018, .30, lit), (.020, .24, deep)): shard(A(a, .035, -.098), A(a * 2.2, .035 - l_, -.128), A(.026, 0, 0) - A(0, 0, 0), A(0, 0, -.010) - A(0, 0, 0), c_)
    if c == "mane":  # matted hair, long and wild, with a bone through the knot
        rng = np.random.RandomState(4)
        for row, (yy, n, l, out_) in enumerate(((.060, 11, .30, 1.9), (.090, 9, .24, 1.6), (.110, 7, .16, 1.4))):
            for k in range(n):
                q = math.pi + (k - (n - 1) / 2) * (3.9 / n); w = A(math.cos(q) * .024, 0, -math.sin(q) * .024) - A(0, 0, 0); b = A(math.sin(q) * .078, yy, math.cos(q) * .088)
                e = A(math.sin(q) * .078 * out_ * (1 + .3 * rng.rand()), yy - l * (.75 + .5 * rng.rand()), math.cos(q) * .090 * out_ - .02); m = (b + e) / 2 + (A(math.sin(q) * .05, .055, math.cos(q) * .05) - A(0, 0, 0)); o = A(math.sin(q) * .016, .012, math.cos(q) * .016) - A(0, 0, 0)
                shard(m, b, w, o, hair); shard(m, e, w * .9, o, hair2 if k % 2 else hair)
        rings([ring(a, b, 9, -.02) for a, b in ((.100, .55), (.120, .40), (.150, .46), (.176, .34), (.190, .06))], lambda i, j: hair if (i + j) % 2 else hair2)
        tube([A(-.085, .150, -.02), A(-.070, .146, -.02), A(.070, .128, -.02), A(.085, .124, -.02)], [.012, .006, .006, .012], 5, IVORY)
    if r.get("nape"):
        for a in (-.05, -.02, .02, .05): shard(A(a, .02, -.10), A(a * 2.0, -.26, -.15), A(.022, 0, 0) - A(0, 0, 0), A(0, 0, -.018) - A(0, 0, 0), hair if a > 0 else hair2)

    # --- the body: what hangs on it is laid on the posed skin
    V = np.array(g["dense"]); own = g["isin_used"]; arm = g["arm"]; trunk = V[own & (arm < .3) & (g["headw"] < .5) & (g["leg"] < .5)]
    WV, WF = np.array(g["V"][:g["head_from"][0]]), np.array([t for t in g["F"][:g["head_from"][1]] if len(t) == 3]); WM = np.abs(WV[WF][:, :, 0]).max(1) < .24; WF = WF[WM]
    lift0 = .040 if O["plate"] or r.get("scale") else .022
    def on(px, py, lift):  # the front of the chest or belly at that spot
        top_ = human.cast(WV, WF, px, py)
        if top_ == top_ and top_ > 0: return np.array([px, py, top_ + (lift - lift0 if lift > lift0 else lift)])
        d = (trunk[:, 0] - px) ** 2 + (trunk[:, 1] - py) ** 2 + 9 * (trunk[:, 2] < 0); return np.array([px, py, trunk[(d < .055 ** 2) | (d <= np.sort(d)[4]), 2].max() + lift])
    from mathutils.kdtree import KDTree
    ids = np.where(own)[0]; kd = KDTree(len(ids))
    for i in ids: kd.insert(V[i], int(i))
    kd.balance()
    def flesh(P):  # goes where the skin under it goes, all of it alike
        c = np.asarray(P).mean(0); return g["rebind"](np.repeat([c], len(P), 0), np.repeat(g["wm"][[kd.find(c)[1]]], len(P), 0))
    def spine(P):  # follows the nearest joints of the trunk
        ch = ["DEF-hips", "DEF-spine.001", "DEF-spine.002", "DEF-spine.003"]; o = np.zeros((len(P), len(GB))); ys = np.array([J[a][1] for a in ch])
        for q, p in enumerate(np.asarray(P)): k = int(np.clip(np.searchsorted(ys, p[1]) - 1, 0, 2)); t = float(np.clip((p[1] - ys[k]) / (ys[k + 1] - ys[k]), 0, 1)); o[q, gi[ch[k]]] = 1 - t; o[q, gi[ch[k + 1]]] = t
        return o
    top = J["DEF-neck"][1]; hips = J["DEF-hips"][1]
    if r.get("garland") in ("skulls", "beads"):
        bind(flesh); skulls = r["garland"] == "skulls"; n = 9 if skulls else 27; dep = .30 if skulls else .34; bone = tuple(np.array(IVORY) * .92)
        for i, t in enumerate(np.linspace(-1, 1, n)):
            p = on(.135 * t, top - .045 - dep * (1 - abs(t) ** 1.9), lift0 + .012)
            if not skulls: ball(p, .0155 if i % 3 else .019, (.42, .14, .06) if i % 3 else gold, int(i % 3 == 0), 6); continue
            ball(p, .024, bone, 0, 7, (.92, 1.05, .95)); ball(p + [0, -.023, .006], .0135, tuple(np.array(bone) * .9), 0, 5)
            for s in (1, -1): add([p + [s * .009 - .0055, -.002, .0225], p + [s * .009 + .0055, -.002, .0225], p + [s * .009, -.012, .0235], p + [s * .009, .006, .0215]], [[0, 2, 1], [0, 1, 3]], [(.06, .03, .03)] * 2)
            if i < n - 1: q = on(.135 * (t + 2 / (n - 1)), top - .045 - dep * (1 - abs(t + 2 / (n - 1)) ** 1.9), lift0 + .012); tube([p + [0, .012, -.004], q + [0, .012, -.004]], [.004, .004], 4, (.35, .10, .07))
    if r.get("snake"):  # a cobra worn as the sacred thread
        bind(spine); pts = [on(.150 - .30 * t, top - .02 - .44 * t + .03 * math.sin(t * 9), lift0 + .014) for t in np.linspace(0, 1, 13)]
        tube(pts, [.017] * 11 + [.012, .004], 6, lambda i, j: (.10, .13, .10) if i % 2 else (.62, .52, .20)); h = pts[0]
        ngon([h + q for q in np.array([(-.012, .0, .01), (.030, .012, .012), (.040, .050, .020), (.012, .074, .024), (-.022, .046, .020), (.008, .040, .034), (.008, .040, .006)])], [(a, (a + 1) % 5, b) for a in range(5) for b in (5, 6)], [(.62, .52, .20), (.12, .15, .11)] * 5)
    if r.get("shoulder"):  # wings of gold on the shoulders, as every hero of the stage wears them
        k = r["shoulder"]
        for s, sd in ((1, "L"), (-1, "R")):
            bind("DEF-shoulder." + sd); c0 = J["DEF-upper_arm." + sd]; near = V[own & (V[:, 0] * s > 0) & (np.abs(V[:, 0] - c0[0]) < .06) & (V[:, 1] > c0[1] - .02)]; y0 = near[:, 1].max() + .008
            for t, (inn, out_, up, dn, col) in enumerate(((-.075, .085, .030, .030, gold), (-.045, .125, .070, .020, gold2), (-.02, .16, .115, .012, gold))):
                e = lambda dx, dy, dz: np.array([c0[0] + s * dx * k, y0 + (dy + .014 * t) * k, c0[2] + dz * k])
                ngon([e(inn, .012, .060), e(inn, .012, -.060), e(out_ * .6, -dn * .3, -.070), e(out_, up, 0), e(out_ * .6, -dn * .3, .070), e(.02, .040, 0), e(.02, -.012, 0)],
                     [(0, 1, 5), (1, 2, 5), (2, 3, 5), (3, 4, 5), (4, 0, 5), (0, 1, 6), (1, 2, 6), (2, 3, 6), (3, 4, 6), (4, 0, 6)], [col] * 5 + [tuple(np.array(col) * .7)] * 5, 1)
                ball(e(out_, up, 0), .012 * k, RED if t % 2 else (.05, .34, .28), 1, 5)
    bind("DEF-hips"); belly = V[own & (arm < .3) & (np.abs(V[:, 1] - hips) < .10)]; mid = belly.mean(0)
    def hang(P):  # sways with the hips and the thighs
        o = np.zeros((len(P), len(GB)))
        for q, p in enumerate(np.asarray(P)):
            t = float(np.clip((hips - p[1]) / .5, 0, .85)); l = float(np.clip((p[0] - mid[0]) / .2 + .5, 0, 1)); o[q, gi["DEF-hips"]] = 1 - t; o[q, gi["DEF-thigh.L"]] = t * l; o[q, gi["DEF-thigh.R"]] = t * (1 - l)
        return o
    def rim(q, yy, lift):  # the surface round the hips, in the direction q
        d = np.array([math.sin(q), 0, math.cos(q)]); s_ = V[own & (arm < .3) & (np.abs(V[:, 1] - yy) < .05)] - mid; return mid * [1, 0, 1] + [0, yy, 0] + d * ((s_ @ d).max() + lift)
    if r.get("girdle") == "bells":
        bind(hang)
        for k in range(18): q = 2 * math.pi * k / 18; p = rim(q, hips + .005, .040); ball(p, .0125, gold, 1, 5); tube([p - [0, .010, 0], p - [0, .055, 0]], [.0035, .0035], 4, gold2, 1); ball(p - [0, .064, 0], .0105, gold if k % 2 else RED, 1, 5, (1, 1.3, 1))
    if r.get("girdle") == "face":  # the kirtimukha, the face of glory, on the belt
        c0 = rim(0, hips + .045, .040); e = lambda *q: c0 + np.array(q) * 1.15
        ngon([e(-.075, .035, 0), e(-.030, .062, .010), e(.030, .062, .010), e(.075, .035, 0), e(.062, -.030, .004), e(.026, -.060, .012), e(-.026, -.060, .012), e(-.062, -.030, .004), e(0, .006, .046), e(0, 0, -.03)], [(a, (a + 1) % 8, 8) for a in range(8)] + [(a, (a + 1) % 8, 9) for a in range(8)], [gold if a % 2 else gold2 for a in range(16)], 1)
        for s in (1, -1):
            ball(e(s * .029, .018, .026), .0145, RED, 1, 6); shard(e(s * .012, .034, .032), e(s * .066, .050, .014), np.array([0, .009, 0]), np.array([0, 0, .010]), gold, 1); tube([e(s * .022, -.030, .024), e(s * .030, -.048, .034), e(s * .024, -.070, .030)], [.0075, .006, .0006], 5, IVORY)
            shard(e(s * .070, .030, 0), e(s * .125, .072, -.012), np.array([0, .016, 0]), np.array([0, 0, .010]), gold2, 1)
        ball(e(0, -.006, .046), .0145, gold, 1, 6, (1.3, .8, 1)); tube([e(-.026, -.030, .024), e(0, -.036, .034), e(.026, -.030, .024)], [.006] * 3, 5, (.30, .04, .04))
        bind(hang)
        for k in (-3, -2, 2, 3): q = k * .34; p = rim(q, hips - .005, .046); tube([p, p - [0, .16, 0]], [.0045, .0045], 4, gold2, 1); ball(p - [0, .175, 0], .0155, gold, 1, 6, (1, 1.3, 1))
    if r.get("girdle") == "lion":  # the medallion of the good: a calm lion in a round of rays, a leaf hanging below it
        c0 = rim(0, hips + .046, .050); e = lambda *q: c0 + np.array(q); n = 16; turn_ = np.arange(n) * 2 * math.pi / n
        for rad, z, col in ((.074, -.010, gold2), (.064, .004, gold)): ngon([e(math.sin(a) * rad, math.cos(a) * rad, z) for a in turn_] + [e(0, 0, z + .008), e(0, 0, -.045)], [(k, (k + 1) % n, n) for k in range(n)] + [(k, (k + 1) % n, n + 1) for k in range(n)], [col if k % 2 else tuple(np.array(col) * .90) for k in range(2 * n)], 1)
        for k in range(12): a = k * math.pi / 6; shard(e(math.sin(a) * .030, math.cos(a) * .030, .016), e(math.sin(a) * .060, math.cos(a) * .060, .012), np.array([math.cos(a), -math.sin(a), 0]) * .0095, np.array([0, 0, .008]), gold2 if k % 2 else tuple(np.minimum(1, np.array(gold) * 1.1)), 1)
        ngon([e(-.027, .020, .016), e(-.010, .031, .022), e(.010, .031, .022), e(.027, .020, .016), e(.022, -.012, .020), e(.011, -.028, .024), e(-.011, -.028, .024), e(-.022, -.012, .020), e(0, .002, .040), e(0, 0, 0)], [(a, (a + 1) % 8, 8) for a in range(8)] + [(a, (a + 1) % 8, 9) for a in range(8)], [gold if a % 2 else gold2 for a in range(16)], 1)
        for s in (1, -1): shard(e(s * .005, .012, .036), e(s * .018, .014, .026), np.array([0, .0028, 0]), np.array([0, 0, .003]), (.22, .12, .05))
        ball(e(0, -.010, .036), .0085, tuple(np.array(gold2) * .8), 1, 6, (1.3, .8, 1))
        bind(hang); p = e(0, -.075, .012); shard(p, p - [0, .070, -.004], np.array([.020, 0, 0]), np.array([0, 0, .007]), gold, 1); ball(p - [0, .022, -.012], .0085, RED, 1, 6); ball(p - [0, .078, 0], .0085, gold, 1, 6)
    if r.get("leaves") or r.get("rags"):  # a skirt of palm leaf, or of rags
        bind(hang); base = np.array(r["leaves"] if isinstance(r.get("leaves"), tuple) else (.94, .70, .22) if r.get("leaves") else O["cloth"]); rng = np.random.RandomState(2)
        for row, (n, l, lift) in enumerate(((20, .40, .045), (18, .27, .062))):
            for k in range(n):
                q = 2 * math.pi * (k + .5 * row) / n; p = rim(q, hips - .005, lift); u = np.array([math.cos(q), 0, -math.sin(q)]); o = np.array([math.sin(q), 0, math.cos(q)]); ln = l * (.85 + .3 * rng.rand())
                shard(p, p - [0, ln, 0] + o * (.035 + .05 * rng.rand()), u * (.026 if not r.get("rags") else .040), o * .008, tuple(base * (1 - .22 * rng.rand()) if k % 4 else np.array([.80, .22, .06]) if r.get("leaves") is True else base * .6))
    if r.get("hero"):
        import heroes
        heroes.adorn(locals())

"""The good ones: vanaras, the king of the bears, and the princes in exile, dressed after temple bronzes,
Tanjore painting and the stage. Faces of vanaras are carved out of the same sculpted head as the people's:
a short muzzle, a flat nose, a strong brow, a bare face in a frame of fur. Own designs.
human.py calls ape() on the sculpt; rakshasa.adorn hands its tools on to adorn()."""
import math, numpy as np

RED, CREAM, IVORY, GREEN, BLUE = (.70, .05, .08), (.94, .90, .80), (.90, .84, .68), (.05, .36, .28), (.08, .20, .50)
WOOD = (.40, .15, .07)
H = {"tail": True, "ears": False, "holds": None, "crown": "own", "beard": False, "stache": False}
KEEN = {"head-square": .55, "chin-prominent-incr": .5, "chin-bones-incr": .7, "chin-width-incr": .45, "l-cheek-bones-incr": .8, "r-cheek-bones-incr": .8, "l-cheek-volume-decr": .5, "r-cheek-volume-decr": .5, "eyebrows-trans-forward": .9, "eyebrows-trans-down": .25}
P_ = {"tail": False, "ears": False, "holds": "bow", "quiver": True, "crown": "own", "beard": False, "stache": False, "plate": False}
CAST = {
    # the prince: ivory face, dark brown fur, crimson and gold, lions on his shoulders
    "angada": {**H, "buff": .15, "legs": .09, "m": 1.5, "wide": 1.05, "head": .95, "slim": True, "planes": 1300, "skin": (.47, .305, .215), "fur": (.34, .205, .135), "hair": (.185, .105, .070), "cloth": (.56, .045, .075), "trim": (.90, .42, .08), "low": .50, "plate": True, "cuirass": True, "collar": False, "beads": False,
               "rak": {"hero": True, "crown": "prince", "ear": "ring", "tilak": True, "lion": 1.42, "sun": .335, "straps": True, "garland": ("rudraksha", "rudraksha2"), "drop": .155, "girdle": "lion", "motif": (.95, .62, .16), "mane": 1.60, "frame": 1.0, "etch": True, "coat": True, "limbs": True, "swag": True}},
    # the son of the wind: silver fur from head to tail, a ruddy face, saffron, a garland and the sacred thread; no armour, he needs none
    "hanuman": {**H, "buff": .15, "legs": .05, "m": 1.85, "extra": {"universal-male-young-maxmuscle-maxweight": .10}, "wide": 1.10, "head": .95, "slim": True, "planes": 1300, "skin": (.80, .785, .755), "fur": (.63, .62, .605), "hair": (.90, .885, .86), "cloth": (.95, .40, .03), "trim": (.95, .66, .14), "low": .46, "plate": False, "collar": False, "thread": False, "beads": False,
                "rak": {"hero": True, "crown": "kirita", "ear": "disc", "girdle": "lion", "garland": "flowers", "tilak": True, "janeu": True, "motif": (.99, .82, .32), "ribbons": (.74, .05, .07), "mane": 1.22, "frame": .55, "coat": (.80, .785, .755), "swag": True}},
    # the king of the bears, older than all of them: black fur going silver, a white moon on his chest
    "jambavan": {**H, "buff": .15, "tail": False, "paw": 1.42, "m": 1.6, "extra": {"universal-male-young-maxmuscle-maxweight": .95}, "wide": 1.22, "belly": .075, "head": 1.17, "skin": (.215, .165, .145), "fur": (.170, .130, .115), "hair": (.185, .142, .125), "cloth": (.03, .22, .28), "trim": (.86, .60, .18), "low": .36, "plate": False, "collar": False, "beads": False,
                 "rak": {"hero": True, "crown": "bear", "claws": True, "girdle": "lion", "garland": "rudraksha", "hem": ((.86, .60, .18), (.50, .06, .07)), "motif": (.86, .66, .30), "moon": True, "ruff": (.40, .36, .325), "brow": (.46, .42, .40)}},
    # the princes in exile: bark cloth in the colours of the forest, matted hair wound high, the bow and the quiver; jewels few and fine
    "rama": {**P_, "lie": .004, "m": 1.12, "wide": 1.04, "skin": (.60, .405, .30), "muzzle": (.60, .405, .30), "cloth": (.95, .58, .10), "trim": (.72, .13, .06), "low": .20, "sash": (.95, .66, .16), "mark": None, "beads": False,
             "rak": {"hero": True, "crown": "jata", "ear": "ring", "tilak": True, "janeu": True, "garland": ("rudraksha", "tulasi"), "drop": .20, "motif": (.99, .84, .36), "band": (.72, .13, .06), "girdle": "bells"}},
    "lakshmana": {**P_, "lie": .004, "m": 1.05, "wide": 1.03, "skin": (.84, .60, .44), "muzzle": (.84, .60, .44), "cloth": (.62, .20, .07), "trim": (.95, .66, .16), "low": .20, "sash": (.10, .22, .46), "mark": None, "beads": False,
                  "rak": {"hero": True, "tilak": True, "crown": "jata", "ear": "ring", "janeu": True, "garland": "rudraksha", "drop": .24, "motif": (.95, .66, .20), "band": (.10, .22, .46), "girdle": "bells", "knot": .82}},
    "sita": {**P_, "holds": None, "quiver": False, "female": True, "skin": (.86, .62, .45), "muzzle": (.86, .62, .45), "cloth": (.80, .16, .07), "trim": (.96, .66, .16), "crown": "veil", "mark": (.72, .06, .05), "sari": True, "sash": (.90, .30, .10), "beads": True,
             "rak": {"hero": True, "ear": None, "motif": (.99, .80, .30), "girdle": None, "bride": True}},
}
LOOK = {
    "angada": {"male": 1, "face": KEEN, "brow": "stern", "lip": (.36, .19, .13), "ape": {"snout": .026, "wide": .42, "mask": (.60, .40, .285), "fur": (.225, .130, .085), "muzzle": (.68, .47, .345), "brow": .0155, "long": .013, "full": .026}, "beard": "fur", "eye": None, "iris": (.66, .31, .08), "browcol": (.13, .070, .045)},
    "hanuman": {"male": 1, "face": {**KEEN, "chin-width-incr": .7, "head-square": .7}, "brow": "calm", "lip": (.62, .16, .12), "ape": {"snout": .018, "wide": .30, "mask": (.72, .375, .265), "fur": (.86, .845, .82), "muzzle": (.80, .475, .35), "brow": .008, "long": .008, "full": .012}, "beard": None, "eye": None, "iris": (.50, .24, .08), "browcol": (.62, .60, .58)},
    "jambavan": {"male": 1, "face": {**KEEN, "head-square": 1.0, "eyebrows-trans-forward": 1.6, "eyebrows-trans-down": .6}, "brow": "firm", "lip": (.14, .09, .08), "ape": {"snout": .012, "wide": .30, "mask": (.27, .205, .175), "fur": (.185, .142, .125), "muzzle": (.27, .205, .175), "bear": True}, "beard": None, "eye": None},
}


# --- the people of Kishkindha: each with a trade, a colour of fur and a thing of his own
KEEN["eyebrows-trans-forward"] = .5
KEEN2 = {k: v * .7 for k, v in KEEN.items()}


import human


def folk(who, fur, mask, cloth, trim, rak, m=1.25, brow="calm", face=None, **more):
    fur, mask = np.array(fur), np.array(mask); fem = more.get("female", False); hair = tuple(fur * .80)
    CAST[who] = {**H, "m": m, "wide": 1.0, "skin": tuple(fur * .55 + mask * .45), "fur": tuple(fur), "hair": hair, "cloth": cloth, "trim": trim, "low": .46, "plate": False, "collar": False, "beads": False, "planes": 1300, **({} if fem else {"head": .95, "slim": True, "legs": .05}), **{k: q for k, q in more.items() if k != "face_"},
                 "rak": {"hero": True, "ear": "ring", "motif": (.95, .74, .32), "girdle": None, **({} if fem else {"mane": 1.30, "swag": True, "coat": True, "limbs": True, **({} if more.get("young") else {"frame": .55})}), **rak}}
    LOOK[who] = {"male": 0 if fem else 1, "face": {**(face or ({} if fem else KEEN))}, "brow": "soft" if fem else brow, "lip": tuple(mask * (.80, .50, .46)) if fem else tuple(mask * (.60, .36, .32)),
                 "iris": (.46, .22, .07), "browcol": tuple(fur * .42), "ape": {"snout": .004 if fem else .014 if more.get("young") else .019, "wide": .06 if fem else .24 if more.get("young") else .31, **({} if fem else {"brow": .003, "long": .004} if more.get("young") else {"brow": .008, "long": .009, "full": .018}), "mask": tuple(mask), "fur": tuple(fur * .92), "muzzle": tuple(np.minimum(1, mask * 1.06)), "bare": fem or more.get("young", False), **(more.get("face_") or {})}, "beard": None, "eye": None}


SOFT_ = {"head-oval": 1.0, "chin-width-decr": .55, "chin-height-decr": .2, "l-eye-scale-incr": .60, "r-eye-scale-incr": .60, "l-eye-height2-decr": .55, "r-eye-height2-decr": .55, "nose-scale-horiz-decr": .3, "nose-point-up": .25, "mouth-angles-up": .60, "mouth-scale-horiz-decr": .30}
# the king, son of the Sun: tawny gold fur, forest green, the sun on his brow and his breast
folk("sugriva", (.62, .35, .14), (.74, .45, .29), (.04, .30, .15), (.90, .62, .16), {"crown": "surya", "ear": "disc", "girdle": "lion", "garland": "flowers", "sun": True, "motif": (.97, .76, .30)},
     m=1.6, buff=.15, wide=1.07, low=.42, collar=True, sash=(.86, .60, .16), brow="firm", face={**KEEN, "head-oval": .5, "head-square": .2, "nose-hump-incr": .3}, face_={"full": .024})
# his elder brother, son of Indra: vast, dark gold, with the golden chain that Indra gave him
folk("vali", (.40, .20, .085), (.68, .38, .25), (.30, .05, .22), (.93, .66, .18), {"crown": "vajra", "ear": "disc", "girdle": "lion", "chain": True, "ribbons": (.30, .05, .22), "motif": (.97, .76, .30)},
     m=1.95, brow="stern", face={**KEEN, "head-square": .9}, face_={"full": .030, "snout": .025, "wide": .38, "brow": .013}, buff=.15, wide=1.13, low=.42, collar=True, extra={"universal-male-young-maxmuscle-maxweight": .20})
# the queen: the wisest counsel in Kishkindha; violet and gold
folk("tara", (.50, .27, .13), (.76, .49, .35), (.30, .07, .30), (.93, .66, .20), {"crown": "diadem", "ear": None, "bride": True, "motif": (.99, .80, .34)}, face=SOFT_, female=True, sari=True, sash=(.10, .36, .34), beads=True)
# the quick one, eyes of the band
folk("chapala", (.52, .27, .11), (.76, .47, .32), (.10, .40, .30), (.95, .66, .14), {"crown": "band", "band": (.86, .20, .08), "feather": (.10, .50, .46), "motif": (.95, .76, .30)}, face=SOFT_, female=True, sash=(.86, .42, .08))
# Laghu, young and light on his feet
folk("laghu", (.58, .37, .19), (.77, .52, .37), (.90, .54, .08), (.12, .30, .46), {"crown": "band", "band": (.12, .30, .46), "garland": "rudraksha", "drop": .16, "motif": (.98, .84, .42)}, m=.85, wide=.97, young=True, face={"head-oval": .6, "nose-point-up": .3, "mouth-angles-up": .4}, sash=(.12, .30, .46))
# Nala the builder, son of Vishvakarma; Nila the captain, son of Fire
folk("nala", (.50, .44, .38), (.68, .48, .37), (.10, .22, .48), (.90, .62, .20), {"crown": "pagri", "band": (.90, .62, .20), "janeu": True, "motif": (.92, .84, .56), "garland": "rudraksha", "drop": .20}, m=1.35, sash=(.90, .62, .20), brow="calm", face={**KEEN, "head-invertedtriangular": .8, "head-square": 0, "nose-hump-incr": .7, "eyebrows-trans-down": 0}, face_={"full": .006, "snout": .016, "long": .012})
folk("nila", (.56, .16, .055), (.74, .42, .29), (.12, .11, .15), (.92, .42, .06), {"crown": "flame", "ear": "disc", "garland": "rudraksha", "drop": .20, "girdle": "bells", "motif": (.98, .60, .14)}, m=1.5, buff=.06, collar=True, sash=(.92, .42, .06), brow="stern", face={**KEEN, "head-triangular": .8, "head-square": 0, "nose-width1-decr": .5, "eyebrows-angle-up": .6}, face_={"full": .034, "wide": .24})
# Sushena the healer and Dadhimukha of the honey grove: old, white
folk("sushena", (.80, .77, .71), (.82, .60, .48), (.92, .90, .82), (.16, .44, .26), {"crown": "leaves", "ear": None, "janeu": True, "garland": "tulasi", "ruff": (.86, .84, .79), "motif": (.20, .50, .30)}, m=.95, sash=(.16, .44, .26), brow="calm", face={**KEEN2, "head-invertedtriangular": .5, "nose-hump-incr": .6, "l-cheek-volume-decr": .9, "r-cheek-volume-decr": .9}, face_={"full": .030})
folk("dadhimukha", (.74, .69, .60), (.78, .50, .38), (.72, .40, .06), (.42, .20, .08), {"crown": "band", "band": (.42, .20, .08), "ruff": (.82, .78, .70), "garland": "rudraksha", "drop": .24, "motif": (.98, .80, .30)}, m=1.35, brow="firm", face={**KEEN, "head-diamond": .6, "head-square": 0, "nose-hump-incr": .1}, face_={"full": .022, "wide": .40})
# the ranks
folk("soldier", (.38, .22, .13), (.70, .46, .33), (.52, .10, .06), (.80, .55, .20), {"crown": "helm", "frame": None, "scale": ((.62, .40, .14), (.48, .29, .09)), "motif": (.90, .66, .26), "ear": None}, m=1.35, brow="stern", face={**KEEN, "head-square": 1.0, "nose-hump-incr": .1}, face_={"full": 0, "long": 0, "bare": True, "wide": .40, "snout": .024})
folk("scout", (.45, .33, .17), (.72, .49, .34), (.18, .36, .14), (.52, .32, .12), {"crown": "leaves", "frame": None, "ear": None, "motif": (.70, .78, .34)}, m=1.0, sash=(.18, .36, .14), brow="calm", face={**KEEN2, "head-oval": .9, "head-square": 0, "chin-width-decr": .4}, face_={"full": 0, "long": .004, "wide": .26, "snout": .022})
folk("messenger", (.52, .32, .18), (.75, .51, .37), (.90, .86, .74), (.72, .12, .08), {"crown": "pagri", "band": (.72, .12, .08), "motif": (.80, .20, .12)}, m=1.0, young=True, sash=(.72, .12, .08))
# those met on the way: each a face and a dress of their own
folk("mother", (.60, .40, .22), (.80, .56, .42), (.66, .12, .16), (.95, .78, .36), {"crown": "leaves", "ear": "ring", "motif": (.98, .84, .46)}, face=SOFT_, female=True, sash=(.95, .66, .20), beads=True)
folk("child", (.66, .45, .25), (.82, .60, .45), (.96, .62, .12), (.72, .16, .08), {"crown": "band", "band": (.72, .16, .08), "garland": "flowers", "drop": .14, "motif": (.99, .88, .50)}, m=.20, extra={"universal-male-young-averagemuscle-averageweight": .7, "male-young-maxmuscle-averageweight-idealproportions": .25}, wide=.78, young=True, face={"head-oval": .9, "nose-point-up": .6, "mouth-angles-up": .6}, sash=(.72, .16, .08), head=1.26)
folk("pilgrim", (.70, .64, .56), (.80, .57, .45), (.90, .46, .08), (.60, .20, .06), {"crown": "leaves", "ear": None, "garland": ("rudraksha", "tulasi"), "drop": .22, "ruff": (.88, .85, .79), "janeu": True, "motif": (.98, .80, .40)}, m=.80, wide=.96, sash=(.90, .46, .08), brow="calm", face={**KEEN2, "head-oval": .6, "l-cheek-volume-decr": 1.0, "r-cheek-volume-decr": 1.0, "nose-hump-incr": .4}, face_={"full": .034})
folk("elder", (.62, .57, .52), (.72, .48, .37), (.36, .24, .14), (.78, .56, .24), {"crown": "pagri", "band": (.92, .88, .76), "garland": "rudraksha", "drop": .24, "ruff": (.80, .77, .71), "motif": (.86, .70, .40)}, m=1.05, sash=(.58, .10, .07), brow="firm", face={**KEEN, "head-diamond": .7, "head-square": 0, "nose-hump-incr": .5}, face_={"full": .030})
folk("mainda", (.70, .50, .24), (.80, .55, .38), (.06, .32, .42), (.95, .78, .34), {"crown": "band", "band": (.06, .32, .42), "garland": "flowers", "motif": (.96, .84, .46)}, m=1.35, sash=(.06, .32, .42), brow="firm", face={**KEEN2, "head-oval": .6}, face_={"full": .012})
folk("dvivida", (.70, .50, .24), (.80, .55, .38), (.42, .10, .26), (.95, .78, .34), {"crown": "band", "band": (.42, .10, .26), "garland": "flowers", "motif": (.96, .84, .46)}, m=1.35, sash=(.42, .10, .26), brow="firm", face={**KEEN2, "head-oval": .6, "nose-hump-incr": .4}, face_={"full": .020})
folk("gandhamadana", (.44, .36, .44), (.70, .48, .42), (.40, .16, .44), (.92, .72, .30), {"crown": "leaves", "garland": ("flowers", "tulasi"), "drop": .20, "motif": (.92, .74, .90)}, m=1.3, sash=(.24, .44, .22), brow="calm", face={**KEEN, "head-triangular": .5, "head-square": 0}, face_={"full": .024})
folk("honey", (.56, .37, .15), (.78, .53, .34), (.90, .62, .08), (.36, .20, .06), {"crown": "leaves", "ear": None, "garland": "flowers", "drop": .18, "motif": (.40, .22, .06)}, m=1.15, sash=(.36, .20, .06), brow="firm", face={**KEEN, "head-square": .4}, face_={"full": .018})
# a holy woman in white bark; the lord of the gods; the Ocean himself
CAST["svayamprabha"] = {**CAST["sita"], "cloth": (.88, .85, .76), "trim": (.82, .52, .14), "sash": (.86, .48, .14), "skin": (.84, .62, .47), "muzzle": (.84, .62, .47), "rak": {**CAST["sita"]["rak"], "motif": (.90, .60, .22)}}
LOOK["svayamprabha"] = human.LOOK["sita"]
CAST["indra"] = {**P_, "lie": .004, "holds": None, "quiver": False, "m": 1.3, "wide": 1.07, "skin": (.86, .64, .42), "muzzle": (.86, .64, .42), "cloth": (.93, .92, .97), "trim": (.40, .22, .66), "low": .20, "sash": (.40, .22, .66), "mark": None, "beads": False,
                 "rak": {"hero": True, "crown": "vajra", "ear": "disc", "tilak": True, "janeu": True, "garland": "flowers", "fall": True, "chain": True, "motif": (.90, .76, .36), "band": (.40, .22, .66), "girdle": "lion", "swag": True}}
LOOK["indra"] = {**{k: q for k, q in human.LOOK["rama"].items() if k != "strands"}, "brow": "firm"}
CAST["ocean"] = {**CAST["indra"], "m": 1.4, "wide": 1.10, "skin": (.20, .50, .56), "muzzle": (.20, .50, .56), "cloth": (.05, .26, .44), "trim": (.72, .90, .88), "sash": (.55, .86, .84), "rak": {**CAST["indra"]["rak"], "crown": "kirita", "motif": (.70, .92, .88), "band": (.10, .40, .50), "chain": False, "garland": ("flowers", "tulasi")}}
LOOK["ocean"] = {**{k: q for k, q in human.LOOK["lakshmana"].items() if k != "strands"}, "brow": "calm", "lip": (.14, .34, .40)}
# Rama on the day he is made king: the same man in yellow silk, crowned; and the driver of Indra's chariot
CAST["rama_king"] = {**CAST["rama"], "holds": None, "quiver": False, "cloth": (.96, .70, .12), "sash": (.80, .14, .08), "rak": {**CAST["rama"]["rak"], "crown": "kirita", "fall": True, "ear": "disc", "garland": ("flowers", "tulasi"), "chain": True, "swag": True, "girdle": "lion", "motif": (.99, .88, .46)}}
LOOK["rama_king"] = {k: q for k, q in human.LOOK["rama"].items() if k != "strands"}
CAST["matali"] = {**CAST["indra"], "m": 1.1, "wide": 1.02, "cloth": (.90, .88, .80), "trim": (.16, .42, .52), "sash": (.16, .42, .52), "rak": {**CAST["indra"]["rak"], "crown": "kirita", "fall": True, "ear": "ring", "garland": "flowers", "chain": False, "swag": False, "band": (.16, .42, .52), "girdle": "bells"}}
LOOK["matali"] = {**{k: q for k, q in human.LOOK["lakshmana"].items() if k != "strands"}, "brow": "calm"}
# the people of Ayodhya on the great day: plainer than princes, no two alike
for _w, _skin, _cloth, _sash, _band, _m in (("citizen1", (.70, .48, .34), (.92, .88, .78), (.66, .14, .10), (.66, .14, .10), .95), ("citizen2", (.58, .39, .28), (.90, .62, .16), (.12, .34, .44), (.92, .90, .82), 1.15),
                                            ("citizen3", (.78, .56, .41), (.30, .46, .26), (.93, .90, .80), (.90, .56, .10), .85)):
    CAST[_w] = {**CAST["indra"], "m": _m, "wide": 1.0, "skin": _skin, "muzzle": _skin, "cloth": _cloth, "trim": _sash, "sash": _sash,
                "rak": {**CAST["indra"]["rak"], "crown": "pagri", "band": _band, "ear": "ring", "tilak": True, "garland": "tulasi" if _w == "citizen1" else "flowers" if _w == "citizen2" else "rudraksha", "drop": .20, "fall": False, "chain": False, "swag": False, "girdle": None, "motif": (.90, .80, .50)}}
    LOOK[_w] = {**{k: q for k, q in human.LOOK["lakshmana" if _w != "citizen2" else "rama"].items() if k != "strands"}, "brow": "calm"}
# the spy who burned the grove, as he was before the curse and is again after it: an old hermit in bark, thin, white-haired, without a jewel
CAST["hermit"] = {**CAST["lakshmana"], "holds": None, "quiver": False, "m": .62, "wide": .95, "skin": (.60, .42, .31), "muzzle": (.60, .42, .31), "hair": (.80, .78, .73), "cloth": (.42, .29, .18), "trim": (.30, .20, .12), "sash": (.52, .38, .24), "low": .16,
                  "rak": {"hero": True, "crown": "jata", "ear": None, "tilak": False, "janeu": True, "garland": "rudraksha", "drop": .22, "motif": (.50, .36, .22), "band": (.42, .29, .18), "girdle": None, "knot": .72, "white_beard": (.86, .84, .79), "plain": (.36, .25, .15)}}
LOOK["hermit"] = {**human.LOOK["lakshmana"], "brow": "calm", "beard": "full", "browcol": (.74, .72, .68), "lip": (.44, .25, .20), "face": {**human.LOOK["lakshmana"]["face"], "nose-hump-incr": .7, "l-cheek-volume-decr": 1.0, "r-cheek-volume-decr": 1.0}}
for _w, _skin, _cloth, _sash, _trim in (("woman1", (.74, .51, .36), (.06, .36, .30), (.94, .62, .14), (.94, .70, .22)), ("woman2", (.64, .43, .31), (.12, .20, .46), (.80, .24, .36), (.92, .74, .36)), ("woman3", (.82, .60, .45), (.92, .66, .16), (.60, .12, .26), (.60, .12, .26))):
    CAST[_w] = {**CAST["sita"], "cloth": _cloth, "trim": _trim, "sash": _sash, "skin": _skin, "muzzle": _skin, "rak": {**CAST["sita"]["rak"], "motif": (.96, .82, .46)}}
    LOOK[_w] = human.LOOK["sita"]
# more of the vanaras, for the crowds: two women of the caves and two men of the hills
folk("maid1", (.44, .25, .13), (.74, .47, .33), (.14, .24, .50), (.93, .70, .26), {"crown": "leaves", "ear": "ring", "garland": "flowers", "drop": .16, "motif": (.94, .82, .50)}, face=SOFT_, female=True, sash=(.92, .52, .14))
folk("maid2", (.66, .44, .22), (.82, .57, .41), (.94, .60, .10), (.62, .12, .30), {"crown": "band", "band": (.62, .12, .30), "ear": "disc", "motif": (.99, .88, .56)}, face=SOFT_, female=True, sash=(.62, .12, .30), beads=True)
folk("hillman1", (.34, .23, .15), (.66, .44, .32), (.44, .30, .14), (.86, .62, .24), {"crown": "band", "band": (.10, .36, .34), "garland": "rudraksha", "motif": (.92, .78, .44)}, m=1.25, sash=(.10, .36, .34), brow="calm", face={**KEEN2, "head-oval": .5}, face_={"full": .016})
folk("hillman2", (.60, .41, .24), (.80, .54, .38), (.24, .16, .42), (.95, .76, .34), {"crown": "pagri", "band": (.94, .60, .12), "garland": "flowers", "drop": .18, "motif": (.98, .84, .52)}, m=1.15, sash=(.94, .60, .12), brow="firm", face={**KEEN, "head-square": .3}, face_={"full": .012})
CAST["bear"] = {**CAST["jambavan"], "m": 1.45, "skin": (.26, .165, .11), "fur": (.235, .145, .095), "hair": (.25, .155, .10), "belly": .05, "cloth": (.40, .12, .07), "trim": (.62, .42, .20), "buff": .06,
                "rak": {**CAST["jambavan"]["rak"], "moon": True, "garland": "rudraksha", "girdle": None, "ruff": (.30, .20, .14), "brow": (.20, .13, .09), "motif": (.80, .60, .28)}}
LOOK["bear"] = {**LOOK["jambavan"], "ape": {**LOOK["jambavan"]["ape"], "mask": (.32, .21, .15), "fur": (.25, .155, .10), "muzzle": (.32, .21, .15)}}


def ape(v, L, ex, faces):
    """Carves the muzzle out of a man's head; the eyes stay where they are."""
    a = L["ape"]; x, y, z = v[:, 0].copy(), v[:, 1].copy(), v[:, 2].copy(); f = z > .035; bear = a.get("bear")
    n = np.exp(-(x / .017) ** 2 - ((y + .034) / .020) ** 2) * (z > .085)
    v[:, 2] -= .004 * n; v[:, 0] *= 1 + (.42 if bear else -.16) * n  # a small, narrow nose
    h = .030 if not bear else .034; m = np.exp(-(np.abs(x) / .036) ** 3 - (np.abs(y + (.062 if not bear else .054)) / h) ** 3) * f
    v[:, 2] += (a["snout"] if bear else a["snout"] * (.35 if a.get("full") else .15)) * m; v[:, 0] *= 1 + a["wide"] * m * (1 if bear else .5 * np.clip((-.046 - y) / .010, 0, 1))
    b = np.exp(-((np.abs(x) - ex * .9) / .026) ** 2 - ((y - .019) / .010) ** 2) * (z > .05); v[:, 2] += (.0065 + a.get("brow", 0)) * (1 if bear else .5) * b
    if a.get("long"):  # the long upper lip of the vanaras, rounded, and a broad low nose
        v[:, 2] += a["long"] * np.exp(-(x / .026) ** 2 - ((y + .055) / .011) ** 2) * f
    if not bear and "long" in a: t_ = np.clip((-.070 - v[:, 1]) / .012, 0, 1) * np.clip((v[:, 2] + .01) / .05, 0, 1); v[:, 1] += t_ * np.minimum(.020, (-.070 - v[:, 1]) * (.45 if a.get("full") else .32))  # a short chin, drawn back under the muzzle
    if not bear and "long" in a: v[:, 2] -= (.012 if a.get("full") else .004) * np.exp(-((v[:, 1] + .100) / .014) ** 2 - (v[:, 0] / .040) ** 2) * (v[:, 2] > .04)
    if not bear:  # the mouth sits on a rounded muzzle that comes forward like half a ball
        fem = "long" not in a; A_, B_, C_, H_ = (.030, .027, -.0640, .013) if fem else (.0405, .0325, -.0645, .038); H_ *= a.get("ball", 1 if a.get("full") or fem else .62); X_, Y_, Z_ = v.T; e_ = (X_ / A_) ** 2 + ((Y_ - C_) / B_) ** 2; front = Z_ > .055
        rim_ = front & (e_ > 1) & (e_ < 1.7) & (fem | (Y_ > C_ - .7 * B_)); q_ = lambda i: np.stack([np.ones(i.sum()), X_[i] ** 2, Y_[i] - C_, (Y_[i] - C_) ** 2 * (1 if fem else 0)], 1); k_, *_r = np.linalg.lstsq(q_(rim_), Z_[rim_], rcond=None)
        if not fem: k_[2] = np.clip(k_[2], -.1, .25); H_ = Z_[(np.abs(X_) < .008) & (Y_ > -.048) & (Y_ < -.022)].max() + (.011 if a.get("full") else .006) - k_[0]  # it reaches a little past the tip of the nose, no farther
        in_ = front & (e_ < 1); base = q_(in_) @ k_; base += 0 if fem else np.clip((C_ - Y_[in_]) / B_, 0, 1) * .010; dome = np.sqrt(np.clip(1 - e_[in_], 0, 1)); keep = .25 if not fem else .55; L["ball_"] = None if fem else lambda px, py: float((q_c := np.array([1, px * px, py - C_, (py - C_) ** 2])) @ k_ + np.clip((C_ - py) / B_, 0, 1) * .010 + H_ * math.sqrt(max(0, 1 - (px / A_) ** 2 - ((py - C_) / B_) ** 2))); v[in_, 2] = base + H_ * dome + keep * np.clip(Z_[in_] - base, -.004, .004) * dome
    if a.get("full"):  # a full beard, broad at the jaw and drawn down below the chin
        t = np.clip((-.082 - y) / .014, 0, 1) * np.clip((z + .02) / .05, 0, 1) * np.clip((y + .150) / .03, 0, 1); v[:, 1] -= a["full"] * t * np.clip(1.25 - np.abs(x) / .060, 0, 1); v[:, 0] *= 1 + 5 * a["full"] * np.clip((-.050 - y) / .045, 0, 1) * (z > -.02) * (y > -.15) * (np.abs(x) > .02); v[:, 2] += a["full"] * .35 * t * (y < -.080)
    if bear: v[:, 0] *= 1 + .10 * np.clip((.03 - np.abs(y + .02)) / .05 + .4, 0, 1) * (z < .10)
    return v


def tint(M, L, skin):
    """The bare face, the muzzle, and the fur that frames them, by the middle of each triangle."""
    a = L["ape"]; out = []
    for i, (x, y, z) in enumerate(M):
        q = abs(x); heart = (q / .056) ** 2 + ((y + .026) / .070) ** 2 < 1 or (0 < y and q < .054 and not a.get("bear"))
        if a.get("bare"): heart = z > .012 and y < .054 and (q / .078) ** 2 + ((y + .030) / .100) ** 2 < 1
        ball = (q / .037) ** 2 + ((y + .060) / .031) ** 2 if "long" not in a and not a.get("bear") else (q / .040) ** 2 + ((y + .060) / .031) ** 2 if a.get("bear") else (q / .0415) ** 2 + ((y + .0640) / .0312) ** 2  # the whole half ball is bare skin, under the lip too
        c = tuple(np.array(a["mask"]) * (1 - (k__ := min(1, max(0, 1 - ball) * 3))) + np.array(a["muzzle"]) * k__) if ball < 1 else a["mask"] if heart else a["fur"]
        if a.get("long") and not a.get("bare") and y < -.078 and ball >= 1: c = a["fur"]  # the beard begins under the lip
        out.append(np.array(c if z > (.012 if a.get("bare") else .040) else a["fur"]) * (1 - .10 * (i % 2) * (not heart)))
    return out


def detail(q):
    """The small things, laid where the eye goes: chased borders, stones, chains, woven flowers on the cloth, bells."""
    g, O, r, J, V, own = (q[k] for k in ("g", "O", "r", "J", "V", "own")); ball, bind, on, rim, hang, tube, shard, add, ngon, rings, gold, gold2 = (q[k] for k in ("ball", "bind", "on", "rim", "hang", "tube", "shard", "add", "ngon", "rings", "gold", "gold2"))
    PEARL = (.95, .92, .84); hi = tuple(np.minimum(1, np.array(gold) * 1.16)); top, hips = J["DEF-neck"][1], J["DEF-hips"][1]
    each = lambda P: np.vstack([q["flesh"]([p]) for p in P]); full, Hd, wm = np.array(g["dense"]), g["Hd"], g["wm"]; fem = O["female"]
    # woven flowers scattered over the cloth, each fixed to the fold it lies on
    if r.get("motif"):
        FV, W = np.array(g["V"]), np.vstack(g["BW"]); rng = np.random.RandomState(5); cloths = [np.array(c, float) for c in (O["cloth"], O["sash"]) if c is not None]; got = []
        T = np.array([t for t in g["F"][:g["head_from"][1]]]); C = np.array(g["C"][:g["head_from"][1]]); G = np.array(g["G"][:g["head_from"][1]])
        if r.get("bride"):  # and on the back of her veil
            i0 = g["head_from"][1]; T, C, G = (np.vstack([T, g["F"][i0:]]), np.vstack([C, g["C"][i0:]]), np.concatenate([G, g["G"][i0:]]))
        good = np.where((G == 0) & np.any([np.abs(C - c).sum(1) < .02 for c in cloths], axis=0))[0]; rng.shuffle(good)
        for t in good:
            a, b, c = FV[T[t]]; n = np.cross(b - a, c - a); ar = np.linalg.norm(n); n = n / (ar + 1e-12); m = (a + b + c) / 3
            if ar < .0011 or (m[1] > J["DEF-spine.003"][1] + .16 and not (r.get("bride") and m[2] < -.08)) or (r.get("bride") and t >= g["head_from"][1] and n @ (m - [0, m[1], 0]) < 0) or any(np.linalg.norm(m - p) < (.066 if not fem else .060) for p in got): continue
            got.append(m); up = np.array([0, 1, 0]) - n * n[1]; up /= np.linalg.norm(up) + 1e-9; rt = np.cross(up, n); k = min(.0125, math.sqrt(ar) * .20); m = m + n * .0022
            row = W[T[t]].mean(0); bind(lambda P, row=row: np.repeat([row], len(P), 0))
            P = [m + up * k * 1.25, m + rt * k, m - up * k * 1.25, m - rt * k, m + n * .003]; add(P, [[0, 4, 1], [1, 4, 2], [2, 4, 3], [3, 4, 0]] if np.cross(P[4] - P[0], P[1] - P[0]) @ n > 0 else [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]], [r["motif"]] * 4)
    # the fall of cloth in front: borders of gold and a row of flowers
    grid = np.array(g["grid"]); bind(g["FALL"]); up_ = np.array([0, 0, .007]); at_ = lambda i, j: (lambda a, b, u, w: (grid[a][b] * (1 - w) + grid[a][min(b + 1, 6)] * w) * (1 - u) + (grid[min(a + 1, 6)][b] * (1 - w) + grid[min(a + 1, 6)][min(b + 1, 6)] * w) * u)(int(i), int(j), i - int(i), j - int(j)) + up_
    for j in (.35, 5.65): tube([at_(i, j) for i in np.linspace(.15, 5.9, 13)], [.0048] * 13, 4, lambda i, j: gold if i % 2 else gold2, 1)
    for i in (4.95, 5.55): tube([at_(i, j) for j in np.linspace(.35, 5.65, 9)], [.0042] * 9, 4, gold, 1)
    for i in np.arange(.8, 4.8, .8):
        c = at_(i, 3); k = .017; add([c + [0, k * 1.3, 0], c + [k, 0, 0], c - [0, k * 1.3, 0], c - [k, 0, 0], c + [0, 0, .006]], [[0, 3, 4], [3, 2, 4], [2, 1, 4], [1, 0, 4]], [r.get("motif", gold)] * 4)
    for j in np.linspace(.4, 5.6, 7): p = grid[6][min(6, int(round(j)))] + [0, -.006, .003]; tube([p, p - [0, .030, 0]], [.0060, .0085], 5, r.get("motif", gold)); ball(p, .0070, gold, 1, 5)
    # chains in swags under the belt
    if r.get("girdle") != "lion":
        bind(hang); n = 5; w_ = 1.35 if not fem else 1.15; near = V[own & (g["arm"] < .3)] - q["mid"]; ang = np.arctan2(near[:, 0], near[:, 2]); far_ = np.hypot(near[:, 0], near[:, 2])
        def rim(a, yy, lift): m = (np.abs(near[:, 1] + q["mid"][1] - yy) < .022) & (np.abs(ang - a) < .20); return q["mid"] * [1, 0, 1] + [math.sin(a) * (far_[m].max() + lift), yy, math.cos(a) * (far_[m].max() + lift)]
        for row, (dep, ln) in enumerate(((.040, 7), (.066, 9))):
            for k in range(n):
                a0, a1 = -w_ + 2 * w_ * k / n, -w_ + 2 * w_ * (k + 1) / n; pts = [rim(a0 + (a1 - a0) * t, hips + .012 - dep * (1 - (2 * t - 1) ** 2), .012 + .005 * row) for t in np.linspace(0, 1, ln)]; tube(pts, [.0034] * ln, 4, gold if row else hi, 1)
                for p in pts[1:-1]: ball(p, .0058, PEARL if row else gold, int(not row), 4)
                if row: ball(pts[ln // 2] - [0, .014, 0], .0100, RED if k % 2 else GREEN, 1, 5, (.8, 1.3, .8))
        for k in range(n + 1): p = rim(-w_ + 2 * w_ * k / n, hips + .018, .012); ball(p, .0135, gold, 1, 7, (1, 1, .7)); ball(p + (p - q["mid"]) * [.05, 0, .05], .0075, RED if k % 2 else GREEN, 1, 5)
    if r.get("hem") and O["low"] > .25:  # two cords of gold round the end of each leg of the dhoti, and stones between them
        body_ = V[own & (g["arm"] < .3)]
        for s in (1, -1):
            cords = []
            for y_, lift in ((O["low"] + .045, .007), (O["low"] + .105, .007)):
                at_y = body_[(np.abs(body_[:, 1] - y_) < .030) & (body_[:, 0] * s > .015)]
                if len(at_y) < 8: continue
                c = (at_y.max(0) + at_y.min(0)) / 2; dx, dz = at_y[:, 0] - c[0], at_y[:, 2] - c[2]; an, far2 = np.arctan2(dx, dz), np.hypot(dx, dz); n = 18; rad = []
                for h in np.arange(n) * 2 * math.pi / n: m = np.abs((an - h + math.pi) % (2 * math.pi) - math.pi) < .30; rad.append(far2[m].max() if m.any() else np.median(far2))
                rad = np.array(rad); rad = np.maximum(rad, (np.roll(rad, 1) + np.roll(rad, -1)) / 2); cords.append([np.array([c[0] + math.sin(h) * (k + lift), y_, c[2] + math.cos(h) * (k + lift)]) for h, k in zip(np.arange(n) * 2 * math.pi / n, rad)])
            bind(each)
            for q_ in cords: tube(q_ + q_[:2], [.0085] * 20, 5, lambda i, j: hi if (i + j) % 2 else gold2, 1)
            bind(q["flesh"])
            if len(cords) == 2:
                for i in range(18): ball((cords[0][i] + cords[1][i]) / 2, .0085, r["motif"] if i % 3 else RED if O["cloth"][0] < .5 else GREEN, 1, 5, (1, 1.5, 1))
    # rings on arms and legs, chased and set with stones
    def loop(a, b, lab, t, lift, n=14):
        A_, B_ = Hd[a], Hd[b]; d = B_ - A_; L_ = np.linalg.norm(d); d = d / L_; u, w = g["frame"](d); s = 1 if a.endswith("L") else -1; near = full[g["isin_used"] & (g["part"](lab) > .5) & (g["x"] * s > 0)]; near = near[np.abs((near - A_) @ d / L_ - t) < .05] - A_
        if not len(near): return None
        c = near - np.outer(near @ d, d); c = (c.max(0) + c.min(0)) / 2; pl = near - c; pl = pl - np.outer(pl @ d, d); rr = np.linalg.norm(pl, axis=1) + 1e-9; es = [u * math.cos(h) + w * math.sin(h) for h in np.arange(n) * 2 * math.pi / n]; ra = np.array([rr[(pl @ e) / rr > .90].max() if ((pl @ e) / rr > .90).any() else rr.max() for e in es]); ra = np.maximum(ra, (np.roll(ra, 1) + np.roll(ra, -1)) / 2); return [A_ + c + d * L_ * t + e * (k + lift) for e, k in zip(es, ra)], d, A_ + c + d * L_ * t
    if r.get("coat"):  # thick soft fur in rows, each ending in broad locks that lie over the row below
        limbs = r.get("limbs"); C0 = np.array(r["coat"] if r["coat"] is not True else O["fur"])
        def rows_of(top_r, low_r, tone, closed=True):  # a band of fur between two lines; every other point of the lower one is a tip
            n = len(top_r); P = list(top_r) + list(low_r); T, cs = [], []
            for i in range(n if closed else n - 1):
                j = (i + 1) % n; two = [[i, n + i, n + j], [i, n + j, j]]; T += two; cs += [tuple(np.minimum(1, C0 * tone * (1.03 if i % 2 else .95)))] * 2
            add(P, T + [t[::-1] for t in T], cs + [tuple(np.array(c) * .82) for c in cs])
        for sd in ("L", "R"):
            for bone, a_, b_, lab, ts, ln, n in (("DEF-upper_arm.", "upperarm01.", "lowerarm01.", "upperarm", () if limbs else (.14,), .17, 14), ("DEF-forearm.", "lowerarm01.", "wrist.", "lowerarm", (.05, .20, .35), .20, 14), ("DEF-shin.", "lowerleg01.", "foot.", "lowerleg", (.24, .37, .50, .63), .17, 16)):
                bind(bone + sd)
                for i, t in enumerate(ts):
                    q_, q2 = loop(a_ + sd, b_ + sd, lab, t, .003, n), loop(a_ + sd, b_ + sd, lab, t + ln, .003, n)
                    if not q_ or not q2: continue
                    lo = []
                    for j in range(n): f = 1.0 if (j + i) % 2 else .52; m = q_[0][j] * (1 - f) + q2[0][j] * f; c = q_[2] - q_[1] * ((q_[2] - m) @ q_[1]); o = (m - c) / np.linalg.norm(m - c); lo.append(m + o * (.013 if (j + i) % 2 else .017))
                    rows_of(q_[0], lo, 1 - .05 * (i % 2))
        bind(q["flesh"]); back = V[own & (g["arm"] < .5) & (g["headw"] < .5)]
        def rear(px, py, lift): near = back[((back[:, 0] - px) ** 2 + (back[:, 1] - py) ** 2) < .05 ** 2]; return np.array([px, py, (near[:, 2].min() if len(near) else -.12) - lift])
        for face_, rs in () if limbs else ((on, ((.092, .165, .085), (.125, .165, .085), (.160, .150, .080), (.215, .110, .080), (.268, .070, .075))), (rear, ((.030, .165, .095), (.095, .175, .095), (.160, .165, .095), (.225, .140, .09)))):  # a mantle over the breast, and down the back
            for i, (dy, hw, ln) in enumerate(rs):
                n = max(5, int(hw / .021) // 2 * 2 + 1); xs = np.linspace(-hw, hw, n) * (1 if face_ is on else -1); v_ = lambda x_: .10 * abs(x_) if face_ is on else 0
                rows_of([face_(x_, top - dy + v_(x_), .002) for x_ in xs], [face_(x_, top - dy + v_(x_) - ln * (1.0 if (j + i) % 2 else .50), .012 if (j + i) % 2 else .017) for j, x_ in enumerate(xs)], 1 - .04 * (i % 2), False)
    for sd in ("L", "R"):
        bind("DEF-forearm." + sd)
        for t in ((.64, .90) if O.get("paw") else (.53, .92) if not fem else (.80, .86, .92)):
            q_ = loop("lowerarm01." + sd, "wrist." + sd, "lowerarm", t, .0175 if not fem and not O.get("slim") else .013 if O.get("slim") else .014)
            if q_: tube(q_[0] + q_[0][:2], [.0078 if not fem else .0050] * 16, 5, lambda i, j: hi if (i + j) % 2 else gold2, 1)
        q_ = loop("lowerarm01." + sd, "wrist." + sd, "lowerarm", .68, .016)
        if q_ and not fem:  # a stone on the back of the bracer, in a chased frame
            d = q_[1]; o = np.array([0, .75, .66]); o = o - d * (o @ d); o /= np.linalg.norm(o); i_ = int(np.argmax([(p - q_[2]) @ o for p in q_[0]])); c = q_[0][i_]; rt = np.cross(d, o); k = .030
            ngon([c + d * k * 1.5, c + rt * k * .8, c - d * k * 1.5, c - rt * k * .8, c + o * .016, c - o * .02], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (0, 1, 5), (1, 2, 5), (2, 3, 5), (3, 0, 5)], [hi, gold, hi, gold] + [gold2] * 4, 1); ball(c + o * .014, .0105, RED if O["cloth"][0] < .8 else GREEN, 1, 6)
            for t_ in (1, -1): ball(c + d * k * 1.9 * t_, .0065, PEARL, 0, 5)
        if O.get("paw"):  # fur falls over the wrist, on the back of the paw
            q_ = loop("lowerarm01." + sd, "wrist." + sd, "lowerarm", .95, -.004, 16); bind("DEF-hand." + sd)
            if q_:
                for i, p in enumerate(q_[0]): o = (p - q_[2]); o = o / np.linalg.norm(o); shard(p - q_[1] * .035 - o * .006, p + q_[1] * (.060 + .018 * (i % 2)) + o * .004, np.cross(o, q_[1]) * .020, o * .010, tuple(np.array(O["fur"]) * (1.0 if i % 2 else .8)))
        bind("DEF-upper_arm." + sd); q_ = loop("upperarm01." + sd, "lowerarm01." + sd, "upperarm", .58, .020)
        if q_ and not r.get("lion"):  # the crest of the armlet: a leaf that points to the shoulder, a stone, and a drop below
            d = q_[1]; o = np.array([0, .72, .69]); o = o - d * (o @ d); o /= np.linalg.norm(o); i_ = int(np.argmax([(p - q_[2]) @ o for p in q_[0]])); c = q_[0][i_]; rt = np.cross(d, o); k = .034 if not fem else .024
            P = [c - d * k * 2.0, c + rt * k - d * k * .5, c + rt * k * .7 + d * k * .7, c - rt * k * .7 + d * k * .7, c - rt * k - d * k * .5, c + o * .018 - d * k * .2, c - o * .022]; ngon(P, [(i, (i + 1) % 5, 5) for i in range(5)] + [(i, (i + 1) % 5, 6) for i in range(5)], [hi, gold, hi, gold, hi] + [gold2] * 5, 1)
            ball(c + o * .016, .0110 if not fem else .008, RED if sd == "L" or 1 else GREEN, 1, 6); ball(c - d * k * 1.15 + o * .010, .0060, PEARL, 0, 5); ball(c + d * k * 1.25 + o * .004, .0072, gold, 1, 5); ball(c + d * k * 1.75 + o * .002, .0060, RED, 1, 5)
        bind("DEF-shin." + sd); q_ = loop("lowerleg01." + sd, "foot." + sd, "lowerleg", .90, .018 if not O.get("slim") else .006, 12)
        if q_ and not fem:
            tube(q_[0] + q_[0][:2], [.0075 if not O.get("slim") else .0125] * 14, 5, lambda i, j: hi if (i + j) % 2 else gold2, 1)
            for i, p in enumerate(q_[0] if not O.get("slim") else ()): ball(p - [0, .017, 0], .0088, gold if i % 2 else hi, 1, 5)
    # a collar of drops under the throat
    if True:
        bind(each); n = 11; n = 15; pts = [on(.094 * math.sin(h), top + .006 - .080 * (.5 + .5 * math.cos(h)) if abs(h) < 1.7 else top + .012, .009) for h in np.linspace(-2.05, 2.05, n) * (1 if fem else .76)]; tube(pts, [.0052] * n, 5, lambda i, j: hi if (i + j) % 2 else gold2, 1); bind(q["flesh"])
        for i, p in enumerate(pts[3:-3]): tube([p - [0, .004, 0], p - [0, .020, -.002]], [.0042, .0088], 5, gold, 1); ball(p - [0, .026, -.003], .0068, (RED, PEARL, GREEN)[i % 3], int(i % 3 != 1), 5, (.9, 1.25, .9))
    if r.get("engrave"):  # the breastplate: a lotus in the middle, vines to either side, a beaded border
        bind(each); base = top - .235
        for s in (1, -1):
            for k in (1, .62): tube([on(s * (.030 + .115 * t) , base + k * (.075 * math.sin(t * 3.1)) + .030 * t, .003) for t in np.linspace(0, 1, 9)], [.0046, .0056, .0060, .0060, .0056, .0050, .0044, .0036, .0024], 4, hi, 1)
            a = np.linspace(0, 5.2, 11); tube([on(s * (.118 - .026 * math.cos(h) * (1 - h / 7)), base - .030 + .026 * math.sin(h) * (1 - h / 7), .003) for h in a], np.linspace(.0052, .0022, 11), 4, hi, 1)
            for h in (.35, .7): bind(q["flesh"]); p = on(s * (.030 + .115 * h), base + .032 * h + .058, .004); ball(p, .0072, RED if h < .5 else GREEN, 1, 5); bind(each)
        for i in range(15): t = i / 7 - 1; bind(q["flesh"]); ball(on(.150 * t, top - .345 + .014 * t * t, .004), .0078, hi if i % 2 else gold2, 1, 5)
    if r.get("tails"):  # the ends of his scarf fall behind, over the back: one hangs lower than the other
        c1, c2 = r["tails"]; back = V[own & (g["arm"] < .5) & (g["headw"] < .5)]
        def behind(px, py, lift): near = back[((back[:, 0] - px) ** 2 + (back[:, 1] - py) ** 2) < .05 ** 2]; return np.array([px, py, (near[:, 2].min() if len(near) else -.12) - lift])
        SP = q["spine"]
        def sway(P):
            o = SP(P)
            for i, p in enumerate(np.asarray(P)):
                if p[1] < hips: o[i] = 0; o[i, g["gi"]["DEF-hips"]] = 1
            return o
        for s, l in ((1, .86), (-1, .70)):
            bind(sway); n = 8; rows = []; zs = 0
            for i in range(n):
                t = i / (n - 1); py = top + .012 - l * t; c = behind(s * (.095 - .010 * t), max(py, hips - .02), .030 + .030 * t); zs = min(zs, c[2]); c[2] = zs if py < top - .3 else c[2]; c[1] = py; w = .040 + .034 * t
                rows.append([c + [w * h, .012 * abs(h) * (i == n - 1), -.013 * (k % 2) * (.4 + t)] for k, h in enumerate((-1, -.5, 0, .5, 1))])
            P = np.array(rows).reshape(-1, 3); T, cs = [], []
            for i in range(n - 1):
                for j in range(4): a = i * 5 + j; T += [[a, a + 5, a + 6], [a, a + 6, a + 1]]; cs += [c2 if i == n - 2 or j in (0, 3) and False else tuple(np.array(c1) * (1 - .10 * (j % 2)))] * 2
            add(P, T + [[a, c, b] for a, b, c in T], cs + cs)
            for j in (0, 4): tube([np.array(rows[i][j]) + [0, 0, -.002] for i in range(n)], [.0046] * n, 4, c2)
            for i in range(1, n - 2): c = np.array(rows[i][2]) + [0, 0, -.018]; k = .012; add([c + [0, k * 1.3, 0], c + [k, 0, 0], c - [0, k * 1.3, 0], c - [k, 0, 0], c - [0, 0, .004]], [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]], [r.get("motif", c2)] * 4)
            for j in range(5): p = np.array(rows[-1][j]); tube([p, p - [0, .034, 0]], [.0050, .0082], 5, c2)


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
            for k, (yy, l, zz, o) in enumerate(() if ape_.get("bare") else ((.012, .060, .038, .010), (-.014, .066, .044, .014), (-.040, .066, .050, .012), (-.064, .056, .056, .004))):  # whiskers of fur along the cheek, swept back
                b = A(s * (.066 - .004 * k), yy, zz); shard(b, b + D(s * (o + .008), -l * .85, -.030), D(0, .012, .012), D(s * .010, 0, 0), fur if k % 2 else fur2)
    if ape_ and ape_.get("bear"):
        tan, pale = (.47, .35, .25), (.60, .48, .36); m = lambda w, h, yy, zz, k=0: np.array([A(a * w, yy + b * h - k * (a * a), zz - .010 * a * a) for a, b in ((-1, .35), (-1, -.35), (-.62, -1), (.62, -1), (1, -.35), (1, .35), (.55, 1), (-.55, 1))])
        rings([m(.060, .046, -.044, .074), m(.052, .041, -.046, .112), m(.043, .034, -.051, .148), m(.036, .027, -.055, .180), m(.026, .018, -.057, .193)], lambda i, j: pale if j in (1, 2, 3) else tan if (i + j) % 2 else tuple(np.array(tan) * .90))
        n_ = lambda a, b, c: A(a, -.040 + b * 1.2, .189 + c); ngon([n_(-.019, .013, -.004), n_(.019, .013, -.004), n_(.015, -.006, .004), n_(0, -.013, .008), n_(-.015, -.006, .004), n_(0, .004, .017), n_(0, 0, -.02)], [(k, (k + 1) % 5, 5) for k in range(5)] + [(k, (k + 1) % 5, 6) for k in range(5)], [(.045, .038, .042), (.085, .070, .074)] * 5)
        for s in (1, -1): add([A(s * .001, -.0615, .1955), A(s * .001, -.0655, .1955), A(s * .0365, -.0640, .1800), A(s * .0365, -.0685, .1795), A(s * .0465, -.0730, .1380), A(s * .0460, -.0775, .1375)], [t for k in (0, 2) for t in ((k, k + 1, k + 3), (k, k + 3, k + 2), (k, k + 3, k + 1), (k, k + 2, k + 3))], [(.05, .035, .035)] * 8)  # the line of the mouth, level, then down
        for s in (1, -1):  # round ears set low in the fur
            ngon([A(s * .050, .098, -.002), A(s * .074, .052, .002), A(s * .112, .064, -.006), A(s * .124, .096, -.010), A(s * .104, .124, -.012), A(s * .072, .122, -.008), A(s * .090, .092, .000), A(s * .086, .088, -.040)], [(k, (k + 1) % 6, 6) for k in range(6)] + [(k, (k + 1) % 6, 7) for k in range(6)], [(.26, .20, .18)] * 6 + [hair, hair2] * 3)
            for k in range(3): b = F(s * (.010 + .015 * k), .015 + .003 * k, -.003); shard(b, b + D(s * .020, .010 - .004 * k, -.002), D(s * .003, .008, 0), D(0, 0, .006), r["brow"] if k % 2 else tuple(np.array(r["brow"]) * .8))  # old silver brows
    if r.get("ruff") and ape_ and not ape_.get("bear"):  # an old one: a white beard, laid in layers
        for row, (n, l, y_, z_) in enumerate(((7, .050, -.088, .098), (5, .060, -.112, .092), (3, .064, -.138, .082))):
            for k in range(n): a = (k - (n - 1) / 2) * .017; shard(A(a, y_, z_ - 7 * a * a), A(a * 1.1, y_ - l, z_ - .008), D(.015, 0, 0), D(0, 0, .014), tuple(np.array(r["ruff"]) * (1 if (k + row) % 2 else .86)))
    if r.get("white_beard"):  # an old man: the beard falls to his chest, laid in long locks
        for row, (n, l, y_, z_) in enumerate(((7, .070, -.090, .088), (6, .105, -.108, .088), (5, .140, -.118, .080), (3, .165, -.122, .074))):
            for k in range(n): a = (k - (n - 1) / 2) * .0155; shard(A(a, y_, z_ - 9 * a * a), A(a * .62, y_ - l * (1 - 5 * abs(a)), z_ - .004 + .006 * row), D(.0135, 0, 0), D(0, 0, .013), tuple(np.array(r["white_beard"]) * (1 if (k + row) % 2 else .85)))
    if r.get("tilak"):  # the mark of the devotee: a red flame between two pale strokes
        add([F(-.0042, .026, .002), F(.0042, .026, .002), F(.0050, .038, .002), F(0, .052, .003), F(-.0050, .038, .002)], [[0, 1, 2], [0, 2, 4], [4, 2, 3]], [RED] * 3)
        for s in (1, -1): add([F(s * .0066, .025, .002), F(s * .0092, .027, .002), F(s * .0110, .048, .003), F(s * .0080, .046, .003)], [[0, 1, 2], [0, 2, 3]] if s > 0 else [[0, 2, 1], [0, 3, 2]], [CREAM] * 2)
    c = r.get("crown")
    O0 = A(0, 0, 0); HL = (q["HV"] - O0) / np.linalg.norm(A(1, 0, 0) - O0)
    def wrap(yy, lift, n=16, k=1.0, zoff=0.0):  # a ring that lies on the head at that height
        P = HL[np.abs(HL[:, 1] - yy) < .013]; P = P if len(P) > 6 else HL[np.argsort(-HL[:, 1])[:12]]; cz = (P[:, 2].max() + P[:, 2].min()) / 2; a = np.arctan2(P[:, 0], P[:, 2] - cz); d = np.hypot(P[:, 0], P[:, 2] - cz); an = (np.arange(n) + .5) * 2 * math.pi / n
        ra = np.array([d[m].max() if (m := np.abs((a - h + math.pi) % (2 * math.pi) - math.pi) < .30).any() else np.median(d) for h in an])
        for _ in range(2): ra = np.maximum(ra, (np.roll(ra, 1) + np.roll(ra, -1)) / 2)
        return np.array([A(math.sin(h) * (l_ * k + lift), yy, cz + zoff + math.cos(h) * (l_ * k + lift)) for h, l_ in zip(an, ra)])
    hi_ = tuple(np.minimum(1, np.array(gold) * 1.16))
    band = lambda y0=.040, k=1: rings([ring(y0, k), ring(y0, 1.12 * k), ring(y0 + .012, 1.16 * k), ring(y0 + .026, 1.12 * k), ring(y0 + .028, k)], lambda i, j: gold2 if i == 2 and j % 2 else gold, 1, False)
    if c == "prince":  # a closed crown, slim and swept back to one point: nobody else wears this outline
        rings([wrap(.040, -.004), wrap(.040, .005), wrap(.050, .010), wrap(.062, .007), wrap(.064, .002)], lambda i, j: gold2 if i == 2 and j % 2 else gold, 1, False)
        rows = [wrap(.064, .005), wrap(.088, .009), wrap(.106, .007)] + [wrap(.106, .005, 16, k_, z_) + D(0, y_, 0) for k_, z_, y_ in ((.82, -.016, .018), (.60, -.034, .036), (.40, -.052, .054), (.22, -.070, .070), (.07, -.086, .084), (.005, -.094, .090))]
        rings(rows, lambda i, j: tuple(np.array(RED) * .8) if j % 4 == 1 and 0 < i < 7 else gold if j % 2 else hi_, 1)
        for p_ in (rows[3], rows[5]): tube(list(p_) + list(p_[:2]), [.0060] * 18, 5, lambda i, j: hi_ if (i + j) % 2 else gold2, 1)
        w0 = wrap(.050, .010, 32); mid_ = (w0[0] + w0[31]) / 2
        def plume(c_, u_, h, w_): u_ = u_ / np.linalg.norm(u_) * w_; f__ = np.cross(u_, [0, 1, 0]) * -1; ngon([c_ - u_ * .8, c_ + u_ * .8, c_ + u_ * 1.1 + D(0, h * .42, 0), c_ + D(0, h, 0) - f__ * .6, c_ - u_ * 1.1 + D(0, h * .42, 0), c_ + D(0, h * .38, 0) + f__ * .45, c_ + D(0, h * .3, 0) - f__ * .5], [(a, (a + 1) % 5, 5) for a in range(5)] + [(a, (a + 1) % 5, 6) for a in range(5)], [gold, hi_, gold, hi_, gold] + [gold2] * 5, 1)
        plume(mid_, D(1, 0, 0), .088, .025)
        for k in (3, 6, 9): plume(w0[k], w0[k + 1] - w0[k - 1], (.044, .036, .028)[k // 3 - 1], .021); plume(w0[31 - k], w0[32 - k] - w0[30 - k], (.044, .036, .028)[k // 3 - 1], .021)
        ball(mid_ + D(0, .040, .013), .0125, RED, 1, 7, (.8, 1.3, .7)); ball(mid_ + D(0, .012, .006), .0065, (.95, .92, .84), 0, 6)
    if c == "kirita":  # the rounded crown of the temple bronzes, a small wheel behind it, and red ribbons
        band()
        for k in range(2, 10): ball(ring(.053, 1.17)[k], .0068, RED if k % 2 else CREAM, 1, 5)
        rings([ring(a, b, zoff=-.03 * (a - .06)) for a, b in ((.066, 1.00), (.090, 1.02), (.112, .94), (.118, .98), (.126, .95), (.146, .76), (.151, .80), (.158, .76), (.172, .50), (.177, .54), (.183, .48), (.194, .20), (.206, .26), (.222, .03))], lambda i, j: RED if i in (3, 7) and j % 2 else gold2 if i in (2, 6, 9) else gold, 1)
        for a, w, h in ((0, .040, .120), (.78, .030, .078), (-.78, .030, .078)): leaf(a, .054, w, h, 1.10)
        ball(A(0, .100, .134), .0125, RED, 1, 6)
        n = 16; C_ = A(0, .085, -.112); circ = lambda rad, dz, wv=0: np.array([C_ + np.array([math.sin(t) * rad * (1 + wv * (i % 2)), math.cos(t) * rad * (1 + wv * (i % 2)), dz]) for i, t in enumerate(np.arange(n) * 2 * math.pi / n)])
        rings([circ(.012, .014), circ(.060, .010), circ(.066, .016), circ(.074, .010), circ(.100, .002, .13), (circ(.090, -.010, .10)), circ(.012, -.012)], lambda i, j: (gold2, gold, RED if j % 2 else gold, gold, gold2, gold2)[i], 1)
    if c == "bear":  # a plain old band of gold with one leaf, in a shock of silvered fur
        rng = np.random.RandomState(7); sil = r["ruff"]
        rings([ring(a, b, 12, -.008) for a, b in ((.040, 1.00), (.070, 1.02), (.098, .86), (.116, .56), (.124, .12))], lambda i, j: hair if (i + j) % 2 else hair2)
        for row, (y0, k0, y1, k1, n) in enumerate(((.124, .10, .094, .96, 9), (.104, .70, .060, 1.09, 14), (.072, 1.0, .020, 1.12, 16), (.030, 1.05, -.050, 1.16, 16), (-.030, 1.08, -.125, 1.24, 16))):  # thick soft fur, lying back over the skull like tiles, silvering
            for k in range(n):
                a = 2 * math.pi * (k + .5 * (row % 2)) / n
                if row >= 2 and math.cos(a) > (.25 if row == 2 else -.15): continue
                pt = lambda y_, k_: A(math.sin(a) * .092 * k_, y_, -.011 + math.cos(a) * .114 * k_); shard(pt(y0, k0), pt(y1, k1), D(math.cos(a) * .034, 0, -math.sin(a) * .034), D(math.sin(a) * .006, .010, math.cos(a) * .006), tuple(np.array(sil) * .72) if (k * 5 + row) % 6 == 0 else hair if k % 2 else hair2)
    if r.get("ribbons"):
        for s in (1, -1):
            pts = [A(s * a, b, d) for a, b, d in ((.020, .070, -.118), (.044, .020, -.150), (.052, -.060, -.152), (.074, -.140, -.170))]
            for a, b, w0, w1 in zip(pts, pts[1:], (.012, .017, .020), (.017, .020, .026)): add([a + D(-w0, 0, 0), a + D(w0, 0, 0), b + D(w1, 0, 0), b + D(-w1, 0, 0)], [[0, 1, 2], [0, 2, 3], [0, 2, 1], [0, 3, 2]], [r["ribbons"], tuple(np.array(r["ribbons"]) * .8)] * 2)
    if r.get("ruff"):  # fur from cheek to shoulder, silver at the tips and under the chin, laid in rows like slates
        sil = np.array(r["ruff"]); rng = np.random.RandomState(3)
        for row, (yy, rr, dn, ln, n) in enumerate(((-.030, .084, .066, 1.16, 16), (-.066, .092, .070, 1.22, 18), (-.100, .100, .072, 1.30, 20), (-.134, .112, .070, 1.38, 22))):
            for k in range(n):
                lim = math.radians((56, 38, 0, 0)[row]); a = lim + (2 * math.pi - 2 * lim) * (k + .5 * (row > 1)) / (n - 1 if lim else n); p = lambda m_, y_: A(math.sin(a) * rr * m_, y_, -.012 + math.cos(a) * rr * m_)
                shard(p(.95, yy + .016), p(ln, yy - dn * (.85 + .3 * rng.rand())), D(math.cos(a) * .034, 0, -math.sin(a) * .034), p(1.14, yy + .016) - p(.95, yy + .016), hair if (k + row) % 3 else tuple(sil * .72))
        for row, (n, l, y_, z_) in enumerate(((5, .050, -.096, .100), (4, .062, -.120, .092), (3, .066, -.146, .082))):  # a short silver beard, thick, in three layers
            for k in range(n): a = (k - (n - 1) / 2) * .019; shard(A(a, y_, z_ - 6 * a * a), A(a * 1.15, y_ - l, z_ - .008), D(.017, 0, 0), D(0, 0, .016), tuple(np.array(r["ruff"]) * (1.12 if (k + row) % 2 else .95)))
    if c in ("band", "pagri", "diadem", "leaves", "helm", "flame", "surya", "vajra") and not (ape_ or {}).get("bear"):
        col = r.get("band", gold); dark = tuple(np.array(col) * .78); top_ = lambda: rings([wrap(.060, .004, 14), wrap(.086, .006, 14), wrap(.104, .008, 14), wrap(.104, .004, 14, .72) + [0, .012, 0], wrap(.104, .004, 14, .30) + [0, .020, 0], wrap(.104, 0, 14, .02) + [0, .021, 0]], lambda i, j: fur if (i + j) % 2 else fur2)  # the crown of his head, in short fur
        fall = lambda col: [shard(A(s * .012, .050, -.118), A(s * (.045 + .015 * s), -.115 - .02 * s, -.165), D(.017, 0, 0), D(0, 0, .007), col if s > 0 else tuple(np.array(col) * .8)) for s in (1, -1)]
    if c == "band":  # a cloth knotted round the head
        top_(); rings([wrap(.050, -.018), wrap(.048, .000), wrap(.062, .006), wrap(.077, .004), wrap(.080, -.012)], lambda i, j: col if j % 2 else dark, 0, False); bk = wrap(.062, .006, 32)[15:17].mean(0); ball(bk, .019, col, 0, 7)
        if r.get("mane"): fall(col)
        else:
            for s in (1, -1): shard(bk + D(s * .014, -.060, -.012), bk, D(.012, 0, 0), D(0, 0, .004), col); shard(bk + D(s * .014, -.060, -.012), bk + D(s * .024, -.135, -.004), D(.013, 0, 0), D(0, 0, .004), dark)
        if r.get("feather"):
            for k, (a, l) in enumerate(((-1.9, .150), (-2.15, .115))): b = A(math.sin(a) * .100, .050, math.cos(a) * .118); m_ = b + D(-.012, l * .55, -.030); shard(m_, b, D(.0, .004, .016), D(.004, 0, 0), r["feather"]); shard(m_, b + D(-.030, l, -.075), D(.0, .006, .016), D(.004, 0, 0), tuple(np.array(r["feather"]) * 1.3) if k else (.96, .70, .16))
    if c == "pagri":  # wound in folds, a jewel in front, the end hanging behind
        rows_ = ((.050, -.018, 1), (.046, .000, 1), (.060, .012, 1), (.076, .002, 1), (.082, .014, 1), (.100, .005, 1), (.112, .012, .95), (.132, .008, .78), (.148, .006, .42), (.153, 0, .03)); rings([wrap(a, b, 14, k_) for a, b, k_ in rows_], lambda i, j: col if (i + j) % 2 else dark); fall(col); p = wrap(.062, .016)[0] * [0, 1, 1] + [A(0, 0, 0)[0], 0, 0]; ball(p, .013, gold, 1, 8, (1, 1.3, .6)); ball(p + D(0, 0, .007), .008, RED, 1, 6)
    if c == "diadem":  # a queen's: slender leaves of gold over the veil
        rings([wrap(.066, -.004), wrap(.066, .007), wrap(.076, .008), wrap(.078, -.004)], gold, 1, False); w0 = wrap(.074, .009, 32)
        for k, h in ((0, .070), (31, .070), (2, .052), (29, .052), (4, .042), (27, .042), (6, .034), (25, .034), (8, .026), (23, .026)):
            if k in (31,): continue
            c_ = (w0[0] + w0[31]) / 2 if k == 0 else w0[k]; u_ = w0[(k + 1) % 32] - w0[k - 1]; u_ = u_ / np.linalg.norm(u_) * .017; ngon([c_ - u_, c_ + u_, c_ + u_ * .7 + D(0, h * .55, 0), c_ + D(0, h, -.004), c_ - u_ * .7 + D(0, h * .55, 0), c_ + D(0, h * .4, 0) + np.cross(u_, [0, 1, 0]) * -.45, c_ + D(0, h * .4, 0) + np.cross(u_, [0, 1, 0]) * .3], [(a, (a + 1) % 5, 5) for a in range(5)] + [(a, (a + 1) % 5, 6) for a in range(5)], [gold, hi_, gold, hi_, gold] + [gold2] * 5, 1)
        ball((w0[0] + w0[31]) / 2 + D(0, .024, .010), .0085, RED, 1, 6)
    if c == "leaves":  # a wreath of the forest
        top_()
        for k in range(18):
            a = 2 * math.pi * k / 18; w0 = wrap(.056, -.002, 18); w1 = wrap(.072, .008, 18); b = w0[k] + D(0, .006 * (k % 2), 0); e = w1[(k + 1) % 18] + D(0, .014 * (k % 2), 0); shard(b, e, D(0, .015, 0), D(math.sin(a) * .006, 0, math.cos(a) * .006), ((.20, .42, .14), (.13, .32, .11), (.38, .54, .18))[k % 3])
        for a in (.25, -.5, 1.4, -1.7): ball(wrap(.064, .006, 18)[int(a / 6.283 * 18) % 18], .0105, (.96, .92, .84) if a > 0 else (.95, .58, .10), 0, 6)
    if c == "helm":  # a round cap of bronze with a ridge and guards at the cheeks
        br, br2 = (.62, .40, .14), (.48, .29, .09); rings([wrap(.050, -.018, 14), wrap(.044, .000, 14), wrap(.056, .006, 14), wrap(.062, .006, 14), wrap(.090, .013, 14), wrap(.112, .014, 14, .90), wrap(.130, .006, 14, .52), wrap(.140, 0, 14, .04)], lambda i, j: br if (i + j) % 2 or i < 2 else br2, 1)
        tp = wrap(.140, 0, 14, .04).mean(0); shard(tp + D(0, -.006, 0), tp + D(0, .070, -.014), D(.011, 0, 0), D(0, 0, .011), (.70, .10, .06)); ball(tp, .014, br, 1, 7)
        for s in (1, -1): ngon([A(s * .088, .038, .050), A(s * .090, .038, -.012), A(s * .088, -.034, .008), A(s * .080, -.058, .034), A(s * .080, -.020, .054), A(s * .100, -.004, .020), A(s * .070, -.004, .020)], [(k, (k + 1) % 5, 5) for k in range(5)] + [(k, (k + 1) % 5, 6) for k in range(5)], [br, br2] * 5, 1)
    if c == "flame":  # tongues of copper, for the son of Fire
        band(); top_()
        for k, (a, h) in enumerate(((0, .135), (.5, .105), (-.5, .105), (1.0, .118), (-1.0, .118), (1.55, .085), (-1.55, .085), (2.1, .098), (-2.1, .098), (2.7, .080), (-2.7, .080))): leaf(a, .056, .032 if a else .038, h, 1.11, gold if k % 2 else (.90, .36, .08))
        ball(A(0, .092, .136), .011, (.90, .30, .05), 1, 6)
    if c == "surya":  # the king's crown: three tiers under a rising sun
        band()
        for k in range(2, 10): ball(ring(.053, 1.17)[k], .0068, GREEN if k % 2 else RED, 1, 5)
        rings([ring(a, b, zoff=-.02 * (a - .06)) for a, b in ((.066, 1.02), (.072, 1.10), (.100, 1.06), (.106, 1.12), (.114, 1.08), (.118, .90), (.144, .84), (.150, .90), (.158, .86), (.162, .66), (.184, .58), (.190, .64), (.198, .58), (.202, .34), (.222, .16), (.236, .20), (.250, .03))], lambda i, j: GREEN if i in (2, 6, 10) and j % 2 else gold2 if i in (4, 8, 12) else gold, 1)
        n = 20; C_ = A(0, .112, .138); disc = lambda rad, dz, wv=0: np.array([C_ + D(math.sin(t) * rad * (1 + wv * (i % 2)), math.cos(t) * rad * (1 + wv * (i % 2)), dz) for i, t in enumerate(np.arange(n) * 2 * math.pi / n)])
        rings([disc(.004, -.012), disc(.030, -.008, .85), disc(.029, .000, .78), disc(.026, .006), disc(.022, .003), disc(.004, .014)], lambda i, j: (gold2, gold2, hi_, gold, (.93, .40, .06), 0)[i], 1)
        for a, h in ((.85, .075), (-.85, .075), (1.6, .060), (-1.6, .060)): leaf(a, .056, .030, h, 1.12)
    if c == "vajra":  # high and four-sided, like a thunderbolt set on end
        band(); rows_ = ((.066, 1.02), (.094, 1.12), (.104, 1.02), (.150, .86), (.160, .94), (.168, .84), (.206, .56), (.214, .64), (.222, .54), (.262, .20), (.272, .28), (.296, .03)); rings([ring(a, b, 12, -.05 * (a - .06), -.16) for a, b in rows_], lambda i, j: gold2 if i in (1, 4, 7, 10) else (.42, .08, .30) if j % 4 == 1 and i in (2, 5, 8) else gold, 1)
        for a, h in ((0, .130), (.7, .095), (-.7, .095), (1.4, .080), (-1.4, .080), (2.1, .070), (-2.1, .070)): leaf(a, .056, .034, h, 1.13)
        ball(A(0, .100, .140), .013, (.42, .08, .30), 1, 6)
    if c == "jata":  # hair of the exile, wound in coils on the crown, tied with beads and a flower, the rest falling behind the shoulders
        # strand by strand from an uneven hairline, lying on the scalp, drawn back into the knot
        C0 = np.array([0, .025, -.010]); U_ = HL - C0; R_ = np.linalg.norm(U_, axis=1); U_ = U_ / R_[:, None]; H0 = np.array(hair); rng = np.random.RandomState(3 if r.get("knot") else 7)
        def scalp(p, up): d = np.array(p, float) - C0; d /= np.linalg.norm(d); dt = np.where((R_ < .165) & (HL[:, 1] > -.05), U_ @ d, -1); w = np.maximum(dt - min(.955, np.sort(dt)[-5]), 0) ** 2 + 1e-12 * (dt > 0); return C0 + d * ((w @ R_) / w.sum() + up)
        shades = [tuple(np.minimum(1, H0 * k_)) for k_ in (1.0, .72, 1.45, .86, 1.85, 1.15)]
        for lay, (n_, w0_, up_) in enumerate(((30, .0105, -.0020), (34, .0052, .0052), (22, .0034, .0084))):
            for i in range(n_):
                h = 2 * math.pi * (i + .5 * (lay % 2) + rng.uniform(-.22, .22) * (lay > 0)) / n_ - math.pi; b_ = abs(h); y0 = np.interp(b_, [0, .45, .75, 1.0, 1.35, 1.8, 2.4, 3.15], [.055, .054, .038, .008, -.018, -.028, -.031, -.034]) + rng.uniform(-.0050, .0040) + .006 * lay * rng.uniform(0, 1.6)
                p0 = np.array([math.sin(h) * .078, y0, -.006 + math.cos(h) * .095]); p1 = np.array([math.sin(h + .22 * (-1) ** i * .4) * .030, .125, -.024 + math.cos(h) * .030]); wob = rng.uniform(-.0035, .0035); m = 7; path = []
                for t in np.linspace(0, 1, m): q_ = p0 + (p1 - p0) * t; q_ = q_ + np.array([math.cos(h), 0, -math.sin(h)]) * wob * math.sin(math.pi * t * 1.6); path.append(A(*scalp(q_, up_ * (min(1, t * 5) if lay else 1) - .0030 * (t == 0))))
                wd = [w0_ * k_ for k_ in (.35, .92, 1.08, 1.06, 1.0, .88, .72)]; tube(path, wd, 5, (lambda c0, c1: lambda a, b: c0 if b % 2 else c1)(shades[(i * 5 + lay * 2) % 6], shades[(i * 5 + lay * 2 + 1) % 6]))
        for s in (1, -1):  # and a few hairs that got away: at the temple, before the ear, on the brow
            for k, (x_, y_, z_, dx, dy, dz, w_) in enumerate(((.062, .036, .052, .010, -.062, .004, .0026), (.067, .024, .036, .009, -.078, .000, .0030), (.070, .014, .022, .006, -.050, .006, .0022), (.030, .064, .088, .016, -.016, .010, .0018))):
                if k == 3 and s < 0: continue
                b0 = scalp((s * x_, y_, z_), .002); tube([A(*(b0 + np.array([s * dx * math.sin(t * 2.2), dy * t, dz * math.sin(t * 3)]))) for t in np.linspace(0, 1, 6)], [w_, w_, w_ * .9, w_ * .75, w_ * .5, w_ * .12], 4, shades[(k * 2 + (s > 0)) % 6])
        k0 = r.get("knot", 1.0); wrap = lambda h, y0: [ring(a, b, 12, h) for a, b in y0]
        n = 14; lock = lambda yy, rad, z0, wv: np.array([A(math.sin(a) * rad * (1 + wv * (i % 2)), yy, z0 + math.cos(a) * rad * 1.08 * (1 + wv * (i % 2))) for i, a in enumerate(np.arange(n) * 2 * math.pi / n)]); hue = (hair, hair2, hair, tuple(np.minimum(1, np.array(hair) * 1.6)))
        up1 = lambda t: .092 + (t - .092) * k0; k0 = r.get("knot", 1.0)
        rings([lock(up1(a), b, z_, w_) for a, b, z_, w_ in ((.092, .060, -.018, .10), (.112, .042, -.022, .12), (.124, .031, -.024, .10), (.136, .033, -.026, .14), (.154, .040, -.031, .20), (.174, .039, -.038, .22), (.194, .029, -.046, .20), (.208, .014, -.053, .14), (.213, .001, -.056, 0))], lambda i, j: hue[(j // 2 + (i > 3)) % 4] if j % 2 else hair2)  # matted locks drawn up and bound
        for yy, rad, col, z0 in ((.120, .040, r["band"], -.023), (.127, .040, gold, -.024)): p_ = lock(up1(yy), rad, z0, 0); tube(list(p_) + list(p_[:2]), [.0052] * 16, 5, col, int(col is gold))
        for k in range(12): a = 2 * math.pi * k / 12; ball(A(math.sin(a) * .060, up1(.104), -.020 + math.cos(a) * .064), .0085, WOOD if k % 6 else gold, int(k % 6 == 0), 5)
        f_ = A(0, .108, .034)  # a jewel and its two leaves
        for t_ in (0, 1, -1): shard(f_ + D(0, -.006, 0), f_ + D(t_ * .030, .050 - .016 * abs(t_), .004), D(.012, 0, 0) if not t_ else D(.006, .008 * t_, 0), D(0, 0, .007), gold if not t_ else gold2, 1)
        ball(f_ + D(0, .006, .010), .0085, RED if r.get("tilak") else BLUE, 1, 6)
    if c == "jata" or r.get("fall"):  # long hair behind the shoulders, under a crown too
        for row, (n, l, z0) in enumerate(((7, .235, -.088), (6, .180, -.108))):
            for k in range(n):
                a = (k - (n - 1) / 2) * .30; sn, cs = math.sin(a), math.cos(a)
                b, m, e = (A(sn * .050, .092, -.050 - cs * .022), A(sn * .088, -.020, -.030 - cs * .078), A(sn * .096, -l, -.122 - .010 * (k % 2))) if not row else (A(sn * .064, .030, -.030 - cs * .060), A(sn * .076, -.075, -.036 - cs * .066), A(sn * .084, -l, -.052 - cs * .066))
                w = D(cs * .023, 0, sn * .023); o = D(sn * .010, 0, -.012)
                shard(m, b, w, o, hair if (k + row) % 2 else hair2); shard(m, e, w, o, hair2 if (k + row) % 2 else hair)
    if r.get("bride"):  # her hair is gathered in a low knot at the nape
        ball(A(0, -.070, -.078), .078, hair, 0, 10, (.95, .85, .62)); ball(A(0, -.030, -.066), .074, hair2, 0, 10, (1, .8, .7))
        for k in range(9): a = (k - 4) * .30; ball(A(math.sin(a) * .066, -.066 + .010 * math.cos(3 * a), -.080 - math.cos(a) * .046), .0100, (.97, .95, .90) if k % 2 else (.99, .80, .30), 0, 6)
    if r.get("bride"):  # the jewel in the parting, strings of pearl over the hair, bell earrings
        PEARL = (.95, .92, .84)
        top_ = [A(0, y_, z_) for y_, z_ in ((.108, .050), (.092, .078), (.074, .096))]; tube(top_, [.0032] * 3, 4, gold, 1)
        p = F(0, .050, .006); ball(p, .0105, gold, 1, 7, (1, 1, .5)); ball(p + D(0, 0, .004), .0062, RED, 1, 6); ball(p + D(0, -.012, .001), .0042, PEARL, 0, 5)
        for s in (1, -1):
            e = A(s * .071, -.030, .022); ball(e, .0088, gold, 1, 6); ball(e + D(0, 0, .006), .0048, RED, 1, 5); tube([e + D(0, -.008, 0), e + D(0, -.020, 0)], [.0024] * 2, 4, gold2, 1)
            rs = [np.array([e + D(math.sin(a) * rr, yy, math.cos(a) * rr) for a in np.arange(8) * math.pi / 4]) for yy, rr in ((-.018, .003), (-.026, .010), (-.036, .0135), (-.038, .012), (-.036, .002))]; rings(rs[::-1], gold, 1)
            for k in range(6): ball(e + D(math.sin(k * 1.05) * .0125, -.042, math.cos(k * 1.05) * .0125), .0030, PEARL, 0, 4)
    if ape_ and ape_.get("bear"):  # a small warm light under the brow
        for s in (1, -1):
            p = F(s * .0315, .0010, .0012); oval = lambda w, h, z_: [p + D(math.cos(a) * w, math.sin(a) * h, z_) for a in np.arange(8) * math.pi / 4]
            for w, h, z_, col in ((.0074, .0030, .0004, (.40, .20, .07)), (.0036, .0030, .0014, (.05, .03, .03))): add(oval(w, h, z_), [[0, k, k + 1] for k in range(1, 7)], [col] * 6)
    if r.get("claws"):
        ft = np.array(g["dense"]); fw = g["part"]("toe", "foot") > .4
        for s, sd in ((1, "L"), (-1, "R")):
            bind("DEF-toe." + sd); f_ = ft[g["isin_used"] & fw & (g["x"] * s > 0)]; x0, x1 = np.percentile(f_[f_[:, 2] > np.percentile(f_[:, 2], 75)][:, 0], (6, 94))
            for k in range(5): px = x0 + (x1 - x0) * (k + .5) / 5; n_ = f_[np.abs(f_[:, 0] - px) < .022]; pz = n_[:, 2].max(); shard(np.array([px, .046, pz - .012]), np.array([px, .010, pz + .048]), np.array([.0095, 0, 0]), np.array([0, .011, .004]), (.16, .13, .12))
    detail(q)
    # --- on the body
    top = J["DEF-neck"][1]; bind(spine)
    if r.get("moon"):  # the pale crescent of his kind
        P = [on(.105 * t, top - .125 - .060 * (1 - t * t) - w * (1 - t * t) - .012 * w, .008) for w in (0, .055) for t in np.linspace(-1, 1, 9)]; add(P, [t for a in range(8) for t in ((a, a + 9, a + 10), (a, a + 10, a + 1))], [(.84, .80, .72)] * 16)
    if r.get("janeu"):  # the sacred thread, from the left shoulder to the right hip
        bind(lambda P: np.vstack([q["flesh"]([p]) for p in P])); tube([on(.118 - .27 * t, top - .035 - .42 * t, .006) for t in np.linspace(0, 1, 15)], [.0058] * 15, 5, CREAM)
    bind(q["flesh"])
    for kind in ((r["garland"],) if isinstance(r.get("garland"), str) else r.get("garland") or ()):
        tul = kind == "tulasi"; fl = not kind.startswith("rudraksha"); dep = .40 if tul else .36 if fl else .115 if kind == "rudraksha2" else r.get("drop", .27); way = lambda t: on((.128 if fl or dep == .27 else .082 if kind == "rudraksha2" else .098) * np.sign(t) * abs(t) ** .8, top - .040 - dep * (1 - abs(t) ** 2.0), .016 + .012 * tul + .060 * max(0, abs(t) - .45))
        P = np.array([way(t) for t in np.linspace(-1, 1, 81)]); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; n = int(d[-1] / (.0285 if fl else .0262)) // 2 * 2 + 1
        for i in range(n):
            p = np.array([np.interp(d[-1] * i / (n - 1), d, P[:, a]) for a in range(3)])
            if fl: ball(p, .0165 if i % 2 else .0190, (((.16, .38, .12), (.95, .92, .84), (.12, .30, .10), (.96, .66, .12)) if tul else ((.96, .62, .06), (.86, .10, .06), (.96, .88, .72), (.86, .10, .06)))[i % 4], 0, 6, (1, .8, 1))
            else: ball(p, .0145, WOOD if i % 6 != 3 else gold, int(i % 6 == 3), 6)
        if fl:
            p = on(0, top - .040 - dep, .014); ball(p - [0, .030, 0], .024, (.86, .10, .06), 0, 7); ball(p - [0, .056, 0], .016, (.96, .62, .06), 0, 6)
        elif kind == "rudraksha": p = on(0, top - .040 - dep, .014); ball(p + [0, -.032, .018], .022, (.80, .88, .95), 1, 6)
    if r.get("sun"):  # the sun on his breast
        bind(q["flesh"]); c0 = on(0, q["J"]["DEF-neck"][1] - (r["sun"] if r["sun"] is not True else .175), .012); n = 16; P = [c0 + [math.sin(a) * (.052 if k % 2 else .034), math.cos(a) * (.052 if k % 2 else .034), -.002] for k, a in enumerate(np.arange(n) * 2 * math.pi / n)] + [c0 + [0, 0, .016], c0 - [0, 0, .014]]
        ngon(P, [(k, (k + 1) % n, n) for k in range(n)] + [(k, (k + 1) % n, n + 1) for k in range(n)], [gold if k % 2 else gold2 for k in range(2 * n)], 1); ball(c0 + [0, 0, .010], .018, (.93, .42, .06), 1, 8, (1, 1, .6))
    if r.get("chain"):  # Indra's gift: broad links of gold, down to the belly
        bind(q["flesh"]); top = q["J"]["DEF-neck"][1]; way = lambda t: on(.135 * np.sign(t) * abs(t) ** .8, top - .035 - .30 * (1 - abs(t) ** 2.0), .012 + .060 * max(0, abs(t) - .45)); P = np.array([way(t) for t in np.linspace(-1, 1, 81)]); d_ = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; n = int(d_[-1] / .036) // 2 * 2 + 1
        for i in range(n): p = np.array([np.interp(d_[-1] * i / (n - 1), d_, P[:, a]) for a in range(3)]); ball(p, .022 if i % 2 else .015, gold if i % 2 else gold2, 1, 7, (1, 1.15, .7)); (ball(p + [0, 0, .012], .008, RED if i % 4 == 1 else (.16, .20, .60), 1, 6) if i % 2 else None)
        p = on(0, top - .335, .014); ball(p - [0, .034, 0], .036, gold, 1, 8, (1, 1.1, .5)); ball(p - [0, .034, -.014], .018, (.16, .20, .60), 1, 6)
    if r.get("straps"):  # harness of leather over the breastplate, with buckles and studs of gold
        bind(q["flesh"]); top = q["J"]["DEF-neck"][1]; lea = (.21, .115, .070); W_ = .021
        for s in (1, -1):
            ys = np.linspace(top - .035, 1.0 * q["J"]["DEF-hips"][1] + .105, 9); xs = [.108 + .012 * math.sin(3.14 * t) - .010 * t for t in np.linspace(0, 1, 9)]
            P = [on(s * (x_ + o), y_, .011) for x_, y_ in zip(xs, ys) for o in (-W_, 0, W_)]; T = [t for k in range(8) for j in (0, 1) for t in ([k * 3 + j, k * 3 + j + 3, k * 3 + j + 4], [k * 3 + j, k * 3 + j + 4, k * 3 + j + 1])]
            T = [t if s > 0 else t[::-1] for t in T]; add(P, T + [t[::-1] for t in T], [lea if (k // 2) % 2 else tuple(np.array(lea) * .84) for k in range(len(T))] * 2)
            for o in (-W_, W_): tube([on(s * (x_ + o), y_, .011) for x_, y_ in zip(xs, ys)], [.0036] * 9, 4, tuple(np.array(lea) * .6))
            for k in range(1, 9, 2): p = on(s * xs[k], ys[k], .013); ball(p, .0085, gold, 1, 6, (1, 1, .7))
    if r.get("mane"):  # a mane in broad locks, from the temples round the back of the head, down on the shoulders
        bind("DEF-head"); M0 = np.array(O["hair"]); tone = (M0, M0 * .82, M0 * 1.12 if M0.max() < .8 else M0 * .92)
        def soft(P):  # the ends rest on the shoulders and follow the body
            o = np.zeros((len(P), len(q["GB"]))); y0, y1 = A(0, -.050, 0)[1], A(0, -.20, 0)[1]
            for i_, p in enumerate(np.asarray(P)): t = float(np.clip((y0 - p[1]) / (y0 - y1), 0, 1)) * .75; o[i_, q["gi"]["DEF-head"]] = 1 - t; o[i_, q["gi"]["DEF-spine.003"]] = t
            return o
        bind(soft)
        for row, (y0, k0, ym_, km, y1, k1, n, amax) in enumerate(((.030, 1.00, -.090, 1.22, -.235, 1.36, 11, 1.95), (.045, 1.02, -.060, 1.18, -.165, 1.32, 12, 2.05), (.050, 1.03, -.030, 1.14, -.100, 1.24, 11, 2.12))):
            for k in range(n):
                h = math.pi + (k / (n - 1) * 2 - 1) * (amax - 1.95 + r["mane"]); wv = 1 + .05 * ((k * 7 + row) % 3 - 1); sn, cs_ = math.sin(h), math.cos(h); c_ = -.012
                k0, km, k1 = ((q_ - 1) * r.get("wild", 1) ** 3 + 1 for q_ in (k0, km, k1)) if k == 0 else (k0, km, k1); pt = lambda y_, k_: A(sn * .088 * k_, y_, c_ + cs_ * .108 * k_ * (1.0 if cs_ < 0 else .8)); b, m_, e = pt(y0, k0), pt(ym_ * wv, km), pt(y1 * wv, k1); w_ = D(cs_ * .031, 0, -sn * .031); o_ = D(sn * .015, .002, cs_ * .015); c = tuple(np.minimum(1, tone[(k * 2 + row) % 3]))
                shard(m_, b, w_, o_, c); shard(m_, e, w_, o_, tuple(np.array(c) * .94))
        bind("DEF-head")
    if r.get("frame"):  # and thick locks from the temples down the cheeks into the beard, so that the face looks out of the mane
        bind("DEF-head"); M0 = np.array(O["hair"]); big = r["frame"]; jaw = wrap(-.050, .002, 32); tem = wrap(.036, .001, 32); low_ = wrap(-.090, .004, 32) if big > .8 else wrap(-.080, .002, 32)
        for s in (1, -1):
            for row, ks in enumerate(((8.6, 7.4, 6.2, 5.0), (8.0, 6.8, 5.6, 4.7))):
                for i, k in enumerate(ks):
                    at = lambda W, k_: (lambda f: W[int(math.floor(f)) % 32] * (1 - f % 1) + W[(int(math.floor(f)) + 1) % 32] * (f % 1))(k_ if s > 0 else 31 - k_)
                    h = 2 * math.pi * k / 32 * s; out_ = D(math.sin(h), 0, math.cos(h)); u_ = D(math.cos(h), 0, -math.sin(h)); g_ = .002 + .004 * row
                    b = at(tem, k) + D(0, -.004 - .022 * row - (.050 * (i == 3)), 0); m_ = at(jaw, k) + out_ * (g_ + .008 * big) + D(0, .016 - .030 * row - .010 * (i % 2), 0); e = at(low_, k - .3) + out_ * (.004 + .016 * big * (1 - i / 4)) - D(0, (.030 + .022 * (i % 2) + .030 * row) * big, 0)
                    c = tuple(np.minimum(1, M0 * ((1.14, .92, 1.04, .84)[(i + row * 2) % 4]))); shard(m_, b, u_ * .036, out_ * .014, c); shard(m_, e, u_ * .034, out_ * .012, tuple(np.array(c) * .93))
        for row, (n, y_, z_, l) in enumerate(((5, -.110, .058, .050), (4, -.107, .070, .044))):  # the beard ends in locks too
            for k in range(n):
                a = (k - (n - 1) / 2) * .022; b = A(a, y_, z_ - 7 * a * a); shard(b, b + D(a * .15, -l * big * (1.25 - 14 * abs(a)), -.006), D(.015, 0, 0), D(0, 0, .013), tuple(np.minimum(1, M0 * ((1.10, .90)[(k + row) % 2]))))
    if r.get("frame") and ape_ and ape_.get("full"):  # the full beard: locks from the edge of the muzzle, round under the lip, into the mane
        bind("DEF-head"); M0 = np.array(O["hair"])
        for row, (n, r_, l) in enumerate(((13, 1.13, .050), (12, 1.02, .040))):
            for k in range(n):
                h = (k - (n - 1) / 2) * (2.35 / (n - 1)) * 1.7; bx, by = .0405 * r_ * math.sin(h), -.0645 - .0325 * r_ * math.cos(h); b = F(bx, by, .001 + .002 * row); low = .35 + .65 * max(0, math.cos(h)); ln = l * (1 + 14 * ape_["full"] * max(0, math.cos(h))) * (1 + .14 * ((k * 5) % 3 - 1))
                out_ = D(math.sin(h) * ln * .55, -ln * (.45 + .55 * max(0, math.cos(h))), -ln * .28); side = D(math.cos(h) * .0135, math.sin(h) * .0135, 0); c = tuple(np.minimum(1, M0 * (1.12, .90, 1.02)[(k + row) % 3]))
                shard(b + out_ * .38 + D(0, 0, .006), b, side, D(0, 0, .009), c); shard(b + out_ * .38 + D(0, 0, .006), b + out_, side, D(0, 0, .009), tuple(np.array(c) * .92))
    if r.get("etch"):  # worked gold: a raised border at the neck, the lines of the breast, vines, and a pointed plate over the belly
        bind(q["flesh"]); dk, lt = (.46, .255, .055), tuple(np.minimum(1, np.array(gold) * 1.12)); T_ = q["J"]["DEF-neck"][1]; HB = q["J"]["DEF-hips"][1]; Y0 = T_ - r["sun"]
        def line(pts, w=.0050, c=dk, l=.0055): tube([on(x_, y_, l) for x_, y_ in pts], [w] * len(pts), 4, c, 1)
        L_ = np.linspace
        for o, c, w in ((0, lt, .0055), (.016, dk, .0036)): line([(.086 * math.sin(a), T_ - .036 - o - .060 * (.5 + .5 * math.cos(a))) for a in L_(-1.5, 1.5, 13)], w, c)
        for s in (1, -1):
            for o, c, w in ((0, lt, .0055), (.014, dk, .0036)): line([(s * (.022 + (.135 - .022) * t), Y0 + .012 - o - .040 * math.sin(math.pi * t * .85) + .050 * t * t) for t in L_(.25, 1, 9)], w, c)  # under the breast
            line([(s * (.045 + .046 * math.cos(a) * (1 - a / 9)), Y0 + .095 + .036 * math.sin(a) * (1 - a / 9)) for a in L_(0, 5.6, 15)], .0036)  # a vine curled on each side
            line([(s * (.030 + .042 * t), Y0 + .050 + .030 * math.sin(t * 3)) for t in L_(0, 1, 6)], .0032)
            for o, c, w in ((0, lt, .0050), (.014, dk, .0034)): line([(s * x_, y_) for x_, y_ in ((.0, HB + .105 + o), (.030, HB + .130 + o), (.062, HB + .175 + o * .6), (.074 - o * .5, HB + .225))], w, c)  # the pointed plate
            line([(s * (.030 + .020 * math.cos(a) * (1 - a / 8)), HB + .185 + .018 * math.sin(a) * (1 - a / 8)) for a in L_(0, 5, 12)], .0030)
            for sd in ((s, "L" if s > 0 else "R"),): pass
            for t in (0, 1, 2): line([(s * (.150 + .008 * t), Y0 + .020 - .050 * t), (s * (.142 + .004 * t), Y0 + .000 - .050 * t)], .0034)
    if r.get("swag") and O["low"] > .25:  # the dhoti is drawn round each side in two falls of cloth, one over the other, with woven borders
        rim = q["rim"]; bind(q["hang"]); hips = q["J"]["DEF-hips"][1]; low = O["low"]; c1, c2 = np.array(O["cloth"]), O["trim"]; NH, NV = 13, 7; zf_ = np.array(g["grid"])[:, :, 2]
        ks = np.linspace(-.62, .62, 9); vs = np.linspace(hips + .022, max(low + .02, hips - .36), 7); BP = [rim(math.pi + h, yy, .010 + .006 * (k_ % 2)) for yy in vs for k_, h in enumerate(ks)]  # one fall of cloth closes the back
        BT = [t for i in range(6) for k_ in range(8) for t in ([i * 9 + k_, i * 9 + k_ + 9, i * 9 + k_ + 10], [i * 9 + k_, i * 9 + k_ + 10, i * 9 + k_ + 1])]; BC = [tuple(c1 * (.92 if (k_ // 2) % 2 else .80)) for k_ in range(len(BT))]; add(np.array(BP), BT + [t[::-1] for t in BT], BC + BC)
        for s in (1, -1):
            for lay, (h0, h1, y0_, y1_, lift) in enumerate(((.34, 2.75, low - .015, low + .10, .012), (.40, 2.60, low + .245, low + .085, .034))):
                hs = np.linspace(h0, h1, NH); rows = []
                for iv in range(NV):
                    row = []
                    for k, h in enumerate(hs):
                        t = k / (NH - 1); hem = y0_ + (y1_ - y0_) * (t if lay == 0 else math.sin(t * math.pi / 2)) - .020 * math.sin(math.pi * t); yy = hips + .020 + (hem - hips - .020) * iv / (NV - 1); p = rim(s * h, yy, lift + .007 * (k % 2) * (iv / (NV - 1)))
                        if rows: up_ = rows[-1][k]; cx = q["mid"] * [1, 0, 1]; ru, rn = np.hypot(*(up_ - cx)[[0, 2]]), np.hypot(*(p - cx)[[0, 2]]); p = cx + (p - cx) * [max(1, (ru - .004) / rn), 1, max(1, (ru - .004) / rn)]
                        row.append(p)
                    rows.append(row)
                P = np.array(rows).reshape(-1, 3); T, cs = [], []
                for iv in range(NV - 1):
                    for k in range(NH - 1):
                        a = iv * NH + k; two = [[a, a + NH, a + NH + 1], [a, a + NH + 1, a + 1]]; T += two if s > 0 else [t[::-1] for t in two]
                        cs += [c2 if iv == NV - 2 else tuple(c1 * ((1.0, .86)[k % 2]) * (1.06 if lay else .90))] * 2
                add(P, T + [t[::-1] for t in T], cs + cs)
                for iv in range(1, NV - 2):
                    for k in range(1 + iv % 2, NH - 1, 2):
                        c = (np.array(rows[iv][k]) + rows[iv + 1][k]) / 2; o = (c - q["mid"]) * [1, 0, 1]; o /= np.linalg.norm(o); rt_ = np.array([o[2], 0, -o[0]]) * .0105; u_ = np.array([0, .014, 0]); c = c + o * .003
                        add([c + u_, c + rt_, c - u_, c - rt_, c + o * .005], [[0, 4, 1], [1, 4, 2], [2, 4, 3], [3, 4, 0], [0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]], [r["motif"]] * 8)
                tube(rows[-1], [.0055] * NH, 4, gold, 1); tube(rows[-2], [.0042] * NH, 4, gold, 1)
    if r.get("lion"):  # the lions of Kishkindha: a face of gold on each shoulder, its mane laid back in leaves
        LK = r["lion"] if r["lion"] is not True else 1.18
        for s, sd in ((1, "L"), (-1, "R")):
            bind("pad." + sd if "pad.L" in g["gi"] else "DEF-upper_arm." + sd); j = J["DEF-upper_arm." + sd]; nn = np.array([s * .10, .74, .66]); nn /= np.linalg.norm(nn); up = np.array([-s, 0, 0.]); up -= nn * (up @ nn); up /= np.linalg.norm(up); rt = np.cross(up, nn)
            c0 = j + np.array([s * .052, 0, 0]); near = V[own & (np.linalg.norm(V - c0, axis=1) < .17)] - c0; al = near @ nn - 2.2 * np.linalg.norm(near - np.outer(near @ nn, nn), axis=1); d_ = (near[np.argsort(al)[-6:]] @ nn).max() + .002
            e = lambda a, b, d: c0 + rt * a * LK + up * b * LK + nn * (d_ + d * LK)
            # the shoulder plate under it, three leaves deep
            for t, (rad, d, col) in enumerate(((.108, -.040, gold2), (.092, -.018, gold), (.074, .000, gold2))):
                n = 12; P = [e(math.sin(a) * rad * (1.10 if k % 2 else .94), math.cos(a) * rad * (1.10 if k % 2 else .94), d - .020 * (rad / .1)) for k, a in enumerate(np.arange(n) * 2 * math.pi / n)] + [e(0, 0, d + .022), e(0, 0, d - .05)]
                ngon(P, [(k, (k + 1) % n, n) for k in range(n)] + [(k, (k + 1) % n, n + 1) for k in range(n)], [col if k % 2 else tuple(np.array(col) * .88) for k in range(2 * n)], 1)
            for rad, d, col, th in ((.104, -.052, gold, .0055), (.088, -.030, (.46, .255, .055), .0038), (.070, -.010, gold2, .0040)): tube([e(math.sin(a) * rad, math.cos(a) * rad, d + .004) for a in np.arange(18) * 2 * math.pi / 16], [th] * 18, 5, col, 1)  # raised borders round each plate, and rays
            for a in np.arange(12) * 2 * math.pi / 12 + .26: tube([e(math.sin(a) * .066, math.cos(a) * .066, -.002), e(math.sin(a) * .100, math.cos(a) * .100, -.040)], [.0040, .0028], 4, (.46, .255, .055), 1)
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
                a, b = {"shoulder": ("upperarm01.", "lowerarm01."), "upperarm": ("upperarm01.", "lowerarm01."), "lowerarm": ("lowerarm01.", "wrist."), "lowerleg": ("lowerleg01.", "foot."), "back": ("spine01", "spine05"), "chest": ("spine01", "spine05")}[what]
                a, b = (g["Hd"][k + sd] if k.endswith(".") else np.array([s * .08, yy, -.02]) for k, yy in ((a, 1.50), (b, 1.05))); ax_ = (b - a) / np.linalg.norm(b - a); t = (full - a) @ ax_ / np.linalg.norm(b - a)
                sel = used & (x * s > .02) & {"shoulder": (w("clavicle", "shoulder") > .25) & (y > 1.36), "upperarm": (w("upperarm") > .6) & (t > .02) & ((t < .30) | (t > .66)), "lowerarm": (w("lowerarm") > .6) & (t < .26), "lowerleg": (w("lowerleg") > .6) & (t < .62) & (y < O["low"] + .02), "chest": (g["arm"] < .5) & (z > .02) & (y > 1.12) & (y < 1.44) & (x * s > .03), "back": (g["arm"] < .5) & (z < -.05) & (y > 1.08) & (y < 1.45)}[what]
                c = np.where(sel)[0]
                if not len(c): continue
                for i in rng.choice(c, min(n // 2 if what in ("back", "chest", "lowerleg") else n, len(c)), False):
                    p = full[i]; o = p - a - ax_ * ((p - a) @ ax_) if what not in ("shoulder", "back", "chest") else np.array([0, 0, 1.]) if what == "chest" else np.array([0, 1, 0.]) if what == "shoulder" else np.array([0, 0, -1.]); o = o / (np.linalg.norm(o) + 1e-9); sd_ = np.cross(ax_, o); k = l * (.75 + .5 * rng.rand())
                    way_ = ax_ if what != "shoulder" else np.array([s, -.15, 0.]); shard(p - o * .006, p + way_ * k + o * k * .13, sd_ * l * .33, o * .014, fur if rng.rand() < .6 else fur2 if rng.rand() < .8 or not r.get("ruff") else tuple(np.array(r["ruff"]) * .6))

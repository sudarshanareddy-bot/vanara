"""The lords of all chapters: numbers only. The engine is slice/boss/lord.gd
(giant.gd for the two giants); every key is explained at the top of that file.
    python3 tools/levels/bosses.py
"""
import json, os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "slice", "boss")


def swing(*blows, far=5.0, every=0, **k):
    clips = ["Boss_Cleave", "Boss_Back", "Boss_Hew"]
    return {"kind": "swing", "near": 0, "far": far, "blows": [{"clip": clips[i % 3], "wind": b[0], "arc": b[1], "range": b[2], "dmg": b[3]} for i, b in enumerate(blows)], **({"every": every} if every else {}), **k}


def slam(wind, radius, dmg, open=2.6, far=8.0, **k): return {"kind": "slam", "near": 0, "far": far, "wind": wind, "radius": radius, "dmg": dmg, "open": open, **k}
def rush(wind, dmg, open=3.2, pace=17.0, width=2.6, every=7, **k): return {"kind": "rush", "near": 2.5, "far": 30.0, "wind": wind, "width": width, "pace": pace, "dmg": dmg, "open": open, "tired": 1.3, "every": every, **k}
def hurl(what, shots, dmg, radius=2.2, wind=0.95, near=4.0, every=5, **k): return {"kind": "hurl", "near": near, "far": 40.0, "wind": wind, "what": what, "shots": shots, "radius": radius, "dmg": dmg, "every": every, **k}
def volley(what, shots, dmg, radius=1.5, wind=0.9, near=3.0, every=8, **k): return {"kind": "volley", "near": near, "far": 40.0, "wind": wind, "what": what, "shots": shots, "radius": radius, "dmg": dmg, "every": every, **k}
def quake(rings, dmg, wind=1.1, every=9, **k): return {"kind": "quake", "near": 0, "far": 20.0, "wind": wind, "rings": rings, "dmg": dmg, "every": every, **k}
def lanes(count, dmg, wide=1.8, wind=1.25, every=9, **k): return {"kind": "lanes", "near": 2.0, "far": 40.0, "wind": wind, "count": count, "wide": wide, "dmg": dmg, "every": every, **k}
def copies(count, says, last=10, every=22, open=3.4, **k): return {"kind": "copies", "near": 0, "far": 40.0, "count": count, "last": last, "every": every, "open": open, "says": says, **k}
def pull(dmg, says, last=3.6, force=4.2, every=13, open=2.6, **k): return {"kind": "pull", "near": 3.0, "far": 40.0, "wind": 0.9, "last": last, "force": force, "dmg": dmg, "every": every, "open": open, "says": says, **k}
def gust(dmg, every=13, **k): return {"kind": "gust", "near": 0.0, "far": 40.0, "wind": 0.9, "last": 3.2, "force": 4.0, "dmg": dmg, "every": every, **k}
def summon(who, says, every=26, **k): return {"kind": "summon", "near": 0, "far": 40.0, "who": who.split(), "says": says, "every": every, **k}
def step(dmg, times=1, then="", every=7, **k): return {"kind": "step", "near": 0 if times > 1 else 3.0, "far": 40.0, "gone": 0.65, "times": times, "every": every, "blow": {"clip": "Boss_Hew", "wind": 0.8, "arc": 150, "range": 4.2, "dmg": dmg}, **({"then": then} if then else {}), **k}


# the moves of slice/boss/arts.gd (script="arts"): each belongs to one boss, and the Ten-Faced Guard borrows them all
def uproot(shots, dmg, radius=2.4, every=3, **k): return {"kind": "uproot", "near": 0, "far": 40.0, "wind": 1.0, "what": "timber", "shots": shots, "radius": radius, "dmg": dmg, "every": every, **k}
def seize(dmg, says, last=3.6, force=4.2, every=10, open=3.2, **k): return {"kind": "seize", "near": 2.5, "far": 40.0, "wind": 1.1, "last": last, "force": force, "dmg": dmg, "every": every, "open": open, "says": says, **k}
def ride(dmg, wheel=6, pace=8.5, each=1.7, every_across=7.0, open=3.6, **k): return {"kind": "ride", "near": 0, "far": 60.0, "wind": 1.15, "wheel": wheel, "pace": pace, "each": each, "every_across": every_across, "dmg": dmg, "open": open, **k}
def gallop(dmg, passes=3, falls=2, wind=0.95, pace=21.0, open=3.0, every=3, **k): return {"kind": "gallop", "near": 0, "far": 40.0, "wind": wind, "width": 2.4, "pace": pace, "dmg": dmg, "open": open, "tired": 1.6, "passes": passes, "falls": falls, "every": every, **k}
def stance(dmg, last=2.4, open=2.6, every=11, **k): return {"kind": "stance", "near": 0, "far": 8.0, "last": last, "dmg": dmg, "open": open, "every": every, **k}
def spikes(dmg, count=6, wind=0.9, every=7, **k): return {"kind": "spikes", "near": 2.0, "far": 20.0, "wind": wind, "count": count, "dmg": dmg, "every": every, **k}
def unseen(dmg, shots=4, wind=1.0, every=16, open=3.4, **k): return {"kind": "unseen", "near": 0, "far": 40.0, "wind": wind, "shots": shots, "dmg": dmg, "every": every, "open": open, **k}
def hew(dmg, radius=4.0, wind=1.1, every=2, **k): return {"kind": "hew", "near": 0, "far": 9.0, "wind": wind, "radius": radius, "dmg": dmg, "every": every, **k}
def thrusts(*blows, far=6.0, **k): return {"kind": "swing", "near": 0, "far": far, "blows": [{"clip": "Boss_Lunge", "wind": b[0], "arc": 60, "wide": 1.7, "range": b[1], "dmg": b[2]} for b in blows], **k}


def stage(share, moves, opener="", quick=1.0, pause=(0.8, 1.3), **k): return {"from": share, "pause": list(pause), "quick": quick, **({"opener": opener} if opener else {}), "moves": moves, **k}


PILLARS = [[-8.0, 5.0, 0.3, 0.95], [7.6, -3.8, 1.4, 0.9], [2.5, 8.6, 2.3, 0.95], [-7.6, -7.0, 0.9, 0.85]]
B = {}


def boss(id, name, intro, hp, stages, moves, look=None, scale=1.0, speed=3.6, script="lord", pillars=PILLARS, about="", strain=130, **k):
    B[id] = {"about": about or name, "script": script, "name": name, "intro": intro, "hp": hp, "speed": speed, "smoke_share": 0.35, "open_bonus": 1.35, "strain": strain, "open_by": 3,
             **({"look": look} if look else {}), "scale": scale, "stages": stages, "moves": moves, "arena": {"pillars": pillars, "smoke_height": 1.7}, **k}


# ---------------------------------------------------------------- chapter 2
boss("asura", "The Asura of the Dead Forest", "He rises among the dead trees like a hill that walks. Every one of them thinks the same name: Ravana.", 2700,
     [stage(1.0, {"club": 4, "tree": 6, "quake": 2}, "tree"),
      stage(0.66, {"club": 3, "tree": 6, "quake": 3, "rush": 5}, "tree", says="He has the whole forest to throw",
            guard={"share": 0.35, "by": ["mud", "heavy"], "times": 4, "secs": 8, "says": "The dead bark splits! Strike!", "hint": "Dead bark covers him. Let the rain fill a pit he tore open, and lead him into it"}),
      stage(0.33, {"club3": 4, "tree": 6, "timber3": 3, "quake": 3, "rush": 4}, "timber3", quick=1.12, says="He no longer looks where he treads",
            guard={"share": 0.3, "by": ["mud", "heavy"], "times": 5, "secs": 8, "says": "The dead bark splits! Strike!", "hint": "Rain on the pits. He will walk into them"})],
     {"club": swing((1.0, 170, 5.6, 19), (0.75, 170, 5.6, 17), far=5.8), "club3": swing((0.9, 170, 5.6, 17), (0.65, 170, 5.6, 15), (1.0, 360, 5.6, 20), far=5.8, tired=1.3),
      "tree": uproot(1, 19), "timber3": hurl("timber", 3, 16, 2.5, every=9, open=2.4),
      "quake": quake(1, 14, open=2.0), "rush": rush(1.2, 22)},
     look={"body": "brute", "right": "club", "left": "", "tall": 5.6, "radius": 1.4, "tints": ["8a8468"]}, scale=1.5, script="arts", grove=7, prints=True, mire=4.8, last="I am not... the one you seek...",
     about="The nameless asura of Kishkindha Kanda 48, whom Angada takes for Ravana and fells with his palm.")
boss("asura_giant", "The Asura of the Dead Forest", "The hill opens its eyes and stands up. Angada thinks only one name: Ravana.", 2900,
     [stage(1.0, {"trample": 7, "sweep": 4, "stomp": 2, "palm": 2}, "trample", pause=(0.9, 1.3), asks="print"),
      stage(0.66, {"timber": 5, "sweep2": 5, "trample": 3, "stomp": 2}, "timber", pause=(0.9, 1.3), says="He pulls his foot free and tears out the trees. Dead roots still hang on his arm", asks="roots"),
      stage(0.33, {"trample4": 6, "sweep2": 4, "timber": 3, "stomp": 2}, "trample4", pause=(0.7, 1.1), says="He tears loose, and stamps after Angada", asks="ring")],
     {"trample": {"kind": "trample", "near": 0, "far": 40, "steps": 3, "radius": 3.0, "dmg": 15, "every": 2}, "trample4": {"kind": "trample", "near": 0, "far": 40, "steps": 4, "radius": 3.0, "dmg": 14, "every": 3},
      "sweep": swing((1.25, 150, 9.0, 18), far=9.5, every=4), "sweep2": swing((1.2, 150, 9.0, 16), (0.95, 150, 9.0, 16), far=9.5, every=4, tired=1.2),
      "stomp": {"kind": "stomp", "near": 0, "far": 6.0, "wind": 1.3, "radius": 5.4, "dmg": 22, "every": 7},
      "palm": {"kind": "palm", "near": 0, "far": 40, "wind": 1.5, "radius": 3.4, "dmg": 24, "rest": 3.6, "every": 9, "open": 1}, "timber": hurl("timber", 2, 16, 2.5, every=6)},
     script="asura", speed=1.5, route="man", strikes=5, swat=16, scars=[["arm", 0.12, [-1, 0, -0.6]], ["back", 0.55, [0, 0, -1]], ["head", 0.12, [0, 0, 1]]], tall=14.0, near=7.0, climb=1.0, skin=0.9,
     look={"body": "brute", "right": "", "left": "", "tall": 14.0, "radius": 2.6, "tints": ["8a8468"]}, scale=1.5, pillars=[], soft=9.0, stuck=5.5, needs=3.0, held=10.0, ring_stays=20.0, last="",
     hint="From the ground no blow can wound him. The rain can hold him",
     about="Kishkindha Kanda 48: a huge asura shouts that they are all dead; Angada takes him for Ravana and kills him with his open hand.")
boss("guardian", "Hema's Golden Guardian", "Maya left it here, so that nobody who comes in can leave. It has watched Angada since he came, and it fights as he does.", 3300,
     [stage(1.0, {"cut": 4, "still": 4, "light": 3}, "cut"),
      stage(0.68, {"cut": 3, "mirror": 6, "light": 3, "still": 4}, "mirror", says=["Surya", "Only one of them stands in my light. Look at the ground."]),
      stage(0.36, {"cut3": 4, "mirror4": 4, "light5": 3, "still": 3, "veil": 6}, "veil", quick=1.12, says="The gold goes clear as glass. Only his shadow is left")],
     {"cut": swing((0.95, 160, 4.6, 19), (0.7, 160, 4.6, 17)), "cut3": swing((0.9, 160, 4.6, 17), (0.6, 160, 4.6, 15), (0.95, 360, 4.8, 20), tired=1.4),
      "still": stance(18), "veil": unseen(17, 4, 1.05, shadow=True, says="Gold as clear as glass! Watch for his shadow"), "light": lanes(3, 17), "light5": lanes(5, 16, spread=0.42, open=2.6),
      "mirror": copies(3, "Only the living one casts a shadow", burst=2.8, dmg=13), "mirror4": copies(4, "Four faces, one shadow!", burst=2.8, dmg=14)},
     wall="dust", look={"body": "vikata", "right": "khadga", "left": "", "tall": 3.9, "tints": ["ffffff"]}, scale=1.1, script="arts", adorn=["gold", "crown"],
     guard={"share": 0.25, "by": ["ashvins", "heavy", "dive", "stone"], "times": 2, "secs": 8, "says": "The gold breaks! Strike!", "hint": "Gold does not bleed. Heavy blows break it, and so does a blow from above"},
     last="")
# ---------------------------------------------------------------- chapter 3
boss("seizer", "Chhayagrahi, the Shadow Seizer", "Whoever crosses her sea loses his shadow first, and then his life.", 3000,
     [stage(1.0, {"claw": 4, "seize": 6, "spout": 4}, "seize"),
      stage(0.66, {"claw": 3, "seize": 6, "rain": 4, "dive": 4}, "rain", says="The sea rises behind her", guard={"share": 0.3, "by": ["agni", "fire", "heavy"], "secs": 8, "says": "The shadows burn off her! Strike!", "hint": "Shadows close over every wound. Let her reach for you with a fire between you both"}),
      stage(0.33, {"claw3": 4, "seize2": 5, "rain": 4, "dive3": 5, "spouts": 4}, "dive3", quick=1.12, says="Your shadow no longer obeys you", guard={"share": 0.25, "by": ["agni", "fire", "heavy"], "secs": 7, "says": "The light holds her! Strike!", "hint": "The shadows heal her. Bring the fire back"})],
     {"claw": swing((0.9, 160, 4.4, 18), (0.65, 160, 4.4, 16)), "claw3": swing((0.85, 160, 4.4, 16), (0.6, 160, 4.4, 15), (0.95, 360, 4.6, 19), tired=1.3),
      "seize": seize(18, "She reaches for your shadow! Keep a fire between you and her"), "seize2": seize(20, "Your shadow! Put a fire between you and her", force=5.0, every=9),
      "spout": lanes(2, 16, 2.0), "spouts": lanes(4, 15, 2.0, open=2.4), "rain": volley("stone", 8, 13), "dive": step(18), "dive3": step(12, 3, "", 11)},
     wall="spray", look={"body": "sorcerer", "right": "", "left": "", "tall": 3.6, "radius": 0.9, "tints": ["4f8f94"]}, scale=1.75, script="arts", fires=5, lit=2, last="Then go... son of light... the way is open...",
     about="Simhika in Valmiki's Ramayana (Sundara Kanda 1): she seizes Hanuman by his shadow. Chhayagrahi means shadow seizer.")
# ---------------------------------------------------------------- chapter 4
boss("makara", "Makara of the Deep", "The chains of Ravana are sunk into its flesh. It is mad with pain, and it is devouring the bridge.", 3000,
     [stage(1.0, {"bite": 5, "spit": 4}, "spit", pause=(0.9, 1.4)), stage(0.66, {"bite": 6, "spit": 4, "wave": 4, "drink": 3}, "wave", pause=(0.8, 1.2), says="The whole sea turns about it"),
      stage(0.33, {"bite": 6, "spit6": 4, "wave2": 4, "drink": 3}, "wave2", quick=1.15, pause=(0.7, 1.1), says="One chain still holds it")],
     {"bite": {"kind": "palm", "near": 0, "far": 40, "wind": 1.3, "radius": 3.4, "dmg": 26, "rest": 4.5, "every": 6, "open": 1}, "spit": volley("stone", 5, 13, 1.7, near=0), "spit6": volley("stone", 9, 12, 1.7, near=0),
      "wave": quake(1, 15, 1.2), "wave2": quake(3, 14, 1.2, every=10), "drink": pull(16, "It is swallowing the sea! Get behind a stone!", every=15)},
     script="giant", speed=0.0, route="beast", strikes=5, tall=8.0, arm=11.0, grab=4.2, climb=0.75, skin=0.9, bleeds=False, wall="spray", look={"tall": 8.0, "radius": 2.4, "hp": 3000},
     end="mercy", last="The last chain falls. The great beast looks at you for a long moment. Then the whirlpool closes, and the sea is still.", hint="No weapon can pierce its scales. When it bites the rock, climb its neck and break the chains")
# ---------------------------------------------------------------- chapter 5
boss("indrajit", "Indrajit, Son of Ravana", "He bound the king of the gods in chains, and took the name Conqueror of Indra. Indra's grandson stands before him.", 3000,
     [stage(1.0, {"ride": 9}, "ride"), stage(0.66, {"arrows": 4, "cut": 4, "step": 4, "lanes": 3}, "cut", says="His chariot burns. He does not look back at it"),
      stage(0.33, {"arrows12": 4, "cut3": 5, "lanes5": 3, "hunt": 4}, "arrows12", quick=1.15, says="He is no longer smiling")],
     {"ride": ride(12), "arrows": volley("arrow", 6, 10, 1.4, open=2.0), "arrows12": volley("arrow", 13, 10, 1.4, each=0.2, open=2.6), "cut": swing((0.8, 150, 4.0, 17), (0.6, 150, 4.0, 15)), "cut3": swing((0.75, 150, 4.0, 15), (0.55, 150, 4.0, 14), (0.85, 360, 4.2, 18), tired=1.3),
      "step": step(16), "hunt": step(13, 3, "", 10), "lanes": lanes(3, 16, 1.5), "lanes5": lanes(5, 15, 1.5, spread=0.4, open=2.4)},
     look={"body": "sorcerer", "right": "khadga", "left": "bow", "tall": 2.5, "radius": 0.6, "tints": ["c8a060"]}, scale=1.25, speed=4.2, script="arts", adorn=["crown"], end="smoke", last="You fight well by daylight, son of Vali. Now fight what no eye has ever seen.",
     about="Angada wrecks Indrajit's chariot on the first day and kills his horses and driver (Yuddha Kanda 43 and 44).")
boss("indrajit_gate", "Indrajit, Son of Ravana", "He bound the king of the gods in chains. No enemy has ever made him set foot on the ground.", 2400,
     [stage(1.0, {"ride": 9}, "ride"), stage(0.5, {"ride2": 9}, "ride2", quick=1.12, says="One wheel is cracked! He whips the horses on")],
     {"ride": ride(11, wheel=7, open=3.4), "ride2": ride(12, wheel=8, pace=9.2, each=1.35, every_across=5.2, open=3.4)},
     look={"body": "sorcerer", "right": "khadga", "left": "bow", "tall": 2.5, "radius": 0.6, "tints": ["c8a060"]}, scale=1.25, speed=4.2, script="charioteer", adorn=["crown"], end="smoke", last="",
     hint="Send his arrows back at him, strike the wheels, or let him drive against a stone",
     about="Chapter 9 rework: the chariot is the whole fight (Yuddha Kanda 44).")
boss("vajradamshtra", "Vajradamshtra, Diamond Tusk", "He wore a dead woman's face, and cursed a holy man for sport. His teeth are diamonds, and his laughter is like falling stones.", 3000,
     [stage(1.0, {"cut": 4, "grow": 5, "shards": 2}, "cut"), stage(0.66, {"cut": 3, "rush": 4, "shards": 3, "grow": 5}, "rush", says="The broken crystal grows again, and sharper"),
      stage(0.33, {"cut3": 4, "rush": 4, "shards9": 3, "grow8": 5}, "shards9", quick=1.15, says="He tears the crystals out of his own flesh")],
     {"cut": swing((0.95, 170, 4.4, 20), (0.7, 170, 4.4, 18)), "cut3": swing((0.85, 170, 4.4, 17), (0.6, 170, 4.4, 16), (0.95, 360, 4.6, 21), tired=1.4), "grow": spikes(19), "grow8": spikes(18, 8, 0.8, open=2.4),
      "shards": volley("jewel", 6, 13, 1.5, open=2.0), "shards9": volley("jewel", 9, 12, 1.5, each=0.2, open=2.4), "rush": rush(1.15, 23)},
     look={"body": "vikata", "right": "khadga", "left": "", "tall": 3.4, "tints": ["9aa6b8"]}, scale=0.95, adorn=["crystals", "crown"],
     script="arts", guard={"share": 0.2, "by": ["dive", "stone"], "times": 2, "secs": 9, "says": "The diamond cracks! Strike!", "hint": "No blow from the front can cut him. Come down on him from above"},
     last="The hermit... so it was he... who sent you...", about="Killed by Angada in a sword duel, Yuddha Kanda 54.")
# The Stealer of Faces, chapter 9: every face fights as its owner does (slice/boss/facetaker.gd)
def mask(says, **wears): return {"kind": "mask", "near": 0, "far": 60.0, "wears": wears, "says": says}
def thrust(wind, dmg, reach=5.4): return {"clip": "Boss_Lunge", "wind": wind, "arc": 60, "range": reach, "wide": 1.6, "dmg": dmg}
boss("face_thief", "Vajradamshtra, Diamond Tusk", "He can take any face that he has seen. Under all of them there is none of his own.", 2400,
     [stage(1.0, {"club": 6, "fires": 4, "lanes": 2}, "nila", pause=(0.5, 0.9)),
      stage(0.76, {"spear": 6, "spring": 3, "crowd": 5}, "chapala", pause=(0.45, 0.85), says="Nila's face tears like a cloth"),
      stage(0.5, {"mace": 5, "mace3": 4, "stance": 3, "dash": 3}, "angada", pause=(0.6, 1.0), says="He strikes the old wall, and the water breaks in"),
      stage(0.25, {"sword": 5, "sword4": 5, "dash": 2, "grow": 3, "shards": 2}, "none", quick=1.08, pause=(0.4, 0.8), says="He reaches for another face. There is none left",
            guard={"share": 0.3, "by": ["parry", "dive", "heavy"], "times": 3, "cracks": 3, "secs": 8, "says": "The diamond is broken! Strike!", "hint": "Your blows glance off the diamond. Parry his sword, and it cracks"})],
     {"nila": mask("Nila's face, and Nila's fire. But fire dies in water: stand in a pool when he throws", poly="nila", right="club", tall=2.35),
      "club": swing((0.9, 150, 4.0, 17), (0.65, 150, 4.0, 15)), "fires": {**hurl("fire", 3, 12, 2.3, 1.0, near=2.0, every=11, open=1.6), "kind": "fires", "stays": 6.0}, "lanes": lanes(3, 16, 1.5, open=2.2),
      "chapala": mask("Chapala's face, and Chapala's spear. She strikes quickly, and three times", poly="chapala", right="spear", tall=2.2),
      "spear": {"kind": "swing", "near": 0, "far": 6.4, "blows": [thrust(0.78, 14), thrust(0.6, 13), thrust(0.85, 17, 6.0)], "tired": 0.9},
      "spring": {**step(17, 2, every=9), "says": "He is gone. Watch for the spear"},
      "crowd": {**copies(4, "Five of her. Only one leaves diamond light on the ground. Strike that one", every=17, open=3.6), "glint": True, "burst": 2.2, "dmg": 10},
      "angada": mask("Your own face. He waits for you to strike first, and he strikes back", poly="angada", right="gada", tall=2.35),
      "mace": swing((0.85, 160, 4.2, 18), (0.62, 160, 4.2, 16)), "mace3": swing((0.75, 160, 4.2, 15), (0.95, 160, 4.2, 16), (0.6, 170, 4.4, 20), every=5, tired=1.2),
      "stance": {"kind": "stance", "near": 0, "far": 9.0, "last": 1.9, "dmg": 12, "every": 11, "open": 2.8}, "dash": rush(1.05, 21, every=8),
      "none": {"kind": "mask", "near": 0, "far": 60.0, "wears": {}, "says": "No face at all, only diamond. Parry his sword, and it cracks"},
      "sword": swing((0.85, 170, 4.4, 18), (0.65, 170, 4.4, 17)), "sword4": swing((0.8, 170, 4.4, 15), (0.6, 170, 4.4, 14), (0.95, 170, 4.4, 15), (0.62, 180, 4.6, 19), every=6, tired=1.3),
      "grow": spikes(17), "shards": volley("jewel", 6, 12, 1.5, open=2.0)},
     look={"body": "vikata", "right": "khadga", "left": "", "tall": 3.1, "tints": ["9aa6b8"]}, scale=0.95, adorn=[],
     script="facetaker", last="", about="Chapter 9: the faces are ours, from \"a conjurer\" (Yuddha Kanda 53, 54) and the Adhyatma Ramayana. Angada kills him in single combat.")
boss("kumbhakarna", "Kumbhakarna", "He told Ravana that this war was wrong. He came to die in it, for he would not leave his brother alone.", 4000,
     [stage(1.0, {"palm": 5, "stomp": 3, "quake": 3, "trample": 3}, "palm", pause=(1.0, 1.5)), stage(0.75, {"palm2": 5, "trample": 4, "stomp": 2, "rocks": 4}, "rocks", pause=(0.9, 1.3), says="He has felt you. He tears at his own shoulder to reach you"),
      stage(0.5, {"palm2": 5, "trample": 4, "quake": 4, "rocks": 3}, "quake", pause=(0.9, 1.3), says="Half his armour lies broken in the sand"),
      stage(0.25, {"palm2": 5, "trample4": 4, "quake3": 4, "rocks": 4}, "quake3", quick=1.15, pause=(0.7, 1.1), says="His blood runs like a river, and still he goes on towards Rama")],
     {"palm": {"kind": "palm", "near": 0, "far": 40, "wind": 1.5, "radius": 3.6, "dmg": 28, "rest": 5.0, "every": 5, "open": 1}, "palm2": {"kind": "palm", "near": 0, "far": 40, "wind": 1.4, "radius": 3.6, "dmg": 26, "rest": 4.6, "every": 5, "twice": 0.4, "open": 1},
      "trample": {"kind": "trample", "near": 0, "far": 40, "steps": 3, "radius": 3.0, "dmg": 15, "every": 9}, "trample4": {"kind": "trample", "near": 0, "far": 40, "steps": 4, "radius": 3.0, "dmg": 14, "every": 9}, "stomp": {"kind": "stomp", "near": 0, "far": 7.0, "wind": 1.3, "radius": 5.0, "dmg": 26, "every": 6},
      "quake": quake(1, 16, 1.3), "quake3": quake(3, 14, 1.3, every=11), "rocks": hurl("stone", 3, 16, 2.4, near=8.0, every=9)},
     script="giant", speed=1.3, route="man", strikes=7, swat=20,
     scars=[["arm", 0.12, [-1, 0, -0.6]], ["back", 0.45, [0, 0, -1]], ["back", 0.75, [0.5, 0, -1]], ["head", 0.5, [0, 0, -1]]], tall=11.0, near=8.0, arm=8.5, grab=4.0, climb=0.8, skin=0.9,
     look={"body": "vikata", "right": "", "left": "", "tall": 11.0, "radius": 2.6, "tints": ["8a6a52"]}, scale=3.0, pillars=[], end="mercy", last="You have your father's heart, little one. I am weary. Let Rama come. Tell my brother... that I kept faith with him.",
     hint="From the ground no blow can wound him. When his hand strikes the earth, climb it")
boss("kumbha", "Kumbhakarna", "He told Ravana that he was wrong. Then he asked for his spear.", 3600,
     [stage(1.0, {"palm": 6, "trample": 3, "stomp": 2}, "palm", pause=(1.6, 2.4), binds=1),
      stage(0.66, {"palm": 6, "trample": 3, "quake": 2, "rocks": 2}, "palm", pause=(1.5, 2.2), binds=2, says="He has seen the ropes now. One leg will not be enough"),
      stage(0.33, {"palm": 6, "trample": 4, "quake": 3, "rocks": 3}, "palm", pause=(1.3, 2.0), binds="tower", says="He pulls the stones out like weeds. Only something greater will hold him")],
     {"palm": {"kind": "palm", "near": 0, "far": 60, "wind": 1.6, "radius": 3.8, "dmg": 24, "rest": 5.5, "every": 5, "open": 1},
      "trample": {"kind": "trample", "near": 0, "far": 60, "steps": 3, "radius": 3.2, "dmg": 15, "every": 9}, "stomp": {"kind": "stomp", "near": 0, "far": 7.0, "wind": 1.5, "radius": 5.2, "dmg": 20, "every": 9},
      "quake": quake(1, 14, 1.3, every=11), "rocks": hurl("stone", 2, 15, 2.4, near=12.0, every=11)},
     script="kumbha", speed=1.5, route="man", strikes=6, swat=16, kneels=14.0,
     scars=[["arm", 0.12, [-1, 0, -0.6]], ["back", 0.6, [0.3, 0, -1]], ["head", 0.5, [0, 0, -1]]], tall=13.0, near=9.0, arm=8.5, grab=4.0, climb=1.0, skin=0.9,
     look={"body": "vikata", "right": "", "left": "", "tall": 13.0, "radius": 2.6, "tints": ["8a6a52"]}, scale=3.0, pillars=[], end="mercy", last="Ah. That's enough, little one.",
     hint="No blow from the ground can stop him. Bring him to his knees with ropes and stones", about="Yuddha Kanda 67. Ropes and stones are ours.")
boss("narantaka", "Narantaka", "A lance of fire, a horse as swift as thought, and behind him a road of the dead.", 3300,
     [stage(1.0, {"lance": 7, "sweep": 3}, "lance", says="", guard={"share": 0.2, "by": ["fist", "heavy", "dive"], "times": 2, "secs": 7, "says": "He reels in the saddle! Strike!", "hint": "He sits high above you. Heavy blows and dives can reach him"}),
      stage(0.66, {"thrust": 6, "sweep": 4, "spear": 3}, "thrust", says="His horse has fallen. He rises, and comes for you on foot", guard={}),
      stage(0.33, {"fists": 6, "rush": 4, "quake": 2}, "fists", quick=1.15, says="His weapons are broken. He comes with his bare hands", bare=True)],
     {"lance": gallop(23), "sweep": swing((0.9, 180, 4.6, 18), (0.7, 180, 4.6, 16)), "sweep3": swing((0.8, 180, 4.2, 16), (0.6, 180, 4.2, 15), (0.9, 360, 4.4, 19), tired=1.3),
      "thrust": thrusts((0.85, 5.6, 17), (0.62, 5.6, 14), (0.62, 5.8, 16), tired=1.2), "fists": swing((0.7, 150, 3.8, 15), (0.62, 150, 3.8, 13), (0.62, 150, 3.8, 13), (0.8, 170, 4.0, 19), tired=1.5),
      "rush": rush(1.1, 21), "spear": volley("arrow", 5, 13, 1.4, open=2.2), "quake": quake(2, 14, open=2.0)},
     look={"body": "warrior", "right": "spear", "left": "", "tall": 3.0, "radius": 0.9, "tints": ["b05a48"]}, scale=1.35, speed=4.4, script="arts", adorn=["horse", "crown"], last="Without... a weapon...",
     about="Yuddha Kanda 69: his lance breaks on Angada's chest, Angada kills the horse and then the rider with his fist.")
# the hill road (The Road of the Wounded): slice/boss/horseman.gd
boss("horseman", "Narantaka", "A son of Ravana, on the fastest horse in Lanka. Nothing that stood on a road has ever stopped him.", 3100,
     [stage(1.0, {"course": 6, "skim": 6, "sweep": 3}, "course", says=""),
      stage(0.55, {"fists": 7, "feint": 5, "rush": 3, "block": 3}, "fists", quick=1.05, says="The horse will not rise again. He throws his broken lance away, and comes for you with his bare hands", bare=True)],
     {"course": {"kind": "course", "near": 0, "far": 90.0, "wind": 1.45, "pace": 20.0, "dmg": 24, "passes": 2, "falls": 3, "open": 4.6, "tired": 1.6, "every": 9},
      "skim": {"kind": "skim", "near": 0, "far": 90.0, "pace": 12.5, "dmg": 17, "every": 4},
      "sweep": swing((0.9, 180, 4.6, 16), (0.7, 180, 4.6, 14)),
      "fists": swing((0.7, 150, 3.8, 14), (0.62, 150, 3.8, 12), (0.62, 150, 3.8, 12), (0.85, 170, 4.0, 18), tired=1.4),
      "feint": swing((1.15, 150, 3.8, 18), (0.6, 150, 3.8, 12), (0.95, 170, 4.0, 18), tired=1.4),
      "rush": rush(1.1, 20), "block": hurl("stone", 2, 15, 2.0, open=2.4)},
     look={"body": "warrior", "right": "spear", "left": "", "tall": 3.0, "radius": 0.9, "tints": ["b05a48"]}, scale=1.35, speed=4.4, script="horseman", adorn=["horse", "crown"], last="Without... a weapon...",
     about="Yuddha Kanda 69: his lance breaks on Angada's chest, Angada kills the horse, is knocked senseless for a moment, and then kills the rider with his fist.")
boss("indrajit2", "Indrajit, Unseen", "He stands by the black altar, and laughs, and his voice comes from every side. When his rite is done, no one can ever kill him.", 3000,
     [stage(1.0, {"veil": 6, "snakes": 3, "cut": 4}, "veil"), stage(0.7, {"veil": 5, "ghosts": 6, "snakes": 3, "cut": 3}, "ghosts", says="He speaks one word, and there are four of him"),
      stage(0.36, {"veil6": 5, "arrows14": 4, "ghosts5": 4, "hunt": 3, "cut3": 4}, "arrows14", quick=1.18, says="The fire on the altar dies. For the first time in his life he is afraid")],
     {"arrows": volley("arrow", 8, 12, 1.4), "arrows14": volley("arrow", 15, 11, 1.4, each=0.18, open=2.6), "veil": unseen(13), "veil6": unseen(12, 6, 0.9, every=14), "snakes": lanes(3, 17, 1.6), "lanes": lanes(4, 16, 1.5, spread=0.45), "lanes5": lanes(6, 15, 1.5, spread=0.36, open=2.6),
      "hunt": step(12, 3, "", 9), "cut": swing((0.75, 150, 4.0, 18), (0.62, 150, 4.0, 16)), "cut3": swing((0.7, 150, 4.0, 16), (0.62, 150, 4.0, 15), (0.85, 360, 4.2, 19), tired=1.3),
      "ghosts": copies(3, "Only one of them casts a shadow. Sunlight burns the others", burst=2.6, dmg=12), "ghosts5": copies(5, "Five lies and one truth", burst=2.6, dmg=13)},
     look={"body": "sorcerer", "right": "khadga", "left": "bow", "tall": 2.5, "radius": 0.6, "tints": ["8f86b0"]}, scale=1.25, speed=4.4, script="arts", adorn=["crown"], smoky=True,
     guard={"share": 0.3, "by": ["surya", "heavy"], "secs": 7, "says": "The light has found him! Strike!", "hint": "Your blows pass through him. Find him while he is unseen, or strike hard"}, last="Father... the fire... is out...")
def leaves(dmg, shots=3, wind=1.0, walk=3.6, every=9, open=3.6, **k): return {"kind": "leaves", "near": 0, "far": 40.0, "wind": wind, "shots": shots, "walk": walk, "fooled": 2.8, "dmg": dmg, "every": every, "open": open, "says": "Nobody sees him. But the fallen leaves move where he walks", **k}
boss("indrajit3", "Indrajit, Unseen", "His fire is out, and no spell protects him now. Only his own art does: no eye can find him.", 2600,
     [stage(1.0, {"leaves": 7, "snakes": 3, "cut": 3}, "leaves", near=15), stage(0.7, {"leaves": 5, "ghosts": 6, "snakes": 2, "cut": 3}, "ghosts", says="He speaks one word, and there are four of him", near=10.5),
      stage(0.36, {"leaves4": 6, "arrows14": 3, "ghosts4": 4, "cut3": 4}, "leaves4", quick=1.12, says="He has the trunk at his back now", near=7.5)],
     {"arrows14": volley("arrow", 13, 11, 1.4, each=0.2, open=2.6), "leaves": leaves(13), "leaves4": leaves(12, 4, 0.9, 2.9, pace=3.6), "snakes": lanes(3, 17, 1.6),
      "cut": swing((0.75, 150, 4.0, 18), (0.62, 150, 4.0, 16)), "cut3": swing((0.7, 150, 4.0, 16), (0.62, 150, 4.0, 15), (0.85, 360, 4.2, 19), tired=1.3),
      "ghosts": copies(3, "Only one of them moves the leaves when he walks", burst=2.6, dmg=12), "ghosts4": copies(4, "Four lies and one truth. Look at the leaves", burst=2.6, dmg=13)},
     look={"body": "sorcerer", "right": "khadga", "left": "bow", "tall": 2.5, "radius": 0.6, "tints": ["8f86b0"]}, scale=1.25, speed=4.4, script="leaf_stalker", adorn=["crown"], smoky=True, pillars=[],
     guard={"share": 0.3, "by": ["heavy"], "secs": 7, "says": "Now he cannot slip away! Strike!", "hint": "Your blows pass through him. Strike him while he hides, where the leaves move"},
     about="Yuddha Kanda 87 to 90, under the banyan of Nikumbhila. He is not killed here: Lakshmana does that in the scene that follows.")
boss("mahaparshva", "Mahaparshva", "The last general of Lanka. He has sworn to Ravana that no one on the left shall live, and Laghu holds the left.", 3700,
     [stage(1.0, {"mace": 4, "hew": 6, "rocks": 2}, "hew"), stage(0.66, {"mace": 4, "hew": 6, "rush": 3, "call": 3}, "call", says="He walks over the fallen, and does not look down"),
      stage(0.33, {"mace3": 5, "hew": 6, "rush": 3, "quake3": 3}, "hew", quick=1.18, says="He looks only at the gate now")],
     {"mace": swing((1.0, 180, 4.8, 21), (0.75, 180, 4.8, 19)), "mace3": swing((0.85, 180, 4.8, 18), (0.6, 180, 4.8, 17), (0.95, 360, 5.0, 23), tired=1.4), "hew": hew(28), "rocks": hurl("stone", 2, 17),
      "rush": rush(1.1, 24), "quake3": quake(3, 11, open=2.2), "call": summon("warrior scout archer", "Ravana's guard closes in", 40)},
     look={"body": "brute", "right": "parashu", "left": "", "tall": 3.7, "radius": 1.1, "tints": ["a86a5a"]}, scale=1.4, script="arts", mire=5.0, adorn=["crown"], last="The gate is yours... look now... what it has cost you...",
     about="Killed by Angada, Yuddha Kanda 98.")
def wall_climb(shots, dmg, radius=2.6, every=17, gap=1.5, **k): return {"kind": "wall", "near": 0, "far": 60.0, "wind": 1.0, "shots": shots, "radius": radius, "dmg": dmg, "gap": gap, "every": every, **k}


boss("vikarala", "Vikarala, the Breaker of Gates", "He came over the wall to fetch the spy. The night is black, and so is he.", 1750,
     [stage(1.0, {"club": 5, "rush": 4}, "club", sky=7.0),
      stage(0.66, {"club": 4, "wall": 9, "rush": 3}, "wall", says="He goes where the lightning does not find him", sky=12.0),
      stage(0.33, {"club3": 5, "drag": 5, "rush": 3}, "fells", quick=1.1, says="He tears down every light in the yard")],
     {"club": swing((1.05, 170, 4.6, 17), (0.8, 170, 4.6, 15)), "club3": swing((0.95, 170, 4.6, 16), (0.75, 170, 4.6, 14), (1.05, 360, 4.6, 18), tired=1.4),
      "rush": rush(1.25, 20, open=2.6, every=8), "wall": wall_climb(3, 14), "fells": {"kind": "fells", "near": 0, "far": 60.0, "every": 9999},
      "drag": {**pull(12, "He drags you towards the pool. Get a pillar between you, or roll away", last=3.0, every=13, open=2.2), "kind": "drag", "near": 0}},
     look={"body": "brute", "right": "club", "left": "", "tall": 4.2, "radius": 1.1, "tints": ["7c5a52"]}, scale=1.5, script="vikarala", pillars=[], mire=4.6, last="The south... will bury you... son of Vali.",
     lamps=[[-8.5, 3.0], [8.5, 6.5], [0.5, -9.0]], pool=[4.5, 7.5], high=[-1.5, 15.0, 3.4], wall="storm",
     about="Ours, a side story, not from Valmiki's Ramayana.")
G = lambda gift, says, hint, share=0.12: {"share": share, "by": [gift] if isinstance(gift, str) else gift, "secs": 9, "says": says, "hint": hint}
HV = ["heavy"]  # the slower way with every face: seven blows of both hands


def face(own, says, hint, secs=7.0, by=()): return {"by": [own, *by, *HV], "says": says, "hint": hint, "secs": secs, "share": 0.12, "times": 7, "wants": own if own not in OWN else OWN[own]}


OWN = {"behind": "ashvins", "pool": "indra", "stone": "vishvakarma"}
boss("tenfaced", "The Ten-Faced Guard", "Ravana's last guard. It has one body and ten faces, and every face is a power that he stole.", 4000,
     [stage(1.0, {"cut": 5, "thrust": 3}, "cut", says="", lends="ashvins", turns=2.6, shield=True, guard=face("behind", "He cannot face you both! Strike!", "The first face turns its shield to whoever strikes. Somebody must stand behind it")),
      stage(0.9, {"cut3": 5, "thrust": 3, "flurry": 3}, "cut3", says="The second face: bronze", lends="indra", guard=face("pool", "The water carries the lightning into him! Strike!", "The second face is bronze. Lead him into the water, and call the lightning")),
      stage(0.8, {"smoke": 6, "cut": 3, "scouts": 9}, "scouts", says="The third face: smoke", lends="vayu", flood=True, guard=face("vayu", "The wind has taken his smoke! Strike!", "The third face is smoke. Let the wind have it")),
      stage(0.7, {"lanes": 5, "cut": 4}, "lanes", says="The fourth face: the burning forest", lends="varuna", burns=True, guard=face("varuna", "The fire is out, and the mud holds him! Strike!", "The fourth face walks in flames. Let it rain on him", by=["wet"])),
      stage(0.6, {"ghosts": 6, "cut": 4, "thrust": 2}, "ghosts", says="The fifth face: the liar", lends="surya", guard=face("surya", "The Sun has found the true one! Strike!", "The fifth face is a lie. Only one of them throws a shadow in the sunlight")),
      stage(0.5, {"spikes": 4, "flurry": 4, "cut3": 3}, "spikes", says="The sixth face: thorns", lends="agni", thorns=5, guard=face("agni", "The thorns burn! Strike!", "The sixth face is thorns, and they hurt whoever strikes them. Thorns burn", by=["fire"])),
      stage(0.4, {"quake": 3, "rocks": 2, "cut3": 4, "guards": 5}, "quake", says="The seventh face: the mountain", lends="ocean", heavy=0.13, guard=face("ocean", "The sea lifts him off his feet! Strike!", "The seventh face is so heavy that nothing moves it. Let the sea carry it, as it carried the bridge")),
      stage(0.3, {"snakes": 5, "flurry": 4, "thrust": 2}, "snakes", says="The eighth face: the serpents", lends="garuda", guard=face("garuda", "The serpents flee from your wings! Strike!", "Serpents fear one bird only. Call his wings", secs=9.0)),
      stage(0.2, {"rush": 5, "flurry": 3, "cut3": 3}, "rush", says="The ninth face: the chariot", lends="vishvakarma", guard=face("stone", "He has run into the stone! Strike!", "The ninth face runs like a chariot. Raise a stone in its way")),
      stage(0.1, {"cut": 1}, "", hush=True, silent=True, father=True, wears={"poly": "vali", "right": "", "left": ""}, guard={})],
     {"flurry": swing((1.05, 150, 4.4, 9), (0.7, 150, 4.4, 8), (0.7, 150, 4.4, 8), (1.15, 360, 4.6, 14), tired=1.7, every=9), "scouts": summon("scout scout", "Two of his men come out of the smoke", 45, once=True), "guards": summon("shield", "One of his men comes to help him. Parry him, and he stands open", 60, once=True),
      "cut": swing((0.95, 150, 4.4, 16), (0.7, 150, 4.4, 14), tired=1.0), "cut3": swing((0.85, 150, 4.4, 15), (0.65, 150, 4.4, 14), (0.95, 360, 4.6, 17), tired=1.3), "thrust": thrusts((1.0, 6.5, 16), tired=1.1),
      "smoke": step(14, 2, "", 6), "ghosts": copies(8, "Nine of him. Only one throws a shadow", last=12, every=14), "spikes": spikes(15, 6, every=6), "rush": rush(1.05, 19, every=3),
      "lanes": lanes(4, 14, 1.4, 1.6, spread=0.5, every=5), "quake": quake(2, 12, every=6), "rocks": hurl("stone", 2, 14, 2.4, every=6), "snakes": hurl("serpent", 4, 11, 1.7, near=2.5, every=4, open=2.0)},
     look={"body": "vikata", "right": "khadga", "left": "", "tall": 3.8, "tints": ["9a6058"]}, scale=1.05, script="ten", pools=[[-6.5, 4.5, 3.2], [6.8, -4.0, 3.0]], grove=5, adorn=["masks"], end="hollow", strain=200)
# ---------------------------------------------------------------- chapter 6
boss("shuka", "Shuka of the Borrowed Forms", "He has no king now, and no home, and the curse is tearing him apart. He would rather die than remember.", 3000,
     [stage(1.0, {"cut": 4, "smoke": 5, "rain": 2}, "smoke", says=""), stage(0.75, {"seize": 5, "rain": 4, "cut": 3}, "seize", says="He takes the shape of the Shadow Seizer", tint="4f8f94", wears={"poly": "r_seizer", "right": ""}),
      stage(0.5, {"ghosts": 5, "veil": 4, "arrows": 3, "cut": 3}, "ghosts", says="He takes the shape of Indrajit", tint="8f86b0", wears={"poly": "r_indrajit", "right": "khadga"}), stage(0.25, {"cut3": 6, "rush": 3}, "cut3", yields=14, quick=1.0, says="He takes the shape of Vali. Angada does not turn away", tint="c89058", wears={"poly": "vali", "right": "gada"}, stays_him=True)],
     {"cut": swing((0.9, 150, 4.0, 16), (0.7, 150, 4.0, 14)), "cut3": swing((0.8, 150, 4.0, 15), (0.6, 150, 4.0, 14), (0.9, 360, 4.2, 17), tired=1.4), "smoke": step(14, 2, "", 7), "veil": unseen(13, 3), "seize": seize(14, "He reaches for your shadow! Keep a fire between you and him"),
      "rain": volley("stone", 7, 12, open=2.2), "ghosts": copies(4, "He hides among shadows of himself. Only one casts his own", burst=2.6, dmg=10), "arrows": volley("arrow", 9, 10, 1.4, open=2.0), "rush": rush(1.1, 19)},
     look={"body": "sorcerer", "right": "staff", "left": "", "tall": 2.3, "radius": 0.6, "tints": ["8fb070"]}, scale=1.15, script="arts", fires=4, lit=2, end="mercy", last="Strike, son of Vali. I beg you. Let me not wake again and remember.",
     about="Fought once and not killed: Angada puts the mace down. The curse is from the Adhyatma Ramayana.")

def tough(b, dmg=1.2, hp=1.12, pause=0.72, opens=0.88, quick=1.06):
    """After the first playtest: less breath between his moves, harder blows, shorter openings."""
    b["hp"] = int(round(b["hp"] * hp, -2))
    for s in b["stages"]:
        s["pause"] = [round(x * pause, 2) for x in s["pause"]]
        s["quick"] = round(s["quick"] * quick, 2)
    for m in b["moves"].values():
        if "dmg" in m:
            m["dmg"] = round(m["dmg"] * dmg)
        if "open" in m:
            m["open"] = round(m["open"] * opens, 2)
        for q in m.get("blows", []) + ([m["blow"]] if "blow" in m else []):
            q["dmg"] = round(q["dmg"] * dmg)


# whose body each has in flat planes (slice/poly/cast), and who is a woman
# ---------------------------------------------------------------- chapter 1, The Forbidden Hill
boss("feller", "The Tree-Feller", "Captain of the woodcutters. He has cut down a whole hill to bring one prince to the ground, and his men have closed the way out with stakes.", 2300,
     [stage(1.0, {"cut": 4, "trunk": 2}, "cut"),
      stage(0.70, {"cut": 3, "trunk": 5, "trunks": 3}, "trunks", says="He had cut these trees half through before you came. Five are left", calls=True),
      stage(0.42, {"cut": 3, "trunk": 3}, "cut", says="One more tree, boy. Then you'll have to stand on the ground, and your father's curse will do the rest.", calls=True),
      stage(0.20, {"three": 9}, "three", says="The water runs out over the ground, and the ground holds him")],
     {"cut": swing((1.0, 160, 3.5, 17), (0.75, 160, 3.5, 15), far=4.0), "three": swing((1.05, 160, 3.5, 16), (0.85, 160, 3.5, 14), (1.1, 360, 3.6, 18), far=40.0, tired=1.2),
      "trunk": hurl("timber", 1, 16, 2.3), "trunks": hurl("timber", 2, 14, 2.3, every=8, open=2.4),
      "fell": {"kind": "fell", "near": 0, "far": 60.0, "wind": 1.0, "stuck": 2.0, "strokes": 2, "every": 2.0},
      "last": {"kind": "fell", "near": 0, "far": 60.0, "wind": 1.2, "stuck": 2.4, "strokes": 3}},
     look={"body": "vikata", "right": "broadaxe", "left": "", "tall": 2.5, "radius": 0.75, "poly": "o_feller", "ways": "r_vikata", "man": True}, script="feller", wall="stakes", pillars=[], trees="court_trees", altar="altar", leave=[9, 5, 1, 0], met=3,
     last="Enough. It was only work, boy. Somebody paid me for this hill.", end="mercy", about="Ours, not from Valmiki's Ramayana: a man, as tall as men get; captain of the woodcutters on Rishyamuka.")
# ---------------------------------------------------------------- the hunters' leader: chapter 1, Fire in the Sacred Grove, and chapter 3, A Stranger in the Palace
KARKASHA = {"body": "vikata", "right": "broadaxe", "left": "", "tall": 2.15, "radius": 0.6, "poly": "o_karkasha", "ways": "r_vikarala", "man": True}
boss("karkasha", "Karkasha, the Hunters' Leader", "He hunts whatever he is paid to hunt, and he likes to come at it from behind.", 2350,
     [stage(1.0, {"cut": 5, "step": 6, "pots": 2}, "step"),
      stage(0.66, {"cut": 3, "step": 5, "rope": 6, "pots": 3}, "rope", says="He takes the rope from his shoulder", calls=True),
      stage(0.33, {"cut3": 5, "hunt": 5, "rope": 3, "pots": 2}, "hunt", quick=1.1, says="He dips his axe in burning pitch")],
     {"cut": swing((0.95, 160, 3.3, 17), (0.7, 160, 3.3, 15), far=3.8), "cut3": swing((0.9, 160, 3.3, 16), (0.65, 160, 3.3, 14), (1.0, 360, 3.3, 17), far=3.8, tired=1.4),
      "step": {"kind": "step", "near": 2.0, "far": 30.0, "gone": 0.7, "times": 1, "every": 4, "blow": {"clip": "Boss_Hew", "wind": 0.95, "arc": 140, "range": 3.4, "dmg": 18}},
      "hunt": {"kind": "step", "near": 0, "far": 30.0, "gone": 0.6, "times": 2, "every": 8, "blow": {"clip": "Boss_Hew", "wind": 0.9, "arc": 140, "range": 3.4, "dmg": 15}},
      "rope": {**pull(12, "He has a rope on you! Roll to slip out of it", last=3.2, every=9, open=2.4), "near": 3.0},
      "pots": {"kind": "coals", "near": 5.0, "far": 30.0, "wind": 0.95, "shots": 3, "dmg": 8, "every": 6}},
     look=dict(KARKASHA), script="karkasha", escapes=True, last="", about="Ours, not from Valmiki's Ramayana: a man who hunts and burns for pay.")
boss("karkasha2", "Karkasha", "He came over the wall on a rope to fetch the spy, and his men have barred the stairs. He is black with soot, and the night is dark.", 1900,
     [stage(1.0, {"cut": 5, "rush": 4}, "cut", sky=7.0),
      stage(0.66, {"cut": 4, "wall": 9, "rush": 3}, "wall", says="He goes back up his rope, out of the light", sky=12.0),
      stage(0.33, {"cut3": 5, "drag": 5, "rush": 3}, "fells", quick=1.1, says="He puts out every lamp in the yard")],
     {"cut": swing((1.0, 160, 3.3, 17), (0.75, 160, 3.3, 15), far=3.8), "cut3": swing((0.9, 160, 3.3, 16), (0.7, 160, 3.3, 14), (1.0, 360, 3.3, 17), far=3.8, tired=1.4),
      "rush": rush(1.2, 18, open=2.6, every=8), "wall": {**wall_climb(3, 13), "radius": 2.2}, "fells": {"kind": "fells", "near": 0, "far": 60.0, "every": 9999},
      "drag": {**pull(12, "He has a rope on you and drags you towards the pool. Roll to slip out of it", last=3.0, every=13, open=2.2), "kind": "drag", "near": 0}},
     look=dict(KARKASHA), script="vikarala", pillars=[], mire=4.6, end="mercy", last="Enough. Nobody pays me to die here.",
     lamps=[[-8.5, 3.0], [8.5, 6.5], [0.5, -9.0]], pool=[4.5, 7.5], high=[-1.5, 15.0, 3.4], wall="stakes", bars=[[-1.7, -16.0, 0], [1.7, -16.0, 0]], hold=30, about="Ours, not from Valmiki's Ramayana.")
# ---------------------------------------------------------------- chapter 8, The Far Shore
def swell(dmg, wind=1.3, pace=9.5, every=12, open=1.8, **k): return {"kind": "swell", "near": 0, "far": 60.0, "wind": wind, "pace": pace, "dmg": dmg, "every": every, "open": open, **k}
boss("tide_warden", "The Warden of the Shore", "He has held this beach for Ravana for a hundred years. Nobody has ever landed on it.", 4000,
     [stage(1.0, {"thrust": 5, "thrust2": 4, "rush": 2}, "thrust",
            guard={"share": 0.22, "by": ["ocean", "heavy"], "times": 4, "parries": 2, "secs": 7.5, "says": "His shield is down! Strike!", "hint": "Your blows glance off his shield. Parry his spear, or send the sea at him"}),
      stage(0.55, {"cut3": 5, "cut4": 4, "rush": 2, "swell": 5}, "swell", quick=1.06, says="He throws his shield away. Behind you the tide is coming in", tide=1.0, secs=10, wears={"poly": "r_general", "right": "khadga", "left": "khadga"}),
      stage(0.22, {"cut4": 6, "swell": 5, "cut3": 3}, "cut4", quick=1.14, says="The sea stands to his knees, and he does not give a step", tide=1.45, secs=12)],
     {"thrust": thrusts((1.0, 6.2, 17), far=7.0), "thrust2": thrusts((0.95, 6.2, 15), (0.7, 6.2, 15), far=7.0), "rush": rush(1.1, 20, open=2.4, every=9),
      "cut3": swing((0.85, 170, 4.4, 15), (0.55, 170, 4.4, 13), (0.8, 170, 4.6, 17), tired=0.8), "cut4": swing((0.85, 170, 4.4, 13), (0.56, 170, 4.4, 12), (0.56, 170, 4.4, 12), (0.95, 360, 4.6, 18), tired=1.4),
      "swell": swell(18)},
     look={"body": "vikata", "right": "spear", "left": "shield", "tall": 3.2, "radius": 0.9, "tints": ["8a94a0"]}, scale=1.1, script="tide_warden", wall="open", pillars=[], shore=108.0,
     last="The sea... has let you through...", about="Side story: a nameless captain of the watch on the beach. Valmiki's Ramayana tells of no fight at the landing.")
# ---------------------------------------------------------------- sub bosses (step "champion", slice/tasks/champion.gd): short fights halfway, each with one question
def man(poly, ways, right, left="", tall=2.05, radius=0.6): return {"body": "vikata", "right": right, "left": left, "tall": tall, "radius": radius, "poly": poly, "ways": ways, "man": True}
def orc(poly, right, left="", tall=2.9, body="vikata", radius=0.8): return {"body": body, "right": right, "left": left, "tall": tall, "radius": radius, "poly": poly}
SUB = {}
LONGER = {"s_bhara": 1.9, "s_kanka": 2.3, "s_jalaka": 2.2, "s_shosha": 2.1, "s_andha": 2.0, "s_dhala": 1.3, "s_nauka": 1.5}  # measured 1 Jan: with their first health the test player needed only 22 to 56 s
def sub(id, name, intro, hp, stages, moves, look, **k):
    SUB[id] = hp
    boss(id, name, intro, hp, stages, moves, look=look, pillars=[], script=k.pop("script", "arts"), last=k.pop("last", ""), about="Ours, not from Valmiki's Ramayana.", **k)


MAN = {"wall": "stakes", "end": "mercy"}
# chapter 1: a bull of a man (step aside), a thrower of burning oil (keep moving), a man with a rope (roll out of it)
sub("s_bhara", "Bhara, the Gate Guard", "He broke this gate open with his shoulder, and he means to keep it shut with the same shoulder.", 620,
    [stage(1.0, {"slam": 4, "rush": 5, "cut": 3}, "rush"), stage(0.5, {"slam": 4, "rush2": 6, "cut": 3}, "rush2", quick=1.08, says="He lowers his head like a bull")],
    {"slam": slam(1.15, 4.2, 18, 2.6), "rush": rush(1.15, 18, 3.0), "rush2": rush(1.0, 18, 3.0, pace=19.0, every=4), "cut": swing((1.0, 160, 3.4, 15), (0.8, 160, 3.4, 14), far=4.0)},
    man("o_brute", "r_brute", "cudgel", tall=2.45, radius=0.75), last="All right! Go through. My shoulder hurts.", **MAN)
sub("s_kanka", "Kanka, Chief of the Oil Thieves", "The whole valley's oil was going to make him rich. Now it burns on this hill for everyone to see.", 650,
    [stage(1.0, {"pots": 5, "cut": 4}, "pots"), stage(0.5, {"pots5": 5, "cut3": 4, "rush": 3}, "pots5", quick=1.1, says="He throws everything he has left")],
    {"pots": {"kind": "coals", "near": 3.0, "far": 30.0, "wind": 0.95, "shots": 3, "dmg": 9, "every": 4, "open": 2.0}, "pots5": {"kind": "coals", "near": 3.0, "far": 30.0, "wind": 0.9, "shots": 5, "dmg": 9, "every": 5, "open": 2.6},
     "cut": swing((0.95, 160, 3.3, 15), (0.7, 160, 3.3, 13), far=3.8), "cut3": swing((0.9, 160, 3.3, 14), (0.65, 160, 3.3, 13), (1.0, 360, 3.4, 16), far=3.8, tired=1.4), "rush": rush(1.15, 15, 2.8)},
    man("o_leader", "r_general", "broadaxe", tall=2.1), last="Keep your lamp. There isn't a drop left for me anyway.", **MAN)
sub("s_jalaka", "Jalaka, the Snare Setter", "Every snare on this hill is his work. He never comes close to anything that is not tied up.", 650,
    [stage(1.0, {"rope": 5, "pike": 4}, "rope"), stage(0.5, {"rope": 5, "pike3": 4, "rush": 4}, "pike3", quick=1.08, says="He grips the pike with both hands")],
    {"rope": {**pull(13, "He has a rope on you! Roll to slip out of it", last=3.0, every=7, open=2.8), "near": 2.5}, "pike": thrusts((0.95, 5.0, 15), (0.7, 5.0, 13)), "pike3": thrusts((0.9, 5.0, 14), (0.65, 5.0, 12), (0.65, 5.4, 15), tired=1.5), "rush": rush(1.15, 15, 2.8)},
    man("o_trapper", "r_scout", "pike", tall=2.0), last="Enough! Cut the rope, cut it. I'm going home.", **MAN)
# chapter 2: nobody gets past his shield from the front: the twin stands behind him
sub("s_dhala", "Dhala, the Temple Robber", "He carried this shield out of a king's grave. He never lets anyone stand behind him.", 850,
    [stage(1.0, {"cut": 4, "rush": 4, "slam": 3}, "cut", guard={"share": 0.2, "by": ["ashvins", "heavy", "dive"], "times": 3, "secs": 8, "says": "Struck from behind! Strike!", "hint": "His shield stops everything from the front. Let your golden twin stand behind him"}),
     stage(0.5, {"cut3": 4, "rush": 4, "slam": 3}, "cut3", quick=1.1, says="He holds the shield closer", guard={"share": 0.2, "by": ["ashvins", "heavy", "dive"], "times": 3, "secs": 8, "says": "Struck from behind! Strike!", "hint": "Let your golden twin stand behind him"})],
    {"cut": swing((0.95, 160, 3.4, 16), (0.7, 160, 3.4, 14), far=4.0), "cut3": swing((0.9, 160, 3.4, 15), (0.65, 160, 3.4, 13), (1.0, 360, 3.5, 17), far=4.0, tired=1.4), "rush": rush(1.1, 16, 2.8), "slam": slam(1.1, 3.8, 17, 2.4)},
    man("o_shield", "r_shield", "axe", "targe", tall=2.2, radius=0.65), last="Two of you. That isn't fair. Take the gold, I don't want it.", **MAN)
# chapter 3: logs on a wet ridge; bronze that calls the lightning
sub("s_kharaka", "Kharaka, the Log Man", "The flood brought him a whole forest of loose logs, and he is strong enough to throw them.", 800,
    [stage(1.0, {"logs": 5, "slam": 4, "cut": 2}, "logs"), stage(0.5, {"logs3": 5, "slam": 4, "rush": 4}, "logs3", quick=1.08, says="He takes three at once")],
    {"logs": hurl("timber", 1, 16, 2.3, every=3), "logs3": hurl("timber", 3, 14, 2.3, every=6, open=2.6), "slam": slam(1.1, 4.2, 18, 2.6), "cut": swing((1.0, 160, 3.5, 16), (0.8, 160, 3.5, 14), far=4.0), "rush": rush(1.1, 17, 2.8)},
    man("o_brute", "r_brute", "cudgel", tall=2.5, radius=0.75), last="Stop, stop! No more lightning!", **MAN)
sub("s_kota", "Kota, Captain of the Fort", "He found a dead king's bronze in the flooded armoury, and he has worn it ever since. No blade goes through it.", 900,
    [stage(1.0, {"cut": 4, "rush": 4, "slam": 3}, "cut", guard={"share": 0.2, "by": ["indra", "heavy"], "times": 4, "secs": 9, "says": "The lightning runs through the bronze! Strike!", "hint": "Blades slide off the bronze. Lightning loves bronze"}),
     stage(0.5, {"cut3": 4, "arrows": 4, "rush": 4}, "arrows", quick=1.1, says="He calls to his archers on the wall", guard={"share": 0.2, "by": ["indra", "heavy"], "times": 4, "secs": 9, "says": "The lightning runs through the bronze! Strike!", "hint": "Call the lightning down on the bronze again"})],
    {"cut": swing((0.95, 160, 3.4, 17), (0.7, 160, 3.4, 15), far=4.0), "cut3": swing((0.9, 160, 3.4, 15), (0.65, 160, 3.4, 14), (1.0, 360, 3.5, 18), far=4.0, tired=1.4), "rush": rush(1.1, 17, 2.8), "slam": slam(1.1, 4.0, 18, 2.4), "arrows": volley("arrow", 7, 10, 1.4, open=2.4)},
    man("o_leader", "r_general", "broadaxe", tall=2.25, radius=0.65), last="Take it off me! It's burning hot! Take it off!", **MAN)
# 1 January, second round: the king of the looters (he throws the city's own goods, calls his men, charges), the man who came over the palace wall (he leaps out of sight)
sub("s_grasa", "Grasa, King of the Looters", "Two kings are fighting outside the gate. He thinks that makes him the king in here.", 720,
    [stage(1.0, {"goods": 4, "cut": 4, "men": 2}, "goods"), stage(0.5, {"goods3": 4, "rush": 4, "slam": 4}, "rush", quick=1.1, says="He drops the sack and comes with both hands")],
    {"goods": hurl("timber", 1, 14, 2.2, every=3), "goods3": hurl("timber", 3, 13, 2.2, every=6, open=2.6), "cut": swing((0.95, 160, 3.4, 15), (0.75, 160, 3.4, 14), far=4.0), "rush": rush(1.1, 16, 2.8), "slam": slam(1.1, 4.0, 17, 2.4),
     "men": summon("scout scout", "He whistles, and two more climb out of a window", every=30)},
    man("o_brute", "r_brute", "cudgel", tall=2.45, radius=0.72), last="Take it back! Take all of it back! I never wanted the jars anyway.", **MAN)
sub("s_sandhi", "Sandhi, the Wall Climber", "He has been in every palace in the south, and no guard has ever seen him twice.", 760,
    [stage(1.0, {"step": 5, "pike": 4}, "step"), stage(0.5, {"hunt": 5, "pike3": 5, "arrows": 3}, "hunt", quick=1.1, says="He jumps from shadow to shadow")],
    {"step": {"kind": "step", "near": 0.0, "far": 30.0, "gone": 0.65, "times": 1, "every": 3, "blow": {"clip": "Boss_Lunge", "wind": 0.9, "arc": 120, "range": 3.2, "dmg": 15}},
     "hunt": {"kind": "step", "near": 0, "far": 30.0, "gone": 0.55, "times": 2, "every": 6, "blow": {"clip": "Boss_Lunge", "wind": 0.85, "arc": 120, "range": 3.2, "dmg": 14}},
     "pike": thrusts((0.9, 5.0, 15), (0.65, 5.0, 14)), "pike3": thrusts((0.85, 5.0, 14), (0.6, 5.0, 13), (0.65, 5.4, 15), tired=1.5), "arrows": volley("arrow", 5, 9, 1.4, open=2.2)},
    man("o_knife", "r_stalker", "knife", tall=2.0, radius=0.5), speed=4.2, script="karkasha", last="He paid me for one night. One night! Nobody said anything about you.", **MAN)
# chapter 4: nets and beasts' whips; a man behind a shield on a windy landing; the knife in the smoke
sub("s_mriga", "Mriga, the Beast Catcher", "He has sold bears and elephants in chains. He would like to sell a prince.", 900,
    [stage(1.0, {"rope": 5, "pike": 4, "men": 2}, "rope"), stage(0.5, {"rope": 4, "pike3": 5, "rush": 4}, "pike3", quick=1.12, says="He has stopped thinking about the price")],
    {"rope": {**pull(14, "He has a rope on you! Roll to slip out of it", last=3.0, every=6, open=2.8), "near": 2.5}, "pike": thrusts((0.9, 5.2, 16), (0.65, 5.2, 14)), "pike3": thrusts((0.85, 5.2, 15), (0.6, 5.2, 13), (0.6, 5.6, 16), tired=1.5), "rush": rush(1.05, 17, 2.8), "men": summon("scout scout", "He whistles for his trappers", every=30)},
    man("o_trapper", "r_scout", "pike", tall=2.15), last="Take the bears! Take them! I'll catch fish from now on.", **MAN)
sub("s_nauka", "Nauka, the River Robbers' Captain", "Every boat on this river has paid him. He stands behind his shield and lets others come to him.", 950,
    [stage(1.0, {"cut": 4, "arrows": 4, "rush": 3}, "arrows", guard={"share": 0.2, "by": ["vayu", "heavy"], "times": 4, "secs": 9, "says": "The wind tears his shield aside! Strike!", "hint": "He hides behind that great shield. A strong wind would take it out of his hand"}),
     stage(0.5, {"cut3": 4, "arrows10": 4, "slam": 4}, "arrows10", quick=1.1, says="All his archers at once!", guard={"share": 0.2, "by": ["vayu", "heavy"], "times": 4, "secs": 9, "says": "The wind tears his shield aside! Strike!", "hint": "Send the wind against his shield again"})],
    {"cut": swing((0.9, 160, 3.4, 17), (0.65, 160, 3.4, 15), far=4.0), "cut3": swing((0.85, 160, 3.4, 15), (0.6, 160, 3.4, 14), (0.95, 360, 3.5, 18), far=4.0, tired=1.4), "arrows": volley("arrow", 6, 11, 1.4, open=2.2), "arrows10": volley("arrow", 10, 11, 1.4, each=0.2, open=2.6), "rush": rush(1.05, 17, 2.8), "slam": slam(1.1, 4.0, 18, 2.6)},
    man("o_shield", "r_shield", "axe", "targe", tall=2.25, radius=0.65), last="The river is yours. Nobody pays today.", **MAN)
sub("s_churika", "Churika, the Knife in the Smoke", "Nobody in the smoke has ever seen his face. They only ever felt the knife.", 800,
    [stage(1.0, {"step": 6, "cut": 3}, "step"), stage(0.5, {"hunt": 6, "cut3": 4, "pots": 2}, "hunt", quick=1.12, says="Now he comes from every side")],
    {"step": {"kind": "step", "near": 0.0, "far": 30.0, "gone": 0.65, "times": 1, "every": 3, "blow": {"clip": "Boss_Lunge", "wind": 0.85, "arc": 120, "range": 3.2, "dmg": 16}},
     "hunt": {"kind": "step", "near": 0, "far": 30.0, "gone": 0.55, "times": 3, "every": 6, "blow": {"clip": "Boss_Lunge", "wind": 0.8, "arc": 120, "range": 3.2, "dmg": 14}},
     "cut": swing((0.8, 150, 3.0, 14), (0.6, 150, 3.0, 13), far=3.6), "cut3": swing((0.75, 150, 3.0, 13), (0.6, 150, 3.0, 12), (0.85, 360, 3.2, 16), far=3.6, tired=1.5), "pots": {"kind": "coals", "near": 5.0, "far": 30.0, "wind": 0.9, "shots": 3, "dmg": 9, "every": 6, "open": 2.0}},
    man("o_knife", "r_stalker", "knife", tall=1.95, radius=0.5), speed=4.4, script="karkasha", last="You see me. Nobody sees me...", **MAN)
# chapter 5, rakshasas: one who pounds the dry ground, one baked hard who must be rained on
sub("s_shosha", "Shosha, Drinker of Wells", "He drank the sage's last well, and then he lay down on top of it to sleep.", 1050,
    [stage(1.0, {"slam": 4, "quake": 4, "cut": 3}, "quake"), stage(0.5, {"quake2": 5, "rush": 5, "cut3": 4}, "rush", quick=1.1, says="He is thirsty again")],
    {"slam": slam(1.1, 4.6, 20, 2.6), "quake": quake(1, 14, every=6, open=2.4), "quake2": quake(2, 14, every=8, open=2.4), "rush": rush(1.1, 20, 3.0), "cut": swing((0.95, 160, 4.2, 18), (0.7, 160, 4.2, 16)), "cut3": swing((0.9, 160, 4.2, 16), (0.65, 160, 4.2, 15), (0.95, 360, 4.4, 19), tired=1.4)},
    orc("r_brute", "club", tall=3.3, body="brute", radius=0.95), wall="dust", last="So... dry...")
sub("s_kathora", "Kathora, the Baked One", "He lay so long on the burning plateau that his hide has turned to clay. Blades only scratch it.", 1100,
    [stage(1.0, {"cut": 4, "shards": 4, "rush": 4}, "shards", guard={"share": 0.2, "by": ["varuna", "wet", "mud", "heavy"], "times": 4, "secs": 9, "says": "The clay goes soft! Strike!", "hint": "His hide is baked as hard as a pot. Clay goes soft in the rain"}),
     stage(0.5, {"cut3": 4, "grow": 4, "shards9": 4, "rush": 3}, "grow", quick=1.1, says="The sun has baked him hard again", guard={"share": 0.2, "by": ["varuna", "wet", "mud", "heavy"], "times": 4, "secs": 9, "says": "The clay goes soft! Strike!", "hint": "Let it rain on him again"})],
    {"cut": swing((0.95, 160, 4.0, 18), (0.7, 160, 4.0, 16)), "cut3": swing((0.9, 160, 4.0, 16), (0.65, 160, 4.0, 15), (0.95, 360, 4.2, 19), tired=1.4), "shards": volley("stone", 5, 12, 1.5, open=2.2), "shards9": volley("stone", 8, 12, 1.5, each=0.2, open=2.6), "rush": rush(1.1, 19, 2.8), "grow": spikes(17, open=2.0)},
    orc("r_general", "khadga", tall=2.9), wall="dust", last="Rain... I had forgotten... rain...")
# chapter 6: the eldest of those who crawl, and a captain whom only his shadow gives away
sub("s_andha", "Andha, Eldest of the Crawlers", "It has never seen the sun. It hears every step in the cave, and it is very old and very hungry.", 1100,
    [stage(1.0, {"claw": 4, "leap": 5, "call": 2}, "leap"), stage(0.5, {"claw3": 4, "leap3": 5, "seize": 4}, "leap3", quick=1.12, says="It stops crawling and stands up")],
    {"claw": swing((0.9, 160, 4.0, 17), (0.65, 160, 4.0, 15)), "claw3": swing((0.85, 160, 4.0, 15), (0.6, 160, 4.0, 14), (0.9, 360, 4.2, 18), tired=1.4), "leap": slam(1.05, 4.2, 19, 2.6, far=20.0), "leap3": rush(1.0, 18, 2.8, pace=19.0),
     "seize": seize(15, "Long arms out of the dark! Run from it", open=2.8), "call": summon("ghoul ghoul", "It screams, and something answers", every=30)},
    orc("r_ghoul", "", tall=3.1, body="brute", radius=0.85), wall="embers", last="")
sub("s_chhadma", "Chhadma, the Borrowed Shape", "It wears the shape of a captain, and it can wear it four times over. Only one of them has a shadow.", 1150,
    [stage(1.0, {"cut": 4, "two": 5, "lanes": 3}, "cut"), stage(0.5, {"cut3": 4, "four": 5, "step": 4, "lanes": 3}, "four", quick=1.1, says="Four faces, one shadow")],
    {"cut": swing((0.9, 160, 3.8, 18), (0.65, 160, 3.8, 16)), "cut3": swing((0.85, 160, 3.8, 16), (0.6, 160, 3.8, 15), (0.9, 360, 4.0, 19), tired=1.4), "lanes": lanes(3, 15, open=2.4), "step": step(16),
     "two": copies(3, "Only the living one casts a shadow", burst=2.8, dmg=12), "four": copies(4, "Look for the one with a shadow", burst=2.8, dmg=12)},
    orc("r_general", "khadga", tall=2.7), wall="embers", last="")
# chapter 9: the man who kept the serpents; they lie round him like armour and fear only wings
_COILS = {"share": 0.2, "by": ["garuda", "heavy"], "times": 4, "secs": 9, "says": "The serpents let go of him! Strike!", "hint": "Serpents lie round him like armour. They fear nothing but Garuda's wings"}
sub("s_nagapala", "Nagapala, Keeper of the Serpents", "He fed Indrajit's serpents with his own hand. Now the last of them lie round his arms and his chest.", 1150,
    [stage(1.0, {"cut": 4, "lash": 4, "step": 3}, "lash", guard=_COILS),
     stage(0.5, {"cut3": 4, "lash2": 5, "rush": 4, "call": 2}, "lash2", quick=1.1, says="The serpents come back to him", guard={**_COILS, "hint": "Open the wings close to him again"})],
    {"cut": swing((0.9, 160, 4.0, 16), (0.65, 160, 4.0, 14)), "cut3": swing((0.85, 160, 4.0, 14), (0.6, 160, 4.0, 13), (0.9, 360, 4.2, 17), tired=1.4), "lash": lanes(3, 14, open=2.4), "lash2": lanes(5, 14, open=2.6),
     "step": step(14), "rush": rush(1.05, 16, 2.8), "call": summon("scout warrior", "Two of his men run to help him", every=30)},
    orc("r_general", "khadga", tall=2.9), wall="dust", last="They're... gone. All of them.")
# chapter 7: the shore. The sea obeys one of them, one throws fire; two hate every light, and only fire gets through to them; one comes by night
_DARK = {"share": 0.2, "by": ["agni", "heavy"], "times": 4, "secs": 9, "says": "The fire has him! Strike!"}
sub("s_velaka", "Velaka, Warden of the Coast", "Nobody has crossed this shore since Ravana flew over it. He strikes the sand, and the sea comes.", 880,
    [stage(1.0, {"surf": 5, "pike": 4, "rush": 2}, "surf"), stage(0.5, {"surf3": 5, "pike3": 4, "rush": 4}, "surf3", quick=1.1, says="He strikes the sand again and again")],
    {"surf": quake(1, 14, every=4, open=2.4), "surf3": quake(3, 13, every=6, open=2.8), "pike": thrusts((0.9, 5.4, 16), (0.65, 5.4, 14)), "pike3": thrusts((0.85, 5.4, 15), (0.6, 5.4, 13), (0.65, 5.8, 17), tired=1.5), "rush": rush(1.05, 18, 2.8)},
    orc("r_general", "pike", tall=2.8), wall="dust", last="He will hear of this... over there...")
sub("s_ulka", "Ulka, Keeper of the Signal", "If his fire burns, all Lanka knows that somebody is coming.", 900,
    [stage(1.0, {"coals": 5, "cut": 4}, "coals"), stage(0.5, {"coals6": 5, "cut3": 4, "slam": 4}, "coals6", quick=1.12, says="He tears the signal fire apart and throws it")],
    {"coals": {"kind": "coals", "near": 2.5, "far": 30.0, "wind": 0.95, "shots": 3, "dmg": 9, "every": 4, "open": 2.0}, "coals6": {"kind": "coals", "near": 2.5, "far": 30.0, "wind": 0.9, "shots": 6, "dmg": 9, "every": 6, "open": 2.6},
     "cut": swing((0.9, 160, 4.0, 17), (0.65, 160, 4.0, 15)), "cut3": swing((0.85, 160, 4.0, 15), (0.6, 160, 4.0, 14), (0.9, 360, 4.2, 18), tired=1.4), "slam": slam(1.1, 4.4, 19, 2.6)},
    orc("r_brute", "club", tall=3.0, body="brute", radius=0.9), wall="embers", last="No signal... nobody knows...")
sub("s_tamasa", "Tamasa, Who Puts Out Lamps", "He has soaked his hide in the sea, and he carries the dark with him from one lamp to the next.", 1050,
    [stage(1.0, {"cut": 4, "step": 4, "rush": 3}, "step", guard={**_DARK, "hint": "The wet dark round him swallows every blow. Throw Agni's fire at him"}),
     stage(0.5, {"cut3": 4, "hunt": 5, "rush": 3}, "hunt", quick=1.1, says="He draws the dark round himself again", guard={**_DARK, "hint": "Throw the fire at him again"})],
    {"cut": swing((0.9, 160, 4.0, 17), (0.65, 160, 4.0, 15)), "cut3": swing((0.85, 160, 4.0, 15), (0.6, 160, 4.0, 14), (0.9, 360, 4.2, 18), tired=1.4), "step": step(16, every=4), "hunt": step(14, times=3, every=6), "rush": rush(1.05, 18, 2.8)},
    orc("r_general", "khadga", tall=2.9), wall="dust", last="So bright... so many lights...")
sub("s_bhanga", "Bhanga, Breaker of Ships", "He lit the false fires. Every wreck on this reef is his work.", 1000,
    [stage(1.0, {"slam": 4, "wreck": 4, "cut": 3}, "wreck", guard={**_DARK, "hint": "He has hung wet planks from his wrecks all over himself. Throw Agni's fire at them"}),
     stage(0.5, {"wreck3": 5, "rush": 4, "slam": 4, "call": 2}, "wreck3", quick=1.1, says="He pulls the next planks out of the sand", guard={**_DARK, "hint": "Burn the planks off him again"})],
    {"slam": slam(1.1, 4.6, 19, 2.6), "wreck": hurl("timber", 1, 16, 2.3, every=3), "wreck3": hurl("timber", 3, 14, 2.3, every=6, open=2.6), "cut": swing((0.95, 160, 4.1, 17), (0.7, 160, 4.1, 15)), "rush": rush(1.05, 19, 3.0), "call": summon("scout warrior", "Two of his wreckers run to help him", every=30)},
    orc("r_brute", "club", tall=3.2, body="brute", radius=0.95), wall="embers", last="Put them out... somebody put them out...")
sub("s_ratrika", "Ratrika, Captain of the Night Boats", "She chained the fishermen to her oars. She has never lost a boat before tonight.", 1200,
    [stage(1.0, {"arrows": 4, "cut": 4, "rush": 3}, "arrows", guard={**_DARK, "hint": "Her shield turns everything aside, but it is made of tarred wood. Call Agni's fire"}),
     stage(0.5, {"arrows10": 4, "cut3": 4, "slam": 4, "call": 2}, "arrows10", quick=1.12, says="She signals to her last archers out on the water", guard={**_DARK, "hint": "Set the fire on her shield again"})],
    {"arrows": volley("arrow", 6, 11, 1.4, open=2.2), "arrows10": volley("arrow", 10, 11, 1.4, each=0.2, open=2.6), "cut": swing((0.9, 160, 3.8, 17), (0.65, 160, 3.8, 15)), "cut3": swing((0.85, 160, 3.8, 15), (0.6, 160, 3.8, 14), (0.9, 360, 4.0, 18), tired=1.4),
     "rush": rush(1.0, 18, 2.8), "slam": slam(1.1, 4.2, 18, 2.6), "call": summon("scout scout", "Two more jump out of the last boat", every=30)},
    orc("r_shield", "axe", "targe", tall=2.7, radius=0.75), wall="dust", last="My boats... all my boats...")
# chapters 9 and 10: a captain with torches, one who counts the dead, a drummer, a breaker of roads, a keeper of trees, a bearer of night, and the last man at a gate
sub("s_prahari", "Prahari, Captain of the Night Watch", "He has guarded this city for a hundred nights, and nobody has ever rung a bell without his leave.", 1150,
    [stage(1.0, {"cut": 4, "pots": 4, "rush": 3}, "pots"), stage(0.5, {"cut3": 4, "pots5": 4, "stance": 3, "call": 2}, "call", quick=1.1, says="He blows his horn for the watch")],
    {"cut": swing((0.9, 160, 4.0, 15), (0.65, 160, 4.0, 14)), "cut3": swing((0.85, 160, 4.0, 14), (0.6, 160, 4.0, 13), (0.9, 360, 4.2, 17), tired=1.4), "rush": rush(1.1, 16, 2.8),
     "pots": {"kind": "coals", "near": 3.0, "far": 30.0, "wind": 0.95, "shots": 3, "dmg": 10, "every": 4, "open": 2.0}, "pots5": {"kind": "coals", "near": 3.0, "far": 30.0, "wind": 0.9, "shots": 5, "dmg": 10, "every": 5, "open": 2.6},
     "stance": stance(16), "call": summon("scout warrior", "Two men of the watch answer his horn", every=30)},
    orc("r_general", "spear", tall=2.8), wall="embers", last="The bell... who is going to ring the bell...")
sub("s_yantri", "Yantri, Master of the War Machines", "Every machine on these walls is his work. Without them he throws the stones himself.", 1200,
    [stage(1.0, {"stones": 5, "slam": 4, "cut": 3}, "stones", guard={"share": 0.2, "by": ["garuda", "vayu", "heavy"], "times": 4, "secs": 9, "says": "The storm tears the shields off him! Strike!", "hint": "He has hung himself with shields. Garuda's storm would tear them off"}),
     stage(0.5, {"stones3": 5, "slam": 4, "rush": 4, "quake": 3}, "stones3", quick=1.1, says="He picks up what is left of his machines", guard={"share": 0.2, "by": ["garuda", "vayu", "heavy"], "times": 4, "secs": 9, "says": "The storm tears the shields off him! Strike!", "hint": "Open the wings close to him again"})],
    {"stones": hurl("stone", 1, 16, 2.3, every=3), "stones3": hurl("stone", 3, 14, 2.3, every=6, open=2.6), "slam": slam(1.1, 4.6, 18, 2.6), "cut": swing((1.0, 160, 4.2, 16), (0.75, 160, 4.2, 15)), "rush": rush(1.1, 17, 2.8), "quake": quake(1, 14, every=8, open=2.4)},
    orc("r_brute", "mace", tall=3.2, body="brute", radius=0.95), wall="dust", last="My machines... they were beautiful...")
sub("s_shavaka", "Shavaka, Who Counts the Dead", "Ravana has sent him to find Rama among the fallen and bring back his bow.", 1250,
    [stage(1.0, {"cut": 4, "crawl": 3, "slam": 4}, "crawl"), stage(0.5, {"cut3": 4, "two": 4, "rush": 4, "quake": 3}, "two", quick=1.1, says="One of them alone carries the lamp of the dead")],
    {"cut": swing((0.95, 160, 4.0, 16), (0.7, 160, 4.0, 14)), "cut3": swing((0.9, 160, 4.0, 14), (0.65, 160, 4.0, 13), (0.95, 360, 4.2, 17), tired=1.4), "slam": slam(1.1, 4.4, 18, 2.6), "rush": rush(1.1, 17, 2.8), "quake": quake(1, 14, every=8, open=2.4),
     "two": copies(3, "Three of him, and only one has a shadow", burst=2.8, dmg=12), "crawl": summon("ghoul ghoul", "He whistles, and something crawls over the field", every=24)},
    orc("r_sorcerer", "khadga", tall=2.8), wall="embers", last="Two of you... still standing... I have to tell him...")
sub("s_bheri", "Bheri, the War Drummer", "A thousand drums could not wake the giant. This one did it alone.", 1150,
    [stage(1.0, {"quake": 5, "slam": 4, "cut": 3}, "quake"), stage(0.5, {"quake3": 5, "slam": 4, "rush": 4, "call": 2}, "quake3", quick=1.1, says="He beats the ground faster")],
    {"quake": quake(1, 13, every=3, open=2.4), "quake3": quake(3, 13, every=5, open=2.8), "slam": slam(1.1, 4.6, 18, 2.6), "cut": swing((1.0, 160, 4.2, 16), (0.75, 160, 4.2, 15)), "rush": rush(1.1, 17, 2.8), "call": summon("scout scout", "His drum calls two more", every=30)},
    orc("r_brute", "gada", tall=3.1, body="brute", radius=0.9), wall="dust", last="It's all the same... he's awake...")
_ROAD = {"share": 0.2, "by": ["vishvakarma", "heavy"], "times": 4, "secs": 9, "says": "The stone throws him off his feet! Strike!", "hint": "He holds the trunk of a tree before him like a wall. Raise a stone right at his feet"}
sub("s_parigha", "Parigha, the Road Breaker", "He tore down the bridge behind you, and he would like to do the same with the road.", 1200,
    [stage(1.0, {"slam": 4, "rush": 4, "cut": 3}, "slam", guard=_ROAD), stage(0.5, {"slam": 4, "quake": 4, "rush2": 4, "cut3": 3}, "quake", quick=1.1, says="He stamps, and the road shakes", guard={**_ROAD, "hint": "Raise a stone under his feet again"})],
    {"slam": slam(1.1, 4.4, 18, 2.6), "rush": rush(1.15, 17, 3.0), "rush2": rush(1.0, 17, 3.0, pace=19.0, every=4), "quake": quake(1, 14, every=6, open=2.4), "cut": swing((1.0, 160, 4.2, 16), (0.75, 160, 4.2, 15)), "cut3": swing((0.9, 160, 4.2, 15), (0.65, 160, 4.2, 14), (0.95, 360, 4.4, 18), tired=1.4)},
    orc("r_brute", "club", tall=3.2, body="brute", radius=0.95), wall="dust", last="The road... holds...")
_BARK = {"share": 0.2, "by": ["vishvakarma", "agni", "fire", "heavy"], "times": 4, "secs": 9, "says": "The roots let go of him! Strike!", "hint": "The roots of the grove hold him up and cover him. Raise a stone beneath him, and they tear"}
sub("s_vanapala", "Vanapala, Keeper of the Grove", "Indrajit told him to let no living thing in among the trees before the rite is done.", 1050,
    [stage(1.0, {"trunk": 4, "roots": 4, "cut": 3}, "trunk", guard=_BARK), stage(0.5, {"trunk3": 4, "roots": 4, "seize": 4, "cut3": 3}, "seize", quick=1.1, says="The whole edge of the wood begins to move", guard={**_BARK, "hint": "Raise a stone beneath him again"})],
    {"trunk": hurl("timber", 1, 14, 2.3, every=3), "trunk3": hurl("timber", 2, 12, 2.3, every=6, open=2.6), "roots": spikes(12, open=2.2, of="wood"), "seize": seize(11, "The roots reach for you! Run from him", open=2.8), "cut": swing((0.95, 160, 4.0, 16), (0.7, 160, 4.0, 15)), "cut3": swing((0.9, 160, 4.0, 15), (0.65, 160, 4.0, 14), (0.95, 360, 4.2, 18), tired=1.4)},
    orc("r_guardian", "parashu", tall=2.9), wall="dust", last="Let him finish... let him finish his prayer...")
sub("s_dhvaja", "Dhvaja, Bearer of the Black Standard", "Where he stands, Ravana's army does not give way. So he has to fall.", 1000,
    [stage(1.0, {"cut": 4, "lanes": 4, "rush": 3}, "lanes", guard={"share": 0.35, "by": ["agni", "surya", "indra", "fire", "heavy"], "times": 3, "secs": 9, "says": "The light burns his darkness away! Strike!", "hint": "He has wrapped the night round himself. Fire, sunlight or lightning would burn it away"}),
     stage(0.5, {"cut3": 4, "lanes5": 4, "two": 4, "rush": 3}, "two", quick=1.12, says="Now he hides in the dust of the battle", guard={"share": 0.35, "by": ["vayu", "garuda", "varuna", "ocean", "heavy"], "times": 3, "secs": 9, "says": "The dust is swept away! Strike!", "hint": "Now it is only dust. Wind, wings or water would sweep it away"})],
    {"cut": swing((0.95, 160, 4.0, 14), (0.7, 160, 4.0, 13)), "cut3": swing((0.9, 160, 4.0, 13), (0.65, 160, 4.0, 12), (0.95, 360, 4.2, 15), tired=1.4), "lanes": lanes(3, 15, open=2.4), "lanes5": lanes(4, 13, open=2.6), "rush": rush(1.1, 14, 2.8),
     "two": copies(3, "Only the living one casts a shadow", burst=2.8, dmg=10)},
    orc("r_general", "spear", tall=2.9), wall="embers", last="The standard... hold up the... standard...")
sub("s_argala", "Argala, the Last Gatekeeper", "Nobody has told him that the war is over. Or somebody has, and he didn't want to hear it.", 1150,
    [stage(1.0, {"cut": 4, "stance": 3, "rush": 4}, "stance"), stage(0.5, {"cut3": 5, "slam": 4, "rush": 4, "stance": 3}, "cut3", quick=1.08, says="He is tired, and he doesn't stop")],
    {"cut": swing((0.95, 160, 4.0, 16), (0.7, 160, 4.0, 14)), "cut3": swing((0.9, 160, 4.0, 14), (0.65, 160, 4.0, 13), (0.95, 360, 4.2, 17), tired=1.6), "stance": stance(15), "rush": rush(1.1, 16, 3.0), "slam": slam(1.1, 4.2, 17, 2.6)},
    orc("r_guardian", "spear", tall=2.7), wall="embers", end="mercy", last="Then it's true. He's dead. Go through. There's nobody left to keep out.")
# chapter 8: no closed ring round them ("open": his men and the sea stand round, Reddy 1 Jan); only the sea breaks their guard at once
_SEA = {"share": 0.22, "by": ["ocean", "heavy"], "times": 4, "secs": 8}
sub("s_nishachara", "Nishachara, the Night Walker", "He goes where no fire burns. Ravana has sent him to end the prayer on the beach.", 980,
    [stage(1.0, {"cut": 4, "step": 5, "knives": 3}, "step"), stage(0.5, {"cut3": 4, "step2": 5, "knives": 3, "call": 2}, "step2", quick=1.1, says="He puts out the watch fire and laughs")],
    {"cut": swing((0.9, 160, 3.8, 15), (0.65, 160, 3.8, 13)), "cut3": swing((0.85, 160, 3.8, 13), (0.6, 160, 3.8, 12), (0.9, 360, 4.0, 16), tired=1.5), "step": step(14), "step2": step(13, times=3),
     "knives": lanes(3, 13, open=2.4), "call": summon("scout scout", "Two more come out of the dark", every=30)},
    orc("r_general", "khadga", "khadga", tall=2.6), wall="open", last="He... never even looked round...")
sub("s_bhedaka", "Bhedaka, the Bridge Breaker", "What a hundred hands build in a day, he tears down in one breath. He has come for the rest of it.", 950,
    [stage(1.0, {"slam": 4, "rush": 4, "cut": 4}, "slam", guard={**_SEA, "says": "The wave has thrown him off his feet! Strike!", "hint": "He stands like a rock, and blows glance off him. Send a wave at him"}),
     stage(0.5, {"slam": 4, "stones": 5, "rush": 4, "cut": 4}, "stones", quick=1.1, says="He tears stones out of the bank", guard={**_SEA, "says": "The wave has him again! Strike!", "hint": "The next wave, and he falls again"})],
    {"cut": swing((1.0, 160, 4.2, 12), (0.75, 160, 4.2, 11)), "slam": slam(1.2, 4.4, 15), "rush": rush(1.15, 14, 3.0), "stones": hurl("boulder", 3, 11)},
    orc("r_guardian", "gada", tall=3.1), wall="open", last="The sea... is on their side...")
sub("s_nigada", "Nigada, Master of the Chains", "He forged every ring that hangs on the beasts of the sea. The key he threw away.", 900,
    [stage(1.0, {"cut": 4, "drag": 4, "lash": 4}, "lash", guard={**_SEA, "says": "The wave tears his chains from him! Strike!", "hint": "His own chains hang round him like armour. Send a wave at him"}),
     stage(0.5, {"cut3": 4, "drag": 4, "lash2": 5, "call": 2}, "lash2", quick=1.05, says="He swings all his chains at once", guard={**_SEA, "says": "The chains lie in the sand! Strike!", "hint": "The sea takes his chains, every time"})],
    {"cut": swing((0.95, 160, 4.0, 11), (0.75, 160, 4.0, 10)), "cut3": swing((0.9, 160, 4.0, 10), (0.7, 160, 4.0, 9), (0.95, 360, 4.2, 13), tired=1.4), "lash": lanes(3, 10, open=2.4), "lash2": lanes(4, 10, open=2.6),
     "drag": pull(8, "He throws a chain and drags you in. Run against it!"), "call": summon("warrior scout", "Two of his smiths run to help him", every=45)},
    orc("r_general", "gada", tall=2.9), wall="open", last="Then take them... and the sea with them...")
sub("s_shanku", "Shanku, Who Set the Stakes", "He has planted this whole beach with stakes, and he means to see the army hang on them.", 950,
    [stage(1.0, {"thrust": 4, "stakes": 5, "rush": 3}, "stakes", guard={**_SEA, "says": "The sea has torn his stakes out! Strike!", "hint": "He stands behind a wall of stakes. Call the sea, and let it tear them out"}),
     stage(0.5, {"thrust2": 4, "stakes2": 5, "rush": 4, "call": 2}, "stakes2", quick=1.1, says="Stakes come up out of the sand everywhere", guard={**_SEA, "says": "No stakes are left round him! Strike!", "hint": "The sea reaches him here as well"})],
    {"thrust": thrusts((1.0, 6.0, 13)), "thrust2": thrusts((0.95, 6.0, 12), (0.75, 6.0, 11)), "stakes": spikes(10, 5, of="wood"), "stakes2": spikes(10, 7, of="wood"), "rush": rush(1.15, 14, 3.0), "call": summon("warrior scout", "Two of his men break through the line", every=40)},
    orc("r_warrior", "spear", tall=2.9), wall="open", last="So many... they never end...")
POLY = {"horseman": "r_narantaka", "tide_warden": "r_general", "asura": "r_asura", "asura_giant": "r_asura", "guardian": "r_guardian", "indrajit": "r_indrajit", "indrajit2": "r_indrajit", "indrajit3": "r_indrajit", "indrajit_gate": "r_indrajit", "kumbhakarna": "kumbhakarna_empty", "kumbha": "kumbhakarna_empty", "mahaparshva": "r_mahaparshva", "narantaka": "r_narantaka",
        "seizer": "r_seizer", "shuka": "r_shuka", "tenfaced": "r_ten", "vajradamshtra": "r_vajra", "face_thief": "r_vajra", "vikarala": "r_vikarala"}
B["seizer"]["she"] = True
B["s_ratrika"]["she"] = True

# Measured 31 Dec with the test player who parries on the flash ("usual", scene=fair): with their old health
# most took 8 to 15 minutes. These bring them to 2 to 5 minutes. (health, his blows against before)
FAIR = {"tide_warden": (1500, 1.0), "karkasha": (1200, 1.0), "karkasha2": (1600, 1.0), "feller": (1000, 0.8), "guardian": (1000, 0.8), "indrajit3": (1000, 1.0), "vajradamshtra": (1500, 1.0),
        "narantaka": (1300, 1.0), "mahaparshva": (1400, 0.9), "shuka": (1300, 0.9), "tenfaced": (3000, 0.8),
        "indrajit": (1500, 1.0), "indrajit2": (1500, 1.0), "seizer": (1500, 1.0), "makara": (1500, 1.0)}

FAIR.update({k: (round(v * LONGER.get(k, 1.7)), 1.15) for k, v in SUB.items()})
for id, b in B.items():
    if id in POLY:
        b.setdefault("look", {})["poly"] = POLY[id]
    tough(b, **{"asura": {"dmg": 1.12, "hp": 1.05}, "shuka": {"dmg": 1.1, "hp": 1.0}}.get(id, {}))
    if id in FAIR:
        tough(b, FAIR[id][1], FAIR[id][0] / b["hp"], 1.0, 1.0, 1.0)
    with open(os.path.join(OUT, id + ".json"), "w") as f:
        json.dump(b, f, indent=1, ensure_ascii=False)
        f.write("\n")
print(len(B), "bosses")

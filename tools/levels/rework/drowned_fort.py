"""The Drowned Fort (chapter 3): slice/levels/rw_drowned_fort.json. The lightning goes where the water goes: five courts of an old
river fort, and an iron gate that holds the whole river back.  python3 tools/levels/rework/drowned_fort.py
The fort lies along z, from its first court to the gate house. +x: the river bed, with the iron gate at its end."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import ch3_scenes as S
from kit import Level, shot, PRASRAVANA, KISHKINDHA

Y = 2.0       # the floor of the fort
X = 18.0      # half its width
UP = Y + 5.0  # the terrace of the bell tower
A, B, C, D, E = 14, 42, 78, 102, 148  # where each court ends

L = Level("rw_drowned_fort", 12, 3, "The Drowned Fort", [(0, -34, 6), (0, -20, 0), (0, 0, 8), (0, 28, 9), (0, 60, 10), (-8, 90, 6), (0, 118, 9), (6, 138, 5)],
          realm="hills", sky=("dusk", "monsoon"), source="Side story", intro="Outlaws have shut the iron gate of the old river fort. Behind it the river is rising.", goal="Open the iron gate")
d = L.d
d["scatter_hills"] = False
d["silt"] = True
d["gift"] = "indra"
d["grown"] = {"indra": 1}
d["land"] = {"middle": [0, 70], "half": [84, 124]}
d["country"] = {"hills": 1, "places": [PRASRAVANA, KISHKINDHA]}
d["land_look"] = {"water": "none", "level": -0.4}
d["trail"] = [[0, -40, 0, -14, 2.4], [0, -14, 0, 150, 15.5]]
L.meadows = [[0, -34, 6]]
d["mounts"] = [{"at": [-80, -66], "to": [80, -66], "wide": 16, "high": 26, "flat": 3, "step": 7, "rough": 1.0, "slick": True},
               {"at": [66, -60], "to": [66, 210], "wide": 18, "high": 34, "flat": 3, "step": 7, "rough": 1.0, "slick": True},
               {"at": [-72, -60], "to": [-72, 210], "wide": 18, "high": 34, "flat": 3, "step": 7, "rough": 1.0, "slick": True},
               {"at": [-80, 184], "to": [80, 184], "wide": 18, "high": 30, "flat": 3, "step": 7, "rough": 1.0, "slick": True},
               {"at": [6, 164], "to": [6, 184], "wide": 13, "high": 24, "flat": 3, "step": 7, "rough": 0.8, "slick": True}]


def water(id, **k):
    return {"do": "fort_water", "id": id, **k}


def wall(z, gap=None, high=9.2):
    """A carved wall across the fort, with an opening for a gate at x = gap."""
    ends = [(-X + 0.2, X - 0.2)] if gap is None else [(-X + 0.2, gap - 2.7), (gap + 2.7, X - 0.2)]
    return [["carved_wall", round((a + b) / 2, 2), z, 0, 1, {"long": round(b - a, 2), "high": high, "stone": "granite"}] for a, b in ends]


def canopy(x, z, w=2.6, high=4.2):
    """Four carved pillars and a roof of stone: the sky does not reach what stands below."""
    d["buildings"].extend([["pillar_tall", x + a * w, z + b * w, 0, 1, {"high": high}] for a in (-1, 1) for b in (-1, 1)])
    d["pieces"].append({"kind": "block", "id": "roof_%d_%d" % (x, z), "at": [x, z], "wide": w * 2 + 1.4, "deep": w * 2 + 1.4, "high": 0.7, "up": high, "roof": True})


d["pieces"] = [{"kind": "gate", "id": g, "at": [x, z], "yaw": 180, "stay": -1, "tall": 7, "keeps": k} for g, x, z, k in
               (("ga", 0, A, [0, A + 6]), ("gb", 0, B, [0, B + 5]), ("gc", 0, C, [-8, C + 5]), ("gd", -8, D, [-8, D + 5]))]
d["buildings"] = wall(A, 0) + wall(B, 0) + wall(C, 0) + wall(D, -8, 11.4)
d["buildings"] += [["pillared_hall", 13, 92, 0, 1, {"bays": [1, 1], "floors": 3, "high": 4.4}], ["pillared_hall", 6, 140, 0, 1, {"bays": [5, 2], "high": 5.2}]]
canopy(0, 9)
canopy(-14, 95, 2.0)

d["limits"] = [{"at": [0, 66], "half": [26, 86], "off": ["climb", "trees"], "why": "The old stones are covered in wet slime"}]
d["extras"] = [
    {"do": "fort_ground", "id": "ground", "bank": 1.0,
     "floors": [[-54, -16, 50, 175, -2.7, 5], [23, -44, 50, -14, -2.7, 4], [-9, -42, 9, -15, 2.6, 6], [9, -42, 20, -17, 1.6, 4], [-X, -14, X, E + 4, Y], [2, 82, X, 100, UP, 0.5]],
     
     "slabs": [[-X + 0.6, -13.6, X - 0.6, 81], [-X + 0.6, 81, 1.4, 101.6], [2.4, 82.4, X - 0.6, 99.6], [-X + 0.6, 102, X - 0.6, E + 3]],
     "fronts": [[-X, -14, -X, E + 4, -3.4, Y], [X, -14, X, E + 4, -3.4, Y], [2, 82, 2, 100, Y - 0.4, UP], [X, 82, X, 100, Y - 0.4, UP], [2, 100, X, 100, Y - 0.4, UP], [2, 82, X, 82, Y - 0.4, UP], [-X, -14, -4, -14, -3.4, Y], [4, -14, X, -14, -3.4, Y]],
     "crowns": [[a, z, b, z, Y + h, 0.55] for z, g, h in ((A, 0, 9.2), (B, 0, 9.2), (C, 0, 9.2), (D, -8, 11.4)) for a, b in ((-X + 0.2, g - 2.7), (g + 2.7, X - 0.2))],
     "bastions": [[s * 20.4, z, 2.6, 1.5, -3.4, Y + h] for s in (-1, 1) for z, h in ((A, 9.4), (B, 9.4), (C, 9.4), (D, 11.6))],
     "rails": [[-X + 0.4, -13.6, -X + 0.4, E + 3.6, Y], [X - 0.4, -13.6, X - 0.4, 81, Y], [X - 0.4, 82.4, X - 0.4, 99.6, UP], [X - 0.4, 101, X - 0.4, E + 3.6, Y], [2.4, 88.6, 2.4, 99.6, UP]],
     "rapids": [[-56, -20, -X, 178], [X, -20, 52, 178], [-X - 1, E + 5, X + 1, 178]]},
    water("fa", at=[0, 6], opens=["ga"], runs=[{"id": "a0", "way": [[-17, 1], [0, 1], [0, 9]], "y": Y}], pillars=[{"id": "pa", "at": [0, 9], "in": "a0"}], signs=[0, A - 0.8, 180, Y + 7.6],
          bands={"pa": [[0, 10], [0, A - 2.2], [3.1, A - 2.2], [3.1, A - 0.9]]}, torn=[[11, 4, 65], [-10, 10.5, 110]]),
    water("fb", at=[0, 28], opens=["gb"], runs=[{"id": "b0", "way": [[-17, 24], [0, 24], [0, 28]], "y": Y}, {"id": "bl", "way": [[0, 28], [9, 28], [9, 35]], "from": "b0", "when": {"w": 0}, "y": Y}, {"id": "br", "way": [[0, 28], [-9, 28], [-9, 35]], "from": "b0", "when": {"w": 1}, "y": Y}],
          wheels=[{"id": "w", "at": [0, 32]}], pillars=[{"id": "pl", "at": [9, 35], "in": "bl"}, {"id": "pr", "at": [-9, 35], "in": "br"}], signs=[0, B - 0.8, 180, Y + 7.6],
          bands={"pl": [[9, 36.2], [9, B - 0.9], [3.1, B - 0.9]], "pr": [[-9, 36.2], [-9, B - 0.9], [-3.1, B - 0.9]]}),
    water("fc", at=[0, 60], opens=["gc"], runs=[{"id": "c0", "way": [[-17.4, 60], [-15.9, 60]], "y": Y}, {"id": "c9", "way": [[-12.9, 60], [-10.8, 60]], "from": "c0", "when": {"k": 0}, "y": Y}],
          carts=[{"id": "k", "way": [[-14.4, 49.5], [-14.4, 60]], "stops": [10.5], "start": 1.0, "y": Y}], basins=[{"id": "pool", "at": [0, 60], "half": [11, 8], "y": Y - 1.0, "high": 0.85, "secs": 8, "from": ["c9"], "sinks_when": {"dr": 0}}],
          wheels=[{"id": "dr", "at": [14.5, 60], "says": "Turn the drain"}], pillars=[{"id": "c1", "at": [-6, 63], "in": "pool"}, {"id": "c2", "at": [6, 63], "in": "pool"}, {"id": "c3", "at": [0, 57], "in": "pool"}], signs=[0, C - 0.8, 180, Y + 7.6],
          bands={"c1": [[-6, 69], [-6, C - 0.9], [-3.1, C - 0.9]], "c2": [[6, 69], [6, C - 0.9], [3.1, C - 0.9]], "c3": [[0, 69], [0, C - 2.4], [3.6, C - 2.4], [3.6, C - 0.9]]}),
    {"do": "chain_lift", "id": "lift", "at": [-0.1, 86], "high": UP - Y + 0.08, "drum": [-6.5, 83.6], "wide": 5.0, "deep": 3.8},
    water("fd", at=[-14, 95], opens=["gd"], hearts=[{"id": "hd", "at": [-14, 95]}], signs=[-8, D - 0.8, 180, Y + 7.6], bands={"hd": [[-14, 96.2], [-14, D - 0.9], [-11.1, D - 0.9]]}),
    water("fe", at=[0, 118], opens=[], runs=[
              {"id": "e0", "way": [[-17, 107], [0, 107], [0, 112]], "y": Y},
              {"id": "r0", "way": [[0, 112], [13.4, 112], [13.4, 114.5]], "from": "e0", "y": Y},
              {"id": "l0", "way": [[0, 112], [-11, 112], [-11, 114.5]], "from": "e0", "y": Y},
              {"id": "er", "way": [[13.4, 117.5], [13.4, 130], [-17, 130]], "from": "r0", "when": {"q": 1}, "y": Y, "wide": 2.6},
              {"id": "el", "way": [[-11, 117.5], [-11, 121]], "from": "l0", "when": {"q": 0}, "y": Y}],
          carts=[{"id": "q", "way": [[-13.6, 116], [15.6, 116]], "stops": [2.6, 27.0], "start": 15.0, "y": Y}],
          pillars=[{"id": "er1", "at": [13.4, 122], "in": "er", "stay": 45}, {"id": "el1", "at": [-11, 121], "in": "el", "stay": 45}],
          hearts=[{"id": "he", "at": [6, 139], "stay": 45}], signs=[6, 135.0, 180, Y + 8.4]),
    {"do": "bells", "id": "bells", "at": [13, 92], "ys": [5.3, 10.6, 15.9], "top": 21.0, "until": ["done:roof"], "ring": ["extra:fe"], "board": [6, 95]},
    {"do": "iron_gate", "id": "iron", "at": [32.5, 142], "yaw": 180, "wide": 28, "tall": 14, "behind": 7, "long": 42, "after": ["extra:fe"], "holds": 3.5},
]
d["extras"] += [
    {"do": "old_dam", "id": "dam", "at": [24, -21], "from": 17, "to": 50, "crown": 1.6, "bed": -2.7},
    {"do": "twin_grows", "id": "grows", "god": "indra", "name": "INDRA", "steps": [
        {"when": ["extra:fa"], "to": 2, "title": "It goes where the water goes", "says": "The lightning now runs through water, to everybody who is standing in it, friend or enemy. So look first."}]},
]
HINTS = {"fa": {"slow": ["chapala", "There's bronze under that roof, too."]}, "fb": {"slow": ["laghu", "It takes a while until it's all run off again. I've counted."]},
         "fc": {"slow": ["laghu", "I can hear it running out somewhere."], "lost": ["laghu", "It's all gone out into the river! Now the fish have got it."]},
         "fd": {"slow": ["chapala", "There's no water anywhere near that one."]}}
for e in d["extras"]:
    e.update({"hints": HINTS[e["id"]]} if e["id"] in HINTS else {})
# Two lamps stood 3 m behind a cross wall, which hid them from the camera (Reddy's rule on walls, 31 Dec): now 7.5 m behind it.
for i, (z, n) in enumerate(((-32, "The Fort Road"), (-4, "The First Court"), (49.5, "The Pool"), (109.6, "The Gate House"))):
    d["lamps"].append({"id": ("road", "court", "pool", "gatehouse")[i], "name": n, "at": [(-4, -13, -8, -15)[i], z], "wake": [(-2, -11, -6, -13)[i], z + 0.5]})

for w, x, z in (("chapala", 1.6, -26.5), ("laghu", -1.4, -26.0)):
    L.stand(w, 1, x, z + 20, face=(0, -34))
L.talk("gate", "chapala", 1, [
    ("chapala", "Outlaws have shut the big gate in the old fort. Somebody must be paying them again. The whole river is piling up behind it."),
    ("angada", "What happens when it runs over?"),
    ("chapala", "Four villages are gone, and then the lower town."),
], title="The iron gate", place=False, stay=False, goal="Speak with Chapala")
# The rest of the script's words are spoken while he is already on his way (38 s of standing was too long an opening).
d["extras"].append({"do": "overheard", "id": "gate_words", "says": [{"when": ["done:t_gate"], "lines": [
    ["laghu", "Can't we just open the gate?", 3.5],
    ["chapala", "Nobody can. In a storm the lightning came down the bronze on the towers, and every gate in here opened by itself.", 7.0],
    ["chapala", "Now the outlaws have torn the bronze down. Look, there it lies.", 4.5],
    ["laghu", "Did you see that? It ran along the water!", 3.5],
    ["angada", "Yes. I saw it. Laghu, you're a clever boy. Now get up on that wall, and don't put your feet in anything wet.", 6.5]]}]})
L.fight("first", "The first court", 2, "warrior warrior archer", "Drive the guards out of the first court", after="t_gate")
steps = [("ga", "fa", "The pillar under the roof", 2, "Light the bronze pillar"), ("gb", "fb", "Left and right", 3, "Light both pillars"), ("gc", "fc", "The drowned court", 4, "Light all three pillars"),
         ("gd", "fd", "The light he carries", 5, "Bring the lightning to the bronze heart"), ("lock", "fe", "The iron gate", 6, "Light the three locks of the iron gate")]
last = "first"
for gate, x, title, i, goal in steps:
    if gate == "gd":
        L.step("reach", "terrace", "The bell tower", 5, "Go up to the bell tower", after=last, area=[9, 90, 8], entry=[-4, 86], high=4.0)
        L.talk("winning", "laghu", 5, [("laghu", "Somebody was winning here."), ("angada", "And then they were called to the wall, and nobody came back to finish it."), ("laghu", "Now he's won.")],
               title="The game on the floor", main=False, place=False, stay=False)
        cast, shots = S.mace_roof()
        L.scene("roof", "The light he carries", 5, cast, shots, goal="Stand beside the bell tower", gives="indra", to=3, area=[7, 87, 3.0], entry=[4, 86], after="terrace")
        d["tasks"][-1]["at"] = [7, 87]
        last = "roof"
    q = L.step("solve", "s_" + gate, title, i, goal, after=last)
    last = "s_" + gate
    for e in d["extras"]:
        if e["id"] == x:
            e["opens"] = e["opens"] + ["s_" + gate]
L.last = last
cast, shots = S.gate_falls()
L.scene("gate_falls", "Grandfather", 7, cast, shots, goal="The iron gate", area=[6, 139, 12], entry=[6, 134])
d["tasks"][-1]["at"] = [6, 139]
cast, shots = S.dam(0.0)
L.scene("the_dam", "The dam", 7, cast, shots, goal="Go down to the old dam", area=[6, 139, 30], entry=[6, 134], back=[14, -27])
d["tasks"][-1]["at"] = [24, -21]
d["tasks"][-1]["even"] = 1.6  # the top of the dam
d["camps"] = [{"id": "poolside", "at": [0, 60], "guards": [{"kind": k, "at": p} for k, p in (("warrior", [-7, 60]), ("scout", [4, 65]), ("warrior", [7, 58]), ("warrior", [-3, 65]))]},
              {"id": "yard", "at": [0, 122], "guards": [{"kind": k, "at": p} for k, p in (("brute", [4, 124]), ("warrior", [-6, 124]), ("archer", [9, 118]))]}]
L.ending("The Drowned Fort", "The villages below the fort are safe. And Angada knows now where his uncle goes at night.")
if __name__ == "__main__":
    L.write()

"""A Stranger in the Palace (chapter 3): slice/levels/rw_stranger.json. Three guests watched from the crowns of the king's
garden, a flight over the roofs, and Vikarala in the dark under the north wall.   python3 tools/levels/rework/stranger.py
All lies along z: garden -26..56, stairs 58..72, roofs 72..181, the yard 196..227. The way through is near x = 0; the river is at -x."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from kit import Level, KISHKINDHA, PRASRAVANA

Y = 0.6          # the ground of the palace
R = Y + 6.89     # the roofs: a pillared hall of 5 m is that high
W = 34           # half the garden
YARD = (0, 211)  # the middle of the yard

L = Level("rw_stranger", 13, 3, "A Stranger in the Palace", [(0, -18, 6), (0, 0, 7), (0, 26, 6), (0, 50, 5), (0, 77, 5), (0, 170, 9), YARD + (9,)],
          realm="garden", sky=("night", "rain"), source="Side story", intro="Somebody in the king's house is asking the maids in which cave Rama sleeps.", goal="Find the spy")
d = L.d
d["sky"]["own"] = {"light": 2.8, "shade": 2.1}  # the night rain was too dark to play (First Feel 5): a bright moon behind the clouds; no more fires, he follows the guests unseen
d["scatter_hills"] = False
d["gift"] = "indra"
d["grown"] = {"indra": 3}
d["land"] = {"middle": [0, 94], "half": [58, 154]}
d["country"] = {"hills": 1, "places": [KISHKINDHA, PRASRAVANA]}
d["land_look"] = {"paved": 0.6, "grass": 0.8}
d["trail"] = [[0, -26, 0, 56, 2.6], [0, 6, 16, 6, 2.0], [0, 14, -20, 14, 1.8], [0, -52, 0, -26, 3.0], [0, 72, 0, 230, 12]]


def wall(x, z, long, along=False, high=7.4, stone="pale", y=Y):
    d["buildings"].append(["carved_wall", x, z, 1.5708 if along else 0, 1, {"long": long, "high": high, "stone": stone, "y": y}])


def hall(x, z, bays, y=Y, **k):
    d["buildings"].append(["pillared_hall", x, z, 0, 1, {"bays": bays, "high": 5.0, "stone": "pale", "y": y, **k}])


# ------------------------------------------------ the walls round it all
for s in (-1, 1):
    for i in range(6):
        wall(s * W, -20 + i * 15.6, 15.6, True, 7.4 if s > 0 else 4.4) # the river side is the camera's side: a low wall hides nobody (a double jump rises 3.9 m)
wall(-20.9, -22, 26.2, high=9.0); wall(20.9, -22, 26.2, high=9.0) # they meet the tower behind its ledges: its front is outside
d["buildings"].append(["tower_front", 0, -26.5, 0, 1, {"wide": 16, "door": 6.8, "floors": 2, "stone": "pale", "y": Y}])
wall(-20.0, 58, 34.0, high=12.4); wall(20.0, 58, 34.0, high=12.4)
for s in (-1, 1):
    for z in (189.5, 205, 220.5):
        wall(s * 17.6, z, 15.5, True, 8.6 if s > 0 else 4.4, "granite")
    wall(s * 9.0, 228, 18.0, False, 8.6, "granite")

# ------------------------------------------------ the garden: kitchen, music pavilion, pottery
hall(17, 6, [2, 2], open=True)
d["buildings"] += [["river_pavilion", -20, 13, 0, 1.25, {"stone": "pale", "y": Y}], ["pillared_hall", -13, 44, 0, 1, {"bays": [1, 1], "high": 3.6, "stone": "wood", "y": Y, "open": True}],
                   ["river_pavilion", 20, -10, 0, 1.1, {"stone": "pale", "y": Y}]]
d["ponds"] = [[8, 27, 4.2, 1.3]]
PATHS = {"cook": [[13, 9], [12, 17], [16, 25], [18, 33], [20, 40]], "singer": [[-16, 16], [-10, 22], [-15, 30], [-24, 34], [-29, 38]], "potter": [[-8, 40], [-3, 34], [0, 42], [6, 48], [13, 51]]}
trees = [("k_mango", 8, 14, 9), ("k_peepal", 17.5, 18, 9.5), ("k_mango", 11, 34, 9), ("k_mango", 23, 29, 9), ("k_peepal", 14, 42, 9), ("k_mango", 24, 39, 8.5),
         ("k_mango", -13, 8, 9), ("k_peepal", -15, 22.5, 9.5), ("k_mango", -8, 29, 9), ("k_mango", -21, 29, 9), ("k_mango", -22, 40, 9),
         ("k_mango", -5, 19, 9), ("k_mango", 3, 35, 8.5), ("k_mango", 5, 5, 9)]
d["trees"] = [list(t) for t in trees]
# a palace garden: beds of flowers beside the path, along the walls and round the pond; fires burn in its front half, the potter's end is dark
d["plants"] = [{"mix": "clear", "all": True}] + [{"mix": "open", "wide": w, "thick": 260, "seed": i + 2, "way": way} for i, (w, way) in enumerate((
    (2.6, [[-4.6, -14], [-4.6, 34]]), (2.6, [[4.6, -14], [4.6, 2]]), (2.6, [[4.6, 10], [4.6, 34]]), (3.4, [[-29, -14], [-29, 54]]), (3.4, [[29, -14], [29, 54]]),
    (3.0, [[-26, 53], [-6, 53]]), (3.0, [[6, 53], [26, 53]]), (3.0, [[8, 20.5], [14, 24], [14.5, 30], [8, 33.5], [2, 30]]), (4.0, [[-28, -16], [-10, -16]]), (4.0, [[10, -16], [28, -16]])))]
d["hides"] = [[8, 20, 2.0], [-18, 34, 2.0], [8, 41, 2.0]]
d["props"] = [["jar", 14.5, 5.0, 0, 1.0], ["jar", 19.5, 4.2, 40, 1.2], ["jar", -15.0, 45.2, 20, 0.9], ["jar", -11.4, 45.4, 70, 1.1], ["sack", 20.6, 6.2, 30, 0.8]]

# ------------------------------------------------ the way up and the roofs
hall(0, 96, [5, 4])
hall(3, 119, [4, 4])
hall(-13.5, 111, [1, 3])
hall(3, 145, [1, 6])
d["buildings"] += [["palace_front", 27, 104, 1.5708, 1, {"y": Y}], ["palace_front", 27, 144, 1.5708, 1, {"y": Y}], ["river_pavilion", -9.5, 78, 0, 1, {"stone": "pale", "y": R}],
                   ["river_pavilion", 9.5, 78, 0, 1, {"stone": "pale", "y": R}], ["statue", -11.5, 164, 0, 1, {"stone": "pale", "y": R, "who": "vanara"}], ["statue", 11.5, 164, 0, 1, {"stone": "pale", "y": R, "who": "vanara"}]]
for s in (-1, 1):
    wall(s * 8.7, 181.2, 11.2, False, 5.4, "pale", R); wall(s * 16.2, 181.2, 3.8, False, 12.3)

# ------------------------------------------------ gates: the stairs, the bell yard
d["pieces"] = [{"kind": "gate", "id": "stairs", "at": [0, 58], "yaw": 180, "stay": -1, "tall": 7, "when": ["extra:guests"], "keeps": [0, 66]},
               {"kind": "gate", "id": "bells", "at": [0, 181.2], "yaw": 180, "stay": -1, "tall": 5.2, "when": ["done:over_the_wall"], "keeps": [0, 188]},
               {"kind": "gate", "id": "front", "at": [0, -19.0], "yaw": 180, "stay": -1, "tall": 7, "wide": 5.4, "when": ["done:boss"], "keeps": [0, -40]}]
d["limits"] = [{"at": [0, -27], "half": [38, 11], "off": ["climb"], "why": "The gate tower is polished smooth, and wet"},
               *[{"at": [s * W, 15], "half": [3.4, 46], "off": ["climb"], "why": "The palace walls are polished smooth, and wet"} for s in (-1, 1)],
               {"at": [0, 57], "half": [36, 5], "off": ["climb"], "why": "The palace walls are polished smooth, and wet"},
               {"at": [0, 186], "half": [24, 11], "off": ["climb"], "why": "The palace walls are polished smooth, and wet"},
               {"at": [YARD[0], YARD[1] + 2], "half": [24, 20], "off": ["climb"], "why": "The north wall is polished smooth, and wet"}]
d["views"] = [{"look": "behind", "at": [3, 145], "half": [3.4, 12.5], "yaw": 0, "shows": 17, "tilt": 15, "climb": True},
              {"look": "behind", "at": [-28.5, 37], "half": [4.0, 5.0], "yaw": 270, "shows": 22, "tilt": 12, "climb": True}]

d["pieces"] += [{"kind": "fire", "look": "basket", "lit": True, "at": q} for q in ([-2.8, -13], [2.8, -13], [-2.8, 2.5], [2.8, 9.5], [-14.5, 14.5], [22.6, 1.0])]
d["pieces"].append({"kind": "block", "id": "stove", "at": [15.5, 4.3], "wide": 1.5, "deep": 0.9, "high": 0.55, "stone": "sandstone"})
LEDGE = 224.6 # the walk along the north wall, 3.4 m high: Karkasha stands there
d["pieces"].append({"kind": "block", "id": "ledge", "at": [0, LEDGE + 1.4], "wide": 33, "deep": 2.8, "high": 3.4, "stone": "granite"})
T1, T3 = (-15, 71, 15, 82), (-15, 161, 15, 181.8)
d["extras"] = [
    {"do": "fort_ground", "id": "ground", "bank": 1.0,
     "floors": [[-W - 3, -52, W + 3, 230, Y, 4], [*T1, R, 0.6], [*T3, R, 0.6]],
     "stairs": [[-3.4, 58.6, 3.4, 71.6, Y, R, "z"], [-3.4, 181.8, 3.4, 195, R, Y, "z"]],
     "slabs": [[T1[0] + 0.5, T1[1] + 0.5, T1[2] - 0.5, T1[3] - 0.5], [T3[0] + 0.5, T3[1] + 0.5, T3[2] - 0.5, T3[3] - 1], [-16.6, 196, 16.6, 226.6]],
     "fronts": [[a, z, b, z, Y - 0.6, R] for q in (T1, T3) for a, b, z in ((q[0], q[2], q[3] if q is T1 else q[1]), (q[0], -3.6, q[1] if q is T1 else q[3]), (3.6, q[2], q[1] if q is T1 else q[3]))]
               + [[x, q[1], x, q[3], Y - 0.6, R] for q in (T1, T3) for x in (q[0], q[2])]
               + [[s * 3.6, 59, s * 3.6, 71, Y - 0.6, Y + 3.4] for s in (-1, 1)] + [[s * 3.6, 182, s * 3.6, 194.5, Y - 0.6, Y + 3.4] for s in (-1, 1)],
     "rails": [[T1[0] + 0.5, T1[1] + 0.4, T1[0] + 0.5, T1[3] - 0.4, R], [T1[2] - 0.5, T1[1] + 0.4, T1[2] - 0.5, T1[3] - 0.4, R], [T3[0] + 0.5, T3[1] + 0.4, T3[0] + 0.5, T3[3] - 1.4, R], [T3[2] - 0.5, T3[1] + 0.4, T3[2] - 0.5, T3[3] - 1.4, R]]},
    {"do": "lamp_cart", "id": "clay", "way": [[4.5, 38.6], [-9.0, 38.6]], "stops": [13.5], "start": 1.2, "y": Y, "at_stop": 0,
     "says": "The potter's clay is dry and cracked. Everything else in this house is wet"},
    {"do": "three_guests", "id": "guests", "spy": "potter", "step": "riddle", "proof": ["extra:clay"], "after": ["done:nose"], "opens": ["riddle"], "hint": ["Chapala", "One of them has told you something that can't be true. I had the feeling on the roof, too."],
     "clay": [["Angada", "Your clay's cracking. Everything else in this house is dripping.", 4.2], ["Potter", "Good clay does that, sir.", 2.8]],
     "guests": [
         {"id": "cook", "who": "hillman1", "name": "Cook", "at": [15.5, 3.4], "face": 200, "clip": "Idle", "way": PATHS["cook"], "there": "Idle", "shows": "The cook hangs half a cloak up to dry. The other half has been torn off",
          "says": [["Cook", "I came over the north bridge with the singer. We shared my cloak. She sang the whole way, and I couldn't stop her.", 6.0]],
          "named": [["Cook", "Me? I've stood at this stove from morning till night since the day I came. Ask anybody.", 5.0]]},
         {"id": "singer", "who": "maid1", "name": "Singer", "at": [-18.4, 11.0], "face": 200, "clip": "Idle", "way": PATHS["singer"], "there": "Idle", "looks": [-60, 40], "shows": "She has half a cloak round her shoulders, and looks at the broken north bridge",
          "says": [["Singer", "It's true, I came with the cook. It was the last day before the river took the bridge away. I've still got half of his cloak.", 6.5]],
          "named": [["Singer", "It's true, I came with the cook. I've still got half of his cloak.", 4.5]]},
         {"id": "potter", "who": "hillman2", "name": "Potter", "at": [-11.0, 41.6], "face": 200, "clip": "Idle", "way": PATHS["potter"], "there": "Idle", "looks": [40, 90], "shows": "The potter stands in the rain and looks up at the hill where Rama's fire is burning",
          "says": [["Potter", "I only came yesterday, sir. Over the north bridge, like everybody else.", 5.0]],
          "named": []}]},
    {"do": "fort_water", "id": "pool", "at": [0, 0], "opens": [], "runs": [], "basins": [{"id": "yard_pool", "at": [YARD[0] + 4.5, YARD[1] + 7.5], "half": [4.5, 3.5], "brim": 0.95, "y": Y - 0.5, "high": 0.42, "low": 0.42}]},
    {"do": "lamp_cart", "id": "yard_lamp", "way": [[-12.5, YARD[1] - 6.5], [9.5, YARD[1] - 6.5]], "stops": [], "start": 4.0, "y": Y},
    {"do": "roof_chase", "id": "chase", "who": "hillman2", "from": ["done:unmask"], "opens": ["roofs"], "holds": {"15": ["done:over_the_wall"]},
     "way": [[0, 62], [0, 73], [-2, 80.6], [-2, 88.6, 1], [-8, 102], [-13.5, 106.2, 1], [-13.5, 116.6], [-4.2, 121, 1], [0, 126.6], [3, 133.6, 1], [3, 144], [3, 156.8], [3, 162.4, 1], [2, 172], [0, 176], [6, 179], [6, 181.2, 1], [3, 192, 1], [0, 200], [-1, 221]],
     "cuts": [{"at": [2, 116, 8], "before": 7, "says": "You cut him off! In his fright he drops a jar of honey and herbs. It heals you"}]},
    {"do": "north_bridge", "id": "bridge", "at": [-50, 40], "yaw": 270},
    {"do": "music_room", "id": "music", "scene": "veena", "at": [7.0, 100.2], "y": R},
]
for id, name, x, z in (("gate_lamp", "The King's Garden", -4, -14), ("terrace", "The Garden Stairs", 6, 74), ("belltower", "The Roof of the Bells", -8, 164), ("yard", "Under the North Wall", -10, 197.5)):
    d["lamps"].append({"id": id, "name": name, "at": [x, z], "wake": [x + 2, z + 0.4]})

# ------------------------------------------------ the steps
def staged(name, id, title, goal, area, at, turn=0, sky=None, **k):
    """A scene of tools/stage/ch3.py at that place of the level (rework/kit.py has the same)."""
    q = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../slice/stories/scenes", name + ".json")))
    if sky:
        q["shots"][0]["sky"] = sky
    L.step("scene", id, title, 0, goal, area=area, entry=area[:2], cast=q["cast"], shots=q["shots"], at=at, turn=turn, **({"set": q["set"]} if "set" in q else {}), **k)


staged("ch3_three_guests", "nose", "Three guests", "Go to Chapala", [0, -10, 9], [8.5, -2.0]) # clear of the kitchen's pillars: one stood in front of Chapala
L.step("solve", "riddle", "Three guests", 1, "Follow the three guests unseen, from the trees", area=[0, 26, 30], entry=[0, 2])
staged("ch3_potter_named", "unmask", "The potter", "Name the spy", [-11, 40, 12], [-11, 39.9])
L.step("solve", "roofs", "Over the roofs", 4, "Follow him over the roofs", area=[0, 190, 14], entry=[4, 75])
L.step("fight", "over_the_wall", "They came over the wall", 5, "Drive them off the roof", main=False, after="riddle", late=True, area=[0, 171, 9], entry=[-6, 165],
       guards=[{"kind": k, "at": p} for k, p in (("warrior", [-5, 173]), ("stalker", [6, 172]), ("shield", [0, 175]), ("archer", [10, 177]))])
d["mix"] = False
staged("ch3_music_room", "veena", "Tara's music room", "Look into the room", [7.7, 99.6, 2.2], [7.7, 100.28], main=False, after="riddle")
staged("ch3_north_wall", "shuka", "Under the north wall", "Stop the spy", [0, 206, 12], [-4, LEDGE - 3.2])
d["boss"] = {"file": "karkasha2", "at": list(YARD), "ring": 14.4, "burnt": 0, "wake": 16, "lamp": "yard", "goal": "Beat Karkasha in the dark", "when": ["done:shuka"]}
L.last = "shuka"
ALL = [0, 205, 40]
staged("ch3_rain_stops", "stops", "The rain stops", "Listen", ALL, [-4, 212], sky=["night", "clouds", 2.5], after="boss")
staged("ch3_king_asleep", "asleep", "The king is asleep", "Go to the king", ALL, [0, 205], sky=["night", "clouds", 0.1])
staged("ch3_at_the_gate", "gate", "At the gate", "Some weeks later", ALL, [0, -18], sky=["morning", "clear", 0.1])
staged("ch3_garland_on_floor", "garland", "The garland on the floor", "Go in with Lakshmana", ALL, [0, 205], sky=["day", "clear", 0.1])
staged("ch3_last_cloud", "cloud", "The last cloud", "Follow the others up to the cave", ALL, [0, -40], 180, sky=["evening", "clear", 0.1])
L.ending("The Last Cloud", "")
if __name__ == "__main__":
    L.write()

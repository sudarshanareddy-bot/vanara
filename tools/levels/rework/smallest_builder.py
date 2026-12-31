"""The Smallest Builder, chapter 8: the quarry, the bridge of floating stones in three stretches, the squirrel, the long road.
Puzzles: tools/levels/stones/find.cpp found and proved them; slice/extras/stones.gd plays them."""
from base import *

kit.CHAPTER.setdefault(8, "CHAPTER EIGHT")
kit.FAR.setdefault(8, [])
QUARRY, BEND, BEACH, SHOAL, SHOAL2, REEF = range(1, 7)
L = Level("smallest_builder", 8, "The Smallest Builder", [(0, -34, 6), (0, -6, 8), (0, 24, 0), (0, 50, 9), (0, 87, 0), (0, 121, 0), (0, 146, 0)], number=26, realm="shore", sky=("morning", "clear"),
          source="Valmiki's Ramayana, Yuddha Kanda 22, and later tradition", intro="Nala is to build a bridge across the sea. A hundred leagues, and the first stone is not laid yet.",
          goal="Help Nala build the bridge", gift="ocean", grown={"ocean": 1}, mix=False)
L.d["trail"] = [t for t in L.d["trail"] if t[3] <= 52]
L.d["land"] = {"middle": [0, 125], "half": [46, 185]}
L.d["land_look"] = {"water": "sea", "side": "z", "back": 237, "sand_col": [0.66, 0.56, 0.40]}

# ------------------------------------------------ the land: a quarry in the hill on the right, the way down to the beach
L.mount((40, -10), 46, 22, to=(40, 16), flat=8, step=5.5, slick=True)
L.mount((-42, -30), 40, 15, to=(-44, 20), flat=6, step=6)
L.climb((0, -46, 7.6, 9), (0, -34, 7.4, 7), (0, -6, 7.0, 10), (0, 24, 4.0, 6), (0, 44, 1.2, 9))
L.climb((0, -6, 7.0, 6), (12, -2, 7.2, 8), (17, 4, 7.2, 7), bank=2.0, trail=4.0)
CHUTE = [(11, -1), (13, 10), (14, 24), (15, 40), (16, 54), (16, 70)]
L.climb(*[(x, z, y, 3.2) for (x, z), y in zip(CHUTE[:5], (7.0, 5.6, 3.6, 1.4, 0.2))], bank=2.0, path=False)
for a, b in zip(CHUTE, CHUTE[1:5]):
    L.d["trail"].append([*a, *b, 2.6])
for x, z, r in ((11, -1, 7), (18, 4, 5), (0, 56, 12)):
    L.keep.append([x, z, r])

# ------------------------------------------------ the bridge
A = ["SSSSSSSSS", "1.1BBN21.", "...#BB.##", "SSSSSSSSS"]
B = ["SSSSSSSSS", ".23B#B.R.", "..1##B11.", ".2.BBB#.#", "SSSSSSSSS"]
C = ["SSSSSSSSS", "#.#BBB11.", "42.BBB#1.", "2..#BB13.", "SSSSSSSSS"]
L.extra("shoals", "banks", list=[[0, 87, 25, 14.5, 1.0], [0, 121, 22, 9.5, 1.0], [0, 147, 17, 6.5, 0.9]],
        free=[[0, 87, 7], [-6, 96, 4], [0, 79, 5], [3.4, 95, 4], [0, 121, 4.5], [0, 147, 5]])
L.extra("ocean", "sea", floats=[{"id": "w1", "kind": "wreck", "at": [-30, 104], "yaw": 30, "size": [3.4, 2.8, 9.0]}, {"id": "sh1", "kind": "shell", "at": [27, 71], "yaw": 60}])
GRIDS = [("first_days", (0, 64), A), ("torn", (0, 100), B), ("last_gap", (0, 128), C)]
L.extra("stones", "first_days_x", GRIDS[0][1], map=A, when=["done:first_stone"], opens=["first_days"])
L.extra("stones", "torn_x", GRIDS[1][1], map=B, built=True, breaks=["entered:raid2"], when=["done:raid2"], opens=["torn"])
L.extra("stones", "last_gap_x", GRIDS[2][1], map=C, when=["done:torn"], still=["said:sand"], opens=["last_gap"])
WHEN = {"first_days": ["!done:first_days"], "torn": ["done:raid2", "!done:torn"], "last_gap": ["done:torn", "!done:last_gap"]}
L.view("behind", (-4, 78), (17, 24), yaw=0, shows=13, tilt=11, high=1.7, when=["done:first_days", "!done:slow"])  # the evening walk
for id, (x, z), m in GRIDS:
    d = (len(m) - 1) * 3.4
    L.view("above", (x, z + d / 2), (17, d / 2 + 3.0), yaw=0, shows=36, tilt=56, cut=False, line=False, secs=1.4, when=WHEN[id])
L.extra("long_road", "road_x", **{"from": 150.5}, to=302, x=0, half=5.0, when=["said:rain"], opens=["road"],
        days=["The first day: fourteen leagues", "The second day: twenty leagues", "The third day: twenty-one leagues", "The fourth day: twenty-two leagues", "The fifth day: twenty-three leagues"])
L.view("behind", (0, -27), (6, 11), yaw=0, shows=20, tilt=14, high=2.2)
L.view("above", (12.5, 1.5), (8.5, 8.5), yaw=0, lies=12, shows=25, tilt=38, cut=False, line=False, secs=1.2)
L.view("behind", (0, 36), (7, 12), yaw=0, shows=20, tilt=14, high=2.2)
L.view("behind", (0, 226), (9, 77), yaw=0, shows=17, tilt=13, high=1.6)
L.view("behind", (0, 120), (60, 190), yaw=0, shows=22, tilt=40, high=1.0, climb=True)  # everywhere else: the level looks one way, north, from its first step to its last

# ------------------------------------------------ the quarry
L.lamp("hill", "The Quarry", 0, 4, -2)
L.stand("nila", QUARRY, -5, 3, face=(0, -6))
L.says("quarry", "nala", QUARRY, """
nala: A hundred leagues. If one stone is wrong, they all fall in. I think I'm going to be sick.
angada: Which stone do you want first?
nala: You're not going to tell me it'll be all right?
angada: I don't know if it'll be all right. I know I can hit a rock. Tell me where.
nala: Here.
""", goal="Speak with Nala", dx=5.5, dz=1.5, title="The quarry")
L.extra("quarry", "heart_x", (11, -1), way=[list(p) for p in CHUTE], ready=["said:quarry"], opens=["heart"])
L.step("solve", "heart", "The Heart of the Rock", QUARRY, "Strike the rock where Nala has marked it", area=[11, -1, 8], entry=[7, -3], intro="Heavy blows on the white ring.", done=("The rock breaks", "Four good stones roll down to the sea."))
L.says("shrine", "nala", QUARRY, """
nala: Those are good stones. They're already cut. It would save us half a day.
angada: Do you want to take them?
nala: No. I wanted somebody to say no.
""", goal="Speak with Nala by the old shrine", dx=12.5, dz=8.5, title="The old shrine")
L.extra("quarry", "shrine_x", (18.5, 3.5), part="shrine", shrine=[18.5, 3.5, 58], mend=["said:shrine"], opens=["shrine_up"])
L.step("solve", "shrine_up", "The Old Shrine", QUARRY, "Put the shrine up again", area=[18, 3.5, 7], entry=[14, 2], done=("The shrine stands again", "It has cost them half a day."))
L.leave("nala", "nila")

# ------------------------------------------------ the first stone
L.lamp("beach", "The Beach", BEACH, -9, -6)
Q = 0.0
L.step("scene", "first_stone", "The First Stone", BEACH, "Go down to the beach", area=[0, 54, 8], at=[3.4, 60], floor=True, sky={"time": "day", "weather": "clear"},
       cast=kit.players({
           "nala": {"at": [-2.6, 2.4], "face": "rama", "clip": "Idle"},
           "rama": {"at": [-4.3, 1.5], "face": "nala", "unarmed": True},
           "angada": {"look": "runner", "at": [0.2, -0.9], "face": [0, 9], "clip": "Idle"},
           "stone": {"look": "thing:name_stone", "at": [0, 1.7]},
           "bear": {"at": [-7.6, -1.6], "face": [0, 4]}, "nila": {"at": [-6.4, -2.6], "face": [0, 4]}, "jambavan": {"at": [4.2, -1.4], "face": [0, 4]},
           **{"v%d" % i: {"look": "runner", "tint": ("b89060", "c8a878", "a87850", "d0b890")[i % 4], "at": [-11 + i * 1.55 + (i % 2) * 0.5, -4.2 - (i * 7 % 5) * 1.2], "face": [0, 5]} for i in range(16)}}),
       shots=[
           shot(5.2, [-7.6, 1.9, 6.4], [-2.4, 1.2, 1.2], to=[-7.1, 1.85, 6.0], fov=42, says=("Nala", "I've written your name on it. I hope you don't mind."), speaker="nala", do={"nala": {"clip": "Talk_1", "face": "rama", "eyes": "rama"}, "rama": {"face": "nala", "eyes": "nala"}}),
           shot(3.6, [-2.35, 1.66, 3.7], [-4.3, 1.58, 1.5], to=[-2.4, 1.66, 3.6], fov=34, says=("Rama", "Why my name?"), speaker="rama", do={"rama": {"clip": "Hear_1", "eyes": "nala"}}),
           shot(5.6, [-4.7, 1.62, 0.2], [-2.6, 1.42, 2.4], to=[-4.6, 1.62, 0.3], fov=34, says=("Nala", "My hand was shaking. When I write it, it stops."), speaker="nala", do={"nala": {"clip": "Talk_2", "eyes": [-2.4, 0.8, 3.0]}}, cues=[[3.2, "nala", {"eyes": "rama"}]]),
           shot(4.4, [-3.9, 1.7, -3.0], [0, 0.95, 1.2], to=[-4.1, 1.7, -2.0], till=[0, 0.8, 2.8], fov=46, do={
               "angada": {"from": [0, 0, -0.55], "face": [0, 0, 30], "clip": "Walk", "steps": True, "go": [0, 0, 1.9], "over": 4.0, "soft": [0.8, 0.5], "bend": 0.35, "blend": 0, "hands": {"L": ["stone", 0.32, 1.25, -1.56], "R": ["stone", -0.32, 1.25, -1.56]}},
               "stone": {"go": [0, 0.01, 4.4], "over": 4.0}, "nala": {"face": [0, 0, 6], "clip": "Idle", "eyes": "stone"}, "rama": {"face": [0, 0, 6], "clip": "Idle", "eyes": "stone"}}),
           shot(3.4, [3.9, 0.9, 9.6], [0.1, 0.1, 5.6], to=[4.0, 0.9, 9.8], fov=46, do={"stone": {"from": [0, 0, 4.4], "go": [0, -5.0, 7.0], "over": 1.7, "falls": True}, "angada": {"hands": {}, "bend": 0.0, "clip": "Idle", "blend": 0.4}},
                fx=[[0.75, "sound:splash"]]),
           shot(3.8, [-1.0, 1.55, 6.2], [-3.4, 1.25, 1.4], to=[-1.2, 1.55, 5.9], fov=40, do={"nala": {"clip": "Bow_Head", "eyes": None}, "stone": {"show": False}, "rama": {"eyes": [0, -1, 8]}}),
           shot(5.4, [3.6, 0.6, 12.6], [0, -0.4, 7.4], to=[3.1, 0.6, 12.0], fov=44, do={"stone": {"show": True, "from": [0, -5.0, 7.4], "go": [0, -2.0 + Q, 7.4], "over": 4.2}, "angada": {"eyes": [0, 0, 7.4]}, "nala": {"clip": "Idle", "eyes": [0, 0, 7.4]}}),
           shot(6.4, [4.6, 1.7, 9.8], [0, 0.9, 6.0], to=[4.2, 1.6, 10.6], till=[0, 0.8, 7.4], fov=44, do={"nala": {"from": [0, 0, 3.4], "face": [0, 0, 30], "clip": "Walk", "steps": True, "go": [0, 0.001, 7.4], "over": 4.2, "soft": [0.6, 0.5], "then": "Idle", "blend": 0}, "angada": {"from": [-2.6, 0, 3.0], "face": "nala", "eyes": "nala"}},
                cues=[[4.8, "nala", {"from": [0, 0, 7.4], "go": [0, 0.45, 7.4], "over": 0.28}], [5.1, "nala", {"from": [0, 0.45, 7.4], "go": [0, 0.001, 7.4], "over": 0.24, "falls": True}]]),
           shot(3.4, [1.3, 1.9, 12.4], [-0.8, 1.1, 1.0], to=[1.6, 2.3, 13.4], fov=50, do={"nala": {"face": [-3, 0, -9], "clip": "Cheer", "blend": 0.2}, **{"v%d" % i: {"clip": "Cheer", "blend": 0.15 * (i % 3)} for i in range(16)}, "nila": {"clip": "Cheer"}, "bear": {"clip": "Cheer"}, "angada": {"face": [0, 0, 7], "clip": "Idle", "eyes": "nala"}, "rama": {"eyes": "nala"}}),
       ])

# ------------------------------------------------ the first days
L.stand("nala", BEACH, -5.5, 11.2, face=(0, 70), there=True)
L.step("solve", "first_days", "Every Stone Needs Its Neighbours", BEACH, "Push the stones into the gap with waves", area=[0, 69, 22], entry=[0, 62], clear=[[0, 62, 12]],
       intro="The strokes on a stone count the neighbours it needs beside it: the bank, a rock, or a stone that already lies still.", done=("The first stretch holds", "Nobody has built this far out into the sea before."), sky={"time": "evening", "weather": "clear"})
L.leave("nala")
WALK = [(0, 58), (0, 76), (-5, 88), (-11.5, 98.6)]
L.extra("slow_walk", "walk", way=[list(p) for p in WALK], when=["done:first_days"], opens=["slow"], lines=[
    ["laghu", "You needn't wait for me."], ["angada", "I'm not in a hurry."], ["laghu", "You're always in a hurry."],
    ["laghu", "Chapala says you carry my basket back to the front of the line at night, so that it's my turn sooner."], ["angada", "Chapala talks too much."],
    ["laghu", "It hurts less when it's warm."], ["angada", "That's good."]])
L.step("solve", "slow", "The Evening", SHOAL, "Walk out along the bridge with Laghu", area=[0, 60, 7], entry=[0, 58], clear=[])
L.step("scene", "edge", "The Evening", SHOAL, "Walk out along the bridge with Laghu", area=[-11, 97, 12], at=[-11.9, 101.4], floor=True, clear=[], sky={"time": "dusk", "weather": "clear"},
       cast=kit.players({"laghu": {"at": [0.55, 0.0], "face": [0.55, 9], "clip": "Bench"}, "angada": {"look": "runner", "at": [-0.55, 0.0], "face": [-0.55, 9], "clip": "Bench"}}),
       shots=[
           shot(6.4, [2.7, 1.0, 2.9], [0.1, 0.55, 0.1], to=[2.4, 1.0, 2.8], fov=38, says=("Laghu", "I'm not angry every day any more. Only some days."), speaker="laghu", do={"laghu": {"eyes": [2, 0, 9]}, "angada": {"eyes": [-1, 0, 12]}}, cues=[[4.4, "angada", {"eyes": "laghu"}]]),
           shot(6.0, [0.6, 1.5, -3.6], [0, 0.9, 6], to=[0.5, 1.9, -4.4], fov=46, do={"laghu": {"eyes": [1, 1, 40]}, "angada": {"eyes": [-1, 1, 40]}}),
       ])

# ------------------------------------------------ the raid
L.lamp("shoal", "The First Sandbank", SHOAL, -16, 5)
L.fight("raid", "The Raid at Dusk", SHOAL, "warrior scout scout archer", "Defend the bridge", late=True, clear=[], area=[0, 87, 13], intro="They have come out of the sea to break what was built.")
L.d["tasks"][-1]["guards"] = [{"kind": k, "at": p} for k, p in (("warrior", [9, 90]), ("scout", [14, 85]), ("scout", [-13, 91]), ("archer", [17, 91]))]
L.fight("raid2", "The Big One Breaks the Bridge", SHOAL, "brute", "Drive them back into the sea", late=True, clear=[], area=[0, 87, 13], sky={"time": "morning", "weather": "clear"}, done=("The raid is over", "But six stones have been torn out of the bridge."))
L.d["tasks"][-1]["guards"] = [{"kind": k, "at": p} for k, p in (("brute", [2, 95]), ("captain", [-9, 94]), ("warrior", [10, 93]), ("archer", [-17, 90]))]
L.stand("nala", SHOAL, -5.5, 11.4, face=(0, 106), there=True)
L.step("solve", "torn", "What Was Broken", SHOAL, "Lay the broken stretch again", area=[0, 106, 22], entry=[0, 97], clear=[], intro="A raft stops a stone, but it holds nothing up. A heavy blow knocks a wrong stone loose.", done=("The bridge is whole again", "It took them one morning."), sky={"time": "day", "weather": "clear"})
L.leave("nala")

# ------------------------------------------------ the last gap, the smallest one
L.lamp("second", "The Second Sandbank", SHOAL2, -13, 3)
L.stand("nala", SHOAL2, -5.5, 5.4, face=(0, 134), there=True)
L.step("solve", "last_gap", "The Last Gap", SHOAL2, "Close the last gap", area=[0, 134, 22], entry=[0, 124], clear=[], done=("One stone is loose", "It fits, but it will not lie still."))
L.leave("nala")
X, Z = -3.4, 131.4  # the middle of the scene: the stone before the last one
TOP = 0.205
CR = [0.0, 0.02, 1.72]  # the crack
L.step("scene", "squirrel", "The Smallest One", SHOAL2, "Look at the loose stone", area=[0, 127, 12], at=[X, Z], floor=True, clear=[],
       cast=kit.players({
           "rama": {"at": [2.9, -0.7], "face": [0, 1.6], "unarmed": True}, "bear": {"at": [1.5, 1.9], "face": [-9, 1.7]},
           "angada": {"look": "runner", "at": [3.9, 1.5], "face": [0, 1.6], "clip": "Load"}, "jambavan": {"at": [5.0, 2.2], "face": [0, 1.6]},
           "rock": {"look": "thing:load_rock", "at": [3.80, 1.86, 1.20]}, "low": {"look": "thing:flat_stone", "at": [0.86, 0, 0.04]}, "sq": {"look": "thing:squirrel", "at": [0.5, 0, -7.2], "size": 1.25}}),
       shots=[
           shot(4.4, [1.0, 0.32, -7.9], [0.42, 0.1, -7.0], to=[0.9, 0.32, -7.8], till=[0.3, 0.1, -5.8], fov=34, do={"sq": {"clip": "Shake"}, "angada": {"clip": "Load"}},
                cues=[[1.8, "sq", {"go": [0.2, 0, -3.2], "over": 2.4, "face": [0, 0, 9], "ease": False}]]),
           shot(4.6, [-1.9, 0.55, 0.0], [0.05, 0.08, 1.4], to=[-1.7, 0.5, 0.1], fov=34, do={"sq": {"from": [0.1, 0, -1.6], "go": [0.0, 0, 1.35], "over": 1.7, "face": [0, 0, 9], "ease": False}},
                cues=[[2.1, "sq", {"clip": "Shake"}]], fx=[[2.2, "sand", CR, 0.4]]),
           shot(4.2, [-3.2, 0.5, 2.9], [0.6, 1.0, 1.5], to=[-3.1, 0.5, 2.8], fov=48, says=("Bear", "Out of the way, little one! We're carrying mountains here!"), speaker="bear", do={"bear": {"clip": "Talk_Loud", "eyes": "sq"}, "sq": {"from": [0, 0, 1.35], "face": [3, 0, 1.6], "clip": "Idle"}}),
           shot(3.6, [1.0, 1.65, 1.6], [2.9, 1.6, -0.7], to=[1.1, 1.65, 1.4], fov=34, says=("Rama", "Wait."), speaker="rama", do={"rama": {"clip": "Stay", "eyes": "bear"}}),
           shot(5.0, [-2.6, 0.7, 3.4], [0.9, 0.95, 0.9], to=[-2.4, 0.7, 3.3], fov=48, says=("Rama", "Look at what it is doing."), speaker="rama", do={"rama": {"clip": "Idle", "eyes": "sq"}, "bear": {"clip": "Hear_1", "eyes": "sq"}, "sq": {"face": [0, 0, 9]}},
                cues=[[1.6, "sq", {"clip": "Shake"}], [3.2, "sq", {"face": [0, 0, -9], "go": [0.3, 0, -3.4], "over": 1.9, "ease": False}]], fx=[[1.7, "sand", CR, 0.4]]),
           shot(3.6, [-0.4, 1.7, 0.4], [1.6, 1.62, 1.9], to=[-0.3, 1.7, 0.5], fov=36, says=("Bear", "That's only a bit of sand, my lord."), speaker="bear", do={"bear": {"clip": "Talk_1", "face": "rama", "eyes": "rama"}, "sq": {"show": False}}),
           shot(7.0, [0.9, 1.6, 1.0], [2.8, 1.58, -0.7], to=[1.1, 1.6, 0.8], fov=32, says=("Rama", "Yes. It has carried as much as it can."), speaker="rama", do={"rama": {"clip": "Idle", "eyes": "bear"}}, cues=[[3.6, "says", "Rama", "You and I have not done more than that."]]),
           shot(6.6, [-1.7, 0.8, -1.25], [0.8, 0.70, 0.1], to=[-1.15, 0.66, -1.0], till=[0.75, 0.52, 0.1], fov=46, do={"rama": {"from": [1.35, 0, 0.1], "face": [-2, 0, 0.5], "clip": "Kneel_Down", "blend": 0, "eyes": "sq"}, "sq": {"show": True, "from": [-1.5, 0, 1.2], "go": [0.5, 0, 0.06], "over": 1.5, "wait": 1.4, "face": "rama", "ease": False}, "bear": {"from": [2.9, 0, 2.3], "face": "sq"}},
                cues=[[2.4, "rama", {"clip": "Small_Friend", "blend": 0.8}], [3.6, "sq", {"go": [0.70, TOP, 0.05], "over": 0.35, "face": "rama"}]]),
           shot(7.4, [0.05, 0.95, -0.78], [0.82, 0.26, 0.03], to=[0.10, 0.9, -0.72], till=[0.70, 0.20, -0.03], fov=36, do={"rama": {"clip": "Small_Stroke", "blend": 0.5}, "sq": {"from": [0.86, TOP, 0.035], "face": [9, 0, 0.0], "clip": "Low"}}, cues=[[2.4, "sq", {"clip": "Stripes"}], [4.7, "sq", {"clip": "Idle", "go": [0.52, 0, -0.14], "over": 0.5, "face": [9, 0, 3]}], [5.0, "rama", {"clip": "Small_Friend", "blend": 0.6}]]),
           shot(5.6, [-1.15, 0.55, -1.2], [0.75, 0.68, 0.1], to=[-1.0, 0.55, -1.1], fov=52, heads=[], says=("Rama", "Thank you, my little friend."), speaker="rama", do={"rama": {"clip": "Small_Friend", "blend": 0.5, "eyes": "sq"}, "sq": {"from": [0.46, 0, -0.14], "face": "rama", "clip": "Idle"}}),
           shot(4.4, [1.5, 1.66, 1.75], [4.0, 1.62, 1.4], to=[1.7, 1.66, 1.75], fov=40, do={"angada": {"clip": "Load", "eyes": "rama"}, "jambavan": {"from": [4.9, 0, 2.35], "face": "angada", "eyes": "angada"}, "bear": {"from": [0.6, 0, 3.4]}, "sq": {"show": False}, "rama": {"from": [1.35, 0, -1.6]}}),
       ])
L.stand("rama", SHOAL2, 3.0, 4.6, face=(-3.4, 134), there=True)
L.stand("jambavan", SHOAL2, 5.4, 3.4, face=(0, 134), there=True)
L.stand("laghu", SHOAL2, -5.6, 5.4, face=(-3.4, 134), there=True)
L.says("sand", "laghu", SHOAL2, """
laghu: It's only loose because of the crack. Sand fills a crack better than a rock does.
angada: How do you know?
laghu: I watched the squirrel. And I've got a whole basket of small stones.
""", goal="Speak with Laghu at the loose stone", place=False, title="Laghu's basket", area=[-3.4, 126.4, 5], clear=[])
L.says("rain", "jambavan", SHOAL2, """
jambavan: What's the matter?
angada: I came to his cave to kill him.
jambavan: I know.
angada: And he told me to come in out of the rain.
""", goal="Speak with Jambavan", place=False, title="Jambavan", area=[5.4, 124.4, 4], clear=[])
L.step("solve", "road", "Five Days", REEF, "Run south, the bridge grows before you", area=[0, 226, 86], entry=[0, 145], clear=[], sky={"time": "evening", "weather": "clear"}, done=("A hundred leagues in five days", "Far ahead lies Lanka."))

# ------------------------------------------------ the host at work
TO_SEA = [(-5, -12), (-4.6, 6), (-5, 24), (-7.5, 40), (-9, 56)]
L.extra("builders", "host",
        stacks=[[-13, 55, 12, 6], [12.5, 57, -20, 5], [-6.2, -17.5, 40, 4], [6, 12, 70, 3], [-21, 80, 15, 6], [15.5, 80.5, -35, 4], [-12, 117.5, 20, 4], [9, 148.5, 10, 3]],
        face=[[14.5, -14, -84, 5, 4], [-15.5, 3, 95, 4, 3]], rubble=[[13, 0, 9, 260], [2, -8, 9, 120], [-8, -16, 5, 90], [14, 14, 4, 80], [-13, 56, 5, 70], [12, 58, 5, 60], [16, 82, 4, 40]],
        awnings=[[-19, 87.5, 25, "a63a12"], [-14.5, 47, 130, "b5651d"], [-17, 121.5, 160, "8c2f1b"]],
        carriers=[{"way": [list(p) for p in TO_SEA], "n": 7}, {"way": [[5, 80], [5.5, 96]], "n": 3, "when": ["done:first_days", "!done:slow"]},
                  {"way": [[-1.6, 78], [3.4, 92], [3.4, 118]], "n": 5, "when": ["done:torn"]}],
        sledges=[{"way": [[-3.2, 2], [-3, 22], [-2.6, 40]], "n": 6, "when": ["!done:first_stone"]}])
L.d["props"] = [["rope", -10.5, 58.5, 20, 1.0], ["rope", 9, 60, 100, 1.0], ["post", -14, 60.5, 0, 1.0], ["mortar", -8.6, -9.5, 0, 1.0], ["sack", -9.6, -10.6, 30, 1.0], ["timber", -17, 50, 75, 1.0], ["timber", 17.5, 52, 20, 1.0],
                ["campfire", -18, 84.5, 0, 1.0], ["jar", -19.4, 86.5, 0, 1.0], ["meal", -16.6, 85.6, 40, 1.0], ["rope", 8, 98, 60, 1.0], ["timber", 18, 93, 110, 1.0], ["boat", 20.5, 81, 30, 1.0], ["rope", -9, 114.5, 10, 1.0], ["jar", 8, 116, 0, 1.0]]
PEOPLE_AT = [(-15.5, 52, 60, "Idle", []), (14.5, 60, 200, "Idle_1", []), (-20, 86, 120, "Sit", ["done:first_days"]), (-17.2, 82.6, 330, "Sit_Talk", ["done:first_days"]), (-6.5, -13, 20, "Idle", []), (17, 83, 250, "Sit", ["done:first_days", "!entered:raid"]), (-14.5, 120, 60, "Idle_1", ["done:torn"])]
for n, (x, z, yaw, clip, when) in enumerate(PEOPLE_AT):
    L.d["folk"].append({"at": [x, z], "yaw": yaw, "look": "runner", "tint": ("b89060", "c8a878", "a87850", "d0b890")[n % 4], "clip": clip, "when": when})

# ------------------------------------------------ finds, lore
L.extra("names", "names", (14.5, 116.5), yaw=205, says="You said you'd have brought her home in a day. It's taken us a bit longer.", gives={"petals": 1})
L.extra("find", "store", (-19, 83), what="nest", tip="Look", near=2.2, says="Nuts, and one little stone. Somebody has scratched Rama's name on it.", tells="He leaves the squirrel its store", gives={"petals": 1})
L.card("nala_bridge", "A Hundred Leagues in Five Days", "Valmiki's Ramayana", "Yuddha Kanda 22", "Nala is the son of Vishvakarma, the builder of the gods. He builds the bridge in five days: fourteen leagues on the first, then twenty, twenty-one, twenty-two and twenty-three.\n\nHe had kept quiet about what he could do, he says, because nobody had asked him.", "setu", [0.5, 0.5, 0.6], when=["done:first_days"])
L.card("squirrel", "Three Stripes", "Later tradition", "Ranganatha Ramayana, and stories told in the south of India", "The squirrel is not in Valmiki's Ramayana. The Telugu Ranganatha Ramayana tells of it, and so do grandparents all over the south.\n\nThe palm squirrel of India has three light stripes down its back. People say they are the marks of Rama's fingers. The name of Rama on the floating stones is later tradition too.", "setu", [0.4, 0.6, 0.6], when=["done:squirrel"])
L.ending("Everybody Counts", "A hundred leagues of stone, and a little sand.")
L.done()

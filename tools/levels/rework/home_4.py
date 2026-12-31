"""The Lamps of Ayodhya, part 4: the meadow before the city, the street of lamps, the river, the hall, the gate.
The street runs along +z from the city gate to a square; there the river lies to the left (-x), the palace to the right."""
import sys
from kit import *

HALF, DEEP = 5.0, 4.0   # half the street; half a house
S = 1.5708
b, low, lines = [], [], []


def house(x, z, turn, seed, floors=2):
    b.append(["town_house", round(x, 1), round(z, 1), turn, 1.0, {"stone": "pale", "seed": seed, "floors": floors}])


# the gate, and the wall that runs on from it
b.append(["tower_front", 0, -36, 0.0, 1.0, {"stone": "pale", "floors": 4}])
for s in (-1, 1):
    for k in range(5 if s < 0 else 9): # to the left only as far as the river
        b.append(["carved_wall", s * (11 + 4 * k), -35, 0.0, 1.0, {"stone": "pale"}])
# the street: both rows face it, the lanes between them stay open
n = 0
for z in (-24, -15.6, -7.2, 3.6, 12, 20.4, 28.8):
    for s in (-1, 1):
        n += 1
        house(s * (HALF + DEEP + 0.3), z, s * S, n, 2 + (n * 5 % 3 == 0))
    if z not in (-7.2,):
        house(-20, z + 1, -S, n + 20, 3); house(20, z + 1, S, n + 30, 3)
# the short street down to the river: houses left and right of it
for x in (-15.5, -24):
    house(x, 63.5, 0.0, n + int(-x), 2)
# river front: steps without a seam, a small pavilion at each end, houses behind
for k in range(9):
    b.append(["ghat", -30, 18 + 8 * k, S, 1.0, {"stone": "pale", "y": 0.02, "steps": 12}])
for z in (24, 76):
    b.append(["river_pavilion", -27, z, S, 1.0, {"stone": "pale"}])
# the other bank: the city goes on there
for k in range(13):
    b.append(["ghat", -78, 2 + 8 * k, -S, 1.0, {"stone": "pale", "y": 0.02, "steps": 12}])
    if k % 4 == 1:
        b.append(["river_pavilion", -81, 2 + 8 * k, -S, 1.0, {"stone": "pale"}])
    house(-88 - k % 2, 2 + 8.4 * k, -S, 60 + k, 2 + k % 2)
b.append(["temple_red", -104, 44, S, 1.3]); b.append(["stone_temple", -104, 84, S, 1.2])
# the palace, and before it the open hall
b.append(["pillared_hall", 24, 50, S, 1.0, {"stone": "pale", "bays": [5, 3], "high": 6, "open": True}])
b.append(["stair", 15.66, 50, S, 1.0, {"stone": "pale", "wide": 7.0, "high": 0.9}])
b.append(["palace_front", 40, 50, S, 1.0, {"stone": "pale"}])
# the temple at the end of the street, and houses that close the square
b.append(["temple_red", 0, 84, 3.1416, 1.35])
house(-14, 73, -S, 81, 2); house(14, 73, S, 82, 3); house(13, 64.3, 0.0, 83, 2); house(-20, 39, 3.1416, 84, 2); house(13.6, 35.5, 3.1416, 85, 3)

for z in range(-29, 35, 4):
    low += [[-HALF + 0.7, z], [HALF - 0.7, z + 2]]
for a in range(8):
    if a not in (0, 2, 4, 6):
        low.append([round(9 * math.sin(a * math.tau / 8 + .1), 1), round(50 + 9 * math.cos(a * math.tau / 8 + .1), 1)])
low += [[s * 3.2, z] for z in (62, 66, 70) for s in (-1, 1)]
low += [[x, 50 + s * 5.2] for x in (-12, -17, -22) for s in (-1, 1)] + [[-28.6, z] for z in range(30, 72, 3)]


# ---- who is there. Evening: from the two sandals until he sits down by the river
EVE, NIGHT, DAY = ["done:sandals", "!done:river"], ["done:sandals", "!done:river"], ["done:river"]
people, chats, leads = [], [], []
MEN, WOMEN = ["citizen1", "citizen2", "citizen3"], ["woman1", "woman2", "woman3"]


def who(k):
    return (WOMEN if k % 2 else MEN)[k // 2 % (len(WOMEN) if k % 2 else len(MEN))]


def one(who_, x, z, face, clip="Idle", when=EVE, **more):
    people.append({"who": who_, "at": [x, z], "face": face, "clip": clip, "when": when, **more})


# they have all run out to the road: two rows, from the meadow to the gate
for k in range(14):
    side = 1 if k % 2 else -1
    one(who(k), side * (4.6 + (k * 7 % 5) * 0.25), -48 - 2.6 * (k // 2), [0, -62], "Clap" if k % 3 else "Idle", ["!done:river"])
for s in (-1, 1):
    one("citizen3" if s < 0 else "citizen1", s * 4.0, -41.5, [0, -60], when=[])
# music in the gap between the houses; whoever likes may dance
one("citizen3", -6.3, -2.4, [0, -1.6], "Drum")
one("citizen1", -6.0, -0.9, [0, -1.6], "Flute")
one("woman2", -5.0, -3.4, [0, -1.6], "Clap"); one("hermit", -5.2, 0.3, [0, -1.6], "Clap")
one("woman2", -3.6, -2.6, [-6, -1.6], "Dance", does="dance"); one("citizen2", -3.4, -0.6, [-6, -1.6], "Dance"); one("woman3", -2.7, -1.6, [-6, -1.6], "Dance", size=0.68)
one("woman1", 4.0, -1.0, [-6, -1.6], "Clap"); one("child_human", 3.6, -2.1, [-6, -1.6], "Clap")
# something to eat
one("woman3", 4.0, -11.4, [0, -12], "Give", holds="dish", does="sweet", name="Woman", says="Take one. Take two, they're small.")
one("woman3", -3.9, 16.2, [0, 16], "Give", holds="dish", does="sweet", name="Old woman", says="Eat, eat. You've come such a long way.")
one("woman1", 7.6, 44.6, [4, 46], "Give", holds="dish", does="sweet", name="Woman", says="These are for whoever brought him home.")
# children: three light lamps, one has a question
for k, (x, z) in enumerate(((-3.2, -20), (3.0, 9), (-3.0, 30), (-15, 46.4))):  # boys and girls
    one("woman3" if k % 2 else "child_human", x, z, 0, lights=True, **({"size": 0.68} if k % 2 else {}))
one("child_human", 1.7, 24.5, [0, 20], does="tail", asks="Is that real? May I touch it?", says="It's warm!")
# strollers
for k, way in enumerate(([[1.6, -28], [1.9, 32]], [[-1.7, 34], [-2.0, -26]], [[2.3, 30], [2.4, 4]], [[-9, 47.5], [-26, 47.2]], [[3, 60], [3.4, 74]], [[-26.8, 22], [-26.9, 44]], [[-27.2, 78], [-27, 56]])):
    one(who(k + 3), *way[0], 0, "Walk", way=way, pace=0.85 + 0.07 * (k % 3))
# doorsteps, the river front, the temple
for k, (x, z, f, c) in enumerate(((3.9, 5.5, -90, "Clap"), (-3.9, 9.6, 90, "Idle"), (3.9, 21.5, -90, "Idle"), (-3.9, 26.5, 90, "Light_Sill"), (-28.8, 33, -90, "Sit"), (-28.7, 34.2, -90, "Sit"), (-28.8, 63, -90, "Sit"),
                                 (2.6, 72, 0, "Namaste"), (-1.4, 73, 0, "Namaste"))):
    one(who(k + 1), x, z, f, c if c != "Light_Sill" else "Idle")
# Jambavan by the well, and everybody who is small
WELL = [6.4, 57.4]
one("jambavan", 5.6, 55.6, [2.6, 54.4], "Sit")
for k in range(9):
    a = 0.35 + k * 0.33 + (k % 2) * 0.1
    r = 2.1 + 0.85 * (k % 2)
    one("woman3" if k % 3 == 1 else "child_human", round(5.6 - r * math.sin(a + 0.55), 2), round(55.6 - r * math.cos(a - 0.35), 2), [5.6, 55.6], "Listen" if k % 4 else "Sit", **({"size": 0.68} if k % 3 == 1 else {}))
chats.append({"at": [4.0, 54.0], "near": 7.5, "when": EVE, "lines": [["jambavan", "And there I was, high up in the air, and Vali turned his head.", 4.2], ["jambavan", "Nobody ever talks about that day, and I'm going to tell you why he did it.", 4.8]]})
# Nila and the oven
OVEN = [8.4, 41.4, 200]
one("nila", 6.4, 41.9, OVEN[:2], "Idle"); one("citizen2", 7.5, 43.0, OVEN[:2], "Talk")
chats.append({"at": [5.0, 43.0], "near": 6.0, "when": EVE, "lines": [["nila", "You're building it too high.", 3.0]]})
# Rama and Sita stand at the top of the steps of the hall and look at the lamps
one("rama", 18.6, 49.4, -90); one("sita", 18.6, 50.6, -90); one("lakshmana", 19.6, 47.2, -90)
# Laghu counts
leads.append({"id": "laghu", "who": ["laghu_lame", "chapala"], "way": [[1.5, 37], [0.5, 44], [-6, 50], [-24, 49], [-28.3, 46.9]], "when": EVE,
              "lines": [[0.5, "laghu_lame", "Four thousand and twelve. Four thousand and thirteen.", 4.2], [5, "chapala", "What are you doing?", 2.2], [8, "laghu_lame", "I'm counting them.", 2.4], [37.0, "laghu_lame", "I give up.", 3.0]]})
things = [["well", *WELL, 25, 1.0], ["oven", *OVEN, 1.0], ["throne", 28.55, 50, 90, 1.0], ["sweets", 9.6, 45.6, 250, 1.0], ["sweets", 4.4, 32.6, -90, 0.9]]
things += [["flag", s * 5.6, z, 0 if s > 0 else 180, 1.0] for z in (-45, -53, -61, -69) for s in (-1, 1)] + [["flag", 15.0, 44.8, 90, 1.0], ["flag", 15.0, 55.2, 90, 1.0]]
garlands = []
for z in (-24, -15.6, -7.2, 3.6, 12, 20.4, 28.8): # from balcony to balcony
    garlands.append([-5.2, 6.9, z + 1, 5.2, 6.9, z + 1])
garlands += [[-2.13, 4.5, -34.7, 2.13, 4.5, -34.7]]  # let into the walls of the way through


# a tower of lamps in the middle of the square, and lamps where the houses have none of their own
b.append(["lamp_tower", 0, 58, 0.0, 1.0])
more = []
for k, (up, half) in enumerate(((0.42, 1.55), (0.82, 1.2), (1.22, 0.9), (2.12, 0.62), (3.3, 0.62), (4.4, 0.6), (5.5, 0.58), (6.6, 0.56), (7.7, 0.54), (8.8, 0.5))):
    for q in range(12 if k < 3 else 8):
        a = q * math.tau / (12 if k < 3 else 8)
        c, s = math.cos(a), math.sin(a)
        far = half / max(abs(c), abs(s)) if k < 3 else half
        more.append([round(c * far, 2), up, round(58 + s * far, 2)])
more += [[17.2, 0.92, 41 + 0.75 * k] for k in range(25) if abs(41 + 0.75 * k - 50) > 3.8]   # the edge of the hall
more += [[x, 0.0, z] for z in (76.6, 77.4) for x in (-5.5, -4.5, -3.5, -2.5, 2.5, 3.5, 4.5, 5.5)]   # before the temple


def behind(at, half, yaw, shows, tilt, high):
    return {"look": "behind", "at": at, "half": half, "yaw": yaw, "shows": shows, "tilt": tilt, "high": high, "climb": True}


def scene(id_, title, file, area, at, turn, after=None, goal="", **more):
    """A great moment from tools/stage/ch11.py, played here."""
    q = json.load(open(os.path.join(ROOT, "slice/stories/scenes", file + ".json")))
    return {**{k: v for k, v in q.items() if k != "about"}, "type": "scene", "id": id_, "title": title, "goal": goal, "area": area, "at": at, "turn": turn, "main": True, **({"after": after} if after else {}), **more}


d = {"id": "rw_home_4", "number": 102, "name": "The Lamps of Ayodhya", "kicker": "CHAPTER ELEVEN", "intro": "Ayodhya. The king is coming home.", "goal": "Go with Rama to the city",
     "chapter": -1, "seed": 41, "realm": "garden", "source": "Valmiki's Ramayana, Yuddha Kanda 127 and 128",
     "land": {"middle": [-28, 5], "half": [84, 100]}, "land_look": {"water": "none", "level": -2.3, "bed": -5.6, "paved": 1.0, "slab": [0.62, 0.57, 0.47]}, "country": {"hills": 0.15, "places": []},
     "start": [0, -88], "town": True, "at_rest": True,
     "lines": [{"do": "river", "wide": 43, "deep": 2.8, "way": [[-62, -190, 100], [-55, -60, 100], [-54, 0, 100], [-54, 60, 100], [-54, 120, 100], [-62, 210, 130]]}],
     "courts": [[7, 26, 37.2, 62], [-99, 50, 21, 54]],
     "trail": [[0, -90, 0, 50, HALF], [0, 50, 0, 50, 10], [0, 50, -30, 50, 7], [-27, 16, -27, 84, 3.2], [0, 50, 18, 50, 8]],
     "sky": {"time": "evening", "weather": "clear", "changes": [{"after": "sandals", "time": "lamplight"}, {"after": "river", "time": "morning"}]},
     "buildings": b,
     "garlands": garlands,
     "views": [behind([0, -68], [9, 22], 0, 12, 7, 2.2),  # the gate grows before him
               behind([0, -33], [6, 13], 0, 8, 5, 1.7),  # through it, the camera too
               behind([0, 28], [10, 50], 0, 12, 8, 2.2),
               behind([-24.5, 50], [13.5, 13], 270, 12, 4, 1.9),
               behind([20.5, 50], [10, 12], 90, 13, 7, 2.2),
               behind([-28.5, 25], [3.5, 11.8], 0, 11, 6, 2.0), behind([-28.5, 75], [3.5, 11.8], 0, 11, 6, 2.0)],  # the last two: along the water
     "extras": [{"do": "free_lamps", "id": "lamps", "at": [0, 0], "low": low, "when": ["done:sandals"], "all": ["done:street"], "day": ["done:river"], "bank": -36, "lit": 0.3, "more": more},
                {"do": "city_ground", "id": "ground", "at": [0, 0], "flat": [[-30, -36, 56, 92, 0.0, 14], [-124, -30, -78, 112, 0.0, 10]],
                 "river_steps": [[-30, 14, 86, -1, -5.0], [-78, -2, 102, 1, -5.0]]},
                {"do": "city_things", "id": "things", "at": [0, 0], "things": things},
                # on the roof by the gate, from where one sees the road to the south
                {"do": "find", "id": "years", "at": [9.6, -23.4], "up": 7.34, "what": "diya", "size": 1.8, "near": 2.0, "tip": "Look at the lamp",
                 "tells": "Fourteen notches are cut into the foot of this lamp. Somebody has counted the years up here.", "gives": {"petals": 1}},
                {"do": "street_life", "id": "life", "at": [0, 0], "people": people, "chats": chats, "leads": leads,
                 "rest": {"at": [-30, 50, 3.6], "yaw": -90, "when": ["done:street"], "tip": "Sit down by the water"}, "opens": ["river"]}],
     "tasks": [scene("sandals", "Two sandals", "ch11_two_sandals", [0, -62, 6], [0, -62], 180, goal="Go with Rama to the city", room=9.0),
               {"type": "reach", "id": "street", "title": "The city of lamps", "goal": "", "area": [-22, 50, 5], "main": True, "after": "sandals"},
               {"type": "solve", "id": "river", "title": "The river", "goal": "", "area": [-29, 50, 2], "main": True, "after": "street"},
               scene("his_name", "His name", "ch11_his_name", [-30, 50, 30], [24, 50], 90, after="river", up=0.92, room=9.0),
               scene("pearls", "Pearls", "ch11_pearls", [-30, 50, 30], [19.2, 46], 90, after="his_name", up=0.92, room=14.0),
               scene("farewell", "You are needed at home", "ch11_needed_at_home", [0, -40, 5], [0, -45], 0, after="pearls", goal="Go to the city gate", room=8.0)]}
d["extras"].sort(key=lambda e: e["do"] != "street_life")  # sitting down comes before the lamps that stand there
write(d, {})

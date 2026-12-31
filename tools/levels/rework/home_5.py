"""The Lamps of Ayodhya, last part: home. The land of The First Lamp of Harvest (harvest_lamp.py), the same way, the same rock,
nobody to fight. Order: up to the rock (scene), four dishes to the table on the roof terrace, dinner (scene), a year goes by,
up the hill with a small girl, the great lamp (scene); then he may stay as long as he likes."""
import copy
from kit import *
import harvest_lamp as H

ROOF = [33.4, 129.5]     # the terrace: the end of the highest lane, 7 m up, over the whole valley
TABLE = [33.4, 130.5]
ROCK = [30.5, 163.5]
LAMP = H.LAMP

d = copy.deepcopy(H.d)
for k in ("tasks", "story", "ending", "about"):
    d.pop(k, None)
d["climbs"][1]["way"] = [[33.5, -8, H.C, 6.9], [33.5, 137.5, H.C, 6.9]]  # the highest terrace goes on as the palace roof
d["lamps"] = [q for q in d["lamps"] if q["id"] in ("gate", "street", "foot")]
d["extras"] = [e for e in d["extras"] if e["do"] == "pilgrim_steps" or e["id"] == "press_lamp"]
d["loose"] = [q for q in d["loose"] if q[2] < 126]
d["country"] = {**d.get("country", {}), "opens": {"at": [30.6, 201.4], "yaw": 14, "wide": 66, "far": 150},
    "places": [{**q, "at": [112, 520], "r": 130, "h": 66} if q["name"] == "Rishyamukha" else q for q in d.get("country", {}).get("places", [])]}  # the last picture: over the valley and the river to the other hill
d.update({
    "id": "rw_home_5", "number": 103, "name": "The Lamps of Ayodhya", "kicker": "CHAPTER ELEVEN", "chapter": -1, "about": "Written by tools/levels/rework/home_5.py; change it there.",
    "intro": "The hills of home, in the last light. Sugriva has asked him to come up to the old rock.", "goal": "Walk up to the rock with the scratches",
    "source": "Valmiki's Ramayana, Yuddha Kanda 128: the vanaras go home happily. The rest is a side story", "at_rest": True, "number": 35, "seed": 105,
    "sky": {"time": "evening", "weather": "clear", "own": {"shade": 1.7, "warm": -0.2}, "changes": [{"after": "rock", "time": "dusk"}, {"after": "dinner", "time": "night_of_lamps"}]},
    "views": [{"at": [30, 205.5], "half": [10, 4.5], "yaw": 14, "look": "behind", "line": False, "cut": False, "tilt": 8, "high": 2.0, "follow": True, "shows": 18, "when": ["done:both_hills"]}],
})

BEFORE, AFTER = ["!done:dinner"], ["done:dinner"]
people = []


def one(who, x, z, face, clip="Idle", when=BEFORE, **more):
    people.append({"who": who, "at": [x, z], "face": face, "clip": clip, "when": when, **more})


# the orchard at harvest: baskets, children, somebody who has waited
one("maid1", 3.4, 8, [0, 6], "Idle"); one("worker1", 3.2, 13, [5, 14], "Look_Up"); one("child", -3.4, 5, [0, 0], "Clap"); one("mother", -4.2, 4.2, [0, 0], "Namaste")
one("maid2", -3.6, 17, [0, 18], "Give", holds="dish", does="sweet", name="Woman", says="The first mangoes are yours, Angada. They always were.")
one("child", 2.6, 27, [0, 24], does="tail", asks="Did you really stand in front of Ravana?", says="And nobody could move your foot?")
one("elder", -3.0, 33, [0, 34], "Namaste"); one("worker2", 16, 60, 180, "Walk", way=[[16, 60], [14.5, 100]], pace=0.9)
one("worker3", 2.2, 70, 90, "Idle"); one("maid1", 1.6, 88, [4, 90], "Light_Sill"); one("child", 15.4, 72, [18, 74], "Dance"); one("child", 15.0, 73.4, [18, 74], "Clap")
one("jambavan", 27.6, 122.6, [27, 112], "Idle", ["done:rock", "!done:dinner"]); one("tara", 35.2, 127.0, TABLE, "Idle", ["done:rock", "!done:dinner"]); one("nila", 35.6, 133.4, TABLE, "Idle", ["done:rock", "!done:dinner"])
one("sugriva", 29.2, 164.6, [27, 160], "Idle", ["!done:rock"])
# a year later: they have all come up to the lamp
for k, (x, z) in enumerate(((22.4, 190.5), (23.6, 187.6), (26.4, 186.0), (34.4, 186.2), (37.4, 188.4), (38.6, 191.6), (21.4, 193.6), (39.2, 194.8))):
    one(("maid1", "worker1", "mother", "worker2", "maid2", "elder", "soldier", "worker3")[k], x, z, LAMP, "Clap" if k % 3 == 1 else "Idle", ["done:dinner"])
one("dadhimukha", 31.8, 194.2, [28, 190], "Idle", ["done:dinner", "!done:both_hills"])
one("tara", 33.4, 193.2, LAMP, "Idle", ["done:dinner"]); one("jambavan", 20.8, 196.6, LAMP, "Idle", ["done:dinner"])
one("chapala", 27.8, 203.6, 14, "Idle", ["done:both_hills"]); one("laghu_lame", 33.0, 203.2, 14, "Idle", ["done:both_hills"])

UP = [[17, 138], [12, 150], [26, 161], [13, 174], [25, 187], [28.4, 191.2]]
leads = [{"id": "girl", "who": ["child", "chapala"], "way": UP, "when": ["done:dinner", "!done:both_hills"], "lines": [
    [2, "child", "Is this mace really yours? It's so small.", 3.4], [9, "chapala", "It was made for him when he was five. He's only lent it to you.", 4.4],
    [30, "child", "What do I do when we get there?", 3.0], [34, "chapala", "You'll see. He was just as nervous.", 3.2], [58, "child", "I'm not nervous.", 2.6]]}]
chats = [{"at": [31, 124], "near": 6.0, "when": ["done:rock", "!done:dinner"], "lines": [["tara", "Four dishes are still standing about in the lane, and everybody is hungry.", 4.4], ["jambavan", "I'm not hungry. I'm only standing here.", 3.4]]}]

d["extras"] += [
    {"do": "height_rock", "id": "rock_seen", "at": ROCK, "yaw": -90, "what": "", "tip": "Look at the rock", "near": 2.0, "when": ["done:rock"], "third": ["done:rock"], "says": "Three rows now."},
    {"do": "home_things", "id": "things", "at": [0, 0], "things": [["long_table", *TABLE, 0, 1.0], ["parapet", *ROOF, 0, 6.0, 7.0], ["heap", 200, 0, 0, 0.01]][:2]},
    {"do": "great_lamp", "id": "great_lamp", "at": LAMP, "lit": ["done:both_hills"], "opens_view": 135, "yaw": 14},
    {"do": "lamps_answer", "id": "answer", "at": [30.6, 201.4], "yaw": 14, "lit": ["done:both_hills"], "first": [112, 520], "rim": 6.0},
    {"do": "street_life", "id": "life", "at": [0, 0], "people": people, "chats": chats, "leads": leads, "opens": ["stay"],
     "rest": {"at": [30, 206, 5.0], "yaw": 14, "when": ["done:both_hills"], "tip": "Sit down and look over the valley", "ends": True, "up": "Good night"}},
]
DISHES = [[28.6, 72], [28.4, 90], [28.8, 104], [28.2, 116]]
top = H.C + 0.75
d["tasks"] = [
    staged("ch11_smallest_mace", "rock", "The smallest mace", "Walk up to the rock with the scratches", [26.6, 161.6, 3.4], [ROCK[0] - 1.3, ROCK[1]], -90, room=7.0),
    {"type": "carry", "id": "dishes", "title": "The table on the roof", "goal": "Carry the four dishes to the table", "area": [30, 104, 34], "entry": [30, 117], "after": "rock", "main": True, "what": "basket", "makes": "",
     "items": DISHES, "to": [[TABLE[0] + (0.33 if k % 2 else -0.33), TABLE[1] - 3.75 + 0.62 * (k // 2), 0.74] for k in range(4)],  # at the near end: he need not climb over a bench
     "each": [["Tara", "That's the rice. Your uncle cooked it. Be kind."], ["Nila", "Not so near the edge."], ["Tara", "Mangoes. Put them where Laghu can't reach them."], ["Jambavan", "At last! I mean, there's no hurry."]]},
    staged("ch11_dinner", "dinner", "Dinner", "Sit down at the table", [ROOF[0] - 3.0, ROOF[1] - 4.0, 3.2], TABLE, 0, after="dishes", room=12.0, even="land", back=[18, 134]),
    {"type": "reach", "id": "hill", "title": "One year later", "goal": "Take the girl up to the great lamp", "area": [27, 190, 4], "after": "dinner", "main": True},
    staged("ch11_both_hills", "both_hills", "On both hills", "Go to the lamp", [29, 193, 4], LAMP, 14, after="hill", room=6.0, even="land", back=[30.4, 201.5]),
    {"type": "solve", "id": "stay", "title": "On both hills", "goal": "Stay here as long as you like", "area": [30, 206, 5], "entry": [30, 206], "main": True, "after": "both_hills"},
    next(copy.deepcopy(t) for t in H.d["tasks"] if t["id"] == "race"),
]
d["number"] = 103
d["ending"] = {"quiet": True, "title": "LIVE LONG", "page": "The Lamps of Ayodhya", "kicker": "The Way Home", "says": "The Ramayana goes on after this evening. This story ends here, with the lamps."}
write(d, {"about": "The Lamps of Ayodhya, last part. Its words are in the scenes, in street_life and in the steps.", "cast": {}, "talks": [], "barks": [], "earned": []})
print("rw_home_5", len(d["tasks"]), "steps,", len(d["extras"]), "extras")

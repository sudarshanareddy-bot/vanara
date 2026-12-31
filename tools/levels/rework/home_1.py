"""The Lamps of Ayodhya, part 1: a lane in Lanka, the morning after. People mend their houses; at the end of the lane stands
a jackfruit tree, and somebody waits for a letter. The lane runs along +z."""
import sys
from kit import *

S = 1.5708
b, things, deeds, people = [], [], [], []


def house(x, z, turn, seed, floors=1, wide=6.6, stone="sandstone"):
    b.append(["town_house", x, z, turn, 1.0, {"stone": stone, "seed": seed, "floors": floors, "wide": wide, "deep": 5.6, "high": 3.0}])


# two rows, never the same twice; one house is gone, and one sees the hill of the palaces through the gap
house(-6.6, 4, -S, 3, 2); house(-6.8, 11.6, -S, 7, 1, 6.0, "red"); house(-6.6, 27, -S, 5, 2, 7.0); house(-7.0, 35, -S, 10, 1)
house(6.8, 2, S, 4, 1, 6.6, "red"); house(6.6, 9.6, S, 8, 2); house(6.9, 17.4, S, 1, 1); house(6.6, 25, S, 11, 2, 7.0, "red"); house(7.0, 33.4, S, 13, 1, 6.0)
house(-5.4, -6.4, 0.0, 14, 2); house(5.6, -6.8, 0.0, 6, 1, 6.6, "red")
for z in (0, 9, 18, 28, 37):
    house(-16.5, z + 2, -S, 40 + z, 2); house(16.5, z, S, 50 + z, 2 + z % 2)
# the city on its hill, white and gold, far behind
for x, z, k in ((-24, 78, 1.5), (2, 92, 1.9), (27, 80, 1.4)):
    b.append(["lanka_tower", x, z, 0.3, k])
b += [["palace_front", -12, 88, 0.0, 1.3, {"stone": "lanka"}], ["palace_front", 24, 92, 0.0, 1.2, {"stone": "lanka"}]]

HOME = [0.6, 45.5]                      # the small house; its step's edge is 1.9 m before the middle
SEAT = [HOME[0], HOME[1] - 2.15]        # where she sits
TREE = [HOME[0] - 3.3, SEAT[1] + 0.3]
things += [["small_house", *HOME, 0, 1.0], ["fruits", *TREE, 0, 1.0], ["heap", -4.6, 17.4, 20, 1.3], ["heap", -7.4, 20.6, 70, 1.6], ["heap", 3.5, 21.0, 100, 0.8], ["heap", -10.2, 17.8, 10, 1.4],
           ["ladder", 3.15, 9.6, 90, 1.0], ["ladder", -7.8, 31.0, 0, 1.0]]
# what one may do on the way: a beam lies across somebody's door; a shutter wants two hands
deeds += [{"at": [-3.0, 11.6], "face": [-3.6, 11.6], "near": 1.7, "tip": "Lift the beam out of the doorway", "clips": ["Haul", "PickUp_Table"], "secs": 3.4, "thing": "beam", "from": [-3.45, 0.75, 11.6, 90, 0, 14], "to": [-3.3, 0.16, 14.6, 97, 0, 0], "moves": [0.7, 2.7], "thanks": ["r_courtier", "Talk"]},
          {"at": [2.7, 17.4], "face": [3.6, 17.4], "near": 1.7, "tip": "Hold the shutter", "clips": ["Give_Out", "Take_Out"], "secs": 3.2, "thing": "shutter", "from": [3.25, 0.05, 18.9, 90, 14, 0], "to": [3.86, 1.35, 19.0, 90, 0, 0], "moves": [0.5, 2.2], "thanks": ["trijata", "Talk"]}]


def one(who, x, z, face, clip="Idle", **more):
    people.append({"who": who, "at": [x, z], "face": face, "clip": clip, **more})


one("r_courtier", -2.7, 9.7, [-3.4, 11.6]); one("trijata", 2.9, 20.4, [3.6, 19.0])
one("r_courtier", -2.4, 26.5, 0, "Walk", way=[[-2.4, 29], [-2.0, 2]], pace=0.9)
one("trijata", 1.9, 34.0, 0, "Walk", way=[[1.9, 35], [2.2, 24]], pace=0.8)
one("r_courtier", -5.2, 19.2, [-4.6, 17.4]); one("r_mother", 3.0, 28.6, [0, 26], "Idle")

d = {"id": "rw_home_1", "number": 99, "name": "The Lamps of Ayodhya", "kicker": "CHAPTER ELEVEN", "intro": "Lanka, two mornings after the battle. There is one letter left to bring.", "goal": "Find the house with the jackfruit tree",
     "chapter": -1, "seed": 23, "realm": "lanka", "source": "A side story",
     "land": {"middle": [0, 24], "half": [34, 46]}, "land_look": {"dread": 0.0, "air": [1.0, 1.0, 1.0], "thin": 0.5, "life": True}, "country": {"hills": 0.3, "places": []},
     "start": [0, -2], "town": True, "at_rest": True,
     "trail": [[0, -4, 0, 38, 3.1], [0, 38, 0.6, 41, 5.0]],
     "trees": [["k_mango", *TREE, 12.0], ["k_palm", 8.4, 41.5, 8.0], ["k_palm", -9.4, 41, 7.0], ["k_mango", 9.5, 47, 7.0]],
     "sky": {"time": "morning", "weather": "clear", "changes": []},
     "buildings": b,
     "views": [{"look": "behind", "at": [0, 19], "half": [4.2, 25], "yaw": 0, "shows": 10, "tilt": 6, "high": 1.9, "climb": True}],
     "extras": [{"do": "home_things", "id": "things", "at": [0, 0], "things": things}, {"do": "quiet_hands", "id": "hands", "at": [0, 0], "deeds": deeds}, {"do": "street_life", "id": "life", "at": [0, 0], "people": people}],
     "tasks": [staged("ch11_jackfruit", "jackfruit", "The jackfruit", "Find the house with the jackfruit tree", [SEAT[0], SEAT[1] - 2.4, 2.6], SEAT, 0, room=9.0)]}
write(d)

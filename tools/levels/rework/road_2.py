"""The Road of the Wounded, second part: the road, four raids and Narantaka.  python3 tools/levels/rework/road_2.py
The road and its people: slice/extras/wounded_road.gd, wounded_row.gd. Narantaka: slice/boss/horseman.gd, numbers in bosses.py "horseman".
Scenes: tools/stage/ch10_road.py. The first part (Hanuman's flight): road_1.py."""
from kit import *

ID = "rw_road_2"
# the way: legs of so many metres, each with its heading in degrees (0 = +z, positive = towards -x, the valley)
LEGS = [(39, 0), (45, 24), (34, -8), (38, 20), (74, -14), (76, 6)]
way = [[0.0, 0.0]]
S0 = [0]
for long, turn in LEGS:
    a = math.radians(turn)
    way.append([round(way[-1][0] - math.sin(a) * long, 3), round(way[-1][1] + math.cos(a) * long, 3)])
    S0.append(S0[-1] + long)


def leg(s):
    return max(k for k in range(len(LEGS)) if s >= S0[k]) if s > 0 else 0


def at(s, l=0.0, y=None):
    """A place s metres along the road, l metres to the hill."""
    i = leg(s)
    (x0, z0), (x1, z1) = way[i], way[i + 1]
    n = math.dist((x0, z0), (x1, z1)); tx, tz = (x1 - x0) / n, (z1 - z0) / n
    p = [round(x0 + tx * (s - S0[i]) + tz * l, 2), round(z0 + tz * (s - S0[i]) - tx * l, 2)]
    return p if y is None else [p[0], y, p[1]]


def head(s):
    """Which way the road goes there, in degrees as a scene's "turn"."""
    return -LEGS[leg(s)][1]


B = 10.0
TOP = 4.0
parts = [[-12, 14, 0], [14, 24, 1.0],  # two ledges, one stone
         [24, 46, 2.0],
         [57.4, 90, 2.0],      # a gap of six, five of them his
         [97.6, 126, 2.0],     # the loose block over the torrent
         [133.6, 136.4, 3.0],  # the viaduct: four, an old pier, six
         [147.8, 306, TOP]]    # the boulders, the arrows, the horseman
people = [{"who": "chapala", "name": "Chapala", "look": "chapala"}, {"who": "elder", "name": "Old vanara"}, {"who": "hillman1", "moves": "laghu_lame"},
          {"who": "soldier"}, {"who": "maid2", "look": "chapala"}, {"who": "hillman2", "moves": "laghu_lame"}, {"who": "messenger"}, {"who": "laghu", "name": "Laghu", "moves": "laghu_lame"}]
WALL = 25  # the city wall stands so far up the hill
FIRE = [194, 216.8]
bow = lambda s, up: at(s, WALL - 3.5, B + TOP + up)
RING = [232, 284]
# torches the rakshasas' watch has left burning along the hill side, and fire baskets where it is wide: the night must be easy to read
TORCHES = [("torch", s, 3.1) for s in (3, 13, 23.4, 45, 58.5, 89, 98.6, 111, 125, 148.8, 171, 181, 206, 219)] + [("basket", s, l) for s, l in
          ((32, 9.6), (40, 9.6), (67, 10), (81, 10), (105, 6.6), (153.5, 10), (164, 10), (187, 8), (236, 7.2), (250, 7.2), (264, 7.2), (280, 7.2))]
road = {"do": "wounded_road", "id": "road", "way": way, "parts": parts, "base": B, "start": 8.6, "goal": 288, "people": people,
        "slabs": [{"s": 90, "long": 7.6, "turn": 4.6}],
        "chutes": [{"s": 176, "wall": 185, "every": 6.0}],
        "fire": [{"from": FIRE[0], "to": FIRE[1], "at": [bow(202, 24.0), bow(209, 24.0)]}],
        "gift_when": ["done:one_step"], "grows": [["done:five", 2], ["done:wall", 3]],
        "yards": [[27, 43.5, 2.5, 9], [62, 87, 2.5, 10], [100, 123, 2, 6], [148.4, 169, 3, 10], [184, 193, 1.5, 8], [221, 306, 5.0, 8.5]],
        "raids": {"raid_1": 1, "raid_2": 2, "raid_torrent": 2, "raid_3": 3, "raid_4": 0},
        "parapets": [[RING[0] - 2, RING[1] + 2, -7.4], [152, 167, -5.4], [64, 85, -5.0]],
        "ramparts": [172, 230, WALL],
        "halts": [{"s": 8.8, "until": ["done:one_step"]}, {"s": 43.6, "until": ["done:raid_1"]}, {"s": 84, "until": ["done:raid_2"]}, {"s": 118, "until": ["done:raid_torrent"]}, {"s": 156, "until": ["done:breaker"]}, {"s": 191.5, "until": ["done:raid_4"]}, {"s": RING[0] - 6, "until": ["camp:boss"]}],
        "rest": [[14.5, 1, "Thank you, my prince. One step at a time."], [58, 7, "I'm across. I didn't look down once."],
                 [98, 7, "All of us are over!"], [148, 5, "I'll tell my children about this bridge."], [217.5, 4, "Not one arrow came through."]]}
mark = lambda id, s, who="back", opens=None: {"do": "road_mark", "id": id, "s": s, "who": who, "opens": [opens or id]}
foes = lambda *g: [[k] + at(s, l) for k, s, l in g]
guards = lambda *g: [{"kind": k, "at": at(s, l), "lookout": False, "strolls": False} for k, s, l in g]
solve = lambda id, title, goal, s, r, after, entry=None, **k: {"type": "solve", "id": id, "title": title, "goal": goal, "area": at(s) + [r], "entry": at(entry or s), "after": after, "main": True, **k}
raid = lambda id, title, goal, s, after, g, more, r=11: {"type": "fight", "id": id, "title": title, "goal": goal, "area": at(s, 3) + [r], "entry": at(s, 3), "after": after, "main": True, "late": True, "awake": True, "guards": guards(*g), "more": more}
scene = lambda name, id, title, goal, s, r, after="", l=0.0, turn=0, **k: staged(name, id, title, goal, at(s, l) + [r], at(s, l), head(s) + turn, **({"after": after} if after else {}), entry=at(s - 1.5, l), **k)

d = {"format": 1, "id": ID, "name": "The Road of the Wounded", "kicker": "CHAPTER TEN", "chapter": 10, "number": 85, "seed": 1085, "mix": False, "realm": "hills",
     "intro": "Whoever can still stand must get up to the hill before sunrise, where the wind will bring the scent of the herbs.", "goal": "Bring the wounded up the hill road",
     "source": "Valmiki's Ramayana, Yuddha Kanda 69 and 74", "land": {"middle": [-35, 146], "half": [75, 182]}, "start": at(3), "trail": trail([at(s) + [0, 2] for s in S0], half=2.6),
     "grown": {"vishvakarma": 1}, "stone_heights": [0.5, 1.0, 1.5], "land_look": {"dread": 0.35, "grass": 0.7, "thin": 0.35, "dead": 0.2},
     "sky": {"time": "last_dark", "weather": "rain", "changes": [{"after": "viaduct", "time": "last_dark", "weather": "clouds"}, {"after": "arrows", "time": "before_dawn", "weather": "clouds"}]},
     "pieces": [{"kind": "fire", "id": "t%d" % s, "look": look, "lit": True, "at": at(s, l)} for look, s, l in TORCHES],
     "extras": [road, mark("m_ledges", 24.3), mark("m_gap", 57.6), mark("m_block", 97.8), mark("m_bridge", 148), mark("m_chute", 178.5), mark("m_arrows", 217.2), mark("m_top", 287.5, "front"), {"do": "road_mark", "id": "m_barrier", "s": 0, "who": "barrier", "opens": ["m_barrier"]}],
     "views": [{"look": "behind", "at": at(136.9), "half": [13.5, 3], "yaw": 45, "lies": 90 - LEGS[3][1], "tilt": 46, "high": 1, "shows": 18, "line": False, "cut": False, "follow": True}],
     "lamps": [{"id": "foot", "name": "The Foot of the Road", "at": at(6, 3.5), "wake": at(6, 1)}, {"id": "broken", "name": "Before the Broken Road", "at": at(41, 7), "wake": at(41, 4.4)}, {"id": "torrent", "name": "By the Torrent", "at": at(84, 8), "wake": at(84, 5.2)},
               {"id": "bridge", "name": "Before the Old Bridge", "at": at(120, 6.4), "wake": at(120, 4)}, {"id": "hoofs", "name": "Behind the Bridge", "at": at(166, 8), "wake": at(166, 5.4)}, {"id": "straight", "name": "The Last Straight", "at": at(224, 7.5), "wake": at(224, 5)}],
     "tasks": [
         scene("road_one_step", "one_step", "One Step", "Go to the old vanara at the ledge", 11.6, 3.4, main=True) | {"at": at(12.5), "entry": at(9), "even": B},
         solve("ledges", "One Stone", "Bring all of them up both ledges", 13, 12, "one_step", 10, opens="m_ledges"),
         raid("raid_1", "They Come for the Wounded", "Protect the wounded", 35, "ledges", [("scout", 31, 12.5), ("scout", 40, 12.5), ("warrior", 36, 13)],
              [[1, foes(("warrior", 29, 12.5), ("scout", 42, 12.5), ("shield", 35, 13.5)), "More of them come down the hill!"]]),
         scene("road_five_stones", "five", "Five Stones", "Go to the broken edge", 44, 3.0, "raid_1", main=True),
         solve("gap", "Take the Last, Put It in Front", "Bring them over the gap", 47, 14, "five", 44),
         raid("raid_2", "The Captain on the Hill", "Protect the wounded", 74, "gap", [("captain", 74, 13.5), ("warrior", 68, 12.5), ("scout", 81, 12.5), ("scout", 84, 12.5)],
              [[2, foes(("stalker", 66, 12), ("warrior", 78, 13), ("archer", 74, 16)), "There are more behind the rocks!"], [1, foes(("shield", 70, 13), ("shield", 79, 13), ("scout", 64, 11.5)), "The last of them, and they've brought shields!"]], 13),
         solve("block", "The Loose Block", "Make the loose block lie level", 89, 14, "raid_2", 87),
         raid("raid_torrent", "Between Two Gaps", "Protect the wounded", 110, "block", [("warrior", 108, 9), ("scout", 104, 9), ("scout", 115, 9), ("shield", 112, 9)],
              [[1, foes(("captain", 110, 9), ("archer", 105, 10), ("stalker", 116, 9)), "They have waited until nobody can go back!"], [1, foes(("brute", 110, 9), ("warrior", 104, 9), ("warrior", 116, 9)), "The biggest of them. Raise a stone in his way"]], 11),
         solve("viaduct", "The Broken Bridge", "Bring them over the broken bridge", 126, 24, "raid_torrent", 124),
         raid("raid_3", "For Laghu", "Protect the wounded", 159, "viaduct", [("scout", 154, 11), ("scout", 157, 12), ("warrior", 163, 13.5), ("stalker", 167, 12)],
              [[2, foes(("captain", 160, 12), ("shield", 155, 11), ("shield", 165, 11.5), ("sorcerer", 160, 13)), "They want the ones at the end. They want Laghu!"], [1, foes(("brute", 160, 12), ("scout", 155, 11.5), ("scout", 166, 11.5)), "The ground is shaking. Something big is coming down"]], 12),
         {"type": "champion", "id": "breaker", "title": "The Road Breaker", "goal": "Defeat Parigha, who wants to break the road", "area": at(163, 2) + [8], "entry": at(160, 1), "after": "raid_3", "main": True, "clear": [],
          "boss": {"file": "s_parigha", "at": at(163, 2), "ring": 7.5, "wake": 9.0, "burnt": 0, "lamp": "hoofs"}, "done": {"title": "", "lore": "The road is still there. One after another they walk past him."},
          "how": [{"say": "[s_gift]  Raise a stone right at his feet"}, {"say": "Strike while he lies open"}]},
         scene("road_wall", "wall", "Hoofbeats", "Go on up the road", 169, 3.0, "breaker", main=True),
         solve("barrier", "Their Own Barricade", "Break the barricade with one of their boulders", 176, 16, "wall", 171),
         raid("raid_4", "Behind the Barricade", "Drive out those who built it", 188.5, "barrier", [("captain", 190, 1.0), ("warrior", 188.5, 5), ("warrior", 192, 6), ("archer", 193, 8)],
              [[1, foes(("shield", 191.5, 0), ("shield", 192.5, 4), ("stalker", 192, 7)), "Shields! They want to close the road again"]], 9),
         solve("chute", "Behind a Wall", "Bring them past the boulders", 176, 18, "raid_4", 171),
         solve("arrows", "Under the City Wall", "Bring them past the archers", 200, 18, "chute", 192),
         scene("road_narantaka", "horseman", "Narantaka", "Stand between him and the wounded", 236, 6, "arrows", main=True),
         {"type": "scene"} | scene("road_letter", "letter", "A Letter", "Look at the one who lies by the road", 266, 2.2, "boss", l=6.6, main=False),
         solve("top", "The Top of the Hill", "Go up to the top of the hill with them", 288, 12, "boss", 286)],
     "epilogue": staged("road_mountain", "x", "", "", [], at(291), head(290)),
     "boss": {"file": "horseman", "at": at((RING[0] + RING[1]) / 2, 0.5), "ring": 27.0, "wake": 24, "burnt": 0, "lamp": "straight", "goal": "Keep Narantaka away from the wounded", "when": ["done:horseman"],
              "lane": {"yaw": head(250), "long": (RING[1] - RING[0]) / 2, "wide": 7.0}},
     "allies": [], "folk": [], "weather": {}}
d["epilogue"] = {k: v for k, v in d["epilogue"].items() if k in ("at", "turn", "cast", "shots", "even")}
del d["weather"]
OPEN = {"ledges": "m_ledges", "gap": "m_gap", "block": "m_block", "viaduct": "m_bridge", "barrier": "m_barrier", "chute": "m_chute", "arrows": "m_arrows", "top": "m_top"}
for q in d["tasks"]:
    q.pop("opens", None)
for q in d["extras"][1:]:
    q["opens"] = [next(k for k, v in OPEN.items() if v == q["id"])]
d["ending"] = {"title": "THE WHOLE MOUNTAIN", "text": "They all came up the road. Nobody was left behind.", "page": "The Road of the Wounded", "kicker": "The Road of the Wounded", "says": "They all came up the road. Nobody was left behind."}
story = {"about": d["name"], "cast": {"sushena": [{"when": ["!done:raid_1"], "at": at(10.2, 1.9), "yaw": 200}, {"when": ["camp:boss"], "at": at(290, 2.5), "yaw": 180}]}, "talks": [],
         "barks": [{"id": "b_hoofs", "when": ["done:chute"], "who": "laghu", "says": "There it is again. It's a horse, and it's coming down to us."},
                   {"id": "b_boss", "when": ["stage:boss"], "who": "chapala", "says": "Angada, your mace!", "now": True},
                   {"id": "b_won", "when": ["camp:boss"], "who": "laghu", "says": "He's down. Angada, look, it's getting light!", "now": True}]}

if __name__ == "__main__":
    write(d, story)
    print(ID, len(d["tasks"]), "steps; boss at", d["boss"]["at"], "end", at(300))

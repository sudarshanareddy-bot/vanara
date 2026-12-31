"""The Road of the Wounded, the road itself.  python3 tools/levels/rework/road_wounded.py"""
from kit import *

# the way: legs of so many metres, each with its heading in degrees (0 = +z, positive = towards -x, the valley)
LEGS = [(39, 0), (45, 24), (34, -8), (38, 20), (74, -14), (66, 6)]
way = [[0.0, 0.0]]
for long, turn in LEGS:
    a = math.radians(turn)
    way.append([round(way[-1][0] - math.sin(a) * long, 3), round(way[-1][1] + math.cos(a) * long, 3)])
S0 = [0, 39, 84, 118, 156, 230, 296]


def at(s, l=0.0, y=None):
    """A place s metres along the road, l metres to the hill."""
    i = max(k for k in range(len(LEGS)) if s >= S0[k]) if s > 0 else 0
    (x0, z0), (x1, z1) = way[i], way[i + 1]
    n = math.dist((x0, z0), (x1, z1)); tx, tz = (x1 - x0) / n, (z1 - z0) / n
    p = [round(x0 + tx * (s - S0[i]) + tz * l, 2), round(z0 + tz * (s - S0[i]) - tx * l, 2)]
    return p if y is None else [p[0], y, p[1]]


B = 10.0
parts = [[-12, 14, 0], [14, 24, 1.0], [24, 32.5, 2.0], [32.5, 46, 3.0],  # three ledges, one stone
         [57.4, 68, 3.0],      # a gap of six
         [77.5, 90, 4.5],      # five, and the far side 1.5 higher
         [97.6, 99.5, 4.5],    # the loose block over the torrent, a pier
         [110.9, 126, 4.5],    # six more
         [133.6, 136.4, 5.5],  # the viaduct: four, an old pier, six
         [147.8, 212, 6.5],    # boulders, arrows
         [217.7, 296, 6.5]]    # the last gap, under arrows
people = [{"who": "chapala", "name": "Chapala", "look": "chapala"}, {"who": "elder", "name": "Old vanara"}, {"who": "hillman1", "moves": "laghu_lame"},
          {"who": "soldier"}, {"who": "maid2", "look": "chapala"}, {"who": "hillman2", "moves": "laghu_lame"}, {"who": "messenger"}, {"who": "laghu", "name": "Laghu", "moves": "laghu_lame"}]
road = {"do": "wounded_road", "id": "road", "opens": ["road_done"], "way": way, "parts": parts, "base": B, "start": 12.5, "goal": 262, "people": people,
        "slabs": [{"s": 90, "long": 7.6, "turn": 4.6}],
        "chutes": [{"s": 164, "wall": 173, "every": 6.0}],
        "fire": [{"from": 182, "to": 204.8, "at": [at(186, -44, B + 17), at(200, -44, B + 17)]}, {"from": 212, "to": 217.7, "at": [at(213.5, -44, B + 17), at(216.2, -44, B + 17)]}],
        "grows": [[45, 2], [150, 3]],
        "rest": [[14.5, 1, "Thank you, my prince. One step at a time."], [33.5, 7, "Everybody is up!"], [58, 7, "I'm across. I didn't look down once."], [78, 3, "Good stones. They don't even shake."],
                 [111, 7, "All of us are over!"], [148, 5, "I'll tell my children about this bridge."], [205.5, 4, "Not one arrow came through."], [218.5, 7, "That was the last gap, wasn't it?"]]}

if __name__ == "__main__":
    write({"id": "rw_road_wounded", "name": "The Road of the Wounded", "intro": "", "chapter": -1, "seed": 38, "realm": "hills",
        "land": {"middle": [-35, 140], "half": [75, 172]}, "start": at(4), "trail": trail([at(s) + [0, 2] for s in S0], half=2.6),
        "grown": {"vishvakarma": 1}, "gift": "vishvakarma", "stone_heights": [0.5, 1.0, 1.5],
        "sky": {"time": "night", "weather": "rain"},
        "extras": [road],
        "tasks": [{"type": "solve", "id": "road_done", "title": "The road", "goal": "Bring the wounded up the road", "entry": at(256), "area": at(256) + [6], "main": True}]})

"""Writes slice/levels/rw_falling_water.json (chapter 5, The Falling Water).  python3 tools/levels/rework/falling_water.py"""
import json, os
OUT = os.path.join(os.path.dirname(__file__), "../../../slice/levels/rw_falling_water.json")

def wall(z, deep=8.5, x=0, **k):  # the picture that looks straight at the fall and goes up with him
    return {"look": "side", "at": [x, z], "half": [22, deep], "yaw": 0, "shows": 37, "tilt": 33, "high": 6.4,
            "line": False, "follow": True, "cut": False, "climb": True, "secs": 1.4, **k}

level = {
    "format": 1, "id": "rw_falling_water", "name": "The Falling Water", "chapter": -1, "gift": "varuna", "realm": "cursed", "seed": 63,
    "intro": "", "goal": "Bring the water back", "source": "Side story",
    "land": {"middle": [0, 130], "half": [44, 158]}, "start": [0, 6],
    "trail": [[0, 0, 0, 34, 5], [0, 46, 0, 54, 6], [0, 64, 0, 73, 6], [0, 82, 0, 90, 6], [0, 100, 0, 124, 6]],
    "sky": {"time": "day", "weather": "clouds", "changes": []},
    "extras": [
        {"do": "terraces", "id": "rock", "at": [0, 0], "steps": [[40, 9], [58, 19], [76, 30], [94, 40]],
         "half": [15, 14, 15, 17, 26], "sides": 15, "back": 20, "long": 275, "knolls": [[-9, 86, 3.6, 3.6]]},
        {"do": "living_wall", "id": "fall",
         "bowls": [
             {"id": "a", "at": [0, 46], "r": 3.0},
             {"id": "b", "at": [-1, 65], "r": 3.3},
             {"id": "c", "at": [4, 83.5], "r": 3.0, "holds": 10},
             {"id": "c2", "at": [-9, 86], "r": 2.3},
             {"id": "l", "at": [-11, 101], "r": 2.8, "holds": 14},
             {"id": "r", "at": [11, 101], "r": 2.8}],
         "lips": [
             {"id": "la", "from": ["a"], "over": [0, 41], "foot": [0, 36]},
             {"id": "lb2", "from": ["b"], "over": [9, 59.5], "foot": [9, 54], "plug": True, "fills": "a"},
             {"id": "lb1", "from": ["b"], "over": [-9, 59.5], "foot": [-9, 54], "vines": False},
             {"id": "lc", "from": ["c"], "over": [4, 77.5], "foot": [4, 72], "fills": "b"},
             {"id": "lc2", "from": ["c2"], "over": [-5.5, 85], "foot": [-2, 84.4], "fills": "c", "vines": False, "wide": 1.1},
             {"id": "m", "from": ["l", "r"], "needs": 2, "over": [0, 95.5], "foot": [0, 90], "plug": True, "plug_on": "r", "wide": 1.8}]}],
    "views": [wall(32), wall(50), wall(68), wall(86.5)],
    "tasks": [
        {"type": "reach", "id": "up1", "title": "The first bowl", "goal": "Find a way up", "area": [0, 47, 4], "entry": [0, 30], "main": True, "up": 9},
    ],
}
json.dump(level, open(OUT, "w"), indent=1)

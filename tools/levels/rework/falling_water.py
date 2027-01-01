"""Writes slice/levels/rw_falling_water.json (chapter 5, The Falling Water).  python3 tools/levels/rework/falling_water.py"""
import json, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from falling_water_scenes import drinks_last, stand_still, they_drink
OUT = os.path.join(os.path.dirname(__file__), "../../../slice/levels/rw_falling_water.json")

def wall(z, deep=8.5, x=0, **k):  # the picture that looks straight at the fall and goes up with him
    return {"look": "wall", "at": [x, z], "half": [22, deep], "yaw": 0, "shows": 32, "tilt": 31, "high": 6.2,
            "line": False, "follow": True, "cut": False, "climb": True, "secs": 1.4, **k}

level = {
    "format": 1, "id": "rw_falling_water", "name": "The Falling Water", "chapter": -1, "gift": "varuna", "realm": "cursed", "seed": 63,
    "ending": {"title": "THE FALLING WATER", "page": "The Falling Water", "text": "The dead forest has its river back.", "says": "The dead forest has its river back."},
    "intro": "Angada can call the rain now. But the old river is dry, and his friends cannot go on without water.", "goal": "Bring the water back", "source": "Side story", "story": "rw_falling_water", "mix": False,
    "land": {"middle": [0, 118], "half": [44, 146]}, "start": [0, 6],
    "trail": [[0, 0, 0, 34, 5], [0, 46, 0, 54, 6], [0, 64, 0, 73, 6], [0, 82, 0, 90, 6], [0, 100, 0, 124, 6]],
    "sky": {"time": "morning", "weather": "clear", "changes": [{"after": "baked_one", "weather": "monsoon"}, {"after": "home", "time": "evening", "weather": "clear"}]},
    "extras": [
        {"do": "terraces", "id": "rock", "at": [0, 0], "steps": [[40, 9], [58, 19], [76, 30], [94, 40]],
         "half": [15, 14, 15, 17, 30], "sides": 15, "back": 13, "shut": True, "long": 300, "knolls": [[-9, 86, 3.6, 3.6], [-14.2, 47.5, 2.6, 5.6]]},
        {"do": "living_wall", "id": "fall", "bare": [[0, 49.5, 5.5], [0.5, 31, 4.5]],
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
             {"id": "m", "from": ["l", "r"], "needs": 2, "over": [0, 95.5], "foot": [0, 90], "plug": True, "plug_on": "r", "wide": 1.8}]},
        {"do": "water_wheel", "id": "wheel", "at": [-9, 57.0], "yaw": 180, "r": 1.7, "up": 0.3, "fall": ["fall", "lb1"],
         "lift": {"at": [-9.2, 48.0], "yaw": 90, "wide": 2.6, "deep": 2.8, "high": 5.5, "secs": 6, "landing": -1.9}},
        {"do": "fish_stone", "id": "fish", "at": [-13.5, 47.6], "yaw": 84, "card": "fishstone", "when": ["extra:river"], "pool": ["fall", "la"]},
        {"do": "water_wheel", "id": "weir", "at": [-13.9, 148.1], "yaw": 210, "r": 1.6, "river": ["river", "s2", 14],
         "gate": {"at": [-18.1, 147.2], "yaw": 30, "wide": 6.4, "high": 2.6, "secs": 4}, "block": {"at": [-12.7, 150.1], "yaw": 45, "to": [-9.6, 147.6]}},
        {"do": "goes_up", "id": "laghu_up", "who": "laghu", "lip": "la", "when": ["extra:la", "done:skin"], "to": [5.4, 50.2]},
        {"do": "world_answers", "id": "rain_back", "kind": "rain_returns", "when": ["done:baked_one"], "at": [0, 114], "r": 24},
        {"do": "grows", "id": "gift", "steps": [
            {"when": ["extra:a"], "to": 2, "title": "The roots wake", "says": "Where your rain runs over stone, old roots turn green and grow."},
            {"when": ["done:top"], "to": 3, "title": "The rain follows you", "says": "Hold the button. The cloud goes where you point."}]},
        {"do": "river_home", "id": "river", "then": "fall", "opens": ["home"], "pools": [0, 34, 92, 129],
         "ways": [
             {"id": "spring", "way": [[4, 238], [-6, 226], [-9, 214], [0, 204], [6, 198]]},
             {"id": "s1", "after": "spring", "way": [[6, 198], [18, 190], [21, 178], [13, 168], [2, 162], [-4, 156]]},
             {"id": "e1", "after": "spring", "way": [[6, 198], [2, 188], [-4, 178], [-7, 172]], "kind": "earth", "ends": True},
             {"id": "s2", "after": "s1", "way": [[-4, 156], [-16, 150], [-20, 139], [-11, 128], [-2, 120], [0, 110], [0, 98]]},
             {"id": "e2", "after": "s1", "way": [[-4, 156], [3, 148], [6, 138], [7, 130]], "kind": "earth", "ends": True}],
         "dams": [{"way": "s1", "at": 26}, {"way": "s2", "at": 34}],
         "weirs": [{"way": "s2", "at": 17, "by": "weir"}],
         "raids": [{"way": "spring", "at": 28, "foes": [["warrior", 14, 206], ["scout", -14, 200]]},
                   {"way": "s1", "at": 30, "foes": [["warrior", -6, 170], ["warrior", 14, 154], ["archer", -14, 166]]},
                   {"way": "s2", "at": 24, "foes": [["brute", -2, 134], ["scout", -20, 122], ["scout", 10, 122]]}]}],
    "grown": {"varuna": 1},
    "views": [wall(59.2, 36, when=["!extra:river"]),  # one picture for the whole fall, from its foot to its edge
              {"look": "wall", "at": [0, 172], "half": [42, 74], "yaw": 180, "shows": 19, "tilt": 33, "high": 1.0, "line": False,
               "follow": True, "cut": False, "climb": True, "secs": 2.2, "when": ["extra:river_led", "!extra:river"]}],
    "lamps": [{"id": "foot", "name": "The Dry Fall", "at": [-7, 22], "wake": [-5.5, 21]}, {"id": "ledge", "name": "The Second Ledge", "at": [-10.5, 71], "wake": [-9, 70]},
              {"id": "spring", "name": "The Old Spring", "at": [11, 108], "wake": [9.6, 108]}],
    "limits": [{"off": ["trees"], "why": "The dead branches snap off in his hands", "until": ["extra:river"]}],
    "keeps": [{"id": "ledge1", "at": [6, 50]}, {"id": "ledge2", "at": [6, 70]}, {"id": "ledge3", "at": [-6, 81]}, {"id": "plateau", "at": [0, 112]}],
    "tasks": [
        {"type": "scene", "id": "skin", "title": "A Leader Drinks Last", "goal": "Go to the others", "area": [0, 28, 6.5], "main": True, **drinks_last},
        {"type": "reach", "id": "up1", "title": "The First Basin", "goal": "Let it rain into the lowest basin, and climb", "area": [0, 50, 6], "entry": [0, 30], "after": "skin", "main": True},
        {"type": "scene", "id": "still", "title": "Stand Still", "goal": "Go to Laghu", "area": [2, 50.3, 5], "after": "up1", "main": True, **stand_still},
        {"type": "fight", "id": "fouled", "title": "The Fouled Basin", "goal": "Drive them from the water", "area": [0, 67, 9], "after": "still", "main": True, "guards": [
            {"kind": "brute", "at": [5, 69]}, {"kind": "brute", "at": [-7, 68]}, {"kind": "warrior", "at": [2, 71]}, {"kind": "warrior", "at": [-3, 71]}, {"kind": "archer", "at": [10, 72]}]},
        {"type": "reach", "id": "up3", "title": "The Cracked Basin", "goal": "Find where the water must run", "area": [-2, 80.5, 4], "after": "fouled", "main": True},
        {"type": "reach", "id": "top", "title": "The Plateau", "goal": "Bring both waters together", "area": [0, 106, 6], "after": "up3", "main": True},
        {"type": "solve", "id": "home", "title": "The River", "goal": "Lead the river home from its old spring", "area": [4, 236, 7], "after": "top", "main": True},
        {"type": "scene", "id": "drink", "title": "They Drink", "goal": "Go down to the others", "area": [0, 30.5, 6], "after": "home", "main": True, **they_drink},
    ],
}
json.dump(level, open(OUT, "w"), indent=1)

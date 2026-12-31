"""Writes slice/levels/rw_sleeping_asura.json (chapter 5, The Sleeping Asura): a ravine up to hills that breathe, the giant,
the blow, and the long way back.  Scenes: tools/stage/ch5.py (run it first).  python3 tools/levels/rework/sleeping_asura.py"""
from kit import *

HILL = [0, 70]  # the front of the sleeper; he lies towards +z
at = lambda x, u: [HILL[0] + x, HILL[1] + u]
prints = [[0.2, 15.5, 4, 2.7], [-2.6, 22.5, -6, 2.7], [1.9, 29.5, 5, 2.7], [-2.2, 36.5, -3, 2.7], [0, 59.5, 0, 2.7, "man"]]
pits = [[-4.5, 46.5, 2.6], [3.8, 49.5, 2.7], [-1.0, 53.5, 2.5]]
wall = lambda z, deep, **k: {"look": "wall", "at": [0, z], "half": [26, deep], "yaw": 0, "shows": 27, "tilt": 27, "high": 4.0, "line": False, "follow": True, "cut": False, "climb": True, "secs": 1.6, "when": ["!extra:fallen"], **k}
low = lambda z, deep, **k: {"look": "behind", "at": [0, z], "half": [26, deep], "yaw": 0, "tilt": 13, "high": 1.9, "shows": 17, "line": False, "cut": False, "follow": True, "climb": True, "secs": 1.6, **k}
back = lambda z, deep, **k: low(z, deep, yaw=180, tilt=17, shows=15, when=["done:one_blow"], **k)
there = lambda x, z, yaw, when, **k: {"when": when, "at": [x, z], "yaw": yaw, "there": True, **k}
rock = [4.4, 61.5, 180]

level = {
    "id": "rw_sleeping_asura", "name": "The Sleeping Asura", "number": 115, "chapter": -1, "gift": "varuna", "grown": {"varuna": 3}, "realm": "cursed", "seed": 71, "scatter_hills": False,
    "intro": "There are footprints in the wet ground by the river. No man could have made them.", "goal": "Follow the tracks", "source": "Valmiki's Ramayana, Kishkindha Kanda 48. The blow that hits Laghu is ours", "mix": False,
    "land": {"middle": [0, 56], "half": [40, 78]}, "start": [0, 2],
    "trail": [],
    "sky": {"time": "evening", "weather": "clear"},
    "plants": [{"mix": "clear", "all": True}],
    "extras": [
        {"do": "ravine", "id": "ravine", "sheer": 66, "line": [[0, -4, 8], [-1, 14, 9], [1, 34, 8.5], [0, 48, 13.5], [0, 62, 9], [0, 68, 13], [-4, 79, 17.5], [2, 90, 21], [-3, 101, 18.5], [3, 111, 12]], "prints": prints, "pits": pits,
         "torn": [[-7.2, 27, 12, 1.15, 1], [6.6, 28, -12, 1.0, 3], [7.8, 43, 160, 1.2, 5], [8.8, 54, -30, 1.1, 2], [-9.6, 57, 140, 1.25, 4], [9.6, 65.5, -10, 1.0, 6]]},
        {"do": "giants_bed", "id": "bed", "at": [0, 90]},
        {"do": "sleeper", "id": "sleeper", "at": HILL, "mouth": "wakes"},
        {"do": "last_walk", "id": "last_walk", "rock": rock, "giant": [0, 99.6, 0], "mace": [2.7, 86, 20], "tree": [-5.4, 20],
         "lines": [[4, "Laghu", "It wasn't Ravana.", 4.0], [10, "Angada", "No.", 3.0], [24, "Laghu", "Are you angry with me because I came out from behind the rock?", 6.0], [39, "Angada", "No. No, Laghu. I'm not angry with you.", 5.0]]},
    ],
    "views": [wall(80, 14), wall(100, 8), back(38, 50)],
    "lamps": [{"id": "mouth", "name": "The Mouth of the Ravine", "at": [6.2, 1.4], "wake": [4.7, 2]}, {"id": "before", "name": "The Breathing Hills", "at": [-6.6, 63.5], "wake": [-5, 62.6]}],
    "limits": [{"off": ["trees"], "why": "The dead branches snap off in his hands"}],
    "keeps": [{"id": "shoulder", "at": at(3, 9)}, {"id": "flank", "at": at(3, 19)}, {"id": "head", "at": at(0, 34)}],
    "tasks": [
        {"type": "fight", "id": "feeders", "title": "The Tracks", "goal": "Drive them out of the footprints", "area": [0, 49, 12], "entry": [0, 36], "main": True, "guards":
            [{"kind": "ghoul", "at": p} for p in ([-5, 46.3], [-3.9, 47], [3.4, 49.2], [4.4, 50], [-1.2, 53.2], [-0.4, 54])] + [{"kind": "stalker", "at": [6, 55]}]},
        staged("ch5_tracks", "tracks", "The Tracks", "Look at the last footprint", [0, 57.5, 5], [0, 59.5], 0, after="feeders", clear=[[0, 59.5, 5]]),
        {"type": "reach", "id": "shoulder_step", "title": "The Breathing Hills", "goal": "Let it rain into the hollow while the hill breathes out, and climb onto the leaf", "area": at(-3, 8.5) + [5.5], "high": 4.5, "entry": at(-4, -4), "after": "tracks", "main": True},
        {"type": "reach", "id": "flank_step", "title": "Hang Still", "goal": "Wake the dead roots and climb. When the hill holds its breath, hang still", "area": at(3, 19) + [5], "high": 5.0, "entry": at(-2, 9), "after": "shoulder_step", "main": True},
        {"type": "reach", "id": "hand_step", "title": "The Open Hand", "goal": "Keep the rain over the hand in the gap until it is full", "area": at(0, 34.2) + [3], "entry": at(2, 20), "after": "flank_step", "main": True},
        staged("ch5_wakes", "wakes", "The Giant", "Go up to the face of the hill", at(0, 34.2) + [3.4], at(0, 32.9), 0, after="hand_step"),
        staged("ch5_one_blow", "one_blow", "One Blow Too Many", "", [0, 90, 40], [0, 90], 0, after="boss", rest=3.0),
        staged("ch5_give_him", "give_him", "The Way Back", "Carry Laghu back through the ravine", [0, 24, 5], [0, 20], 180, after="one_blow", clear=[[0, 17, 7]]),
        {"type": "scene", "id": "night", "title": "The Night After", "goal": "", "area": [0, 20, 30], "main": True, "after": "give_him", "plays": ["ch5_night", "ch5_varuna"], "at": [1, 8], "turn": 0, "clear": [[0, 7, 7.5]]},
    ],
    "boss": {"file": "asura_giant", "at": [0, 90], "ring": 24.5, "wake": 26.0, "lamp": "before", "goal": "Defeat the giant", "when": ["extra:fallen"]},
    "ending": {"title": "THE SLEEPING ASURA", "says": "In the morning the cracked ground round the camp is green, and Laghu's fever is gone.", "quiet": True},
}
story = {"about": "The Sleeping Asura", "films": {}, "cast": {
    "laghu": [there(2.6, 7, 180, ["!done:feeders"]), there(1.6, 53.4, 0, ["done:feeders", "!done:tracks"], walks=True)],
    "chapala": [there(-2.4, 8, 180, ["!done:feeders"]), there(-1.8, 54.6, 0, ["done:feeders", "!done:tracks"], walks=True)]}, "talks": [], "barks": []}
write(level, story)

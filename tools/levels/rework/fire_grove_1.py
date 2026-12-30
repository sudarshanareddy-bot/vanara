"""Fire in the Sacred Grove, first part: Jatayu. The player is the old vulture and hunts Ravana's flying chariot.
Writes slice/levels/rw_fire_grove_1.json and its story. Plan: /mnt/project-files/rework/plans-ch1-2.md.
The hunt itself is slice/extras/sky_chase.gd. Run: python3 tools/levels/rework/fire_grove_1.py"""
from kit import *

ROUND = [[-4, -14, 0], [18, 14, 2], [38, 52, 4], [44, 96, 2], [30, 138, 0], [0, 156, -1], [-28, 138, 1], [-42, 96, 3], [-38, 50, 2], [-22, 10, 0]]
FALL = [2, 62]  # the clearing where he comes down
ROCK = [0, -44]


def at(p, *q):
    return [p, *q]


WAKES = {  # The old king of the birds. The middle is his rock.
    "cast": {
        "jatayu": {"look": "vulture", "size": 1.25, "at": [0, 0], "face": [0, 30], "clip": "Crouch_Idle"},
        "car": {"look": "chariot:ravana", "at": [-34, 10, 46], "face": [10, 22, 60]},
        "ravana": {"look": "ravana", "rides": "car", "at": [-0.42, 0, 0.1]},
        "sita": {"look": "lady", "rides": "car", "at": [0.52, 0, -0.1]}},
    "shots": [
        {"secs": 4.6, "from": [2.9, 1.5, 3.4], "to": [2.5, 1.45, 3.0], "at": [0, 1.0, 0.2], "fov": 38, "do": {"jatayu": {"clip": "Crouch_Idle"}}, "cues": [[2.6, "says", "Sita", "Jatayu! It is Sita!"], [3.3, "jatayu", {"clip": "Idle", "eyes": "car"}]]},
        {"secs": 7.4, "from": [-1.6, 2.6, -4.2], "to": [-1.4, 2.7, -3.9], "at": ["car", 0, 1.2, 0], "fov": 34, "do": {"car": {"from": [-26, 6, 34], "face": [18, 15, 44], "go": [18, 15, 44], "over": 7.4, "ease": False}, "jatayu": {"clip": "Idle"}}, "cues": [[0.3, "says", "Sita", "Ravana is taking me away. Do not fight him, you cannot win."]]},
        {"secs": 5.6, "from": ["car", 2.6, 2.3, 3.4], "to": ["car", 2.3, 2.2, 3.1], "at": ["car", 0.2, 2.1, 0], "fov": 40, "heads": ["sita"], "speaker": "sita", "says": ["Sita", "Find my husband. Find Rama, and tell him!"], "do": {"car": {"from": [18, 15, 44], "face": [40, 22, 90], "go": [34, 21, 78], "over": 5.6, "ease": False}, "sita": {"face": [0, 1, -20], "eyes": "jatayu"}}},
        {"secs": 3.4, "from": [-3.4, 1.0, 4.0], "to": [-3.8, 0.9, 4.6], "at": [0, 1.7, 0], "fov": 44, "do": {"jatayu": {"clip": "spread"}, "car": {"show": False}}, "fx": [[1.0, "sound:wind", [0, 1, 0], 1.0]]},
    ]}

DOWN = -0.82  # he lies on his breast, his legs folded away under him
FALLS = {  # The end: he cannot win, and is not told that he failed. The middle is the clearing.
    "at": FALL, "turn": 0,
    "cast": {
        "jatayu": {"look": "vulture", "size": 1.25, "at": [0, 7, -3], "face": [0, 9], "clip": "flap"},
        "ravana": {"look": "ravana", "at": [0, 9, 5], "face": [0, -9], "clip": "Leap_Fly", "holds": "khadga"},
        "sita": {"look": "lady", "at": [4.6, 0, 3.4], "face": "jatayu", "clip": "Idle"},
        "bundle": {"look": "thing:golden_bundle", "hidden": True, "size": 1.3}},
    "shots": [
        {"secs": 3.4, "from": [6.4, 4.2, -8.5], "to": [5.6, 4.6, -7.4], "at": [0, 7.4, 0.8], "fov": 44, "do": {"sita": {"show": False}, "jatayu": {"clip": "flap", "go": [0, 7.6, 0.8], "over": 2.8}, "ravana": {"go": [0, 8.0, 3.0], "over": 2.6}}, "cues": [[2.3, "ravana", {"act": "Sword_Attack"}]], "fx": [[2.8, "flash", [0, 8, 1.6], 1.0], [2.8, "sound:hit1", [0, 8, 1.6], 1.0]]},
        {"secs": 3.4, "from": [4.4, 1.0, -5.2], "to": [4.2, 1.0, -4.8], "at": ["jatayu", 0, 0.6, 0], "fov": 46, "do": {"ravana": {"show": False}, "jatayu": {"from": [-0.6, 7.6, 0.4], "clip": "glide", "go": [0, DOWN, 0], "over": 1.7}}, "cues": [[1.6, "jatayu", {"clip": "Crouch_Idle"}]], "fx": [[1.7, "dust", [0, 0.2, 0], 2.0], [1.7, "quake", [0, 0, 0], 0.4]]},
        {"secs": 4.4, "from": [-3.0, 1.5, 3.6], "to": [-2.7, 1.35, 3.2], "at": [0.4, 0.9, 0.3], "fov": 42, "heads": ["sita", "jatayu"], "do": {"jatayu": {"from": [0, DOWN, 0], "clip": "Crouch_Idle", "face": [0, 9]}, "sita": {"show": True, "from": [5.4, 0, 3.6], "go": [0.95, 0, 0.95], "over": 2.6, "steps": True, "soft": [0, 0.4], "clip": "Jog_Fwd", "then": "Idle"}}, "cues": [[2.8, "sita", {"face": "jatayu", "kneel": 1, "hands": {"L": [0.2, 0.95, 0.5], "R": [0.3, 0.75, 0.85]}}]]},
        {"secs": 5.0, "from": [-0.7, 1.2, 3.5], "to": [-0.6, 1.15, 3.2], "at": [0.6, 0.85, 0.8], "fov": 36, "heads": ["sita", "jatayu"], "speaker": "sita", "says": ["Sita", "I asked you only to carry a message."], "do": {}},
        {"secs": 5.6, "from": [-2.1, 0.9, 2.3], "to": [-1.9, 0.88, 2.15], "at": [0.15, 0.95, 0.6], "fov": 36, "heads": ["jatayu", "sita"], "says": ["Jatayu", "I'll carry it. I won't die until he's here."], "do": {"jatayu": {"clip": "Fixing_Kneeling", "eyes": "sita"}}},
        {"secs": 4.4, "from": [4.6, 1.5, 8.6], "to": [4.9, 1.7, 8.9], "at": ["ravana", 0, 1.3, 0], "fov": 48, "do": {"jatayu": {"clip": "Crouch_Idle"}, "ravana": {"show": True, "armed": False, "from": [2.4, 0.3, 2.4], "face": [20, 12, 40], "clip": "Leap_Fly", "go": [5.5, 6.5, 6.4], "over": 4.4}, "sita": {"clip": "Carried", "kneel": 0, "hands": {}, "worn": ["ravana", "DEF-hips", 0.42, -0.15, -0.72, 0, 72]}}},
        {"secs": 7.6, "from": [-7, 25, 18], "to": [-6, 26, 40], "at": ["ravana", 0, 0.6, 0], "fov": 40, "says": ["Sita", "Trees, tell Rama!"], "do": {"ravana": {"from": [0, 25, 26], "face": [4, 27, 90], "go": [3, 27, 56], "over": 7.6, "ease": False}}, "cues": [[2.6, "says", "Sita", "River, tell Rama that Ravana has taken Sita!"]]},
        {"secs": 5.2, "from": ["ravana", 1.7, 0.5, 4.0], "to": ["ravana", 1.5, 0.6, 3.5], "at": ["ravana", 0.45, 1.0, 0], "fov": 36, "heads": ["sita"], "do": {"ravana": {"from": [3, 28, 60], "face": [6, 28, 120], "go": [5, 28, 90], "over": 5.2, "ease": False}, "bundle": {"show": True, "in_hands": ["sita", "L"]}}},
    ]}

trees = away(ring("k_banyan", *FALL, 17, 6, 12) + ring("k_peepal", 12, 10, 16, 5, 11, 0.7), [FALL], 12)
d = {
    "id": "rw_fire_grove_1", "name": "Fire in the Sacred Grove", "kicker": "CHAPTER ONE", "chapter": 1, "number": 0,
    "intro": "An old bird sleeps on his rock above the forest.",
    "source": "Valmiki's Ramayana, Aranya Kanda 49 to 51", "goal": "Bring Sita back",
    "player": "jatayu", "seed": 4951, "mix": False, "realm": "jungle", "start": ROCK,
    "land": {"middle": [0, 56], "half": [84, 124]},
    "sky": {"time": "morning", "weather": "clear", "changes": [{"after": "chase", "time": "evening", "weather": "clouds"}]},
    "mounts": [{"at": ROCK, "wide": 17, "high": 11, "flat": 5, "step": 4, "rough": 0.8}, {"at": [66, 40], "to": [74, 120], "wide": 26, "high": 30, "flat": 5, "step": 7}, {"at": [-4, 98], "wide": 22, "high": 13, "flat": 4, "step": 5}],
    "trail": [[*ROCK, *ROCK, 4.6], [*FALL, *FALL, 9.5], [FALL[0], FALL[1], 14, 14, 1.4], [14, 14, 14, 14, 7]],
    "ponds": [[-26, 84, 9, 1.2]],
    "buildings": [["hut", 14, 15, 2.4, 1.0]],
    "trees": trees,
    "country": {"hills": 1.0},
    "lamps": [],
    "extras": [{"do": "sky_chase", "id": "hunt", "at": FALL, "way": ROUND, "high": 25, "when": ["done:wakes"], "opens": ["chase"],
        "goals": {"nears": "Catch up with the chariot", "bow": "Break Ravana's bow", "wheels": "Break the chariot", "falls": "", "last": "Bring Sita back"},
        "says": {
            "nears": [[2.0, "Jatayu", "Put her down, Ravana. She's another man's wife."], [7.0, "Ravana", "Go back to your tree, old bird. This is nothing to do with you."]],
            "bow": [[0.4, "Jatayu", "I know I'm old. You're young, and you've got a bow and armour."], [5.6, "Jatayu", "But you won't take her past me while I'm alive."]]}}],
    "tasks": [
        {"type": "scene", "id": "wakes", "title": "The Old King of the Birds", "goal": "Listen", "area": [*ROCK, 8], "at": ROCK, "turn": 0, "main": True, **WAKES},
        {"type": "solve", "id": "chase", "title": "The Chariot", "goal": "Bring Sita back", "area": [*FALL, 200], "entry": ROCK, "after": "wakes", "main": True}],
    "epilogue": FALLS,
    "ending": {"title": "", "quiet": True, "page": "The Old King of the Birds", "kicker": "", "says": "Jatayu waits for Rama."},
}
write(d, {"about": "Fire in the Sacred Grove, first part", "cast": {}, "talks": [], "earned": [{"card": "jatayu", "when": ["extra:hunt"]}]})

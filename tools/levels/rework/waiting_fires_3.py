"""The Waiting Fires, third part: Hanuman before Ravana, Sita's prayer, and over the roofs of Lanka with his tail on fire.
Plan: /mnt/project-files/rework/plans-ch7-8.md, page 2. The roofs run along +z from the palace gate to the harbour."""
import math
from kit import *
from stage import *

# ------------------------------------------------------------------ in front of Ravana (places: docs/MAKING-LEVELS.md, "Ravana's hall")
hall = [
    sh([0.4, 2.0, -9.5], [0, 2.4, 14], to=[0.3, 2.0, -6.5], fov=56, secs=5.5, do={k: {"go": [x, 0, 2.6], "over": 5.2, "steps": True, "soft": [0, 0.5], "clip": "Walk", "then": "Idle"} for k, x in (("hanuman", 0), ("g1", -1.8), ("g2", 1.8))}),
    sh([1.6, 3.6, 12.4], [0, 4.0, 17], "Ravana: A monkey. They've sent me a monkey. Who are you?", fov=40, do={"hanuman": {"from": [0, 0, 3.0], "clip": "Idle", "face": [0, 0, 17]}, "g1": {"from": [-1.9, 0, 1.6], "clip": "Idle"}, "g2": {"from": [1.9, 0, 1.6], "clip": "Idle"}}),
    sh([1.5, 1.75, 5.6], [0, 1.55, 3.0], "Hanuman: I am a messenger. Rama's wife is in your garden. Give her back to him.", fov=34, do={"hanuman": {"eyes": "ravana"}}),
    sh([-1.3, 3.7, 12.8], [0, 4.1, 17], "Ravana: And if I don't?", fov=36),
    sh([-1.4, 1.75, 5.4], [0, 1.55, 3.0], "Hanuman: You are a learned man, and you know what is right.", fov=32, do={"hanuman": {"clip": "Talk_1"}}),
    sh([-1.2, 1.72, 5.1], [0, 1.6, 3.0], "Hanuman: You have carried your own death into your house, and you call it a prize.", to=[-1.1, 1.7, 4.9], fov=29, do={"hanuman": {"clip": "Idle"}}),
    sh([5.4, 4.3, 14.2], [-1.0, 1.2, 1.5], fov=56, secs=4.0),
    sh([1.4, 1.75, 5.2], [0, 1.58, 3.0], "Hanuman: Give her back, and you can keep all this.", fov=31),
    sh([0.9, 3.7, 13.2], [0, 4.2, 17], "Ravana: Kill him.", to=[0.8, 3.7, 13.5], fov=32, secs=5.5),
    sh([2.6, 1.7, 1.6], [0.8, 1.5, 6.2], "Vibhishana: Brother. One doesn't kill a messenger. You taught me that yourself.", fov=38, do={"vibhishana": {"from": [3.0, 0, 7.2], "go": [0.7, 0, 5.4], "over": 2.4, "steps": True, "clip": "Walk", "then": "Idle", "face": [0, 0, 17]}},
       cues=[[2.6, "vibhishana", {"face": [0.5, 0, 17], "eyes": "ravana"}]]),
    sh([-1.1, 3.6, 13.0], [0, 4.2, 17], "Ravana: Did I? Then I won't kill him.", fov=34),
    sh([-0.9, 3.7, 13.4], [0, 4.2, 17], "Ravana: Monkeys are proud of their tails, aren't they? Set it on fire, and lead him through the streets.", to=[-0.8, 3.7, 13.7], fov=30, secs=6.8),
    sh([-2.7, 1.4, 0.3], [0.3, 1.15, 2.6], fov=42, secs=5.0, do={"vibhishana": {"from": [2.6, 0, 6.6], "face": "hanuman", "clip": "Idle"}, "g2": {"from": [2.2, 0, 2.6], "face": "hanuman", "clip": "Idle"}, "g1": {"from": [1.5, 0, 0.9], "face": "hanuman", "clip": "Idle"}},
       cues=[[1.4, "fire", {"worn": ["hanuman", "tail.10", 0, 0, 0, 0]}]]),
    sh([1.1, 1.8, 5.2], [0, 1.85, 3.0], to=[0.95, 1.8, 4.9], fov=30, secs=5.0, do={"hanuman": {"eyes": [3, 7, 10]}}),
]
before = scene("before", "In Front of Ravana", "Hear what the king says", [0, 0], {
    "ravana": {"look": "ravana", "at": [0, 2.71, 17.0], "face": [0, 0], "clip": "Sitting_Idle"}, "hanuman": {"look": "hanuman", "double": True, "at": [0, -2.2], "face": [0, 0, 17]},
    "vibhishana": {"look": "prince", "tint": "6a86a0", "at": [3.0, 7.2], "face": [0, 0, 3]}, "g1": {"look": "general", "at": [-1.8, -2.9], "face": [0, 0, 17]}, "g2": {"look": "general", "at": [1.8, -2.9], "face": [0, 0, 17]},
    "fire": {"look": "thing:tail_fire", "at": [0, -9, 0]}}, hall, "ravanas_hall:night", r=30)

# ------------------------------------------------------------------ Sita's prayer
prayer = [
    sh([-3.6, 1.5, -6.2], [0.6, 0.7, -2.6], to=[-3.2, 1.4, -5.6], fov=38, secs=5.0),
    sh([-0.9, 0.75, -4.5], [0.55, 0.85, -2.7], "Sita: Agni, if I have been true to Rama, be cool to Hanuman.", to=[-0.7, 0.8, -4.2], fov=32, secs=6.5),
    sh([0.95, 0.35, -4.2], [0.3, 0.16, -3.35], fov=30, secs=5.5, do={"flame": {"lies": 3.2, "wait": 0.8}}),
]
pray = scene("prayer", "Sita's Prayer", "", [0, 0], {"sita": {"look": "lady", "at": [0.6, -2.6], "face": [0.3, 0, -3.6], "clip": "Knees_Pray"}, "lamp": {"look": "thing:clay_lamp", "size": 1.3, "at": [0.3, -3.35]}, "flame": {"look": "thing:flame", "at": [0.3, 0.06, -3.35], "face": [0.0, 0, -4.35]}}, prayer, "ashoka_grove:night", after="before", r=30)

# ------------------------------------------------------------------ the roofs
R = [("gate", 0, 0, 6, 5, 9.0, ""), ("a1", 3, 15, 6, 4, 10.0, "b"), ("c1", -12.5, 17, 4, 4, 9.5, "s"), ("a2", 9, 28.5, 5, 4, 12.0, "b"), ("c2", -5.5, 30, 4, 4, 10.5, "s"),
     ("a3", 2, 42, 6, 4, 10.0, "b"), ("c3", 14.5, 45, 4, 4, 11.0, "s"), ("a4", -3, 55, 5, 4, 12.5, "b"), ("c4", 10, 58, 4, 4, 10.0, "s"), ("a5", 6, 68.5, 6, 4, 11.0, "b"),
     ("a6", -4, 81.5, 4, 4, 13.5, "b"), ("c5", 9, 83, 4, 4, 10.5, "s"), ("a7", 3, 95.5, 7, 5, 10.0, "b"),
     ("w1", 21, 17, 4, 7, 21, "w"), ("w2", -16, 47, 4, 7, 21, "w"), ("w3", 20.5, 73, 4, 7, 20, "w")]
roofs = [{"id": i, "at": [x, z], "half": [hx, hz], "top": t} for i, x, z, hx, hz, t, _ in R]
burns, spares = [q[0] for q in R if q[6] == "b"], [q[0] for q in R if q[6] == "s"]
B = []
for i, (x, z, f) in enumerate([(-24, 4, 2), (20, 0, 2), (-26, 22, 3), (34, 14, 3), (30, 32, 2), (-28, 36, 2), (-32, 52, 3), (28, 52, 3), (-20, 66, 2), (-30, 78, 3), (30, 88, 2), (-18, 92, 2), (36, 70, 3), (0, -18, 3), (-14, -14, 3), (15, -16, 3), (-34, 8, 3), (42, 44, 2), (-42, 64, 2), (-40, 28, 2)]):
    B.append(["town_house", x, z, round((i * 7 % 4) * math.pi / 2, 3), 1.0, {"stone": "lanka", "wide": 9.0, "deep": 8.4, "floors": f, "seed": i % 6 + 1}])
cool = [
    sh([2.6, 10.6, 3.4], [0, 10.5, 0], fov=40, secs=3.4, do={"hanuman": {"from": [0, 9.0, 0], "face": [3, 0, 15], "eyes": [-2, 9.5, -2], "clip": "Idle", "blend": 0}, "fire": {"worn": ["hanuman", "tail.10", 0, 0, 0, 0]}}),
    sh([-1.6, 10.7, 2.2], [0, 10.55, 0], "Hanuman: It does not burn me. It is as cool as snow.", to=[-1.4, 10.7, 2.0], fov=34, secs=5.0),
    sh([-3.0, 12.6, -7.5], [2.5, 8.5, 30], fov=58, secs=4.5, do={"hanuman": {"eyes": None}}),
]
gone = [
    sh([9.0, 12.2, 104.0], [2.0, 11.0, 90], to=[10.5, 13.0, 107], fov=60, secs=6.0, do={"hanuman": {"from": [3, 10.0, 97], "face": [3, 0, 140], "clip": "Idle", "blend": 0}, "fire": {"worn": ["hanuman", "tail.10", 0, 0, 0, 0]}}),
    sh([1.5, 11.7, 99.6], [3, 11.5, 97], fov=34, secs=4.4, do={"hanuman": {"eyes": [3, 10, 140]}}),
]
d = {
    "id": "rw_waiting_fires_3", "name": "The Waiting Fires", "kicker": "CHAPTER SEVEN", "chapter": 7, "number": 0,
    "intro": "Hanuman lets them catch him, because he wants to see Ravana.",
    "source": "Valmiki's Ramayana, Sundara Kanda 51 to 54", "goal": "Speak to Ravana", "seed": 73, "realm": "lanka",
    "land": {"middle": [0, 42], "half": [62, 84]}, "land_look": {"paved": 1.0, "slab": [0.80, 0.74, 0.66], "water": "sea", "side": "z", "sand": 0.35}, "start": [0, 0],
    "sky": {"time": "night", "weather": "clear"}, "player": {"who": "hanuman", "fights": False}, "town": True,
    "trail": [[0, -20, 0, 108, 2.0]], "country": {"hills": 0.1, "places": []}, "scatter_hills": False, "buildings": B, "camps": [], "mix": False, "powers": [],
    "extras": [{"do": "roofs", "id": "roofs", "roofs": roofs, "flat": [[-50, -28, 50, 104]], "zone": [-50, -10, 50, 104, 7.0], "wakes": [[[], [0, 0, 9.0]]],
                "ways": {"run": ["a1", "a2", "a3", "a4", "a5", "a6", "a7"]},
                "windows": [[16.7, 11.2, 15, -1, 0], [16.7, 12.2, 21, -1, 0], [-11.7, 11.6, 44, 1, 0], [-11.7, 12.6, 50, 1, 0], [16.2, 12.0, 70, -1, 0], [16.2, 12.0, 76, -1, 0]],
                "lights": [[0, 12, 0, 14], [-18, 7, 28, 16], [18, 7, 40, 16], [-14, 7, 64, 16], [18, 7, 90, 16]]},
               {"do": "burning_tail", "id": "tail", "roofs": "roofs", "opens": ["run"], "burns": burns, "spares": spares, "after": "cool"}],
    "views": [{"look": "behind", "at": [0, 48], "half": [48, 60], "yaw": 0, "tilt": 20, "high": 2.4, "shows": 19, "line": False, "cut": False, "follow": True}],
    "tasks": [before, pray,
              scene("cool", "As Cool as Snow", "", [0, 0], {"hanuman": {"look": "hanuman", "double": True, "at": [0, 9.0, 0], "face": [3, 0, 15]}, "fire": {"look": "thing:tail_fire", "at": [0, -9, 0]}}, cool, after="prayer", r=30),
              {"type": "solve", "id": "run", "title": "Lanka Burns", "goal": "Set fire to the roofs with the red banners. Spare the houses where people live", "area": [3, 48, 60], "entry": [3, 95], "clear": [], "after": "cool", "main": True},
              scene("gone", "The Way Home", "To the harbour", [0, 0], {"hanuman": {"look": "hanuman", "double": True, "at": [3, 10.0, 97], "face": [3, 0, 140]}, "fire": {"look": "thing:tail_fire", "at": [0, -9, 0]}}, gone, after="run", r=140)],
    "ending": {"after": "gone"},
}
story = {"cast": {}, "talks": [], "earned": [{"card": "coolassnow", "when": ["done:run"]}], "barks": [
    {"id": "lead", "who": "hanuman", "when": ["done:cool"], "says": "You wanted to show them my tail. Then let them see it."},
]}
write(d, story)
if "scenes" in __import__("sys").argv:
    for t in d["tasks"]:
        if t["type"] == "scene" and "set" in t:
            json.dump({k: t[k] for k in ("at", "turn", "cast", "shots", "set")}, open(os.path.join(ROOT, "slice/stories/scenes/_g_%s.json" % t["id"]), "w"))

"""The Waiting Fires, first part: the shore in the evening fog. Plan: /mnt/project-files/rework/plans-ch7-8.md, page 2.
Writes slice/levels/rw_waiting_fires_1.json and its story. The coast runs along +z, the open sea lies towards +x."""
from kit import *

bowls, lines, stacks = {k: [] for k in "abc"}, {k: [] for k in "abc"}, []
# the way: along the cliff, down into the cove, up to the double rock
WAY = [[6, -8, 7, 7], [10, 12, 7, 6], [9, 34, 7, 7], [13, 54, 7, 6], [16, 66, 7, 7], [12, 84, 3.4, 4], [14, 100, 1.4, 9], [12, 116, 3.6, 4], [10, 134, 9, 4.5], [14, 152, 10, 8], [12, 172, 10, 8], [12, 190, 13, 7]]


def far_bowl(k, id_, x, z, up=6.0, r=3.4, **more):
    stacks.append([x, z, r, up])
    bowls[k].append({"id": id_, "at": [x, z], "look": "beacon", **more})


# a: one rope, one bowl
far_bowl("a", "a", 62, 68)
lines["a"].append({"id": "la", "to": "a", "way": [[19, 66, 1.0], [27, 66.5, 1.6], [42, 67.5, 8.6], [62, 68, 0]]})
# b: in the cove the spray has soaked the rope; the sea has thrown up driftwood beside it
far_bowl("b", "b", 60, 102, 5.0)
bowls["b"].append({"id": "heap", "at": [17.5, 97.5], "look": "brush", "secs": 18, "dries": ["lb"]})
lines["b"].append({"id": "lb", "to": "b", "way": [[11, 103, 1.0], [17, 101, 1.1], [24.5, 101, 1.4], [40, 101.6, 6.0], [60, 102, 0]], "wet": [4.5, 20]})
# c: two bowls, a long rope and a short one, and very little oil in the bowls
far_bowl("c", "c_far", 66, 146, 7.0, secs=10)
far_bowl("c", "c_near", 40, 168, 8.0, 3.0, secs=10)
lines["c"].append({"id": "lc_far", "to": "c_far", "way": [[9, 166, 1.0], [8.5, 154, 1.0], [15, 147, 1.1], [25, 146, 1.6], [44, 146, 10.0], [66, 146, 0]]})
lines["c"].append({"id": "lc_near", "to": "c_near", "way": [[17.5, 168, 1.0], [26, 168, 1.8], [40, 168, 0]]})


HUT = [17.5, 33]
# at the window: he stands at z -3.1 of the hut and looks in; the sea lies behind him
LAMP = {"at": HUT, "turn": -90, "cast": {"angada": {"look": "runner", "at": [0.9, -7.0], "face": [0, 0, -2]}, "laghu": {"look": "runner", "poly": "laghu", "at": [1.9, -7.4], "face": [0, 0, -2]}, "jug": {"look": "thing:oil_jug", "at": [0, -6, 0]}, "stick": {"look": "thing:splinter", "at": [0, -6, 0]}}, "shots": [
    {"secs": 4.6, "from": [-4.6, 1.5, -8.6], "to": [-4.0, 1.5, -8.0], "at": [0.1, 1.5, -2.2], "fov": 44, "do": {
        "angada": {"go": [-0.05, 0, -3.15], "over": 4.2, "steps": True, "soft": [0, 0.5], "clip": "Walk", "then": "Idle"}, "laghu": {"go": [1.25, 0, -3.5], "over": 4.6, "steps": True, "soft": [0, 0.5], "clip": "Walk", "then": "Idle"}},
        "cues": [[2.6, "says", "Laghu", "Who's that for?"]]},
    {"secs": 5.2, "from": [0.95, 1.42, -3.0], "to": [0.8, 1.38, -2.9], "at": [0.0, 1.12, -2.1], "fov": 34, "do": {"angada": {"from": [-0.35, 0, -3.3]}}, "cues": [[0.8, "says", "Angada", "Somebody who didn't come home. They're still waiting."]]},
    {"secs": 5.0, "from": [0.15, 1.45, -0.7], "to": [0.12, 1.45, -0.85], "at": [-0.05, 1.28, -3.0], "fov": 46, "speaker": "angada", "do": {"angada": {"from": [-0.05, 0, -3.0], "face": [-0.1, 0, 0], "clip": "Take", "blend": 0, "eyes": [-0.1, 1.05, -2.1]}, "jug": {"in_hands": ["angada", "both", 0, 0.05, 0.03, 180]}, "laghu": {"from": [-9, 0, -9]}}},
    {"secs": 6.4, "from": [-0.75, 1.34, -2.75], "to": [-0.6, 1.3, -2.65], "at": [-0.08, 1.2, -2.12], "fov": 30, "do": {"angada": {"from": [0.6, 0, -3.35], "clip": "Idle"}, "jug": {"in_hands": None, "from": [0, -6, 0]}}, "cues": [[0.9, "says", "Agni", "That was kind of you. That lamp and I have known each other for a long time."]]},
    {"secs": 5.6, "from": [0.2, 1.5, -0.9], "to": [0.2, 1.52, -1.05], "at": [-0.05, 1.4, -3.0], "fov": 40, "speaker": "angada", "do": {"angada": {"from": [-0.05, 0, -3.0], "face": [6, 0, -9], "clip": "Idle", "blend": 0}}, "cues": [[2.2, "angada", {"face": [-0.1, 0, 0], "turns": 1.6, "eyes": [-0.1, 1.15, -2.1]}], [2.9, "says", "Angada", "You were there. By the river."]]},
    {"secs": 5.4, "from": [-0.6, 1.3, -2.65], "to": [-0.48, 1.27, -2.55], "at": [-0.08, 1.2, -2.12], "fov": 28, "do": {"angada": {"from": [0.6, 0, -3.35], "clip": "Idle"}}, "cues": [[0.5, "says", "Agni", "You gave me your father. I was careful with him."]]},
    {"secs": 7.0, "from": [-3.4, 1.7, -5.6], "to": [-3.1, 1.65, -5.3], "at": [0.0, 1.35, -2.7], "fov": 36, "do": {"angada": {"from": [-0.05, 0, -3.0], "face": [-0.1, 0, 0], "clip": "Bow_Head", "blend": 0}}, "cues": [[4.2, "says", "Angada", "Thank you."]]},
    {"secs": 6.2, "from": [0.85, 1.4, -2.9], "to": [0.7, 1.36, -2.8], "at": [-0.05, 1.18, -2.12], "fov": 32, "do": {"angada": {"from": [-0.55, 0, -3.25], "clip": "Idle"}}, "cues": [[0.4, "says", "Agni", "My son is out there on the rocks, piling the wood too high. He gets that from me."]]},
    {"secs": 6.4, "from": [-2.6, 1.6, -4.6], "to": [-3.2, 1.7, -5.4], "at": [0.0, 1.35, -2.8], "fov": 40, "do": {"angada": {"from": [-0.05, 0, -3.0], "face": [-0.1, 0, 0], "clip": "Hold", "blend": 0}, "stick": {"in_hands": ["angada", "R", 0, 0, 0, 0]}, "laghu": {"from": [1.5, 0, -3.9], "face": "angada", "clip": "Idle"}}, "cues": [[0.6, "says", "Agni", "Take a light with you. The lamp will burn just as brightly."]]}]}


def look(at, half, **k):
    return {"look": "behind", "at": at, "half": half, "yaw": 45, "lies": 90, "shows": 27, "tilt": 22, "high": 2.8, "secs": 1.6, **k}


d = {
    "id": "rw_waiting_fires_1", "name": "The Waiting Fires", "kicker": "CHAPTER SEVEN", "chapter": 7, "number": 0,
    "intro": "Hanuman has been gone for a day. In the evening the fog comes in from the sea.",
    "source": "A side story, between Sundara Kanda 1 and 57 of Valmiki's Ramayana", "goal": "Wait for Hanuman",
    "seed": 71, "realm": "shore", "land_look": {"water": "sea", "side": "x", "cliff": True, "level": -1.9, "bed": -7.0},
    "land": {"middle": [-4, 90], "half": [36, 122]}, "start": [2, -4],
    "sky": {"time": "dusk", "weather": "mist", "changes": [{"after": "wet", "time": "night", "weather": "mist"}]},
    "trail": trail(WAY, half=1.7), "climbs": [{"way": WAY, "bank": 3.0}],
    "mounts": [{"at": [2, -40], "to": [4, 68], "wide": 30, "high": 7.4, "flat": 18, "step": 0, "rough": 0.6},
               {"at": [0, 132], "to": [2, 215], "wide": 30, "high": 10.5, "flat": 18, "step": 0, "rough": 0.8},
               {"at": [-34, 60], "to": [-34, 150], "wide": 30, "high": 20, "flat": 6, "step": 7, "rough": 1.0}],
    "stacks": stacks + [[78, 20, 4.5, 11], [88, 48, 3, 7], [84, 122, 5, 13], [50, 196, 4, 9], [92, 176, 4, 8], [44, 118, 1.6, 2]],
    "country": {"hills": 1.0},
    "views": [look([9, 4], [10, 9], lies=35, tilt=20, shows=22), look([20, 66], [9, 9]), look([19, 101], [9, 11]), look([17, 157], [10, 15])],
    "gift": "", "powers": ["agni"],
    "extras": [
        {"do": "widow_hut", "id": "hut", "at": HUT, "turn": -90, "after": "lamp"},
        {"do": "fires", "id": "one", "at": [0, 0], "bowls": bowls["a"], "lines": lines["a"], "all": ["a"], "opens": ["first"]},
        {"do": "fires", "id": "two", "at": [0, 0], "bowls": bowls["b"], "lines": lines["b"], "all": ["b"], "opens": ["wet"]},
        {"do": "fires", "id": "three", "at": [0, 0], "bowls": bowls["c"], "lines": lines["c"], "all": ["c_far", "c_near"], "opens": ["pair"]},
        {"do": "undertow", "id": "sea", "at": [0, 0]}],
    "props": [["campfire", 2, 1, 0, 1.0]],
    "lamps": [{"id": "camp", "name": "The Shore Camp", "at": [3, -9], "wake": [4, -7]}, {"id": "cove", "name": "The Cove", "at": [7, 88], "wake": [9, 88]}, {"id": "rock", "name": "The Double Rock", "at": [5, 140], "wake": [7, 140]}],
    "allies": [{"who": "laghu", "when": ["said:wood"]}],
    "tasks": [
        {"type": "scene", "id": "lamp", "title": "The Lamp in the Window", "goal": "Look at the hut with the light", "area": [HUT[0] + 3.4, HUT[1], 3.4], "entry": [HUT[0] + 2, HUT[1] - 6], "main": True, "when": ["said:wood"],
         **LAMP},
        {"type": "solve", "id": "first", "title": "One Rope", "goal": "Light the bowl out on the rock", "area": [18, 66, 9], "entry": [14, 60], "after": "lamp", "main": True},
        {"type": "solve", "id": "wet", "title": "The Wet Rope", "goal": "Light the bowl beyond the cove", "area": [15, 101, 10], "entry": [11, 92], "after": "first", "main": True},
        {"type": "fight", "id": "wreckers", "title": "Wood Thieves", "goal": "Drive the rakshasas away from the ropes", "area": [13, 156, 14], "entry": [11, 143.5], "after": "wet", "main": True,
         "guards": [{"kind": "warrior", "at": [14, 150]}, {"kind": "warrior", "at": [10, 158]}, {"kind": "shield", "at": [16, 161]}, {"kind": "archer", "at": [9, 167]}]},
        {"type": "solve", "id": "pair", "title": "Two at Once", "goal": "Let both bowls burn at the same time", "area": [15, 157, 12], "entry": [10, 152], "after": "wreckers", "main": True},
        {"type": "reach", "id": "head", "title": "The Headland", "goal": "Go to the headland", "area": [12, 190, 5], "after": "pair", "main": True}],
    "mix": False,
    "plants": [{"mix": "open", "all": True, "thick": 80}],
    "trees": [["k_palm", 0, 20, 8.5], ["k_palm", -4, 26, 9.5], ["k_palm", 3, 44, 8.0], ["k_palm", 2, 76, 9], ["k_palm", 5, 108, 9.5], ["k_palm", 2, 112, 8], ["k_palm", -8, 156, 9], ["k_palm", -9, 186, 8.5]],
}
story = {
    "about": "The Waiting Fires, on the shore",
    "cast": {"nila": [{"when": ["!done:lamp"], "at": [4.2, 0.6], "yaw": 250}], "laghu": [{"when": ["!said:wood"], "at": [2.4, 3.6], "yaw": 190}]},
    "talks": [{"id": "wood", "who": "nila", "when": ["!said:wood"], "calls": "Bring that wood over here, Angada.", "lines": [
        ["nila", "That one will burn until midnight. That one until morning, if nobody touches it."],
        ["angada", "And how long does he need?"],
        ["nila", "I only know about fires."],
        ["laghu", "How's he going to find us again? You can't see your own feet in this."],
        ["angada", "The fishermen have fire bowls out on the rocks, all along the cliffs. We'll light those, so that he knows it's us."],
        ["nila", "Then ask at the hut for oil. Somebody has a light in the window."]]}],
    "barks": [
        {"id": "rope", "who": "agni", "when": ["entered:first"], "says": "Put me to the end of the rope, and I will run along it for you."},
        {"id": "dry", "who": "agni", "when": ["entered:wet"], "says": "Give me something dry and a way to go, and I will run for you all night."},
        {"id": "short", "who": "laghu", "when": ["entered:pair", "done:wreckers"], "says": "They've drunk the oil! There's only a mouthful left in each bowl."},
        {"id": "done", "who": "laghu", "when": ["done:pair"], "says": "If he looks this way now, he'll see us."}],
}
write(d, story)

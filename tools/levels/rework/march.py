"""The March of the Bears, chapter 4, made anew: a mountain road, and a way for those who are too heavy to fly.
Writes slice/levels/rw_march.json and its story. Plan: /mnt/project-files/rework/plans-ch3-4.md, 4."""
from kit import *

LOW = [[0, 0, 1, 10], [9, 20, 2, 7], [22, 44, 4, 16], [35, 58, 7, 7], [51, 81, 7, 7.5], [59, 93, 10, 12]]
ROAD = [[59, 93, 10, 12], [60, 106, 12, 7], [61, 132, 12, 8], [68, 142, 16, 11], [80, 149, 18, 10.5], [103, 158, 18, 10], [113, 174, 23, 11], [113, 188, 27, 8],
        [113, 214, 27, 8], [106, 228, 33, 7], [98, 246, 40, 16]]
POST = [[118, 187, 27.5, 2.5], [122, 180, 31, 2.2], [127, 176, 35, 2.2], [131, 183, 40, 4]] # a small stair to the forgotten guard
BRIDGE, TIP, WHEEL, SLING = [43, 69.5], [60.5, 119], [91.5, 153.5], [113, 201]


def across(p, d, half):
    """The two ends of a cut through p, square to the way d."""
    n = math.hypot(*d)
    q = (-d[1] / n, d[0] / n)
    return {"a": [r(p[0] - q[0] * half), r(p[1] - q[1] * half)], "b": [r(p[0] + q[0] * half), r(p[1] + q[1] * half)]}


def edge(p, d, t):
    n = math.hypot(*d)
    return [r(p[0] + d[0] / n * t), r(p[1] + d[1] / n * t)]


r = lambda v: round(v, 1)
D0, D1, D2, D3 = (16, 23), (1, 26), (23, 9), (0, 26)
# The snare wood stands on the far side of its clearing: three trees stood between the camera and the hunters (check "sight").
snare = [["k_mango", 33, 36, 9], ["k_peepal", 14, 53, 10], ["k_mango", 28, 53, 9], ["k_banyan", 32, 43, 10], ["k_mango", 26, 34, 9], ["k_peepal", 36, 49, 9.5]]
trees = away(tree_road(LOW[1:3], out=0.9), [(22, 44)], 17) + ring("k_mango", 0, 0, 15, 5, 9, 2.2)

folk = []
tribes = [("runner", "e8c070"), ("runner", "b0563c"), ("chapala", "8a7060"), ("runner", "f0e6d6"), ("chapala", "c87850"), ("runner", "5c4a40")]
for i in range(16):
    a = 2.2 + i * 0.27
    q = 9.0 + (i * 7 % 5) * 1.3
    look, tint = tribes[i // 3 % 6]
    x, z = r(q * math.cos(a) - 2), r(q * math.sin(a) * 0.8 - 1)
    folk.append({"at": [x, z], "yaw": round(math.degrees(math.atan2(-2 - x, 1 - z))) % 360, "look": look, "tint": tint, "clip": ["Idle", "Idle_Talking", "Sitting_Idle"][i % 3]})

path = [[59, 93], [60, 106], edge(TIP, D1, -8.2), edge(TIP, D1, 8.2), [68, 142], edge(WHEEL, D2, -8.9), edge(WHEEL, D2, 8.2), [113, 174], edge(SLING, D3, -8.2), edge(SLING, D3, 8.2), [106, 228], [98, 243]]
S = lambda who, *words: [[who, w, max(2.6, 1.2 + len(w) * 0.058)] for w in words]
J, A = (lambda *w: S("jambavan", *w)), (lambda *w: S("angada", *w))

d = {
    "id": "rw_march", "name": "The March of the Bears", "kicker": "CHAPTER FOUR", "chapter": 4, "number": 14,
    "intro": "All the tribes are coming together. Only the bears of the southern mountains are missing.",
    "source": "Valmiki's Ramayana, Kishkindha Kanda 37 to 39, and a side story", "goal": "Find the bears",
    "seed": 404, "mix": False, "realm": "hills", "land_look": {"water": "none"}, "start": [2, -3],
    "land": {"middle": [58, 122], "half": [86, 150]},
    "sky": {"time": "morning", "weather": "clear", "changes": [{"after": "bridge_c", "time": "evening", "weather": "clear"}, {"after": "summit", "time": "night", "weather": "clear"}]},
    "trail": trail(LOW, half=2.0) + trail(ROAD, half=2.2),
    "mounts": [{**m, "slick": True, "until": ["done:t_bear"]} for m in (
        {"at": [22, 44], "to": [51, 81], "wide": 34, "high": 7, "flat": 13, "step": 6},
        {"at": [61, 100], "to": [61, 132], "wide": 30, "high": 12, "flat": 15, "step": 12},
        {"at": [72, 144], "to": [104, 158], "wide": 36, "high": 18, "flat": 15, "step": 9},
        {"at": [113, 178], "to": [113, 214], "wide": 46, "high": 27, "flat": 14, "step": 9},
        {"at": [98, 246], "wide": 58, "high": 40, "flat": 17, "step": 8},
        # the cliffs left and right of the cut bridge: the only way on is over the gap
        {"at": [21, 92], "to": [-58, 146], "wide": 13, "high": 38, "flat": 5, "step": 0, "rough": 0.6},
        {"at": [71, 57], "to": [178, -18], "wide": 13, "high": 34, "flat": 5, "step": 0, "rough": 0.6},
        {"at": [36, 84], "to": [38, 112], "wide": 9, "high": 27, "flat": 3, "step": 0, "rough": 0.8},
        # the walls of the pass, with a ledge on each side from which stones come down
        {"at": [131, 164], "to": [131, 190], "wide": 15, "high": 42, "flat": 5, "step": 7, "rough": 1.3},
        {"at": [92, 176], "to": [94, 196], "wide": 15, "high": 36, "flat": 5, "step": 7, "rough": 1.3},
        {"at": [79, 78], "to": [84, 124], "wide": 11, "high": 28, "flat": 3, "step": 0, "rough": 0.8},
    )],
    "climbs": [{"way": LOW, "bank": 2.5}, {"way": ROAD, "bank": 2.5}, {"way": POST, "bank": 1.5}],
    "lines": [{"do": "stone", "way": [q[:2] for q in part], "wide": 3.4} for part in ([[59, 90], [60, 106], edge(TIP, D1, -7.5)], [edge(TIP, D1, 7.5), [61, 132], [68, 142], [80, 149], edge(WHEEL, D2, -8)], [edge(WHEEL, D2, 7.5), [103, 158], [113, 174], [113, 188], edge(SLING, D3, -7.5)], [edge(SLING, D3, 7.5), [113, 214], [106, 228], [98, 243]])],
    "keeps": [{"id": "bears", "at": [59, 93]}],
    "trees": trees,
    "gift": "", "grown": {"vayu": 1},
    "extras": [
        {"do": "wind", "id": "wind"},
        {"do": "overheard", "id": "silent_words", "says": [{"when": ["done:t_silent"], "lines":
            S("chapala", "No bears. We sent forty birds to the southern mountains, and not one has come back. Listen.") + S("laghu", "I can't hear anything.") + S("chapala", "That's what I mean. When did you ever stand in a forest and not hear a bird?") + A("I'll go.")
            + S("chapala", "You've been up for two nights, Angada. There are other people who can go.") + A("I'll go.")}]},
        {"do": "chasm", "id": "cuts", "cuts": [
            {**across(BRIDGE, D0, 34), "wide": 8.6, "floor": -8, "end": -9, "back": True}, {**across(TIP, D1, 34), "wide": 11, "floor": -3, "end": -4, "back": True},
            {**across(WHEEL, D2, 36), "wide": 11, "floor": 1, "end": 0, "back": True}, {**across(SLING, D3, 38), "wide": 11, "floor": 8, "end": 6, "back": True}]},
        {"do": "grove", "id": "snare_trees", "trees": snare, "axes": ["snarers"]},
        {"do": "wind_speaks", "id": "vayu", "at": [22, 44], "r": 9, "when": ["done:cages"], "gives": True, "step": 1, "opens": ["wind_given"], "lines":
            S("vayu", "They bring me the news every morning. I have missed them.") + A("Who's there?")
            + S("vayu", "You have known me since you took your first breath. You know my son, too. The quiet one, who carries your uncle's messages.") + A("Hanuman.")
            + S("vayu", "He opens cages as well. He never says so. Hold out your hand. No, not like that. Open.") + [["hand", "", 0]]
            + S("vayu", "You cannot hold it. It only does something when you let it go.")},
        {"do": "windfall", "id": "log_a", "how": "tip", "at": edge(TIP, D1, -7.0), "to": edge(TIP, D1, 7.1), "thick": 0.8, "opens": ["bridge_a"]},
        {"do": "wind_wheel", "id": "wheel_b", "at": [80.2, 154.6], "yaw": 200, "rope": []},
        {"do": "drawbridge", "id": "deck_b", "at": edge(WHEEL, D2, -7.8), "to": edge(WHEEL, D2, 7.1), "by": "wheel_b"},
        {"do": "wind_wheel", "id": "wheel_c", "at": [118.5, 191.5], "yaw": 205},
        {"do": "windfall", "id": "log_c", "how": "sling", "at": edge(SLING, D3, -7.1), "to": edge(SLING, D3, 7.1), "by": "wheel_c", "thick": 0.8, "opens": ["bridge_c"]},
        {"do": "pilgrim_steps", "id": "steps_d", "way": [q[:2] for q in POST], "wide": 2.0},
        {"do": "bears", "id": "bears", "at": path[0], "many": 7, "path": path, "gaps": {"2": "log_a", "5": "deck_b", "8": "log_c"}, "sets_out": ["done:t_bear"], "holds": {"7": "done:walls"}, "opens": ["summit"],
         "says": {
             "3": J("Do you know which of the tribes snores the loudest?") + A("No.") + J("We do. Put us at the far end of the camp. If you put us in the middle, nobody will follow you by the third day.")
             + A("They're not following me. They're following the king.") + J("Is that so? Then why are you the one who's carrying logs?"),
             "6": J("Did I ever tell you about the day when your father lost a fight?") + A("My father never lost a fight.")
             + J("He lost one. I was there. It was a hot day, half the city was watching, and he had his man in the air already, like this. And then"),
             "8": A("What happened then?") + J("When?") + A("On the day when he lost.") + J("Oh, that. I'll tell you when we're sitting down. It's a long story, and I need my breath."),
         },
         "hints": {"2": J("The woodcutters just left it standing there, right on the edge. One good push, and somebody gets hurt."), "5": J("It came down a little just now. Then the mill stopped."),
                   "8": J("That's a lot of wood on a thin rope.")}},
    ],
    "views": [{"at": [44, 71], "half": [10, 16], "yaw": 35, "look": "behind", "shows": 17, "climb": True}, {"at": [88, 152], "half": [11, 14], "yaw": 68, "look": "behind", "shows": 18, "climb": True},
              {"at": [111, 170], "half": [10, 9], "yaw": 25, "look": "behind", "shows": 18, "climb": True}, {"at": [98, 246], "half": [13, 11], "yaw": 20, "look": "behind", "shows": 20, "climb": True, "when": ["done:summit"]}],
    "lamps": [{"id": "camp", "name": "The Silent Hill", "at": [5, -5], "wake": [3, -5]}, {"id": "ledge", "name": "The Cut Bridge", "at": [66, 88], "wake": [64, 89]},
              {"id": "mill", "name": "The Mill on the Road", "at": [66, 147], "wake": [67, 145]}, {"id": "pass", "name": "The Pass", "at": [106, 184], "wake": [108, 184]}],
    "folk": folk,
    "buildings": [["hero_stone", 68, 98, 3.6, 1.0], ["hill_shrine", 51, 96, 2.3, 0.9], ["pillar_carved", 107, 156, 0.4, 0.9], ["pillar_carved", 99, 164, 0.4, 0.9],
                  ["mandapa_ruin", 63, 148.5, 2.6, 0.7], ["lamp_tower", 88, 250, 0.6, 1.0], ["elephant_stone", 121, 170, 4.0, 0.9]],
    "props": [["embers", 132, 181, 0, 1.0], ["embers", 102.5, 239, 0, 1.0]],
    "tasks": [
        staged("ch4_road_below_cave", "opening", "The Road below the Cave", "Go up to Rama", [2, -3, 14], [93, 251], 180),
        {"type": "talk", "id": "t_silent", "after": "opening", "title": "The Silent Hill", "goal": "Speak with Chapala", "area": [0, 2, 7], "main": True, "say": "silent", "clear": [[0, 2, 12]]},
        {"type": "fight", "id": "snarers", "title": "The Snare Wood", "goal": "Drive the hunters out of the silent wood", "area": [22, 44, 14], "main": True, "after": "t_silent", "guards": [
            {"kind": "archer", "at": [30, 49]}, {"kind": "warrior", "at": [17, 40], "beat": [[17, 40], [28, 38], [30, 46]]}, {"kind": "brute", "at": [22, 46]}, {"kind": "shield", "at": [19, 48]}, {"kind": "scout", "at": [27, 41], "lookout": True},
            {"kind": "warrior", "at": [24, 52]}]},
        {"type": "marks", "id": "cages", "title": "The Cages", "goal": "Open the cages", "area": [22, 44, 13], "main": True, "after": "snarers", "what": "cage", "inside": ["myna", 3], "by": "blow", "blows": 1,
         "marks": [[17, 44], [23, 49], [28, 45], [24, 38], [18, 39]]},
        {"type": "solve", "id": "wind_given", "title": "Vayu", "goal": "Step into the wind", "area": [22, 44, 9], "entry": [22, 44], "main": True, "after": "cages"},
        staged("ch4_old_bear", "t_bear", "The Old Bear", "Look for the bears beyond the cut bridge", [59, 93, 9], [59, 93], -146, after="wind_given", clear=[[43, 69.5, 13], [60, 111, 9], [82, 152, 11], [113, 193, 10], [98, 246, 15], [59, 93, 11], [33, 57, 10]]),
        {"type": "solve", "id": "bridge_a", "title": "The Leaning Pine", "goal": "Find a way across that carries bears", "area": [60, 110, 9], "entry": [60, 108], "main": True, "after": "t_bear"},
        {"type": "fight", "id": "walls", "title": "The Walls of the Pass", "goal": "Protect the bears in the pass", "area": [113, 172, 13], "entry": [104, 160], "main": True, "after": "bridge_a", "late": True, "guards": [
            {"kind": "archer", "at": [122, 180]}, {"kind": "archer", "at": [99, 184]}, {"kind": "shield", "at": [116, 180]}, {"kind": "warrior", "at": [109, 181]}, {"kind": "brute", "at": [113, 184]}, {"kind": "stalker", "at": [118, 175]}, {"kind": "captain", "at": [111, 177]}]},
        {"type": "solve", "id": "bridge_c", "title": "The Hanging Trunk", "goal": "Bring the bears over the last gap", "area": [113, 190, 9], "entry": [113, 188], "main": True, "after": "walls"},
        {"type": "solve", "id": "summit", "title": "The Beacon", "goal": "Lead the bears to the top", "area": [98, 244, 14], "entry": [104, 230], "main": True, "after": "bridge_c"},
        {"type": "marks", "id": "beacon", "title": "The Beacon", "goal": "Light the beacon", "area": [98, 248, 12], "main": True, "after": "summit", "what": "campfire", "hold": 1.4, "verb": "Light the beacon", "marks": [[99, 252]], "stays_as": ["-"]},
        staged("ch4_fires", "fires", "Fires on the Hills", "Look out over the land", [98, 248, 14], [98, 248], 0, after="beacon"),
        staged("ch4_forgotten_guard", "guard", "The Guard Who Was Forgotten", "Somebody is standing up there", [131, 183, 4], [131, 183], 225, main=False),
    ],
    "ending": {"title": "THE MARCH OF THE BEARS", "text": "", "page": "The March of the Bears", "says": ""},
}
story = {
    "about": d["name"],
    "cast": {"chapala": [{"when": [], "at": [1.5, 3.5], "yaw": 200}], "laghu": [{"when": [], "at": [-1.6, 3.4], "yaw": 160}]},
    "talks": [
        {"id": "silent", "who": "chapala", "when": ["!said:silent"], "calls": "Angada! The count is wrong.", "lines": [
            ["chapala", "The red ones from the snow mountains are here, and the black ones from the west. They've started an argument about who gets to camp by the river."], ["angada", "And the bears?"]]},
    ],
}
if __name__ == "__main__":
    write(d, story)

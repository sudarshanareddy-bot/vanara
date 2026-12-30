"""Indrajit's Last Rite, first part: the silent field at noon. Writes slice/levels/rw_rite_1.json and its story.
Hanuman's news, Angada's question at the edge of the camp, Rama rises, then the run to the dark wood: two bands, the second
under trees with one who looks up. The scenes: tools/stage/ch10.py (rite_hanuman_saw, rite_did_not_know, rite_alive)."""
from kit import *
from scenes import scene
import random

R = random.Random(81)
RAMA, STONE = [0, 16], [27, 40]
CAMP = [[0, -4, 0, 5], [0, 16, 0, 9], [0, 34, 0, 7]]
SIDE = [[0, 32, 0, 6], [14, 38, 0, 4.5], [27, 41, 0, 8]]
RUN = [[0, 34, 0, 7], [-9, 58, 0, 7], [-15, 78, 0, 12], [-4, 102, 0, 8], [8, 128, 0, 14], [6, 152, 0, 7], [6, 168, 0, 8]]

# the rows of the host on both sides of the aisle down which Hanuman comes; nobody holds a weapon up any more
folk = []
CROWD = [("runner", "Bow_Head_Stay"), ("runner", "Idle"), ("soldier", "Bow_Head_Stay"), ("runner", "Sit_Low"), ("soldier", "Kneel"), ("runner", "Bow_Head_Stay")]
for side in (-1, 1):
    for row in range(3):
        for k in range(4):
            x = side * (4.6 + row * 2.3 + R.uniform(-0.3, 0.3))
            z = 18.5 + k * 3.3 + (row % 2) * 1.4 + R.uniform(-0.3, 0.3)
            look, clip = CROWD[(k + row * 2 + (side > 0)) % 6]
            folk.append({"at": [round(x, 2), round(z, 2)], "yaw": round(math.degrees(math.atan2(-x, RAMA[1] - z)) % 360), "look": look, "clip": clip, "when": ["!done:s_alive"]})
            if k % 2 == 0 or row == 0: # after the news they are on their feet, looking to the dark wood
                folk.append({**folk[-1], "yaw": (350 + R.randint(-14, 14)) % 360, "clip": "Idle", "when": ["done:s_alive"]})
# before Rama falls: those who wait for Hanuman
here = lambda who, look, x, z, yaw, clip, when, **k: {"who": who, "look": look, "at": [x, z], "yaw": yaw, "clip": clip, "when": when, **k}
V = {"tint": "6a86a0"}
folk += [
    here("rama", "prince", 0, 16, 0, "Idle", ["!entered:s_saw"]), here("lakshmana", "prince", -1.5, 15.7, 0, "Idle", ["!entered:s_saw"]), here("sugriva", "king", 2.9, 15.5, 0, "Idle", ["!entered:s_saw"]),
    here("rama", "prince", 0, 16, 0, "Knees_Sunk", ["done:s_saw", "!entered:s_alive"]), here("lakshmana", "prince", -0.66, 16, 90, "Kneel", ["done:s_saw", "!entered:s_alive"]),
    here("sugriva", "king", 2.8, 14.2, 300, "Bow_Head_Stay", ["done:s_saw", "!entered:s_alive"]),
    here("hanuman", "hanuman", 27, 42, 0, "Bench", ["done:s_saw", "!entered:s_ask"]), here("vibhishana", "prince", 24.1, 47, 160, "Idle", ["done:s_saw", "!entered:s_ask"], **V),
    here("rama", "prince", 0.3, 16, 350, "Idle", ["done:s_alive"]), here("sugriva", "king", 2.8, 15, 350, "Idle", ["done:s_alive"]),
    here("lakshmana", "prince", 4.6, 163, 0, "Idle", ["done:grovers"]), here("vibhishana", "prince", 7.6, 164, 350, "Idle", ["done:grovers"], **V)]
# round Vibhishana everybody has turned his back
for a in (20, 75, 130, 200, 290, 340):
    x, z = 24.1 + 5.4 * math.sin(math.radians(a)), 47 + 5.0 * math.cos(math.radians(a))
    if math.dist((x, z), (27, 42)) > 3.4 and math.dist((x, z), (25, 45.6)) > 2.0:
        folk.append({"at": [round(x, 1), round(z, 1)], "yaw": a, "look": "soldier" if a % 2 else "runner", "clip": "Idle", "when": ["!done:s_ask"]})

wood = ring("k_banyan", 8, 128, 12.5, 7, 10, 0.35)
edge = tree_road(RUN[3:], step=7.0, kinds=("k_banyan", "k_peepal", "k_banyan"), out=1.2, most=12, tall=(9, 13))
trees = away(edge, [t[1:3] for t in wood], 8) + wood + [["k_banyan", -5, 170, 14], ["k_banyan", 17, 171, 14], ["k_peepal", -9, 160, 12], ["k_peepal", 20, 160, 12]]
trees = away(trees, [(4.6, 163), (7.6, 164)], 5)
g = lambda k, x, z, **more: {"kind": k, "at": [x, z], **more}

d = {
    "format": 1, "id": "rw_rite_1", "name": "Indrajit's Last Rite", "kicker": "CHAPTER TEN", "chapter": 10, "number": 85,
    "intro": "Noon, on the field before Lanka. The fighting has stopped, and nobody knows why.", "goal": "Go to Rama",
    "source": "Valmiki's Ramayana, Yuddha Kanda 81 to 84", "seed": 1085, "mix": False, "realm": "field", "land_look": {"water": "none"},
    "gift": "vishvakarma", "grown": {"vishvakarma": 3}, "start": [0, -2], "land": {"middle": [4, 80], "half": [50, 100]},
    "sky": {"time": "day", "weather": "clouds", "changes": [{"after": "s_alive", "time": "evening", "weather": "clouds"}, {"after": "grovers", "time": "evening", "weather": "mist"}]},
    "trail": trail(CAMP, SIDE, RUN), "meadows": [[0, 20, 13], [26, 43, 10], [-15, 78, 13]],
    "country": {"hills": 1, "places": [{"name": "Lanka", "kind": "city", "at": [250, 250], "r": 110, "h": 70, "note": "Ravana's city on the three-peaked hill",
        "builds": [["lanka_tower", -22, -34, -0.8, 2.2], ["lanka_temple", 16, -52, -0.7, 2.0], ["palace_tower", -50, -10, -0.9, 2.0], ["lanka_gate", 36, -28, -0.8, 1.8]], "map": [-0.4, -0.5]}]},
    "trees": trees, "folk": folk,
    "plants": [{"mix": "jungle", "way": [[-4, 110], [8, 128], [6, 172]], "wide": 34}],
    "litter": [["arrows", 9.5, 11, 40], ["chariot", -17, 47, 147], ["black_banner", 13, 24, 209], ["arrows", -12, 60, 10], ["arrows", -5, 84, 120], ["chariot", -29, 88, 60], ["black_banner", -22, 66, 20]],
    "extras": [{"do": "stage_things", "id": "seat", "things": [["seat_stone", 27, 41.88, 0, 1.0, 0.45, 0.35, 0.4]]}],
    "allies": [{"who": "hanuman", "when": ["done:s_alive"]}],
    "views": [{"at": [0, 4], "half": [6, 10], "yaw": 0, "look": "behind", "shows": 16}],
    "lamps": [{"id": "field", "name": "The Silent Field", "at": [5, 2], "wake": [3, 2]}, {"id": "way", "name": "The Way to the Grove", "at": [-13, 97], "wake": [-11, 97]}, {"id": "wood", "name": "The Dark Wood", "at": [11, 157], "wake": [9, 157]}],
    "tasks": [
        scene("rite_hanuman_saw", at=RAMA, id="s_saw", title="What Hanuman Saw", goal="Go to Rama", area=[0, 14, 3.5], entry=[0, 6], main=True),
        scene("rite_did_not_know", at=[27, 42], id="s_ask", title="She Did Not Know You", goal="Find Hanuman at the edge of the camp", area=[25, 45.4, 3.2], entry=[14, 38], after="s_saw", main=True),
        scene("rite_alive", at=RAMA, id="s_alive", title="She Is Alive", goal="Bring Rama the news", area=[0, 20, 6], entry=[2, 30], after="s_ask", main=True),
        {"type": "fight", "id": "riders", "title": "The Rear Guard", "goal": "Clear the way for Lakshmana", "area": [-15, 78, 12], "entry": [-8, 56], "after": "s_alive", "late": True, "main": True,
         "guards": [g("warrior", -18, 76), g("shield", -13, 81), g("archer", -21, 85), g("captain", -14, 87)]},
        {"type": "fight", "id": "grovers", "title": "Under the First Trees", "goal": "Clear the edge of the wood", "area": [8, 128, 14], "entry": [-4, 104], "after": "riders", "main": True,
         "guards": [g("warrior", 5, 123, lookout=False), g("warrior", 13, 130, lookout=False), g("scout", 3, 133, lookout=True), g("archer", 10, 136, lookout=False)]},
        {"type": "reach", "id": "edge", "title": "Nikumbhila", "goal": "Go to Lakshmana at the edge of the grove", "area": [6, 161, 3], "entry": [6, 154], "after": "grovers", "main": True},
    ],
    "ending": {"title": "NIKUMBHILA", "quiet": True, "page": "The Silent Field", "text": ""},
}
story = {"about": d["name"], "cast": {}, "talks": []}
if __name__ == "__main__":
    write(d, story)

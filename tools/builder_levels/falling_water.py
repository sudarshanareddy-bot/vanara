## Writes "The Falling Water" (Varuna's rain): the builder's file, and the same level in its chapter.
##   python3 tools/builder_levels/falling_water.py [folder]     (usual: beside this script)
## A dead waterfall in steps. He climbs it and mends the way of the water from below; at the end the whole river comes
## down behind him to the search party. He can climb everything, so every task asks for the water, never for him.
## The cursed ground ("thirsty") swallows rain; only stone basins hold it. Played through by slice/tests/falling_tests.gd.
import json, os, sys

pieces, views, tasks, lamps, folk, shape, buildings = [], [], [], [], [], [], []

shape.append({"do": "flat", "wide": 24.0, "high": 0.0, "way": [[0, 0], [0, 140]]})


def step_up(z, high):
    """The land rises by `high` along a cliff at z, and stays up."""
    way, side = [], -1
    for i in range(12):
        zz = z + 12.5 + i * 11
        if zz > 165: break
        way += [[44 * side, zz], [-44 * side, zz]]
        side = -side
    shape.append({"do": "cliff", "wide": 13.0, "high": high, "way": way})


for z, high in ((32, 3.5), (56, 4.0), (63, 4.0), (70, 3.5), (90, 4.5), (98, 4.0)):
    step_up(z, high)


def piece(kind, id_, x, z, opens=(), **more): pieces.append({"kind": kind, "id": id_, "at": [x, z], "yaw": 0, "opens": list(opens), **more})


def bed(id_, x, z, x1, z1, opens=(), wide=3.0, **more): piece("bed", id_, x, z, opens, to=[x1, z1], wide=wide, thirsty=True, **more)


# ------------------------------------------------ 1. a dead root: a way up for the weak
piece("root", "root1", 5, 27, ["root"], to=[5, 34.5], high=0.3)
# ------------------------------------------------ 2. two basins, one stream: both must run at once
piece("basin", "b1", -9, 66.5, ["b3", "w1"], stay=15)
piece("basin", "b2", 9, 66.5, ["b3", "w2"], stay=15)
bed("w1", -9, 64.8, -1.4, 60.2, wide=1.8, stay=0)
bed("w2", 9, 64.8, 1.4, 60.2, wide=1.8, stay=0)
piece("basin", "b3", 0, 59.8, ["first", "w3", "v1", "v2"], thirsty=True)
bed("w3", 0, 58, 0, 50, wide=2.6)
piece("root", "v1", -6, 53, to=[-6, 58.4], high=0.3)
piece("root", "v2", 6, 53, to=[6, 58.4], high=0.3)
views.append({"look": "side", "at": [0, 60], "half": [19, 9.5], "yaw": 0, "shows": 40, "tilt": 16, "high": 2, "line": False, "follow": False, "cut": False, "secs": 1.4})
# (powers have no waiting time: what makes the order count is that a new cloud ends the last. As second, c3 is empty
# before the third is full; as first, c1 is; so c2, c1, c3, with 3.4 s to spare for aiming)
# ------------------------------------------------ 4. three cracked basins: the one that leaks fastest comes last
piece("basin", "c1", -10, 94.4, ["b4", "x1"], secs=3.6, stay=7.0)
piece("basin", "c2", 0, 94.4, ["b4", "x2"], secs=3.6, stay=20)
piece("basin", "c3", 10, 94.4, ["b4", "x3"], secs=3.6, stay=3.0)
bed("x1", -10, 92.6, -1.6, 84.2, wide=1.8, stay=0)
bed("x2", 0, 92.6, 0, 84.6, wide=2.0, stay=0)
bed("x3", 10, 92.6, 1.6, 84.2, wide=1.8, stay=0)
piece("basin", "b4", 0, 82.8, ["three", "w4", "w5", "w6"], thirsty=True)
bed("w4", 0, 81, 0, 61.6, wide=2.6)
bed("w5", -1.4, 81.4, -9, 68.3, ["b1"], wide=1.8)
bed("w6", 1.4, 81.4, 9, 68.3, ["b2"], wide=1.8)
views.append({"look": "side", "at": [0, 91], "half": [19, 11], "yaw": 0, "shows": 42, "tilt": 20, "high": 1, "line": False, "follow": False, "cut": False, "secs": 1.4})
# ------------------------------------------------ 5. the great basin, and the river
piece("basin", "great", 0, 109, ["fill", "r1", "r2", "r3"], pours=4)
bed("r1", 0, 107, 0, 96.2, ["c2", "q1"], wide=3.4)
bed("r2", -1.5, 106, -10, 96.2, ["c1"], wide=2.2)
bed("r3", 1.5, 106, 10, 96.2, ["c3"], wide=2.2)
bed("q1", 0, 50, 0, 29, ["q2"], wide=4.6, pace=2.6)
bed("q2", 0, 29, 0, 17, ["q3"], wide=4.6, pace=2.6)
bed("q3", 0, 17, 2.5, 7, ["river"], wide=4.6, pace=2.6)
views.append({"look": "behind", "at": [0, 28], "half": [12, 23], "yaw": 180, "shows": 20, "tilt": 20, "high": 2.4, "line": False, "follow": True, "cut": False, "secs": 1.6, "when": ["piece:r1", "!done:river"]})

# ------------------------------------------------ the steps
K = "THE FALLING WATER"


def step(type_, id_, title, goal, area, after, **more):
    s = {"type": type_, "id": id_, "title": title, "kicker": K, "goal": goal, "area": area, "entry": more.pop("entry", area[:2]), "main": True}
    if after: s["after"] = after
    s.update(more); tasks.append(s)


step("talk", "word", "Thirst", "Speak with Jambavan", [1, 3.5, 4.5], "", lines=[
    ["jambavan", "Leave me here, prince. I am old, and I have been thirsty before. See to the young ones.", 5],
    ["angada", "Nobody is left behind. Varuna will send rain.", 4],
    ["hanuman", "He did. It fell all around us, and the ground drank it before we could bend down. The sage's curse is still in this earth.", 7],
    ["angada", "Earth drinks. Stone does not. There was a waterfall on that cliff once.", 5],
    ["hanuman", "Then its stone basins are still there. I will stay with those who cannot walk.", 5]])
step("solve", "root", "The dead river", "Let it rain on the dead root", [4, 26, 8], "word", entry=[0, 20],
     intro="The curse lies on the ground. What still has a root may yet drink.", done={"title": "It was only asleep", "lore": "Now even the weak can get up here."})
step("solve", "first", "Two streams into one", "Fill the lower basin of the fall", [0, 60, 15], "root", entry=[0, 48],
     intro="Rain fills the two upper basins. Their stone is cracked, so neither waits long for the other.", done={"title": "It runs", "lore": "Where the water passes, green comes after it."})
step("fight", "foul", "Those who foul the pool", "Drive the rakshasas from the pool", [0, 77, 10], "first", entry=[0, 72.5], late=True,
     intro="Heavy feet sink deep. Rain on them, and strike hard while the mud holds them.",
     guards=[{"kind": "brute", "at": [-4, 79], "health": 1.3}, {"kind": "brute", "at": [4, 79], "health": 1.3}, {"kind": "warrior", "at": [0, 77]}, {"kind": "warrior", "at": [-7, 76]}, {"kind": "archer", "at": [8, 82]}],
     clear=[[0, 77, 11]], done={"title": "The pool is free", "lore": "They had thrown the bones of their meals into it."})
step("solve", "three", "Three basins, one cloud", "Fill all three basins at the same time", [0, 92, 15], "foul", entry=[0, 87],
     intro="Only one cloud at a time will come. All three basins are cracked, and not equally: look which one leaks fastest.", done={"title": "In the right order", "lore": "The slowest first, the hasty one last."})
step("defend", "hold", "The great basin", "Hold the great basin, and fill it", [0, 109, 11], "three", entry=[0, 102],
     at=[0, 109], what="hut", name="The basin", hp=300, every=30, begin="Call Varuna to the great basin", lost="They have broken the rim. Mend it, and begin again when you are ready",
     intro="Four clouds will fill it. The rakshasas will not stand by and watch.",
     waves=[[["scout", -12, 116], ["scout", 12, 116], ["warrior", 0, 121]], [["warrior", -12, 112], ["warrior", 12, 112], ["archer", 0, 122]], [["brute", 0, 121], ["scout", -13, 108], ["scout", 13, 108], ["warrior", 6, 120]]],
     opens=["r1", "r2", "r3"], clear=[[0, 110, 13]])
step("solve", "fill", "To the brim", "Fill the great basin with rain", [0, 109, 11], "hold", entry=[0, 104])
step("solve", "river", "The river comes home", "Follow the water down to the search party", [2, 9, 9], "fill", entry=[0, 104],
     intro="Over stone, from basin to basin, faster than the ground can drink.", done={"title": "The river comes home", "lore": "The first water in this valley since the sage's grief."})
step("talk", "drink", "They drink", "Speak with Jambavan", [1, 3.5, 5.5], "river", lines=[
    ["jambavan", "I have drunk from the Ganga at her spring, prince. She did not taste like this.", 5],
    ["hanuman", "Listen. Under the water. Do you hear it?", 4],
    ["angada", "Something breathes.", 3],
    ["jambavan", "Something large, and it sleeps. Let us drink quietly.", 5]])
for who, x, z, yaw, tired in (("jambavan", 3.4, 4.8, 220, True), ("hanuman", -1.6, 5.0, 160, False), ("laghu", 6.0, 2.6, 260, True), ("chapala", 5.6, 6.6, 230, True)):
    f = {"who": who, "at": [x, z], "yaw": yaw, "look": "runner"}
    if tired:
        folk += [dict(f, clip="Idle_Hurt", when=["!done:river"]), dict(f, when=["done:river"])]
    else:
        folk.append(f)
for id_, name, x, z in (("fw_bed", "The Dead River", 8, 17), ("fw_foot", "The Foot of the Fall", 9, 47), ("fw_pool", "The Fouled Pool", 12, 74), ("fw_top", "The Head of the Fall", 9, 102)):
    lamps.append({"id": id_, "name": name, "at": [x, z], "wake": [x - 2.1, z]})
for k, x, z, t, s in (("pillar_carved", -7, 24, 0.4, 0.8), ("hero_stone", -9, 48, 3.14, 1.1), ("court_wall_broken", 0, 126, 3.14, 1.0), ("round_ruin", -14, 40, 1.0, 0.8)):
    buildings.append([k, x, z, t, s])

level = {
    "about": "Made by tools/builder_levels/falling_water.py. One of the nine power levels.",
    "format": 1, "name": "The Falling Water", "kicker": "VARUNA, LORD OF THE RAIN",
    "intro": "The search party is dying of thirst in a forest that swallows every drop of rain. Above them stands a cliff where a river once came down.",
    "goal": "Bring the water down to the search party", "chapter": -1, "source": "Side story", "gift": "varuna", "realm": "cursed", "seed": 63,
    "land": {"middle": [0, 58], "half": [34, 80]}, "start": [0, -5],
    "trail": [[0, -6, 0, 30, 9], [0, 30, 0, 52, 11], [0, 52, 0, 100, 19], [0, 100, 0, 122, 15]],
    "sky": {"time": "day", "weather": "clouds", "changes": []},
    "shape": shape, "pieces": pieces, "views": views, "lamps": lamps, "folk": folk, "tasks": tasks, "camps": [], "buildings": buildings,
    "ending": {"page": "The Falling Water", "kicker": "The Falling Water", "says": "From step to step the river comes down the cliff, as it did before the sage's grief. All night they hear it, and beneath it, slow and deep, the breath of something asleep."},
}

if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    to = sys.argv[1] if len(sys.argv) > 1 else here
    with open(os.path.join(to, "my_the_falling_water.json"), "w") as f:
        json.dump(level, f, indent="\t", ensure_ascii=False)
    story = dict(level, chapter=5, number=195, source="Side story: the dry forest is in Valmiki's Ramayana (Kishkindha Kanda 48), the waterfall is our invention")
    del story["about"]
    with open(os.path.join(here, "..", "..", "slice", "levels", "c2_195_falling_water.json"), "w") as f: # the same level in its chapter
        json.dump(story, f, indent=1, ensure_ascii=False)
    print(len(pieces), "pieces")

## Writes "The Chained Sea Beasts" (Saagara, the Ocean): the builder's file, and the same level in its chapter.
##   python3 tools/builder_levels/sea_beasts.py [folder]     (usual: beside this script)
## The sea lies on the side -x: its edge is near x -11, its floor at -7, and the bays are raised to about -4.6.
## Pressed once, the sea leaves the whole bay (slice/bay.gd); pressed again it comes back as one wave.
## Played through by slice/tests/beasts_tests.gd.
import json, os, sys

pieces, views, tasks, lamps, folk, shape, stacks, props = [], [], [], [], [], [], [], []
BED = -7.0


def floor(x0, x1, z, wide, y):
    """Lifts the sea floor to height y, from x0 (far out) to x1 (near the land)."""
    shape.append({"do": "raise", "wide": 3.0, "high": round(y - BED, 2), "way": [[x0, z]]})
    shape.append({"do": "flat", "wide": wide, "high": 0.0, "way": [[x0, z], [x1, z]]})


def bay(id_, z, far, wide, secs, opens=()):
    pieces.append({"kind": "bay", "id": id_, "at": [-12, z], "yaw": 90, "far": far, "wide": wide, "low": -5.5, "secs": secs, "opens": list(opens)})


def beast(id_, x, z, yaw, size, rings, blows, opens):
    pieces.append({"kind": "beast", "id": id_, "at": [x, z], "yaw": yaw, "size": size, "rings": rings, "blows": blows, "opens": [opens]})


def rocks(*spots):
    """High ground: x, z, radius, metres above the sea."""
    stacks.extend([list(s) for s in spots])


# ------------------------------------------------ 1. the first beast, from the side
bay("bay1", 46, 40, 34, 24, ["look"])
floor(-46, -24, 46, 11, -4.6)
beast("b1", -39, 48, 90, 1.0, 2, 2, "first")
rocks((-29, 52, 2.6, 1.2), (-49, 40, 2.6, 1.6))
views.append({"look": "side", "at": [-29, 46], "half": [23, 10], "yaw": 0, "shows": 40, "tilt": 16, "high": 2, "line": False, "follow": False, "cut": False, "secs": 1.4})
# ------------------------------------------------ 2. the beach: they follow him onto the wet sand
bay("bay2", 95, 36, 44, 24)
floor(-38, -24, 95, 14, -4.4)
rocks((-25, 86, 2.8, 1.2), (-28, 101, 3.0, 1.4))
# ------------------------------------------------ 3. two beasts on two heights, seen from above
bay("bay3", 145, 42, 36, 24)
floor(-46, -24, 145, 15, -4.8)
shape.append({"do": "raise", "wide": 3.0, "high": 1.3, "way": [[-29, 135]]})
shape.append({"do": "flat", "wide": 7.5, "high": 0.0, "way": [[-29, 135], [-25, 135]]})
beast("b2", -29, 135, 0, 0.9, 2, 2, "bay")
beast("b3", -45, 153, 160, 1.15, 3, 2, "bay")
rocks((-35, 145, 3.0, 1.3), (-23, 155, 2.6, 1.0), (-49, 144, 2.6, 1.5))
views.append({"look": "above", "at": [-31, 145], "half": [22, 16], "yaw": 0, "shows": 54, "tilt": 72, "high": 0, "line": False, "follow": False, "cut": False, "secs": 1.6})
# ------------------------------------------------ 4. the largest, low behind him
bay("bay4", 195, 50, 44, 17)
floor(-54, -24, 195, 16, -4.6)
beast("b4", -43, 195, 90, 2.0, 4, 4, "great")
rocks((-28, 184, 3.0, 1.3), (-29, 206, 3.0, 1.3), (-56, 184, 3.0, 1.6))
views.append({"look": "behind", "at": [-37, 195], "half": [22, 25], "yaw": 270, "shows": 20, "tilt": 20, "high": 2.4, "line": False, "follow": True, "cut": False, "secs": 1.6})

# ------------------------------------------------ the steps
K = "THE CHAINED SEA BEASTS"


def step(type_, id_, title, goal, area, after, **more):
    s = {"type": type_, "id": id_, "title": title, "kicker": K, "goal": goal, "area": area, "entry": more.pop("entry", area[:2]), "main": True}
    if after: s["after"] = after
    s.update(more); tasks.append(s)


step("talk", "word", "The bridge is torn down", "Speak with Nila", [0, 2, 4], "", lines=[
    ["nila", "Again, my prince. What we built by day lay on the sea floor by morning. Something down there pulls the stones away.", 6],
    ["angada", "The Ocean gave Rama his word that he would bear the bridge.", 5],
    ["nila", "Then he has broken it.", 3],
    ["angada", "No. Somebody is forcing his hand. I will ask him to step aside, and see what lies beneath.", 6]])
step("solve", "look", "What lies beneath", "Ask the sea to draw back", [-4, 46, 12], "word", entry=[-2, 42],
     intro="Saagara will empty the whole bay for you, but not for long.", done={"title": "The floor of the sea", "lore": "A timingila, one of the great fish the old books tell of. It lies in chains."})
step("solve", "first", "The first beast", "Break its rings, then call the wave from high ground", [-20, 46, 26], "look", entry=[-6, 46],
     intro="While the sea is away, break both rings. A freed beast still needs the wave to leave.", done={"title": "It swims", "lore": "It was never the bridge's enemy. They dragged its chains, and the stones came with them."})
step("fight", "wave", "Those who hold the chains", "Defeat the rakshasas on the beach", [-2, 96, 14], "first", entry=[-1, 78], late=True,
     intro="There are many, and they will follow you anywhere. Even onto the sea floor.",
     guards=[{"kind": "warrior", "at": [-4, 92], "health": 1.4}, {"kind": "warrior", "at": [1, 95], "health": 1.4}, {"kind": "brute", "at": [-3, 100], "health": 1.5}, {"kind": "scout", "at": [-7, 97]}, {"kind": "scout", "at": [3, 101]}, {"kind": "brute", "at": [2, 105], "health": 1.5}],
     clear=[[-2, 96, 14]], done={"title": "The beach is quiet", "lore": "The Ocean does not forget who chained his children."})
step("solve", "bay", "Two in one bay", "Free both beasts", [-16, 145, 26], "wave", entry=[-4, 145],
     intro="One lies near, one far and deep. Choose which comes first, and where you will stand when the wave returns.", done={"title": "Both are gone", "lore": "Far out, two backs rise side by side."})
step("fight", "keepers", "The last guard", "Defeat the keepers of the great chain", [0, 192, 12], "bay", entry=[0, 174], late=True,
     guards=[{"kind": "sorcerer", "at": [1, 200]}, {"kind": "brute", "at": [-3, 192], "health": 1.3}, {"kind": "archer", "at": [4, 196]}, {"kind": "warrior", "at": [-1, 188]}, {"kind": "warrior", "at": [-5, 197]}], clear=[[0, 192, 12]])
step("solve", "great", "The largest of them", "Break the four rings and call the wave", [-20, 195, 34], "keepers", entry=[-5, 195],
     intro="Four rings, and the sea will not wait so long. What you have broken stays broken: go back up, and ask again.", done={"title": "The wave lifts it", "lore": "Seven elephants could stand upon its back."})
step("talk", "thanks", "One chain more", "Speak with Nila", [-1, 216, 5], "great", lines=[
    ["nila", "I saw it leap, my prince. As large as a temple! Tonight the stones will stay where we lay them.", 6],
    ["angada", "Not all of them. One chain still runs out from here, thicker than the rest, to where the bridge ends.", 6],
    ["nila", "What do they hold with a chain like that?", 3],
    ["angada", "The one the others were afraid of.", 4]])
folk += [{"who": "nila", "at": [-2, 3.4], "yaw": 200, "look": "runner"}, {"who": "nila", "at": [-2, 217.5], "yaw": 200, "look": "runner", "when": ["done:great"]}]
folk[0]["when"] = ["!done:look"]
for id_, name, x, z in (("sb_shore", "The Beach of the First Chain", 7, 36), ("sb_wave", "The Long Beach", 7, 76), ("sb_bay", "The Two Rocks", 7, 126), ("sb_great", "The Great Chain", 7, 172)):
    lamps.append({"id": id_, "name": name, "at": [x, z], "wake": [x - 2.1, z]})

level = {
    "about": "Made by tools/builder_levels/sea_beasts.py. One of the nine power levels.",
    "format": 1, "name": "The Chained Sea Beasts", "kicker": "SAAGARA, THE OCEAN",
    "intro": "Every night the sea tears down what the vanaras build by day. Angada goes to see what is hidden beneath it.",
    "goal": "Free the beasts of the Ocean", "chapter": -1, "source": "Side story", "gift": "ocean", "realm": "shore", "seed": 81,
    "land": {"middle": [10, 108], "half": [30, 124]}, "start": [0, -4],
    "trail": [[0, -6, 0, 220, 6], [-8, 46, 0, 46, 5], [-8, 145, 0, 145, 5], [-8, 195, 0, 195, 5]],
    "sky": {"time": "morning", "weather": "clear", "changes": []},
    "shape": shape, "stacks": stacks, "pieces": pieces, "views": views, "lamps": lamps, "folk": folk, "tasks": tasks, "camps": [], "buildings": [],
    "ending": {"page": "The Ocean Keeps His Word", "kicker": "The Chained Sea Beasts", "says": "Four great backs turn towards the open sea. Behind them the water lies still upon the stones, and for the first time the bridge does not tremble."},
}

if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    to = sys.argv[1] if len(sys.argv) > 1 else here
    with open(os.path.join(to, "my_the_chained_sea_beasts.json"), "w") as f:
        json.dump(level, f, indent="\t", ensure_ascii=False)
    story = dict(level, chapter=8, number=57, source="Side story: the timingilas are in the old books, their chains are our invention")
    del story["about"]
    with open(os.path.join(here, "..", "..", "slice", "levels", "c4_57_sea_beasts.json"), "w") as f: # the same level in its chapter
        json.dump(story, f, indent=1, ensure_ascii=False)
    print(len(pieces), "pieces")

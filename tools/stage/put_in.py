"""Puts a scene that was changed into its level and leaves everything else of the level alone. Use this, not the level's own
recipe: fights, lamps and keys were added to many finished levels afterwards, and the recipe throws them out again.

    python3 tools/stage/put_in.py rw_last_2 spear ch10_lakshmana         from slice/stories/scenes/ch10_lakshmana.json
    python3 tools/stage/put_in.py rw_hanumans_leap road_end /tmp/x.json  from another copy of the level (one the recipe has just written)
    "end" as the step: the level's epilogue."""
import json, os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../slice/")


def step(d, name):
    return d["epilogue"] if name == "end" else next(m for m in d["tasks"] if m.get("id") == name)


level, name, source = sys.argv[1:4]
path = ROOT + "levels/%s.json" % level
text = open(path).read()
d = json.loads(text)
new = json.load(open(source if source.endswith(".json") else ROOT + "stories/scenes/%s.json" % source))
if "tasks" in new:
    new = step(new, name)
old = step(d, name)
for k in ["cast", "shots", "even", "floor", "set", "clears"]:
    if k in new:
        old[k] = new[k]
    elif k in ["cast", "shots"]:
        sys.exit("no %s in %s" % (k, source))
if "\n\t" in text[:9]: # two hands wrote the levels, each in its own way: only what changed shall show
    sys.path.insert(0, os.path.join(ROOT, "../tools/levels"))
    from kit import dump
    dump(path, d)
else:
    json.dump(d, open(path, "w"), ensure_ascii=False, indent=1 if "\n" in text[:9] else None)
print(level, name, len(new["shots"]), "pictures")

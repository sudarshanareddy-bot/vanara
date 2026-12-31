"""What the reworked levels of chapters 1 and 2 share: kit.Level with mountains, camera areas, extras, and words to people.

    python3 tools/levels/rework/two_doors.py      writes slice/levels/rw_two_doors.json and its story

Each level is a file of its own beside this one. Plans: /mnt/project-files/rework/plans-ch1-2.md"""
import math, os, sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import kit
from kit import shot, r1, PEOPLE  # noqa: F401  (for the level files)

HALF = math.sqrt(0.5)


class Level(kit.Level):
    def __init__(s, id, chapter, name, way, **k):
        super().__init__("rw_" + id, k.pop("number"), chapter, name, way, **k)
        s.d["about"] = "Written by tools/levels/rework/%s.py; change it there." % id
        s.d["scatter_hills"] = False
        s.d.update({"mounts": [], "climbs": [], "views": [], "extras": [], "pieces": []})

    def mount(s, at, wide, high, to=None, flat=4, step=6.0, **k):
        s.d["mounts"].append({"at": list(at), "wide": wide, "high": high, "flat": flat, "step": step, **({"to": list(to)} if to else {}), **k})

    def climb(s, *way, bank=2.5, path=True, trail=None):
        """way: (x, z, height, half width). path: it is drawn on the ground too."""
        s.d["climbs"].append({"way": [list(p) for p in way], "bank": bank})
        for a, b in zip(way, way[1:]) if path else ():
            s.d["trail"].append([a[0], a[1], b[0], b[1], trail or min(a[3], b[3], 3.2)])

    def view(s, look, at, half, yaw=45, **k):
        if look in ("behind", "above"):  # the game fills in only the side views by itself
            k = {**{"line": False, "cut": False}, **({"tilt": 18, "high": 2, "follow": True, "shows": 16} if look == "behind" else {"high": 0}), **k}
        s.d["views"].append({"look": look, "at": [r1(at[0]), r1(at[1])], "half": list(half), "yaw": yaw, **k})

    def extra(s, do, id="", at=(0, 0), **k):
        q = {"do": do, "id": id, "at": [r1(at[0]), r1(at[1])], **k}
        s.d["extras"].append(q)
        return q

    def side(s, type, id, title, at, goal, r=6, offer=None, asks="", reward="", gives=None, bag=None, heals=0, mark=True, when=None, **k):
        """A side goal (slice/side.gd): offered at `offer`, small under the main goal, may be left undone, gives something."""
        side = {"offer": [r1(q) for q in (offer or at)], "asks": asks, "reward": reward, **({"gives": gives} if gives else {}), **({"bag": bag} if bag else {}), **({"heals": heals} if heals else {}), **({} if mark else {"mark": False}), **({"when": when} if when else {})}
        k = {"area": [r1(at[0]), r1(at[1]), r], "entry": [r1(at[0]), r1(at[1])], **k}
        s.keep.append(side["offer"] + [2.5])
        return s.step(type, id, title, 0, goal, main=False, after="", side=side, **k)

    def says(s, id, who, i, lines, **k):
        """A talk as the script has it: "vali: words" a line."""
        return s.talk(id, who, i, [tuple(x.strip() for x in l.split(":", 1)) for l in lines.strip().split("\n") if l.strip()], **k)

    def done(s):
        s.write()
        print(s.id, len(s.d.get("tasks", [])), "steps,", len(s.d.get("extras", [])), "extras")
        path = os.path.join(kit.ROOT, "stories", "cards.json")
        import json
        book = json.load(open(path))
        for k, c in s.cards.items():
            if k not in book["order"]:
                book["order"].append(k)
            book["cards"][k] = c
        if s.cards:
            kit.dump(path, book)


def screen(mid):
    """Places as the usual picture shows them: right and up from a middle, in metres."""
    return lambda u, v: (round(mid[0] + (v - u) * HALF, 2), round(mid[1] + (v + u) * HALF, 2))

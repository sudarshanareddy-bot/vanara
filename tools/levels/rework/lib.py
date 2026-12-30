"""What the reworked levels of chapter 9 share. Run a level's own file: python3 tools/levels/rework/<level>.py"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import kit
from kit import Level, shot  # noqa

PARTS = os.path.join(HERE, "parts")


def part(name):
    return json.load(open(os.path.join(PARTS, name + ".json")))


def flag(L, id, opens=(), at=(0, 0), up=0.0, **k):
    L.d.setdefault("extras", []).append({"do": "flag", "id": id, "at": list(at), "opens": list(opens), "up": up, **k})


def extra(L, do, id, **k):
    L.d.setdefault("extras", []).append({"do": do, "id": id, **k})


def white_city(L, wide=5.6):
    """Slabs of pale marble under the streets of Lanka."""
    L.city(wide)
    L.d["land_look"] = {"paved": 2.0, "grass": 0.0, "slab": [0.80, 0.74, 0.66]}


def whiten(L):
    """The dark houses and halls of the old Lanka become white stone and gold."""
    for b in L.d["buildings"]:
        b[0] = {"lanka_wall": "wl_wall", "lanka_hall": "wl_hall", "palace_tower": "lanka_tower", "lanka_house_a": "wl_house_a", "lanka_house_b": "wl_house_b", "lanka_house_c": "wl_house_c"}.get(b[0], b[0])


def done(L):
    L.d["chapter"] = 9
    L.d["kicker"] = "CHAPTER NINE"
    L.write()
    print(L.id, len(L.d["tasks"]), "steps,", len(L.d.get("extras", [])), "extras")

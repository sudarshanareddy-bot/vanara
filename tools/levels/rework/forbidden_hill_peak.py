"""The two scenes that close The Forbidden Hill, "The golden bundle" and "The arrow", joined into one and set on the peak.
Their words and pictures are in slice/stories/scenes/*.json (change them there, then run forbidden_hill.py again).
Middle of the clearing: AT, 72 m up. Turned by 90 degrees: the scenes' +x is the world's -z (Kishkindha in the valley), their -z is
the world's -x, where the seven sala trees stand on a ridge (extra "sala", grove.gd) with the hillside behind them."""
import json
import os

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "slice", "stories", "scenes")
AT = [34.0, 264.5]


def world(x, z):
    """A place of the scene on the land."""
    return [round(AT[0] + z, 2), round(AT[1] - x, 2)]


TREES = [["k_peepal", *world(4.5, -9 - 4 * i), [11.0, 10.2, 11.4, 10.6, 11.2, 10.4, 11.6][i], 40 * i] for i in range(7)]
THINGS = [["bones", *world(-1.9, -2.9), 180, 0.9], ["hiding_rock", *world(0.4, 5.2), 90, 1, 1.6, 0.5, 1.2]]


def _open(name):
    with open(os.path.join(HERE, name + ".json")) as f:
        return json.load(f)


def _joined():
    a, b = _open("golden_bundle"), _open("the_arrow")
    cast = dict(a["cast"])
    first = b["shots"][0]
    first["do"] = first.get("do", {})
    for who, c in b["cast"].items():
        if who.startswith("t") and who[1:].isdigit():
            continue  # the level's own trees
        if who not in cast:
            cast[who] = {**c, "hidden": True}
            if c.get("hidden"):
                continue
            first["do"][who] = {"show": True, **first["do"].get(who, {})}
        elif who not in ("hide",):
            at = c["at"]
            now = {"from": [at[0], 0, at[1]], "clip": c.get("clip", "Idle"), "blend": 0, "show": True, "eyes": None, "hands": {}}
            if "face" in c:
                now["face"] = c["face"] if isinstance(c["face"], str) else [c["face"][0], 0, c["face"][1]]
            if c.get("bow"):
                now["armed"] = True
            first["do"][who] = {**now, **first["do"].get(who, {})}
    first["do"]["hide"] = {"show": True, "from": [0.4, 0, 5.2]}
    for who in ("bundle", "cloth"):
        first["do"][who] = {"in_hands": None, "show": False}
    return {"at": AT, "turn": 90, "cast": cast, "shots": a["shots"] + b["shots"]}


EPILOGUE = _joined()

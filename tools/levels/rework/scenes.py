"""Puts a scene of slice/stories/scenes/ into a level: scene("rite_uncle", at=[2, 190], turn=0, id=..., after=...) is a step of
type "scene"; the same without a step's keys is an epilogue. Write the scenes first (tools/stage/ch<n>.py)."""
import json, os

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "slice", "stories", "scenes")


def scene(name, at, turn=0, **step):
    s = json.load(open(os.path.join(HERE, name + ".json")))
    s.pop("about", None)
    s.update({"at": at, "turn": turn})
    return {**({"type": "scene"} if step else {}), **step, **s}

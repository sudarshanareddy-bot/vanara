"""The scenes of chapter 3, words from /mnt/project-files/script/new/chapter-3.md. Each function gives cast and shots
(slice/theatre/scene.gd). Places: [x, up, z] from the scene's middle, +z where the scene is turned to."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from kit import shot


def grandfather(top):
    """On the old gate. top: how high its beam lies above the ground. +z: over the valley, to the hill of the cave."""
    t = top
    cast = {"angada": {"look": "runner", "at": [0, t, 0], "face": [0, 20], "holds": "mace", "clip": "Mace_Low"}}
    return cast, [
        shot(5.2, [-2.6, t + 2.9, -6.4], [0.3, t + 1.5, 4], to=[-2.0, t + 2.5, -5.2], fov=44, speaker="angada", says=("Angada", "You're the king of the gods, and he was your son!"), do={"angada": {"clip": "Talk_Loud", "eyes": None}}),
        shot(5.2, [1.5, t + 1.35, 2.9], [0, t + 1.62, 0], to=[1.2, t + 1.35, 2.5], fov=36, speaker="angada", says=("Angada", "You must have seen it! Why didn't you do anything?"), do={"angada": {"clip": "Talk_Ask"}}),
        shot(3.6, [4.5, t + 4.5, -9], [0, t + 2.5, 6], to=[4.0, t + 4.2, -8.4], fov=52, do={"angada": {"clip": "Mace_Low"}}, sky=["evening", "clouds", 0.6]),
        shot(4.6, [-0.9, t + 1.2, -2.6], [0.6, t + 5.5, 9], to=[-0.8, t + 1.15, -2.3], fov=50, says=("Indra", "I saw it, Angada."), fx=[[0.3, "flash", [0, t, 0], 0.16], [3.2, "sound:slam", -15.0, 0.42]]),
        shot(2.6, [0.9, t + 1.6, 2.1], [0, t + 1.62, 0], fov=32, speaker="angada", says=("Angada", "And?"), do={"angada": {"clip": "Hear_1"}}),
        shot(4.8, [6.5, t + 1.5, -5.5], [0, t + 3.6, 5], to=[5.8, t + 1.5, -5.0], fov=50, says=("Indra", "He was my son, and he had done wrong."), fx=[[0.3, "flash", [0, t, 0], 0.13], [3.6, "sound:slam", -16.0, 0.40]]),
        shot(7.2, [1.25, t + 1.45, 2.5], [0, t + 1.6, 0], to=[1.0, t + 1.5, 2.1], fov=34, says=("Indra", "I could not stop it, and I could not look away. It has been raining ever since."), do={"angada": {"clip": "Hear_2"}}, sky=["evening", "monsoon", 2.5], fx=[[5.6, "sound:slam", -16.0, 0.38]]),
        shot(7.0, [-6.0, t + 3.0, -7.0], [0, t + 1.6, 6], to=[-5.0, t + 2.7, -6.2], fov=48, says=("Indra", "You carried three children out of the water tonight, when you had something else on your mind."), do={"angada": {"clip": "Mace_Low"}}, fx=[[0.3, "flash", [0, t, 0], 0.12]]),
        shot(4.2, [0.8, t + 0.9, -2.2], [0.1, t + 5.0, 8], fov=50, says=("Indra", "For that I give you this. Lift it up."), fx=[[0.3, "flash", [0, t, 0], 0.12]]),
        shot(6.0, [2.3, t + 1.1, 3.2], [0, t + 1.6, 0], fov=40, asks=["s_gift", "Lift up the mace"], do={"angada": {"clip": "Mace_Low"}}),
        shot(6.4, [2.6, t + 0.7, 3.6], [0, t + 2.1, 0], to=[2.2, t + 0.7, 3.0], fov=44, do={"angada": {"clip": "Charge_Held", "blend": 0.5}}, fx=[[1.1, "strike", ["angada", -0.35, 2.7, 0.0], 0.8], [1.1, "flash", [0, t, 0], 0.55], [1.15, "held_bolt", "angada"], [5.2, "sound:slam", -12.0, 0.34]]),
        shot(4.4, [-1.3, t + 1.5, 2.4], [0, t + 1.7, 0], fov=36, speaker="angada", says=("Angada", "You don't know what I'm going to do with it.")),
        shot(7.0, [-4.2, t + 2.4, -6.4], [0.5, t + 2.2, 8], to=[-3.6, t + 2.2, -5.4], fov=46, says=("Indra", "I know where you are taking it. Go up there, and see if you still want to."), do={"angada": {"clip": "Charge_Lower"}}, fx=[[0.3, "flash", [0, t, 0], 0.12], [6.0, "sound:slam", -17.0, 0.36]]),
    ]


def gate_falls():
    """In the gate house, beside the bronze heart (0, 0, 0). The iron gate stands at (26, 0, 3) and looks to -z."""
    cast = {"angada": {"look": "runner", "at": [0.2, -1.7], "face": [0, 0], "holds": "mace", "clip": "Charge_Held"}}
    return cast, [
        shot(3.4, [1.9, 0.9, -3.4], [0.1, 1.9, -1.0], to=[1.7, 0.9, -3.0], fov=44, speaker="angada", says=("Angada", "Grandfather! Now!"), do={"angada": {"clip": "Charge_Held"}}, fx=[[0.0, "held_bolt", "angada"], [2.6, "bolt_out"], [2.6, "flash", [0, 0, 0], 0.7], [2.7, "sound:slam", -2.0, 0.4]]),
        shot(3.6, [19.0, -1.0, -24.0], [26.5, 8.0, 3.0], to=[20.0, -1.0, -21.5], fov=60, sky=["evening", "thunder", 0.5], fx=[[0.2, "strike", [22.0, 14.0, 3.0], 1.0], [0.8, "strike", [31.0, 14.0, 3.0], 1.0], [0.2, "flash", [0, 0, 0], 0.6]]),
        shot(5.2, [13.5, 4.5, -15.0], [27.0, 1.5, 1.0], to=[13.0, 5.5, -17.5], fov=58),
        shot(4.6, [-22.0, 13.0, -60.0], [6.5, 14.5, -47.0], to=[-20.0, 13.4, -60.5], fov=50, fx=[[0.2, "sound:bell", -3.0, 0.72], [0.9, "sound:bell", -4.0, 0.84], [1.6, "sound:bell", -3.0, 0.72], [2.3, "sound:bell", -5.0, 0.96], [3.0, "sound:bell", -4.0, 0.84]]),
    ]


# The other scenes are staged in tools/stage/ch3.py.
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../stage"))
import ch3


def cave():
    return ch3.lifted("ch3_cave")


def grass():
    return ch3.lifted("ch3_grass")


def blankets():
    return ch3.lifted("ch3_blankets")


def mace_roof():
    return ch3.lifted("ch3_roof")


def dam(t):
    return ch3.lifted("ch3_dam", t)


if __name__ == "__main__":  # for tools/stage/look.sh and watch.sh, on a bare floor
    import json
    from kit import players
    for name, (cast, shots) in {"ch3_grandfather": grandfather(0), "ch3_gate": gate_falls()}.items():
        json.dump({"about": "Chapter 3, from tools/levels/rework/ch3_scenes.py", "at": [0, 0], "turn": 0, "cast": players(cast), "shots": shots}, open(os.path.join(ch3.OUT, name + ".json"), "w"), ensure_ascii=False)

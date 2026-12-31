"""The scenes of The Palace of Maya (script chapter 6, from "The golden apple"). Places are the level's own x, z
(turn 0); run again after a change: python3 tools/stage/ch6_maya.py, then tools/levels/rework/rw_c2_27_maya.py."""
import json, os
from stage import Stage, on, over, two, raw, OUT, NAMES

NAMES.update({"svayamprabha": "Svayamprabha", "surya": "Surya"})


def save(s, x, z):
    s.save()
    p = os.path.join(OUT, s.name + ".json")
    d = json.load(open(p))
    d["uv"], d["turn"] = [x, z], 0
    json.dump(d, open(p, "w"), ensure_ascii=False, indent=0)


I, T1, T2, ASK = {"clip": "Idle"}, {"clip": "Talk_1"}, {"clip": "Talk_2"}, {"clip": "Talk_Ask"}

s = Stage("maya_golden_apple", "Chapter 6, 'The golden apple': the fore-garden before the golden wall (the wall at z +4, looking at them).", {
    "nila": ("runner", -2.6, 2.6, (-2.6, 9)), "chapala": (None, -1.2, 1.5, "nila"), "jambavan": (None, 3.2, 0.6, (5.5, 0.5)),
    "dvivida": ("runner", 1.0, 2.4, (1.0, 9)), "mainda": ("runner", 2.4, -1.6, "dvivida"), "angada": (None, 0, -1.8, (0, 9))})
s.shot(5.0, raw([-0.6, 2.4, -6.2], [0.4, 1.4, 2.0], to=[-0.4, 2.3, -5.6]), None, {"dvivida": {"walk": (1.0, 3.3), "over": 2.2}, "mainda": {"clip": "Talk_3"}}, fov=48)
s.shot(3.8, over("chapala", "nila", 1), ("nila", "There's a man over there who won't get out of my way."), {"nila": T1})
s.shot(2.8, over("nila", "chapala", -1), ("chapala", "That's a mirror, Nila."), {"chapala": T2, "nila": {"clip": "Idle", "face": "chapala"}})
s.shot(2.8, on("nila", 20, 1.9), ("nila", "I know that now."), {"nila": {"clip": "Bow_Head"}, "chapala": I})
s.shot(4.4, on("jambavan", -25, 2.2), ("jambavan", "Nobody touch the fruit."), {"jambavan": {"clip": "Talk_2", "face": "angada"}, "angada": {"face": "jambavan"}})
save(s, 24, 44)

s = Stage("maya_the_table", "Chapter 6, 'The woman who asks for nothing': Svayamprabha's long table, lying along z from -2.5 to 2.5, 1.3 wide.", {
    "svayamprabha": ("lady", 0, -3.5, (0, 0)), "hanuman": (None, 1.6, -1.4, (0, -1.4)), "mainda": ("runner", 1.6, 0.6, (0, 0.6)),
    "laghu_lame": (None, -1.6, -0.9, (0, -0.9)), "angada": (None, -1.6, 1.9, (0, 1.9))})
s.shot(5.0, on("svayamprabha", 12, 2.6), ("svayamprabha", "Sit down and eat. You can tell me who you are afterwards."), {"svayamprabha": {"clip": "Give"}}, fov=40)
s.shot(5.0, raw([3.6, 1.9, 3.6], [0, 0.9, -0.6], to=[3.3, 1.8, 3.3]), None, {"svayamprabha": I, "mainda": {"clip": "Loll_Sleep"}, "hanuman": {"clip": "Sit_Eat"}, "angada": {"clip": "Sit_Eat"}, "laghu_lame": {"clip": "Sit_Eat"}}, fov=46)
s.shot(3.2, on("svayamprabha", -15, 2.2), ("svayamprabha", "Now. Who are you?"), {"svayamprabha": ASK, "hanuman": {"clip": "Sit"}, "angada": {"clip": "Sit"}, "laghu_lame": {"clip": "Sit"}})
s.shot(6.6, on("hanuman", 25, 2.2), ("hanuman", "We are looking for Sita, the wife of Rama. Ravana took her from their house in the forest."), {"hanuman": {"face": "svayamprabha"}})
s.shot(5.4, on("hanuman", -20, 2.4), ("hanuman", "We were dying of thirst, Mother. You have saved our lives."), None)
s.shot(5.2, over("angada", "svayamprabha", 1, apart=30), ("svayamprabha", "And you, at the end of the table? You haven't said anything."), {"svayamprabha": {"clip": "Talk_1", "face": "angada"}}, fov=40)
s.shot(6.4, on("angada", -22, 2.0), ("angada", "My name's Angada. My father was king of the vanaras. He's dead."), {"svayamprabha": I})
s.shot(4.4, on("svayamprabha", 18, 2.0), ("svayamprabha", "And the rest?"), None)
s.shot(3.0, on("angada", 24, 2.0), ("angada", "That's all."), {"angada": {"eyes": [0, 0.8, 1.9]}})
s.shot(4.0, raw([1.9, 1.5, 0.4], [-1.6, 0.8, 0.5]), None, {"svayamprabha": {"eyes": "laghu_lame"}}, fov=40)
s.shot(6.4, on("svayamprabha", -12, 2.3), ("svayamprabha", "Then stay until you've remembered it. There's no hurry in this place."), {"svayamprabha": {"clip": "Talk_2", "eyes": "angada"}})
save(s, 19, 55.5)

s = Stage("maya_no_hurry", "Chapter 6, 'No hurry': Angada in the grass under the tree at [0, 0]; the great door with its bar at [20.3, -4.5], looking to -x.", {
    "angada": (None, 0, 0, (4, -2), {"clip": "Loll"}), "hanuman": (None, 5.0, -3.4, "angada"),
    "laghu_lame": (None, 10.0, -4.5, (20, -4.5), {"hidden": True})})
s.shot(4.6, raw([-2.6, 1.3, -2.8], [0.6, 0.7, 0.0], to=[-2.4, 1.3, -2.6]), ("hanuman", "We ought to leave soon."), {"hanuman": {"walk": (1.9, -1.2), "over": 3.2}}, fov=44)
s.shot(2.6, on("angada", 20, 2.0, up=-0.5), ("angada", "Tomorrow."), {"angada": {"clip": "Loll_Talk"}})
s.shot(3.2, on("hanuman", -20, 2.0), ("hanuman", "You said that yesterday."), {"hanuman": {"clip": "Talk_1", "face": "angada"}, "angada": {"clip": "Loll"}})
s.shot(7.4, on("angada", -18, 2.1, up=-0.5), ("angada", "Did I? They're tired, Hanuman. Look at them. Let them have one more day."), {"angada": {"clip": "Loll_Talk"}, "hanuman": I})
s.shot(7.0, raw([12.0, 1.5, -1.6], [16.0, 1.0, -4.5], to=[12.6, 1.5, -1.9]), None, {"hanuman": {"show": False}, "angada": {"clip": "Loll_Sleep"}, "laghu_lame": {"show": True, "walk": (19.4, -4.5), "speed": 0.8, "then": "Haul"}}, fov=42)
s.shot(4.4, raw([15.6, 1.5, -2.4], [19.4, 1.0, -4.5]), ("angada", "What are you doing?"), {"angada": {"at": (17.3, -3.6), "clip": "Idle", "face": "laghu_lame"}}, fov=40)
s.shot(2.8, on("laghu_lame", 30, 1.8), ("laghu_lame", "I'm going on."), {"laghu_lame": {"clip": "Idle", "face": "angada"}})
s.shot(2.6, on("angada", -25, 2.0), ("angada", "On your own?"), {"angada": ASK})
s.shot(8.4, on("laghu_lame", 22, 1.7), ("laghu_lame", "She looked at me. When he was carrying her away, she looked right at me, and then she threw her things down."), {"laghu_lame": T1, "angada": I})
s.shot(6.8, on("laghu_lame", -24, 1.9), ("laghu_lame", "She thought I'd tell somebody. I can't just sit here and eat."), {"laghu_lame": {"clip": "Haul", "face": (20.3, -4.5)}})
s.shot(4.6, on("angada", 16, 1.8), ("angada", "How long have we been here?"), {"angada": {"clip": "Bow_Head"}})
s.shot(7.0, over("angada", "laghu_lame", 1, apart=28), ("laghu_lame", "I don't know. There's no night here. I've run out of cord."), {"laghu_lame": {"clip": "Idle", "face": "angada"}, "angada": I})
s.shot(5.0, raw([16.2, 1.7, -6.6], [19.6, 1.1, -4.3]), None, {"angada": {"walk": (19.5, -3.5), "over": 2.4, "then": "Haul"}, "laghu_lame": {"clip": "Haul", "face": (20.3, -4.5)}}, fov=42)
s.shot(4.6, on("angada", -30, 2.4), ("angada", "Everybody up! We're leaving!"), {"angada": {"clip": "Talk_2", "face": (0, -3.5)}})
save(s, 16.5, 60.5)

s = Stage("maya_guardian", "Chapter 6, 'The golden guardian': the forecourt of the temple; the golden statue at [0, 0], the tunnel at -x.", {
    "guardian": ("runner", 0, 0, (-9, 0), {"who": "r_guardian", "size": 1.5}), "angada": (None, -5.0, 0.4, "guardian", {"holds": "mace"}), "svayamprabha": ("lady", -6.2, -1.6, "guardian")})
s.shot(4.4, raw([-8.6, 1.9, 2.6], [0, 2.4, 0], to=[-8.2, 1.9, 2.4]), None, {"guardian": {"eyes": "angada"}}, fov=44)
s.shot(9.6, on("svayamprabha", 20, 2.2), ("svayamprabha", "I was afraid of this. Nobody who comes in here is supposed to leave. That was Maya's law, and he left somebody to keep it."), {"svayamprabha": {"clip": "Talk_1", "face": "angada"}})
s.shot(3.0, on("angada", -22, 2.0), ("angada", "How does it fight?"), {"angada": {"clip": "Talk_Ask", "face": "svayamprabha"}, "svayamprabha": I})
s.shot(6.6, on("svayamprabha", -16, 2.1), ("svayamprabha", "Exactly as you do. It has been watching you since you came."), {"svayamprabha": T2, "angada": {"clip": "Idle", "face": "guardian"}})
s.shot(4.0, raw([-7.4, 1.4, -2.2], [-1.0, 2.2, 0.1]), None, {"angada": {"clip": "Idle"}, "guardian": {"clip": "Idle"}, "svayamprabha": {"show": False}}, fov=46)
save(s, 74, 56)

s = Stage("maya_close_your_eyes", "Chapter 6, the guardian's fall and 'Close your eyes': the forecourt; the guardian lies at [0, 0].", {
    "guardian": ("runner", 0, 0, (0, -9), {"who": "angada", "size": 1.5, "fallen": 1}), "angada": (None, -1.6, 0.6, "guardian", {"holds": "mace"}),
    "laghu_lame": (None, -9.0, 4.0, "angada"), "svayamprabha": ("lady", -5.4, -2.2, "angada"), "hanuman": (None, -7.6, -2.6, "svayamprabha"), "jambavan": (None, -8.4, -0.8, "svayamprabha"),
    "nila": "runner", "mainda": "runner", "chapala": "chapala"})
s.shot(5.0, raw([1.7, 1.35, -2.3], [-1.0, 1.15, 0.5], to=[1.5, 1.35, -2.0]), None, {"angada": {"clip": "Bow_Head", "eyes": "guardian"}}, fov=40)
s.shot(4.6, raw([-5.0, 1.7, 3.6], [-2.4, 1.5, 0.6]), None, {"angada": {"walk": (-3.2, 0.6), "over": 1.8, "clip": "Back", "face": "guardian"}}, fov=42)
s.shot(3.6, on("laghu_lame", 15, 2.0), None, {"laghu_lame": {"eyes": "angada"}})
s.shot(9.4, on("svayamprabha", 15, 2.3), ("svayamprabha", "Nobody can walk out of here with open eyes. Put your hands over them, all of you, and don't look until I tell you."), {"svayamprabha": T1, "angada": {"clip": "Idle", "face": "svayamprabha"}})
s.shot(8.0, on("angada", -20, 2.0), ("surya", "You can put it down now. I am outside. I have been waiting for you."), {"svayamprabha": I}, fx=[[0.3, "god:home", [-3.2, 1.3, 0.6], 1, "surya"]])
s.shot(4.0, on("angada", 20, 2.2), None, {"angada": {"clip": "Cover_Eyes", "armed": False}, "hanuman": {"clip": "Cover_Eyes"}, "jambavan": {"clip": "Cover_Eyes"}})
# the screen is black: feet, one stick, wind, and the sea
s.shot(8.6, on("angada", 20, 2.2), ("svayamprabha", "I wish you well, all of you. And you at the end of the table: don't wait too long with the rest."), None, black=True, fx=[[t, "sound:step", -14.0, 0.9] for t in (0.4, 0.9, 1.5, 2.0, 2.6, 3.2)] + [[4.6, "sound:wind", -6.0, 1.0], [5.6, "sound:splash", -12.0, 0.6], [7.6, "sound:splash", -9.0, 0.5]])
# the shore (+z is the sea): they stand in the light, and it has no other side; Nila runs into the waves
HERE = lambda x, z, f: {"at": (x, z), "face": f, "clip": "Idle", "eyes": None, "show": True}
s.shot(7.0, raw([-2.6, 2.3, -5.4], [0.6, 1.3, 6.0], to=[-2.2, 2.0, -4.6]), None, {"svayamprabha": {"show": False}, "guardian": {"show": False}, "angada": {**HERE(0.2, 0.0, (0.4, 60)), "clip": "Eyes_Free", "blend": 0}, "hanuman": HERE(1.9, 0.9, (1.9, 60)),
       "jambavan": HERE(-1.5, -0.6, (-1.5, 60)), "laghu_lame": HERE(-0.7, 1.3, (-0.7, 60)), "mainda": HERE(3.4, 0.2, (3.4, 60)), "chapala": HERE(-2.9, 1.6, (-2.9, 60)),
       "nila": {"show": True, "at": (1.0, 2.2), "walk": (2.2, 8.6), "speed": 2.6, "soft": [0.3, 0.6], "clip": "Jog_Fwd", "wait": 1.6}}, [(3.2, "mainda", {"clip": "Cheer"}), (3.8, "chapala", {"clip": "Cheer"}), (4.6, "angada", {"armed": True})], fov=50, heads=[], set="open_shore",
       fx=[[0.3, "sound:splash", -10.0, 0.5], [3.7, "sound:splash", -6.0, 0.8], [3.8, "splash", [2.2, 0, 8.4], 1.0]])
# only Jambavan has turned round
s.shot(8.0, raw([0.5, 1.75, 2.3], [-1.5, 1.95, -1.4], to=[0.35, 1.75, 2.0]), [(3.0, "jambavan", "Angada. Those trees weren't in flower when we went in.")], {"jambavan": {"face": (-7.0, -4.0), "eyes": [-4, 4.0, -10], "clip": "Idle"}, "angada": {"at": (4.0, 3.0)}, "hanuman": {"show": False}, "laghu_lame": {"show": False}, "chapala": {"show": False}},
       [(1.8, "jambavan", {"face": (3.0, 2.6), "eyes": "angada", "clip": "Idle", "turns": 2.4})], fov=44, heads=["jambavan"])
# he looks where the old bear looks, the sea behind him; the cheering has stopped
s.shot(6.4, raw([-1.3, 1.85, -2.0], [0.2, 1.80, 0.0], to=[-1.1, 1.85, -1.75]), [(2.8, "angada", "The month is over.")], {"angada": {"at": (0.2, 0.0), "face": (0.4, 60)}, "jambavan": {"show": False}, "laghu_lame": {"show": True, "at": (1.6, 2.6), "face": "angada", "eyes": "angada"}, "mainda": {"at": (3.6, 3.6), "face": (-2, -6), "clip": "Idle"}, "nila": {"at": (2.4, 6.6), "face": (-2, -6), "clip": "Idle"}},
       [(0.3, "angada", {"face": (-3.5, -7.0), "turns": 2.2, "eyes": [-3, 3.5, -10]}), (4.4, "angada", {"eyes": [-1.5, 0.3, -2.5], "gaze": 1.0, "mood": 0.6})], fov=34, heads=["angada"])
save(s, 74, 56)

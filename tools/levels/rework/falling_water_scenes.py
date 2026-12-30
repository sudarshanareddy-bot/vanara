"""Writes the three scenes of The Falling Water (slice/stories/scenes/fw_*.json). The words are those of the script, chapter 5.
Movements: slice/anim/water_stagings.gd. How a scene is written: slice/theatre/scene.gd.  Run by falling_water.py."""
import json, os
OUT = os.path.join(os.path.dirname(__file__), "../../../slice/stories/scenes/")


LIFT, BACK = 0.0, 1.0  # the cameras of a whole scene: so much higher, so much farther from what they look at


def shot(secs, frm, at, to=None, till=None, fov=36, who=None, says=None, do=None, cues=None, fx=None, **k):
    to, till = to or frm, till or at
    away = lambda c, a: [round(a[0] + (c[0] - a[0]) * BACK, 3), round(a[1] + (c[1] - a[1]) * BACK + LIFT, 3), round(a[2] + (c[2] - a[2]) * BACK, 3)]
    frm, to = away(frm, at), away(to, till)
    at, till = [at[0], round(at[1] + LIFT, 3), at[2]], [till[0], round(till[1] + LIFT, 3), till[2]]
    s = {"secs": secs, "from": frm, "to": to or frm, "at": at, "till": till or at, "fov": fov, **k}
    if who:
        s["speaker"] = who.lower()
        if says:
            s["says"] = [who, says]
    for n, v in (("do", do), ("cues", cues), ("fx", fx)):
        if v:
            s[n] = v
    return s


def held(who, x=0.0, up=0.0, z=0.0, side="R"):  # the skin in somebody's hand
    return {"go": [who, "DEF-hand." + side, x, up, z], "over": 0.01, "ease": False}


def write(name, about, scene):
    json.dump({"about": about, **scene}, open(OUT + name + ".json", "w"), indent=1, ensure_ascii=False)
    return scene


# ---------------------------------------------------------------- the foot of the dry fall, morning, everybody in the shade
LIFT, BACK = 0.24, 1.35
drinks_last = write("fw_drinks_last", "Chapter 5, The Falling Water: A leader drinks last", {
    "at": [0, 28.5], "turn": 0,
    "cast": {
        "angada": {"look": "runner", "at": [-0.1, 0.0], "face": "hanuman"},
        "laghu": {"look": "runner", "at": [1.0, -0.7], "face": "angada"},
        "chapala": {"look": "chapala", "at": [-1.75, 0.9], "face": "hanuman"},
        "hanuman": {"look": "hanuman", "at": [0.75, 1.55], "face": "chapala"},
        "jambavan": {"look": "jambavan", "at": [-3.9, 0.9], "face": [0, -1.2], "clip": "Sit"},
        "rock": {"look": "prop:stone", "at": [-4.75, 2.0], "size": 2.2},
        "skin": {"look": "prop:skin", "at": [0.0, 1.0, 1.2]}},
    "shots": [
        shot(4.6, [1.9, 1.7, -5.2], [-0.9, 0.9, 1.0], to=[1.5, 1.6, -4.7], fov=40, do={
            "skin": held("chapala", 0.02, -0.02, 0.05),
            "chapala": {"from": [-0.75, 0, 1.45], "face": "hanuman", "clip": "Give_Out", "blend": 0.0}, "hanuman": {"clip": "Hear_1", "blend": 0.0},
            "angada": {"face": "hanuman", "clip": "Idle"}, "laghu": {"face": "hanuman", "clip": "Hear_1"}, "jambavan": {"clip": "Sit"}},
             cues=[[0.9, "hanuman", {"clip": "Take_Out", "blend": 0.25}], [2.0, "skin", held("hanuman", 0.0, -0.02, 0.05)], [2.1, "hanuman", {"clip": "Drink", "blend": 0.3}], [2.2, "chapala", {"clip": "Give_Back"}]]),
        shot(6.0, [-1.25, 1.45, -1.7], [-0.05, 1.33, 0.0], to=[-1.1, 1.45, -1.5], fov=34, do={
            "chapala": {"from": [-1.75, 0, 0.9], "face": "angada", "clip": "Idle"}, "hanuman": {"clip": "Idle", "blend": 0.0},
            "skin": held("angada", 0.05, 0.0, 0.05), "angada": {"face": [0.0, -3.0], "clip": "Skin_Look", "blend": 0.0}, "laghu": {"face": "angada", "clip": "Idle"}},
             cues=[[3.0, "angada", {"face": "laghu", "turns": 3.0}], [4.3, "angada", {"clip": "Skin_Give", "blend": 0.3}], [5.0, "laghu", {"clip": "Take_Out", "blend": 0.3}]]),
        shot(3.6, [-0.75, 1.25, -1.45], [0.62, 1.12, -0.5], to=[-0.68, 1.25, -1.35], fov=34, who="Laghu", says="You haven't had any.", do={
            "angada": {"from": [-0.1, 0, 0.0], "face": "laghu", "clip": "Skin_Give", "blend": 0.0, "pose": ["Skin_Give", 1.6, 5.0]}, "skin": held("laghu", 0.03, -0.02, 0.05),
            "laghu": {"from": [0.78, 0, -0.55], "face": "angada", "clip": "Skin_Ask", "blend": 0.0}}),
        shot(3.4, [0.72, 1.2, -1.55], [-0.05, 1.42, 0.0], to=[0.68, 1.22, -1.45], fov=34, who="Angada", says="I had mine this morning.", do={
            "angada": {"face": "laghu", "clip": "Idle", "blend": 0.0, "pose": []}}),
        shot(5.6, [0.6, 1.5, -1.9], [-1.65, 1.3, 0.85], to=[0.7, 1.45, -2.0], till=[-1.2, 1.15, 0.7], fov=36, do={
            "laghu": {"clip": "Drink", "from": [1.3, 0, -0.5], "face": [2.0, 1.0], "blend": 0.0}, "skin": {"show": False},
            "angada": {"from": [-0.1, 0, 0.0], "face": "chapala", "clip": "Idle", "blend": 0.0}, "chapala": {"face": "angada", "clip": "Sees_It", "blend": 0.0}},
             cues=[[1.9, "chapala", {"go": [-2.45, 0, 1.25], "over": 1.4, "steps": True, "clip": "Walk", "then": "Idle", "face": "angada", "turns": 2.0}],
                   [2.7, "angada", {"go": [-1.45, 0, 0.75], "over": 1.6, "steps": True, "clip": "Walk", "then": "Idle", "face": [-1.45, 6.0], "turns": 2.5}],
                   [4.3, "angada", {"face": [-0.6, -3.0], "turns": 4.0, "clip": "Sit_Down"}]]),
        shot(5.4, [-2.35, 1.05, -1.75], [-3.85, 0.72, 0.85], to=[-2.45, 1.0, -1.55], fov=34, who="Jambavan", says="Leave me here if you like. I'm old, and I'm comfortable, and I've been thirsty before.", do={
            "jambavan": {"clip": "Sit_Talk", "blend": 0.0}, "angada": {"from": [-1.45, 0, 0.75], "face": [-1.2, -3.0], "clip": "Sit", "blend": 0.0}, "chapala": {"from": [-2.45, 0, 1.6], "face": "jambavan", "clip": "Idle", "blend": 0.0}},
             cues=[[4.0, "says", "Jambavan", "In the great drought we"]]),
        shot(3.4, [-3.1, 0.95, -0.95], [-1.45, 0.78, 0.7], to=[-3.0, 0.95, -0.85], fov=32, who="Angada", says="I'm not leaving anybody here.", do={
            "angada": {"face": "jambavan", "clip": "Sit_Talk", "blend": 0.0}, "jambavan": {"clip": "Sit_Hear"}}),
        shot(5.6, [-0.15, 1.35, -0.75], [0.6, 1.45, 1.5], to=[-0.1, 1.35, -0.6], fov=34, who="Hanuman", says="The rain fell all around us, and the ground had swallowed it before we could bend down.", do={
            "hanuman": {"face": "angada", "clip": "Talk_2", "blend": 0.0}, "laghu": {"from": [2.3, 0, -0.6], "face": "hanuman", "clip": "Idle", "blend": 0.0}}),
        shot(3.6, [-0.1, 1.35, -0.6], [0.6, 1.5, 1.5], to=[-0.05, 1.35, -0.5], fov=29, who="Hanuman", says="It needs to run over stone.", ease=False, do={
            "hanuman": {"clip": "Talk_1", "blend": 0.0}}),
        shot(5.6, [-2.5, 0.75, -2.6], [-1.0, 1.6, 1.0], to=[-2.5, 0.75, -2.9], till=[0.6, 5.6, 9.0], fov=44, do={
            "angada": {"from": [-1.1, 0, 0.3], "face": [0.0, 12.0], "clip": "Look_Up", "blend": 0.0}, "chapala": {"clip": "Idle"}})]})

# ---------------------------------------------------------------- the first full basin; its water stands at -0.15
A = [-0.42, 0, -2.45]
L = [0.42, 0, -2.45]
SAT = [1.25, -0.2, -2.75]
IN = [1.25, 0.1, -2.75]
wall = [0.5, 1.15, -6.6]
push = lambda t: [t, "angada", {"clip": "Push_Soft", "blend": 0.12}]
over = lambda t, clip="Topple": [t, "laghu", {"clip": clip, "blend": 0.06, "go": SAT, "over": 0.85, "ease": True}]
LIFT, BACK = 0.12, 1.3
stand_still = write("fw_stand_still", "Chapter 5, The Falling Water: Stand still. The next level turns on it", {
    "at": [0, 50.5], "turn": 0,
    "cast": {
        "angada": {"look": "runner", "at": [-1.6, 0.4], "face": "laghu"},
        "laghu": {"look": "runner", "at": [0.7, -2.6], "face": [0, 0], "clip": "Splash_About"}},
    "shots": [
        shot(6.0, [-2.9, 1.5, 0.9], [0.25, 0.6, -2.4], to=[-2.6, 1.4, 0.6], fov=36, who="Laghu", do={
            "laghu": {"from": [0.7, 0, -2.6], "face": [-1.6, 0.4], "clip": "Splash_About", "blend": 0.0}, "angada": {"from": [-0.7, 0, 0.55], "face": "laghu", "clip": "Idle", "blend": 0.0}},
             cues=[[1.9, "laghu", {"clip": "Talk_1", "face": "angada"}], [2.0, "says", "Laghu", "Chapala says that your father could stand so still that nobody could push him over."]],
             fx=[[0.35, "splash", [0.5, -0.1, -2.3], 0.5], [1.75, "splash", [0.9, -0.1, -2.3], 0.6]]),
        shot(2.8, [-0.9, 1.35, -0.65], [0.62, 0.85, -2.5], fov=32, who="Laghu", says="Can you do that?", do={
            "angada": {"from": [-1.5, 0, -0.1], "face": "laghu"}, "laghu": {"from": [0.6, 0, -2.5], "face": "angada", "clip": "Talk_Ask", "blend": 0.0}}),
        shot(4.8, [2.4, 1.05, -0.2], [-0.25, 0.75, -2.35], to=[2.25, 1.0, -0.4], fov=36, who="Angada", do={
            "angada": {"from": [-1.55, 0, -0.75], "go": A, "face": [6, -2.45], "over": 1.9, "steps": True, "clip": "Walk", "then": "Idle", "blend": 0.0}, "laghu": {"from": [1.0, 0, -2.75], "face": "angada", "clip": "Idle", "blend": 0.0}},
             cues=[[2.1, "angada", {"face": "laghu", "clip": "Still_Set"}], [3.7, "says", "Angada", "Try."]],
             fx=[[1.0, "splash", [-0.75, -0.12, -1.9], 0.25], [1.6, "splash", A[:1] + [-0.12] + A[2:], 0.3], [3.0, "rings", A[:1] + [-0.14] + A[2:], 0.9]]),
        shot(3.6, [0.35, 0.95, -5.3], [0.0, 0.72, -2.45], to=[0.3, 0.95, -5.0], fov=34, do={
            "angada": {"from": A, "face": [6, -2.45], "clip": "Still", "blend": 0.0}, "laghu": {"from": [0.50, 0, -2.45], "face": "angada", "clip": "Shove", "blend": 0.0}},
             cues=[[0.6, "angada", {"clip": "Still_Hit", "blend": 0.05}]],
             fx=[[1.0, "splash", [0.95, -0.12, -2.45], 0.25], [1.45, "splash", [0.95, -0.12, -2.55], 0.25], [1.9, "splash", [0.95, -0.12, -2.4], 0.3]]),
        shot(4.2, [2.6, 0.95, -5.4], [0.35, 0.6, -2.5], to=[2.4, 0.95, -5.1], fov=40, do={
            "laghu": {"from": [2.35, 0, -1.9], "face": "angada", "go": [0.44, 0, -2.45], "over": 0.75, "wait": 0.3, "clip": "Jog_Fwd", "steps": True, "soft": [0.15, 0], "blend": 0.0}, "angada": {"clip": "Still", "blend": 0.0}},
             cues=[[1.05, "angada", {"clip": "Still_Hit", "blend": 0.05}], [1.05, "laghu", {"clip": "Bounce", "blend": 0.06, "go": SAT, "over": 0.62, "ease": False}]],
             fx=[[0.7, "splash", [1.6, -0.12, -2.1], 0.3], [1.65, "splash", IN, 1.6], [2.2, "rings", [1.25, -0.13, -2.75], 1.4]]),
        shot(5.4, [1.95, 1.15, -4.0], [-0.35, 1.12, -2.4], to=[1.85, 1.15, -3.85], fov=34, who="Angada", says="Now you. Put your feet apart. Bend your knees a bit.", do={
            "angada": {"from": A, "face": "laghu", "clip": "Teach", "blend": 0.0}, "laghu": {"from": [0.62, 0, -2.5], "face": "angada", "clip": "Stance_Set", "blend": 0.0}}),
        shot(4.2, [1.35, 1.0, -1.25], [-0.35, 1.22, -2.45], to=[1.3, 1.0, -1.35], fov=32, who="Angada", says="And don't look at my hands, look at me.", do={
            "angada": {"clip": "Teach_Eyes", "blend": 0.0}, "laghu": {"clip": "Stance", "blend": 0.0}}),
        shot(2.3, [0.45, 0.95, -5.2], [0.25, 0.62, -2.5], fov=36, do={
            "angada": {"from": A, "face": [6, -2.45], "clip": "Push_Rest", "blend": 0.0}, "laghu": {"from": [0.40, 0, -2.45], "face": "angada", "clip": "Stance", "blend": 0.0}},
             cues=[push(0.15), over(0.72)], fx=[[1.55, "splash", IN, 1.4]]),
        shot(1.9, [-1.35, 1.35, -1.1], [0.6, 0.55, -2.5], fov=38, do={
            "angada": {"clip": "Push_Rest", "blend": 0.0}, "laghu": {"from": [0.40, 0, -2.45], "face": "angada", "clip": "Stance", "blend": 0.0}},
             cues=[push(0.0), over(0.55, "Topple_2")], fx=[[1.35, "splash", IN, 1.3]]),
        shot(1.7, [2.6, 0.75, -4.2], [0.6, 0.5, -2.5], fov=38, do={
            "angada": {"clip": "Push_Rest", "blend": 0.0}, "laghu": {"from": [0.40, 0, -2.45], "face": "angada", "clip": "Stance", "blend": 0.0}},
             cues=[push(0.0), over(0.55)], fx=[[1.35, "splash", IN, 1.5]]),
        shot(4.2, [0.55, 0.95, -5.1], [0.15, 0.70, -2.45], to=[0.5, 0.9, -4.5], fov=34, do={
            "angada": {"clip": "Push_Rest", "blend": 0.0}, "laghu": {"from": [0.42, 0, -2.45], "face": "angada", "clip": "Stance", "blend": 0.0}},
             cues=[push(0.5), [1.07, "laghu", {"clip": "Stands", "blend": 0.06}]], fx=[[1.8, "rings", [0.42, -0.13, -2.45], 0.8]]),
        shot(3.4, [-1.0, 1.25, -1.3], [0.45, 0.88, -2.45], to=[-0.9, 1.2, -1.45], fov=32, who="Laghu", says="I'm standing! Did you see that?", do={
            "angada": {"clip": "Idle", "face": "laghu", "blend": 0.0}, "laghu": {"from": [0.55, 0, -2.45], "face": "angada", "clip": "Cheer", "blend": 0.0}},
             fx=[[0.7, "splash", [0.6, -0.1, -2.45], 0.4]]),
        shot(6.0, [1.35, 0.95, -1.15], [-0.38, 0.92, -2.42], to=[1.25, 0.97, -1.25], fov=32, who="Angada", says="I saw it. My father used to say that if somebody can move you, you've already lost.", do={
            "angada": {"from": A, "face": "laghu", "clip": "Hall_Wait", "blend": 0.0}, "laghu": {"from": [0.62, 0, -2.45], "clip": "Idle", "blend": 0.0}}),
        shot(2.4, [-1.05, 1.3, -1.45], [0.58, 0.88, -2.45], fov=28, who="Laghu", says="Always?", do={"laghu": {"clip": "Talk_Ask", "blend": 0.0}}),
        shot(6.4, [1.05, 0.98, -1.15], [-0.38, 0.94, -2.42], to=[0.8, 1.0, -1.35], fov=30, who="Angada", do={
            "angada": {"clip": "Closes", "blend": 0.0}, "laghu": {"clip": "Idle", "blend": 0.0}}, cues=[[3.4, "says", "Angada", "That's what he used to say."]]),
        shot(4.4, [3.2, 1.75, 1.9], [-0.1, 0.8, -2.0], to=[3.5, 1.9, 2.3], fov=38, who="Angada", says="Come on, we've got two more basins to fill.", do={
            "angada": {"from": A, "face": [-0.9, 5.0], "go": [-1.0, 0, 0.6], "over": 3.2, "wait": 0.9, "steps": True, "clip": "Walk", "then": "Idle", "blend": 0.0},
            "laghu": {"from": [0.62, 0, -2.45], "face": "angada", "go": [0.1, 0, -0.5], "over": 2.0, "wait": 2.0, "steps": True, "clip": "Walk", "then": "Idle", "blend": 0.0}})]})

# ---------------------------------------------------------------- the pool at the foot, everything green, evening
LIFT, BACK = 0.12, 1.25
they_drink = write("fw_they_drink", "Chapter 5, The Falling Water: They drink", {
    "at": [0, 36.4], "turn": 0,
    "cast": {
        "angada": {"look": "runner", "at": [-0.4, 0.6], "face": [0, 5]},
        "laghu": {"look": "runner", "at": [2.2, -4.0], "face": [0, 5]},
        "chapala": {"look": "chapala", "at": [-2.6, -4.5], "face": [0, 5]},
        "hanuman": {"look": "hanuman", "at": [1.2, -5.0], "face": [0, 5]},
        "jambavan": {"look": "jambavan", "at": [-1.0, -6.0], "face": [0, 5]}},
    "shots": [
        shot(5.2, [4.2, 1.3, 1.2], [-0.2, 0.55, 2.6], to=[3.9, 1.3, 0.8], fov=44, do={
            "laghu": {"from": [1.6, 0, -3.4], "go": [0.9, 0, 3.7], "over": 2.0, "steps": True, "soft": [0, 0.4], "clip": "Jog_Fwd", "then": "Splash_About", "blend": 0.0, "face": [0.9, 9]},
            "chapala": {"from": [-2.4, 0, -4.4], "go": [-1.5, 0, 3.3], "over": 2.7, "steps": True, "soft": [0, 0.4], "clip": "Jog_Fwd", "then": "Drink", "blend": 0.0, "face": [-1.2, 9]},
            "hanuman": {"from": [2.4, 0, -4.4], "go": [2.1, 0, 3.3], "over": 3.4, "steps": True, "soft": [0, 0.5], "clip": "Jog_Fwd", "then": "Drink", "blend": 0.0, "face": [1.8, 9]},
            "jambavan": {"from": [-0.6, 0, -2.6], "go": [-1.3, 0, 4.0], "over": 5.0, "steps": True, "soft": [0, 0.5], "clip": "Walk", "then": "Idle", "blend": 0.0, "face": [0, 9]},
            "angada": {"from": [-3.4, 0, -0.6], "face": [0, 4], "clip": "Idle", "blend": 0.0}},
             fx=[[1.35, "splash", [1.1, -0.1, 2.0], 0.9], [1.7, "splash", [1.0, -0.1, 3.0], 1.2], [2.3, "splash", [-1.6, -0.1, 2.3], 0.8], [2.9, "splash", [2.1, -0.1, 2.6], 0.9], [3.4, "splash", [0.9, 0.0, 3.6], 0.7]]),
        shot(5.8, [1.5, 0.75, 0.3], [-1.15, 0.3, 4.4], to=[1.3, 0.72, 0.6], fov=36, who="Jambavan", do={
            "jambavan": {"from": [-1.3, 0, 4.7], "face": [0.6, 0.5], "clip": "Sit_Down", "blend": 0.0}, "laghu": {"from": [1.9, 0, 4.4], "face": [0.4, 3.0], "clip": "Splash_About", "blend": 0.0},
            "chapala": {"from": [-2.7, 0, 3.2], "face": [-0.4, 3], "clip": "Drink"}, "hanuman": {"from": [2.8, 0, 3.0], "clip": "Idle"}},
             cues=[[2.6, "says", "Jambavan", "I take back everything I've said about this place."]], fx=[[1.2, "splash", [-1.2, -0.1, 4.5], 1.1]]),
        shot(3.6, [1.0, 1.0, -0.3], [-2.0, 0.95, 1.75], fov=34, who="Chapala", says="You can have some now, you know.", do={
            "chapala": {"from": [-2.0, 0, 2.5], "face": "angada", "clip": "Talk_2", "blend": 0.0}, "angada": {"from": [-1.8, 0, 0.85], "face": "chapala", "clip": "Idle", "blend": 0.0}, "jambavan": {"clip": "Sit", "blend": 0.0}}),
        shot(5.8, [0.9, 0.5, 0.9], [-0.95, 0.38, 2.1], to=[0.75, 0.5, 1.0], fov=36, do={
            "angada": {"from": [-0.95, 0, 2.1], "face": [0.5, 3.6], "clip": "Drink", "blend": 0.0}, "chapala": {"from": [-2.3, 0, 4.4], "face": "angada", "clip": "Idle", "blend": 0.0}},
             fx=[[1.15, "rings", [-0.65, -0.17, 2.5], 0.7], [2.2, "rings", [-0.6, -0.17, 2.6], 0.5]]),
        shot(4.6, [0.4, 0.75, 0.6], [2.0, 0.72, 3.0], to=[0.55, 0.75, 0.8], fov=34, do={
            "hanuman": {"from": [2.0, 0, 3.0], "face": [0.4, 0.8], "clip": "Hush", "blend": 0.0}, "laghu": {"from": [1.0, 0, 4.2], "face": "hanuman", "clip": "Idle", "blend": 0.0}, "angada": {"face": "hanuman", "clip": "Idle", "blend": 0.0}}),
        shot(5.0, [1.9, 0.55, 1.1], [0.2, -0.15, 3.4], to=[1.7, 0.5, 1.4], fov=36, do={
            "hanuman": {"from": [2.7, 0, 3.4], "clip": "Idle"}, "laghu": {"from": [0.9, 0, 4.5], "face": [0.4, 3.0], "clip": "Idle", "blend": 0.0}},
             fx=[[0.5, "rings", [0.4, -0.16, 3.2], 2.6], [0.5, "quake", [0.4, 0, 3.2], 0.03], [2.4, "rings", [0.4, -0.16, 3.2], 2.6], [2.4, "quake", [0.4, 0, 3.2], 0.03], [4.3, "rings", [0.4, -0.16, 3.2], 2.6]]),
        shot(3.2, [0.1, 0.6, 1.3], [0.9, 0.15, 3.6], fov=32, who="Laghu", says="What is that?", do={
            "laghu": {"from": [0.9, 0, 3.6], "face": [0.0, 2.0], "clip": "Talk_Ask", "blend": 0.0}, "angada": {"from": [-1.7, 0, 2.2], "face": "hanuman"}}, fx=[[1.6, "rings", [0.4, -0.16, 3.2], 2.6]]),
        shot(6.0, [0.35, 0.7, 0.9], [2.0, 0.75, 3.0], to=[0.6, 0.72, 1.25], fov=32, who="Hanuman", do={
            "hanuman": {"from": [2.0, 0, 3.0], "face": [0.2, 0.9], "clip": "Hush", "blend": 0.0, "pose": ["Hush", 2.0, 8.0]}}, cues=[[2.0, "says", "Hanuman", "Something is breathing."]],
             fx=[[0.2, "rings", [0.4, -0.16, 3.2], 2.6], [2.1, "rings", [0.4, -0.16, 3.2], 2.6], [4.0, "rings", [0.4, -0.16, 3.2], 2.6]])]})

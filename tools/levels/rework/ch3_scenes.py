"""The scenes of chapter 3, words from /mnt/project-files/script/new/chapter-3.md. Each function gives cast and shots
(slice/theatre/scene.gd). Places: [x, up, z] from the scene's middle, +z where the scene is turned to."""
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


def cave():
    """Rama's cave. +z: out of its mouth. The fire lies at (0, 0.3), the flat stone with the bundle at (-1.75, -1.7).
    Rama is calm from the first picture to the last."""
    seat = [1.75, 0, 0.1]
    cast = {
        "angada": {"look": "runner", "at": [0.3, 13.5], "face": [0, 0], "holds": "mace", "clip": "Charge_Held"},
        "rama": {"look": "prince", "tint": "9db2c8", "at": [-0.3, -1.75], "face": [0, 10], "clip": "Sit"},
        "lakshmana": {"look": "prince", "at": [-2.4, 5.6], "face": [0, 14], "bow": True},
        "blankets": {"look": "prop:sack", "at": [2.7, 9.6], "size": 0.8, "hidden": True},
    }
    R, A, K = "Rama", "Angada", "Lakshmana"
    return cast, [
        shot(5.0, [2.6, 2.1, 16.5], [0, 1.3, 2.0], to=[2.0, 1.9, 14.4], fov=42, do={"angada": {"from": [0.3, 0, 13.6], "face": [0, 0], "go": [0.2, 0, 9.4], "over": 4.6, "steps": True, "clip": "Walk", "then": "Charge_Held"}, "lakshmana": {"from": [-2.4, 0, 5.6], "go": [-0.2, 0, 6.6], "over": 2.4, "steps": True, "clip": "Walk", "then": "Idle", "face": "angada"}}, fx=[[0.05, "held_bolt", "angada"]]),
        shot(4.0, [1.5, 1.7, 9.2], [-0.2, 1.55, 6.6], to=[1.3, 1.7, 8.9], fov=36, speaker="lakshmana", says=(K, "That's near enough. Put it down."), do={"angada": {"from": [0.2, 0, 9.4], "face": "lakshmana", "clip": "Charge_Held"}, "lakshmana": {"from": [-0.2, 0, 6.6], "face": "angada", "clip": "Bow_Draw", "eyes": "angada"}}),
        shot(4.2, [1.7, 1.15, 1.9], [-0.3, 0.95, -1.75], to=[1.5, 1.12, 1.6], fov=36, speaker="rama", says=(R, "Let him come in, Lakshmana."), do={"rama": {"clip": "Sit_Talk", "eyes": "lakshmana"}}),
        shot(4.0, [-1.6, 1.7, 5.0], [0.1, 1.6, 8.6], fov=38, speaker="lakshmana", says=(K, "Look at what he's got in his hand."), do={"lakshmana": {"clip": "Talk_1", "eyes": "rama"}}),
        shot(4.2, [0.9, 1.2, 1.1], [-0.3, 0.95, -1.75], to=[0.75, 1.15, 0.9], fov=32, speaker="rama", says=(R, "I have seen it. Let him in."), do={"rama": {"clip": "Sit_Hear", "eyes": "lakshmana"}}),
        shot(6.4, [-2.6, 1.9, -4.4], [0.5, 1.3, 4.0], to=[-2.4, 1.8, -4.0], fov=46, do={"lakshmana": {"go": [-2.7, 0, 5.4], "over": 2.0, "steps": True, "clip": "Walk", "then": "Idle", "face": "angada"}, "angada": {"from": [0.2, 0, 8.6], "go": [0.5, 0, 2.5], "over": 5.2, "steps": True, "clip": "Walk", "then": "Charge_Held", "face": "rama"}, "rama": {"clip": "Sit", "eyes": "angada"}}),
        shot(3.6, [-0.9, 1.35, -2.6], [0.5, 1.6, 2.5], fov=36, speaker="angada", says=(A, "You knew I was coming."), do={"angada": {"from": [0.5, 0, 2.5], "face": "rama", "clip": "Charge_Held", "eyes": "rama"}}),
        shot(6.0, [1.3, 1.25, 1.5], [-0.3, 0.98, -1.75], to=[1.1, 1.2, 1.2], fov=34, speaker="rama", says=(R, "I heard you on the path. Come in out of the rain, Angada. Sit with me."), do={"rama": {"clip": "Sit_Talk", "eyes": "angada"}}),
        shot(5.0, [-1.7, 1.45, 0.9], [0.5, 1.6, 2.5], to=[-1.5, 1.45, 1.0], fov=36, speaker="angada", says=(A, "I came here with a weapon in my hand, and you offer me a seat?")),
        shot(6.4, [0.75, 1.1, 0.5], [-0.3, 1.0, -1.75], to=[0.6, 1.08, 0.3], fov=30, speaker="rama", says=(R, "You lost your father. You may come to me angry, as often as you need to."), do={"rama": {"clip": "Sit_Talk"}}),
        shot(3.4, [3.6, 1.7, 0.6], [0.0, 1.2, 0.4], to=[3.4, 1.7, 0.6], fov=46, do={"rama": {"clip": "Sit"}}),
        shot(4.6, [-0.7, 1.4, 0.4], [0.5, 1.65, 2.5], fov=32, speaker="angada", says=(A, "If you could go back, would you do it again?")),
        shot(7.4, [1.0, 1.15, 1.0], [-0.3, 1.0, -1.75], to=[0.7, 1.1, 0.5], fov=32, speaker="rama", says=(R, "Yes. He had done a great wrong, and I had given my word."), do={"rama": {"clip": "Sit_Talk"}}, cues=[[4.2, "says", R, "But I have not forgotten what it cost you."]]),
        shot(3.8, [-1.5, 1.45, 1.1], [0.5, 1.62, 2.5], fov=34, speaker="angada", says=(A, "You could at least say you're sorry.")),
        shot(7.6, [0.7, 1.08, 0.4], [-0.3, 1.0, -1.75], to=[0.5, 1.06, 0.1], fov=30, speaker="rama", says=(R, "I am sorry for your grief, with all my heart."), do={"rama": {"clip": "Sit_Talk"}}, cues=[[4.0, "says", R, "I would not lie to you about the rest."]]),
        shot(6.0, [-3.3, 1.5, 3.2], [0.4, 1.1, 0.3], to=[-3.1, 1.5, 3.0], fov=44, asks=["s_interact", "Sit down"], do={"rama": {"clip": "Sit"}}),
        shot(6.6, [-2.9, 1.35, 2.6], [0.7, 0.95, 0.4], to=[-2.6, 1.25, 2.2], fov=42, do={"angada": {"clip": "Charge_Lower"}}, fx=[[0.9, "bolt_out"]], cues=[[2.7, "angada", {"go": [1.75, 0, 0.35], "over": 1.6, "steps": True, "clip": "Walk", "then": "Idle"}], [4.5, "angada", {"face": "rama", "clip": "Sit_Down"}]]),
        shot(4.4, [0.4, 0.95, 1.1], [-1.75, 0.45, -1.7], to=[0.0, 0.9, 0.6], fov=30, do={"angada": {"from": seat, "face": [-0.6, -1.0], "clip": "Sit"}}),
        shot(3.2, [-0.5, 1.05, 1.9], [1.75, 0.95, 0.1], fov=34, speaker="angada", says=(A, "That's hers."), do={"angada": {"clip": "Sit_Hear", "eyes": [-1.75, 0.4, -1.7]}}),
        shot(6.4, [1.1, 1.05, 0.9], [-0.3, 1.0, -1.75], to=[0.95, 1.02, 0.6], fov=32, speaker="rama", says=(R, "Yes. I listen to this rain, and I wonder whether she has a roof over her head."), do={"rama": {"clip": "Sit_Talk", "eyes": [-1.75, 0.4, -1.7]}}),
        shot(5.6, [-1.9, 1.2, 2.5], [0.9, 0.85, -0.5], to=[-1.8, 1.15, 2.3], fov=42, speaker="angada", says=(A, "These are for you. They're blankets. My uncle sent them."), do={"blankets": {"show": True, "from": [1.45, 0, -0.85]}, "angada": {"clip": "Sit_Talk", "eyes": "rama"}, "rama": {"eyes": "angada", "clip": "Sit_Hear"}}, cues=[[0.6, "blankets", {"go": [0.65, 0, -1.25], "over": 1.6}]]),
        shot(8.6, [1.2, 1.15, 1.3], [-0.3, 1.0, -1.75], to=[1.0, 1.1, 1.0], fov=34, speaker="rama", says=(R, "Thank you. I saw the lamps in the valley go out this evening, one after another."), do={"rama": {"clip": "Sit_Talk"}}, cues=[[4.8, "says", R, "Then I saw them again, on the high ground. How many people were there?"]]),
        shot(4.2, [-0.4, 1.05, 1.7], [1.75, 0.95, 0.1], fov=34, speaker="angada", says=(A, "Four. An old man and three children."), do={"angada": {"clip": "Sit_Low"}}),
        shot(6.0, [0.7, 1.08, 0.4], [-0.3, 1.0, -1.75], to=[0.5, 1.05, 0.1], fov=30, speaker="rama", says=(R, "Then four people are alive tonight because you stopped on your way to me."), do={"rama": {"clip": "Sit_Talk"}}),
        shot(5.2, [-2.8, 1.6, -3.2], [0.9, 1.2, 4.0], fov=46, do={"rama": {"clip": "Sit", "eyes": "angada"}, "angada": {"clip": "Sit_Up"}}, cues=[[1.5, "angada", {"go": [0.7, 0, 6.2], "over": 3.4, "steps": True, "clip": "Walk", "then": "Idle"}]]),
        shot(4.2, [2.1, 1.65, 4.2], [0.7, 1.6, 6.4], fov=36, speaker="angada", says=(A, "What am I supposed to do now?"), do={"angada": {"from": [0.7, 0, 6.4], "face": "rama", "clip": "Mace_Low", "eyes": "rama"}}),
        shot(7.0, [1.2, 1.2, 1.4], [-0.3, 1.0, -1.75], to=[0.9, 1.12, 0.9], fov=32, speaker="rama", says=(R, "Your father asked me to look after you. I will, however long you are angry with me."), do={"rama": {"clip": "Sit_Talk"}}),
        shot(5.0, [-1.2, 1.9, -0.6], [0.4, 1.3, 9.0], to=[-1.0, 1.85, 0.0], fov=44, do={"angada": {"face": [0, 30], "go": [0.4, 0, 14.5], "over": 5.0, "steps": True, "clip": "Walk"}, "lakshmana": {"from": [-2.7, 0, 5.4], "face": [0, 14], "clip": "Idle"}, "rama": {"clip": "Sit"}}),
        shot(3.8, [-0.7, 1.6, 3.6], [-2.5, 1.5, 4.6], fov=36, speaker="lakshmana", says=(K, "He came here to kill you."), do={"angada": {"show": False}, "lakshmana": {"from": [-2.6, 0, 4.7], "face": "rama", "clip": "Talk_1", "eyes": "rama"}}),
        shot(4.4, [0.9, 1.15, 1.0], [-0.3, 1.0, -1.75], fov=32, speaker="rama", says=(R, "He came here because he is in pain."), do={"rama": {"clip": "Sit_Talk", "eyes": "lakshmana"}}),
        shot(7.6, [3.4, 1.9, 5.2], [-0.8, 1.0, -0.4], to=[3.9, 2.1, 6.4], fov=44, speaker="rama", says=(R, "Give me one of those blankets, and take one yourself."), do={"rama": {"clip": "Sit_Talk"}, "lakshmana": {"go": [-0.2, 0, 0.9], "over": 4.0, "steps": True, "clip": "Walk", "then": "Idle"}}, cues=[[4.0, "says", R, "You have not slept for three nights."]]),
    ]


def mace_roof():
    """On the terrace beside the bell tower. The tower stands 6 m off, at +x and a little to +z."""
    A = "Angada"
    cast = {"angada": {"look": "runner", "at": [0, 0], "face": [6, 5], "holds": "mace", "clip": "Mace_Low"}}
    tower = [6.0, 14.0, 5.0]
    return cast, [
        shot(4.4, [-3.4, 1.0, -3.8], [3.4, 6.5, 3.4], to=[-3.0, 0.9, -3.3], fov=58, do={"angada": {"clip": "Mace_Low"}}, fx=[[1.4, "strike", tower, 0.9], [1.4, "flash", [0, 0, 0], 0.4], [1.5, "sound:bell", -6.0, 0.72]]),
        shot(3.2, [1.7, 1.45, 2.6], [0, 1.6, 0], fov=36, do={"angada": {"clip": "Hear_1", "eyes": tower}}, fx=[[1.7, "flash", [0, 0, 0], 0.3], [1.8, "sound:bell", -9.0, 0.80]]),
        shot(5.0, [2.4, 1.0, 3.3], [0, 1.6, 0], fov=42, asks=["s_gift", "Lift up the mace"], do={"angada": {"clip": "Mace_Low"}}),
        shot(5.4, [2.7, 0.6, 3.7], [0, 2.1, 0], to=[2.2, 0.6, 3.1], fov=46, do={"angada": {"clip": "Charge_Held", "blend": 0.5}}, fx=[[1.0, "strike", ["angada", -0.35, 2.7, 0.0], 1.0], [1.0, "flash", [0, 0, 0], 0.6], [1.05, "held_bolt", "angada"], [1.2, "sound:bell", -8.0, 0.72]]),
        shot(5.6, [-1.2, 1.9, 1.9], [-0.25, 2.1, 0], to=[-1.0, 1.95, 1.7], fov=34, says=("Indra", "It will stay with you now, until you step into the water."), do={"angada": {"clip": "Charge_Held"}}),
        shot(4.6, [-3.0, 2.6, -4.6], [0.5, 1.2, 5], to=[-2.7, 2.5, -4.1], fov=48, says=("Chapala", "It's still in there. Angada, please don't touch anybody."), do={"angada": {"clip": "Charge_Held"}}),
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


def dam(t):
    """The old dam at night. The gap is at (0, 0), the top of the dam lies t above the middle. Angada stands on the bank side (-x),
    Sugriva beyond the hanging stone (+x). Neither sees the other before the lightning."""
    A, U = "Angada", "Sugriva"
    near, far = [-4.1, t, 0], [4.1, t, 0]
    low, top = t - 1.55, t + 0.75
    cast = {
        "angada": {"look": "runner", "at": near, "face": [6, 0], "clip": "Idle"},
        "sugriva": {"at": far, "face": [-6, 0], "clip": "Haul_Hold", "tint": "8f8a80"},
        "stone": {"look": "thing:dam_stone", "at": [0, t + 0.10, 0], "face": [0, 10]},
    }
    hold = {"angada": {"clip": "Haul_Hold"}, "sugriva": {"clip": "Haul_Hold"}}
    both = {"angada": {"clip": "Haul"}, "sugriva": {"clip": "Haul"}}
    gone = {"sugriva": {"show": False}}

    def lift(a, b, secs=1.2, at=0.3):
        return [[at, "stone", {"from": [0, a, 0], "go": [0, b, 0], "over": secs}]]
    sit_a, sit_u = [-1.6, t, -0.62], [1.5, t, -0.62]
    bench = {"angada": {"from": sit_a, "face": [-1.6, -20], "clip": "Bench"}, "sugriva": {"from": sit_u, "face": [1.5, -20], "clip": "Bench"}}
    return cast, [
        shot(5.0, [-9.5, t + 2.6, -9.0], [0.5, t + 0.6, 0], to=[-8.6, t + 2.4, -8.2], fov=50, sky=["night", "rain"], do={**gone, "angada": {"from": [-7.6, t, 0.2], "go": near, "over": 3.4, "steps": True, "clip": "Walk", "then": "Idle", "face": [6, 0]}}),
        shot(5.0, [-6.6, t + 1.7, -2.3], [0, t + 1.5, 0], fov=46, asks=["s_interact", "Pull on the rope"], do={**gone, "angada": {"from": near, "face": [6, 0], "clip": "Haul_Hold"}}),
        shot(3.4, [-6.2, t + 1.5, -2.6], [-1.6, t + 1.5, 0], to=[-6.0, t + 1.5, -2.5], fov=46, speaker="angada", says=(A, "Too heavy."), do={**gone, "angada": {"clip": "Haul_Slip"}}, cues=[[0.5, "stone", {"from": [0, t + 0.10, 0], "go": [0, t + 0.24, 0], "over": 0.7}], [1.45, "stone", {"from": [0, t + 0.24, 0], "go": [0, t + 0.10, 0], "over": 0.25}]], fx=[[1.6, "sound:slam", -9.0, 0.5]]),
        shot(4.2, [-4.9, t + 1.75, -1.5], [0.2, t + 2.3, 0], to=[-4.7, t + 1.75, -1.4], fov=42, do=hold, cues=[[1.5, "stone", {"from": [0, t + 0.10, 0], "go": [0, t + 0.42, 0], "over": 1.1}], [2.6, "stone", {"from": [0, t + 0.42, 0], "go": [0, t + 0.30, 0], "over": 0.5}], [1.3, "sugriva", {"clip": "Haul"}]]),
        shot(4.0, [-2.3, t + 1.65, -1.9], [-4.1, t + 1.55, 0], fov=38, speaker="angada", says=(A, "Is somebody there?"), do=hold),
        shot(5.0, [-7.0, t + 2.0, -3.4], [0, t + 1.7, 0], fov=46, asks=["s_interact", "Pull with the other"], do=hold),
        shot(2.8, [-7.0, t + 2.0, -3.4], [0, t + 1.7, 0], to=[-6.4, t + 2.0, -3.6], fov=46, do=both, cues=lift(t + 0.30, t + 0.62)),
        shot(5.0, [-3.0, t + 0.8, -6.4], [0, t + 1.8, 0], fov=50, asks=["s_interact", "Pull"], do=hold),
        shot(2.8, [-3.0, t + 0.8, -6.4], [0, t + 1.8, 0], to=[-2.6, t + 0.8, -6.4], fov=50, do=both, cues=lift(t + 0.62, t + 0.95)),
        shot(5.0, [-5.4, t + 2.2, 2.6], [0.2, t + 1.6, 0], fov=46, asks=["s_interact", "Once more"], do=hold),
        shot(4.6, [-1.8, t + 0.5, -5.6], [0, t + 0.6, 0], to=[-1.5, t + 0.5, -5.2], fov=52, do=both, cues=[*lift(t + 0.95, t + 1.15), [1.9, "stone", {"from": [0, t + 1.15, 0], "go": [0, low, 0], "over": 1.3}]], fx=[[3.2, "sound:slam", 0.0, 0.38], [3.2, "quake", [0, t, 0], 0.5]]),
        shot(4.6, [-5.6, t + 1.75, 1.3], [4.1, t + 1.5, 0], to=[-5.4, t + 1.75, 1.2], fov=30, do={"stone": {"from": [0, low, 0]}, "angada": {"from": near, "face": [6, 0], "clip": "Idle"}, "sugriva": {"from": far, "face": [-6, 0], "clip": "Idle"}}, fx=[[0.9, "strike", [16.0, t + 9.0, 16.0], 1.0], [0.9, "flash", [0, t, 0], 0.7], [1.7, "flash", [0, t, 0], 0.35]], speaker="angada", says=(A, "It's you.")),
        shot(6.2, [2.2, t + 1.6, -1.6], [4.1, t + 1.6, 0], to=[2.4, t + 1.6, -1.5], fov=36, speaker="sugriva", says=(U, "It's always been this stone that comes loose. I told him it was too small."), do={"sugriva": {"clip": "Talk_1"}}),
        shot(4.6, [-2.3, t + 1.6, -1.6], [-4.1, t + 1.6, 0], fov=36, speaker="angada", says=(A, "Do they know in the palace that you're out here?")),
        shot(6.2, [2.4, t + 1.55, -1.5], [4.1, t + 1.6, 0], to=[2.6, t + 1.55, -1.4], fov=34, speaker="sugriva", says=(U, "They think I'm in bed. A king isn't supposed to stand in the river at night."), do={"sugriva": {"clip": "Talk_2"}}),
        shot(5.4, [-1.0, t + 1.3, -7.2], [0, t + 0.6, 0], to=[-0.6, t + 1.3, -6.6], fov=42, do=bench),
        shot(6.0, [0.1, t + 1.0, -2.7], [1.5, t + 0.75, -0.4], fov=36, speaker="sugriva", says=(U, "Your father and I built this. I was about your age."), do={"sugriva": {"clip": "Bench_Talk"}}),
        shot(7.4, [3.9, t + 0.95, -2.8], [0.2, t + 0.65, -0.5], to=[3.5, t + 0.95, -2.9], fov=38, speaker="sugriva", says=(U, "He carried the stones, and I told him where to put them. He used to say it was the other way round.")),
        shot(4.4, [-0.4, t + 0.9, -2.4], [-1.6, t + 0.75, -0.4], to=[-0.6, t + 0.9, -2.2], fov=30, do={"angada": {"clip": "Bench"}}),
        shot(4.0, [0.2, t + 0.95, -2.5], [1.5, t + 0.75, -0.4], fov=34, speaker="sugriva", says=(U, "Have you eaten today?"), do={"sugriva": {"clip": "Bench"}}),
        shot(4.2, [-6.4, t + 1.5, -2.6], [-1.6, t + 0.9, -0.2], fov=40, speaker="angada", says=(A, "I'm going home."), do={"angada": {"clip": "Bench_Up"}}, cues=[[2.0, "angada", {"from": [-1.9, t, -0.1], "go": [-4.4, t, 0], "over": 2.0, "steps": True, "clip": "Walk", "then": "Idle"}]]),
        shot(5.4, [-6.7, t + 1.55, -1.1], [-4.4, t + 1.55, 0], fov=36, speaker="angada", says=(A, "You should tie that rope twice. It'll slip."), do={"angada": {"from": [-4.4, t, 0], "face": [-20, 0], "clip": "Idle"}}),
        shot(6.4, [-8.6, t + 2.6, -6.4], [0.6, t + 0.5, 0], to=[-9.2, t + 2.9, -7.0], fov=44, do={"angada": {"from": [-4.4, t, 0], "face": [-20, 0], "go": [-9.5, t, 0.3], "over": 4.2, "steps": True, "clip": "Walk"}, "sugriva": {"from": [1.9, t, 0.1], "face": [0, 0], "clip": "Kneel"}}),
    ]

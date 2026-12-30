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


def grass():
    """Sita in the ashoka grove of Lanka, a room of its own (set "ashoka_grove:day"). The great tree is at (0, 0), the gate far at -z.
    She is a prisoner, and she is the one who does not give in: she sits upright, he is the one who walks about."""
    S, V, T = "Sita", "Ravana", "Trijata"
    seat, stop = [1.5, 0, -1.9], [0.55, 0, -4.7]
    cast = {
        "sita": {"at": seat, "face": [0.6, -6], "clip": "Sit_Far"},
        "ravana": {"at": [-1.5, -13.5], "face": [0, 0], "clip": "Idle"},
        "trijata": {"look": "lady", "tint": "8d9079", "size": 0.9, "at": [4.6, 0, -2.6], "face": [1.5, -1.9], "clip": "Idle"},
        "guard": {"look": "lady", "tint": "7c7486", "size": 0.98, "at": [-4.2, 0, -3.4], "face": [0, -8], "clip": "Idle"},
        "dish": {"look": "prop:meal", "at": [2.75, 0, -2.75], "face": [0, 0], "size": 0.8},
    }
    her = dict(fov=32, speaker="sita")
    him = dict(fov=34, speaker="ravana")
    return cast, [
        shot(6.0, [2.0, 2.6, -19.0], [0.0, 3.0, 0.0], to=[1.6, 2.3, -16.0], fov=46),
        shot(4.6, [3.9, 0.75, -4.3], [2.1, 0.5, -2.2], to=[3.7, 0.72, -4.0], fov=34, do={"sita": {"clip": "Sit_Far"}}),
        shot(5.0, [2.6, 1.2, -0.4], [-0.4, 1.5, -9.0], fov=46, do={"ravana": {"from": [-1.5, 0, -13.5], "go": stop, "over": 6.4, "steps": True, "clip": "Walk", "then": "Idle", "face": "sita"}, "guard": {"clip": "Bow_Head"}, "trijata": {"clip": "Bow_Head"}}),
        shot(4.8, [-0.3, 1.55, -2.9], [0.55, 1.85, -4.7], to=[-0.2, 1.55, -3.0], says=(V, "You haven't eaten again. My cooks think it's their fault."), do={"ravana": {"from": stop, "face": "sita", "clip": "Talk_1"}}, **him),
        shot(6.4, [0.1, 0.95, -3.9], [1.35, 0.55, -2.2], to=[0.25, 0.85, -3.6], fov=34, do={"sita": {"clip": "Grass", "face": "ravana"}}),
        shot(2.8, [2.7, 1.1, -2.6], [0.55, 1.7, -4.7], says=(V, "What's that?"), do={"ravana": {"clip": "Hear_1", "eyes": [1.1, 0.0, -2.9]}}, **him),
        shot(4.2, [0.15, 0.95, -3.5], [1.5, 0.85, -1.9], to=[0.25, 0.95, -3.35], says=(S, "That is as close as you may come."), do={"sita": {"clip": "Sit_Firm", "eyes": "ravana"}}, **her),
        shot(6.6, [3.2, 1.0, -0.7], [0.55, 1.6, -4.7], to=[3.0, 1.0, -0.9], fov=42, speaker="ravana", says=(V, "I've got a palace of gold, and I'd give you every room in it."), do={"ravana": {"clip": "Talk_2"}}),
        shot(5.8, [-0.4, 1.6, -3.0], [0.55, 1.85, -4.7], says=(V, "What has he got? A hut, and a bow. He isn't even a king any more."), do={"ravana": {"clip": "Talk_Ask"}}, **him),
        shot(6.4, [0.3, 0.95, -3.3], [1.5, 0.85, -1.9], to=[0.45, 0.95, -3.1], says=(S, "I am his wife. You could give me the whole world, and I would still be his wife."), do={"sita": {"clip": "Sit_Firm", "eyes": "ravana"}}, **her),
        shot(7.6, [-2.6, 1.5, -1.2], [0.9, 1.2, -4.0], to=[-2.3, 1.5, -1.0], fov=44, speaker="ravana", says=(V, "He doesn't know where you are. And if he did, there's an ocean between us."), do={"ravana": {"from": stop, "go": [-1.0, 0, -5.2], "over": 2.6, "steps": True, "clip": "Walk", "then": "Talk_1", "face": "sita"}}, cues=[[4.4, "says", V, "Nobody has ever crossed it with an army."]]),
        shot(5.8, [0.0, 1.0, -3.4], [1.5, 0.88, -1.9], to=[0.2, 0.98, -3.15], says=(S, "You waited until he was away from the house, and then you came for me."), do={"sita": {"clip": "Sit_Firm", "eyes": "ravana"}}, **her),
        shot(5.4, [0.35, 0.98, -3.1], [1.5, 0.9, -1.9], to=[0.5, 0.96, -2.95], fov=28, speaker="sita", says=(S, "You did not dare to meet him. You know what he can do.")),
        shot(3.6, [0.2, 1.5, -3.9], [-1.0, 1.85, -5.2], to=[0.1, 1.5, -4.0], fov=30, do={"ravana": {"from": [-1.0, 0, -5.2], "face": "sita", "clip": "Hear_2"}}),
        shot(6.4, [0.1, 0.95, -3.4], [1.5, 0.86, -1.9], says=(S, "You can still save yourself, and everybody in this city. Take me back to him and ask for his friendship."), do={"sita": {"clip": "Sit_Firm", "eyes": "ravana"}}, cues=[[4.6, "says", S, "He would give it to you."]], **her),
        shot(8.4, [0.6, 1.35, -3.6], [-1.0, 1.8, -5.2], to=[0.3, 1.35, -3.8], says=(V, "I gave you twelve months to think about it, and they're going by."), do={"ravana": {"clip": "Talk_1"}}, cues=[[4.2, "says", V, "When they're over and you still say no, my cooks will cut you up for my breakfast."]], **him),
        shot(5.4, [3.0, 1.0, -0.6], [-0.6, 1.4, -7.5], to=[2.8, 0.95, -0.7], fov=44, do={"ravana": {"from": [-1.0, 0, -5.2], "go": [-1.6, 0, -14.0], "over": 6.0, "steps": True, "clip": "Walk"}, "sita": {"clip": "Sit_Firm", "eyes": "ravana"}}),
        shot(4.4, [0.3, 0.85, -3.6], [1.5, 0.7, -1.9], to=[0.4, 0.8, -3.4], fov=34, do={"sita": {"clip": "Sit_Low"}, "ravana": {"show": False}}),
        shot(7.0, [0.0, 1.05, -4.4], [2.4, 0.75, -2.2], to=[0.2, 1.0, -4.2], fov=42, speaker="trijata", says=(T, "You have to eat something, child. You'll want to be able to walk when he comes."), do={"trijata": {"from": [4.6, 0, -2.6], "go": [3.5, 0, -2.3], "over": 1.4, "steps": True, "clip": "Walk", "then": "Kneel", "face": "sita"}}, cues=[[2.2, "dish", {"from": [2.75, 0, -2.75], "go": [2.15, 0, -2.5], "over": 0.8}]]),
        shot(5.6, [0.6, 0.85, -3.7], [1.7, 0.7, -2.0], to=[0.7, 0.82, -3.5], fov=34, do={"sita": {"clip": "Sit_Hear", "eyes": "trijata"}}, cues=[[2.6, "sita", {"clip": "Sit_Talk", "eyes": [2.15, 0.1, -2.5]}]]),
    ]


def blankets(t):
    """A roof terrace of the palace in the rain, t above the ground: Sugriva stands under the edge of the pavilion, Angada in the rain at the wall."""
    U, A = "Sugriva", "Angada"
    cast = {
        "sugriva": {"at": [-1.0, t, 0.4], "face": [1.4, 0], "clip": "Hold"},
        "angada": {"look": "runner", "at": [1.3, t, -0.2], "face": [9, -2], "clip": "Idle"},
        "bundle": {"look": "prop:sack", "at": [-0.5, t + 0.9, 0.3], "size": 0.55},
        "plate": {"look": "prop:meal", "at": [2.2, t, 1.7], "face": [0, 0], "size": 0.7},
    }
    held = {"in_hands": ["bundle", "both", 0, -0.1, 0.22, 0]}
    return cast, [
        shot(4.6, [3.6, t + 0.55, 3.1], [2.1, t + 0.25, 1.6], to=[3.3, t + 0.6, 2.9], fov=36, do={"sugriva": held}),
        shot(4.0, [2.9, t + 1.55, 1.3], [-1.0, t + 1.6, 0.4], fov=38, speaker="sugriva", says=(U, "You haven't eaten again.")),
        shot(3.0, [2.8, t + 1.5, -1.5], [1.3, t + 1.6, -0.2], fov=36, speaker="angada", says=(A, "You wanted to see me."), do={"angada": {"clip": "Hear_1"}}),
        shot(6.6, [2.3, t + 1.6, -1.0], [-1.0, t + 1.55, 0.4], to=[2.0, t + 1.6, -0.9], fov=36, speaker="sugriva", says=(U, "Yes. Rama and his brother are living in a cave on the hill, and it's getting cold up there."), do={"angada": {"from": [1.3, t, -0.2], "face": "sugriva"}}, cues=[[4.0, "says", U, "I'd like you to take them these."]]),
        shot(3.0, [-2.0, t + 1.6, 1.3], [1.3, t + 1.6, -0.2], fov=34, speaker="angada", says=(A, "You've got servants.")),
        shot(7.0, [1.9, t + 1.55, -1.1], [-1.0, t + 1.6, 0.4], to=[1.6, t + 1.55, -1.0], fov=34, speaker="sugriva", says=(U, "I do. But your father asked him to be good to you, and you've never spoken to him."), cues=[[4.4, "says", U, "I thought you might want to."]]),
        shot(5.0, [-2.8, t + 2.0, -2.4], [4.0, t + 1.6, 1.4], to=[-2.6, t + 2.0, -2.2], fov=44, do={"angada": {"from": [1.3, t, -0.2], "face": [12, 5], "clip": "Hear_2"}}),
        shot(4.2, [0.2, t + 1.6, -2.6], [0.1, t + 1.3, 0.1], fov=40, speaker="angada", says=(A, "I'll go now."), do={"angada": {"from": [0.1, t, 0.1], "face": "sugriva", "clip": "Take"}, "sugriva": {"clip": "Give", "in_hands": None}}, cues=[[0.0, "bundle", {"show": False}]]),
        shot(3.4, [1.8, t + 1.55, -0.9], [-1.0, t + 1.6, 0.4], fov=34, speaker="sugriva", says=(U, "Why do you need that?"), do={"angada": {"from": [1.6, t, -0.4], "face": [9, 1], "holds": "mace", "clip": "Mace_Low"}, "sugriva": {"clip": "Idle"}}),
        shot(4.2, [3.2, t + 1.5, -0.2], [1.6, t + 1.65, -0.4], fov=34, speaker="angada", says=(A, "There are rakshasas on the road.")),
        shot(5.6, [-3.6, t + 2.1, 2.4], [1.6, t + 0.9, 0.2], to=[-3.4, t + 2.0, 2.2], fov=46, do={"angada": {"from": [1.6, t, -0.4], "go": [6.6, t, -1.0], "over": 3.6, "steps": True, "clip": "Walk"}, "sugriva": {"from": [-1.0, t, 0.4], "go": [1.5, t, 1.4], "over": 2.6, "steps": True, "clip": "Walk", "then": "Idle", "face": "plate"}}),
    ]


# ---------------------------------------------------------------- A Stranger in the Palace
def under_the_wall():
    """In the walled yard, at night, in the rain. The north wall runs along +z 12; the stone he sits on lies at (1.5, 8.6)."""
    A, K = "Angada", "Shuka"
    spy, man = [0.2, 0, 8.2], [0, 0, 3.6]
    cast = {
        "angada": {"look": "runner", "at": [0, -3], "face": [0, 20], "holds": "mace", "clip": "Mace_Low"},
        "hillman2": {"look": "runner", "at": [0.2, 7.2], "face": [0, 30], "clip": "Idle"},
        "shuka": {"look": "rakshasa", "at": [0.2, 8.2], "face": "angada", "clip": "Idle", "hidden": True},
        "seat": {"look": "prop:stone", "at": [1.7, 8.9], "size": 0.62},
        "parrot": {"look": "parrot", "at": [1.7, 9.0], "hidden": True},
        "vikarala": {"look": "general", "at": [-3.0, 5.2, 12.2], "face": [0, 0], "clip": "Idle", "hidden": True},
    }
    hear = {"angada": {"clip": "Hear_1", "eyes": "shuka"}}
    return cast, [
        shot(4.2, [2.6, 2.4, -7.0], [0, 1.6, 7], to=[2.2, 2.2, -5.4], fov=46, do={"angada": {"from": [0, 0, -3], "go": man, "over": 3.6, "steps": True, "clip": "Walk", "then": "Mace_Low", "face": "hillman2"}, "hillman2": {"from": [0.2, 0, 7.2], "go": spy, "over": 1.6, "steps": True, "clip": "Walk", "then": "Idle"}}),
        shot(4.0, [-1.5, 1.6, 5.4], [0.2, 1.4, 8.2], to=[-1.3, 1.6, 5.8], fov=38, do={"hillman2": {"face": "angada", "turns": 5}}, cues=[[2.0, "hillman2", {"show": False}], [2.0, "shuka", {"show": True}]], fx=[[1.9, "smoke", [0.2, 0.9, 8.2], 0.8], [1.95, "flash", [0, 0, 0], 0.25], [2.0, "sound:slam", -14.0, 0.5]]),
        shot(3.6, [-1.2, 1.7, 6.6], [0, 1.6, 3.6], fov=36, speaker="angada", says=(A, "You're Shuka. I've got your seal."), do={"angada": {"clip": "Talk_1", "eyes": "shuka"}}),
        shot(3.4, [1.5, 1.6, 5.6], [0.2, 1.45, 8.2], fov=36, speaker="shuka", says=(K, "I wondered where I'd lost it."), do={"shuka": {"clip": "Idle", "eyes": "angada"}, **hear}),
        shot(3.2, [-1.0, 1.65, 6.0], [0, 1.6, 3.6], fov=32, speaker="angada", says=(A, "You burned down our forest."), do={"angada": {"clip": "Talk_Loud"}}),
        shot(6.6, [-1.5, 1.55, 5.7], [0.2, 1.45, 8.2], to=[-1.2, 1.5, 6.1], fov=34, speaker="shuka", says=(K, "I told them where it was. Other people burned it. I used to think that made a difference."), do={"shuka": {"clip": "Bow_Head", "eyes": None}, **hear}),
        shot(3.0, [1.2, 1.7, 6.4], [0, 1.6, 3.6], fov=34, speaker="angada", says=(A, "Then why do you do it?"), do={"angada": {"clip": "Talk_Ask"}}),
        shot(3.8, [1.1, 1.55, 6.2], [0.2, 1.45, 8.2], fov=30, speaker="shuka", says=(K, "Because nobody else would have me."), do={"shuka": {"clip": "Idle", "eyes": None}}),
        shot(4.8, [4.4, 1.9, 4.4], [0.8, 0.9, 7.6], to=[4.1, 1.8, 4.7], fov=44, do={"shuka": {"from": spy, "go": [1.7, 0, 8.25], "over": 1.5, "steps": True, "clip": "Walk", "then": "Bench_Down", "face": "angada"}, "angada": {"clip": "Mace_Low"}}),
        shot(3.8, [2.6, 1.5, 7.0], [0, 1.6, 3.6], fov=36, speaker="angada", says=(A, "What have you told Ravana about us?"), do={"angada": {"clip": "Talk_1"}, "shuka": {"from": [1.7, 0, 8.25], "clip": "Bench"}}),
        shot(6.2, [-0.2, 1.35, 5.9], [1.7, 1.0, 8.25], to=[0.0, 1.3, 6.2], fov=34, speaker="shuka", says=(K, "That he can sleep in peace. Your king promised Rama an army as soon as the rain stopped."), do={"shuka": {"clip": "Bench_Talk", "eyes": "angada"}, **hear}),
        shot(5.0, [3.3, 1.3, 6.3], [1.6, 0.95, 8.2], fov=32, speaker="shuka", says=(K, "It'll stop tonight. Go and look at what your king is doing."), do={"shuka": {"clip": "Bench_Talk"}}, sky=["night", "clouds", 3.0]),
        shot(3.8, [1.4, 1.5, 6.4], [-0.1, 1.9, 3.4], fov=40, do={"angada": {"face": [-2, -30], "turns": 4, "clip": "Hear_2", "eyes": [-6, 12, -60]}}),
        shot(6.4, [0.2, 1.3, 6.4], [1.7, 1.05, 8.25], to=[0.4, 1.28, 6.7], fov=30, speaker="shuka", says=(K, "You don't look as if you sleep well either, Angada. What is it that you haven't told anybody?"), do={"shuka": {"clip": "Bench_Talk", "eyes": "angada"}, "angada": {"face": "shuka", "clip": "Hear_1"}}),
        shot(4.6, [2.8, 1.0, 1.6], [-1.4, 4.4, 11.6], to=[2.6, 0.9, 1.9], fov=56, do={"angada": {"clip": "Mace_Low"}, "vikarala": {"show": True, "from": [-3.0, 3.4, 12.6], "go": [-3.0, 9.0, 12.4], "over": 2.2, "clip": "Idle", "face": [0, 0]}}, fx=[[1.6, "flash", [0, 0, 0], 0.5], [1.7, "sound:slam", -4.0, 0.42], [0.3, "sound:growl0", 0.0, 0.6]]),
        shot(4.6, [0.8, 1.2, 3.0], [-2.8, 9.6, 12.4], fov=44, speaker="vikarala", says=("Vikarala", "Come, little bird. The king of Lanka is waiting."), do={"vikarala": {"from": [-3.0, 9.0, 12.4], "clip": "Idle"}}, fx=[[0.5, "flash", [0, 0, 0], 0.35]]),
        shot(4.4, [-1.6, 1.4, 5.0], [1.6, 2.4, 9.0], to=[-1.6, 1.5, 4.7], fov=46, do={"shuka": {"clip": "Bench_Up", "eyes": None}}, cues=[[1.4, "shuka", {"show": False}], [1.4, "parrot", {"show": True, "from": [1.7, 1.2, 8.4], "go": [4.0, 12.0, 18.0], "over": 2.6, "clip": "flap"}]], fx=[[1.35, "leaves", [1.7, 1.1, 8.3], 1.0], [1.35, "sound:swing0", -4.0, 1.3]]),
        shot(3.0, [3.2, 0.8, -1.0], [-2.0, 3.6, 9.0], fov=54, do={"vikarala": {"from": [-3.0, 9.0, 12.4], "go": [-1.6, 0, 7.4], "over": 0.75, "wait": 0.6, "clip": "Boss_Slam"}, "angada": {"from": [0, 0, 3.0], "face": "vikarala", "clip": "Mace_Low"}}, fx=[[1.35, "quake", [-1.6, 0, 7.4], 0.9]]),
    ]


HALL = "kings_hall"


def asleep():
    """The king's hall by night. He lies on cushions before the throne (0, 6)."""
    A, U = "Angada", "Sugriva"
    bed = [0, 0, 6.0]
    cast = {
        "angada": {"look": "runner", "at": [0, -8], "face": [0, 0], "clip": "Idle"},
        "sugriva": {"at": bed, "face": [0, -20], "clip": "Sit"},
        "cup": {"look": "thing:cup", "at": [0.55, 0.0, 5.55]},
        "cushion": {"look": "thing:cushions", "at": [0, 0, 6.35]},
        "maid1": {"look": "chapala", "at": [4.2, 6.6], "face": [0, 5], "clip": "Sit"},
        "young": {"look": "runner", "at": [-4.3, 6.4], "face": [0, 5], "clip": "Flute"},
    }
    return cast, [
        shot(5.0, [3.0, 2.3, 9.4], [0, 1.2, -2], to=[2.6, 2.1, 9.0], fov=44, do={"angada": {"from": [0, 0, -9], "go": [0.2, 0, 3.6], "over": 6.0, "steps": True, "clip": "Walk", "then": "Idle", "face": "sugriva"}}, cues=[[0.1, "doors", 0.35, 0.1]]),
        shot(3.4, [1.5, 1.5, 5.6], [0.2, 1.6, 3.7], fov=36, speaker="angada", says=(A, "The rain has stopped."), do={"angada": {"from": [0.2, 0, 3.7], "face": "sugriva", "clip": "Idle", "eyes": "sugriva"}, "young": {"clip": "Idle"}}),
        shot(4.0, [-1.4, 1.15, 3.7], [0, 0.95, 6.0], fov=36, speaker="sugriva", says=(U, "Angada! Come and sit down! Have you eaten?"), do={"sugriva": {"clip": "Sit_Talk", "eyes": "angada"}}),
        shot(4.6, [1.3, 1.5, 5.4], [0.2, 1.6, 3.7], to=[1.1, 1.5, 5.2], fov=34, speaker="angada", says=(A, "You promised Rama that you'd send the army when the rain stopped."), do={"angada": {"clip": "Talk_1"}}),
        shot(6.2, [1.7, 1.15, 3.9], [0, 0.95, 6.0], fov=34, speaker="sugriva", says=(U, "And I will. Tomorrow. Do you know how long I slept on bare rock, up on that hill?"), do={"sugriva": {"clip": "Sit_Talk"}, "angada": {"clip": "Hear_1"}}),
        shot(3.0, [-3.6, 1.7, 3.4], [0, 0.9, 5.4], fov=42, do={"sugriva": {"clip": "Sit_Low", "eyes": None}}),
        shot(6.4, [-1.1, 1.0, 4.4], [0, 0.85, 6.0], to=[-0.9, 0.95, 4.6], fov=32, speaker="sugriva", says=(U, "Every night I thought your father was coming. Let me sleep in a bed for one more night."), do={"sugriva": {"clip": "Sit_Low"}}),
        shot(4.0, [0.9, 1.45, 5.2], [0.2, 1.62, 3.7], fov=32, speaker="angada", says=(A, "She hasn't got a bed."), do={"angada": {"clip": "Hear_2", "eyes": "sugriva"}}),
        shot(4.4, [-2.2, 1.3, 3.2], [0.1, 0.7, 5.8], to=[-1.9, 1.2, 3.5], fov=38, do={"sugriva": {"clip": "Sit_Low_Stay"}}),
        shot(5.6, [2.9, 1.2, 3.2], [0.4, 0.7, 5.1], to=[2.6, 1.1, 3.4], fov=38, do={"angada": {"from": [0.6, 0, 4.4], "face": [0.5, 7], "clip": "Kneel_Down", "eyes": [0.55, 0.2, 5.55]}}),
        shot(4.6, [2.4, 2.6, 9.8], [0, 0.9, 1.0], fov=46, do={"angada": {"from": [0.4, 0, 3.4], "face": [0, -20], "go": [0, 0, -8.5], "over": 7.0, "steps": True, "clip": "Walk"}}),
    ], HALL


def at_the_gate():
    """The city gate, morning, weeks later. +z: into the city; Lakshmana stands in the opening at (0, 0), looking in (+z); steps at +z 9.
    The gate stands on the land (stranger.py)."""
    A, K, T = "Angada", "Lakshmana", "Tara"
    lak, man = [0, 0, 0], [0, 0, 4.4]
    cast = {
        "lakshmana": {"look": "prince", "at": [0, -5], "face": [0, 20], "bow": True, "clip": "Idle"},
        "angada": {"look": "runner", "at": [0, 12], "face": [0, 0], "clip": "Idle"},
        "tara": {"look": "queen", "at": [1.8, 13.5], "face": [0, 0], "hidden": True},
        "messenger": {"look": "runner", "at": [-3.0, 5.0], "face": [-4, 20]}, "maid2": {"look": "chapala", "at": [2.0, 5.0], "face": [4, 20]},
        "hillman1": {"look": "runner", "at": [3.0, 6.0], "face": [4, 20]}, "mother": {"look": "chapala", "at": [-2.2, 5.0], "face": [-4, 20]},
    }

    def flee(z, x, w=0.0):
        return {"go": [x, 0, z], "over": 3.2, "wait": w, "steps": True, "clip": "Jog_Fwd", "face": [x, z + 9]}
    still = {"lakshmana": {"clip": "Idle", "eyes": "angada"}}
    return cast, [
        shot(3.8, [4.6, 1.4, -8.0], [0, 2.6, 1.0], to=[4.0, 1.4, -7.4], fov=52, sky=["morning", "clear", 0.1], do={"lakshmana": {"from": [0, 0, -5], "go": [0, 0, -1.8], "over": 3.4, "steps": True, "clip": "Walk", "then": "Idle"}}, fx=[[2.9, "sound:slam", 0.0, 1.7], [2.9, "flash", [0, 0, 0], 0.08]]),
        shot(3.6, [-6.0, 2.6, -1.0], [0.4, 1.0, 6.0], fov=50, do={"messenger": flee(15, -4.6), "maid2": flee(15, 4.4, 0.2), "hillman1": flee(14, 5.4), "mother": flee(16, -3.4, 0.3), "lakshmana": {"from": [0, 0, -1.8], "go": lak, "over": 1.6, "steps": True, "clip": "Walk", "then": "Idle"}, "angada": {"from": [0.4, 0, 12.5], "go": [0, 0, 5.6], "over": 3.4, "steps": True, "clip": "Jog_Fwd", "then": "Idle"}}, fx=[[0.2, "sound:slam", -3.0, 1.7]]),
        shot(4.2, [1.6, 1.9, 7.4], [0, 1.9, 0], to=[1.4, 1.8, 6.9], fov=40, do={"messenger": {"show": False}, "maid2": {"show": False}, "hillman1": {"show": False}, "mother": {"show": False}, "angada": {"from": [0, 0, 5.6], "go": man, "over": 1.6, "steps": True, "clip": "Walk", "then": "Idle", "face": "lakshmana"}}),
        shot(3.2, [-1.3, 1.6, 2.6], [0, 1.6, 0], fov=36, speaker="lakshmana", says=(K, "Where's the king?"), do={"lakshmana": {"from": lak, "face": "angada", "clip": "Idle", "eyes": "angada"}}),
        shot(2.8, [1.3, 1.6, 2.2], [0, 1.6, 4.4], fov=36, speaker="angada", says=(A, "He's asleep."), do={"angada": {"from": man, "face": "lakshmana", "clip": "Hear_1", "eyes": "lakshmana"}}),
        shot(7.4, [-1.1, 1.55, 2.2], [0, 1.6, 0], to=[-0.95, 1.55, 1.9], fov=34, speaker="lakshmana", says=(K, "It hasn't rained for weeks. My brother sits up there every day and looks down this road, and nobody comes."), do={"lakshmana": {"clip": "Talk_1"}}, cues=[[5.4, "says", K, "Go and wake him up."]]),
        shot(3.2, [1.1, 1.6, 2.4], [0, 1.6, 4.4], fov=34, speaker="angada", says=(A, "What did Rama say?"), do={"angada": {"clip": "Talk_Ask"}}),
        shot(5.0, [1.2, 1.55, 2.0], [0, 1.6, 0], fov=32, speaker="lakshmana", says=(K, "He asked me to speak gently. I'm trying to."), do={"lakshmana": {"clip": "Hear_2", "eyes": None}}, cues=[[2.6, "lakshmana", {"eyes": "angada"}]]),
        shot(4.0, [-5.2, 1.7, 2.4], [0, 1.4, 2.6], fov=44, do=still),
        shot(4.6, [-1.6, 1.7, 2.6], [0.8, 1.5, 8.6], fov=44, speaker="tara", says=(T, "Let me talk to him, Angada."), do={"tara": {"show": True, "from": [1.9, 0, 11.5], "go": [1.25, 0, 5.8], "over": 3.8, "steps": True, "clip": "Walk", "then": "Idle", "face": "angada"}, "angada": {"face": "tara", "turns": 5, "clip": "Idle"}}),
        shot(3.6, [2.4, 1.6, 6.6], [0, 1.6, 4.4], fov=36, speaker="angada", says=(A, "Mother, he's got his bow in his hand."), do={"angada": {"from": man, "face": "tara", "clip": "Talk_1", "eyes": "tara"}, "tara": {"from": [1.25, 0, 5.8], "clip": "Idle"}}),
        shot(8.0, [-0.7, 1.55, 4.0], [1.25, 1.45, 5.8], to=[-0.5, 1.55, 4.2], fov=34, speaker="tara", says=(T, "The last time that an angry man stood at this gate, I asked your father not to go out."), do={"tara": {"clip": "Talk_1", "eyes": "angada"}, "angada": {"clip": "Hear_1"}}, cues=[[4.8, "says", T, "I'm not going to stand behind the door again."]]),
        shot(5.0, [3.6, 1.8, 8.0], [0.4, 1.4, 1.4], to=[3.2, 1.7, 7.4], fov=44, do={"tara": {"go": [0.15, 0, 1.75], "over": 4.0, "steps": True, "clip": "Walk", "then": "Idle", "face": "lakshmana"}, "angada": {"go": [-0.9, 0, 4.8], "over": 1.2, "clip": "Idle", "steps": True, "face": "tara"}}),
        shot(3.8, [-2.6, 1.6, 1.6], [0, 1.5, 0.8], fov=38, do={"tara": {"from": [0.15, 0, 1.75], "face": "lakshmana", "clip": "Idle", "eyes": "lakshmana"}, "lakshmana": {"clip": "Bow_Head", "eyes": None}}),
        shot(5.0, [-1.2, 1.55, 0.2], [0.15, 1.45, 1.75], fov=34, speaker="tara", says=(T, "You've got every right to be angry. He gave his word, and he's forgotten it."), do={"tara": {"clip": "Talk_2"}}),
        shot(3.4, [1.4, 1.6, 2.2], [0, 1.6, 0], fov=34, speaker="lakshmana", says=(K, "Then you know why I'm here."), do={"lakshmana": {"clip": "Idle", "eyes": None}}),
        shot(7.6, [-1.0, 1.55, 0.4], [0.15, 1.45, 1.75], fov=32, speaker="tara", says=(T, "I do. But he lived in fear on that hill for years. Now he's got a home again, and his wife, and he doesn't know what day it is."), do={"tara": {"clip": "Talk_3"}}),
        shot(3.6, [2.4, 1.3, 0.4], [0.1, 1.2, 0.6], fov=36, do={"tara": {"go": [0.1, 0, 1.25], "over": 1.4, "steps": True, "clip": "Walk", "then": "Idle"}}),
        shot(7.6, [-1.0, 1.55, -0.1], [0.1, 1.45, 1.25], fov=34, speaker="tara", says=(T, "Wiser men have lost count of the days. He's weak, but he isn't false. He would give up everything he has for your brother."), do={"tara": {"from": [0.1, 0, 1.25], "clip": "Talk_1"}}),
        shot(3.2, [1.3, 1.6, 1.8], [0, 1.65, 0], fov=32, do={"lakshmana": {"clip": "Hear_1", "eyes": "tara"}}),
        shot(8.0, [-1.4, 1.6, 0.1], [0.1, 1.45, 1.25], to=[-1.2, 1.6, 0.0], fov=34, speaker="tara", says=(T, "He sent for the army days ago, and it hasn't come yet. Come in and wake him yourself."), do={"tara": {"clip": "Talk_2"}}, cues=[[4.8, "says", T, "I only ask you to put that arrow away first."]]),
        shot(4.6, [3.4, 1.5, 1.2], [0, 1.4, 0.6], to=[3.1, 1.5, 1.2], fov=38, do={"lakshmana": {"armed": False, "clip": "Bow_Head"}}),
        shot(5.0, [1.5, 1.55, 2.5], [0, 1.5, 0], fov=36, speaker="lakshmana", says=(K, "Forgive me. I shouldn't have come to your door like this."), do={"lakshmana": {"clip": "Namaste", "eyes": "tara"}}),
        shot(6.4, [-2.8, 1.8, 8.2], [0, 1.4, 1.0], fov=44, do={"tara": {"from": [0.6, 0, 1.4], "go": [1.5, 0, 12.0], "over": 7.5, "steps": True, "clip": "Walk"}, "lakshmana": {"from": [-0.5, 0, 0.7], "go": [0.4, 0, 11.6], "over": 7.5, "steps": True, "clip": "Walk"}, "angada": {"from": [-1.7, 0, 4.8], "face": "lakshmana", "clip": "Idle"}}),
        shot(4.6, [-3.4, 1.7, 6.8], [-0.8, 1.2, 0.5], to=[-3.1, 1.7, 6.4], fov=40, do={"tara": {"show": False}, "lakshmana": {"show": False}, "angada": {"from": [-1.4, 0, 4.4], "face": [0, 0], "clip": "Bow_Head", "eyes": [0, 0.2, 0]}}),
    ]


def garland():
    """The king's hall in daylight, the doors wide open."""
    A, U, K, H = "Angada", "Sugriva", "Lakshmana", "Hanuman"
    king, lak = [0, 0, 5.6], [0.2, 0, 2.2]
    cast = {
        "sugriva": {"at": king, "face": [0, -20], "clip": "Sit_Low_Stay"},
        "garland": {"look": "thing:garland_slim", "at": king},
        "cushion": {"look": "thing:cushions", "at": [0, 0, 6.35]},
        "lakshmana": {"look": "prince", "at": [0.2, 2.2], "face": "sugriva", "bow": True},
        "tara": {"look": "queen", "at": [2.4, 3.4], "face": "sugriva"},
        "angada": {"look": "runner", "at": [-1.9, 1.6], "face": "sugriva"},
        "hanuman": {"at": [-2.9, 4.4], "face": "sugriva"},
    }
    on = ["sugriva", "DEF-spine.003", 0, 0, 0, 0, 0]
    return cast, [
        shot(4.4, [-2.8, 1.9, -1.8], [0, 1.1, 5.4], to=[-2.5, 1.8, -1.3], fov=44, do={"garland": {"worn": on}, "lakshmana": {"armed": False, "clip": "Idle"}}, cues=[[2.6, "sugriva", {"clip": "Sit", "eyes": "lakshmana"}]]),
        shot(5.0, [1.6, 1.3, 2.9], [0, 1.2, 5.6], fov=38, do={"sugriva": {"clip": "Sit_Up", "eyes": "lakshmana"}}, cues=[[2.6, "sugriva", {"clip": "Idle", "eyes": [0, 3, -12]}]]),
        shot(3.8, [-1.2, 1.6, 3.2], [0, 1.6, 5.6], fov=32, speaker="sugriva", says=(U, "How long has it been dry?"), do={"sugriva": {"clip": "Hear_1", "eyes": "lakshmana"}}),
        shot(2.8, [1.5, 1.6, 4.6], [0.2, 1.6, 2.2], fov=34, speaker="lakshmana", says=(K, "Long enough."), do={"lakshmana": {"clip": "Idle", "eyes": "sugriva"}}),
        shot(4.4, [1.3, 1.5, 3.2], [0, 1.4, 5.6], to=[1.2, 1.5, 3.5], fov=36, do={"sugriva": {"clip": "Heart", "eyes": None}}, cues=[[1.7, "garland", {"worn": None, "from": [0.35, 0.9, 4.95], "go": [0.55, 0.03, 4.4], "over": 0.45}], [1.7, "sugriva", {"clip": "Give_Low_Back"}]], fx=[[1.7, "petals", [0.3, 1.0, 5.0], 0.6], [1.7, "sound:swing0", -8.0, 1.1]]),
        shot(7.0, [-1.3, 1.55, 3.4], [0, 1.6, 5.6], fov=34, speaker="sugriva", says=(U, "I have this house because of him. I have my wife because of him. And I've let him sit up there and wait."), do={"sugriva": {"clip": "Talk_1", "eyes": "lakshmana"}}),
        shot(4.6, [2.9, 1.6, 3.0], [0.1, 1.2, 4.3], fov=40, speaker="sugriva", says=(U, "I can't ask you to forgive that."), do={"sugriva": {"clip": "Namaste", "eyes": None}}),
        shot(6.2, [1.4, 1.6, 4.4], [0.2, 1.6, 2.2], to=[1.25, 1.6, 4.2], fov=34, speaker="lakshmana", says=(K, "I said some things about you on the way down here that you didn't hear. I'd like you to forgive those."), do={"lakshmana": {"clip": "Talk_1"}}),
        shot(7.0, [-0.6, 1.6, 2.6], [-0.2, 1.6, 5.4], fov=40, speaker="sugriva", says=(U, "Send to every mountain and every forest, as far as the sea. Tell them all to come."), do={"sugriva": {"face": "hanuman", "turns": 4, "clip": "Point", "eyes": "hanuman"}}, cues=[[5.0, "says", U, "They've got ten days."]]),
        shot(4.6, [-1.3, 1.65, 5.9], [-2.9, 1.6, 4.4], fov=36, speaker="hanuman", says=(H, "The first messengers are already on the road, my king."), do={"hanuman": {"clip": "Talk_1", "eyes": "sugriva"}}),
        shot(6.4, [-1.5, 1.65, 5.6], [-2.9, 1.6, 4.4], fov=32, speaker="hanuman", says=(H, "You gave the order on the day when I asked you for it. You were tired, and you may not remember."), do={"hanuman": {"clip": "Talk_2"}}),
        shot(4.0, [-1.9, 1.6, 3.6], [0, 1.6, 5.6], to=[-1.7, 1.6, 3.8], fov=32, do={"sugriva": {"clip": "Hear_2", "eyes": "hanuman"}}),
        shot(5.0, [0.9, 1.7, 7.4], [-1.0, 1.4, 1.4], fov=44, speaker="sugriva", says=(U, "Angada, take me up to the cave. I want to tell him myself."), do={"sugriva": {"face": "angada", "turns": 4, "clip": "Talk_1", "eyes": "angada"}, "angada": {"clip": "Bow_Head"}}),
    ], HALL


def last_cloud():
    """The path up to the cave, evening. Sugriva and Lakshmana are ahead, out of the picture."""
    A = "Angada"
    cast = {"angada": {"look": "runner", "at": [0, 0], "face": [4, 14], "holds": "mace", "clip": "Mace_Low"},
            "sugriva": {"at": [3.0, 9.0], "face": [6, 30], "clip": "Walk"}, "lakshmana": {"look": "prince", "at": [1.8, 10.0], "face": [6, 30], "bow": True},
            "cloud": {"look": "thing:last_cloud", "at": [7, 17, 30]}, "mace": {"look": "thing:mace", "at": [0.35, 0.06, 1.0], "hidden": True}}
    up = [7, 17, 30]
    return cast, [
        shot(5.2, [-3.0, 2.0, -5.6], [2.0, 2.6, 8.0], to=[-2.7, 1.9, -5.0], fov=48, sky=["evening", "clear", 0.1], do={"sugriva": {"go": [5.4, 0, 19.0], "over": 6.5, "steps": True, "clip": "Walk"}, "lakshmana": {"go": [4.0, 0, 20.0], "over": 6.5, "steps": True, "clip": "Walk"}}),
        shot(4.4, [2.6, 1.3, 2.8], [0, 0.9, 0.2], to=[2.4, 1.2, 2.6], fov=42, do={"sugriva": {"show": False}, "lakshmana": {"show": False}, "angada": {"clip": "Kneel_Down"}}, cues=[[1.8, "angada", {"armed": False}], [1.8, "mace", {"show": True}]]),
        shot(5.2, [1.2, 1.0, 2.2], [0, 1.05, 0], fov=34, speaker="angada", says=(A, "I took it up there with me. That night. I didn't use it."), do={"angada": {"clip": "Kneel", "eyes": up}}),
        shot(5.0, [-1.6, 0.8, -2.6], [3.4, 9.0, 15.0], fov=50, says=("Indra", "That is why I left it with you until today."), fx=[[0.3, "flash", [0, 0, 0], 0.12], [3.4, "sound:slam", -17.0, 0.4]]),
        shot(4.6, [-2.4, 1.0, -1.6], [1.6, 3.2, 6.0], fov=52, do={"angada": {"clip": "Kneel"}}, fx=[[0.8, "strike", [0.35, 0.3, 1.0], 0.5], [0.8, "flash", [0, 0, 0], 0.2], [0.9, "sound:bolt", -10.0, 0.7]]),
        shot(3.4, [1.1, 1.0, 1.9], [0, 1.1, 0], fov=34, speaker="angada", says=(A, "So it's over? The rain?")),
        shot(6.4, [-1.2, 0.9, -2.2], [3.6, 9.4, 15.0], to=[-1.1, 0.9, -2.0], fov=46, says=("Indra", "It has rained for four months. He would have lost patience with both of us by now."), fx=[[0.3, "flash", [0, 0, 0], 0.10]]),
        shot(4.0, [0.95, 1.05, 1.5], [0, 1.15, 0], fov=28, do={"angada": {"clip": "Kneel", "eyes": None}}, cues=[[2.0, "angada", {"eyes": up}]]),
        shot(4.6, [1.2, 1.0, 2.1], [0, 1.1, 0], fov=34, speaker="angada", says=(A, "He'd have told us to get up and mend the roof.")),
        shot(3.8, [-1.6, 0.8, -2.6], [3.4, 9.0, 15.0], fov=48, says=("Indra", "Then go and mend it."), fx=[[0.3, "flash", [0, 0, 0], 0.08]]),
        shot(7.0, [-3.2, 1.5, -5.2], [3.6, 6.4, 14.0], to=[-3.4, 1.7, -5.8], fov=52, do={"angada": {"clip": "Kneel_Up", "eyes": up}, "cloud": {"go": [34, 24, 60], "over": 9.0, "size": 0.5}, "mace": {"show": False}}, cues=[[0.6, "angada", {"armed": True}], [2.4, "angada", {"clip": "Mace_Low"}]], fx=[[4.6, "sound:slam", -20.0, 0.34]]),
    ]

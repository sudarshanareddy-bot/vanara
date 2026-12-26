"""The great moments of the story, played on the spot by the people themselves
(slice/theatre/scene.gd). Each one closes a level. Words follow Valmiki where
the source is named; nobody jokes here."""
from kit import shot


def ring(put):
    """Kishkindha Kanda 44: of all who go out, Rama calls back one."""
    put({
        "rama": {"at": [0.62, 0], "face": [-0.6, 0]},
        "hanuman": {"at": [-0.72, 0], "face": [0.6, 0]},
        "lakshmana": {"at": [2.0, 1.5], "face": [-0.4, 0]},
        "sugriva": {"at": [-1.5, 2.6], "face": [0, 0]},
        "angada": {"at": [-2.4, 1.2], "face": [0.4, 0], "clip": "Idle"},
        "ring": {"look": "armlet", "at": [0.6, -30, 0], "hidden": True, "size": 0.34},
    }, [
        shot(6.0, [-4.6, 0.9, -5.2], [0, 1.3, 0.4], to=[-3.0, 1.3, -4.4], fov=44, sky=["evening", "clear"], do={"hanuman": {"eyes": "rama"}, "rama": {"eyes": "hanuman"}, "angada": {"eyes": "rama"}},
             fx=[[0.2, "sound:wind"]], says=("", "Armies went out to the four ends of the earth. But Rama called one back, and spoke to him alone.")),
        shot(8.5, ["hanuman", -1.0, 1.7, 0.0], ["rama", 0, 1.62, 0], to=["hanuman", -0.9, 1.68, 0.12], fov=36, speaker="rama", do={"rama": {"clip": "Idle_Talking", "eyes": "hanuman"}},
             says=("Rama", "Neither earth nor sky nor water can stop you, son of the Wind. In you there is strength, and courage, and a clear mind. When I look at you, my heart tells me that you will find her.")),
        shot(6.0, [0.1, 1.5, -1.9], [0.02, 1.19, 0], to=[0.05, 1.45, -1.6], fov=17, do={"rama": {"clip": "Idle", "hands": {"R": [0.13, 1.22, -0.04]}, "eyes": [0, 1.2, 0]}, "hanuman": {"hands": {"R": [-0.12, 1.12, -0.06], "L": [-0.1, 1.12, 0.1]}, "eyes": [0, 1.2, 0]}, "ring": {"show": True, "go": [0.0, 1.235, -0.05], "over": 0.01}},
             fx=[[0.4, "sound:ward", -8.0, 1.4], [1.2, "gold", [0.05, 1.27, -0.05], 0.12]], says=("Rama", "Take this ring. My name is cut in it. When she sees it, she will know that I sent you, and she will not be afraid.")),
        shot(6.5, [-1.2, 1.2, -3.7], [-0.1, 1.14, 0], to=[-1.1, 1.15, -3.2], fov=40, do={"hanuman": {"kneel": 1, "slowly": 1, "bend": 0.35, "hands": {"R": ["hanuman", -0.05, 1.36, 0.3], "L": ["hanuman", 0.07, 1.36, 0.3]}}, "ring": {"go": ["hanuman", 0.01, 1.44, 0.3], "over": 1.6}, "rama": {"hands": {}, "eyes": "hanuman"}},
             fx=[[2.2, "sound:conch", -10.0, 0.9]], says=("", "He laid it against his forehead, and bowed at the feet of Rama.")),
        shot(6.0, ["angada", 0.95, 1.5, 1.7], ["angada", 0, 1.5, 0], to=["angada", 0.75, 1.52, 1.4], fov=34, speaker="hanuman", do={"angada": {"eyes": "hanuman"}, "hanuman": {"kneel": 0, "bend": 0.0, "hands": {}, "face": "angada", "eyes": "angada"}, "ring": {"show": False}},
             says=("Hanuman", "Lead us, prince. The south is long, and we have one month.")),
        shot(7.0, [-1.2, 1.2, -5.4], [-0.6, 1.4, 0], to=[-1.6, 4.4, -10.5], till=[-0.2, 1.6, 3], fov=46, do={"hanuman": {"face": [-3, -8]}, "angada": {"face": [-3, -8], "eyes": [-3, 2, -8]}, "rama": {"eyes": [-3, 2, -8]}, "sugriva": {"eyes": [-3, 2, -8]}},
             fx=[[0.6, "petals"], [1.0, "sound:conch", -4.0, 1.0]]),
    ])


def leap(put):
    """Sundara Kanda 1: he grows, the mountain groans, the trees fly after him."""
    put({
        "hanuman": {"at": [0, 0], "face": [0, 10], "clip": "Idle"},
        "jambavan": {"at": [-3.4, -4.2], "face": [0, 0]},
        "angada": {"at": [-1.7, -5.0], "face": [0, 0], "clip": "Idle"},
        "nila": {"at": [2.6, -5.0], "face": [0, 0]},
        "soldier": {"at": [4.2, -4.0], "face": [0, 0]},
    }, [
        shot(6.0, [-1.0, 1.5, -8.4], [0, 1.6, 0], to=[-0.7, 1.4, -7.4], fov=42, sky=["morning", "clear"], fx=[[0.1, "sound:wind"]], do={"hanuman": {"eyes": [0, 3, 20]}, "angada": {"eyes": "hanuman"}, "jambavan": {"eyes": "hanuman"}},
             says=("", "He stood on the summit of Mahendra with his face to the sea, and bowed to the Sun, to Indra, to the Wind his father, and to Brahma.")),
        shot(6.5, ["hanuman", 1.0, 1.35, 2.0], ["hanuman", 0, 1.6, 0], to=["hanuman", 0.8, 1.35, 1.6], fov=34, speaker="hanuman", do={"hanuman": {"clip": "Idle_Talking", "eyes": [0, 3, 20]}},
             says=("Hanuman", "As the arrow of Rama flies, so shall I fly to Lanka. If I do not see her there, I shall go on to heaven. I will not come back without her.")),
        shot(6.0, [3.4, 0.6, 7.6], [0, 1.4, 0], to=[4.2, 0.6, 9.4], till=[0, 4.2, 0], fov=48, do={"hanuman": {"clip": "Idle", "grow": 3.2}},
             fx=[[0.2, "sound:drone", -2.0, 0.8], [0.8, "dust", [0.8, 0.1, 0.8], 1.6], [1.8, "stones", [-1.0, 0.2, 0.8], 1.4], [2.6, "quake", [0, 0, 1.0], 0.5], [3.8, "stones", [1.2, 0.2, 0.4], 1.6], [4.4, "quake", [0, 0, 0.5], 0.6], [4.6, "leaves", [0, 6, 0], 3.0]],
             says=("", "He grew as the sea grows at the full moon. The mountain groaned beneath him, and springs broke from the rock.")),
        shot(4.6, ["angada", -0.9, 1.75, -1.7], [0, 3.4, 0], to=["angada", -0.8, 1.7, -1.5], fov=52, do={"hanuman": {"sink": 0.9, "bend": 0.5}, "angada": {"eyes": [0, 6, 0]}}, fx=[[1.0, "leaves", [0, 3, 0], 3.0], [2.2, "sound:growl0", 0.0, 0.5], [3.4, "leaves", [0, 5, 0], 3.0]]),
        shot(3.6, [5.0, 0.7, -6.0], [0, 3.0, 0], to=[5.4, 0.7, -6.6], till=[0, 24.0, 44], fov=58, ease=False, do={"hanuman": {"clip": "Jump", "sink": 0.0, "bend": 0.0, "go": [0, 40, 80], "over": 3.6, "ease": False}},
             fx=[[0.02, "quake", [0, 0, 0], 1.3], [0.05, "dust", [0, 0.3, 0], 4.0], [0.06, "stones", [0, 0.3, 0], 2.4], [0.1, "sound:roar", 2.0, 0.6], [0.2, "leaves", [0, 5, 6], 4.0], [0.5, "leaves", [0, 9, 14], 4.0], [0.9, "leaves", [0, 13, 24], 4.0], [0.3, "sound:wind", 4.0, 0.8]]),
        shot(6.5, [-1.6, 1.3, -1.8], ["angada", 0, 1.45, 0], to=[-1.4, 1.3, -2.2], fov=40, do={"hanuman": {"show": False}, "angada": {"eyes": [0, 14, 40]}, "jambavan": {"eyes": [0, 14, 40]}, "nila": {"eyes": [0, 14, 40]}, "soldier": {"eyes": [0, 14, 40]}},
             fx=[[0.3, "petals"], [0.4, "sound:conch", -6.0, 1.0]], says=("", "The trees in flower were torn up by the wind of him, and followed him a little way, as friends go with a friend who sets out on a long road.")),
        shot(5.5, [-0.6, 2.2, -9.4], [0, 2.0, 0], to=[-0.6, 3.6, -13.0], till=[0, 3.2, 10], fov=48, says=("Angada", "Go, son of the Wind. We will stand on one foot until you come.")),
    ])


def seen(put):
    """Sundara Kanda 64 to 66: "Seen is Sita", and the jewel of her hair."""
    put({
        "rama": {"at": [0.75, 0], "face": [-1, 0]},
        "lakshmana": {"at": [2.0, 1.0], "face": [-1, 0]},
        "sugriva": {"at": [1.1, 2.3], "face": [-1, 0]},
        "hanuman": {"at": [-1.9, 0], "face": [1, 0]},
        "angada": {"at": [-2.6, 1.3], "face": [1, 0], "clip": "Idle"},
        "jambavan": {"at": [-3.6, 2.2], "face": [1, 0]},
        "jewel": {"look": "prop:chudamani", "at": [0, -30, 0], "hidden": True, "size": 0.24},
    }, [
        shot(5.0, [3.6, 1.0, -4.6], [0, 1.3, 0.4], to=[2.6, 1.2, -4.0], fov=44, sky=["evening", "clear"], do={"rama": {"eyes": "hanuman"}, "hanuman": {"eyes": "rama", "go": [-0.75, 0, 0], "over": 2.2, "clip": "Walk"}},
             fx=[[0.1, "sound:wind"]], says=("", "They came to Rama straight from the honey grove. He looked from one face to the other, and did not dare to ask.")),
        shot(4.5, ["hanuman", 0.95, 1.5, 1.3], ["hanuman", 0, 1.6, 0], to=["hanuman", 0.75, 1.55, 1.1], fov=32, speaker="hanuman", do={"hanuman": {"clip": "Idle_Talking", "eyes": "rama", "kneel": 0}}, says=("Hanuman", "Seen is Sita.")),
        shot(5.0, ["rama", -0.8, 1.6, 1.3], ["rama", 0, 1.62, 0], to=["rama", -0.55, 1.68, 1.05], fov=32, do={"lakshmana": {"go": [2.9, 0, 1.6], "over": 0.01}, "rama": {"eyes": "hanuman"}, "hanuman": {"clip": "Idle"}}, fx=[[0.4, "sound:heartbeat"], [1.6, "sound:heartbeat"]]),
        shot(8.0, ["rama", 0.8, 1.7, -0.7], ["hanuman", 0, 1.6, 0], to=["rama", 0.7, 1.7, -0.5], fov=34, speaker="hanuman", do={"hanuman": {"clip": "Idle_Talking"}},
             says=("Hanuman", "She is alive, and she is true to you. She sits under a tree in Ravana's garden, on the bare earth, with rakshasis all about her, and she says one word: Rama.")),
        shot(6.5, [0.05, 1.5, -1.9], [0.02, 1.18, 0], to=[0, 1.45, -1.6], fov=18, do={"hanuman": {"clip": "Idle", "hands": {"R": [-0.1, 1.18, -0.05], "L": [-0.12, 1.16, 0.1]}, "eyes": [0, 1.2, 0]}, "rama": {"hands": {"R": [0.16, 1.12, -0.05], "L": [0.16, 1.1, 0.12]}, "eyes": [0, 1.2, 0]}, "jewel": {"show": True, "go": [-0.02, 1.25, -0.04], "over": 0.01}},
             fx=[[0.4, "gold", [0.02, 1.25, 0], 0.14], [0.5, "sound:ward", -8.0, 1.5]], says=("Hanuman", "She took this from her hair for you. Her father gave it to her on the day you were married.")),
        shot(9.0, [-0.5, 1.5, -2.5], [0.6, 1.5, 0], to=[-0.4, 1.55, -2.0], fov=36, speaker="rama", do={"lakshmana": {"go": [2.0, 0, 1.0], "over": 0.01}, "rama": {"clip": "Idle", "bend": 0.1, "hands": {"R": ["rama", -0.05, 1.33, 0.22], "L": ["rama", 0.07, 1.32, 0.22]}, "eyes": ["rama", 0, 1.3, 0.5]}, "jewel": {"go": ["rama", 0.01, 1.38, 0.24], "over": 1.2}, "hanuman": {"hands": {}}},
             says=("Rama", "When I look at this jewel, my heart runs like a cow that sees her calf. Tell me again what she said. Tell me all of it, slowly.")),
        shot(8.0, [0.9, 1.35, -2.8], [0, 1.45, 0], to=[1.2, 1.35, -3.0], fov=36, speaker="rama", do={"jewel": {"show": False}, "rama": {"hands": {}, "bend": 0.12, "go": [-0.18, 0, 0], "over": 1.4, "eyes": "hanuman"}, "hanuman": {"bend": 0.12}},
             fx=[[2.0, "petals"], [2.2, "sound:conch", -8.0, 0.9]], says=("Rama", "I have nothing to give that is worth this. I can only hold you in my arms, Hanuman. It is all I have.")),
        shot(5.5, ["angada", 1.0, 1.5, 1.8], ["angada", 0, 1.55, 0], to=["angada", 0.8, 1.5, 1.6], fov=38, do={"jambavan": {"go": [-2.2, 0, 3.4], "over": 0.01}, "angada": {"eyes": "rama", "bend": 0.1}}, says=("", "And no one asked the vanaras about the honey.")),
    ])


def ocean(put):
    """Yuddha Kanda 21 and 22: three nights of prayer, one arrow, and the Ocean comes."""
    put({
        "rama": {"at": [0, 0], "face": [0, 10], "bow": True, "clip": "Sword_Idle"},
        "lakshmana": {"at": [2.2, -1.6], "face": [0, 4]},
        "angada": {"at": [-2.2, -1.8], "face": [0, 4], "clip": "Idle"},
        "vibhishana": {"at": [-3.6, -2.4], "face": [0, 4]},
        "nala": {"at": [3.6, -2.2], "face": [0, 4]},
        "ocean": {"at": [0, -5.0, 7.5], "face": [0, 0], "hidden": True, "size": 1.7},
        "arrow": {"look": "arrow", "at": [0, -30, 0], "hidden": True},
    }, [
        shot(6.0, [2.6, 0.8, 4.6], [0, 1.4, 0], to=[1.7, 1.0, 3.4], fov=40, sky=["dusk", "clouds"], fx=[[0.1, "sound:wind", 0.0, 0.7]], do={"rama": {"eyes": [0, 1, 20]}, "angada": {"eyes": "rama"}},
             says=("Rama", "I have lain at his door for three nights, and he takes patience for weakness. Lakshmana. My arrows.")),
        shot(6.5, ["rama", 1.5, 1.3, 1.9], ["rama", 0.1, 1.45, 0.2], to=["rama", 1.0, 1.4, 1.5], fov=38, do={"rama": {"pose": ["Bow_Draw", 0.3, 1.0], "eyes": [0, 1, 20]}, "arrow": {"show": True, "draw": "rama", "glow": [0.05, 1.0]}},
             fx=[[0.6, "sound:drone", -2.0, 0.7], [2.0, "quake", [0, 0, 6], 0.4], [3.6, "quake", [2, 0, 6], 0.6], [5.0, "sound:bolt", 0.0, 0.5]], says=("", "The sky went dark, and stars fell. The sea drew back from the shore, and everything that lives in it cried out.")),
        shot(5.0, [-3.6, 1.1, -5.6], [0, 1.6, 4], to=[-3.0, 1.2, -5.0], till=[0, 3.0, 7], fov=50, do={"rama": {"pose": ["Bow_Draw", 1.0, 1.03]}, "ocean": {"show": True, "go": [0, 0.4, 7.5], "over": 4.2, "clip": "Idle", "eyes": "rama"}},
             fx=[[0.1, "water", [0, 0.3, 7], 3.0], [0.6, "water", [1.4, 0.3, 6.6], 3.0], [1.1, "water", [-1.4, 0.3, 6.6], 3.0], [1.8, "water", [0, 0.6, 6.6], 4.0], [2.4, "water", [0.8, 0.8, 6.6], 3.0], [0.2, "sound:roar", -4.0, 0.4], [3.6, "sound:conch", -6.0, 0.7]]),
        shot(9.0, [1.6, 1.4, 3.0], [0, 3.2, 7.5], to=[1.2, 1.5, 3.6], fov=40, speaker="ocean", do={"ocean": {"clip": "Idle_Talking", "bend": 0.15, "hands": {"R": ["ocean", -0.03, 1.05, 0.3], "L": ["ocean", 0.03, 1.05, 0.3]}}},
             says=("The Ocean", "Earth, wind, fire, water, each must be what it was made to be, son of Raghu. I am deep, and cannot be crossed. That is my nature. But I will hold up what you build.")),
        shot(6.5, ["nala", 0.9, 1.5, 1.6], ["nala", 0, 1.5, 0], to=["nala", 0.7, 1.5, 1.4], fov=36, do={"nala": {"eyes": "ocean"}, "ocean": {"hands": {}, "bend": 0.0}}, speaker="ocean",
             says=("The Ocean", "That one there is Nala, son of the builder of the gods. Let him lay the stones. None of them will sink.")),
        shot(7.0, ["rama", -1.4, 1.5, 1.7], ["rama", 0, 1.5, 0], to=["rama", -1.2, 1.5, 1.5], fov=38, speaker="rama", do={"rama": {"pose": [], "clip": "Idle", "eyes": "ocean"}, "arrow": {"draw": -1, "show": False}},
             says=("Rama", "Then let it be so. This arrow cannot be put back. Show me where it may fall, and harm no one.")),
        shot(7.0, [-1.0, 1.6, -7.0], [0, 1.6, 4], to=[-1.0, 5.0, -11.0], fov=48, sky=["evening", "clear", 5.0], do={"ocean": {"go": [0, -5, 7.5], "over": 4.5}, "angada": {"eyes": "nala", "face": "nala"}},
             fx=[[2.6, "water", [0, 0.3, 7], 3.0], [3.2, "petals"], [3.4, "sound:conch", -5.0, 1.0]], says=("", "It fell far to the north, and burned that shore into a desert. And where the sea had raged it lay down before them, and was still.")),
    ])


def giant_rises(put):
    """Yuddha Kanda 65 and 66: he is seen behind the wall, and the whole host runs."""
    runners = {"r%d" % i: {"look": "runner", "tint": t, "at": [x, z], "face": [x, -60], "clip": "Jog_Fwd"} for i, (x, z, t) in enumerate([
        (-3.4, 74, "ffffff"), (1.6, 78, "e0c8a8"), (4.4, 71, "c8c0b8"), (-0.6, 83, "ffffff"), (-6.0, 80, "e0c8a8"), (6.6, 82, "c8c0b8"), (2.8, 88, "ffffff"), (-2.6, 89, "e0c8a8")])}
    ahead = {w: {"from": [c["at"][0] * 0.7 - 7 + (89 - c["at"][1]) * 0.1, 0, c["at"][1]], "go": [c["at"][0] * 0.5 - 2.5, 0, c["at"][1] - 27], "over": 5.4, "ease": False, "rate": 1.4} for w, c in runners.items()}
    past = {w: {"from": [max(-5.2, min(5.2, c["at"][0])) + (1.1 if c["at"][0] > 0 else -1.1), 0, c["at"][1] - 62], "go": [max(-5.2, min(5.2, c["at"][0])) + (1.1 if c["at"][0] > 0 else -1.1), 0, c["at"][1] - 92], "over": 5.5, "ease": False, "rate": 1.4, "face": [c["at"][0], -90]} for w, c in runners.items()}
    put({
        "kumbhakarna": {"at": [-14, 122], "face": [6, 60], "clip": "Walk"},
        "angada": {"at": [0, 0], "face": [0, 60], "clip": "Idle"},
        **runners,
    }, [
        shot(6.0, [-3.4, 1.3, 47], [-11.2, 6.3, 94], to=[-3.4, 1.3, 48], fov=21, sky=["morning", "mist"], do={"kumbhakarna": {"go": [-14, 0, 108], "over": 6.0, "ease": False, "clip": "Walk", "rate": 0.27}, **ahead},
             fx=[[0.1, "sound:drone", -2.0, 0.6], [0.9, "quake", [-14, 0, 97], 0.5], [2.8, "quake", [-14, 0, 97], 0.7], [4.7, "quake", [-14, 0, 97], 0.9]], says=("", "Beyond the wall of Lanka stood what the host had taken for a hill. Then it took a step.")),
        shot(5.0, [-5.0, 1.8, 73], [-13.4, 8.3, 97], to=[-5.4, 1.8, 74], fov=27, do={"kumbhakarna": {"from": [-14, 0, 101], "go": [-14, 0, 96.6], "over": 3.2, "clip": "Walk", "rate": 0.3, "bend": 0.2, "eyes": [0, 1, 50], "hands": {"L": [-16.8, 5.3, 94.4], "R": [-11.2, 5.3, 94.4]}}, **{w: {"show": False} for w in runners}},
             fx=[[1.0, "quake", [-13, 0, 95], 0.9], [2.9, "quake", [-13, 0, 95], 1.1], [3.4, "sound:roar", 2.0, 0.45]]),
        shot(5.4, [1.5, 1.5, -3.4], [-0.4, 2.1, 9], to=[1.2, 1.55, -2.9], fov=46, do={"kumbhakarna": {"clip": "Idle", "rate": 0.5, "hands": {}}, "angada": {"clip": "Idle", "eyes": [0, 6, 60]}, **{w: {**past[w], "show": True} for w in runners}},
             fx=[[0.3, "dust", [-3, 0.2, 14], 1.6], [1.2, "dust", [3, 0.2, 12], 1.6], [2.2, "quake", [0, 0, 60], 0.5]], says=("A runner", "He is awake! Kumbhakarna is awake! Run!")),
    ])


def giant_bends(put):
    """Yuddha Kanda 66 and 67: they stand, and he looks at the one who turned them."""
    host = {"h%d" % i: {"look": "runner", "tint": t, "at": [x, z], "face": [0, 14], "clip": c} for i, (x, z, t, c) in enumerate([
        (-2.6, -4.4, "ffffff", "Idle"), (2.4, -4.8, "e0c8a8", "Idle"), (-4.6, -5.6, "c8c0b8", "Idle"), (4.8, -5.4, "ffffff", "Idle"), (0.6, -6.4, "e0c8a8", "Idle"), (-1.6, -7.4, "c8c0b8", "Idle"), (3.4, -7.8, "ffffff", "Idle")])}
    up = {w: {"eyes": [0, 9, 13]} for w in host}
    put({
        "kumbhakarna": {"at": [0, 25], "face": [0, 0], "clip": "Walk"},
        "angada": {"at": [0, 0], "face": [0, 14], "clip": "Idle"},
        "jambavan": {"at": [-1.9, -2.6], "face": [0, 14]}, "nala": {"at": [2.0, -2.9], "face": [0, 14]},
        **host,
    }, [
        shot(5.2, [-3.0, 1.2, -9.6], [0, 4.4, 10], to=[-2.6, 1.2, -9.0], fov=56, do={"kumbhakarna": {"go": [0, 0, 11.5], "over": 5.0, "ease": False, "clip": "Walk", "rate": 0.33, "eyes": [0, 1, 0]}, "angada": {"eyes": [0, 9, 13]}, "jambavan": {"eyes": [0, 9, 13]}, "nala": {"eyes": [0, 9, 13]}, **up},
             fx=[[0.1, "sound:drone", -2.0, 0.6], [0.8, "quake", [1, 0, 20], 0.8], [2.4, "quake", [-1, 0, 16], 1.0], [4.0, "quake", [1, 0, 13], 1.2]], says=("", "Over the wall of Lanka he came, as others step over a ditch. This time nobody ran.")),
        shot(5.4, [3.6, 0.9, -2.6], [0, 6.6, 9.5], to=[3.2, 0.9, -2.2], till=[0, 5.6, 9.0], fov=58, do={"kumbhakarna": {"clip": "Idle", "rate": 0.5, "bend": 0.55, "eyes": [0, 1.7, 0]}},
             fx=[[0.4, "sound:heartbeat"], [1.6, "sound:heartbeat"], [2.8, "sound:heartbeat"]], says=("Kumbhakarna", "So there is one who does not run. Whose son are you, little one?"), speaker="kumbhakarna"),
        shot(5.6, ["angada", -0.9, 1.55, 1.9], ["angada", 0, 1.62, 0], to=["angada", -0.7, 1.55, 1.6], fov=36, speaker="angada", do={"angada": {"eyes": [0, 8, 9]}}, says=("Angada", "Vali's. And behind me stand all the others.")),
        shot(5.0, [-9.0, 1.4, 1.5], [0, 4.4, 6], to=[-9.6, 1.6, 0.8], fov=58, do={"kumbhakarna": {"bend": 0.0, "rate": 0.5}, "angada": {"eyes": [0, 9, 10]}}, fx=[[0.6, "sound:conch", -6.0, 0.8], [2.6, "quake", [0, 0, 12], 0.6]]),
    ])


def giant_falls(put):
    """Yuddha Kanda 67: Rama ends it, and nobody cheers."""
    put({
        "kumbhakarna": {"at": [0, 11], "face": [0, 0], "clip": "Idle"},
        "rama": {"at": [0, -9.0], "face": [0, 11], "bow": True, "clip": "Sword_Idle"},
        "angada": {"at": [-2.4, -7.4], "face": [0, 11], "clip": "Idle"},
        "vibhishana": {"at": [2.6, -9.8], "face": [0, 11]},
        "arrow": {"look": "arrow", "at": [0, -30, 0], "hidden": True},
    }, [
        shot(6.0, [-3.6, 1.0, -13.0], [0, 4.6, 8], to=[-3.0, 1.0, -12.0], fov=58, sky=["evening", "clouds"], do={"rama": {"eyes": [0, 9, 11]}, "angada": {"eyes": [0, 9, 11]}, "kumbhakarna": {"eyes": [0, 1, -9]}},
             fx=[[0.1, "sound:drone", -2.0, 0.6], [2.0, "quake", [2, 0, 9], 0.7]], says=("", "He rose once more from his knees, and stood between them and the sun.")),
        shot(8.5, [1.4, 7.4, 3.6], [0, 9.6, 11], to=[1.0, 8.2, 4.4], fov=44, speaker="kumbhakarna", do={"kumbhakarna": {"clip": "Idle_Talking"}},
             says=("Kumbhakarna", "I am not Vali, and I am no demon of the woods, Rama. I am Kumbhakarna. I told my brother that he was wrong. And I am here.")),
        shot(5.5, ["vibhishana", -0.9, 1.6, 1.4], ["vibhishana", 0, 1.6, 0], to=["vibhishana", -0.7, 1.6, 1.2], fov=34, speaker="vibhishana", do={"vibhishana": {"eyes": [0, 9, 11]}, "kumbhakarna": {"clip": "Idle"}}, says=("Vibhishana", "Let it be quick.")),
        shot(5.5, ["rama", 1.5, 1.3, 1.9], ["rama", 0.1, 1.45, 0.2], to=["rama", 1.0, 1.4, 1.5], fov=38, do={"rama": {"pose": ["Bow_Draw", 0.3, 1.05], "eyes": [0, 9, 11]}, "arrow": {"show": True, "draw": "rama", "glow": [0.05, 0.9]}},
             fx=[[0.5, "sound:ward", -4.0, 0.7], [3.6, "sound:heartbeat"], [4.6, "sound:heartbeat"]]),
        shot(1.8, ["arrow", 0.6, 0.35, -2.0], ["arrow", 0, 0.75, 2.5], fov=58, ease=False, do={"rama": {"pose": ["Bow_Draw", 1.08, 1.5]}, "arrow": {"draw": -1, "go": [0, 8.6, 9.6], "over": 1.8, "ease": False, "glow": [1.0, 1.8]}}, fx=[[0.02, "sound:bolt", 0.0, 0.5]]),
        shot(6.4, [-15.0, 1.2, 1.0], [0, 6.0, 12], to=[-15.5, 1.6, 2.0], till=[0, 2.0, 16], fov=58, do={"arrow": {"show": False}, "kumbhakarna": {"clip": "Idle", "lies": 3.4, "wait": 1.2, "bend": 0.12}},
             fx=[[0.02, "flash", [0, 0, 0], 0.9], [0.05, "sparks", [0, 8.6, 9.4], 3.0], [0.1, "sound:roar", 4.0, 0.35], [4.6, "quake", [0, 0, 14], 1.6], [4.75, "quake", [0, 0, 18], 1.6], [4.6, "dust", [-3, 0.3, 14], 4.0], [4.7, "dust", [3, 0.3, 16], 4.0], [4.8, "dust", [0, 0.3, 19], 4.0], [4.7, "sound:slam", 4.0, 0.4]]),
        shot(7.0, [-9.0, 1.6, 4.0], [0, 1.4, 12], to=[-11.0, 2.6, 2.5], till=[0, 1.6, 13], fov=50, sky=["dusk", "clouds", 5.0], do={"kumbhakarna": {"clip": "Idle", "lies": 0.01, "wait": -1.0}, "vibhishana": {"go": [2.2, 0, 7.4], "over": 5.5, "clip": "Walk", "face": [0, 12]}, "rama": {"pose": [], "clip": "Idle", "bend": 0.12}, "angada": {"bend": 0.15}},
             fx=[[0.2, "sound:wind"]], says=("", "He fell like a mountain whose wings Indra has cut, and the sea leapt in its bed. No one in the host cheered.")),
        shot(7.5, [7.4, 1.2, 12.4], [2.6, 1.2, 16.0], to=[6.9, 1.4, 11.8], fov=44, do={"vibhishana": {"go": [3.6, 0, 15.2], "over": 0.01, "kneel": 1, "slowly": 1, "clip": "Idle", "face": [0, 16.5], "bend": 0.3}, "rama": {"go": [-0.4, 0, 4.6], "over": 0.01, "face": [1, 11]}, "angada": {"go": [-1.6, 0, 5.6], "over": 0.01, "face": [1, 11], "kneel": 1}},
             says=("Vibhishana", "When I was small, he carried me on that shoulder. From there I could see the whole of Lanka.")),
    ])


def vow(put):
    """Yuddha Kanda 90: Lakshmana lays Rama's truth on the string."""
    put({
        "lakshmana": {"at": [0, -4.6], "face": [0, 6], "bow": True, "clip": "Sword_Idle"},
        "indrajit": {"at": [0, 6.0], "face": [0, -5], "bow": True, "clip": "Sword_Idle"},
        "angada": {"at": [-1.9, -3.4], "face": [0, 6], "clip": "Idle"},
        "vibhishana": {"at": [2.0, -5.6], "face": [0, 6]},
        "hanuman": {"at": [-2.8, -5.8], "face": [0, 6]},
        "arrow": {"look": "arrow", "at": [0, -30, 0], "hidden": True},
    }, [
        shot(5.0, [1.2, 0.9, -9.4], [0, 1.6, 0], to=[0.8, 1.0, -8.2], fov=48, sky=["dusk", "mist"], do={"lakshmana": {"pose": ["Bow_Draw", 0.35, 1.0], "eyes": "indrajit"}, "indrajit": {"pose": ["Bow_Draw", 0.35, 1.0], "eyes": "lakshmana"}},
             fx=[[1.2, "clash", [0, 1.6, -4], 1.2, [0, 1.6, 5.6]], [2.2, "clash", [0, 1.6, -4], 1.4, [0, 1.6, 5.6]], [3.2, "clash", [0, 1.6, -4], 1.8, [0, 1.6, 5.6]]], says=("", "For three days they had fought. The sky was woven shut with arrows.")),
        shot(7.0, ["indrajit", 0.9, 1.3, 2.0], ["indrajit", 0, 1.6, 0], to=["indrajit", 0.7, 1.4, 1.6], fov=34, speaker="indrajit", do={"indrajit": {"pose": [], "clip": "Idle", "eyes": "lakshmana"}, "lakshmana": {"pose": [], "clip": "Sword_Idle"}},
             says=("Indrajit", "I bound the king of heaven, and led him through Lanka on a rope. What are you? A younger brother who carries another man's water.")),
        shot(9.0, ["lakshmana", 1.4, 1.35, 1.9], ["lakshmana", 0.05, 1.5, 0.1], to=["lakshmana", 0.85, 1.45, 1.35], fov=36, speaker="lakshmana", do={"lakshmana": {"pose": ["Bow_Draw", 0.3, 1.04], "eyes": "indrajit"}, "indrajit": {"clip": "Idle"}, "arrow": {"show": True, "draw": "lakshmana", "glow": [0.05, 0.9]}},
             fx=[[0.4, "sound:ward", -6.0, 0.8], [6.5, "sound:heartbeat"], [7.6, "sound:heartbeat"]], says=("Lakshmana", "If Rama, son of Dasharatha, is true to dharma, if he has never broken his word, and if no one is his equal, then, arrow, kill the son of Ravana.")),
        shot(2.6, ["vibhishana", -0.75, 1.75, 1.7], ["vibhishana", 0, 1.72, 0], fov=32, do={"vibhishana": {"face": [6, -6], "bend": 0.15}}),
        shot(1.3, ["arrow", 0.5, 0.3, -1.7], ["arrow", 0, 0.05, 1.5], fov=54, ease=False, do={"lakshmana": {"pose": ["Bow_Draw", 1.08, 1.5]}, "arrow": {"draw": -1, "go": ["indrajit", 0, 1.45, 0.3], "over": 1.3, "ease": False, "glow": [1.0, 1.4]}, "indrajit": {"eyes": "arrow"}}, fx=[[0.02, "sound:bolt", 0.0, 0.7]]),
        shot(4.4, ["indrajit", 2.2, 0.8, 2.8], [0, 1.2, 6.0], to=["indrajit", 2.5, 0.7, 3.2], till=[0, 0.5, 7.0], fov=44, slow=0.7, do={"arrow": {"show": False}, "indrajit": {"pose": [], "clip": "Idle", "kneel": 1, "slowly": 1, "bend": 0.75, "eyes": None}},
             fx=[[0.02, "flash", [0, 0, 0], 1.0], [0.04, "sparks", [0, 1.5, 5.8], 2.4], [0.05, "sound:slam", 0.0, 0.6], [0.75, "quake", [0, 0, 6.0], 0.3], [0.8, "dust", [0, 0.2, 6.0], 0.8]]),
        shot(6.5, [3.4, 1.0, -9.0], [-0.6, 1.5, -3], to=[3.0, 3.2, -12.0], till=[0, 1.6, 2], fov=46, sky=["morning", "clear", 4.5], do={"indrajit": {"kneel": 0, "bend": 0.0, "pose": ["Death01", 1.8, 1.8]}, "lakshmana": {"pose": [], "clip": "Idle"}, "hanuman": {"eyes": "lakshmana"}, "angada": {"eyes": "lakshmana"}},
             fx=[[1.6, "petals"], [1.8, "sound:conch", -4.0, 1.0]], says=("", "The mist went up out of the grove like smoke from a fire that is out. In heaven Indra laid down his fear.")),
        shot(6.0, ["angada", 0.95, 1.5, 1.7], ["angada", 0, 1.5, 0], to=["angada", 0.8, 1.5, 1.5], fov=36, speaker="lakshmana", do={"lakshmana": {"go": ["angada", 1.5, 0, 2.6], "over": 0.01, "face": "angada", "eyes": "angada"}, "angada": {"eyes": "lakshmana", "face": [2, -3]}},
             says=("Lakshmana", "You held him for one breath, son of Vali. It was enough.")),
    ])


def mountain(put):
    """Yuddha Kanda 74: the herbs of the Himalaya."""
    put({
        "rama": {"at": [0.9, 0.4], "face": [0, -6], "clip": "Idle"},
        "lakshmana": {"at": [-0.9, 0.6], "face": [0, -6], "clip": "Idle"},
        "jambavan": {"at": [2.7, -0.7], "face": [0, 0]},
        "vibhishana": {"at": [-2.6, -0.6], "face": [0, 0]},
        "angada": {"at": [0.0, -1.7], "face": [0, 1], "clip": "Idle"},
        "soldier": {"at": [3.6, 2.6], "face": [0, 9], "clip": "Idle"},
        "nila": {"at": [-3.8, 2.4], "face": [2, 9], "clip": "Idle"},
        "hanuman": {"at": [0, 27, 52], "face": [0, 0], "hidden": True, "size": 1.0},
        "peak": {"look": "peak", "at": [0, 29.4, 52], "hidden": True},
    }, [
        shot(9.5, [-3.8, 1.0, -4.8], [0, 0.6, 0.4], to=[-2.6, 1.4, -4.2], fov=46, sky=["night", "clear"], do={"rama": {"pose": ["Death01", 2.2, 2.2]}, "lakshmana": {"pose": ["Death01", 2.2, 2.2]}, "soldier": {"pose": ["Death01", 2.2, 2.2]}, "nila": {"pose": ["Death01", 2.2, 2.2]}, "angada": {"kneel": 1, "bend": 0.2}, "vibhishana": {"bend": 0.1}},
             fx=[[0.1, "sound:wind", -2.0, 0.7]], says=("", "The gods had cried out in praise of the son of Vali. But by night Indrajit loosed the weapon of Brahma, and the whole host fell: Rama, and Lakshmana, and sixty-seven crores of vanaras.")),
        shot(8.0, ["jambavan", -0.95, 1.5, 1.5], ["jambavan", 0, 1.5, 0], to=["jambavan", -0.8, 1.5, 1.3], fov=36, speaker="jambavan", do={"jambavan": {"clip": "Idle_Talking", "eyes": "angada"}},
             says=("Jambavan", "I cannot see who you are. Tell me one thing. Is Hanuman alive? If he lives, then all of us live, even though we are dead.")),
        shot(4.6, [0.6, 0.9, -3.8], ["angada", 0, 1.1, 0], to=[0.5, 0.8, -3.4], till=[0, 12, 18], fov=50, sky=["dusk", "clear", 3.0], do={"angada": {"face": [0, 9], "kneel": 0, "bend": 0, "eyes": [0, 14, 24]}, "jambavan": {"clip": "Idle", "eyes": [0, 14, 24]}, "hanuman": {"show": True, "clip": "Jump", "go": [0, 9, 26], "over": 0.01}},
             fx=[[1.4, "sound:conch", -4.0, 0.8], [2.0, "sound:wind", 4.0, 0.9]]),
        shot(5.6, [-5.6, 1.0, 1.5], [0, 10, 34], to=[-5.0, 1.0, 0.6], till=[0, 6.6, 12], fov=60, ease=False, do={"hanuman": {"show": True, "go": [0, 19.0, 34], "over": 5.6, "ease": False}, "peak": {"show": True, "go": [0, 21.4, 34], "over": 5.6, "ease": False}},
             says=("", "The herbs had hidden from him. So he tore up the mountain, and brought it through the sky with all its trees.")),
        shot(5.0, [-6.5, 1.2, -3.0], [0, 9.0, 20], to=[-7.0, 1.2, -4.0], till=[0, 6.6, 11], fov=62, do={"hanuman": {"go": [0, 5.0, 11.0], "over": 4.8, "face": [0, 0]}, "peak": {"go": [0, 7.4, 11.0], "over": 4.8}},
             fx=[[0.4, "sound:roar", -2.0, 0.5], [3.4, "leaves", [0, 5, 9], 4.0], [4.4, "leaves", [2, 4, 5], 4.0]]),
        shot(6.0, [-2.4, 0.9, -2.7], [0.2, 0.5, 0.6], to=[-1.9, 1.2, -2.7], till=[0.3, 1.2, 0.6], fov=42, sky=["morning", "clear", 3.5], do={"rama": {"pose": ["Get_Up", 0.15, 1.54]}, "lakshmana": {"pose": ["Get_Up", 0.15, 1.54]}, "soldier": {"pose": ["Get_Up", 0.15, 1.54]}, "nila": {"pose": ["Get_Up", 0.15, 1.54]}, "angada": {"go": [2.6, 0, -2.2], "over": 0.01, "face": [0.6, 0.4]}},
             fx=[[0.1, "gold", [0.9, 0.5, 0.4], 1.0], [0.3, "gold", [-0.9, 0.5, 0.6], 1.0], [0.6, "leaves", [0, 3, 1], 3.0], [1.0, "petals"], [0.4, "sound:ward", -2.0, 1.2]], says=("", "The scent of the herbs went over the field. And the dead sat up, as sleepers wake at the end of night.")),
        shot(7.0, [2.6, 1.3, -4.6], [0, 1.6, 0], to=[1.8, 1.4, -4.0], fov=42, speaker="rama", do={"hanuman": {"go": [0.0, 0, -1.4], "over": 0.01, "clip": "Idle", "face": [0.9, 0.4], "eyes": "rama"}, "peak": {"show": False}, "rama": {"clip": "Idle_Talking", "eyes": "hanuman", "face": "hanuman"}, "soldier": {"clip": "Idle"}, "nila": {"clip": "Idle"}, "lakshmana": {"clip": "Idle", "face": "hanuman", "eyes": "hanuman"}, "angada": {"eyes": "hanuman"}},
             fx=[[0.6, "sound:conch", -5.0, 1.0]], says=("Rama", "A whole mountain, son of the Wind.")),
        shot(5.0, ["hanuman", 0.95, 1.5, 1.6], ["hanuman", 0, 1.6, 0], to=["hanuman", 0.8, 1.5, 1.4], fov=34, speaker="hanuman", do={"hanuman": {"clip": "Idle_Talking", "bend": 0.12}, "rama": {"clip": "Idle"}}, says=("Hanuman", "I did not know which leaf it was, my lord.")),
    ])

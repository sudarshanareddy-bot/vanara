"""The Waking Giant, first part: the ridge. Rama sends Ravana home; Kumbhakarna is woken; the host runs, and Angada makes it stand.
The line itself: slice/extras/hold_line.gd. The second part: waking_2.py."""
from base import *

L = Level("waking_1", 10, "The Waking Giant", [(0, 0, 8), (0, 34, 0), (0, 58, 7), (0, 84, 0), (0, 114, 11), (0, 152, 0), (0, 180, 9), (0, 196, 9)], number=76, realm="field", sky=("evening", "clouds"),
          source="Valmiki's Ramayana, Yuddha Kanda 59 to 66", intro="Ravana has come out to fight in person. By evening he has nothing left in his hands.", goal="Bring the army to a halt", wide=4.0)
L.d["land_look"] = {"earth": [0.95, 1.4, 1.65], "grass": 0.62, "thin": 0.45, "dead": 0.15, "stone": [0.98, 0.95, 0.9], "moss": 0.3, "low_a": [0.13, 0.19, 0.06], "low_b": [0.27, 0.30, 0.11], "dread": 0.1}  # trodden meadow, not burnt land
L.d["land"] = {"middle": [0, 102], "half": [48, 138]}
# ------------------------------------------------ the ridge: rock on both sides, narrow, wide, wider. mount: 14 m from its middle to its foot
RIM = [(-24, 21), (26, 21), (30, 17), (40, 17), (50, 26), (72, 27), (78, 26), (92, 26), (102, 32), (126, 33), (138, 34), (164, 34), (176, 38), (236, 38)]
for k, (a, b) in enumerate(zip(RIM, RIM[1:])):
    for s in (-1, 1):
        L.mount((s * a[1], a[0]), 14, 13 + (k * 5 + s) % 6, to=(s * b[1], b[0]), flat=8.5, step=0)
L.hill(5, 0, 0, 3.6, 2.4)
L.lamp("rear", "The Rear of the Army", 0, 5, 1)
L.lamp("ridge", "The Ridge", 2, 5, 0)
L.lamp("hill", "Below Laghu's Hill", 4, 8, 7)

# ------------------------------------------------ Go home and rest
dust = [0.1, "dust", [0, 0.3, 14], 3.0]
L.scene("home", "Go Home and Rest", 0, {
    "ravana": {"look": "ravana", "at": [0, 13], "face": [0, 0], "armed": False, "unarmed": True}, "rama": {"look": "prince", "tint": "9db2c8", "at": [0, 1.5], "face": [0, 13], "bow": True},
    "lakshmana": {"look": "prince", "tint": "d8b070", "at": [-2.6, 0.0], "face": [0, 13], "bow": True}, "hanuman": {"look": "hanuman", "at": [2.9, 0.2], "face": [0, 13]},
    "nila": {"look": "chapala", "tint": "e8703c", "at": [-1.3, -3.0], "face": [0, 13]}, "angada": {"look": "runner", "at": [0.9, -3.2], "face": [0, 13], "clip": "Idle"}, "wreck": {"look": "prop:chariot", "at": [3.6, 16.5], "face": [9, 20]}}, [
    shot(5.0, [-5.5, 1.3, 5.0], [0.6, 1.3, 13], [-4.6, 1.2, 6.0], fov=42, fx=[dust, [0.1, "sound:wind"]], do={"rama": {"pose": ["Bow_Draw", 0.9, 1.0]}, "ravana": {"clip": "Idle"}}),
    shot(4.0, [1.5, 1.6, 4.4], [0.0, 1.5, 1.5], [1.3, 1.6, 4.0], fov=34, do={"rama": {"pose": [], "clip": "Idle", "blend": 0.8, "eyes": "ravana"}}),
    shot(5.0, [1.1, 1.7, 3.8], [0, 1.6, 1.5], says=["Rama", "You have fought hard today, and you are tired."], fov=32, speaker="rama", do={"rama": {"clip": "Talk_1", "eyes": "ravana"}}),
    shot(3.6, [-1.4, 2.0, 7.6], [0, 2.4, 13], [-1.2, 2.0, 8.0], fov=34, do={"ravana": {"clip": "Idle", "eyes": "rama"}, "rama": {"clip": "Idle"}}),
    shot(5.2, [0.7, 1.7, -1.2], [0, 1.6, 6], says=["Rama", "Go home. Rest. Come back tomorrow with a new chariot."], fov=36, speaker="rama", do={"rama": {"clip": "Talk_2"}}),
    shot(6.5, [-0.5, 1.6, -2.2], [0, 1.4, 14], [-0.5, 1.6, -1.8], fov=36, do={"rama": {"clip": "Idle"}, "ravana": {"face": [0, 60], "turns": 1.2, "go": [0, 0, 22.5], "over": 6.4, "steps": True, "clip": "Walk"}}),
    shot(4.6, [0.6, 1.5, -0.9], [-1.0, 1.45, -3.0], says=["Nila", "He could have ended it! Why did he let him go?"], fov=36, speaker="nila", do={"nila": {"face": "angada", "clip": "Idle"}, "angada": {"face": "nila"}, "ravana": {"from": [0, 0, 26], "clip": "Walk", "go": [0, 0, 31], "over": 4.6, "steps": True, "soft": [0, 0]}}),
    shot(5.0, [-1.6, 1.5, -1.0], [0.8, 1.45, -3.1], says=["Angada", "He had nothing in his hands."], fov=34, speaker="angada", do={"angada": {"eyes": [0, 1.5, 30]}, "nila": {"eyes": "angada"}, "ravana": {"from": [0, 0, 33], "clip": "Walk", "go": [0, 0, 38], "over": 5.0, "steps": True, "soft": [0, 0]}}),
], goal="Go to Rama")

# ------------------------------------------------ The brother who sleeps: at night, in the yard behind the wall
HALL = (0, 224)
K = 15.0  # where he sits
L.d["buildings"] += [["pillared_hall", 0, 240, 0, 1.5, {"stone": "lanka", "bays": [5, 2], "open": True, "high": 7, "solid": False}]]
L.extra("feast", "supper", (0, 222))
L.scene("brother", "The Brother Who Sleeps", 0, {
    "kumbhakarna": {"at": [0, 5], "face": [0, -20], "clip": "Idle"}, "ravana": {"look": "ravana", "at": [0.8, -9.5], "face": [0, 5], "armed": False},
    "f1": {"look": "lamp", "at": [-3.6, -7]}, "f2": {"look": "lamp", "at": [3.8, -6]}}, [
    shot(5.5, [2.8, 1.2, -15.0], [0, 6.5, 4], [2.4, 1.2, -14.0], says=["Kumbhakarna", "You never wake me up if things are going well. What have you done?"], fov=56, sky=["night", "clear"], speaker="kumbhakarna", do={"kumbhakarna": {"clip": "Idle", "eyes": "ravana"}}),
    shot(3.2, [1.6, 1.9, -6.0], [0.8, 1.9, -9.5], says=["Ravana", "I took a woman."], fov=32, speaker="ravana", do={"ravana": {"clip": "Idle"}}),
    shot(3.2, [-2.6, 8.6, -5.6], [0, 11.0, 5], says=["Kumbhakarna", "Whose wife?"], fov=44, speaker="kumbhakarna", do={"kumbhakarna": {"eyes": "ravana"}}),
    shot(3.6, [2.4, 2.5, -5.4], [0.8, 2.65, -9.5], [2.2, 2.5, -5.8], fov=34, do={"ravana": {"eyes": [0, 0, -5], "bend": 0.12}}),
    shot(3.4, [-2.4, 8.4, -5.8], [0, 11.0, 5], says=["Kumbhakarna", "What did Vibhishana say?"], fov=42, speaker="kumbhakarna"),
    shot(5.0, [-0.6, 1.9, -6.2], [0.8, 1.9, -9.5], says=["Ravana", "That I should give her back. He's over there now, with them."], fov=32, speaker="ravana", do={"ravana": {"bend": 0.0, "eyes": "kumbhakarna"}}),
    shot(6.4, [2.4, 8.6, -6.0], [0, 11.0, 5], [2.0, 8.8, -5.4], says=["Kumbhakarna", "Then the smallest of us was the cleverest. You're wrong, brother. You were wrong on the first day, and on every day since then."], fov=42, speaker="kumbhakarna"),
    shot(4.0, [1.7, 1.9, -6.2], [0.8, 1.9, -9.5], says=["Ravana", "Did you get up to tell me that?"], fov=32, speaker="ravana"),
    shot(5.5, [1.6, 1.0, -14.0], [0, 6.0, 3], [1.4, 0.9, -14.6], till=[0, 8.0, 3], fov=60, fx=[[1.4, "quake", [0, 0, 4], 0.7], [1.4, "dust", [0, 0.3, 3], 3.0]], do={"kumbhakarna": {"go": [0, 0, 1.6], "over": 2.4, "clip": "Walk", "rate": 0.4}}),
    shot(4.0, [-2.0, 7.4, -9.0], [0, 10.8, 1.6], says=["Kumbhakarna", "No. Where's my spear?"], fov=44, speaker="kumbhakarna", do={"kumbhakarna": {"clip": "Idle"}}),
], goal="Wait for the night", area=[0, 0, 200])
L.d["tasks"][-1]["at"] = list(HALL)

# ------------------------------------------------ The truth this time
L.d["looms"] = {"who": "kumbhakarna", "face": [0, 60], "at": [[["done:truth"], [-16, 246, 11.5]], [["done:stays"], [-13, 236, 11.5]], [["done:wall"], [-13, 230, 11.5]]]}
run = {"r%d" % i: {"look": "runner", "tint": ("ffffff", "e0c8a8", "c8c0b8")[i % 3], "at": [-5 + 2.1 * i, 48 + (i * 7) % 12], "face": [0, -60], "clip": "Jog_Fwd"} for i in range(6)}


def runs(t0, secs, v=5.0):
    return {"r%d" % i: {"from": [(-5 + 2.1 * i) * 0.8, 0, 46 + (i * 7) % 12 - v * t0], "go": [(-5 + 2.1 * i) * (0.8 if abs(-5 + 2.1 * i) > 1.5 else 2.4), 0, 46 + (i * 7) % 12 - v * (t0 + secs)], "over": secs, "ease": False, "rate": 1.4} for i in range(6)}


L.scene("truth", "The Truth This Time", 0, {
    "kumbhakarna": {"size": 1.6, "at": [-14, 232], "face": [0, 0], "clip": "Idle"}, "vibhishana": {"look": "prince", "tint": "6a86a0", "at": [-1.5, 1.0], "face": [0, 60]}, "angada": {"look": "runner", "at": [0, 0], "face": [0, 60], "clip": "Idle"},
    "nala": {"look": "runner", "tint": "c8b088", "at": [2.4, 26], "face": [0, -60], "clip": "Jog_Fwd"}, **run}, [
    shot(6.5, [1.0, 3.4, 160], [-9, 13, 236], [1.0, 3.6, 162], fov=30, sky=["morning", "clouds"], fx=[[0.6, "quake", [-14, 0, 200], 0.5], [2.6, "quake", [-14, 0, 200], 0.7], [4.6, "quake", [-14, 0, 200], 0.9], [0.5, "sound:drone", -2.0, 0.6]],
         do={"kumbhakarna": {"from": [-14, -3.0, 232], "go": [-14, 8, 232], "over": 3.6}}),
    shot(5.6, [1.0, 1.7, 1.9], [-1.5, 1.6, 1.0], says=["Vibhishana", "Kumbhakarna. My brother. Tell them that it's a machine, made of wood. Then they won't be afraid."], fov=34, speaker="vibhishana", do={"vibhishana": {"face": "angada", "clip": "Talk_1"}, "angada": {"face": "vibhishana"}}),
    shot(3.4, [-1.5, 1.6, 3.0], [0.1, 1.5, 0], [-1.3, 1.6, 2.7], fov=32, do={"angada": {"face": [0, 60], "eyes": [0, 1, 40]}, **runs(0, 3.4)}),
    shot(4.6, [-1.3, 1.5, 2.6], [0.1, 1.5, 0], says=["Angada", "No. I won't tell anybody again that it isn't so bad."], fov=32, speaker="angada", do={"angada": {"eyes": "vibhishana"}, "vibhishana": {"clip": "Idle"}}),
    shot(5.4, [2.6, 1.0, 5.2], [0, 1.6, 0], [2.2, 1.0, 4.6], says=["Angada", "He's real! He's as big as he looks, and I'm afraid too! Stay where you are!"], fov=44, speaker="angada", do={"angada": {"face": [0, 60], "eyes": [0, 2, 20]}, "vibhishana": {"from": [-3.4, 0, -1.6]}, **runs(5.4, 5.4)}),
    shot(3.0, [-3.2, 1.5, 3.4], [0.8, 1.2, 1.2], fov=42, do={"nala": {"from": [1.5, 0, 9], "go": [0.85, 0, 0.5], "over": 2.2, "steps": True, "clip": "Jog_Fwd", "then": "Idle"}, "angada": {"eyes": "nala"}}, cues=[[2.0, "angada", {"face": "nala", "hands": "arm:nala"}]]),
    shot(3.6, [-1.2, 1.6, 2.4], [0.7, 1.45, 0.5], says=["Nala", "Let me go! Over the bridge! Home!"], fov=34, speaker="nala", do={"nala": {"face": [0, -20], "clip": "Idle"}, "angada": {"face": "nala"}}),
    shot(5.4, [-0.7, 1.6, 2.9], [0.2, 1.5, 0.1], says=["Angada", "You built that bridge to bring Sita home. Do you want to run back over it without her?"], fov=34, speaker="angada", do={"angada": {"hands": {}}, "nala": {"face": "angada"}}),
    shot(5.0, [2.6, 1.6, 3.4], [0.5, 1.4, 0.3], [2.4, 1.6, 3.1], fov=40, do={"nala": {"face": [0, 60], "turns": 1.4, "bend": 0.12}, "angada": {"eyes": "nala"}}),
], goal="Look towards Lanka", sky={"time": "day", "weather": "clouds"})
L.d["sky"]["changes"][-1]["after"] = "home"

# ------------------------------------------------ the line, three times
SAYS = ["He's as big as a mountain!", "Over the bridge! Quick!", "Nobody can fight that!", "My children are at home!", "Why are you standing there?", "Run, son of Vali!"]
L.extra("hold_line", "notch", (0, 34), wide=6.6, when=["done:truth"], opens=["s_notch"], pace=4.0, n=9, says=SAYS, crowd=9, hint="He cannot hold alone")
L.step("solve", "s_notch", "Take Him by the Arm", 1, "Stop them where the rocks stand close", area=[0, 34, 9], entry=[0, 24], done=("One stands", "And whoever runs into him stands too."))
L.extra("hold_line", "gap", (0, 85), wide=24.0, when=["done:s_notch"], opens=["s_gap"], pace=4.6, n=15, says=SAYS, hint="The stream has swept him away. Whoever stands needs the rock beside him, or a hand to hold")
L.step("solve", "s_gap", "From the Rock Outwards", 3, "Close the line from rock to rock", area=[0, 85, 13], entry=[0, 74], done=("Four stand, and then forty", "Each one who turns round shames another into turning."))
L.fight("hunted", "The Hunted", 4, "warrior scout archer warrior scout brute", "Defend those who run", late=True, mix=False, done=("They saw it", "It is hard to run past somebody who stands still."))
L.stand("laghu", 5, 0, 0, face=(0, 200))
L.keep.append([-5, 147, 6])  # nothing before the camera
L.keep.append([11, 155, 4])
L.scene("stays", "The One Who Stays", 5, {
    "laghu": {"look": "runner", "at": [0, 0], "face": [0, 20]}, "angada": {"look": "runner", "at": [-5.6, -1.0], "face": "laghu", "clip": "Idle"}, "bear": {"look": "jambavan", "tint": "c8a080", "at": [2.5, 22], "face": [0, -20]},
    **{"r%d" % i: {"look": "runner", "tint": ("ffffff", "e0c8a8", "c8c0b8")[i % 3], "at": [(-1) ** i * (6 + i), 24 + i * 2], "face": [0, -40], "clip": "Jog_Fwd"} for i in range(6)}}, [
    shot(5.0, [-6.5, -1.15, -5.0], [0, 0.45, 2], [-6.0, -1.15, -4.6], says=["Angada", "Laghu! Why are you still up here?"], fov=46, speaker="angada", do={"angada": {"eyes": "laghu"}, **{"r%d" % i: {"go": [(-1) ** i * (7 + i), 0, i * 2 - 2], "over": 5.0, "ease": False, "rate": 1.4} for i in range(6)}}),
    shot(4.8, [-1.8, 1.25, 2.8], [0, 1.0, 0], says=["Laghu", "I can't run. So I thought I might as well stay."], fov=34, speaker="laghu", do={"laghu": {"face": "angada"}}),
    shot(4.4, [-1.6, 1.45, -4.2], [2.0, -0.75, 9], fov=44, do={"laghu": {"face": [2, 20]}, "bear": {"from": [2.6, 0, 17], "go": [2.2, 0, 7.4], "over": 3.8, "steps": True, "clip": "Walk", "then": "Idle"}}),
    shot(4.6, [0.6, -0.45, 4.6], [2.2, -0.75, 7.4], says=["Old Bear", "Well, now I can't go on running either."], fov=36, speaker="bear", do={"bear": {"eyes": "laghu"}}),
    shot(5.0, [-5.0, -0.35, 10.5], [0.6, -0.15, 1.5], [-4.6, -0.35, 10.0], fov=44, do={"bear": {"from": [1.2, 0, 4.9], "face": [0, 30], "clip": "Idle"}, "laghu": {"face": [0, 30], "clip": "Wave"}, "angada": {"face": [0, 30]}}),
], goal="Climb up to Laghu", dx=0, dz=0, area=[0, 150, 7])
L.gone("laghu", "never")
L.extra("hold_line", "hill", (0, 153), wide=40.0, when=["done:hunted"], opens=["s_hill"], pace=6.0, run=10.0, n=20, bears=3, alone=6.0, rocks=[[-3.4, 3.4, ["done:stays"]]], says=SAYS, crowd=18,
        hint="Here nobody runs near the rocks. The line has to begin somewhere in the middle")
L.step("solve", "s_hill", "Laghu's Hill", 5, "Close the line, from Laghu's hill to both sides", area=[0, 153, 21], entry=[0, 142], done=("The whole ridge stands", "From one side to the other they are looking at Laghu."), sky={"time": "day", "weather": "clouds"})
L.step("line", "wall", "The Army Turns Round", 6, "Drive the rakshasas back to the wall", **{"from": [0, 166], "to": [0, 200], "wide": 16, "kinds": ["warrior", "warrior", "archer", "scout", "brute"], "most": 5, "need": 12, "begin": 0.35, "cries": ["For Sita!", "Stand! Stand with Angada!", "Victory to Rama!"]},
       done=("The ground shakes", "The army has gone silent. All of them are looking up."))
# ------------------------------------------------ Lanka
L.d["buildings"] += [["lanka_gate", 0, 214, 3.14, 1.0]] + [["lanka_wall", s * x, 214, 3.14, 1.0] for x in (13.6, 23.4, 33.2) for s in (-1, 1)]
L.extra("find", "jar", (-15.5, 120), what="jar", yaw=30, size=2.2, tip="Look", says="Wine. Somebody emptied that before breakfast, and it wasn't the only one.", tells="A jar as tall as a man")
L.d["litter"] = [["arrows", 4, 12, 20], ["wreck", -9, 60, 75], ["banner", 8, 66, 40], ["shield", 6, 104, 10], ["arrows", -7, 108, 190], ["chariot", 13, 122, 300], ["black_banner", -11, 188, 20], ["arrows", 10, 176, 80], ["wheel", -6, 172, 0]]
# the host comes towards him: from behind him one sees it come, how wide the gaps are, and Lanka with the giant
L.view("behind", (0, 31), (24, 22), yaw=0, shows=20, tilt=22)
L.view("behind", (0, 82), (32, 27), yaw=0, shows=30, tilt=30)
L.view("behind", (0, 146), (40, 35), yaw=0, shows=36, tilt=30)
L.view("behind", (0, 194), (40, 13), yaw=0, shows=24, tilt=14)
L.epilogue(7, {"kumbhakarna": {"size": 1.6, "at": [-14, 8, 30], "face": [-4, 0], "clip": "Walk"}, "angada": {"look": "runner", "at": [0, 0], "face": [0, 14], "clip": "Idle"}, "nala": {"look": "runner", "tint": "c8b088", "at": [-2.2, -1.6], "face": [0, 14]}, "bear": {"look": "jambavan", "tint": "c8a080", "at": [2.4, -1.8], "face": [0, 14]}}, [
    shot(6.0, [3.2, 0.9, -6.5], [-9, 13.0, 24], [2.8, 0.8, -6.0], fov=58, fx=[[1.0, "quake", [0, 0, 24], 0.9], [3.6, "quake", [0, 0, 22], 1.2], [0.2, "sound:drone", -2.0, 0.5]], do={"kumbhakarna": {"go": [-14, 8, 25], "over": 6.0, "rate": 0.27}}),
    shot(5.0, [1.8, 1.4, 3.4], [0, 1.5, 0], [1.6, 1.4, 3.0], fov=38, do={"angada": {"eyes": [0, 10, 24]}, "nala": {"eyes": [0, 10, 24]}, "bear": {"eyes": [0, 10, 24]}}, fx=[[1.2, "quake", [0, 0, 18], 1.2]])])
L.ending("They Stood", "Nobody runs any more. Now he comes.")
L.done()

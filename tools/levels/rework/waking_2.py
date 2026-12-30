"""The Waking Giant, second part: the plain. Ropes, fallen pillar stones, and Kumbhakarna. The ropes: slice/extras/rope_stones.gd,
the giant: slice/boss/kumbha.gd, his numbers: tools/levels/bosses.py "kumbha". The first part: waking_1.py."""
from base import *

L = Level("waking_2", 10, "The Waking Giant", [(0, 0, 8), (3, 28, 8), (0, 52, 7), (0, 92, 0)], number=78, realm="field", sky=("day", "clouds"),
          source="Valmiki's Ramayana, Yuddha Kanda 67", intro="He is coming over the plain, slowly, and three hundred hands are tying ropes.", goal="Bring Kumbhakarna to his knees", wide=4.0)
L.d["land_look"] = {"earth": [0.95, 1.4, 1.65], "grass": 0.62, "thin": 0.45, "dead": 0.15, "stone": [0.98, 0.95, 0.9], "moss": 0.3, "low_a": [0.13, 0.19, 0.06], "low_b": [0.27, 0.30, 0.11], "dread": 0.1}  # trodden meadow, not burnt land
L.d["land"] = {"middle": [0, 54], "half": [50, 84]}
for s in (-1, 1):  # broken ground on both sides, open to the plain
    L.mount((s * 34, -24), 16, 11 + s, to=(s * 27, 34), flat=6, step=5)
    L.mount((s * 27, 34), 13, 9 - s, to=(s * 44, 58), flat=5, step=5)
L.lamp("rope", "Where the Ropes Are Tied", 0, 5, 1)
L.lamp("plain", "The Edge of the Plain", 2, 4, -3)
# ------------------------------------------------ One breath
sit = {"clip": "Sit"}
L.scene("breath", "One Breath", 0, {
    "rock": {"look": "thing:leaning_rock", "at": [0, -0.6]}, "sugriva": {"look": "king", "tint": "f2d2a4", "at": [-0.75, 0.3], "face": [-0.4, 9], "clip": "Sit"}, "angada": {"look": "runner", "at": [0.75, 0.3], "face": [0.4, 9], "clip": "Sit"},
    "coil": {"look": "prop:rope", "at": [0.0, 1.0]}, "coil2": {"look": "prop:rope", "at": [-1.9, 1.3]}}, [
    shot(4.6, [3.4, 1.4, 5.2], [0, 0.8, 0.2], [2.9, 1.3, 4.6], fov=40),
    shot(5.0, [-0.2, 1.1, 2.7], [-0.7, 0.95, 0.3], says=["Sugriva", "There's something you should know. In case he treads on me today."], fov=36, speaker="sugriva", do={"sugriva": {"clip": "Sit_Talk"}}),
    shot(6.4, [0.5, 1.15, 2.4], [-0.7, 0.95, 0.3], says=["Sugriva", "When the stone rolled in front of that cave, I thought that my brother was dead. I cried. That's true. I always tell people that part."], fov=34, speaker="sugriva"),
    shot(3.4, [-1.9, 1.1, 1.9], [-0.7, 0.85, 0.3], [-1.8, 1.1, 1.8], fov=34, do={"sugriva": {"clip": "Sit_Low"}}),
    shot(4.0, [-0.1, 1.05, 2.2], [-0.7, 0.95, 0.3], says=["Sugriva", "But for one breath I was glad."], fov=32, speaker="sugriva", do={"sugriva": {"eyes": [0.5, 0.2, 2.5]}}),
    shot(4.0, [-0.6, 1.2, 2.3], [0.75, 0.95, 0.3], fov=34, do={"angada": {"clip": "Sit_Hear", "eyes": "sugriva"}}),
    shot(7.0, [0.6, 1.15, 2.6], [-0.65, 0.95, 0.3], says=["Sugriva", "I'd been the small one all my life. For one breath I wasn't any more. When he came back, he looked at me, and I think he saw it."], fov=36, speaker="sugriva", do={"sugriva": {"clip": "Sit_Talk"}}),
    shot(3.4, [-0.6, 1.2, 2.3], [0.75, 0.95, 0.3], says=["Angada", "Why are you telling me that?"], fov=34, speaker="angada"),
    shot(3.4, [0.5, 1.1, 2.3], [-0.7, 0.95, 0.3], says=["Sugriva", "You told everybody yours."], fov=34, speaker="sugriva", do={"sugriva": {"eyes": "angada"}}),
    shot(6.0, [-0.5, 1.15, 2.4], [0.75, 0.95, 0.3], says=["Angada", "He shouldn't have driven you out. Not for one breath."], fov=34, speaker="angada", do={"angada": {"clip": "Sit_Talk"}}),
    shot(2.6, [0.5, 1.1, 2.3], [-0.7, 0.95, 0.3], says=["Sugriva", "No."], fov=32, speaker="sugriva", do={"sugriva": {"clip": "Sit_Low"}}),
    shot(6.4, [2.4, 1.2, 3.9], [0, 0.85, 0.3], [2.1, 1.15, 3.6], says=["Angada", "I stood in front of Rama's cave with a mace for longer than that."], fov=38, speaker="angada", do={"angada": {"eyes": [0, 0.4, 3]}}),
], goal="Sit down with Sugriva", area=[0, 0, 6])
# ------------------------------------------------ one small stone, one rope
L.stand("nala", 1, -4.6, -5.0, face=(3, 28))
L.extra("rope_stones", "wagon", (3, 28), kind="wagon", size=1.9, stones=[[-1.6, 31.0, 70]], companies=[[3.0, 22.4]], men=5, when=["done:breath"], opens=["s_wagon"], **{"from": [3.4, 37.5], "to": [3.4, 31.5]})
L.step("solve", "s_wagon", "Something That Stands Fast", 1, "Help them hold the wagon", area=[3, 28, 10], entry=[1, 21], intro="They pull, and the wagon pulls them. An old stone lies beside the way.")
L.says("ropes", "nala", 2, """
nala: Did you see that? They were nearly dragged off their feet, and that stone didn't even notice.
angada: The old gate stood out there on the plain. Its pillars are still lying in the grass.
nala: They're heavy.
angada: They only have to stand. Your people hold the ropes, and I'll run them round his legs.
nala: And if he treads on a stone?
angada: Then I'll put it up again.
""", goal="Speak with Nala", dx=-1.6, dz=1.2)
# ------------------------------------------------ Kumbhakarna
L.scene("mountain", "There's One Who Isn't Running", 2, {"kumbhakarna": {"at": [0, 40], "face": [0, 0], "clip": "Walk"}, "angada": {"look": "runner", "at": [0, 6], "face": [0, 40], "clip": "Idle"}}, [
    shot(6.0, [-3.0, 0.5, 1.6], [0, 6.0, 30], [-2.6, 0.5, 2.0], fov=60, fx=[[0.9, "quake", [0, 0, 30], 0.8], [3.4, "quake", [0, 0, 26], 1.1], [5.6, "quake", [0, 0, 22], 1.3]], do={"kumbhakarna": {"go": [0, 0, 22], "over": 6.0, "ease": False, "rate": 0.4}}),
    shot(5.4, [-1.8, 1.4, 1.8], [0, 9.0, 20], says=["Kumbhakarna", "There's one who isn't running. Whose son are you, little one?"], fov=62, speaker="kumbhakarna", do={"kumbhakarna": {"from": [0, 0, 20], "clip": "Idle", "bend": 0.25, "eyes": "angada"}}),
    shot(3.0, [1.4, 1.7, 9.0], [0, 1.5, 6], says=["Angada", "Vali's."], fov=34, speaker="angada", do={"angada": {"eyes": [0, 10, 20]}}),
    shot(7.0, [2.2, 7.4, 10.0], [0, 10.4, 20], [1.9, 7.6, 10.6], says=["Kumbhakarna", "Ah. He carried my brother round four seas. I slept through it. I've always been sorry about that."], fov=46, speaker="kumbhakarna"),
], goal="Go out to meet him", area=[0, 54, 6])
B = L.way[3]
import math as M
def ring(r, deg): return [r1(B[0] + r * M.sin(M.radians(deg))), r1(B[1] + r * M.cos(M.radians(deg)))]
L.extra("rope_stones", "ropes", (0, 92), kind="giant", size=3.6, men=4, when=["done:mountain"], stones=[ring(15, a) + [a + 60] for a in (20, 95, 160, 225, 300)],
        companies=[ring(24, a) for a in (190, 70, 310)], towers=[ring(17, 130) + [310], ring(17, 262) + [80]])
L.boss("kumbha", 3, "Bring Kumbhakarna to his knees", lamp="plain", ring=29.0, burnt=26.0, ground="kumbhakarna", wake=27)
L.d["buildings"] += [["lanka_gate", 0, 136, 3.14, 1.0]] + [["lanka_wall", s * x, 136, 3.14, 1.0] for x in (13.6, 23.4, 33.2, 43.0) for s in (-1, 1)]
L.d["litter"] = [["arrows", 6, 14, 20], ["wheel", -6, 18, 75], ["banner", 9, 40, 40], ["shield", -8, 44, 10], ["arrows", -5, 60, 190], ["black_banner", 16, 62, 20]]
# ------------------------------------------------ The shoulder
L.epilogue(3, {
    "kumbhakarna": {"at": [0, 12], "face": [0, 0], "clip": "Idle"}, "rama": {"look": "prince", "tint": "9db2c8", "at": [0, -8.0], "face": [0, 12], "bow": True}, "angada": {"look": "runner", "at": [-3.4, -8.6], "face": [0, 12], "clip": "Idle"},
    "vibhishana": {"look": "prince", "tint": "6a86a0", "at": [2.8, -9.6], "face": [0, 12]}, "arrow": {"look": "arrow", "at": [0, -30, 0], "hidden": True}}, [
    shot(5.6, [-1.7, 0.9, -14.5], [0, 5.0, 10], [-1.6, 0.9, -13.4], fov=58, sky=["evening", "clouds"], do={"kumbhakarna": {"kneel": 1, "eyes": "rama"}, "rama": {"from": [0, 0, -13], "go": [0, 0, -8], "over": 4.6, "steps": True, "clip": "Walk"}}),
    shot(5.0, [2.0, 3.4, -2.0], [0, 8.4, 11], says=["Kumbhakarna", "You're Rama. They say you sent my brother home to rest."], fov=50, speaker="kumbhakarna"),
    shot(2.8, [1.4, 1.7, -5.6], [0, 1.6, -8], says=["Rama", "Yes."], fov=32, speaker="rama", do={"rama": {"clip": "Idle", "eyes": [0, 9, 11]}}),
    shot(5.0, [-1.6, 5.2, 1.0], [0, 8.6, 11.6], says=["Kumbhakarna", "That was nobly done. But I'm not going home."], fov=46, speaker="kumbhakarna"),
    shot(3.2, [-1.2, 1.7, -5.8], [0, 1.6, -8], says=["Rama", "I know."], fov=32, speaker="rama"),
    shot(5.6, [1.3, 1.6, -7.0], [2.7, 1.55, -9.5], [1.4, 1.6, -7.2], fov=34, do={"rama": {"eyes": "vibhishana"}, "vibhishana": {"eyes": "rama"}}, cues=[[2.6, "vibhishana", {"clip": "Bow_Head", "eyes": [2.6, 0, -6]}]]),
    shot(4.6, [1.6, 1.4, -5.4], [0, 1.5, -7.8], [1.3, 1.4, -5.8], fov=36, do={"rama": {"pose": ["Bow_Draw", 0.3, 1.05], "eyes": [0, 9, 11]}, "arrow": {"show": True, "draw": "rama", "glow": [0.05, 0.6]}}),
    shot(7.4, [17.0, 1.6, 7.0], [0, 5.5, 13], [18.0, 2.0, 8.0], till=[0, 2.4, 19], fov=56, do={"arrow": {"show": False}, "rama": {"pose": ["Bow_Draw", 1.1, 1.5]}, "kumbhakarna": {"kneel": 0, "clip": "Idle", "lies": 3.6, "wait": 1.4, "bend": 0.0}},
         fx=[[0.05, "sound:bolt", 0.0, 0.5], [0.1, "sound:wind"], [5.0, "quake", [0, 0, 18], 1.8], [5.0, "dust", [-3, 0.3, 17], 5.0], [5.1, "dust", [3, 0.3, 20], 5.0], [5.2, "dust", [0, 0.3, 24], 5.0], [5.05, "sound:slam", 4.0, 0.4]]),
    shot(6.4, [-9.0, 1.8, 3.0], [0, 1.6, 13], [-10.0, 2.4, 2.0], fov=48, sky=["dusk", "clouds", 5.0], do={"kumbhakarna": {"lies": 0.01, "wait": -1.0}, "rama": {"pose": [], "clip": "Idle", "bend": 0.12}, "vibhishana": {"clip": "Walk", "from": [2.8, 0, 1.0], "go": [2.9, 0, 8.6], "over": 6.0, "steps": True, "face": [0, 14]}, "angada": {"bend": 0.12}}),
    shot(7.0, [7.6, 2.7, 11.2], [3.4, 1.5, 17.2], [7.0, 2.7, 10.8], says=["Vibhishana", "When I was small, I used to sit up here. You can see the whole of Lanka."], fov=42, speaker="vibhishana", do={"vibhishana": {"from": [4.6, 0, 17.2], "face": [0, 18.4], "clip": "Idle", "bend": 0.15}, "rama": {"from": [-0.4, 0, 2.0], "face": [1, 12]}, "angada": {"from": [6.6, 0, 19.5], "face": [2, 18]}}),
    shot(6.0, [12.0, 2.2, 8.0], [3.0, 1.6, 17.0], [13.5, 3.0, 6.0], fov=44, sky=["night", "clear", 6.0], do={"angada": {"clip": "Sit"}})])
L.ending("The Shoulder", "Nobody cheers. Angada stays with him until it is dark.", quiet=False)
L.done()

"""The scenes of chapter 10, Indrajit's Last Rite. Words: /mnt/project-files/script/new/chapter-10.md.
tools/levels/rework/rite_1.py and rite_2.py take them from slice/stories/scenes/: run those again afterwards."""
from stage import *

NAMES["indrajit"] = "Indrajit"
LOOK["indrajit"] = "indrajit"
TALL["indrajit"], TALL["vibhishana"] = 2.02, 1.74
V = {"tint": "6a86a0"}

# ---- What Hanuman saw. The rows of the host stand to both sides of him (folk of the level); he comes from +z.
s = Stage("rite_hanuman_saw", "The field at noon, flat for 12 m along +z. Hanuman comes through the rows from +z.", {
    "rama": (None, 0, 0, "hanuman"), "lakshmana": (None, -1.5, -0.3, "hanuman"), "angada": (None, 1.7, 0.3, "hanuman"), "sugriva": (None, 2.9, -0.5, "hanuman"), "hanuman": (None, 0, 9.2, "rama")})
s.shot(7.0, raw([-1.5, 2.1, -3.4], [0.3, 1.3, 5.5], to=[-1.4, 2.0, -3.0]), None, {"hanuman": {"walk": (0, 4.7), "speed": 0.72, "soft": [0.0, 0.3]}}, fov=40)
s.shot(5.4, on("hanuman", 24, 2.6), None, {"hanuman": {"walk": (0, 1.9), "speed": 0.66, "soft": [0.0, 0.6]}, "rama": {"eyes": "hanuman"}}, fov=34)
s.shot(6.0, over("rama", "hanuman", -1), ("hanuman", "Indrajit had her on his chariot. I was twenty steps away."), {"hanuman": {"clip": "Hear_1", "face": "rama", "eyes": [0.5, 0.2, 0.9]}})
s.shot(5.6, raw([-1.35, 1.35, 1.15], [0.0, 1.62, 1.9], to=[-1.25, 1.35, 1.1]), ("hanuman", "I called to him. I ran. He looked at me, and then he did it."), {"hanuman": {"clip": "Hear_1", "eyes": [0.5, 0.0, 0.7]}})
s.shot(4.4, raw([-1.75, 1.2, 1.35], [0.0, 1.62, 1.75], to=[-1.65, 1.2, 1.35]), ("hanuman", "Sita is dead."), {"hanuman": {"clip": "Bow_Head"}})
s.shot(4.6, on("rama", 16, 1.9, drift=0.88), None, {"rama": {"clip": "Idle", "eyes": "hanuman"}, "lakshmana": {"eyes": "rama"}})
s.shot(7.4, raw([2.9, 1.25, 2.5], [-0.35, 0.95, 0.0], to=[2.6, 1.2, 2.2]), None, {"rama": {"clip": "Knees_Down", "eyes": None}, "hanuman": {"at": (0.2, 2.9), "clip": "Bow_Head_Stay"}, "angada": {"at": (1.4, -1.5), "face": "rama"}, "sugriva": {"at": (2.6, -2.2), "face": "rama"}},
       [(1.5, "lakshmana", {"walk": (-0.66, 0.0), "speed": 1.2, "face": "rama", "then": "Idle"}), (1.9, "rama", {"clip": "Knees_Sink"}), (2.7, "lakshmana", {"clip": "Kneel_Down", "hands": "shoulder:rama"})], fov=36)
s.shot(6.0, raw([-4.6, 2.5, -4.0], [0.6, 0.9, 3.0], to=[-5.6, 4.0, -5.2], till=[0.6, 0.8, 5.0]), None, {}, fov=46)
s.save()

# ---- She did not know you. Hanuman sits on a stone at the edge of the camp, everybody's back is turned to Vibhishana.
s = Stage("rite_did_not_know", "The edge of the camp, flat for 6 m. Hanuman on a stone at [0, 0] looks to +z.", {
    "hanuman": (None, 0, 0, (0, 9), {"clip": "Bench"}), "stone": ("thing:seat_stone", 0, -0.12), "vibhishana": ("prince", -2.9, 5.0, "angada", V), "angada": (None, -2.0, 3.6, "vibhishana")})
s.shot(8.6, over("angada", "vibhishana", 1), ("vibhishana", "It isn't true, Angada. My brother would let Lanka burn sooner than let anybody touch her."), {"vibhishana": {"clip": "Talk_1"}})
s.shot(3.4, over("vibhishana", "angada", -1), ("angada", "Hanuman saw it."), {"angada": {"clip": "Talk_2"}, "vibhishana": {"clip": "Idle"}})
s.shot(4.8, over("angada", "vibhishana", 1), ("vibhishana", "He saw what my nephew wanted him to see."), {"vibhishana": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
s.shot(6.6, raw([3.7, 1.6, 3.9], [-0.3, 1.1, 1.0], to=[3.2, 1.45, 3.3], till=[0.0, 0.95, 0.6]), None, {"angada": {"walk": (0, 1.25), "speed": 1.25, "then": "Idle"}, "hanuman": {"clip": "Bench"}, "vibhishana": {"eyes": "hanuman"}}, [(3.9, "angada", {"clip": "Kneel_Down", "face": "hanuman", "eyes": "hanuman"})], fov=38)
s.shot(3.0, over("hanuman", "angada", -1), None, {"angada": {"clip": "Kneel", "eyes": "hanuman"}}, name="ask", ask=[["How did she look?", "look"], ["What did he say?", "said"], ["What did she do when she saw you?", "did"]])
s.shot(5.6, over("angada", "hanuman", 1), ("hanuman", "The way I remember her. Pale, and very thin."), {"hanuman": {"clip": "Bench_Talk"}}, name="look", back="ask")
s.shot(6.4, over("angada", "hanuman", 1), ("hanuman", "That she was the one we had all come for. Then he lifted his sword."), {"hanuman": {"clip": "Bench_Talk"}}, name="said", back="ask")
s.shot(3.6, over("hanuman", "angada", -1), ("angada", "What did she do when she saw you?"), {"angada": {"clip": "Kneel"}, "hanuman": {"clip": "Bench"}}, name="did")
s.shot(3.6, over("angada", "hanuman", 1), ("hanuman", "She screamed."), {"hanuman": {"clip": "Bench", "eyes": [0.6, 0.1, 1.2]}})
s.shot(4.0, over("hanuman", "angada", -1), ("angada", "Did she call you by your name?"), {"angada": {"clip": "Kneel"}})
s.shot(5.6, on("hanuman", 26, 1.6, drift=0.86), None, {"hanuman": {"clip": "Bench", "eyes": [0.5, 0.0, 1.1]}}, [(2.6, "hanuman", {"eyes": "angada"})])
s.shot(5.4, over("angada", "hanuman", 1), ("hanuman", "She looked at me, and she did not know me."), {"hanuman": {"clip": "Bench", "eyes": "angada"}})
s.shot(6.6, over("hanuman", "angada", -1), ("angada", "You sat in a tree with her for a whole night. She gave you her jewel."), {"angada": {"clip": "Kneel"}})
s.shot(6.4, raw([1.9, 0.95, 2.7], [0.0, 1.25, 0.3], till=[0.0, 1.55, 0.4]), [(3.0, "hanuman", "That was not Sita.")], {"hanuman": {"clip": "Bench_Up", "eyes": "angada"}}, [(1.8, "angada", {"clip": "Kneel_Up"})], fov=38, ends=True)
s.save()

# ---- She is alive. Where Rama fell: the same ground as the first scene.
s = Stage("rite_alive", "As rite_hanuman_saw. The dark wood lies towards +z.", {
    "rama": (None, 0, 0, (0, 9), {"clip": "Knees_Sunk"}), "lakshmana": (None, -0.66, 0.0, "rama", {"clip": "Kneel"}), "hanuman": (None, 0.3, 6.0, "rama"), "vibhishana": ("prince", 1.9, 6.4, "rama", V), "angada": (None, -1.4, 6.6, "rama")})
s.shot(6.2, raw([-2.6, 1.5, -1.6], [0.2, 1.0, 1.8], to=[-2.4, 1.45, -1.3]), None, {"hanuman": {"walk": (0.15, 1.5), "speed": 1.5, "face": "rama"}, "vibhishana": {"walk": (1.9, 2.2), "speed": 1.4, "face": "rama"}, "angada": {"walk": (-1.6, 2.3), "speed": 1.4, "face": "rama"}}, [(4.3, "hanuman", {"clip": "Knees_Down"})], fov=42)
s.shot(6.4, over("rama", "hanuman", 1), ("hanuman", "My lord. She is alive. I let myself be deceived."), {"hanuman": {"clip": "Knees_Talk", "eyes": "rama"}, "vibhishana": {"clip": "Idle"}, "angada": {"clip": "Idle"}})
s.shot(5.4, on("rama", 14, 1.7, drift=0.86), None, {"rama": {"eyes": [0.3, 0.3, 1.2]}, "hanuman": {"clip": "Knees"}}, [(1.3, "rama", {"eyes": "hanuman"})])
s.shot(5.0, on("vibhishana", 24, 1.9), ("vibhishana", "He wanted us to sit here and weep."), {"vibhishana": {"clip": "Talk_1", "eyes": "rama"}})
s.shot(8.6, on("vibhishana", -30, 2.3), ("vibhishana", "He's in the grove of Nikumbhila now, in front of his fire. If he finishes that sacrifice, nobody will be able to defeat him."), {"vibhishana": {"clip": "Point_Back"}}, [(4.4, "vibhishana", {"clip": "Talk_2"})])
s.shot(7.0, raw([-0.1, 1.3, 3.9], [-0.4, 1.0, 0.0], to=[-0.2, 1.4, 3.5], till=[-0.4, 1.35, 0.0]), None, {"rama": {"clip": "Knees_Up", "eyes": None}, "hanuman": {"at": (1.7, 1.0), "clip": "Idle", "face": "rama"}, "vibhishana": {"at": (2.6, 1.9), "clip": "Idle", "face": "rama"}, "angada": {"at": (-2.3, 0.9), "clip": "Idle", "face": "lakshmana"}, "lakshmana": {"at": (-0.95, 0.0), "eyes": "rama"}},
       [(2.4, "rama", {"face": "lakshmana"}), (3.3, "rama", {"clip": "Lift", "eyes": "lakshmana"}), (4.0, "lakshmana", {"clip": "Kneel_Up"})], fov=38)
s.shot(6.0, over("lakshmana", "rama", 1), ("rama", "Go with them, Lakshmana. End it."), {"rama": {"at": (0.3, 0), "clip": "Idle", "face": "lakshmana", "eyes": "lakshmana"}, "lakshmana": {"at": (-1.0, 0), "clip": "Idle", "face": "rama", "eyes": "rama"}})
s.save()

# ---- Uncle and nephew. The altar stands at [0, 5.2], the trunk of the banyan (2.4 m thick each way) at [0, 10.5].
s = Stage("rite_uncle", "Under the great banyan (extra great_banyan, id tree): altar at [0, 5.2], trunk at [0, 10.5].", {
    "indrajit": (None, -1.75, 5.4, (0, 5.2), {"clip": "Knees_Pray"}), "vibhishana": ("prince", 0.5, 0.6, "indrajit", V), "lakshmana": (None, -1.5, -0.9, "indrajit", {"bow": True}), "angada": (None, 2.1, -0.7, "indrajit")})
s.shot(5.6, raw([1.5, 1.95, -3.2], [-0.5, 1.4, 5.0], to=[1.3, 1.85, -2.7]), None, {}, None, fov=42, fx=[[2.6, "extra:tree:out", [0, 0, 5.2]]])
s.shot(4.8, raw([-1.75, 1.45, 1.7], [-1.75, 0.95, 5.4], till=[-1.75, 1.75, 5.4]), None, {"indrajit": {"clip": "Knees_Up"}}, [(2.4, "indrajit", {"face": "vibhishana", "eyes": "vibhishana"})], fov=40)
s.shot(6.6, over("vibhishana", "indrajit", -1), ("indrajit", "You showed them the way. You carried me when I was small, uncle."), {"indrajit": {"clip": "Talk_1"}})
s.shot(3.0, on("vibhishana", 22, 1.7), ("vibhishana", "Yes."), {"vibhishana": {"clip": "Idle", "eyes": "indrajit"}})
s.shot(6.0, on("indrajit", 14, 2.0), ("indrajit", "You stay with your own people. Even when they're wrong."), {"indrajit": {"clip": "Talk_2"}})
s.shot(8.0, on("vibhishana", -20, 1.9, drift=0.88), ("vibhishana", "First you tell them they're wrong. I did that, and your father drove me out."), {"vibhishana": {"clip": "Talk_2"}})
s.shot(5.6, raw([-0.5, 1.7, 1.5], [-1.5, 1.5, 5.4], to=[-0.55, 1.68, 1.8]), None, {"indrajit": {"clip": "Talk_Loud"}}, [(3.0, "indrajit", {"show": False})], fov=36, fx=[[2.9, "ash", [-1.75, 1.2, 5.4], 1.6], [2.9, "sound:ward", -4.0, 0.55]])
s.save()

# ---- Lakshmana's arrow. Angada has struck the trunk: the leaves are falling when it begins.
s = Stage("rite_arrow", "The same ground as rite_uncle. Begins as the leaves come down.", {
    "indrajit": (None, -3.0, 5.6, "lakshmana", {"bow": True, "clip": "Idle"}), "lakshmana": (None, 0.6, -2.6, "indrajit", {"bow": True}), "vibhishana": ("prince", 2.3, -2.2, "indrajit", V), "angada": (None, 2.6, 7.3, "indrajit"), "shaft": "thing:shaft"})
s.shot(5.4, raw([2.3, 2.0, -5.2], [-1.4, 1.5, 4.0], to=[1.9, 1.9, -4.6]), None, {"indrajit": {"show": False}}, None, fov=44, fx=[[0.05, "extra:tree:shape"]])
s.shot(4.0, raw([-1.3, 1.6, 2.2], [-3.0, 1.2, 5.6], to=[-1.5, 1.6, 2.6]), None, {}, None, fov=40)
s.shot(3.6, on("lakshmana", 30, 2.2), None, {"lakshmana": {"pose": ["Bow_Draw", 0.0, 0.7], "eyes": "indrajit"}, "vibhishana": {"at": (3.6, -3.4)}}, fov=36)
s.shot(7.8, on("lakshmana", 24, 1.8, drift=0.85), ("lakshmana", "If Rama has always told the truth, and always kept his word, then hit him."), {"lakshmana": {"pose": ["Bow_Draw", 0.7, 0.88], "eyes": "indrajit"}})
s.shot(1.1, raw([2.0, 1.9, -4.2], [-1.4, 1.5, 3.6]), None, {"lakshmana": {"pose": ["Bow_Draw", 0.9, 1.5]}, "shaft": {"show": True, "from": [0.35, 1.55, -1.7], "face": [-10, 22], "go": [-2.95, 1.45, 5.5], "over": 0.4, "ease": False}}, [(0.42, "shaft", {"show": False})], fov=40, ease=False, fx=[[0.02, "sound:bolt", 0.0, 0.7]])
s.shot(5.6, raw([-0.4, 1.3, 3.0], [-3.0, 1.2, 5.6], to=[-0.3, 1.25, 2.8], till=[-3.0, 0.6, 5.7]), None, {"indrajit": {"show": True, "clip": "Knees_Down", "eyes": "lakshmana"}, "lakshmana": {"pose": [], "clip": "Idle"}}, [(1.5, "indrajit", {"armed": False}), (1.9, "indrajit", {"clip": "Knees_Sink", "eyes": None})], fov=38, fx=[[0.05, "extra:tree:drop"]])
s.shot(6.4, raw([3.6, 2.6, -3.6], [-1.6, 1.0, 4.4], to=[4.0, 3.2, -4.2]), None, {"vibhishana": {"at": (1.4, 0.6), "walk": (-2.1, 5.05), "speed": 1.05, "face": "indrajit"}, "angada": {"eyes": "indrajit"}}, fov=44)
s.shot(6.6, raw([-0.6, 1.1, 3.2], [-2.7, 0.95, 5.4], to=[-0.8, 1.05, 3.4]), [(3.0, "vibhishana", "I held him when he was an hour old.")], {"vibhishana": {"clip": "Kneel_Down", "hands": "shoulder:indrajit", "face": "indrajit"}, "indrajit": {"clip": "Knees_Sunk"}}, fov=36)
s.shot(6.0, on("lakshmana", 26, 2.0, drift=0.9), None, {"lakshmana": {"clip": "Shamed", "eyes": [-3.0, 0.4, 5.6]}}, [(1.6, "lakshmana", {"armed": False})])
s.save()

"""Chapter 9, The Gates of Lanka: its scenes as in script/new/chapter-9.md. Run: python3 tools/stage/ch9.py, then the level's recipe."""
from stage import Stage, on, over, two, raw

# ---------------------------------------------------------------- the ridge above the plain; +z is Lanka
s = Stage("ch9_before", "The Gates of Lanka, 'Before it begins': flat top of the ridge, 8 m, Lanka towards +z.", {
    "rama": (None, 0, 2.6, (0, 60)), "lakshmana": (None, 1.7, 3.4, (0, 60)), "sugriva": (None, -2.2, 2.4, (0, 60)), "nila": (None, -1.7, -0.5, "rama"), "angada": (None, 0.0, -1.0, "rama"), "hanuman": (None, 1.7, -0.5, "rama"),
    "laghu": (None, -0.9, -2.5, "rama"), "red": "thing:cloth_red", "white": "thing:cloth_white"})
s.shot(5.0, raw([-2.9, 3.0, -7.0], [0.4, 2.2, 30], to=[-2.4, 2.8, -6.0]), None, fov=52)
s.shot(4.6, on("rama", 28, 2.4), ("rama", "Nila, the east gate. Angada, the south. Hanuman, the west."), {"rama": {"face": (0, -1), "clip": "Point"}})
s.shot(3.8, raw([2.6, 1.8, 5.0], [-0.1, 1.5, -0.5]), ("rama", "My brother and I will take the north."), {"rama": {"clip": "Talk_1", "face": "angada"}}, fov=44, heads=["angada"])
s.shot(3.0, raw([-1.4, 1.75, 4.6], [0.6, 1.6, -0.7], to=[-1.3, 1.75, 4.3]), None, {"rama": {"clip": "Idle", "eyes": "angada"}}, fov=42)
s.shot(7.4, on("rama", -20, 1.9), ("rama", "Whoever runs away, let him run. Whoever lays down his weapon is not our enemy. And nobody touches a house where people live."), {"rama": {"clip": "Talk_2"}})
s.shot(3.4, raw([0.9, 1.7, 4.2], [0.3, 1.6, -0.8]), None, {"rama": {"clip": "Idle"}, "angada": {"clip": "Namaste"}, "hanuman": {"clip": "Namaste"}, "nila": {"clip": "Namaste"}}, fov=46)
s.shot(4.0, raw([-3.0, 1.5, -0.4], [-0.4, 1.35, -1.8]), ("angada", "You're staying up here."), {"rama": {"show": False}, "lakshmana": {"show": False}, "sugriva": {"show": False}, "nila": {"show": False}, "hanuman": {"show": False}, "angada": {"at": (0, -0.9), "face": "laghu", "clip": "Idle", "eyes": "laghu"}, "laghu": {"face": "angada", "eyes": "angada"}})
s.shot(5.4, raw([0.75, 1.25, -1.25], [-0.9, 0.95, -2.5]), ("laghu", "I know. I can't run. But I can see all four gates from here, and none of you can."), {"laghu": {"clip": "Idle_Talking"}})
s.shot(3.4, raw([0.35, 1.2, -1.35], [-0.9, 0.95, -2.5]), ("laghu", "Red means that they're coming out."), {"laghu": {"clip": "Hold"}, "red": {"show": True, "in_hands": ["laghu", "R"]}})
s.shot(5.2, raw([0.35, 1.2, -1.35], [-0.9, 0.95, -2.5]), ("laghu", "White means that a gate's weak. Look up here now and then."), {"red": {"show": False}, "white": {"show": True, "in_hands": ["laghu", "R"]}})
s.shot(3.2, over("laghu", "angada", -1), None, {"angada": {"clip": "Bow_Head"}})
s.save()

# ---------------------------------------------------------------- the front rank on the plain; the companies are the level's own (host.gd)
s = Stage("ch9_charge", "The Gates of Lanka, 'At the head of the army': the road between the ranks, front rank 2 m behind him, Lanka towards +z.", {
    "angada": (None, 0, -2.0, (0, 60)), "chapala": (None, -2.0, -2.8, (0, 60)), "mainda": (None, 2.4, -2.6, (0, 60)), "dvivida": (None, 4.0, -3.4, (0, 60))}, clears=14)
s.shot(5.0, raw([34, 19, -62], [-30, 2, 20], to=[20, 14, -52]), None, {"angada": {"at": (0, -5), "walk": (0, 1.0)}}, fov=56, fx=[[0.2, "sound:wardrum", -2.0, 0.8], [2.4, "sound:wardrum", -2.0, 0.8]])
s.shot(4.6, raw([5.5, 1.7, 6.0], [-10, 1.6, -5.0], to=[3.5, 1.7, 6.5]), ("chapala", "I can't see the end of us."), {"angada": {"at": (0, 1.0)}, "chapala": {"at": (-1.9, 0.2), "eyes": "angada"}}, fov=50)
s.shot(3.0, on("angada", 24, 2.2), ("angada", "Neither can they."), {"angada": {"eyes": [0, 1.6, 60]}})
s.shot(4.0, raw([-1.6, 1.3, 7.0], [0.6, 2.2, -8.0], to=[-1.4, 1.1, 6.2]), None, {"angada": {"clip": "Cheer", "eyes": None}, "chapala": {"clip": "Cheer"}, "mainda": {"clip": "Cheer"}, "dvivida": {"clip": "Cheer"}}, fov=54, fx=[[0.5, "sound:wardrum", 0.0, 1.0], [1.2, "extra:host:charge"]])
s.shot(5.0, raw([-62, 2.0, 24], [-96, 2.0, -4], to=[-60, 2.4, 26]), None, fov=54, fx=[[0.3, "sound:wardrum", 0.0, 1.1], [3.0, "extra:host:clash"]])
s.shot(6.0, raw([10, 13, -14], [-44, 4, 52], to=[2, 17, -16]), None, {"angada": {"at": (0, 1.0), "walk": (0, 6.0), "clip": "Idle"}}, fov=58, fx=[[0.0, "extra:host:clash"], [0.6, "sound:slam", -3.0, 0.7], [2.3, "sound:slam", -5.0, 0.6]])
s.save()

# ---------------------------------------------------------------- the cellar ("set": "cellar")
s = Stage("ch9_healer", "The Gates of Lanka, 'The healer': in the set cellar; three beds at z 1.9.", {
    "healer": ("r_mother", 0.95, 1.7, "hurt", {"clip": "Kneel", "who": "r_mother"}), "hurt": ("rakshasa", 0, 1.0, (0, 9), {"fallen": 1, "bed": 0.16}), "asleep": ("runner", 1.9, 1.0, (1.9, 9), {"fallen": 1, "bed": 0.16, "tint": "b08a62"}),
    "girl": ("lady", -1.7, 0.4, "angada", {"who": "woman3", "size": 0.68}), "boy": ("child_human", -2.2, 1.6, "hurt"), "small": ("child_human", -2.5, 0.9, "hurt", {"size": 0.85}), "angada": (None, 0, -5.4, (0, 9)), "horse": ("thing:toy_horse", 0, 0)}, set="cellar")
IN = {"in_hands": ["girl", "both"]}
s.shot(4.0, raw([-2.4, 1.7, 0.2], [0.2, 1.2, -3.6]), ("healer", "Shut the door! There's dust getting in!"), {"angada": {"at": (0, -4.9), "walk": (0, -2.9)}, "horse": IN}, [(2.2, "doors", 0.0, 1.0)], fov=52, heads=["angada"])
s.shot(3.4, on("healer", 30, 1.9), ("healer", "Have you come to kill him?"), {"healer": {"face": "angada", "eyes": "angada"}})
s.shot(2.4, on("angada", -18, 1.9), ("angada", "No."), {"angada": {"face": "healer", "eyes": "healer"}})
s.shot(3.6, on("healer", 30, 1.9), ("healer", "Then hold this. Press hard."), {"healer": {"face": "hurt"}})
s.shot(5.0, raw([-2.6, 1.6, 3.6], [0.1, 0.7, 1.7], to=[-2.2, 1.4, 3.4]), None, {"angada": {"at": (-0.95, 0.5), "walk": (-0.95, 1.7), "then": "Kneel"}}, [(2.6, "angada", {"face": "hurt", "hands": {"L": ["angada", 0.1, 0.42, 0.62], "R": ["angada", -0.08, 0.44, 0.62]}})], fov=48)
s.shot(3.8, raw([-0.3, 1.2, 2.9], [-1.75, 0.95, 0.5]), ("girl", "You broke the king's roof."), {"girl": {"eyes": "angada", "face": "angada"}}, heads=["girl"])
s.shot(2.4, on("angada", -30, 1.7), ("angada", "Yes."), {"angada": {"eyes": "girl"}})
s.shot(3.2, raw([-0.3, 1.2, 2.9], [-1.75, 0.95, 0.5]), ("girl", "It was a beautiful roof."), heads=["girl"])
s.shot(3.2, on("angada", -30, 1.7), ("angada", "I know. I'm sorry."))
s.shot(6.0, raw([1.7, 1.3, -0.6], [-0.5, 0.6, 1.3], to=[1.5, 1.2, -0.4]), None, {"girl": {"at": (-1.6, 0.4), "walk": (-0.55, 0.45), "face": (0, 0.9)}}, [(3.4, "girl", {"clip": "Bow_Head_Stay"}), (4.2, "horse", {"in_hands": None, "from": [-0.36, 0.0, 0.95]})], fov=44)
s.shot(5.4, on("healer", 30, 1.9), ("healer", "You can let go now. He'll live. Go on, back to your war."), {"healer": {"face": "angada", "eyes": "angada"}, "angada": {"hands": {}}})
s.save()

# ---------------------------------------------------------------- dusk, the wreck; he stands at (0, 3), Angada before him
s = Stage("ch9_chariot", "The Gates of Lanka, 'The chariot': 9 m of open ground.", {
    "angada": (None, 0, -1.4, "indrajit"), "indrajit": ("indrajit", 0, 2.4, "angada"), "wreck": ("prop:wreck", 1.9, 4.8), "nila": (None, -3.2, -3.4, "indrajit"), "mainda": (None, -4.4, -2.6, "indrajit"), "dvivida": (None, 3.6, -3.6, "indrajit"),
    "laghu": (None, 0.5, -26.0, (0, 0)), "red": "thing:cloth_red"})
s.shot(3.8, on("indrajit", 24, 2.4), ("indrajit", "You should have taken my father's garland."), {"indrajit": {"eyes": "angada"}})
s.shot(4.6, on("nila", 20, 2.2), ("nila", "He broke it! Did you see that? He broke Indrajit's chariot!"), {"nila": {"clip": "Cheer"}, "mainda": {"clip": "Cheer"}, "dvivida": {"clip": "Cheer"}})
s.shot(4.4, raw([-2.6, 1.8, -0.4], [0.6, 1.5, 3.2], to=[-2.4, 1.8, 0.0]), None, {"indrajit": {"face": (1.9, 4.8), "eyes": None}}, [(2.6, "indrajit", {"face": "angada"})], fov=40)
s.shot(4.0, over("angada", "indrajit", 1), None, {"indrajit": {"clip": "Idle"}}, [(2.2, "indrajit", {"show": False})], fx=[[2.15, "smoke", [0, 1.1, 2.4], 1.6]])
s.shot(3.6, raw([1.6, 1.8, 2.2], [-0.8, 1.5, -2.2]), None, {"nila": {"clip": "Idle"}, "mainda": {"clip": "Idle"}, "dvivida": {"clip": "Idle"}, "angada": {"eyes": None, "face": (0, 40)}}, [(1.4, "angada", {"face": (20, 4)}), (2.4, "nila", {"face": (-20, -8)})], fov=44)
s.shot(5.6, on("laghu", 22, 2.4), None, {"laghu": {"clip": "Hold"}, "red": {"show": True, "in_hands": ["laghu", "R"]}}, [(2.6, "laghu", {"clip": "Bow_Head_Stay"}), (3.0, "red", {"in_hands": None})])
s.save()

# ---------------------------------------------------------------- night; the two lie there (people of the level) with their heads at z 0.8
s = Stage("ch9_nowhere", "The Gates of Lanka, 'Out of nowhere': night; Rama and Lakshmana lie at (-0.95, 0) and (0.95, 0), bound, put there by the level.", {
    "hanuman": (None, -2.3, 0.3, (-0.9, 0)), "sugriva": (None, 0.0, -3.2, (0, 0)), "vibhishana": ("prince", 2.4, 0.4, (0.9, 0), {"tint": "6a86a0"}), "angada": (None, -1.0, -5.0, (0, 0)), "nila": (None, 3.2, -3.4, (0, 0)), "chapala": (None, -3.6, -3.0, (0, 0)),
    "mainda": (None, 3.6, 3.0, (0, 0)), "dvivida": (None, -3.6, 3.2, (0, 0))}, clears=0)
s.shot(5.6, raw([-2.8, 3.4, -4.2], [0, 0.3, 0.2], to=[-2.2, 2.9, -3.4]), None, fov=46, fx=[[0.3, "sound:swing1", [6, 2, 6], 1.0], [1.1, "sound:swing1", [-7, 2, 3], 1.0]])
s.shot(5.0, raw([0.6, 1.3, 1.9], [-1.6, 0.8, 0.2]), None, {"hanuman": {"clip": "Kneel", "hands": {"L": ["hanuman", 0.12, 0.5, 0.66], "R": ["hanuman", -0.12, 0.5, 0.66]}}}, [(2.8, "hanuman", {"hands": {}})], heads=["hanuman"])
s.shot(3.0, on("sugriva", 20, 2.0), ("sugriva", "Are they..."), {"sugriva": {"eyes": None}})
s.shot(5.0, on("vibhishana", -24, 2.0), ("vibhishana", "No. Look at their faces. I know what the dead look like."), {"vibhishana": {"face": "sugriva"}})
s.shot(5.4, on("angada", 22, 2.1), ("angada", "Everybody round them. With your backs to them. Nobody comes through here."), {"angada": {"walk": (-0.6, -3.0), "then": "Idle_Talking", "face": (0, 0)}})
out = lambda x, z: {"face": (x * 5, z * 5), "at": (x, z), "clip": "Idle", "eyes": None}
s.shot(6.4, raw([-6.5, 5.6, -7.5], [0, 0.4, 0], to=[-7.0, 6.6, -8.2]), None, {"hanuman": out(-3.6, 0.4), "sugriva": out(0.4, -3.9), "vibhishana": out(3.7, 0.4), "angada": out(-1.6, -3.7), "nila": out(2.8, -2.9), "chapala": out(-3.2, -2.4), "mainda": out(2.8, 3.0), "dvivida": out(-2.8, 3.2)}, fov=50)
s.save()

# ---------------------------------------------------------------- the flying chariot, 26 m above the ring, which is at z 30 seen from its rail
UP = 26.0
s = Stage("ch9_pushpaka", "The Gates of Lanka, 'The flying chariot': 30 m before the ring, everybody 26 m up; the rail towards +z.", {
    "deck": ("thing:sky_deck", 0, 0), "sita": (None, 0, 1.95, (0, 30)), "trijata": ("lady", -2.0, -0.6, "sita"), "guard1": ("rakshasa", 2.3, -1.2, "sita"), "guard2": ("rakshasa", 2.3, -2.0, "sita"), "angada": (None, -0.4, 28.0, (0, 60), {"clip": "Sit"}), "mace": ("thing:his_mace", -1.15, 28.2)}, clears=0)
s.p = {k: (v[0], v[1]) for k, v in s.p.items()}
LIFT = {"deck": [0, UP, 0], "sita": [0, UP, 1.95], "trijata": [-2.0, UP, -0.6], "guard1": [2.3, UP, -1.2], "guard2": [1.2, UP, -2.0]}


def air(secs, fr, at, say=None, do=None, cues=None, to=None, fov=34, **k):
    lift = lambda v: [v[0], v[1] + UP, v[2]]
    do = {i: dict(w) for i, w in (do or {}).items()}
    if not s.d["shots"]:
        do = {i: {"from": v, **do.get(i, {})} for i, v in LIFT.items()}
    s.shot(secs, raw(lift(fr), lift(at), to=lift(to) if to else None), say, do, cues, fov, **k)


air(6.0, [0.9, 1.9, -1.4], [-0.1, 1.2, 3.0], to=[0.8, 1.9, -0.9], fov=46)
air(4.4, [-1.5, 1.7, 1.2], [2.1, 1.5, -1.2], ("guard1", "The king wants you to see it with your own eyes."), fov=40)
air(6.0, [0.9, 2.5, 2.3], [0, -25.6, 30.0], to=[0.8, 2.6, 2.5], fov=36)
air(6.6, [1.3, 1.6, 3.9], [0, 1.55, 1.95], ("sita", "Wise men once read my hands. They said that I would never be a widow. They were all wrong."), {"sita": {"eyes": None, "clip": "Idle"}}, to=[1.2, 1.6, 3.7])
air(3.6, [1.8, 1.6, 3.7], [-0.5, 1.5, 1.7], ("trijata", "Come here. Look properly."), {"trijata": {"from": [-1.7, UP, 0.6], "go": [-0.75, UP, 1.9], "over": 1.6, "steps": True, "clip": "Walk", "then": "Idle", "face": (0, 30)}}, fov=40)
air(5.4, [-2.0, 1.55, 3.6], [-0.75, 1.5, 1.9], ("trijata", "I've seen many dead men, child. Their faces go out like lamps. His hasn't."), {"trijata": {"clip": "Point"}}, fov=36)
air(3.4, [0.3, 2.5, 2.45], [0, -25.6, 30.0], None, {"trijata": {"clip": "Idle"}, "sita": {"clip": "Bow_Head_Stay"}}, fov=17)
air(8.4, [-2.0, 1.55, 3.6], [-0.7, 1.5, 1.9], ("trijata", "And this chariot doesn't carry a widow. It wouldn't have left the ground with you. I've never told you a lie, and I'm too old to begin."), {"trijata": {"face": "sita", "clip": "Idle_Talking", "eyes": "sita"}}, fov=36)
s.shot(5.0, raw([1.9, 1.9, 25.4], [-0.3, 0.6, 29.0], to=[1.6, 1.8, 25.8]), None, {"trijata": {"show": False}, "sita": {"show": False}, "deck": {"show": False}, "guard1": {"show": False}, "guard2": {"show": False}}, fov=44) # below: the young one at their feet
air(2.8, [1.3, 1.6, 3.9], [0, 1.5, 1.95], ("sita", "Who is that?"), {"deck": {"show": True}, "guard1": {"show": True}, "guard2": {"show": True}, "trijata": {"show": True}, "sita": {"show": True, "clip": "Idle"}})
air(3.0, [-2.0, 1.55, 3.6], [-0.7, 1.5, 1.9], ("trijata", "The one who broke the roof."))
air(3.0, [1.3, 1.6, 3.9], [0, 1.5, 1.95], ("sita", "He bowed to me."))
air(5.4, [1.1, 1.6, 3.8], [0, 1.55, 1.95], ("sita", "Then my husband is not alone. Take me back."), {"sita": {"clip": "Idle"}}, to=[0.9, 1.6, 3.6])
s.save()

# ---------------------------------------------------------------- the second night, at their feet
s = Stage("ch9_watch", "The Gates of Lanka, 'The night watch', first part: the two lie as in ch9_nowhere, Angada at their feet.", {
    "angada": (None, -0.6, -2.0, (-0.5, 5), {"clip": "Sit"}), "chapala": (None, 1.4, -3.6, "angada"), "mace": ("thing:his_mace", -1.35, -1.7)}, clears=0)
s.shot(5.0, raw([1.6, 1.7, -0.6], [-0.2, 1.0, -2.6]), ("chapala", "You've been sitting here since yesterday. Let me do it."), {"chapala": {"eyes": "angada"}}, fov=44)
s.shot(2.6, on("angada", 24, 1.9), ("angada", "No."))
s.shot(4.2, raw([-2.6, 1.5, -0.4], [0.3, 0.7, -2.2]), None, {"chapala": {"walk": (3.6, -8.0), "speed": 1.2}}, fov=46)
s.shot(6.0, on("angada", 20, 1.7), ("angada", "I had this with me the last time, too. You were awake then."), {"chapala": {"show": False}, "angada": {"eyes": None, "clip": "Sit_Talk"}})
s.shot(4.2, raw([0.9, 1.5, -1.9], [-0.9, 0.25, 0.4], to=[0.7, 1.3, -1.6]), None, fov=40)
s.shot(8.6, on("angada", -22, 1.6), ("angada", "You said you'd look after me, however long I was angry with you. I'm not angry any more. I wanted you to know that."), {"angada": {"clip": "Sit_Talk"}})
s.shot(4.6, raw([-2.9, 2.0, -4.6], [0, 0.5, 0], to=[-2.7, 1.8, -4.2]), None, {"angada": {"clip": "Sit"}}, fov=46)
s.save()

s = Stage("ch9_wakes", "The Gates of Lanka, 'The night watch', second part: first light. Lakshmana lies at (0.95, 0), put there by the level.", {
    "rama": (None, -0.75, 0.2, (0.5, 3), {"clip": "Wounded"}), "bonds": ("thing:bonds", -0.8, 0.2), "angada": (None, -0.6, -2.0, (-0.5, 5), {"clip": "Sit"}), "sugriva": (None, -2.6, 2.4, (-9, 9)), "hanuman": (None, 2.6, 2.4, (9, 9))}, clears=0)
s.shot(5.0, raw([0.9, 1.0, 1.9], [-0.7, 0.75, 0.3], to=[0.8, 0.95, 1.7]), [(2.2, "rama", "Lakshmana.")], {"rama": {"eyes": [0.95, 0.2, 0.6]}}, heads=["rama"])
s.shot(7.6, raw([1.9, 1.1, 1.6], [-0.4, 0.7, 0.3], to=[1.7, 1.05, 1.5]), ("rama", "When I had to leave home, nobody asked him to come. He came. He has never once spoken of it."), {"rama": {"clip": "Wounded_Talk"}}, heads=["rama"])
s.shot(4.4, raw([-3.2, 2.4, -4.8], [0, 1.0, 3.0], to=[-2.8, 2.3, -4.4]), None, {"rama": {"clip": "Wounded"}}, fov=50)
s.shot(7.4, raw([0.8, 1.0, 1.8], [-0.7, 0.75, 0.3]), ("rama", "You have done more for me than friends can do. Whoever wants to go home shall go, with my thanks."), {"rama": {"clip": "Wounded_Talk", "eyes": None}}, heads=["rama"])
s.shot(3.4, on("angada", 20, 1.8), None, {"rama": {"clip": "Wounded"}, "angada": {"clip": "Bow_Head_Stay" if False else "Sit"}})
s.shot(6.6, raw([-6.5, 5.0, -7.5], [0, 0.6, 0], to=[-7.2, 6.6, -8.4]), None, None, fov=50)
s.save()

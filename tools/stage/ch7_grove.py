"""The scenes of The Honey Grove (chapter 7; script: chapter-7.md, "The Honey Grove"): python3 tools/stage/ch7_grove.py"""
from stage import *

FAR = (0, 30)
s = Stage("ch7_honey", "Chapter 7, 'The king's honey': the row at the fence of the grove (extra honey_grove, fence 0, runs along x at z = 2.0). Flat 6 m.", {
    "angada": (None, 0.2, 0.7, FAR), "nila": (None, -0.95, 0.75, FAR), "mainda": (None, -2.0, 0.6, FAR), "dvivida": (None, -3.05, 0.7, FAR),
    "laghu": (None, 1.4, 1.62, FAR), "jambavan": (None, 2.75, 0.4, FAR), "chapala": (None, 3.9, 0.7, FAR), "hanuman": (None, 5.0, 0.3, FAR)})
s.shot(5.0, raw([1.2, 1.75, 7.6], [0.7, 1.25, 1.0], to=[1.1, 1.7, 6.9]), None, {"laghu": {"at": (1.4, 1.62, 0.34)}}, fov=50, heads=["angada"])
s.shot(4.6, raw([0.9, 2.5, -4.2], [0.0, 3.0, 16.0], to=[0.8, 2.4, -3.6]), None, fov=50, heads=["angada"])
s.shot(3.8, raw([0.9, 1.75, 3.4], [-0.3, 1.6, 0.7]), ("angada", "That's the king's own honey."), {"angada": {"clip": "Talk_1"}}, fov=36, heads=["angada", "nila"])
s.shot(2.6, raw([-0.2, 1.7, 2.9], [-1.0, 1.66, 0.7]), ("nila", "Yes."), {"angada": {"clip": "Idle"}}, fov=36)
s.shot(3.8, raw([0.9, 1.75, 3.4], [-0.3, 1.6, 0.7]), ("angada", "Nobody's allowed to touch it."), {"angada": {"clip": "Talk_2", "eyes": "nila"}}, fov=36, heads=["angada", "nila"])
s.shot(2.6, raw([-0.2, 1.7, 2.9], [-1.0, 1.66, 0.7]), ("nila", "No."), {"angada": {"clip": "Idle"}}, fov=36)
s.shot(4.0, on("angada", -22, 1.9), ("angada", "We're a month late already."), {"angada": {"eyes": None}})
s.shot(5.4, raw([-3.6, 1.75, 3.7], [-1.0, 1.35, 0.9], to=[1.9, 1.7, 3.9], till=[2.6, 1.3, 1.0]), None, {"angada": {"eyes": "laghu"}}, fov=44, heads=[])
s.shot(6.0, raw([1.5, 1.8, 3.7], [0.3, 1.5, 0.8], to=[1.4, 1.75, 3.4]), ("angada", "Well, he can't punish us twice. Go on, all of you! I'll explain it to him!"), {"angada": {"clip": "Talk_Loud", "eyes": None, "face": (0.6, 9)}}, fov=42, heads=["angada"])
run = lambda x, z, over: {"walk": (x, z), "over": over, "clip": "Jog_Fwd", "soft": [0.15, 0]}
s.shot(4.4, raw([-3.0, 2.6, -4.4], [0.2, 1.0, 4.0], to=[-2.8, 2.5, -4.0]), None, {"laghu": {"at": (1.4, 1.1)}, "angada": {"clip": "Idle", "face": FAR}, "nila": run(-1.6, 13, 3.6), "mainda": run(-3.2, 13, 3.5), "dvivida": run(-4.8, 12.4, 3.7), "chapala": run(4.2, 13.4, 3.3), "jambavan": run(2.6, 11.4, 4.0), "hanuman": run(6.0, 12.4, 3.9)},
       [(0.9, "laghu", {"walk": (1.6, 5.0), "over": 3.4, "soft": [0.3, 0]})], fov=50, breaks=0, fx=[[0.35, "dust", [0, 0.2, 2.0], 1.2]], heads=[])
s.save()

ring = {"nila": (None, -1.0, 3.9, (0, 0)), "mainda": (None, -3.3, 1.2, (0, 0)), "dvivida": (None, -2.3, 2.7, (0, 0)), "chapala": (None, 3.2, 1.1, (0, 0)), "jambavan": (None, 3.6, -0.7, (0, 0)), "gandhamadana": (None, 2.5, 2.6, (0, 0)), "hanuman": (None, 1.3, 3.8, (0, 0))}
s = Stage("ch7_pushed", "Chapter 7, 'Pushed over': the middle of the grove; spilt honey (extra honey_grove, pool) behind him at [0, 1.6]. Flat 5 m. Two buttons: Fall over, or Stand (he is asked again).", {
    "angada": (None, 0, 0, (0, -9)), **ring, "laghu": (None, 1.5, -3.6, (0, 0), {"who": "laghu"})})
s.shot(3.6, raw([1.5, 1.75, -5.2], [-0.5, 1.3, 0.2], to=[1.4, 1.7, -4.9]), ("dvivida", "He's grown roots!"), {"dvivida": {"clip": "Talk_Loud", "eyes": "angada"}, "angada": {"clip": "Idle_FoldArms"}, "nila": {"clip": "Clap"}, "chapala": {"clip": "Clap"}}, fov=46, heads=["dvivida"])
s.shot(3.0, on("laghu", 24, 2.2), ("laghu", "Let me try."), {"laghu": {"clip": "Talk_1", "eyes": "angada"}, "dvivida": {"clip": "Idle", "face": "laghu"}, "mainda": {"face": "laghu"}, "jambavan": {"face": "laghu"}})
s.shot(5.6, raw([-2.7, 1.35, -3.4], [0.15, 1.0, -0.7], to=[-2.5, 1.3, -3.1]), None, {"laghu": {"walk": (0.05, -0.85), "over": 4.0, "soft": [0.4, 0.5], "face": "angada"}, "angada": {"eyes": "laghu"}, "mainda": {"face": (0, 0)}, "jambavan": {"face": (0, 0)}, "nila": {"clip": "Idle"}, "chapala": {"clip": "Idle"}}, fov=42, heads=["angada"])
push = {"R": ["angada", "DEF-spine.003", 0.0, 0.02, 0.21]}
s.shot(6.0, raw([-2.1, 1.25, -1.5], [0.05, 1.1, -0.45], to=[-2.0, 1.22, -1.45]), None, {"laghu": {"sink": 0.10, "bend": 0.12, "hands": push, "eyes": "angada"}}, fov=40, heads=["angada", "laghu"],
       asks=["s_interact", "Fall over", "s_jump", "Stand"], stays={"laghu": {"sink": 0.16, "bend": 0.34, "hands": push, "eyes": "angada"}})
s.shot(3.6, raw([-3.3, 1.5, -2.0], [0.0, 0.8, 0.8], to=[-3.2, 1.45, -1.9]), None, {"angada": {"lies": 1.0, "clip": "Idle", "eyes": None}, "laghu": {"sink": 0.0, "bend": 0.0, "hands": {}, "clip": "Startle"}}, [(1.2, k, {"clip": "Cheer" if i % 2 else "Clap"}) for i, k in enumerate(ring)], fov=48, fx=[[1.0, "dust", [0, 0.1, 1.5], 0.5], [1.0, "sound:slam", [0, 0, 1.2]]], heads=["laghu"])
s.shot(3.4, on("laghu", -26, 2.0), ("laghu", "You did that on purpose!"), {"laghu": {"clip": "Talk_1", "eyes": [0, 0.3, 1.5]}, "angada": {"lies": 0.01}}, heads=["laghu"])
s.shot(4.2, raw([-1.6, 1.5, 1.0], [0.0, 0.2, 1.5], to=[-1.5, 1.4, 1.05]), ("angada", "No. You moved me."), {"angada": {"lies": 0.01, "eyes": "laghu"}, "laghu": {"clip": "Idle"}}, fov=42, heads=["angada"])
s.shot(5.4, on("laghu", 18, 1.7), None, {"angada": {"lies": 0.01}, "laghu": {"eyes": None}}, [(1.8, "laghu", {"clip": "Cheer", "mood": 0.0})], heads=["laghu"])
s.shot(4.0, raw([2.8, 2.6, -5.0], [0.0, 0.8, 0.8], to=[3.2, 3.0, -5.8]), None, {"angada": {"lies": 0.01}, "mainda": {"clip": "Dance"}, "dvivida": {"clip": "Dance"}, "chapala": {"clip": "Dance"}, "nila": {"clip": "Clap"}}, fov=48, heads=[])
s.save()

s = Stage("ch7_keeper", "Chapter 7, 'The keeper': at the broken fence behind the grove (z = 3.2). The root he sits down on comes with the scene. Flat 5 m.", {
    "angada": (None, 0, 0, (0, 9)), "dadhimukha": (None, 0.3, 7.6, (0, 0)), "root": ("thing:seat_rock", 1.25, 2.55, (1.25, -9))})
s.shot(4.6, raw([-1.5, 1.8, -2.6], [0.2, 1.4, 4.0], to=[-1.4, 1.75, -2.3]), ("dadhimukha", "Thieves! In the king's own grove! I'll have every one of you"), {"dadhimukha": {"walk": (0.2, 2.3), "over": 3.6, "speed": 1.6, "face": "angada"}, "angada": {"eyes": "dadhimukha"}}, [(3.6, "dadhimukha", {"clip": "Talk_Loud"})], fov=44, heads=["dadhimukha"])
s.shot(2.4, on("dadhimukha", 22, 1.9), None, {"dadhimukha": {"clip": "Idle", "eyes": "angada"}})
s.shot(3.6, over("angada", "dadhimukha", 1), ("dadhimukha", "Angada? We thought you were dead!"), {"dadhimukha": {"clip": "Talk_1"}})
s.shot(3.8, over("dadhimukha", "angada", -1), ("angada", "I'm sorry about your trees."), {"dadhimukha": {"clip": "Idle"}, "angada": {"clip": "Talk_1"}})
s.shot(7.4, raw([-1.4, 1.65, 0.2], [0.25, 1.35, 2.3], to=[-1.3, 1.62, 0.35]), ("dadhimukha", "Do you know how long it takes until a comb like that is full? Do you know what the king will do?"), {"dadhimukha": {"clip": "Point_Trees", "eyes": None}, "angada": {"clip": "Idle"}}, fov=42, heads=["dadhimukha"])
s.shot(5.4, over("dadhimukha", "angada", 1), ("angada", "Tell him that it was me. And tell him we've found her."), {"dadhimukha": {"clip": "Idle", "eyes": "angada"}, "angada": {"clip": "Talk_2"}})
s.shot(5.0, raw([-1.6, 1.4, 0.1], [0.75, 1.1, 2.2], to=[-1.5, 1.35, 0.2]), None, {"angada": {"clip": "Idle"}, "dadhimukha": {"walk": (1.05, 1.95), "over": 1.8, "face": (0.4, -9)}}, [(2.2, "dadhimukha", {"clip": "Bench", "at": (1.05, 2.05)})], fov=44, heads=["dadhimukha"])
s.shot(3.4, on("dadhimukha", 20, 1.8), ("dadhimukha", "You've found her?"), {"dadhimukha": {"at": (1.05, 2.05), "clip": "Bench_Talk", "blend": 0, "face": (0.4, -9), "eyes": "angada"}})
s.shot(3.2, on("angada", -20, 1.9), ("angada", "She's alive."), {"angada": {"face": "dadhimukha", "eyes": "dadhimukha", "clip": "Talk_1"}, "dadhimukha": {"clip": "Bench"}})
s.shot(4.6, on("dadhimukha", 26, 1.6), None, {"angada": {"clip": "Idle"}, "dadhimukha": {"eyes": [0.6, 0.2, 0.6]}}, [(2.6, "dadhimukha", {"eyes": [-6, 9, -6]})])
s.shot(5.6, on("dadhimukha", 24, 1.9), ("dadhimukha", "The best ones are at the top, you know. I'll get you a ladder."), {"dadhimukha": {"clip": "Bench_Talk", "eyes": "angada"}}, fov=38, heads=["dadhimukha"])
s.save()

DOWN = (0, 40)
s = Stage("ch7_jewel", "Chapter 7, 'The jewel': before Rama's cave on Prasravana hill, in the sun; +z looks down the path. The rock he sits on comes with the scene. Flat 9 m.", {
    "seat": ("thing:seat_rock", 0.55, -0.42, (0.55, 9), {"size": 1.12}), "rama": (None, 0, 0, DOWN, {"clip": "Bench"}), "lakshmana": (None, 1.9, -0.7, DOWN, {"bow": True}), "sugriva": (None, -2.6, 2.9, DOWN),
    "hanuman": (None, 0.3, 13.5, (0, 0)), "angada": (None, -0.9, 13.2, (0, 0)), "jambavan": (None, 1.7, 14.6, (0, 0)), "nila": (None, -2.1, 14.8, (0, 0)), "chapala": (None, -3.2, 14.2, (0, 0)), "laghu": (None, 2.8, 14.0, (0, 0)), "mainda": (None, -0.3, 15.8, (0, 0)), "dvivida": (None, 0.9, 16.2, (0, 0)), "jewel": ("prop:chudamani", 0, 0, {"hidden": True, "size": 0.42})})
s.shot(5.6, raw([1.7, 1.9, -3.0], [-0.9, 1.1, 5.0], to=[1.6, 1.85, -2.7]), None, {"sugriva": {"walk": (1.0, 3.3), "over": 5.4, "soft": [0, 0.3]}, **{k: {"show": False} for k in ("hanuman", "angada", "jambavan", "nila", "chapala", "laghu", "mainda", "dvivida")}}, fov=44, heads=["rama"])
s.shot(8.4, raw([-1.2, 1.7, 1.2], [0.95, 1.55, 3.3], to=[-1.05, 1.7, 1.35]), ("sugriva", "They're drinking my honey. Do you know what that means? They'd never dare, if they hadn't found her! They'd never dare!"), {"sugriva": {"face": "rama", "clip": "Talk_Loud", "eyes": "rama"}}, fov=36, heads=["sugriva"])
come = {"hanuman": {"show": True, "walk": (0.0, 3.0), "over": 6.2, "soft": [0, 0.6]}, "angada": {"show": True, "walk": (-1.3, 5.6), "over": 4.6, "soft": [0, 0.6]}, "jambavan": {"show": True, "walk": (1.6, 6.6), "over": 5.4, "soft": [0, 0.5]}, "nila": {"show": True, "walk": (-2.5, 6.7), "over": 5.6, "soft": [0, 0.5]},
        "chapala": {"show": True, "walk": (-3.7, 6.2), "over": 5.8, "soft": [0, 0.5]}, "laghu": {"show": True, "walk": (2.9, 5.8), "over": 6.0, "soft": [0, 0.5]}, "mainda": {"show": True, "walk": (-0.6, 7.8), "over": 6.0, "soft": [0, 0.5]}, "dvivida": {"show": True, "walk": (0.7, 8.1), "over": 6.0, "soft": [0, 0.5]}}
s.shot(6.4, raw([1.3, 1.95, -2.7], [-0.2, 1.15, 6.0], to=[1.2, 1.9, -2.5]), None, {**come, "rama": {"clip": "Bench_Up"}, "sugriva": {"at": (2.3, 2.0), "clip": "Idle", "blend": 0, "face": "hanuman"}}, fov=44, heads=["rama"])
s.shot(5.6, over("rama", "hanuman", 1, apart=26), ("hanuman", "I have seen her, my lord. She is alive. She has never given in."), {"rama": {"at": (0, 0.15), "clip": "Idle", "blend": 0, "face": "hanuman", "eyes": "hanuman"}, "hanuman": {"at": (0, 1.75), "clip": "Bow_Head", "blend": 0, "face": "rama", "eyes": "rama"}, "lakshmana": {"face": "hanuman"}, "sugriva": {"face": "hanuman"}}, [(0.9, "hanuman", {"clip": "Talk_1"})])
s.shot(6.4, on("rama", 18, 1.7), None, {"rama": {"eyes": [0, 0.6, 1.4]}, "hanuman": {"clip": "Idle"}}, [(4.0, "rama", {"eyes": "hanuman"})])
s.shot(2.6, on("rama", 18, 1.6), ("rama", "Where?"), {"rama": {"clip": "Talk_1"}})
s.shot(11.6, over("rama", "hanuman", 1, apart=26), ("hanuman", "In Lanka, across the sea. She sits under a tree and sleeps on the ground, and there are guards all round her. She thinks of nothing but you. She gave me this."), {"rama": {"clip": "Idle"}, "hanuman": {"clip": "Talk_2"}}, [(9.4, "hanuman", {"clip": "Hold"}), (9.4, "jewel", {"show": True, "in_hands": ["hanuman", "both", 0, 0.05, 0.02]})])
s.shot(6.4, raw([-1.95, 1.62, 1.4], [0.0, 1.12, 0.62], to=[-1.8, 1.58, 1.3]), None, {"hanuman": {"at": (0, 1.12), "blend": 0, "clip": "Give_Out", "face": "rama"}, "rama": {"clip": "Take_Out", "eyes": "jewel"}}, [(2.2, "jewel", {"in_hands": ["rama", "both", 0, 0.05, 0.02]}), (3.0, "hanuman", {"clip": "Give_Back"}), (3.4, "rama", {"clip": "Hold_Heart", "eyes": None})], fov=42, heads=["rama", "hanuman"])
s.shot(7.0, on("rama", -38, 1.7), ("rama", "Her father gave it to her on our wedding day. She wore it in her hair."), {"rama": {"clip": "Heart", "eyes": [0.0, 0.9, 1.1]}, "hanuman": {"at": (0, 1.7), "blend": 0, "clip": "Idle"}})
s.shot(4.6, raw([-1.2, 1.75, 1.05], [0.0, 1.17, 0.35], to=[-1.05, 1.7, 0.95]), None, {"rama": {"clip": "Hold", "eyes": "jewel"}}, fov=46, heads=["rama"])
s.shot(5.0, on("rama", 38, 1.7), ("rama", "What did she say, Hanuman? Tell me every word."), {"rama": {"eyes": "hanuman"}})
s.shot(7.0, over("rama", "hanuman", 1, apart=26), ("hanuman", "She says that she remembers the crow. And she asks where your blade of grass is now."), {"hanuman": {"clip": "Talk_1", "eyes": "rama"}})
s.shot(3.4, raw([1.15, 1.8, 1.25], [1.9, 1.72, -0.7], to=[1.2, 1.8, 1.15]), None, {"lakshmana": {"face": (4.5, 4), "eyes": None}, "hanuman": {"clip": "Idle"}})
s.shot(5.0, raw([1.5, 1.7, 1.9], [0.0, 1.62, 0.15], to=[1.35, 1.68, 1.75]), None, {"rama": {"face": (-9, 14), "eyes": None}}, fov=34, heads=["rama"])
s.shot(4.2, raw([1.35, 1.68, 1.75], [0.0, 1.62, 0.15], to=[1.25, 1.67, 1.65]), ("rama", "Did you offer to carry her home?"), {"rama": {"eyes": "hanuman"}}, fov=34, heads=["rama"])
s.shot(9.4, over("rama", "hanuman", 1, apart=26), ("hanuman", "I did, my lord. She said: he shall come here, in the daylight, and Ravana shall see him. Then I will walk out of this garden on my own feet."), {"rama": {"face": "hanuman"}, "hanuman": {"clip": "Talk_2"}})
s.shot(3.6, on("rama", 40, 1.65), None, {"rama": {"mood": -0.4}, "hanuman": {"clip": "Idle"}})
s.shot(3.4, on("rama", 40, 1.55), ("rama", "Yes. That is Sita."), {"rama": {"mood": -0.3}})
s.shot(8.6, on("rama", -38, 1.8), ("rama", "No one else on this earth could have done what you did. You have saved my life, and hers, and my brother's."), {"rama": {"clip": "Hold", "eyes": "hanuman", "mood": 0.0}})
s.shot(6.8, raw([-1.9, 1.6, 1.7], [0.0, 1.35, 0.45], to=[-1.75, 1.57, 1.6]), ("rama", "I have no kingdom, and nothing that I could give you. I have only this."), {"rama": {"clip": "Open_Hand"}, "jewel": {"in_hands": None, "show": False}, "hanuman": {"eyes": "rama"}}, fov=38, heads=["rama"])
s.shot(6.6, raw([-1.75, 1.7, 2.0], [0.0, 1.22, 0.5], to=[-1.6, 1.68, 1.9]), None, {"rama": {"clip": "Hug", "hands": "hug:hanuman", "eyes": None}, "hanuman": {"at": (0, 0.86), "blend": 0, "face": "rama", "clip": "Idle"}}, [(3.0, "hanuman", {"clip": "Hug_Low", "hands": "hug_low:rama", "eyes": None})], fov=36, heads=["rama", "hanuman"])
s.shot(5.4, raw([1.1, 1.85, -2.3], [-0.1, 1.2, 4.0], to=[1.3, 1.95, -2.75]), None, None, fov=46, heads=["rama"])
s.save()

s = Stage("ch7_home_late", "Chapter 7, 'Home, and late': the same hill, a little way off. Flat 5 m.", {
    "angada": (None, 0, 0, "sugriva"), "sugriva": (None, 0.2, 5.4, "angada")})
s.shot(5.0, raw([-1.4, 1.75, -2.2], [0.1, 1.4, 3.0], to=[-1.3, 1.72, -2.0]), None, {"sugriva": {"walk": (0, 1.75), "over": 4.6, "soft": [0, 0.6], "face": "angada"}, "angada": {"eyes": "sugriva"}}, fov=42, heads=["sugriva"])
s.shot(6.4, over("sugriva", "angada", 1), ("angada", "I'm late. It's my fault, and nobody else's. And I gave them your honey."), {"angada": {"clip": "Talk_1"}})
s.shot(5.0, on("sugriva", 22, 1.9), None, {"angada": {"clip": "Idle"}, "sugriva": {"eyes": [0, 0.3, 0]}}, [(1.8, "sugriva", {"eyes": "angada"})])
s.shot(3.4, on("sugriva", 18, 1.7), ("sugriva", "You're so thin."), {"sugriva": {"clip": "Talk_1"}})
s.shot(5.6, raw([-2.5, 1.6, 0.3], [0.0, 1.35, 0.4], to=[-2.35, 1.58, 0.35]), None, {"sugriva": {"walk": (0, 0.74), "over": 1.4, "face": "angada", "then": "Hug"}}, [(1.5, "sugriva", {"clip": "Hug", "hands": "hug:angada", "eyes": None})], fov=38, heads=["sugriva", "angada"])
s.shot(5.8, raw([1.35, 1.75, 1.95], [0.02, 1.68, 0.2], to=[1.25, 1.73, 1.8]), ("sugriva", "I counted the days. After thirty I went on counting."), {"angada": {"eyes": [2, 1.2, 4]}}, fov=34, heads=["angada"], speaker="sugriva")
s.shot(5.0, raw([-3.0, 2.0, -2.6], [0.0, 1.4, 1.2], to=[-3.6, 2.6, -3.6]), None, None, fov=42, heads=["angada"])
s.save()

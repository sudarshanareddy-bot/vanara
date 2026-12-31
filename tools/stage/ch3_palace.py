"""The scenes of chapter 3's last level, A Stranger in the Palace. (Was tools/stage/ch3.py on its own branch; ch3.py holds the scenes of the first two levels.)"""
from stage import *

CHEST = "DEF-spine.003"

s = Stage("ch3_three_guests", "Chapter 3, 'Three guests', the beginning: a gallery at night, 9 m of flat floor from [0, -6] to [0, 3]; the kitchen door is at the left of the two, near [2.6, 0.5], where the cook stands. Then the player asks the three.", {
    "chapala": (None, 0.45, -5.4, (0.45, 9)), "angada": (None, -0.45, -5.4, (-0.45, 9)), "cook": ("runner", 3.4, 1.4, (3.4, 9), {"who": "worker1"}), "pot": ("thing:clay_pot", 3.4, 2.05, {"size": 1.5, "at": [3.4, 0.55, 2.05]})})
s.shot(6.4, raw([0.5, 1.75, 0.6], [0.0, 1.55, -3.6], to=[0.4, 1.75, 2.0], till=[0.0, 1.6, -0.9]), ("chapala", "Keep walking, and don't look at the kitchen. Somebody in there has been asking the maids which cave Rama sleeps in."),
       {"chapala": {"walk": (0.45, -0.6), "over": 5.6, "soft": [0, 0.5], "eyes": "angada"}, "angada": {"walk": (-0.45, -0.75), "over": 5.6, "soft": [0, 0.5]}})
s.shot(2.6, over("chapala", "angada", 1), ("angada", "Who?"), {"angada": {"face": "chapala", "clip": "Talk_Ask"}, "chapala": {"face": "angada"}})
s.shot(6.4, over("angada", "chapala", 1), ("chapala", "That's the trouble. Three people have come to us since the rain began. A cook, a singer and a potter. One of them isn't one of us."), {"chapala": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
s.shot(3.0, over("chapala", "angada", 1), ("angada", "How do you know?"), {"angada": {"clip": "Talk_1"}, "chapala": {"clip": "Idle"}})
s.shot(6.0, over("angada", "chapala", 1), ("chapala", "Go in there and take a deep breath. After four months of rain, everybody in this palace smells of wet fur."), {"chapala": {"clip": "Talk_3"}, "angada": {"clip": "Idle"}})
s.shot(4.6, raw([1.5, 1.75, 3.0], [3.4, 1.15, 1.75], to=[1.65, 1.72, 2.9]), None, {"cook": {"clip": "Give"}}, fx=[[0.3, "smoke", [3.4, 1.1, 2.05], 0.6], [1.6, "smoke", [3.4, 1.1, 2.05], 0.7]])
s.shot(5.8, two("angada", "chapala", 1, 2.6), ("chapala", "One of those three smells of nothing at all. I just can't tell which one, with all that soup."), {"chapala": {"clip": "Talk_1"}, "angada": {"eyes": "cook"}})
s.save()

s = Stage("ch3_potter_named", "Chapter 3, 'Three guests', when the player names the potter: his corner with the wheel. Flat 4 m; the stairs to the roofs go up at +x.", {
    "angada": (None, 0, 0, "potter"), "potter": ("runner", 0, 1.7, (4, 1.7), {"who": "worker2"}), "pot": ("thing:clay_pot", 0, 0, {"hidden": True})})
s.shot(5.4, over("potter", "angada", 1), ("angada", "The north bridge has been gone for a month. How did you get here yesterday?"), {"angada": {"clip": "Talk_1"}, "pot": {"show": True, "in_hands": ["potter", "both", 0, -0.14, 0.05]}, "potter": {"clip": "Hold", "face": (4, 1.7)}})
s.shot(3.6, on("potter", 20, 2.3, up=-0.28), [(1.6, "potter", "I flew.")], {"potter": {"clip": "Hold", "face": "angada"}, "angada": {"clip": "Idle"}})
s.shot(3.4, raw([-2.2, 1.6, -1.4], [0.5, 1.0, 0.9]), None, {"potter": {"clip": "Give_Out", "rate": 2.4}}, [(0.45, "pot", {"in_hands": None, "from": [0, 1.0, 1.15], "go": [0, 0.0, 0.42], "over": 0.35, "falls": True}), (0.8, "pot", {"show": False}), (0.85, "angada", {"clip": "Startle"}), (0.9, "potter", {"go": [6.0, 0, 2.4], "over": 1.9, "steps": True, "soft": [0.2, 0], "clip": "Jog_Fwd", "face": [30, 3]})],
       fov=46, fx=[[0.8, "stones", [0, 0.1, 0.42], 0.7], [0.8, "dust", [0, 0.1, 0.42], 0.8]])
s.save()

s = Stage("ch3_music_room", "Chapter 3, 'Tara's music room': a small dusty room, the instrument on its stand at [0, 0.62], Angada before it. Flat 3 m, a window behind it at +z.", {
    "angada": (None, 0, -1.6, (0, 9)), "covered": ("thing:veena_covered", 0, 0.62), "bare": ("thing:veena_bare", 0, 0.62, {"hidden": True}), "cloth": ("thing:veena_cloth", 0, 0, {"hidden": True})})
s.shot(5.0, raw([2.3, 1.55, 2.5], [0.1, 1.3, -0.1], to=[2.1, 1.5, 2.3]), None, {"angada": {"walk": (0, 0.02), "speed": 0.7, "eyes": "covered"}})
s.shot(5.0, raw([1.9, 1.75, 2.0], [0.05, 1.3, 0.3]), None, {"angada": {"clip": "Uncover", "face": (0, 9), "eyes": "bare"}}, [(1.35, "covered", {"show": False}), (1.35, "bare", {"show": True}), (1.35, "cloth", {"show": True, "in_hands": ["angada", "R", 0, 0, 0], "within": 0.01})])
s.shot(5.6, raw([0.75, 1.40, 1.30], [0.02, 0.95, 0.45], to=[0.70, 1.36, 1.22]), None, {"angada": {"clip": "Bow_Head", "eyes": None, "hands": {"L": {"at": [0.10, 0.99, 0.60], "skin": [0, 1, 0], "along": [-0.2, -0.3, 1], "pole": [1, -0.3, 0], "grab": 0.25}}}}, [(3.0, "angada", {"hands": {}})], fx=[[1.9, "sound:bell", -14.0, 0.75]])
s.shot(6.0, raw([-2.5, 1.5, 0.0], [0.0, 1.28, 0.3], to=[-2.4, 1.48, 0.0]), None, {"angada": {"clip": "Uncover", "eyes": None}}, [(1.4, "covered", {"show": True}), (1.4, "bare", {"show": False}), (1.4, "cloth", {"show": False, "in_hands": None}), (2.0, "angada", {"clip": "Bow_Head", "blend": 0.8})])
s.save()

s = Stage("ch3_north_wall", "Chapter 3, 'Under the north wall', in the rain: flat 6 m, the wall at +z from z = 3.2, a stone to sit on at [0.9, 2.2] (0.42 m high, placed by this scene). Then the fight with Karkasha.", {
    "potter": ("runner", 0.5, 1.6, (0.5, 9), {"who": "worker2"}), "shuka": ("runner", 0.5, 1.6, (0.5, 9), {"who": "shuka", "hidden": True}), "angada": (None, 0, -5.0, "potter"), "stone": ("prop:stone", 0.9, 2.2, {"size": 0.62}),
    "bird": ("parrot", 0.5, 1.6, {"hidden": True}), "karkasha": ("runner", 0, 6, (0, -9), {"who": "o_karkasha", "holds": "broadaxe", "size": 1.13, "hidden": True})})
s.shot(4.4, raw([-1.5, 1.7, -6.0], [0.3, 1.4, 0.6], to=[-1.3, 1.7, -3.8]), None, {"angada": {"walk": (0, -1.1), "over": 3.4, "clip": "Jog_Fwd", "soft": [0, 0.5]}})
s.shot(5.2, raw([0.2, 1.65, -0.9], [0.5, 1.5, 1.6]), None, {"potter": {"face": "angada", "turns": 2.5}, "angada": {"at": (-0.9, -1.1)}},
       [(2.6, "potter", {"show": False}), (2.6, "shuka", {"show": True, "face": "angada", "turns": 99})], fx=[[2.45, "flash", [0.5, 1.2, 1.6], 0.5], [2.5, "water", [0.5, 1.6, 1.6], 1.0], [2.55, "smoke", [0.5, 1.0, 1.6], 0.5]])
s.shot(4.0, over("shuka", "angada", 1), ("angada", "You're Shuka. I've got your seal."), {"angada": {"at": (0, -0.6), "face": "shuka", "clip": "Talk_1"}, "shuka": {"face": "angada"}})
s.shot(3.6, over("angada", "shuka", 1), ("shuka", "I wondered where I'd lost it."), {"shuka": {"clip": "Talk_1"}, "angada": {"clip": "Idle"}})
s.shot(3.2, over("shuka", "angada", 1), ("angada", "You burned down our forest."), {"angada": {"clip": "Talk_3"}, "shuka": {"clip": "Idle"}})
s.shot(6.2, over("angada", "shuka", 1), ("shuka", "I told them where it was. Other people burned it. I used to think that made a difference."), {"shuka": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
s.shot(3.4, over("shuka", "angada", -1), ("angada", "Then why do you do it?"), {"angada": {"clip": "Talk_Ask"}, "shuka": {"clip": "Idle"}})
s.shot(5.4, raw([-1.0, 1.35, 0.3], [0.85, 1.12, 1.9]), ("shuka", "Because nobody else would have me."), {"shuka": {"at": (0.9, 1.78), "face": "angada", "clip": "Idle"}}, [(2.6, "shuka", {"clip": "Bench_Down"})])
s.shot(4.2, over("shuka", "angada", 1, high=0.25), ("angada", "What have you told Ravana about us?"), {"angada": {"clip": "Talk_1"}, "shuka": {"clip": "Bench"}})
s.shot(6.2, over("angada", "shuka", 1, apart=33, high=0.0), ("shuka", "That he can sleep in peace. Your king promised Rama an army as soon as the rain stopped."), {"shuka": {"clip": "Bench_Talk"}, "angada": {"clip": "Idle"}})
s.shot(4.0, on("shuka", 24, 2.2, up=-0.16), None, {"shuka": {"clip": "Bench_Palm"}})
s.shot(5.2, over("angada", "shuka", 1, apart=33, high=0.0), ("shuka", "It'll stop tonight. Go and look at what your king is doing."), {"shuka": {"clip": "Bench_Talk", "eyes": "angada"}})
s.shot(3.6, on("angada", 28, 1.9), None, {"angada": {"clip": "Idle", "eyes": [-14, 9, -20]}})
s.shot(5.8, over("angada", "shuka", 1, apart=33, high=0.0), ("shuka", "You don't look as if you sleep well either, Angada. What is it that you haven't told anybody?"), {"shuka": {"clip": "Bench_Talk"}, "angada": {"eyes": "shuka"}})
s.shot(5.6, raw([-1.6, 0.9, -3.4], [0.2, 2.2, 1.2], to=[-1.5, 0.8, -3.2], till=[0.2, 3.0, 1.6]), [(2.4, "karkasha", "Come on, little bird. They're paying me to bring you home.")], {"angada": {"clip": "Sword_Idle", "armed": True}, "karkasha": {"show": True, "from": [0.6, 3.4, 4.6], "face": (0, -9), "clip": "Idle"}, "shuka": {"clip": "Bench"}}, fov=46)
s.shot(5.2, raw([-1.7, 1.1, -0.8], [0.8, 1.4, 1.9], till=[0.8, 3.4, 2.4]), None, {"shuka": {"clip": "Clap_Once", "at": (0.9, 1.6)}, "angada": {"clip": "Idle"}}, [(0.7, "shuka", {"show": False}), (0.7, "bird", {"show": True, "from": [0.9, 1.1, 1.6], "go": [1.6, 6.5, 6.5], "over": 3.4, "ease": False, "face": [2, 12]})],
       fov=44, fx=[[0.62, "flash", [0.9, 1.2, 1.6], 0.4], [0.7, "leaves", [0.9, 1.3, 1.6], 0.7]])
s.save()

s = Stage("ch3_rain_stops", "Chapter 3, after the fight with Karkasha, on the same ground. The last drops, then none.", {"angada": (None, 0, 0, (0, 9))})
s.shot(6.5, on("angada", 32, 2.7, up=-0.34), None, {"angada": {"clip": "Idle"}}, [(1.4, "angada", {"clip": "Palm"})])
s.shot(4.0, raw([-0.6, 1.3, -1.7], [0.1, 1.9, 1.0], till=[0.1, 2.5, 1.0]), None, {"angada": {"clip": "Palm_Stay", "eyes": [0, 14, 20]}}, fov=42)
s.save()

s = Stage("ch3_king_asleep", "Chapter 3, 'The king is asleep': the king's hall by night, a room of its own.", {
    "couch": ("thing:couch", 0, 6.0, (0, -20)), "sugriva": (None, 0.40, 6.0, (0.40, -20), {"clip": "Loll"}), "wreath": ("thing:flowers", 0, 0), "cup": "thing:cup", "angada": (None, 0.3, -2.0, (0.3, 9)),
    "flute": ("runner", 3.4, 7.6, (0, 4.5), {"who": "young", "clip": "Flute"}), "drum": ("runner", -3.4, 7.4, (0, 4.5), {"who": "young_2", "clip": "Drum"}), "lamp1": ("lamp", 1.7, 5.4), "lamp2": ("lamp", -1.9, 5.7), "lamp3": ("lamp", 0.9, 7.4)}, set="kings_hall:night")
LIE = {"at": (0.40, 6.0, 0.2)}
s.shot(5.0, raw([1.7, 1.5, 8.0], [0.2, 1.1, 2.4], to=[1.6, 1.5, 7.8]), [(2.2, "angada", "The rain has stopped.")], {"sugriva": {**LIE, "clip": "Loll"}, "wreath": {"worn": ["sugriva", CHEST, 0, 0.188, 0]}, "cup": {"in_hands": ["sugriva", "R", 0, -0.02, 0]}, "angada": {"walk": (0.3, 3.9), "over": 3.9, "soft": [0, 0.5]}}, fov=42)
s.shot(4.6, on("sugriva", -24, 2.1, up=-0.25, high=0.25), ("sugriva", "Angada! Come and sit down! Have you eaten?"), {"sugriva": {"clip": "Loll_Talk", "eyes": "angada"}, "angada": {"face": "sugriva"}})
s.shot(5.0, raw([0.95, 0.95, 6.9], [0.25, 1.65, 4.0]), ("angada", "You promised Rama that you'd send the army when the rain stopped."), {"angada": {"clip": "Talk_1"}, "sugriva": {"clip": "Loll"}})
s.shot(5.6, on("sugriva", -24, 1.9, up=-0.25, high=0.25), ("sugriva", "And I will. Tomorrow. Do you know how long I slept on bare rock, up on that hill?"), {"sugriva": {"clip": "Loll_Talk"}, "angada": {"clip": "Idle"}})
s.shot(6.6, raw([-1.5, 1.15, 4.1], [0.35, 0.65, 6.0], to=[-1.4, 1.1, 4.25]), [(1.0, "sugriva", "Every night I thought your father was coming. Let me sleep in a bed for one more night.")], {"sugriva": {"clip": "Loll_Down", "eyes": None}, "cup": {}})
s.shot(4.0, on("angada", 14, 1.9), ("angada", "She hasn't got a bed."), {"angada": {"clip": "Talk_2", "eyes": "sugriva"}, "sugriva": {"clip": "Loll_Sleep", "blend": 0}})
s.shot(3.8, raw([1.7, 0.95, 4.3], [0.7, 0.55, 6.0], to=[1.6, 0.9, 4.45]), None, {"sugriva": {"clip": "Loll_Sleep"}})
s.shot(8.0, raw([-2.3, 1.35, 4.0], [0.2, 0.85, 5.4], to=[-2.2, 1.3, 4.05]), None, {"angada": {"at": (0.1, 5.02), "face": (0.2, 20), "clip": "Cup_Take"}}, [(1.5, "cup", {"in_hands": ["angada", "R", 0, -0.02, 0]}), (3.2, "angada", {"clip": "Cup_Down"}), (5.0, "cup", {"in_hands": None, "from": [-0.15, 0, 5.36]})], fov=40)
s.shot(3.6, raw([1.9, 0.75, 7.4], [0.1, 1.35, 4.6], to=[2.0, 0.5, 6.7]), None, {"angada": {"clip": "Idle", "at": (0.1, 4.8)}}, fov=46, heads=["angada"])
s.save()

s = Stage("ch3_at_the_gate", "Chapter 3, 'At the gate': the city gate of chapter two in morning sun. The gateway is at z = -1.5, the steps and the city at +z. Flat from z = -4 to 8, 3 m to both sides.", {
    "lakshmana": (None, 0, -1.2, (0, 9), {"bow": True, "clip": "Nock_Low"}), "arrow": ("thing:arrow_plain", 0, 0), "angada": (None, 0.4, 9.0, (0.4, -9)), "tara": (None, -0.4, 9.5, (-0.4, -9), {"hidden": True}),
    "r1": ("runner", 1.5, 2.0, (2, 20), {"who": "citizen1"}), "r2": ("chapala", -1.4, 3.0, (-2, 20), {"who": "woman1"}), "r3": ("runner", -2.2, 1.6, (-3, 20), {"who": "citizen2"}), "r4": ("chapala", 2.2, 3.6, (3, 20), {"who": "woman2"})})
flee = lambda x, z: {"at": (x, z), "walk": (x * 1.3, z + 11.5), "over": 3.4, "clip": "Jog_Fwd", "soft": [0, 0]}
s.shot(3.8, raw([-2.6, 1.3, 10.5], [0.2, 1.6, 2.0]), None, {"r1": flee(1.5, 1.0), "r2": flee(-1.3, 2.4), "r3": flee(-2.4, 0.6), "r4": flee(2.3, 3.2), "angada": {"walk": (0.4, 3.0), "over": 3.8, "soft": [0, 0], "clip": "Jog_Fwd"}, "arrow": {"draw": "lakshmana"}}, fov=44, fx=[[0.1, "sound:thunder", [0, 1, -1], 0.7]])
s.shot(4.6, raw([1.3, 1.75, 4.6], [0.05, 1.5, -1.0], to=[1.1, 1.72, 4.2]), None, {"angada": {"walk": (0.0, 0.75), "speed": 1.3, "soft": [0, 0.5]}, "r1": {"show": False}, "r2": {"show": False}, "r3": {"show": False}, "r4": {"show": False}, "lakshmana": {"clip": "Nock_Low", "eyes": "angada"}})
s.shot(3.0, over("angada", "lakshmana", 1), ("lakshmana", "Where's the king?"), {"angada": {"face": "lakshmana"}})
s.shot(2.8, over("lakshmana", "angada", -1), ("angada", "He's asleep."), {"angada": {"clip": "Talk_2"}})
s.shot(7.0, over("angada", "lakshmana", 1), ("lakshmana", "It hasn't rained for weeks. My brother sits up there every day and looks down this road, and nobody comes. Go and wake him up."), {"angada": {"clip": "Idle"}})
s.shot(3.2, over("lakshmana", "angada", -1), ("angada", "What did Rama say?"), {"angada": {"clip": "Talk_1"}})
s.shot(5.0, on("lakshmana", 24, 1.7), [(0, "lakshmana", "He asked me to speak gently. I'm trying to.")], {"angada": {"clip": "Idle"}}, [(3.0, "lakshmana", {"eyes": [1.5, 0.2, 3]})])
s.shot(4.8, raw([-2.3, 1.65, -1.7], [0.35, 1.35, 2.2]), [(2.4, "tara", "Let me talk to him, Angada.")], {"lakshmana": {"eyes": "angada"}, "tara": {"show": True, "at": (0.75, 6.2), "walk": (0.75, 1.55), "over": 3.6, "soft": [0, 0.5], "clip": "Walk"}, "angada": {"clip": "Idle"}}, [(2.2, "angada", {"eyes": "tara"})], fov=42)
s.shot(3.8, over("tara", "angada", 1, apart=26), ("angada", "Mother, he's got his bow in his hand."), {"angada": {"face": "tara", "clip": "Talk_2", "eyes": "tara"}, "tara": {"face": "angada"}})
s.shot(8.0, over("angada", "tara", -1, apart=26), ("tara", "The last time that an angry man stood at this gate, I asked your father not to go out. I'm not going to stand behind the door again."), {"tara": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
s.shot(5.6, raw([-2.3, 1.5, 0.6], [0.2, 1.45, 0.2]), None, {"angada": {"at": (-0.55, 1.7), "face": (0.2, -1.2), "eyes": "tara"}, "tara": {"at": (0.75, 1.55), "walk": (0.1, 0.1), "speed": 0.62, "clip": "Walk"}}, [(3.6, "tara", {"face": "lakshmana"}), (3.7, "lakshmana", {"clip": "Shamed_Nock", "eyes": None})], fov=42)
s.shot(5.2, over("lakshmana", "tara", -1), ("tara", "You've got every right to be angry. He gave his word, and he's forgotten it."), {"tara": {"clip": "Talk_1", "face": "lakshmana"}})
s.shot(3.6, over("tara", "lakshmana", 1), ("lakshmana", "Then you know why I'm here."), {"tara": {"clip": "Idle"}})
s.shot(7.0, over("lakshmana", "tara", -1), ("tara", "I do. But he lived in fear on that hill for years. Now he's got a home again, and his wife, and he doesn't know what day it is."), {"tara": {"clip": "Talk_3"}})
s.shot(4.0, raw([1.5, 1.35, -0.1], [0.05, 1.25, -0.8]), None, {"tara": {"clip": "Idle", "walk": (0.03, -0.15), "speed": 0.4, "face": "lakshmana"}})
s.shot(7.0, over("lakshmana", "tara", -1), ("tara", "Wiser men have lost count of the days. He's weak, but he isn't false. He would give up everything he has for your brother."), {"tara": {"clip": "Talk_1", "face": "lakshmana"}})
s.shot(2.8, on("lakshmana", 26, 1.6), None, {"tara": {"clip": "Idle"}})
s.shot(7.0, over("lakshmana", "tara", -1), ("tara", "He sent for the army days ago, and it hasn't come yet. Come in and wake him yourself. I only ask you to put that arrow away first."), {"tara": {"clip": "Talk_2"}})
s.shot(5.4, two("tara", "lakshmana", -1, 2.7), None, {"tara": {"clip": "Idle"}, "lakshmana": {"clip": "Shamed_Nock"}}, [(1.6, "lakshmana", {"clip": "Nock_Off"}), (4.6, "arrow", {"show": False})])
s.shot(6.6, two("tara", "lakshmana", -1, 2.5), [(2.8, "lakshmana", "Forgive me. I shouldn't have come to your door like this.")], {"lakshmana": {"clip": "Bow_Low"}, "arrow": {"show": False}})
s.shot(6.4, raw([1.0, 1.7, -4.0], [-0.2, 1.4, 1.6], to=[0.9, 1.7, -3.7]), None, {"lakshmana": {"clip": "Walk", "walk": (0.85, 6.0), "over": 5.6, "eyes": None}, "tara": {"walk": (-0.2, 6.6), "at": (-0.35, 0.3), "over": 5.6, "clip": "Walk"}, "angada": {"at": (-1.5, 1.4), "face": (0, -1.2), "clip": "Idle"}}, fov=44)
s.shot(4.2, raw([1.0, 1.6, -2.4], [-1.0, 1.45, 0.9]), None, {"angada": {"eyes": [0, 0.1, -1.2]}, "lakshmana": {"show": False}, "tara": {"show": False}})
s.save()

s = Stage("ch3_garland_on_floor", "Chapter 3, 'The garland on the floor': the king's hall in daylight, a room of its own.", {
    "couch": ("thing:couch", 0, 6.0, (0, -20)), "sugriva": (None, 0.40, 6.0, (0.40, -20), {"clip": "Loll_Sleep"}), "wreath": ("thing:flowers", 0, 0), "torn": "thing:flowers_held", "lakshmana": (None, 0.5, 3.1, "sugriva", {"bow": True}), "tara": (None, -0.9, 3.3, "sugriva"), "angada": (None, 1.95, 2.5, "sugriva"), "hanuman": (None, -2.0, 4.0, "sugriva")}, set="kings_hall")
W = {"worn": ["sugriva", CHEST, 0, 0.188, 0]}
s.shot(6.0, raw([1.9, 1.3, 7.6], [0.1, 0.9, 5.0], to=[1.8, 1.3, 7.45]), None, {"wreath": W, "sugriva": {**LIE, "clip": "Loll_Sleep"}}, [(0.8, "sugriva", {"clip": "Loll_Up"}), (4.0, "sugriva", {"eyes": "lakshmana"})], fov=44)
s.shot(6.4, raw([-1.5, 1.35, 3.8], [0.15, 1.35, 5.4], to=[-1.4, 1.35, 3.9]), [(3.4, "sugriva", "How long has it been dry?")], {"sugriva": {"at": (0.25, 5.4, 0.0), "clip": "Loll_Rise", "blend": 0, "eyes": [0.5, 3, -10]}}, [(3.2, "sugriva", {"eyes": "lakshmana"})], fov=42)
s.shot(3.4, over("sugriva", "lakshmana", 1), ("lakshmana", "Long enough."), {"sugriva": {"clip": "Idle"}})
s.shot(5.0, on("sugriva", 20, 2.7, up=-0.42, high=-0.1), None, {"sugriva": {"clip": "Tear", "eyes": None}}, [(1.1, "wreath", {"worn": None, "show": False}), (1.1, "torn", {"show": True, "in_hands": ["sugriva", "both"], "within": 0.01}), (2.6, "torn", {"in_hands": None, "from": [0.25, 0.75, 4.75], "go": [0.25, 0.03, 4.7], "over": 0.4, "falls": True})], fx=[[1.1, "petals", [0.25, 1.3, 4.9], 0.8]])
s.shot(6.4, over("lakshmana", "sugriva", -1), ("sugriva", "I have this house because of him. I have my wife because of him. And I've let him sit up there and wait."), {"sugriva": {"clip": "Talk_1", "eyes": "lakshmana"}})
s.shot(6.0, two("lakshmana", "sugriva", 1, 3.0), [(1.6, "sugriva", "I can't ask you to forgive that.")], {"sugriva": {"clip": "Namaste"}})
s.shot(6.2, over("sugriva", "lakshmana", 1), ("lakshmana", "I said some things about you on the way down here that you didn't hear. I'd like you to forgive those."), {"lakshmana": {"clip": "Talk_1"}, "sugriva": {"clip": "Idle"}})
s.shot(7.0, over("hanuman", "sugriva", 1, apart=24), ("sugriva", "Send to every mountain and every forest, as far as the sea. Tell them all to come. They've got ten days."), {"sugriva": {"face": "hanuman", "clip": "Talk_3", "eyes": "hanuman"}, "lakshmana": {"clip": "Idle", "eyes": "sugriva"}})
s.shot(8.4, over("sugriva", "hanuman", -1, apart=24), ("hanuman", "The first messengers are already on the road, my king. You gave the order on the day when I asked you for it. You were tired, and you may not remember."), {"hanuman": {"clip": "Talk_1"}, "sugriva": {"clip": "Idle"}})
s.shot(3.6, on("sugriva", -22, 1.8), None, {"hanuman": {"clip": "Idle"}})
s.shot(5.4, over("angada", "sugriva", 1, apart=24), ("sugriva", "Angada, take me up to the cave. I want to tell him myself."), {"sugriva": {"face": "angada", "eyes": "angada", "clip": "Talk_2"}})
s.save()

s = Stage("ch3_last_cloud", "Chapter 3, 'The last cloud': the path to the cave in the evening, grass, flat 4 m; the sky with the one cloud towards +z. Indra's gift goes home.", {
    "angada": (None, 0, -2.4, (0, 9), {"holds": "mace"}), "mace": ("thing:his_mace", 0.32, 0.75, {"hidden": True}), "sugriva": (None, 0.9, 5, (1, 40)), "lakshmana": (None, -0.4, 5.6, (-1, 40), {"bow": True})})
CLOUD = [2, 26, 42]
s.shot(4.6, raw([1.6, 1.7, -4.4], [0, 1.6, 2.0]), None, {"angada": {"walk": (0, 0), "over": 2.8, "soft": [0, 0.7]}, "sugriva": {"walk": (1.6, 10), "over": 4.6, "soft": [0, 0], "eyes": None}, "lakshmana": {"walk": (0.2, 10.6), "over": 4.6, "soft": [0, 0]}}, fov=42)
s.shot(6.4, raw([-2.1, 1.25, 2.2], [0.05, 0.95, 0.2], to=[-2.0, 1.2, 2.1]), None, {"angada": {"clip": "Kneel_Down"}, "sugriva": {"show": False}, "lakshmana": {"show": False}}, [(2.2, "angada", {"clip": "Kneel_Lay"}), (3.5, "angada", {"armed": False}), (3.5, "mace", {"show": True})], fov=42)
s.shot(5.2, on("angada", -32, 1.9), ("angada", "I took it up there with me. That night. I didn't use it."), {"angada": {"clip": "Kneel", "blend": 0, "eyes": "mace"}})
s.shot(5.0, raw([-0.75, 0.75, -1.7], [0.2, 2.1, 1.6]), ("indra", "That is why I left it with you until today."), {"angada": {"clip": "Kneel", "eyes": CLOUD}}, fov=46)
s.shot(5.4, raw([-1.6, 0.55, -1.2], [0.32, 0.35, 0.8], till=[0.6, 3.4, 4.0]), None, {"angada": {"eyes": "mace"}}, [(2.2, "angada", {"eyes": CLOUD})], fov=44, fx=[[0.6, "god:home", CLOUD, 1, "indra"]])
s.shot(3.6, on("angada", 26, 1.8), ("angada", "So it's over for good? The rain?"), {"angada": {"eyes": CLOUD}})
s.shot(5.6, raw([-0.75, 0.75, -1.7], [0.2, 2.1, 1.6], to=[-0.7, 0.8, -1.6]), ("indra", "It has rained for four months. He would have lost patience with both of us by now."), None, fov=46)
s.shot(5.0, on("angada", -24, 1.7), [(1.4, "angada", "He'd have told us to get up and mend the roof.")], {"angada": {"eyes": "mace"}}, [(3.2, "angada", {"eyes": CLOUD})])
s.shot(3.2, raw([-0.75, 0.75, -1.7], [0.2, 2.1, 1.6]), ("indra", "Then go and mend it."), None, fov=46)
s.shot(7.0, raw([1.2, 1.5, -2.6], [0.1, 1.6, 3.0], till=[0.1, 2.3, 4.0]), None, {"angada": {"clip": "Kneel_Up", "eyes": None}}, [(0.7, "mace", {"show": False}), (0.7, "angada", {"armed": True}), (2.6, "angada", {"eyes": CLOUD})], fov=44, fx=[[4.4, "sound:thunder", -20.0, 0.7]])
s.save()

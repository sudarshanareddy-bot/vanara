"""The Waiting Fires, second part: Hanuman in Sita's grove at night. Plan: /mnt/project-files/rework/plans-ch7-8.md, page 2.
Writes slice/levels/rw_waiting_fires_2.json and its story. The grove lies at [0, 0]; he comes over the roofs from +z."""
import math
from kit import *
from stage import *

SITA = {"look": "lady", "at": [1.5, -1.9], "face": [0.6, 0, -20], "clip": "Sit_Far"}
HAN = {"look": "hanuman", "double": True, "size": 0.42}
BOUGH = [-1.5, 3.25, -1.35]  # where he sits above her

# ------------------------------------------------------------------ the grove at night
night = [
    sh([-5.6, 2.3, -6.2], [1.2, 1.0, -2.0], to=[-4.6, 2.1, -5.4], fov=44, secs=5.5),
    sh([-2.3, 3.75, -0.5], [1.5, 0.7, -2.0], to=[-2.2, 3.7, -0.65], fov=40, secs=5.0),
    sh([0.6, 1.5, -5.6], [3.9, 1.35, -3.2], "One of the guards: Two more months, my lady. After that the king won't ask you again.", fov=36, speaker="g1",
       do={"g1": {"from": [2.7, 0, -3.9], "face": "sita", "clip": "Idle_Talking", "blend": 0}}),
    sh([0.2, 1.05, -3.6], [1.5, 0.75, -1.9], fov=32, secs=3.6),
    sh([4.5, 1.5, -4.3], [3.7, 1.4, -2.3], "Trijata: Leave her alone. I had a dream last night.", fov=34, do={"trijata": {"face": "g1", "eyes": "g1"}}),
    sh([5.1, 1.45, -4.0], [3.6, 1.3, -2.3], "Trijata: I saw this city fall into the sea, and I saw her sitting beside her husband, in white.", to=[4.9, 1.2, -4.0], fov=32, do={"trijata": {"eyes": "sita"}}),
    sh([4.4, 1.6, -1.4], [2.7, 1.45, -3.9], fov=32, secs=2.8, do={"g1": {"face": "trijata", "eyes": "trijata", "clip": "Idle"}}),
    sh([4.4, 1.5, -4.2], [3.7, 1.4, -2.3], "Trijata: Be kind to her, all of you, while you can still ask her to forgive you.", fov=34),
    sh([-3.4, 1.9, 0.6], [3.0, 1.0, -4.0], fov=42, secs=5.0, do={"g1": {"go": [6.4, 0, -9.0], "over": 5.0, "steps": True, "soft": [0.4, 0], "clip": "Walk", "face": [7, 0, -10]}, "g2": {"go": [7.4, 0, -8.0], "over": 5.4, "steps": True, "soft": [0.7, 0], "clip": "Walk", "face": [9, 0, -10]},
        "trijata": {"clip": "Sit_Low_Stay"}}),
    sh([-3.4, 1.7, -5.6], [0.9, 1.1, -1.7], to=[-3.0, 1.65, -4.9], fov=36, secs=6.0, do={"g1": {"from": [20, 0, -20]}, "g2": {"from": [22, 0, -20]},
        "sita": {"from": [1.5, 0, -2.1], "go": [0.62, 0, -1.55], "over": 3.6, "steps": True, "soft": [0.5, 0.6], "clip": "Walk", "then": "Tree_Lean", "face": [0.1, 0, 0]}}),
    sh([-1.7, 1.55, -2.9], [0.55, 1.4, -1.3], "Sita: Rama. I do not know if you are still looking for me.", to=[-1.5, 1.5, -2.75], fov=32, do=place("sita", 0.62, -1.55, [0.1, 0, 0], clip="Tree_Lean")),
    sh([-1.5, 1.5, -2.75], [0.55, 1.4, -1.3], "Sita: I cannot hear you any more.", to=[-1.4, 1.48, -2.65], fov=30),
    sh([0.1, 3.75, -3.1], [-1.4, 3.65, -1.4], fov=36, secs=4.0, do={"hanuman": {"eyes": "sita", "clip": "Hold_Heart", "blend": 0}},
       ask=["Hanuman", [["Speak to her", "tell"]]]),
    sh([0.1, 3.75, -3.1], [-1.4, 3.65, -1.4], "Hanuman: There was a king whose name was Dasharatha.", id="tell", fov=34, secs=5.0, do={"hanuman": {"clip": "Idle_Talking"}}),
    sh([-3.0, 1.5, -5.2], [-0.5, 2.6, -1.4], "Hanuman: He had a son who never broke his word. The son's name was Rama.", to=[-2.8, 1.5, -5.0], fov=50, heads=["hanuman"], secs=6.4),
    sh([1.9, 1.5, -3.5], [0.55, 1.35, -1.5], fov=32, secs=3.4, id="more", do=place("sita", 0.62, -1.55, [0.1, 0, 0], clip="Tree_Lean"),
       ask=["Hanuman", [["The bow", "bow"], ["The hut by the river", "forest"], ["The golden deer", "deer"], ["Tell her why he is here", "end"]]]),
    # the bow
    sh([0.0, 3.7, -3.0], [-1.4, 3.65, -1.4], "Hanuman: There was a bow that no king could lift. He lifted it, and it broke in his hands.", id="bow", fov=36),
    sh([-1.6, 1.5, -3.0], [0.55, 1.4, -1.4], "Hanuman: A girl was watching from a window, and she had already made up her mind.", off="sita", to=[-1.4, 1.45, -2.8], fov=32, then="more"),
    # the hut by the river
    sh([-3.0, 1.5, -5.2], [-0.5, 2.6, -1.4], "Hanuman: They had a hut by a river, and very little to eat.", id="forest", fov=50, heads=["hanuman"]),
    sh([1.8, 1.5, -3.3], [0.55, 1.35, -1.5], "Hanuman: People say that those were the happiest years of their lives.", off="sita", to=[1.6, 1.45, -3.1], fov=32, then="more"),
    # the golden deer
    sh([0.0, 3.7, -3.0], [-1.4, 3.65, -1.4], "Hanuman: One day a golden deer stood in front of the hut. She wished for it, and so he went after it.", id="deer", fov=36),
    sh([-1.5, 1.5, -2.9], [0.55, 1.4, -1.4], "Hanuman: He would have brought her the moon.", off="sita", to=[-1.3, 1.45, -2.7], fov=30, then="more"),
    # why he is here
    sh([-3.0, 1.5, -5.2], [-0.5, 2.6, -1.4], "Hanuman: He went to live in the forest, to keep his father's promise. His wife went with him, because she would not stay behind.", id="end", fov=50, heads=["hanuman"], secs=7.6),
    sh([-1.3, 1.6, -2.1], [0.5, 1.45, -1.3], "Hanuman: One day a thief came to their house while he was away. Rama has been looking for her ever since.", off="sita", to=[-1.1, 1.55, -2.0], fov=30, secs=7.0),
    sh([0.0, 3.7, -3.0], [-1.4, 3.65, -1.4], "Hanuman: He has asked every tree and every river. And he has sent someone who has now found her.", fov=34, secs=6.6),
    sh([-1.7, 1.5, -2.9], [0.55, 1.45, -1.5], to=[-1.6, 1.4, -2.8], fov=32, secs=5.4, do={"sita": {"from": [0.72, 0, -1.8], "clip": "Idle", "blend": 0, "face": [0.1, 0, 0]}}, cues=[[1.6, "sita", {"face": [-1.5, 0, -1.4], "turns": 1.4, "eyes": "hanuman"}]]),
]
grove_night = scene("tales", "The Grove at Night", "Sit in the old tree", [0, 0], {
    "sita": SITA, "hanuman": {**HAN, "at": BOUGH, "face": "sita", "clip": "Crouch"}, "trijata": {"look": "lady", "at": [3.7, -2.3], "face": [2.6, 0, -6], "clip": "Sit_Hear"},
    "g1": {"look": "lady", "at": [2.7, -3.9], "face": "sita"}, "woman3": {"look": "lady", "at": [6.0, -2.9], "face": [3, 0, -3], "clip": "Sit_Low_Stay"},
    "g2": {"look": "lady", "at": [5.0, -5.0], "face": "sita"}, "lamp1": {"look": "lamp", "size": 1.3, "at": [2.5, -3.1]}, "lamp2": {"look": "lamp", "size": 1.3, "at": [-0.9, -2.5]}}, night, "ashoka_grove:night", after="in", r=11)

# ------------------------------------------------------------------ the ring
S, H = [1.0, 0, -2.6], [-0.6, 0, -4.6]
ring = [
    sh([-3.6, 1.5, -6.4], [0.2, 0.9, -3.0], to=[-3.2, 1.4, -6.0], fov=42, secs=5.4, do={"hanuman": {"from": [-0.9, 0, -3.4], "go": H, "over": 1.8, "steps": True, "clip": "Walk", "then": "Namaste", "face": "sita"}, "sita": {"from": [0.8, 0, -2.0], "clip": "Idle"}},
       cues=[[3.0, "hanuman", {"clip": "Namaste", "face": "sita"}]]),
    sh([-1.5, 0.95, -5.9], [0.9, 1.25, -2.4], fov=38, secs=3.0, do={"sita": {"from": [0.8, 0, -2.4], "go": [1.2, 0, -1.9], "over": 1.6, "face": "hanuman", "clip": "Idle", "eyes": "hanuman"}, "hanuman": {**place("hanuman", *[H[0], H[2]], face="sita", clip="Bow_Head_Stay")["hanuman"]}}),
    sh([-1.0, 1.35, -4.0], [1.2, 1.35, -1.9], "Sita: The last one who came to my door so politely was dressed as a holy man.", fov=32, secs=5.6),
    sh([-0.8, 1.4, -3.7], [1.2, 1.4, -1.9], "Sita: It was Ravana. If you are Ravana, go away.", to=[-0.7, 1.4, -3.6], fov=30),
    sh([0.9, 0.75, -3.0], [-0.6, 0.55, -4.6], "Hanuman: I am Hanuman. I am Rama's messenger.", fov=34, do={"hanuman": {"clip": "Idle", "eyes": "sita"}}),
    sh([0.7, 0.75, -3.2], [-0.6, 0.55, -4.6], "Hanuman: You are right to be careful, my lady. Ask me anything you like.", fov=32),
    sh([-1.0, 1.35, -4.0], [1.2, 1.35, -1.9], "Sita: Then tell me what he looks like.", fov=32),
    sh([0.9, 0.8, -3.0], [-0.6, 0.55, -4.6], "Hanuman: He has long arms, and a voice like a drum that is far away. He looks at everybody as if he had time for them.", fov=34, secs=7.4, do={"hanuman": {"clip": "Idle_Talking"}}),
    sh([-1.9, 1.1, -5.9], [0.7, 1.1, -2.6], fov=36, secs=3.0),
    sh([0.8, 0.75, -3.1], [-0.6, 0.55, -4.6], "Hanuman: His brother is as fair as gold. He is always looking over his shoulder, to see whether Rama is safe.", fov=32, secs=6.6),
    sh([-0.8, 1.4, -3.6], [1.2, 1.4, -1.9], "Sita: Yes. That is Lakshmana.", fov=28, secs=5.0),
    # he lays it down and goes back
    sh([-2.6, 0.9, -3.0], [0.2, 0.35, -3.5], fov=38, secs=6.4, do={"hanuman": {"go": [0.05, 0, -3.65], "over": 1.6, "steps": True, "clip": "Walk", "then": "Knees", "face": "sita"}, "ring": {"in_hands": ["hanuman", "R"]}},
       cues=[[2.6, "ring", {"in_hands": None, "from": [0.35, 0.03, -3.2]}], [3.4, "hanuman", {"clip": "Idle"}], [3.8, "hanuman", {"go": [-1.0, 0, -5.0], "over": 2.0, "steps": True, "clip": "Walk", "then": "Idle", "face": "sita"}]]),
    sh([0.95, 0.22, -3.9], [0.35, 0.05, -3.2], to=[0.85, 0.2, -3.75], fov=30, secs=4.0, do={"ring": {"in_hands": None, "from": [0.35, 0.03, -3.2]}}),
    sh([-1.9, 1.3, -4.4], [0.6, 0.95, -2.8], fov=36, secs=4.6, do={"sita": {"from": [1.0, 0, -2.2], "go": [0.6, 0, -2.85], "over": 1.6, "steps": True, "clip": "Walk", "then": "Ring", "face": [0.0, 0, -4.4]}, "ring": {"from": [0, -9, 0]}}),
    sh([-0.6, 1.35, -4.5], [0.55, 1.35, -2.85], to=[-0.5, 1.36, -4.35], fov=30, secs=7.5, do={"sita": {**place("sita", 0.6, -2.85, [-0.2, 0, -4.8], clip="Ring")["sita"], "eyes": None}}),
    sh([2.1, 1.5, -3.9], [0.4, 1.3, -2.9], to=[2.3, 1.5, -4.3], fov=34, secs=5.5, do={"sita": {"clip": "Ring_Stay"}}),
    sh([-0.9, 1.4, -4.4], [0.6, 1.38, -2.85], "Sita: Is he well?", fov=28, do={"sita": {"eyes": "hanuman"}}),
    sh([0.2, 0.8, -3.7], [-1.0, 0.55, -5.0], "Hanuman: He is well. He is not happy.", fov=34, do={"hanuman": place("hanuman", -1.0, -5.0, "sita", clip="Idle")["hanuman"]}),
    sh([-0.9, 1.4, -4.4], [0.6, 1.38, -2.85], "Sita: Does he still think of me?", fov=27),
    sh([0.1, 0.8, -3.8], [-1.0, 0.55, -5.0], "Hanuman: He does not notice the rain, or the cold. When he sleeps, he says your name.", fov=33),
    sh([2.0, 1.45, -4.0], [0.4, 1.3, -2.9], fov=30, secs=3.2, do={"sita": {"clip": "Ring_Stay", "eyes": None}}),
    sh([-2.4, 1.0, -6.4], [0.3, 1.0, -3.1], "Hanuman: When he sees a flower that you would like, he turns round to show it to you.", fov=38),
    sh([-0.8, 1.4, -4.3], [0.6, 1.38, -2.85], "Sita: That is good to hear, and it hurts. Why has he not come?", to=[-0.7, 1.4, -4.2], fov=27, do={"sita": {"eyes": "hanuman"}}),
    sh([0.2, 0.8, -3.7], [-1.0, 0.55, -5.0], "Hanuman: He does not know where you are. Nobody knew, until this morning.", fov=33, secs=6.0),
    sh([-2.2, 1.0, -6.2], [0.3, 1.0, -3.1], "Hanuman: But a boy saw you, my lady. He was sitting high in a tree when you threw down your jewels. He told us.", fov=36, secs=6.8, cues=[[5.2, "sita", {"eyes": "hanuman", "clip": "Idle"}]]),
    sh([-0.8, 1.4, -4.3], [0.6, 1.38, -2.85], "Sita: I remember him. I looked at him, and I thought: he will tell somebody. Thank him for me.", to=[-0.7, 1.4, -4.2], fov=27, secs=7.0, do={"sita": {"eyes": "hanuman", "clip": "Idle"}}),
]
the_ring = scene("ring", "The Ring", "Climb down to her", [0, 0], {"sita": {"look": "lady", "at": [0.8, -2.0], "face": [-0.8, 0, -5]}, "hanuman": {**HAN, "at": [-0.9, -3.4], "face": "sita"}, "ring": {"look": "thing:seal_ring", "at": [0, -9, 0]}, "blade": {"look": "thing:blade", "at": [0.2, 0.0, -3.5]}},
                 ring, "ashoka_grove:first_light", after="tales", r=14)

# ------------------------------------------------------------------ she stays
stays = [
    sh([-3.4, 1.4, -6.6], [0.0, 0.9, -3.6], "Hanuman: You need not wait for him. Sit on my back, and you will be with him this evening.", to=[-3.1, 1.3, -6.3], fov=38),
    sh([-1.2, 1.1, -5.6], [0.6, 1.25, -2.85], "Sita: You are very kind. But you are quite small.", fov=34, do={"sita": {"eyes": "hanuman"}}),
    sh([5.2, 0.9, -6.6], [1.4, 4.2, -14.0], to=[5.6, 0.8, -6.2], fov=66, secs=7.5, do={"hanuman": {"from": [1.2, 0, -14.0], "face": [3, 0, -5], "clip": "Idle", "blend": 0, "grow": 6.0}}, fx=[[0.6, "quake", [1.2, 0, -14.0], 0.4]]),
    sh([-0.5, 1.15, -4.7], [0.6, 1.5, -2.85], to=[-0.45, 1.1, -4.6], fov=32, secs=4.0, do={"sita": {"eyes": [1.6, 7.5, -13], "face": [1.6, 0, -13]}}),
    sh([5.6, 0.8, -6.2], [1.3, 3.0, -14.0], fov=62, secs=3.4, do={"hanuman": {"grow": 0.42}}),
    sh([-3.2, 1.3, -5.0], [0.2, 1.0, -3.3], "Sita: I see. Forgive me.", fov=38, secs=4.6, do={"hanuman": place("hanuman", -0.7, -4.7, "sita", clip="Namaste")["hanuman"], "sita": {"face": "hanuman", "eyes": "hanuman"}}),
    sh([1.9, 1.5, -4.4], [0.6, 1.35, -2.85], to=[1.7, 1.5, -4.3], fov=30, secs=4.0, do={"sita": {"eyes": None, "clip": "Idle"}}),
    sh([-1.0, 1.4, -4.6], [0.6, 1.35, -2.85], "Sita: No. They would come after us, and you would have to fight them over the sea, with me on your back.", fov=30, secs=6.6, do={"sita": {"eyes": "hanuman", "clip": "Talk_1"}}),
    sh([-0.9, 1.4, -4.5], [0.6, 1.35, -2.85], "Sita: If I fell, everything would have been for nothing.", fov=28, do={"sita": {"clip": "Idle"}}),
    sh([0.5, 0.8, -3.5], [-0.7, 0.55, -4.7], "Hanuman: I would not let you fall.", fov=34, do={"hanuman": {"clip": "Idle"}}),
    sh([-1.0, 1.4, -4.6], [0.6, 1.35, -2.85], "Sita: I believe you. But there is something else. I was carried off once, while nobody was looking.", fov=30, secs=6.6),
    sh([-0.6, 1.42, -4.1], [0.6, 1.4, -2.85], "Sita: I will not be carried off a second time, not even by a friend.", to=[-0.5, 1.42, -4.0], fov=27),
    sh([2.9, 1.7, -1.0], [-1.0, 2.1, -9.0], fov=46, secs=4.0, do={"sita": {"face": [-1.4, 0, -30], "turns": 1.5, "eyes": [-1.4, 5, -30]}}),
    sh([2.2, 1.35, -4.2], [0.6, 1.4, -2.85], "Sita: Rama shall come here, in the daylight, and Ravana shall see him.", fov=30, do={"sita": {"clip": "Sit_Firm" if False else "Idle"}}),
    sh([2.0, 1.35, -4.0], [0.6, 1.42, -2.85], "Sita: Then I will walk out of this garden on my own feet.", to=[1.9, 1.35, -3.9], fov=26),
    sh([-3.0, 1.0, -4.6], [0.1, 0.8, -3.6], "Hanuman: I will tell him that. In those words.", fov=36, do={"hanuman": {"clip": "Knees_Low", "blend": 0.6}, "sita": {"face": "hanuman", "eyes": "hanuman", "turns": 2.0}}),
    sh([-1.0, 1.4, -4.6], [0.6, 1.35, -2.85], "Sita: Two months are left. He must hurry.", fov=30),
    # the jewel
    sh([-1.1, 1.3, -4.3], [0.5, 1.1, -3.0], "Sita: My father gave me this for my wedding. Give it to him. And tell him that I remember the crow.", fov=32, secs=7.0,
       do={"sita": {"clip": "Give_Low_Out", "face": "hanuman"}, "jewel": {"in_hands": ["sita", "both", 0, 0.03, 0]}, "hanuman": place("hanuman", -0.1, -3.85, "sita", clip="Take")["hanuman"]}),
    sh([1.5, 0.95, -4.7], [-0.05, 0.65, -3.8], "Hanuman: The crow, my lady?", fov=32, do={"jewel": {"in_hands": ["hanuman", "both", 0, 0.02, 0]}, "hanuman": {"clip": "Hold"}, "sita": {"clip": "Give_Low_Back"}}),
    sh([-1.0, 1.4, -4.5], [0.6, 1.35, -2.85], "Sita: He will know. We were in the forest. He had fallen asleep, and a crow hurt me.", fov=30, do={"sita": {"clip": "Talk_1"}}),
    sh([-1.8, 0.85, -4.2], [0.4, 0.6, -3.0], "Sita: He woke up, and he threw a blade of grass after it.", fov=34, do={"hanuman": place("hanuman", -0.9, -4.9, "sita", clip="Idle")["hanuman"], "jewel": {"in_hands": None, "from": [0, -9, 0]}, "sita": {**place("sita", 0.75, -2.7, [0.1, 0, -3.6], clip="Grass")["sita"], "eyes": None}}),
    sh([-0.6, 0.45, -4.1], [0.35, 0.35, -3.0], "Sita: The crow flew round the whole world, and that blade of grass was always behind it.", fov=34, secs=6.4),
    sh([-1.0, 1.4, -4.5], [0.6, 1.35, -2.85], "Sita: Ask him where his blade of grass is now.", to=[-0.9, 1.4, -4.4], fov=28, do={"sita": {**place("sita", 0.6, -2.85, "hanuman", clip="Idle")["sita"], "eyes": "hanuman"}}),
    sh([0.75, 0.42, -4.1], [0.2, 0.05, -3.45], to=[0.65, 0.36, -4.0], fov=34, secs=3.4),
    sh([-3.8, 1.6, -7.4], [0.1, 0.9, -3.4], "Hanuman: It is on its way.", to=[-4.6, 2.4, -8.8], fov=40, secs=6.5, do={"hanuman": {"clip": "Bow_Head_Stay", "eyes": None}}),
]
she_stays = scene("stays", "She Stays", "Stay with her", [0, 0], {"sita": {"look": "lady", "at": [0.6, -2.85], "face": "hanuman"}, "hanuman": {**HAN, "at": [-0.7, -4.7], "face": "sita"}, "jewel": {"look": "prop:chudamani", "size": 0.14, "at": [0, -9, 0]}, "blade": {"look": "thing:blade", "at": [0.2, 0.0, -3.5]}},
                  stays, "ashoka_grove:morning", after="ring", r=14)

# ------------------------------------------------------------------ the land: a few roofs, the wall, the garden
roofs = [{"id": "r1", "at": [2, 82], "half": [7, 6], "top": 12.0}, {"id": "r2", "at": [-12, 69], "half": [7, 5], "top": 10.0}, {"id": "r3", "at": [1, 56], "half": [5, 5], "top": 10.8}, {"id": "r4", "at": [-7, 42], "half": [7, 6], "top": 8.0}]
B = []
for i, (x, z, f) in enumerate([(-30, 84, 3), (-31, 68, 2), (-32, 52, 3), (18, 70, 2), (20, 54, 2), (24, 86, 3), (-14, 86, 2), (34, 66, 3), (36, 50, 2), (-46, 60, 3), (-46, 78, 2), (8, 44, 1), (48, 60, 3), (-46, 44, 2), (44, 80, 3)]):
    B.append(["town_house", x, z, round((i * 7 % 4) * math.pi / 2, 3), 1.0, {"stone": "lanka", "wide": 9.0, "deep": 8.4, "floors": f, "seed": i % 6 + 1}])
d = {
    "id": "rw_waiting_fires_2", "name": "The Waiting Fires", "kicker": "CHAPTER SEVEN", "chapter": 7, "number": 0,
    "intro": "In Lanka, on the same night, Hanuman has searched the whole city, one roof after another.",
    "source": "Valmiki's Ramayana, Sundara Kanda 15 to 38", "goal": "Find Sita", "seed": 72, "realm": "garden",
    "land": {"middle": [0, 26], "half": [66, 88]}, "land_look": {"paved": 1.0, "slab": [0.80, 0.74, 0.66]}, "start": [2, 84], "passage": {"walk": False}, "sky": {"time": "late_night", "weather": "clear"},
    "player": {"who": "hanuman", "size": 0.5, "fights": False}, "town": True,
    "trail": [[0, -33, 0, -8, 1.3], [0, 8, 0, 20, 1.2], [8, 0, 10, 1, 1.0], [0, 36, 0, 95, 2.0]], "country": {"hills": 0.1, "places": []}, "scatter_hills": False, "buildings": B, "camps": [], "mix": False, "powers": [],
    "views": [{"look": "behind", "climb": True, "at": [0, 68], "half": [54, 32], "yaw": 180, "tilt": 20, "high": 1.6, "shows": 13, "line": False, "cut": False, "follow": True}],
    "extras": [{"do": "ashoka_grove", "id": "grove", "at": [0, 0]},
               {"do": "roofs", "id": "roofs", "roofs": roofs, "flat": [[-54, 36, 54, 96]], "zone": [-54, 35.5, 54, 98, 6.0], "wakes": [[[], [2, 84, 12.0]]], "ways": {"wall": ["r2", "r3", "r4"]},
                "lights": [[-7, 11, 64, 12], [-8, 13, 80, 12], [-9, 9, 47, 12], [7, 13, 56, 12], [-22, 6, 60, 14], [12, 6, 62, 14]]},
               {"do": "flag", "id": "at_wall", "opens": ["wall"], "at": [-7, 42], "near": [-7, 8.0, 42, 6.5]},
               {"do": "grove_watch", "id": "watch", "at": [0, 0], "opens": ["in"], "when": ["done:wall"], "goal": [0, 0], "goal_far": 4.5,
                "beats": [{"way": [[-28, 13.5], [-7, 15.5]], "speed": 1.5}, {"way": [[-18.5, -4], [-13.2, 0.5], [-13.0, 9]], "speed": 1.2, "from": 5},
                          {"way": [[round(9.3 * math.cos(a * math.pi / 8), 2), round(9.3 * math.sin(a * math.pi / 8), 2)] for a in range(16)], "ring": True, "speed": 1.3, "from": 20}],
                "posts": [[-3.2, 12.8, -2, 14], [-2.0, 14.0, -3.2, 12.8], [7.0, 13.4, 5.6, 14.2]],
                "asleep": [[-8, 23.5], [-6.6, 24.2], [-19, 7.6], [-20.2, 6.6], [-7.2, -8.4], [3.4, -9.6], [12.0, -3.2], [-12.4, -10.4], [16.8, 8.2], [6.4, 24.6], [-20.0, 22.0]],
                "way": [[-14, 28], [-10.5, 20], [-16, 10.5], [-10.5, 4.5], [0, 0]]}],
    "tasks": [
        {"type": "solve", "id": "wall", "title": "The Last Wall", "goal": "Over the roofs to the garden wall", "area": [-7, 42, 6], "entry": [-7, 42], "clear": [], "main": True},
        {"type": "solve", "id": "in", "title": "The Garden Behind the Last Wall", "goal": "From tree to tree to the old tree in the middle", "area": [0, 0, 30], "entry": [0, 0], "clear": [], "after": "wall", "main": True},
        grove_night, the_ring, she_stays],
    "ending": {"after": "stays"},
}
story = {
    "cast": {}, "talks": [],
    "earned": [{"card": "simshapa", "when": ["done:tales"]}, {"card": "tokenring", "when": ["done:ring"]}, {"card": "shestays", "when": ["done:stays"]}],
    "barks": [{"id": "roofs", "who": "hanuman", "when": [], "says": "I have looked in every house. She is in none of them. There is one more wall."},
              {"id": "garden", "who": "hanuman", "when": ["done:wall"], "says": "Red flowers, and women asleep in the grass. I must stay in the trees."}],
}
write(d, story)
if __name__ == "__main__" and "scenes" in __import__("sys").argv:  # each scene by itself, to look at: part=scene level=test_grove file=_g_night
    for t in d["tasks"]:
        if t["type"] == "scene":
            json.dump({k: t[k] for k in ("at", "turn", "cast", "shots", "set")}, open(os.path.join(ROOT, "slice/stories/scenes/_g_%s.json" % t["id"]), "w"))

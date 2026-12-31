"""Chapter 8, The Far Shore: its scenes as in script/new/chapter-8.md. Run: python3 tools/stage/ch8_shore.py, then tools/levels/rework/far_shore.py.
In all of them but the last +z is Lanka and -z the sea."""
from stage import Stage, on, over, two, raw

LAND, SEA = (0, 60), (0, -60)

# ---------------------------------------------------------------- the end of the unfinished bridge
s = Stage("ch8_twenty_steps", "The Far Shore, 'The landing': on the bridge, its end 4 m before them, the beach beyond.", {
    "nala": (None, 0, 1.2, (0, -3)), "angada": (None, 0, -1.3, "nala"), "lakshmana": (None, 1.5, -1.9, LAND, {"bow": True}), "chapala": (None, -1.5, -1.8, LAND), "nila": (None, -2.6, -0.6, LAND), "jambavan": (None, 2.7, -3.0, LAND)})
s.shot(4.4, raw([-3.0, 3.0, -7.4], [0.4, 1.6, 14], to=[-2.6, 2.8, -6.2]), None, fov=52, fx=[[1.0, "sound:bolt", -6.0, 1.0], [2.2, "sound:bolt", -8.0, 1.2]], heads=[])
s.shot(4.8, on("nala", 20, 2.0), ("nala", "I need twenty steps more, and I need them to stop shooting at me!"), {"nala": {"clip": "Talk_Loud", "eyes": "angada"}})
s.shot(5.8, over("nala", "angada", 1), [(0.2, "angada", "You lay the stones, and we'll take care of the arrows."), (3.6, "angada", "Chapala, the left side. Nila, the right.")], {"angada": {"clip": "Talk_1", "eyes": "nala"}, "nala": {"clip": "Idle"}}, [(3.5, "angada", {"clip": "Point", "eyes": "chapala"})])
s.shot(2.2, raw([-0.3, 1.75, 1.6], [0.9, 1.65, -1.8]), ("angada", "Lakshmana?"), {"angada": {"clip": "Idle", "eyes": "lakshmana", "face": "lakshmana"}, "nala": {"at": (-1.2, 2.2), "face": LAND}}, fov=42, heads=["angada"])
s.shot(3.6, on("lakshmana", 24, 1.9), ("lakshmana", "I'm staying with you."), {"lakshmana": {"clip": "Idle", "eyes": "angada"}})
s.save()

# ---------------------------------------------------------------- the toy
s = Stage("ch8_toy_boat", "The Far Shore, 'The landing', its end: the beach after the fight; the little boat lies at [0, 0.8], a flat stone at [1.7, 1.1].", {
    "angada": (None, 0, -2.6, LAND), "chapala": (None, 2.4, -1.6, (0, 0)), "boat": ("thing:toy_boat", 0, 0.8), "stone": ("thing:seat_stone", 1.7, 1.1)})
s.shot(4.6, raw([1.3, 0.55, 2.6], [0.0, 0.35, 0.4], to=[1.1, 0.5, 2.2]), None, {"angada": {"walk": (0, 0.1), "then": "Kneel", "eyes": [0, 0.1, 0.8]}}, fov=40, heads=[])
s.shot(3.0, raw([1.5, 1.45, 3.2], [0.6, 1.05, -0.2]), ("chapala", "What have you got there?"), {"angada": {"at": (0, 0.1), "clip": "Idle", "face": (0.4, 3), "blend": 0, "hands": {"R": ["angada", -0.13, 1.1, 0.46], "L": ["angada", 0.13, 1.1, 0.46]}}, "boat": {"in_hands": ["angada", "both"]}, "chapala": {"walk": (1.3, -0.5), "face": "angada", "eyes": "angada"}}, fov=44, heads=["chapala"])
s.shot(4.6, on("angada", 26, 1.8), ("angada", "A toy. Children live here too."), {"angada": {"eyes": [0, 1.0, 0.7]}, "chapala": {"clip": "Idle"}})
s.shot(4.4, raw([4.3, 1.3, 3.5], [1.7, 0.8, 0.7], to=[4.0, 1.2, 3.2]), None, {"angada": {"at": (1.7, 0.3), "face": (1.7, 5), "hands": {}, "clip": "Kneel", "blend": 0, "eyes": [1.7, 0.4, 1.1]}, "boat": {"in_hands": None, "from": [1.7, 0.42, 1.1], "face": (6, 2)}, "chapala": {"at": (2.7, -0.4), "face": "angada"}}, fov=40, heads=[])
s.save()

# ---------------------------------------------------------------- the Ocean goes home
s = Stage("ch8_where_sea_ends", "The Far Shore, 'Where the sea ends': the water's edge in the evening, the sea at -z from z -2 on; the bridge behind him.", {
    "angada": (None, 0, 1.6, SEA)})
s.shot(5.4, raw([2.8, 1.7, 5.2], [-0.6, 1.0, -8], to=[2.4, 1.6, 4.6]), None, {"angada": {"walk": (0, -1.0), "speed": 1.0}}, sky=["evening", "clear"], fov=50, heads=[])
s.shot(5.0, raw([-1.9, 1.3, -3.4], [0.0, 1.3, -1.0], to=[-1.7, 1.3, -3.1]), ("ocean", "This is where I end. I cannot come up there with you."), {"angada": {"at": (0, -1.0), "face": SEA, "eyes": [0, 0.2, -5]}}, fov=40, heads=["angada"], fx=[[0.3, "water", [0.6, -0.6, -4.5], 1.4]])
s.shot(6.0, raw([2.8, 1.25, -3.8], [0.0, 0.75, -1.2], to=[2.5, 1.15, -3.5]), None, {"angada": {"clip": "Kneel_Down", "eyes": [0, 0, -1.8]}}, [(1.6, "angada", {"clip": "Kneel", "hands": {"R": ["angada", -0.12, 0.10, 0.62]}})], fx=[[2.6, "gold", [0, 0.1, -1.7]], [3.4, "water", [0, -0.8, -3.4], 1.6]], fov=42, heads=[])
s.shot(3.4, on("angada", -26, 1.7), ("angada", "You've carried us far enough."), {"angada": {"clip": "Kneel", "hands": {}, "eyes": [0, 0.2, -5]}}, heads=["angada"])
s.shot(5.8, raw([1.2, 1.2, 1.4], [-0.3, 0.5, -7], to=[1.1, 1.2, 1.1]), ("ocean", "I will hold the road until you come back. However many of you there are."), fx=[[0.4, "water", [-0.6, -0.8, -5.0], 1.8]], fov=50, heads=[])
s.shot(3.6, on("angada", -26, 1.7), ("angada", "All of us, I hope."), heads=["angada"])
s.shot(5.6, raw([3.4, 1.2, 1.0], [0, 0.5, -1.8], to=[3.6, 1.4, 1.4]), None, {"angada": {"clip": "Kneel"}}, fx=[[0.8, "water", [0, -0.9, -2.8], 1.4], [1.0, "sound:wind", -4.0, 0.7]], fov=48, heads=[])
s.save()

# ---------------------------------------------------------------- the top of the cliff
CITY = [0, 26, 240]
s = Stage("ch8_rama_in_lanka", "The Far Shore, 'Rama stands in Lanka': the top of the cliff, flat 5 m, the city at +z.", {
    "rama": (None, 0, -3.4, LAND, {"bow": True}), "lakshmana": (None, 1.9, -1.8, LAND, {"bow": True}), "hanuman": (None, -1.8, -0.6, (0, -3)), "vibhishana": (None, 4.4, 0.7, LAND), "angada": (None, -3.2, -1.6, (0, -3))})
s.shot(5.6, raw([-2.4, 1.5, 3.0], [0.2, 1.0, -1.6], to=[-2.2, 1.4, 2.6]), None, {"rama": {"walk": (0, 0), "speed": 1.1}, "hanuman": {"clip": "Bow_Head"}, "angada": {"eyes": "rama"}, "lakshmana": {"eyes": "rama"}}, sky=["dusk", "clear"], fov=46, heads=[])
s.shot(5.0, raw([3.0, 1.2, 3.0], [0.0, 0.8, 0.2], to=[2.7, 1.15, 2.7]), None, {"rama": {"at": (0, 0), "clip": "Kneel_Down", "eyes": [0, 0, 0.7]}}, [(1.5, "rama", {"clip": "Kneel", "hands": {"R": ["rama", -0.12, 0.05, 0.6]}})], fov=40, heads=[])
s.shot(5.4, raw([1.5, 1.9, -4.6], [-0.4, 2.6, 30], to=[1.4, 1.9, -4.2]), None, {"rama": {"clip": "Idle", "hands": {}, "eyes": CITY, "blend": 0}, "hanuman": {"clip": "Idle", "face": LAND}}, fov=50, heads=[])
s.shot(3.6, on("rama", 24, 1.8), ("rama", "Where is she?"), {"rama": {"eyes": CITY}})
s.shot(6.4, raw([-0.4, 1.9, -3.6], [-1.2, 2.6, 20], to=[-0.5, 1.9, -3.2]), ("hanuman", "There, my lord. Under the highest of them."), {"hanuman": {"clip": "Point", "face": LAND, "eyes": CITY}, "rama": {"at": (0.5, 0)}}, fov=46, heads=[])
s.shot(5.4, on("rama", -20, 1.6), None, {"rama": {"eyes": CITY}, "hanuman": {"clip": "Bow_Head"}}, heads=["rama"], fov=32)
s.shot(6.2, raw([2.0, 1.7, 3.4], [3.4, 1.6, 0.4], to=[2.1, 1.7, 3.1]), ("rama", "You can see your own house from here."), {"rama": {"at": (1.2, -0.4), "walk": (3.4, 0.5), "face": "vibhishana", "eyes": "vibhishana"}, "lakshmana": {"at": (-0.4, -1.6)}, "vibhishana": {"eyes": CITY}}, fov=44, heads=["vibhishana"])
s.shot(6.6, on("vibhishana", 26, 1.8), [(0.3, "vibhishana", "The third roof on the left. The lamp's burning."), (4.2, "vibhishana", "My daughter does that.")], {"vibhishana": {"clip": "Talk_1", "eyes": CITY}, "rama": {"at": (3.4, 0.2), "eyes": "vibhishana"}}, [(4.0, "vibhishana", {"clip": "Idle"})])
s.shot(4.0, raw([2.3, 1.7, -2.6], [3.9, 1.6, 0.8], to=[2.4, 1.7, -2.3]), None, {"rama": {"clip": "Shoulder", "face": "vibhishana", "eyes": "vibhishana"}, "vibhishana": {"clip": "Idle"}}, fov=40, heads=[])
s.shot(6.4, raw([0.6, 2.4, -7.0], [0.6, 2.6, 30], to=[0.6, 3.2, -9.0]), None, {"rama": {"clip": "Idle", "at": (3.2, 0.3), "face": LAND, "eyes": CITY}, "vibhishana": {"face": LAND}, "hanuman": {"clip": "Idle", "face": LAND}, "angada": {"at": (-3.4, -0.4), "face": LAND, "eyes": CITY}, "lakshmana": {"at": (0.4, -0.5), "face": LAND, "eyes": CITY}}, fov=50, heads=[])
s.save()

# ---------------------------------------------------------------- the ashoka grove by night
s = Stage("ch8_false_news", "The Far Shore, 'The false news': Sita's ashoka grove (set) by night. What lies under the cloth is never seen.", {
    "sita": (None, 1.5, -1.9, (0.7, -5.2), {"clip": "Sit"}), "ravana": ("ravana", -0.6, -14.0, (0.4, -5.2)), "sorcerer": ("rakshasa", -2.0, -15.4, (0, -5), {"who": "r_sorcerer"}), "sarama": ("lady", 4.6, -2.6, "sita", {"tint": "8d9079", "size": 0.95}),
    "soldier": ("rakshasa", 0, -24, (0, 0), {"hidden": True}), "cloth": ("thing:wrap", -2.0, -15.0), "his_bow": ("thing:great_bow", 0, -40)}, set="ashoka_grove:night")
B = (0.95, -3.0) # where the bow lies
HELD = {"in_hands": ["sorcerer", "both"]}
s.shot(5.6, raw([2.8, 1.5, -0.6], [0.0, 1.3, -9.0], to=[2.7, 1.5, -0.9]), None, {"ravana": {"walk": (0.35, -5.4), "speed": 2.0}, "sorcerer": {"walk": (-1.2, -6.4), "speed": 2.0}, "cloth": HELD, "his_bow": {"show": False}}, fov=46, heads=[])
s.shot(9.4, on("ravana", 30, 2.9, high=-0.5), [(0.2, "ravana", "It's over. They landed tonight, and they lay down to sleep."), (5.2, "ravana", "My men went through their camp. Your husband didn't even wake up.")], {"ravana": {"at": (0.35, -5.4), "face": "sita", "clip": "Talk_1", "eyes": "sita"}}, [(5.0, "ravana", {"clip": "Talk_2"})])
s.shot(5.6, raw([3.0, 1.1, -4.9], [0.6, 0.55, -3.0], to=[2.9, 1.0, -4.7]), None, {"ravana": {"clip": "Idle", "at": (-0.2, -6.0)}, "sorcerer": {"at": (-0.4, -4.2), "walk": (0.2, -3.6), "face": "sita", "then": "Kneel"}, "cloth": HELD}, [(2.2, "cloth", {"in_hands": None, "from": [0.45, 0, -2.9]}), (2.2, "his_bow", {"show": True, "from": [B[0], 0.05, B[1]], "face": (9, -2)})], fov=42, heads=[])
s.shot(6.0, on("sita", -24, 1.9, high=0.1), None, {"sita": {"face": (0.45, -2.9), "clip": "Sit_Low", "eyes": [0.45, 0.2, -2.9]}, "sorcerer": {"at": (-0.7, -3.2), "face": (0.45, -2.9)}}, [(2.6, "sita", {"clip": "Knees_Sunk"})], heads=["sita"], fov=34)
s.shot(3.6, on("ravana", 26, 2.6, high=-0.5), ("ravana", "There's nobody left to wait for."), {"ravana": {"clip": "Idle", "eyes": "sita"}})
s.shot(5.8, on("sita", 20, 1.8, high=0.1), ("sita", "Then do one thing for me. Kill me here, beside him."), {"his_bow": {"in_hands": ["sita", "both"]}, "sita": {"clip": "Knees_Sunk", "eyes": "ravana", "face": "ravana"}}, heads=["sita"])
s.shot(4.4, raw([1.9, 1.3, -2.6], [-0.4, 1.9, -7.0]), ("soldier", "My king, you're needed at the wall. At once!"), {"soldier": {"show": True, "at": (-2.4, -14.0), "walk": (-1.6, -8.4), "speed": 3.2, "clip": "Jog_Fwd", "face": "ravana"}, "ravana": {"clip": "Idle"}}, [(1.4, "ravana", {"face": "soldier"})], fov=48, heads=[])
s.shot(4.6, raw([2.8, 1.5, -0.4], [-0.6, 1.2, -9.0]), None, {"ravana": {"walk": (-1.0, -17.0), "speed": 2.4}, "soldier": {"walk": (-2.2, -18.0), "speed": 2.4}, "sorcerer": {"walk": (-1.6, -15.0), "speed": 3.0, "clip": "Jog_Fwd"}}, [(2.8, "cloth", {"show": False}), (2.8, "his_bow", {"show": False})], fx=[[2.8, "sound:wind", -8.0, 1.4]], fov=46, heads=[])
s.shot(4.8, raw([-0.9, 1.0, -3.6], [2.4, 0.9, -2.0], to=[-0.8, 1.0, -3.4]), None, {"ravana": {"show": False}, "soldier": {"show": False}, "sorcerer": {"show": False}, "sarama": {"walk": (2.35, -2.3), "face": "sita", "then": "Kneel"}, "sita": {"eyes": [1.4, 0.8, -2.4], "clip": "Knees_Sunk"}}, fov=44, heads=[])
s.shot(9.4, over("sita", "sarama", -1), [(0.2, "sarama", "It isn't true. Do you hear me? It isn't true!"), (4.0, "sarama", "That man makes pictures out of air. I was behind the curtain when the king ordered it.")], {"sarama": {"at": (2.35, -2.3), "clip": "Kneel", "eyes": "sita"}, "sita": {"face": "sarama"}})
s.shot(3.0, on("sita", 26, 1.7, high=0.1), None, {"sita": {"eyes": [1.6, 0.5, -2.3]}}, heads=["sita"])
s.shot(5.8, on("sarama", -24, 1.7), [(0.2, "sarama", "He's alive. He's standing on the cliff with his whole army."), (4.2, "sarama", "Listen!")], {"sarama": {"eyes": "sita"}})
s.shot(4.8, raw([1.5, 1.2, -6.0], [1.9, 1.2, -1.0], to=[1.5, 1.4, -6.6]), None, {"sita": {"eyes": [0, 3, -40]}, "sarama": {"eyes": [0, 3, -40]}}, fx=[[0.3, "sound:wardrum", -12.0, 0.7], [1.6, "sound:wardrum", -10.0, 0.7], [2.9, "sound:wardrum", -8.0, 0.7], [4.0, "sound:conch", -14.0, 0.8]], fov=46, heads=[])
s.shot(4.4, on("sarama", 24, 1.7), ("sarama", "Does that sound to you like an army whose king is dead?"), {"sarama": {"eyes": "sita"}})
s.shot(5.6, raw([-0.9, 1.4, -4.4], [1.4, 1.2, -1.8], to=[-0.8, 1.5, -4.2]), None, {"sita": {"clip": "Knees_Up", "face": (0, -40)}}, [(2.4, "sita", {"clip": "Idle", "hands": {"L": ["sita", 0.34, 1.15, 0.22]}}), (4.4, "sita", {"hands": {}})], fx=[[1.0, "sound:wardrum", -9.0, 0.7], [3.0, "sound:wardrum", -9.0, 0.7]], fov=42, heads=[])
s.shot(5.8, on("sita", 16, 1.6), ("sita", "He has come."), {"sita": {"clip": "Idle", "eyes": [0, 3, -40]}}, fx=[[0.4, "sound:conch", -12.0, 0.8]], heads=["sita"])
s.save()

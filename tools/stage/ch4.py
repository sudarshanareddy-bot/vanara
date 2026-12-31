"""The scenes of chapter 4, The Gathering Host."""
from stage import *

CHEST = "DEF-spine.003"

s = Stage("ch4_road_below_cave", "Chapter 4, opening, 'The road below the cave': a sunny slope, flat 5 m; Rama sits on the rock this scene brings (at [0, -0.5]) and sees the road at +z.", {
    "rock": ("thing:seat_rock", 0.55, -0.42, (0.55, 9), {"size": 1.12}), "rama": (None, 0, 0, (0, 9), {"clip": "Bench"}), "lakshmana": (None, 1.9, -0.9, (0.6, 9), {"bow": True}), "sugriva": (None, -0.6, 9.5, (0, 0)), "angada": (None, -1.7, 12, (-1, 0)), "hanuman": (None, -2.7, 12.6, (-1, 0))})
s.shot(5.4, raw([1.5, 1.7, -2.3], [-0.2, 1.2, 4.5], to=[1.4, 1.65, -2.1]), None, {"sugriva": {"walk": (-0.1, 3.2), "over": 5.4, "soft": [0, 0]}, "angada": {"walk": (-1.75, 5.2), "over": 5.4, "soft": [0, 0]}, "hanuman": {"walk": (-2.75, 5.8), "over": 5.4, "soft": [0, 0]}, "rama": {"eyes": "sugriva"}}, [(2.6, "rama", {"clip": "Bench_Up"})], fov=44, sky=["morning", "clear"])
s.shot(6.0, raw([-2.9, 1.5, 1.9], [0.0, 1.18, 0.7], to=[-2.75, 1.45, 1.85]), [(3.2, "sugriva", "You waited for me, and I")], {"rama": {"at": (0, 0.1), "clip": "Idle", "face": "sugriva"}, "sugriva": {"walk": (0, 1.12), "over": 1.9, "soft": [0, 0.5]}, "angada": {"walk": (-1.7, 3.0), "over": 3.0, "soft": [0, 0.5]}, "hanuman": {"walk": (-2.7, 3.2), "over": 3.0, "soft": [0, 0.5]}}, [(1.9, "sugriva", {"clip": "Feet_Down"}), (4.6, "rama", {"clip": "Lift"}), (5.2, "sugriva", {"clip": "Feet_Up"})], fov=44, heads=["rama"])
s.shot(5.4, two("rama", "sugriva", 1, 2.6), None, {"rama": {"clip": "Hug_Out", "hands": "hug:sugriva"}, "sugriva": {"at": (0, 0.76), "blend": 0, "face": "rama", "clip": "Hug_Out", "hands": "hug_low:rama", "eyes": None}, "angada": {"face": "rama"}, "hanuman": {"face": "rama"}})
s.shot(5.6, over("sugriva", "rama", 1), ("rama", "You are here now. Sit down, my friend. You have walked fast."), {"rama": {"clip": "Shoulders_Out", "hands": "shoulders:sugriva", "eyes": "sugriva"}, "sugriva": {"at": (0, 0.95), "clip": "Idle", "hands": {}}}, [(3.6, "rama", {"clip": "Shoulders_Back", "hands": {}})])
s.shot(5.8, raw([0.6, 1.5, 3.0], [0.55, 1.1, 0], to=[0.6, 1.45, 2.8]), ("sugriva", "They're coming. From every mountain, from every forest. I'll have the whole world searched for her."),
       {"rama": {"at": (0, 0.05), "face": (0.2, 9), "clip": "Bench", "blend": 0, "eyes": "sugriva"}, "sugriva": {"at": (1.1, 0.05), "face": (0.9, 9), "clip": "Bench_Talk", "blend": 0, "eyes": "rama"}, "lakshmana": {"at": (2.4, -1.0)}})
s.shot(7.4, on("rama", 16, 1.9, up=-0.12), ("rama", "Then I ask only two things. Is she alive? And where is she? When I know that, the rest is mine to do."), {"rama": {"clip": "Bench_Talk"}, "sugriva": {"clip": "Bench"}})
s.shot(3.8, raw([0.35, 1.45, -1.35], [-1.9, 1.62, 3.0]), None, {"angada": {"eyes": "sugriva"}, "hanuman": {"eyes": "sugriva"}, "rama": {"clip": "Bench"}}, heads=["angada"])
s.shot(4.2, over("hanuman", "angada", 1, apart=26), ("angada", "He's not even angry with him."), {"angada": {"face": "hanuman", "clip": "Talk_2", "eyes": "hanuman"}, "hanuman": {"face": "angada", "eyes": "angada"}})
s.shot(4.6, over("angada", "hanuman", -1, apart=26), ("hanuman", "No. He was worried about him."), {"hanuman": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
s.shot(4.6, raw([-0.9, 1.85, 5.2], [0.2, 1.2, 0], to=[-0.85, 1.8, 5.0]), None, {"angada": {"face": "rama", "eyes": "rama"}, "hanuman": {"face": "rama", "clip": "Idle", "eyes": "rama"}, "sugriva": {"clip": "Bench_Talk"}}, fov=42)
s.save()

s = Stage("ch4_old_bear", "Chapter 4, 'The old bear': the pass, flat 4 m; Jambavan sits against the rock this scene brings (at [0, -0.55]); his bears around are the level's.", {
    "rock": ("thing:leaning_rock", 0, 0), "jambavan": (None, 0, 0, (0, 9), {"clip": "Doze"}), "angada": (None, 0.1, 7.0, (0, 0), {"hidden": True})})
s.shot(4.2, raw([-1.9, 1.0, 2.3], [0.0, 0.85, 0.0], to=[-1.8, 0.95, 2.2]), None, {"jambavan": {"clip": "Doze", "blend": 0}, "angada": {"at": (0.1, 1.95, 3.2), "show": True, "clip": "Idle", "go": [0.1, 0, 1.75], "wait": 2.6, "over": 0.5, "falls": True, "face": "jambavan"}}, fx=[[3.1, "dust", [0.1, 0.05, 1.75], 0.6]])
s.shot(4.0, raw([1.5, 1.6, 2.3], [0.0, 1.0, 0.1]), [(1.6, "jambavan", "You're standing in my sun.")], {"jambavan": {"clip": "Doze_Wake"}, "angada": {"at": (0.1, 1.7), "clip": "Idle"}}, [(1.2, "jambavan", {"eyes": "angada"})], heads=["jambavan"])
s.shot(4.0, raw([-0.7, 0.85, -0.2], [0.1, 1.75, 1.7]), ("angada", "I'm looking for Jambavan, the king of the bears."), {"angada": {"clip": "Talk_1", "eyes": "jambavan"}})
s.shot(8.0, raw([1.35, 1.5, 1.75], [0.0, 1.0, 0.05], to=[1.25, 1.45, 1.65]), ("jambavan", "You've found him. And you're Vali's boy. Don't tell me, I can see it from the way you came down. Your father never used the path either."), {"jambavan": {"clip": "Doze_Sit"}, "angada": {"clip": "Idle"}}, heads=["jambavan"])
s.shot(4.0, raw([-0.7, 0.85, -0.2], [0.1, 1.75, 1.7]), ("angada", "I'm supposed to bring you to the camp."), {"angada": {"clip": "Talk_2"}})
s.shot(4.6, raw([-2.7, 1.4, 1.3], [0.0, 1.15, 0.6]), None, {"jambavan": {"clip": "Doze_Up"}, "angada": {"clip": "Idle"}}, fov=40)
s.shot(6.2, over("angada", "jambavan", 1), ("jambavan", "Good. How? You went over that gap like a squirrel. I weigh as much as a small temple."), {"jambavan": {"at": (0, 0.25), "clip": "Talk_1"}})
s.save()

s = Stage("ch4_fires", "Chapter 4, 'Fires on the hills': the top of the mountain at night, the beacon burning at [-2.4, 0]; the land lies towards +z.", {
    "angada": (None, 0, 0, (0, 9)), "jambavan": (None, 1.25, -0.1, (0.6, 9)), "hanuman": (None, -1.9, 2.3, (-1.9, 30))})
s.shot(6.4, raw([0.7, 1.9, -3.4], [0.0, 1.9, 6.0], to=[0.6, 1.95, -3.1]), None, None, fov=50, fx=[[0.6, "hills", [0, 0, 0], 9, 5.0]])
s.shot(8.2, over("angada", "jambavan", -1, apart=26), ("jambavan", "I've seen a good many armies in my life. They always came to take something. I've never seen one that came to bring somebody home."), {"jambavan": {"clip": "Talk_1", "face": "angada"}, "angada": {"face": "jambavan"}})
s.shot(4.2, over("jambavan", "angada", 1, apart=26), ("angada", "Most of them don't even know her."), {"angada": {"clip": "Talk_2"}, "jambavan": {"clip": "Idle"}})
s.shot(7.4, over("angada", "jambavan", -1, apart=26), ("jambavan", "No. Nobody would have blamed them if they'd stayed at home. That's how you can tell that it's the right thing to do."), {"jambavan": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
s.shot(4.4, raw([-3.1, 1.7, 0.2], [-1.7, 1.75, 4.0]), None, {"angada": {"walk": (-1.05, 1.95), "over": 2.6, "soft": [0.2, 0.6]}, "jambavan": {"clip": "Idle"}}, [(2.7, "angada", {"face": "hanuman"})], fov=42, heads=["hanuman"])
s.shot(3.8, over("hanuman", "angada", -1, apart=28), ("angada", "What are you thinking about?"), {"angada": {"clip": "Talk_Ask", "face": "hanuman"}, "hanuman": {"clip": "Idle"}})
s.shot(5.2, on("hanuman", -30, 1.9), ("hanuman", "Whether she can see a fire from where she is."), {"hanuman": {"clip": "Idle", "eyes": [-1.9, 1.2, 30]}, "angada": {"clip": "Idle"}})
s.shot(5.6, raw([-1.5, 1.9, -1.2], [-1.45, 1.8, 6.0], to=[-1.5, 2.1, -1.8]), None, {"angada": {"face": (-1, 30)}}, fov=46, fx=[[0.3, "hills", [0, 0, 0], 14, 4.0]])
s.save()

s = Stage("ch4_forgotten_guard", "Chapter 4, 'The guard who was forgotten': a small stone post, flat 3 m, a cold fire pit beside it.", {
    "old_guard": ("runner", 0, 0, (0, 9), {"who": "bear", "holds": "spear"}), "angada": (None, 0.1, 4.2, "old_guard"), "spear": ("prop:spear", -0.5, 0.3, {"hidden": True})})
s.shot(4.0, raw([-0.75, 1.75, -1.4], [0.1, 1.65, 1.6]), ("old_guard", "Halt. Who goes there?"), {"angada": {"walk": (0.05, 1.5), "over": 2.6, "soft": [0, 0.5]}}, fov=40)
s.shot(4.4, over("old_guard", "angada", 1, apart=30), ("angada", "Angada, from Kishkindha. What are you guarding?"), {"angada": {"clip": "Talk_1"}})
s.shot(5.4, over("angada", "old_guard", 1), ("old_guard", "The pass. King's order. Nobody gets through until the war is over."), {"old_guard": {"clip": "Talk_1"}, "angada": {"clip": "Idle"}})
s.shot(3.0, over("old_guard", "angada", 1, apart=30), ("angada", "Which war?"), {"angada": {"clip": "Talk_Ask"}, "old_guard": {"clip": "Idle"}})
s.shot(5.0, two("old_guard", "angada", 1, 2.9), ("old_guard", "The war against Dundubhi. The one with the horns."), {"old_guard": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
s.shot(5.6, over("old_guard", "angada", 1, apart=30), ("angada", "That was a long time ago. We won. Did nobody come and tell you?"), {"angada": {"clip": "Talk_2"}, "old_guard": {"clip": "Idle"}})
s.shot(4.4, over("angada", "old_guard", 1), ("old_guard", "No. I thought they'd send somebody."), {"old_guard": {"clip": "Talk_3"}, "angada": {"clip": "Idle"}})
s.shot(5.6, over("old_guard", "angada", 1, apart=30), ("angada", "They have. I'm sorry it took so long. You can go home now."), {"angada": {"clip": "Talk_1"}, "old_guard": {"clip": "Idle"}})
s.shot(5.6, raw([-2.9, 1.5, 1.7], [0.0, 1.35, 0.6]), None, {"angada": {"clip": "Bow_Head"}, "old_guard": {"clip": "Low"}}, [(1.3, "old_guard", {"armed": False}), (1.3, "spear", {"show": True}), (3.4, "old_guard", {"eyes": "spear"})], fov=42)
s.save()

s = Stage("ch4_elders", "Chapter 4, 'The elders': under a tree on the slope above the temple of smoke; the temple lies at +x. Flat 4 m.", {
    "elder": ("runner", 0, 0, "angada"), "elder2": ("runner", -1.0, -0.35, "angada", {"who": "hermit"}), "elder3": ("runner", 0.95, -0.4, "angada", {"who": "pilgrim"}), "angada": (None, 0, 4.0, "elder")})
s.shot(11.0, raw([-1.75, 1.75, 2.9], [0.0, 1.4, 0.2], to=[-1.65, 1.72, 2.75]), [(0, "elder", "There's a rakshasa in our temple. His name is Vikata. He paid the men who burned your grove, and he's killed nine of us."), (7.0, "elder", "Your father would have gone down there an hour ago.")], {"elder": {"clip": "Talk_1"}, "angada": {"walk": (0, 1.45), "over": 2.4, "soft": [0, 0.5]}}, fov=40)
s.shot(4.2, over("elder", "angada", 1), ("angada", "I let the man he paid get away once. Vikata won't get away."), {"angada": {"clip": "Talk_2"}, "elder": {"clip": "Idle"}})
s.shot(7.4, over("angada", "elder", 1, apart=26), ("elder", "Then I'd like to ask you one thing before you go. Is it for our nine people, or so that we'll think well of you?"), {"elder": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
s.shot(3.8, on("angada", 26, 1.9), None, {"angada": {"clip": "Bow_Head"}, "elder": {"clip": "Idle"}})
s.shot(6.6, over("angada", "elder", 1, apart=26), ("elder", "You don't have to tell me. Think about it on the way. We'll be grateful for either."), {"elder": {"clip": "Talk_3"}})
s.save()

s = Stage("ch4_vikata_beaten", "Chapter 4, 'Vikata', when he is beaten: the temple square, clear air, flat 7 m; the elders come to the steps at +z.", {
    "vikata": ("runner", 0, 0.4, (0, -9), {"who": "r_vikata", "size": 1.5, "fallen": 1}), "angada": (None, 1.25, 1.9, (0, 3.0), {"holds": "mace"}), "elder": ("runner", 0, 6.4, (0, 0), {"hidden": True}), "elder2": ("runner", -1.1, 6.6, (0, 0), {"who": "hermit", "hidden": True}), "elder3": ("runner", 1.1, 6.6, (0, 0), {"who": "pilgrim", "hidden": True})})
s.shot(5.0, raw([2.9, 1.7, 4.3], [0.45, 1.0, 2.0]), ("vikata", "I really thought you'd be easier than him."), {"angada": {"eyes": "vikata"}}, fov=42)
s.shot(3.0, raw([-0.8, 0.95, 3.3], [1.2, 1.7, 1.95]), ("angada", "Than who?"), {"angada": {"eyes": [0, 0.4, 2.9]}})
s.shot(5.6, raw([1.5, 1.35, 4.2], [0.05, 0.35, 2.6]), ("vikata", "Your father. You hit just like him. He never knew when to stop either."), None, fov=40)
s.shot(5.0, on("angada", 30, 2.4, up=-0.3), None, {"angada": {"clip": "Bow_Head", "eyes": None}})
s.shot(6.6, raw([0.5, 1.6, -2.6], [0.3, 1.3, 4.0], to=[0.45, 1.6, -2.3]), None, {"elder": {"show": True, "clip": "Bow_Head"}, "elder2": {"show": True, "clip": "Bow_Head"}, "elder3": {"show": True, "clip": "Bow_Head"}, "angada": {"clip": "Idle", "face": (1.0, 9)}}, fov=42)
s.save()

s = Stage("ch4_four_roads", "Chapter 4, 'Four roads': the great field below the city by day, the tribes all round (the level's); Sugriva stands on the rock this scene brings, at [0, -0.2]; the host is at +z, south is +x.", {
    "rock": ("thing:high_rock", 0, -0.2), "sugriva": (None, 0, 0.1, (0, 9), {"at": [0, 0.9, 0.1]}), "rama": (None, -2.0, 0.0, (-0.6, 9), {"bow": True}), "lakshmana": (None, -2.95, -0.4, (-1.0, 9), {"bow": True}),
    "vinata": ("runner", -1.9, 3.6, (0, 0), {"who": "hillman1"}), "sushena": (None, -0.75, 4.1, (0, 0)), "shatabali": ("runner", 0.5, 4.2, (0, 0), {"who": "hillman2"}), "angada": (None, 1.9, 3.2, (0, 0)), "hanuman": (None, 3.0, 3.5, (0, 0)), "jambavan": (None, 3.9, 4.6, (0, 0)), "nila": (None, 2.6, 4.9, (0, 0))})
UPHILL = raw([1.25, 2.0, 3.7], [-0.1, 2.35, 0.1], to=[1.15, 2.0, 3.5])
s.shot(3.8, raw([4.6, 3.0, 7.6], [-0.2, 1.7, 0.6], to=[4.3, 2.9, 7.2]), None, None, fov=46)
s.shot(7.4, UPHILL, ("sugriva", "Vinata, you take the east. Sushena, you take the west, and Shatabali the north. Look into every cave and behind every waterfall."), {"sugriva": {"clip": "Talk_1", "eyes": "vinata"}}, [(2.2, "sugriva", {"eyes": "sushena"}), (3.9, "sugriva", {"eyes": "shatabali"}), (1.2, "vinata", {"clip": "Namaste"}), (2.8, "sushena", {"clip": "Bow_Head"}), (4.4, "shatabali", {"clip": "Namaste"})], fov=40)
s.shot(3.6, raw([-3.1, 1.75, 1.5], [0.0, 1.5, 3.9]), None, {"sugriva": {"clip": "Idle", "eyes": None}, "sushena": {"clip": "Idle"}}, fov=42)
s.shot(8.4, raw([1.0, 2.35, 2.7], [0.0, 2.65, 0.1], to=[0.95, 2.35, 2.5]), ("sugriva", "I've kept Rama waiting for long enough. You have one month. Whoever stays away longer than that will pay for it with his life."), {"sugriva": {"clip": "Talk_3"}}, fov=36)
s.shot(6.8, raw([1.0, 2.35, 2.7], [0.0, 2.65, 0.1], to=[0.95, 2.35, 2.5]), ("sugriva", "My brother called Ravana his friend for years, and in all that time Ravana never told us where Lanka is."), {"sugriva": {"clip": "Talk_2"}}, fov=36)
s.shot(9.4, raw([-1.7, 1.9, 4.9], [0.5, 2.2, 0.4], to=[-1.6, 1.9, 4.7]), ("sugriva", "Ravana flew south. Whoever goes there has the best chance of finding her, and the best chance of not coming back. Angada, I'm giving it to you."), {"sugriva": {"clip": "Point", "rate": 0.4, "face": (9, 1.5)}}, [(6.0, "sugriva", {"face": "angada", "clip": "Idle", "eyes": "angada"})], fov=42, heads=["sugriva"])
s.shot(3.6, raw([0.55, 2.0, 0.9], [2.0, 1.75, 3.3]), [(1.2, "angada", "To me?")], {"angada": {"face": "sugriva", "eyes": "sugriva"}, "hanuman": {"eyes": "angada"}, "nila": {"eyes": "angada"}}, heads=["angada"])
s.shot(6.6, raw([0.95, 1.95, 3.5], [0.0, 2.45, 0.1]), ("sugriva", "You found the bears, and you brought the river people down. They'd follow you. So would I."), {"sugriva": {"clip": "Talk_2"}}, fov=38, heads=["sugriva"])
s.shot(5.2, on("angada", 20, 1.8), [(2.4, "angada", "I'll find her.")], {"sugriva": {"clip": "Idle"}})
s.save()

s = Stage("ch4_wind_goes", "Chapter 4, 'The wind goes too': the same field later; Angada on Sugriva's rock, looking down the south road (+z); four hosts march off with banners (the level's).", {
    "rock": ("thing:high_rock", 0, -0.2), "angada": (None, 0, 0.1, (0, 9), {"at": [0, 0.9, 0.1]})})
SKY = raw([-0.8, 2.3, -1.9], [0.2, 2.9, 2.0], to=[-0.75, 2.3, -1.8])
s.shot(5.4, raw([1.6, 3.3, -4.2], [0, 2.3, 4.0], to=[1.5, 3.2, -3.8]), [(1.2, "vayu", "Four roads, and I am needed on all of them.")], None, fov=48, fx=[[0.4, "leaves", [0, 2.0, 0.6], 0.6]])
s.shot(6.4, raw([1.7, 2.65, 2.0], [0.0, 2.45, 0.2]), None, {"angada": {"clip": "Open_Hand"}}, fov=38, fx=[[2.9, "god:home", [2, 14, 40], 1, "vayu"], [3.0, "leaves", [-0.2, 2.3, 0.7], 0.8]])
s.shot(4.6, SKY, ("vayu", "You see. That is how it is done."), {"angada": {"clip": "Idle"}}, fov=44)
s.shot(3.8, raw([0.75, 2.9, 1.95], [0, 2.82, 0.1]), ("angada", "Thank you. For all of it."), {"angada": {"clip": "Talk_2"}})
s.shot(8.0, SKY, ("vayu", "Do something for me. My son will look after every one of you down there. It will not occur to anybody to look after him."), {"angada": {"clip": "Idle"}}, fov=44)
s.shot(4.0, raw([0.75, 2.9, 1.95], [0, 2.82, 0.1]), ("angada", "I'll think of it."), {"angada": {"clip": "Talk_1"}})
s.shot(4.6, raw([0.8, 3.0, -2.4], [0, 2.4, 6.0]), None, {"angada": {"clip": "Idle"}}, fov=46, fx=[[0.8, "dust", [3, 0.1, 22], 2.5], [1.8, "dust", [3.5, 0.1, 27], 2.5], [2.8, "dust", [4, 0.1, 32], 2.5]])
s.save()

s = Stage("ch4_ring", "Chapter 4, 'The ring': the same field, everybody still. Flat 6 m; the host is all round at 6 m and more. After 'stands in the front row' the player's own moment: this scene begins when Sugriva speaks.", {
    "rama": (None, 0, 0, (0.9, 9), {"bow": True, "unarmed": True}), "lakshmana": (None, 1.15, -0.8, (0.8, 9), {"bow": True}), "sugriva": (None, -1.35, -0.3, "hanuman"), "hanuman": (None, 0.35, 3.1, "sugriva"), "angada": (None, 1.7, 2.9, (0, 0)), "jambavan": (None, 2.8, 3.4, (0, 0)), "nila": (None, -1.6, 3.7, (0, 0)), "sushena": (None, -2.5, 3.3, (0, 0)), "ring": "thing:ring"})
s.shot(7.6, raw([1.7, 1.75, 3.0], [-0.7, 1.6, 0.0], to=[1.6, 1.75, 2.9]), ("sugriva", "Hanuman, there's no road that you can't go, on the ground or in the air or over the water. If anybody finds her, I think it will be you."), {"sugriva": {"clip": "Talk_1", "eyes": "hanuman"}, "rama": {"eyes": "hanuman"}, "angada": {"at": (3.7, 3.0)}}, fov=44, heads=["sugriva"])
s.shot(4.0, on("rama", 10, 1.8), None, {"rama": {"face": "hanuman", "eyes": "hanuman"}, "sugriva": {"clip": "Idle"}})
s.shot(5.8, on("rama", -28, 2.0, up=-0.28), [(3.2, "rama", "Hanuman. Will you take this with you?")], {"rama": {"clip": "Ring_Off", "eyes": None}}, [(1.75, "ring", {"show": True, "in_hands": ["rama", "R", 0.0, 0.03, 0.05], "within": 0.01}), (2.9, "rama", {"eyes": "hanuman"})])
s.shot(5.6, raw([-3.0, 1.6, 2.1], [0.1, 1.35, 0.8], to=[-2.9, 1.55, 2.05]), None, {"sugriva": {"at": (-2.3, -0.9), "face": "hanuman"}, "hanuman": {"walk": (0.0, 0.98), "over": 2.7, "soft": [0.2, 0.6], "eyes": None}, "rama": {"face": (0, 9), "clip": "Ring_Hold"}, "nila": {"at": (-2.6, 5.2)}, "sushena": {"at": (-3.6, 4.6)}}, [(2.8, "hanuman", {"clip": "Knees_Down", "face": "rama"})], fov=44, heads=["rama"])
s.shot(6.8, over("hanuman", "rama", 1, high=0.25), ("rama", "My name is written on it. She has been deceived once, and she will be careful whom she trusts."), {"hanuman": {"clip": "Knees", "eyes": "rama"}, "rama": {"clip": "Ring_Hold"}})
s.shot(5.4, raw([-2.0, 1.45, 1.35], [0.0, 1.30, 0.5], to=[-1.9, 1.42, 1.32]), None, {"hanuman": {"clip": "Knees_Hold", "eyes": None}, "rama": {"clip": "Ring_Low"}}, [(2.6, "ring", {"in_hands": ["hanuman", "both", 0, 0.03, 0.02]}), (3.6, "rama", {"clip": "Idle"})], fov=40)
s.shot(5.8, over("hanuman", "rama", 1, high=0.25), ("rama", "When she sees this, she will know that you come from me, and she will not be afraid."), {"rama": {"clip": "Talk_2", "eyes": "hanuman"}})
s.shot(4.0, over("rama", "hanuman", -1), ("hanuman", "What shall I tell her, my lord?"), {"hanuman": {"clip": "Knees_Hold", "eyes": "rama"}, "rama": {"clip": "Idle"}})
s.shot(5.0, on("rama", 14, 1.8), [(1.6, "rama", "Tell her that I am coming.")], None)
s.shot(5.8, on("hanuman", 38, 1.9, up=-0.05), None, {"hanuman": {"clip": "Knees_Brow", "eyes": None}})
s.shot(5.0, raw([3.1, 1.25, 1.5], [0.0, 0.92, 0.6], to=[3.0, 1.2, 1.45]), None, {"hanuman": {"clip": "Feet", "blend": 0}, "ring": {"show": False}, "angada": {"at": (2.9, 4.2)}, "jambavan": {"at": (4.2, 4.4)}}, fov=48, heads=["rama"])
s.shot(4.0, on("angada", -25, 2.6, up=-0.5), None, {"angada": {"at": (1.7, 2.9), "face": (0, 0), "clip": "Unwrap_Stay", "eyes": None}, "hanuman": {"at": (-1.2, 3.2), "clip": "Idle", "blend": 0, "face": "rama"}, "ring": {"show": False}})
s.shot(5.6, raw([-1.5, 1.7, -0.6], [1.0, 1.65, 2.2]), [(0.6, "rama", "Angada.")], {"rama": {"face": "angada", "eyes": "angada"}, "angada": {"clip": "Idle", "eyes": "rama"}}, [(1.6, "angada", {"go": [0.55, 0, 1.25], "over": 2.0, "steps": True, "soft": [0.3, 0.5], "clip": "Walk", "then": "Idle", "face": "rama"})], fov=44, heads=["rama"])
s.shot(5.0, over("angada", "rama", 1), ("rama", "There is something that you would like to ask me."), {"angada": {"at": (0.55, 1.25), "face": "rama"}, "rama": {"clip": "Talk_1"}})
s.shot(3.4, over("rama", "angada", -1), ("angada", "No."), {"rama": {"clip": "Idle"}, "angada": {"eyes": [0.3, 0.6, 0.6]}})
s.shot(3.4, on("rama", 12, 1.8), None, {"angada": {"eyes": "rama"}})
s.shot(7.8, over("angada", "rama", 1), ("rama", "Then I will ask something of you. All of these people have somebody at home who is waiting for them. Bring them back."), {"rama": {"clip": "Talk_3"}})
s.shot(5.0, over("rama", "angada", -1), [(1.4, "angada", "Yes. I will.")], {"rama": {"clip": "Idle"}, "angada": {"clip": "Bow_Head"}}, [(1.2, "angada", {"clip": "Talk_2"})])
s.save()

s = Stage("ch4_packed", "Chapter 4, 'Packed for the road': the start of the south road (+z), flat 7 m, bundles and a mule beside it (the level's).", {
    "angada": (None, 0, 0, "chapala"), "chapala": (None, 0.1, 1.35, "angada"), "nila": (None, -1.0, 5.4, (0, 20)), "mainda": (None, 1.6, 4.4, (0, 20)), "dvivida": (None, 2.5, 4.6, (0, 20)), "jambavan": (None, 2.4, 0.4, (0, 2)), "hanuman": (None, -2.3, 3.6, (0, 0)),
    "laghu": (None, -1.7, 1.5, "angada"), "pack": ("thing:pack", 0, 0), "tara": (None, -0.4, -6.0, (0, 0), {"hidden": True}), "food": "thing:food_bundle", "cord": "thing:cord"})
PACK = {"worn": ["laghu", CHEST, 0, 0.02, -0.13]}
s.shot(4.0, raw([-1.1, 1.85, -1.3], [0.4, 1.5, 3.0]), ("chapala", "Nila's in front, because he can't bear to be behind anybody."), {"chapala": {"clip": "Point_Back"}, "pack": PACK, "laghu": {"clip": "Load_Stand"}}, fov=44, heads=["chapala"])
s.shot(6.8, over("angada", "chapala", 1, apart=26), ("chapala", "Mainda and Dvivida carry the ropes. They say they've never lost a wrestling match, but they've only ever fought each other."), {"chapala": {"clip": "Talk_1"}})
s.shot(3.0, over("chapala", "angada", 1), ("angada", "And what's that?"), {"angada": {"face": "laghu", "clip": "Point", "eyes": "laghu"}, "chapala": {"clip": "Idle"}})
s.shot(4.8, raw([-0.2, 1.3, 2.6], [-1.6, 0.95, 1.5], to=[-0.3, 1.28, 2.5]), [(1.8, "laghu", "I'm coming too.")], {"laghu": {"clip": "Tip_Back", "eyes": "angada"}}, [(3.3, "laghu", {"clip": "Load_Stand"})], heads=["laghu"])
s.shot(3.0, on("chapala", -22, 1.9), ("chapala", "I've said no four times."), {"chapala": {"face": "laghu", "clip": "Talk_2"}})
s.shot(6.0, on("laghu", 18, 1.8), ("laghu", "I'm the only one who's seen her. What if you find her, and you don't know it's her?"), {"chapala": {"clip": "Idle", "eyes": "laghu"}, "laghu": {"clip": "Load_Stand"}})
s.shot(3.4, two("angada", "chapala", 1, 2.5), None, {"jambavan": {"at": (3.8, -1.6)}, "angada": {"face": "chapala", "clip": "Idle", "eyes": "chapala"}, "chapala": {"face": "angada", "eyes": "angada"}, "laghu": {"at": (-2.4, 2.4), "face": "angada"}})
s.shot(3.2, over("chapala", "angada", 1), ("angada", "He's right, you know."), {"angada": {"clip": "Talk_1"}})
s.shot(4.2, over("angada", "chapala", 1, apart=26), ("chapala", "I know he's right. That's why I'm so angry."), {"chapala": {"clip": "Talk_3"}, "angada": {"clip": "Idle"}})
s.shot(5.8, two("chapala", "angada", -1, 2.4), ("chapala", "I nearly lost him once. You'll help me keep an eye on him, won't you?"), {"chapala": {"clip": "Talk_Ask", "walk": (0.12, 1.02), "speed": 0.5, "face": "angada"}})
s.shot(4.6, over("chapala", "angada", 1), ("angada", "I won't let anything happen to him."), {"angada": {"clip": "Talk_2"}, "chapala": {"clip": "Idle", "face": "angada"}})
s.shot(4.8, raw([1.6, 1.6, 0.9], [-0.1, 1.45, -1.2]), None, {"chapala": {"at": (-1.4, 2.6), "face": "laghu"}, "angada": {"face": "tara", "eyes": "tara", "clip": "Idle"}, "tara": {"show": True, "at": (-0.2, -4.4), "walk": (0, -0.95), "over": 3.4, "soft": [0, 0.5], "then": "Hold"}, "food": {"show": True, "in_hands": ["tara", "both"]}}, [(3.6, "tara", {"clip": "Give_Out"})], fov=42)
s.shot(3.2, over("tara", "angada", -1, apart=26), ("angada", "Is that from him?"), {"angada": {"clip": "Take", "face": "tara"}, "tara": {"clip": "Give"}, "food": {"in_hands": ["angada", "both"]}})
s.shot(5.8, over("angada", "tara", 1, apart=26), ("tara", "It's from the kitchen. Take it, or give it to the bears. I've stopped arguing about it."), {"tara": {"clip": "Talk_1"}, "angada": {"clip": "Hold"}})
s.shot(4.8, raw([0.1, 1.6, 2.3], [1.0, 1.45, -0.3]), None, {"jambavan": {"at": (1.35, -0.1), "face": "angada", "clip": "Idle"}, "angada": {"face": "jambavan", "clip": "Give_Out", "eyes": "jambavan"}, "tara": {"at": (-0.5, -1.3), "clip": "Idle", "eyes": "jambavan"}}, [(1.6, "food", {"in_hands": ["jambavan", "L", 0, 0.05, 0.03]}), (2.4, "angada", {"clip": "Idle"}), (2.6, "jambavan", {"eyes": "food"})], fov=42)
s.shot(4.6, two("tara", "angada", -1, 2.5), None, {"tara": {"at": (0, -0.62), "face": "angada", "clip": "Hug_Out", "hands": "hug_low:angada", "eyes": None}, "angada": {"at": (0, 0), "face": "tara", "clip": "Hug_Out", "hands": "hug:tara", "eyes": None}, "jambavan": {"at": (3.4, 3.0), "face": (0, 20)}, "food": {"show": False}})
s.shot(5.4, over("angada", "tara", 1, apart=26), ("tara", "Look after them. And let somebody look after you now and then."), {"tara": {"at": (0, -0.95), "clip": "Talk_2", "hands": {}, "eyes": "angada"}, "angada": {"clip": "Idle", "hands": {}, "eyes": "tara"}})
s.shot(3.8, over("tara", "angada", -1, apart=26), ("angada", "I'll be back in a month."), {"angada": {"clip": "Talk_1"}, "tara": {"clip": "Idle"}})
go = lambda x, z: {"at": (x, z), "face": (x, 60), "walk": (x, z + 6.2), "over": 6.4, "soft": [0, 0], "clip": "Walk", "eyes": None}
s.shot(6.4, raw([-1.3, 1.9, -3.4], [0.2, 1.5, 6.0], to=[-1.2, 2.2, -3.8]), None, {"tara": {"at": (-0.3, -1.1), "face": (0.2, 30), "clip": "Idle"}, "angada": go(0.2, 1.4), "nila": go(0.3, 6.4), "mainda": go(1.3, 4.6), "dvivida": go(-0.7, 4.7), "jambavan": go(1.5, 2.4), "hanuman": go(-1.1, 2.4), "chapala": go(-0.4, 3.0), "laghu": {**go(0.55, 3.2), "clip": "Load_Walk"}}, fov=46)
s.shot(4.6, raw([0.9, 1.15, 13.3], [0.55, 1.0, 11.5]), None, {"laghu": {"at": (0.55, 11.5), "face": (0.55, 60), "clip": "Knot"}, "cord": {"show": True, "worn": ["laghu", "DEF-hand.L", 0, 0, 0]}, "angada": {"show": False}, "chapala": {"show": False}, "jambavan": {"show": False}, "nila": {"show": False}, "mainda": {"show": False}, "dvivida": {"show": False}, "hanuman": {"show": False}}, heads=["laghu"])
s.save()

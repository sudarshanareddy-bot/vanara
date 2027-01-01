"""Chapter 9, The Serpent Towers: flying. Garuda's wings grow in three steps over three towers.
Plan: /mnt/project-files/rework/plans-ch9.md, words: script/new/chapter-9.md."""
from lib import *

# number 0 until it takes the place of c5_69_wings in slice/chapters.gd (then 69)
L = Level("rw_serpent_towers", 0, 5, "The Serpent Towers", [(0, 0, 10), (-2, -22, 9)], realm="jungle", sky=("morning", "clear"),
          source="Valmiki's Ramayana, Yuddha Kanda 50, and a side story", intro="Two nights they have lain bound. Then a wind comes from the sea.", goal="Stay with Rama and Lakshmana")
L.d["land"] = {"middle": [60, 50], "half": [130, 110]}
L.d["scatter_hills"] = False
L.d["country"] = {"hills": 0.1, "places": []}  # above the clouds nothing but sky
L.d["plants"] = [{"mix": "light", "all": True}]  # nothing that is taller than the clouds are high
L.d["start"] = [0, -12]
L.lamp("field", "Where the Brothers Lay", 0, 6, -5)

p = part("garuda_arrives")
L.d["folk"] += p["folk"]
t = p["task"]
t.pop("after", None)
L.d["tasks"].append(t)
L.last = "arrive"
L.card("garuda", "The Friend from the Sky", "", "", "", "", [0, 0, 0])
L.cards.clear()  # the leaf is in stories/cards.json already

L.step("gift", "garuda", "The Feather", 0, "Look to the sky", area=[0, -4, 5], gives="garuda",
       talk=[["Garuda", "The serpents come from up there."], ["Garuda", "Children of my people are held there too."], ["Garuda", "You will need wings."]],
       done=("Garuda's wings", "One feather, as long as an arm. It becomes light, and lies on his back."))

for who, words, when in [["garuda", "Hold your wings still. The air over the city is warm. It will carry you.", ["entered:t3", "!done:t3"]], ["garuda", "It is watching your wings. Fold them.", ["entered:t4", "!done:t4"]]]:
    L.bark(who, words, when=when, now=True)

TOPS = [("a", 0, 60, 8.0, 40), ("b", 20, 88, 7.5, 36), ("c", 46, 104, 9.0, 32),
        ("nest", 70, 86, 8.5, 28), ("safe", 60, 56, 8.0, 22), ("k1", 96, 92, 8.0, 22), ("k2", 104, 64, 8.0, 36), ("high", 80, 40, 8.0, 56),
        ("g1", 112, 84, 7.5, 40), ("g2", 166, 92, 7.5, 30), ("g3", 150, 128, 9.0, 22), ("great", 140, 108, 9.0, 52)]
at = {q[0]: q for q in TOPS}
up = lambda k: dict(at=(at[k][1], at[k][2]), up=at[k][4] + 1.0)

flag(L, "first_tower", ["t1"], **up("c"))
flag(L, "bigger_ones", ["t2"], **up("nest"))
flag(L, "smallest", ["t3"], **up("high"))
flag(L, "fallen", ["t4"], at=(140, 108), up=62)
extra(L, "wings", "wings", under=16.0)
extra(L, "sky_towers", "sky", start="a", clouds=13.0,
      tops=[{"id": k, "at": [x, z], "r": r, "top": y} for k, x, z, r, y in TOPS],
      holes=[{"id": "h1", "on": "b", "off": [4.0, 2.5], "grate": True},
             {"id": "h2", "on": "c", "off": [-5.2, 1.0], "grate": True}, {"id": "h3", "on": "c", "off": [1.0, 5.6]}, {"id": "h4", "on": "c", "off": [5.6, -1.5]},
             {"id": "h5", "on": "nest", "off": [5.0, -3.0], "grate": True}, {"id": "h6", "on": "nest", "off": [-5.4, 1.0]},
             {"id": "h7", "on": "g3", "off": [5.6, 2.0], "grate": True}, {"id": "h8", "on": "g3", "off": [-5.4, 3.0]}],
      posts=[{"on": "c", "off": [3.2, -4.4], "falls": [5.6, -1.5]}],
      snakes=[{"id": "s1", "on": "b", "off": [0.5, 0.5]},
              {"id": "s2", "on": "c", "off": [-1.8, 2.2]}, {"id": "s3", "on": "c", "off": [2.2, 1.6]},
              {"id": "s4", "on": "nest", "off": [0.5, -3.4]},
              {"id": "s5", "on": "g3", "off": [0, -0.5]}],
      vents=[{"id": "v1", "on": "k1", "off": [0, 0], "r": 4.4, "top": 48, "lid": "pull", "fire": "kitchen"},
             {"id": "v2", "on": "k2", "off": [0, 0], "r": 4.4, "top": 74, "lid": "open", "fire": "kitchen"},
             {"id": "v3", "on": "g1", "off": [0, 0], "r": 4.6, "top": 94, "lid": "open"},
             {"id": "v4", "on": "g2", "off": [0, 0], "r": 4.6, "top": 94, "lid": "stone"},
             {"id": "v5", "on": "g3", "off": [0, 0], "r": 4.6, "top": 94, "lid": "pull", "coil": "s5"}],
      nest={"on": "nest", "off": [0, 3.2], "young": 3, "down": "safe", "up": "high", "flag_down": "bigger_ones", "flag_up": "smallest"},
      great={"at": [140, 108], "top": 52, "tails": ["v3", "v4"], "from": ["extra:smallest"], "opens_flag": "fallen"},
      goals={"first_tower": {"snakes": ["s1", "s2", "s3"]}},
      moves=[{"from": "ground", "when": ["done:garuda", "!extra:fallen", "!done:t4"], "to": "a", "secs": 1.2},
             {"from": "safe", "when": ["done:thieves", "!extra:smallest"], "to": "nest", "secs": 2.5, "says": "One is still up there. Come."},
             {"from": "nest", "when": ["done:watchers", "!extra:fallen"], "to": "high", "secs": 1.5, "says": "It is awake. Come up, high above its head."},
             {"from": "sky", "when": ["extra:fallen"], "to": [-2, -28], "secs": 3.0}])
for id, title, goal, k, d in (
        ("t1", "The First Tower", "Drive the serpents out of the tower", "c", ("The first tower is empty", "They fear his wings. They fear nothing else.")),
        ("t2", "The Nest", "Bring the young eagles down to safety", "nest", ("Two are safe", "They did not even look round for the third.")),
        ("t3", "The Smallest One", "Carry the smallest one up on the warm air, out of the serpents' reach", "high", ("Higher than any of its kin", "It screamed with joy the whole way.")),
        ("t4", "Straight Down", "Strike the great serpent from above", "great", ("The sky is clean", "The tower has stood for a thousand years. It falls in one breath."))):
    L.step("solve", id, title, 0, goal, area=[at[k][1], at[k][2], 9.0], entry=[at[k][1], at[k][2]], clear=[], done=d)



# ------------------------------------------------------------------ whoever keeps serpents does not give them up: a fight on each tower, each with another use of the wings
def aloft(id, title, before, on, goal, guards, **k):
    """A fight on the top of a tower, guards at places counted from its middle. Who is blown over the edge is out of it."""
    _, x, z, r, y = at[on]
    L.step("fight", id, title, 0, goal, main=True, area=[x, z, r + 1], entry=[x, z - 3], clear=[], after=before, late=True, awake=True, top=y,
           guards=[{"kind": g, "at": [round(x + dx, 1), round(z + dz, 1)]} for g, dx, dz in guards],
           **{**k, **({"more": [[n, [[g, round(x + dx, 1), round(z + dz, 1)] for g, dx, dz in them], words, heal] for n, them, words, heal in k["more"]]} if "more" in k else {})})
    nxt = [t for t in L.d["tasks"] if t.get("after") == before and t["id"] != id]
    for t in nxt:
        t["after"] = id


GUST = {"say": "[s_gift]  Open Garuda's wings close to them. The wind throws them over the edge"}
aloft("keepers", "The Keepers of the Serpents", "t1", "c", "Defeat the keepers of the serpents",
      [("shield", 1, 5), ("warrior", -3.5, 4), ("warrior", 4.5, 2.5), ("scout", 5, -2)],
      intro="Indrajit's serpents have keepers. They come running up the stairs inside the tower to see who has driven them out.",
      more=[[1, [["captain", 0, 5], ["shield", 4, 3], ["scout", -4, 3]], "Their captain comes up the stairs!", 0.2]], how=[GUST, {"say": "[s_parry]  Parry those who stand in the middle"}],
      done=("The keepers are gone", "The wind that carries him throws them down."))
aloft("thieves", "Give Them Back!", "t2", "safe", "Protect the two young eagles",
      [("captain", 0, 5), ("archer", 5, 3), ("stalker", -5, 2), ("warrior", 3, -4.5)],
      intro="The young eagles are worth a lot to Ravana. His men have been waiting for somebody to bring them down.",
      more=[[1, [["brute", 0, 5], ["scout", 4, -3], ["scout", -4, -3]], "One of them is as big as a door!", 0.2]], how=[{"say": "[s_gift]  The wind turns the archer's arrows and throws them all back"}],
      done=("The young eagles are safe", "They hide under Garuda's wing and look out."))
aloft("watchers", "They Are Calling It", "t3", "nest", "Dive onto the men at the empty nest",
      [("captain", 1, -1.5), ("archer", 5, -3), ("archer", -5, -2), ("shield", -2, -3.5), ("sorcerer", 4.5, 2)],
      intro="Ravana's men have climbed up to the empty nest. They are calling the great serpent. Angada stands high above them, and nobody looks up.",
      more=[[1, [["brute", 0, -5], ["warrior", 5, -1], ["warrior", -5, 0], ["scout", 3, 3]], "The rest come up the stairs. Throw them down with your wings!", 0.25]],
      how=[{"say": "Fly over the tower with the empty nest"}, {"say": "[s_dodge]  Fold the wings and fall onto them"}],
      done=("Nobody calls it any more", "But it has woken all the same."))

# the army all round him (docs/MAKING-LEVELS.md, "A whole army"): it stands watch over the brothers, and after the towers it fights
troops = []
for c in range(4):
    for r in range(2):
        troops.append({"id": "w%d%d" % (c, r), "at": [-26 - 24 * c, 4 - 22 * r], "yaw": 58, "files": 16, "rows": 8, "gap": 1.45, "loose": 0.15, "flags": 1, "does": "stand", "then": [{"when": ["done:t4"], "at": [-20 - 24 * c, 14 - 22 * r], "does": "cheer"}]})
# beyond the place where he fights, in the picture from left to right: two lines that strike at each other
for n, (x, z) in enumerate([(2, 38), (24, 36), (46, 34), (54, 14), (58, -8), (44, -24), (72, 32), (80, 8)]):
    troops.append({"id": "f%d" % n, "at": [x, z], "yaw": 58, "files": 16, "rows": 8, "gap": 1.7, "loose": 0.6, "flags": 1, "does": "fight", "foes": ["r_warrior", "r_shield", "r_pike"], "when": ["done:t4"]})
extra(L, "host", "host", at=[0, 0], troops=troops, flights=[], clear=[], plain=[-120, -60, 130, 46])
L.d["views"] = L.d.get("views", []) + [{"look": "behind", "climb": True, "at": [14, 0], "half": [60, 46], "lies": 0, "yaw": 52, "tilt": 13, "high": 2.2, "shows": 18, "line": False, "cut": False, "follow": True, "when": ["done:t4"]}]  # the battle: low, so that both armies are seen
L.last = "t4"
L.step("line", "charge", "The Whole Army Shouts", 0, "Drive them back with the army", area=[14, 4, 15], entry=[4, 0], **{"from": [5, 0], "to": [27, 13]}, wide=16, most=5, need=14,
       kinds=["warrior", "shield", "scout", "warrior", "archer", "captain", "stalker", "brute", "warrior", "sorcerer"], begin=0.3,
       intro="The brothers are alive, and everyone on the field has seen it. Two nights the army has waited for this.",
       how=[{"say": "[s_gift]  Garuda's wings throw a whole row of them back"}, {"say": "Stay close to the standard and push it forward"}],
       done=("They run for the gate", "Behind them somebody begins to sing, and soon the whole field sings."))
order = ["arrive", "garuda", "t1", "keepers", "t2", "thieves", "t3", "watchers", "t4", "charge"]
L.d["tasks"].sort(key=lambda t: order.index(t["id"]))

L.stand("lakshmana", 1, 1.2, 0.8)
L.talk("nights", "lakshmana", 1, [
    ("lakshmana", "How long did I sleep?"), ("angada", "Two nights."), ("lakshmana", "Were you here the whole time?"),
    ("angada", "No. I had nothing to do, so I came by now and then."),
    ("lakshmana", "You're a bad liar."), ("angada", "Yes. I've given it up.")], place=False, title="Two Nights", goal="Go to Lakshmana")
L.ending("Two Nights", "In Lanka the drums of victory have fallen silent.")
done(L)

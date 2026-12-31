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
      moves=[{"from": "ground", "when": ["done:garuda", "!extra:fallen"], "to": "a", "secs": 1.2},
             {"from": "safe", "when": ["extra:bigger_ones", "!extra:smallest"], "to": "nest", "secs": 2.5, "says": "One is still up there. Come."},
             {"from": "sky", "when": ["extra:fallen"], "to": [-2, -28], "secs": 3.0}])
for id, title, goal, k, d in (
        ("t1", "The First Tower", "Drive the serpents out of the tower", "c", ("The first tower is empty", "They fear his wings. They fear nothing else.")),
        ("t2", "The Nest", "Bring the young eagles down to safety", "nest", ("Two are safe", "They did not even look round for the third.")),
        ("t3", "The Smallest One", "Carry the smallest one up on the warm air, out of the serpents' reach", "high", ("Higher than any of its kin", "It screamed with joy the whole way.")),
        ("t4", "Straight Down", "Strike the great serpent from above", "great", ("The sky is clean", "The tower has stood for a thousand years. It falls in one breath."))):
    L.step("solve", id, title, 0, goal, area=[at[k][1], at[k][2], 9.0], entry=[at[k][1], at[k][2]], clear=[], done=d)

L.stand("lakshmana", 1, 1.2, 0.8)
L.talk("nights", "lakshmana", 1, [
    ("lakshmana", "How long did I sleep?"), ("angada", "Two nights."), ("lakshmana", "Were you here the whole time?"),
    ("angada", "No. I had nothing to do, so I came by now and then."),
    ("lakshmana", "You're a bad liar."), ("angada", "Yes. I've given it up.")], place=False, title="Two Nights", goal="Go to Lakshmana")
L.ending("Two Nights", "In Lanka the drums of victory have fallen silent.")
done(L)

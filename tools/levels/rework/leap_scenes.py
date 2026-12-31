"""The scenes and words of Hanuman's Leap, as /mnt/project-files/script/new/chapter-7.md has them. Used by hanumans_leap.py."""
import math

NAMES = {"angada": "Angada", "hanuman": "Hanuman", "nila": "Nila", "jambavan": "Jambavan", "chapala": "Chapala", "laghu": "Laghu", "mainda": "Mainda", "dvivida": "Dvivida", "sampati": "Sampati"}
SEATED = set()


def tall(who):
    if who == "sampati": return 1.75
    return {"jambavan": 1.62 if who in SEATED else 1.7, "laghu": 1.42, "hanuman": 1.5, "mainda": 1.36}.get(who, 1.5) * ((0.5 if who == "hanuman" else 0.56) if who in SEATED else 1.0)


def near(who, side=1, d=2.0, fov=34, up=0.0, low=0.0):
    """The face of one, a little from the side."""
    h = tall(who) - low
    return {"from": [who, 0.8 * side, h + up, d], "to": [who, 0.72 * side, h + up, d - 0.18], "at": [who, 0, h - 0.04, 0], "fov": fov, "speaker": who}


def over(a, b, side=1, back=1.3, fov=36):
    """b, over the shoulder of a."""
    return {"from": [a, 0.62 * side, tall(a) + 0.18, -back], "at": [b, 0, tall(b) - 0.06, 0], "fov": fov, "speaker": b}


def wide(frm, at, to=None, till=None, fov=42):
    return {"from": frm, "at": at, "to": to or frm, "till": till or at, "fov": fov}


def p(line, cam, secs=None, **k):
    """One picture. line: "who: words", or "" for a silent one."""
    q = dict(cam)
    if line:
        who, words = line.split(": ", 1)
        q["says"] = [NAMES[who], words]
        q["secs"] = secs or round(max(3.0, 1.5 + 0.33 * len(words.split())), 1)
        if "speaker" not in q: q["speaker"] = who
    else:
        q["secs"] = secs or 3.2
        q.pop("speaker", None)
    q.update(k)
    return q


def write(L, g):
    CAMP, CLIFF, SHORE, SURF, LEDGE, TOP = range(6)
    # the half circle on the shore: the scene's +z is the sea
    ring = {"angada": {"at": [0, 0.6], "face": [0, -4]}, "hanuman": {"at": [1.9, -2.6], "face": "angada"}, "nila": {"at": [-1.6, -2.7], "face": "angada"},
            "jambavan": {"at": [3.6, -1.0], "face": "angada"}, "chapala": {"at": [-4.3, -1.6], "face": "angada"}, "laghu": {"at": [-3.7, -0.6], "face": "angada"},
            "mainda": {"at": [-0.2, -3.9], "face": "angada"}, "dvivida": {"at": [-2.9, -3.6], "face": "angada"}}
    L.lamp("camp", "The End of the Road", CAMP, -5, -5)
    L.extra("seat", "stone", at=(L.way[CAMP][0] + 0.25, L.way[CAMP][1] - 1.75), yaw=90)
    # ---------------------------------------------------------------- the end of the road, and what Hanuman says
    SEATED.clear()
    L.scene("road_end", "The End of the Road", CAMP, ring, [
        p("", wide([0.6, 3.2, -11], [0, 1.0, 8], [0.4, 2.2, -8.6], [0, 1.2, 8], 46), 4.6, sky=["evening", "clear"], do={"angada": {"clip": "Walk", "from": [-3.0, 0, 1.2], "go": [1.6, 0, 1.2], "over": 4.4, "steps": True, "face": [6, 1.2]}}),
        p("nila: He said one month. He said that whoever comes back later will die.", near("nila", 1), do={"angada": {"clip": "Idle", "face": "nila"}}),
        p("angada: Then I'm not going back. He never wanted me. He made me crown prince because Rama told him to.", near("angada", -1, 2.3), do={"angada": {"clip": "Talk_Loud"}}),
        p("hanuman: That is not true, Angada.", near("hanuman", -1)),
        p("angada: He shut his own brother in a cave! He took my mother! He even forgot his promise to Rama!", over("hanuman", "angada", 1), do={"angada": {"clip": "Talk_Loud"}}),
        p("angada: And I'm supposed to trust him?", near("angada", 1, 1.9), do={"angada": {"clip": "Talk_1"}}),
        p("", wide([5.4, 1.8, 1.6], [-1.5, 1.2, -2.6], [4.8, 1.8, 1.9]), 3.4, do={"dvivida": {"face": [-9, -12]}, "angada": {"clip": "Idle"}}),
        p("nila: We could go back to the golden cave. There's food in there, and water. Nobody would ever find us.", near("nila", -1), do={"nila": {"clip": "Talk_1"}, "dvivida": {"face": "angada"}}),
        p("angada: Yes. Why not? Whoever wants to come with me can come.", near("angada", -1, 2.1), do={"angada": {"clip": "Talk_1"}, "nila": {"go": [-1.2, 0, 0.0], "steps": True, "clip": "Walk", "then": "Idle", "over": 2.6, "face": "angada"}, "mainda": {"go": [0.9, 0, -0.9], "steps": True, "clip": "Walk", "then": "Idle", "over": 3.0, "face": "angada"}, "dvivida": {"go": [-2.2, 0, -0.6], "steps": True, "clip": "Walk", "then": "Idle", "over": 3.4, "face": "angada"}}),
        # Hanuman does not look at Angada. He looks at the men
        p("hanuman: Nila, you have two small daughters at home.", over("nila", "hanuman", 1, 1.5), do={"hanuman": {"face": "nila", "clip": "Talk_1"}, "nila": {"face": "hanuman", "clip": "Idle"}, "mainda": {"face": "hanuman", "clip": "Idle"}, "dvivida": {"clip": "Idle"}}),
        p("hanuman: Mainda, your mother cannot see any more, and she knows your step.", over("hanuman", "mainda", -1), speaker="hanuman", do={"hanuman": {"face": "mainda"}, "nila": {"bend": 0.16}, "mainda": {"go": [0.5, 0, -2.3], "steps": True, "clip": "Walk", "then": "Idle", "over": 2.4, "wait": 1.4, "face": "hanuman"}}),
        p("hanuman: How long could you sit in a cave and not think of them?", near("nila", 1, 2.1, low=0.3), speaker="hanuman", do={"nila": {"bend": 0.12, "face": [-1.4, -5]}}),
        p("hanuman: They would leave you, Angada. They would go home one by one, at night, because they were ashamed to tell you.", wide([-4.4, 1.7, 2.6], [1.0, 1.25, -1.6], [-3.9, 1.65, 2.8]), do={"hanuman": {"face": "angada", "clip": "Talk_Ask"}, "dvivida": {"go": [-2.7, 0, -3.2], "steps": True, "clip": "Walk", "then": "Idle", "over": 3.0, "wait": 1.6, "face": "hanuman"}}),
        p("hanuman: And then you would be alone in there, and afraid of every sound.", near("hanuman", -1, 1.9), do={"hanuman": {"clip": "Idle"}, "nila": {"go": [-1.9, 0, -2.6], "steps": True, "clip": "Walk", "then": "Idle", "over": 2.8, "face": "angada", "bend": 0.0}}),
        p("angada: Nobody could get into that cave.", near("angada", 1, 2.0), do={"angada": {"clip": "Idle"}}),
        p("hanuman: You have seen Lakshmana draw his bow. He would open that hill as one opens a leaf.", over("angada", "hanuman", -1), do={"hanuman": {"clip": "Talk_2"}}),
        p("", wide([0.2, 2.6, 8.4], [0, 0.9, -2], [0.2, 2.9, 9.4]), 3.6, do={"hanuman": {"clip": "Idle"}}),  # nobody stands beside him any more
        p("hanuman: Your uncle has made many mistakes, and he is ashamed of them. But he has no son, and I believe that he would give his life for you.", near("hanuman", 1, 2.0), do={"hanuman": {"clip": "Talk_1"}}),
        p("hanuman: Come home with me. I will stand next to you when you tell him.", wide([-3.4, 1.6, -1.9], [0.3, 1.25, 0.0], [-3.1, 1.6, -1.8], None, 38), do={"hanuman": {"go": [0.55, 0, -0.75], "steps": True, "clip": "Walk", "then": "Give", "over": 2.6, "face": "angada"}}),
        p("angada: You all go. I'm staying here.", near("angada", -1, 1.9), do={"angada": {"clip": "Idle", "bend": 0.12}}),
        p("angada: I won't eat, and I won't drink. Tell my mother that I'm sorry.", wide([-1.9, 1.3, -3.2], [0.1, 0.8, 2.0], [-1.7, 1.2, -2.9]), do={"nila": {"show": False}, "dvivida": {"show": False}, "mainda": {"show": False}, "angada": {"face": [0, 9], "clip": "Sit_Down", "bend": 0.0}, "hanuman": {"clip": "Idle"}}, cues=[[2.6, "angada", {"clip": "Sit"}]]),
        p("", near("hanuman", -1, 1.9), 3.4, do={"hanuman": {"clip": "Idle", "bend": 0.12, "face": "angada"}}),
        p("", wide([0.4, 3.0, -10.5], [0, 0.6, 7], [0.4, 3.6, -12.5], None, 44), 8.0, do={"hanuman": {"go": [2.4, 0, -3.6], "steps": True, "clip": "Walk", "then": "Sit", "over": 3.4, "bend": 0.0, "face": [0, 9]}, "jambavan": {"go": [1.75, 0, 0.62], "steps": True, "clip": "Walk", "then": "Sit", "over": 2.4, "face": [0, 9]}, "mainda": {"show": True, "face": [0, 9], "clip": "Sit_Down", "wait": 1.5}, "dvivida": {"show": True, "face": [0, 9]}, "nila": {"show": True, "face": [0, 9]}, "chapala": {"face": [0, 9]}, "laghu": {"face": [0, 9]}},
          cues=[[1.5, "mainda", {"clip": "Sit"}], [2.6, "dvivida", {"clip": "Sit_Down"}], [3.6, "nila", {"clip": "Sit_Down"}], [3.9, "dvivida", {"clip": "Sit"}], [4.9, "nila", {"clip": "Sit"}], [5.0, "laghu", {"clip": "Sit_Down"}], [5.4, "chapala", {"clip": "Sit_Down"}], [6.3, "laghu", {"clip": "Sit"}], [6.7, "chapala", {"clip": "Sit"}]]),
    ], turn=90, goal="Go to the others by the sea", sky={"time": "night", "weather": "clear"})

    # ---------------------------------------------------------------- in the night
    SEATED.update(["angada", "jambavan"])
    pair = {"angada": {"at": [0, 0.6], "face": [0, 9], "clip": "Sit"}, "jambavan": {"at": [1.75, 0.62], "face": [0.6, 9], "clip": "Sit"},
            "hanuman": {"at": [3.8, -4.6], "face": [0, 9], "clip": "Sit"}, "nila": {"at": [-1.8, -3.4], "fallen": 1}, "mainda": {"at": [0.4, -5.0], "fallen": 1}, "dvivida": {"at": [-3.6, -4.4], "fallen": 1},
            "chapala": {"at": [-5.6, -1.6], "face": [0, 9], "clip": "Sit"}, "laghu": {"at": [-4.7, -1.8], "fallen": 1}}
    N = {"sky": ["night", "clear"]}
    L.scene("night", "In the Night", CAMP, pair, [
        p("", wide([0.7, 1.5, -4.6], [0.7, 0.9, 6], [0.7, 1.3, -3.9], None, 44), 9.0, **N),
        p("", wide([-3.0, 1.1, 3.2], [0.75, 0.95, 0.6], [-2.7, 1.1, 2.9], None, 40), 6.0, waits="Tell him"),
        p("angada: Jambavan. Are you awake?", near("angada", 1, 1.8), do={"angada": {"clip": "Sit_Talk"}}),
        p("jambavan: I'm old, and I'm sitting on a stone. Of course I'm awake.", near("jambavan", 1, 2.1)),
        p("angada: I knew he was going to die.", near("angada", -1, 1.7), 4.4, do={"angada": {"clip": "Sit_Low"}}),
        p("", near("jambavan", -1, 2.0), 2.8, do={"jambavan": {"face": "angada", "turns": 1.6}}),
        p("angada: I was on that hill. I saw Rama put one arrow through seven trees and through the mountain.", near("angada", 1, 2.0), do={"angada": {"clip": "Sit_Talk"}}),
        p("angada: I ran home to tell my father. He asked me if the man was any good. And I said: yes. He's good.", near("angada", 1, 1.8), do={"angada": {"clip": "Sit_Low"}}),
        p("jambavan: And the seven trees?", near("jambavan", -1, 2.0)),
        p("angada: I didn't say it. I didn't want him to think I was afraid. Then he went out.", near("angada", -1, 1.7), do={"angada": {"clip": "Sit_Low"}}),
        p("angada: My mother asked me if there was anything I hadn't told him, and I said no. And I told Chapala I'd warned him.", wide([0.7, 1.1, 5.0], [0.85, 0.95, 0], [0.7, 1.1, 4.6], None, 40), do={"angada": {"clip": "Sit_Talk"}}),
        p("", wide([0.7, 2.0, -3.6], [0.7, 0.6, 9], None, None, 44), 4.4),
        p("angada: It wasn't Sugriva, and it wasn't Rama. I could have stopped him, and I didn't.", near("angada", 1, 1.6)),
        p("angada: I've been angry with everybody else for so long, and then I broke that boy's leg.", near("angada", -1, 1.6), do={"angada": {"clip": "Sit_Low"}}),
        p("", wide([-3.6, 1.1, 2.8], [0.8, 1.0, 0.4], [-3.2, 1.1, 3.0], None, 40), 5.0),
        p("angada: Would he have stayed at home, if I'd told him?", {"from": [-1.0, 1.15, 2.6], "at": ["angada", 0, 0.86, 0], "fov": 32, "speaker": "angada"}, do={"angada": {"face": "jambavan", "clip": "Sit_Talk"}}),
        p("jambavan: I don't know. He was as stubborn as a mule. Perhaps he'd have gone all the same.", near("jambavan", -1, 2.0)),
        p("jambavan: You'll never know, Angada. That's the hard part, and I can't take it from you.", over("angada", "jambavan", 1, 1.4)),
        p("jambavan: I'll tell you something now, and it isn't a story. I was your father's oldest friend, and I was there on the day when he drove his brother out.", near("jambavan", 1, 2.1), do={"jambavan": {"face": [1.0, 9], "turns": 1.5}, "angada": {"clip": "Sit_Hear"}}),
        p("jambavan: He looked at me, and I could see he wanted somebody to stop him. Do you know what I did? I told him a story.", near("jambavan", -1, 1.9)),
        p("jambavan: So I know what it's like to say too little. That makes two of us.", wide([0.7, 1.2, -3.4], [0.7, 0.8, 6], [0.7, 1.2, -3.0], None, 40), 7.0),
        # ------------------------------------------------ the day when Vali lost a fight
        p("jambavan: I never told you how it ended. That day when your father lost.", near("jambavan", 1, 2.0), sky=["before_dawn", "clear"], dark=True),
        p("angada: You always said it was a long story.", {"from": [-1.7, 1.15, 1.7], "at": ["angada", 0, 0.86, 0], "fov": 32, "speaker": "angada"}, do={"angada": {"clip": "Sit_Talk"}}),
        p("jambavan: It's a short one. I was the man he was fighting. He had me up in the air, and the whole city was shouting.", near("jambavan", -1, 2.1), do={"angada": {"face": "jambavan"}}),
        p("jambavan: And then somewhere behind the crowd a small child fell off a wall and began to cry. It was you. You were three.", over("angada", "jambavan", 1, 1.4)),
        p("jambavan: He turned his head. That was all I needed. I put him flat on his back, in front of everybody.", near("jambavan", 1, 2.0), do={"jambavan": {"face": "angada"}}),
        p("jambavan: He didn't even look at me. He ran through all those people, and picked you up. He'd forgotten there was a fight.", {"from": [-1.0, 1.15, 2.6], "at": ["angada", 0, 0.86, 0], "fov": 32, "speaker": "angada"}, speaker="jambavan", do={"angada": {"clip": "Sit_Hear"}}),
        p("angada: He never told me that.", {"from": [-1.0, 1.15, 2.6], "at": ["angada", 0, 0.86, 0], "fov": 32, "speaker": "angada"}),
        p("jambavan: No. They laughed at him. The next morning he took you into the training yard, and taught you that thing he always said.", near("jambavan", -1, 2.0)),
        p("jambavan: If somebody can move you, you've already lost. I think he was telling it to himself.", wide([-3.0, 1.1, 3.3], [0.85, 1.0, 0.3], [-2.6, 1.1, 3.4], None, 40)),
        p("jambavan: I beat Vali, you see. I'm the only one who ever did. I've never bragged about it, and you know what I'm like.", near("jambavan", 1, 2.0), sky=["first_light", "clear", 1.0]),
        p("", {"from": [-1.7, 1.15, 1.7], "at": ["angada", 0, 0.86, 0], "fov": 32, "speaker": "angada"}, 3.6, do={"angada": {"clip": "Sit_Low"}}),  # he laughs, then his head sinks
        p("", wide([0.7, 1.4, -3.4], [0.7, 0.8, 7], [0.7, 1.8, -4.6], None, 42), 6.5, do={"jambavan": {"face": "angada", "hands": {"L": {"at": ["angada", "DEF-shoulder.R", -0.05, 0.10, -0.06], "firm": 0.9}}}}),
    ], turn=90, goal="Sit down with the others", sky={"time": "sunrise", "weather": "clear"}, r=9)

    # ---------------------------------------------------------------- in the morning: he walks through the sitting people to her
    for who, dx, dz in (("chapala", 1.6, 6.3), ("laghu", 1.0, 7.4), ("jambavan", 0.62, -1.75), ("hanuman", -3.4, -4.2), ("nila", -2.8, 1.8), ("mainda", -4.6, -0.6), ("dvivida", -3.4, 3.8)):
        L.stand(who, CAMP, dx, dz, face=(60, 0), sits=True)
    ring2 = {"angada": {"at": [-5.0, 0.2], "face": "chapala"}, "chapala": {"at": [-6.3, 1.6], "face": [-6, 9], "clip": "Sit"}, "laghu": {"at": [-7.4, 1.0], "face": [-6, 9], "clip": "Sit"},
             "jambavan": {"at": [1.75, 0.62], "face": [0.6, 9], "clip": "Sit"}, "hanuman": {"at": [0.6, -2.6], "face": "angada", "clip": "Sit"}, "nila": {"at": [-1.8, -2.8], "face": "angada", "clip": "Sit"},
             "mainda": {"at": [-0.6, -0.6], "face": "angada", "clip": "Sit"}, "dvivida": {"at": [-3.8, -3.4], "face": "angada", "clip": "Sit"}}
    SEATED.clear()
    SEATED.update(["chapala", "laghu", "hanuman", "nila", "jambavan"])
    q = L.scene("morning", "In the Morning", CAMP, ring2, [
        p("angada: Chapala. You asked me on the mango hill whether I'd told my father about the seven trees.", wide([-3.3, 1.7, 4.2], [-5.9, 0.75, 0.9], [-3.5, 1.7, 3.9], None, 42), sky=["sunrise", "clear"]),
        p("angada: I said yes. It wasn't true.", near("angada", 1, 1.9), 4.2),
        p("chapala: I know.", near("chapala", -1, 1.9), 3.2, do={"chapala": {"face": "angada", "turns": 3.0}}),
        p("angada: You know?", near("angada", 1, 1.8), 2.8),
        p("chapala: I've known you since you were four, and you walked away so fast. I thought you'd tell me when you could.", {"from": ["angada", 1.35, 1.75, -0.9], "at": ["chapala", 0, 0.72, 0], "fov": 40, "speaker": "chapala"}, do={"chapala": {"clip": "Sit_Talk"}}),
        p("angada: I want all of you to hear it. I could have warned my father, and I didn't.", wide([-8.2, 1.9, 3.2], [-2.6, 0.9, -0.9], [-7.8, 1.9, 3.0], None, 44), do={"angada": {"face": [0, -1.4], "turns": 2.5, "clip": "Talk_1"}, "chapala": {"clip": "Sit"}}),
        p("angada: Since then I've blamed the king, and Hanuman, and Rama.", near("angada", -1, 2.0), do={"angada": {"clip": "Idle"}}),
        p("angada: You trusted me, and I led you into that forest with all that in my head. Hanuman, everything you said yesterday was right.", over("hanuman", "angada", 1, 1.6), do={"angada": {"face": "hanuman"}}),
        p("", near("hanuman", 1, 2.0), 3.4, do={"hanuman": {"clip": "Sit_Low"}}),
        p("", wide([-5.0, 1.3, 3.6], [-6.8, 0.8, 0.8], [-5.2, 1.2, 3.4], None, 38), 4.6, do={"angada": {"go": [-6.5, 0, 0.15], "steps": True, "clip": "Walk", "then": "Knees", "over": 2.6, "face": "laghu"}, "laghu": {"face": "angada"}}),
        p("angada: I hurt you, Laghu. You came to help me, and I hurt you. You didn't do anything wrong. I'm sorry.", {"from": [-6.9, 1.25, 2.4], "at": ["angada", 0, 0.95, 0], "fov": 34}, do={"angada": {"clip": "Knees", "face": "laghu"}}),
        p("angada: I don't know how to make it good again.", {"from": ["laghu", 0.4, 0.95, -0.9], "at": ["angada", 0, 0.95, 0], "fov": 36}),
        p("", near("laghu", -1, 1.6), 4.6),
        p("laghu: You can't. It hurts when I walk.", near("laghu", -1, 1.5), 4.0),
        p("angada: I know.", {"from": ["laghu", -0.4, 0.95, -0.9], "at": ["angada", 0, 0.95, 0], "fov": 34}, 2.8),
        p("laghu: I'm still angry with you.", near("laghu", 1, 1.6), 3.6),
        p("angada: Yes.", {"from": ["laghu", 0.4, 0.95, -0.9], "at": ["angada", 0, 0.95, 0], "fov": 32}, 2.8),
        p("laghu: But you can't just sit here either. Get up.", wide([-8.7, 1.2, -1.7], [-6.95, 0.9, 0.55], [-8.6, 1.15, -1.5], None, 38), do={"laghu": {"clip": "Sit_Up", "face": "angada"}}, cues=[[1.3, "laghu", {"clip": "Give"}]]),
        p("", wide([-8.6, 1.15, -1.5], [-6.95, 0.9, 0.55], None, None, 38), 3.0, waits="Take his hand"),
        p("", wide([-8.7, 1.3, -1.8], [-6.95, 1.0, 0.55], [-9.4, 1.8, -3.2], None, 42), 4.6, do={"angada": {"clip": "Knees_Up"}, "laghu": {"clip": "Give"}}, cues=[[1.2, "angada", {"clip": "Idle"}], [1.8, "laghu", {"clip": "Idle"}]]),
    ], turn=90, goal="Go to Chapala", sky={"time": "morning", "weather": "clear"})
    for w in q["shots"]:
        if not isinstance(w["from"][0], str): w["on_land"] = True
    q["at"] = q["area"][:2]
    q["area"] = [12.8, 5.2, 2.2]

    # ---------------------------------------------------------------- the voice from the cliff
    SEATED.clear()
    SEATED.update(["sampati_low"])
    folk = {"angada": {"at": [0, 0], "face": [-3, 14]}, "laghu": {"at": [1.5, -0.6], "face": [-3, 14]}, "jambavan": {"at": [-1.8, -0.9], "face": [-3, 14]}, "chapala": {"at": [2.7, -1.5], "face": [-3, 14]}, "hanuman": {"at": [-3.4, -1.8], "face": [-3, 14]}, "nila": {"at": [0.6, -2.4], "face": [-3, 14]}}
    lx, lz = L.way[LEDGE][0], L.way[LEDGE][1]
    bird = L.extra("bird_on_ledge", "bird", at=(lx, lz), yaw=170, until=["done:brother"], who="sampati", look="vulture", size=1.5)
    L.scene("voice", "The Voice from the Cliff", CLIFF, folk, [
        p("sampati: All that meat on my beach. The gods are good to an old bird.", wide([5.0, 1.5, -5.6], [-0.6, 2.4, 1], [4.6, 1.5, -5.0], None, 44), speaker=""),
        p("", {"from": [-11, 22.0, 54], "at": [lx - L.way[CLIFF][0], 20.9, lz - L.way[CLIFF][1]], "to": [-11.6, 22.0, 55.5], "fov": 30}, 3.6),
        p("jambavan: Wonderful. We needn't even starve.", near("jambavan", -1, 2.3), do={"jambavan": {"eyes": [-6, 10, 20]}, "laghu": {"eyes": [-6, 10, 20]}}),
        p("laghu: Jatayu wouldn't have eaten us! Jatayu tried to help her!", near("laghu", 1, 2.0), do={"laghu": {"clip": "Talk_Loud"}}),
        p("sampati: Who said that name? That's my little brother.", {"from": [-20.5, 22.4, 57], "at": [lx - L.way[CLIFF][0], 21.0, lz - L.way[CLIFF][1]], "to": [-20.2, 22.4, 58.5], "fov": 26}, 5.0, speaker=""),
    ], goal="Go to the foot of the cliff")

    # ---------------------------------------------------------------- up on the ledge
    up = {"angada": {"at": [0.4, -3.0], "face": [0, 0]}, "sampati": {"look": "vulture", "tint": "9a8f88", "size": 1.5, "at": [0, 0], "face": "angada", "pose": ["grow", 0.0, 0.0]}}
    st = {"pose": ["grow", 0.0, 0.02]}
    nearS = lambda s=1, d=2.6: {"from": ["sampati", 1.3 * s, 1.5, d * 0.75], "at": ["sampati", 0, 1.35, 0.3], "fov": 42}
    L.lamp("ledge", "Sampati's Ledge", LEDGE, 4, -3)
    L.scene("brother", "Sampati", LEDGE, up, [
        p("", wide([3.6, 1.0, -5.0], [0, 1.5, 0], [3.0, 1.0, -4.6], None, 44), 3.6, do={"sampati": st}),
        p("angada: He fought Ravana to save Sita. He was alone, and he couldn't win. Rama told my uncle about it.", near("angada", 1, 2.1), do={"sampati": st, "angada": {"clip": "Talk_1"}}),
        p("angada: He stayed alive until Rama came, so that he could tell him who it was. Rama held him in his arms, and lit his fire, as a son does.", {"from": ["sampati", 1.6, 2.6, -2.6], "at": ["angada", 0, 1.4, 0], "fov": 40}, do={"sampati": st, "angada": {"clip": "Idle"}}),
        p("", nearS(1), 4.0, do={"sampati": st}),
        p("sampati: We flew up to the sun once, when we were young and stupid. He got too hot, and I held my wings over him.", nearS(-1), do={"sampati": st}),
        p("sampati: That's how I lost them. I've been sitting on this rock ever since, and I thought: at least he's still flying.", wide([-4.6, 1.8, -1.4], [0, 1.4, 0.2], [-4.2, 1.8, -1.6], None, 40), do={"sampati": st}),
        p("sampati: Will you take me down to the water? I'd like to do what one does for a brother.", nearS(1), do={"sampati": st}),
    ], turn=0, dz=1.0, goal="Climb to the voice on the ledge", r=5)

    # ---------------------------------------------------------------- down the cliff with him
    L.extra("bearer", "sampati", at=(lx, lz + 1), when=["done:brother"], why="He carries Sampati", opens=["down"], folk=[
        {"id": "sampati", "look": "vulture", "tint": "9a8f88", "name": "Sampati", "size": 1.0, "at": [lx, lz + 1], "yaw": 180, "to": [22, 17], "near": 2.6, "sits": "still:grow", "lift": "Take Sampati in your arms", "whom": "Sampati",
         "says": "Slowly, boy. I've fallen off one sky already.", "there": "Salt. I can smell it. Set me down a moment."}])
    L.extra("feather", "feather", at=(-1.5, 121), when=["done:brother"], carried="sampati", name="Sampati", says="That's one of his. He used to drop them everywhere.", up=0)
    L.step("solve", "down", "Down to the Sea", LEDGE, "Carry Sampati down to the sea", area=[22, 17, 4], entry=[lx, lz - 1.5], intro="With him in his arms he can neither jump nor climb. The way down has to be made.", done=("Down by the water", ""))
    L.fight("raiders", "An Easy Meal", SHORE, "warrior scout scout warrior archer", "Keep them away from Sampati", late=True, intro="They saw the old bird on the beach, and nobody but one vanara with him.")
    L.d["tasks"][-1]["guards"] = [{"kind": k, "at": a} for k, a in (("warrior", [10, 8]), ("scout", [7, 13]), ("scout", [14, 6]), ("warrior", [5, 18]), ("archer", [3, 11]))]
    L.d["tasks"][-1]["mix"] = False

    # ---------------------------------------------------------------- at the water: what he can see
    sea = {"sampati": {"look": "vulture", "tint": "9a8f88", "size": 1.5, "at": [0, 1.2], "face": [0, 9], "pose": ["grow", 0.0, 0.0]}, "angada": {"at": [-2.4, 0.3], "face": "sampati"}, "laghu": {"at": [2.5, -1.4], "face": "sampati"}, "chapala": {"at": [3.6, -1.9], "face": "sampati"},
           "hanuman": {"at": [-3.8, -1.5], "face": "sampati"}, "jambavan": {"at": [0.9, -3.4], "face": "sampati"}, "nila": {"at": [-1.4, -3.6], "face": "sampati"}}
    L.scene("sees", "What He Can See", SHORE, sea, [
        p("", wide([5.0, 1.2, 3.4], [-0.5, 0.9, 1.2], [4.5, 1.2, 3.0], None, 40), 4.6, do={"sampati": {"clip": "Fixing_Kneeling"}, "angada": {"bend": 0.2}}, fx=[[1.4, "splash", [0, 0.1, 3.0], 0.6], [3.0, "splash", [0, 0.1, 3.0], 0.6]]),
        p("sampati: I can't fight him for you. But I've still got my eyes. He flew over me that day, and she was calling for Rama.", {"from": ["sampati", 1.7, 1.5, 3.2], "at": ["sampati", 0, 1.35, 0.3], "fov": 34}, do={"sampati": st, "angada": {"bend": 0.0}}),
        p("laghu: That was her!", near("laghu", -1, 1.9), 2.8, do={"laghu": {"clip": "Talk_Loud"}}),
        p("sampati: Be quiet now, all of you, and let me look.", wide([0.4, 2.2, -6.6], [0, 1.6, 9], [0.4, 2.0, -5.8], None, 44), do={"laghu": {"clip": "Idle"}, "sampati": st}),
        p("sampati: There's an island, a hundred leagues out. There's a city on a mountain, all gold.", {"from": ["sampati", -1.9, 1.4, 3.0], "at": ["sampati", 0, 1.35, 0.3], "fov": 32}, do={"sampati": st}),
        p("sampati: Behind it there's a garden with red flowers. A woman in a yellow dress is sitting under a tree.", wide([-1.6, 1.9, -0.8], [0.4, 2.0, 30], [-1.4, 2.0, -0.2], None, 40), do={"sampati": st}),
        p("sampati: She's very thin. She's alive.", {"from": ["sampati", 1.2, 1.5, 2.9], "at": ["sampati", 0, 1.4, 0.3], "fov": 28}, 5.0, do={"sampati": st}),
        p("", wide([0.0, 1.5, 4.6], [0, 1.0, -3.0], [0, 1.5, 4.0], None, 44), 5.0, do={"nila": {"clip": "Sit_Down"}, "jambavan": {"bend": 0.15}}, cues=[[1.6, "nila", {"clip": "Sit"}]]),
        p("laghu: King of the birds. Your back.", near("laghu", 1, 1.8), 3.6),
        p("", {"from": [-0.6, 0.7, -4.6], "at": [0, 2.0, 1.2], "to": [-0.5, 0.6, -4.0], "till": [0, 2.4, 1.2], "fov": 50}, 5.2, do={"sampati": {"pose": ["grow", 0.4, 4.5]}, "angada": {"eyes": [0, 2.4, 1]}, "laghu": {"eyes": [0, 2.4, 1]}}, fx=[[0.6, "sound:wind", 0.0, 0.9], [2.6, "sound:conch", -8.0, 1.0], [2.8, "petals"]]),
        p("sampati: An old holy man told me they'd grow again, if I waited for the friends of Rama. I'd stopped believing it.", {"from": ["sampati", -1.8, 1.6, 4.2], "at": ["sampati", 0, 1.6, 0], "fov": 42}, do={"sampati": {"clip": "spread"}}),
        p("", {"from": [-0.4, 0.8, -5.6], "at": [0, 2.4, 1], "to": [-0.6, 0.9, -6.8], "till": [0, 9.0, 24], "fov": 54}, 5.0, do={"sampati": {"clip": "flap", "face": [0, 20], "go": [0, 11, 32], "over": 5.0}, "angada": {"eyes": [0, 8, 20]}, "laghu": {"eyes": [0, 8, 20]}}, fx=[[0.1, "dust", [0, 0.2, 1.2], 2.6], [0.2, "sound:wind", 4.0, 0.8]]),
        p("", {"from": [-0.6, 2.3, -9.0], "at": [0, 5.0, 14], "to": [-0.6, 2.9, -10.5], "till": [4, 12.0, 20], "fov": 50}, 5.6, do={"sampati": {"clip": "glide", "go": [16, 34, 90], "over": 5.6, "ease": False}}),
    ], turn=90, goal="Bring Sampati to the water's edge")

    # ---------------------------------------------------------------- a hundred leagues
    host = {"jambavan": {"at": [0, 0], "face": [0, -5]}, "angada": {"at": [-1.6, -2.2], "face": "jambavan"}, "nila": {"at": [0.4, -3.0], "face": "jambavan"}, "mainda": {"at": [1.8, -2.6], "face": "jambavan"}, "dvivida": {"at": [2.9, -1.4], "face": "jambavan"},
            "laghu": {"at": [-3.0, -1.6], "face": "jambavan"}, "chapala": {"at": [-3.9, -0.8], "face": "jambavan"}, "hanuman": {"at": [8.5, 1.2], "face": [8, 9], "clip": "Sit"}}
    L.scene("leagues", "A Hundred Leagues", SURF, host, [
        p("jambavan: Who can jump that far? Tell the truth, please. It's a long way to swim.", {"from": ["jambavan", -1.3, 1.8, 2.9], "at": ["jambavan", 0, 1.6, 0], "fov": 38}, do={"jambavan": {"clip": "Talk_1"}}),
        p("nila: Fifty leagues.", near("nila", 1, 2.0), 2.8),
        p("mainda: Sixty.", near("mainda", -1, 2.0), 2.6),
        p("dvivida: Seventy.", near("dvivida", -1, 2.0), 2.6),
        p("jambavan: When I was young I walked round the whole earth in a day. Today I could do ninety, and ninety isn't enough.", wide([2.8, 1.9, 3.2], [-0.5, 1.2, -1.5], [2.5, 1.9, 2.9], None, 44), do={"jambavan": {"clip": "Idle"}}),
        p("angada: I could get there. I don't know if I could get back.", near("angada", 1, 2.0), do={"angada": {"face": [0, 12], "turns": 1.5}}),
    ], turn=90, goal="Go to the others at the surf", r=6, done=("", ""))
    L.d["tasks"][-1].pop("done")
    L.extra("breaking_stones", "stones", at=(40, 10), stones=g["STONES"], back=[30, 9], when=["done:leagues"], opens=["surf"])
    L.step("solve", "surf", "The Rocks in the Surf", SURF, "Try it: from rock to rock, as far out as they go", area=[31, 9, 5], entry=[31, 9])
    # Hanuman fetches him, and Jambavan has seen it
    sx, sz = L.way[SURF][:2]
    ax, _, _, atop = g["STONES"][-1]
    az = g["STONES"][-1][1]
    out = [-(az - sz), atop - 1.9 - 0.0, ax - sx]  # the last stone in the scene's own measures (+z the sea)
    host2 = {k: dict(v) for k, v in host.items()}
    host2["angada"] = {"at": [out[0], 0, out[2]], "face": [0, 0]}
    host2["hanuman"] = {"at": [8.5, 1.2], "face": [8, 9], "clip": "Sit"}
    for k in ("jambavan", "nila", "mainda", "dvivida", "laghu", "chapala"): host2[k]["face"] = [0, 30]
    hi = lambda up=0.0, dx=0.0, dz=0.0: [out[0] + dx, up, out[2] + dz]
    L.scene("fetched", "The Last Rock", SURF, host2, [
        p("", {"from": hi(6.4, -5.0, -7.5), "at": hi(5.0), "to": hi(6.1, -4.4, -6.6), "fov": 42}, 4.0, do={"angada": {"go": "OUT", "over": 0.01}}),
        p("", {"from": [6.4, 1.6, -3.2], "at": ["hanuman", 0, 1.3, 0], "fov": 40}, 1.8, do={"hanuman": {"clip": "Idle", "face": [out[0], out[2]]}}),
        p("", {"from": [5.6, 1.9, -5.0], "at": [8.0, 3.0, 5], "to": [5.4, 2.0, -5.4], "till": hi(6.0), "fov": 50}, 2.6, do={"hanuman": {"clip": "Leap_Fly", "go": "OUT2", "over": 2.5, "arc": 5.0}}, fx=[[0.1, "dust", [8.5, 0.1, 1.2], 2.0], [0.1, "sound:wind", 0.0, 1.0]]),
        p("", {"from": hi(6.0, 3.4, -4.6), "at": hi(5.2), "fov": 40}, 2.6, do={"hanuman": {"clip": "Give", "face": "angada"}, "angada": {"face": "hanuman"}}),
        p("", {"from": [-4.5, 2.2, -4.0], "at": hi(4.6), "till": [0, 1.4, 2.0], "fov": 48}, 2.8, do={"hanuman": {"clip": "Leap_Fly", "go": [1.4, 0.02, 2.4], "over": 2.5, "arc": 5.0, "face": [0, -4]}, "angada": {"clip": "Leap_Fly", "go": [0.2, 0.02, 2.4], "over": 2.5, "arc": 5.0, "face": [0, -4]}}, fx=[[2.5, "dust", [0.8, 0.1, 2.4], 1.6], [2.5, "sound:slam", -6.0, 1.0]]),
        p("", wide([4.4, 1.7, 5.4], [1.0, 1.2, 1.8], [4.0, 1.7, 5.0], None, 42), 4.4, do={"angada": {"clip": "Idle", "face": "hanuman"}, "hanuman": {"clip": "Walk", "steps": True, "then": "Sit", "go": [8.5, 0, 1.2], "over": 5.4, "face": [8.4, 1.2]}}),
        p("", near("jambavan", 1, 2.2), 3.0, do={"jambavan": {"face": "hanuman"}, "hanuman": {"clip": "Sit", "face": [8, 9]}}),  # Jambavan has noticed it
        p("jambavan: No, Angada.", over("angada", "jambavan", 1, 1.6), 3.0, do={"jambavan": {"face": "angada"}, "angada": {"face": "jambavan"}}),
        p("angada: I'd have got there.", near("angada", -1, 1.9), 3.0),
        p("jambavan: I know you would. But look at them. Yesterday they sat down to die, because you sat down.", near("jambavan", -1, 2.2), do={"jambavan": {"clip": "Talk_1"}}),
        p("jambavan: They'll get up if you get up. We can't send that away over the sea.", wide([-1.2, 1.8, 5.4], [0.2, 1.1, -2.0], [-0.8, 1.8, 5.0], None, 44), do={"jambavan": {"clip": "Idle"}, "angada": {"face": [0.5, -3]}, "nila": {"face": "angada"}, "mainda": {"face": "angada"}, "dvivida": {"face": "angada"}, "laghu": {"face": "angada"}, "chapala": {"face": "angada"}}),
        p("", near("angada", 1, 1.8), 4.0),
        p("angada: Then who's going?", near("angada", 1, 1.7), 3.2, do={"angada": {"face": "jambavan"}}),
        p("", {"from": [-1.2, 1.8, -1.6], "at": ["hanuman", 0, 0.8, 0], "to": [0.2, 1.7, -1.2], "fov": 34}, 4.6, do={"jambavan": {"face": "hanuman", "clip": "Point"}, "angada": {"face": "hanuman"}}),
    ], turn=90, goal="The last rock")
    L.d["tasks"][-1]["at"] = L.d["tasks"][-1]["area"][:2]
    L.d["tasks"][-1]["area"] = [ax, az, 90]
    for s in L.d["tasks"][-1]["shots"]:
        for w in s.get("do", {}).values():
            if w.get("go") == "OUT": w["go"] = hi("TOP", 0.3, 0)
            if w.get("go") == "OUT2": w["go"] = hi("TOP", -0.6, -0.8)
    fix_heights(L.d["tasks"][-1]["shots"], g["STONES"][-1][3])

    # ---------------------------------------------------------------- Hanuman remembers
    SEATED.clear()
    SEATED.update(["hanuman"])
    two = {"hanuman": {"at": [0, 0], "face": [0, 9], "clip": "Sit"}, "jambavan": {"at": [1.5, -1.0], "face": "hanuman"}, "angada": {"at": [6.0, -4.0], "face": "hanuman"}, "laghu": {"at": [7.2, -3.4], "face": "hanuman"}, "chapala": {"at": [8.0, -4.2], "face": "hanuman"}, "nila": {"at": [6.6, -5.4], "face": "hanuman"}, "mainda": {"at": [8.8, -5.2], "face": "hanuman"}}
    shots = [
        p("jambavan: Why are you sitting over here, and not saying anything?", wide([-3.4, 1.5, -3.6], [0.7, 0.9, 0.2], [-3.1, 1.5, -3.3], None, 42)),
        p("hanuman: You asked who can do it. I did not want to stand in the way of those who can.", near("hanuman", -1, 1.7), do={"hanuman": {"clip": "Sit_Talk"}}),
        p("jambavan: How far out was that rock just now?", near("jambavan", 1, 2.2)),
        p("hanuman: I did not look. He could not get back.", near("hanuman", -1, 1.6), do={"hanuman": {"face": "jambavan", "turns": 2.0}}),
        p("jambavan: No. Hanuman, when you were a small child you saw the sun come up, and you thought it was a fruit. Do you remember what you did?", over("hanuman", "jambavan", 1, 1.5), do={"jambavan": {"clip": "Talk_1"}}),
        p("hanuman: No.", near("hanuman", -1, 1.7), 3.0, do={"hanuman": {"clip": "Sit_Hear"}}),
        p("jambavan: You jumped. You nearly got it, too. You're the son of the Wind, Hanuman, and nobody has ever been as strong as you.", near("jambavan", -1, 2.1)),
        p("", near("hanuman", 1, 1.6), 3.4, do={"hanuman": {"eyes": ["jambavan", 0, 1.7, 0]}}),
        p("jambavan: You were too small to know it, and you gave the holy men no peace. So they made you forget it, until somebody would need it, and remind you.", wide([-2.8, 1.2, 2.8], [0.7, 1.0, -0.3], [-2.4, 1.2, 2.6], None, 38), do={"jambavan": {"clip": "Idle"}}),
        p("hanuman: Why did nobody tell me before?", near("hanuman", -1, 1.6), do={"hanuman": {"clip": "Sit_Low"}}),
        p("jambavan: Because it wasn't needed before. Now it is. There's a woman over there who's waiting, and there's nobody else in the whole world who can do this.", near("jambavan", 1, 2.0)),
        p("jambavan: Stand up, my friend.", over("hanuman", "jambavan", -1, 1.5), 3.6),
        # he stands up, and goes on standing up
        p("", {"from": [2.6, 0.8, 4.4], "at": [0, 1.0, 0], "to": [2.6, 0.7, 5.0], "till": [0, 1.6, 0], "fov": 42}, 3.0, do={"hanuman": {"clip": "Sit_Up", "face": [0, 9], "eyes": None}, "jambavan": {"go": [3.4, 0, -2.6], "steps": True, "clip": "Walk", "then": "Idle", "over": 2.6, "wait": 0.3, "face": "hanuman"}}, cues=[[1.3, "hanuman", {"clip": "Idle"}]]),
        p("", {"from": [3.4, 0.7, 7.0], "at": [0, 1.7, 0], "to": [5.4, 0.8, 16.0], "till": [0, 8.0, 0], "fov": 50}, 6.5, do={"hanuman": {"grow": 7.0}}, fx=[[0.2, "sound:wind", 2.0, 0.6], [0.4, "quake", 0.4], [1.0, "splash", [0, 0, 7], 3.0], [2.2, "splash", [-4, 0, 9], 4.0], [2.4, "sound:conch", -4.0, 0.7], [3.4, "splash", [5, 0, 10], 4.0], [4.0, "quake", 0.5]]),
        p("", {"from": [6.6, 1.0, -9.5], "at": [4.0, 3.0, 0], "to": [7.2, 0.9, -11.0], "till": [2.4, 6.0, 0], "fov": 58}, 4.6, do={k: {"eyes": [0, 11, 0]} for k in ("angada", "laghu", "chapala", "nila", "mainda", "jambavan")}),
        p("hanuman: I will go to her. And I will come back.", {"from": [5.5, 7.0, 17.0], "at": [0, 10.6, 0], "to": [4.4, 7.6, 15.0], "fov": 34}, 6.0, do={"hanuman": {"clip": "Idle_1"}}, speaker="hanuman"),
    ]
    L.scene("remembers", "Hanuman Remembers", SURF, two, shots, turn=90, dz=-8, goal="Go to Hanuman", r=7)

    # ---------------------------------------------------------------- the mountain cracks: the hermit and the child
    hx, hz = g["hx"], g["hz"]
    U0, U1 = g["U0"], g["U1"]
    L.d["buildings"] += [["hut", hx - 5.2, hz + 7.6, 2.6, 0.8]]
    L.extra("giant", "tall", at=(14, 168), yaw=90, size=5.0, who="hanuman", when=["done:remembers"], until=["done:farewell"], quakes=["!done:farewell"])
    L.extra("bearer", "people", at=(hx, hz), when=["done:remembers"], why="He has somebody in his arms", opens=["off"], folk=[
        {"id": "child", "look": "runner", "who": "child", "name": "The child", "size": 1.0, "heavy": False, "at": [U1[0] + 1.6, U1[1] + 1.6], "yaw": 220, "to": [L.way[LEDGE][0] + 2.0, L.way[LEDGE][1] + 0.5], "near": 3.0, "sits": "Sit", "lift": "Lift the child", "whom": "the child", "says": "Is that big man angry with us?", "there": "Grandfather is still up there!"},
        {"id": "hermit", "look": "runner", "who": "hermit", "name": "The hermit", "heavy": True, "at": [hx - 1.6, hz + 4.0], "yaw": 200, "to": [L.way[LEDGE][0] - 1.5, L.way[LEDGE][1] + 1.0], "near": 3.0, "sits": "Sit", "lift": "Lift the old man", "says": "Take the child first. I'm old, I've seen mountains fall.", "there": "Forty years I've sat on that mountain. I never saw it move."}])
    L.step("solve", "off", "Off the Mountain", LEDGE, "Bring the hermit and the child down to the ledge", area=[hx, hz, 9], entry=[L.way[LEDGE][0] + 2, L.way[LEDGE][1]], intro="Mahendra cracks under Hanuman's feet, and somebody still lives up there.", done=("Safe", "Chapala and Laghu take them on down."))
    L.stand("chapala", LEDGE, -3.4, 3.0, face=(10, 108))
    L.stand("laghu", LEDGE, -4.6, 2.0, face=(10, 108))
    L.d["hazards"] = [{"kind": "rocks", "when": ["done:remembers", "!done:off"], "area": [hx, hz, 13], "every": 3.4, "r": 1.6, "dmg": 9},
                      {"kind": "rocks", "when": ["done:off", "!done:farewell"], "area": [21, 136, 14], "every": 2.4, "r": 1.7, "dmg": 9}]
    L.lamp("summit", "Below the Summit", TOP, 6.6, -7)

    # ---------------------------------------------------------------- the farewell on the summit
    SEATED.clear()
    big = {"angada": {"at": [-0.6, -5.2], "face": [0, 2]}, "hanuman": {"at": [0, 2.0], "face": "angada", "size": 5.0}}
    hs = lambda s=1, d=2.4: {"from": ["hanuman", 0.75 * s, 0.95, d], "at": ["hanuman", 0, 1.14, 0], "fov": 36, "speaker": "hanuman"}
    low = {"bend": 0.55, "clip": "Kneel"}
    L.scene("farewell", "The Summit", TOP, big, [
        p("", {"from": [-3.6, 0.7, -10.5], "at": [0, 4.6, 2], "to": [-3.0, 0.6, -8.8], "fov": 58}, 4.4, do={"angada": {"eyes": [0, 8, 2]}}, fx=[[0.6, "quake", 0.4], [0.7, "dust", [3, 0.1, 1], 2.0]]),
        p("hanuman: Is everybody off the mountain?", hs(1), 4.4, do={"hanuman": {"clip": "Kneel_Down"}}, cues=[[1.4, "hanuman", {"clip": "Kneel"}]]),
        p("angada: Everybody.", near("angada", 1, 2.2), 3.0, do={"angada": {"eyes": [0, 5, 2]}}),
        p("hanuman: Thank you. I would not like to begin by hurting someone.", hs(-1), 5.4),
        p("", {"from": ["angada", 0.5, 1.7, -1.4], "at": ["hanuman", 0, 1.1, 0.2], "to": ["angada", 0.4, 1.8, -1.2], "fov": 44}, 3.8),
        p("angada: On that field, when he gave it to you, I thought it should have been me.", near("angada", -1, 2.0), 6.0, do={"angada": {"clip": "Talk_1"}}),
        p("hanuman: I know.", hs(1), 3.4),
        p("angada: I don't think so any more. What do we do until you're back?", near("angada", 1, 1.9), 5.6, do={"angada": {"clip": "Idle"}}),
        p("hanuman: What you did for the old man just now. Keep them safe. It is harder than flying.", {"from": [-6.4, 2.2, -6.6], "at": [-0.2, 3.0, 0], "to": [-6.0, 2.2, -6.2], "fov": 50}, 7.0, speaker="hanuman"),
        p("", {"from": [-3.2, 1.0, -10.5], "at": [0, 5.0, 2], "to": [-3.0, 0.9, -11.5], "fov": 56}, 4.0, do={"hanuman": {"clip": "Kneel_Up", "face": [0, 30], "turns": 1.6}}, cues=[[1.6, "hanuman", {"clip": "Idle"}]]),
        p("hanuman: I will fly as an arrow flies from Rama's bow.", {"from": ["hanuman", 1.5, 1.2, 2.6], "at": ["hanuman", 0, 1.5, 0], "to": ["hanuman", 1.3, 1.25, 2.4], "fov": 38, "speaker": "hanuman"}, 6.0, do={"hanuman": {"clip": "Talk_3"}}),
    ], turn=90, goal="Climb to Hanuman on the summit", r=6.5, dx=0, dz=0)

    # ---------------------------------------------------------------- the leap
    L.extra("great_leap", "flight", at=(14, 167), yaw=90, who="hanuman", when=["done:farewell"], size=5.0, opens=["leap"], says={
        "sea": [],
        "mainaka": [["Mainaka", "Rest on me for a while. Your father helped me once.", 6.0]],
        "touched": [["Hanuman", "Thank you. I will rest when it is done.", 5.0]],
        "surasa": [["", "", 2.6], ["Surasa", "Nobody gets past without going through my mouth.", 5.5]],
        "small": [["Surasa", "Grow as you like, little one. I can always open wider.", 5.0]],
        "through": [["Hanuman", "I have been in your mouth, Mother. May I go now?", 5.0], ["Surasa", "Go, go! And bring her home to him!", 5.0]],
        "evening": []})
    L.step("solve", "leap", "The Leap", TOP, "Leap over the sea", player="hanuman", area=[14, 167, 8], entry=[14, 165], intro="A hundred leagues of sea. He thinks of Rama.")
    L.ending("Hanuman's Leap", "In the evening light he sees a city of gold.")
    cards(L)


def fix_heights(shots, top):
    """The last rock stands in the sea: "TOP" is its height above the scene's middle, known only roughly here; the game puts feet on it."""
    for s in shots:
        for w in s.get("do", {}).values():
            if isinstance(w.get("go"), list) and w["go"][1] == "TOP": w["go"][1] = round(top + 0.2, 2)


def cards(L):
    L.card("hundred", "How Far Can You Jump?", "Valmiki's Ramayana", "Kishkindha Kanda 65 and 66", "One after another the vanaras say how far they can leap. Angada says that he could reach the far shore, but does not know whether he could come back. Jambavan will not let the leader go.\n\nThen he goes to Hanuman, who has been sitting apart in silence, and reminds him who he is.", "hanuman", [0.5, 0.5, 0.6], when=["done:remembers"])
    L.card("sampati_wings", "Wings Near the Sun", "Valmiki's Ramayana", "Kishkindha Kanda 56 to 63", "Sampati and Jatayu once raced to the sun. Jatayu grew weak, and Sampati covered him with his own wings, which were burned. A holy man promised him that they would grow again on the day he told Rama's friends where Sita was.\n\nIn the epic it is Angada who speaks of Jatayu. Here it is Laghu.", "jatayu", [0.6, 0.5, 0.7], when=["done:sees"])

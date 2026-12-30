"""Chapter 1, Kishkindha: a prince loses his father and serves the people he blames for it."""
from kit import level, shot, Level, PAMPA, KISHKINDHA, RISHYAMUKHA, PRASRAVANA
import moments


@level
def border():
    L = Level("c1_06_border", 6, 1, "The Forbidden Hill", [(0, 0, 6), (9, 17, 0), (4, 34, 8), (-14, 50, 6), (-6, 68, 8.5), (14, 80, 6), (10, 102, 9)],
              realm="hills", sky=("before_dawn", "mist"), source="Valmiki's Ramayana, Kishkindha Kanda 11, and a side story",
              intro="Before dawn, at the foot of the one hill that King Vali, conqueror of all others, can never enter.", goal="Climb Rishyamukha",
              country={"hills": 1.2, "places": [KISHKINDHA, PAMPA, PRASRAVANA]})
    L.film("opening",
           ("search", [0.24, 0.6, 0.48], [0.6, 0.6, 0.6], "Valmiki's Ramayana, Aranya Kanda 69 to 75", "Rama and Lakshmana have come south through forest after forest, seeking Sita. One whom they set free from a curse sent them to Lake Pampa, and to the hill beside it."),
           ("hanuman", [0.36, 0.52, 0.66], [0.55, 0.52, 0.86], "Valmiki's Ramayana, Kishkindha Kanda 2 to 5", "There Hanuman, son of the Wind, came down to them in the dress of a holy man. He knew them for what they were. He lifted both upon his shoulders and carried them to his king, Sugriva."),
           ("council", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Kishkindha Kanda 15", "Angada's scouts have brought word to Kishkindha: before a sacred fire, Vali's banished brother has sworn friendship with two princes of Ayodhya."))
    L.rise(6, 6, 26, 7)
    L.build("gopuram_old", 2, 13, 7, 0.8, 0.75)
    for q in [(1, -4, 3), (3, -7, 2), (5, 7, -3)]:
        L.build("pillar_carved", *q, 0.7, 0.85)
    L.build("nandi", 4, -9, 4, 1.2, 0.9)
    L.lamp("foot", "The Foot of the Hill", 2, 6, -3)
    L.lamp("ledge", "The Pilgrim's Rest", 4, 6, 3)
    L.talk("asks", "tara", 0, [
        ("tara", "This stone is the border, Angada. Your father, who fears no one living, may never pass it."),
        ("angada", "My father has conquered the four horizons. What is one hill to him?"),
        ("tara", "He slew the demon Dundubhi, and hurled the body a league. Its blood fell on the altar of the sage Matanga, who swore that Vali would die if he came here. So your uncle lives upon this hill."),
        ("?", [["My uncle is a traitor. He stole my father's throne.", "tara", "So your father believes. I sat beside that throne, and I saw a grieving brother. I have not been heard."],
               ["Do you ask me to fight him, Mother?", "tara", "I ask you to look with your own eyes. It takes more courage."]]),
        ("tara", "Two princes stand beside him now. Learn who they are, and bring word to me before your father hears of it. I fear what is coming, my son."),
    ], calls="Angada. Come to me, and speak softly.", stay=False)
    L.card("matanga", "The Hill Vali Could Not Enter", "Valmiki's Ramayana", "Kishkindha Kanda 11", "Vali fought Dundubhi, a demon in the shape of a buffalo, and flung the body a whole league. Drops of its blood fell on the hermitage of the sage Matanga. The sage cursed whoever had done it: if he came to this wood again, he would die.\n\nSo Rishyamukha became the one safe place on earth for Sugriva.", "council", [0.5, 0.5, 0.6])
    L.step("reach", "look", "The Broken Gate", 2, "Climb the old gate", up=5.0, area=[L.at(2, 13, 7)[0], L.at(2, 13, 7)[1], 7], entry=L.at(2, 5, 3),
           intro="From the top of the broken gate the whole path can be seen.", done=("Someone keeps watch upon the hill", "A lamp moves on the path above. In the rocks beside it, something waits without a lamp."))
    L.remedy("healer", "Sushena the Healer", 2, "Help the healer", dx=-3, dz=-3, hurt=((-6, -1, 60), (-5.5, 2.5, 120), (-1.5, 1.5, 200)), plants=(("k_neem", 8, 9, 7.5), ("k_banana", 8, -7, 2.6), ("k_banana2", 9.5, -5, 2.4)),
             says="You have quick hands, son of Vali. These three watched the hill, and the rakshasas found them. I need two sprigs of neem and one banana leaf.",
             learns="Neem to clean the wound, the leaf to keep it cool. Remember it. You can make this wherever neem grows, out of your own satchel.",
             thanks="Your grandfather Indra gives strength. The forest gives it back. Go now.",
             intro="Sushena, father of Tara, knows every herb of the southern hills. He is your mother's father, and he has work for you.", done=("They will live", "Neem and a cool leaf. The oldest medicine of the forest is the first that a leader should learn."))
    L.card("sushena", "The Physician of the Vanaras", "Valmiki's Ramayana", "Yuddha Kanda 74 and 101", "Sushena, father of Queen Tara, is the healer of the vanara host. When Lakshmana lies as if dead on the field of Lanka, it is Sushena who feels that life has not left him, and who names the herbs that Hanuman must bring from the northern mountain.\n\nNeem, turmeric, honey and the sap of the banyan are still used in Ayurveda, India's old science of life.", "grove", [0.5, 0.5, 0.6])
    L.escort("pilgrim", "The Old Pilgrim", 2, 4, "Guide the pilgrim to the summit", "pilgrim",
             waves=[(0.3, 3, "scout warrior"), (0.75, 4, "warrior scout archer")], sky={"time": "sunrise", "weather": "clear"},
             intro="Each morning for sixty years he has climbed to greet the sun. Today there are rakshasas on his path.",
             asks="Peace upon you, young prince. Lend me your arm. The sun waits for no one, and I have never yet failed to greet him.", thanks="Here we stop. See, he rises.",
             done=("The pilgrim is on the summit", "He turns to the east, folds his hands, and is still."))
    L.step("carry", "water", "Water for the Sun", 4, "Carry spring water to the altar", items=[L.at(3, -5, 3)], to=[L.at(4, 0, 3) + [0]], what="water", name="Bowl of water", pace=0.7,
           intro="The pilgrim is too weary to go down to the spring again. He asks for water, to offer to the rising sun.", done=("An offering", "Cupped hands, clear water, and the first light of the world falling through it."))
    L.step("gift", "sun", "The Rising Sun", 4, "Offer the water to the sun", area=L.at(4, 0, 3) + [5], gives="surya",
           says="You were taught to hate Sugriva, who is my son. I do not ask you to love him. I give you light, son of Vali. See what is true.", sky={"time": "sunrise", "weather": "clear"},
           done=("Surya's sunlight", "The Sun is the father of Sugriva. He has given his light to the son of Vali."))
    L.card("suryason", "Son of the Sun", "Valmiki's Ramayana", "Kishkindha Kanda and Uttara Kanda", "Vali is the son of Indra, lord of storms. Sugriva, his brother, is the son of Surya, the sun. That is why the poem so often calls Sugriva the sun's son.\n\nPouring water towards the rising sun is still a morning prayer in India today.", "hanuman", [0.4, 0.3, 0.6])
    L.step("marks", "watchers", "The Hidden Watchers", 5, "Burn Shuka's banners with sunlight", what="black_banner", by="surya", area=L.at(5) + [12],
           marks=[L.at(5, -4, -3), L.at(5, 5, 3), L.at(5, -3, 7)], guards=L.foes(5, "scout archer sorcerer warrior", 6.5), clear=[L.at(5) + [9]],
           intro="They stand in plain sight, wrapped in Shuka's sorcery. No darkness can stand in this light.",
           done=("The hill is free of Ravana's eyes", "Shuka's banners are ash, and Shuka knows that someone has found him."))
    L.fight("summit", "Shuka's Watchmen", 6, "warrior warrior archer brute", "Defeat the rakshasas on the summit",
            intro="The last of Shuka's men hold the summit, and from the summit you can see who stands with Sugriva.", done=("The summit is won", "Across the valley stand Sugriva and Hanuman, and with them two princes with great bows. One of the princes is looking at you."))
    L.d["folk"] += [{"at": L.at(6, 9, 13), "yaw": 210, "look": "king", "tint": "f2d2a4", "clip": "Idle", "when": ["done:sun"]},
                    {"at": L.at(6, 12, 11), "yaw": 220, "look": "hanuman", "clip": "Idle", "when": ["done:sun"]}]
    L.d["folk"][0]["when"] = L.d["folk"][1]["when"] = ["done:sun", "!entered:afar"]
    them, him = dict(fov=30, speaker="sugriva"), dict(fov=34, speaker="angada")
    L.scene("afar", "The Brother", 6, {
        "angada": {"at": [0, -5.5], "face": "sugriva"}, "sugriva": {"look": "king", "tint": "f2d2a4", "at": [0, 5.5], "face": [0, -5.5]}, "hanuman": {"at": [-1.9, 6.6], "face": [0, -5.5]},
        "rama": {"look": "prince", "tint": "7f93a8", "at": [2.0, 7.6], "face": [0, -5.5], "bow": True}, "lakshmana": {"look": "prince", "at": [3.5, 7.4], "face": [0, -5.5], "bow": True},
    }, [
        shot(5.0, ["angada", -0.95, 1.95, -2.3], ["sugriva", 0, 1.2, 0], to=["angada", -0.8, 1.85, -1.9], fov=36, sky=["sunrise", "clear"], says=("Angada", "That is my uncle. He stands as my father stands."), do={"sugriva": {"eyes": "angada"}}, fx=[[0.3, "sound:bell", -10.0, 0.8]]),
        shot(4.5, ["sugriva", 1.1, 1.55, 3.3], ["sugriva", -0.25, 1.35, 0], to=["sugriva", 0.95, 1.55, 2.9], says=("Sugriva", "You there, on the hill! Whose son are you?"), **them),
        shot(4.5, ["angada", 0.9, 1.5, 2.2], ["angada", 0, 1.54, 0], to=["angada", 0.75, 1.5, 1.9], says=("Angada", "I am Angada. I am the son of Vali."), do={"angada": {"eyes": "sugriva"}}, **him),
        shot(5.5, ["sugriva", 0.9, 1.55, 2.5], ["sugriva", 0, 1.52, 0], to=["sugriva", 0.7, 1.55, 2.1], says=("Sugriva", "Angada. I carried you on these shoulders before you could walk."), do={"sugriva": {"bend": 0.12, "clip": "Idle_Talking"}}, **them),
        shot(5.5, ["sugriva", 0.7, 1.55, 2.1], ["sugriva", 0, 1.52, 0], to=["sugriva", 0.6, 1.55, 1.85], says=("Sugriva", "Go home, child. I beg you, be inside the walls before evening."), cut=False, **them),
        shot(6.0, ["angada", 0.75, 1.6, 2.1], ["angada", 0.05, 1.52, 0], to=["angada", 0.6, 1.58, 1.75], fov=36, says=("Angada", "He wept when he spoke my name. Is that how a traitor weeps?"),
             do={"sugriva": {"go": [-0.4, 0, 9.5], "over": 6.0, "clip": "Walk", "ease": False, "face": [-0.5, 14], "bend": 0.2}, "angada": {"bend": 0.1}}),
    ], turn=37, dx=0, dz=0.5, area=L.at(6, 0, 4) + [7], clear=[L.at(6) + [11]], goal="Look towards Sugriva")
    L.ending("The Sun Has Risen", "Angada goes home with the light of the Sun in his hand, and with a question that he does not dare to ask his father.")
    L.film("ending",
           ("hanuman", [0.62, 0.4, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Kishkindha Kanda 11 and 12", "Sugriva did not believe that any man could face Vali. Then Rama set one golden arrow to his bow. It passed through seven sala trees, through the mountain behind them and into the earth, and came back to his quiver."),
           ("search", [0.7, 0.55, 0.5], [0.5, 0.55, 0.8], "Side story", "Angada saw it from the rocks. He understood it before anyone in the palace of Kishkindha. There was one in the world who could kill his father."))
    L.d["sky"]["changes"].insert(0, {"after": "healer", "time": "first_light", "weather": "mist"})
    L.temples((1, "lion_seated"), (2, "mandapa_ruin"), (4, "hill_shrine"), (6, "rock_peak"), (3, "doorway"))
    return L


@level
def duel():
    L = Level("c1_08_duel", 8, 1, "Brother Against Brother", [(0, 0, 9), (-7, 21, 0), (2, 40, 10), (13, 58, 6), (4, 76, 8), (-9, 92, 0), (-6, 112, 13)],
              realm="garden", sky=("evening", "clouds"), source="Valmiki's Ramayana, Kishkindha Kanda 14 to 22",
              intro="A roar shakes the gates of Kishkindha. It is Sugriva, and he is calling his brother out to fight.", goal="Reach your father")
    L.build("mandapa", 0, 2, -14, 0, 1.2)
    L.build("gopuram", 3, 15, 4, -0.9, 0.85)
    L.build("balance_gate", 5, 0, 0, 0.6, 1.4)
    for q in [(2, -8, 9), (2, 9, 9), (4, -9, 3), (4, 9, -2)]:
        L.build("pillar_carved", *q, 0.4, 0.9)
    L.lamp("palace", "The Palace Steps", 0, 6, 2)
    L.lamp("well", "The Well Square", 2, -7, -6)
    L.lamp("gate", "The Outer Gate", 4, 6, 4)
    L.talk("begs", "tara", 0, [
        ("tara", "My lord, do not go. This morning he fled from you, bleeding. Now he returns, and roars like a lion. Would he dare it alone? Someone stands behind him."),
        ("vali", "Let him bring whom he will. I am Vali. I do not turn from a challenge."),
        ("tara", "Your son has seen them. Rama and Lakshmana, sons of Dasharatha. Speak, Angada. Tell the king."),
        ("?", [["Father, his one arrow passed through seven sala trees.", "vali", "Then he is a great archer. He is also Rama, who is called the soul of dharma. Such a man does not strike one who has no quarrel with him."],
               ["Father, hear her. She has never counselled you wrongly.", "vali", "She never has. But a king who does not answer a challenge at his own gate is dead already, my son."]]),
        ("vali", "I will not take my brother's life. I will break his pride, and send him away. Tara, keep the boy within the walls."),
    ], calls="Angada, come! He will not hear me. Add your voice to mine.", others=[("vali", -2.2, 1.5)], stay=False)
    L.card("tarawarns", "Tara Knew", "Valmiki's Ramayana", "Kishkindha Kanda 15", "In Valmiki's Ramayana it is Tara who sees the danger. Angada's spies told him that Sugriva had made friends with two princes of Ayodhya, and he told his mother. She begs Vali to make peace.\n\nVali thanks her for her love, and goes. The poem calls her wise again and again; Vali's last words to Sugriva are to do whatever Tara says.", "kishkindha", [0.5, 0.4, 0.6])
    L.hazard("rocks", 2, 16, 1.5, 12, when=["done:t_begs", "!done:gate_run"])
    L.hazard("rocks", 4, 13, 1.3, 14, when=["done:t_begs", "!done:gate_run"])
    L.step("marks", "square", "Boulders from the Sky", 2, "Warn the people in the square", what="scared", hold=0.5, verb="Send them to shelter",
           marks=[L.at(2, -6, 2), L.at(2, 5, 5), L.at(2, 1, -7), L.at(2, 8, -2), L.at(2, -3, 8)], clear=[L.at(2) + [11]],
           intro="Two sons of heaven are fighting before the walls, and they are tearing up the hills to do it.",
           done=("The square is empty", "Behind you a roof falls beneath a boulder. No one was left under it."))
    L.escort("grandmother", "The Last House", 2, 4, "Take the mother and child to the gatehouse", "mother",
             waves=[(0.45, 3, "warrior scout")], asks="My prince! The walls are falling, and I cannot run. Take me to the gatehouse. It is stone.", thanks="I am safe. Go, son of Vali. Go to your father.", danger="Rakshasas! They are inside the walls!",
             done=("She is beneath the arch", "Rakshasas within the city, on this day of all days. Someone has been waiting for the brothers to fight."))
    L.fight("looters", "Enemies Within", 4, "warrior warrior scout archer", "Drive the raiders from the city", sky={"time": "dusk", "weather": "clouds"},
            intro="While all Kishkindha watches its king, Shuka's raiders have come over the wall.",
            done=("The gate is free", "Beyond it, the roaring has stopped."))
    L.step("reach", "gate_run", "The Silence", 5, "Run to your father", area=L.at(6, 0, -9) + [6],
           done=("One arrow", "You heard the bowstring. It sounded like thunder. Then you heard nothing at all."))
    here = ["done:gate_run", "!entered:words"]
    c = L.at(6)
    L.d["folk"] += [{"at": [c[0], c[1] + 1], "yaw": 180, "look": "king", "tint": "fff0cc", "when": here, "lies": True},
                    {"at": [c[0] - 2.4, c[1] + 1.4], "yaw": 110, "look": "queen", "when": here, "clip": "Fixing_Kneeling"},
                    {"at": [c[0] + 3.2, c[1] + 2.6], "yaw": 230, "look": "king", "tint": "f2d2a4", "when": here, "clip": "Fixing_Kneeling"},
                    {"at": [c[0] + 1.2, c[1] + 6.5], "yaw": 185, "look": "prince", "tint": "7f93a8", "when": here},
                    {"at": [c[0] + 3.4, c[1] + 7.4], "yaw": 195, "look": "prince", "who": "lakshmana", "when": here},
                    {"at": [c[0] - 3.4, c[1] + 6.6], "yaw": 160, "look": "hanuman", "when": here}]
    vali = dict(fov=34, speaker="vali")
    L.scene("words", "Vali's Last Words", 6, {
        "vali": {"look": "king", "tint": "fff0cc", "at": [0, 0.07, 0.95], "face": [0, 6], "fallen": 1},
        "tara": {"look": "queen", "at": [0.42, -1.5], "face": [0, -0.7]}, "angada": {"at": [-3.4, -4.6], "face": [-0.95, -0.6]},
        "sugriva": {"look": "king", "tint": "f2d2a4", "at": [2.3, 1.5], "face": [0, 0]}, "hanuman": {"at": [3.3, 3.3], "face": [0, 0]},
        "rama": {"look": "prince", "tint": "7f93a8", "at": [-0.7, 3.3], "face": [0, 0], "bow": True}, "lakshmana": {"look": "prince", "at": [-2.2, 3.9], "face": [0, 0], "bow": True},
    }, [
        shot(6.0, [4.6, 2.6, -4.4], [0, 0.6, 0.2], to=[3.6, 1.9, -3.6], fov=42, sky=["dusk", "clear"], says=("", "He lay as the banner of Indra lies when the festival is over. The light had not yet gone from his face."),
             do={"vali": {"bend": 0.55}, "tara": {"kneel": 1, "bend": 0.3}, "angada": {"go": [-0.98, 0, -0.55], "over": 5.0, "clip": "Jog_Fwd", "ease": False}, "rama": {"eyes": "vali", "hands": {"R": [-0.4, 0.86, 3.22]}}, "lakshmana": {"hands": {"R": [-1.93, 0.82, 4.0]}}}, fx=[[0.4, "sound:bell", -9.0, 0.55]]),
        shot(6.5, [2.1, 1.3, 1.0], [-0.1, 0.84, -0.8], to=[1.85, 1.2, 0.75], says=("King Vali", "I was fighting my brother, Rama, and you struck me from hiding. All the world calls you just. What wrong did I ever do to you?"),
             do={"angada": {"clip": "Idle", "kneel": 1, "face": [0, -0.55], "bend": 0.25}, "vali": {"eyes": "rama"}}, **vali),
        shot(7.5, [0.9, 1.0, 0.2], ["rama", 0, 1.55, 0], to=[0.7, 1.05, 0.5], fov=36, speaker="rama", says=("Rama", "You drove out your younger brother, and you took his wife, who should have been a daughter to you. For that, the law lays this penalty. And I had given him my word.")),
        shot(7.0, [1.9, 1.55, -0.1], [-0.12, 0.94, -0.92], to=[1.7, 1.5, -0.2], says=("King Vali", "It is so. I cannot answer you. Forgive the words I spoke in my pain. I do not grieve for myself. I grieve for Angada, my only son."), do={"vali": {"eyes": "angada"}}, **vali),
        shot(5.5, [0.5, 1.2, 0.9], ["rama", 0, 1.6, 0], to=[0.35, 1.25, 1.2], fov=32, speaker="rama", says=("Rama", "He shall be to me and to Sugriva all that he was to you. Let your heart be at peace."), do={"sugriva": {"go": [1.08, 0, -0.1], "over": 3.0, "clip": "Walk", "face": [0, -0.4]}, "rama": {"bend": 0.12}}),
        shot(7.0, [-2.6, 1.5, 1.9], [0.5, 0.98, -0.1], to=[-2.3, 1.4, 1.7], fov=46, speaker="vali", says=("King Vali", "Sugriva. It was not written that we two should share a kingdom and love each other as brothers. Do not hold my wrongs against me."),
             do={"sugriva": {"clip": "Idle", "kneel": 1, "slowly": True, "face": [0, -0.5], "bend": 0.3}, "vali": {"eyes": "sugriva"}, "rama": {"bend": 0.0}}),
        shot(6.5, [-1.9, 1.3, 1.6], [0.4, 0.86, -0.4], to=[-1.7, 1.2, 1.4], fov=40, speaker="vali", says=("King Vali", "Take this golden garland. Indra gave it, and victory lives in it. Take it while I breathe, for when I die its glory goes."),
             do={"sugriva": {"bend": 0.45}}, fx=[[3.0, "sound:bell", -8.0, 1.3]]),
        shot(5.5, [2.9, 1.5, -2.9], [0.1, 1.12, -0.2], to=[2.6, 1.45, -2.6], fov=46, speaker="vali", says=("King Vali", "And take my son, who is dearer to me than life. In courage he is your equal. Be a father to him.")),
        shot(5.0, [0.45, 1.4, 1.2], [-0.38, 0.86, -0.75], to=[0.35, 1.35, 1.0], says=("King Vali", "Angada. Come close, my child. Hear me while I can still speak."), do={"vali": {"eyes": "angada", "hands": {"R": [-0.52, 0.78, -0.55]}}, "angada": {"bend": 0.45, "hands": {"R": [-0.58, 0.74, -0.50], "L": [-0.56, 0.84, -0.62]}}}, **vali),
        shot(8.0, [0.25, 1.2, 1.15], [-0.85, 1.0, -0.5], to=[0.1, 1.15, 1.0], fov=36, speaker="vali", says=("King Vali", "Know the time, and know the place, and do what they ask of you. Bear what is dear and what is bitter with the same heart.")),
        shot(8.0, [0.42, 1.45, 0.45], [0, 0.57, -1.02], to=[0.36, 1.35, 0.25], fov=21, speaker="vali", says=("King Vali", "Obey Sugriva. Never stand with those who are his enemies. Love no one too much, and no one too little. Both are great faults. Hold to the middle.")),
        shot(5.0, [0.1, 0.95, 0.95], [-0.9, 1.05, -0.5], to=[0.0, 0.92, 0.8], fov=38, says=("Angada", "Father. I am here. I am here, Father."), do={"vali": {"bend": 0.0, "eyes": None, "hands": {}}, "angada": {"bend": 0.35, "eyes": "vali"}}),
        shot(8.0, [2.6, 1.3, -2.6], [-0.1, 0.5, -0.2], to=[4.8, 3.6, -5.4], till=[0, 0.7, 0.6], fov=42, says=("", "So the son of Indra went to his father's heaven. No one of all that host spoke a word."),
             do={"tara": {"bend": 0.6}, "sugriva": {"bend": 0.6}, "lakshmana": {"bend": 0.2}, "rama": {"bend": 0.2}}, fx=[[0.6, "sound:conch", -10.0, 0.7], [1.0, "petals"]]),
    ], area=c + [8], goal="Stay with your father", sky={"time": "evening", "weather": "clear"})
    L.card("fourwords", "Four Things", "Valmiki's Ramayana", "Kishkindha Kanda 22", "Dying, Vali gives Sugriva the golden garland of Indra and asks him to treat Angada as his own son. Then he turns to Angada. Look to time and place. Bear pleasure and pain. Obey Sugriva and do not side with those who are against him. Be neither too fond nor without affection: keep to the middle.\n\nEverything Angada does afterwards can be read as an answer to those words.", "kishkindha", [0.45, 0.5, 0.5])
    L.card("ramaanswer", "Was It Just?", "Valmiki's Ramayana", "Kishkindha Kanda 17 and 18", "Vali accuses Rama for almost a whole chapter: you hid, I had no quarrel with you, what will good people say? Rama answers that a younger brother's wife is like a daughter, and that Vali broke that law.\n\nVali accepts the answer. Readers have argued about it for two thousand years, and the poem lets both of them speak.", "search", [0.5, 0.5, 0.6])
    L.ending("The King Is Dead", "The son of Indra has gone to his father's heaven. His hand is still in yours.", quiet=True)
    for dx, dz, turn in [(-13, 1, 1.57), (13, 1, -1.57), (-9.5, 11.5, 2.5), (9.5, 11.5, -2.5)]:
        L.build("court_wall", 4, dx, dz, turn, 1.0)
    L.temples((2, "lamp_tower"), (1, "lion_seated"), (6, "tower_a"))
    L.street(0, 4, garland=0, squares=True)
    L.city()
    L.d["land_look"], L.d["town"] = {"paved": 1.0, "grass": 0.35, "slab": [0.52, 0.44, 0.34]}, False   # a city among the rocks
    return L


@level
def grief():
    L = Level("c1_09_grief", 9, 1, "Farewell to Vali", [(0, 0, 8), (10, 18, 0), (18, 34, 8), (4, 48, 6), (-14, 58, 9), (6, 78, 8), (-6, 98, 10)],
              realm="garden", sky=("morning", "mist"), source="Valmiki's Ramayana, Kishkindha Kanda 25",
              intro="No drums, and no enemies. A son is gathering wood for his father's pyre.", goal="Build your father's pyre")
    L.build("hall", 0, 4, -14, 0.1, 0.85)
    L.build("gopuram", 2, 13, 4, -1.0, 0.8)
    L.build("pillar_carved", 2, -7, 3, 0.2, 0.9)
    L.build("pillar_carved", 2, 3, 9, 0.9, 0.9)
    L.build("hut", 3, -12, -4, 1.2, 0.95)
    L.build("elephant_stone", 5, 8, 4, -2.0, 0.9)
    L.d["trees"] += [["k_mango"] + L.at(5, -6, 6) + [10], ["k_mango"] + L.at(5, 7, -6) + [9], ["k_banyan"] + L.at(4, -10, 6) + [12]]
    L.lamp("palace", "The Palace Steps", 0, 6, 2)
    L.lamp("river", "The River Steps", 6, 7, -6)
    L.d["ponds"] = [L.at(6, -16.5, 1.5) + [9.5, 1.0]]  # a still arm of the river, for the four lamps
    L.talk("mother", "tara", 0, [
        ("tara", "They have washed him, and put on his arm rings and his garland of flowers. He looks like a king asleep."),
        ("angada", "..."),
        ("tara", "He must have sandalwood, Angada, and flowers from the places that he loved. You knew his heart. No one else can choose them."),
        ("?", [["I will bring all of it, Mother.", "tara", "Go slowly, my son. This is the last thing that we can do for him."],
               ["Must Sugriva stand beside him?", "tara", "Your father asked it with his last breath. And Sugriva has not ceased to weep. He, too, has lost Vali."]]),
    ], calls="Come, my son. Sit beside me first.", dx=-1.6)
    L.ally("chapala")
    L.bark("chapala", "I shall walk beside you, prince. You need not speak.")
    L.step("marks", "yard", "The Training Yard", 2, "Gather flowers in the training yard", what="flower", hold=0.7, verb="Pick the flowers",
           marks=[L.at(2, 4, 3), L.at(2, -4, 5), L.at(2, 1, -5)], each=[["angada", "Here he taught me to stand. Whoever is moved, he said, has already lost."], ["angada", "He split this post with one blow on the day that I was born."], ["chapala", "He put my first spear into my hand here. I was a gatekeeper's daughter. He called me a warrior."]],
           done=("Flowers from the yard", "The post he split is still standing."))
    L.step("marks", "roof", "Where the Race Began", 2, "Gather the flower on the old gate roof", what="flower", hold=0.7, verb="Pick the flower",
           marks=[L.at(2, 13, 4) + [10.9]], area=L.at(2, 9, 2) + [10], entry=L.at(2, 5, 1),
           each=[["angada", "We raced from here to the river. I never once defeated him. I would give my kingdom to lose to him again."]], done=("Above the city", "All Kishkindha lies below. Not one drum is sounding in it."))
    L.step("marks", "hill", "The Mango Hill", 5, "Gather flowers on the mango hill", what="flower", hold=0.7, verb="Pick the flowers", marks=[L.at(5, -5, 4), L.at(5, 5, -4), L.at(5, 1, 6)],
           each=[["angada", "He brought me here on his shoulders to see the sun set. He said that all of it would be mine to protect."], ["angada", "He slept beneath this tree after his battles. The deer were not afraid of him."], ["chapala", "My mother sent him these at each harvest. He never let the basket go home empty."]],
           done=("The flowers are gathered", "There is still the wood."))
    L.d["trail"].append([-14, 61, -11, 80, 2.4])  # the bearers' way from the wood to the river
    L.d["trail"].append([-11, 80, -6, 97, 2.4])
    L.stand("sugriva", 4, 2, 3)
    L.step("carry", "wood", "Sandalwood", 4, "Carry sandalwood to the river", items=[L.at(4, 0, 5), L.at(4, 4, -3)], to=[L.at(6, 0, 1) + [0]], what="sandalwood", name="Sandalwood", makes="bier", turn=20, pace=0.62,
           each=[["sugriva", "Let me carry this with you, Angada. I ask it as his brother.", "angada", "You wished for his death."], ["sugriva", "I wished for it, and it was given to me. Now I would give the kingdom, and my life, to hear him roar at my gate."]],
           done=("The pyre is built", "His son built one side of it, and his brother the other."))
    L.stand("tara", 6, -4, -3)
    L.stand("sugriva", 6, 4, -3)
    L.step("carry", "fire", "The Son's Fire", 6, "Carry the flame to the pyre", items=[L.at(6, 7, -4)], to=[L.at(6, 0, 1) + [0]], what="flame", name="Flame", makes="fire", pace=0.6, sky={"time": "dusk", "weather": "clear"},
           done=("The fire takes him", "He walked round his father once, weeping, and set the flame to the wood. So a son sets his father on the last road."))
    L.step("carry", "lamps", "Lamps on the Water", 6, "Set four lamps on the river", items=[L.at(6, 5, -5)], more=True, to=[L.at(6, -8, k * 3 - 3) + [0] for k in range(4)], what="diya", name="Clay lamp", makes="float", pace=0.8, sky={"time": "night", "weather": "clear"},
           each=[["angada", "For the one who taught me to stand."], ["angada", "For the shoulders that carried me."], ["angada", "For the king who was not afraid."], ["angada", "For my father."]],
           done=("Four lamps upon the river", "They go down the dark water together, until no eye can tell them from the stars."))
    L.talk("after", "tara", 6, [
        ("tara", "With his last breath he told you to be true to Sugriva."),
        ("?", [["I will obey. My heart has not yet followed.", "tara", "Then let your deeds go first, my son. The heart comes after, when it can."], ["Mother, I do not know if I have the strength.", "tara", "Today you carried your father to the fire. There is nothing heavier in this world."]]),
        ("tara", "Come. Kishkindha has need of you, and so have I."),
    ], dx=-4, dz=-3, title="Home")
    L.card("pyre", "The King's Pyre", "Valmiki's Ramayana", "Kishkindha Kanda 25", "Sugriva, Tara and Angada bring Vali to the river on a litter, and the whole city walks behind. Angada, weeping, lights the fire with Sugriva beside him, and walks round it. Then they all go down to the river and offer water.\n\nThe painting shows this day. It was made in the hills of Kangra about 1780.", "kishkindha", [0.5, 0.5, 0.8])
    L.ending("Lamps on the River", "In the morning Sugriva is crowned, and at Rama's wish Angada is named crown prince. The city calls out his name. He hears only the river.", quiet=True)
    L.film("ending", ("kishkindha", [0.4, 0.4, 0.5], [0.5, 0.5, 0.9], "Valmiki's Ramayana, Kishkindha Kanda 26", "Sugriva was made king with water from the holy rivers and the four seas. Rama asked that Vali's son be named crown prince. Then the clouds came up from the south, and the rains began."))
    L.temples((6, "steps", 1.2), (6, "lamp_tower"), (4, "hero_stone", 1.2), (2, "shrine_carved"), (3, "tower_a"), (5, "well"))
    return L


@level
def monsoon():
    L = Level("c1_11_monsoon", 11, 1, "Four Months of Rain", [(0, 0, 6), (-10, 17, 0), (-4, 34, 9), (-12, 52, 7), (4, 66, 7), (20, 80, 8), (14, 102, 9)],
              realm="hills", sky=("day", "rain"), source="Valmiki's Ramayana, Kishkindha Kanda 27 and 28, and a side story",
              intro="For four months the rain will fall, and no army can march. Rama waits in a cave on Prasravana hill, and grieves for Sita.", goal="Bring the supplies to Rama's cave")
    L.rise(6, 7, 26, 8)
    L.rise(4, 5, 24, 9)
    L.rise(3, 2.6, 20, 7)
    L.rise(5, 3, 20, 7)
    for q in [(2, -9, 4, 1.4), (2, 10, -3, -1.0), (2, 3, 11, 3.0), (3, -9, -1, 1.5), (3, 9, 3, -1.4)]:
        L.build("hut", *q, 0.95)
    L.build("gopuram_old", 4, 12, -4, -0.8, 0.7)
    L.lamp("road", "The Rain Road", 0, 5, 2)
    L.lamp("village", "The Hill Village", 3, 5, -5)
    L.lamp("high", "High Ground", 5, 6, -3)
    L.talk("orders", "sugriva", 0, [
        ("sugriva", "Take these to the cave on Prasravana. Rama eats little, and sleeps less. I would have him know that he is not forgotten."),
        ("angada", "You are king. You have servants for this."),
        ("sugriva", "I have. But this I would entrust only to my son."),
        ("?", [["I am the son of Vali.", "sugriva", "You are, and may you never forget it. I swore to him that I would be a father to you. I shall keep that oath, whether or not you accept it."], ["I will go.", "sugriva", "May the gods go with you. The river is rising. If the hill people are in danger, look to them first."]]),
    ], calls="Angada. I have a charge for you.", stay=False)
    L.fight("bridge", "Thieves in the Rain", 2, "warrior scout scout archer", "Drive the raiders out of the village", done=("The village is free", "But behind the huts, the stream has become a river."))
    # the village street lies at 0, the children at 2.6, the old gate at 5
    L.d["silt"] = True
    L.tide(-0.4, 5, when=[])
    L.tide(0.55, 9, when=["done:bridge"], then=(1.7, 45))
    L.tide(2.5, 6, when=["done:flood1"], then=(3.2, 80))
    L.tide(4.2, 12, when=["done:flood2"], then=(4.85, 35))
    L.tide(-0.4, 24, when=["done:storm"])
    L.escort("flood1", "The River Rises", 2, 4, "Lead the elder to the old gate", "elder", waves=[(0.7, 4, "scout warrior")], sky={"time": "day", "weather": "monsoon"},
             intro="The river has burst its banks.", asks="The water has broken through! To the high ground, my prince! I will follow you.", thanks="I am safe. But my grandchildren are still below! Save them!", done=("The elder is on dry stone", "The path by which you came is under the river."))
    L.step("carry", "flood2", "The Children", 3, "Carry the children to the old gate", items=[L.at(3, -4, 2), L.at(3, 3, 4), L.at(3, 1, -4)], to=[L.at(4, 5, 2) + [0]], what="child", name="Child", pace=0.8, raised=0.75,
           each=[["child", "My grandfather said that the prince would come. I was not afraid."], ["child", "Is the river angry with us?"], ["child", "Is my brother here? Then all of us are safe."]], done=("Every child is safe", "You count them once, and then once more. No one is missing."))
    L.step("reach", "roof", "Alone in the Rain", 4, "Climb the old gate", up=5.5, area=L.at(4, 12, -4) + [7], entry=L.at(4, 5, 0),
           done=("Nothing is left but water and sky", "There is no one here to see a prince weep. The sky has been weeping for days."))
    L.step("gift", "storm", "Grandfather", 4, "Cry out to the sky", area=L.at(4, 4, 2) + [5], gives="indra", says="I have watched over you from your birth. Vali was my son. Did you believe, Angada, that only clouds were weeping?",
           done=("Indra's lightning", "Indra, king of the gods, was the father of Vali. Now the storm fights at the side of his grandson."))
    L.card("indravali", "Indra's Grandson", "Valmiki's Ramayana", "Kishkindha Kanda 11 and 22", "Vali was the son of Indra, king of the gods, who sends the rain and carries the thunderbolt. The golden garland that Vali wore in battle was Indra's present.\n\nThat makes Angada Indra's grandson. The poem says it in passing; this scene on the roof is ours.", "council", [0.5, 0.35, 0.5])
    L.fight("ridge", "Storm on the Ridge", 5, "warrior warrior brute archer scout", "Defeat the rakshasas on the ridge with lightning", intro="Rakshasas hold the ridge, and the only path to Rama's cave runs over it.", done=("The way to the cave is open", "You have carried the food through flood and battle. It is not lost."))
    L.step("carry", "supplies", "The Cave Mouth", 6, "Leave the supplies at the cave", items=[L.at(5, -3, 5)], to=[L.at(6, 0, 3) + [0]], what="sack", name="Rice and blankets", pace=0.7,
           done=("You set it down, and turn to go", "A voice speaks out of the cave."))
    L.stand("rama", 6, 2, 6)
    L.stand("lakshmana", 6, 5, 6)
    L.scene("thanks", "By Name", 6, {
        "angada": {"at": [0, 0.6], "face": [0, -4]}, "rama": {"look": "prince", "tint": "7f93a8", "at": [0.2, 4.6], "face": [0, 0]}, "lakshmana": {"look": "prince", "at": [2.2, 5.0], "face": [0, 0], "bow": True},
    }, [
        shot(5.0, [0.9, 1.5, -3.6], [0.1, 1.35, 0.6], to=[0.7, 1.5, -2.6], fov=36, speaker="rama", says=("Rama", "Stay, Angada, son of Vali."), do={"angada": {"go": [0, 0, -0.5], "over": 2.6, "clip": "Walk", "ease": False}}),
        shot(4.0, [1.1, 1.55, 2.6], [0, 1.42, -0.5], to=[0.95, 1.55, 2.2], fov=32, speaker="angada", says=("Angada", "You know my name?"), do={"angada": {"clip": "Idle", "face": "rama", "eyes": "rama"}}),
        shot(8.0, ["rama", 0.9, 1.6, 2.4], ["rama", 0, 1.5, 0], to=["rama", 0.7, 1.6, 1.9], fov=32, speaker="rama", says=("Rama", "I took your father's life, and he gave you into my care. I have not spent one night since then without your name."), do={"rama": {"eyes": "angada"}}),
        shot(6.0, ["lakshmana", -0.9, 1.5, 2.3], ["lakshmana", 0, 1.42, 0], to=["lakshmana", -0.75, 1.5, 2.0], fov=32, speaker="lakshmana", says=("Lakshmana", "Each day he has asked for news of you. My brother does not forget those who are entrusted to him."), do={"lakshmana": {"eyes": "angada"}}),
        shot(5.0, [-3.0, 1.7, 1.4], [0.1, 1.3, 0.7], to=[-2.8, 1.65, 1.0], fov=46, speaker="rama", says=("Rama", "You have come through the flood. Are the hill people safe?"), do={"rama": {"go": [0.1, 0, 1.0], "over": 3.6, "clip": "Walk", "ease": False}}),
        shot(4.0, ["rama", -1.15, 1.75, -0.7], ["angada", 0, 1.56, 0], to=["rama", -1.05, 1.72, -0.5], fov=34, speaker="angada", says=("Angada", "Not one is lost."), do={"rama": {"clip": "Idle"}, "angada": {"face": "rama"}}),
        shot(7.5, [-2.5, 1.65, 0.7], [0.2, 1.48, 0.0], to=[-2.2, 1.6, 0.6], fov=38, speaker="rama", says=("Rama", "Then you have done today what a king does. Your father would be proud, and so am I."),
             do={"rama": {"clip": "Idle", "go": [0.42, 0, 0.42], "over": 1.4, "face": "angada", "hands": {"R": ["angada", 0.30, 1.52, 0.05]}, "bend": 0.05}, "angada": {"bend": 0.08}}, fx=[[2.0, "sound:bell", -9.0, 0.9]]),
    ], turn=20, area=L.at(6) + [9], goal="Leave quietly")
    L.card("rains", "Rama Waits Out the Rain", "Valmiki's Ramayana", "Kishkindha Kanda 27 and 28", "In the four months of the monsoon no army could move. Rama and Lakshmana lived in a cave on Prasravana hill. Valmiki stops the story there and lets Rama describe the rain: clouds like stairs to the sun, frogs like drums, a sky that seems wounded and bandaged with cloud.\n\nIt is among the best loved descriptions of nature in the poem.", "search", [0.4, 0.5, 0.6])
    L.ending("The Rain Hill", "Angada goes down the hill in the rain. He had carried his anger all the way up. He finds that some of it has stayed behind.")
    L.temples((0, "cave"), (2, "hill_shrine"), (3, "well"), (5, "rock_peak"), (6, "tank"))
    return L


@level
def spy():
    L = Level("c1_12_spy", 12, 1, "A Stranger in the Palace", [(0, 0, 8), (14, 14, 6), (8, 34, 8), (-12, 44, 7), (-10, 66, 8), (12, 76, 7), (4, 98, 11)],
              realm="garden", paved=1, sky=("night", "rain"), source="Side story", gift="indra",
              intro="A stranger in the palace asks when the rains will end, and where Rama sleeps.", goal="Find the spy")
    L.build("hall", 0, -2, -14, 0.0, 0.9)
    L.build("mandapa", 3, -15, 4, 1.45, 1.0)
    L.build("gopuram", 6, 0, 15, 3.1, 0.85)
    L.build("hut", 1, 9, 3, -1.4, 0.95)
    L.build("hut", 2, 13, 3, -1.5, 0.95)
    L.build("hut", 4, -11, -3, 1.3, 0.95)
    L.build("hut", 5, 11, 3, -1.2, 0.95)
    for q in [(2, -7, 6), (4, 8, 6), (6, -9, -6), (6, -10, 6)]:
        L.build("pillar_carved", *q, 0.4, 0.9)
    L.lamp("kitchen", "The Kitchen Door", 0, 6, 2)
    L.lamp("yard", "The Potters' Yard", 3, 5, -4)
    L.lamp("wall", "Under the North Wall", 5, 5, -4)
    L.talk("nose", "chapala", 0, [
        ("chapala", "A stranger serves in the king's kitchen. He has asked how many bears will come, on what day the rains will end, and in which cave Rama sleeps."),
        ("angada", "A servant may be curious."),
        ("chapala", "I stood behind him in the rain, my prince. Every one of us carries the scent of the forest. He has none. He has no scent at all."),
    ], calls="My prince. Come close, and do not look towards the kitchen.")
    L.ally("chapala")
    L.step("alike", "cooks", "No Scent of the Forest", 1, "Find the false servant", rounds=[
        {"at": [L.at(1, -3, 2), L.at(1, 2, 4), L.at(1, 3, -2)], "sign": "shy", "foes": [["scout"] + L.at(1, -5, 0)]}],
        look="runner", tint="c8b090", verb="Question him", right="You have no scent, stranger. Show me your true face.", wrong="My prince? I have served your house since I was a child!",
        intro="Three servants stand at the door. One of them does not meet your eyes.", done=("He flees", "No servant ever ran like this."))
    # over the houses by the way to the yard, down across the street, over two more, and back along the road
    path = [[2, 40]] + L.roofs((0, 47), (-1, 64), "cac", -1) + [[3, 72.5], [11, 77]] + L.roofs((17, 84.5), (13.5, 93), "ca", -1) + [[6, 98]] + L.road(6, 3)[1:]
    L.step("chase", "roofs", "The Chase", 2, "Catch the spy", at=L.at(2), kind="scout", who="The false servant", pace=5.0, blows=3, sky={"time": "night", "weather": "monsoon"},
           path=path, ambush=[[len(path) - 9, "scout"] + L.at(6, -6, 0)],
           says="You have your father's eyes, prince. He did not see me either.", away="He is gone. But he must come back to the potters' yard for what he hid there",
           done=("Lightning", "The lightning shows his shadow on the wall. It has wings."))
    L.fight("trap", "Ambush in the Yard", 4, "warrior sorcerer scout warrior", "Defeat the rakshasas", late=True, done=("They were waiting for him", "He meant to carry the secrets of Kishkindha to Lanka this very night."))
    L.fight("cornered", "Under the North Wall", 6, "scout warrior archer warrior brute", "Follow the spy to the north wall", late=True, done=("There is no way out", "He turns, and is not afraid. He looks at you with something like sorrow."))
    L.stand("shuka", 6, 0, 5)
    L.scene("name", "A Name", 6, {
        "angada": {"at": [0, 0.4], "face": [0, 4]}, "shuka": {"look": "runner", "at": [0, 3.6], "face": [0, 0]}, "chapala": {"at": [-2.0, -1.2], "face": [0, 4]}, "bird": {"look": "parrot", "at": [0, 1.3, 3.6], "face": [6, 14], "hidden": True, "clip": "flap"},
    }, [
        shot(4.5, [-1.0, 1.9, -1.9], [0.1, 1.2, 3.4], to=[-0.85, 1.8, -1.4], fov=36, speaker="angada", says=("Angada", "Shuka. The spy of Ravana."), do={"shuka": {"eyes": "angada"}, "angada": {"eyes": "shuka"}}, fx=[[0.5, "flash", 0, 0.5]]),
        shot(6.0, ["shuka", 0.95, 1.6, 2.7], ["shuka", 0, 1.56, 0], to=["shuka", 0.8, 1.6, 2.35], fov=32, speaker="shuka", says=("Shuka", "So the son of Vali knows my name. Few who hear it live to speak it."), do={"shuka": {"clip": "Idle_Talking"}}),
        shot(4.0, ["angada", -0.85, 1.5, 2.1], ["angada", 0, 1.56, 0], to=["angada", -0.7, 1.5, 1.8], fov=32, speaker="angada", says=("Angada", "You burned the grove of lamps.")),
        shot(8.0, ["shuka", -0.9, 1.55, 2.5], ["shuka", 0, 1.56, 0], to=["shuka", -0.75, 1.55, 2.15], fov=30, speaker="shuka", says=("Shuka", "I showed them where it stood. I have shown them many things, and I see every one of them when I close my eyes."), do={"shuka": {"bend": 0.12}}),
        shot(4.0, ["angada", 0.75, 1.5, 1.9], ["angada", 0, 1.56, 0], to=["angada", 0.65, 1.5, 1.7], fov=32, speaker="angada", says=("Angada", "Then why do you serve him?")),
        shot(8.5, [3.9, 1.7, 1.7], [0, 1.3, 2.0], to=[3.4, 1.65, 1.8], fov=44, speaker="shuka", says=("Shuka", "I was a man of prayer once, and the forest was glad of me. One night took that from me. Ask in the south, if you live to go there."), do={"shuka": {"bend": 0.2}}),
        shot(7.0, ["shuka", 0.8, 1.6, 2.4], ["shuka", 0, 1.56, 0], to=["shuka", 0.6, 1.6, 2.1], fov=30, speaker="shuka", says=("Shuka", "The rains are ending, son of Vali. Has your king forgotten what he swore to Rama?"), do={"shuka": {"bend": 0.0}}),
        shot(4.5, [-1.0, 1.8, -1.6], [0.1, 1.5, 3.6], till=[2.6, 4.6, 7.5], fov=40, do={"shuka": {"show": False}, "bird": {"show": True, "go": [4.5, 6.5, 12], "over": 4.2, "clip": "flap"}, "chapala": {"eyes": "bird"}}, fx=[[0.02, "flash", 0, 0.9], [0.1, "sound:thunder", -4.0, 1.0]]),
    ], turn=0, goal="Speak with the spy")
    L.leave("shuka")
    L.card("shukaname", "Who Was Shuka?", "Later tradition", "Adhyatma Ramayana, Yuddha Kanda", "In Valmiki's Ramayana, Shuka is Ravana's messenger and spy. A later book, the Adhyatma Ramayana, tells what he was before: a gentle sage in the forest, a friend of the gods. A rakshasa tricked him, a curse fell on him, and he had to live as a rakshasa himself until he met Rama.\n\nThis game follows him along that road.", "shuka", [0.72, 0.52, 0.5])
    L.ending("A Green Bird", "Where he stood there is only a green bird. It flies south, towards Lanka, through the rain.")
    L.film("ending",
           ("council", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Kishkindha Kanda 31 to 35", "The rains ended, and Sugriva had forgotten his oath. Lakshmana came through the city like fire, his bowstring sounding. Angada met him at the gate. Tara went out to that anger, and turned it aside with wise words."),
           ("kishkindha", [0.6, 0.3, 0.5], [0.5, 0.4, 0.8], "Valmiki's Ramayana, Kishkindha Kanda 37", "Then Sugriva, ashamed, sent out his call to every mountain, every forest and every shore. Let all vanaras come."))
    L.temples((0, "pillar_yali"), (1, "tank"), (2, "mandapa"), (3, "tower_c"), (4, "lamp_tower"), (5, "court_wall"), (6, "lion_seated", 1.2))
    return L


@level
def armies():
    L = Level("c1_14_armies", 14, 1, "The Gathering of the Host", [(0, 0, 7), (12, 16, 0), (6, 34, 9), (-14, 46, 8), (-8, 66, 7), (12, 78, 9), (4, 100, 10)],
              realm="hills", sky=("morning", "clear"), source="Valmiki's Ramayana, Kishkindha Kanda 37 and 39, and a side story",
              intro="Ten days ago the king sent out his call. The far tribes have not answered, and no messenger bird has returned.", goal="Find the missing tribes")
    L.rise(6, 7, 26, 8)
    for dz in (-6, -2, 2, 6, 10):  # the ravine under the old bridge
        L.d["rises"].append(L.at(3, 22, 4 + dz) + [8.5, -6.5])
    L.build("gopuram_old", 3, -12, 4, 1.2, 0.75)
    L.build("wall", 2, 11, 3, 1.4, 0.7)
    L.build("arch", 4, 0, 0, 0.2, 1.1)
    L.build("pillar_carved", 5, 9, 3, 0.5, 0.9)
    L.lamp("camp", "The Gathering Ground", 0, 5, 2)
    L.lamp("birds", "The Silent Wood", 3, 6, -4)
    L.lamp("beacon", "Below the Beacon", 5, 6, -4)
    L.d["folk"] += [{"at": L.at(0, -5, 3), "yaw": 60, "look": "runner", "tint": "c0a070"}, {"at": L.at(0, -6, -1), "yaw": 80, "look": "runner", "tint": "a88060"}, {"at": L.at(0, 4, -5), "yaw": 330, "look": "chapala", "tint": "d0b080"}]
    L.talk("count", "chapala", 0, [
        ("chapala", "The red host of Himavat has come, and the dark host of the western mountain. But the southern ridge is silent, and so are the bears."),
        ("angada", "Did our messengers reach them?"),
        ("chapala", "Not one bird has come back. Listen, my prince."),
        ("angada", "I hear nothing."),
        ("chapala", "Nor do I. When was a forest ever without birdsong?"),
    ], calls="My prince. The count is wrong.")
    L.ally("chapala")
    L.card("tribes", "An Army of Every Colour", "Valmiki's Ramayana", "Kishkindha Kanda 37 and 39", "Hanuman calls the vanaras from the whole earth: from the Himalaya and the Vindhya, from Mount Kailasa, from the hills where the sun goes down and the shores where it comes up. Valmiki counts them in millions and paints them in colours: gold, white, dark as eye-black, red as the morning.\n\nJambavan comes with his bears, and Tara's father Sushena with his own host.", "council", [0.5, 0.55, 0.7])
    L.fight("snarers", "The Snare Wood", 2, "scout scout archer warrior", "Defeat the hunters", done=("Lime on the branches, nets between the trees", "These hunters took no meat. They wanted silence."))
    L.trap("snare", 1, 0, 0, turn=0)
    L.trap("pit", 3, -5, -4, open=True)
    L.step("marks", "cages", "The Cages", 3, "Free the messenger birds", what="cage", inside=["myna", 2], by="blow", blows=2, marks=[L.at(3, -4, 2), L.at(3, 3, 5), L.at(3, 5, -2), L.at(3, -2, -5)], guards=L.foes(3, "warrior brute scout archer", 6),
           clear=[L.at(3) + [9.5]], intro="Forty cages. On the foot of every bird, a king's message that never arrived.", done=("They rise", "A thousand wings beat at once, and the wind that lifts them turns and comes back to you."))
    L.step("gift", "wind", "The Wind", 3, "Step into the wind", area=L.at(3, 0, 4) + [5], gives="vayu", says="You have opened my roads, son of Vali. Now they are open to you. I am the breath of all that lives. Ride upon me.",
           done=("Vayu's wind", "The lord of breath. In the air he carries you. On the ground he clears your way."))
    L.step("span", "gap", "The Old Bridge", 3, "Cross the broken bridge", at=L.at(3, 10, 4), yaw=90, decks=[5, 5], gaps=[7.6], high=1.7, main=True,
           intro="The people who built it are forgotten. The slabs have fallen, and only the wind still crosses.", done=("The wind has carried you", "What no leap can cross, a breath can."))
    L.stand("hanuman", 4, 3, 3)
    L.bark("hanuman", "That is my father's voice. He has chosen well.")
    L.card("vayuson", "Son of the Wind", "Valmiki's Ramayana", "Kishkindha Kanda 66", "Hanuman's mother was Anjana. The Wind saw her on a mountain top, and Hanuman was born with his father's speed and strength. As a small child he saw the rising sun, thought that it was a fruit, and jumped for it.\n\nHe has forgotten how strong he is. Jambavan will remind him, soon.", "hanuman", [0.5, 0.5, 0.6])
    L.escort("bears", "The Old Bear", 4, 6, "Lead Jambavan and his bears to the camp", "jambavan", hp=260, waves=[(0.3, 5, "warrior archer scout"), (0.7, 6, "brute warrior scout")],
             asks="You are Vali's son. I knew your father, and his father. Go before us, child. My people are weary, and the enemy is in these woods.", thanks="I saw this hill when the world was young. Let our fire burn here.", danger="They come. Stand firm, my children!", begin="",
             done=("The king of the bears has come", "Jambavan walked the earth when the gods churned the ocean. He has come to serve Rama."))
    L.step("carry", "beacon_fire", "The Signal Fire", 6, "Light the beacon before the flame dies", items=[L.at(5, 5, 2)], to=[L.at(6, 0, 4) + [0]], what="flame", name="Flame", makes="fire", fades=40.0, pace=0.85, sky={"time": "dusk", "weather": "clear"},
           intro="One fire on this hill will call every tribe that has not yet come.", done=("The beacon burns", "A fire answers from the next hill, and another beyond it, until the whole night is burning."))
    L.stand("jambavan", 6, 3, -2)
    L.talk("answer", "hanuman", 6, [
        ("hanuman", "Look out from the hill, son of Vali. They have seen it."),
        ("angada", "They come at Sugriva's command."),
        ("hanuman", "They come because the son of Vali set the messengers free. That word will travel before them."),
    ], dx=-3, dz=-2, title="Fires on Every Hill")
    L.ending("Fires on Every Hill", "By morning the vanaras cover the valley like a sea. No one living has seen such a host. They have come for Rama, and for Sita.")
    host = {}  # rows of vanaras and bears, tribe beside tribe, all looking to the hill
    tints = ["c08a50", "e0b070", "8a5a3a", "d8c8a8", "6a4a34", "b8703c"]
    for k in range(22):
        row, col = k // 6, k % 6
        look = "jambavan" if k in (3, 9, 16) else ("chapala" if k % 5 == 2 else "runner")
        host["h%d" % k] = {"look": look, "tint": tints[(k * 5 + row) % 6], "at": [(col - 2.5) * 1.9 + (0.8 if row % 2 else 0) + ((k * 7) % 5 - 2) * 0.14, 6.6 + row * 2.1 + ((k * 3) % 4) * 0.16], "face": [0, -6]}
    L.epilogue(6, {
        "angada": {"at": [0, 0], "face": [0, 20]}, "hanuman": {"at": [-1.7, -0.5], "face": [0, 20]}, "jambavan": {"at": [2.0, -0.6], "face": [0, 20]}, "sugriva": {"at": [-60, -60], "face": [0, 20]}, **host,
    }, [
        shot(9.0, [1.5, 2.3, -4.6], [0.1, 2.1, 9], to=[1.1, 2.5, -4.0], till=[0.1, 3.0, 9], fov=44, sky=["night", "clear"], do={**{h: {"show": False} for h in host}, "angada": {"clip": "Idle"}},
             fx=[[1.6, "hills", [0, 0, 0], 14, 5.5], [1.8, "sound:conch", -12.0, 0.8], [5.0, "sound:conch", -18.0, 0.7]], says=("", "A fire answered from the next hill, and another beyond it, until the whole night was burning.")),
        shot(6.0, ["angada", 0.9, 1.5, 1.8], ["angada", 0, 1.5, 0], to=["angada", 0.7, 1.5, 1.5], fov=36, speaker="hanuman", do={"hanuman": {"eyes": "angada"}}, says=("Hanuman", "Each of those fires is a people on its way to us.")),
        shot(9.0, [-3.4, 1.7, 3.6], [0.4, 1.0, 9.5], to=[-5.2, 4.6, 0.8], till=[0.4, 0.6, 11], fov=50, sky=["morning", "clear"], do={**{h: {"show": True, "eyes": "angada"} for h in host}},
             fx=[[1.0, "sound:conch", -5.0, 1.0], [2.2, "sound:drum", -8.0, 0.9]], says=("", "By morning they covered the valley like a sea. No one living has seen such a host.")),
    ], turn=180)
    L.temples((2, "terrace_ruin"), (3, "well"), (5, "hill_shrine"), (6, "lamp_tower"), (4, "rock_peak"), (1, "hero_stone"))
    return L


@level
def valley():
    L = Level("c1_15_valley", 15, 1, "The Smoke Captain", [(0, 0, 7), (-12, 18, 6), (-2, 36, 7), (6, 96, 7), (0, 116, 8), (-16, 128, 6), (-12, 154, 13)],
              realm="hills", sky=("evening", "clouds"), source="Side story", gift="vayu",
              intro="Vikata, the Smoke Captain, holds the old temple in the valley. The elders are watching to see who will go down.", goal="Defeat Vikata, the Smoke Captain")
    L.build("gopuram_old", 3, 12, 5, -0.9, 0.8)
    L.build("arch", 5, 1, 9, -0.1, 1.3)
    L.build("wall", 2, -10, 3, 0.4, 0.7)
    for q in [(4, -8, 4), (4, 9, -3), (5, -7, 2)]:
        L.build("pillar_carved", *q, 0.5, 0.85)
    L.d["burnt"] = [L.at(4) + [9], L.at(5) + [8]]
    L.d["burning"] = [L.at(4, -9, 9), L.at(5, 9, 0)]
    L.lamp("rim", "The Valley Rim", 0, 5, 2)
    L.lamp("steps", "The Broken Steps", 3, 5, -5)
    L.lamp("smoke", "The Temple Gate", 5, 5, -2)
    L.talk("elders", "elder", 0, [
        ("elder", "Vikata has killed nine of our people, and sits in our temple. Your father would already have gone down there."),
        ("angada", "My father is dead, elder. I am here. Vikata escaped me once, at the old gate. He will not do so twice."),
        ("elder", "We do not doubt your courage. But the host marches in three days, and it will follow only one whom it trusts. Who shall lead it, son of Vali?"),
        ("?", [["I will go down. You shall judge what you see.", "elder", "Then go, and may Indra guard his grandson. We shall watch."], ["I ask for nothing until Vikata has fallen.", "elder", "That is well said. Those are the words of a leader, and not of a boy."]]),
    ], calls="Son of Vali. The elders would speak with you.", others=[("chapala", -2.5, 2)])
    L.leave("chapala")
    L.hazard("rocks", 1, 10, 1.6, 12, when=["done:t_elders", "!done:slide"])
    L.step("reach", "slide", "The Broken Hillside", 2, "Find a way down the hillside", done=("The hill has fallen away behind you", "There is no road back. There is only the temple, and the one who holds it."))
    L.trap("pit", 2, -3, 3, open=False)
    L.trap("rocks", 3, -4, 3, turn=40, peg=L.at(3, -3.5, -2))
    L.trap("snare", 4, 0, -5, turn=20)
    L.trap("fire", 4, 5, 6, to=L.at(4, -4, 7))
    L.span("bridge", "The Valley Bridge", 2, 3, decks=(5, 4, 9), gaps=(7.6, 7.9), wide=4.6, keeps=["warrior", "archer", "warrior"],
           intro="The road to the temple crossed this valley once. Vikata's men wait on the far end, close to the edge.", done=("The bridge is yours", "The wind took them. It bore you."))
    L.fight("steps_f", "The Broken Steps", 3, "warrior archer warrior scout", "Blow the rakshasas off the steps", done=("The steps are yours", "Below, Vikata has heard the wind. He is calling his guard together."))
    L.fight("court", "The Burned Court", 4, "brute warrior sorcerer archer warrior", "Defeat Vikata's guard", sky={"time": "dusk", "weather": "clouds"}, done=("His guard has fallen", "A green bird watches from the broken wall. Then the smoke begins to rise."))
    L.boss("vikata2", 6, "Defeat Vikata", lamp="smoke", ring=14.6)
    L.card("smokecaptain", "Smoke and Wind", "Side story", "An invention of this game", "Vikata is a common name for rakshasas in the Ramayana; it means huge or ugly. The Smoke Captain is ours.\n\nShape-changing is not. Valmiki's rakshasas often fight unseen, take other forms or fill the air with darkness, and someone must see through the deception before they can be fought.", "ravana", [0.5, 0.4, 0.7], when=["stage:won"])
    L.ending("The Road South Is Open", "The elders do not speak when he comes back up the hill. One after another, they rise to their feet, and bow.")
    L.temples((1, "shrine_carved"), (2, "court_wall_broken"), (3, "narasimha", 1.2), (4, "mandapa_ruin"), (5, "terrace_ruin"))
    return L


@level
def directions():
    L = Level("c1_16_directions", 16, 1, "The Ring of Rama", [(0, 0, 10), (14, 16, 7), (0, 32, 9), (-18, 44, 7), (-4, 62, 8), (14, 74, 8), (2, 94, 10)],
              realm="garden", sky=("morning", "clear"), source="Valmiki's Ramayana, Kishkindha Kanda 40 to 44",
              intro="Four armies, and four roads. One month to find Sita.", goal="Choose your companions")
    L.build("hall", 0, 0, -16, 0.0, 0.9)
    L.build("gopuram", 6, 0, 15, 3.14, 0.85)
    L.build("hut", 1, 10, 0, -1.4, 0.95)
    L.build("hut", 3, -10, 2, 1.5, 0.95)
    L.build("hut", 5, 11, 4, -1.6, 0.95)
    L.build("nandi", 2, -8, 6, 0.8, 0.9)
    L.lamp("court", "The King's Court", 0, 8, 3)
    L.lamp("camp", "The Camp of the Four Armies", 4, 6, -4)
    L.folk(1, "runner:c0a070 runner:a88060 runner:d8b080 chapala:c09868", 6.0)
    L.folk(3, "runner:b07850 runner:d8c8a0 jambavan:a08070", 6.0)
    L.folk(5, "runner:806050 runner:c8a878 chapala:e0c090 runner:a07048", 6.5)
    L.talk("ring", "sugriva", 0, [
        ("sugriva", "Vinata shall search the east, Sushena the west, and Shatabali the north. The south, where Ravana was seen, I give to Angada."),
        ("angada", "You give the south to me, my king?"),
        ("sugriva", "To you, and to companions whom you shall choose yourself. The best will not come for the asking. Win them."),
        ("sugriva", "Then search every cave, every river and every peak. You have one month. Whoever returns later returns to his death."),
        ("sugriva", "Hanuman, you will go with him. Neither earth nor sea nor sky can hold you back. If any one of us is to find her, it is you."),
        ("hanuman", "I shall go where the prince leads, my king."),
        ("angada", "..."),
        ("?", [["Bow, and say nothing.", "rama", "You have a question, Angada. Ask it without fear."], ["My lord, why not the one who leads?", "rama", "You will bring them there, and you will bring them home. It is he who will stand before her. Both are needed. I trust you with all of their lives."]]),
        ("angada", "I shall search the south to the end of the earth, my lord."),
    ], calls="Crown prince, come forward.", others=[("rama", -2, 3.2), ("lakshmana", -4, 2.6), ("hanuman", -4.5, 0)], dx=0.6, dz=3.6)
    L.card("ring", "The Ring", "Valmiki's Ramayana", "Kishkindha Kanda 44", "Sugriva describes the whole world to his searchers, land by land. Then he speaks to Hanuman alone, because he trusts him most. Rama sees it, and gives Hanuman a ring with his own name on it, as a sign for Sita.\n\nThe leader of that party was Angada. What he thought at that moment the poem does not say.", "hanuman", [0.45, 0.5, 0.5], when=["stage:won"])
    L.stand("nila", 1, 2, 3)
    L.step("marks", "race", "A Race with Nila", 1, "Race Nila around the camp", what="garland", secs=34, rival={"name": "Nila", "look": "chapala", "tint": "e8703c"}, begin="Race Nila",
           marks=[L.at(2, 6, -5), L.at(2, 0, 3), L.at(3, 6, 0), L.at(3, 0, 5), L.at(4, -4, 0), L.at(4, 4, 4), L.at(5, -4, -3), L.at(2, 8, 2)],
           intro="Nila, son of the god of fire, follows no one who cannot outrun him.", done=("Nila joins you", "\"Son of Vali, you run like the wind. The commander of the vanguard will follow you.\""))
    L.leave("nila")
    L.talk("jam", "jambavan", 3, [
        ("jambavan", "Sit beside me, child. You are deep in the desert. Your people are dying of thirst, and there is one cup of water. To whom do you give it?"),
        ("?", [["To the youngest.", "jambavan", "A kind heart gives that answer. But the scout falls before the next spring, and all of them die, the youngest too."],
               ["To the scout who can find more.", "jambavan", "A hard answer, and a right one. A leader must sometimes give it. I shall go south with you."],
               ["To the leader. All depend on him.", "jambavan", "So your father would have answered. A leader drinks last, child. I shall go with you, until you know it."]]),
        ("jambavan", "One month is too short, and Sugriva knows it. The day will come when you must choose between his command and his purpose. Remember this shade."),
    ], title="The Old Bear's Question", calls="Son of Vali. Sit with me in the shade.")
    L.step("fight", "bout", "A Friendly Bout", 5, "Win a bout with Mainda and Dvivida", late=True, guards=[{"kind": "sparrer", "at": L.at(5, -3, 3), "look": {"poly": "mainda", "name": "Mainda", "tall": 1.86}}, {"kind": "sparrer", "at": L.at(5, 3, 3), "look": {"poly": "dvivida", "name": "Dvivida", "tall": 1.86, "friend": ["Ha! Well struck", "Brother, he hits like Vali"]}}], clear=[L.at(5) + [9]],
           intro="Sons of the Ashvins, the divine physicians. They have never been defeated while they stood together.", done=("Mainda and Dvivida join you", "\"We bow to no one but heaven,\" they say. \"But we will follow you.\""))
    L.stand("chapala", 6, 3, 1)
    L.stand("laghu", 6, -3, 1)
    L.step("marks", "packs", "Packs for the Road", 4, "Gather the supplies", what="sack", hold=0.5, verb="Take it", marks=[L.at(4, -4, 3), L.at(4, 4, 4), L.at(4, 0, -5), L.at(5, 5, -5)], done=("Everything is ready", "Rope, food for a month, and a drum for the day of victory."))
    L.talk("go", "chapala", 6, [
        ("chapala", "They are ready, my prince. Nila, the twins, Gandhamadana, Jambavan of the bears, and Hanuman."),
        ("laghu", "And Laghu, my prince. I saw her carried away. Let me help to find her."),
        ("chapala", "He has not slept since that day. I could not refuse him."),
        ("angada", "Then come, all of you. We go south, and we do not come back without Sita."),
    ], title="The South Road", dx=3, dz=1)
    L.ending("Four Roads", "Four armies leave Kishkindha by four roads, and the earth trembles beneath them. The one that goes south will not come back within the month.", kicker="End of Chapter One")
    L.film("ending",
           ("council", [0.5, 0.55, 0.6], [0.5, 0.45, 0.95], "Valmiki's Ramayana, Kishkindha Kanda 45 to 47", "East, west and north they searched, mountain by mountain, until the month was gone. Three armies came home, and no one had seen Sita. The fourth did not come home."),
           ("hanuman", [0.5, 0.5, 0.5], [0.5, 0.5, 0.9], "Valmiki's Ramayana, Kishkindha Kanda 48", "It had gone south through the Vindhya mountains, and into a forest where nothing lived."))
    L.temples((0, "lion_seated", 1.2), (1, "tower_a"), (2, "mandapa"), (3, "tower_b"), (4, "tank"), (5, "lamp_tower"))
    moments.ring(lambda cast, shots, **k: L.epilogue(6, cast, shots, **k))
    return L

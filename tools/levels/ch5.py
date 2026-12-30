"""Chapter 5, The War of Lanka: the last offer of peace, and the war that follows its refusal."""
import math

from kit import level, shot, Level, LANKA, CITY
import moments

ARMY = "runner:c0a070 jambavan:c8a080 chapala:e8703c runner:f0d890 runner:b8a0c8 runner"
FIELD = dict(realm="field")


def gate(L, i, dz=17, size=1.0):
    """The southern gate of Lanka behind station i."""
    L.build("lanka_gate", i, 0, dz, 3.14 if dz > 0 else 0.0, size)
    for x in (-13.6, 13.6, 23.4, -23.4) if size == 1.0 else [q * side for q in (13.6, 23.4, 33.2, 43.0, 52.8) for side in (-1, 1)]:
        L.build("lanka_wall", i, round(x * size, 1), dz, 3.14 if dz > 0 else 0.0, size)


@level
def court():
    L = Level("c5_65_court", 65, 5, "Ravana's Court", [(0, 0, 7), (2, 20, 6), (-6, 38, 8), (0, 62, 11)], realm="lanka", sky=("night", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 41, and the Ramcharitmanas (the foot)", intro="Before the first arrow flies, the law of kings asks for one last offer of peace. Rama has chosen who will carry it.", goal="Carry Rama's message to Ravana")
    L.film("opening",
           ("council", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 41", "The vanaras stood at the four gates of Lanka. But Rama remembered the duty of a king: before war, one last offer of peace. \"Go, son of Vali,\" he said. \"Leap their walls, stand before Ravana, and give him my words without fear.\""))
    gate(L, 0, -13)
    L.build("lanka_hall", 3, 0, 24, 3.14, 1.4)
    for q in [(1, -6, 2), (1, 6, 2), (2, -8, 3), (2, 8, 3)]:
        L.build("pillar_carved", *q, 0.0, 1.0)
    L.lamp("gate", "Inside the Southern Gate", 0, 5, 1)
    L.lamp("steps", "The Steps of the Hall", 2, 5, -4)
    L.step("reach", "way1", "The Street of Lamps", 1, "Walk through the city of your enemy", done=("The City of Ravana", "White towers, golden doors, lamps in every window. Ten thousand rakshasas look down at one enemy, and no one speaks."))
    L.fight("prince", "A Son of Ravana", 2, "brute", "Defeat the prince who bars your way", done=("The way is open", "He laid hands on an envoy. No one else in the street asks Angada his business."))
    L.folk(1, "rakshasa general rakshasa rakshasa", 5.6, turn=20, arc=300)
    L.d["halls"] = [{"at": L.at(3), "deep": 12.5, "wide": 8.6, "cloth": "7a0c10", "stone": "5a332a"}]
    L.d["trail"].append([0, 50, 0, 76, 12])
    L.keep.append([0, 62, 17])
    L.stand("ravana", 3, 0, 9.55, face=L.at(3), sits=0.98)
    L.folk(3, "general rakshasa general rakshasa rakshasa general rakshasa", 7.6, turn=20, arc=160)
    L.talk("message", "ravana", 3, [
        ["angada", "Ravana, king of Lanka. I am Angada, son of Vali. I stand before you as the voice of Rama.", "wide"],
        ["ravana", "Vali. I knew a king of that name. We swore friendship, he and I, with the sacred fire as witness. Tell me, is he well?"],
        ["angada", "Ask him yourself. In a few days you will stand where he stands."],
        ["ravana", "Then he is dead. And his own son carries messages for the man who killed him. Where is your grief, boy? Where is your shame?"],
        ["angada", "My father died with Rama's hand on his brow and mine in his own. My grief I will carry. You will hear the message."],
        ["angada", "Thus says Rama: The sages you murdered, the kings you robbed, the women you dragged from their homes, all their tears have ripened. I stand at your gate, and I hold the rod of justice.", "wide"],
        ["angada", "Give back Sita, and ask for mercy. If you will not, come out and fight. I shall leave no rakshasa on this earth who stands with you, and Vibhishana shall rule in Lanka."],
        ["ravana", "I tore up Kailasa with these arms while Shiva sat upon it. The gods hide when I ride out. And you would frighten me with a man who sleeps on grass?"],
        ["?", [["My father carried you under his arm across four oceans.", "ravana", "Be silent."], ["One vanara came here alone, and your city burned.", "ravana", "One. And I shall not be merciful to the second."], ["Ten months she has refused you. Which of you is afraid?", "ravana", "Take care, child. You speak to your death."]]],
        ["ravana", "You are Vali's blood. Kishkindha is yours, and a thief sits on your throne. Stand with me, and I will give you an army to take it back."],
        ["angada", "I have a king, and I have a lord. There is nothing in Lanka that I want, Ravana, except the freedom of Sita."],
        ["angada", "Hear me, all of you! Here I set my foot, in the middle of your hall. If any warrior of Lanka can move it, Rama will turn back, and Sita is lost to us. This I stake.", "wide"],
        ["ravana", "You have heard him. Take him by the foot, and throw him to the ground."]], place=False, near=9.2, mark=[0, 64], title="Rama's Message", goal="Stand before Ravana", calls="Let him come. Let me see what Rama sends me.")
    L.card("message", "The Last Envoy", "Valmiki's Ramayana", "Yuddha Kanda 41", "Rama sends Angada over the wall of Lanka with a final message: give back Sita or fight. Angada stands before Ravana, blazing like a fire, names himself and gives the message word for word. Ravana, furious, tells his men to seize him.\n\nThe words about Vali come from the Ramcharitmanas, where Ravana asks after his old friend, and Angada answers that he may soon ask him in person.", "ravana", [0.45, 0.4, 0.5])
    L.step("foot", "foot", "The Foot of Angada", 3, "Let no one move your foot", begin="Set your foot down", lost="Your foot has been moved. Set it down again", rounds=[
        {"who": "Two guards of the hall", "kinds": ["warrior", "warrior"], "says": "It is one foot, my king. It will not take long.", "heaves": [[1.0, 0.9], [0.9, 1.1]], "fails": "They have fallen. The foot has not moved"},
        {"who": "Prahasta, commander of the armies", "kinds": ["brute"], "says": "I have broken the gates of heaven. Stand back.", "heaves": [[1.1, 1.4], [0.7, 0.0], [0.6, 1.3]], "fails": "Prahasta cannot meet his king's eyes"},
        {"who": "The champions of Lanka", "kinds": ["warrior", "brute", "warrior"], "says": "Together! Every arm you have!", "heaves": [[0.9, 1.6], [0.5, 0.8], [1.1, 1.5]], "fails": "Three champions lie on the floor of the hall"},
        {"who": "Indrajit, son of Ravana", "kinds": ["indrajit"], "says": "I bound Indra himself in chains. This will be moved.", "heaves": [[1.3, 1.6], [0.5, 0.0], [0.4, 1.1], [1.2, 0.0], [0.5, 1.8]], "fails": "Indrajit lets go. In all the hall there is no sound"}])
    L.stand("ravana", 3, 0, 2.5, face=L.at(3), walks=True)
    L.talk("feet", "ravana", 3, [
        ("ravana", "I have lifted the mountain of Shiva. I will lift this.", "wide"),
        ("angada", "Do not bend to my feet, Ravana. They cannot save you."),
        ("angada", "Go and hold the feet of Rama. He has never turned away one who came to him for shelter. He would not turn away even you."),
        ("ravana", "..."),
        ("ravana", "There will be no peace. Seize him. Send him back to his master in pieces.")], place=False, title="The King Comes Down", goal="Wait for Ravana", calls="Enough. Stand aside.")
    L.card("foot", "The Foot That No One Could Move", "Later tradition", "Ramcharitmanas, Lanka Kanda 34 and 35", "Valmiki does not have this scene. It comes from Tulsidas, who wrote the Ramcharitmanas in the sixteenth century, and it is the best known story about Angada. He sets his foot down in Ravana's court and stakes Sita on it. Indrajit and all the champions try and fail. When Ravana himself rises, Angada tells him to clasp Rama's feet instead, and Ravana turns back, ashamed.\n\nTo this day, people in India say \"Angad's foot\" for something that cannot be moved.", "ravana", [0.4, 0.5, 0.4])
    L.step("seized", "seize", "Four Against One", 3, "Let them seize you", hint="Leap, with all four of them")
    L.film("ending",
           ("angada", [0.5, 0.5, 0.9], [0.5, 0.4, 0.6], "Valmiki's Ramayana, Yuddha Kanda 41", "He rose with four rakshasas hanging from his arms, and shook them off, and they fell before their king. Then he stood upon the roof of Ravana's palace, with all Lanka below him."),
           ("angada", [0.5, 0.4, 0.6], [0.45, 0.35, 0.5], "Valmiki's Ramayana, Yuddha Kanda 41", "\"I am Angada!\" he cried, and all of Lanka heard him. The last offer of peace had been made, and it had been refused. Now there would be war."))
    L.ending("The Last Offer", "It had been made, and refused. Now there would be war.")
    L.temples((1, "palace_tower"), (1, "lion_guard"), (2, "lanka_tower"), (2, "guardian", 1.3), (3, "lanka_tower"), (0, "naga"))
    L.city()
    L.street(0, 3, half=5.7, style="lanka", rows=1, people="rakshasa general rakshasa rakshasa".split())
    return L


@level
def roof():
    L = Level("c5_66_roof", 66, 5, "Escape from Ravana's Palace", [(0, 0, 8), (12, 18, 7), (-2, 34, 8), (-14, 50, 7), (2, 66, 8), (-4, 90, 9)], realm="lanka", sky=("night", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 41", intro="He stands upon the roof of Ravana's own palace, and every sword in Lanka is coming for him.", goal="Break through, and return to Rama")
    for q in [(0, 11, 5, -1.6), (1, -12, 2, 1.4), (2, 13, 4, -1.4), (4, 13, 2, -1.6)]:
        L.build("lanka_hall", *q, 0.9)
    L.build("lanka_gate", 5, 0, 17, 3.14, 1.0)
    for q in [(1, 6, 4), (2, -7, 4), (3, 7, 3), (4, -8, 0)]:
        L.build("pillar_carved", *q, 0.0, 1.0)
    L.lamp("palace", "The Palace Yard", 0, 5, -3)
    L.lamp("garden", "The Garden Wall", 3, 5, -4)
    L.step("marks", "peak", "The Peak of the Palace", 0, "Break the peak of the palace", what="stone", by="blow", blows=4, marks=[L.at(0, 0, 4)], intro="Ravana would not hear the message. Angada will leave him a sign that he cannot forget.", done=("The peak of the palace falls", "It breaks like a mountain struck by the thunderbolt. Ravana sees it, and in it he sees his own end."))
    L.card("peak", "The Roof of the Palace", "Valmiki's Ramayana", "Yuddha Kanda 41", "Four rakshasas seize Angada, and he lets them. Then he leaps to the top of the palace with all of them hanging on his arms, and the speed of it shakes them off. He stamps on the high peak of the roof, and it breaks and falls while Ravana looks on.\n\nAngada calls out his own name and flies back to Rama. The poem says that Ravana was very angry, and also that he saw his own end in it.", "angada", [0.5, 0.4, 0.5])
    L.fight("yard", "Every Lamp Is Lit", 1, "warrior scout archer warrior", "Fight through the palace yard", done=("Bells", "Every bell in Lanka is sounding. The whole city has risen against one."))
    L.step("marks", "roofs", "Over the Roofs", 2, "Reach the wall before they close in", what="garland", secs=36, begin="Run", marks=[L.at(2, 3, 4), L.at(2, -4, 6), L.at(3, 3, -3), L.at(3, -2, 3), L.at(3, 4, 6), L.at(4, -4, -4), L.at(4, 0, 2)], late="Cut off. Back over the garden wall", guards=[], intro="The streets are closed. The roofs are still open.", done=("They could not hold you", "Behind you the streets are filling with torches."))
    L.fight("elite", "Prahasta's Own", 4, "brute warrior sorcerer archer warrior scout", "Defeat Prahasta's guard", done=("One gate remains", "Beyond it lie the fires of Rama's host."))
    L.step("stand", "gate_hold", "Unmoving", 5, "Stand firm until the gate is open", tries=5, quick=1.15, begin="Turn, and stand", who=[["Gate captain", "brute", "Now! All together! Throw him down!"], ["Lancer", "warrior", "For Ravana!"]], intro="The great gate opens slowly. Until it stands open, someone must hold back the whole guard.", done=("The gate is open", "They broke upon you like waves upon a rock. What the hall of Ravana learned, his gate has learned."))
    L.stand("sugriva", 5, 2, 4)
    L.talk("home", "sugriva", 5, [
        ("sugriva", "You are alive. The gods be thanked. What was his answer?"),
        ("angada", "War."),
        ("sugriva", "And he let you come away?"),
        ("angada", "He offered me an army, and your throne, uncle, if I would avenge my father on you."),
        ("sugriva", "...And?"),
        ("angada", "I told him that I have a king."),
        ("sugriva", "(Sugriva cannot speak. He takes Vali's son in his arms, and holds him, before the whole host.)"),
    ], place=False, title="What Ravana Offered", calls="Angada! My son! Are you wounded?")
    L.ending("One Against Lanka", "He broke the peak of the palace, and no one could hold him. At dawn the gates of Lanka will open.")
    L.temples((1, "palace_tower"), (2, "naga"), (3, "lanka_temple", 0.8), (4, "palace_tower"), (0, "lion_guard"))
    L.city()
    L.street(0, 5, half=5.7, style="lanka")
    return L


@level
def firstday():
    L = Level("c5_67_firstday", 67, 5, "The Gates of Lanka Open", [(0, 0, 9), (4, 24, 10), (-4, 48, 10), (0, 76, 13)], realm="field", sky=("morning", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 43 and 44", intro="The four gates of Lanka open, and the armies of the night come out. The earth shakes beneath their feet.", goal="Hold the southern gate")
    gate(L, 3, 26)
    # the wall of Lanka runs along the whole field: he fights under it from the first step
    line, foot = [(10.0, -14), (11.0, 2), (15.0, 24), (9.0, 46), (18.5, 62), (18.5, 98)], []
    for a, b in zip(line, line[1:]):
        n = math.hypot(b[0] - a[0], b[1] - a[1])
        u, many = ((b[0] - a[0]) / n, (b[1] - a[1]) / n), max(1, round(n / 9.6))
        yaw = math.atan2(-u[1], u[0])
        L.d["buildings"].append(["lanka_tower", round(a[0] + 3.2, 1), a[1], -1.57, 0.8])
        for k in range(many):
            x, z = a[0] + u[0] * n * (k + 0.5) / many, a[1] + u[1] * n * (k + 0.5) / many
            L.d["buildings"].append(["lanka_wall", round(x, 1), round(z, 1), round(yaw, 2), 1.0])
            L.keep.append([x, z, 5.0])
            L.meadows.append([round(x - 6, 1), round(z, 1), 5.5])
            foot.append((x - u[1] * 1.9, z + u[0] * 1.9, math.degrees(yaw)))
    L.d["litter"] = [["siege_ladder" + ("_broken" if n % 3 == 1 else ""), round(x, 1), round(z + 2.0 * (n % 3 - 1), 1), round(turn + 180 + 7 * (n % 3 - 1))] for n, (x, z, turn) in enumerate(foot[:-2])]
    L.d["litter"] += [["fire", round(x - 1.6, 1), round(z - 3.6, 1), 0] for x, z, _ in foot[1:-2:2]] + [["wreck", 6, 11, 40], ["chariot", 9, 33, 200], ["wreck", 11, 57, 110]]
    L.d["land"] = {"middle": [-4.0, 43.0], "half": [40.0, 74.0]}
    L.lamp("camp", "The Southern Camp", 0, 6, 1)
    L.lamp("middle", "The Middle of the Field", 2, 6, -4)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.talk("orders", "nila", 0, [
        ("nila", "This is Rama's command: let no vanara take the form of a man in battle. So each of us will know his friends."),
        ("laghu", "I have waited for this day since the grove of lamps. Where shall I stand, my prince?"),
        ("angada", "On the left, Laghu, among the rocks, with the slingers. While you hold, no one can come round us. When I raise the cry, answer it."),
        ("laghu", "What cry, my prince?"),
        ("angada", "Victory to Rama."),
    ], calls="My prince! They are opening the gate!", others=[("laghu", -2.2, 2.2)])
    L.leave("nila", "laghu")
    L.step("line", "push", "The Southern Line", 1, "Push the enemy line back to the gate", **{"from": L.at(0, 0, 6), "to": L.at(2, 0, 2)}, wide=13, kinds=["warrior", "warrior", "scout", "archer"], most=4, need=12, done=("They give ground", "For a thousand years no enemy has driven the host of Lanka back towards its own walls."))
    L.remedy("healer", "Sushena on the Field", 1, "Help the healer", makes="balm", dx=-5, dz=0, hurt=((-7.5, 3, 60), (-4, 4.5, 170), (-8, -3, 40), (-3.5, -4, 330)), plants=(("k_banyan", -21, 10, 9.0), ("k_banana", -16, -9, 2.6)),
             says="Look at them, child. Four, and it is not yet noon. I need the milk of the banyan, and a broad leaf to spread it on.",
             learns="The sap closes what iron has opened. Keep some with you: it heals slowly, but it goes on healing while you fight.",
             thanks="They will stand in the line again before evening. Now go and make fewer of them for me.", intro="Sushena, the physician of the host, kneels between the fallen.", done=("Four more shields in the line", "He closes his satchel, and is already looking for the next one."))
    L.card("firstnight", "The Night Battle", "Valmiki's Ramayana", "Yuddha Kanda 43 and 44", "The first day of the war ends in single combats, and Angada's is with Indrajit, Ravana's son. The fighting goes on into the night, when nobody can tell friend from enemy in the dust.\n\nAngada kills Indrajit's horses and driver and smashes his chariot. The gods and sages praise him for it. Indrajit, ashamed and furious, makes himself invisible.", "angada", [0.5, 0.5, 0.6])
    L.step("marks", "drums", "The War Drums", 2, "Break the war drums", what="drum", by="blow", blows=2, marks=[L.at(2, -5, 2), L.at(2, 5, 3), L.at(2, 0, 6)], guards=L.foes(2, "warrior brute archer scout", 7), intro="The ranks of Lanka march to these drums. Silence them.", done=("The drums are silent", "Without them, the ranks of Lanka lose their step and begin to waver."))
    L.boss("indrajit", 3, "Destroy Indrajit's chariot", lamp="middle", ring=14.5)
    L.ending("He Is Not Defeated", "Indrajit stands in the wreck of his chariot and looks at Angada. Then no one is standing there. His laughter is still in the air.")
    L.temples((0, "tower_c"), (1, "hero_stone"), (3, "guardian", 1.3))
    return L


@level
def serpents():
    L = Level("c5_68_serpents", 68, 5, "Bound by Serpents", [(0, 0, 9), (12, 18, 7), (2, 36, 8), (-14, 48, 7), (-4, 64, 8)], realm="field", sky=("night", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 45 to 49, and a side story", intro="Arrows fall from an empty sky, and every arrow becomes a serpent.", goal="Protect Rama and Lakshmana")
    L.rise(4, 7, 26, 7)
    L.lamp("ring", "The Ring", 0, 6, 1)
    L.lamp("cliff", "Under the Nest", 3, 5, -4)
    L.d["folk"] += [{"at": L.at(0, -1.2, 3), "yaw": 90, "look": "prince", "tint": "7f93a8", "lies": True, "bound": True}, {"at": L.at(0, 1.4, 3.6), "yaw": 100, "look": "prince", "who": "lakshmana", "lies": True, "bound": True}]
    L.folk(0, "runner:c0a070 king:f2d2a4 jambavan@jambavan runner:e0dcd0 chapala", 6.6, turn=120, arc=250, clip="Idle_Hurt")
    L.talk("bound", "vibhishana", 0, [
        ("vibhishana", "They breathe. Do not touch the arrows. They are living serpents, and each one has drunk of death."),
        ("angada", "Rama sent ten of us into the sky to find the archer. I was the first of them. I found only darkness and laughter."),
        ("vibhishana", "No one finds my nephew when he does not wish it. Do not grieve yet, prince. While breath is in them there is hope. Until they rise, someone must stand above them."),
        ("?", [["Then we shall stand.", "vibhishana", "So Vali's son should answer."], ["And if they do not wake?", "vibhishana", "Then we shall die here, round them, and Lanka shall count what it cost."]]),
    ], calls="Angada! Come quickly! They have fallen!")
    L.card("nagapasha", "The Serpent Arrows", "Valmiki's Ramayana", "Yuddha Kanda 44 to 46", "Invisible, Indrajit shoots Rama and Lakshmana with arrows that become serpents and bind them from head to foot. Rama had sent ten leaders of the vanaras up to search the sky for him, Angada among them, but in that darkness they found nobody.\n\nThe brothers lie bound on the field. The whole army weeps, and Indrajit goes home to tell his father that the war is won.", "search", [0.5, 0.6, 0.6])
    L.step("defend", "ring1", "The Ring", 0, "Protect Rama and Lakshmana", at=L.at(0, 0, 3.2), what="hut", name="Rama and Lakshmana", hp=360, every=20, begin="Take your place in the ring",
           waves=[L.wave(0, "scout warrior ghoul ghoul", 8.6, 20), L.wave(0, "archer warrior brute scout", 8.6, 70), L.wave(0, "sorcerer ghoul ghoul warrior warrior", 8.6, 0)], lost="They have broken the ring. You throw them back. Again",
           done=("A silence", "In it there is a small, high cry from the cliff. Some creature is calling for its mother."))
    L.step("marks", "snakes", "A Cry from the Cliff", 3, "Defeat the serpents near the nest", what="serpent", by="blow", blows=2, marks=[L.at(2, -3, 3), L.at(2, 4, 2), L.at(3, 3, 3), L.at(3, -3, 2)], guards=L.foes(3, "ghoul ghoul scout", 5), intro="The serpents are creeping towards an eagle's nest. No one would blame you if you looked away.", done=("They will not reach it now", "The nest lies just ahead, under the cliff."))
    L.step("carry", "eggs", "The Nest", 4, "Return the chicks to the nest", items=[L.at(4, -4, 1), L.at(4, 4, 2)], to=[L.at(4, 0, 3) + [0]], what="chick", rests="eyrie", name="A frightened chick", pace=0.9, done=("They are safe", "They press themselves against you, and are quiet."))
    L.step("defend", "nest", "The Eagle's Children", 4, "Protect the nest", at=L.at(4, 0, 3), what="hut", name="The nest", hp=260, every=18, begin="Stand over the nest", waves=[L.wave(4, "ghoul ghoul ghoul", 8.6, 60), L.wave(4, "ghoul scout ghoul ghoul scout", 8.6, 0)], lost="They have reached the nest. Again", intro="The serpents have not given up, and the mother is still far away.", done=("The east grows pale", "A great wind rises where there was none. All over the field, the serpents lift their heads in fear."))
    L.step("gift", "garuda", "The King of Birds", 4, "Look to the sky", area=L.at(4, 0, -4) + [5], gives="garuda", says="Two princes lay dying, and the world with them. And still you heard the crying of my little ones. I am Garuda. Come, son of Vali. There is a battle in the sky.", sky={"time": "morning", "weather": "clear"}, done=("Garuda's wings", "They open like the dawn. Until the serpents are gone, they are yours."))
    L.ending("The Wind Lifts the Sea", "Every serpent on the field lies still. They are looking up.")
    L.temples((1, "hero_stone", 1.2), (2, "court_wall_broken"), (3, "guardian"), (4, "naga"))
    return L


@level
def wings():
    L = Level("c5_69_wings", 69, 5, "The Coming of Garuda", [(0, 0, 9), (16, 20, 6), (0, 44, 8), (-18, 62, 7), (4, 84, 9)], realm="lanka", sky=("morning", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 50, and a side story", gift="garuda", intro="Garuda comes down like a second sun, and every serpent on the field flees from him.", goal="Fly with Garuda")
    for q in [(1, 10, 6, 1.2), (2, -14, 2, 1.0), (3, -9, 8, 1.2)]:
        L.build("lanka_tower", q[0], q[1], q[2], 0.4, q[3])
    L.lamp("field", "Where the Brothers Lay", 0, 6, 1)
    L.lamp("towers", "Among the Towers", 2, 5, -4)
    # the sun stands at +z of this scene: he comes out of it
    turn, here = 205, ["!entered:arrive"]
    def put(x, z):
        k = math.radians(turn)
        return L.at(0, round(x * math.cos(k) + z * math.sin(k), 1), round(z * math.cos(k) - x * math.sin(k), 1))
    L.d["folk"] += [{"at": put(-0.95, -2.0), "yaw": turn - 180, "look": "prince", "tint": "7f93a8", "lies": True, "bound": True, "when": here},
                    {"at": put(0.95, -2.0), "yaw": turn - 180, "look": "prince", "who": "lakshmana", "lies": True, "bound": True, "when": here},
                    {"at": put(3.0, -2.4), "yaw": turn - 60, "look": "vibhishana", "who": "vibhishana", "when": here}, {"at": put(-3.8, -0.6), "yaw": turn + 90, "look": "king", "tint": "f2d2a4", "when": here},
                    {"at": put(4.2, 0.2), "yaw": turn - 90, "look": "jambavan", "who": "jambavan", "when": here}]
    lying = {w: {"hands": {"L": [w, 0.38, 0.13, -0.95], "R": [w, -0.38, 0.13, -0.95]}} for w in ("rama", "lakshmana")}
    him, near_ = {"garuda": {"clip": "Idle"}}, {"angada": {"eyes": [0, 3, 2.6]}, "vibhishana": {"eyes": [0, 3, 2.6]}, "sugriva": {"eyes": [0, 3, 2.6]}}
    L.scene("arrive", "Out of the Sun", 0, {
        "garuda": {"look": "garuda", "at": [5, 36, 98], "face": [0, 0], "clip": "flap"},
        "rama": {"at": [-0.95, -2.0], "face": [-0.95, -9], "fallen": 1}, "lakshmana": {"at": [0.95, -2.0], "face": [0.95, -9], "fallen": 1},
        "snakes": {"look": "prop:bonds", "at": [-0.95, -0.95], "face": [-0.95, 9]}, "snakes2": {"look": "prop:bonds", "at": [0.95, -0.95], "face": [0.95, 9]},
        "one": {"look": "prop:slither", "at": [-1.7, -0.6], "face": [-9, -2.0], "hidden": True}, "two": {"look": "prop:slither", "at": [1.7, -1.0], "face": [9, -3.0], "hidden": True}, "three": {"look": "prop:slither", "at": [0.1, -2.2], "face": [1.5, -12], "hidden": True}, "four": {"look": "prop:slither", "at": [-0.2, -1.4], "face": [-4, -10], "hidden": True},
        "angada": {"at": [-3.0, -3.2], "face": [0, 0]}, "vibhishana": {"at": [3.0, -2.4], "face": [0, 0]}, "sugriva": {"at": [-3.8, -0.6], "face": [0, 0]}, "jambavan": {"at": [4.2, 0.2], "face": [0, 0]},
    }, [
        shot(3.6, [-1.7, 1.5, -4.6], [-0.4, 0.3, -1.0], to=[-1.2, 1.35, -4.2], fov=44, sky=["sunrise", "clear"], do={**lying, "angada": {"kneel": 1, "bend": 0.4}}, fx=[[1.6, "sound:wind", -4.0, 0.7]], says=("Sugriva", "The night is over, and they do not wake.")),
        shot(5.0, [0.4, 0.55, -6.2], [0.5, 2.2, 6], to=[0.4, 0.6, -5.6], till=[1.0, 13, 32], fov=52, do={**lying, "garuda": {"clip": "flap", "go": [1.6, 13, 32], "over": 5.0, "ease": False}, "angada": {"kneel": 0, "eyes": [2, 12, 40]}, "vibhishana": {"eyes": [2, 12, 40]}},
             fx=[[0.1, "sound:wind", 2.0, 0.9], [0.8, "leaves", [0, 1.2, 1], 2.4], [1.8, "dust", [-3, 0.3, 3], 2.4], [2.6, "leaves", [1, 1.5, -2], 2.4], [3.2, "sound:conch", -10.0, 0.8]], says=("Vibhishana", "The wind! Look to the sun!")),
        shot(3.4, [-0.9, 0.9, -6.6], [0.4, 7.5, 12], to=[-0.8, 0.9, -6.0], till=[0, 2.6, 2.4], fov=54, do={**lying, "garuda": {"clip": "flap", "go": [0, 0.02, 2.4], "over": 2.9}, **near_},
             fx=[[2.2, "dust", [0, 0.2, 2.9], 3.0], [2.5, "sound:slam", -6.0, 0.6], [2.7, "dust", [1.5, 0.2, 2.0], 2.4], [2.8, "leaves", [0, 1, 1.5], 2.0]]),
        shot(4.0, [0.2, 0.75, -6.0], [0, 1.65, 0.5], to=[0.2, 0.7, -5.5], till=[0, 2.1, 2.0], fov=54, do={**lying, "garuda": {"clip": "spread"}, "snakes": {"show": False}, "snakes2": {"show": False}, **near_,
                 "one": {"show": True, "go": [-15, 0, -2.6], "over": 7.0, "ease": False}, "two": {"show": True, "go": [15, 0, -4.0], "over": 7.0, "ease": False}, "three": {"show": True, "go": [2.6, 0, -15], "over": 6.5, "ease": False}, "four": {"show": True, "go": [-5, 0, -14], "over": 7.0, "ease": False}},
             fx=[[0.1, "sound:ignite", -8.0, 0.6]], says=("", "The serpents that had bound the sons of Dasharatha saw him, and fled.")),
        shot(5.0, [3.1, 1.15, -1.4], [0, 0.75, 0.1], to=[2.8, 1.05, -1.6], fov=42, do={**lying, "garuda": {"clip": "bow"}, "one": {"show": False}, "two": {"show": False}, "three": {"show": False}, "four": {"show": False}},
             fx=[[1.0, "sound:bell", -6.0, 0.8], [1.2, "gold", [-0.95, 0.35, -0.3], 0.8], [1.9, "gold", [0.95, 0.35, -0.3], 0.8], [2.0, "sound:bell", -6.0, 1.0]], says=("", "He bent over them and touched their faces, and every wound was closed.")),
        shot(4.6, [-3.0, 1.3, -6.1], [0, 1.6, -0.8], to=[-2.7, 1.4, -5.6], till=[0, 1.9, 0], fov=48, do={**him, "rama": {"fallen": 0, "hands": {}}, "lakshmana": {"fallen": 0, "hands": {}}, "vibhishana": {"eyes": [0, 1.7, -2]}, "angada": {"eyes": [0, 1.7, -2]}}, fx=[[2.6, "petals"]]),
        shot(5.0, [-2.2, 1.75, 0.7], ["rama", 0, 1.72, 0], to=[-2.0, 1.75, 0.45], fov=34, speaker="rama", do={"rama": {"face": [0, 3], "eyes": [0, 4.0, 2.4]}, "lakshmana": {"face": [0, 3], "eyes": [0, 4.0, 2.4]}}, says=("Rama", "Who are you, shining one, who comes with the strength of the wind and with a father's hands?")),
        shot(6.6, [1.9, 2.0, -1.6], ["garuda", 0, 1.62, 0.5], to=[1.6, 2.1, -1.2], fov=40, do=him, says=("Garuda", "I am your friend, Rama. I am your own breath, that walks outside you. When the war is won, you will understand.")),
        shot(6.4, [-3.9, 1.95, -4.7], ["garuda", 0, 1.35, 0.3], to=[-3.7, 1.95, -4.4], fov=42, do={"garuda": {"clip": "spread", "face": "angada"}, "angada": {"face": "garuda", "eyes": [0, 3.6, 2.4]}}, says=("Garuda", "And you, who climbed a cliff in the night for my little ones. Spread your wings. The sky is not yet clean.")),
    ], turn=turn, goal="Go to Rama and Lakshmana", area=L.at(0) + [9])
    L.stand("rama", 0, -2, 3)
    L.stand("lakshmana", 0, -3.6, 1)
    L.talk("friend", "rama", 0, [
        ("rama", "I asked him who he was. He would only say that he is our friend."),
        ("lakshmana", "He told us that there was one who stood above us all night, and still climbed a cliff to save his kin."),
        ("angada", "They were crying, my lord."),
        ("rama", "I know. That is why I am glad that it is you who stands beside me."),
    ], place=False, title="The Friend", calls="Angada. Look. We are whole.")
    L.leave("rama", "lakshmana")
    L.card("garuda", "The Friend from the Sky", "Valmiki's Ramayana", "Yuddha Kanda 50", "A great wind comes up, the sea shakes and the trees fall. The serpents that bind the brothers see Garuda and flee into the water. He strokes the faces of Rama and Lakshmana, and their wounds close, and they are stronger than before.\n\nRama asks him who he is. I am your friend, he answers, your own breath moving outside you. Do not wonder about it now. You will understand when the war is over.", "jatayu", [0.5, 0.4, 0.7])
    a, b, c, d = L.at(1), L.at(2), L.at(3), L.at(4)
    L.step("flight", "canyon", "The Canyon of Towers", 0, "Fly behind Garuda", rings=[L.at(0, 4, 10) + [6], a + [11], L.at(1, -4, 12) + [15], b + [12], L.at(2, -10, 8) + [9], c + [13], L.at(3, 10, 10) + [17], d + [10]], begin="Spread your wings", bolts=4.0, guide="garuda",
           intro="Garuda hunts the serpents between the towers of Lanka. Stay close behind him.", done=("The sky bears you", "All Lanka lies beneath your wings."))
    L.step("marks", "coils", "In the Coils", 4, "Free the captains", what="coils", by="blow", blows=2, marks=[L.at(4, -4, 2), L.at(4, 4, 2), L.at(4, 0, 5)], guards=L.foes(4, "ghoul ghoul scout ghoul", 6), intro="The captains of the host still lie bound by serpents.", done=("They breathe", "\"I saw Garuda in the sky,\" says one of them, \"and beside him the son of Vali.\""))
    for q, who in zip([L.at(4, -4, 2), L.at(4, 4, 2), L.at(4, 0, 5)], ("runner:c0a070", "king:d8b890", "runner:e0dcd0")):
        look, _, tint = who.partition(":")
        L.d["folk"].append({"at": q, "yaw": 180, "look": look, "tint": tint, "clip": "Idle", "when": ["!done:last"]})
    L.step("flight", "last", "The Last Serpent", 4, "Drive the last serpent out of the sky", rings=[L.at(4, -6, -8) + [8], c + [14], L.at(3, -4, -12) + [18], b + [16], L.at(2, 8, -6) + [12], a + [15], L.at(1, -8, -10) + [10], L.at(0, 0, 6) + [7]], guide="garuda", foe={"name": "The last serpent", "body": "serpent", "blows": 3, "says": ["My wings! He has torn my wings!", "The bane of serpents! Flee!"]}, begin="Follow it", bolts=3.0,
           done=("The sky is clear", "Not one of the serpents of Indrajit is left alive."))
    L.fight("landing", "The Dead Rise", 0, "warrior warrior brute scout archer", "Defeat the rakshasas on the field", late=True, done=("They believed that Rama was dead", "In Lanka the drums of victory have fallen silent. Ravana has heard the vanaras shouting for joy."))
    L.epilogue(0, {
        "garuda": {"look": "garuda", "at": [0, 3.0], "face": "angada", "clip": "Idle"}, "angada": {"at": [0, -1.6], "face": "garuda"},
        "rama": {"at": [-2.3, -1.9], "face": "garuda"}, "lakshmana": {"at": [-3.5, -2.6], "face": "garuda"}, "sugriva": {"at": [2.4, -2.2], "face": "garuda"}, "vibhishana": {"at": [3.7, -2.8], "face": "garuda"},
        "feather": {"look": "prop:feather", "at": [0.3, 3.4, 0.6], "face": [4, 0], "hidden": True},
    }, [
        shot(5.6, [1.6, 1.0, -4.6], [0, 2.2, 1.5], to=[1.4, 1.0, -4.2], fov=48, do={"angada": {"eyes": [0, 3.6, 2.5]}, "rama": {"eyes": [0, 3.6, 2.5]}}, fx=[[0.1, "sound:drone", -8.0, 1.0]], says=("Garuda", "Now the sky is clean. You fly well, for one who was born in a tree.")),
        shot(5.4, [-1.5, 2.0, -0.6], ["garuda", 0, 1.62, 0.5], to=[-1.3, 2.1, -0.3], fov=40, do={"garuda": {"clip": "spread"}}, says=("Garuda", "No serpent and no poison shall ever hold you again, son of Vali.")),
        shot(5.0, [0.75, 2.05, 0.1], [0, 1.35, -1.4], to=[0.6, 2.0, -0.1], fov=38, do={"feather": {"show": True, "go": [0.0, 1.20, -1.16], "over": 3.6, "face": [-3, -1]}, "angada": {"eyes": "feather", "hands": {"L": ["angada", 0.12, 1.16, 0.42], "R": ["angada", -0.12, 1.16, 0.42]}}}, fx=[[3.6, "gold", [0, 1.3, -1.16], 0.5], [3.6, "sound:bell", -8.0, 1.2]]),
        shot(5.0, [0.5, 0.7, -6.0], [0, 2.0, 1], to=[0.5, 0.75, -6.8], till=[0, 9, 22], fov=54, do={"garuda": {"clip": "flap", "face": [2, 60], "go": [1, 13, 32], "over": 5.0}, "feather": {"show": False}, "angada": {"eyes": [1, 10, 30]}, "rama": {"eyes": [1, 10, 30]}, "sugriva": {"eyes": [1, 10, 30]}},
             fx=[[0.1, "dust", [0, 0.2, 3], 3.0], [0.2, "sound:wind", 4.0, 0.8], [0.8, "leaves", [0, 1, 2], 2.4]]),
        shot(6.0, [0.4, 1.7, -8.6], [0.4, 8.0, 24], to=[0.4, 2.0, -9.6], till=[1, 12, 40], fov=50, do={"garuda": {"clip": "glide", "go": [4, 34, 110], "over": 6.0, "ease": False}}, fx=[[0.4, "petals"], [0.6, "sound:conch", -8.0, 1.0]], says=("", "And the king of birds went back into the sun.")),
    ], turn=205)
    L.ending("One Feather", "Garuda goes back into the sun. In Angada's hand lies one golden feather. No serpent and no poison will ever hold him again.")
    L.temples((0, "lion_guard"), (1, "palace_tower"), (2, "lanka_temple", 0.9), (4, "lanka_tower"), (3, "naga"))
    return L


@level
def vajra():
    L = Level("c5_71_vajra", 71, 5, "The Stealer of Faces", [(0, 0, 9), (10, 20, 8), (-4, 38, 8), (0, 66, 13)], realm="field", sky=("day", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 53 and 54, and later tradition", intro="Vajradamshtra, whose teeth are diamonds, has come to Angada's gate. He takes the faces of those you love.", goal="Meet Vajradamshtra")
    gate(L, 3, 26)
    L.lamp("gate", "Angada's Gate", 0, 6, 1)
    L.lamp("rocks", "Among the Rocks", 2, 5, -5)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.talk("faces", "chapala", 0, [
        ("chapala", "One came to the watch at dawn, my prince. He had Nila's face, and Nila's voice. He told them to open the line, in your name."),
        ("angada", "What became of them?"),
        ("chapala", "They opened it. None of them is alive."),
        ("angada", "A rakshasa who puts on the faces of others. With teeth like diamonds."),
        ("chapala", "My prince, do you know him?"),
        ("angada", "He wore a woman's face once, in a hermit's house. There is a debt here older than this war."),
    ], calls="My prince. Nila came to the watch at dawn. It was not Nila.")
    L.ally("chapala")
    L.step("alike", "nilas", "Three Faces of Nila", 1, "Find the real Nila", look="chapala", tint="e8703c", who="nila", verb="Put a hand on his shoulder", right="My prince! Strike him, not me! I am Nila!", wrong="Come closer, my prince. Closer.",
           rounds=[{"at": [L.at(1, -3, 2), L.at(1, 0, 4), L.at(1, 3, 2)], "sign": "shadow", "foes": [["warrior"] + L.at(1, -4, 4), ["scout"] + L.at(1, 4, 4)]}, {"at": [L.at(1, -4, 1), L.at(1, -1.5, 4), L.at(1, 1.5, 4), L.at(1, 4, 1)], "sign": "smoke", "foes": [["brute"] + L.at(1, 0, -4), ["warrior"] + L.at(1, -5, 4)]}], intro="Three men stand at the post, and all of them are Nila. But a borrowed face is made of smoke.", done=("This is Nila", "\"One more moment,\" he says, \"and I would have doubted it myself.\""))
    L.step("line", "gateline", "The Line at the Gate", 2, "Break the enemy line", **{"from": L.at(1, 0, 4), "to": L.at(3, 0, -12)}, wide=12, kinds=["warrior", "scout", "warrior", "archer", "brute"], most=4, need=11, done=("Their line breaks open", "At the end of it stands a chariot, and on it someone is smiling. His teeth flash like lightning."))
    L.boss("vajradamshtra", 3, "Defeat Vajradamshtra", lamp="rocks", ring=14.5)
    L.card("vajra", "The Diamond Teeth", "Valmiki's Ramayana", "Yuddha Kanda 53 and 54", "Vajradamshtra, \"he with the diamond fangs\", comes out by the southern gate and meets Angada there. They fight with trees and rocks, then with swords, then on their knees, exhausted. Angada springs up like a snake that has been struck with a stick, and takes off his head with one stroke.\n\nThe Adhyatma Ramayana gives the same name to the rakshasa who once tricked the sage Shuka.", "angada", [0.55, 0.5, 0.5], when=["stage:won"])
    L.ending("The Curse Begins to Break", "Far away on the wall of Lanka, Shuka puts his hand to his heart. Something that has held it for years is letting go.")
    L.film("ending",
           ("council", [0.4, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 57 and 58", "After him came Prahasta, who commanded all the armies of Ravana. Nila, son of the god of fire, met him before the gate, and brought down a mountain peak on his head."),
           ("ravana", [0.5, 0.45, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 59", "Then Ravana himself took the field, and none could stand before him. Rama broke his bow, and struck the crown from his head. Then he lowered his own bow. \"You are weary,\" he said. \"Go, and rest. Come back tomorrow, and see my strength.\" Angada never forgot it."))
    L.temples((1, "terrace_ruin"), (3, "guardian", 1.3), (2, "naga"))
    return L


@level
def giant_walks():
    L = Level("c5_76_rally", 76, 5, "Kumbhakarna Awakes", [(0, 0, 9), (12, 20, 8), (0, 38, 9), (-14, 54, 8), (0, 72, 10)], realm="field", sky=("morning", "clouds"),
              source="Valmiki's Ramayana, Yuddha Kanda 60 and 66", intro="Behind the wall of Lanka Kumbhakarna has risen, as tall as a mountain, and the whole host is fleeing from him.", goal="Stop the retreat")
    L.film("opening", ("ravana", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 60", "Ravana had a brother who slept for six months at a time. They woke him with drums and conches, and drove a thousand elephants over his body. At last his eyes opened, like two suns."))
    gate(L, 4, 22, 0.46)
    L.d["looms"] = {"who": "kumbhakarna", "face": [0, 0], "at": [[[], [-14, 120]], [["done:rally1"], [-14, 111]], [["done:cover"], [-14, 104]], [["done:rally2"], [-14, 98.6]]]}
    L.d["rout"] = {"n": 7, "way": [0, -1], "when": ["done:t_run", "!entered:wall"], "turned": ["done:rally2"]}
    moments.giant_rises(lambda cast, shots, **k: L.scene("rises", "The Mountain That Walks", 0, cast, shots, goal="Look towards Lanka", **k))
    L.lamp("rear", "The Rear of the Army", 0, 6, 1)
    L.lamp("mid", "The Trampled Field", 2, 6, -4)
    L.hazard("rocks", 2, 16, 1.8, 13, when=["done:t_run", "!done:wall"])
    L.hazard("rocks", 4, 14, 1.5, 13, when=["done:rally2", "!done:wall"])
    L.talk("run", "nala", 0, [
        ("nala", "He is taller than the walls, my prince! No one can fight that! We must save ourselves!"),
        ("angada", "Where will you go, Nala?"),
        ("nala", "Over the bridge! Home!"),
        ("angada", "You built that bridge to bring Sita home. Will you run back across it without her?"),
        ("nala", "...No, my prince. No. I will not."),
    ], calls="My prince! Flee! Kumbhakarna is coming!")
    L.card("rally", "\"Have You Forgotten Who You Are?\"", "Valmiki's Ramayana", "Yuddha Kanda 66", "When Kumbhakarna comes out, the vanaras drop everything and run. Some leap into the sea, some climb trees, some hide in caves. It is Angada who stops them. Have you forgotten who you are, he calls, and what families you come from? Where will you run to? Even at home your wives will laugh at you.\n\nThey run again, and he turns them again. In the end they stand.", "council", [0.5, 0.5, 0.7])
    L.step("marks", "rally1", "Stand!", 1, "Stop the fleeing vanaras", what="scared", stays=4.5, marks=[L.at(1, -4, 2), L.at(1, 4, 1), L.at(1, 0, 5), L.at(2, 1, -4)], each=[["Runner", "He is as large as a mountain!"], ["Old bear", "I have lived long enough, prince. I will turn, if you will."], ["Laghu", "I was afraid, my prince. I am still afraid. But I will stand."], ["Mainda", "If you stand, I stand."]], done=("Four stand, and then twelve", "Each one who turns shames another into turning."))
    L.fight("cover", "The Hunted", 2, "warrior scout warrior archer brute", "Defend the fleeing vanaras", done=("They saw it", "It is hard to flee past one who is standing still."))
    L.step("marks", "rally2", "Louder", 3, "Rally the rest of the host", what="scared", stays=4.5, marks=[L.at(3, -4, 3), L.at(3, 4, 3), L.at(3, 0, -3), L.at(2, -5, 5), L.at(3, 0, 5)], each=[["Soldier", "How shall we ever face our children?"], ["Nila", "You are right, son of Vali. It is better to die here."], ["Dvivida", "Is my brother still fighting? Then so am I."], ["Cook", "I am only a cook, my prince. Give me a spear."], ["Jambavan", "I never fled, child. I was waiting to hear if you had Vali's voice. You have."]], done=("The host has turned", "From one wing to the other they are shouting the name of the son of Vali."))
    L.step("line", "wall", "The Host Returns", 4, "Drive the rakshasas back to the wall", **{"from": L.at(3, 0, 2), "to": L.at(4, 0, 8)}, wide=14, kinds=["warrior", "warrior", "archer", "scout", "brute"], most=5, need=13, begin=0.4, cries=["For our children!", "Stand! Stand with Angada!", "Victory to Rama!"], done=("The ground shakes", "It is not the host. The host has fallen silent. All of them are looking up."))
    L.ending("They Stood", "Before them the giant bends down, to see who it is that does not flee from him.")
    L.film("ending", ("kishkindha", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 67", "The giant struck down Sugriva and bore him off towards Lanka in triumph. But Sugriva woke. He tore the giant's ears and nose with claws and teeth, broke from his grip, and sprang back into the sky to Rama. Kumbhakarna turned round, red with blood."))
    moments.giant_bends(lambda cast, shots, **k: L.epilogue(4, cast, shots, **k))
    L.temples((1, "hero_stone", 1.2), (2, "tower_c"), (4, "lion_guard", 1.2))
    return L


@level
def kumbhakarna():
    L = Level("c5_78_kumbha", 78, 5, "The Fall of Kumbhakarna", [(0, 0, 9), (8, 20, 8), (-4, 38, 8), (0, 68, 15)], realm="field", sky=("evening", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 63 and 67", intro="He told Ravana that this war was wrong. Then he put on his armour and came to die in it, for his brother's sake.", goal="Face Kumbhakarna")
    gate(L, 3, 28)
    L.lamp("camp", "The Broken Camp", 0, 6, 1)
    L.lamp("step", "A Footprint", 2, 6, -5)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.d["ponds"] = [L.at(2, 10, 4) + [4.5, 0.5]]
    L.hazard("rocks", 1, 14, 2.0, 13, when=["done:t_right", "!done:ropes"])
    L.talk("right", "vibhishana", 0, [
        ("vibhishana", "He is my brother. When we were summoned, he told Ravana to his face that he had done evil."),
        ("angada", "Then why does he fight for him?"),
        ("vibhishana", "He said to me: \"You chose what is right, and you chose well. But I have eaten his bread. I shall not leave him to die alone.\""),
        ("angada", "How can he be brought down?"),
        ("vibhishana", "No one of you can kill him. Bring him to his knees, son of Vali, and leave the rest to Rama. I ask it as his brother."),
    ], calls="Prince of the vanaras. Hear me, before you go to him.")
    L.leave("vibhishana")
    L.card("kumbha", "The One Who Stayed", "Valmiki's Ramayana", "Yuddha Kanda 63 and 67", "Kumbhakarna scolds Ravana before he fights for him: you listened to no one, and now you reap it. But a brother in trouble is a brother. He goes out alone, eats vanaras by the handful, fells Sugriva and shrugs off mountain tops.\n\nRama takes off his arms, then his legs, and at last his head, with arrows. It falls on the gates of Lanka and breaks them.", "ravana", [0.4, 0.5, 0.6], when=["stage:won"])
    stands = [L.at(2, -7, -4), L.at(2, 7.2, 1.5), L.at(2, -7, 6)]
    L.d["haulers"] = {"n": 4, "step": "ropes", "stands": stands, "goes": ["done:body"], "holds": [L.at(3, 16.5, 0), L.at(3, 8.5, 14.5), L.at(3, -17.4, 1.5)]}
    L.step("carry", "ropes", "Ropes", 1, "Bring ropes to the three companies", items=[L.at(1, -4, 2), L.at(1, 4, 3), L.at(0, 0, 6)], to=[t + [0] for t in stands], makes="company", what="rope", name="Ship's rope", pace=0.75, each=[["nala", "With these we bound the bridge together in the storm. They will hold him for one breath."]], intro="No blow can fell him while he stands. Three companies will bind his feet, if you bring them ropes.", done=("Three ropes, and sixty hands on each", "No one speaks. They are looking at you."))
    L.fight("body", "His Bodyguard", 2, "warrior brute archer warrior sorcerer brute", "Defeat Kumbhakarna's bodyguard", done=("No one is left but him", "He has seen you. He sets down his foot, and the towers of Lanka shake."))
    L.boss("kumbhakarna", 3, "Bring Kumbhakarna to his knees", lamp="step", ring=16.0)
    L.ending("The Fall of Kumbhakarna", "Lanka has lost her mountain. All night, by one small lamp, Vibhishana sits beside his brother.")
    L.temples((1, "terrace_ruin"), (3, "palace_tower"))
    moments.giant_falls(lambda cast, shots, **k: L.epilogue(3, cast, shots, **k))
    return L


@level
def narantaka():
    L = Level("c5_79_narantaka", 79, 5, "Narantaka's Charge", [(0, 0, 9), (-8, 20, 8), (6, 38, 8), (0, 66, 14)], realm="field", sky=("day", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 69", intro="Narantaka, son of Ravana, rides through the host on a horse as swift as thought, and leaves a road of the dead behind him.", goal="Stop Narantaka")
    gate(L, 3, 27)
    L.lamp("line", "Behind the Line", 0, 6, 1)
    L.lamp("tracks", "Hoof Prints", 2, 5, -5)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.talk("go", "sugriva", 0, [
        ("sugriva", "Seven hundred have fallen to him in the time that it takes to say a prayer. No one can come near him."),
        ("sugriva", "Angada."),
        ("angada", "My king."),
        ("sugriva", "I swore to your father that I would guard you as my own son. Now I must ask you for what no father would ask."),
        ("angada", "Then ask it as my king."),
        ("sugriva", "Go out to him, son of Vali. Stop him."),
        ("angada", "I will. Uncle, do not be afraid for me."),
    ], calls="Angada. My son. Come here to me.")
    L.leave("sugriva")
    L.escort("wounded", "The Broken Company", 1, 0, "Bring the wounded soldier to safety", "soldier", hp=170, pace=2.5, waves=[(0.4, 1, "warrior scout warrior")], asks="Leave me, my prince. He is coming back.", thanks="You never see his lance. You see only the light on it, and then you are lying on the ground.", danger="Riders! They are upon us!", done=("He is safe", "Now Narantaka has seen you."))
    L.step("marks", "lances", "Forest of Lances", 2, "Break the lances that bar the way", what="lances", by="blow", blows=1, marks=[L.at(2, -4, 2), L.at(2, 4, 3), L.at(2, 0, 5), L.at(2, 0, -3)], guards=L.foes(2, "warrior archer brute warrior", 7), done=("Hoofbeats", "The whole field parts before him. You do not."))
    L.step("stand", "empty", "Empty Hands", 2, "Face him unarmed", tries=4, quick=1.25, begin="Lay down your weapon", who=[["Narantaka", "warrior", "Who are you, that you stand before me with empty hands?"], ["Narantaka", "warrior", "Then die like all the others!"]], intro="\"Why do you kill common soldiers, Narantaka? Here I stand. Throw your lance at me.\"", done=("The lance breaks upon his breast", "It breaks like a dry reed. For the first time in his life Narantaka draws in his horse."))
    L.boss("narantaka", 3, "Defeat Narantaka", lamp="tracks", ring=15.5)
    L.card("narantaka", "Throw It at Me", "Valmiki's Ramayana", "Yuddha Kanda 69", "Narantaka rides through the vanara army with a shining lance, and nobody can even lift a tree in time. Sugriva sends Angada, who walks out without any weapon at all. Why do you kill common soldiers, he says. Throw it at me.\n\nThe lance, sharp as a thunderbolt, breaks on Angada's chest. He kills the horse with the flat of his hand. Narantaka strikes him on the head, he staggers, and comes back. One blow of his fist to the heart ends it. The gods shout in the sky.", "angada", [0.5, 0.45, 0.5], when=["stage:won"])
    L.ending("The Host Stands Again", "All who had fallen are on their feet. In Lanka they hear the shout, and no one there sleeps again that night.")
    L.temples((1, "carved_base"), (2, "hero_stone"), (3, "lion_guard", 1.2))
    moments.mountain(lambda cast, shots, **k: L.epilogue(3, cast, shots, **k))
    return L


@level
def falsesita():
    L = Level("c5_85_falsesita", 85, 5, "The War Falls Silent", [(0, 0, 9), (12, 18, 7), (2, 36, 8), (-14, 48, 7), (-2, 66, 9)], realm="field", sky=("dusk", "clouds"),
              source="Valmiki's Ramayana, Yuddha Kanda 81 to 84, and a side story", intro="Before the eyes of the host, Indrajit has cut down Sita in his chariot. No one is fighting any more.", goal="Learn the truth")
    L.lamp("tent", "Where Rama Fell", 0, 6, 1)
    L.lamp("mist", "The Field of Lies", 3, 5, -4)
    L.d["folk"] += [{"at": L.at(0, -1, 3.4), "yaw": 100, "look": "prince", "tint": "7f93a8", "lies": True, "when": ["!done:friends"]}]
    L.folk(0, "prince@lakshmana king:f2d2a4 jambavan@jambavan hanuman runner", 6.6, turn=130, arc=230, clip="Idle_Hurt", when=["!done:friends"])
    # where she fell: the host stands round her without a word, and leaves the side open from which Angada comes with the sun behind him
    turn = 34
    def put(x, z):
        k = math.radians(turn)
        z += 2.7  # the bier stands beyond the place to which Vibhishana is led
        return L.at(4, round(x * math.cos(k) + z * math.sin(k), 2), round(z * math.cos(k) - x * math.sin(k), 2))
    mourn = {"rama": (0.75, 1.5, "prince", "7f93a8"), "lakshmana": (-0.35, 2.3, "prince", ""), "hanuman": (-2.3, 1.2, "hanuman", ""), "king": (2.7, 1.3, "king", "f2d2a4"), "jambavan": (3.7, -0.2, "jambavan", ""),
             "r1": (-3.4, 0.0, "runner", "d8b080"), "r2": (-3.9, 2.2, "runner", "b8a088"), "r3": (1.5, 3.4, "runner", "c09868"), "r4": (-1.5, 3.8, "runner", "e0dcd0"), "r5": (4.4, 2.0, "runner", "c0a070")}
    for who, (x, z, look, tint) in mourn.items():
        for clip, when in (("Idle_Hurt", ["done:friends", "!entered:maya"]), ("Idle", ["done:maya"])):
            L.d["folk"].append({"at": put(x, z), "yaw": round(math.degrees(math.atan2(-x, -z))) % 360 + turn, "look": look, **({"tint": tint} if tint else {}), **({"who": who} if who in ("lakshmana", "jambavan") else {}), "clip": clip, "when": when})
    L.d["folk"].append({"at": put(-0.82, 0), "yaw": turn - 90, "look": "sita", "lies": True, "bed": 0.3, "when": ["!done:truth"]})
    L.talk("lie", "vibhishana", 0, [
        ("vibhishana", "It is not true, Angada. She lives."),
        ("angada", "Hanuman saw her die. He stood as near to her as I stand to you."),
        ("vibhishana", "He saw what my nephew wished him to see. Ravana would let Lanka burn, and all his sons die, sooner than let Sita be harmed. I know my brother."),
        ("angada", "Then who lies there upon the field?"),
        ("vibhishana", "No one. An illusion, made of smoke. But who will believe a rakshasa on such a day? You need a light in which nothing can lie."),
    ], calls="Angada. Hear me. No one else will.")
    L.card("falsesita", "The Death of Maya-Sita", "Valmiki's Ramayana", "Yuddha Kanda 81 to 84", "Indrajit makes a false Sita by magic, sets her in his chariot, and kills her before Hanuman's eyes. Hanuman stops the battle and brings the news. Rama falls like a tree cut at the root.\n\nVibhishana comes in, looks round, and says that it is as impossible as the sea drying up. It was a trick to win time: while the vanaras weep, Indrajit has gone to the grove of Nikumbhila to finish a sacrifice.", "search", [0.5, 0.5, 0.6])
    L.fight("way", "They Do Not Halt for Grief", 1, "warrior scout sorcerer warrior archer", "Defeat the rakshasas on the rise", intro="The rise is the first place that the morning sun will touch. Rakshasas hold it.", done=("The hill is yours", "It is as bare as the summit of Rishyamukha. Behind it the sky is growing pale."))
    L.step("gift", "surya", "The Hour of the Sun", 2, "Pray for light", area=L.at(2, 0, 4) + [5], gives="surya", says="On Rishyamukha I gave you light to see your uncle by. You have used it well. Take it again, Angada. No lie can stand in it.", sky={"time": "morning", "weather": "mist"}, done=("Surya's sunlight", "Once it showed him a brother who was weeping. Today it must show him a lie."))
    L.step("alike", "friends", "A Field Full of Lies", 3, "Find your true companions", look="runner", verb="Take his hand", right="My prince! It is I! Believe me!", wrong="Come closer, my prince.",
           rounds=[{"at": [L.at(3, -3, 2), L.at(3, 0, 4), L.at(3, 3, 2)], "sign": "shadow", "foes": [["ghoul"] + L.at(3, -4, 4), ["warrior"] + L.at(3, 4, 4)]}, {"at": [L.at(3, -4, 0), L.at(3, -2, 4), L.at(3, 2, 4), L.at(3, 4, 0)], "sign": "smoke", "foes": [["ghoul"] + L.at(3, -5, 3), ["sorcerer"] + L.at(3, 5, 3)]}], intro="Rakshasas with borrowed faces walk among those who mourn.", done=("Two are true", "The others go up in smoke."))
    L.escort("witness", "The One Whom No One Believes", 3, 4, "Bring Vibhishana to where she fell", "vibhishana", hp=190, pace=2.9, waves=[(0.2, 3, "warrior sorcerer scout"), (0.5, 3, "warrior brute archer")], asks="If I have lied to you, let your host kill me there.", thanks="Here. Now raise your light, son of Vali.", danger="My nephew has found me!", done=("There she lies", "Under a white cloth, and quite still. The whole host is watching you."))
    L.step("marks", "truth", "Under the Light of the Sun", 4, "Turn the sunlight on the body", what="shroud", by="surya", until=["done:maya"], marks=[put(0, 0) + [0, turn]], intro="The host stands round her, and no one speaks. Only Surya's light can show what she is.")
    here = {w: {"look": v[2], "at": [v[0], v[1]], "face": [0, 0], **({"tint": v[3]} if v[3] else {})} for w, v in mourn.items()}
    bowed = {w: {"bend": 0.5, "eyes": [0.7, 0.5, 0]} for w in ("lakshmana", "hanuman", "king", "jambavan", "r1", "r2", "r3", "r4", "r5")}
    up = {w: {"bend": 0.0, "eyes": [0, 2.4, 0]} for w in bowed}
    L.scene("maya", "Smoke", 4, {
        **here, "angada": {"at": [-0.9, -3.3], "face": [0, 0]}, "vibhishana": {"at": [1.5, -2.9], "face": [0, 0]},
        "sita": {"at": [-0.82, 0.3, 0], "face": [-9, 0], "fallen": 1, "bed": 0.3}, "cloth": {"look": "prop:shroud", "at": [0, 0], "face": [0, 9]}, "empty": {"look": "prop:shroud_fallen", "at": [0, 0], "face": [0, 9], "hidden": True},
    }, [
        shot(5.0, [-2.6, 1.9, -6.0], [0.2, 0.9, 0.6], to=[-2.2, 1.8, -5.3], fov=44, sky=["sunrise", "clear"], do={**bowed, "sita": {"hands": {"L": ["sita", 0.05, 0.30, -0.98], "R": ["sita", -0.05, 0.27, -0.92]}}, "rama": {"kneel": 1, "bend": 0.4, "eyes": [0.7, 0.5, 0]}, "angada": {"hands": {"R": ["angada", -0.24, 1.62, 0.5]}}}, fx=[[0.1, "sound:drone", -10.0, 0.9], [2.4, "gold", ["angada", -0.24, 1.75, 0.55], 0.7]], says=("Vibhishana", "Now, son of Vali. Let the sun look at her.")),
        shot(4.6, [1.5, 1.35, -1.9], [0.45, 0.5, 0], to=[1.3, 1.25, -1.6], fov=38, do={"angada": {}}, fx=[[0.3, "gold", [0.6, 0.75, 0], 0.7], [1.9, "sound:wind", -6.0, 0.6], *[[2.0 + 0.2 * i, "smoke", [[0.7, 0.45, 0], [-0.5, 0.4, 0.1], [0.3, 0.45, -0.1], [0.0, 0.4, 0.1]][i % 4], 0.6 + 0.05 * i] for i in range(13)]]),
        shot(4.8, [-1.9, 1.7, -3.0], [0.1, 0.8, 0.3], to=[-1.6, 1.6, -2.6], fov=42, do={"sita": {"show": False}, "cloth": {"show": False}, "empty": {"show": True}}, fx=[[0.0, "smoke", [0.5, 0.45, 0], 1.3], [0.0, "smoke", [-0.3, 0.45, 0], 1.2], [0.1, "sound:wind", -2.0, 0.7], *[[0.2 + 0.3 * i, "smoke", [[0.4, 0.5, 0], [-0.4, 0.45, 0], [0.0, 0.6, 0]][i % 3], 1.1 - 0.13 * i] for i in range(6)]], says=("", "There was no one there. Only smoke, and an empty cloth.")),
        shot(5.0, [0.1, 1.35, -1.3], ["rama", 0, 1.3, 0], to=[0.2, 1.6, -1.0], till=["rama", 0, 1.75, 0], fov=36, speaker="rama", do={**up, "rama": {"kneel": 0, "bend": 0.0, "eyes": [1.4, 1.75, -3]}}, says=("Rama", "Then she lives?")),
        shot(6.0, [0.4, 1.8, -0.9], ["vibhishana", 0, 1.6, 0], to=[0.6, 1.8, -1.2], fov=36, speaker="vibhishana", do={"vibhishana": {"eyes": "rama"}}, says=("Vibhishana", "She lives, my lord. It was only smoke. My brother would see Lanka burn before he let her come to harm.")),
        shot(4.6, [-3.6, 1.5, -3.8], [0.3, 1.1, 0.6], to=[-4.4, 2.4, -5.0], till=[0.2, 1.9, 2], fov=50, do={"rama": {"eyes": "vibhishana"}, "angada": {"eyes": "rama"}}, fx=[[0.2, "sound:conch", -6.0, 1.0]]),
    ], turn=turn, dx=round(2.7 * math.sin(math.radians(turn)), 2), dz=round(2.7 * math.cos(math.radians(turn)), 2), goal="Go to Rama", area=L.at(4) + [12])
    L.stand("vibhishana", 4, *[round(a - b, 2) for a, b in zip(put(1.5, -2.9), L.at(4))])
    L.talk("grove", "vibhishana", 4, [
        ("vibhishana", "He wanted our grief, so that no one would look for him. He is in the grove of Nikumbhila. If he completes his sacrifice there, no weapon in the three worlds will ever kill him."),
        ("angada", "How long have we?"),
        ("vibhishana", "Until noon."),
        ("angada", "Then call Lakshmana, and let every one who can run follow me."),
    ], place=False, title="Until Noon")
    L.ending("She Lives", "The cry goes through the host like fire through dry grass: she lives, she lives! And they are already running.")
    L.temples((1, "shrine_carved"), (3, "round_ruin", 0.8), (4, "palace_tower"))
    return L


@level
def nikumbhila():
    L = Level("c5_86_nikumbhila", 86, 5, "Indrajit's Last Rite", [(0, 0, 6), (-12, 16, 6), (0, 32, 7), (12, 46, 7), (0, 72, 13)], realm="cursed", sky=("dusk", "mist"),
              source="Valmiki's Ramayana, Yuddha Kanda 84 to 90", gift="surya", intro="In a dark grove Indrajit is feeding a sacred fire. When it is full, neither god nor man will be able to kill him.", goal="Reach Indrajit before noon")
    L.d["sky"] = {"time": "evening", "weather": "mist", "changes": []}
    L.d["hides"] += [L.at(1, 4, 0) + [1.7], L.at(1, -4, 3) + [1.7], L.at(2, 5, -3) + [1.7], L.at(2, -5, 2) + [1.7], L.at(3, -5, -2) + [1.7], L.at(3, 4, 5) + [1.6]]
    L.build("lanka_temple", 4, 0, 26, 3.14, 1.0)
    L.lamp("edge", "The Edge of the Grove", 0, 4, 2)
    L.lamp("fire", "Smoke Between the Trees", 3, 5, -4)
    L.stand("lakshmana", 0, -2, 2)
    L.talk("plan", "vibhishana", 0, [
        ("vibhishana", "He will not be where you see him. He will set shadows of himself about you, and only one of them will bleed."),
        ("lakshmana", "Then show me which one, son of Vali."),
        ("angada", "I shall. And I shall hold him there for you."),
        ("lakshmana", "Then I swear it by Rama's name. One arrow."),
        ("vibhishana", "I carried him in my arms when he was born. May he forgive me. Go. I will show you the way."),
    ], calls="Softly. He is near.", others=[("lakshmana", -2, 2)])
    L.leave("vibhishana", "lakshmana")
    L.step("sneak", "priests", "The Outer Ring", 1, "Free the prisoners before the sacrifice", area=L.at(2, -4, -6) + [16], drum=L.at(2, 4, 3), weakens_boss=False,
           guards=[{"name": "path", "kind": "warrior", "beat": [L.at(1, -4, 1), L.at(1, 4, 2)]}, {"name": "scout", "kind": "scout", "beat": [L.at(2, -5, -3), L.at(2, 5, 0), L.at(2, 0, 5)]}, {"name": "priest", "kind": "sorcerer", "at": L.at(2, 0, 4), "looks": [180, 250]}, {"name": "drummer", "kind": "warrior", "at": L.at(2, 3, 1), "looks": [150, 220]}],
           captives=[{"at": L.at(1, -5, -1), "yaw": 90, "says": "They were about to call my name.", "tint": "c0a070", "who": "Prisoner"}, {"at": L.at(2, -4, 4), "yaw": 60, "says": "He sits by the great fire. He has not eaten or slept. He speaks to it, and it answers.", "tint": "e8703c", "who": "Prisoner"}],
           reinforce=[[["scout"] + L.at(3, 0, 0), ["warrior"] + L.at(3, 3, 0)]], done=("The outer ring is broken", "The chanting stops. Then it begins again, faster."))
    L.step("marks", "braziers", "Starve the Fire", 3, "Destroy the black altars with sunlight", what="black_altar", by="surya", marks=[L.at(3, -3, 2), L.at(3, 3, 3), L.at(3, 0, -3)], guards=L.foes(3, "sorcerer ghoul warrior ghoul", 6), intro="Black altars feed his fire. They cannot bear the light of the Sun.", done=("The fires are dying", "He was not to rise until the rite was done. He has risen."))
    L.boss("indrajit2", 4, "Reveal the real Indrajit and hold him for Lakshmana", lamp="fire", ring=14.5)
    L.card("indrajit", "The Conqueror of Indra", "Valmiki's Ramayana", "Yuddha Kanda 84 to 90", "Indrajit means \"he who conquered Indra\". Disturbed before his rite is finished, he fights Lakshmana for three days and three nights. Hanuman carries Lakshmana on his shoulders, and Vibhishana leads the way.\n\nAt last Lakshmana lays an arrow on the string and says: if Rama is truthful and keeps his word, then strike. It takes off Indrajit's head.", "council", [0.5, 0.5, 0.6], when=["stage:won"])
    L.ending("The Arrow of Lakshmana", "In Lanka the king asks for his son, and no one dares to answer him.")
    L.temples((1, "naga"), (2, "naga", 1.2), (3, "stone_temple"), (4, "guardian", 1.2))
    moments.vow(lambda cast, shots, **k: L.epilogue(4, cast, shots, **k))
    return L


@level
def mahaparshva():
    L = Level("c5_87_mahaparshva", 87, 5, "The Last General", [(0, 0, 9), (6, 22, 9), (-4, 44, 8), (0, 72, 14)], realm="field", sky=("evening", "clouds"),
              source="Valmiki's Ramayana, Yuddha Kanda 98, and a side story", intro="Mahaparshva, last general of the southern gate, has come out with an axe that splits the earth.", goal="Win the southern gate")
    gate(L, 3, 27)
    L.lamp("camp", "The Southern Camp", 0, 6, 1)
    L.lamp("gate", "Before the Gate", 2, 6, -4)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.talk("left", "laghu", 0, [
        ("laghu", "Twelve of us hold the left, my prince. We will not let them pass you."),
        ("angada", "It is the hardest place in the line, Laghu."),
        ("laghu", "I know. That is why I asked for it. Prince, when we have found her, what will you do?"),
        ("angada", "I shall sit in the grove of lamps, and light every one of them."),
        ("laghu", "Then I will light them with you. I have kept the cord. There is a knot in it for every day since we left home."),
        ("angada", "Stay alive, Laghu. Your prince commands it."),
        ("laghu", "Victory to Rama, my prince!"),
    ], calls="My prince! The left stands ready!")
    L.leave("laghu")
    L.step("line", "last_line", "The Last Line", 1, "Lead the line to the gate", **{"from": L.at(0, 0, 7), "to": L.at(2, 0, 4)}, wide=14, kinds=["warrior", "brute", "warrior", "archer", "scout"], most=5, need=14, cries=["Hold the left! Hold!", "We are holding, my prince!", "For Kishkindha!"], done=("You have reached the gate", "On the left they are still shouting Rama's name."))
    L.fight("axe_guard", "The Axe Guard", 2, "brute warrior sorcerer brute archer", "Defeat the axe guard", done=("Then he comes himself", "The ground opens before him as he walks."))
    L.boss("mahaparshva", 3, "Defeat Mahaparshva", lamp="gate", ring=15.5)
    L.card("mahaparshva", "The Last Duel at the Gate", "Valmiki's Ramayana", "Yuddha Kanda 98", "Mahaparshva drives the vanaras back until Angada meets him. Angada throws an iron bar that knocks him senseless off his chariot. He comes to and hits Angada with many arrows, then swings a great axe. Angada steps aside.\n\nThen, filled with anger, and as strong as his father, he strikes him over the heart with his fist. The heart bursts, and Ravana, hearing it, roars.", "angada", [0.5, 0.45, 0.5], when=["stage:won"])
    L.ending("The Left Held", "The southern gate is won. Angada turns round, to tell Laghu.", quiet=True)
    L.epilogue(0, {
        "laghu": {"look": "runner", "at": [0.0, 0.85], "face": [0, 6], "fallen": 1},
        "chapala": {"at": [-3.6, 4.2], "face": [0, 0]}, "s1": {"look": "runner", "tint": "c0a070", "at": [2.4, 2.4], "face": [0, 0]}, "s2": {"look": "runner", "tint": "b8a0c8", "at": [-3.9, 1.0], "face": [0, 0]},
        "s3": {"look": "chapala", "at": [3.4, 0.6], "face": [0, 0]}, "s4": {"look": "jambavan", "at": [-3.4, -0.6], "face": [0, 0]}, "s5": {"look": "runner", "tint": "f0d890", "at": [1.0, 3.6], "face": [0, 0]},
        "angada": {"at": [4.5, 6.5], "face": [0, 0]},
    }, [
        shot(6.5, [-4.6, 2.3, -4.0], [0.4, 0.8, 1.2], to=[-3.6, 1.9, -3.2], fov=42, sky=["dusk", "clear"], says=("", "There had been twelve of them on the left, and the left had held."),
             do={"laghu": {"bend": 0.12}, "s1": {"bend": 0.25}, "s2": {"bend": 0.25}, "s3": {"bend": 0.3}, "s4": {"bend": 0.25}, "s5": {"bend": 0.25}, "angada": {"go": [1.6, 0, 2.2], "over": 6.0, "clip": "Jog_Fwd", "ease": False}}, fx=[[0.6, "sound:bell", -9.0, 0.55]]),
        shot(5.0, [-1.5, 1.2, -1.4], ["angada", 0, 1.5, 0], to=[-1.3, 1.15, -1.2], fov=36, speaker="angada", says=("Angada", "Laghu. The gate is ours. Laghu?"), do={"angada": {"go": [0.95, 0, 0.3], "over": 3.6, "clip": "Walk", "ease": False, "face": "laghu"}}),
        shot(6.5, [-2.5, 1.5, 1.2], [0.3, 0.72, -0.35], to=[-2.1, 1.35, 0.9], fov=40, says=("", "He lay as if he were resting. The cord was round his wrist, with a knot in it for every day since they left home."), do={"angada": {"go": [0.95, 0, -0.2], "over": 0.01, "clip": "Idle", "kneel": 1, "face": [0, -0.35], "bend": 0.3}}),
        shot(6.0, [-1.1, 0.8, -0.4], [0.95, 1.0, -0.15], to=[-0.9, 0.78, -0.35], fov=36, speaker="chapala", says=("Chapala", "He called your name when they came, my prince. He was not afraid."),
             do={"chapala": {"go": [-1.5, 0, 1.9], "over": 4.0, "clip": "Walk", "face": "laghu"}, "angada": {"bend": 0.5, "hands": {"R": [0.45, 0.62, -0.35], "L": [0.42, 0.66, -0.15]}}}),
        shot(5.5, ["chapala", -0.7, 1.5, 2.0], ["chapala", 0, 1.42, 0], to=["chapala", -0.55, 1.5, 1.75], fov=32, says=("", "Bear what is dear and what is bitter, his father had said."), do={"chapala": {"clip": "Idle", "bend": 0.25}}),
        shot(5.0, [-0.8, 0.72, -0.3], [0.95, 1.02, -0.15], to=[-0.6, 0.7, -0.25], fov=34, speaker="angada", says=("Angada", "I told you to stay alive, Laghu."), do={}),
        shot(8.0, [-2.8, 1.5, -2.8], [0.2, 0.7, 0.2], to=[-5.2, 3.8, -5.6], till=[0.2, 0.8, 0.8], fov=42, says=("", "Then he carried him back in his own arms. He did not say one word, all that long way."),
             do={"s1": {"kneel": 1, "slowly": True}, "s2": {"kneel": 1, "slowly": True}, "s5": {"kneel": 1, "slowly": True}, "chapala": {"kneel": 1, "slowly": True, "bend": 0.4}}, fx=[[0.8, "sound:conch", -10.0, 0.7]]),
    ])
    L.film("ending",
           ("council", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 100 and 101", "Then Ravana's spear struck down Lakshmana, and Rama wept over him. \"Where in the world would I find another brother?\" he said. Hanuman brought the mountain of herbs a second time, and Lakshmana opened his eyes. For Laghu it came too late."))
    L.temples((1, "naga"), (2, "split_gate"), (3, "guardian", 1.4), (0, "lion_guard"))
    return L


@level
def final():
    L = Level("c5_90_final", 90, 5, "Rama and Ravana", [(0, 0, 10), (8, 22, 9), (-6, 42, 9), (0, 74, 15)], realm="field", sky=("morning", "clouds"),
              source="Valmiki's Ramayana, Yuddha Kanda 102 to 108, and a side story", intro="Ravana has mounted his chariot, and the sun has gone dark. This is the battle for which the world was waiting.", goal="Guard Rama's back")
    L.film("opening", ("hanuman", [0.5, 0.45, 0.6], [0.5, 0.4, 0.95], "Valmiki's Ramayana, Yuddha Kanda 102", "Ravana fought from a chariot, and Rama stood upon the ground. So Indra sent down his own, with its green horses, and Matali to drive it. Matali looked at Angada, who had cleared its road. \"Your grandfather sees you,\" he said."))
    gate(L, 3, 30)
    L.lamp("sun", "The Hymn to the Sun", 0, 6, 2)
    L.lamp("back", "Behind the Chariot", 2, 6, -5)
    L.folk(0, ARMY + " king:f2d2a4 hanuman", 8, turn=120, arc=260)
    L.talk("back", "rama", 0, [
        ("rama", "Angada. When I face him, his ten strongest guards will come from behind me, wearing one body."),
        ("angada", "They will not reach you, my lord. I swear it on my father's name."),
        ("rama", "Then I shall not look back."),
        ("rama", "I took your father from you. I have never asked you to forgive me."),
        ("angada", "No, my lord."),
        ("rama", "I do not ask it now. But I would have you know that I have never forgotten it. Today I put my life into the hands of Vali's son, and I am not afraid."),
        ("?", [["My father gave me into your care. Today you are in mine. Go.", "rama", "(Rama bows his head to him, and strings his bow.)"], ["I think that he would have loved you, my lord, had he lived.", "rama", "I hope that one day I shall be worthy of that."]]),
    ], calls="Angada, son of Vali. Come here to me, before it begins.")
    L.leave("rama")
    L.card("hymn", "The Heart of the Sun", "Valmiki's Ramayana", "Yuddha Kanda 105", "Before the last fight Rama is tired. The sage Agastya comes to him and teaches him the Aditya Hridayam, the hymn to the sun. Rama says it three times, looking at the sun, and his weariness leaves him.\n\nThousands of people still recite it every morning.", "council", [0.5, 0.3, 0.6])
    L.step("line", "field", "The Last Field", 1, "Defeat the rakshasas around the chariots", **{"from": L.at(0, 0, 8), "to": L.at(2, 0, 2)}, wide=15, kinds=["warrior", "brute", "archer", "warrior", "scout", "sorcerer"], most=5, need=15, cries=["For Laghu!", "For Jatayu!", "For Sita!"], done=("The field falls silent", "Both armies have lowered their weapons. In the midst of them are two chariots. There has never been a battle like this, and there never will be."))
    L.fight("back1", "At His Back", 2, "sorcerer brute archer warrior brute scout", "Let no one reach Rama", done=("Rama has not looked back", "Not once."))
    L.boss("tenfaced", 3, "Defeat the Ten-Faced Guard", lamp="back", ring=16.0)
    L.card("ravanafalls", "The Arrow That Came Back", "Valmiki's Ramayana", "Yuddha Kanda 107 and 108", "Whenever Rama cuts off one of Ravana's heads, another grows. Matali, his driver, reminds him of the arrow that Brahma made. Wind is in its feathers, fire and sun in its point, and Mount Meru in its weight.\n\nIt goes through Ravana's heart, takes his life, falls into the earth and then, quietly, returns to the quiver. Rama lets Vibhishana mourn. \"Enmity ends with death,\" he says. \"He is my brother now as much as yours.\"", "ravana", [0.45, 0.4, 0.5], when=["stage:won"])
    L.ending("The Tenth Mask", "For the last one the gods had nothing to give him. He struck down his own grief, with his bare hand.", kicker="End of Chapter Five")
    L.film("ending",
           ("council", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 109", "The gods rained flowers, and the whole host wept for joy. Vibhishana wept for his brother. \"Death ends all enmity,\" said Rama. \"Give him the fire of a king.\" And Angada, son of Vali, bowed his head."))
    L.d["duel"] = L.at(3)
    # Yuddha Kanda 108: Matali reminds him, the arrow of Brahma, the fall, the silence
    L.epilogue(3, {
        "angada": {"at": [-0.6, -5.2], "face": [0, 0], "clip": "Idle"},
        "gold": {"look": "chariot:indra", "at": [-9.5, 0], "face": [0, 0]},
        "black": {"look": "chariot:ravana", "at": [9.5, 0], "face": [0, 0]},
        "rama": {"rides": "gold", "at": [0.25, -0.35], "bow": True, "clip": "Sword_Idle"},
        "matali": {"look": "prince", "tint": "ffe2b0", "rides": "gold", "at": [-0.42, 0.42], "crown": True},
        "ravana": {"rides": "black", "at": [0, -0.2], "bow": True, "clip": "Sword_Idle"},
        "arrow": {"look": "arrow", "at": [0, -30, 0], "hidden": True},
    }, [
        shot(4.0, ["angada", 1.5, 0.9, 2.3], ["angada", 0, 0.95, 0], to=["angada", 1.0, 1.0, 1.7], fov=34, sky=["dusk", "clouds"], do={"angada": {"eyes": [0, 3, 6], "clip": "Idle", "kneel": 1}}, fx=[[0.1, "sound:wind"], [1.8, "clash", [-7, 3.2, 0], 1.0, [7, 3.4, 0]]]),
        shot(6.0, [-3.0, 1.3, -13.5], [0, 2.5, 0], to=[1.5, 1.0, -11.5], fov=52, do={"rama": {"pose": ["Bow_Draw", 0.35, 1.05]}, "ravana": {"pose": ["Bow_Draw", 0.35, 1.05]}, "angada": {"clip": "Idle", "kneel": 1}},
             fx=[[0.4, "clash", [-8, 2.9, 0], 1.4, [8, 3.3, 0]], [1.3, "clash", [-8, 2.9, 0], 1.4, [8, 3.3, 0]], [1.8, "clash", [-8, 2.9, 0], 1.6, [8, 3.3, 0]], [2.9, "clash", [-8, 2.9, 0], 1.4, [8, 3.3, 0]], [3.3, "clash", [-8, 2.9, 0], 2.0, [8, 3.3, 0]], [4.6, "clash", [-8, 2.9, 0], 2.4, [8, 3.3, 0]]],
             says=("", "For seven days and nights they had fought without rest, and neither had prevailed.")),
        shot(8.0, ["ravana", 1.0, 1.0, 3.0], ["ravana", 0, 1.62, 0], to=["ravana", 0.5, 1.15, 2.3], fov=36, speaker="ravana", do={"ravana": {"pose": [], "clip": "Idle_Talking", "eyes": "rama"}}, fx=[[0.2, "sound:growl0", -4.0, 0.6]],
             says=("Ravana", "You have cut off my head a hundred times, son of Dasharatha, and a hundred times it has grown again. What will you do when your arrows are spent?")),
        shot(8.0, ["matali", -1.3, 1.55, 1.6], ["matali", 0.1, 1.5, 0], to=["matali", -1.0, 1.55, 1.3], fov=40, speaker="matali", do={"matali": {"clip": "Idle_Talking", "eyes": "rama"}, "rama": {"pose": [], "clip": "Idle", "eyes": "matali"}},
             says=("Matali, driver of Indra", "Why do you fight him as though you did not know, my lord? Loose the arrow of Brahma. The hour that the gods appointed for his death has come.")),
        shot(8.0, ["rama", 1.5, 1.3, 1.9], ["rama", 0.1, 1.45, 0.2], to=["rama", 1.0, 1.4, 1.5], fov=38, do={"rama": {"pose": ["Bow_Draw", 0.3, 0.98], "eyes": "ravana"}, "arrow": {"show": True, "draw": "rama", "glow": [0.05, 0.7]}, "matali": {"clip": "Idle"}},
             fx=[[0.3, "sound:conch", -8.0, 0.8], [5.0, "sound:ward", -4.0, 0.7]], says=("", "The wind is in its feathers. Fire and the sun are in its point. Its weight is the weight of Mount Meru.")),
        shot(2.6, ["ravana", 0.7, 1.5, 1.9], ["ravana", 0, 1.7, 0], to=["ravana", 0.45, 1.6, 1.5], fov=34, do={"ravana": {"pose": [], "clip": "Idle", "eyes": "rama"}, "arrow": {"glow": [0.7, 0.8]}}, fx=[[0.2, "sound:heartbeat"], [1.4, "sound:heartbeat"]]),
        shot(1.0, ["rama", 1.9, 1.35, 0.7], ["rama", 0, 1.45, 0.1], fov=36, do={"rama": {"pose": ["Bow_Draw", 1.05, 1.12]}, "arrow": {"glow": [0.8, 1.0]}}, fx=[[0.75, "sound:swing0", 0.0, 0.6]]),
        shot(1.5, ["arrow", 0.55, 0.3, -1.7], ["arrow", 0, 0.05, 1.5], fov=52, ease=False, do={"rama": {"pose": ["Bow_Draw", 1.12, 1.5]}, "arrow": {"draw": -1, "go": ["ravana", 0, 1.42, 0.35], "over": 1.5, "ease": False, "glow": [1.0, 1.3]}}, fx=[[0.02, "sound:bolt", -2.0, 0.6]]),
        shot(3.2, ["ravana", 1.9, 0.9, 2.6], ["ravana", 0, 1.4, 0], to=["ravana", 2.3, 0.7, 3.0], fov=40, do={"arrow": {"show": False}, "ravana": {"act": "Hit_Chest", "speed": 0.35, "clip": "Dizzy"}}, fx=[[0.02, "flash", [0, 0, 0], 1.0], [0.03, "quake", [11, 0, 0], 1.0], [0.05, "sparks", ["ravana", 0, 1.4, 0.3], 2.0], [0.05, "sound:roar", 0.0, 0.5]]),
        shot(4.6, [2.6, 0.7, -7.0], ["ravana", 0, 0.9, 0], to=[3.2, 0.6, -6.2], fov=46, do={"ravana": {"clip": "Idle", "lies": 2.0, "go": [9.6, 0, -2.7], "wait": 0.6, "over": 2.0, "falls": 1, "face": [0, -2.6]}}, fx=[[2.6, "quake", [10.8, 0, -2.7], 0.8], [2.62, "dust", [10.4, 0.2, -2.7], 1.2], [2.64, "dust", [11.6, 0.2, -2.7], 1.2], [2.7, "embers", [11.0, 0.3, -2.7], 1.6]]),
        shot(6.5, [9.0, 1.0, -6.6], [5, 1.4, 0], to=[5.5, 3.6, -12.5], till=[0, 1.5, 0], fov=48, sky=["morning", "clear", 4.0], do={"rama": {"pose": [], "clip": "Idle", "eyes": [11.0, 0, -2.7]}, "angada": {"kneel": 0, "clip": "Idle", "go": [-0.6, 0, -5.2], "eyes": [11.0, 0, -2.7]}},
             fx=[[0.5, "sound:wind"], [3.2, "petals"], [3.4, "sound:conch", -4.0, 1.0]], says=("", "The bow slipped from his hand, and the king of the rakshasas fell from his chariot to the earth. The wind blew sweet, and the sun gave light again.")),
        shot(6.5, ["angada", 1.5, 1.45, 2.3], ["angada", -0.6, 1.4, 0], to=["angada", 1.2, 1.45, 2.0], fov=40, speaker="rama", do={"rama": {"show": True, "go": ["angada", -1.35, 0, 0.4], "over": 0.01, "face": "angada", "eyes": "angada", "clip": "Idle_Talking"}, "angada": {"face": [-3.2, 2], "eyes": "rama"}},
             says=("Rama", "I heard you behind me, through all ten of its faces. I did not look back, son of Vali.")),
        shot(5.0, ["angada", -0.35, 1.5, 2.1], ["angada", 0, 1.48, 0], to=["angada", -0.3, 1.5, 1.8], fov=36, do={"rama": {"clip": "Idle"}, "angada": {"clip": "Idle_Talking", "bend": 0.12}}, says=("Angada", "There was no need, my lord.")),
        shot(6.0, [-2.0, 2.2, -9.5], [1.5, 1.4, -2], to=[-4.0, 7.5, -17], till=[1, 1.0, 0], fov=46, do={"angada": {"clip": "Idle", "bend": 0.0, "eyes": [11.0, 0, -2.7]}, "rama": {"eyes": [11.0, 0, -2.7]}}),
    ])
    L.temples((1, "hero_stone", 1.2), (2, "lanka_temple", 0.8), (3, "lanka_tower"), (0, "terrace_ruin"))
    return L

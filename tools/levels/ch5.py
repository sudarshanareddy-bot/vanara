"""Chapter 5, The War of Lanka: the last offer of peace, and the war that follows its refusal."""
from kit import level, Level, LANKA, CITY

ARMY = "runner:c0a070 jambavan:c8a080 chapala:e8703c runner:f0d890 runner:b8a0c8 runner"
FIELD = dict(realm="field")


def gate(L, i, dz=17):
    """The southern gate of Lanka behind station i."""
    L.build("lanka_gate", i, 0, dz, 3.14 if dz > 0 else 0.0, 1.0)
    for x in (-13.6, 13.6, 23.4, -23.4):
        L.build("lanka_wall", i, x, dz, 3.14 if dz > 0 else 0.0, 1.0)


@level
def court():
    L = Level("c5_65_court", 65, 5, "Ravana's Court", [(0, 0, 7), (2, 20, 6), (-6, 38, 8), (0, 62, 11)], realm="lanka", sky=("night", "clear"),
              source="Valmiki, Yuddha Kanda 41, and the Ramcharitmanas (the foot)", intro="Before the first arrow flies, the law of kings asks for one last offer of peace. Rama has chosen who will carry it.", goal="Carry Rama's message to Ravana")
    L.film("opening",
           ("council", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 41", "The vanaras stood at the four gates of Lanka. But Rama remembered the duty of a king: before war, one last offer of peace. \"Go, son of Vali,\" he said. \"Leap their walls, stand before Ravana, and give him my words without fear.\""))
    gate(L, 0, -13)
    L.build("lanka_hall", 3, 0, 24, 3.14, 1.4)
    for q in [(1, -6, 2), (1, 6, 2), (2, -8, 3), (2, 8, 3)]:
        L.build("pillar", *q, 0.0, 1.0)
    L.lamp("gate", "Inside the Southern Gate", 0, 5, 1)
    L.lamp("steps", "The Steps of the Hall", 2, 5, -4)
    L.step("reach", "way1", "The Street of Lamps", 1, "Walk through the city of your enemy", done=("The City of Ravana", "White towers, golden doors, lamps in every window. Ten thousand rakshasas look down at one enemy, and no one speaks."))
    L.fight("prince", "A Son of Ravana", 2, "brute", "Answer the prince who bars your way", done=("The way is open", "He laid hands on an envoy. No one else in the street asks Angada his business."))
    L.folk(1, "rakshasa general rakshasa rakshasa", 5.6, turn=20, arc=300)
    L.d["halls"] = [{"at": L.at(3), "deep": 12.5, "wide": 8.6, "cloth": "7a0c10", "stone": "5a332a"}]
    L.d["land_look"] = {"paved": 2.0, "grass": 0.0, "slab": [0.36, 0.2, 0.15]}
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
    L.card("message", "The Last Envoy", "Valmiki", "Yuddha Kanda 41", "Rama sends Angada over the wall of Lanka with a final message: give back Sita or fight. Angada stands before Ravana, blazing like a fire, names himself and gives the message word for word. Ravana, furious, tells his men to seize him.\n\nThe words about Vali come from the Ramcharitmanas, where Ravana asks after his old friend, and Angada answers that he may soon ask him in person.", "ravana", [0.45, 0.4, 0.5])
    L.step("foot", "foot", "The Foot of Angada", 3, "Let nobody move your foot", begin="Set your foot down", lost="Your foot has been moved. Set it down again", rounds=[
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
    L.card("foot", "The Foot That Nobody Moved", "Later tradition", "Ramcharitmanas, Lanka Kanda 34 and 35", "Valmiki does not have this scene. It comes from Tulsidas, who wrote the Ramcharitmanas in the sixteenth century, and it is the best known story about Angada. He sets his foot down in Ravana's court and stakes Sita on it. Indrajit and all the champions try and fail. When Ravana himself rises, Angada tells him to clasp Rama's feet instead, and Ravana turns back, ashamed.\n\nTo this day \"Angad's foot\" is what people in India call something that cannot be moved.", "ravana", [0.4, 0.5, 0.4])
    L.step("seized", "seize", "Four Take Hold of Him", 3, "Let them take hold of you", hint="Leap, with all four of them")
    L.film("ending",
           ("angada", [0.5, 0.5, 0.9], [0.5, 0.4, 0.6], "Valmiki, Yuddha Kanda 41", "He rose with four rakshasas hanging from his arms, and shook them off, and they fell before their king. Then he set his foot on the summit of the palace, and it broke like a mountain peak struck by lightning."),
           ("angada", [0.5, 0.4, 0.6], [0.45, 0.35, 0.5], "Valmiki, Yuddha Kanda 41", "\"I am Angada!\" he cried, and all of Lanka heard him. The last offer of peace had been made, and it had been refused. Now there would be war."))
    L.ending("The Last Offer", "It had been made, and refused. Now there would be war.")
    L.temples((1, "palace_tower"), (1, "lion_guard"), (2, "lanka_tower"), (2, "guardian", 1.3), (3, "lanka_tower"), (0, "naga"))
    return L


@level
def roof():
    L = Level("c5_66_roof", 66, 5, "The Broken Roof", [(0, 0, 8), (12, 18, 7), (-2, 34, 8), (-14, 50, 7), (2, 66, 8), (-4, 90, 9)], realm="lanka", sky=("night", "clear"),
              source="Valmiki, Yuddha Kanda 41", intro="He came down on the palace roof with all four of them hanging on. Now the whole city is awake.", goal="Get out of Lanka")
    for q in [(0, 11, 5, -1.6), (1, -12, 2, 1.4), (2, 13, 4, -1.4), (4, 13, 2, -1.6)]:
        L.build("lanka_hall", *q, 0.9)
    L.build("lanka_gate", 5, 0, 17, 3.14, 1.0)
    for q in [(1, 6, 4), (2, -7, 4), (3, 7, 3), (4, -8, 0)]:
        L.build("pillar", *q, 0.0, 1.0)
    L.lamp("palace", "The Palace Yard", 0, 5, -3)
    L.lamp("garden", "The Garden Wall", 3, 5, -4)
    L.step("stand", "shake", "Hanging On", 0, "Shake them off", tries=5, quick=1.1, begin="Stand", who=[["The first one", "warrior", "I have got his leg!"], ["The second one", "warrior", "I have got the other one!"], ["The third one", "brute", "I am on his back!"]], done=("They let go", "It is a long way down, and they have time to think about it."))
    L.step("marks", "peak", "The Peak of the Palace", 0, "Stamp on the great peak until it breaks", what="stone", by="blow", blows=4, marks=[L.at(0, 0, 4)], done=("It goes past Ravana's window", "He is standing at the window at the time."))
    L.card("peak", "The Roof of the Palace", "Valmiki", "Yuddha Kanda 41", "Four rakshasas seize Angada, and he lets them. Then he leaps to the top of the palace with all of them hanging on his arms, and the speed of it shakes them off. He stamps on the high peak of the roof, and it breaks and falls while Ravana looks on.\n\nAngada calls out his own name and flies back to Rama. The poem says that Ravana was very angry, and also that he saw his own end in it.", "angada", [0.5, 0.4, 0.5])
    L.fight("yard", "Every Lamp Is Lit", 1, "warrior scout archer warrior", "Break through the palace yard", done=("Bells", "They are ringing every bell in Lanka. For you. You feel quite honoured."))
    L.step("marks", "roofs", "Over the Roofs", 2, "Run for the wall before the ring closes", what="garland", secs=36, begin="Run", marks=[L.at(2, 3, 4), L.at(2, -4, 6), L.at(3, 3, -3), L.at(3, -2, 3), L.at(3, 4, 6), L.at(4, -4, -4), L.at(4, 0, 2)], late="Cut off. Back over the garden wall", guards=[], done=("They are all behind you", "And getting louder."))
    L.fight("elite", "Prahasta's Own", 4, "brute warrior sorcerer archer warrior scout", "Break the last guard", done=("One gate left", "It is locked. It is also not very high."))
    L.step("stand", "gate_hold", "Unmoving", 5, "Stand while they charge you, so that the others can open the gate", tries=5, quick=1.15, begin="Turn round and stand", who=[["Gate captain", "brute", "Now! All together!"], ["Lancer", "warrior", "For Ravana!"]], done=("The gate is open", "They have run themselves tired against you. Now you know that you can do this whenever you like."))
    L.stand("sugriva", 5, 2, 4)
    L.talk("home", "sugriva", 5, [
        ("sugriva", "What did he say?"),
        ("angada", "No."),
        ("sugriva", "You were gone for three hours. For \"no\"?"),
        ("angada", "He offered me a chair, uncle. And an army. To be avenged on you."),
        ("sugriva", "...And?"),
        ("angada", "I told him about the time when father carried him under his arm."),
        ("sugriva", "(He laughs. Then he does something he has never done, and puts his arm round Angada's shoulders, and leaves it there.)"),
    ], place=False, title="Three Hours for \"No\"", calls="Nephew! Over here! Are you whole?")
    L.ending("No", "In the morning the gates of Lanka will open.")
    L.temples((1, "palace_tower"), (2, "naga"), (3, "lanka_temple", 0.8), (4, "palace_tower"), (0, "lion_guard"))
    return L


@level
def firstday():
    L = Level("c5_67_firstday", 67, 5, "First Day of Battle", [(0, 0, 9), (4, 24, 10), (-4, 48, 10), (0, 76, 13)], realm="field", sky=("morning", "clear"),
              source="Valmiki, Yuddha Kanda 43 and 44", intro="The gates open. So many come out that the sound of their feet arrives before they do.", goal="Hold the southern gate")
    gate(L, 3, 26)
    L.lamp("camp", "The Southern Camp", 0, 6, 1)
    L.lamp("middle", "The Middle of the Field", 2, 6, -4)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.talk("orders", "nila", 0, [
        ("nila", "One order from Rama: nobody takes the shape of a man in battle. So we know who is who."),
        ("laghu", "I cannot take any shape. I am just this."),
        ("angada", "That is the best shape there is. Laghu, you hold the left. Slings behind the rocks. When I shout, you shout."),
        ("laghu", "What do I shout?"),
        ("angada", "It does not matter. Loudly."),
    ], calls="They are opening the gate, prince.", others=[("laghu", -2.2, 2.2)])
    L.leave("nila", "laghu")
    L.step("line", "push", "The Southern Line", 1, "Push the line towards the gate", **{"from": L.at(0, 0, 6), "to": L.at(2, 0, 2)}, wide=13, kinds=["warrior", "warrior", "scout", "archer"], most=4, need=12, done=("They give ground", "The first time in a thousand years that anybody has pushed them back towards that gate."))
    L.card("firstnight", "The Night Battle", "Valmiki", "Yuddha Kanda 43 and 44", "The first day of the war ends in single combats, and Angada's is with Indrajit, Ravana's son. The fighting goes on into the night, when nobody can tell friend from enemy in the dust.\n\nAngada kills Indrajit's horses and driver and smashes his chariot. The gods and sages praise him for it. Indrajit, ashamed and furious, makes himself invisible.", "angada", [0.5, 0.5, 0.6])
    L.step("marks", "drums", "Their Drums", 2, "Break the war drums", what="drum", by="blow", blows=2, marks=[L.at(2, -5, 2), L.at(2, 5, 3), L.at(2, 0, 6)], guards=L.foes(2, "warrior brute archer scout", 7), done=("Out of step", "Without the drums they bump into each other."))
    L.boss("indrajit", 3, "Bring down Indrajit's chariot", lamp="middle", ring=14.5)
    L.ending("He Is Not Gone", "He stands in the ruin of his chariot and looks at Angada for a long moment. Then there is nobody there. That is worse.")
    L.temples((0, "tower_c"), (1, "hero_stone"), (3, "guardian", 1.3))
    return L


@level
def serpents():
    L = Level("c5_68_serpents", 68, 5, "Serpent Arrows", [(0, 0, 9), (12, 18, 7), (2, 36, 8), (-14, 48, 7), (-4, 64, 8)], realm="field", sky=("night", "clear"),
              source="Valmiki, Yuddha Kanda 45 to 49, and a side story", intro="Arrows come out of an empty sky, and turn into snakes.", goal="Hold the ring round Rama and Lakshmana")
    L.rise(4, 7, 26, 7)
    L.lamp("ring", "The Ring", 0, 6, 1)
    L.lamp("cliff", "Under the Nest", 3, 5, -4)
    L.d["folk"] += [{"at": L.at(0, -1.2, 3), "yaw": 90, "look": "prince", "tint": "7f93a8", "lies": True}, {"at": L.at(0, 1.4, 3.6), "yaw": 100, "look": "prince", "lies": True}]
    L.folk(0, "runner:c0a070 king:f2d2a4 jambavan runner:e0dcd0 chapala", 6.6, turn=120, arc=250, clip="Idle_Hurt")
    L.talk("bound", "vibhishana", 0, [
        ("vibhishana", "They breathe. Do not touch the arrows. They are alive."),
        ("angada", "I was one of the ten he sent up to look for the archer. I looked everywhere. There was nothing there. I should have found him."),
        ("vibhishana", "Nobody finds my nephew when he does not want it. Listen to me. Those who are bound will wake or they will not. Those who stand will be needed either way."),
        ("?", [["Then let us stand.", "vibhishana", "Yes. Like that."], ["What if they do not wake?", "vibhishana", "Then somebody must still stand here and say that they did not come through."]]),
    ], calls="Angada! Come here. Quickly. Mind the snakes.")
    L.card("nagapasha", "The Serpent Arrows", "Valmiki", "Yuddha Kanda 44 to 46", "Invisible, Indrajit shoots Rama and Lakshmana with arrows that become serpents and bind them from head to foot. Rama had sent ten leaders of the vanaras up to search the sky for him, Angada among them, but in that darkness they found nobody.\n\nThe brothers lie bound on the field. The whole army weeps, and Indrajit goes home to tell his father that the war is won.", "search", [0.5, 0.6, 0.6])
    L.step("defend", "ring1", "The Ring", 0, "Hold the ring round the brothers", at=L.at(0, 0, 3.2), what="hut", name="Rama and Lakshmana", hp=360, every=20, begin="Take your place in the ring",
           waves=[L.wave(0, "scout warrior ghoul ghoul", 8.6, 20), L.wave(0, "archer warrior brute scout", 8.6, 70), L.wave(0, "sorcerer ghoul ghoul warrior warrior", 8.6, 0)], lost="They break through. You throw them back out. Again",
           done=("A quiet", "In it you hear something small and high, from the cliff. Something is crying for its mother."))
    L.step("marks", "snakes", "On the Way Up", 3, "Strike the serpents off the rocks", what="chain", by="blow", blows=2, marks=[L.at(2, -3, 3), L.at(2, 4, 2), L.at(3, 3, 3), L.at(3, -3, 2)], guards=L.foes(3, "ghoul ghoul scout", 5), intro="Serpents are climbing towards an eagle's nest. Nobody would blame you for not looking.", done=("They drop, hissing", "Three to go. You can see the nest now."))
    L.step("carry", "eggs", "The Nest", 4, "Put the chicks back into the nest", items=[L.at(4, -4, 1), L.at(4, 4, 2)], to=[L.at(4, 0, 3) + [0]], what="nest", name="A frightened chick", pace=0.9, done=("Two open beaks", "They think that you are their mother. It is a little embarrassing."))
    L.step("defend", "nest", "Nobody's Business", 4, "Keep the serpents from the nest", at=L.at(4, 0, 3), what="hut", name="The nest", hp=260, every=18, begin="Stand over the nest", waves=[L.wave(4, "ghoul ghoul ghoul", 8.6, 60), L.wave(4, "ghoul scout ghoul ghoul scout", 8.6, 0)], lost="They are almost in the nest. Again", done=("Grey in the east", "A wind comes up out of nowhere. It smells of honey, and of very high places."))
    L.step("gift", "garuda", "The King of Birds", 4, "Look up", area=L.at(4, 0, -4) + [5], gives="garuda", says="You had two princes to guard and the end of the world to worry about. And you climbed a cliff for my small cousins. Come. There is work in the sky.", sky={"time": "morning", "weather": "clear"}, done=("Garuda's wings", "They open with the dawn, and they are very large, and they are yours, for now."))
    L.ending("The Wind Lifts the Sea", "Every serpent on the field has stopped moving. They are all looking the same way: up.")
    L.temples((1, "hero_stone", 1.2), (2, "court_wall_broken"), (3, "guardian"), (4, "naga"))
    return L


@level
def wings():
    L = Level("c5_69_wings", 69, 5, "Garuda's Wings", [(0, 0, 9), (16, 20, 6), (0, 44, 8), (-18, 62, 7), (4, 84, 9)], realm="lanka", sky=("morning", "clear"),
              source="Valmiki, Yuddha Kanda 50, and a side story", gift="garuda", intro="Garuda comes down like a second sunrise, and every serpent on the field runs for the water.", goal="Fly with Garuda")
    for q in [(1, 10, 6, 1.2), (2, -14, 2, 1.0), (3, -9, 8, 1.2)]:
        L.build("lanka_tower", q[0], q[1], q[2], 0.4, q[3])
    L.lamp("field", "Where the Brothers Lay", 0, 6, 1)
    L.lamp("towers", "Among the Towers", 2, 5, -4)
    L.stand("rama", 0, -2, 3)
    L.stand("lakshmana", 0, -3.6, 1)
    L.talk("friend", "rama", 0, [
        ("rama", "He touched our faces, and the wounds closed. I asked him who he was."),
        ("rama", "\"A friend,\" he said. \"You will know the rest when you have won.\""),
        ("lakshmana", "He also said that a vanara had been up a cliff all night over a bird's nest."),
        ("angada", "It was on the way."),
        ("rama", "No, it was not."),
    ], place=False, title="A Friend", calls="Angada. We are whole. Look.")
    L.leave("rama", "lakshmana")
    L.card("garuda", "The Friend from the Sky", "Valmiki", "Yuddha Kanda 50", "A great wind comes up, the sea shakes and the trees fall. The serpents that bind the brothers see Garuda and flee into the water. He strokes the faces of Rama and Lakshmana, and their wounds close, and they are stronger than before.\n\nRama asks him who he is. I am your friend, he answers, your own breath moving outside you. Do not wonder about it now. You will understand when the war is over.", "jatayu", [0.5, 0.4, 0.7])
    a, b, c, d = L.at(1), L.at(2), L.at(3), L.at(4)
    L.step("flight", "canyon", "The Canyon of Towers", 0, "Fly behind Garuda", rings=[L.at(0, 4, 10) + [6], a + [11], L.at(1, -4, 12) + [15], b + [12], L.at(2, -10, 8) + [9], c + [13], L.at(3, 10, 10) + [17], d + [10]], begin="Spread your wings", bolts=4.0,
           done=("You can fly", "You had always suspected it."))
    L.step("marks", "coils", "In the Coils", 4, "Cut the captains free", what="chain", by="blow", blows=2, marks=[L.at(4, -4, 2), L.at(4, 4, 2), L.at(4, 0, 5)], guards=L.foes(4, "ghoul ghoul scout ghoul", 6), done=("They breathe", "\"Was that Garuda?\" \"Yes.\" \"Was that YOU?\""))
    L.step("flight", "last", "The Last Serpent", 4, "Drive the last serpent out of the sky", rings=[L.at(4, -6, -8) + [8], c + [14], L.at(3, -4, -12) + [18], b + [16], L.at(2, 8, -6) + [12], a + [15], L.at(1, -8, -10) + [10], L.at(0, 0, 6) + [7]], foe={"name": "The last serpent", "body": "spy", "blows": 3, "says": ["Not the wings!", "Not again!"]}, begin="After it", bolts=3.0,
           done=("The sky is empty", "It is a very good sky, now that nobody is in it."))
    L.fight("landing", "Those Who Came to Collect the Dead", 0, "warrior warrior brute scout archer", "Surprise the rakshasas who thought that it was over", done=("They thought that Rama was dead", "They had brought a cart."))
    L.ending("One Feather", "Garuda goes back into the sun. One feather stays in Angada's hand, and it is never quite cold. No rope and no poison will hold him any more.")
    L.temples((0, "lion_guard"), (1, "palace_tower"), (2, "lanka_temple", 0.9), (4, "lanka_tower"), (3, "naga"))
    return L


@level
def vajra():
    L = Level("c5_71_vajra", 71, 5, "Vajradamshtra", [(0, 0, 9), (10, 20, 8), (-4, 38, 8), (0, 66, 13)], realm="field", sky=("day", "clear"),
              source="Valmiki, Yuddha Kanda 53 and 54, and later tradition", intro="The general with teeth like diamonds comes for Angada's gate. He has a hobby. He likes to wear other people's faces.", goal="Meet Vajradamshtra")
    gate(L, 3, 26)
    L.lamp("gate", "Angada's Gate", 0, 6, 1)
    L.lamp("rocks", "Among the Rocks", 2, 5, -5)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.talk("faces", "chapala", 0, [
        ("chapala", "He came up to the watch this morning. He looked exactly like Nila. He said, \"Open the line, the prince wants it.\""),
        ("angada", "How did they know?"),
        ("chapala", "He said please."),
        ("angada", "Something that wore a face. With teeth like diamonds."),
        ("chapala", "Prince? What is it?"),
        ("angada", "Something that somebody told me over a plate of lentils."),
    ], calls="Prince. It is about Nila. The one who is not Nila.")
    L.ally("chapala")
    L.step("alike", "nilas", "Which One Is Nila?", 1, "Find the real Nila", look="chapala", tint="e8703c", verb="Clap him on the shoulder", right="Ow! Who else would I be?", wrong="Closer, prince, closer!",
           rounds=[{"at": [L.at(1, -3, 2), L.at(1, 0, 4), L.at(1, 3, 2)], "sign": "shadow", "foes": [["warrior"] + L.at(1, -4, 4), ["scout"] + L.at(1, 4, 4)]}, {"at": [L.at(1, -4, 1), L.at(1, -1.5, 4), L.at(1, 1.5, 4), L.at(1, 4, 1)], "sign": "smoke", "foes": [["brute"] + L.at(1, 0, -4), ["warrior"] + L.at(1, -5, 4)]}], done=("Found him", "He is very offended that you had to look."))
    L.step("line", "gateline", "The Line at the Gate", 2, "Turn the line", **{"from": L.at(1, 0, 4), "to": L.at(3, 0, -12)}, wide=12, kinds=["warrior", "scout", "warrior", "archer", "brute"], most=4, need=11, done=("A road opens through them", "At the end of it somebody is standing on a chariot, smiling. The smile throws sparks."))
    L.boss("vajradamshtra", 3, "Bring down Vajradamshtra", lamp="rocks", ring=14.5)
    L.card("vajra", "The Diamond Teeth", "Valmiki", "Yuddha Kanda 53 and 54", "Vajradamshtra, \"he with the diamond fangs\", comes out by the southern gate and meets Angada there. They fight with trees and rocks, then with swords, then on their knees, exhausted. Angada springs up like a snake that has been struck with a stick, and takes off his head with one stroke.\n\nThe Adhyatma Ramayana gives the same name to the rakshasa who once tricked the sage Shuka.", "angada", [0.55, 0.5, 0.5], when=["stage:won"])
    L.ending("Something Came Loose", "Far away on Lanka's wall a spy puts his hand to his chest. Something in there has come loose, and he does not know why.")
    L.film("ending",
           ("council", [0.4, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 57 and 58", "Prahasta came next, who commanded all of Ravana's armies. He was Nila's. Nila did it with a rock as big as a house. For once it was exactly the right shape."),
           ("ravana", [0.5, 0.45, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 59", "Then Ravana himself took the field, and nobody could stand before him. Rama broke his bow, and broke his crown, and then lowered his own. \"You are tired,\" he said. \"Go home and rest. Come back tomorrow.\" Angada had never seen anybody win like that."))
    L.temples((1, "terrace_ruin"), (3, "guardian", 1.3), (2, "naga"))
    return L


@level
def giant_walks():
    L = Level("c5_76_rally", 76, 5, "The Giant Walks", [(0, 0, 9), (12, 20, 8), (0, 38, 9), (-14, 54, 8), (0, 72, 10)], realm="field", sky=("morning", "clouds"),
              source="Valmiki, Yuddha Kanda 60 and 66", intro="Kumbhakarna has stepped over the wall. He did not climb it. He stepped over it. The whole army is running away.", goal="Turn the army round")
    L.film("opening", ("ravana", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 60", "Ravana had a brother who slept for six months at a time. They woke him with drums and conches, and a thousand elephants walked over him. At last one eye opened, as wide as a gate."))
    gate(L, 4, 22)
    L.lamp("rear", "The Rear of the Army", 0, 6, 1)
    L.lamp("mid", "The Trampled Field", 2, 6, -4)
    L.hazard("rocks", 2, 16, 1.8, 13, when=["done:t_run", "!done:wall"])
    L.hazard("rocks", 4, 14, 1.5, 13, when=["done:rally2", "!done:wall"])
    L.talk("run", "nala", 0, [
        ("nala", "Run! It is as tall as... I measured it. I wish that I had not measured it."),
        ("angada", "Where are you running to, Nala?"),
        ("nala", "The bridge! Home!"),
        ("angada", "And what will you say there, when they ask you where the others are?"),
        ("nala", "...I had not measured that."),
    ], calls="Prince! Other way! RUN THE OTHER WAY!")
    L.card("rally", "What Will You Tell Them?", "Valmiki", "Yuddha Kanda 66", "When Kumbhakarna comes out, the vanaras drop everything and run. Some leap into the sea, some climb trees, some hide in caves. It is Angada who stops them. Have you forgotten who you are, he calls, and what families you come from? Where will you run to? Even at home your wives will laugh at you.\n\nThey run again, and he turns them again. In the end they stand.", "council", [0.5, 0.5, 0.7])
    L.step("marks", "rally1", "Against the Tide", 1, "Stop those who are running", what="scared", marks=[L.at(1, -4, 2), L.at(1, 4, 1), L.at(1, 0, 5), L.at(2, 5, -4)], each=[["Runner", "But it is so BIG!"], ["Old bear", "I am only going to fetch something."], ["Laghu", "I was not running, prince. I was... yes. I was running."], ["Mainda", "If you go, I go."]], done=("Four, then twelve", "Each one that turns round turns another."))
    L.fight("cover", "They Hunt the Runners", 2, "warrior scout warrior archer brute", "Protect the ones who are running", done=("They saw it", "It is harder to run away from somebody who is not running."))
    L.step("marks", "rally2", "Louder", 3, "Turn the rest of the army", what="scared", marks=[L.at(3, -4, 3), L.at(3, 4, 3), L.at(3, 0, -3), L.at(2, -5, 5), L.at(3, 0, 5)], each=[["Soldier", "What do we tell our families?"], ["Nila", "Ha! I was going the wrong way? It is very smoky."], ["Dvivida", "Where is my brother? Then I am going there too."], ["Cook", "I have a ladle!"], ["Jambavan", "I have been standing here all the time, child. But go on. It is a good speech."]], done=("Your voice is gone", "You do not need it any more. They are shouting for you."))
    L.step("line", "wall", "An Army at Your Back", 4, "Drive them back to the wall", **{"from": L.at(3, 0, 2), "to": L.at(4, 0, 8)}, wide=14, kinds=["warrior", "warrior", "archer", "scout", "brute"], most=5, need=13, begin=0.4, cries=["What will we tell them?", "That we STOOD!", "Again! Again!"], done=("The ground shakes", "It is not the army. The army has stopped. Everybody is looking up."))
    L.ending("They Stood", "In front of them something bends down to see what is making all that noise.")
    L.film("ending", ("kishkindha", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 67", "The giant knocked Sugriva down and carried him off under one arm, as Vali had once carried Ravana. From the walls people threw flowers. Sugriva woke, bit off the giant's nose and both his ears, and jumped. Angada caught him. Neither of them ever mentioned it again."))
    L.temples((1, "hero_stone", 1.2), (2, "tower_c"), (4, "lion_guard", 1.2))
    return L


@level
def kumbhakarna():
    L = Level("c5_78_kumbha", 78, 5, "Kumbhakarna", [(0, 0, 9), (8, 20, 8), (-4, 38, 8), (0, 68, 15)], realm="field", sky=("evening", "clear"),
              source="Valmiki, Yuddha Kanda 63 and 67", intro="He told his brother that this war was wrong. Then he put on his armour and came to die in it. That makes him worse to fight.", goal="Face Kumbhakarna")
    gate(L, 3, 28)
    L.lamp("camp", "The Broken Camp", 0, 6, 1)
    L.lamp("step", "A Footprint", 2, 6, -5)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.d["ponds"] = [L.at(2, 10, 4) + [4.5, 0.5]]
    L.hazard("rocks", 1, 14, 2.0, 13, when=["done:t_right", "!done:ropes"])
    L.talk("right", "vibhishana", 0, [
        ("vibhishana", "He is my brother. The only one of us who ever told Ravana to his face that he was wrong."),
        ("angada", "Then why does he fight?"),
        ("vibhishana", "He said: \"You were right, little brother, and you go. Somebody has to stay with him, even now.\""),
        ("angada", "How do we stop him?"),
        ("vibhishana", "Bring him to his knees. Rama will do the rest. And Angada... be quick. He hates being tired."),
    ], calls="Prince of the vanaras. Before you go to him.")
    L.leave("vibhishana")
    L.card("kumbha", "The One Who Stayed", "Valmiki", "Yuddha Kanda 63 and 67", "Kumbhakarna scolds Ravana before he fights for him: you listened to no one, and now you reap it. But a brother in trouble is a brother. He goes out alone, eats vanaras by the handful, fells Sugriva and shrugs off mountain tops.\n\nRama takes off his arms, then his legs, and at last his head, with arrows. It falls on the gates of Lanka and breaks them.", "ravana", [0.4, 0.5, 0.6])
    L.step("carry", "ropes", "Ropes", 1, "Bring the ship's ropes to the squads", items=[L.at(1, -4, 2), L.at(1, 4, 3), L.at(0, 0, 6)], to=[L.at(2, 0, 2) + [0]], what="snare", name="Ship's rope", pace=0.75, each=[["nala", "Forty strands. It should hold for... a little while."]], done=("Three ropes, sixty hands", "Everybody has gone very quiet."))
    L.fight("body", "His Bodyguard", 2, "warrior brute archer warrior sorcerer brute", "Clear the way to the giant", done=("Nobody left but him", "He is sitting on a tower, to get his breath back."))
    L.boss("kumbhakarna", 3, "Bring Kumbhakarna to his knees", lamp="step", ring=16.0)
    L.ending("He Was Very Tired", "Nobody cheers for long. Vibhishana sits by him until it is dark.")
    L.temples((1, "terrace_ruin"), (3, "palace_tower"))
    return L


@level
def narantaka():
    L = Level("c5_79_narantaka", 79, 5, "Narantaka", [(0, 0, 9), (-8, 20, 8), (6, 38, 8), (0, 66, 14)], realm="field", sky=("day", "clear"),
              source="Valmiki, Yuddha Kanda 69", intro="Ravana's son rides a white horse, fast as thought. He goes through whole companies without slowing down.", goal="Stop Narantaka")
    gate(L, 3, 27)
    L.lamp("line", "Behind the Line", 0, 6, 1)
    L.lamp("tracks", "Hoof Prints", 2, 5, -5)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.talk("go", "sugriva", 0, [
        ("sugriva", "Seven hundred. In the time it takes to say a prayer. Nobody can get near him."),
        ("sugriva", "Angada."),
        ("angada", "Yes, uncle?"),
        ("sugriva", "I have never asked you this. I had no right to. I do not know if I have it now."),
        ("angada", "Ask."),
        ("sugriva", "Go and stop him."),
        ("angada", "Yes, uncle. You see? It was easy."),
    ], calls="Nephew. Come here a moment.")
    L.leave("sugriva")
    L.escort("wounded", "The Broken Company", 1, 0, "Bring the wounded captain back to the line", "soldier", hp=170, pace=2.5, waves=[(0.4, 1, "warrior scout warrior")], asks="Leave me. He will be back.", thanks="He is so fast, prince. You do not see the lance. You only see that you have been hit.", danger="Riders!", done=("He is safe", "Now it is your turn."))
    L.step("marks", "lances", "Forest of Lances", 2, "Break the lances planted in the ground", what="banner", by="blow", blows=1, marks=[L.at(2, -4, 2), L.at(2, 4, 3), L.at(2, 0, 5), L.at(2, 0, -3)], guards=L.foes(2, "warrior archer brute warrior", 7), done=("Hoofbeats", "The whole field moves out of his way. You do not."))
    L.step("stand", "empty", "Empty Hands", 2, "Let him throw", tries=4, quick=1.25, begin="Put down your weapon", who=[["Narantaka", "warrior", "You there! Where is your weapon?"], ["Narantaka", "warrior", "Then die like that!"]], done=("The lance breaks on his chest", "It breaks like a reed. For the first time in his life Narantaka reins in his horse."))
    L.boss("narantaka", 3, "Bring down Narantaka", lamp="tracks", ring=15.5)
    L.card("narantaka", "Throw It at Me", "Valmiki", "Yuddha Kanda 69", "Narantaka rides through the vanara army with a shining lance, and nobody can even lift a tree in time. Sugriva sends Angada, who walks out without any weapon at all. Why do you kill common soldiers, he says. Throw it at me.\n\nThe lance, sharp as a thunderbolt, breaks on Angada's chest. He kills the horse with the flat of his hand. Narantaka strikes him on the head, he staggers, and comes back. One blow of his fist to the heart ends it. The gods shout in the sky.", "angada", [0.5, 0.45, 0.5], when=["stage:won"])
    L.ending("Even the Gods Shouted", "He has killed the horse as well. That is the part that he will dream about.")
    L.film("ending",
           ("search", [0.5, 0.6, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 73 and 74", "Then came the night when Indrajit loosed a weapon that nobody can stand against, and the whole army lay on the field like cut grass. Old Jambavan, blind with blood, asked just one thing. \"Is Hanuman alive?\" He was. \"Then we all are,\" said Jambavan."),
           ("hanuman", [0.5, 0.5, 0.5], [0.5, 0.4, 0.95], "Valmiki, Yuddha Kanda 74", "Hanuman flew to the Himalaya for four herbs. He could not tell which plants they were, so at dawn he came back with the mountain. The scent of it rolled over the field. And they all sat up."))
    L.temples((1, "carved_base"), (2, "hero_stone"), (3, "lion_guard", 1.2))
    return L


@level
def falsesita():
    L = Level("c5_85_falsesita", 85, 5, "The False Sita", [(0, 0, 9), (12, 18, 7), (2, 36, 8), (-14, 48, 7), (-2, 66, 9)], realm="field", sky=("dusk", "clouds"),
              source="Valmiki, Yuddha Kanda 81 to 84, and a side story", intro="Indrajit rode out with Sita in his chariot and killed her in front of everybody. The whole army has stopped.", goal="Find out what really happened")
    L.lamp("tent", "Where Rama Fell", 0, 6, 1)
    L.lamp("mist", "The Field of Lies", 3, 5, -4)
    L.d["folk"] += [{"at": L.at(0, -1, 3.4), "yaw": 100, "look": "prince", "tint": "7f93a8", "lies": True, "when": ["!done:truth"]}]
    L.folk(0, "prince king:f2d2a4 jambavan hanuman runner", 6.6, turn=130, arc=230, clip="Idle_Hurt", when=["!done:truth"])
    L.talk("lie", "vibhishana", 0, [
        ("vibhishana", "It is not true."),
        ("angada", "Hanuman saw it. He was as near as I am to you."),
        ("vibhishana", "Hanuman saw something. I know my brother. He would burn Lanka down before he let anybody touch her. He loves her, in his way. It is a dreadful way."),
        ("angada", "Then what lies out there on the ground?"),
        ("vibhishana", "I can tell you, but nobody here will believe a rakshasa tonight. You need light. Honest light."),
    ], calls="Angada. Listen to me. Nobody else will.")
    L.card("falsesita", "The Death of Maya-Sita", "Valmiki", "Yuddha Kanda 81 to 84", "Indrajit makes a false Sita by magic, sets her in his chariot, and kills her before Hanuman's eyes. Hanuman stops the battle and brings the news. Rama falls like a tree cut at the root.\n\nVibhishana comes in, looks round, and says that it is as impossible as the sea drying up. It was a trick to win time: while the vanaras weep, Indrajit has gone to the grove of Nikumbhila to finish a sacrifice.", "search", [0.5, 0.5, 0.6])
    L.fight("way", "They Do Not Stop for Grief", 1, "warrior scout sorcerer warrior archer", "Clear the way to the rise", done=("A bare hill", "Like the one on Rishyamukha. The sky behind it is just beginning to think about morning."))
    L.step("gift", "surya", "One Honest Hour", 2, "Pray for light", area=L.at(2, 0, 4) + [5], gives="surya", says="I remember you. You asked for nothing, the last time. Ask now.", sky={"time": "morning", "weather": "mist"}, done=("Surya's sunlight", "It is the same as it was. Everything else is different."))
    L.step("alike", "friends", "A Field Full of Lies", 3, "Find the true friends among the false", look="runner", verb="Take his hand", right="Prince! It is me! It is really me!", wrong="Closer...",
           rounds=[{"at": [L.at(3, -3, 2), L.at(3, 0, 4), L.at(3, 3, 2)], "sign": "shadow", "foes": [["ghoul"] + L.at(3, -4, 4), ["warrior"] + L.at(3, 4, 4)]}, {"at": [L.at(3, -4, 0), L.at(3, -2, 4), L.at(3, 2, 4), L.at(3, 4, 0)], "sign": "smoke", "foes": [["ghoul"] + L.at(3, -5, 3), ["sorcerer"] + L.at(3, 5, 3)]}], done=("Two real ones", "The others go up like smoke from a bad fire."))
    L.escort("witness", "The One They Will Not Believe", 3, 4, "Take Vibhishana to the place where she fell", "vibhishana", hp=190, pace=2.9, waves=[(0.4, 4, "warrior sorcerer scout"), (0.7, 4, "warrior brute archer")], asks="If I am wrong, I will not come back from there.", thanks="Now. Hold up your light.", danger="My nephew knows that I am here!", done=("There she lies", "In yellow silk. You do not want to look."))
    L.step("marks", "truth", "Under the Light", 4, "Show what it is", what="black_banner", by="surya", marks=[L.at(4, 0, 4)], done=("Smoke", "Only smoke. She was never here. She is alive."))
    L.stand("vibhishana", 4, 3, 3)
    L.talk("grove", "vibhishana", 4, [
        ("vibhishana", "He needed one day in which nobody would look for him. He is in the grove of Nikumbhila. When his fire is fed, no weapon in the world will touch him."),
        ("angada", "How long?"),
        ("vibhishana", "Until noon."),
        ("angada", "Fetch Lakshmana."),
    ], place=False, title="Until Noon")
    L.ending("She Was Never Here", "Somebody runs to tell Rama. Everybody else is already running the other way.")
    L.temples((1, "shrine_carved"), (3, "round_ruin", 0.8), (4, "palace_tower"))
    return L


@level
def nikumbhila():
    L = Level("c5_86_nikumbhila", 86, 5, "Nikumbhila Grove", [(0, 0, 6), (-12, 16, 6), (0, 32, 7), (12, 46, 7), (0, 72, 13)], realm="cursed", sky=("dusk", "mist"),
              source="Valmiki, Yuddha Kanda 84 to 90", gift="surya", intro="In a dark grove, a fire is being fed. When it is full, nobody will be able to touch him.", goal="Reach Indrajit before noon")
    L.d["sky"] = {"time": "evening", "weather": "mist", "changes": []}
    L.d["hides"] += [L.at(1, 4, 0) + [1.7], L.at(1, -4, 3) + [1.7], L.at(2, 5, -3) + [1.7], L.at(2, -5, 2) + [1.7], L.at(3, -5, -2) + [1.7], L.at(3, 4, 5) + [1.6]]
    L.build("lanka_temple", 4, 0, 26, 3.14, 1.0)
    L.lamp("edge", "The Edge of the Grove", 0, 4, 2)
    L.lamp("fire", "Smoke Between the Trees", 3, 5, -4)
    L.stand("lakshmana", 0, -2, 2)
    L.talk("plan", "vibhishana", 0, [
        ("vibhishana", "He will not be where you see him. He never is. There will be shadows, and one of them will be my nephew."),
        ("lakshmana", "Show me which."),
        ("angada", "I will. And I will hold him still."),
        ("lakshmana", "Then I only need one arrow."),
        ("vibhishana", "I taught him to walk, you know. Right here."),
    ], calls="Quietly. We are close.", others=[("lakshmana", -2, 2)])
    L.leave("vibhishana", "lakshmana")
    L.step("sneak", "priests", "The Outer Ring", 1, "Free the prisoners before they are fed to the fire", area=L.at(2, -4, -6) + [16], drum=L.at(2, 4, 3), weakens_boss=False,
           guards=[{"name": "path", "kind": "warrior", "beat": [L.at(1, -4, 1), L.at(1, 4, 2)]}, {"name": "scout", "kind": "scout", "beat": [L.at(2, -5, -3), L.at(2, 5, 0), L.at(2, 0, 5)]}, {"name": "priest", "kind": "sorcerer", "at": L.at(2, 0, 4), "looks": [180, 250]}, {"name": "drummer", "kind": "warrior", "at": L.at(2, 3, 1), "looks": [150, 220]}],
           captives=[{"at": L.at(1, -5, -1), "yaw": 90, "says": "They called my name next.", "tint": "c0a070", "who": "Prisoner"}, {"at": L.at(2, -4, 4), "yaw": 60, "says": "He is at the big fire. He has not slept.", "tint": "e8703c", "who": "Prisoner"}],
           reinforce=[["scout"] + L.at(3, 0, 0), ["warrior"] + L.at(3, 3, 0)], done=("The ring is broken", "The chanting stops, and starts again, faster."))
    L.step("marks", "braziers", "Starve the Fire", 3, "Turn the sunlight on the black altars", what="altar", by="surya", marks=[L.at(3, -3, 2), L.at(3, 3, 3), L.at(3, 0, -3)], guards=L.foes(3, "sorcerer ghoul warrior ghoul", 6), done=("The fire is hungry", "And somebody has got up from it, very angry indeed."))
    L.boss("indrajit2", 4, "Show the real Indrajit, and hold him for Lakshmana's arrow", lamp="fire", ring=14.5)
    L.card("indrajit", "The One Who Beat Indra", "Valmiki", "Yuddha Kanda 84 to 90", "Indrajit means \"he who conquered Indra\". Disturbed before his rite is finished, he fights Lakshmana for three days and three nights. Hanuman carries Lakshmana on his shoulders, and Vibhishana leads the way.\n\nAt last Lakshmana lays an arrow on the string and says: if Rama is truthful and keeps his word, then strike. It takes off Indrajit's head.", "council", [0.5, 0.5, 0.6], when=["stage:won"])
    L.ending("One Arrow", "It only takes one. Vibhishana turns away before it lands.")
    L.temples((1, "naga"), (2, "naga", 1.2), (3, "stone_temple"), (4, "guardian", 1.2))
    return L


@level
def mahaparshva():
    L = Level("c5_87_mahaparshva", 87, 5, "Mahaparshva", [(0, 0, 9), (6, 22, 9), (-4, 44, 8), (0, 72, 14)], realm="field", sky=("evening", "clouds"),
              source="Valmiki, Yuddha Kanda 98, and a side story", intro="The last general at the southern gate. He has an axe that splits the ground.", goal="Win the southern gate")
    gate(L, 3, 27)
    L.lamp("camp", "The Southern Camp", 0, 6, 1)
    L.lamp("gate", "Before the Gate", 2, 6, -4)
    L.folk(0, ARMY, 7, turn=150, arc=220)
    L.talk("left", "laghu", 0, [
        ("laghu", "Eleven of us on the left, and me. That makes twelve. I have counted."),
        ("angada", "You always count."),
        ("laghu", "Somebody has to. Prince, when we are home, what will you do first?"),
        ("angada", "Sleep. And you?"),
        ("laghu", "Untie all the knots in this string. One every day. So that they are used up."),
        ("angada", "Shout loudly, Laghu."),
        ("laghu", "I always shout loudly."),
    ], calls="Prince! The left is ready!")
    L.leave("laghu")
    L.step("line", "last_line", "The Last Line", 1, "Break through to the gate", **{"from": L.at(0, 0, 7), "to": L.at(2, 0, 4)}, wide=14, kinds=["warrior", "brute", "warrior", "archer", "scout"], most=5, need=14, cries=["Hold the left!", "The left is holding!", "For Kishkindha!"], done=("You can touch the gate", "On the left they are still shouting."))
    L.fight("axe_guard", "The Axe Guard", 2, "brute warrior sorcerer brute archer", "Beat the axe guard", done=("Then he comes himself", "The ground opens in front of him as he walks."))
    L.boss("mahaparshva", 3, "Bring down Mahaparshva", lamp="gate", ring=15.5)
    L.card("mahaparshva", "The Last Duel at the Gate", "Valmiki", "Yuddha Kanda 98", "Mahaparshva drives the vanaras back until Angada meets him. Angada throws an iron bar that knocks him senseless off his chariot. He comes to and hits Angada with many arrows, then swings a great axe. Angada steps aside.\n\nThen, filled with anger, and as strong as his father, he strikes him over the heart with his fist. The heart bursts, and Ravana, hearing it, roars.", "angada", [0.5, 0.45, 0.5], when=["stage:won"])
    L.ending("The Left Held", "The gate is won. Angada turns round to tell Laghu.")
    L.film("ending",
           ("grove", [0.5, 0.5, 0.45], [0.5, 0.5, 0.75], "Side story", "Laghu was sitting against the wall as if he were resting. The left had held. There had been twelve of them. The string with the knots was still round his wrist."),
           ("grove", [0.35, 0.5, 0.5], [0.5, 0.45, 0.8], "Side story", "Angada carried him back to Chapala himself. It was a long way, and Laghu weighed almost nothing. Bear what is pleasant and what is not, his father had said. He had not said how."),
           ("council", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 100 and 101", "Then Ravana's spear struck down Lakshmana. Rama sat beside him and wept. \"Where would I find another brother?\" he said. Angada sat down next to him and told him about Laghu. And Hanuman came with the mountain a second time, and Lakshmana opened his eyes. Laghu had been gone too long."))
    L.temples((1, "naga"), (2, "split_gate"), (3, "guardian", 1.4), (0, "lion_guard"))
    return L


@level
def final():
    L = Level("c5_90_final", 90, 5, "Rama and Ravana", [(0, 0, 10), (8, 22, 9), (-6, 42, 9), (0, 74, 15)], realm="field", sky=("morning", "clouds"),
              source="Valmiki, Yuddha Kanda 102 to 108, and a side story", intro="Two chariots meet, and the earth shakes. Somebody has to stand behind Rama.", goal="Guard Rama's back")
    L.film("opening", ("hanuman", [0.5, 0.45, 0.6], [0.5, 0.4, 0.95], "Valmiki, Yuddha Kanda 102", "Rama had no chariot, and Ravana did. So Indra sent his own, with green horses. Its driver looked down at Angada, who had cleared the road for it. \"You have Vali's shoulders,\" he said."))
    gate(L, 3, 30)
    L.lamp("sun", "The Hymn to the Sun", 0, 6, 2)
    L.lamp("back", "Behind the Chariot", 2, 6, -5)
    L.folk(0, ARMY + " king:f2d2a4 hanuman", 8, turn=120, arc=260)
    L.talk("back", "rama", 0, [
        ("rama", "Angada. His ten best will come for my back while I am looking at him."),
        ("angada", "They will not reach it."),
        ("rama", "I know. That is why I shall not look round."),
        ("rama", "I never asked you to forgive me."),
        ("angada", "No, my lord."),
        ("rama", "I am not asking now. I only wanted you to know that I know what it is I am asking of you today."),
        ("?", [["Do not look round, my lord.", "rama", "(He nods, and strings his bow.)"], ["He would have liked you, I think. In the end.", "rama", "(He is silent for a moment.) I hope to deserve that."]]),
    ], calls="Angada. A word, before it begins.")
    L.leave("rama")
    L.card("hymn", "The Heart of the Sun", "Valmiki", "Yuddha Kanda 105", "Before the last fight Rama is tired. The sage Agastya comes to him and teaches him the Aditya Hridayam, the hymn to the sun. Rama says it three times, looking at the sun, and his weariness leaves him.\n\nThousands of people still recite it every morning.", "council", [0.5, 0.3, 0.6])
    L.step("line", "field", "The Last Field", 1, "Keep the field clear for the chariots", **{"from": L.at(0, 0, 8), "to": L.at(2, 0, 2)}, wide=15, kinds=["warrior", "brute", "archer", "warrior", "scout", "sorcerer"], most=5, need=15, cries=["For Laghu!", "For Jatayu!", "For Rama!"], done=("A ring of empty ground", "And in it, two chariots. Nobody on either side is fighting any more. Everybody is watching."))
    L.fight("back1", "Behind Him", 2, "sorcerer brute archer warrior brute scout", "Let nobody through", done=("He has not looked round", "Not once."))
    L.boss("tenfaced", 3, "Beat the Ten-Faced Guard", lamp="back", ring=16.0)
    L.card("ravanafalls", "The Arrow That Came Back", "Valmiki", "Yuddha Kanda 107 and 108", "Whenever Rama cuts off one of Ravana's heads, another grows. Matali, his driver, reminds him of the arrow that Brahma made. Wind is in its feathers, fire and sun in its point, and Mount Meru in its weight.\n\nIt goes through Ravana's heart, takes his life, falls into the earth and then, quietly, returns to the quiver. Rama lets Vibhishana mourn. \"Enmity ends with death,\" he says. \"He is my brother now as much as yours.\"", "ravana", [0.45, 0.4, 0.5], when=["stage:won"])
    L.ending("Goodbye, Father", "The gods had nothing to lend him for the last one. It did not matter. It was only a face.", kicker="End of Chapter Five")
    L.film("ending",
           ("ravana", [0.5, 0.45, 0.45], [0.5, 0.45, 0.95], "Valmiki, Yuddha Kanda 108", "Behind him, Ravana fell. Rama's arrow had gone through him and come back to its quiver, quietly, like somebody coming home late."),
           ("council", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 109", "Vibhishana wept. \"Bury your anger with him,\" said Rama. \"He is my brother now as much as yours.\" And Angada, who had waited two years to hear somebody say that about his father's death, found that he was weeping too."))
    L.temples((1, "hero_stone", 1.2), (2, "lanka_temple", 0.8), (3, "lanka_tower"), (0, "terrace_ruin"))
    return L

extends RefCounted
## Checks of the story kit: files hold together, people come and go, talks can
## be had, left and interrupted, films play and skip, leaves are kept.

var t: Node
var lv: SliceLevel
var h: SliceHero


func _tap(a: String) -> void:
	for down in [true, false]:
		var ev := InputEventAction.new()
		ev.action = a
		ev.pressed = down
		Input.parse_input_event(ev)
		await t._frames(2)


func _go(x: float, z: float) -> void:
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	h.mover.pos = Vector3(x, lv.height_at(x, z), z)
	h.position = h.mover.pos
	await t._frames(3)


func _until(what: Callable, most := 400) -> bool:
	for i in most:
		if what.call():
			return true
		await t.get_tree().process_frame
	return false


## [who, "words"], or ["?", [[his reply, who answers, "words"], …]].
func _line(people: Dictionary, l: Array) -> bool:
	if l[0] == "?":
		return (l[1] as Array).all(func(q): return q[0].length() < 90 and (q.size() == 1 or people.has(q[1]) and q[2].length() < 190)) # one word alone: his answer ends the talk
	return people.has(l[0]) and l[1].length() < 190


func _files() -> void:
	var people := SliceStory.read("people")
	var cards: Dictionary = SliceStory.read("cards").cards
	var pics := SliceStory.read("pictures")
	var book: Array = SliceStory.read("cards").order
	t._check(book.all(func(id): return cards.has(id) and book.count(id) == 1), "every leaf in the book exists, once")
	for id in cards:
		var c: Dictionary = cards[id]
		t._check(c.tag in SliceLoreLeaf.TAG and c.where != "" and pics.has(c.picture) and ResourceLoader.exists(SliceFilm.file(c.picture)), "leaf %s: tag, source and picture" % id)
	for f in DirAccess.get_files_at(SliceStory.DIR):
		var d: Dictionary = SliceStory.read(f.trim_suffix(".json")) if f.ends_with(".json") else {}
		if not d.has("talks"):
			continue
		for talk in d.talks:
			t._check(people.has(talk.who) and talk.lines.all(func(l): return _line(people, l)), "talk %s: speakers known, lines short" % talk.id)
			t._check(not talk.has("card") or cards.has(talk.card), "talk %s: its leaf exists" % talk.id)
			lv.story.holds(talk.when)
		for name_ in d.get("films", {}):
			for p in d.films[name_]:
				t._check(ResourceLoader.exists(SliceFilm.file(p.picture)) and pics.has(p.picture) and p.tag.split(",")[0] in SliceLoreLeaf.TAG, "film %s: picture %s and its source" % [name_, p.picture])
				lv.story.holds(p.get("when", []))
		var here: bool = f == str(lv.plan.d.get("story", lv.plan.id)) + ".json" # places are looked at in the level that is built
		for who in d.get("cast", {}):
			for s in d.cast[who]:
				lv.story.holds(s.when)
				if not here:
					continue
				var at := lv.world.collide(Vector3(s.at[0], lv.height_at(s.at[0], s.at[1]), s.at[1]), 0.4).p as Vector3
				t._check(Vector2(at.x - s.at[0], at.z - s.at[1]).length() < 0.5 and lv.world.rim(at.x, at.z) < -2.0, "%s has free ground at %s" % [who, s.at])
				t._check(lv.lamps.all(func(l): return l.position.distance_to(at) > 1.6), "%s stands clear of the lamps at %s" % [who, s.at])
		for l in d.get("leaves", []):
			t._check(cards.has(l.card), "found leaf %s exists" % l.card)
			if not here:
				continue
			t._check(lv.world.rim(l.at[0], l.at[1]) < -2.0, "leaf %s lies on land" % l.card)
	# whatever stands in the book must be reachable in the levels that are played today
	var given: Array = []
	for ch in SliceChapters.ALL:
		for part in str(ch).split('"'):
			var file := "res://slice/levels/%s.json" % part
			if not part.is_valid_identifier() or not FileAccess.file_exists(file):
				continue
			var words := FileAccess.get_file_as_string(file)
			var tells: String = str(JSON.parse_string(words).get("story", ""))
			if tells != "" and FileAccess.file_exists(SliceStory.DIR + tells + ".json"):
				words += FileAccess.get_file_as_string(SliceStory.DIR + tells + ".json")
			for id in cards:
				if words.contains('"%s"' % id) and words.contains('"card"') or cards[id].get("from", [""])[0] == part:
					given.append(id)
	t._check(book.all(func(c): return c in given), "every leaf in the book can be found: %s" % [book.filter(func(c): return not c in given)])


func run(test: Node, level: SliceLevel) -> void:
	t = test
	lv = level
	h = lv.hero
	var main: Node = t.main
	var story := lv.story
	_files()

	# ---- the opening film, and a new journey from it
	main.films = true
	main.begin_from("start")
	await t._frames(3)
	t._check(main.film.playing() and t.get_tree().paused, "the opening plays before the level")
	t._check(main.film.panels.size() == 6, "all six pages of it")
	main.film.t = 2.0
	main.film._leaf.modulate.a = 1.0
	await _tap("s_interact")
	t._check(main.film.at == 1, "a button turns the page")
	await _tap("s_pause")
	t._check(await _until(func(): return not main.film.playing()), "and another skips the rest")
	await t._frames(6)
	t._check(lv.mode == "play" and not t.get_tree().paused and h.input_enabled, "play begins after it")
	main.films = false

	# ---- the first talk
	await t._frames(5)
	var c: Dictionary = story._cast.get("chapala", {})
	t._check(c.get("fig") != null, "Chapala waits at the start")
	await _go(2.2, 1.6)
	t._check(await _until(func(): return "Talk to Chapala" in lv.hud._prompt), "he can talk to her")
	await _tap("s_interact")
	t._check(not story.talk.is_empty() and not h.input_enabled, "the talk begins")
	await t._frames(110) # the calm camera takes about 1.3 s to lean in
	t._check(story._k > 0.9 and lv.cam.global_position.distance_to(h.position) < 5.0, "the camera leans in")
	for i in 30:
		if story.talk.is_empty():
			break
		await t._frames(12)
		await _tap("s_interact")
	t._check(story.talk.is_empty() and h.input_enabled and "meet" in story.said, "it ends and he is free")
	t._check("vali" in SliceStory.found(), "the talk leaves him a leaf of lore")
	var before := lv.cam.global_position
	await t._frames(200) # and flies back calmly
	t._check(story._k == 0.0 and lv.cam.global_position.distance_to(before) > 2.0, "the camera goes back")
	t._check(await _until(func(): return lv.allies.has("chapala")), "she comes along")

	# ---- picking up a leaf, reading it, closing it
	var l: Dictionary = SliceStory.read("prologue").leaves[0]
	await _go(l.at[0] + 1.0, l.at[1])
	t._check(await _until(func(): return "Read the palm leaves" in lv.hud._prompt), "a bundle can be read")
	await _tap("s_interact")
	await t._frames(3)
	t._check(main.paused and main.menu.page == "leaf" and l.card in SliceStory.found(), "the leaf opens and is his")
	await _tap("s_pause")
	await t._frames(6)
	t._check(not main.paused and not t.get_tree().paused, "and closes again")
	main.toggle_pause()
	main.menu.leaves(main.menu.pause)
	await t._frames(3)
	t._check(main.menu.page == "leaves", "the pause menu lists what he has found")
	main.toggle_pause()
	await t._frames(6)

	# ---- left early
	await _go(5.2, 49.6)
	t._check(await _until(func(): return "Talk to Chapala" in lv.hud._prompt, 700), "she comes down at the old shrine")
	await _tap("s_interact")
	await t._frames(20)
	# a rakshasa comes: hands free at once, and it can be had again later
	var foe := lv._spawn("grunt", h.position + Vector3(5, 0, 0), "test", true)
	foe.state = "chase"
	await t._frames(4)
	t._check(story.talk.is_empty() and h.input_enabled and not "shrine" in story.said, "an enemy breaks it off")
	lv.demons.erase(foe)
	foe.queue_free()
	await t._frames(60)
	t._check(await _until(func(): return "Talk to Chapala" in lv.hud._prompt), "afterwards he can ask again")
	await _tap("s_interact")
	await t._frames(20)
	await _tap("s_pause")
	t._check(story.talk.is_empty() and "shrine" in story.said and not main.paused, "Skip leaves the talk, not the game")

	# ---- the captives freed: brother and sister
	var m: SliceMission = (lv.missions[0] as SliceMission)
	m.recall({"entered": true, "done": true, "free": [0, 1, 2]})
	await t._frames(3)
	t._check("eight" in SliceStory.found(), "seeing the watchers earns their leaf")
	await _go(-32.6, 50.0)
	t._check(await _until(func(): return story.fig_of("laghu") != null and "Talk to Chapala" in lv.hud._prompt, 700), "Chapala and Laghu meet him on the trail")
	await _tap("s_interact")
	await t._frames(10)
	await _tap("s_pause")
	t._check("jewels" in SliceStory.found(), "their news is a leaf too")

	# ---- saved and found again
	lv.progress.save()
	t._check(SliceSave.data.run.story.has("freed") and SliceSave.data.lore.found.size() >= 4, "talks and leaves are in the save")
	var heard: Array = SliceSave.data.run.story.duplicate()
	story.begin([])
	story.begin(heard)
	t._check("freed" in story.said, "and come back with it")

	# ---- the end
	lv.stage = "won"
	await t._frames(3)
	t._check("shuka" in SliceStory.found() and "angada" in SliceStory.found(), "the end earns the last leaves")
	t._check(story.film("ending").size() == 4, "the ending has four pages when the scouts are free")
	m.done = false
	t._check(story.film("ending").size() == 4 and "captive scouts" in story.film("ending")[0].says, "and fits when they were not")
	m.done = true
	main.films = true
	lv.mode = "done"
	lv.finished.emit({"time": 1.0, "kills": 1, "deaths": 0})
	await t._frames(3)
	t._check(main.film.playing(), "the ending plays")
	main.film.skip()
	t._check(await _until(func(): return main.menu.page == "finished"), "then the last page")
	main.films = false

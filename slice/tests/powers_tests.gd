extends RefCounted
## Does a new game give every power? Goes through the levels of slice/chapters.gd in order: tools/check.sh powers
## Fails when a power of devotion/path.json hangs on a level or a task that is not in the journey any more.
## It also prints after each chapter what he has: lamps and steps are counted from the level files, side goals are left out.

var t: Node


func run(tests: Node, lv: SliceLevel) -> void:
	t = tests
	for i in SliceChapters.ALL.size(): # a level started from the map gives what the page promises
		for l in SliceChapters.ALL[i].levels:
			print("    %s: %s" % [l.name, SliceChapters.power_words(i + 1, l)])
			if SliceChapters.ALL[i].has("god"):
				for f in l.parts:
					var gift := str(SlicePlan.open(f).d.gift)
					t._check(gift in ["", SliceChapters.ALL[i].god], "%s begins with the power of its own chapter (%s)" % [f, gift])
	for f in ["rw_brothers", "rw_drowned_fort", "rw_stranger", "rw_river_sails", "rw_smoke_captain", "rw_falling_water", "rw_sleeping_asura", "rw_waiting_fires_4", "rw_stolen_shadows",
			"rw_smallest_builder", "rw_chained_beasts", "rw_far_shore", "rw_stealer_of_faces", "rw_rite_1", "rw_rite_2", "rw_last_1", "rw_last_2", "rw_last_3"]: # the god has come before, and has not gone home yet
		t._check(str(SlicePlan.open(f).d.gift) != "", "%s: he has the power from the first step" % f)
	var was: Dictionary = SliceSave.data
	var kept: Dictionary = lv.devotion.d
	var ways: Dictionary = lv.styles.d
	var files := []
	var tasks := {}
	for c in SliceChapters.ALL:
		for l in c.levels:
			files.append_array(l.parts)
	var book := SliceDevotion.read()
	for f in files:
		t._check(FileAccess.file_exists("res://slice/levels/%s.json" % f), "%s has its file" % f)
		for m in SlicePlan.open(f).d.tasks:
			tasks[str(m.id)] = f
	for p in book.powers:
		if not p.get("built", true) or not p.by.has("done"):
			continue
		var on := str(p.by.done)
		if on.begins_with("level:"):
			t._check(on.substr(6) in files, "%s comes from a level of the journey (%s)" % [p.name, on.substr(6)])
		else:
			t._check(tasks.has(on), "%s comes from a step of the journey (%s)" % [p.name, on])
	# the whole journey, level after level
	SliceSave.data = {"levels": {}}
	var dv := lv.devotion
	var st := lv.styles
	dv.d = SliceDevotion.SHAPE.duplicate(true)
	st.d = SliceStyles.SHAPE.duplicate(true)
	dv._sum_up()
	var points := {}
	var chapter := 0
	for f in files:
		var plan := SlicePlan.open(f).d
		var had: Array = dv.d.powers.duplicate()
		for l in plan.lamps:
			dv._grow(int(book.deeds.lamp.grows))
		for m in plan.tasks:
			dv.d.deeds.append("help:%s/%s" % [f, m.id])
			dv._grow(int(book.deeds.help.grows))
			if SliceStyles.fight(m) != "":
				st._count("camp:%s/%s" % [f, m.id], int(SliceStyles.book.feats[SliceStyles.fight(m)]))
		for g in plan.camps:
			st._count("camp:%s/%s" % [f, g], int(SliceStyles.book.feats.camp))
		if not plan.boss.is_empty():
			st._count("boss:" + f, int(SliceStyles.book.feats.boss))
		st._count("level:" + f, int(SliceStyles.book.feats.level))
		SliceSave.data.levels[f] = {"done": 1}
		dv._give_powers()
		points[f] = dv.d.powers.duplicate()
		for p in dv.d.powers:
			if not p in had:
				print("    %s: %s" % [f, p])
		if f == SliceChapters.ALL[chapter].levels[-1].parts[-1]:
			chapter += 1
			print("    after chapter %d: %d points of devotion, Bhakti %d, %d flowers, %d lessons" % [chapter, dv.d.points, dv.d.level, st._flowers_open(), st.lessons()])
	for p in book.powers:
		if p.get("built", true):
			t._check(dv.has(p.id), "a new game gives %s" % p.name)
	# a save from the middle: only what was finished is written down, no power yet
	var wrong := []
	for i in range(0, files.size(), 4):
		SliceSave.data = {"levels": {}, "devotion": SliceDevotion.SHAPE.duplicate(true)}
		for f in files.slice(0, i + 1):
			SliceSave.data.levels[f] = {"done": 1}
		dv.begin()
		for p in book.powers:
			if p.get("built", true) and str(p.by.get("done", "")).begins_with("level:") and dv.has(p.id) != (p.id in points[files[i]]):
				wrong.append("%s after %s" % [p.id, files[i]])
	t._check(wrong.is_empty(), "a save from the middle gets what it has earned, and no more %s" % str(wrong))
	for p in book.powers: # and one from the old game
		if p.by.has("once"):
			SliceSave.data = {"levels": {str(p.by.once).substr(6): {"done": 1}}}
			dv.begin()
			t._check(dv.has(p.id), "a save of the old game that won %s has %s" % [p.by.once, p.name])
	SliceSave.data = was
	dv.d = kept
	st.d = ways
	dv._news.clear()
	dv._sum_up()

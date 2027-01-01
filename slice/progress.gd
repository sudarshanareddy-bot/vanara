class_name SliceProgress
extends RefCounted
## What of a journey is remembered, and how the land is put back when it goes
## on. Going on is like waking after a fall: at the last lamp, healed, with the
## slain still slain, broken camps broken and freed scouts free. A fight with a
## chapter's lord that was not finished has not begun.
##
## Three parts of the save (see save.gd):
##   run      the journey under way, in one level; {} when there is none
##   levels   for each level: how often finished, best time, lamps ever lit
##   hero     what stays with Angada for good: gifts won, things seen once

const RUN := {"level": "prologue", "from": "start", "place": "", "at": [], "time": 0.0, "kills": 0, "deaths": 0,
	"slain": [], "camps": [], "more": false, "waves": [], "lamps": [], "missions": {}, "traps": [], "story": [], "weapon": "gada", "bhakti": 30.0}
const RECORD := {"done": 0, "best": 0.0, "falls": 0, "lamps": [], "map": "", "found": []}
const HERO := {"gifts": [], "once": []}
const QUIET := 30.0 ## seconds between saves while nothing special happens

var lv: SliceLevel
var placed := {} ## every rakshasa's post in this journey
var going := false
var keeps := true ## false while a level is tried out from the editor: nothing is saved
var _from := "start"
var _wanted := false
var _t := 0.0


func _init(level: SliceLevel) -> void:
	lv = level


# ------------------------------------------------------------------ asked by menus
func run() -> Dictionary:
	return SliceSave.part("run", {})


func can_continue() -> bool:
	return SlicePlan.exists(str(run().get("level", ""))) and run().get("at") is Array and run().at.size() == 3


func level_record(id := lv.plan.id) -> Dictionary:
	SliceSave.part("levels", {id: {}})
	return SliceSave.fit(SliceSave.data.levels[id], RECORD)


func hero_part() -> Dictionary:
	return SliceSave.part("hero", HERO)


## True only the first time ever: a lore card, a cut scene.
func once(what: String) -> bool:
	return _add(hero_part().once, what)


## A gift that stays for good. True if he did not have it yet.
func gift(what: String) -> bool:
	return _add(hero_part().gifts, what)


func _add(to: Array, what: String) -> bool:
	if what in to:
		return false
	to.append(what)
	want()
	return true


# ------------------------------------------------------------------ begin and go on
## Before the rakshasas take their posts.
func clear() -> void:
	going = false
	_wanted = false
	placed.clear()


## The land stands ready: a new journey from this place.
func begin(place: String) -> void:
	_from = place
	_gifts()
	lv.devotion.begin()
	lv.gifts.begin()
	lv.story.begin()
	going = keeps
	want()


func lamp(id: String) -> SliceLamp:
	for l in lv.lamps:
		if l.id == id:
			return l
	return null


func go_on() -> void:
	var r := SliceSave.fit(run(), RUN)
	_from = r.from
	_gifts()
	lv.devotion.begin()
	var h := lv.hero
	h.weapon = r.weapon if r.weapon in SliceMoves.ORDER else "gada"
	h.arsenal.draw(h.weapon)
	h.bhakti = clampf(r.bhakti, 0.0, h.max_bhakti)
	h.kills = maxi(r.kills, 0)
	h.deaths = maxi(r.deaths, 0)
	lv.elapsed = maxf(r.time, 0.0)
	for l in lv.lamps:
		if l.id in r.lamps:
			l.kindle(true)
	for m in lv.missions:
		if r.missions.get(m.id) is Dictionary:
			m.recall(r.missions[m.id])
	lv.gifts.begin() # before the extras: some of them give him a power again (tests/gifts_tests.gd)
	if lv.pieces and r.missions.get("extra:pieces") is Dictionary:
		lv.pieces.recall(r.missions["extra:pieces"])
	for x in lv.extras:
		if x.id != "" and r.missions.get("extra:" + x.id) is Dictionary:
			x.recall(r.missions["extra:" + x.id])
	lv.traps.recall(r.traps)
	lv.story.begin(r.story)
	for g in lv.plan.camps:
		if g in r.waves or (r.more and r.waves.is_empty() and lv.plan.camps[g].has("more")): # saves before v0.19 knew one such camp
			lv.reinforce(g, false)
	for g in lv.plan.camps:
		if g in r.camps:
			lv.camps_broken.append(g)
	if "boss" in r.camps: # beaten in the middle of a level: he does not come again
		lv.camps_broken.append("boss")
	for d in lv.demons.duplicate():
		if str(d.get_meta("post", "")) in r.slain or d.group in lv.camps_broken:
			lv.demons.erase(d)
			d.queue_free()
	for m in lv.missions:
		m.recount()
	lv.devotion.recall()
	lv.checkpoint = _safe(r.at)
	h.revive(lv.checkpoint)
	lv.woke_at = h.position
	h.invuln = 0.0
	going = true
	_wanted = false


## The land may have changed since: never wake him in a wall or the river.
func _safe(a: Array) -> Vector3:
	var p := Vector3.INF
	if a.size() == 3 and a.all(func(v): return v is float or v is int):
		p = Vector3(a[0], lv.height_at(a[0], a[2]), a[2])
		if lv.world.rim(p.x, p.z) > -2.0:
			p = Vector3.INF
	if p == Vector3.INF:
		for l in lv.lamps:
			if l.lit:
				p = l.at
	return lv.plan.start if p == Vector3.INF else lv.world.collide(p, 0.5).p


func _gifts() -> void:
	lv.hero.max_salves = 3 + mini(hero_part().gifts.filter(func(g): return g.ends_with("_unseen")).size(), 3)
	lv.hero.salves = lv.hero.max_salves
	lv.bag.arm()


# ------------------------------------------------------------------ saving
## Something worth keeping has happened. Saved at the end of this moment, when
## all of it has.
func want() -> void:
	if going and not _wanted:
		_wanted = true
		(func():
			if _wanted:
				save(true)).call_deferred()


func tick(dt: float) -> void:
	_t += dt
	if _t > QUIET and lv._live_demons() == 0 and not lv.hero.dead:
		save()


func save(show := false) -> void:
	_wanted = false
	if not going or lv.stage == "won":
		return
	_t = 0.0
	var left := {}
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead:
			left[d.get_meta("post", "")] = true
	var r := SliceSave.fit(run(), RUN)
	var h := lv.hero
	r.level = lv.plan.id
	r.from = _from
	r.place = where()
	r.at = [lv.checkpoint.x, lv.checkpoint.y, lv.checkpoint.z]
	r.time = lv.elapsed
	r.kills = h.kills
	r.deaths = h.deaths
	r.slain = placed.keys().filter(func(k): return not left.has(k))
	r.camps = lv.camps_broken.duplicate()
	r.more = not lv._reinforced.is_empty()
	r.waves = lv._reinforced.duplicate()
	r.lamps = lv.lamps.filter(func(l): return l.lit).map(func(l): return l.id)
	r.story = lv.story.said.duplicate()
	r.missions = {}
	for m in lv.missions:
		r.missions[m.id] = m.memory()
	if lv.pieces:
		r.missions["extra:pieces"] = lv.pieces.memory()
	for x in lv.extras:
		if x.id != "":
			r.missions["extra:" + x.id] = x.memory()
	r.traps = lv.traps.memory()
	r.weapon = h.weapon if h.weapon in SliceMoves.ORDER else "gada"
	r.bhakti = h.bhakti
	var rec := level_record()
	for l in r.lamps:
		if not l in rec.lamps:
			rec.lamps.append(l)
	_write(show)


func _write(show: bool) -> void:
	if not keeps:
		return
	var good := true
	if SliceSave.checked: # the checks read the file at once
		good = SliceSave.write()
	else:
		good = not SliceSave.failed # how the last one went
		SliceSave.failed = false
		SliceSave.write_later()
	if not good:
		lv.hud.toast("Your progress could not be saved. Is the disk full?")
	elif show:
		lv.hud.saved()


## The level is finished. Told at once, so that closing the game in the last
## scene does not undo it.
func won() -> void:
	if not going:
		return
	going = false
	_wanted = false
	var rec := level_record()
	rec.done += 1
	lv.devotion._give_powers() # what this level gives is his at once, also when the picture goes dark right away
	lv.styles.feat("level", "won")
	if not lv.plan.boss.is_empty():
		lv.styles.feat("boss", "boss")
	if _from == "start" and (rec.best <= 0.0 or lv.elapsed < rec.best):
		rec.best = lv.elapsed
		rec.falls = lv.hero.deaths
	SliceSave.data.run = {}
	_write(false)


## The name of the place where he would wake.
func where() -> String:
	for l in lv.lamps:
		if l.at.distance_to(lv.checkpoint) < 0.6:
			return l.title
	for m in lv.missions:
		if m.area_dist(lv.checkpoint) < 6.0:
			return m.d.title
	return "The start"

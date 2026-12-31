class_name SliceObjectives
extends RefCounted
## What there is to do just now, for everything that shows it: the list on the
## screen, the marks in the world, the small map and the large one. Never more
## than two at once: the next step of the journey, and one other thing. While
## he is in the middle of one of them, only that one has marks. A side goal
## (slice/side.gd) is shown small and always under the main goal.
##
## The steps stand in the level's file under "journey": {do, goal, kind, at, if}.
## "do" is a fact of the story (slice/story.gd) that is true once it is done;
## kind and at follow from it when left out. No journey: the main tasks and the boss.

## One colour and one shape for each kind, the same everywhere.
const KINDS := {
	"story": {"col": Color("ffc24a"), "name": "The next step"},
	"lamp": {"col": Color("ffc24a"), "name": "A lamp to light"},
	"talk": {"col": Color("7df08a"), "name": "Someone to speak with"},
	"camp": {"col": Color("ff5638"), "name": "Rakshasa camp"},
	"quiet": {"col": Color("4fc3ff"), "name": "Stealth mission"},
	"side": {"col": Color("c792ff"), "name": "Side task"},
	"boss": {"col": Color("ff5fb4"), "name": "The lord of this place"},
}

var lv: SliceLevel
var list: Array = [] ## {id, kind, goal, state, at: places to point to, on: does it have marks?}
var steps: Array = []
var fresh := 0.0 ## 1 when the first of the list is new, then fading
var busy: SliceTask ## the task that had the word this frame
var _here := "" ## the camp he stands in
var _first := ""
var _by_order := false


func setup(level: SliceLevel) -> void:
	lv = level
	steps = lv.plan.d.journey.duplicate(true)
	if steps.is_empty():
		_by_order = true
		for g in lv.plan.camps:
			steps.append({"do": "camp:" + g})
		if not lv.plan.boss.is_empty():
			steps.append({"do": "stage:won"})
	steps = steps.filter(_known)


## In a copy that was changed in the editor a camp or lamp may be gone.
func _known(s: Dictionary) -> bool:
	var id: String = s.do.get_slice(":", 1)
	match s.do.get_slice(":", 0):
		"camp": return lv.plan.camps.has(id)
		"lamp": return lv.lamps.any(func(l): return l.id == id)
		"done": return lv._mission(id) != null
		"stage": return not lv.plan.boss.is_empty()
	return s.has("at")


static func colour(kind: String) -> Color:
	return KINDS[kind].col


func tick(dt: float) -> void:
	fresh = maxf(0.0, fresh - dt * 0.4)
	list = []
	if lv.stage == "won":
		return
	var main := _main()
	_offers()
	if lv.stage == "boss":
		main.at = []
		list = [main]
		return
	var hp := lv.hero.position
	var camp := ""
	for g in lv.plan.camps:
		var c: Dictionary = lv.plan.camps[g]
		if not g in lv.camps_broken and Vector2(hp.x - c.at[0], hp.z - c.at[1]).length() < c.burnt + (4.0 if g == _here else 0.0):
			camp = g
	_here = camp
	var here := {}
	if busy and busy.entered:
		here = of_task(busy)
	elif camp != "":
		here = of_camp(camp)
	if not here.is_empty():
		list = [here]
		if not main.is_empty() and main.id != here.id:
			main.on = false
			if here.get("small", false): # a side goal never takes the main goal's place
				main.plain = true
				list = [main, here]
			else:
				list.append(main)
	else:
		if not main.is_empty():
			list = [main]
		var also := _also()
		if not also.is_empty() and also.id != main.get("id", ""):
			list.append(also)
	var now: String = list[0].id if not list.is_empty() else ""
	if now != _first:
		_first = now
		fresh = 1.0


## The step after the last one done: whoever goes past a camp is not sent back.
func _main() -> Dictionary:
	if _by_order: # no journey written down: the first main step that is open. (A camp beaten on the way once made it leap to the boss.)
		for m in lv.missions:
			if m.d.main and not m.done and not m.waits():
				return of_task(m)
	var n := 0
	for i in steps.size():
		if lv.story._fact(steps[i].do):
			n = i + 1
	while n < steps.size() and steps[n].has("if") and not lv.story._fact(steps[n]["if"]):
		n += 1
	if n >= steps.size():
		return {}
	var s: Dictionary = steps[n]
	var id: String = s.do.get_slice(":", 1)
	var o := {}
	match s.do.get_slice(":", 0):
		"camp": o = of_camp(id)
		"done": o = of_task(lv._mission(id))
		"lamp": o = _one(s.do, "lamp", "Light the lamp", [lv.lamps.filter(func(l): return l.id == id)[0].position])
		"stage": o = _one(s.do, "boss", lv.plan.boss.goal, [lv.ground([lv.plan.boss_at.x, lv.plan.boss_at.z])])
		_: o = _one(s.do, "talk", "", [lv.ground(s.at)])
	o.goal = s.get("goal", o.goal)
	o.kind = s.get("kind", o.kind)
	return o


## One thing beside the journey: news from a friend close by, or a mission that is open.
func _also() -> Dictionary:
	var hp := lv.hero.position
	for t in lv.story.d.talks:
		var c: Dictionary = lv.story._cast.get(t.who, {})
		if c.get("spot", -1) < 0 or not lv.story.holds(t.when):
			continue
		var spot: Dictionary = lv.story.d.cast[t.who][c.spot]
		if not lv.story.holds(spot.when): # on the way from one place to the next
			continue
		var at := lv.ground(spot.at)
		if at.distance_to(hp) < 16.0:
			return _one("said:" + t.id, "talk", "Talk to " + SliceStory.whom(t.who), [at])
	var best := {}
	var least := INF
	for m in lv.missions:
		if m.done or m.waits() or m.d.main or (not m.d.side.is_empty() and not m.offered):
			continue
		var far := m.area_dist(hp)
		if (m.entered or far < 4.0 or lv.story.holds(m.d.get("opens", []))) and far < least:
			least = far
			best = of_task(m)
	return best


## A side goal is offered when he comes to its place (slice/side.gd).
func _offers() -> void:
	for m in lv.missions:
		if m.d.side.is_empty() or m.offered or m.waits() or not lv.story.holds(m.d.side.get("when", [])):
			continue
		if m.entered or m.done or SliceSide.place(m).distance_to(lv.hero.position) < float(m.d.side.get("near", 9.0)):
			SliceSide.offer(m)


func _one(id: String, kind: String, goal: String, at: Array, state := "") -> Dictionary:
	return {"id": id, "kind": kind, "goal": goal, "state": state, "at": at, "on": true}


func kind_of(m: SliceTask) -> String:
	return "quiet" if m is SliceMission else "camp" if m is SliceFight else "story" if m.d.main else "side"


func of_task(m: SliceTask) -> Dictionary:
	var at := m.goals()
	if at.is_empty() and m.area_dist(lv.hero.position) > 0.0: # a quiet mission is silent from afar
		at = [m._at(m.d.entry)]
	for x in lv.extras: # the goal lies behind a door that takes him there: the sign leads to the door
		if not at.is_empty() and x.has_method("door_to"):
			var door: Vector3 = x.door_to(at[0])
			if door != Vector3.INF:
				at = [door]
	var state := ""
	if m == busy: # what it says of itself, without its goal
		state = "  ·  ".join(Array(lv.hud._task.trim_prefix(m.d.goal).split("  ", false)).map(func(b): return b.strip_edges()))
	var o := _one("done:" + m.id, kind_of(m), m.d.goal, at, state)
	o.small = not m.d.side.is_empty()
	return o


func of_camp(g: String) -> Dictionary:
	var left := lv.demons.filter(func(d): return is_instance_valid(d) and not d.dead and d.group == g)
	var at: Array = [lv.ground(lv.plan.camps[g].at)]
	if g == _here: # he is there: only the last few need pointing out, or the nearest when nobody is near
		at = left.map(func(d): return d.position)
		if at.size() > 2:
			var hp := lv.hero.position
			at.sort_custom(func(a, b): return a.distance_squared_to(hp) < b.distance_squared_to(hp))
			at = at.slice(0, 1) if hp.distance_to(at[0]) > 9.0 else []
	var goal := "Defeat the hunters in the camp" if SliceOutlaws.here(lv) else "Defeat the rakshasas in the camp"
	for s in steps:
		if s.do == "camp:" + g:
			goal = s.get("goal", goal)
	return _one("camp:" + g, "camp", goal, at, "%d left" % left.size() if not left.is_empty() else "")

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
##
## ONE SOURCE for the place: every entry of the list has "marks", made here and nowhere else. The sign in the world, the
## arrow at the edge, the small map and the large one all read them and work nothing out themselves:
##   {"at": the place, "dist": metres, "up": metres above him (below: negative), "dir": the way to go from here, as one can walk}
## The first is the one that counts. The place is, in this order: the ring on the ground (guide.gd), the line he is at
## (how.json, SliceTask.line_at), the step's own goals(). "look": the main goal is always the same golden sign, "goal";
## everything beside it is small, "side". "zone": [x, z, radius] instead of a place, for a step with "search": true. part=marks level=<id> names every step whose sign is wrong.

## One colour and one shape for each kind, the same everywhere.
const KINDS := {
	"goal": {"col": Color("ffc24a"), "name": "Your goal"},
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
var closing := 0.0 ## seconds for which the goal he has just reached still stands there, ticked off, before the next one comes
var closed := {} ## that goal
var trail: Array[Vector3] = [] ## the way on foot to the main goal, a point every two metres
var _shown := {} ## the main goal as it was a frame ago
var _held := {} ## id -> the place that counted last: of two alike the sign does not leap to and fro
var _dirs := {} ## id -> the direction, turning softly
var _asked_at := Vector3.INF ## where he stood when the way was looked for,
var _asked_to := Vector3.INF ## and where to
var _rest := 0.0 ## seconds until it may be looked for again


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
		main.at = [lv.boss.position] if lv.boss and is_instance_valid(lv.boss) else []
		main.quiet = true # he is seen: a sign only when he is out of the picture
		if lv.hud and lv.hud.point_at != Vector3.INF: # a giant's wound
			main.at = [lv.hud.point_at]
			main.quiet = false
		list = [main]
		_mark(dt, main.id)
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
			list = [main, here] # nothing takes the main goal's place
	else:
		if not main.is_empty():
			list = [main]
		var also := _also()
		if not also.is_empty() and also.id != main.get("id", ""):
			list.append(also)
	var now: String = list[0].id if not list.is_empty() else ""
	if now != _first:
		if _first != "" and not _shown.is_empty() and lv.story._fact(_first):
			closed = _shown
			closing = CLOSES
		_first = now
		fresh = 1.0
	_mark(dt, main.get("id", ""))
	if closing > 0.0 and not lv.in_scene(): # a scene that follows at once does not swallow the moment
		closing -= dt / maxf(Engine.time_scale, 0.1)
		fresh = 1.0
	_shown = list[0].duplicate() if not list.is_empty() else {}


const CLOSES := 1.7
const AHEAD := 7.0 ## the arrow points to where the way on foot is after so many metres


## The places of everything in the list, for all that shows them.
func _mark(dt: float, main_id: String) -> void:
	var hp := lv.hero.position
	for o in list:
		var is_main: bool = o.id == main_id
		o.look = "goal" if is_main else "side"
		var at: Array = o.at if o.on else []
		if is_main:
			var exact := _exact(o)
			if exact != Vector3.INF:
				at = [exact]
		at = at.filter(func(p): return p.is_finite()).map(func(p): return Vector3(p.x, maxf(p.y, minf(lv.height_at(p.x, p.z), p.y + 30.0)), p.z))
		at.sort_custom(func(a, b): return a.distance_squared_to(hp) < b.distance_squared_to(hp))
		if at.size() > 1 and _held.has(o.id): # the one that counted goes on counting until another is clearly nearer
			for i in range(1, at.size()):
				if at[i].distance_to(_held[o.id]) < 1.5 and at[i].distance_to(hp) < at[0].distance_to(hp) + 4.0:
					at.push_front(at.pop_at(i))
					break
		at = at.slice(0, 2)
		if at.is_empty():
			_held.erase(o.id)
		else:
			_held[o.id] = at[0]
		o.at = at
		o.marks = []
		for i in at.size():
			var flat := Vector3(at[i].x - hp.x, 0, at[i].z - hp.z)
			var dir := flat.normalized()
			if i == 0 and is_main:
				_look_for_way(dt, at[0])
				var ahead := _along(AHEAD)
				if ahead != Vector3.INF and flat.length() > 4.0:
					dir = (Vector3(ahead.x - hp.x, 0, ahead.z - hp.z)).normalized()
			if i == 0:
				var was: Vector3 = _dirs.get(o.id, dir)
				if was.length() > 0.5 and dir.length() > 0.5:
					dir = was.rotated(Vector3.UP, was.signed_angle_to(dir, Vector3.UP) * (1.0 - exp(-6.0 * dt))).normalized()
				_dirs[o.id] = dir
			var foot: float = lv.world.floor_at(at[i], 0.1, false).y # a mechanic often names a point over itself: what counts is where one stands
			if at[i].y - foot > 6.0:
				foot = at[i].y
			o.marks.append({"at": at[i], "dist": Vector3(at[i].x, foot, at[i].z).distance_to(hp), "up": foot - hp.y, "dir": dir})
	if list.is_empty() or list[0].marks.is_empty():
		trail.clear()


## Nearer than the step's own place: where the ring lies, or what the line under the goal speaks of.
func _exact(o: Dictionary) -> Vector3:
	if lv.guide and lv.guide.marks() and not lv.guide.aside:
		return lv.guide.place
	if o.id.begins_with("done:"):
		var m := lv._mission(o.id.trim_prefix("done:"))
		if m:
			return m.line_at()
	return Vector3.INF


## The way on foot, looked for again when he or the goal has moved on, and seldom: it costs a few thousandths of a second.
func _look_for_way(dt: float, to: Vector3) -> void:
	_rest -= dt
	var hp := lv.hero.position
	if _asked_to != Vector3.INF and _asked_to.distance_to(to) > 3.0:
		_rest = minf(_rest, 0.0)
	elif _asked_at.distance_to(hp) < 2.5:
		return
	if _rest > 0.0:
		return
	_asked_at = hp
	_asked_to = to
	trail = lv.world.trail(hp, to)
	_rest = 0.5 if not trail.is_empty() and Vector2(trail[-1].x - to.x, trail[-1].z - to.z).length() < 4.0 else 1.5


## The point of the way so many metres on from him; INF: there is none, or he stands at its end and has to climb.
func _along(far: float) -> Vector3:
	if trail.size() < 3:
		return Vector3.INF
	var hp := lv.hero.position
	var at := 0
	for i in trail.size():
		if Vector2(trail[i].x - hp.x, trail[i].z - hp.z).length_squared() < Vector2(trail[at].x - hp.x, trail[at].z - hp.z).length_squared():
			at = i
	if Vector2(trail[at].x - hp.x, trail[at].z - hp.z).length() > 6.0: # he has left it
		return Vector3.INF
	var end := mini(at + int(far / 2.0) + 1, trail.size() - 1)
	return trail[end] if end - at > 1 else Vector3.INF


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
	for m in lv.missions: # where the steps follow one another, the one he is at counts, and nothing else
		if m.d.main and not m.done and not m.waits():
			if m.d.after != "":
				var at := steps.find_custom(func(q): return q.do == "done:" + m.id or m is SliceTalkStep and q.do == "said:" + str(m.d.get("say", "")))
				if at < 0:
					return of_task(m)
				n = at
			break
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
	if m.d.get("search", false) and m.entered: # he has to find it himself: the maps show where to look, and no sign gives it away
		o.zone = m.d.area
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

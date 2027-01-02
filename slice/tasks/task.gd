class_name SliceTask
extends Node3D
## Something to do in a level: one step of its file's "tasks". This is what all
## kinds share; each kind is a script of its own beside this one, in KINDS.
##
## In the file (shared by all): type, id, title, kicker, intro, goal, area
## [x, z, radius], entry [x, z], main (must be done to finish the level),
## after (id of the task or camp that comes first), clear, trees, rocks, hides,
## boughs, fires, stakes, done {title, lore}, gift.
## how: what he has to do, line by line, shown under the goal while the step is the present one (guide.gd). All of them stand
## together in slice/how.json: {level: {step: [lines]}}; docs/MAKING-LEVELS.md, "Telling the player what to do", says what a line is.
## Nothing a task does ends the game: whoever fails may try again at once.

const DIR := "res://slice/missions/"
const FIRST := {"type": "reach", "id": "", "title": "", "kicker": "", "intro": "", "goal": "", "area": [0, 0, 8], "main": false, "after": "",
	"clear": [], "trees": [], "rocks": [], "hides": [], "boughs": [], "fires": [], "stakes": [], "guards": [], "done": {}, "gift": "", "weakens_boss": false, "side": {}, "how": []}

static func kinds() -> Dictionary:
	return {
		"sneak": SliceMission, "reach": SliceReach, "marks": SliceMarks, "chase": SliceChase,
		"escort": SliceEscort, "defend": SliceDefend, "fight": SliceFight,
		"gift": SliceGiftStep, "carry": SliceCarry, "talk": SliceTalkStep, "alike": SliceAlike,
		"line": SliceBattleLine, "stand": SliceStand, "foot": SliceFoot, "seized": SliceSeized, "bout": SliceBout, "champion": SliceChampion, "flight": SliceFlight,
		"scene": SliceSceneStep, "solve": SliceSolve, "span": SliceSpan, "surge": SliceSurge, "remedy": SliceRemedy,
	}

var d := {}
var id := ""
var lv: SliceLevel
var entered := false
var done := false
var offered := false ## a side goal (slice/side.gd): he has been to the place where it is offered
var _waystone: Node3D
var _how := 0 ## the line of "how" he cannot fall behind any more
const TICKS := ["when", "is", "left", "at", "high", "did"]
var _how_read := false
var how_now := -1 ## the line that is lit (tests/how_log.gd)
static var _hows := {}
static var _sums := {} ## the sums in its lines, read once
var _hold := 0.0 ## how long E is held


## From the level's file: the name of a file in slice/missions/, or the task itself.
static func open(what: Variant) -> SliceTask:
	var data: Dictionary = (load(DIR + what + ".json") as JSON).data if what is String else what
	var t: SliceTask = kinds().get(data.get("type", "sneak" if what is String else "reach"), SliceReach).new()
	t.d = SlicePlan.filled(SlicePlan.filled(data, t.first()), FIRST)
	if not t.d.has("entry"):
		t.d.entry = [t.d.area[0], t.d.area[1]]
	t.id = t.d.id
	t.name = t.id
	return t


## What this kind has in the file besides, and what it is when left out.
func first() -> Dictionary:
	return {}


func area_dist(p: Vector3) -> float:
	return Vector2(p.x - d.area[0], p.z - d.area[1]).length() - d.area[2]


## Open ground: only grass and low plants grow here.
func keeps_clear(x: float, z: float) -> bool:
	for c in d.clear:
		if Vector2(x - c[0], z - c[1]).length() < c[2]:
			return true
	return false


# ------------------------------------------------------------------ building
## Before the jungle is scattered, so that it grows round this.
func plant(level: SliceLevel) -> void:
	lv = level
	for t in d.trees:
		lv._grow(t[0], _ground(t[1], t[2]), t[3], fposmod(t[1] * 1.7, TAU), 5.0)
	for r in d.rocks:
		lv._mm_add(r[0], _ground(r[1], r[2]) - Vector3(0, 0.08, 0), r[3], r[4], true)
	for h in d.hides:
		lv.grow_hide(h[0], h[1], h[2])
	if _marked():
		var o: Array = d.side.get("offer", d.entry)
		d.clear.append([o[0], o[1], 1.8])


## After it, when the boughs over the beats can find room.
func plant_boughs() -> void:
	for q in d.boughs:
		lv._grow_over(q[0], Vector3(q[1], 0, q[2]), Vector3(q[3], 0, q[4]))


func build() -> void:
	for f in d.fires:
		_campfire(_ground(f[0], f[1]), f[2] if f.size() > 2 else 0.55)
	for s in d.stakes:
		lv.war_stake(_ground(s[0], s[1]))
	if _marked():
		_waystone = SliceSide.mark(self)
		add_child(_waystone)
		var at := SliceSide.place(self)
		_waystone.position = at
		_waystone.rotation.y = PI * 1.25 # its cloth hangs towards the usual camera
		_waystone.scale = Vector3.ONE * 1.5 # as tall as he is, so that it is seen over the grass
		lv.world.add_box(Vector2(at.x, at.z), Vector2(0.45, 0.45), 0.0, at.y - 0.3, at.y + 2.0)


func _marked() -> bool:
	return not d.side.is_empty() and d.side.get("mark", true)


func _ground(x: float, z: float) -> Vector3:
	return Vector3(x, lv.height_at(x, z), z)


## The place nearest to p where the sea is about so deep, 2.5 m from the others.
func _shallows(p: Array, deep: float, others: Array = []) -> Array:
	for r in range(0, 34):
		for i in maxi(1, r * 5):
			var a := TAU * i / maxi(1, r * 5)
			var x: float = p[0] + cos(a) * r
			var z: float = p[1] + sin(a) * r
			if absf(SliceWorld.WATER - lv.world.height(x, z) - deep) < 0.12 and not others.any(func(o): return Vector2(o[0] - x, o[1] - z).length() < 2.5):
				return [snappedf(x, 0.1), snappedf(z, 0.1)] + p.slice(2)
	return p


func _at(p: Array) -> Vector3:
	return _ground(p[0], p[1])


static func _mat(col: Color, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m


static func _rod(a: Vector3, b: Vector3, r: float, mat: Material, parent: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r * 0.85
	c.bottom_radius = r
	c.height = a.distance_to(b)
	c.radial_segments = 8
	m.mesh = c
	m.material_override = mat
	parent.add_child(m)
	m.position = (a + b) * 0.5
	m.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
	return m


## `size`: 0.55 to cook on, 1 and more a fire that lights a whole fight.
func _campfire(at: Vector3, size := 0.55) -> void:
	var n := Node3D.new()
	n.position = at
	add_child(n)
	var wood := _mat(Color(0.1, 0.06, 0.04))
	for i in 5:
		var a := TAU * i / 5.0
		_rod(Vector3(cos(a), 0.05, sin(a)) * 0.62, Vector3(-cos(a) * 0.1, 0.42, -sin(a) * 0.1), 0.07, wood, n)
	n.add_child(SliceFx.fire(size))
	n.get_children().map(func(q): if q is MeshInstance3D: q.transform = Transform3D(Basis.from_scale(Vector3.ONE * maxf(size / 0.55, 1.0) * 0.8 if size > 0.55 else Vector3.ONE)) * q.transform)
	if size > 0.55:
		for l in n.find_children("*", "OmniLight3D", true, false):
			if l is FlickerLight:
				l.base_energy *= 2.2
				l.omni_range *= 1.7
				if size < 1.2: # wide lights with shadows cost the road fight a fifth of its speed
					l.set_meta("no_shade", true)
				break
	SliceFx.stain(lv, at, 2.6, true)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.4, 0.4), 0.0, at.y - 0.3, at.y + 0.35)


# ------------------------------------------------------------------ playing
## A journey begins: whoever belongs here takes his place.
func start() -> void:
	for g in d.guards:
		_guard(g)


## One of the file's guards: {kind, at, beat, looks, look}.
func _guard(g: Dictionary) -> SliceDemon:
	var path: Array = g.get("beat", [])
	var at: Array = path[0] if not path.is_empty() else g.at
	var who: SliceDemon = null
	if g.has("look"): # not just anyone: his own body and name
		who = SliceDemon.new()
		who.own_look = g.look
	var one := lv._spawn(SlicePlan.rakshasa(g.kind), Vector3(at[0], 0, at[1]), id, false, who)
	lv.fit(one, g)
	one.looks = g.get("looks", []).map(func(a): return deg_to_rad(a))
	one.stand_guard()
	one.beat = path.map(func(p): return Vector3(p[0], 0, p[1]))
	return one


## Must something else be done first?
func waits() -> bool:
	return d.after != "" and not lv.is_done(d.after)


## The places the screen should point to.
func goals() -> Array:
	return [] if done or waits() else [_at(d.entry)]


## How high the thing at one of its goals reaches (y), when it is part of the land
## and cannot be measured there: a tree, say. -INF: nothing known (slice/tops.gd).
func top_of(_goal: Vector3) -> float:
	return -INF


## Every frame. True while he is about this task, so that it owns the objective line.
func tick(_dt: float) -> bool:
	return false


## Every frame while it is the present step: its lines under the goal (d.how), the one he is at lit.
func show_how() -> void:
	if _hows.is_empty():
		_hows = JSON.parse_string(FileAccess.get_file_as_string("res://slice/how.json"))
	if d.how.is_empty() and not _how_read:
		d.how = _hows.get(lv.plan.d.id, {}).get(id, [])
	_how_read = true
	if d.how.is_empty() or done:
		return
	var now := _how
	for i in range(d.how.size() - 1, _how - 1, -1): # a later one that is done takes the earlier ones with it
		if _line_done(d.how[i], false):
			now = i + 1
			if d.how[i].has("once"):
				_how = now
			break
	if now < d.how.size() and ["at", "did", "high"].any(func(k): return d.how[now].has(k)) and _line_done(d.how[now], true): # only the lit one, and it stays ticked
		now += 1
		_how = now
	now = mini(now, d.how.size() - 1)
	while now > 0 and d.how[now].has("if"): # those come only when they are needed
		now -= 1
	var l: Dictionary = d.how[now]
	var shown: Array = d.how.filter(func(q): return not q.has("if") and q.get("part", 0) == l.get("part", 0))
	var lit := shown.find(l)
	how_now = now
	var till := lit
	while till < shown.size() - 1 and not TICKS.any(func(k): return shown[till].has(k)): # nothing ticks this one: the next is his business too
		till += 1
	for q in d.how:
		if q.has("if") and asked(q["if"]) == true:
			l = q
			shown.insert(lit, q)
			till = lit
			break
	lv.guide.steps(shown.map(func(q): return _on_pad(q.say)), lit, true, till)
	if lv.guide._own < Engine.get_process_frames() - SliceGuide.STAYS:
		lv.guide.of = id
	if l.has("spot") and not lv.guide.marks():
		var p: Variant = asked(l.spot[0]) if l.spot[0] is String else _at(l.spot[0])
		if p is Vector3:
			lv.guide.spot(p, l.spot[1], l.spot[2] if l.spot.size() > 2 else "")
	if l.has("ask") and not lv.guide.asks() and (l.ask.size() < 4 or asked(l.ask[3]) == true):
		if l.ask[2] == "hold":
			lv.guide.hold(l.ask[0], l.ask[1])
		else:
			lv.guide.press(l.ask[0], l.ask[1])


## With a pad he aims while the button is down, and lets go (gifts/powers.gd).
static func _on_pad(say: String) -> String:
	return say if not SliceKeys.pad else say.replace("[s_gift], then hold [s_attack]", "Hold [s_gift], then hold [s_attack] too").replace("[s_gift], then [s_attack]", "Hold [s_gift], aim, let go")


## Where the line he is at sends him: its "go" ([x, z] or a sum), its "spot" or "at", or the mechanic it waits for. INF: the
## step's own goals() say it. Only once he is there: from afar the sign leads to the step.
func line_at() -> Vector3:
	if done or waits() or how_now < 0 or how_now >= d.how.size() or (not entered and area_dist(lv.hero.position) > 4.0):
		return Vector3.INF
	var l: Dictionary = d.how[how_now]
	if not _place_of.has(how_now):
		var q: Variant = l.get("go", l.spot[0] if l.has("spot") else l.get("at"))
		if q == null and l.get("is", "") is String:
			if _names == null:
				_names = RegEx.create_from_string("its\\('(\\w+)'\\)")
			var hit := _names.search(l.get("is", ""))
			if hit:
				q = its(hit.get_string(1))
		_place_of[how_now] = q
	var of: Variant = _place_of[how_now]
	var p: Variant = asked(of) if of is String else _at(of) if of is Array else null
	if of is SliceExtra and is_instance_valid(of) and not of.on:
		p = of.sign_at()
		if p.is_finite() and area_dist(p) > 12.0: # it works from elsewhere: that is no place to go to
			p = null
	return p if p is Vector3 and p.is_finite() else Vector3.INF


static var _names: RegEx
var _place_of := {} ## line -> its place, as written


func _line_done(l: Dictionary, now: bool) -> bool:
	if l.has("if"):
		return false
	var h := lv.hero.position
	if l.has("when"):
		return lv.story.holds(l.when)
	if l.has("is"):
		return asked(l.is) == true
	if l.has("left"):
		return lv.pieces != null and lv.pieces.missing(id).size() <= int(l.left)
	if not now:
		return false
	if l.has("at"):
		return Vector2(h.x - l.at[0], h.z - l.at[1]).length() < l.at[2]
	if l.has("high"):
		return h.y > l.high and lv.hero.mover.grounded()
	return l.has("did") and Input.is_action_just_pressed(l.did)


## A small sum in words, asked of the level: "its('pyre').stage >= 1".
func asked(what: String) -> Variant:
	if not _sums.has(what):
		_sums[what] = Expression.new()
		if _sums[what].parse(what) != OK:
			push_error("how.json, %s: %s" % [what, _sums[what].get_error_text()])
	var out: Variant = _sums[what].execute([], self, true)
	if _sums[what].has_execute_failed():
		push_error("how.json, %s, %s: %s" % [id, what, _sums[what].get_error_text()])
		_sums[what].parse("false")
	return out


## For those sums: a mechanic of the level by its id, and where he is.
func its(id_: String) -> Node:
	for e in lv.extras:
		if e.id == id_:
			return e
	return null


func by(at: Variant, r: float) -> bool:
	var p: Vector3 = at if at is Vector3 else _at(at)
	return Vector2(lv.hero.position.x - p.x, lv.hero.position.z - p.z).length() < r


func twin_by(at: Variant, r: float) -> bool:
	var t: Variant = lv.gifts.twin
	var p: Vector3 = at if at is Vector3 else _at(at)
	return is_instance_valid(t) and Vector2(t.position.x - p.x, t.position.z - p.z).length() < r


func fact(part: String) -> bool:
	return lv.story.holds([part])


## He comes to it for the first time: its name on the screen.
func _enter() -> void:
	entered = true
	lv.hud.next_step()
	lv.checkpoint = _at(d.entry)
	if d.title != "" and d.intro != "": # without a tale of its own, its goal at the right is enough
		lv.hud.note("", d.title, d.intro, 3.0, id, true)
	lv.progress.want()


func _finish() -> void:
	if done:
		return
	done = true
	lv.hud.step_over(id)
	lv.devotion.deed("help", id)
	lv.styles.step_over(d)
	lv.checkpoint = lv.world.collide(_at(d.get("ends", d.entry)), 0.5).p
	lv.scouts_freed = lv.scouts_freed or d.weakens_boss
	lv.hero.bhakti = minf(lv.hero.max_bhakti, lv.hero.bhakti + 25.0)
	lv.audio.tone("bell", -4.0, 1.1)
	SliceGoldenSign.solved(self)
	if d.gift != "":
		lv.progress.gift(d.gift)
	if not d.side.is_empty():
		SliceSide.reward(self)
		if _waystone:
			_waystone.get_node("cloth").visible = false
	lv.progress.want()
	if d.done.get("title", "") != "":
		get_tree().create_timer(0.5).timeout.connect(func(): lv.hud.note("", d.done.title, d.done.get("lore", ""), 5.0, id))


## Holding E over something for `secs`. True in the moment it is done.
func _held(what: String, at: Vector3, dt: float, secs := 1.1) -> bool:
	var h := lv.hero
	lv.tip = "Hold [s_interact]  " + what
	if Input.is_action_pressed("s_interact") and h.input_enabled and h._stick().length() < 0.3:
		_hold += dt
		h.turn_towards(at - h.position, dt, 10.0)
		lv.hud.hold(_hold / secs)
		if _hold >= secs:
			_let_go()
			return true
	else:
		_let_go()
	return false


func _let_go() -> void:
	if _hold > 0.0 or lv.hud.held() > 0.0:
		_hold = 0.0
		lv.hud.hold(0.0)


## Rakshasas of this task that still stand.
func foes() -> Array:
	return lv.demons.filter(func(g): return is_instance_valid(g) and not g.dead and g.group == id)


## He struck a blow (c: a line of SliceMoves.M), whether it hit anybody or not.
func struck(_h: SliceHero, _c: Dictionary) -> void:
	pass


## Where a god's power would do something for this step, so that a quick press finds it.
func gift_spots(_what: String) -> Array:
	return []


## He used the gift of a god.
func gifted(_what: String, _from: Vector3, _dir: Vector3, _reach: float) -> void:
	pass


func _send_away(some: Array) -> void:
	for one in some:
		if is_instance_valid(one) and not one.dead:
			lv.demons.erase(one)
			one.queue_free()


## A wave of [kind, x, z], hunting `prey` (him, when there is none).
func _send_wave(line: Array, prey: SliceWard = null) -> Array:
	var out := []
	var more: Array = SliceRanks.fellows(lv, line.map(func(p): return [p[0], Vector3(p[1], 0, p[2])])).map(func(f): return [f[0], f[1].x, f[1].z]) if d.get("fellows", true) else []
	for p in line + more:
		var one := lv._spawn(SlicePlan.rakshasa(p[0]), Vector3(p[1], 0, p[2]), id)
		one.known = lv.hero.position
		one.prey = prey
		out.append(one)
	return out


# ------------------------------------------------------------------ what its guards ask
func at_once() -> int:
	return 2


func roused() -> bool:
	return false


func fury() -> float:
	return 1.0


func shout() -> float:
	return 26.0


func drum_whole() -> bool:
	return false


func drum_spot() -> Vector3:
	return _at(d.entry)


func ring() -> void:
	pass


func on_roused(_who: SliceDemon) -> void:
	pass


# ------------------------------------------------------------------ after a fall, and saving
## He fell: this place is again as it was when he last did something lasting.
func reset() -> void:
	_hold = 0.0


func recount() -> void:
	pass


## What a save keeps of this. Add lasting facts here and in recall().
func memory() -> Dictionary:
	return {"entered": entered, "done": done}


## Puts it back, without the words and sounds of the first time.
func recall(s: Dictionary) -> void:
	entered = s.get("entered") == true
	done = s.get("done") == true
	lv.scouts_freed = lv.scouts_freed or (done and d.weakens_boss)

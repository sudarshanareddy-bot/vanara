class_name SliceTask
extends Node3D
## Something to do in a level: one step of its file's "tasks". This is what all
## kinds share; each kind is a script of its own beside this one, in KINDS.
##
## In the file (shared by all): type, id, title, kicker, intro, goal, area
## [x, z, radius], entry [x, z], main (must be done to finish the level),
## after (id of the task or camp that comes first), clear, trees, rocks, hides,
## boughs, fires, stakes, done {title, lore}, gift.
## Nothing a task does ends the game: whoever fails may try again at once.

const DIR := "res://slice/missions/"
const FIRST := {"type": "reach", "id": "", "title": "", "kicker": "", "intro": "", "goal": "", "area": [0, 0, 8], "main": false, "after": "",
	"clear": [], "trees": [], "rocks": [], "hides": [], "boughs": [], "fires": [], "stakes": [], "guards": [], "done": {}, "gift": "", "weakens_boss": false, "side": {}}

static func kinds() -> Dictionary:
	return {
		"sneak": SliceMission, "reach": SliceReach, "marks": SliceMarks, "chase": SliceChase,
		"escort": SliceEscort, "defend": SliceDefend, "fight": SliceFight,
		"gift": SliceGiftStep, "carry": SliceCarry, "talk": SliceTalkStep, "alike": SliceAlike,
		"line": SliceBattleLine, "stand": SliceStand, "foot": SliceFoot, "seized": SliceSeized, "flight": SliceFlight,
		"scene": SliceSceneStep, "solve": SliceSolve, "span": SliceSpan, "surge": SliceSurge, "remedy": SliceRemedy,
	}

var d := {}
var id := ""
var lv: SliceLevel
var entered := false
var done := false
var offered := false ## a side goal (slice/side.gd): he has been to the place where it is offered
var _waystone: Node3D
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
		_campfire(_ground(f[0], f[1]))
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


func _campfire(at: Vector3) -> void:
	var n := Node3D.new()
	n.position = at
	add_child(n)
	var wood := _mat(Color(0.1, 0.06, 0.04))
	for i in 5:
		var a := TAU * i / 5.0
		_rod(Vector3(cos(a), 0.05, sin(a)) * 0.62, Vector3(-cos(a) * 0.1, 0.42, -sin(a) * 0.1), 0.07, wood, n)
	n.add_child(SliceFx.fire(0.55))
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
	for p in line:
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

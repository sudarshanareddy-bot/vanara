class_name SliceMission
extends Node3D
## A place with a task of its own inside the level, read from a file in
## slice/missions/: guards and their beats, hiding places, captives, a war drum.
## Nothing here ends the game: being seen only makes it a fight or a flight.

const DIR := "res://slice/missions/"

var d := {}
var id := ""
var lv: SliceLevel
var entered := false
var done := false
var seen := false ## has any of them recognised him?
var alarm := false
var captives: Array = [] ## {node, at, says, free}
var drum: Node3D
var drum_cut := false
var _hold := 0.0 ## how long E is held at a captive or the drum
var _called: Array = [] ## whom the drum brought
var _runner_t := 0.0
var _posts := {} ## name of a guard: he himself
var _gone: Array = [] ## the guards already slain at the last checkpoint
var _cry: SliceDemon ## draws breath to call the whole camp
var _cry_t := 0.0
var heat := 0.0 ## seconds he has fought on in their sight
var _blow_t := 0.0 ## a while after his last blow
var _cried := false
var _wave := 0 ## how many times the drum has brought more
var _wave_t := 0.0


static func open(file: String) -> SliceMission:
	var m := SliceMission.new()
	m.d = (load(DIR + file + ".json") as JSON).data
	m.id = m.d.id
	m.name = m.id
	return m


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


## After it, when the boughs over the beats can find room.
func plant_boughs() -> void:
	for q in d.boughs:
		lv._grow_over(q[0], Vector3(q[1], 0, q[2]), Vector3(q[3], 0, q[4]))


func build() -> void:
	for f in d.fires:
		_campfire(_ground(f[0], f[1]))
	for s in d.stakes:
		lv.war_stake(_ground(s[0], s[1]))
	_build_drum(_ground(d.drum[0], d.drum[1]))
	for c in d.captives:
		_build_captive(c)


func _ground(x: float, z: float) -> Vector3:
	return Vector3(x, lv.height_at(x, z), z)


func _mat(col: Color, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m


func _rod(a: Vector3, b: Vector3, r: float, mat: Material, parent: Node3D) -> MeshInstance3D:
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


func _build_drum(at: Vector3) -> void:
	drum = Node3D.new()
	drum.position = at
	drum.rotation.y = 0.5
	add_child(drum)
	var wood := _mat(Color(0.16, 0.08, 0.05))
	var red := _mat(Color(0.33, 0.05, 0.03), 0.7)
	for side in [-1.0, 1.0]:
		_rod(Vector3(-0.55, 0, side * 0.75), Vector3(0.0, 1.75, side * 0.62), 0.07, wood, drum)
		_rod(Vector3(0.55, 0, side * 0.75), Vector3(0.0, 1.75, side * 0.62), 0.07, wood, drum)
	_rod(Vector3(0, 1.72, -0.85), Vector3(0, 1.72, 0.85), 0.06, wood, drum)
	var shell := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.55
	c.bottom_radius = 0.55
	c.height = 0.85
	shell.mesh = c
	shell.material_override = red
	shell.position = Vector3(0, 1.05, 0)
	shell.rotation.z = PI / 2
	drum.add_child(shell)
	for side in [-1.0, 1.0]:
		var skin := MeshInstance3D.new()
		var s := CylinderMesh.new()
		s.top_radius = 0.53
		s.bottom_radius = 0.53
		s.height = 0.03
		skin.mesh = s
		skin.material_override = _mat(Color(0.72, 0.6, 0.43), 0.8)
		skin.position = Vector3(side * 0.435, 1.05, 0)
		skin.rotation.z = PI / 2
		skin.name = "SkinL" if side < 0 else "SkinR"
		drum.add_child(skin)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.5, 0.6), drum.rotation.y, at.y - 0.3, at.y + 1.6)


func _build_captive(c: Dictionary) -> void:
	var at := _ground(c.at[0], c.at[1])
	var n := Node3D.new()
	n.position = at
	n.rotation.y = deg_to_rad(c.yaw)
	add_child(n)
	_rod(Vector3(0, -0.2, -0.26), Vector3(0, 2.25, -0.26), 0.075, _mat(Color(0.15, 0.09, 0.055)), n)
	var who := SliceVanara.new()
	n.add_child(who)
	who.setup("runner", Color(c.get("tint", "ffffff")))
	who.anim_names["idle"] = "Idle_Hurt"
	who.play_clip("Idle_Hurt")
	var rope := _mat(Color(0.5, 0.38, 0.2))
	var bonds := Node3D.new()
	n.add_child(bonds)
	for y in [0.98, 1.06, 1.14]:
		var r := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.24
		t.outer_radius = 0.285
		t.rings = 16
		t.ring_segments = 6
		r.mesh = t
		r.material_override = rope
		r.position = Vector3(0, y, -0.05)
		r.scale = Vector3(1.0, 1.0, 0.95)
		bonds.add_child(r)
	captives.append({"node": n, "who": who, "bonds": bonds, "at": at, "says": c.says, "name": c.get("who", "Vanara scout"), "free": false})


# ------------------------------------------------------------------ playing
func start() -> void:
	for g in d.guards:
		_post(g)


## Puts a guard in his place.
func _post(g: Dictionary) -> void:
	var path: Array = g.get("beat", [])
	var at: Array = path[0] if not path.is_empty() else g.at
	var one := lv._spawn(g.kind, Vector3(at[0], 0, at[1]), id, false)
	one.looks = g.get("looks", []).map(func(a): return deg_to_rad(a))
	one.stand_guard()
	one.beat = path.map(func(p): return Vector3(p[0], 0, p[1]))
	_posts[g.name] = one


## A journey goes on: those already slain then stay slain after a fall too.
func recount() -> void:
	_gone = _posts.keys().filter(func(n): return not _posts[n] in lv.demons)


## Whose places are empty now.
func _empty_posts() -> Array:
	return _posts.keys().filter(func(n): return not is_instance_valid(_posts[n]) or _posts[n].dead)


func left_to_free() -> int:
	return captives.filter(func(c): return not c.free).size()


## The places the screen should point to.
func goals() -> Array:
	if done or area_dist(lv.hero.position) > (12.0 if entered else 18.0):
		return []
	if not entered: # something is going on over there
		return [_ground(d.entry[0], d.entry[1])]
	return captives.filter(func(c): return not c.free).map(func(c): return c.at)


## True while he is about this task, so that it owns the objective line.
func tick(dt: float) -> bool:
	var h := lv.hero
	var near := area_dist(h.position)
	if not entered:
		if near < 3.0 and h.mover.state != "swim":
			entered = true
			_gone = _empty_posts()
			lv.checkpoint = _ground(d.entry[0], d.entry[1])
			lv.hud.story(d.kicker, d.title, d.intro, 4.0)
		return false
	_runner_t -= dt
	if seen:
		send_runner()
	_warm(dt)
	_call_out(dt)
	_waves(dt)
	_hands(dt)
	if done or near > 12.0:
		return false
	var state := "Alarm raised" if alarm else ("Seen" if seen else "Unseen")
	lv.hud.objective("%s  %d / %d    %s" % [d.goal, captives.size() - left_to_free(), captives.size(), state])
	return true


## Hold E: untie a captive, or cut the skin of the drum.
func _hands(dt: float) -> void:
	var h := lv.hero
	if h.dead or not h.mover.grounded() or h.attacking() or not h.takedown.is_empty():
		_hold = 0.0
		return
	var pick := {}
	for c in captives:
		if not c.free and (c.at as Vector3).distance_to(h.position) < 1.9:
			pick = c
	var at_drum := not drum_cut and drum.position.distance_to(h.position) < 2.0
	if pick.is_empty() and not at_drum:
		_hold = 0.0
		return
	if not h._silent_prey().is_empty():
		return # E takes the guard first
	if _pressed(h):
		# nobody unties knots with claws at his back
		lv.tip = "Shake them off before you untie him" if not pick.is_empty() else "Shake them off first"
		_hold = 0.0
		lv.hud.hold(0.0)
		return
	lv.tip = "Hold [s_interact]  Untie the scout" if not pick.is_empty() else "Hold [s_interact]  Cut the drum skin"
	if Input.is_action_pressed("s_interact") and h.input_enabled and h._stick().length() < 0.3:
		_hold += dt
		var to: Vector3 = (pick.at if not pick.is_empty() else drum.position) - h.position
		h.turn_towards(to, dt, 10.0)
		lv.hud.hold(_hold / 1.1)
		if _hold >= 1.1:
			_hold = 0.0
			lv.hud.hold(0.0)
			if not pick.is_empty():
				_free(pick)
			else:
				_cut_drum()
	else:
		_hold = 0.0
		lv.hud.hold(0.0)


## Is somebody on his heels, near enough to stop him?
func _pressed(h: SliceHero) -> bool:
	for g in lv.demons:
		if is_instance_valid(g) and not g.dead and not g.unaware() and g.lost < SliceSenses.LOST and g.position.distance_to(h.position) < 12.0:
			return true
	return false


func _open_skins() -> void:
	drum_cut = true
	for n in ["SkinL", "SkinR"]:
		(drum.get_node(n) as MeshInstance3D).material_override = _mat(Color(0.09, 0.05, 0.035))


func _cut_drum() -> void:
	_open_skins()
	lv.progress.want()
	lv.audio.play_at("swing0", drum.position, -10.0, 1.5)
	lv.hud.toast("The war drum is silenced. Nobody can raise the alarm")


func _free(c: Dictionary) -> void:
	c.free = true
	c.bonds.queue_free()
	lv.audio.play_at("bell", c.at, -12.0, 1.3)
	lv.hero.bhakti = minf(lv.hero.max_bhakti, lv.hero.bhakti + 20.0)
	lv.hud.say(c.name, c.says)
	c.who.go_free(self, _way_out(c.at))
	if left_to_free() == 0:
		_finish()
	else: # if he falls, he starts again from the leaves nearest to here
		var best: Array = d.hides[0]
		for one in d.hides:
			if Vector2(one[0] - c.at.x, one[1] - c.at.z).length() < Vector2(best[0] - c.at.x, best[1] - c.at.z).length():
				best = one
		_gone = _empty_posts() # before the checkpoint, which saves the game
		lv.checkpoint = _ground(best[0], best[1])


## Up into the nearest tree and away.
func _way_out(from: Vector3) -> Vector3:
	var best := from + Vector3(0, 7, 14)
	var least := INF
	for t in lv._tree_spots:
		var far := Vector2(t.x - from.x, t.y - from.z).length()
		if far > 3.0 and far < least:
			least = far
			best = _ground(t.x, t.y) + Vector3(0, 6.5, 0)
	return best


func _finish() -> void:
	done = true
	lv.scouts_freed = true
	lv.progress.want()
	var gift := not seen and lv.progress.gift("watchers_unseen")
	if not seen:
		lv.hero.bhakti = lv.hero.max_bhakti
		lv.hero.max_salves += 1 if gift else 0
		lv.hero.salves = lv.hero.max_salves
	get_tree().create_timer(5.5).timeout.connect(func():
		lv.hud.story("NEVER SEEN: ONE MORE SALVE TO CARRY" if gift else "NEVER SEEN" if not seen else "ALL THREE SCOUTS SAVED", d.done.title, d.done.lore, 8.0))


# ------------------------------------------------------------------ the alarm
func on_roused(who: SliceDemon) -> void:
	seen = true
	if _runner_t <= 0.0:
		_runner_t = 1.2 # a breath before anyone thinks of the drum


## The one furthest from him runs for the drum.
func send_runner() -> void:
	if drum_cut or alarm or done or _runner_t > 0.0:
		return
	var best: SliceDemon = null
	var least := INF
	for g in lv.demons:
		if not is_instance_valid(g) or g.dead or g.group != id:
			continue
		if g.state in ["to_drum", "drumming"]:
			return
		if g.state != "chase" or not g.melee() or g.heavy() or g.position.distance_to(lv.hero.position) < 5.0:
			continue
		var far: float = g.position.distance_to(drum.position)
		if far < least:
			least = far
			best = g
	if best:
		best._set_state("to_drum")
		_runner_t = 5.0
		lv.hud.toast("One of them runs for the war drum. Stop him!")


func ring() -> void:
	if alarm or drum_cut:
		return
	alarm = true
	lv.hud.toast("The alarm is raised! Fight, or run and hide")
	for g in lv.demons:
		if is_instance_valid(g) and not g.dead and g.group == id and g.unaware():
			g.known = lv.hero.position
			g.rouse(false)
	_next_wave()


## Whoever saw him first calls the whole camp, if he still has him in sight a
## breath later. A blow stops him, and so does slipping out of his sight, but
## then the next who sees him draws breath.
func _call_out(dt: float) -> void:
	if _cried or done or not seen:
		return
	if not _can_call(_cry):
		_cry = null
		for g in lv.demons:
			if _can_call(g):
				_cry = g
				_cry_t = d.cry
				break
		if heat < 4.0 or _cry == null: # the noise of a longer fight wakes them anyway
			return
		_cry_t = 0.0
	_cry_t -= dt
	if _cry_t > 0.0:
		return
	_cried = true
	lv.audio.play_at("roar", _cry.position, -4.0, 1.5)
	lv.view.noise_ring(_cry.position, 22.0, 1.0)
	lv.hud.toast("He calls the whole camp! Break out of their sight and hide")
	for g in lv.demons:
		if is_instance_valid(g) and not g.dead and g.group == id and g.unaware():
			var life: int = lv.falls
			get_tree().create_timer(0.4 + g.position.distance_to(_cry.position) * 0.05).timeout.connect(func():
				if is_instance_valid(g) and not g.dead and lv.falls == life:
					g.known = lv.hero.position
					g.rouse(false))
	_cry = null


func _can_call(g) -> bool:
	return is_instance_valid(g) and not g.dead and g.group == id and g.lost < 0.5 and g.state in ["chase", "windup", "strike", "to_drum"]


## The longer he stands and fights them, the better they fight together. Whoever
## runs instead cools them down again, so that a flight is always worth it.
func _warm(dt: float) -> void:
	var eyes := lv.demons.any(func(g): return is_instance_valid(g) and not g.dead and g.group == id and not g.unaware() and g.lost < 0.5)
	_blow_t = 3.0 if lv.hero.attacking() else _blow_t - dt
	heat = clampf(heat + (dt if eyes and _blow_t > 0.0 else -dt), 0.0, 30.0)


func _fights() -> bool:
	return heat > 0.0 and _blow_t > 0.0


func roused() -> bool:
	return heat > d.fury_from


## From 1 up to what the file says.
func fury() -> float:
	return 1.0 + (d.fury - 1.0) * clampf((heat - d.fury_from) / d.fury_over, 0.0, 1.0)


## The drum goes on calling while he fights them. Cut its skin, or get away
## from them, and no more come.
func _waves(dt: float) -> void:
	if drum_cut and _wave == 0 and not alarm and not done and heat > d.patrol_after:
		lv.hud.toast("A patrol has heard the fighting")
		_next_wave() # the silent drum spares him the rest
	if not alarm or done or drum_cut or _wave >= d.reinforce.size():
		return
	if _fights():
		_wave_t -= dt
		if _wave_t <= 0.0:
			lv.hud.toast("The drum brings more of them. Cut its skin, or hide")
			_next_wave()


func _next_wave() -> void:
	_wave_t = d.wave_every
	for p in d.reinforce[_wave]:
		var one := lv._spawn(p[0], Vector3(p[1], 0, p[2]), id)
		one.known = lv.hero.position
		_called.append(one)
	_wave += 1


## He fell: they go back to their places and calm down, and the camp is again
## as it was when he last freed a scout.
func reset() -> void:
	alarm = false
	seen = false
	for one in _called: # those the drum brought go back where they came from
		if is_instance_valid(one) and not one.dead:
			lv.demons.erase(one)
			one.queue_free()
	_called.clear()
	if entered and not done: # others take the places of those slain since the last checkpoint
		for g in d.guards:
			if not g.name in _gone and g.name in _empty_posts():
				_post(g)
	_cry = null
	_cried = false
	_wave = 0
	heat = 0.0
	_hold = 0.0


# ------------------------------------------------------------------ saving
## What a save keeps of this place. Add lasting facts here and in recall().
func memory() -> Dictionary:
	return {"entered": entered, "done": done, "drum_cut": drum_cut, "slain": _gone,
		"free": range(captives.size()).filter(func(i): return captives[i].free)}


## Puts it back, without the words and sounds of the first time.
func recall(s: Dictionary) -> void:
	entered = s.get("entered") == true
	done = s.get("done") == true
	lv.scouts_freed = lv.scouts_freed or done
	if s.get("drum_cut") == true:
		_open_skins()
	var gone: Array = s.free if s.get("free") is Array else []
	for i in captives.size():
		if done or float(i) in gone or i in gone:
			captives[i].free = true
			captives[i].bonds.queue_free()
			captives[i].who.queue_free()
	_gone = s.slain.duplicate() if s.get("slain") is Array else []

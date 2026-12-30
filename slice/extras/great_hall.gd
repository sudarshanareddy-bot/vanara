extends SliceExtra
## The great hall of the House of the Sun. Angada is above with the light, Laghu below at the last mirror. Whoever is
## above can only call; Laghu turns the mirror, when it is safe down there. A thing of the dark walks his aisle: when it
## stands as stone inside the ring of bronze spears, Laghu limps to the lever and shuts them round it.
##   mirror: his mirror (long_ray.gd); home, hide, lever, cage: places; walker: name in dark_ones.gd
##   top: flag that Angada has come out above; sets: which turn of the mirror is {"left", "right", "sweeps": [..], "spring"}
##   lift: a great lotus that carries him from the floor of the hall back up to the first gallery

const Flag := preload("res://slice/extras/flag.gd")
const RING := 2.35
var laghu: SliceVanara
var caged := false
var _spears: Array = []
var _up := 0.0
var _arm: Node3D
var _to := Vector3.ZERO
var _then := "" ## what he does when he gets there: "", lever, turn
var _want := -1
var _busy := 0.0
var _quiet := 0.0
var _left := false ## which side comes next
var _sweep := 0
var _plate: Node3D
var _box: SliceWorld.Box
var _k := 0.0
var _off := 0.0
var _grown := false
var calls := 0


func first() -> Dictionary:
	return {"mirror": "m3", "walker": "aisle", "top": "at_top", "both": "both", "fight": "shadows", "sets": {}, "home": [0, 0], "hide": [0, 0], "lever": [0, 0], "cage": [0, 0], "lift": [0, 0], "rise": 5.0, "after": []}


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	laghu = SliceVanara.new()
	laghu.set_meta("who", "laghu")
	add_child(laghu)
	laghu.setup(SliceStory.read("people").laghu.look, Color(SliceStory.read("people").laghu.get("tint", "ffffff")))
	laghu.position = lv.ground(d.home)
	laghu.visible = false
	_to = laghu.position
	var c := lv.ground(d.cage)
	var floor_ := Carved._put(self, Carved.disc_mesh(RING + 0.35), Carved.stone(0.9, "sun"), c + Vector3(0, 0.07, 0))
	floor_.rotation.x = -PI * 0.5
	Carved._put(self, Carved.turned([[RING + 0.5, -0.4], [RING + 0.5, 0.03], [RING + 0.35, 0.07]], 40), Carved.stone(0.6, "beads"), c)
	for i in 16:
		var n := Node3D.new()
		add_child(n)
		n.position = c + Vector3(sin(TAU * i / 16.0), 0, cos(TAU * i / 16.0)) * RING
		var s := Carved._put(n, Carved.turned([[0.05, -2.9], [0.06, 2.30], [0.12, 2.36], [0.13, 2.44], [0.06, 2.50], [0.15, 2.72], [0.01, 3.15]], 8), Carved.stone(1.0, "beads", Color(0.6, 0.45, 0.3), 1.0))
		s.position.y = -3.10
		_spears.append(s)
	var l := Node3D.new()
	add_child(l)
	l.position = lv.ground(d.lever)
	l.rotation.y = deg_to_rad(45.0)
	SliceOrnatePieces.put(l, "lever_foot", "sandstone", lv)
	_arm = Node3D.new()
	l.add_child(_arm)
	_arm.position.y = 0.5
	SliceOrnatePieces.put(_arm, "lever_arm", "bronze", lv)
	_arm.rotation.x = -0.6
	lv.world.add_box(Vector2(l.position.x, l.position.z), Vector2(0.4, 0.4), l.rotation.y, l.position.y - 0.5, l.position.y + 0.6)
	var f := lv.ground(d.lift)
	_plate = Node3D.new()
	add_child(_plate)
	_plate.position = f
	Carved._put(_plate, Carved.turned([[0.9, -7.0], [0.9, -0.5], [1.55, -0.12], [1.55, 0.06]], 24), Carved.stone(0.5, "vine"))
	var top := Carved._put(_plate, Carved.disc_mesh(1.55), Carved.stone(0.9, "sun"), Vector3(0, 0.06, 0))
	top.rotation.x = -PI * 0.5
	_box = lv.world.add_box(Vector2(f.x, f.z), Vector2(1.15, 1.15), deg_to_rad(45.0), f.y - 8.0, f.y + 0.06)


func beast() -> Dictionary:
	for b in other("dark_ones").beasts:
		if b.d.id == d.walker:
			return b
	return {}


## Is it stone, and inside the ring?
func trapped() -> bool:
	var b := beast()
	var c := lv.ground(d.cage)
	return not b.is_empty() and b.still and Vector2(b.at.x - c.x, b.at.z - c.z).length() < RING - 0.4


func call_him() -> void:
	calls += 1
	var h := lv.hero
	h.facing = atan2(laghu.position.x - h.position.x, laghu.position.z - h.position.z)
	lv.audio.play_at("bell", h.position, -10.0, 1.6)
	_quiet = 1.2
	if not caged:
		if trapped():
			_go(d.lever, "lever")
			lv.hud.say("Laghu", "It's turned to stone! Keep the light on it!", 3.5, laghu)
		else:
			lv.hud.say("Laghu", "Not yet! There's somebody walking about down here!", 3.5, laghu)
		return
	if lv.story.holds(["extra:" + str(d.both)]):
		if lv.story.holds(["done:" + str(d.fight)]):
			_want = int(d.sets.spring)
		else:
			_want = int(d.sets.sweeps[_sweep % d.sets.sweeps.size()])
			_sweep += 1
	else:
		_left = not _left
		_want = int(d.sets.left if _left else d.sets.right)
	_go(d.home, "turn")


func _go(at: Array, then: String) -> void:
	_to = lv.ground(at)
	_then = then


func _may_call() -> bool:
	var h := lv.hero
	if _quiet > 0.0 or _busy > 0.0 or _then != "" or not laghu.visible or not h.input_enabled or h.dead or not h.mover.grounded():
		return false
	if not lv.story.holds(["extra:" + str(d.top)]) or lv.tip != "" or on:
		return false
	return Vector2(h.position.x - laghu.position.x, h.position.z - laghu.position.z).length() < 34.0 and h.position.y < laghu.position.y + 13.0


func tick(dt: float) -> void:
	_quiet = maxf(_quiet - dt, 0.0)
	laghu.visible = lv.story.holds(d.after)
	if not laghu.visible:
		return
	if _may_call():
		lv.tip = "[s_interact]  Call to Laghu"
		if Input.is_action_just_pressed("s_interact"):
			call_him()
	if lv.story.holds(["extra:" + str(d.top)]) and not caged and _then == "" and _busy <= 0.0:
		_to = lv.ground(d.hide)
	elif caged and _then == "" and _busy <= 0.0:
		_to = lv.ground(d.home)
	_walk(dt)
	_cage(dt)
	_lift(dt)
	var ray := other("long_ray")
	if ray and not on:
		var m: Dictionary = ray.piece(d.mirror)
		if m.now == int(d.sets.spring) and ray.pools.any(func(p): return p.goes and p.clear > 0.6 and p.d.has("opens")):
			for p in ray.pools:
				ray.clear(p)
			finish()


func _walk(dt: float) -> void:
	_busy = maxf(_busy - dt, 0.0)
	if _then == "lever" and not trapped() and _busy <= 0.0: # the light is gone from it: back to his corner
		_go(d.hide, "")
		lv.hud.say("Laghu", "Not yet! There's somebody walking about down here!", 3.5, laghu)
	var way := (_to - laghu.position) * Vector3(1, 0, 1)
	if _busy > 0.0:
		laghu.play_clip("Push", 0.2)
		return
	if way.length() > 0.15:
		var p := laghu.position + way.normalized() * minf(2.3 * dt, way.length())
		laghu.position = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
		laghu.rotation.y = lerp_angle(laghu.rotation.y, atan2(way.x, way.z), minf(8.0 * dt, 1.0))
		laghu.play_clip("Walk", 0.2, 1.3)
		return
	if _then == "lever":
		_then = ""
		_busy = 1.0
		_face(lv.ground(d.lever), true)
		caged = true
		lv.audio.play_at("click", laghu.position, 2.0, 0.5)
		lv.audio.play_at("slam", lv.ground(d.cage), 2.0, 0.8)
		_shut()
		lv.hud.say("Laghu", "It can't get out now. Send me the light!", 4.0, laghu)
	elif _then == "turn":
		_then = ""
		_busy = 0.7
		var ray := other("long_ray")
		_face(ray.piece(d.mirror).node.global_position, true)
		ray.turn(d.mirror, _want)
	else:
		laghu.play_clip("Crouch_Idle" if _to == lv.ground(d.hide) else "Idle", 0.3)
		_face(lv.hero.position)


func _face(p: Vector3, now := false) -> void:
	var a := atan2(p.x - laghu.position.x, p.z - laghu.position.z)
	laghu.rotation.y = a if now else lerp_angle(laghu.rotation.y, a, 0.05)


## From now on it walks no more: its round is one place.
func _shut() -> void:
	var b := beast()
	b.d = b.d.duplicate()
	b.d.loop = [d.cage]
	b.k = 0.0
	var c := lv.ground(d.cage)
	var box := lv.world.add_box(Vector2(c.x, c.z), Vector2(RING, RING) * 0.9, 0.0, c.y - 1.0, c.y + 3.0)
	other("long_ray")._mine[box] = true
	Flag.raise(lv, "caged")


func _cage(dt: float) -> void:
	_up = move_toward(_up, 1.0 if caged else 0.0, dt * 3.0)
	_arm.rotation.x = lerpf(-0.6, 0.6, _up)
	for i in _spears.size():
		_spears[i].position.y = -3.10 + 3.0 * smoothstep(0.0, 1.0, clampf(_up * 1.4 - 0.4 * (i % 4) / 4.0, 0.0, 1.0))


## Back up to the gallery, once he has found his way there on foot.
func _lift(dt: float) -> void:
	var h := lv.hero
	var foot := lv.ground(d.lift)
	var top: float = foot.y + 0.06 + float(d.rise) * _k
	var there: bool = absf(_box.local(h.position).x) < 1.15 and absf(_box.local(h.position).y) < 1.15 and absf(h.position.y - top) < 0.4 and h.mover.state == "ground"
	_off = 0.0 if there else _off + dt
	var up: bool = lv.story.holds(["extra:" + str(d.top)]) and (there or _off < 1.5 and _k > 0.0)
	var was := _k
	_k = move_toward(_k, 1.0 if up else 0.0, dt / 2.6)
	if was != _k and (was == 0.0 or was == 1.0):
		lv.audio.play_at("slam", foot, -8.0, 0.6)
	var now: float = foot.y + 0.06 + float(d.rise) * _k
	if there:
		h.mover.pos.y = now
		h.position.y = now
	_box.y1 = now
	_plate.position.y = now - 0.06


func again() -> void:
	_then = ""
	_busy = 0.0


func memory() -> Dictionary:
	return {"on": on, "caged": caged}


func recall(m: Dictionary) -> void:
	super(m)
	if m.get("caged", false) and not caged:
		caged = true
		_shut()

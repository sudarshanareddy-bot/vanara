extends SliceExtra
## The great beam of a street gate has come down across the lane. Whoever stands at its bronze end holds it up: Angada as
## long as [s_interact] is held, the twin as long as he stands there. One who is led passes beneath only while the
## twin holds it, because Angada has to go in front.
##   {"do": "fallen_beam", "id", "at": [x, z] the middle of the gate, "yaw": where the lane goes on, "wide": 8.0, "says": her words}

const THICK := 0.62

var yaw := 0.0
var k := 0.0
var under := false ## somebody is beneath it: then it does not come down
var _beam: Node3D
var _box: SliceWorld.Box
var _light: OmniLight3D
var _said := 0.0
var _was := false


func first() -> Dictionary:
	return {"yaw": 0.0, "wide": 8.0, "name": "Mother", "says": "I can't go in there first. Somebody is moving on the other side!", "ask": "I can't climb over that with him."}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < float(d.wide) * 0.5 + 3.0


func shape(w: SliceWorld) -> void:
	level_ground(w, d.at, float(d.wide) * 0.5 + 1.0)


## A round place becomes level, its rim runs out into the land.
static func level_ground(w: SliceWorld, at: Array, r: float) -> void:
	var row := w.wide + 1
	var i0 := int(at[0]) - w.x0
	var j0 := int(at[1]) - w.z0
	var y := w.heights[clampi(j0, 0, w.deep) * row + clampi(i0, 0, w.wide)]
	var n := int(r) + 4
	for j in range(maxi(0, j0 - n), mini(w.deep, j0 + n) + 1):
		for i in range(maxi(0, i0 - n), mini(w.wide, i0 + n) + 1):
			var far := Vector2(w.x0 + i - at[0], w.z0 + j - at[1]).length()
			if absf(w.heights[j * row + i] - y) < 3.0:
				w.heights[j * row + i] = lerpf(y, w.heights[j * row + i], smoothstep(r, r + 3.0, far))


func out(v: Vector3) -> Vector3:
	return position + v.rotated(Vector3.UP, yaw)


func begin() -> void:
	yaw = deg_to_rad(float(d.yaw))
	rotation.y = yaw
	var x: float = float(d.wide) * 0.5
	var m := SliceMason.new()
	for s in [-1.0, 1.0]: # what still stands of the gate, one pier broken
		var h := 5.2 if s < 0.0 else 3.4
		m.box("deep", Vector3(s * (x + 0.8), -0.6, 0), Vector3(2.0, 1.1, 2.2))
		m.box("stone", Vector3(s * (x + 0.8), 0.5, 0), Vector3(1.6, h - 0.9, 1.8), 0.06)
		for f in [-1.0, 1.0]:
			m.pillar(Vector3(s * (x + 0.35), 0.5, f * 0.72), h - 1.1, 0.2, "pale")
		if s < 0.0:
			m.at = Transform3D(Basis(), Vector3(s * (x + 0.8), h - 0.45, 0))
			m.eave(Vector3.ZERO, 2.2, 1.0)
			m.at = Transform3D()
		else: # its broken crown
			m.box("stone", Vector3(s * (x + 0.55), h - 0.42, 0.2), Vector3(0.9, 0.5, 1.2), 0.5, 0.3)
			m.box("deep", Vector3(s * (x + 1.1), h - 0.42, -0.4), Vector3(0.7, 0.32, 0.8), 0.4, 0.9)
		lv.world.add_box(Vector2(out(Vector3(s * (x + 0.8), 0, 0)).x, out(Vector3(s * (x + 0.8), 0, 0)).z), Vector2(0.9, 1.0), yaw, position.y - 0.6, position.y + h)
	# what fell with it closes the right side, and carries that end
	for q in [[0.42, 0.0, 1.5, 1.95], [0.30, 0.75, 1.1, 1.1], [0.52, -0.85, 1.0, 1.35], [0.20, -0.2, 1.1, 0.8]]:
		m.box("stone" if q[2] > 1.05 else "deep", Vector3(x * q[0] * 2.0, -0.3, q[1]), Vector3(q[2], q[3] + 0.3, q[2] * 0.9), 0.16, q[0] * 5.0)
	var heap := out(Vector3(x * 0.74, 0, 0))
	lv.world.add_box(Vector2(heap.x, heap.z), Vector2(x * 0.30, 1.0), yaw, position.y - 0.4, position.y + 1.6)
	m.put(self)
	# the beam: it lies with one end on the ground at the left pier, the other on the broken one's foot
	_beam = Node3D.new()
	add_child(_beam)
	_beam.position = Vector3(x + 0.1, 2.25, 0)
	var long := x * 2.0 + 0.2
	m.box("pale", Vector3(-long * 0.5, -0.2, 0), Vector3(long, THICK, 0.95))
	m.box("stone", Vector3(-long * 0.5, THICK - 0.2, 0), Vector3(long, 0.16, 1.15))
	for i in 7:
		for f in [-1.0, 1.0]:
			m.at = Transform3D(Basis(Vector3.RIGHT, f * PI / 2), Vector3(-long * (i + 0.5) / 7.0, THICK * 0.5 - 0.2, f * 0.48))
			m.lotus("gold", Vector3.ZERO, 0.24, 8, "bronze")
	m.at = Transform3D()
	for e in [0.55, 1.05]: # two bronze bands where one takes hold
		m.box("bronze", Vector3(-long + e, -0.23, 0), Vector3(0.14, THICK + 0.24, 1.2))
	m.put(_beam)
	_box = lv.world.add_box(Vector2(position.x, position.z), Vector2(long * 0.5, 0.5), yaw, position.y - 0.2, position.y + 1.3)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.75, 0.35)
	_light.omni_range = 5.0
	add_child(_light)
	_light.position = handle_local() + Vector3(0, 1.4, 0)


func handle_local() -> Vector3:
	return Vector3(-float(d.wide) * 0.5 + 0.75, 0, -1.15)


## Where one stands to hold it.
func handle() -> Vector3:
	return out(handle_local())


func _at_it(p: Vector3) -> bool:
	return Vector2(p.x - handle().x, p.z - handle().z).length() < 1.15 and absf(p.y - position.y) < 1.2


func twin_holds() -> bool:
	return is_instance_valid(lv.gifts.twin) and _at_it(lv.gifts.twin.position)


func tick(dt: float) -> void:
	var h := lv.hero
	_said = maxf(_said - dt, 0.0)
	var twin := lv.gifts.twin
	var his: bool = twin_holds() and lv.gifts.get("_twin_goal") == Vector3.INF
	var mine := false
	if his:
		if not on: # once she is through, he may go: else the next call only brings Angada back here
			lv.gifts.set("_twin_t", maxf(float(lv.gifts.get("_twin_t")), 9.0))
		lv.gifts.set("_twin_foe", null)
		_hold(twin, dt)
	elif _at_it(h.position) and h.input_enabled and not on:
		mine = Input.is_action_pressed("s_interact")
		lv.tip = "Hold [s_interact]  Lift the beam" if not mine else "While you hold it, nobody goes ahead of her. Send the twin here"
		if mine:
			h.vel = Vector3.ZERO
			_hold(h, dt)
			h.mover.place(h.position)
	var up: bool = his or mine or under
	if up and not _was:
		lv.audio.play_at("slam", handle(), -6.0, 0.5)
		SliceFx.burst(lv, handle() + Vector3(0, 0.4, 0), "dust", Vector3.UP, 0.7)
	_was = up
	var before := k
	k = move_toward(k, 1.0 if up else 0.0, dt * (0.9 if up else 2.2))
	if before > 0.0 and k <= 0.0:
		lv.audio.play_at("slam", position, 0.0, 0.6)
		lv.kick(0.25)
		SliceFx.burst(lv, position + Vector3(0, 0.3, 0), "dust", Vector3.UP, 1.4)
	_beam.rotation.z = asin(2.05 / float(d.wide)) * (1.0 - smoothstep(0.0, 1.0, k))
	if (k > 0.55) != (_box.y0 > position.y + 1.0): # beneath it there is room now, or none
		_box.y0 = position.y + (2.0 if k > 0.55 else -0.2)
		_box.y1 = position.y + (3.0 if k > 0.55 else 1.3)
		lv.world.moved(_box)
	_light.light_energy = 0.0 if on else 1.1 + 0.4 * sin(lv.elapsed * 3.0)


func _hold(who: SliceActor, dt: float) -> void:
	var to := handle()
	who.position = Vector3(move_toward(who.position.x, to.x, dt * 2.5), who.position.y, move_toward(who.position.z, to.z, dt * 2.5))
	who.facing = lerp_angle(who.facing, yaw, clampf(dt * 8.0, 0.0, 1.0))
	who.play_clip("Hold", 0.25)
	var l := SliceLimbs.on(who.skel)
	var b := Basis(Vector3.UP, yaw)
	for s in [-1.0, 1.0]: # both hands under it
		var at: Vector3 = _beam.global_transform * Vector3(-float(d.wide) - 0.1 + 0.8 + s * 0.27, -0.22, -0.42)
		at.y = minf(at.y, who.position.y + 1.95)
		l.aim("hand.L" if s > 0.0 else "hand.R", at, 1.0, b * Vector3(s, -0.4, -0.3), b * Vector3(0, 1, 0), b * Vector3(0, 0, 1), 0.2)


func leads(e: SliceEscort, _dt: float) -> bool:
	var along := (e.who.position - position).dot(Vector3(sin(yaw), 0, cos(yaw)))
	under = along > -1.6 and along < 1.6 and k > 0.5
	if on or along > 1.8:
		if not on:
			under = false
			finish()
		return false
	if under or (k > 0.98 and twin_holds() and _through()):
		return false
	e.who.play_clip("Idle", 0.3)
	e.who.facing = lerp_angle(e.who.facing, yaw, clampf(_dt * 5.0, 0.0, 1.0))
	e.who.rotation.y = e.who.facing
	if _said <= 0.0:
		_said = 12.0
		lv.hud.say(e.d.name, d.says if k > 0.9 else d.ask, 4.0, e.who)
	return true


## Angada is ahead of her, on the other side.
func _through() -> bool:
	return (lv.hero.position - position).dot(Vector3(sin(yaw), 0, cos(yaw))) > 0.8


func sign_at() -> Vector3:
	return handle() + Vector3(0, 2.0, 0)

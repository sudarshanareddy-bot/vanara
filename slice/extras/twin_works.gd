extends SliceExtra
## What the Ashvins built for two: plates that hold a door, shrines behind bars with a wheel or a gong inside, gongs
## that must ring together, and the great door with its three bars.
##   {"do": "twin_works", "kind": "plate", "id", "at", "stay": seconds it holds on}
##   {"kind": "shrine", "id", "at", "yaw": where its door looks, "held": [plates], "holds": "wheel" | "gong" | "nothing", "stay", "ledge": metres its wheel stands higher}
##   {"kind": "wheel", "id", "at", "yaw", "held": [plates or shrines whose door it is], "secs": how long it holds that door open; 0: turned once}
##   {"kind": "gong", "id", "at", "yaw", "with": id of the other one}
##   {"kind": "stand", "id", "at", "yaw", "wide", "high"}: a carved base; what stands on it has "up"
##   {"kind": "door", "id", "at", "yaw", "bars": [ids of what frees each bar]}
## `on` is its part done; a plate is on while somebody stands on it.

const WIDE := 4.4 ## of a shrine, outside
const DEEP := 4.2
const TALL := 3.3
const RING := 0.45 ## seconds between two strokes that still count as one

var yaw := 0.0
var down := 0.0 ## plate pressed, or door open, 0 to 1
var held := 0.0
var struck_at := -9.0 ## gong: when it last rang
var turned_ := 0.0 ## wheel
var _move: Node3D ## the part that moves
var _box: Object
var _light: OmniLight3D
var _bars: Array = []
var _leaves: Array = []
var _leaf_boxes: Array = []
var _was := false
var _push := 0.0
var _said := 0.0
var _swing := 0.0
var _key_was := false
var _shut_in := 0.0 ## seconds he has stood in a closed shrine
var _veins: Array = [] ## shrine: [what holds its door, the glowing line to it]
var _ever := false ## plate: has anybody stood on it yet?


func first() -> Dictionary:
	return {"kind": "plate", "yaw": 180.0, "held": [], "holds": "wheel", "stay": 0.0, "with": "", "bars": [], "secs": 0.0, "wide": 7.0, "high": 7.5, "says": ""}


func keeps_clear(x: float, z: float) -> bool:
	var r := {"plate": 2.6, "shrine": 4.6, "wheel": 2.4, "gong": 3.4, "stand": 4.6, "door": 9.0}[d.kind] as float
	return Vector2(x - d.at[0], z - d.at[1]).length() < r


## Their floor is level.
func shape(w: SliceWorld) -> void:
	var r := {"plate": 1.6, "shrine": 3.6, "wheel": 1.2, "gong": 2.2, "stand": 3.4, "door": 5.0}[d.kind] as float
	var row := w.wide + 1
	var i0 := int(d.at[0]) - w.x0
	var j0 := int(d.at[1]) - w.z0
	var y := w.heights[clampi(j0, 0, w.deep) * row + clampi(i0, 0, w.wide)]
	for j in range(maxi(0, j0 - 9), mini(w.deep, j0 + 9) + 1):
		for i in range(maxi(0, i0 - 9), mini(w.wide, i0 + 9) + 1):
			var far := Vector2(w.x0 + i - d.at[0], w.z0 + j - d.at[1]).length()
			if far < r + 1.6 and absf(w.heights[j * row + i] - y) < 3.0:
				w.heights[j * row + i] = lerpf(y, w.heights[j * row + i], smoothstep(r, r + 1.6, far))


func by(name_: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == name_:
			return x
	return null


func out(v: Vector3) -> Vector3:
	return position + v.rotated(Vector3.UP, yaw)


func _solid(x: float, z: float, hx: float, hz: float, y0: float, y1: float) -> Object:
	var c := out(Vector3(x, 0, z))
	return lv.world.add_box(Vector2(c.x, c.z), Vector2(hx, hz), yaw, position.y + y0, position.y + y1)


func begin() -> void:
	yaw = deg_to_rad(d.yaw)
	rotation.y = yaw
	position.y += float(d.get("up", 0.0)) # on a gallery (extra twin_gallery)
	call("_begin_" + d.kind)


func tick(dt: float) -> void:
	_said = maxf(_said - dt, 0.0)
	call("_tick_" + d.kind, dt)


func _lamp(at: Vector3, strong := 1.4, far := 6.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.74, 0.36)
	l.light_energy = strong
	l.omni_range = far
	l.position = at
	add_child(l)
	return l


# ------------------------------------------------------------------ the plate: a lotus of bronze in the ground
func _begin_plate() -> void:
	var m := SliceMason.new()
	m.turned("deep", Vector3.ZERO, [[1.65, -0.3], [1.65, 0.05], [1.3, 0.09], [1.3, -0.05], [0.0, -0.05]], 16)
	for i in 8:
		var a := TAU * i / 8
		m.box("pale", Vector3(cos(a) * 1.48, 0.05, sin(a) * 1.48), Vector3(0.2, 0.07, 0.2), 0.3, -a)
	m.put(self)
	_move = Node3D.new()
	add_child(_move)
	m.turned("bronze", Vector3.ZERO, [[1.2, -0.12], [1.22, 0.02], [1.1, 0.06], [0.0, 0.06]], 24)
	m.lotus("gold", Vector3(0, 0.05, 0), 0.95, 12, "bronze")
	m.put(_move)
	_move.position.y = 0.14
	_light = _lamp(Vector3(0, 0.7, 0), 0.0, 3.4)


func on_plate(p: Vector3) -> bool:
	return Vector2(p.x - position.x, p.z - position.z).length() < 1.25 and absf(p.y - position.y) < 0.9


func pressed() -> bool:
	return on_plate(lv.hero.position) or is_instance_valid(lv.gifts.twin) and on_plate(lv.gifts.twin.position)


func _tick_plate(dt: float) -> void:
	var by_ := pressed()
	if is_instance_valid(lv.gifts.twin) and on_plate(lv.gifts.twin.position) and lv.gifts.get("_twin_goal") == Vector3.INF: # he has come to where he was sent
		lv.gifts.set("_twin_t", maxf(float(lv.gifts.get("_twin_t")), 9.0)) # he does not grow tired of waiting
		lv.gifts.set("_twin_foe", null) # and lets nobody draw him away
		if Vector2(lv.gifts.twin.position.x - position.x, lv.gifts.twin.position.z - position.z).length() > 0.4:
			lv.gifts.set("_twin_goal", position)
	if by_ and not _was:
		lv.audio.play_at("click", position, 3.0, 0.55)
		SliceBits.of(lv).wave(position + Vector3(0, 0.15, 0), 2.6, Color(2.2, 1.5, 0.6), 0.5, true)
	_was = by_
	held = float(d.stay) if by_ else maxf(held - dt, 0.0)
	on = by_ or held > 0.0
	down = move_toward(down, 1.0 if on else 0.0, dt * 6.0)
	_move.position.y = 0.14 - 0.12 * down
	_ever = _ever or by_
	_light.light_energy = 2.2 * down if _ever else 0.9 + 0.7 * sin(Time.get_ticks_msec() * 0.004) # a plate nobody has tried yet calls


# ------------------------------------------------------------------ the shrine behind bars
func _begin_shrine() -> void:
	var m := SliceMason.new()
	var w := WIDE
	var p := DEEP
	m.box("deep", Vector3(0, -0.6, 0), Vector3(w + 0.9, 0.62, p + 0.9))
	m.box("stone", Vector3(0, -0.6, 0), Vector3(w + 0.4, 0.66, p + 0.4))
	# back and sides: pierced stone, so that one sees who is inside
	m.screen(Vector3(-w * 0.5 + 0.2, 0, -p * 0.5 + 0.2), Vector3(w * 0.5 - 0.2, 0, -p * 0.5 + 0.2), TALL)
	for s in [-1.0, 1.0]:
		m.screen(Vector3(s * (w * 0.5 - 0.2), 0, -p * 0.5 + 0.2), Vector3(s * (w * 0.5 - 0.2), 0, p * 0.5 - 0.4), TALL)
		m.pillar(Vector3(s * (w * 0.5 - 0.35), 0, p * 0.5 - 0.1), TALL, 0.21)
		m.pillar(Vector3(s * (w * 0.5 - 0.35), 0, -p * 0.5 + 0.1), TALL, 0.21)
		# the twins, one on each side of the door: two suns
		m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(s * (w * 0.5 - 0.35), TALL + 0.22, p * 0.5 + 0.16))
		m.lotus("gold", Vector3.ZERO, 0.26, 10)
		m.at = Transform3D()
	# above the eave the roof is a lattice of bronze: from above one looks in
	for side in [[Vector3(0, TALL, p * 0.5 - 0.1), Vector3(w + 0.3, 0.42, 0.55)], [Vector3(0, TALL, -p * 0.5 + 0.1), Vector3(w + 0.3, 0.42, 0.55)],
			[Vector3(w * 0.5 - 0.15, TALL, 0), Vector3(0.55, 0.42, p + 0.3)], [Vector3(-w * 0.5 + 0.15, TALL, 0), Vector3(0.55, 0.42, p + 0.3)]]:
		m.box("stone", side[0], side[1])
		m.box("pale", side[0] + Vector3(0, 0.42, 0), side[1] * Vector3(1.04, 0.2, 1.1))
	for i in 5:
		var x := (w - 1.0) * ((i + 0.5) / 5.0 - 0.5)
		m.bar("bronze", Vector3(x, TALL + 0.3, -p * 0.5 + 0.2), Vector3(x, TALL + 0.3, p * 0.5 - 0.2), 0.05)
		var z := (p - 1.0) * ((i + 0.5) / 5.0 - 0.5)
		m.bar("bronze", Vector3(-w * 0.5 + 0.2, TALL + 0.3, z), Vector3(w * 0.5 - 0.2, TALL + 0.3, z), 0.05)
	for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		m.turned("pale", Vector3(q.x * w * 0.5, TALL + 0.5, q.y * p * 0.5), [[0.3, 0], [0.34, 0.12], [0.2, 0.3], [0.24, 0.36], [0.0, 0.7]], 10)
	m.put(self)
	_move = Node3D.new() # the bars of the door, which sink into the ground
	add_child(_move)
	_move.position = Vector3(0, 0, p * 0.5 - 0.1)
	for i in 7:
		var x := (w - 1.7) * (i / 6.0 - 0.5)
		m.bar("bronze", Vector3(x, 0, 0), Vector3(x, TALL - 0.45, 0), 0.06)
		m.turned("gold", Vector3(x, TALL - 0.45, 0), [[0.05, 0], [0.12, 0.1], [0.0, 0.42]], 8)
	for y in [0.5, 1.5, 2.4]:
		m.bar("bronze", Vector3(-w * 0.5 + 0.75, y, 0), Vector3(w * 0.5 - 0.75, y, 0), 0.055)
	m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 1.5, 0.08))
	m.lotus("gold", Vector3.ZERO, 0.45, 10, "bronze")
	m.put(_move)
	_solid(0, -p * 0.5 + 0.2, w * 0.5, 0.25, -1.0, TALL + 0.6)
	for s in [-1.0, 1.0]:
		_solid(s * (w * 0.5 - 0.2), 0, 0.25, p * 0.5, -1.0, TALL + 0.6)
		_solid(s * (w * 0.5 - 0.5), p * 0.5 - 0.1, 0.32, 0.3, -1.0, TALL + 0.6)
	_solid(0, 0, w * 0.5, p * 0.5, TALL + 0.1, TALL + 0.62) # nobody gets in through the lattice
	_box = _solid(0, p * 0.5 - 0.1, w * 0.5 - 0.7, 0.14, -1.0, TALL)
	_light = _lamp(Vector3(0, 2.3, 0), 1.0, 5.0)
	# a vein of gold in the floor from each plate or wheel that holds this door: one sees what belongs to what
	for n in d.held:
		var x := by(n)
		if x == null or absf(float(x.d.get("up", 0.0)) - float(d.get("up", 0.0))) > 0.5:
			continue
		var from := (Vector3(x.d.at[0] - d.at[0], 0, x.d.at[1] - d.at[1])).rotated(Vector3.UP, -yaw)
		var to := Vector3(0, 0, p * 0.5 + 0.5)
		if from.distance_to(to) < 2.5:
			continue
		from += (to - from).normalized() * 1.5
		var live := Node3D.new()
		add_child(live)
		m.bar("glow", from + Vector3(0, 0.035, 0), to + Vector3(0, 0.035, 0), 0.085, 4)
		m.put(live)
		live.visible = false
		m.bar("gold", from + Vector3(0, 0.02, 0), to + Vector3(0, 0.02, 0), 0.075, 4)
		m.put(self)
		_veins.append([x, live])


func open_() -> bool:
	return d.held.any(func(n): var x := by(n); return x != null and x.on)


func _tick_shrine(dt: float) -> void:
	var want := open_()
	if want:
		held = float(d.stay)
	else:
		held = maxf(held - dt, 0.0)
		want = held > 0.0
	# nobody is shut in here for good: from inside the bars give way after a moment
	var at := lv.hero.position - position
	at = at.rotated(Vector3.UP, -yaw)
	if absf(at.x) < WIDE * 0.5 and at.z > -DEEP * 0.5 and at.z < DEEP * 0.5 - 0.3 and absf(at.y) < 1.5:
		_shut_in = _shut_in + dt if not want else 0.0
		if _shut_in > 2.5:
			held = 2.5
			want = true
	else:
		_shut_in = 0.0
	# the bars never come up through somebody
	if not want and down > 0.0:
		var who := [lv.hero.position] + ([lv.gifts.twin.position] if is_instance_valid(lv.gifts.twin) else [])
		var line := out(Vector3(0, 0, DEEP * 0.5 - 0.1))
		if who.any(func(q): return Vector2(q.x - line.x, q.z - line.z).length() < 1.0):
			want = true
	if want != _was:
		_was = want
		lv.audio.play_at("slam", position, -6.0, 0.9 if want else 0.65)
	for v in _veins:
		v[1].visible = v[0].on
	down = move_toward(down, 1.0 if want else 0.0, dt * (3.4 if want else 2.6))
	_move.position.y = -(TALL - 0.2) * down
	_box.y1 = position.y + TALL - (TALL + 0.6) * down
	on = down > 0.6


# ------------------------------------------------------------------ the wheel
func _begin_wheel() -> void:
	var m := SliceMason.new()
	m.box("stone", Vector3.ZERO, Vector3(1.5, 0.22, 1.0))
	for s in [-1.0, 1.0]:
		m.box("stone", Vector3(s * 0.55, 0.2, -0.1), Vector3(0.28, 1.0, 0.5), 0.2)
		m.turned("pale", Vector3(s * 0.55, 1.2, -0.1), [[0.2, 0], [0.24, 0.08], [0.0, 0.3]], 10)
	m.bar("bronze", Vector3(-0.6, 0.98, -0.1), Vector3(0.6, 0.98, -0.1), 0.07)
	m.put(self)
	_move = Node3D.new()
	add_child(_move)
	_move.position = Vector3(0, 1.0, 0.0)
	m.at = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3.ZERO)
	m.ring("bronze", Vector3.ZERO, 0.62, 0.07, 24)
	m.ring("gold", Vector3.ZERO, 0.2, 0.08, 14)
	m.at = Transform3D()
	for i in 8:
		var a := TAU * i / 8
		m.bar("bronze", Vector3.ZERO, Vector3(0, cos(a), sin(a)) * 0.84, 0.035)
		m.turned("gold", Vector3(0, cos(a) * 0.84 - 0.05, sin(a) * 0.84), [[0, 0], [0.07, 0.05], [0, 0.1]], 8)
	m.put(_move)
	_solid(0, -0.05, 0.6, 0.35, -0.5, 1.2)
	_light = _lamp(Vector3(0, 1.6, 0.6), 0.6, 3.6)


func _tick_wheel(dt: float) -> void:
	var h := lv.hero
	var near := h.input_enabled and h.position.distance_to(position) < 1.9
	var key := Input.is_action_pressed("s_interact") # its own memory of the key: a moment of slowed time must not swallow a press
	var pressed_now := key and not _key_was
	_key_was = key
	var busy_ := held > 0.0 or on and float(d.secs) <= 0.0
	if near and not busy_:
		lv.tip = "[s_interact]  Turn the wheel"
		if pressed_now:
			h.facing = atan2(position.x - h.position.x, position.z - h.position.z)
			h.play_action("Interact", 1.3, 0.1) if h.anim.has_animation("Interact") else null
			lv.audio.play_at("slam", position, -2.0, 0.5)
			SliceFx.burst(lv, position + Vector3(0, 1, 0), "dust", Vector3.UP, 0.6)
			if float(d.secs) > 0.0:
				held = d.secs
				on = true
			else:
				finish()
	if float(d.secs) > 0.0:
		held = maxf(held - dt, 0.0)
		on = held > 0.0
	turned_ = move_toward(turned_, 1.0 if on else 0.0, dt * (1.1 if on else 1.0 / maxf(float(d.secs), 1.0)))
	_move.rotation.x = smoothstep(0.0, 1.0, turned_) * TAU * 0.75
	_light.light_energy = 0.6 + 1.6 * turned_


# ------------------------------------------------------------------ the gong
func _begin_gong() -> void:
	var m := SliceMason.new()
	m.box("deep", Vector3(0, -0.4, 0), Vector3(3.3, 0.5, 1.4))
	m.box("stone", Vector3(0, -0.4, 0), Vector3(3.0, 0.62, 1.1))
	for s in [-1.0, 1.0]:
		m.pillar(Vector3(s * 1.25, 0.2, 0), 2.7, 0.15)
	m.eave(Vector3(0, 2.9, 0), 2.9, 0.4)
	m.turned("gold", Vector3(0, 3.36, 0), [[0.1, 0], [0.2, 0.14], [0.06, 0.28], [0, 0.55]], 10)
	for s in [-1.0, 1.0]:
		m.bar("bronze", Vector3(s * 0.45, 2.95, 0), Vector3(s * 0.45, 2.35, 0), 0.03)
	m.put(self)
	_move = Node3D.new()
	add_child(_move)
	_move.position = Vector3(0, 2.4, 0)
	m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, -0.85, -0.05))
	m.turned("bronze", Vector3.ZERO, [[0.0, 0.0], [0.86, 0.0], [0.92, 0.05], [0.86, 0.12], [0.35, 0.12], [0.28, 0.2], [0.0, 0.22]], 28)
	m.ring("gold", Vector3(0, 0.12, 0), 0.62, 0.03, 24)
	m.put(_move)
	_solid(0, 0, 1.45, 0.3, -0.5, 0.25)
	for s in [-1.0, 1.0]:
		_solid(s * 1.25, 0, 0.24, 0.24, -0.5, 3.3)
	_solid(0, 0, 0.8, 0.08, 0.6, 2.4)
	_light = _lamp(Vector3(0, 1.6, 0.8), 0.0, 6.0)


## Is this close enough to the gong for a blow to reach it?
func reached(p: Vector3, far := 2.8) -> bool:
	return Vector2(p.x - position.x, p.z - position.z).length() < far and absf(p.y - position.y) < 1.6


func struck(h: SliceHero, _c: Dictionary) -> void:
	if d.kind != "gong":
		return
	var twin := lv.gifts.twin
	var his: bool = is_instance_valid(twin) and lv.gifts.grown("ashvins") >= 3 and reached(twin.position, 4.6)
	if reached(h.position) or his:
		ring_()


func ring_() -> void:
	struck_at = lv.elapsed
	_swing = 1.0
	lv.audio.tone("bell", 0.0, 0.62 if d.id < String(d.with) else 0.78)
	SliceBits.of(lv).wave(position + Vector3(0, 1.5, 0), 5.0, Color(2.0, 1.4, 0.6), 0.6, true)
	var other := by(d.with)
	if other == null or on:
		return
	if lv.elapsed - other.struck_at < RING:
		SliceBits.of(lv).star(position + Vector3(0, 1.6, 0), 2.6, Color(2.8, 2.0, 0.9), 0.3)
		SliceBits.of(lv).star(other.position + Vector3(0, 1.6, 0), 2.6, Color(2.8, 2.0, 0.9), 0.3)
		lv.kick(0.25)
		other.finish()
		finish()
	elif _said <= 0.0:
		_said = 6.0
		get_tree().create_timer(RING + 0.1).timeout.connect(func():
			if not on:
				lv.hud.toast("One gong alone dies away. They must sound in the same moment"))


func _tick_gong(dt: float) -> void:
	_swing = maxf(_swing - dt * 0.4, 0.0)
	_move.rotation.x = sin(lv.elapsed * 9.0) * 0.3 * _swing
	_light.light_energy = 2.4 * _swing + (0.8 if on else 0.0)


# ------------------------------------------------------------------ a carved base
func _begin_stand() -> void:
	var m := SliceMason.new()
	var w: float = d.wide
	var h: float = d.high
	m.box("deep", Vector3(0, -0.6, 0), Vector3(w + 0.6, 1.1, w + 0.6))
	m.box("stone", Vector3(0, 0.5, 0), Vector3(w - 0.3, h - 0.9, w - 0.3))
	m.box("pale", Vector3(0, h - 0.42, 0), Vector3(w + 0.2, 0.2, w + 0.2))
	m.box("stone", Vector3(0, h - 0.22, 0), Vector3(w, 0.22, w))
	for side in 4:
		var turn := Basis(Vector3.UP, side * PI / 2)
		m.at = Transform3D(turn, turn * Vector3(0, 0.5, w * 0.5 - 0.14))
		m.box("shade", Vector3.ZERO + Vector3(0, 0.3, 0), Vector3(1.5, h - 1.6, 0.04))
		for x in [-1.0, 1.0]:
			m.pillar(Vector3(x * (w * 0.5 - 0.35), 0, 0.05), h - 0.92, 0.16, "pale")
		m.at = Transform3D(turn * Basis(Vector3.RIGHT, PI / 2), turn * Vector3(0, h * 0.5, w * 0.5 - 0.1))
		m.lotus("gold", Vector3.ZERO, 0.62, 12, "bronze")
	m.at = Transform3D()
	m.put(self)
	_solid(0, 0, w * 0.5, w * 0.5, -1.0, h)


func _tick_stand(_dt: float) -> void:
	pass


# ------------------------------------------------------------------ the great door
func _begin_door() -> void:
	var m := SliceMason.new()
	var w: float = d.wide
	var h: float = d.high
	# its front, as high as the cliff allows: pillars in pairs, eaves above each other, a tower against the rock
	for s in [-1.0, 1.0]:
		m.box("stone", Vector3(s * (w * 0.5 + 2.3), -1.0, -1.0), Vector3(4.2, h + 1.6, 2.6))
		m.box("deep", Vector3(s * (w * 0.5 + 2.3), -1.0, -0.8), Vector3(4.6, 1.5, 3.0))
		for x in [0.9, 3.6]:
			m.pillar(Vector3(s * (w * 0.5 + x), 0.5, 0.75), h - 0.5, 0.36)
		# in the niche between them one of the twins, the same on both sides, a flame in his hands
		var foot := Vector3(s * (w * 0.5 + 2.25), 1.0, 0.62)
		m.box("shade", foot + Vector3(0, -0.1, -0.24), Vector3(1.6, 3.7, 0.08))
		_twin_figure(m, foot)
		m.eave(Vector3(s * (w * 0.5 + 2.25), 4.8, 0.4), 1.9, 0.9)
		_lamp(foot + Vector3(0, 1.9, 1.2), 1.2, 5.0)
	m.box("stone", Vector3(0, h, -1.0), Vector3(w + 9.0, 1.1, 3.0))
	m.box("pale", Vector3(0, h + 0.35, 0.52), Vector3(w + 8.4, 0.4, 0.12))
	for i in 15:
		m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3((w + 7.6) * (i / 14.0 - 0.5), h + 0.55, 0.6))
		m.lotus("gold" if i % 2 else "pale", Vector3.ZERO, 0.34, 8)
	m.at = Transform3D()
	m.eave(Vector3(0, h + 1.1, -0.6), w + 9.2, 3.4)
	m.tower(Vector3(0, h + 1.5, -1.2), w + 6.5, 3.0, 3)
	m.box("deep", Vector3(0, -0.5, 1.0), Vector3(w + 2.0, 0.52, 3.0))
	m.put(self, 260.0)
	for s in [-1.0, 1.0]:
		var hinge := Node3D.new()
		add_child(hinge)
		hinge.position = Vector3(s * w * 0.5, 0, -0.4)
		_leaves.append(hinge)
		var half := w * 0.5
		m.box("wood", Vector3(-s * half * 0.5, 0, 0), Vector3(half - 0.04, h, 0.34))
		for y in [0.4, 2.2, 4.0, 5.8]:
			m.box("bronze", Vector3(-s * half * 0.5, y, 0), Vector3(half - 0.1, 0.24, 0.42))
			for i in 5:
				m.turned("gold", Vector3(-s * half * (i + 0.5) / 5.0, y + 0.02, 0.22), [[0.1, 0], [0.09, 0.1], [0, 0.18]], 8)
		m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(-s * half * 0.55, 3.25, 0.2))
		m.lotus("gold", Vector3.ZERO, 0.8, 14, "bronze")
		m.at = Transform3D()
		m.turned("bronze", Vector3(-s * (half - 0.5), 1.2, 0.3), [[0.12, 0], [0.16, 0.1], [0.12, 0.2]], 10)
		m.put(hinge, 260.0)
		_leaf_boxes.append(_solid(s * w * 0.25, -0.4, w * 0.25, 0.25, -1.0, h + 0.3))
		_solid(s * (w * 0.5 + 2.3), -0.6, 2.1, 1.7, -1.0, h + 1.4)
	_solid(0, -1.0, w * 0.5 + 4.5, 1.5, h, h + 2.0)
	for i in d.bars.size():
		var b := Node3D.new()
		add_child(b)
		b.position = Vector3(0, 1.6 + i * _step(), 0.35)
		m.box("bronze", Vector3(0, -0.17, 0), Vector3(w + 1.2, 0.34, 0.3))
		for k in 7:
			m.turned("gold", Vector3((w + 0.6) * (k / 6.0 - 0.5), -0.1, 0.16), [[0.13, 0], [0.16, 0.1], [0.13, 0.2]], 10)
		m.put(b, 260.0)
		_bars.append({"n": b, "off": 0.0, "seen": false})


## A youth who stands upright and holds a flame before his chest, carved in low relief.
func _twin_figure(m: SliceMason, foot: Vector3) -> void:
	m.turned("pale", foot, [[0.5, 0], [0.55, 0.12], [0.4, 0.2]], 14)
	for s in [-1.0, 1.0]:
		m.turned("pale", foot + Vector3(s * 0.15, 0.2, 0), [[0.12, 0], [0.1, 0.12], [0.14, 0.5], [0.12, 0.62], [0.19, 1.15]], 10)
		m.bar("pale", foot + Vector3(s * 0.36, 1.88, 0), foot + Vector3(s * 0.42, 1.48, 0.12), 0.085, 8)
		m.bar("pale", foot + Vector3(s * 0.42, 1.48, 0.12), foot + Vector3(s * 0.08, 1.52, 0.34), 0.07, 8)
	m.turned("pale", foot + Vector3(0, 1.2, 0), [[0.3, 0], [0.32, 0.1], [0.21, 0.34], [0.33, 0.66], [0.3, 0.76], [0.1, 0.82], [0.1, 0.92]], 14)
	m.turned("gold", foot + Vector3(0, 1.22, 0), [[0.33, 0], [0.35, 0.08], [0.32, 0.12]], 14)
	m.turned("pale", foot + Vector3(0, 2.08, 0), [[0.0, 0], [0.13, 0.05], [0.18, 0.2], [0.15, 0.36], [0.0, 0.42]], 14)
	m.turned("gold", foot + Vector3(0, 2.36, 0), [[0.19, 0], [0.21, 0.06], [0.14, 0.2], [0.09, 0.42], [0.0, 0.56]], 12)
	m.turned("glow", foot + Vector3(0, 1.58, 0.36), [[0.0, 0], [0.09, 0.08], [0.06, 0.2], [0.0, 0.36]], 8)
	var was := m.at
	m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), foot + Vector3(0, 2.3, -0.14))
	m.ring("gold", Vector3.ZERO, 0.42, 0.04, 20)
	m.at = was


var _look := 0.0
var _look_bar := 0
var _guided := false


func show_bar(i: int) -> void:
	_look = 3.4
	_look_bar = i


## From one bar to the next.
func _step() -> float:
	return 3.9 / maxf(d.bars.size() - 1.0, 1.0)


func free_() -> bool:
	return d.bars.all(func(n): return lv.is_done(n))


func _tick_door(dt: float) -> void:
	if _look > 0.0:
		_look -= dt
		var eye := out(Vector3(3.0, 5.0, 15.0))
		lv.frame_shot(eye, out(Vector3(0, 3.6, 0)), 42.0, 1.0, 1.4)
	for i in _bars.size():
		var b: Dictionary = _bars[i]
		var open: bool = lv.is_done(d.bars[i])
		if open and not b.seen:
			b.seen = true
			if lv.elapsed > 3.0:
				if not SliceViews.calm or _bars.all(func(o): return o == b or not o.seen):
					show_bar(i)
				else: # he has seen once what a finished court does here: the picture stays with him
					lv.hud.toast("A bar slides back from the great door", true)
		if open and b.off < 1.0 and (_look < 2.2 or i != _look_bar):
			if b.off == 0.0:
				lv.audio.play_at("slam", position, 2.0, 0.45)
				SliceFx.burst(lv, out(Vector3(0, 1.6 + i * _step(), 0.9)), "dust", Vector3.UP, 1.2)
			b.off = move_toward(b.off, 1.0, dt * 0.8)
			b.n.position.x = (float(d.wide) + 1.3) * smoothstep(0.0, 1.0, b.off)
	if on:
		down = move_toward(down, 1.0, dt * 0.45)
	elif free_():
		_pushing(dt)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_leaves[i].rotation.y = s * (maxf(smoothstep(0.0, 1.0, down) * 1.45, _push * 0.08))
	if down > 0.5:
		for b in _leaf_boxes:
			b.y1 = position.y - 1.0


## Two leaves, and each needs somebody who leans on it. Both push while he holds the button.
func _pushing(dt: float) -> void:
	var h := lv.hero
	var mine := -1
	var his := -1
	for i in 2:
		var at := out(Vector3((-1.0 if i == 0 else 1.0) * float(d.wide) * 0.25, 0, 1.0))
		if Vector2(h.position.x - at.x, h.position.z - at.z).length() < 1.7:
			mine = i
		if is_instance_valid(lv.gifts.twin) and Vector2(lv.gifts.twin.position.x - at.x, lv.gifts.twin.position.z - at.z).length() < 1.9:
			his = i
	var both := mine >= 0 and his >= 0 and mine != his
	if mine >= 0 and h.input_enabled:
		lv.tip = "[s_interact]  Push, both together" if both else "The other half does not move. Someone must stand there too"
	var pushes: bool = both and Input.is_action_pressed("s_interact") and h.input_enabled
	if pushes:
		var way := Vector3(0, 0, -1).rotated(Vector3.UP, yaw)
		for who in [h, lv.gifts.twin]:
			who.facing = atan2(way.x, way.z)
			if who.anim.has_animation("Push"):
				who.play_clip("Push", 0.2)
	if pushes and _push <= 0.0:
		lv.audio.play_at("slam", position, 0.0, 0.4)
	_push = move_toward(_push, 1.0 if pushes else 0.0, dt * (0.55 if pushes else 0.8))
	if _push >= 1.0:
		lv.audio.play_at("slam", position, 4.0, 0.35)
		lv.kick(0.4)
		finish()


func sign_at() -> Vector3:
	return position + Vector3(0, 2.0 if d.kind != "plate" else 0.4, 0)


func recall(m: Dictionary) -> void:
	super(m)
	if d.kind in ["plate", "shrine"] or d.kind == "wheel" and float(d.secs) > 0.0:
		on = false
	elif on and d.kind == "door":
		down = 1.0
		for b in _bars:
			b.off = 1.0
			b.seen = true

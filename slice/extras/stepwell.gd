extends SliceExtra
## A stepwell seen from the side: six floors down into the hill. Let the water carry you up.
## Three stone lions hold the spring shut; each that he opens raises the water, and the raft on it, by two floors.
## The second stands in a room below, barred by a beam that only the water lifts away, and then the room is flooded: he
## must shut the first lion again to walk in. With the full pot he cannot leap, so only the raft brings it to the court.
## It is dark down there: each room has a standing lamp he lights, and then its floor is seen (Reddy, 30 Dec).
## "at": middle of its mouth, the front looks towards -z. "opens": what waits for the water.

const FLOOR := 3.2
const WIDE := 13.0
const DEEP := 3.0 ## half
const SHAFT := 3.0
const LEDGES := [[1, -1], [1, 1], [2, 1], [3, -1], [4, -1], [4, 1], [5, 1], [6, -1], [6, 1]] ## floor, side
const LIONS := [[2, 1], [1, -1], [4, -1]]
const ROOMS := [[0, -1, 1], [1, -1, 3], [3, -1, 4], [4, -1, 6], [0, 1, 1], [1, 1, 2], [2, 1, 4], [4, 1, 5], [5, 1, 6]] ## floor, side, the floor above it
const DARK := 0.74

var held: Array = [] ## solid ledges that hang from its walls
var level_ := 0.0 ## where the water stands, in floors
var open := [false, false, false]
var beam := 0.0 ## 0 bars the door, 1 has floated off
var pot: SliceLoose.Thing
var _mid := Vector3.ZERO ## the bottom
var _raft: Node3D
var _box: SliceWorld.Box
var _water: MeshInstance3D
var _door: SliceWorld.Box
var _beam: Node3D
var _jets: Array = []
var _heads: Array = []
var _top := 0.0
var _told := false
var lit: Array = [] ## which rooms' lamps burn
var _glow: Array = [] ## room -> its flames and lights
var _veils: Array = [] ## room -> the dark that lies in it


func first() -> Dictionary:
	return {"solids": true, "look": true}


func shape(w: SliceWorld) -> void:
	var c := Vector2(d.at[0], d.at[1])
	var y := w.height(c.x, c.y)
	for z in range(int(c.y - DEEP) - 1, int(c.y + DEEP) + 2):
		for x in range(int(c.x - WIDE) - 1, int(c.x + WIDE) + 2):
			var i := (z - w.z0) * (w.wide + 1) + x - w.x0
			if absf(x - c.x) <= WIDE and absf(z - c.y) <= DEEP:
				w.heights[i] = y - 6 * FLOOR - 0.6
			else:
				w.heights[i] = y
	d.high = y


func keeps_clear(x: float, z: float) -> bool:
	return absf(x - d.at[0]) < WIDE + 4.0 and z > d.at[1] - 24.0 and z < d.at[1] + DEEP + 4.0


func _room_of(rel: Vector3) -> int:
	for r in ROOMS.size():
		if absf(rel.x) >= SHAFT and signf(rel.x) == float(ROOMS[r][1]) and rel.y >= ROOMS[r][0] * FLOOR - 0.2 and rel.y < ROOMS[r][2] * FLOOR - 0.2:
			return r
	return -1


func lamp_at(r: int) -> Vector3:
	return _mid + Vector3(ROOMS[r][1] * 3.6, ROOMS[r][0] * FLOOR, 1.7)


## The standing lamps, the dark in the rooms, and a border of stone round the mouth (the bare earth showed as a black slit).
func _lamps_and_border() -> void:
	var m := SliceMason.new()
	var top := float(d.high)
	for q in [[0.0, DEEP + 0.6, WIDE * 2.0 + 2.4, 1.3], [0.0, -DEEP - 0.6, WIDE * 2.0 + 2.4, 1.3], [WIDE + 0.6, 0.0, 1.3, DEEP * 2.0 + 2.4], [-WIDE - 0.6, 0.0, 1.3, DEEP * 2.0 + 2.4]]:
		m.box("stone", Vector3(_mid.x + q[0], top - 1.4, _mid.z + q[1]), Vector3(q[2], 1.43, q[3]))
	for r in ROOMS.size():
		var foot := lamp_at(r)
		m.turned("pale", foot, [[0.26, 0], [0.26, 0.12], [0.12, 0.22], [0.09, 1.0], [0.2, 1.12], [0.3, 1.2], [0.3, 1.26], [0.0, 1.2]], 8)
		var flame := SliceFx.carried_fire(self, foot + Vector3(0, 1.3, 0), 0.5, false)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.72, 0.40)
		l.light_energy = 3.0
		l.omni_range = 9.0
		add_child(l)
		l.position = foot + Vector3(0, 1.7, -1.4)
		_glow[r].append(flame)
		_glow[r].append(l)
		var veil := MeshInstance3D.new() # the dark: a shade before the room, which the lamp takes away
		var quad := QuadMesh.new()
		var s: float = ROOMS[r][1]
		quad.size = Vector2(WIDE - 3.4, (ROOMS[r][2] - ROOMS[r][0]) * FLOOR - 0.5)
		veil.mesh = quad
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_color = Color(0.02, 0.016, 0.03, DARK)
		var fade := GradientTexture2D.new() # soft towards the shaft, where the daylight falls in
		fade.gradient = Gradient.new()
		fade.gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1)])
		fade.gradient.offsets = PackedFloat32Array([0.0, 0.28])
		fade.fill_from = Vector2(0.0 if s > 0.0 else 1.0, 0)
		fade.fill_to = Vector2(1.0 if s > 0.0 else 0.0, 0)
		fade.width = 64
		fade.height = 4
		mat.albedo_texture = fade
		veil.material_override = mat
		veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(veil)
		veil.position = _mid + Vector3(s * (WIDE + 3.4) * 0.5, (ROOMS[r][2] + ROOMS[r][0]) * 0.5 * FLOOR - 0.25, -DEEP + 0.9)
		_veils.append(mat)
	m.put(self)
	for r in OS.get_environment("WELL_LIT").split(",", false): # TEMP
		lit[int(r)] = true
	_show_light(true)


func _show_light(at_once := false) -> void:
	for r in ROOMS.size():
		for n in _glow[r]:
			n.visible = lit[r]
		if at_once:
			_veils[r].albedo_color.a = 0.0 if lit[r] else DARK


func light(r: int) -> void:
	lit[r] = true
	_show_light()
	lv.audio.play_at("fire", lamp_at(r), -8.0, 1.2)
	SliceBits.of(lv).throw("glow", 14, lamp_at(r) + Vector3(0, 1.3, 0), {"spread": 60.0, "speed": [0.6, 2.2], "round": 0.4, "fall": 3.0, "life": [0.3, 0.7], "size": [0.03, 0.07], "colours": [Color(1.0, 0.75, 0.3)]})


func begin() -> void:
	position = Vector3.ZERO
	_mid = Vector3(d.at[0], float(d.high) - 6 * FLOOR, d.at[1])
	lit.resize(ROOMS.size())
	lit.fill(false)
	for r in ROOMS.size():
		_glow.append([])
	var w := lv.world
	var at2 := Vector2(d.at[0], d.at[1])
	if d.look:
		SliceOrnate.raise(self, lv, ["stepwell", at2.x, at2.y, 0.0, 1.0, {"y": _mid.y, "solid": false}])
		var cut := SliceOrnate.cut("stepwell", {"solid": false})
		for i in cut.lamps.size(): # small lamps in its niches: every third gives light
			var at3 := Vector3(at2.x, _mid.y, at2.y) + (cut.lamps[i] as Vector3)
			var r := _room_of(cut.lamps[i])
			var flame := SliceFx.carried_fire(self, at3 + Vector3(0, 0.12, 0), 0.30, false)
			if r >= 0:
				_glow[r].append(flame)
			if i % 2 == 0:
				var l := OmniLight3D.new()
				l.light_color = Color(1.0, 0.70, 0.38)
				l.light_energy = 2.6
				l.omni_range = 7.5
				add_child(l)
				l.position = at3 + Vector3(0, 0.5, -1.6)
				if r >= 0:
					_glow[r].append(l)
		var day := SpotLight3D.new() # daylight falls down the shaft
		day.light_color = Color(0.80, 0.90, 1.0)
		day.light_energy = 9.0
		day.spot_range = 30.0
		day.spot_angle = 24.0
		add_child(day)
		day.position = _mid + Vector3(0, 6 * FLOOR + 6.0, -1.0)
		day.rotation.x = -PI * 0.5
	w.add_box(at2, Vector2(WIDE, DEEP), 0.0, _mid.y - 1.0, _mid.y)
	for q in LEDGES:
		held.append(w.add_box(at2 + Vector2(q[1] * (WIDE + SHAFT) * 0.5, 0), Vector2((WIDE - SHAFT) * 0.5, DEEP), 0.0, _mid.y + q[0] * FLOOR - 0.5, _mid.y + q[0] * FLOOR))
	w.add_box(at2 + Vector2(0, DEEP + 0.5), Vector2(WIDE + 1.0, 0.5), 0.0, _mid.y - 1.0, _mid.y + 6 * FLOOR) # the back
	for s in [-1.0, 1.0]:
		w.add_box(at2 + Vector2(s * (WIDE + 0.5), 0), Vector2(0.5, DEEP + 1.0), 0.0, _mid.y - 1.0, _mid.y + 6 * FLOOR)
	_door = w.add_box(at2 + Vector2(-SHAFT - 1.2, 0), Vector2(0.25, DEEP), 0.0, _mid.y + FLOOR, _mid.y + 2 * FLOOR)
	_raft = Node3D.new()
	add_child(_raft)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.42, 0.27, 0.15)
	wood.roughness = 0.95
	for i in 9:
		var log_ := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.28
		c.bottom_radius = 0.30
		c.height = SHAFT * 2.0 - 0.15 - 0.12 * (i % 3)
		log_.mesh = c
		log_.material_override = wood
		log_.rotation = Vector3(0, 0, PI * 0.5)
		log_.position = Vector3(0.03 * (i % 2), -0.29, -2.5 + i * 0.62)
		_raft.add_child(log_)
	for x in [-1.9, 1.9]:
		var rope := MeshInstance3D.new()
		var t := BoxMesh.new()
		t.size = Vector3(0.16, 0.07, 5.5)
		rope.mesh = t
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.72, 0.60, 0.38)
		rope.material_override = m
		rope.position = Vector3(x, 0.0, 0)
		_raft.add_child(rope)
	_box = w.add_box(at2, Vector2(SHAFT - 0.05, DEEP - 0.1), 0.0, _mid.y - 0.5, _mid.y + 0.4)
	_water = MeshInstance3D.new()
	_water.mesh = BoxMesh.new()
	var wet := StandardMaterial3D.new()
	wet.albedo_color = Color(0.06, 0.26, 0.28, 0.42) # dark and clear: the carved wall behind it is still seen
	wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wet.roughness = 0.4
	wet.metallic_specular = 0.35
	_water.material_override = wet
	add_child(_water)
	_beam = Node3D.new()
	add_child(_beam)
	for i in 3:
		var bar := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.24
		c.bottom_radius = 0.27
		c.height = 5.6
		bar.mesh = c
		bar.material_override = wood
		bar.rotation = Vector3(PI * 0.5, 0, 0.03 * i)
		bar.position = Vector3(0, 0.55 + i * 0.75, 0)
		_beam.add_child(bar)
	for i in LIONS.size():
		_jets.append(_jet(i))
	if not on:
		pot = lv.loose.cargo("water", "The altar's pot", _mid + Vector3(1.6, 0.30, -0.4), 0.7)
		pot.node.set_meta("hangs", true) # it stands on the raft
		pot.d.leap = false
	_lamps_and_border()
	_settle()


func mouth(i: int) -> Vector3:
	return _mid + Vector3(LIONS[i][1] * 7.5, LIONS[i][0] * FLOOR + 1.1, DEEP - 0.3)


func _jet(i: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = 0.09
	m.height = 0.18
	var wet := StandardMaterial3D.new()
	wet.albedo_color = Color(0.75, 0.93, 0.95, 0.85)
	wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material = wet
	p.mesh = m
	p.amount = 60
	p.lifetime = 0.55
	p.direction = Vector3(0, 0.05, -1)
	p.spread = 4.0
	p.initial_velocity_min = 2.2
	p.initial_velocity_max = 2.8
	p.gravity = Vector3(0, -9.0, 0)
	p.emitting = false
	add_child(p)
	p.position = mouth(i) + Vector3(0, 0, -0.5)
	return p


func want() -> float:
	return 2.0 * open.count(true)


func _settle() -> void:
	_top = _mid.y + level_ * FLOOR + (0.4 if level_ < 0.05 else 0.0)
	_box.y1 = _top
	_box.y0 = _top - 0.6
	_raft.position = Vector3(_mid.x, _top, _mid.z)
	var deep := maxf(level_ * FLOOR - 0.35, 0.05)
	(_water.mesh as BoxMesh).size = Vector3(WIDE * 2.0 - 0.1 if level_ < 0.3 else SHAFT * 2.0, deep, DEEP * 2.0 - 0.1)
	_water.position = Vector3(_mid.x, _mid.y + deep * 0.5, _mid.z)
	_beam.position = Vector3(_mid.x - SHAFT - 1.2, _mid.y + FLOOR + beam * 3.0, _mid.z)
	_beam.visible = beam < 1.0
	_door.y1 = _mid.y + (2 * FLOOR if beam < 0.6 else FLOOR)


func tick(dt: float) -> void:
	var h := lv.hero
	var was := _top
	level_ = move_toward(level_, want(), dt * 0.42)
	if level_ > 1.2 and beam < 1.0: # the water lifts the beam out of its hooks and carries it off
		beam = minf(1.0, beam + dt * 0.7)
	var rides: bool = h.mover.state == "ground" and absf(h.position.x - _mid.x) < SHAFT and absf(h.position.z - _mid.z) < DEEP and absf(h.position.y - was) < 0.45
	_settle()
	if rides:
		h.mover.pos.y = _top
		h.position.y = _top
	if pot and is_instance_valid(pot.node) and pot.state == "lies":
		var p := pot.node.position
		if absf(p.x - _mid.x) < SHAFT and absf(p.z - _mid.z) < DEEP:
			pot.node.position.y += _top - was
	if pot:
		pot.home = Vector3(_mid.x + 1.6, _top + 0.05, _mid.z - 0.4)
		if pot.state in ["flies", "rolls", "gone"] and pot.t > 0.25: # thrown: the water is spilt, and the pot stands on the raft again
			SliceBits.of(lv).throw("drop", 40, pot.node.global_position, {"spread": 80.0, "speed": [1.0, 4.0], "round": 0.6, "fall": 11.0, "life": [0.5, 1.0], "size": [0.05, 0.13], "colours": [Color(0.7, 0.9, 0.95)]})
			lv.hud.toast("The water is spilt", true)
			lv.loose._rest(pot, pot.home)
	for r in ROOMS.size():
		var mat: StandardMaterial3D = _veils[r]
		mat.albedo_color.a = move_toward(mat.albedo_color.a, 0.0 if lit[r] else DARK, dt * 0.9)
		var foot := lamp_at(r)
		if not lit[r] and absf(h.position.x - foot.x) < 1.3 and absf(h.position.y - foot.y) < 0.6 and absf(h.position.z - _mid.z) < DEEP and h.mover.state == "ground" and not lv.loose.busy():
			lv.tip = "[s_interact]  Light the lamp"
			if Input.is_action_just_pressed("s_interact"):
				light(r)
	# nobody stays under the floor, however he got there
	if h.position.y < _mid.y - 0.3 and absf(h.position.x - _mid.x) < WIDE and absf(h.position.z - _mid.z) < DEEP + 0.5:
		var up := _top if absf(h.position.x - _mid.x) < SHAFT else _mid.y
		h.mover.place(Vector3(h.position.x, up + 0.05, _mid.z))
		h.position = h.mover.pos
	for i in 3:
		_jets[i].emitting = open[i]
		if h.position.distance_to(mouth(i) + Vector3(0, -1.1, -1.5)) < 2.2 and h.mover.state == "ground" and not lv.loose.busy():
			lv.tip = "[s_interact]  " + ("Close the lion's mouth" if open[i] else "Open the lion's mouth")
			if Input.is_action_just_pressed("s_interact"):
				turn(i)
	# out of the water, whoever fell in under the raft
	if h.position.y < _mid.y + level_ * FLOOR - 0.8 and level_ > 0.4 and absf(h.position.x - _mid.x) < WIDE and absf(h.position.z - _mid.z) < DEEP + 0.5:
		lv.stand_at(Vector3(_mid.x, 0, _mid.z))
		h.mover.pos.y = _top
		h.position.y = _top
	if not on and pot and level_ > 5.95 and (pot == lv.loose.held or pot.state == "lies") and _pot_at().y > _mid.y + 6 * FLOOR - 0.6 and (pot == lv.loose.held and (absf(h.position.x - _mid.x) > SHAFT + 0.5 or absf(h.position.z - _mid.z) > DEEP + 0.5)):
		lv.loose._let_go()
		_take_pot()
		lv.hud.toast("Angada closes the pot and ties it to his belt")
		lit.fill(true)
		_show_light()
		finish()


func _take_pot() -> void:
	lv.loose.all.erase(pot)
	pot.node.queue_free()
	pot = null


func _pot_at() -> Vector3:
	return lv.hero.position if pot == lv.loose.held else pot.node.global_position


func turn(i: int) -> void:
	open[i] = not open[i]
	lv.audio.play_at("slam", mouth(i), -6.0, 1.3)
	SliceBits.of(lv).throw("drop", 16, mouth(i), {"spread": 30.0, "speed": [1.0, 3.0], "round": 0.5, "fall": 10.0, "life": [0.4, 0.8], "size": [0.04, 0.1], "colours": [Color(0.7, 0.9, 0.95)]})


func memory() -> Dictionary:
	return {"on": on, "open": open, "beam": beam, "lit": lit}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	var o: Array = m.get("open", [false, false, false])
	for i in 3:
		open[i] = bool(o[i])
	level_ = want()
	beam = float(m.get("beam", 0.0))
	var l: Array = m.get("lit", [])
	for r in ROOMS.size():
		lit[r] = on or (r < l.size() and bool(l[r]))
	_show_light(true)
	if on and pot:
		_take_pot()
	_settle()

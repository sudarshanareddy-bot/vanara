class_name SliceSmokePits
extends SliceExtra
## The Smoke Captain's fire pits: a cauldron of pitch that fills the ground round it with thick, biting smoke.
## A whirlwind of his set down near a pit draws its smoke up like a chimney for as long as it stands: then he
## walks in and tips the cauldron over, for good. Two pits of one extra light each other again after `relight`
## seconds, so both must be out within that time. `by`: a wind wheel that lifts the grate over the cauldron.
##   pits: [[x, z], ...] (none: only haze, which a gust also parts for `parts` seconds, gone for good `until` facts)
##   clouds: [[x, z, r], ...] where the smoke lies (none: 9 m round each pit). bite: health a second, growing.
## In smoke he is slower and it bites; it never moves him or holds him.

const NEAR := 7.0 ## metres between a whirlwind and a pit for it to draw
var thin := 0.0 ## 0 thick, 1 drawn away
var _pits: Array[Dictionary] = [] ## {at, out, t, node, fire}
var _clouds: Array = []
var _puffs: Array[CPUParticles3D] = []
var _beds: Array = [] ## for each cloud its three sheets of smoke that lie on the ground
var _plumes: Array[CPUParticles3D] = [] ## the black column over each pit, seen from far
var _in := 0.0
var _parted := 0.0
var _grate: Node3D
var _lifted := 0.0
var _blown := 0.0
var _told := false
var _thins: Array[float] = []


func first() -> Dictionary:
	return {"pits": [], "clouds": [], "bite": 3.0, "relight": 15.0, "by": "", "parts": 8.0, "until": [], "grade": 0.0}


func keeps_clear(x: float, z: float) -> bool:
	return d.pits.any(func(p): return Vector2(x - p[0], z - p[1]).length() < 3.0)


func stands_open() -> void:
	for p in _pits:
		p.out = true
	on = true


func begin() -> void:
	position = Vector3.ZERO
	_clouds = d.clouds.duplicate()
	for q in d.pits:
		var at := lv.ground([q[0], q[1]])
		var n := Node3D.new()
		add_child(n)
		n.position = at
		var ring := SliceCarved.put(n, SliceCarved.turned([[1.25, 0.0], [1.3, 0.12], [1.12, 0.2], [1.12, 0.3], [0.9, 0.3], [0.9, 0.12], [0.0, 0.12]], 14), SliceCarved.stone(lv, true))
		ring.position.y = -0.02
		var pot := Node3D.new()
		n.add_child(pot)
		pot.position.y = 0.3
		SliceCarved.put(pot, SliceCarved.turned([[0.0, 0.0], [0.34, 0.0], [0.62, 0.22], [0.74, 0.56], [0.66, 0.84], [0.72, 0.92], [0.58, 0.92], [0.56, 0.6], [0.0, 0.5]], 14), SliceCarved.bronze(0.25))
		var fire: Node3D = SliceProps.make("embers")
		fire.scale = Vector3.ONE * 0.5
		fire.position.y = 0.55
		pot.add_child(fire)
		lv.world.add_box(Vector2(at.x, at.z), Vector2(0.75, 0.75), 0.0, at.y - 0.5, at.y + 1.2)
		_pits.append({"at": at, "out": false, "t": 0.0, "node": pot, "fire": fire})
		if d.clouds.is_empty():
			_clouds.append([q[0], q[1], 9.0])
	for c in _clouds:
		var s := CPUParticles3D.new()
		s.mesh = QuadMesh.new()
		(s.mesh as QuadMesh).size = Vector2(3.4, 3.4)
		s.material_override = SliceFx.billboard_mat(SliceFx.smoke_tex(), false, Color(0.10, 0.09, 0.11, 0.8))
		s.amount = int(clampf(c[2] * c[2] * 0.55, 24, 150))
		s.lifetime = 5.0
		s.preprocess = 5.0
		s.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		s.emission_box_extents = Vector3(c[2] * 0.72, 0.5, c[2] * 0.72)
		s.direction = Vector3.UP
		s.spread = 40.0
		s.initial_velocity_min = 0.15
		s.initial_velocity_max = 0.5
		s.gravity = Vector3(0.06, 0.05, 0.02)
		s.angle_min = -180.0
		s.angle_max = 180.0
		s.scale_amount_min = 0.7
		s.scale_amount_max = 1.5
		add_child(s)
		s.position = lv.ground([c[0], c[1]]) + Vector3(0, 1.3, 0)
		_puffs.append(s)
		var bed := []
		for i in 3: # the same smoke as on the floor of Vikata's ground: it lies thick and parts round him
			var m := ShaderMaterial.new()
			m.shader = SliceArena._made(SliceArena.FLOOR.replace("vec3(0.3, 0.29, 0.285)", "vec3(0.17, 0.15, 0.14)").replace("smoothstep(1.0, 0.94, r) * 0.6;", "smoothstep(1.0, 0.8, r) * 0.9;")) # sootier and thicker than his, with a soft rim
			m.set_shader_parameter("smoke", SliceArena._smoke())
			m.set_shader_parameter("seed", i * 2.1 + c[0] * 0.37)
			m.set_shader_parameter("radius", float(c[2]))
			m.set_shader_parameter("shown", 1.0)
			m.render_priority = i
			var l := MeshInstance3D.new()
			l.mesh = _sheet(c)
			l.material_override = m
			l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.set_meta("hangs", true)
			add_child(l)
			l.position = lv.ground([c[0], c[1]]) + Vector3(0, 0.55 + 0.6 * i, 0)
			bed.append(l)
		_beds.append(bed)
	for p in _pits:
		var s := CPUParticles3D.new()
		s.mesh = QuadMesh.new()
		(s.mesh as QuadMesh).size = Vector2(2.6, 2.6)
		s.material_override = SliceFx.billboard_mat(SliceFx.smoke_tex(), false, Color(0.06, 0.055, 0.06, 0.85))
		s.amount = 40
		s.lifetime = 7.0
		s.preprocess = 7.0
		s.direction = Vector3.UP
		s.spread = 7.0
		s.initial_velocity_min = 1.6
		s.initial_velocity_max = 2.2
		s.gravity = Vector3(0.12, 0.0, 0.04)
		s.angle_min = -180.0
		s.angle_max = 180.0
		s.scale_amount_min = 0.6
		s.scale_amount_max = 1.6
		add_child(s)
		s.position = p.at + Vector3(0, 1.4, 0)
		_plumes.append(s)
	if d.by != "" and not _pits.is_empty():
		_grate = Node3D.new()
		add_child(_grate)
		_grate.position = _pits[0].at
		for i in 10: # a cage of bronze bars over the cauldron, hung on the mill's chain
			var a := TAU * i / 10.0
			SliceCarved.put(_grate, SliceCarved.rod(0.05, 2.3), SliceCarved.bronze(), Vector3(cos(a) * 1.5, 1.15, sin(a) * 1.5))
		for y in [0.25, 2.3]:
			SliceCarved.put(_grate, SliceCarved.turned([[1.44, 0.0], [1.56, 0.0], [1.56, 0.1], [1.44, 0.1]], 10), SliceCarved.bronze(), Vector3(0, y, 0))


## A sheet as wide as the cloud that follows the ground under it.
func _sheet(c: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 16
	var r := float(c[2])
	var y0: float = lv.ground([c[0], c[1]]).y
	for j in N:
		for i in N:
			for k in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				var x: float = lerpf(-r, r, float(i + k[0]) / N)
				var z: float = lerpf(-r, r, float(j + k[1]) / N)
				st.set_uv(Vector2(x, z))
				st.add_vertex(Vector3(x, clampf(lv.height_at(c[0] + x, c[1] + z) - y0, -1.5, 1.0), z)) # it does not climb a cliff
	return st.commit()


func offers() -> String:
	if on or lv.hero == null:
		return ""
	return "smoke to draw away" if _clouds.any(func(c): return _far(lv.hero.position, c) < c[2] + 22.0) else ""


func _far(p: Vector3, c: Array) -> float:
	return Vector2(p.x - c[0], p.z - c[1]).length()


func _wind() -> SliceWind:
	return other("wind") as SliceWind


func gifted(what: String, from: Vector3, dir: Vector3, reach: float) -> void:
	if what == "vayu" and _pits.is_empty(): # haze has no fire under it: a gust parts it for a while
		for c in _clouds:
			var to := Vector3(c[0] - from.x, 0, c[1] - from.z)
			if to.length() < reach + c[2] and (to.length() < c[2] or to.normalized().dot(dir) > 0.3):
				_parted = float(d.parts)


func tick(dt: float) -> void:
	var h := lv.hero
	var w := _wind()
	if not on and _pits.is_empty() and not d.until.is_empty() and lv.story.holds(d.until):
		finish()
	if w and _pits.is_empty() and w.steady > 0.5 and _clouds.any(func(c): return w.at(lv.ground([c[0], c[1]]), c[2]).length() > 0.2):
		_parted = maxf(_parted, 1.5)
	_parted = maxf(0.0, _parted - dt)
	var lit := _pits.any(func(p): return not p.out)
	thin = 0.0
	for i in _clouds.size(): # each cloud belongs to the pit named as its fourth number, or to all of them (-1)
		var c: Array = _clouds[i]
		var of := int(c[3]) if c.size() > 3 else (i if i < _pits.size() and d.clouds.is_empty() else -1)
		var want := on or _parted > 0.0
		if of >= 0 and of < _pits.size():
			var p: Dictionary = _pits[of]
			var wh: Dictionary = w.whirl(p.at, NEAR) if w else {}
			if not wh.is_empty() and not p.out:
				wh.black = 1.0
			want = want or p.out or not wh.is_empty()
		elif w and not on:
			var wh: Dictionary = w.whirl(lv.ground([c[0], c[1]]), c[2] + 1.0)
			if not wh.is_empty():
				wh.black = 1.0
				want = want or _pits.is_empty()
		if _thins.size() <= i:
			_thins.append(0.0)
		_thins[i] = move_toward(_thins[i], 1.0 if want else 0.0, dt * (0.9 if want else 0.5))
		_puffs[i].emitting = _thins[i] < 0.5
		for l: MeshInstance3D in _beds[i]:
			l.visible = _thins[i] < 0.98
			(l.material_override as ShaderMaterial).set_shader_parameter("shown", 1.0 - _thins[i])
		thin = maxf(thin, _thins[i])
	# the pits themselves
	if _grate:
		var found := lv.extras.filter(func(x): return x.id == d.by) # by its name, not by its kind
		var wheel: SliceExtra = found[0] if not found.is_empty() else null
		_blown = _blown + dt if wheel and wheel.on else 0.0
		if _blown > 1.2:
			_lifted = 10.0 # the ratchet holds it up for a while
		_lifted = maxf(0.0, _lifted - dt)
		_grate.position.y = move_toward(_grate.position.y, _pits[0].at.y + (2.6 if _lifted > 0.0 or on else 0.0), dt * 2.4)
	for i in _pits.size():
		_plumes[i].emitting = not _pits[i].out
	for p in _pits:
		if p.out and not on:
			p.t += dt
			if p.t > float(d.relight) and lit: # the other one's sparks light it again
				p.out = false
				p.fire.visible = true
				p.node.rotation.z = 0.0
				SliceBits.of(lv).wave(p.at + Vector3(0, 0.4, 0), 2.4, Color(1.0, 0.5, 0.15, 0.8), 0.5)
		if p.out:
			p.node.rotation.z = move_toward(p.node.rotation.z, 1.45, dt * 4.0)
			continue
		if h.position.distance_to(p.at) < 2.6 and h.mover.grounded() and (_grate == null or _lifted > 0.0) and _near_thin(p):
			lv.tip = "[s_interact]  Tip the cauldron over"
			if Input.is_action_just_pressed("s_interact") or lv.get_meta("robot_tips", false):
				p.out = true
				p.t = 0.0
				p.fire.visible = false
				lv.audio.play_at("swing2", p.at, -2.0, 0.6)
				SliceBits.of(lv).wave(p.at + Vector3(0, 0.3, 0), 2.0, Color(0.2, 0.2, 0.22, 0.8), 0.6)
				if _pits.all(func(x): return x.out):
					finish()
	# what the smoke does to him
	var inside := false
	for i in _clouds.size():
		inside = inside or (not on and _thins[i] < 0.55 and _far(h.position, _clouds[i]) < _clouds[i][2] - 0.8)
	if inside:
		_in += dt
		h.stone_pace = 0.55
		var bite := float(d.bite) * (1.0 + _in * 1.6) * dt
		if h.hp - bite > 1.0:
			h.hp -= bite
		else:
			h.take_hit(4.0, h.position + Vector3(0, 0, 1), true)
		if not _told:
			_told = true
			lv.hud.toast("The smoke bites. A wind could draw it away" if lv.gifts.grown("vayu") >= 3 or _pits.is_empty() else "The smoke bites")
	elif _in > 0.0:
		_in = 0.0
		h.stone_pace = 1.0


## Is the smoke round this pit drawn away? Nobody tips a cauldron he cannot see.
func _near_thin(p: Dictionary) -> bool:
	for i in _clouds.size():
		if _far(p.at, _clouds[i]) < 2.0:
			return _thins[i] > 0.5
	return true


func again() -> void:
	_in = 0.0
	lv.hero.stone_pace = 1.0


func memory() -> Dictionary:
	return {"on": on}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	for p in _pits:
		p.out = on
		p.fire.visible = not on

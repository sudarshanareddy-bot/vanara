extends SliceExtra
## A dead tree that leans. Lightning takes the highest thing near the spot: it splits, burns, and falls the way it leans.
##   "to": [x, z]    where its crown comes to lie. "lost": true: it falls into the river, and the river takes it
##   "alone": [x, z, r]   it is struck by itself when he comes into this circle (the first one, that he only sees)
## Lying, it is a way: he runs along it. It never gets lost, so no wrong stroke can shut the way.

const LEAN := 0.26 ## radians it leans before
const REACH := 3.6 ## the bolt finds it from so far
const BARK := "dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg"
const BUMPS := "dead_tree_trunk/textures/dead_tree_trunk_nor_gl_1k.jpg"
const CRACKS := "dead_tree_trunk/textures/char_cracks.png" ## the bark's furrows: only they glow (made from the bark picture)
const CHARRED := Color(0.20, 0.17, 0.16) ## burnt wood under the same bark

var _pivot: Node3D
var _mat: StandardMaterial3D
var _way := Vector3.BACK ## the way it leans, flat
var _axis := Vector3.RIGHT
var _angle := LEAN ## from upright
var _goal := 1.5
var _speed := 0.0
var _falls := false
var _long := 12.0
var _r := 0.42
var _burn := 0.0
var _fires: Array = []
var _limb: SliceWorld.Limb
var _trunk_box: SliceWorld.Box
var _drift := 0.0
var _rng := RandomNumberGenerator.new()


func first() -> Dictionary:
	return {"to": [0, 0], "lost": false, "alone": [], "thick": 0.46}


func keeps_clear(x: float, z: float) -> bool:
	var a := Vector2(d.at[0], d.at[1])
	return Vector2(x, z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, Vector2(d.to[0], d.to[1]))) < 2.6


func begin() -> void:
	_rng.seed = hash(d.at)
	_r = float(d.thick)
	var a := position
	var b := lv.ground(d.to)
	if d.lost:
		b.y = SliceCountry.WATER - 0.6
	_way = ((b - a) * Vector3(1, 0, 1)).normalized()
	_axis = Vector3.UP.cross(_way).normalized()
	var far := ((b - a) * Vector3(1, 0, 1)).length()
	_goal = PI * 0.5 + atan2(a.y + 0.35 - (b.y + 0.22), far)
	_long = sqrt(far * far + pow(b.y - a.y, 2)) + 1.6
	_pivot = Node3D.new()
	add_child(_pivot)
	_mat = StandardMaterial3D.new()
	_mat.albedo_texture = lv._tex(BARK)
	_mat.albedo_color = Color(0.80, 0.74, 0.70)
	_mat.normal_enabled = true
	_mat.normal_texture = lv._tex(BUMPS)
	_mat.roughness = 0.85
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.emission_enabled = true
	_mat.emission = Color(1.0, 0.42, 0.10)
	_mat.emission_texture = lv._tex(CRACKS) # a whole glowing trunk was a flat orange strip
	_mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	_mat.emission_energy_multiplier = 0.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_grow_wood(st)
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = _mat
	n.set_meta("dressed", true)
	_pivot.add_child(n)
	var root := SurfaceTool.new() # the stump stays when it falls
	root.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tube(root, [Vector3(0, -0.8, 0), Vector3(0, 0.0, 0), Vector3(0, 0.45, 0), _way * 0.12 + Vector3(0, 0.85, 0)], [_r * 2.3, _r * 1.75, _r * 1.25, _r * 0.75], 11, 0.2)
	for i in 6:
		var w := Vector3(cos(TAU * i / 6.0 + 0.4), 0, sin(TAU * i / 6.0 + 0.4))
		_tube(root, [Vector3(0, 0.35, 0) + w * _r, w * _r * 2.2 + Vector3(0, 0.02, 0), w * _r * 3.6 + Vector3(0, -0.5, 0)], [_r * 0.55, _r * 0.42, _r * 0.15], 6, 0.12)
	var m := MeshInstance3D.new()
	m.mesh = root.commit()
	m.material_override = _mat.duplicate()
	m.set_meta("dressed", true)
	add_child(m)
	_trunk_box = lv.world.add_box(Vector2(a.x, a.z), Vector2(_r, _r) * 1.1, 0.0, a.y - 1.5, a.y + _long * 0.6)
	_show()


## Trunk, broken top and bare branches, along +y. Branches only where nobody walks later: from the landing on.
func _grow_wood(st: SurfaceTool) -> void:
	var line := []
	var thick := []
	for i in 9:
		var k := i / 8.0
		var bend := Vector3(sin(k * 5.0) * 0.10 * k, 0, cos(k * 4.0) * 0.08 * k)
		line.append(Vector3(0, 0.2 + k * _long, 0) + bend)
		thick.append(lerpf(_r, _r * 0.52, k))
	_tube(st, line, thick, 12, 0.13)
	for i in 9:
		var up := _long * lerpf(0.80, 1.0, i / 8.0)
		_branch(st, Vector3(0, up, 0), TAU * i * 0.382, _rng.randf_range(1.6, 3.4), _r * _rng.randf_range(0.22, 0.42), 2)
	for i in 4: # broken stubs on the way, short enough to step over
		_branch(st, Vector3(0, _long * (0.25 + 0.13 * i), 0), TAU * (i * 0.5 + 0.25) + 0.3, 0.35, _r * 0.2, 0)


func _branch(st: SurfaceTool, from: Vector3, turn: float, long: float, r: float, more: int) -> void:
	var way := Vector3(cos(turn), 0.75, sin(turn)).normalized()
	var line := [from]
	for i in 4:
		way = (way + Vector3(_rng.randf_range(-0.35, 0.35), _rng.randf_range(-0.05, 0.4), _rng.randf_range(-0.35, 0.35))).normalized()
		line.append(line[-1] + way * long * 0.25)
	_tube(st, line, [r, r * 0.8, r * 0.6, r * 0.4, r * 0.12], 6, 0.1)
	if more > 0:
		for i in 3:
			_branch(st, line[1 + i], turn + _rng.randf_range(-1.6, 1.6), long * 0.55, r * 0.5, more - 1)


static func _tube(st: SurfaceTool, line: Array, thick: Array, sides: int, rough: float) -> void:
	var rows := []
	var along := 0.0
	for i in line.size():
		var way: Vector3 = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var u := way.cross(Vector3(0.3, 0.1, 0.94)).normalized()
		var v := way.cross(u)
		if i > 0:
			along += (line[i] as Vector3).distance_to(line[i - 1])
		var row := []
		for s in sides + 1:
			var a := TAU * (s % sides) / sides
			var r: float = thick[i] * (1.0 + rough * sin(a * 3.0 + i * 0.7) + rough * 0.6 * sin(a * 5.0 - i * 1.3))
			var n := u * cos(a) + v * sin(a)
			row.append([line[i] + n * r, n, Vector2(float(s) / sides, along * 0.22)])
		rows.append(row)
	for i in rows.size() - 1:
		for s in sides:
			for q in [rows[i][s], rows[i + 1][s], rows[i + 1][s + 1], rows[i][s], rows[i + 1][s + 1], rows[i][s + 1]]:
				st.set_color(Color.WHITE)
				st.set_normal(q[1])
				st.set_uv(q[2])
				st.set_tangent(Plane(Vector3.UP, 1.0))
				st.add_vertex(q[0])


func _show() -> void:
	_pivot.transform = Transform3D(Basis(_axis, _angle), Vector3(0, 0.15, 0))


func crossing() -> Array:
	return [] if d.lost else [d.at, d.to]


func gift_spots(what: String) -> Array:
	return [position] if what == "indra" and not on and not _falls else []


func gifted(what: String, from: Vector3, _dir: Vector3, _reach: float) -> void:
	if what == "indra" and not on and not _falls and Vector2(from.x - position.x, from.z - position.z).length() < REACH:
		for x in lv.extras: # only the nearest one
			if x != self and x.get_script() == get_script() and not x.on and not x._falls and Vector2(from.x - x.position.x, from.z - x.position.z).length() < Vector2(from.x - position.x, from.z - position.z).length():
				return
		strike()


## Dead bark comes off in his hand: nobody climbs up here to leap across.
func rock_holds(p: Vector3) -> int:
	return -1 if not on and Vector2(p.x - position.x, p.z - position.z).length() < 1.6 else 0


func strike() -> void:
	_falls = true
	_burn = 14.0 # the cracks glow on for a while after the flames
	_speed = 0.12
	var c := lv.gifts.col("indra") if lv.gifts.have.has("indra") else SliceRealm.col(SliceGifts.book()["indra"].col)
	var top := position + Basis(_axis, _angle) * Vector3(0, _long * 0.92, 0)
	SliceGodFx.stroke(lv, top, position + Vector3(0, 0.6, 0), 0.5, c, 0.5, 6)
	SliceBits.of(lv).throw("shard", 60, position + Vector3(0, 1.2, 0), {"spread": 80.0, "speed": [4.0, 12.0], "round": 0.5, "high": 2.0, "fall": 13.0, "drag": 0.4, "life": [0.7, 1.6], "size": [0.06, 0.26], "long": 2.2, "spin": 3.0, "floor": position.y + 0.03, "colours": [Color(0.36, 0.25, 0.16), Color(0.16, 0.10, 0.07), Color(0.62, 0.46, 0.30)]})
	lv.audio.play_at("bolt", position, 3.0, 0.45)
	for q in [0.25, 0.55, 0.85]:
		var f := SliceFx.fire(0.7, q == 0.55)
		_pivot.add_child(f)
		f.position = Vector3(0, _long * q, 0)
		_fires.append(f)


func tick(dt: float) -> void:
	if d.alone.size() == 3 and not on and not _falls and Vector2(lv.hero.position.x - d.alone[0], lv.hero.position.z - d.alone[1]).length() < d.alone[2]:
		var top := position + Basis(_axis, _angle) * Vector3(0, _long * 0.8, 0)
		SliceGlory.bolt(lv, top, SliceRealm.col(SliceGifts.book()["indra"].col))
		lv.audio.play_at("slam", position, 4.0, 1.2)
		lv.kick(0.3)
		strike()
	if _burn > 0.0:
		_burn = maxf(0.0, _burn - dt)
		_mat.emission_energy_multiplier = (0.2 + 1.2 * clampf((_burn - 4.0) / 8.0, 0.0, 1.0)) * (0.75 + 0.25 * sin(lv.elapsed * 7.0)) * minf(_burn, 1.0)
		_mat.albedo_color = _mat.albedo_color.lerp(CHARRED, minf(dt * 1.6, 1.0))
		for f in _fires:
			f.scale = Vector3.ONE * clampf((_burn - 7.0) / 3.0, 0.01, 1.0)
		if _burn <= 7.0 and not _fires.is_empty():
			for f in _fires:
				f.queue_free()
			_fires.clear()
	if _falls and not on:
		_speed += dt * (0.35 + 1.5 * sin(_angle)) * 1.25
		_angle += _speed * dt
		if _angle >= _goal:
			_angle = _goal
			_lands()
		_show()
		# whoever stands under it is struck
		var a := position + Vector3(0, 0.3, 0)
		var b := a + Basis(_axis, _angle) * Vector3(0, _long, 0)
		if _angle > _goal - 0.35:
			for e in lv.demons.duplicate():
				if is_instance_valid(e) and not e.dead and Geometry3D.get_closest_point_to_segment(e.position + Vector3(0, 1, 0), a, b).distance_to(e.position + Vector3(0, 1, 0)) < 1.4:
					lv.gifts._blow(e, 60.0, a, 3.0, "down", 60.0)
	elif on and d.lost and _drift < 9.0: # the river turns it and takes it under
		_drift += dt
		_pivot.position += Vector3(-0.35, -0.10, -0.8) * dt * minf(_drift, 2.0)
		_pivot.rotate_y(dt * 0.10)
		if _drift >= 9.0:
			_pivot.visible = false


func _lands() -> void:
	finish()
	var a := position + Vector3(0, 0.3, 0)
	var top := a + Basis(_axis, _angle) * Vector3(0, _long, 0)
	lv.kick(0.5)
	lv.audio.play_at("slam", top, 4.0, 0.7)
	for k in [0.35, 0.6, 0.85, 1.0]:
		var p := a.lerp(top, k)
		if lv.height_at(p.x, p.z) < SliceCountry.WATER:
			SliceFx.splash(lv, Vector3(p.x, SliceCountry.WATER, p.z), 1.6)
		else:
			SliceFx.burst(lv, Vector3(p.x, lv.height_at(p.x, p.z) + 0.2, p.z), "dust", Vector3.UP, 1.6)
	_lie()


func _lie() -> void:
	_trunk_box.y1 = position.y + 0.55
	if d.lost:
		return
	var a := position + Vector3(0, 0.15, 0)
	var turn := Basis(_axis, _angle)
	var prev: SliceWorld.Limb = null
	for i in 4: # in short pieces, so that it is found from every square it crosses
		prev = lv.world.add_limb(a + turn * Vector3(0, 0.3 + _long * i / 4.0, 0), a + turn * Vector3(0, 0.3 + _long * (i + 1) / 4.0, 0), lerpf(_r, _r * 0.52, i / 4.0), lerpf(_r, _r * 0.52, (i + 1) / 4.0), prev)
	_limb = prev


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	if on:
		_falls = true
		_angle = _goal
		_show()
		_lie()
		_mat.albedo_color = CHARRED
		if d.lost:
			_pivot.visible = false
			_drift = 99.0


func sign_at() -> Vector3:
	return position + Vector3(0, 4, 0)

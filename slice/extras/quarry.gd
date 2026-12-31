extends SliceExtra
## The quarry of The Smallest Builder. First the heart of the rock: a great boulder that Nala has knocked on; three heavy
## blows (or six light ones) and it breaks into four squared stones that roll down the chute into the sea. Behind it stands a
## small old shrine that has nearly fallen down; he puts it up again, a post, a post, the roof.
## "at": the boulder; "way": the chute [[x, z], ...] down to the water; "shrine" [x, z, turn];
## "ready": facts from which on he may strike; "mend": facts from which on the shrine may be raised.
## It opens "heart" by itself (fact extra:<id>); the shrine is the second extra {"do": "quarry", "part": "shrine"}.

const HARD := 6.0

var _rock: MeshInstance3D
var _lump: SliceWorld.Box
var _cracks: Array[MeshInstance3D] = []
var _took := 0.0
var _wait := 0.0
var _rolling: Array = [] ## {n, t, at (metres along the way), pace, turn}
var _way: Array = []
var _long := 0.0
var _parts: Array = [] ## the shrine: {n, lies, stands, k, at}
var _t := 0.0


func first() -> Dictionary:
	return {"part": "heart", "way": [], "shrine": [0, 0, 0], "ready": [], "mend": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 5.0


func begin() -> void:
	position = lv.ground(d.at)
	if d.part == "shrine":
		_shrine()
	else:
		_heart()


# ------------------------------------------------------------------ the heart of the rock
func _heart() -> void:
	var mesh: Mesh = SliceBoulders.models()[2]
	var box := mesh.get_aabb()
	var size := Vector3(7.2, 6.4, 6.6)
	_rock = MeshInstance3D.new()
	_rock.mesh = mesh
	_rock.material_override = SliceBoulders.material(lv.ground_mask)
	_rock.basis = Basis(Vector3.RIGHT, PI) * Basis.from_scale(size / box.size) # its broad side below
	var lies: AABB = Transform3D(_rock.basis, Vector3.ZERO) * box
	_rock.position = Vector3(-lies.get_center().x, -1.0 - lies.position.y, -lies.get_center().z)
	_rock.set_meta("dressed", true)
	add_child(_rock)
	_lump = lv.world.add_box(Vector2(position.x, position.z), Vector2(2.6, 2.4), 0.3, position.y - 1.0, position.y + 5.1)
	var tm := mesh.generate_triangle_mesh()
	var inv := _rock.transform.affine_inverse()
	var hit_at := func(a: float, y: float) -> Vector3: # where a line towards the middle meets the stone, on his side of it
		var from := Vector3(sin(a) * 9.0, y, cos(a) * 9.0)
		var h := tm.intersect_ray(inv * from, (inv.basis * (Vector3(0, y, 0) - from)).normalized())
		return _rock.transform * (h.position as Vector3) + from.normalized() * 0.05 if h else Vector3.INF
	var face := -PI * 0.62 # it looks towards the path and the camera
	for k in 3: # Nala's chalk: a ring round the heart, then cracks that run out from it with every blow
		var st := SliceSeaThings.new()
		st.st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.line = -99.0
		if k == 0:
			for i in 14:
				var a: Vector3 = hit_at.call(face + 0.16 * cos(TAU * i / 14.0), 1.35 + 0.42 * sin(TAU * i / 14.0))
				var b: Vector3 = hit_at.call(face + 0.16 * cos(TAU * (i + 1) / 14.0), 1.35 + 0.42 * sin(TAU * (i + 1) / 14.0))
				if a != Vector3.INF and b != Vector3.INF:
					st.pole(a, b, 0.035, 0.035, Color(0.95, 0.93, 0.86), 5, false)
		else:
			for ray in 4:
				var dir := TAU * ray / 4.0 + 0.5 + k * 0.7
				var last: Vector3 = hit_at.call(face, 1.35)
				for i in 7:
					var go := (i + 1) / 7.0
					var p: Vector3 = hit_at.call(face + cos(dir + 0.4 * sin(i * 2.3)) * 0.75 * go * (0.6 + 0.4 * k), 1.35 + sin(dir + 0.4 * sin(i * 2.3)) * 1.6 * go)
					if p != Vector3.INF and last != Vector3.INF and p.y > 0.1:
						st.pole(last, p, 0.05 * (1.2 - go), 0.05 * (1.1 - go), Color(0.05, 0.04, 0.035), 4, false)
					last = p
		var n := MeshInstance3D.new()
		n.mesh = st.st.commit()
		n.material_override = SliceStrand._skin(0.95)
		n.set_meta("dressed", true)
		n.visible = false
		add_child(n)
		_cracks.append(n)
	_way = d.way.map(func(p): return lv.ground(p))
	for i in range(1, _way.size()):
		_long += _way[i - 1].distance_to(_way[i])


func sign_at() -> Vector3:
	return position + Vector3(0, 2.6, 0)


func struck(h: SliceHero, c: Dictionary) -> void:
	if d.part != "heart" or on or not lv.story.holds(d.ready):
		return
	var to := (position - h.position) * Vector3(1, 0, 1)
	if to.length() > 5.4 or to.normalized().dot(h.forward()) < 0.45 or _wait > 0.0:
		return
	_wait = 0.25
	var heavy: bool = c.dmg >= 22.0
	_took += 2.0 if heavy else 1.0
	var at := h.position + h.forward() * 1.6 + Vector3(0, 1.2, 0)
	SliceFx.burst(lv, at, "dust", -h.forward() + Vector3.UP * 0.5, 1.4 if heavy else 0.7)
	SliceBits.of(lv).throw("shard", 14 if heavy else 6, at, {"dir": -h.forward() + Vector3.UP, "spread": 50.0, "speed": [2.0, 6.0], "fall": 13.0, "life": [0.4, 0.9], "size": [0.05, 0.16], "colours": [Color(0.55, 0.51, 0.46), Color(0.36, 0.33, 0.30)]})
	lv.kick(0.32 if heavy else 0.14)
	lv.audio.play_at("slam", at, -3.0 if heavy else -9.0, 0.9)
	_cracks[1].visible = _took >= 2.0
	_cracks[2].visible = _took >= 4.0
	if _took >= HARD:
		_breaks()


func _breaks() -> void:
	for i in 7:
		SliceFx.burst(lv, position + Vector3(randf_range(-2.5, 2.5), randf_range(0.5, 4.0), randf_range(-2.5, 2.5)), "dust", Vector3.UP, 2.4)
	lv.kick(0.9)
	lv.hitstop(0.12)
	lv.audio.play_at("slam", position, 3.0, 0.45)
	_gone()
	var mat := SliceCauseway.stone(lv)
	for i in 4:
		var n := MeshInstance3D.new()
		n.mesh = SliceCauseway._block()
		n.scale = Vector3.ONE * 2.3
		n.material_override = mat
		n.set_meta("dressed", true)
		lv.add_child(n)
		var from: Vector3 = position + Vector3([-1.3, 1.2, -1.1, 1.3][i], [1.2, 1.2, 3.4, 3.4][i], [-1.2, -1.0, 1.0, 1.1][i])
		n.position = from
		_rolling.append({"n": n, "t": -0.7 * i - 0.25, "at": 0.0, "pace": 1.0, "from": from, "off": [-1.0, 0.9, -0.3, 1.3][i], "turn": Basis(Vector3.UP, i * 1.1)})
	finish()


func _gone() -> void:
	_rock.visible = false
	_lump.y1 = _lump.y0 - 1.0
	for c in _cracks:
		c.visible = false


## A squared stone rolls: from edge to edge, faster and faster, and leaps where the way drops.
func _roll(q: Dictionary, dt: float) -> void:
	q.t += dt
	if q.t < 0.0:
		return
	var n: MeshInstance3D = q.n
	q.pace = minf(q.pace + dt * 3.4, 11.0)
	q.at += q.pace * dt
	var i := 1
	var left: float = q.at
	while i < _way.size() - 1 and left > _way[i - 1].distance_to(_way[i]):
		left -= _way[i - 1].distance_to(_way[i])
		i += 1
	var way: Vector3 = (_way[i] - _way[i - 1]) * Vector3(1, 0, 1)
	var dir := way.normalized()
	var p: Vector3 = _way[i - 1] + dir * left + dir.cross(Vector3.UP) * q.off
	var ground := lv.height_at(p.x, p.z)
	var spin: float = q.at / 1.15
	var edge := absf(sin(spin * 2.0)) * 0.34 # it stands higher on its edge
	var y := maxf(ground, SliceCountry.WATER - 0.7) + 1.1 + edge
	var come := smoothstep(0.0, 0.7, q.t)
	n.position = (q.from as Vector3).lerp(Vector3(p.x, y, p.z), come)
	n.basis = (Basis(dir.cross(Vector3.DOWN), spin) * (q.turn as Basis)).scaled(Vector3.ONE * 2.3)
	if fmod(spin, PI / 2) < q.pace * dt / 1.15 and ground > SliceCountry.WATER:
		SliceFx.burst(lv, Vector3(p.x, ground, p.z), "dust", Vector3.UP, 0.9)
		lv.audio.play_at("slam", n.position, -10.0, randf_range(0.9, 1.2))
	if q.at > _long:
		SliceFx.splash(lv, Vector3(p.x, SliceWorld.WATER, p.z), 3.0)
		lv.audio.play_at("slam", n.position, -4.0, 0.6)
		n.queue_free()
		_rolling.erase(q)


# ------------------------------------------------------------------ the shrine
func _shrine() -> void:
	var yaw := deg_to_rad(d.shrine[2])
	rotation.y = yaw
	var base := SliceCarver.new()
	base.ring([[1.55, -1.4], [1.55, 0.10], [1.42, 0.16], [1.42, 0.34, "petals"], [1.52, 0.42], [1.52, 0.50]], 0.0, 0.0)
	base.slab(Vector3(0, 0.50, 0), 1.52, 1.52)
	base.box(Vector3(0, 0.50, 1.05), Vector3(1.9, 1.9, 0.30)) # the back wall still stands
	SliceOrnatePieces._hang(self, base.mesh(), "granite", lv)
	var lamp := SliceProps.make("diya")
	lamp.position = Vector3(0, 0.5, -0.2)
	lamp.visible = false
	add_child(lamp)
	lamp.name = "Diya"
	for s: float in [-1.0, 1.0]:
		var c := SliceCarver.new()
		SliceOrnate.pillar(c, Vector3.ZERO, 1.92, 0.19)
		_part(c, Transform3D(Basis.IDENTITY, Vector3(s * 1.05, 0.5, -1.05)),
			Transform3D(Basis(Vector3.UP, s * 0.7) * Basis(Vector3.RIGHT, -PI / 2 + 0.06), Vector3(s * 2.0, 0.02, -1.7)) if s < 0.0 else Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, -PI / 2 + 0.05), Vector3(1.9, 0.02, -2.1)))
	var r := SliceCarver.new()
	r.ring([[1.45, 0.0], [1.75, 0.10], [1.75, 0.22], [1.50, 0.34, "geese"], [1.36, 0.44]], 0.0, 0.0)
	r.slab(Vector3(0, 0.44, 0), 1.36, 1.36)
	r.slab(Vector3(0, 0.0, 0), 1.45, 1.45, false, true)
	SliceOrnate.kuta(r, Vector3(0, 0.44, 0), 1.9, 1.25)
	_part(r, Transform3D(Basis.IDENTITY, Vector3(0, 2.42, 0)), Transform3D(Basis(Vector3.RIGHT, -0.62), Vector3(0, 1.25, -0.62)))
	lv.world.add_box(Vector2(position.x, position.z), Vector2(1.6, 1.6), yaw, position.y - 1.0, position.y + 0.5)
	lv.world.add_box(Vector2(position.x, position.z) + Vector2(sin(yaw), cos(yaw)) * 1.05, Vector2(1.0, 0.3), yaw, position.y, position.y + 2.4)


func _part(c: SliceCarver, stands: Transform3D, lies: Transform3D) -> void:
	var n := Node3D.new()
	add_child(n)
	SliceOrnatePieces._hang(n, c.mesh(), "granite", lv)
	n.transform = lies
	_parts.append({"n": n, "stands": stands, "lies": lies, "k": 0.0, "up": false})


func _raise_part(q: Dictionary, dt: float) -> void:
	if not q.up or q.k >= 1.0:
		return
	q.k = minf(q.k + dt / 1.5, 1.0)
	var k := smoothstep(0.0, 1.0, q.k)
	var a: Transform3D = q.lies
	var b: Transform3D = q.stands
	q.n.transform = Transform3D(Basis(a.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(), k)), a.origin.lerp(b.origin, k) + Vector3(0, 0.9 * sin(k * PI), 0))
	if q.k >= 1.0:
		SliceFx.burst(lv, q.n.global_position, "dust", Vector3.UP, 0.8)
		lv.audio.play_at("slam", q.n.global_position, -8.0, 1.0)
		lv.kick(0.12)
		if _parts.all(func(o): return o.k >= 1.0):
			get_node("Diya").visible = true
			lv.audio.play("bell", -8.0)
			finish()


func tick(dt: float) -> void:
	_t += dt
	_wait -= dt
	for q in _rolling.duplicate():
		_roll(q, dt)
	if d.part == "heart":
		if not on:
			_cracks[0].visible = lv.story.holds(d.ready)
		return
	for q in _parts:
		_raise_part(q, dt)
	if on or not lv.story.holds(d.mend) or _parts.any(func(q): return q.up and q.k < 1.0):
		return
	var h := lv.hero
	for q in _parts: # the posts first, then the roof they carry
		if q.up:
			continue
		if q == _parts[-1] and not (_parts[0].up and _parts[1].up):
			continue
		if Vector2(h.position.x - q.n.global_position.x, h.position.z - q.n.global_position.z).length() < 2.6 and h.mover.grounded():
			lv.tip = "[s_interact]  " + ("Lift the roof back" if q == _parts[-1] else "Set the post up")
			if Input.is_action_just_pressed("s_interact"):
				q.up = true
				h.face_to(q.n.global_position) if h.has_method("face_to") else null
			return


func memory() -> Dictionary:
	return {"on": on, "parts": _parts.map(func(q): return q.up)}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	if d.part == "heart":
		_took = 0.0
		if on:
			_gone()
		else:
			_rock.visible = true
			_lump.y1 = position.y + 5.1
		return
	for i in _parts.size():
		var up: bool = on or i < m.get("parts", []).size() and m.parts[i]
		_parts[i].up = up
		_parts[i].k = 1.0 if up else 0.0
		_parts[i].n.transform = _parts[i].stands if up else _parts[i].lies
	get_node("Diya").visible = on

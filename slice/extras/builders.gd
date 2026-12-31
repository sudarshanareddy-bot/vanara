extends SliceExtra
## The host at work round a building place, only to be seen: carriers who go to and fro on a way with rocks on their shoulders,
## teams of six who pull a stone on a sledge, and stacks of hewn blocks (these are solid).
## "carriers": [{"way": [[x, z], ...], "n": 5, "when": [facts]}], "sledges": the same with "n" pullers, "stacks": [[x, z, turn, blocks], ...]
## "face": [[x, z, turn, blocks wide, tiers], ...] a wall of the quarry, cut in steps, solid; turn: which way it looks.
## "rubble": [[x, z, radius, how many], ...] chips and broken corners; "awnings": [[x, z, turn, colour], ...] cloth on four poles.
## Whoever comes too near the player waits until he has passed.

const FAR := 55.0 ## from here on they are not drawn and do not walk
const WALK := 1.25
const LOOKS := ["soldier", "worker1", "bear", "worker2", "scout", "worker3"]
const TINTS := ["b89060", "c8a878", "ffffff", "a87850", "d0b890", "c09868"]

var _men: Array = [] ## {f, way, long, at, back (he goes home empty), rock, when, off}
var _teams: Array = [] ## {men, sled, rope, way, long, at, when}


func first() -> Dictionary:
	return {"carriers": [], "sledges": [], "stacks": [], "face": [], "rubble": [], "awnings": []}


func keeps_clear(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for q in d.stacks:
		if p.distance_to(Vector2(q[0], q[1])) < 3.5:
			return true
	for q in d.face:
		var l := (p - Vector2(q[0], q[1])).rotated(deg_to_rad(q[2]))
		if absf(l.x) < q[3] * 1.5 + 1.0 and l.y < 2.5 and l.y > -2.0 * q[4] - 1.0:
			return true
	for q in d.awnings:
		if p.distance_to(Vector2(q[0], q[1])) < 3.2:
			return true
	for q in d.carriers + d.sledges:
		for i in range(1, q.way.size()):
			var a := Vector2(q.way[i - 1][0], q.way[i - 1][1])
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, Vector2(q.way[i][0], q.way[i][1]))) < 1.8:
				return true
	return false


func begin() -> void:
	global_transform = Transform3D.IDENTITY
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id) + 9
	var mat := SliceCauseway.stone(lv)
	var all: Array = []
	for q in d.stacks:
		var g := lv.ground([q[0], q[1]])
		var turn := deg_to_rad(q[2])
		var on_ := Basis(Vector3.UP, turn)
		var spots := [Vector3(-1.05, 0, 0), Vector3(1.05, 0, 0.1), Vector3(0.05, 1.12, 0), Vector3(-0.2, 0, 1.9), Vector3(1.9, 0, 1.8), Vector3(-2.9, 0, -0.5)]
		var top := -INF
		for i in mini(int(q[3]), spots.size()):
			var size := Vector3(rng.randf_range(1.75, 2.0), rng.randf_range(1.05, 1.2), rng.randf_range(1.4, 1.7))
			var p: Vector3 = g + on_ * (spots[i] as Vector3)
			p.y = lv.height_at(p.x, p.z) - 0.16 + size.y * 0.5 if spots[i].y == 0.0 else top + size.y * 0.5 - 0.05
			if i < 2:
				top = maxf(top, p.y + size.y * 0.5)
			var b := on_ * Basis(Vector3.UP, rng.randf_range(-0.12, 0.12))
			all.append(Transform3D(b * Basis.from_scale(size), p))
			lv.world.add_box(Vector2(p.x, p.z), Vector2(size.x, size.z) * 0.48, b.get_euler().y, p.y - size.y * 0.5 - 0.3, p.y + size.y * 0.5)
	for q in d.face: # each tier a step back, some blocks already taken out
		var on_ := Basis(Vector3.UP, deg_to_rad(q[2]))
		var g := lv.ground([q[0], q[1]])
		for tier in int(q[4]):
			var x: float = -q[3] * 1.5 + rng.randf_range(-0.6, 0.6)
			var end: float = q[3] * 1.5 - tier * 0.8
			while x < end:
				var size := Vector3(rng.randf_range(2.3, 3.9), 2.2 + rng.randf_range(-0.12, 0.12), 3.4)
				var back := tier * 1.7 + rng.randf_range(0.0, 0.7)
				var p: Vector3 = g + on_ * Vector3(x + size.x * 0.5, 0, -back - 1.0)
				p.y = g.y + tier * 2.1 + size.y * 0.5 - 0.25
				x += size.x * 0.99
				if tier == int(q[4]) - 1 and rng.randf() < 0.3:
					continue
				var deep := 4.5 if tier == 0 else 0.0
				size.y += deep
				p.y -= deep * 0.5
				var b := on_ * Basis(Vector3.UP, rng.randf_range(-0.03, 0.03))
				all.append(Transform3D(b * Basis.from_scale(size), p))
				lv.world.add_box(Vector2(p.x, p.z), Vector2(size.x, size.z) * 0.49, b.get_euler().y, p.y - size.y * 0.5, p.y + size.y * 0.5)
	for q in d.rubble:
		for i in int(q[3]):
			var a := rng.randf() * TAU
			var r: float = q[2] * sqrt(rng.randf())
			var x: float = q[0] + cos(a) * r
			var z: float = q[1] + sin(a) * r
			var k := rng.randf_range(0.10, 0.34) * (1.6 if i % 9 == 0 else 1.0)
			all.append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.6, 0.6), a * 3.0, rng.randf_range(-0.6, 0.6))) * Basis.from_scale(Vector3(k * 1.4, k * 0.7, k)), Vector3(x, lv.height_at(x, z) + k * 0.12, z)))
	_awnings()
	if not all.is_empty():
		var mm := SliceBoulders.many(SliceCauseway._block(), all, mat)
		mm.set_meta("dressed", true)
		add_child(mm)
	for q in d.carriers:
		var way: Array = q.way.map(func(p): return Vector2(p[0], p[1]))
		var long := _length(way)
		for i in int(q.get("n", 4)):
			_men.append({"f": null, "i": _men.size(), "way": way, "long": long, "at": long * 2.0 * i / q.get("n", 4), "when": q.get("when", []), "off": rng.randf_range(-0.35, 0.35), "rock": null, "v": 0.0})
	for q in d.sledges:
		var way: Array = q.way.map(func(p): return Vector2(p[0], p[1]))
		_teams.append({"men": [], "n": int(q.get("n", 6)), "way": way, "long": _length(way), "at": float(q.get("from", 0.0)), "when": q.get("when", []), "sled": null, "wait": 0.0, "mat": mat})


## Shade for those who rest: a cloth that sags between four poles.
func _awnings() -> void:
	if d.awnings.is_empty():
		return
	var st := SliceSeaThings.new()
	st.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.line = -99.0
	for q in d.awnings:
		var on_ := Transform3D(Basis(Vector3.UP, deg_to_rad(q[2])), lv.ground([q[0], q[1]]))
		var c := Color(q[3])
		var tops := []
		for k in [Vector3(-1.9, 2.15, -1.4), Vector3(1.9, 2.3, -1.4), Vector3(1.9, 1.8, 1.4), Vector3(-1.9, 1.7, 1.4)]:
			var p: Vector3 = on_ * k
			var foot := Vector3(p.x, lv.height_at(p.x, p.z) - 0.3, p.z)
			st.pole(foot, p + Vector3(0, 0.12, 0), 0.055, 0.045, Color(0.42, 0.31, 0.20))
			tops.append(p)
			lv.world.add_box(Vector2(p.x, p.z), Vector2.ONE * 0.08, 0.0, foot.y, p.y)
		var n := 6
		var at := func(u: float, v: float) -> Vector3:
			var p: Vector3 = (tops[0] as Vector3).lerp(tops[1], u).lerp((tops[3] as Vector3).lerp(tops[2], u), v)
			return p - Vector3(0, 0.34 * sin(u * PI) * sin(v * PI) + 0.05 * sin(u * 9.0 + v * 5.0), 0)
		for i in n:
			for j in n:
				var u := float(i) / n
				var v := float(j) / n
				var s := 1.0 / n
				var col := c if (i / 1) % 2 == 0 else c.lightened(0.45)
				for up: float in [1.0, -1.0]:
					SliceStrand._tri(st.st, at.call(u, v) , at.call(u + s, v), at.call(u + s, v + s), col, Vector3.UP * up)
					SliceStrand._tri(st.st, at.call(u, v), at.call(u + s, v + s), at.call(u, v + s), col, Vector3.UP * up)
	var m := MeshInstance3D.new()
	m.mesh = st.st.commit()
	m.material_override = SliceStrand._skin(0.9)
	m.set_meta("dressed", true)
	add_child(m)


func _length(way: Array) -> float:
	var n := 0.0
	for i in range(1, way.size()):
		n += way[i - 1].distance_to(way[i])
	return n


func _on(way: Array, m: float) -> Array:
	for i in range(1, way.size()):
		var n: float = way[i - 1].distance_to(way[i])
		if m <= n or i == way.size() - 1:
			return [way[i - 1] + (way[i] - way[i - 1]).normalized() * minf(m, n), (way[i] - way[i - 1]).normalized()]
		m -= n
	return [way[0], Vector2(0, 1)]


func _floor(p: Vector2) -> Vector3:
	var y := maxf(lv.height_at(p.x, p.y), SliceCountry.WATER)
	return Vector3(p.x, lv.world.floor_at(Vector3(p.x, y + 1.6, p.y), 0.0, false).y, p.y)


func _somebody(i: int) -> SliceVanara:
	var f := SliceVanara.new()
	f.set_meta("who", LOOKS[i % LOOKS.size()])
	add_child(f)
	f.setup("jambavan" if LOOKS[i % LOOKS.size()] == "bear" else "runner", Color(TINTS[i % TINTS.size()]))
	return f


func tick(dt: float) -> void:
	var h := lv.hero.position
	for m in _men:
		var home: float = m.long
		var back: bool = m.at > home
		var q := _on(m.way, 2.0 * home - m.at if back else m.at)
		var dir: Vector2 = -q[1] if back else q[1]
		var side: Vector2 = Vector2(-dir.y, dir.x) * (0.85 + float(m.off))
		var p: Vector2 = q[0] + side
		var far := Vector2(h.x, h.z).distance_to(p)
		var shows: bool = far < FAR and lv.story.holds(m.when)
		if not shows:
			if m.f != null:
				m.f.queue_free()
				m.f = null
				m.rock = null
			m.at = fmod(m.at + WALK * dt, home * 2.0)
			continue
		if m.f == null:
			if far < 16.0 and m.get("seen", false):
				continue
			m.seen = true
			m.f = _somebody(m.i)
			m.rock = SliceStageThings.make("load_rock")
			m.f.add_child(m.rock)
			m.f.position = _floor(p)
			m.f.rotation.y = atan2(dir.x, dir.y)
		var ahead := Vector2(h.x - m.f.position.x, h.z - m.f.position.z)
		var stands: bool = ahead.length() < 1.7 and ahead.normalized().dot(dir) > -0.2
		m.v = move_toward(m.v, 0.0 if stands else WALK, dt * 3.0)
		m.at = fmod(m.at + m.v * dt, home * 2.0)
		m.f.position = m.f.position.lerp(_floor(p), clampf(dt * 8.0, 0, 1))
		m.f.rotation.y = lerp_angle(m.f.rotation.y, atan2(dir.x, dir.y), clampf(dt * 4.0, 0, 1))
		m.rock.visible = not back
		m.rock.position = Vector3(-0.29, 1.85, 0.08) * (1.0 if LOOKS[m.i % LOOKS.size()] != "bear" else 1.12)
		m.f.play_clip(("Load_Walk" if m.v > 0.3 else "Load") if not back else ("Walk" if m.v > 0.3 else "Idle"), 0.3)
	for t in _teams:
		_team(t, dt, h)


func _team(t: Dictionary, dt: float, h: Vector3) -> void:
	var q := _on(t.way, t.at)
	var shows: bool = Vector2(h.x, h.z).distance_to(q[0]) < FAR and lv.story.holds(t.when)
	if not shows:
		if t.sled:
			t.sled.queue_free()
			t.sled = null
			for f in t.men:
				f.queue_free()
			t.men.clear()
		return
	if t.sled == null:
		t.sled = Node3D.new()
		add_child(t.sled)
		var s := SliceProps.make("sledge")
		s.rotation.y = -PI / 2 # its runners lie along x
		s.scale = Vector3.ONE * 0.95
		t.sled.add_child(s)
		var b := MeshInstance3D.new()
		b.mesh = SliceCauseway._block()
		b.scale = Vector3(1.45, 1.1, 1.8)
		b.position.y = 0.78
		b.material_override = t.mat
		b.set_meta("dressed", true)
		t.sled.add_child(b)
		for i in t.n:
			t.men.append(_somebody(i * 5 + 1 if i % 3 else i + 3))
	var dir: Vector2 = q[1]
	t.wait -= dt
	var pulls: bool = t.at < t.long and t.wait <= 0.0
	var stands := Vector2(h.x, h.z).distance_to(q[0] + dir * 3.0) < 3.0
	var v := 0.55 * (0.55 + 0.45 * sin(Time.get_ticks_msec() * 0.0028)) if pulls and not stands else 0.0
	t.at += v * dt
	if t.at >= t.long:
		t.at = t.long
	var at := _floor(q[0])
	t.sled.position = at
	t.sled.rotation.y = lerp_angle(t.sled.rotation.y, atan2(dir.x, dir.y), 1.0)
	var fore := _floor(q[0] + dir)
	t.sled.rotation.x = -atan2(fore.y - at.y, 1.0)
	for i in t.men.size():
		var f: SliceVanara = t.men[i]
		var p: Vector2 = q[0] + dir * (2.6 + 1.05 * (i >> 1)) + Vector2(-dir.y, dir.x) * (0.45 if i % 2 else -0.45)
		f.position = _floor(p)
		f.rotation.y = atan2(dir.x, dir.y)
		f.play_clip("Walk" if v > 0.08 else "Idle", 0.35, clampf(v / 1.3, 0.35, 1.0) if v > 0.08 else 1.0)

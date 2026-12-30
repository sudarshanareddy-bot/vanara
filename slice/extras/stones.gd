class_name SliceStones
extends SliceExtra
## The floating stones of The Smallest Builder: a stretch of the bridge as a puzzle on a grid. A wave (extras/ocean.gd)
## pushes one stone; it slides in a straight line until something stops it. In a place of the bridge it holds if as many
## neighbours lie still beside it (bank, rock, laid stone) as strokes are cut into it; else it sinks and comes up where it
## began. A heavy blow knocks a laid stone loose again. Pushed out to the open sea, it comes back too.
## "map": rows from the near bank to the far one, first letter at -x: S bank, # rock, W a wreck (as a rock), . water, B place
## in the bridge, 1 to 4 a stone, R a raft (stops stones, holds nothing). Found and proved by tools/levels/stones/find.cpp.
## N: a stone that lies there from "when" on (the scene before laid it).
## 4 is the last stone of all: only three can lie beside it, so it rocks in its place until the facts "still" are true.
## "at": the middle of the first letter row's middle column; "when": facts from which on it can be played;
## "built": from the start it lies finished, until the facts "breaks" are true (then the stones go home, one by one).

signal laid(f: Dictionary)
signal sank(f: Dictionary)

const CELL := 3.4
const GOLD := Color(1.0, 0.72, 0.25)
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

static var skin: Material ## the hewn stone of the newest level that has such stones, for its scenes

var rows: Array = []
var wide := 9
var stones: Array[Dictionary] = [] ## {f (the float of ocean.gd), n strokes (0 raft), cell, home, laid, go {}, lines [materials]}
var sea: SliceOcean
var pushes := 0
var loose := {} ## the last stone, lying in its place and rocking
var _plan := {}
var _ghost: Node3D
var _pads: Array[MeshInstance3D] = []
var _first: Node3D ## the first stone of all, laid in a scene
var _broken := true
var _t := 0.0
var _told := 0.0


func first() -> Dictionary:
	return {"map": [], "when": [], "still": [], "breaks": [], "built": false, "says": {}, "top": 0.75}


func _read() -> void:
	if rows.is_empty():
		rows = d.map
		wide = (rows[0] as String).length()


func place(c: Vector2i) -> Vector3:
	return Vector3(d.at[0] + (c.x - (wide - 1) * 0.5) * CELL, SliceCountry.WATER, d.at[1] + c.y * CELL)


func cell_of(p: Vector3) -> Vector2:
	return Vector2((p.x - d.at[0]) / CELL + (wide - 1) * 0.5, (p.z - d.at[1]) / CELL)


func letter(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.x >= wide or c.y >= rows.size():
		return ""
	return rows[c.y][c.x]


# ------------------------------------------------------------------ the land under it
## Deep water in the grid, firm banks at both its ends.
func shape(w: SliceWorld) -> void:
	_read()
	var half := (wide * 0.5 + 0.9) * CELL
	var end: float = (rows.size() - 1) * CELL
	for j in w.deep + 1:
		var z: float = w.z0 + j - d.at[1]
		if z < -CELL * 4.4 or z > end + CELL * 4.4:
			continue
		for i in w.wide + 1:
			var x: float = w.x0 + i - d.at[0]
			if absf(x) > half + 5.0:
				continue
			var k := j * (w.wide + 1) + i
			var side := 1.0 - smoothstep(half - 2.0, half + 5.0, absf(x))
			var into := minf(z - CELL * 0.5, end - CELL * 0.5 - z) # metres of water, less than 0 on a bank
			var bank: float = SliceCountry.WATER + float(d.top)
			var y: float
			if into > -0.4:
				y = lerpf(bank, SliceCountry.WATER - 3.6, smoothstep(-0.4, 1.4, into))
			else:
				var back := smoothstep(CELL * 1.8, CELL * 4.2, -into)
				y = lerpf(bank, w.heights[k], back)
			w.heights[k] = lerpf(w.heights[k], y, side)


func keeps_clear(x: float, z: float) -> bool:
	_read()
	var c := cell_of(Vector3(x, 0, z))
	return c.x > -1.0 and c.x < wide and c.y > -1.4 and c.y < rows.size() + 0.4


# ------------------------------------------------------------------ building it
func begin() -> void:
	global_transform = Transform3D.IDENTITY # everything here is given in places of the world
	_read()
	sea = SliceOcean.of(lv)
	sea.guides.append(self)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id) + 3
	var mat := SliceCauseway.stone(lv)
	skin = mat
	for r in rows.size():
		for x in wide:
			var c := Vector2i(x, r)
			var p := place(c)
			match letter(c):
				"#":
					_rock(p, rng, letter(c + Vector2i(1, 0)) == "B" or letter(c - Vector2i(1, 0)) == "B" or absi(x - (wide >> 1)) < 2)
				"W":
					var size := Vector3(3.2, 2.6, 6.2)
					var n := SliceSeaThings.make("wreck", size, 1)
					add_child(n)
					n.global_position = p + Vector3(0, -0.28, CELL * 0.5 if letter(c + Vector2i(0, 1)) == "w" else 0.0)
					n.rotation = Vector3(0.05, PI * 0.06, 0.10)
					lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(1.5, 2.9), n.rotation.y, p.y - 3.0, p.y + 1.0)
				"N":
					_first = _stone(1, rng, mat)
					_first.visible = false
					add_child(_first)
					_first.global_position = p + Vector3(0, -0.28, 0)
				"B":
					_pads.append(_pad(p))
				"1", "2", "3", "4", "R":
					var n := 0 if letter(c) == "R" else int(letter(c))
					var q := {"id": "%s_%d_%d" % [id, x, r], "kind": "raft" if n == 0 else "stone", "at": [p.x, p.z], "held": true, "yaw": 0.0}
					if n > 0:
						q.size = [3.12, 2.0, 3.12]
						q.node = _stone(n, rng, mat)
					var f := sea.add_float(q)
					f.held = true
					stones.append({"f": f, "n": n, "cell": c, "home": c, "laid": false, "go": {}, "lines": q.node.get_meta("lines") if n > 0 else []})
	for r in [0, rows.size() - 1]:
		_quay(r, rng, mat)
	_ropes()
	_ghost = _make_ghost()
	add_child(_ghost)
	if d.built and not lv.story.holds(d.breaks) or d.built and d.breaks.is_empty():
		_finished()


## One stone: hewn all over, on its top the name of Rama, and the strokes that say how many neighbours it asks for.
func _stone(n: int, rng: RandomNumberGenerator, mat: Material) -> Node3D:
	var out := Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = SliceCauseway._block()
	m.material_override = mat
	m.scale = Vector3(3.12, 2.0, 3.12)
	m.rotation.y = (rng.randi() % 4) * PI / 2
	out.add_child(m)
	var name_ := Label3D.new()
	name_.text = "राम"
	name_.font = load("res://slice/assets/fonts/Eczar.ttf")
	name_.font_size = 150
	name_.pixel_size = 0.0062
	name_.modulate = Color(0.80, 0.16, 0.05)
	name_.outline_size = 0
	name_.shaded = true
	name_.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	name_.rotation = Vector3(-PI / 2, PI, 0)
	name_.position = Vector3(0, 1.012, 0.52)
	out.add_child(name_)
	var lines: Array = []
	for i in n:
		var b := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.20, 0.05, 1.0)
		b.mesh = box
		var pm := StandardMaterial3D.new()
		pm.albedo_color = Color(0.93, 0.88, 0.76)
		pm.roughness = 0.8
		pm.emission = GOLD
		b.material_override = pm
		b.position = Vector3((i - (n - 1) * 0.5) * 0.46, 1.0, -0.48)
		b.set_meta("dressed", true)
		out.add_child(b)
		lines.append(pm)
	out.set_meta("lines", lines)
	return out


func _rock(p: Vector3, rng: RandomNumberGenerator, low: bool) -> void:
	var mesh: Mesh = SliceBoulders.models()[rng.randi() % SliceBoulders.KINDS]
	var box := mesh.get_aabb()
	var up := 0.85 if low else rng.randf_range(1.3, 2.2)
	var high := up + 3.4
	var k := Vector3(3.75 / box.size.x, high / box.size.y, 3.75 / box.size.z)
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = SliceBoulders.material(lv.ground_mask)
	n.scale = k
	n.position = Vector3(p.x, p.y + up - high, p.z) - Vector3(box.get_center().x, box.position.y, box.get_center().z) * k
	n.set_meta("dressed", true)
	add_child(n)
	lv.world.add_lump(SliceWorld.measure_lump(mesh, Transform3D(Basis().scaled(k), Vector3.ZERO)), Transform3D(Basis.IDENTITY, n.position))


## Blocks laid along the edge of a bank: here one can stand and a stone can lie against it.
func _quay(r: int, rng: RandomNumberGenerator, mat: Material) -> void:
	var all: Array = []
	var s := 1.0 if r == 0 else -1.0
	var x := -0.5
	while x < wide - 0.5:
		var w := rng.randf_range(0.42, 0.72)
		var p := place(Vector2i(0, r)) + Vector3((x + w * 0.5) * CELL, 0, s * CELL * rng.randf_range(0.14, 0.22))
		var size := Vector3(w * CELL * 1.04, 3.2, CELL * 0.72)
		p.y += d.top + rng.randf_range(-0.10, 0.10) - size.y * 0.5
		all.append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.08, 0.08), rng.randf_range(-0.05, 0.05))) * Basis.from_scale(size), p))
		x += w
	var mm := SliceBoulders.many(SliceCauseway._block(), all, mat)
	mm.set_meta("dressed", true)
	add_child(mm)
	var a := place(Vector2i(0, r))
	lv.world.add_box(Vector2(d.at[0], a.z + s * CELL * 0.18), Vector2(wide * CELL * 0.5, CELL * 0.34), 0.0, a.y - 3.0, a.y + d.top)


## Where a stone belongs: a square of rope on the water, a gourd at each corner.
func _pad(p: Vector3) -> MeshInstance3D:
	var st := SliceSeaThings.new()
	st.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.line = -9.0
	var h := CELL * 0.40
	var c := [Vector3(-h, 0, -h), Vector3(h, 0, -h), Vector3(h, 0, h), Vector3(-h, 0, h)]
	for i in 4:
		var a: Vector3 = c[i]
		var b: Vector3 = c[(i + 1) % 4]
		for k in 6:
			st.pole(a.lerp(b, k / 6.0) + Vector3(0, 0.03 * (k % 2), 0), a.lerp(b, (k + 1) / 6.0) + Vector3(0, 0.03 * ((k + 1) % 2), 0), 0.035, 0.035, Color(0.85, 0.70, 0.42), 5, false)
		st.pole(a + Vector3(0, -0.10, 0), a + Vector3(0, 0.05, 0), 0.10, 0.17, Color(0.90, 0.56, 0.16), 9)
		st.pole(a + Vector3(0, 0.05, 0), a + Vector3(0, 0.17, 0), 0.17, 0.05, Color(0.95, 0.62, 0.20), 9)
	var n := MeshInstance3D.new()
	n.mesh = st.st.commit()
	n.material_override = SliceStrand._skin(0.6)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	add_child(n)
	n.global_position = p + Vector3(0, 0.12, 0)
	return n


## Posts on both banks with a rope between: Nala's line of the bridge.
func _ropes() -> void:
	var st := SliceSeaThings.new()
	st.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.line = -99.0
	for s: float in [-1.0, 1.0]:
		for r in [0, rows.size() - 1]:
			var p := place(Vector2i(0, r))
			p.x = d.at[0] + s * CELL * 1.62
			p.y += d.top - 0.2
			st.pole(p, p + Vector3(0, 1.7, 0), 0.09, 0.07, Color(0.50, 0.38, 0.25))
			st.lash(p + Vector3(0, 1.45, 0), Vector3.UP, 0.09, 4)
			st.board(p + Vector3(0, 1.66, 0), p + Vector3(0.0, 1.30, 0.42 * (1.0 if r == 0 else -1.0)), Vector3.UP, Vector3.RIGHT, 0.30, 0.02, Color(0.86, 0.42, 0.08))
	var n := MeshInstance3D.new()
	n.mesh = st.st.commit()
	n.material_override = SliceStrand._skin(0.7)
	n.set_meta("dressed", true)
	add_child(n)


func _make_ghost() -> Node3D:
	var n := MeshInstance3D.new()
	n.mesh = SliceCauseway._block()
	n.scale = Vector3(3.0, 1.0, 3.0)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1, 1, 1, 0.3)
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	n.visible = false
	return n


# ------------------------------------------------------------------ the rules
func plays() -> bool:
	return not on and loose.is_empty() and lv.story.holds(d.when) and _broken


func still(c: Vector2i) -> bool:
	var l := letter(c)
	return l in ["S", "#", "W", "w", "N"] or not at_rest(c).is_empty()


func at_rest(c: Vector2i) -> Dictionary:
	for s in stones:
		if s.laid and s.cell == c:
			return s
	return {}


func afloat(c: Vector2i) -> Dictionary:
	for s in stones:
		if not s.laid and s.cell == c:
			return s
	return {}


func beside(c: Vector2i) -> int:
	return DIRS.reduce(func(n, v): return n + int(still(c + v)), 0)


## Where it stops, pushed this way: [cell, out to the open sea?]
func slide(from: Vector2i, dir: Vector2i) -> Array:
	var c := from
	while true:
		var to := c + dir
		if letter(to) == "":
			return [c, true]
		if still(to) or not afloat(to).is_empty():
			return [c, false]
		c = to
	return []


## Does this one hold there? 1 yes, 0 it only floats there, -1 it sinks, 2 the last one: it lies, but it rocks.
func holds(s: Dictionary, c: Vector2i) -> int:
	if letter(c) != "B" or s.n == 0:
		return 0
	var by := beside(c)
	if s.n == 4:
		return 2 if by == 3 and stones.all(func(o): return o == s or o.laid or o.n == 0) else -1
	return 1 if by >= s.n else -1


# ------------------------------------------------------------------ the wave asks where it may go
## {} : nothing here for me. Else {ok, why} and what it needs to push.
func steer(h: SliceHero, dir: Vector3) -> Dictionary:
	_plan = {}
	if not plays():
		return {}
	var at := cell_of(h.position)
	if at.x < -2.0 or at.x > wide + 1.0 or at.y < -3.0 or at.y > rows.size() + 2.0:
		return {}
	var way := Vector2i(int(signf(dir.x)), 0) if absf(dir.x) > absf(dir.z) else Vector2i(0, int(signf(dir.z)))
	if way == Vector2i.ZERO:
		return {}
	if stones.any(func(s): return not s.go.is_empty()):
		return {"ok": false, "why": "Wait until the stone lies still"}
	var best := {}
	var near := 7.0
	for s in stones:
		if s.laid:
			continue
		var to := Vector2(s.cell) - at
		var along := to.dot(way)
		if along > -0.62 and along < near and absf(to.dot(Vector2(-way.y, way.x))) < 0.72:
			near = along
			best = s
	if best.is_empty():
		return {"ok": false, "why": "Stand behind a stone and push it with the wave"}
	for k in range(1, int(near) + 1): # a rock between them breaks the wave
		if letter(best.cell - way * k) in ["#", "W", "w"]:
			return {"ok": false, "why": "The rock breaks the wave"}
	var stop := slide(best.cell, way)
	if stop[0] == best.cell and not stop[1]:
		return {"ok": false, "why": "It cannot move this way", "s": best, "way": way, "to": best.cell, "out": false}
	_plan = {"ok": true, "why": "", "s": best, "way": way, "to": stop[0], "out": stop[1]}
	return _plan


func show_plan() -> void:
	if _plan.is_empty():
		return
	var res: int = -1 if _plan.out else holds(_plan.s, _plan.to)
	_ghost.visible = true
	_ghost.global_position = place(_plan.to) + Vector3(0, 0.35, 0) + (Vector3(_plan.way.x, 0, _plan.way.y) * CELL if _plan.out else Vector3.ZERO)
	var c: Color = {1: Color(1.0, 0.74, 0.22), 2: Color(1.0, 0.74, 0.22), 0: Color(0.65, 0.88, 0.95), -1: Color(0.95, 0.20, 0.10)}[res]
	(_ghost.material_override as StandardMaterial3D).albedo_color = Color(c, 0.34 + 0.10 * sin(_t * 5.0))
	if not _plan.out: # as many strokes glow as neighbours would lie beside it there
		_glow(_plan.s, beside(_plan.to) if letter(_plan.to) == "B" else 0)


func push(h: SliceHero) -> void:
	var s: Dictionary = _plan.s
	var way := Vector3(_plan.way.x, 0, _plan.way.y)
	var from := place(s.cell) - way * maxf((place(s.cell) - h.position).dot(way), 0.0)
	var far := (place(_plan.to) - from).dot(way) + (CELL * 1.6 if _plan.out else 0.4)
	s.go = {"from": from, "way": way, "to": place(_plan.to) + (way * CELL * 1.4 if _plan.out else Vector3.ZERO), "out": _plan.out, "cell": _plan.to, "start": place(s.cell), "t": 0.0}
	pushes += 1
	sea.send(from, way, far, 0.8)


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	_t += dt
	_told -= dt
	if _first and not _first.visible and lv.story.holds(d.when):
		_first.visible = true
		var p := _first.global_position
		lv.world.add_box(Vector2(p.x, p.z), Vector2.ONE * CELL * 0.5, 0.0, p.y - 1.0, p.y + 1.0)
	if d.built and not d.breaks.is_empty() and not _broken and lv.story.holds(d.breaks):
		_tear()
	var aims: bool = sea.aiming > 0 and not _plan.is_empty()
	_ghost.visible = aims
	for s in stones:
		if not s.go.is_empty():
			_moving(s, dt)
		if not (aims and _plan.get("s") == s):
			_glow(s, s.n if s.laid else 0)
	if not loose.is_empty():
		var f: Dictionary = loose.f
		f.up = 0.09 * sin(_t * 2.6) - 0.05
		f.node.rotation.x += 0.05 * sin(_t * 2.1)
		f.node.rotation.z += 0.06 * sin(_t * 1.7)
		if not d.still.is_empty() and lv.story.holds(d.still):
			steady()


func _glow(s: Dictionary, many: int) -> void:
	for i in s.lines.size():
		var m: StandardMaterial3D = s.lines[i]
		m.emission_enabled = i < many
		m.emission_energy_multiplier = 1.5 if s.laid else 2.6


func _moving(s: Dictionary, dt: float) -> void:
	var g: Dictionary = s.go
	var f: Dictionary = s.f
	g.t += dt
	if g.has("sink"): # down, and up again at home
		g.sink += dt
		if g.sink < 1.3:
			f.up = -3.4 * smoothstep(0.0, 1.0, g.sink / 1.3)
		else:
			if not g.get("home", false):
				var back: Vector2i = s.home
				if not afloat(back).is_empty() and afloat(back) != s: # the raft lies there: the nearest free water
					back = _free_near(back)
				g.home = true
				s.cell = back
				f.at = place(back)
				f.yaw = 0.0
			f.up = -3.4 * (1.0 - smoothstep(0.0, 1.0, (g.sink - 1.5) / 1.1))
			if g.sink > 1.6 and not g.get("rings", false):
				g.rings = true
				SliceBits.of(lv).ripple(place(s.cell) + Vector3(0, 0.06, 0), 3.6)
			if g.sink > 2.7:
				f.up = 0.0
				s.go = {}
		return
	if g.has("rock"): # it settles
		g.rock += dt
		var k: float = exp(-2.2 * g.rock)
		f.up = -0.55 * k * sin(6.0 * g.rock)
		if g.rock > 1.8:
			f.up = 0.0
			s.go = {}
		return
	var front: float = sea.wave.at if not sea.wave.is_empty() and sea.wave.dir.dot(g.way) > 0.9 else INF
	var has: float = (f.at - g.from).dot(g.way)
	var goal: float = (g.to - g.from).dot(g.way)
	var want: float = clampf(front - 0.3, has, goal) if front < INF else goal
	var on_: float = move_toward(has, want, SliceOcean.WAVE_PACE * 1.15 * dt)
	f.at = g.from + g.way * on_
	f.at.x = lerpf(f.at.x, g.to.x, 1.0) if g.way.x == 0.0 else f.at.x
	f.at.z = lerpf(f.at.z, g.to.z, 1.0) if g.way.z == 0.0 else f.at.z
	f.yaw = 0.10 * sin(_t * 3.0) * minf(goal - on_, 1.0)
	if goal - on_ < 0.02:
		f.yaw = 0.0
		_arrive(s)


func _free_near(c: Vector2i) -> Vector2i:
	var best := c
	var least := INF
	for r in rows.size():
		for x in wide:
			var q := Vector2i(x, r)
			if letter(q) in [".", "1", "2", "3", "4", "R"] and afloat(q).is_empty() and Vector2(q - c).length() < least:
				least = Vector2(q - c).length()
				best = q
	return best


func _arrive(s: Dictionary) -> void:
	var g: Dictionary = s.go
	if g.out:
		_sink(s)
		return
	s.cell = g.cell
	var res := holds(s, s.cell)
	if res == -1:
		lv.audio.play_at("slam", s.f.at, -8.0, 0.6)
		_sink(s)
		var need: int = s.n
		if s.n == 4:
			_say("early", "nala", "That one has four strokes. Keep it for last.")
		else:
			_say("sinks%d" % need, "nala", "It sank. It wants %s beside it, something that lies still." % ["one", "two", "three"][need - 1])
		return
	if res == 0:
		s.go = {}
		return
	_lay(s)
	s.go.rock = 0.0
	SliceFx.splash(lv, Vector3(s.f.at.x, SliceWorld.WATER, s.f.at.z), 2.0)
	lv.audio.play_at("slam", s.f.at, -5.0, randf_range(0.8, 1.0))
	SliceKeys.feel("wave")
	laid.emit(s)
	if res == 2:
		loose = s
		s.go = {}
		finish()
	elif _all_lie():
		finish()
		lv.kick(0.3)
	elif not _can_still():
		_say("wrong", "nala", "That one is in the wrong place, the others won't fit any more. A heavy blow knocks it loose.")


func _lay(s: Dictionary) -> void:
	s.laid = true
	s.f.fixed = true
	s.f.box.h = Vector2.ONE * CELL * 0.5 # no crack to fall through
	for i in _pads.size():
		if Vector2(_pads[i].global_position.x - place(s.cell).x, _pads[i].global_position.z - place(s.cell).z).length() < 0.5:
			_pads[i].visible = false


func _sink(s: Dictionary) -> void:
	s.go = {"t": 0.0, "sink": 0.0}
	SliceFx.splash(lv, Vector3(s.f.at.x, SliceWorld.WATER, s.f.at.z), 1.6)
	sank.emit(s)


func _all_lie() -> bool:
	return stones.all(func(s): return s.laid or s.n == 0)


func _say(key: String, who: String, what: String) -> void:
	if _told > 0.0:
		return
	_told = 7.0
	lv.hud.say(SliceStory.read("people")[who].name.get_slice(",", 0), d.says.get(key, what), 5.0)


## Could the stones that are left still fill the places that are left, in some order?
func _can_still() -> bool:
	var left: Array = stones.filter(func(s): return not s.laid and s.n > 0).map(func(s): return s.n)
	var free: Array = []
	var lies := {}
	for r in rows.size():
		for x in wide:
			var c := Vector2i(x, r)
			if letter(c) == "B" and at_rest(c).is_empty():
				free.append(c)
			elif still(c):
				lies[c] = true
	return _fits(left, free, lies)


func _fits(left: Array, free: Array, lies: Dictionary) -> bool:
	if left.is_empty():
		return true
	for n in [3, 2, 1, 4]:
		if not n in left or n == 4 and left.size() > 1:
			continue
		for c: Vector2i in free:
			var by := 0
			for v in DIRS:
				by += int(lies.has(c + v))
			if n == 4 and by != 3 or n < 4 and by < n:
				continue
			var l := left.duplicate()
			l.erase(n)
			var fr := free.duplicate()
			fr.erase(c)
			lies[c] = true
			var good := _fits(l, fr, lies)
			lies.erase(c)
			if good:
				return true
	return false


## A heavy blow on a laid stone: it comes loose and goes home, and so does every other that now has too few beside it.
func struck(h: SliceHero, c: Dictionary) -> void:
	if not plays() or c.dmg < 22.0:
		return
	var p := h.position + h.forward() * 1.2
	for s in stones:
		if s.laid and s.go.is_empty() and Vector2(s.f.at.x - p.x, s.f.at.z - p.z).length() < CELL * 0.62 and absf(h.position.y - s.f.box.y1) < 1.2:
			_free(s)
			return


func _free(s: Dictionary) -> void:
	s.laid = false
	s.f.fixed = false
	s.f.box.h = Vector2.ONE * 1.44
	for m in _pads:
		if Vector2(m.global_position.x - place(s.cell).x, m.global_position.z - place(s.cell).z).length() < 0.5:
			m.visible = true
	_sink(s)
	SliceFx.burst(lv, s.f.at + Vector3(0, 1.0, 0), "dust", Vector3.UP, 1.0)
	for o in stones:
		if o.laid and o.n > 0 and beside(o.cell) < o.n:
			_free(o)


## Sand in the crack: the last stone lies still.
func steady() -> void:
	if loose.is_empty():
		return
	loose.f.up = 0.0
	_sand(loose.cell)
	loose = {}
	lv.audio.play("bell", -8.0, 0.0)


## Pebbles and sand in the cracks round the last stone, where Laghu has emptied his basket.
func _sand(c: Vector2i) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var all: Array = []
	for v in DIRS:
		if not still(c + v):
			continue
		var mid := place(c) + Vector3(v.x, 0, v.y) * CELL * 0.5
		for i in 46:
			var p := mid + Vector3(v.y, 0, v.x) * rng.randf_range(-1.35, 1.35) + Vector3(v.x, 0, v.y) * rng.randf_range(-0.14, 0.14)
			var k := rng.randf_range(0.05, 0.13)
			all.append(Transform3D(Basis.from_euler(Vector3(rng.randf() * 3.0, rng.randf() * 6.0, 0)) * Basis.from_scale(Vector3(k, k * 0.7, k * 0.9)), p + Vector3(0, 0.66 + rng.randf_range(-0.05, 0.05), 0)))
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.62, 0.55, 0.44)
	m.roughness = 0.95
	var mm := SliceBoulders.many(SliceCauseway._block(), all, m)
	mm.set_meta("dressed", true)
	add_child(mm)
	SliceFx.burst(lv, place(c) + Vector3(0, 1.0, 0), "dust", Vector3.UP, 0.6)


# ------------------------------------------------------------------ built from the start, torn out by a rakshasa
## The numbers fill the places in an order that holds.
func _finished() -> void:
	_broken = false
	var left: Array = stones.filter(func(s): return s.n > 0)
	for turn in 40:
		for s in left.duplicate():
			for r in rows.size():
				for x in wide:
					var c := Vector2i(x, r)
					if left.has(s) and letter(c) == "B" and at_rest(c).is_empty() and beside(c) >= s.n and _would(s, c):
						s.cell = c
						s.f.at = place(c)
						_lay(s)
						left.erase(s)
	if not left.is_empty():
		push_warning("stones: %d left over" % left.size())


func _would(s: Dictionary, c: Vector2i) -> bool:
	var was: Vector2i = s.cell
	s.cell = c
	s.laid = true
	var good := _can_still()
	s.laid = false
	s.cell = was
	return good


func _tear() -> void:
	_broken = true
	var wait := 0.0
	for s in stones:
		if s.n > 0:
			s.laid = false
			s.f.fixed = false
			s.f.box.h = Vector2.ONE * 1.44
			s.go = {"t": 0.0, "sink": -wait}
			SliceFx.burst(lv, s.f.at + Vector3(0, 1.0, 0), "dust", Vector3.UP, 1.4)
			SliceFx.splash(lv, Vector3(s.f.at.x, SliceWorld.WATER, s.f.at.z), 2.4)
			wait += 0.25
	for m in _pads:
		m.visible = true
	lv.kick(0.7)
	lv.audio.play_at("slam", place(Vector2i(wide >> 1, 1)), 2.0, 0.5)


## For the checks: laid, whatever the facts say.
func solved() -> void:
	if _first and not _first.visible:
		d.when = []
		tick(0.0)
	if stones.any(func(s): return s.n > 0 and not s.laid):
		_finished()
	for s in stones:
		sea._place(s.f, 0.0)


# ------------------------------------------------------------------ the save
func again() -> void:
	for s in stones:
		if not s.go.is_empty() and not s.go.has("sink") and not s.go.has("rock"):
			s.f.at = place(s.cell)
			s.go = {}


func memory() -> Dictionary:
	return {"on": on, "broken": _broken, "loose": not loose.is_empty(), "stones": stones.map(func(s): return [s.cell.x, s.cell.y, s.laid])}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	if m.get("stones", []).size() != stones.size():
		return
	if d.built:
		_broken = m.get("broken", false)
	for p in _pads:
		p.visible = true
	loose = {}
	for i in stones.size():
		var s := stones[i]
		var q: Array = m.stones[i]
		s.go = {}
		s.cell = Vector2i(q[0], q[1])
		s.laid = false
		s.f.up = 0.0
		s.f.yaw = 0.0
		s.f.at = place(s.cell)
		s.f.fixed = q[2]
		s.f.box.h = Vector2.ONE * 1.44
		if q[2]:
			_lay(s)
		if s.n == 4 and m.get("loose", false):
			loose = s
		elif s.n == 4 and s.laid:
			_sand(s.cell)


func sign_at() -> Vector3:
	return place(Vector2i(wide >> 1, 1)) + Vector3(0, 1.5, 0)

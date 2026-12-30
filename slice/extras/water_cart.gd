class_name SliceWaterCart
extends Node3D
## A bronze trough on wheels in a sunken track: where it stands in a gap of a channel, water and lightning run on through it.
## fort_water.gd owns it ("carts"): {"id", "way": [[x, z], [x, z]] the track, "stops": [metres along it], "start": metres}.
## Its state (as of a wheel) is the number of the stop it stands at, or -1. He pushes it by walking against either end.
## It cannot leave its track, and the track reaches past the last stop, so nobody can get it stuck.

const LONG := 1.35 ## half its length along the channel
const HALF := 1.05 ## half its width along the track
const PACE := 2.7

var lv: SliceLevel
var works: SliceExtra ## the fort_water it belongs to
var d := {}
var a: Vector2
var dir: Vector2 ## along the track
var long := 0.0
var m := 0.0 ## where it stands, metres along the track
var state := -1
var pushed := 0.0
var box: SliceWorld.Box
var water: MeshInstance3D
var mat: ShaderMaterial
var floor_y := 0.0
var _speed := 0.0
var _grind := 0.0
var _held := false ## it has just dropped into its place: only a fresh push moves it on
var _rolls: Array = []


func setup(level: SliceLevel, fort: SliceExtra, q: Dictionary, bed: float) -> void:
	lv = level
	works = fort
	d = q
	a = Vector2(q.way[0][0], q.way[0][1])
	var b := Vector2(q.way[1][0], q.way[1][1])
	long = a.distance_to(b)
	dir = (b - a).normalized()
	m = float(q.start)
	floor_y = bed
	rotation.y = atan2(dir.x, dir.y) # its own z runs along the track, its x along the channel
	_look()
	_track()
	box = lv.world.add_box(a + dir * m, Vector2(LONG, HALF), rotation.y, bed - 0.6, bed + 1.35)
	box.pushed = true
	_settle()


func _put(mesh: Mesh, material: Material, at := Vector3.ZERO, on: Node3D = null) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = material
	n.position = at
	n.set_meta("dressed", true)
	(on if on else self).add_child(n)
	return n


func _look() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	SliceBronze.block(st, Vector3(0, 0.36, 0), Vector3(LONG, 0.06, HALF - 0.12), 0.0, 0.8, 0.02)
	for s in [-1.0, 1.0]: # the two walls of the trough, with a rolled rim and three bosses
		SliceBronze.block(st, Vector3(0, 0.60, s * (HALF - 0.14)), Vector3(LONG, 0.24, 0.06), 0.0, 1.0, 0.02)
		SliceBronze.block(st, Vector3(0, 0.85, s * (HALF - 0.14)), Vector3(LONG + 0.05, 0.045, 0.10), 0.0, 1.1, 0.03)
		for i in 3:
			SliceBronze.block(st, Vector3((i - 1) * 0.8, 0.60, s * (HALF - 0.06)), Vector3(0.11, 0.11, 0.035), 0.0, 1.15, 0.03)
		for q in [-1.0, 1.0]: # the bar to push it by
			SliceBronze.block(st, Vector3(q * 0.85, 0.95, s * (HALF - 0.04)), Vector3(0.05, 0.36, 0.05), 0.0, 0.9, 0.02)
			SliceBronze.block(st, Vector3(q * 0.85, 1.34, s * (HALF - 0.04)), Vector3(0.09, 0.05, 0.09), 0.0, 1.1, 0.03)
		SliceBronze.block(st, Vector3(0, 1.24, s * (HALF - 0.04)), Vector3(0.95, 0.045, 0.045), 0.0, 1.05, 0.02)
	_put(st.commit(), SliceBronze.bronze(0.12))
	for z in [-0.6, 0.6]:
		for x in [-1.08, 1.08]:
			var hub := Node3D.new()
			add_child(hub)
			hub.position = Vector3(x, 0.27, z)
			var disc := CylinderMesh.new()
			disc.top_radius = 0.27
			disc.bottom_radius = 0.27
			disc.height = 0.12
			disc.radial_segments = 18
			_put(disc, SliceBronze.bronze(0.3), Vector3.ZERO, hub).rotation.z = PI / 2
			for k in 2: # spokes, so that one sees it turn
				var bar := BoxMesh.new()
				bar.size = Vector3(0.16, 0.46, 0.06)
				_put(bar, SliceBronze.bronze(0.05), Vector3.ZERO, hub).rotation.x = k * PI / 2
			_rolls.append(hub)
	mat = works._water()
	mat.set_shader_parameter("noise", SliceArena._smoke())
	mat.set_shader_parameter("front", 99.0)
	var plane := PlaneMesh.new()
	plane.size = Vector2(LONG * 2.0 + 0.1, HALF * 2.0 - 0.36)
	water = _put(plane, mat, Vector3(0, 0.55, 0))


## Two worn rails, cross sleepers, and a stone stop at each end.
func _track() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bars := SurfaceTool.new()
	bars.begin(Mesh.PRIMITIVE_TRIANGLES)
	var turn := rotation.y
	var side := dir.orthogonal()
	var mid := a + dir * long * 0.5
	for s in [-1.08, 1.08]:
		var c: Vector2 = mid + side * s
		SliceBronze.block(bars, Vector3(c.x, floor_y - 0.02, c.y), Vector3(0.05, 0.035, long * 0.5 + 1.2), turn, 0.9, 0.01)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(d.id)
	var n := roundi((long + 2.4) / 0.9)
	for i in n:
		var c := a + dir * (-1.0 + (i + 0.5) * (long + 2.0) / n)
		SliceBronze.block(st, Vector3(c.x, floor_y - 0.07, c.y), Vector3(1.3, 0.06, 0.2), turn, rng.randf_range(0.6, 0.85), 0.03)
	for m_ in d.stops: # a worn mark where it belongs
		for s in [-1.0, 1.0]:
			var c: Vector2 = a + dir * (float(m_) + s * (HALF + 0.05))
			SliceBronze.block(bars, Vector3(c.x, floor_y - 0.005, c.y), Vector3(1.0, 0.012, 0.05), turn, 1.2, 0.01)
	var rock := _put(st.commit(), SliceBronze.stone(lv))
	var metal := _put(bars.commit(), SliceBronze.bronze(0.05))
	for q in [rock, metal]:
		q.top_level = true
		q.global_transform = Transform3D.IDENTITY


func _settle() -> void:
	var p := a + dir * m
	position = Vector3(p.x, floor_y, p.y)
	box.c = p
	lv.world.moved(box)
	state = -1
	for i in d.stops.size():
		if absf(m - float(d.stops[i])) < 0.32:
			state = i


func goes_to(stop: int) -> void:
	if stop >= 0 and stop < d.stops.size():
		m = float(d.stops[stop])
		_settle()


func tick(dt: float) -> void:
	var h := lv.hero
	var off := Vector2(h.position.x, h.position.z) - (a + dir * m)
	var along := off.dot(dir)
	var near := absf(off.dot(dir.orthogonal())) < LONG and absf(along) < HALF + 0.95 and absf(h.position.y - floor_y) < 0.9
	var want := 0.0
	if near and h.input_enabled and h.mover.state == "ground":
		lv.tip = "Walk against the cart to push it"
		var v := Input.get_vector("s_left", "s_right", "s_up", "s_down")
		var go: Vector3 = lv.views.right() * v.x - lv.views.ahead() * v.y
		var way := -signf(along)
		if Vector2(go.x, go.z).dot(dir) * way > 0.45:
			want = way
	var before := m
	if want == 0.0:
		_held = false
	elif _held:
		want = 0.0
	if want != 0.0:
		_speed = move_toward(_speed, want * PACE, dt * 7.0)
		m += _speed * dt
		for q in d.stops:
			if (before - float(q)) * (m - float(q)) < 0.0 or m == float(q) and before != m:
				m = float(q)
				_speed = 0.0
				_held = true
	else:
		_speed = 0.0
		for q in d.stops: # let go near its place, it rolls the last bit by itself
			if absf(m - float(q)) < 0.55:
				m = move_toward(m, float(q), dt * 1.2)
	m = clampf(m, 0.0, long)
	var moved := m - before
	if absf(moved) > 0.0001:
		var was := state
		_settle()
		for r in _rolls:
			r.rotation.x += moved / 0.27
		_grind -= dt
		if _grind <= 0.0:
			_grind = 0.42
			lv.audio.play_at("slam", position, -13.0, randf_range(0.7, 0.85))
		if state != was and state >= 0:
			lv.audio.play_at("click", position, 4.0, 0.4)
			lv.kick(0.12)
	if want != 0.0 and absf(moved) > 0.0001:
		h.facing = atan2(dir.x * want, dir.y * want)
		if h.anim.has_animation("Push"):
			h.play_clip("Push", 0.2)


## What runs through it: how full, and how bright the lightning in it still is.
func shows(full: float, glow: float, hint: float) -> void:
	water.visible = full > 0.05
	water.position.y = lerpf(0.43, 0.55, full)
	mat.set_shader_parameter("level", full)
	mat.set_shader_parameter("charge", glow * glow)
	mat.set_shader_parameter("hint", hint)

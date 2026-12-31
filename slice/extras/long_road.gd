extends SliceExtra
## The finished road: he runs out to sea, and the host builds the bridge before his feet. Stones fly in from both sides, row
## after row, and settle just ahead of him; vanaras run beside him. "from", "to": z where it begins and ends, "x", "half";
## "when": facts; "days": [[words], ...] one for each day, spread along the road. Done at its end.

const ROW := 1.9
const ACROSS := 4
const FLIGHT := 0.85
const LEAD := 19.0

var _mm: MultiMesh
var _home: Array[Transform3D] = []
var _from: Array[Vector3] = []
var _t0: PackedFloat32Array = []
var _rows := 0
var _next := 0 ## the row that comes next
var _air: Array = [] ## [row, secs]
var _day := 0
var _live := false
var _mates: Array = []
var _top := 0.0
var _t := 0.0
var _wait := 1.0


func first() -> Dictionary:
	return {"x": 0.0, "from": 0.0, "to": 100.0, "half": 5.0, "when": [], "days": [], "top": 0.75, "ready": 5, "alone": false}


func begin() -> void:
	global_transform = Transform3D.IDENTITY # everything here is given in places of the world
	_rows = int((float(d.to) - float(d.from)) / ROW)
	_top = SliceCountry.WATER + float(d.top)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var w: float = 2.0 * d.half / ACROSS
	for r in _rows:
		for i in ACROSS:
			var x: float = d.x - d.half + (i + 0.5) * w + rng.randf_range(-0.12, 0.12)
			var out := i in [0, ACROSS - 1]
			var size := Vector3(w * rng.randf_range(1.02, 1.12), rng.randf_range(2.4, 3.0), ROW * rng.randf_range(1.04, 1.16))
			var turn := Basis.from_euler(Vector3(rng.randf_range(-0.03, 0.03), rng.randf_range(-0.10, 0.10), rng.randf_range(-0.04, 0.04) * (2.0 if out else 1.0)))
			_home.append(Transform3D(turn * Basis.from_scale(size), Vector3(x, _top - size.y * 0.5 + rng.randf_range(-0.07, 0.05), d.from + (r + 0.5) * ROW)))
			_from.append(Vector3(x + (-1.0 if i < 2 else 1.0) * rng.randf_range(10, 17), _top + rng.randf_range(4.0, 8.0), d.from + (r + 0.5) * ROW + rng.randf_range(-5, 3)))
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.mesh = SliceCauseway._block()
	_mm.instance_count = _home.size()
	for i in _home.size():
		_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(d.x, _top - 9.0, d.from)))
	var n := MultiMeshInstance3D.new()
	n.multimesh = _mm
	n.material_override = SliceCauseway.stone(lv)
	n.custom_aabb = AABB(Vector3(d.x - 30, _top - 12, d.from - 10), Vector3(60, 30, d.to - d.from + 20))
	n.set_meta("dressed", true)
	add_child(n)
	for r in mini(int(d.ready), _rows):
		_land(r)
	_next = mini(int(d.ready), _rows)


func _land(r: int) -> void:
	for i in ACROSS:
		_mm.set_instance_transform(r * ACROSS + i, _home[r * ACROSS + i])
	lv.world.add_box(Vector2(d.x, d.from + (r + 0.5) * ROW), Vector2(d.half + 0.1, ROW * 0.5 + 0.06), 0.0, _top - 3.0, _top)


func sign_at() -> Vector3:
	return Vector3(d.x, _top + 1.5, minf(d.from + _next * ROW, d.to))


func _run_along() -> void:
	for i in 6:
		var f := SliceVanara.new()
		f.set_meta("who", ["soldier", "worker1", "bear", "worker2", "scout", "worker3"][i])
		lv.add_child(f)
		f.setup("jambavan" if i == 2 else "runner")
		f.position = Vector3(d.x + [-3.6, 3.7, -4.0, 4.0, -2.6, 2.7][i], _top, d.from - 6.0 - 2.2 * i)
		_mates.append({"f": f, "off": [1.5, -0.5, -3.5, 3.4, -6.0, -7.5][i], "v": 0.0})


func tick(dt: float) -> void:
	_t += dt
	var h := lv.hero
	if not on and not _live and lv.story.holds(d.when):
		_live = true
		if not d.alone: # "alone": nobody runs beside him, and it closes by itself, a row at a time; done once it is whole
			_run_along()
	if _live and d.alone:
		_wait -= dt
		if _next < _rows and _wait <= 0.0:
			_wait = 0.11
			_air.append([_next, 0.0])
			_next += 1
	elif _live and _next < _rows and d.from + _next * ROW < h.position.z + LEAD:
		_air.append([_next, 0.0])
		_next += 1
	for a in _air.duplicate():
		a[1] += dt
		var done := true
		for i in ACROSS:
			var k := clampf((a[1] - 0.09 * i) / FLIGHT, 0.0, 1.0)
			var j: int = a[0] * ACROSS + i
			var to := _home[j]
			var p := _from[j].lerp(to.origin, k)
			p.y = lerpf(_from[j].y, to.origin.y, k * k) + 1.6 * sin(k * PI)
			_mm.set_instance_transform(j, Transform3D(Basis(Vector3.BACK, (1.0 - k) * (2.4 if i < 2 else -2.4)) * to.basis if k > 0.0 else Basis.from_scale(Vector3.ONE * 0.001), p))
			done = done and k >= 1.0
		if done:
			_air.erase(a)
			_land(a[0])
			SliceFx.splash(lv, Vector3(d.x + (d.half + 0.6) * (1.0 if a[0] % 2 else -1.0), SliceWorld.WATER, _home[a[0] * ACROSS].origin.z), 2.0)
			if a[0] % 2 == 0:
				lv.audio.play_at("slam", _home[a[0] * ACROSS].origin, -11.0, randf_range(0.8, 1.1))
	for m in _mates:
		var f: SliceVanara = m.f
		if not is_instance_valid(f):
			continue
		var goal: float = minf(h.position.z + m.off, minf(d.to - 3.0 - absf(m.off) * 0.5, d.from + (_next - 6) * ROW))
		var v := clampf((goal - f.position.z) * 1.6, 0.0, 8.0)
		m.v = move_toward(m.v, v, dt * 9.0)
		f.position.z += m.v * dt
		f.position.y = lv.world.floor_at(Vector3(f.position.x, _top + 1.0, f.position.z), 0.0, false).y
		f.rotation.y = lerp_angle(f.rotation.y, 0.0, clampf(dt * 6.0, 0, 1))
		f.play_clip("Jog_Fwd" if m.v > 0.6 else "Cheer" if on else "Idle", 0.25, clampf(m.v / f.stride, 0.6, 2.0) if m.v > 0.6 else 1.0)
	if _live and _day < d.days.size() and h.position.z > lerpf(d.from + 4.0, d.to - 14.0, float(_day) / d.days.size()):
		lv.hud.toast(d.days[_day], true)
		_day += 1
	if _live and not on and (_next >= _rows and _air.is_empty() if d.alone else h.position.z > d.to - 7.0):
		finish()


func again() -> void:
	_day = 0


func solved() -> void:
	for r in range(_next, _rows):
		_land(r)
	_next = _rows


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		for r in range(_next, _rows):
			_land(r)
		_next = _rows

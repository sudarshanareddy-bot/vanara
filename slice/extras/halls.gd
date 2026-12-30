extends SliceExtra
## Halls under the earth: floors at different heights, ways between them and shafts, cut into the rock. Walls that
## stand between the camera and a floor stay low by themselves, so nobody is ever hidden. The rock is too smooth to
## climb. Whoever falls into a shaft stands at its edge again a moment later.
##   rooms: [x, z, half x, half z (0: round), turn, height]   ways: [[x, z, height, half width], ...]
##   pits:  [x, z, half x, half z (0: round), turn, height of its bottom]

const FACE := 2.4 ## a wall on the camera's side: so high at once,
const LEAN := 2.4 ## and then so much more on each square metre away from it
var _safe := Vector3.INF
var _falling := -1.0
var _free := false ## this time it costs him nothing
var _lost := 0.0 ## seconds he has been outside every floor
var fell := 0 ## how often he fell (the tests count)


func first() -> Dictionary:
	return {"rooms": [], "ways": [], "pits": [], "wall": 15.0, "rough": 1.0, "costs": 4.0, "climb": false}


## Metres outside a shape; negative inside.
static func off(r: Array, p: Vector2) -> float:
	var q := p - Vector2(r[0], r[1])
	if float(r[3]) <= 0.0:
		return q.length() - float(r[2])
	q = q.rotated(deg_to_rad(float(r[4]))).abs() - Vector2(r[2], r[3])
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0)


## How far outside every floor a place lies, and how high the nearest one is.
func floor_near(p: Vector2) -> Vector2:
	var best := Vector2(INF, 0.0)
	for r: Array in d.rooms:
		var o := off(r, p)
		if o < best.x and best.x > 0.0 or o <= 0.0:
			best = Vector2(o, r[5])
	for w: Array in d.ways:
		var on := SliceMountain.along(w, p)
		if on.x < best.x and best.x > 0.0 or on.x <= 0.0:
			best = on
	return best


func shape(w: SliceWorld) -> void:
	var row := w.wide + 1
	var far := PackedFloat32Array()
	far.resize(w.heights.size())
	for j in w.deep + 1:
		for i in row:
			var p := Vector2(w.x0 + i, w.z0 + j)
			var f := floor_near(p)
			var k := j * row + i
			var n := w._edge.get_noise_2d(p.x * 0.9, p.y * 0.9)
			var o := f.x - (0.45 + n * 0.45) * float(d.rough)
			far[k] = o
			if o <= 0.0:
				w.heights[k] = f.y
				continue
			var high: float = float(d.wall) * (0.62 * smoothstep(0.0, 2.0, o) + 0.38 * smoothstep(2.0, 9.0, o)) + (n + w._edge.get_noise_2d(p.x * 0.35 + 50.0, p.y * 0.35)) * 3.0 * smoothstep(1.0, 5.0, o)
			w.heights[k] = f.y + high
	# towards the camera (-x -z) rock may only rise as steeply as the camera looks down
	var cap := PackedFloat32Array()
	cap.resize(far.size())
	cap.fill(1000.0)
	for j in range(w.deep - 1, -1, -1):
		for i in range(row - 2, -1, -1):
			var k := j * row + i
			var behind := (j + 1) * row + i + 1
			if far[k] <= 0.0:
				cap[k] = w.heights[k] + FACE - LEAN
				continue
			cap[k] = cap[behind] + LEAN
			w.heights[k] = minf(w.heights[k], cap[k])
	for q: Array in d.pits:
		for j in w.deep + 1:
			for i in row:
				var o := off(q, Vector2(w.x0 + i, w.z0 + j))
				if o < 0.0 and far[j * row + i] <= 0.0:
					w.heights[j * row + i] = q[5]


## (the ragged edge of a shaft lies under its kerb, 1.8 m wide)
func keeps_clear(x: float, z: float) -> bool:
	return floor_near(Vector2(x, z)).x < 1.5


func rock_holds(_p: Vector3) -> int:
	return 0 if d.climb else -1


func lets(p: Vector3) -> bool:
	return floor_near(Vector2(p.x, p.z)).x < 2.2


func in_pit(p: Vector3) -> bool:
	return d.pits.any(func(q): return off(q, Vector2(p.x, p.z)) < 0.3 and p.y < floor_near(Vector2(p.x, p.z)).y - 3.0)


func tick(dt: float) -> void:
	var h := lv.hero
	var m := h.mover
	if _falling >= 0.0:
		_falling += dt
		if _falling > 0.35:
			_falling = -1.0
			m.place(_safe)
			h.position = _safe
			h.hp = maxf(h.hp - (0.0 if _free else float(d.costs)), 1.0)
			_free = false
			lv.snap_camera()
			lv.hud.fade_to(0.0, 0.35)
		return
	if m.state == "ground" and m.floor_kind == "land" and _firm(h.position):
		_safe = h.position
	if m.state != "air":
		_lost = 0.0 if lets(h.position) else _lost + dt
	if _lost > 0.35 and _safe != Vector3.INF: # up there is no way for him: back to where he stood
		_lost = 0.0
		_falling = 0.0
		_free = true
		lv.hud.fade_to(1.0, 0.3)
	if in_pit(h.position) and _safe != Vector3.INF:
		_falling = 0.0
		fell += 1
		lv.hud.fade_to(1.0, 0.3)


## Is this ground one can be set back on: no shaft within a metre?
func _firm(p: Vector3) -> bool:
	var at := Vector2(p.x, p.z)
	return floor_near(at).x < -0.2 and not d.pits.any(func(q): return off(q, at) < 1.0)


func again() -> void:
	_falling = -1.0
	_safe = Vector3.INF

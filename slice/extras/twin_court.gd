extends SliceExtra
## The walls of a temple court seen from above: a carved back wall with niches, pillars and corner towers, low walls at
## its sides, lamp pillars. It only frames; what is played stands inside (extra twin_works).
##   {"do": "twin_court", "id", "at": [x, z], "yaw": 45: which way is up in the picture, "wall": [from, to] metres right of
##    the middle, "back": how far up the wall stands, "sides": [[-1 left or 1 right, from, to metres up]]}

const TALL := 4.6
const OUT := 17.0 ## the side walls stand so far from the middle

var yaw := 0.0


func first() -> Dictionary:
	return {"yaw": 45.0, "wall": [-17, 17], "back": 13.0, "sides": []}


## u metres right and v metres up in the picture, as in tools/levels/rework/base.py screen().
func at_(u: float, y := 0.0, v := 0.0) -> Vector3:
	return Vector3(-u, y, v)


func keeps_clear(x: float, z: float) -> bool:
	var q := Vector2(x - d.at[0], z - d.at[1]).rotated(deg_to_rad(d.yaw))
	return absf(q.x) < OUT + 2.5 and q.y > -13.0 and q.y < float(d.back) + 3.0


## The ground beneath the walls is level with the court.
func shape(w: SliceWorld) -> void:
	var row := w.wide + 1
	var y := w.heights[(int(d.at[1]) - w.z0) * row + int(d.at[0]) - w.x0]
	for j in range(maxi(0, int(d.at[1]) - w.z0 - 26), mini(w.deep, int(d.at[1]) - w.z0 + 26) + 1):
		for i in range(maxi(0, int(d.at[0]) - w.x0 - 26), mini(w.wide, int(d.at[0]) - w.x0 + 26) + 1):
			var q := Vector2(w.x0 + i - d.at[0], w.z0 + j - d.at[1]).rotated(deg_to_rad(d.yaw))
			var u := -q.x
			var off := INF
			if u > float(d.wall[0]) - 2.0 and u < float(d.wall[1]) + 2.0:
				off = maxf(absf(q.y - float(d.back)) - 2.0, 0.0)
			for s in d.sides:
				if q.y > s[1] - 1.0 and q.y < s[2] + 1.0:
					off = minf(off, maxf(absf(u - s[0] * OUT) - 1.4, 0.0))
			if off < 3.0:
				var k := j * row + i
				w.heights[k] = lerpf(y, w.heights[k], smoothstep(0.0, 3.0, off))


func _solid(mid: Vector3, wide: float, deep: float, high: float) -> void:
	var c := position + mid.rotated(Vector3.UP, yaw)
	lv.world.add_box(Vector2(c.x, c.z), Vector2(wide, deep) * 0.5, yaw, position.y - 1.0, position.y + high)


func begin() -> void:
	yaw = deg_to_rad(d.yaw)
	rotation.y = yaw
	var m := SliceMason.new()
	var a := float(d.wall[0])
	var b := float(d.wall[1])
	var v := float(d.back)
	var mid := (a + b) * 0.5
	var long := b - a
	m.box("deep", at_(mid, -0.6, v), Vector3(long + 0.8, 1.2, 2.2))
	m.box("stone", at_(mid, 0.6, v + 0.2), Vector3(long, TALL - 1.0, 1.2))
	m.box("pale", at_(mid, 0.6, v - 0.45), Vector3(long, 0.18, 0.5))
	m.eave(at_(mid, TALL - 0.4, v + 0.1), long + 0.2, 1.7)
	_solid(at_(mid, 0, v), long + 0.8, 2.2, TALL)
	var n := maxi(3, int(long / 3.1))
	for i in n:
		var u := a + long * (i + 0.5) / n
		var face := v - 0.4 # what looks into the court
		m.at = Transform3D(Basis(Vector3.UP, PI), at_(u, 0.62, face))
		if i % 3 == 1: # a lotus window with light behind it
			m.box("glow", Vector3(0, 0.55, 0.0), Vector3(1.5, 1.9, 0.05))
			m.screen(Vector3(-0.95, 0.2, 0.14), Vector3(0.95, 0.2, 0.14), 2.5)
		else: # a niche with one of the twins
			m.box("shade", Vector3(0, 0.25, 0), Vector3(1.5, 2.5, 0.05))
			m.turned("pale", Vector3(0, 0.2, 0.3), [[0.42, 0], [0.46, 0.1], [0.3, 0.18]], 12)
			for s in [-0.11, 0.11]:
				m.turned("pale", Vector3(s, 0.36, 0.3), [[0.1, 0], [0.08, 0.45], [0.12, 1.0]], 8)
			m.turned("pale", Vector3(0, 1.3, 0.3), [[0.21, 0], [0.17, 0.25], [0.28, 0.65], [0.1, 0.8], [0.17, 0.95], [0.17, 1.12], [0.11, 1.24], [0.0, 1.6]], 12)
		m.at = Transform3D()
	for i in n + 1:
		m.pillar(at_(a + long * i / n, 0.55, v - 0.62), TALL - 0.95, 0.21, "pale" if i % 2 else "stone")
	for i in int(long / 4.0): # small towers along the top
		var u := a + 2.0 + i * 4.0 + fmod(long, 4.0) * 0.5
		m.tower(at_(u, TALL - 0.02, v + 0.1), 2.0, 1.3, 2)
	for u in [a, b]:
		_corner(m, u, v)
	for s in d.sides: # a low wall one sees over
		var u: float = s[0] * OUT
		var c: float = (s[1] + s[2]) * 0.5
		var deep: float = s[2] - s[1]
		m.box("deep", at_(u, -0.6, c), Vector3(1.3, 0.95, deep))
		m.box("stone", at_(u, 0.35, c), Vector3(0.8, 0.75, deep))
		m.box("pale", at_(u, 1.1, c), Vector3(1.1, 0.2, deep + 0.2))
		_solid(at_(u, 0, c), 1.1, deep, 1.3)
		for i in int(deep / 2.6):
			m.turned("pale", at_(u, 1.28, s[1] + 1.3 + i * 2.6), [[0.26, 0], [0.34, 0.14], [0.2, 0.3], [0.26, 0.42], [0.0, 0.8]], 10)
		_corner(m, u, s[1])
	m.put(self, 200.0)
	for q in [a + 3.0, mid, b - 3.0]:
		var l := OmniLight3D.new()
		l.position = at_(q, 2.4, v - 2.4)
		l.light_color = Color(1.0, 0.72, 0.4)
		l.light_energy = 1.3
		l.omni_range = 7.0
		add_child(l)


## A square tower where two walls meet.
func _corner(m: SliceMason, u: float, v: float) -> void:
	m.box("deep", at_(u, -0.6, v), Vector3(3.0, 1.3, 3.0))
	m.box("stone", at_(u, 0.7, v), Vector3(2.5, 3.6, 2.5))
	for s in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		m.pillar(at_(u + s.x * 1.2, 0.68, v + s.y * 1.2), 3.6, 0.17, "pale")
	m.eave(at_(u, 4.25, v), 2.9, 2.9)
	m.tower(at_(u, 4.68, v), 2.5, 2.5, 3)
	_solid(at_(u, 0, v), 3.0, 3.0, 6.0)

extends SliceExtra
## Two carved galleries one above the other in a temple front, for a side view (views "stage"): bronze leaves that slide
## into the wall bar both of them, and what opens them stands on the other storey.
##   {"do": "twin_gallery", "id", "at": [x, z] its middle, "yaw": where its front looks, "gates": [{"u": metres from its
##    beginning, "storey": 0 | 1, "held": [extras that open it], "back": false = it does not give way to somebody who
##    stands behind it}], "flip": true = its beginning is at the other end (a mirror image), "base": height of its ground}
## He comes in by the broad steps at its beginning, from the front or from the end: lamps stand on them.
## Other extras are put on its floors with "up": LOW or HIGH. place(u) in tools/levels/rework/two_doors.py counts like u here.

const LONG := 40.0
const LOW := 4.2
const HIGH := 8.2
const ROOF := 11.9
const BACK := -1.7 ## the wall behind him
const FRONT := 1.5
const HOLE := [14.0, 19.0] ## where the upper floor is broken away
const DEAD := 30.5 ## here the lower gallery ends
const RUN := 0.35 ## depth of a step of the flight before the front
const STEPS := 12

var yaw := 0.0
var flip := false
var _gates: Array = []


func first() -> Dictionary:
	return {"yaw": 90.0, "gates": [], "flip": false}


func keeps_clear(x: float, z: float) -> bool:
	var q := Vector2(x - d.at[0], z - d.at[1]).rotated(deg_to_rad(d.yaw))
	return absf(q.x) < LONG * 0.5 + 4.0 and q.y > -7.0 and q.y < 12.0


func shape(w: SliceWorld) -> void:
	var row := w.wide + 1
	var y: float = float(d.base) if d.has("base") else w.heights[(int(d.at[1]) - w.z0) * row + int(d.at[0]) - w.x0]
	for j in range(maxi(0, int(d.at[1]) - w.z0 - 28), mini(w.deep, int(d.at[1]) - w.z0 + 28) + 1):
		for i in range(maxi(0, int(d.at[0]) - w.x0 - 28), mini(w.wide, int(d.at[0]) - w.x0 + 28) + 1):
			var q := Vector2(w.x0 + i - d.at[0], w.z0 + j - d.at[1]).rotated(deg_to_rad(d.yaw)) # as SliceWorld.Box.local
			var far := maxf(absf(q.x) - LONG * 0.5 - 1.0, maxf(-4.0 - q.y, q.y - (FRONT + STEPS * RUN + 0.6)))
			var k := j * row + i
			w.heights[k] = lerpf(y, w.heights[k], smoothstep(0.0, 4.0, far))


## u: metres from the beginning.
func at_(u: float, y := 0.0, z := 0.0) -> Vector3:
	return Vector3((u - LONG * 0.5) if flip else (LONG * 0.5 - u), y, z)


## How many metres from its beginning a place in the land lies.
func u_of(p: Vector3) -> float:
	var x := (p - position).rotated(Vector3.UP, -yaw).x
	return LONG * 0.5 + (x if flip else -x)


func out(v: Vector3) -> Vector3:
	return position + v.rotated(Vector3.UP, yaw)


func _solid(u0: float, u1: float, y0: float, y1: float, z0 := BACK, z1 := FRONT) -> SliceWorld.Box:
	var c := out(at_((u0 + u1) * 0.5, 0, (z0 + z1) * 0.5))
	return lv.world.add_box(Vector2(c.x, c.z), Vector2((u1 - u0) * 0.5, (z1 - z0) * 0.5), yaw, position.y + y0, position.y + y1)


## A block that is seen and solid.
func _block(m: SliceMason, what: String, u0: float, u1: float, y0: float, y1: float, z0 := BACK, z1 := FRONT) -> void:
	m.box(what, at_((u0 + u1) * 0.5, y0, (z0 + z1) * 0.5), Vector3(u1 - u0, y1 - y0, z1 - z0))
	_solid(u0, u1, y0, y1, z0, z1)


func begin() -> void:
	yaw = deg_to_rad(d.yaw)
	rotation.y = yaw
	flip = d.flip
	var m := SliceMason.new()
	# the stair: broad steps that come down to the front as well, so that it is seen and entered from where he arrives
	for i in STEPS:
		_block(m, "stone" if i % 2 else "pale", i * 0.5, 6.0, i * 0.35 - (0.6 if i == 0 else 0.0), (i + 1) * 0.35, BACK, FRONT + (STEPS - i) * RUN)
	var lamps := [at_(-0.45, 0, BACK + 0.4), at_(-0.45, 0, FRONT + STEPS * RUN + 0.45), at_(6.0, 0, FRONT + STEPS * RUN + 0.45)]
	for i in 3: # the cheek of the flight, in three falls, a lamp on each
		var z1 := FRONT + (STEPS - i * 4) * RUN
		var top := (STEPS - i * 4) * 0.35 * 0.72 + 0.5
		_block(m, "deep", 6.0, 6.7, -0.6, top, FRONT, z1)
		m.box("pale", at_(6.35, top, (FRONT + z1) * 0.5), Vector3(0.86, 0.14, z1 - FRONT + 0.08))
	for q: Vector3 in lamps:
		_lamp(m, q)
	# the high base with its mouldings, and the wall
	_block(m, "stone", 6.0, 39.0, -1.0, LOW, BACK - 1.6, FRONT)
	_block(m, "deep", 0.0, 39.0, 0.0, ROOF + 1.6, BACK - 1.8, BACK)
	for q in [[0.0, 0.5, 0.45, "deep"], [0.5, 0.35, 0.28, "stone"], [LOW - 0.75, 0.22, 0.2, "pale"], [LOW - 0.28, 0.28, 0.32, "stone"]]:
		m.box(q[3], at_(22.5, q[0], FRONT + q[2] * 0.5 - 0.02), Vector3(33.0, q[1], q[2]))
	for i in 11: # lotuses and guardians along the base
		var u := 7.8 + i * 3.0
		if i % 2 == 0:
			m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), at_(u, 2.0, FRONT + 0.03))
			m.lotus("pale", Vector3.ZERO, 0.85, 14, "deep")
			m.at = Transform3D()
		else:
			m.box("deep", at_(u, 0.95, FRONT + 0.02), Vector3(1.5, 2.3, 0.06))
			for s in [-0.95, 0.95]:
				m.turned("pale", at_(u + s, 0.85, FRONT + 0.12), [[0.16, 0], [0.12, 0.2], [0.11, 1.9], [0.18, 2.2], [0.18, 2.4]], 8)
			_youth(m, at_(u - 0.33, 0.9, FRONT + 0.2))
			_youth(m, at_(u + 0.33, 0.9, FRONT + 0.2))
	# the floor of the upper gallery, broken away in one place, and the roof
	for q in [[4.8, HOLE[0]], [HOLE[1], 39.0]]:
		_block(m, "stone", q[0], q[1], HIGH - 0.45, HIGH)
		m.box("pale", at_((q[0] + q[1]) * 0.5, HIGH - 0.3, FRONT + 0.1), Vector3(q[1] - q[0], 0.2, 0.24))
		for i in int((q[1] - q[0]) / 1.0):
			m.turned("pale", at_(q[0] + 0.5 + i, HIGH - 0.72, FRONT - 0.05), [[0.0, 0], [0.12, 0.08], [0.16, 0.2], [0.2, 0.3]], 8)
	for q in [[HOLE[0] - 0.1, 0.5], [HOLE[1] + 0.15, -0.4]]: # broken edges
		for i in 4:
			m.box("stone", at_(q[0] + q[1] * (0.3 + 0.4 * fmod(i * 0.62, 1.0)), HIGH - 0.44, BACK + 0.4 + i * 0.78), Vector3(0.7, 0.36, 0.74), 0.1, i * 0.35)
	_block(m, "stone", 4.4, 39.0, ROOF, ROOF + 0.8, BACK, FRONT + 0.3)
	m.eave(at_(21.7, ROOF - 0.05, 0.0), 34.8, FRONT + 1.9)
	for q in [[8.0, 2], [21.7, 3], [35.0, 2]]:
		m.tower(at_(q[0], ROOF + 0.8, -0.6), 4.6 if q[1] == 2 else 6.4, 2.6, q[1])
	# the ends: piers one cannot get round
	_block(m, "stone", 4.6, 5.3, HIGH, ROOF)
	_block(m, "stone", DEAD, DEAD + 0.8, LOW, HIGH - 0.45)
	_block(m, "deep", DEAD + 0.8, 39.0, LOW, HIGH - 0.45)
	for u in [33.4, 36.8]: # the blind end below carries the twins, larger than life
		m.box("stone", at_(u, LOW + 0.25, FRONT + 0.02), Vector3(2.6, 2.95, 0.06))
		var was := m.at
		for s in [-0.6, 0.6]:
			m.at = Transform3D(Basis.from_scale(Vector3.ONE * 1.25), at_(u + s, LOW + 0.3, FRONT + 0.3))
			_youth(m, Vector3.ZERO)
		m.at = was
	# fallen drums of a pillar: the way from below to above
	_solid(14.9, 16.2, LOW, LOW + 1.45, -0.9, 0.9)
	m.turned("pale", at_(15.55, LOW), [[0.86, 0], [0.92, 0.12], [0.84, 0.3], [0.84, 1.15], [0.92, 1.33], [0.86, 1.45], [0, 1.45]], 16, 0.0, 0.05)
	_solid(16.3, 17.8, LOW, LOW + 2.85, -0.95, 0.95)
	m.turned("stone", at_(17.05, LOW), [[0.98, 0], [1.02, 0.15], [0.92, 0.35], [0.92, 1.3], [1.02, 1.42]], 16, 0.0, 0.05)
	m.turned("pale", at_(17.0, LOW + 1.42), [[0.9, 0], [0.96, 0.14], [0.86, 0.3], [0.86, 1.15], [0.94, 1.3], [0.9, 1.43], [0, 1.43]], 16, 0.4, 0.05)
	# the wall behind: pilasters, windows with light in them, the twins
	for storey in [LOW, HIGH]:
		var tall: float = (HIGH - 0.45 if storey == LOW else ROOF) - storey
		for i in 9:
			var u := 6.6 + i * 3.9
			if storey == LOW and u > DEAD:
				break
			m.pillar(at_(u, storey, BACK + 0.18), tall, 0.2)
			if i == 8:
				break
			var mid := u + 1.95
			if storey == LOW and mid > DEAD:
				break
			if (i + (0 if storey == LOW else 1)) % 2 == 0:
				m.box("glow", at_(mid, storey + 0.75, BACK + 0.01), Vector3(1.9, 1.75, 0.05))
				m.screen(at_(mid - 1.1, storey + 0.2, BACK + 0.16), at_(mid + 1.1, storey + 0.2, BACK + 0.16), 2.6)
			else:
				m.box("shade", at_(mid, storey + 0.4, BACK + 0.01), Vector3(1.8, 2.3, 0.05))
				_youth(m, at_(mid - 0.4, storey + 0.3, BACK + 0.24))
				_youth(m, at_(mid + 0.4, storey + 0.3, BACK + 0.24))
	for u in [6.4, HOLE[0] - 0.5, HOLE[1] + 0.5, DEAD + 0.3]: # slender pillars in front carry the upper floor
		m.pillar(at_(u, LOW, FRONT - 0.25), HIGH - 0.45 - LOW, 0.17, "pale")
		m.pillar(at_(u, HIGH, FRONT - 0.25), ROOF - HIGH, 0.17, "pale")
	m.pillar(at_(38.7, HIGH, FRONT - 0.25), ROOF - HIGH, 0.17, "pale")
	m.put(self, 260.0)
	for q in [[10.0, LOW], [24.0, HIGH], [26.0, LOW], [12.0, HIGH], [33.0, HIGH]]:
		var l := OmniLight3D.new()
		l.position = at_(q[0], q[1] + 2.4, 0.6)
		l.light_color = Color(1.0, 0.72, 0.4)
		l.light_energy = 1.5
		l.omni_range = 7.0
		add_child(l)
	for g in d.gates:
		_begin_gate(g)


## A stone lamp post with a flame of its own: it shows the way in from far off.
func _lamp(m: SliceMason, foot: Vector3) -> void:
	_solid_at(foot, 0.3, 2.3)
	m.turned("pale", foot + Vector3(0, -0.6, 0), [[0.34, 0], [0.34, 0.75], [0.2, 0.95], [0.15, 2.3], [0.3, 2.5], [0.36, 2.62], [0.0, 2.62]], 8)
	m.box("glow", foot + Vector3(0, 2.02, 0), Vector3(0.3, 0.42, 0.3))
	for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: # the cage of the flame carries its cap
		m.box("pale", foot + Vector3(q.x * 0.17, 1.98, q.y * 0.17), Vector3(0.06, 0.5, 0.06))
	m.turned("pale", foot + Vector3(0, 2.44, 0), [[0.34, 0], [0.4, 0.06], [0.1, 0.34], [0.0, 0.5]], 8)
	var l := OmniLight3D.new()
	l.position = foot + Vector3(0, 2.5, 0)
	l.light_color = Color(1.0, 0.7, 0.36)
	l.light_energy = 2.4
	l.omni_range = 8.0
	add_child(l)


func _solid_at(foot: Vector3, half: float, tall: float) -> void:
	var c := out(foot)
	lv.world.add_box(Vector2(c.x, c.z), Vector2(half, half), yaw, position.y - 0.6, position.y + tall)


## One of the twins, half a man high.
func _youth(m: SliceMason, foot: Vector3) -> void:
	m.turned("pale", foot, [[0.2, 0], [0.22, 0.08], [0.14, 0.12]], 10)
	for s in [-0.08, 0.08]:
		m.turned("pale", foot + Vector3(s, 0.1, 0), [[0.07, 0], [0.055, 0.3], [0.08, 0.7]], 8)
	m.turned("pale", foot + Vector3(0, 0.75, 0), [[0.15, 0], [0.12, 0.2], [0.2, 0.5], [0.08, 0.62], [0.13, 0.75], [0.13, 0.9], [0.09, 1.0], [0.12, 1.06], [0.0, 1.35]], 12)


func _begin_gate(g: Dictionary) -> void:
	var y := HIGH if int(g.storey) == 1 else LOW
	var tall := (ROOF if int(g.storey) == 1 else HIGH - 0.45) - y
	var n := Node3D.new()
	add_child(n)
	n.position = at_(g.u, y, 0.0)
	var m := SliceMason.new()
	m.box("bronze", Vector3(0, 0, -0.1), Vector3(0.3, tall, FRONT - BACK - 0.3))
	for i in 5:
		m.box("gold", Vector3(0, 0.2 + i * (tall - 0.5) / 4.0, -0.1), Vector3(0.36, 0.12, FRONT - BACK - 0.26))
	m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, tall * 0.55, FRONT - 0.22))
	m.lotus("gold", Vector3.ZERO, 0.42, 10, "red")
	m.at = Transform3D()
	m.put(n)
	# a vein of gold runs from what opens it to the gate: it glows while the gate is open
	var vein := Node3D.new()
	add_child(vein)
	for q in g.get("vein", []):
		m.bar("gold", at_(q[0], q[1], BACK + 0.45), at_(q[2], q[3], BACK + 0.45), 0.05)
	m.put(vein)
	var live := Node3D.new()
	add_child(live)
	for q in g.get("vein", []):
		m.bar("glow", at_(q[0], q[1], BACK + 0.47), at_(q[2], q[3], BACK + 0.47), 0.075)
	m.put(live)
	live.visible = false
	_gates.append({"d": g, "n": n, "live": live, "y": y, "tall": tall, "open": 0.0, "was": false, "box": _solid(float(g.u) - 0.15, float(g.u) + 0.15, y, y + tall)})


func by(name_: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == name_:
			return x
	return null


func tick(dt: float) -> void:
	for g in _gates:
		var want: bool = g.d.held.any(func(n): var x := by(n); return x != null and x.on)
		g.live.visible = want
		var line := out(at_(g.d.u, g.y))
		for q in [lv.hero.position] + ([lv.gifts.twin.position] if is_instance_valid(lv.gifts.twin) else []):
			if absf(q.y - line.y) > 2.0:
				continue
			var beyond: float = u_of(q) - float(g.d.u) # metres past it
			if absf(beyond) < 0.75 and g.open > 0.3 or beyond > 0.0 and beyond < 1.8 and g.d.get("back", true): # never closes on somebody; from behind it gives way
				want = true
		if want != g.was:
			g.was = want
			lv.audio.play_at("slam", line, -4.0, 0.9 if want else 0.65)
		g.open = move_toward(g.open, 1.0 if want else 0.0, dt * 2.6)
		g.n.position.z = -3.15 * smoothstep(0.0, 1.0, g.open)
		g.box.y1 = position.y + g.y + (g.tall if g.open < 0.6 else -0.2)

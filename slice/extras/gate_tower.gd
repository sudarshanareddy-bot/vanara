extends SliceExtra
## The front of a temple gate, climbed from ledge to ledge, seen from the side view. Its floor at "at", the front looks to -z;
## the land behind it rises to its top. "ledges": [[u, floor, half width, kind], ...], u: metres to the right on the screen;
## kind "" holds, "cracked" breaks under him and grows back out of reach, "head" a stone beast he can sit on.
## "throws": while he climbs, whoever stands above pushes blocks down: seconds between two (0: nobody).

const UP := 3.33
const OUT := 1.75 ## how far a ledge stands out
const HOLDS := 1.4 ## a cracked one
const BACK := 5.0

var floors := 6
var held: Array = [] ## solid ledges that hang from its wall
var ledges: Array = [] ## {u, box, node, kind, t, y, w}
var _base := 0.0
var _next := 3.0
var _blocks: Array = [] ## {node, t, x, from}


func first() -> Dictionary:
	return {"wide": 22.0, "floors": 6, "ledges": [], "throws": 0.0, "stone": "sandstone", "deep": 9.0, "low": 0.0} # low: height of its floor above the plain


func shape(w: SliceWorld) -> void:
	var c := Vector2(d.at[0], d.at[1])
	floors = int(d.floors)
	_base = float(d.low)
	var half := float(d.wide) * 0.5
	for z in range(int(c.y) - 7, int(c.y + float(d.deep)) + 1):
		for x in range(int(c.x - half) - 1, int(c.x + half) + 2):
			var i := (z - w.z0) * (w.wide + 1) + x - w.x0
			w.heights[i] = _base if z < c.y + 0.5 else _base + floors * UP


func keeps_clear(x: float, z: float) -> bool:
	return absf(x - d.at[0]) < float(d.wide) * 0.5 + 2.0 and z > d.at[1] - 12.0 and z < d.at[1] + 4.0


func begin() -> void:
	position = Vector3(d.at[0], d.low, d.at[1])
	var c := SliceCarver.new()
	var half := float(d.wide) * 0.5
	c.strip(SliceOrnate._foot(1.0, 0.5), -half, half, Vector3.ZERO)
	for f in floors:
		var y := f * UP
		var low := 1.0 if f == 0 else 0.0
		SliceOrnate.bays(c, -half, half, y + low, UP - low - 0.5, 0.0, true)
		c.strip(SliceOrnate._brow(0.5, 0.42), -half, half, Vector3(0, y + UP - 0.5, 0))
	for s in [-1.0, 1.0]:
		SliceOrnate.pillar(c, Vector3(s * (half - 0.8), floors * UP, 0.8), 4.6, 0.5)
		SliceOrnate.kuta(c, Vector3(s * (half - 0.8), floors * UP + 4.6, 0.8), 2.4, 2.6)
	# the door below, long since filled with rubble
	SliceOrnate.niche(c, Vector3(0, 0.1, -0.35), 3.4, 3.1, 0.0, 1)
	_put(c, self)
	var at2 := Vector2(d.at[0], d.at[1])
	lv.world.add_box(at2 + Vector2(0, 0.55), Vector2(half, 0.55), 0.0, _base - 1.0, _base + floors * UP)
	for q in d.ledges:
		var u: float = q[0]
		var y: float = q[1] * UP
		var w: float = q[2]
		var kind: String = q[3]
		var n := Node3D.new()
		add_child(n)
		n.position = Vector3(-u, y, 0)
		var b := SliceCarver.new()
		if kind == "head": # a lion that looks out of the wall
			b.ring([[-0.25, -1.1], [0.0, -0.75, "petals"], [0.0, -0.3], [0.08, -0.26], [0.08, -0.14, "beads"], [0.0, 0.0]], w, OUT * 0.5, Vector3(0, 0, -OUT * 0.5))
			b.slab(Vector3(0, 0, -OUT * 0.5), w, OUT * 0.5)
			b.turned([[0.1, 0.0], [w * 0.7, 0.1, "petals"], [w * 0.75, 0.5], [w * 0.4, 0.8, "petals"], [0.05, 0.95]], 12, Vector3(0, -1.0, -OUT - 0.02))
		else:
			b.ring([[-0.5, -0.95], [-0.42, -0.7, "petals"], [-0.12, -0.5], [-0.12, -0.42, "beads"], [0.0, -0.36], [0.0, -0.06, "vine"], [-0.04, 0.0]], w, OUT * 0.5, Vector3(0, 0, -OUT * 0.5))
			b.slab(Vector3(0, 0, -OUT * 0.5), w - 0.04, OUT * 0.5 - 0.04, true)
			b.slab(Vector3(0, -0.95, -OUT * 0.5), w - 0.5, OUT * 0.5 - 0.5, false, true)
		_put(b, n, "cave" if kind == "cracked" else d.stone)
		if kind == "cracked":
			_cracks(n, w)
		var box := lv.world.add_box(at2 + Vector2(-u, -OUT * 0.5), Vector2(w, OUT * 0.5), 0.0, _base + y - 0.45, _base + y)
		held.append(box)
		ledges.append({"u": u, "w": w, "y": _base + y, "box": box, "node": n, "kind": kind, "t": -1.0})


func _put(c: SliceCarver, on_: Node3D, what := "") -> void:
	var m := MeshInstance3D.new()
	m.mesh = c.mesh()
	m.material_override = SliceOrnate.stone(what if what != "" else d.stone, lv)
	on_.add_child(m)


## Dark gaps and a missing corner say: not for long.
func _cracks(n: Node3D, w: float) -> void:
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.05, 0.04, 0.035)
	dark.roughness = 1.0
	for i in 5:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.05, 0.4 + 0.12 * (i % 3), 0.02)
		m.mesh = b
		m.material_override = dark
		m.position = Vector3(lerpf(-w * 0.8, w * 0.8, i / 4.0), -0.24, -OUT - 0.02)
		m.rotation.z = 0.7 * sin(i * 2.4)
		n.add_child(m)
		m.set_meta("hangs", true)
		var top := m.duplicate() as MeshInstance3D
		top.rotation = Vector3(PI * 0.5, 0.6 * sin(i * 1.7), 0)
		top.position = Vector3(m.position.x, 0.01, -OUT * 0.5)
		top.scale = Vector3(1, 2.6, 1)
		n.add_child(top)


func offers() -> String:
	return "gate tower" if ledges.any(func(l): return lv.hero.mover.grounded() and absf(lv.hero.position.y - l.y) < 0.3 and absf(position.x - l.u - lv.hero.position.x) < l.w) else ""


## Where one can stand: for the search robot.
func steps() -> Array:
	return ledges.map(func(l): return Vector3(position.x - l.u, l.y, position.z - OUT * 0.5))


func climbs() -> bool:
	var h := lv.hero.position
	return absf(h.x - position.x) < float(d.wide) * 0.5 and h.z < position.z + 0.5 and h.z > position.z - 3.5 and h.y > _base + 1.5 and h.y < _base + floors * UP - 0.5


func tick(dt: float) -> void:
	var h := lv.hero
	for l in ledges:
		if l.kind != "cracked":
			continue
		var on_it: bool = h.mover.state == "ground" and absf(h.position.x - position.x + l.u) < l.w + 0.3 and absf(h.position.y - l.y) < 0.4 and h.position.z < position.z + 0.2
		if l.t < 0.0:
			if on_it:
				l.t = 0.0
				lv.audio.play_at("click", h.position, 2.0, 0.5)
				SliceFx.burst(lv, Vector3(position.x - l.u, l.y - 0.4, position.z - OUT), "dust", Vector3.DOWN, 0.6)
			continue
		var was: float = l.t
		l.t += dt
		if l.t < HOLDS:
			l.node.position.x = -l.u + sin(l.t * 55.0) * 0.025
		elif was < HOLDS:
			l.box.y1 = _base - 40.0
			l.box.y0 = _base - 41.0
			lv.audio.play_at("slam", h.position, -6.0, 1.5)
		if l.t >= HOLDS:
			var f: float = l.t - HOLDS
			l.node.position.y = l.y - _base - 12.0 * f * f
			l.node.rotation.x = -f * 1.4
			l.node.visible = f < 1.1
		if l.t > HOLDS + BACK and not on_it: # another stone is as good: nobody is left without a way
			l.t = -1.0
			l.node.position = Vector3(-l.u, l.y - _base, 0)
			l.node.rotation = Vector3.ZERO
			l.node.visible = true
			l.box.y1 = l.y
			l.box.y0 = l.y - 0.45
	if float(d.throws) > 0.0:
		_throw(dt)


## Whoever stands above pushes blocks over the edge: dust falls first, then the stone.
func _throw(dt: float) -> void:
	_next -= dt
	var h := lv.hero
	if _next <= 0.0 and climbs() and h.position.y < _base + (floors - 1) * UP:
		_next = float(d.throws)
		var n := MeshInstance3D.new()
		var c := SliceCarver.new()
		c.box(Vector3(0, -0.4, 0), Vector3(0.9, 0.8, 0.8), "diamonds", false, true, true)
		n.mesh = c.mesh()
		n.material_override = SliceOrnate.stone(d.stone, lv)
		add_child(n)
		n.position = Vector3(h.position.x - position.x, floors * UP + 0.4, -OUT * 0.5 + 0.1)
		_blocks.append({"node": n, "t": 0.0, "hit": false})
		SliceFx.burst(lv, position + n.position, "dust", Vector3.DOWN, 1.0)
		lv.audio.play_at("click", position + n.position, 4.0, 0.4)
	for b in _blocks.duplicate():
		b.t += dt
		var n: Node3D = b.node
		if b.t < 1.1: # it grates over the edge
			n.position.x += sin(b.t * 60.0) * 0.012
			n.position.z = lerpf(0.6, -OUT * 0.5, clampf(b.t, 0.0, 1.0))
			continue
		var f: float = b.t - 1.1
		n.position.y = floors * UP + 0.4 - 7.0 * f * f
		n.rotation.z = f * 2.0
		if not b.hit and (position + n.position).distance_to(h.position + Vector3(0, 0.9, 0)) < 1.15:
			b.hit = true
			h.take_hit(14.0, position + n.position)
		if n.position.y < 0.3:
			SliceFx.burst(lv, position + n.position, "dust", Vector3.UP, 1.4)
			lv.audio.play_at("slam", position + n.position, -4.0, 1.2)
			n.queue_free()
			_blocks.erase(b)


func again() -> void:
	for b in _blocks:
		b.node.queue_free()
	_blocks.clear()



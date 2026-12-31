extends SliceExtra
## The burning rows of the grove: a pond above it, a long stone trough, a sluice for each row of trees. Water always leaves
## the trough by its LOWEST open sluice, so a higher one stays dry until the lower ones are shut again; one sees it in the
## trough, which sinks and fills. "rows": [{"z", "low": 0..1 (how high in the trough its mouth lies), "stone": metres from the
## mouth where a rock chokes the channel}], "trough": x of its middle, "ends": [z, z], "far": x where the rows end,
## "base", "rise": metres at "far" and at the trough, "pond": [x, z, radius], "grove": the extra whose trees burn, "deer".
## A burning tree carries nobody; once it is out he can sit in it. Done when every row is out.

const RUNS := 6.0 ## metres a second the water runs
const DEEP := 0.5 ## a channel
const HIGH := 1.15 ## the trough's wall

var level_ := 1.0 ## how full the trough is
var rows: Array = [] ## {z, low, open, front, full, out, stone, hits, gate, mat, long, fires, trees}
var _pool: MeshInstance3D
var _hurt := 0.0
var _grove: SliceExtra
var _told := false
var _stuck := 0.0 ## seconds beside the trough without a row going out
var _hinted := 0
var _outs := 0


func first() -> Dictionary:
	return {"rows": [], "trough": 25.0, "ends": [54, 86], "far": -14.0, "base": 0.0, "rise": 4.2, "edge": 9.0, "pond": [39, 70, 8.5], "grove": "", "deer": true, "blows": 3}


# ------------------------------------------------------------------ the land
func _lie(x: float) -> float:
	return float(d.base) + float(d.rise) * clampf((x - float(d.far)) / (float(d.trough) - 3.0 - float(d.far)), 0.0, 1.0)


func shape(w: SliceWorld) -> void:
	var x1: float = d.pond[0] + d.pond[2] + 3.0
	for i in w.heights.size():
		@warning_ignore("integer_division")
		var x := float(i % (w.wide + 1) + w.x0)
		@warning_ignore("integer_division")
		var z := float(i / (w.wide + 1) + w.z0)
		var out := Vector2(maxf(maxf(d.far - 4.0 - x, x - x1), 0.0), maxf(maxf(d.ends[0] - 3.0 - z, z - d.ends[1] - 3.0), 0.0)).length()
		if out > d.edge:
			continue
		var y := _lie(x)
		var dig := 0.0
		var from := Vector2(x - d.pond[0], z - d.pond[1]).length() / float(d.pond[2])
		if from < 1.0:
			dig = 1.5 * (1.0 - from * from)
		for r in d.rows:
			if absf(z - r.z) < 0.6 and x > d.far - 0.5 and x < d.trough - 0.5:
				dig = DEEP
		w.heights[i] = lerpf(y - dig, w.heights[i], smoothstep(0.0, 1.0, out / float(d.edge)))


func keeps_clear(x: float, z: float) -> bool:
	if x > d.trough - 4.0 and x < d.pond[0] + d.pond[2] + 1.5 and z > d.ends[0] - 2.0 and z < d.ends[1] + 2.0:
		return true
	return x > d.far - 2.0 and x <= d.trough and z > d.ends[0] - 2.0 and z < d.ends[1] + 2.0 # the rows are seen as a whole


# ------------------------------------------------------------------ building
func begin() -> void:
	_trough()
	for r in d.rows:
		_row(r)


func _trough() -> void:
	var m := SliceMason.new()
	var x: float = d.trough
	var g := _lie(x)
	var z0: float = d.ends[0]
	var z1: float = d.ends[1]
	var long := z1 - z0
	var mid := (z0 + z1) * 0.5
	m.box("stone", Vector3(x, g - 0.6, mid), Vector3(2.6, 0.72, long))
	for side: float in [-1.0, 1.0]:
		m.box("stone", Vector3(x + side * 1.15, g, mid), Vector3(0.42, HIGH, long))
		m.box("pale", Vector3(x + side * 1.15, g + HIGH, mid), Vector3(0.62, 0.14, long + 0.2))
		m.box("stone", Vector3(x, g, mid + side * long * 0.5), Vector3(2.7, HIGH, 0.42))
		m.box("pale", Vector3(x, g + HIGH, mid + side * long * 0.5), Vector3(2.9, 0.14, 0.62))
		lv.world.add_box(Vector2(x + side * 1.15, mid), Vector2(0.3, long * 0.5 + 0.2), 0.0, g - 0.6, g + HIGH + 0.14)
		lv.world.add_box(Vector2(x, mid + side * long * 0.5), Vector2(1.45, 0.3), 0.0, g - 0.6, g + HIGH + 0.14)
	var n := int(long / 2.0)
	for i in n + 1: # short pillars along its face, a lotus in each field
		var z := lerpf(z0, z1, float(i) / n)
		m.box("pale", Vector3(x - 1.42, g - 0.1, z), Vector3(0.16, HIGH + 0.1, 0.3))
		if i < n:
			m.at = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x - 1.37, g + 0.6, z + long / n * 0.5))
			m.lotus("pale", Vector3.ZERO, 0.32, 8, "gold")
			m.at = Transform3D()
	for i in 4: # the mouth from the pond: a stone lip over the trough's far wall
		m.box("stone", Vector3(x + 1.5 + i * 0.8, g + 0.62 - (0.0 if i < 3 else 0.12), d.pond[1]), Vector3(0.82, 0.3, 2.0))
	for side: float in [-1.0, 1.0]:
		m.box("pale", Vector3(x + 2.8, g, d.pond[1] + side * 1.15), Vector3(3.4, 1.35, 0.35))
		lv.world.add_box(Vector2(x + 2.8, d.pond[1] + side * 1.15), Vector2(1.7, 0.2), 0.0, g - 0.4, g + 1.35)
	m.put(self)
	_pool = _sheet(Vector2(2.0, long - 0.3), Vector3(x, g + HIGH, mid))
	_sheet(Vector2(3.6, 1.95), Vector3(x + 3.0, g + 1.02, d.pond[1]))
	# the pond stands a little higher than the land round it, held by a low rim of stones
	var p := SliceWater.pool(d.pond[2] * 2.0 + 3.0)
	add_child(p)
	p.position = Vector3(d.pond[0], g - 0.25, d.pond[1])


func _sheet(size: Vector2, at_: Vector3) -> MeshInstance3D:
	var q := PlaneMesh.new()
	q.size = size
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = SliceWater.mat("pool.gdshader", "spring")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	n.position = at_
	return n


func _row(q: Dictionary) -> void:
	var z: float = q.z
	var x0: float = d.trough - 1.5
	var x1: float = d.far
	var m := SliceMason.new()
	var steps := int((x0 - x1) / 1.6)
	for i in steps: # kerbs of dressed stone, laid with the slope, some sunken, a slab over it where the road crosses
		var x := lerpf(x0, x1, (i + 0.5) / steps)
		for side: float in [-1.0, 1.0]:
			m.box("stone" if (i * 7 + int(z)) % 5 else "pale", Vector3(x, _lie(x) - 0.5, z + side * 0.92), Vector3(1.5, 0.62 + 0.05 * sin(i * 2.3 + side), 0.4))
	for x: float in q.get("bridges", [0.0]):
		for i in 3:
			m.box("pale", Vector3(x + (i - 1) * 1.15, _lie(x + (i - 1) * 1.15) - 0.05, z), Vector3(1.1, 0.2, 2.6))
		lv.world.add_box(Vector2(x, z), Vector2(1.75, 1.3), 0.0, _lie(x) - 0.5, _lie(x) + 0.12)
	m.put(self)
	var pts := PackedVector3Array()
	for i in 41:
		var x := lerpf(x0 + 0.2, x1, i / 40.0)
		pts.append(Vector3(x, _lie(x) - 0.17, z))
	var mat := SliceWater.mat("stream.gdshader", "spring")
	var w := MeshInstance3D.new()
	w.mesh = SliceWater.stream(pts, 1.5, 0.0, 6)
	w.material_override = mat
	w.set_meta("dressed", true)
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(w)
	mat.set_shader_parameter("long", SliceWater.length(pts))
	mat.set_shader_parameter("full", 0.0)
	var r := {"z": z, "low": float(q.low), "open": bool(q.get("open", false)), "front": 0.0, "tail": 0.0, "out": false, "stone": float(q.get("stone", -1.0)), "hits": 0, "mat": mat, "mesh": w, "long": x0 - x1, "fires": [], "trees": [], "lift": 0.0, "steam": 0.0}
	r.gate = _gate(r, x0)
	if r.stone > 0.0:
		r.rock = _rock(Vector3(x0 - r.stone, _lie(x0 - r.stone) - 0.4, z))
	rows.append(r)
	# the ground lies ashen while the row burns; behind the water it turns green again
	lv.mood.sites.append({"id": "%s_%d" % [id, rows.size()], "at": Vector2((x0 + x1) * 0.5 - 1.0, z), "reach": 13.0, "front": -9.0, "beaten": false, "alive": func(): return not r.out})
	for i in int((x0 - x1 - 3.0) / 3.1): # dry leaves and roots burn along it, on this side and that
		var x := x0 - 3.0 - i * 3.1 + 0.5 * sin(i * 4.7 + z)
		var side := -1.0 if i % 2 else 1.0
		if r.stone > 0.0 and absf(x0 - x - r.stone) < 3.4: # room to strike at the stone
			continue
		var f := SliceFx.fire(1.55 + 0.45 * sin(i * 2.1 + z), i % 4 == 1)
		add_child(f)
		f.position = Vector3(x, lv.height_at(x, z + side * 2.0), z + side * 2.0)
		r.fires.append({"node": f, "s": x0 - x, "t": 0.0, "size": f.scale})


## The sluice: two carved posts, a wheel, a slab that rises.
func _gate(r: Dictionary, x: float) -> Node3D:
	var g := _lie(x)
	var m := SliceMason.new()
	for side: float in [-1.0, 1.0]:
		m.pillar(Vector3(x - 0.15, g - 0.3, r.z + side * 1.05), 2.7, 0.32)
	m.box("pale", Vector3(x - 0.15, g + 2.4, r.z), Vector3(0.55, 0.26, 2.9))
	m.box("stone", Vector3(x - 0.15, g + 2.66, r.z), Vector3(0.38, 0.18, 2.3))
	m.bar("wood", Vector3(x - 0.15, g + 2.0, r.z - 1.0), Vector3(x - 0.15, g + 2.0, r.z + 1.0), 0.09)
	# its mouth shows how high in the trough it lies
	var mouth := g + lerpf(0.12, HIGH - 0.32, r.low)
	m.box("shade", Vector3(x + 0.1, mouth, r.z), Vector3(0.12, 0.3, 1.2))
	m.box("pale", Vector3(x - 0.05, mouth - 0.12, r.z), Vector3(0.5, 0.12, 1.5))
	m.put(self)
	for side: float in [-1.0, 1.0]:
		lv.world.add_box(Vector2(x - 0.15, r.z + side * 1.05), Vector2(0.24, 0.24), 0.0, g - 0.3, g + 2.8)
	var slab := Node3D.new()
	add_child(slab)
	slab.position = Vector3(x - 0.12, g, r.z)
	var b := SliceMason.new()
	b.box("wood", Vector3(0, -0.25, 0), Vector3(0.14, 1.5, 1.7))
	for y: float in [0.05, 0.85]:
		b.box("bronze", Vector3(-0.04, y, 0), Vector3(0.14, 0.12, 1.72))
	b.bar("wood", Vector3(0, 1.2, 0), Vector3(0, 2.0, 0), 0.05)
	b.put(slab)
	r.jet = _jet(Vector3(x - 0.2, mouth + 0.12, r.z))
	return slab


func _jet(at_: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var s := SphereMesh.new()
	s.radius = 0.09
	s.height = 0.18
	s.radial_segments = 6
	s.rings = 3
	var wet := StandardMaterial3D.new()
	wet.albedo_color = Color(0.72, 0.90, 0.92, 0.8)
	wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.material = wet
	p.mesh = s
	p.amount = 90
	p.lifetime = 0.5
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.05, 0.05, 0.5)
	p.direction = Vector3(-1, 0.1, 0)
	p.spread = 6.0
	p.initial_velocity_min = 2.2
	p.initial_velocity_max = 3.0
	p.emitting = false
	add_child(p)
	p.position = at_
	return p


func _rock(at_: Vector3) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = at_
	var m := SliceMason.new() # a fallen drum of a pillar and what has lodged against it
	m.at = Transform3D(Basis(Vector3.RIGHT, PI * 0.5).rotated(Vector3.UP, 0.25), Vector3(0, 0.62, -0.9))
	m.turned("pale", Vector3.ZERO, [[0.0, 0.0], [0.62, 0.0], [0.66, 0.12], [0.58, 0.3], [0.58, 1.4], [0.66, 1.6], [0.62, 1.75], [0.0, 1.75]], 14)
	m.at = Transform3D()
	m.box("stone", Vector3(0.75, -0.1, 0.35), Vector3(0.7, 0.6, 0.8), 0.1, 0.5)
	m.box("stone", Vector3(0.7, -0.1, -0.5), Vector3(0.6, 0.45, 0.6), 0.1, 1.1)
	m.put(n)
	n.set_meta("box", lv.world.add_box(Vector2(at_.x, at_.z), Vector2(0.65, 0.95), 0.25, at_.y - 0.4, at_.y + 1.25))
	return n


# ------------------------------------------------------------------ play
## The open sluice that lies lowest takes all the water.
func taker() -> Dictionary:
	var best := {}
	for r in rows:
		if r.open and (best.is_empty() or r.low < best.low):
			best = r
	return best


func _burning(r: Dictionary) -> bool:
	return r.fires.any(func(f): return f.t < 1.0) or r.trees.any(func(q): return q.t < 1.0)


func tick(dt: float) -> void:
	if _grove == null and d.grove != "":
		_trees()
	var who := taker()
	level_ = move_toward(level_, 1.0 if who.is_empty() else float(who.low), dt * (0.22 if who.is_empty() or who.low > level_ else 0.45))
	_pool.position.y = _lie(d.trough) + lerpf(0.2, HIGH - 0.1, level_)
	for r in rows:
		_water(r, dt, is_same(r, who) and level_ <= r.low + 0.08 and level_ >= r.low - 0.08)
		r.lift = move_toward(r.lift, 0.85 if r.open else 0.0, dt * 1.1)
		r.gate.position.y = _lie(d.trough - 1.5) + r.lift
		_douse(r, dt)
	_hands()
	_burns(dt)
	_hints(dt)
	if not on and not rows.is_empty() and rows.all(func(r): return r.out):
		finish()


func _trees() -> void:
	for x in lv.extras:
		if x.id == d.grove:
			_grove = x
	if _grove == null:
		return
	for q in _grove.trees:
		var r: Dictionary = rows[0]
		for o in rows:
			if absf(o.z - q.at.z) < absf(r.z - q.at.z):
				r = o
		var f := Node3D.new() # its whole crown burns, and smoke stands over it
		q.node.add_child(f)
		f.position.y = q.tall * 0.52
		for i in 3:
			var a: float = TAU * i / 3.0 + q.at.x
			var one := SliceFx.fire([2.6, 2.0, 1.7][i], false)
			f.add_child(one)
			one.position = Vector3(cos(a) * 0.17, 0.05 * i, sin(a) * 0.17) * q.tall
		f.add_child(_smoke(q.tall))
		var g := SliceFx.fire(1.3, false)
		q.node.add_child(g)
		g.position = Vector3(0.2, 0.2, -0.3)
		if r.out:
			f.visible = false
			g.visible = false
		elif q.perch:
			q.perch.closed = true
		r.trees.append({"tree": q, "node": f, "low": g, "s": d.trough - 1.5 - q.at.x, "t": 1.0 if r.out else 0.0})


## The smoke over a burning tree is made when the tree is lit: shown once while the level loads (warm.gd).
func show_early(on: Node3D) -> void:
	on.add_child(_smoke(1.0))


func _smoke(tall: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(3.4, 3.4)
	var soot := SliceFx.billboard_mat(SliceFx.smoke_tex(), false, Color(0.16, 0.13, 0.12, 0.55))
	soot.billboard_keep_scale = true
	quad.material = soot
	p.mesh = quad
	p.amount = 12
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 1.2
	p.direction = Vector3(0.35, 1, 0.2)
	p.spread = 12.0
	p.gravity = Vector3(0.25, 0.5, 0.1)
	p.initial_velocity_min = 1.3
	p.initial_velocity_max = 2.2
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.5
	var big := Curve.new()
	big.add_point(Vector2(0, 0.35))
	big.add_point(Vector2(1, 1.6))
	p.scale_amount_curve = big
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.add_point(0.2, Color(1, 1, 1, 0.8))
	fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position.y = tall * 0.3
	return p


func _water(r: Dictionary, dt: float, runs: bool) -> void:
	var end: float = r.stone if r.stone > 0.0 else r.long
	if runs:
		r.front = minf(r.front + RUNS * dt, end)
		r.tail = 0.0
	elif r.front > 0.0:
		r.tail += dt
		if r.tail > 0.4:
			r.front = maxf(r.front - RUNS * 1.6 * dt, 0.0)
	r.jet.emitting = runs
	r.mesh.visible = r.front > 0.05
	r.mat.set_shader_parameter("full", r.front / r.long)
	if runs and r.stone > 0.0 and r.front >= end and not r.has("said"):
		r.said = true
		lv.hud.toast("A stone chokes the channel")


## Fire goes out where the water has come past it.
func _douse(r: Dictionary, dt: float) -> void:
	if r.out:
		return
	for f in r.fires + r.trees:
		if f.t < 1.0 and (f.t > 0.0 or r.front > f.s + 0.5):
			if f.t == 0.0:
				var at_: Vector3 = f.node.global_position
				SliceFx.burst(lv, at_ + Vector3(0, 0.3, 0), "smoke", Vector3.UP, 0.8)
				lv.audio.play_at("fire", at_, -6.0, 1.9)
			f.t = minf(f.t + dt / (1.1 if not f.has("tree") else 2.2), 1.0)
			f.node.scale = Vector3.ONE * maxf(1.0 - f.t, 0.02)
			if f.has("low"):
				f.low.scale = f.node.scale
			if f.t >= 1.0:
				f.node.visible = false
				if f.has("tree"):
					f.low.visible = false
					if f.tree.perch and f.tree.down < 0.0:
						f.tree.perch.closed = false
	if not _burning(r):
		r.out = true
		lv.progress.want()
		lv.audio.tone("bell", -9.0, 0.8 + 0.12 * rows.filter(func(o): return o.out).size())
		var left := rows.filter(func(o): return not o.out).size()
		lv.hud.toast("The row is out" if left else "The grove has stopped burning")
		if d.deer:
			for i in 3:
				var a := lv._animal({"kind": "chital", "at": [4.0 - i * 3.0, r.z + 6.0 + i % 2 * 1.5]})
				a._bolt(a.position + Vector3(0, 0, 6), 16.0)


func _hands() -> void:
	var h := lv.hero
	for r in rows:
		var at_ := Vector3(d.trough - 2.6, _lie(d.trough - 2.6), r.z)
		if h.position.distance_to(at_) < 2.5:
			lv.tip = "[s_interact]  Shut the sluice" if r.open else "[s_interact]  Open the sluice"
			if Input.is_action_just_pressed("s_interact"):
				turn(r)
		elif r.stone > 0.0 and h.position.distance_to(r.rock.position) < 3.2 and r.has("said"):
			lv.tip = "[s_attack]  Break the stone"


## For somebody who gets no further here: one plain hint after a minute, a clearer one 45 s later, as in twin_grows.
func _hints(dt: float) -> void:
	var outs := rows.filter(func(r): return r.out).size()
	if outs != _outs:
		_outs = outs
		_stuck = 0.0
		_hinted = 0
	var h := lv.hero.position
	var mid: float = (float(d.ends[0]) + float(d.ends[1])) * 0.5
	if on or absf(h.z - mid) > 26.0 or absf(h.x - d.trough) > 50.0 or lv.hud.speaking() or lv.demons.any(func(e): return is_instance_valid(e) and not e.dead and e.aware > 0.5):
		return
	_stuck += dt
	if _hinted < 2 and _stuck > 60.0 + 45.0 * _hinted:
		var choked := rows.any(func(r): return r.open and not r.out and r.stone > 0.0)
		var says: String = ["Each sluice at the trough lets the water into one row of trees.", "A stone chokes one channel. Break it with the mace." if choked else "The water leaves by the lowest open sluice. Shut the others to send it where you want."][_hinted]
		lv.hud.note("A HINT", "The Burning Rows", says, 10.0)
		_hinted += 1


func turn(r: Dictionary) -> void:
	r.open = not r.open
	lv.audio.play_at("slam", r.gate.global_position, -8.0, 1.4)
	lv.hero.play_action("Interact", 1.2, 0.1)
	lv.progress.want()
	var who := taker()
	if r.open and not is_same(who, r) and not _told: # said once, for whoever did not see it in the trough
		_told = true
		lv.hud.toast("The water leaves by the lower sluice first")


func struck(h: SliceHero, _c: Dictionary) -> void:
	for r in rows:
		if r.stone <= 0.0:
			continue
		var to: Vector3 = r.rock.position - h.position
		if Vector2(to.x, to.z).length() > 3.0 or absf(to.y) > 2.0:
			continue
		r.hits += 1
		SliceBits.of(lv).throw("shard", 14, r.rock.position + Vector3(0, 0.8, 0), {"spread": 70.0, "speed": [2.0, 5.0], "round": 0.6, "fall": 12.0, "life": [0.5, 1.0], "size": [0.08, 0.24], "colours": [Color(0.55, 0.47, 0.38), Color(0.36, 0.3, 0.24)]})
		lv.audio.play_at("slam", r.rock.position, 0.0, 1.2)
		r.rock.rotation.y += 0.12
		if r.hits >= int(d.blows):
			_clear(r)
			SliceFx.burst(lv, r.rock.position, "ash", Vector3.UP, 1.6)
			lv.kick(0.25)
			lv.progress.want()


func _clear(r: Dictionary) -> void:
	r.stone = -1.0
	r.rock.visible = false
	var b: Variant = r.rock.get_meta("box")
	b.y1 = b.y0 - 5.0


## What burns hurts whoever stands in it.
func _burns(dt: float) -> void:
	_hurt -= dt
	var h := lv.hero
	if _hurt > 0.0 or h.dead:
		return
	for r in rows:
		if r.out or absf(h.position.z - r.z) > 5.0:
			continue
		for f in r.fires:
			if f.t <= 0.0 and Vector2(h.position.x - f.node.position.x, h.position.z - f.node.position.z).length() < 1.15 and h.position.y < f.node.position.y + 1.6:
				_hurt = 0.8
				h.take_hit(6.0, f.node.position, true)
				return


func sign_at() -> Vector3:
	for r in rows:
		if not r.out:
			return Vector3(d.trough - 2.6, _lie(d.trough - 2.6) + 1.0, r.z)
	return global_position


## Every sluice can still be turned, so nobody can be left without a way.
func memory() -> Dictionary:
	return {"on": on, "rows": rows.map(func(r): return [r.open, r.out, r.stone])}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	for i in mini(rows.size(), m.get("rows", []).size()):
		var r: Dictionary = rows[i]
		r.open = m.rows[i][0]
		r.out = m.rows[i][1]
		if m.rows[i][2] < 0.0 and r.stone > 0.0:
			_clear(r)
		if r.out:
			for f in r.fires:
				f.t = 1.0
				f.node.visible = false

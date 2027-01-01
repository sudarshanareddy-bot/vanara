class_name SliceSunBastions
extends SliceExtra
## The outworks before the great gate of Lanka. Archers on each see everything that moves in front of them, and nobody
## gets close while they do. But whoever has the sun in his eyes shoots wide: that is the weak moment, and Laghu on
## his hill lifts the white cloth for it. The light is used in three steps: the sun itself between two clouds; the
## glare of the golden gate, caught by shields; the low sun, handed on from shield to shield.
##   "bastions": [{"id": of an extra "flag" that ends its step, "at": [x, z], "after": facts, "light": "clouds" | "gate" | "low", "sun": degrees it shines from, "top": how high it is, "climb": "guards" | "stones" | "both",
##               "help": 3 leads him step by step with marked places, 2 names the new thing, 1 only its first line; "light_secs", "shade_secs"}]
##   "shields":  [{"id", "at": [x, z], "of": bastion, "aims": [bastion or shield id or [x, z], ...], "first": index}]: a blow turns one to its next aim
##   "spots":    [shield ids or [x, z]]: the glare of the gate rests on each in turn, "each": seconds
##   "covers":   [[x, z, degrees], ...]: fallen pieces of wall, whoever stands behind one is not seen
##   "gate": z of the hinge of the great bridge, "bank": z where it comes to lie, "moat": [z0, z1], "falls": facts that let it down
##   "laghu": [x, up, z] his cloths

const UP_AT := 3 ## the side of the bastion (of eight, 0 is north, 4 south) that faces the camera: vines hang there, and no merlon stands over them
const APO := 5.2 ## from the middle of a bastion to its flat sides
const TIERS := 3 ## steps of the tower, each narrower than the one below; he rests on the ledges
const STEP := 2.1 ## how wide a ledge is
const BASE := APO + STEP * (TIERS - 1) ## from the middle to the foot of the lowest step
const SEES := 27.0
const LIGHT := 8.0 ## seconds of sun, then of shade
const SHADE := 5.0

var forts := {}
var shields := {}
var _covers: Array = []
var _clock := 0.0
var _bridge: Node3D
var _down := 0.0
var _solid := false
var _beams: Array[MeshInstance3D] = []
var _used := 0
var _stone: Material
var _bronze: Material
var _white: Node3D
var _red: Node3D
var _told := {}
var _was: Variant


func first() -> Dictionary:
	return {"bastions": [], "shields": [], "spots": [], "each": 6.5, "covers": [], "gate": 55.0, "bank": 39.0, "moat": [40, 54], "falls": [], "laghu": [0, 0, 0], "marble_by_day": Vector3(1.08, 1.04, 0.98)}


func shape(w: SliceWorld) -> void:
	for z in range(int(d.moat[0]) - 2, int(d.moat[1]) + 3):
		for x in range(w.x0, w.x0 + w.wide + 1):
			var i := (z - w.z0) * (w.wide + 1) + x - w.x0
			if i >= 0 and i < w.heights.size():
				w.heights[i] = -5.0 if z > d.moat[0] and z < d.moat[1] else minf(w.heights[i], 0.0)
	for z in range(int(d.moat[1]), int(d.moat[1]) + 12): # the gate stands as low as the bridge lies
		for x in range(-20, 21):
			var i := (z - w.z0) * (w.wide + 1) + x - w.x0
			if i >= 0 and i < w.heights.size():
				w.heights[i] = lerpf(minf(w.heights[i], 0.0), w.heights[i], smoothstep(13.0, 20.0, absf(x)))


func keeps_clear(x: float, z: float) -> bool:
	return z > d.moat[0] - 4.0 or d.bastions.any(func(b): return Vector2(x - b.at[0], z - b.at[1]).length() < BASE + 4.5) \
		or d.shields.any(func(s): return Vector2(x - s.at[0], z - s.at[1]).length() < 4.0)


func begin() -> void:
	position = Vector3.ZERO
	_stone = SliceOrnate.stone("lanka", lv)
	_bronze = SliceOrnate.stone("bronze", lv)
	_was = (_stone as ShaderMaterial).get_shader_parameter("tint")
	(_stone as ShaderMaterial).set_shader_parameter("tint", d.marble_by_day) # its usual white is meant for night and glares in the sun
	for b: Dictionary in d.bastions:
		_fort(b)
	for q: Array in d.covers:
		_cover(q)
	for s: Dictionary in d.shields:
		_shield(s)
	_water()
	_great_bridge()
	_white = _cloth(Color(0.96, 0.95, 0.9), -0.7)
	_red = _cloth(Color(0.75, 0.06, 0.04), 0.7)


func _exit_tree() -> void:
	if _stone: # the material is shared with every other level
		(_stone as ShaderMaterial).set_shader_parameter("tint", _was)


func _made(c: SliceCarver, mat: Material, at: Vector3, on_: Node3D = self) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = c.mesh()
	m.material_override = mat
	m.position = at
	on_.add_child(m)
	return m


func _fort(b: Dictionary) -> void:
	var at := lv.ground(b.at)
	var top := float(b.get("top", 21.0))
	var tall := top / TIERS
	for tier: int in TIERS:
		var apo := BASE - STEP * tier
		var y0 := tall * tier
		var up := Vector3(0, y0, 0)
		var c := SliceCarver.new()
		var ring := [[apo + 0.3, 0.0], [apo + 0.3, 0.5, "petals", 1.0], [apo, 0.8], [apo, 1.6], [apo + 0.10, 1.7, "elephants", 1.0], [apo + 0.10, 2.5], [apo, 2.6],
			[apo, tall - 1.3], [apo + 0.2, tall - 1.1, "vine", 1.0], [apo + 0.25, tall - 0.3], [apo, tall], [0.0, tall]]
		if tier == 0:
			ring = [[apo + 0.5, -1.2]] + ring
		c.turned(ring, 8)
		for i: int in 8:
			var a := TAU * i / 8.0
			var out := Vector3(sin(a), 0, cos(a))
			var wide := apo * tan(PI / 8) * 2.0
			var pn := SliceCarver.new() # a carved panel between two slim pillars on every side
			pn.box(Vector3(0, 0.9, 0), Vector3(wide * 0.62, tall * 0.42, 0.22), "figures", false, true)
			pn.box(Vector3(0, tall * 0.42 + 1.0, 0), Vector3(wide * 0.9, 0.34, 0.3), "vine", false, true, true)
			pn.box(Vector3(0, tall * 0.42 + 1.6, 0), Vector3(wide * 0.62, tall * 0.58 - 3.1, 0.2), "jali", false, true)
			for q: float in [-0.38, 0.38]:
				SliceOrnate.pillar(pn, Vector3(q * wide, 0.5, 0.02), tall - 1.7, 0.16, 1.0)
			var pm := _made(pn, _stone, at + up + out * (apo + 0.04))
			pm.rotation.y = a
			if i == UP_AT: # the way up
				_vines(at + up + out * (apo + 0.5), a, tall) # in front of the mouldings
				continue
			if tier == TIERS - 1: # low merlons with a gap on every corner, so that one can climb over
				var g := SliceCarver.new()
				g.box(Vector3(0, 0, 0), Vector3(2.0, 0.85, 0.45), "diamonds", false, true)
				var m := _made(g, _stone, at + Vector3(0, top - 0.05, 0) + out * (apo - 0.3))
				m.rotation.y = a
				lv.world.add_box(Vector2(m.position.x, m.position.z), Vector2(1.0, 0.22), a, at.y + top - 0.1, at.y + top + 0.8)
		_made(c, _stone, at + up)
		for i in 4:
			lv.world.add_box(Vector2(at.x, at.z), Vector2(apo, apo * tan(PI / 8)), PI * i / 4.0, at.y + y0 - (1.2 if tier == 0 else 0.1), at.y + y0 + tall)
	for i: int in [5, 7, 1]: # Lanka's colours, high over the far side
		var a := TAU * i / 8.0
		var n := SliceProps.make("black_banner")
		add_child(n)
		n.scale = Vector3.ONE * 2.1
		n.position = at + Vector3(sin(a) * (APO - 0.8), top, cos(a) * (APO - 0.8))
		n.set_meta("hangs", true)
	# the winch: a bronze drum with the chain of the great bridge
	var w := Node3D.new()
	add_child(w)
	w.position = at + Vector3(0, top, 0)
	var p := SliceCarver.new()
	p.box(Vector3(-0.95, -0.02, 0), Vector3(0.35, 1.5, 0.7), "beads", false, true)
	p.box(Vector3(0.95, -0.02, 0), Vector3(0.35, 1.5, 0.7), "beads", false, true)
	_made(p, _stone, Vector3.ZERO, w)
	var r := SliceCarver.new()
	r.turned([[0.0, -0.8], [0.62, -0.8], [0.62, -0.65, "beads", 1.0], [0.42, -0.6], [0.42, 0.6], [0.62, 0.65, "beads", 1.0], [0.62, 0.8], [0.0, 0.8]], 14)
	var drum := _made(r, _bronze, Vector3(0, 1.0, 0), w)
	drum.rotation.z = PI / 2
	lv.world.add_box(Vector2(at.x, at.z), Vector2(1.1, 0.5), 0.0, at.y + top, at.y + top + 1.5)
	var chain := Node3D.new()
	add_child(chain)
	chain.set_meta("hangs", true)
	SliceTask._rod(at + Vector3(0, top + 1.1, 0.3), Vector3(clampf(at.x, -5.0, 5.0), 9.0, d.gate), 0.07, SliceArsenal._mat(Color(0.30, 0.24, 0.16), 0.45, 0.8), chain)
	var f := {"d": b, "id": b.id, "at": at, "top": top, "tall": tall, "ledge": 0, "men": [], "blind": 0.0, "shot": 2.0, "drum": drum, "chain": chain, "hits": 0, "seen": 0.0, "fight": [], "manned": false}
	forts[b.id] = f
	_man(f)


## Broad vines from the ground to the top: here one climbs. They catch no light and stand out dark green on the marble.
func _vines(at: Vector3, yaw: float, tall: float) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = at
	n.rotation.y = yaw
	n.set_meta("hangs", true)
	var bark := SliceArsenal._mat(Color(0.20, 0.13, 0.06), 0.9)
	var leaf_ := SliceArsenal._mat(Color(0.13, 0.36, 0.08), 0.8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 5: # stems
		var x := -1.2 + 0.6 * k
		var was := Vector3(x, -0.1, 0.12)
		for i in 8:
			var next := Vector3(x + rng.randf_range(-0.16, 0.16), (i + 1) * (tall + 0.3) / 8.0, rng.randf_range(0.10, 0.17))
			SliceTask._rod(was, next, 0.075, bark, n)
			was = next
	for i in int(tall / 0.76): # and rungs of stem from one to the next
		var y := 0.6 + i * 0.76
		SliceTask._rod(Vector3(-1.25, y + rng.randf_range(-0.12, 0.12), 0.16), Vector3(1.25, y + rng.randf_range(-0.12, 0.12), 0.16), 0.045, bark, n)
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	var s := SphereMesh.new()
	s.radius = 0.24
	s.height = 0.09
	s.radial_segments = 6
	s.rings = 3
	m.mesh = s
	m.instance_count = 170
	for i in 170:
		var b := Basis(Vector3.RIGHT, rng.randf_range(0.7, 1.4)) * Basis(Vector3.UP, rng.randf_range(0, TAU))
		m.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * rng.randf_range(0.7, 1.3)), Vector3(rng.randf_range(-1.45, 1.45), rng.randf_range(0.2, tall + 0.2), rng.randf_range(0.14, 0.24))))
	var mm := MultiMeshInstance3D.new()
	mm.multimesh = m
	mm.material_override = leaf_
	n.add_child(mm)


## The foot of the vines, where he takes hold.
func climb_at(f: Dictionary) -> Vector3:
	var a := TAU * UP_AT / 8.0
	return lv.ground([f.at.x + sin(a) * (BASE + 1.3), f.at.z + cos(a) * (BASE + 1.3)])


## The archers stand on the wall as long as he is below; when he is up there they fight.
func _man(f: Dictionary) -> void:
	for m in f.men:
		if is_instance_valid(m):
			m.queue_free()
	f.men = []
	if _flag(f.id).on:
		return
	for i in 3:
		var n := SliceVanara.new()
		add_child(n)
		n.setup("rakshasa", Color.WHITE)
		n.position = f.at + Vector3((i - 1) * 2.6, f.top, -3.6)
		n.rotation.y = PI
		n.play_clip("Idle", 0.0)
		f.men.append(n)


func _flag(id_: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == id_:
			return x
	return self


func _cover(q: Array) -> void:
	var at := lv.ground([q[0], q[1]])
	var turn := deg_to_rad(float(q[2]))
	var c := SliceCarver.new()
	c.box(Vector3(0, -0.6, 0), Vector3(4.2, 2.9, 0.9), "figures", false, true)
	c.box(Vector3(-1.2, 2.25, 0), Vector3(1.5, 0.7, 0.8), "vine", false, true)
	c.box(Vector3(2.7, -0.3, -0.5), Vector3(1.0, 0.85, 1.1), "petals", false, true)
	var m := _made(c, _stone, at)
	m.rotation.y = turn
	lv.world.add_box(Vector2(at.x, at.z), Vector2(2.1, 0.45), turn, at.y - 0.6, at.y + 2.3)
	_covers.append({"at": Vector2(at.x, at.z), "along": Vector2(cos(turn), -sin(turn))})


func _shield(s: Dictionary) -> void:
	var at := lv.ground(s.at)
	var foot := SliceCarver.new()
	foot.turned([[0.75, -0.3], [0.75, 0.2, "petals", 1.0], [0.3, 0.45], [0.24, 1.0], [0.4, 1.1], [0.0, 1.12]], 12)
	_made(foot, _stone, at)
	var n := Node3D.new()
	add_child(n)
	n.position = at + Vector3(0, 2.1, 0)
	var c := SliceCarver.new()
	c.turned([[0.0, -0.10], [1.0, -0.06], [1.28, 0.06, "beads", 1.0], [1.28, 0.14], [1.1, 0.12, "petals", 1.0], [0.3, 0.02], [0.0, 0.10]], 24)
	var m := _made(c, _bronze, Vector3.ZERO, n)
	m.rotation.x = PI / 2 # its bright side looks along +z of the node
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.5, 0.5), 0.0, at.y - 0.3, at.y + 3.2)
	shields[s.id] = {"d": s, "at": n.position, "node": n, "now": int(s.get("first", 0)), "lit": false, "calm": 0.0}
	n.rotation.y = _yaw(shields[s.id])


func _yaw(s: Dictionary) -> float:
	var to := _aim(s) - (s.at as Vector3)
	return atan2(to.x, to.z)


func _aim(s: Dictionary) -> Vector3:
	var a: Variant = s.d.aims[s.now]
	if a is Array:
		return lv.ground(a) + Vector3(0, 0.6, 0)
	return shields[a].at if shields.has(a) else forts[a].at + Vector3(0, forts[a].top + 1.4, -3.4)


func _water() -> void:
	var m := SliceWater.pool(1.0)
	m.scale = Vector3((lv.world.wide) * 1.0, 1, d.moat[1] - d.moat[0] + 3.0)
	m.position = Vector3(lv.world.x0 + lv.world.wide * 0.5, -1.4, (d.moat[0] + d.moat[1]) * 0.5)
	add_child(m)


func _great_bridge() -> void:
	_bridge = Node3D.new()
	add_child(_bridge)
	_bridge.position = Vector3(0, 0.05, d.gate)
	_bridge.set_meta("hangs", true)
	var long: float = d.gate - d.bank + 0.6
	var c := SliceCarver.new()
	for i in 8:
		c.box(Vector3(0, -0.35, -long * (i + 0.5) / 8.0), Vector3(7.6, 0.35, long / 8.0 - 0.06), "", false, true, true)
	for s in [-1.0, 1.0]:
		c.box(Vector3(s * 3.9, -0.45, -long * 0.5), Vector3(0.35, 0.65, long), "vine", false, true, true)
	_made(c, SliceOrnate.stone("wood", lv), Vector3.ZERO, _bridge)
	_bridge.rotation.x = -1.45
	_down = 0.0


func _bridge_down(at_once := false) -> void:
	if _solid:
		return
	_solid = true
	lv.world.add_box(Vector2(0, (d.gate + d.bank) * 0.5), Vector2(3.8, (d.gate - d.bank) * 0.5 + 0.4), 0.0, -0.4, 0.05)
	_down = 1.0
	_bridge.rotation.x = 0.0
	if not at_once:
		lv.ground_impact(Vector3(0, 0.1, d.bank), 2.4)
		lv.kick(0.9)
		lv.audio.play_at("slam", Vector3(0, 0, d.bank), 6.0, 0.4)


## Laghu's signs: a pole beside him for each colour.
func _cloth(col: Color, side: float) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = lv.ground([d.laghu[0] + side * 2.2, d.laghu[2]]) + Vector3(0, d.laghu[1], 0)
	SliceTask._rod(Vector3(0, -0.4, 0), Vector3(0, 6.4, 0), 0.07, SliceArsenal._mat(Color(0.35, 0.22, 0.12), 0.8), n)
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(3.2, 1.7)
	m.mesh = q
	var mat := SliceArsenal._mat(col, 0.9).duplicate() as StandardMaterial3D
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	m.position = Vector3(1.65, 1.2, 0)
	m.name = "Cloth"
	m.set_meta("hangs", true)
	n.add_child(m)
	return n


func _raise(n: Node3D, up: bool, dt: float) -> void:
	var m: Node3D = n.get_node("Cloth")
	m.position.y = move_toward(m.position.y, 5.5 if up else 1.2, dt * 5.0)
	m.rotation.y = 0.35 * sin(_clock * 3.1)


# ------------------------------------------------------------------ light
## The bastion whose turn it is; {} when all are taken.
func now() -> Dictionary:
	for b in d.bastions:
		if not _flag(b.id).on:
			return forts[b.id] if lv.story.holds(b.get("after", [])) else {}
	return {}


func _beam(from: Vector3, to: Vector3, wide: float, strong := 0.30) -> void:
	if _used >= _beams.size():
		var m := _new_beam()
		add_child(m)
		_beams.append(m)
	var b := _beams[_used]
	_used += 1
	b.visible = true
	(b.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.82, 0.45, strong * 0.5 * _dim)
	var way := to - from
	var y := way.normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	b.global_transform = Transform3D(Basis(x * wide, y * way.length(), x.cross(y) * wide), (from + to) * 0.5)


## The first beam is made when the first mirror turns: one is shown while the level loads (warm.gd).
func show_early(on: Node3D) -> void:
	var m := _new_beam()
	m.scale = Vector3.ONE * 0.1
	on.add_child(m)


func _new_beam() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 1.0
	c.bottom_radius = 0.75
	c.height = 1.0
	c.cap_top = false
	c.cap_bottom = false
	c.radial_segments = 16
	m.mesh = c
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.disable_fog = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.proximity_fade_enabled = true
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.set_meta("hangs", true)
	return m



## Which bastion has light in its eyes just now?
var _dim := 1.0


func _shine(f: Dictionary) -> bool:
	for s in shields.values():
		s.lit = false
	var face: Vector3 = f.at + Vector3(0, f.top + 2.3, -3.4) # over their heads: it never lies on the wall he climbs
	var h := lv.hero.position
	var near := smoothstep(14.0, 24.0, Vector2(h.x - f.at.x, h.z - f.at.z).length()) # and it pales when he is at the wall
	_dim = lerpf(0.15, 1.0, near)
	match f.d.light:
		"clouds":
			if fmod(_clock, _light(f) + _shade(f)) >= _light(f):
				return false
			var a := deg_to_rad(float(f.d.get("sun", 200)))
			_beam(face + Vector3(sin(a) * 60.0, 34.0, cos(a) * 60.0), face, 1.5, 0.22)
			return true
		"gate":
			var spot: Variant = d.spots[int(_clock / d.each) % d.spots.size()]
			var disc := Vector3(0, 17.5, d.gate + 1.0)
			if spot is Array: # here it only lies on the grass
				_beam(disc, lv.ground(spot), 1.1, 0.34)
				return false
			var on_: Dictionary = shields[spot]
			_beam(disc, on_.at, 1.1, 0.34)
			return _hand_on(on_, f, 0)
		"low":
			var s: Dictionary = shields[f.d.from]
			var a := deg_to_rad(float(f.d.get("sun", 200)))
			_beam(s.at + Vector3(sin(a) * 60.0, 16.0, cos(a) * 60.0), s.at, 1.1, 0.30)
			return _hand_on(s, f, 0)
	return false


func _light(f: Dictionary) -> float:
	return float(f.d.get("light_secs", LIGHT))


func _shade(f: Dictionary) -> float:
	return float(f.d.get("shade_secs", SHADE))


## Seconds until the clouds let the sun through, 0 while it shines.
func _wait(f: Dictionary) -> float:
	var t := fmod(_clock, _light(f) + _shade(f))
	return 0.0 if t < _light(f) else _light(f) + _shade(f) - t


func _hand_on(s: Dictionary, f: Dictionary, deep: int) -> bool:
	s.lit = true
	_beam(s.at, _aim(s), 1.0, 0.42)
	var a: Variant = s.d.aims[s.now]
	if a is String and a == f.id:
		return true
	if a is String and shields.has(a) and deep < 4 and not shields[a].lit:
		return _hand_on(shields[a], f, deep + 1)
	return false


func turn_shield(id_: String) -> void:
	var s: Dictionary = shields[id_]
	s.now = (s.now + 1) % s.d.aims.size()
	s.calm = 0.5
	lv.audio.play_at("bell", s.at, -2.0, 1.6)


# ------------------------------------------------------------------ play
func hidden(p: Vector3, f: Dictionary) -> bool:
	var a := Vector2(p.x, p.z)
	var b := Vector2(f.at.x, f.at.z)
	for c in _covers:
		var hit: Variant = Geometry2D.segment_intersects_segment(a, b, c.at - c.along * 2.3, c.at + c.along * 2.3)
		if hit != null and a.distance_to(hit) < 4.5:
			return true
	return false


func up_there(f: Dictionary) -> bool:
	var h := lv.hero.position
	return h.y > f.at.y + f.top - 0.6 and Vector2(h.x - f.at.x, h.z - f.at.z).length() < APO + 0.6


func sees(f: Dictionary) -> bool:
	return f.blind <= 0.0 and not f.manned and not _flag(f.id).on


func tick(dt: float) -> void:
	_clock += dt
	_used = 0
	var cur := now()
	var bright: bool = not cur.is_empty() and _shine(cur)
	for i in range(_used, _beams.size()):
		_beams[i].visible = false
	for s in shields.values():
		s.calm -= dt
		s.node.rotation.y = lerp_angle(s.node.rotation.y, _yaw(s), clampf(dt * 7.0, 0, 1))
	if not cur.is_empty():
		if bright and cur.blind <= 0.0:
			_say("white", "Laghu lifts the white cloth: they are blinded!")
		cur.blind = 0.6 if bright else cur.blind - dt
	_white.visible = not forts.is_empty() and lv.story.holds(d.bastions[0].after)
	_red.visible = _white.visible
	_raise(_white, bright, dt)
	_raise(_red, _down > 0.0 or lv.demons.any(func(m): return is_instance_valid(m) and not m.dead and m.group == "sally"), dt)
	for f in forts.values():
		_tick_fort(f, dt)
	if not cur.is_empty():
		_lead(cur)
	if not _solid and lv.story.holds(d.falls) and not d.falls.is_empty():
		_down = minf(_down + dt * (0.25 + _down * 1.6), 1.0)
		_bridge.rotation.x = -1.45 * (1.0 - _down)
		if _down >= 1.0:
			_bridge_down()
	var h := lv.hero.position
	if h.y < -1.6 and h.z > d.moat[0] - 1.0 and h.z < d.moat[1] + 1.0:
		SliceFx.splash(lv, h, 1.5)
		lv.hero.position = lv.ground([clampf(h.x, -50.0, 50.0), d.moat[0] - 4.0]) + Vector3(0, 0.1, 0)
		lv.hero.mover.place(lv.hero.position)
		lv.hero.vel = Vector3.ZERO
		_say("moat", "The walls of the moat are polished smooth. There is no way out on the far side")


# ------------------------------------------------------------------ leading him
var _to := Vector3.INF ## where the sign of the goal is now

const FIRST := ["Hide behind the broken wall", "Wait until the sun blinds the archers", "Run to the vines on the tower", "Climb up", "Defeat the guards", "Break the winch"]
const SECOND := ["Strike the bronze shield until its light points at the archers", "Wait until the light blinds them", "Run and climb the vines", "Break the winch"]
const THIRD := ["Hand the light on from shield to shield", "Climb the tower and break the winch"]


## The goal's sign follows (flag.gd).
func leads(id_: String) -> Vector3:
	return _to if not now().is_empty() and now().id == id_ else Vector3.INF


## The first bastion takes him by the hand, the second names the one new thing, the third only the first line of it.
func _lead(f: Dictionary) -> void:
	var h := lv.hero
	var g := lv.guide
	var top: Vector3 = f.at + Vector3(0, f.top + 1.2, 0)
	var foes: bool = f.fight.any(func(m): return is_instance_valid(m) and not m.dead)
	var high: bool = up_there(f)
	var climbs: bool = not high and h.position.y > f.at.y + 0.9 and Vector2(h.position.x - f.at.x, h.position.z - f.at.z).length() < BASE + 2.5
	var blind: bool = f.blind > 0.0
	var help := int(f.d.get("help", 1))
	var gap := Vector2(h.position.x - f.at.x, h.position.z - f.at.z).length()
	var foot := climb_at(f)
	var by_vines: bool = not high and Vector2(h.position.x - foot.x, h.position.z - foot.z).length() < 1.5
	_to = top
	if high or f.manned:
		_to = top if high else climb_at(f)
		var last := {3: [FIRST, 4 if foes else 5], 2: [SECOND, 3], 1: [THIRD, 1]}
		if high:
			g.steps(last[help][0], last[help][1])
			if not foes and Vector2(h.position.x - f.at.x, h.position.z - f.at.z).length() < 2.9:
				g.press("s_attack", "Break the winch: %d more" % (4 - int(f.hits)))
			elif not foes:
				g.spot(f.at + Vector3(0, f.top, -1.7), 1.2, "Stand here")
				_to = f.at + Vector3(0, f.top + 0.3, -1.7)
		else:
			g.steps(FIRST if help == 3 else last[help][0], 3 if help == 3 else last[help][1])
			_up_the_vines(f, by_vines)
		return
	if gap > 60.0 and help == 3: # with shields the sign shows the next one, however far
		return
	if climbs:
		g.steps(FIRST if help == 3 else SECOND if help == 2 else THIRD, 3 if help == 3 else 2 if help == 2 else 1)
		lv.tip = "[move]  Keep walking up"
		return
	if help == 3:
		var safe := hidden(h.position, f)
		var close := gap < BASE + 3.2
		if by_vines:
			g.steps(FIRST, 3)
			_up_the_vines(f, true)
		elif blind and (safe or gap < SEES) and (_left(f) > 2.6 or _running) or close:
			_running = true
			g.steps(FIRST, 2)
			g.spot(climb_at(f), 1.2, "Climb here")
			_to = climb_at(f)
			lv.tip = "They are blinded. Run!   %d" % ceili(_left(f)) if blind else "Up the vines, quickly!"
		else:
			_running = false
			var c := _shelter(f)
			_to = c
			g.steps(FIRST, 1 if safe else 0)
			if safe:
				lv.tip = "Here they cannot see you. Wait for the sun   %d" % ceili(_wait(f)) if not blind else "Wait for the next light"
			else:
				g.spot(c, 1.3, "Hide here")
		return
	# with shields
	var mine: Array = shields.values().filter(func(s): return s.d.of == f.id)
	var right := mine.filter(func(s): return s.d.aims[s.now] is String)
	if blind or right.size() == mine.size():
		g.steps(SECOND if help == 2 else THIRD, (2 if blind else 1) if help == 2 else 1)
		if help == 2 and not blind:
			lv.tip = "The light comes back to the shield. Get ready to run"
		_to = foot
		if blind or by_vines:
			if help == 2 and blind:
				lv.tip = "They are blinded. Run!"
			if help == 2 or by_vines:
				_up_the_vines(f, by_vines)
		return
	var next: Dictionary = {}
	for s in mine:
		if not s in right and (next.is_empty() or h.position.distance_to(s.at) < h.position.distance_to(next.at)):
			next = s
	_to = next.at + Vector3(0, 1.4, 0)
	var by: bool = h.position.distance_to(next.at - Vector3(0, 2.0, 0)) < 2.8
	g.steps(SECOND if help == 2 else THIRD, 0)
	if by:
		g.press("s_attack", "Turn the shield")


## The marked place at the foot of the vines, and once he stands there what to do with them.
func _up_the_vines(f: Dictionary, there: bool) -> void:
	lv.guide.spot(climb_at(f), 1.2, "Climb here")
	_to = climb_at(f)
	if there:
		_to = f.at + Vector3(0, f.top + 1.2, 0)
		lv.tip = "[move]  Walk into the vines and keep walking up"


var _running := false


## Seconds of light that are left.
func _left(f: Dictionary) -> float:
	return maxf(0.0, _light(f) - fmod(_clock, _light(f) + _shade(f)))


## The nearest place behind a broken wall, on the side away from the archers.
func _shelter(f: Dictionary) -> Vector3:
	var best := Vector3.INF
	for c in _covers:
		var to: Vector2 = c.at - Vector2(f.at.x, f.at.z)
		if to.length() > SEES + 3.0 or to.length() < 9.0:
			continue
		var p: Vector2 = c.at + to.normalized() * 1.6
		var q := lv.ground([p.x, p.y])
		if best == Vector3.INF or lv.hero.position.distance_to(q) < lv.hero.position.distance_to(best):
			best = q
	return best if best != Vector3.INF else climb_at(f)


func _say(key: String, words: String) -> void:
	if _clock - float(_told.get(key, -99.0)) > 40.0:
		_told[key] = _clock
		lv.hud.toast(words, true)


func _tick_fort(f: Dictionary, dt: float) -> void:
	if _flag(f.id).on:
		return
	var h := lv.hero
	var blind: bool = f.blind > 0.0
	var eyes := h.position + Vector3(0, 1.2, 0)
	for n: SliceVanara in f.men:
		var to: Vector3 = (h.position - n.position) * Vector3(1, 0, 1)
		if not blind and to.length() < SEES + 12.0:
			n.rotation.y = lerp_angle(n.rotation.y, atan2(to.x, to.z), clampf(dt * 5.0, 0, 1))
			n.eyes.at = eyes
		if blind: # a hand before the eyes
			var b := n.global_transform
			SliceLimbs.on(n.skel).aim("hand.R", b * Vector3(-0.06, n.eyes_high() if n.has_method("eyes_high") else 1.72, 0.26), 1.0)
	if f.manned:
		if not up_there(f) and h.position.y < f.at.y + 1.0 and not f.fight.any(func(m): return is_instance_valid(m) and not m.dead):
			lv.tip = "Climb up again and break the winch"
		return
	if up_there(f):
		_to_arms(f)
		return
	_climbing(f, dt)
	var gap := Vector2(h.position.x - f.at.x, h.position.z - f.at.z).length()
	var open := gap < SEES and gap > BASE + 1.4 and not hidden(h.position, f) and not h.dead
	f.seen = f.seen + dt if open and not blind else 0.0
	if f.seen > 0.0 and gap < BASE + 4.0 and f.seen > 0.25: # so close under their eyes nobody stands
		h.take_hit(6.0, f.at)
		h.knock((h.position - f.at) * Vector3(1, 0, 1) / gap * 15.0 + Vector3(0, 3.0, 0))
		f.seen = -0.6
		_say("back", "They see you. Wait until the light is in their eyes")
	f.shot -= dt
	if f.shot > 0.0 or not open:
		return
	if not blind and f.seen < 0.7:
		return
	f.shot = 2.2 if not blind else 2.8
	for i in f.men.size():
		var n: SliceVanara = f.men[i]
		var from := n.position + Vector3(0, 1.5, 0)
		var at := eyes + h.vel * Vector3(1, 0, 1) * 0.35 + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.8, 0.8))
		if blind:
			at += Vector3(randf_range(3.0, 6.0) * (1 if i % 2 else -1), 0, randf_range(-3.0, 3.0))
		at.y = maxf(at.y, lv.height_at(at.x, at.z) + 0.4)
		n.play_action("Bow_Loose", 1.0, 0.05)
		lv.loose_arrow(from + (at - from).normalized() * 1.2, at, 8.0)
	lv.audio.play_at("swing1", f.at + Vector3(0, f.top, 0), 0.0, 1.5)


## On his way up: a guard waits on every ledge, and from above they let stones fall, now left and now right of the vines' middle.
func _climbing(f: Dictionary, dt: float) -> void:
	var h := lv.hero
	var up: float = h.position.y - f.at.y
	if Vector2(h.position.x - f.at.x, h.position.z - f.at.z).length() > BASE + 1.6 or up < 1.0:
		return
	var ledge := int((up + 0.4) / f.tall)
	var how: String = f.d.get("climb", "both") # "guards" on the ledges, "stones" from above, or both
	if how != "stones" and ledge > f.ledge and h.mover.grounded():
		f.ledge = ledge
		var a := TAU * UP_AT / 8.0 + 0.62
		var r: float = BASE - STEP * ledge + STEP * 0.5
		var m: SliceDemon = lv._spawn(SlicePlan.rakshasa("warrior" if ledge == 1 else "scout"), f.at, "fort", true)
		m.position = f.at + Vector3(sin(a) * r, ledge * f.tall, cos(a) * r)
		m.home = m.position
		f.fight.append(m)
	for m in f.fight:
		if is_instance_valid(m) and not m.dead and not f.manned and m.position.y < f.at.y + f.ledge * f.tall - 1.5: # he has gone over the edge
			m.die(Vector3.ZERO)
	f.stone = float(f.get("stone", 1.5)) - dt
	if how == "guards" or f.stone > 0.0 or h.mover.grounded():
		return
	f.stone = 2.6
	var side := Vector3(cos(TAU * UP_AT / 8.0), 0, -sin(TAU * UP_AT / 8.0))
	var out := Vector3(sin(TAU * UP_AT / 8.0), 0, cos(TAU * UP_AT / 8.0))
	f.left = not f.get("left", false)
	var x := h.position + side * (0.9 if f.left else -0.9) + out * 0.5
	_stone_down(x + Vector3(0, minf(9.0, f.top - up + 1.0), 0), x.y)


## A block of the parapet comes down past him, or on him: dust runs ahead of it.
func _stone_down(from: Vector3, his: float) -> void:
	var m := MeshInstance3D.new()
	m.mesh = SliceBoulders.models()[randi() % 3]
	m.material_override = _stone
	m.scale = Vector3.ONE * 0.42
	m.set_meta("hangs", true)
	add_child(m)
	m.position = from
	SliceFx.burst(lv, from, "dust", Vector3.DOWN, 1.0)
	lv.audio.play_at("notice", from, -6.0, 0.6)
	var t := create_tween()
	t.tween_interval(0.55)
	t.tween_property(m, "position:y", his + 0.9, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func():
		if Vector2(lv.hero.position.x - from.x, lv.hero.position.z - from.z).length() < 0.85 and absf(lv.hero.position.y - his) < 1.6:
			lv.hero.take_hit(7.0, from)
			lv.kick(0.3))
	t.tween_property(m, "position:y", from.y - 26.0, 0.7)
	t.tween_callback(m.queue_free)


func _to_arms(f: Dictionary) -> void:
	f.manned = true
	for m in f.fight: # whoever he left behind on a ledge is out of it
		if is_instance_valid(m) and not m.dead:
			m.die(Vector3.ZERO)
	f.fight = []
	var kinds: Array = f.d.get("men", ["archer", "archer", "captain"])
	for i in f.men.size():
		var at: Vector3 = f.men[i].position
		f.men[i].queue_free()
		var m: SliceDemon = lv._spawn(SlicePlan.rakshasa(kinds[i]), at, "fort", true)
		m.position = Vector3(at.x, f.at.y + f.top, f.at.z + 2.6 if absf(at.x - f.at.x) < 1.0 else at.z + 1.4)
		m.home = m.position
		f.fight.append(m)
	f.men = []


func struck(h: SliceHero, _c: Dictionary) -> void:
	for s: String in shields:
		var q: Dictionary = shields[s]
		if q.calm <= 0.0 and h.position.distance_to(q.at - Vector3(0, 2.0, 0)) < 2.8:
			turn_shield(s)
			return
	for f in forts.values():
		if f.manned and not _flag(f.id).on and up_there(f) and Vector2(h.position.x - f.at.x, h.position.z - f.at.z).length() < 2.9:
			f.hits += 1
			lv.audio.play_at("bell", f.at + Vector3(0, f.top, 0), 2.0, 0.8)
			SliceFx.burst(lv, f.at + Vector3(0, f.top + 1.0, 0), "sparks", Vector3.UP, 1.0)
			f.drum.rotation.x += 0.5
			if f.hits >= 4:
				_broken(f)


func _broken(f: Dictionary, quiet := false) -> void:
	f.chain.visible = false
	f.drum.position = Vector3(0.3, 0.55, 1.0)
	f.drum.rotation = Vector3(0, 0.6, PI / 2)
	if quiet:
		return
	lv.audio.play_at("slam", f.at + Vector3(0, f.top, 0), 4.0, 0.6)
	lv.kick(0.6)
	SliceBits.of(lv).throw("shard", 30, f.at + Vector3(0, f.top + 1.0, 0), {"spread": 90.0, "speed": [3.0, 8.0], "fall": 14.0, "life": [0.8, 1.4], "size": [0.08, 0.3], "spin": 3.0, "colours": [Color(0.6, 0.4, 0.15), Color(0.3, 0.2, 0.1)]})
	_flag(f.id).finish()
	for x in lv.extras:
		if x is SliceHost:
			x.rejoice()


func again() -> void:
	for f in forts.values():
		for m in f.fight:
			if is_instance_valid(m):
				lv.demons.erase(m)
				m.queue_free()
		f.fight = []
		f.manned = false
		f.hits = 0
		f.seen = 0.0
		f.ledge = 0
		_man(f)


func memory() -> Dictionary:
	return {"on": on, "turned": shields.keys().map(func(k): return [k, shields[k].now])}


func recall(m: Dictionary) -> void:
	super(m)
	for q in m.get("turned", []):
		if shields.has(q[0]):
			shields[q[0]].now = int(q[1])
	for f in forts.values():
		if _flag(f.id).on:
			_broken(f, true)
			_man(f)
	if not d.falls.is_empty() and lv.story.holds(d.falls):
		_bridge_down(true)


## Who falls into the moat is put back on its bank (for tools/check.sh shut).
func swallows(p: Vector3) -> bool:
	return p.y < -1.6 and p.z > d.moat[0] - 1.0 and p.z < d.moat[1] + 1.0


func rock_holds(p: Vector3) -> int:
	return -1 if p.z > d.moat[0] - 1.0 and p.z < d.moat[1] + 5.0 else 0


func sign_at() -> Vector3:
	var f := now()
	return f.at + Vector3(0, f.top + 3.0, 0) if not f.is_empty() else Vector3(0, 3, d.bank)


## How a careful player does it (tests): turns what must be turned, waits for the light, runs, climbs, breaks the winch.
func robot(w: Object, m: SliceTask) -> bool:
	var f := now()
	if f.is_empty() or m.d.type != "solve" or not m.id in _flag(f.id).d.opens:
		return false
	for s: String in shields:
		var q: Dictionary = shields[s]
		if q.d.of != f.id:
			continue
		for i in 40:
			var a: Variant = q.d.aims[q.now]
			if a is String and (a == f.id or shields.has(a)):
				break
			await w._go(q.at * Vector3(1, 0, 1) + Vector3(0, 0, -1.7), 0.7)
			w._stop()
			lv.hero.facing = 0.0
			await w._press("s_attack")
			await w.t._frames(45)
	var foot := climb_at(f)
	for tries in 8:
		for i in 200: # the beginning of the light, not its end
			if f.blind <= 0.0 or f.d.light == "low":
				break
			await w.t._frames(10)
		for i in 1200:
			if f.blind > 0.0:
				break
			await w.t._frames(3)
		await w._go(foot, 1.0)
		w._stop()
		if Vector2(lv.hero.position.x - f.at.x, lv.hero.position.z - f.at.z).length() < BASE + 2.2:
			break
	for i in 900: # up the vines with the real buttons
		if up_there(f):
			break
		w._steer(f.at)
		await w.t._frames(2)
	w._stop()
	w.t._check(up_there(f), "%s: he climbs the vines to its top (he is at %s)" % [f.id, lv.hero.position.snappedf(0.1)])
	if not up_there(f):
		lv.hero.position = f.at + Vector3(-1.5, f.top + 0.1, -2.4)
		lv.hero.mover.place(lv.hero.position)
	await w.t._frames(20)
	w._slay()
	for i in 14:
		if _flag(f.id).on:
			break
		lv.hero.position = f.at + Vector3(0, f.top + 0.05, -1.7)
		lv.hero.facing = 0.0
		await w._press("s_attack")
		await w.t._frames(30)
		w._slay()
	lv.hero.position = lv.ground([f.at.x, f.at.z - BASE - 2.0])
	lv.hero.mover.place(lv.hero.position)
	return true

extends SliceExtra
## The last water of the dead forest, in a carved tank. When "when" holds, a blow breaks its wall: the water runs out, and
## the cursed earth has drunk it in one breath.  "half": half its width

var _water: MeshInstance3D
var _t := -1.0
var _slabs: Array = [] ## the broken front: [node, the way it falls]
const DEEP := 1.05


func first() -> Dictionary:
	return {"when": [], "half": 3.0, "yaw": 45.0}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < float(d.half) + 2.0


func begin() -> void:
	var h: float = d.half
	var at := lv.ground(d.at)
	var root := Node3D.new()
	lv.add_child(root)
	root.position = at
	root.rotation.y = deg_to_rad(d.yaw)
	var line := [[0.0, -0.8], [0.0, 0.12], [-0.05, 0.16], [-0.05, 0.62, "figures"], [0.0, 0.66], [0.09, 0.82, "petals"], [0.09, 1.10, "vine"]]
	for s in 4: # four walls; the one towards the camera is the one that breaks, in three pieces
		var turn := Basis(Vector3.UP, s * PI * 0.5)
		for k in 3 if s == 0 else 1:
			var wide := h / 3.0 if s == 0 else h
			var c := SliceCarver.new()
			c.ring(line, wide - (0.01 if s == 0 else 0.0), 0.26, Vector3.ZERO)
			c.slab(Vector3(0, 1.10, 0), wide + 0.09, 0.35)
			var n := MeshInstance3D.new()
			n.mesh = c.mesh()
			n.material_override = SliceRiverStairs.dry("granite", lv)
			n.set_meta("dressed", true)
			root.add_child(n)
			n.basis = turn
			n.position = turn * Vector3((k - 1) * h * 2.0 / 3.0 if s == 0 else 0.0, 0, -h)
			if s == 0:
				_slabs.append(n)
		var mid := root.transform * (turn * Vector3(0, 0, -h))
		lv.world.add_box(Vector2(mid.x, mid.z), Vector2(h + 0.1, 0.35), root.rotation.y + s * PI * 0.5, at.y - 1.0, at.y + 1.10)
	for s in 4: # a lamp niche on every corner
		var c := SliceCarver.new()
		SliceOrnate.pillar(c, Vector3.ZERO, 1.7, 0.27)
		SliceOrnate.kalasha(c, Vector3(0, 1.7, 0), 0.6, 0.0)
		var n := MeshInstance3D.new()
		n.mesh = c.mesh()
		n.material_override = SliceRiverStairs.dry("granite", lv)
		n.set_meta("dressed", true)
		root.add_child(n)
		n.position = Basis(Vector3.UP, s * PI * 0.5) * Vector3(-h, 0, -h)
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(h * 2.0 - 0.3, h * 2.0 - 0.3)
	_water = MeshInstance3D.new()
	_water.mesh = sheet
	_water.material_override = SliceWater.mat("pool.gdshader", "spring")
	_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_water.set_meta("dressed", true)
	root.add_child(_water)
	_water.position.y = 0.86


func tick(dt: float) -> void:
	if _t < 0.0:
		if on or not lv.story.holds(d.when):
			return
		_t = 0.0
		var front: Vector3 = _slabs[1].global_position
		lv.audio.play_at("slam", front, 3.0, 0.7)
		lv.kick(0.4)
		lv.ground_impact(front, 1.0)
		SliceBits.of(lv).throw("drop", 60, front + Vector3(0, 0.6, 0), {"dir": -_slabs[1].global_basis.z, "spread": 40.0, "speed": [2.0, 6.0], "round": 1.2, "fall": 9.0, "life": [0.4, 0.9], "size": [0.03, 0.09], "colours": [Color(0.8, 0.91, 1.0)]})
		SliceLife.of(lv).wake(front - _slabs[1].global_basis.z * 2.2, 5.0, false, 0.8)
		return
	if _t < 3.0:
		_t += dt
		for i in 3:
			_slabs[i].rotation = Vector3(-smoothstep(0.0, 0.55 + 0.12 * i, _t) * 1.42, 0, 0) # it falls outwards, flat on the ground
			_slabs[i].position.y = -0.18 * smoothstep(0.3, 0.6, _t)
		_water.position.y = lerpf(0.86, 0.02, smoothstep(0.1, 2.0, _t))
		_water.visible = _t < 2.0
		if _t >= 3.0:
			finish()


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		_t = 3.0
		_water.visible = false
		for i in 3:
			_slabs[i].rotation.x = -1.42
			_slabs[i].position.y = -0.18

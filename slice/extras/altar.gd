extends SliceExtra
## An altar stained long ago. He washes it with the water he brought ("needs": facts); the water runs down a carved channel
## to the roots of the last tree and stops there. When that tree falls (`free_water()`), it runs out over the whole court,
## and ground that it wets carries him: carries(p), which stone_feet.gd asks.
## "at": the altar. "roots": [x, z] where the channel ends. "far": metres the water spreads. "says": his words when it is clean.

const POURS := 3.2
const RUNS := 2.6 ## metres a second

var washing := -1.0 ## seconds since he began, -1 not yet
var run := 0.0 ## how far the water has come along the channel
var spread := 0.0 ## 0 to 1: over the court
var free := false
var _stains: Array = []
var _water: MeshInstance3D
var _pool: MeshInstance3D
var _sheet: MeshInstance3D
var _pts: PackedVector3Array
var _long := 0.0
var _pour: CPUParticles3D


func first() -> Dictionary:
	return {"needs": [], "roots": [0, 0], "far": 15.0, "says": ""}


func keeps_clear(x: float, z: float) -> bool:
	var a := Vector2(d.at[0], d.at[1])
	var b := Vector2(d.roots[0], d.roots[1])
	var p := Vector2(x, z)
	return p.distance_to(a) < 4.0 or p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < 1.4


func begin() -> void:
	position = lv.ground(d.at)
	var to := lv.ground(d.roots) - position
	rotation.y = 0.0
	var c := SliceCarver.new()
	c.ring(SliceOrnate._foot(0.5, 0.45), 1.7, 1.2)
	c.slab(Vector3(0, 0.5, 0), 1.7 + 0.25, 1.2 + 0.25, true)
	c.ring([[0.18, 0.0], [0.18, 0.08], [0.0, 0.14, "petals"], [0.0, 0.52, "figures"], [0.05, 0.55], [0.05, 0.62, "beads"], [0.22, 0.68], [0.22, 0.80, "vine"], [0.1, 0.84]], 1.15, 0.72, Vector3(0, 0.5, 0))
	c.slab(Vector3(0, 1.34, 0), 1.25, 0.82)
	for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		SliceOrnate.kalasha(c, Vector3(q.x * 1.62, 0.5, q.y * 1.12), 0.5, 0.0)
	# the channel: two carved kerbs
	var way := Vector3(to.x, 0, to.z).normalized()
	var side := way.cross(Vector3.UP)
	_long = Vector2(to.x, to.z).length() - 1.0
	for s in [-1.0, 1.0]:
		c.at = Transform3D(Basis(side, Vector3.UP, -way), way * (1.7 + (_long - 1.7) * 0.5) + side * s * 0.52)
		c.ring([[0.03, -0.3], [0.03, 0.10], [0.0, 0.13, "vine"], [0.0, 0.2, "beads"]], 0.13, (_long - 1.7) * 0.5)
		c.slab(Vector3(0, 0.2, 0), 0.13, (_long - 1.7) * 0.5)
	c.at = Transform3D()
	var stone := MeshInstance3D.new()
	stone.mesh = c.mesh()
	stone.material_override = SliceOrnate.stone("granite", lv)
	add_child(stone)
	var at2 := Vector2(d.at[0], d.at[1])
	lv.world.add_box(at2, Vector2(1.9, 1.4), 0.0, position.y - 0.3, position.y + 0.5)
	lv.world.add_box(at2, Vector2(1.25, 0.82), 0.0, position.y, position.y + 1.34)
	for q in [[0.2, 0.1, 1.7], [-0.7, -0.6, 1.3], [0.9, -1.0, 1.4]]:
		var s := SliceFx.stain(self, position + Vector3(q[0], 1.2 if q[1] > 0 else 0.7, q[1]), q[2])
		s.size.y = 2.4
		s.modulate = Color(0.35, 0.06, 0.04, 0.95)
		_stains.append(s)
	_pts = PackedVector3Array()
	for i in 13:
		_pts.append(way * lerpf(1.2, _long, i / 12.0) + Vector3(0, 0.09, 0))
	_water = MeshInstance3D.new()
	_water.material_override = SliceWater.mat("stream.gdshader", "spring")
	_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_water.mesh = SliceWater.stream(_pts, 0.8, 0.0, 4) # not seen yet, but there: warm.gd prepares what is hidden
	_water.visible = false
	add_child(_water)
	_pool = SliceWater.pool(3.4)
	_pool.position = way * (_long + 0.7) + Vector3(0, 0.06, 0)
	_pool.visible = false
	add_child(_pool)
	_pour = CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = 0.05
	m.height = 0.1
	var wet := StandardMaterial3D.new()
	wet.albedo_color = Color(0.75, 0.93, 0.95, 0.8)
	wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material = wet
	_pour.mesh = m
	_pour.amount = 70
	_pour.lifetime = 0.5
	_pour.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_pour.emission_box_extents = Vector3(0.7, 0.05, 0.4)
	_pour.direction = Vector3.DOWN
	_pour.gravity = Vector3(0, -9, 0)
	_pour.position = Vector3(0, 2.3, 0)
	_pour.emitting = false
	add_child(_pour)
	_show_run()


func _show_run() -> void:
	_water.visible = run > 0.3
	if _water.visible:
		var some := PackedVector3Array()
		for i in _pts.size():
			some.append(_pts[0].lerp(_pts[-1], i / 12.0 * clampf(run / _long, 0.0, 1.0)))
		_water.mesh = SliceWater.stream(some, 0.8, 0.0, 4)
	_pool.visible = run >= _long
	for s in _stains:
		(s as Decal).albedo_mix = clampf(1.0 - washing / POURS, 0.0, 1.0) if washing > 0.0 else 1.0
		(s as Decal).visible = (s as Decal).albedo_mix > 0.01


## Does its water carry him here?
func carries(p: Vector3) -> bool:
	if spread > 0.0 and Vector2(p.x - d.roots[0], p.z - d.roots[1]).length() < spread * float(d.far):
		return true
	if run <= 0.0:
		return false
	var a := Vector2(d.at[0], d.at[1])
	var b := a + (Vector2(d.roots[0], d.roots[1]) - a).limit_length(run)
	return Vector2(p.x, p.z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), a, b)) < 1.0


## The tree that held it back has fallen.
func free_water(quiet := false) -> void:
	free = true
	if quiet:
		spread = 1.0
	if _sheet == null:
		_sheet = SliceWater.pool(1.0)
		_sheet.top_level = true
		add_child(_sheet)
		_sheet.global_position = lv.ground(d.roots) + Vector3(0, 0.05, 0)
	if not quiet:
		lv.audio.play_at("wind", _sheet.global_position, 4.0, 0.7)
		SliceFx.splash(lv, _sheet.global_position, 2.5)


func tick(dt: float) -> void:
	var h := lv.hero
	if washing < 0.0 and h.position.distance_to(position) < 3.6 and lv.story.holds(d.needs):
		lv.tip = "[s_interact]  Wash the altar"
		if Input.is_action_just_pressed("s_interact"):
			washing = 0.0
			lv.audio.play_at("wind", position, -4.0, 1.4)
	if washing >= 0.0 and not on:
		washing += dt
		_pour.emitting = washing < POURS - 0.5
		if washing > 1.0:
			run = minf(run + RUNS * dt, _long)
		_show_run()
		if run >= _long and washing > POURS + 1.0:
			if d.says != "":
				lv.hud.say("Angada", d.says, 4.0, h)
			finish()
	if free and spread < 1.0:
		spread = minf(1.0, spread + dt / 2.4)
	if _sheet:
		_sheet.scale = Vector3.ONE * maxf(spread, 0.02) * float(d.far) * 2.0
		_sheet.scale.y = 1.0


func again() -> void:
	if lv.story.holds(["!camp:boss"]):
		free = false
		spread = 0.0


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		washing = POURS
		run = _long
		_show_run()

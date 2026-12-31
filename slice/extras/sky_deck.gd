extends SliceExtra
## The flying chariot on its way home (The Lamps of Ayodhya, part 2): a deck 9 m wide and 14 m long that flies towards +z,
## and 60 m below it (before Kishkindha 38 m) the places of the whole game, very small, one after the other. The land's own height is the deck, so
## that everybody stands and walks as anywhere; its ground is hidden and nobody can get over the rail.
##   "stops": [{"at": metres along the way, "after": [facts], "opens": id of a "solve" step}]   it waits there, drifting, until the next one's facts hold
##   "sights": [{"at": metres, "who": a body of street_life, "name", "says", "secs", "x": how far to the left (+) it lies, "call": how he is called to the rail}]   heard when he looks down at that place
## The way (metres): Lanka 0, the bridge 150 to 900, the shore 940, the mountain of the leap 1150, Maya's hills 1400,
## the cave of the rains 1750, Rishyamukha 2020, Kishkindha 2250.

const DEEP := -60.0
const TOWN := Vector2(6.0, 2250.0)
const LOW := -38.0 ## before Kishkindha they come down, and see its towers from the side
const HALF := Vector2(4.5, 7.0)
const PACE := 13.0
const AHEAD := 92.0 ## what lies so far ahead is what one sees over the rail

var gone := 0.0 ## metres flown
var looks := false
var told := {}
var _world: Node3D
var _speed := PACE
var _stop := 0
var _t := 0.0
var _cam: Camera3D
var _leant := 0.0 ## how long he has been leaning over the rail
var _out := Vector3.FORWARD
var _life: SliceExtra
var _noise := FastNoiseLite.new()
var _rain: CPUParticles3D
var _white := _plain(Color.WHITE, true)


func first() -> Dictionary:
	return {"stops": [], "sights": []}


func keeps_clear(_x: float, _z: float) -> bool:
	return true


func no_trees(_x: float, _z: float) -> bool:
	return true


func no_grass(_x: float, _z: float) -> bool:
	return true


func begin() -> void:
	position = Vector3.ZERO
	for n in lv.get_children(): # the land lies far below now
		if n is GeometryInstance3D or n is SlicePond or n is SliceFar or n is SliceBoulders or n is SliceFlutter or n in [lv.meadow, lv.buildings]:
			n.visible = false
	for x in lv.extras:
		if x.has_method("_by_name"):
			_life = x
	_deck()
	_noise.seed = 11
	_noise.frequency = 0.012
	_world = Node3D.new()
	add_child(_world)
	_land()
	_places()
	_clouds()
	_cam = Camera3D.new()
	_cam.far = 1200.0
	_cam.fov = 50.0
	add_child(_cam)


# ------------------------------------------------------------------ the deck
func _deck() -> void:
	var c := SliceCarver.new()
	var w := HALF.x
	var l := HALF.y
	c.box(Vector3(0, -0.45, 0), Vector3(w * 2, 0.45, l * 2), "geese", false, true, true)
	c.box(Vector3(0, -0.95, 0), Vector3(w * 1.7, 0.5, l * 1.75), "petals", false, false, true)
	c.box(Vector3(0, -1.5, 0), Vector3(w * 1.2, 0.55, l * 1.35), "petals", false, false, true)
	for s in [-1.0, 1.0]:
		c.box(Vector3(s * (w - 0.12), 0.80, 0), Vector3(0.18, 0.12, l * 2), "beads", false, true, true)
		c.box(Vector3(0, 0.80, s * (l - 0.12)), Vector3(w * 2, 0.12, 0.18), "beads", false, true, true)
		for i in 15:
			c.box(Vector3(s * (w - 0.12), 0, -l + 0.5 + i * (l * 2 - 1) / 14), Vector3(0.11, 0.8, 0.11), "", false, true)
		for i in 10:
			c.box(Vector3(-w + 0.5 + i * (w * 2 - 1) / 9, 0, s * (l - 0.12)), Vector3(0.11, 0.8, 0.11), "", false, true)
		for z in [-1.0, 1.0]: # short posts with a jewel at the corners: nothing tall, nobody is hidden
			c.box(Vector3(s * (w - 0.16), 0, z * (l - 0.16)), Vector3(0.34, 1.05, 0.34), "", false, true)
			SliceOrnate.kalasha(c, Vector3(s * (w - 0.16), 1.05, z * (l - 0.16)), 0.45)
		var a := lv.world.add_box(Vector2(s * w, 0), Vector2(0.28, l), 0.0, -1.0, 6.0) # higher than any leap
		var b := lv.world.add_box(Vector2(0, s * l), Vector2(w, 0.28), 0.0, -1.0, 6.0)
		for o in [a, b]:
			if o:
				o.set("clear", true)
	var m := MeshInstance3D.new()
	m.mesh = c.mesh()
	m.material_override = SliceOrnate.stone("sandstone", null)
	add_child(m)
	# a carpet down the middle, so that one sees where the deck is while the world goes by
	var red := MeshInstance3D.new()
	var q := BoxMesh.new()
	q.size = Vector3(2.6, 0.02, 12.6)
	red.mesh = q
	red.position.y = 0.012
	red.material_override = _plain(Color(0.55, 0.09, 0.06))
	add_child(red)
	for x in [-1.22, 1.22]:
		var g := MeshInstance3D.new()
		var e := BoxMesh.new()
		e.size = Vector3(0.10, 0.024, 12.6)
		g.mesh = e
		g.position = Vector3(x, 0.014, 0)
		g.material_override = _plain(Color(0.92, 0.66, 0.20))
		add_child(g)


func _plain(c: Color, by_corner := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	m.vertex_color_use_as_albedo = by_corner
	m.vertex_color_is_srgb = true
	return m


# ------------------------------------------------------------------ the small world
func _shore(x: float) -> float:
	return 935.0 + 22.0 * sin(x * 0.021) + 9.0 * sin(x * 0.067 + 1.0)


func _river(z: float) -> float:
	return -46.0 + 34.0 * sin(z * 0.0065) + 12.0 * sin(z * 0.019)


## Metres over the plain; below 0 the sea.
func _high(x: float, z: float) -> float:
	if z < 90.0: # the end of Lanka
		return minf(9.0, (75.0 - z) * 0.35 + _noise.get_noise_2d(x * 2, z * 2) * 5.0)
	if z < _shore(x):
		return -2.0
	var h := 1.2 + minf(z - _shore(x), 60.0) / 60.0 * (1.5 + maxf(0.0, _noise.get_noise_2d(x, z) + 0.05) * 34.0)
	for q in [[70.0, 1150.0, 70.0, 34.0], [-90.0, 1400.0, 80.0, 24.0], [34.0, 1750.0, 60.0, 27.0], [-95.0, 2020.0, 60.0, 30.0], [-10.0, 2320.0, 60.0, 14.0]]:
		var k := maxf(0.0, 1.0 - Vector2(x - q[0], z - q[1]).length() / q[2])
		h = maxf(h, smoothstep(0.0, 1.0, k) * q[3] + 1.5)
	var off := Vector2(x, z).distance_to(TOWN)
	h = lerpf(h, 2.5 + SliceSmallCity.hill(off), 1.0 - smoothstep(38.0, 64.0, off))
	if z > 1500.0:
		h = lerpf(-1.4, h, smoothstep(4.0, 13.0, absf(x - _river(z))))
	return h


func _land() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := 7.0
	var under := func(x: float, z: float) -> float: # the city lays its own ground (small_city.gd)
		var h := _high(x, z)
		return h - 2.0 if h > 1.0 and Vector2(x, z).distance_to(TOWN) < SliceSmallCity.OUT - 1.0 else h
	for zi in range(-28, 414):
		for xi in range(-48, 48):
			var z := zi * step
			var x := xi * step
			var p := [Vector3(x, under.call(x, z), z), Vector3(x + step, under.call(x + step, z), z), Vector3(x + step, under.call(x + step, z + step), z + step), Vector3(x, under.call(x, z + step), z + step)]
			if p.all(func(v): return v.y < -1.9):
				continue
			for t in [[0, 1, 2], [0, 2, 3]]:
				var a: Vector3 = p[t[0]]
				var b: Vector3 = p[t[1]]
				var c: Vector3 = p[t[2]]
				var n := (c - a).cross(b - a).normalized()
				var mid := (a.y + b.y + c.y) / 3.0
				var col := Color(0.86, 0.76, 0.52) if mid < 1.6 else Color(0.25, 0.47, 0.16).lerp(Color(0.42, 0.56, 0.22), clampf(_noise.get_noise_2d(a.x * 3.0, a.z * 3.0) + 0.5, 0.0, 1.0))
				if n.y < 0.83 and mid > 5.0:
					col = Color(0.47, 0.42, 0.36)
				for v in [a, b, c]:
					st.set_color(col)
					st.set_normal(n)
					st.add_vertex(v)
	_put(st.commit(), _plain(Color.WHITE, true))
	var sea := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(1500, 4200)
	sea.mesh = q
	var m := _plain(Color(0.07, 0.36, 0.46))
	m.roughness = 0.75
	m.metallic_specular = 0.25
	sea.material_override = m
	sea.position = Vector3(0, 0, 1300)
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(sea)
	# crests on the water, all with one wind
	var crests: Array[Transform3D] = []
	var white: Array[Color] = []
	var w := RandomNumberGenerator.new()
	w.seed = 3
	for i in 5200:
		var x := w.randf_range(-360, 360)
		var z := w.randf_range(60, 960)
		if _high(x, z) > -1.9:
			continue
		var s := w.randf_range(1.2, 5.0)
		crests.append(Transform3D(Basis(Vector3.UP, 0.35 + w.randf_range(-0.12, 0.12)).scaled(Vector3(s, 0.05, w.randf_range(0.16, 0.4))), Vector3(x, 0.05, z)))
		white.append(Color(0.24, 0.52, 0.60).lerp(Color(0.72, 0.86, 0.88), pow(w.randf(), 2.0)))
	_many(BoxMesh.new(), crests, white)
	# the woods
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var woods: Array[Transform3D] = []
	var greens: Array[Color] = []
	for i in 34000:
		var x := r.randf_range(-330, 330)
		var z := r.randf_range(930, 2880)
		var h := _high(x, z)
		if h < 2.2 or _noise.get_noise_2d(x * 2.3 + 500, z * 2.3) < -0.12 or Vector2(x, z).distance_to(TOWN) < 49 or Vector2(x - 14, z - 990).length() < 26 or Vector2(x - 12, z - 1750).length() < 9:
			continue
		var s := r.randf_range(1.1, 2.7)
		woods.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(s, s * r.randf_range(0.8, 1.15), s)), Vector3(x, h + s * 0.35, z)))
		greens.append(Color(0.10, 0.30, 0.08).lerp(Color(0.30, 0.50, 0.12), r.randf()))
	var crown := SphereMesh.new()
	crown.radius = 0.8
	crown.height = 1.5
	crown.radial_segments = 5
	crown.rings = 2
	_many(crown, woods, greens)


func _put(mesh: Mesh, m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(n)
	return n


func _many(mesh: Mesh, at: Array[Transform3D], cols: Array[Color]) -> void:
	var parts := {} # stretch by stretch: what lies behind them or beyond the haze is not drawn
	for i in at.size():
		var k := int(at[i].origin.z / 200.0)
		if not parts.has(k):
			parts[k] = [[] as Array[Transform3D], [] as Array[Color]]
		parts[k][0].append(at[i])
		parts[k][1].append(cols[i])
	for k in parts:
		_stretch(mesh, parts[k][0], parts[k][1])


func _stretch(mesh: Mesh, at: Array[Transform3D], cols: Array[Color]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		mm.set_instance_color(i, cols[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = _white
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(n)


func _places() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var box := BoxMesh.new()
	var at: Array[Transform3D] = []
	var cols: Array[Color] = []
	var block := func(x: float, y: float, z: float, sx: float, sy: float, sz: float, c: Color, turn := 0.0):
		at.append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3(sx, sy, sz)), Vector3(x, y + sy * 0.5, z)))
		cols.append(c)
	# the bridge: stone beside stone, a little uneven, all the way over
	for i in 275:
		for k in 3:
			var g := r.randf_range(0.50, 0.72)
			block.call(-2.9 + k * 2.9 + 3.0 * sin(i * 0.021) + r.randf_range(-0.2, 0.2), -0.7, 72.0 + i * 3.2, 2.7, 1.5 + r.randf() * 0.35, 3.0, Color(g, g * 0.94, g * 0.84), r.randf_range(-0.07, 0.07))
	# Lanka: walls and golden towers
	for i in 60:
		var x := r.randf_range(-110, 110)
		var z := r.randf_range(-90, 48)
		var s := r.randf_range(4, 9)
		block.call(x, _high(x, z) - 1.0, z, s, r.randf_range(4, 14), s, Color(0.93, 0.70, 0.30) if i % 3 else Color(0.90, 0.86, 0.76), r.randf())
	for x in range(-120, 121, 8):
		block.call(x, _high(x, 52) - 1.0, 52, 8.2, 6.0, 2.0, Color(0.80, 0.62, 0.34))
	# the camp on the shore: huts in rows, black rings where the fires were
	for i in 70:
		var x := 14 + r.randf_range(-24, 24)
		var z := 992 + r.randf_range(-20, 20)
		if i < 46:
			block.call(x, _high(x, z), z, 1.5, 0.9, 2.1, Color(0.62, 0.47, 0.24), r.randf() * 3.0)
		else:
			block.call(x, _high(x, z), z, 1.0, 0.12, 1.0, Color(0.10, 0.09, 0.08), r.randf())
	# the cave of the rains: a dark mouth in the grey rock, a ledge before it
	block.call(12, _high(12, 1735), 1736, 11, 4.5, 9, Color(0.50, 0.46, 0.41), 0.2)
	block.call(12, _high(12, 1735) + 0.2, 1731.2, 4.4, 3.0, 1.2, Color(0.05, 0.045, 0.05), 0.2)
	_many(box, at, cols)
	SliceSmallCity.build(_world, TOWN, _high, _river)


## Puffs that drift between the deck and the land; over the cave one that rains.
func _clouds() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 21
	for i in 54:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		var s := r.randf_range(22, 60)
		q.size = Vector2(s, s * 0.55)
		m.mesh = q
		m.position = Vector3(r.randf_range(26, 190) * (1 if i % 2 else -1), r.randf_range(8, 34), 60 + i * 50)
		m.material_override = _puff(Color(1, 1, 1, 0.34))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(m)
		if m.position.z > 2080.0 and m.position.z < 2420.0: # they come down there, and look between them
			m.position = Vector3(m.position.x + 45.0 * signf(m.position.x), r.randf_range(5, 13), m.position.z)
	# the mist of the morning round the foot of the city's hill, on the river and in the valleys behind
	for q in [[-52, 2212, 46], [-40, 2262, 40], [-46, 2305, 52], [58, 2226, 44], [62, 2275, 50], [34, 2312, 56], [-8, 2318, 54], [96, 2330, 80], [-104, 2345, 84], [10, 2380, 90], [130, 2400, 100], [-150, 2420, 110], [-60, 2440, 100], [70, 2470, 110]]:
		var m := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(q[2], q[2] * 0.30)
		m.mesh = quad
		m.position = Vector3(q[0], maxf(_high(q[0], q[1]), 0.0) + q[2] * 0.06, q[1])
		var air := _puff(Color(1.0, 0.95, 0.86, 0.46))
		air.proximity_fade_enabled = true
		air.proximity_fade_distance = 7.0
		m.material_override = air
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(m)
	for i in 7:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(34, 17)
		m.mesh = q
		m.position = Vector3(44 + r.randf_range(-22, 22), 38 + r.randf_range(-3, 3), 1768 + r.randf_range(-16, 16))
		m.material_override = _puff(Color(0.42, 0.45, 0.52, 0.5))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(m)
	_rain = CPUParticles3D.new()
	_rain.amount = 260
	_rain.lifetime = 1.3
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.emission_box_extents = Vector3(24, 1, 18)
	_rain.direction = Vector3.DOWN
	_rain.spread = 1.0
	_rain.initial_velocity_min = 26
	_rain.initial_velocity_max = 30
	_rain.gravity = Vector3.ZERO
	var drop := BoxMesh.new()
	drop.size = Vector3(0.08, 2.2, 0.08)
	_rain.mesh = drop
	var wet := _plain(Color(0.75, 0.82, 0.92, 0.4))
	wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_rain.material_override = wet
	_rain.position = Vector3(44, 37, 1768)
	_rain.emitting = false
	_world.add_child(_rain)


func _puff(c: Color) -> StandardMaterial3D:
	var m := SliceFx.billboard_mat(SliceFx.soft_dot(), false, c)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	return m


# ------------------------------------------------------------------ the flight
func _process(dt: float) -> void:
	if _world == null:
		return
	_t += dt
	var stops: Array = d.stops
	while _stop < stops.size() - 1 and lv.story.holds(stops[_stop + 1].after) and gone >= float(stops[_stop].at) - 1.0:
		_stop += 1
	if not stops.is_empty() and gone < float(stops[_stop].at) - 60.0 and stops[_stop].has("opens") and lv.story.holds(["done:" + str(stops[_stop].opens)]):
		gone = float(stops[_stop].at) - 14.0 # he comes back to a later part of the flight: they are there already
	var left := (float(stops[_stop].at) - gone) if not stops.is_empty() else 0.0
	var want := clampf(left * 0.45, 0.5, PACE * (0.6 if looks else 1.0)) if left > -30.0 else 0.0 # at a stop it only drifts
	_speed = move_toward(_speed, want, 5.0 * dt)
	gone += _speed * dt
	_world.position = Vector3(0, deep() + sin(_t * 0.21) * 1.2, -gone)
	_rain.emitting = absf(1768.0 - gone) < 330.0
	if looks:
		_aim(dt)


## How far below the deck the land lies here.
func deep() -> float:
	return lerpf(DEEP, LOW, smoothstep(2030.0, 2150.0, gone))


func tick(_dt: float) -> void:
	var h := lv.hero
	if looks:
		_sights()
		lv.tip = "[s_interact]  Look up again"
		if Input.is_action_just_pressed("s_interact") or Input.get_vector("s_left", "s_right", "s_up", "s_down").length() > 0.4:
			_look(false)
		return
	_calls()
	if not h.input_enabled or lv.tip != "" or h.action != "" or not at_rail(h.position):
		return
	lv.tip = "[s_interact]  Look down"
	if Input.is_action_just_pressed("s_interact"):
		_look(true)


## Each stop is a part of its own: over that place the step it opens is done.
func parts() -> Array:
	return d.stops.filter(func(q): return q.has("opens")).map(func(q): return {"id": "stop_" + str(q.opens), "opens": [q.opens]})


func has_done(part: String) -> bool:
	for q in d.stops:
		if part == "stop_" + str(q.get("opens", "")):
			return gone > float(q.at) - 14.0 and lv.story.holds(q.after)
	return super(part)


func at_rail(p: Vector3) -> bool:
	return absf(p.x) > HALF.x - 1.35 or absf(p.z) > HALF.y - 1.35


func _look(yes: bool) -> void:
	var h := lv.hero
	looks = yes
	h.input_enabled = not yes
	h.mover.vel = Vector3.ZERO
	if yes:
		_out = Vector3(signf(h.position.x), 0, 0) if HALF.x - absf(h.position.x) < HALF.y - absf(h.position.z) else Vector3(0, 0, signf(h.position.z))
		h.facing = atan2(_out.x, _out.z)
		_cam.global_position = lv.cam.global_position
		_cam.global_basis = lv.cam.global_basis
		_cam.make_current()
		_leant = 0.0
	else:
		lv.cam.make_current()
		lv.snap_camera()


## Out over the rail and down; what lies ahead comes into the picture first.
func _aim(dt: float) -> void:
	_leant += dt
	var from := lv.hero.position + _out * 1.9 + Vector3.UP * 2.0
	var at := lv.hero.position + _out * 34.0 + Vector3(0, deep(), 40.0 if _out.z == 0.0 else 26.0 * _out.z)
	var want := Transform3D(Basis(), from).looking_at(at)
	_cam.global_transform = _cam.global_transform.interpolate_with(want, 1.0 - exp(-2.0 * smoothstep(0.0, 1.3, _leant) * dt)) # it sets out gently


func _sights() -> void:
	if lv.hud.speaking():
		return
	for q in d.sights:
		var far: float = float(q.at) - gone
		if not told.has(q.says) and far > -35.0 and far < 150.0 and _side(q):
			told[q.says] = true
			lv.hud.say(q.name, q.says, q.get("secs", 4.5), _life._by_name(q.who) if _life else null)
			return


## Does it lie on the side to which he looks? What lies nearly below is seen from everywhere.
func _side(q: Dictionary) -> bool:
	var x: float = q.get("x", 0.0)
	return absf(x) < 30.0 or _out.z != 0.0 or signf(x) == _out.x


## A place comes nearer, and he looks elsewhere: whoever knows it calls him to the rail.
func _calls() -> void:
	if lv.hud.speaking() or lv.in_scene():
		return
	for q in d.sights:
		var far: float = float(q.at) - gone
		if q.has("call") and not told.has(q.call) and not told.has(q.says) and far < 170.0 and far > 40.0:
			told[q.call] = true
			lv.hud.say(q.name, q.call, 3.4, _life._by_name(q.who) if _life else null)
			return


## The step that waits for the next place says so; for the robot: what is left.
func tell() -> String:
	return "%.0f m, stop %d, %d sights" % [gone, _stop, told.size()]


func memory() -> Dictionary:
	return {"on": on, "gone": gone, "stop": _stop, "told": told.keys()}


func recall(m: Dictionary) -> void:
	super(m)
	gone = m.get("gone", 0.0)
	_stop = int(m.get("stop", 0))
	for k in m.get("told", []):
		told[k] = true

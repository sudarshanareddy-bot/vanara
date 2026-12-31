extends SliceExtra
## Water in stone channels and basins, and the lightning that runs through it. The rule, and there is only one: lightning
## goes wherever the water goes. All that hangs together is struck, with everybody and all bronze in it; but where the
## water runs off to the river, the lightning runs off with it.
##   "runs":    [{"id", "way": [[x, z], ...], "wide", "y": height of the floor beside it, "from": "" (a spring that always
##              runs) or the id of a run or basin, "when": {wheel: state}, "sinks": true (it ends in the river)}]
##   "basins":  [{"id", "at", "half": [w, l], "y": its floor, "high": metres of water, "secs", "from": [run ids], "when"
##              (without it: it only holds `low` metres), "low", "sinks_when": {wheel: state}}]
##   "wheels":  [{"id", "at", "yaw", "state": 0, "says"}]   turned by hand, two positions
##   "carts":   [{"id", "way", "stops", "start"}]         a trough on wheels in a sunken track that closes a gap (water_cart.gd); "when" asks at which stop it stands
##   "pillars": [{"id", "at", "in": run or basin, "stay"}]  bronze; a roof over one keeps the sky from it
##   "hints":   {"lost": [who, words], "slow": [who, words]}  said once: when a stroke runs off to the river; after a minute here without the end
##   "hearts":  [{"id", "at", "stay"}]                      bronze that no water reaches: only the mace can bring it
##   "signs":   [x, z, yaw, height] a row of bronze lotuses, one for each lock, that glow with them
##   "bands":   {pillar or heart: [[x, z], ...]}  bronze let into the floor from it to the gateway and up to its lotus: what carries the lightning to the gate
##   "torn":    [[x, z, yaw], ...]  bronze masts the rakshasas tore off the towers, lying about
## When all pillars and hearts glow at the same time, its part is done (finish()).

const FLOW := 6.0 ## metres a second the water runs
const DRAIN := 2.0 ## seconds until a channel that gets no more is dry
const DEEP := 0.62 ## a channel's bed under the floor
const FULL := 0.10 ## its water under the floor
const WATER := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled, depth_draw_always;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D under : hint_screen_texture, filter_linear_mipmap;
uniform float front = 0.0;   // metres it has run
uniform float level = 1.0;   // 1 full, 0 dry
uniform float speed = 1.0;
uniform float charge = 0.0;
uniform float hint = 0.0;    // he aims at it: all that would be struck shimmers
uniform float still = 0.0;   // 1: a basin
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = mix(vec2(UV.x * 1.1, UV.y * 0.22 - TIME * 0.42 * speed), wp.xz * 0.16 + vec2(TIME * 0.015, TIME * -0.011), still);
	float a = texture(noise, q).r;
	float b = texture(noise, q * 2.3 + vec2(0.37, TIME * -0.05 * speed)).r;
	float h = a * 0.65 + b * 0.35;
	float hx = texture(noise, q + vec2(0.02, 0.0)).r * 0.65 + texture(noise, (q + vec2(0.02, 0.0)) * 2.3 + vec2(0.37, TIME * -0.05 * speed)).r * 0.35;
	float hy = texture(noise, q + vec2(0.0, 0.02)).r * 0.65 + texture(noise, (q + vec2(0.0, 0.02)) * 2.3 + vec2(0.37, TIME * -0.05 * speed)).r * 0.35;
	vec3 wave = normalize(vec3((h - hx) * 2.4, 1.0, (h - hy) * 2.4));
	NORMAL = normalize((VIEW_MATRIX * vec4(wave, 0.0)).xyz);
	float edge = min(UV.x, 1.0 - UV.x);
	float head = front - UV.y + (a - 0.5) * 1.6;
	float foam = smoothstep(0.60, 0.74, h) * mix(0.55, 0.10, still);
	foam = max(foam, mix(1.0, 0.0, still) * smoothstep(0.14, 0.02, edge + (a - 0.5) * 0.12) * 0.7);
	foam = max(foam, (1.0 - still) * smoothstep(1.6, 0.2, head));
	// rings of the rain
	vec2 cell = floor(wp.xz * 1.6);
	float luck = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5);
	float age = fract(TIME * 1.2 + luck);
	float ring = length(fract(wp.xz * 1.6) - 0.5 - 0.22 * vec2(luck - 0.5, fract(luck * 7.0) - 0.5));
	ring = smoothstep(0.045, 0.0, abs(ring - age * 0.42)) * (1.0 - age);
	vec3 deep = mix(vec3(0.030, 0.075, 0.072), vec3(0.075, 0.135, 0.115), h);
	float veins = smoothstep(0.045, 0.0, abs(a - b)) + smoothstep(0.10, 0.0, abs(a - b)) * 0.35;
	vec3 blue = vec3(0.45, 0.72, 1.0);
	ALBEDO = mix(deep, vec3(0.62, 0.70, 0.68), clamp(foam + ring * 0.35, 0.0, 1.0));
	EMISSION = blue * charge * (0.55 + veins * 5.0 * (0.6 + 0.4 * sin(TIME * 60.0 + a * 30.0))) + blue * hint * (0.10 + veins * 0.9);
	ROUGHNESS = mix(0.06, 0.55, foam);
	SPECULAR = 0.7;
	ALPHA = mix(smoothstep(0.0, 0.5, head), 1.0, still) * mix(0.80, 0.97, foam) * smoothstep(0.02, 0.22, level);
}
"""

var runs := {} ## id -> {d, way, long, front, level, node, mat, glow}
var basins := {}
var wheels := {}
var locks: Array = [] ## pillars and hearts: {d, id, at, mat, charge, light, kind}
var lost := 0 ## how often the lightning ran off to the river, for the hints
var _signs: Array = []
var _thrown := false
var _here := 0.0 ## seconds he has been at it


func first() -> Dictionary:
	return {"runs": [], "basins": [], "wheels": [], "carts": [], "pillars": [], "hearts": [], "signs": [], "kerbs": true, "hints": {}, "hurts": 12.0}


# ------------------------------------------------------------------ the ground
func _floor_of(r: Dictionary) -> float:
	return float(r.y)


func shape(w: SliceWorld) -> void:
	for r: Dictionary in d.runs:
		_dig(w, r.way, float(r.get("wide", 1.8)) * 0.5, _floor_of(r))
	for q: Dictionary in d.carts:
		_dig(w, _track(q), 1.4, _floor_of(q))
	for b: Dictionary in d.basins:
		for j in range(floori(b.at[1] - b.half[1]), ceili(b.at[1] + b.half[1]) + 1):
			for i in range(floori(b.at[0] - b.half[0]), ceili(b.at[0] + b.half[0]) + 1):
				w.heights[(j - w.z0) * (w.wide + 1) + i - w.x0] = b.y


## The sunken track of a cart, with room behind it at both ends.
func _track(q: Dictionary) -> Array:
	var a := Vector2(q.way[0][0], q.way[0][1])
	var b := Vector2(q.way[1][0], q.way[1][1])
	var way := (b - a).normalized()
	return [[a.x - way.x, a.y - way.y], [b.x + way.x, b.y + way.y]]


## One metre is the grain of the land: every point nearer than the kerb goes down, the kerbs hide the slope.
func _dig(w: SliceWorld, way: Array, half: float, y: float) -> void:
	for k in way.size() - 1:
		var a := Vector2(way[k][0], way[k][1])
		var b := Vector2(way[k + 1][0], way[k + 1][1])
		for j in range(floori(minf(a.y, b.y) - half) - 1, ceili(maxf(a.y, b.y) + half) + 2):
			for i in range(floori(minf(a.x, b.x) - half) - 1, ceili(maxf(a.x, b.x) + half) + 2):
				var p := Vector2(i, j)
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) <= half + 0.05:
					w.heights[(j - w.z0) * (w.wide + 1) + i - w.x0] = y - DEEP


func keeps_clear(x: float, z: float) -> bool:
	return d.carts.any(func(q): return _off(q.way, Vector2(x, z)).x < 3.6) or d.runs.any(func(r): return _off(r.way, Vector2(x, z)).x < 3.0) or d.basins.any(func(b): return absf(x - b.at[0]) < b.half[0] + 2.0 and absf(z - b.at[1]) < b.half[1] + 2.0)


## How far a place is from a line, and how many metres along it.
static func _off(way: Array, p: Vector2) -> Vector2:
	var best := Vector2(INF, 0)
	var along := 0.0
	for k in way.size() - 1:
		var a := Vector2(way[k][0], way[k][1])
		var b := Vector2(way[k + 1][0], way[k + 1][1])
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		if p.distance_to(q) < best.x:
			best = Vector2(p.distance_to(q), along + a.distance_to(q))
		along += a.distance_to(b)
	return best


# ------------------------------------------------------------------ building
func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	for q: Dictionary in d.wheels:
		_make_wheel(q)
	for q: Dictionary in d.carts:
		var c := SliceWaterCart.new()
		add_child(c)
		c.setup(lv, self, q, float(q.y) - DEEP)
		wheels[q.id] = {"d": q, "at": c.position, "cart": c, "state": c.state}
	for q: Dictionary in d.runs:
		_make_run(q)
	for q: Dictionary in d.basins:
		_make_basin(q)
	for q: Dictionary in d.pillars:
		_make_pillar(q)
	for q: Dictionary in d.hearts:
		_make_heart(q)
	if not d.signs.is_empty():
		_make_signs()
	for q: Array in d.get("torn", []):
		var at := lv.ground([q[0], q[1]])
		var mast := _node(SliceBronze.turned(SliceBronze.PILLAR), SliceBronze.bronze(0.35), at + Vector3(0, 0.34, 0))
		mast.rotation = Vector3(PI / 2 - 0.05, deg_to_rad(float(q[2])), 0)
	for i in 60: # the water has run since long before he came
		_flow(0.5)
	_draw(0.0)


static func _water() -> ShaderMaterial:
	return SliceDownpour.mat(WATER)


func _node(m: Mesh, mat: Material, at := Vector3.ZERO, on: Node3D = null) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.position = at
	n.set_meta("dressed", true)
	(on if on else self).add_child(n)
	return n


func _make_run(q: Dictionary) -> void:
	var wide: float = q.get("wide", 1.8)
	var pts := PackedVector2Array()
	var long := 0.0
	for k in q.way.size() - 1:
		var a := Vector2(q.way[k][0], q.way[k][1])
		var b := Vector2(q.way[k + 1][0], q.way[k + 1][1])
		var n := maxi(1, ceili(a.distance_to(b)))
		for i in n:
			pts.append(a.lerp(b, float(i) / n))
		long += a.distance_to(b)
		if k == q.way.size() - 2:
			pts.append(b)
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var along := 0.0
	for i in pts.size():
		var way := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := way.orthogonal() * (wide * 0.5 + 0.35)
		if i > 0:
			along += pts[i].distance_to(pts[i - 1])
		for s in [-1.0, 1.0]:
			var p: Vector2 = pts[i] + side * s
			st.append(Vector3(p.x, 0, p.y))
			uv.append(Vector2(s * 0.5 + 0.5, along))
		if i > 0:
			var v := i * 2
			ix.append_array([v - 2, v - 1, v, v - 1, v + 1, v])
	var mat := _water()
	mat.set_shader_parameter("noise", SliceArena._smoke())
	var node := _node(SliceAim._mesh(st, uv, ix), mat)
	node.extra_cull_margin = 4.0
	node.set_meta("hangs", true) # water in a channel lies under the floor: the search for buried things passes it by
	runs[q.id] = {"d": q, "way": q.way, "wide": wide, "long": long, "front": 0.0, "level": 0.0, "node": node, "mat": mat, "glow": 0.0, "hint": 0.0, "y": float(q.y), "ends": false}
	if d.kerbs:
		_kerbs(q, wide)
	for w in q.get("when", {}): # the board that shuts it
		if wheels[w].has("cart"):
			_lip(q, wide)
			continue
		var a := Vector2(q.way[0][0], q.way[0][1])
		var dir := (Vector2(q.way[1][0], q.way[1][1]) - a).normalized()
		_board(runs[q.id], a + dir * 0.5, dir, wide, float(q.y))
	if q.get("from", "") == "":
		_mouth(q, wide)


## Dressed stones along both sides, left out where another channel or a basin joins.
func _kerbs(q: Dictionary, wide: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(q.id)
	for k in q.way.size() - 1:
		var a := Vector2(q.way[k][0], q.way[k][1])
		var b := Vector2(q.way[k + 1][0], q.way[k + 1][1])
		var way := (b - a).normalized()
		var side := way.orthogonal()
		var n := maxi(1, roundi((a.distance_to(b) + 0.8) / 1.15))
		var step := (a.distance_to(b) + 0.8) / n
		for i in n:
			for s in [-1.0, 1.0]:
				var c: Vector2 = a - way * 0.4 + way * step * (i + 0.5) + side * s * (wide * 0.5 + 0.5)
				if _in_other(c, q.id):
					continue
				SliceBronze.block(st, Vector3(c.x, float(q.y) - 0.16, c.y), Vector3(step * 0.5 - 0.012, 0.32 + rng.randf_range(-0.02, 0.03), 0.42), atan2(-way.y, way.x), rng.randf_range(0.72, 1.04))
	_node(st.commit(), SliceBronze.stone(lv))


## Where a channel breaks off at a cart's track: a low sill of stone on both sides, over which the water would fall.
func _lip(q: Dictionary, wide: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector2(q.way[0][0], q.way[0][1])
	var way := (Vector2(q.way[1][0], q.way[1][1]) - a).normalized()
	for s in [0.0, -(SliceWaterCart.LONG * 2.0 + 0.3)]:
		var c: Vector2 = a + way * s
		SliceBronze.block(st, Vector3(c.x, float(q.y) - DEEP * 0.5 - 0.09, c.y), Vector3(wide * 0.5 + 0.3, DEEP * 0.5 - 0.02, 0.13), atan2(way.x, way.y), 0.9, 0.03)
	_node(st.commit(), SliceBronze.stone(lv))
	var mat := _water()
	mat.set_shader_parameter("noise", SliceArena._smoke())
	mat.set_shader_parameter("front", 99.0)
	mat.set_shader_parameter("speed", 4.0)
	var side := way.orthogonal() * wide * 0.5
	var from: Vector2 = a - way * (SliceWaterCart.LONG * 2.0 + 0.3)
	var vs := PackedVector3Array()
	var uv := PackedVector2Array()
	for k in [[-0.2, -0.11], [0.16, -0.13], [0.3, -0.32], [0.36, -DEEP + 0.02]]: # what falls into the track while no cart stands there
		for e in [-1.0, 1.0]:
			var p: Vector2 = from + way * k[0] + side * e
			vs.append(Vector3(p.x, float(q.y) + k[1], p.y))
			uv.append(Vector2(e * 0.5 + 0.5, -k[1] * 2.0))
	runs[q.id]["falls"] = _node(SliceAim._mesh(vs, uv, PackedInt32Array([0, 1, 2, 1, 3, 2, 2, 3, 4, 3, 5, 4, 4, 5, 6, 5, 7, 6])), mat)


func _in_other(c: Vector2, but: String) -> bool:
	for r: Dictionary in d.runs:
		if r.id != but and _off(r.way, c).x < float(r.get("wide", 1.8)) * 0.5 + 0.35:
			return true
	if d.carts.any(func(q): return _off(_track(q), c).x < 1.5):
		return true
	return d.basins.any(func(b): return absf(c.x - b.at[0]) < b.half[0] - 0.2 and absf(c.y - b.at[1]) < b.half[1] - 0.2)


## A sluice board between two stone posts.
func _board(r: Dictionary, at: Vector2, dir: Vector2, wide: float, y: float) -> void:
	var yaw := atan2(dir.x, dir.y)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := dir.orthogonal()
	for s in [-1.0, 1.0]:
		var p: Vector2 = at + side * s * (wide * 0.5 + 0.42)
		SliceBronze.block(st, Vector3(p.x, y + 0.55, p.y), Vector3(0.26, 1.25, 0.3), yaw, 0.95, 0.06)
		SliceBronze.block(st, Vector3(p.x, y + 1.9, p.y), Vector3(0.34, 0.12, 0.38), yaw, 1.05, 0.06)
		lv.world.add_box(p, Vector2(0.28, 0.3), yaw, y - 1.0, y + 2.0)
	SliceBronze.block(st, Vector3(at.x, y + 2.12, at.y), Vector3(wide * 0.5 + 0.75, 0.13, 0.24), yaw, 0.9, 0.05)
	_node(st.commit(), SliceBronze.stone(lv))
	var board := Node3D.new()
	add_child(board)
	board.position = Vector3(at.x, y, at.y)
	board.rotation.y = yaw
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.21, 0.13, 0.075)
	wood.roughness = 0.6
	for i in 4:
		var b := BoxMesh.new()
		b.size = Vector3(wide + 0.3, 0.27, 0.10)
		_node(b, wood, Vector3(0, -0.52 + i * 0.29, 0.015 * (i % 2)), board)
	for s in [-0.32, 0.32]:
		var b := BoxMesh.new()
		b.size = Vector3(0.12, 1.25, 0.16)
		_node(b, SliceBronze.bronze(0.35), Vector3(s * wide, -0.08, 0), board)
	r.board = board


## A lion's mouth in a block of wall from which the water comes, day and night.
func _mouth(q: Dictionary, wide: float) -> void:
	var a := Vector2(q.way[0][0], q.way[0][1])
	var dir := (Vector2(q.way[1][0], q.way[1][1]) - a).normalized()
	var yaw := atan2(dir.x, dir.y)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := a - dir * 0.7
	var y := float(q.y)
	SliceBronze.block(st, Vector3(at.x, y + 0.7, at.y), Vector3(wide * 0.5 + 0.8, 1.5, 0.55), yaw, 0.9, 0.08)
	SliceBronze.block(st, Vector3(at.x, y + 2.32, at.y), Vector3(wide * 0.5 + 1.0, 0.16, 0.7), yaw, 1.05, 0.08)
	_node(st.commit(), SliceBronze.stone(lv))
	lv.world.add_box(at, Vector2(wide * 0.5 + 0.8, 0.55), yaw, y - 1.0, y + 2.45)
	var head := _node(SliceBronze.turned([[0.0, 0.0], [0.5, 0.05], [0.56, 0.25], [0.44, 0.42], [0.36, 0.52], [0.24, 0.52], [0.22, 0.2], [0.0, 0.2]]), SliceBronze.bronze(0.2), Vector3(at.x, y + 1.15, at.y) + Vector3(dir.x, 0, dir.y) * 0.5)
	head.rotation = Vector3(PI / 2, yaw, 0)
	var mat := _water()
	mat.set_shader_parameter("noise", SliceArena._smoke())
	mat.set_shader_parameter("front", 99.0)
	mat.set_shader_parameter("speed", 5.0)
	var pts := []
	for i in 7:
		var t := i / 6.0
		pts.append(Vector3(a.x, y + 1.15 - t * t * 1.3, a.y) + Vector3(dir.x, 0, dir.y) * (0.25 + t * 0.6))
	var vs := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var side := Vector3(dir.y, 0, -dir.x) * 0.26
	for i in 7:
		vs.append_array([pts[i] - side * (1.0 + i * 0.1), pts[i] + side * (1.0 + i * 0.1)])
		uv.append_array([Vector2(0.2, i * 0.3), Vector2(0.8, i * 0.3)])
		if i > 0:
			ix.append_array([i * 2 - 2, i * 2 - 1, i * 2, i * 2 - 1, i * 2 + 1, i * 2])
	_node(SliceAim._mesh(vs, uv, ix), mat)


func _make_basin(q: Dictionary) -> void:
	var mat := _water()
	mat.set_shader_parameter("noise", SliceArena._smoke())
	mat.set_shader_parameter("still", 1.0)
	mat.set_shader_parameter("front", 99.0)
	var m := PlaneMesh.new()
	m.size = (Vector2(q.half[0], q.half[1]) + Vector2.ONE * q.get("brim", 0.0)) * 2.0 # brim: under a bank of earth, where the ground slopes for a metre
	m.subdivide_width = 1
	var node := _node(m, mat, Vector3(q.at[0], q.y, q.at[1]))
	basins[q.id] = {"d": q, "y": float(q.y), "high": float(q.get("low", 0.12)), "node": node, "mat": mat, "glow": 0.0, "hint": 0.0, "wet": true, "sinks": false}


func _make_pillar(q: Dictionary) -> void:
	var y: float = runs[q.in].y - DEEP if runs.has(q.in) else basins[q.in].y
	var at := Vector3(q.at[0], y, q.at[1])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	SliceBronze.block(st, at + Vector3(0, 0.25, 0), Vector3(0.8, 0.35, 0.8), 0.0, 0.95, 0.08)
	_node(st.commit(), SliceBronze.stone(lv))
	var mat := SliceBronze.bronze()
	_node(SliceBronze.turned(SliceBronze.PILLAR), mat, at + Vector3(0, 0.55, 0))
	for i in 3: # arms with small lamps, wider below
		for k in 8:
			var a := TAU * (k + 0.5 * i) / 8.0
			var r: float = [0.62, 0.50, 0.38][i]
			var arm := _node(SliceBronze.turned([[0.0, 0.0], [0.05, 0.0], [0.05, 0.02], [0.11, 0.07], [0.12, 0.11], [0.07, 0.10], [0.0, 0.09]], 8), mat, at + Vector3(cos(a) * r, 0.55 + [1.80, 2.72, 3.50][i], sin(a) * r))
			arm.scale = Vector3.ONE * 1.15
			var rod := CylinderMesh.new()
			rod.top_radius = 0.022
			rod.bottom_radius = 0.022
			rod.height = r
			rod.radial_segments = 5
			var bar := _node(rod, mat, at + Vector3(cos(a) * r * 0.5, 0.55 + [1.82, 2.74, 3.52][i], sin(a) * r * 0.5))
			bar.rotation = Vector3(0, -a, PI / 2)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.42, 0.42), 0.0, y - 0.5, y + 4.6)
	_lock(q, at, mat, "pillar")


func _make_heart(q: Dictionary) -> void:
	var at := lv.ground(q.at)
	if q.has("y"):
		at.y = q.y
	var mat := SliceBronze.bronze()
	_node(SliceBronze.turned(SliceBronze.HEART), mat, at)
	for k in 10: # petals round the bud
		var a := TAU * k / 10.0
		var p := SphereMesh.new()
		p.radius = 0.5
		p.height = 1.0
		p.radial_segments = 8
		p.rings = 5
		var n := _node(p, mat, at + Vector3(cos(a) * 0.55, 1.02, sin(a) * 0.55))
		n.scale = Vector3(0.14, 0.62, 0.36)
		n.rotation = Vector3(0, -a, -0.45)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.45, 0.45), 0.0, at.y - 0.5, at.y + 1.7)
	_lock(q, at, mat, "heart")


func _lock(q: Dictionary, at: Vector3, mat: StandardMaterial3D, kind: String) -> void:
	var l := SliceGlory.shine(self, at + Vector3(0, 3.0 if kind == "pillar" else 1.8, 0), Color(0.55, 0.75, 1.0), 0.0, 9.0)
	locks.append({"d": q, "id": q.id, "at": at, "mat": mat, "charge": 0.0, "light": l, "kind": kind, "next": 0.0})


func _make_wheel(q: Dictionary) -> void:
	var at := lv.ground(q.at)
	var yaw := deg_to_rad(float(q.get("yaw", 0.0)))
	var hub := Node3D.new()
	add_child(hub)
	hub.position = at
	hub.rotation.y = yaw
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	SliceBronze.block(st, Vector3(0, 0.12, 0), Vector3(0.75, 0.2, 0.75), 0.0, 0.9, 0.06)
	_node(st.commit(), SliceBronze.stone(lv), Vector3.ZERO, hub)
	var mat := SliceBronze.bronze()
	_node(SliceBronze.turned([[0.0, 0.3], [0.26, 0.3], [0.2, 0.5], [0.12, 0.62], [0.12, 1.0], [0.2, 1.06], [0.0, 1.06]]), mat, Vector3.ZERO, hub)
	var wheel := Node3D.new()
	wheel.position.y = 1.08
	hub.add_child(wheel)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.56
	ring.outer_radius = 0.68
	ring.rings = 24
	ring.ring_segments = 8
	_node(ring, mat, Vector3.ZERO, wheel)
	for k in 6:
		var rod := CylinderMesh.new()
		rod.top_radius = 0.035
		rod.bottom_radius = 0.05
		rod.height = 0.95
		rod.radial_segments = 6
		var n := _node(rod, mat, Vector3(cos(TAU * k / 6.0), 0, sin(TAU * k / 6.0)) * 0.42, wheel)
		n.rotation = Vector3(0, -TAU * k / 6.0, PI / 2)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.5, 0.5), yaw, at.y - 0.5, at.y + 1.1)
	wheels[q.id] = {"d": q, "at": at, "node": wheel, "state": int(q.get("state", 0)), "turn": 0.0, "goal": 0.0}


func _make_signs() -> void:
	var yaw := deg_to_rad(float(d.signs[2]))
	var st := SurfaceTool.new() # the carved lintel they are let into, from one side of the gateway to the other
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wide: float = d.signs[4] if d.signs.size() > 4 else 3.0
	var in_ := Vector3(0, 0, -0.62).rotated(Vector3.UP, yaw)
	var mid := Vector3(d.signs[0], d.signs[3], d.signs[1]) + in_
	SliceBronze.block(st, mid, Vector3(wide, 0.85, 0.62), yaw, 0.95, 0.05)
	SliceBronze.block(st, mid + Vector3(0, 0.98, 0), Vector3(wide + 0.1, 0.14, 0.78), yaw, 1.05, 0.05)
	SliceBronze.block(st, mid - Vector3(0, 0.90, 0), Vector3(wide, 0.09, 0.70), yaw, 1.05, 0.04)
	_node(st.commit(), SliceBronze.stone(lv))
	var n := locks.size()
	for i in n:
		var off := Vector3((i - (n - 1) * 0.5) * 1.5, 0, 0).rotated(Vector3.UP, yaw)
		var at := Vector3(d.signs[0], d.signs[3], d.signs[1]) + off
		var mat := SliceBronze.bronze(0.15)
		var disc := _node(SliceBronze.turned([[0.0, 0.0], [0.55, 0.0], [0.6, 0.06], [0.5, 0.12], [0.3, 0.1], [0.22, 0.2], [0.0, 0.26]]), mat, at)
		disc.rotation = Vector3(PI / 2, yaw, 0)
		_signs.append(mat)
		var way: Array = d.get("bands", {}).get(locks[i].id, [])
		for k in way.size():
			var a := lv.ground(way[k])
			var b := lv.ground(way[k + 1]) if k + 1 < way.size() else Vector3(a.x, at.y, a.z)
			var bar := BoxMesh.new()
			bar.size = (b - a).abs() + Vector3(0.2, 0.06, 0.2)
			_node(bar, mat, (a + b) * 0.5 + Vector3(0, 0.02, 0))


# ------------------------------------------------------------------ the water
func _stands(when: Dictionary) -> bool:
	for w in when:
		if not wheels.has(w) or wheels[w].state != int(when[w]):
			return false
	return true


## Is there water in this run or basin, at this many metres along it?
func wet(id_: String, along := -1.0) -> bool:
	if basins.has(id_):
		return basins[id_].high > 0.05
	var r: Dictionary = runs.get(id_, {})
	return not r.is_empty() and r.level > 0.3 and r.front > (along if along >= 0.0 else 0.5)


func _fed(r: Dictionary) -> bool:
	if not _stands(r.d.get("when", {})):
		return false
	var from: String = r.d.get("from", "")
	return from == "" or wet(from, _off(runs[from].way, Vector2(r.way[0][0], r.way[0][1])).y if runs.has(from) else -1.0)


func _flow(dt: float) -> void:
	for id_ in runs:
		var r: Dictionary = runs[id_]
		if _fed(r):
			r.level = minf(1.0, r.level + dt * 3.0)
			r.front = minf(r.long + 2.0, r.front + FLOW * dt)
		else:
			r.level = maxf(0.0, r.level - dt / DRAIN)
			if r.level <= 0.0:
				r.front = 0.0
	for id_ in basins:
		var b: Dictionary = basins[id_]
		b.sinks = b.d.has("sinks_when") and _stands(b.d.sinks_when)
		var from: Array = b.d.get("from", [])
		var fed := from.is_empty() or from.any(func(q): return wet(q, runs[q].long - 0.5))
		var goal: float = b.d.get("low", 0.12) if b.sinks or not fed else b.d.high
		var pace: float = float(b.d.high) / float(b.d.get("secs", 10.0))
		b.high = move_toward(b.high, goal, dt * (pace if goal > b.high else pace * 1.6))


## All water that hangs together with this: {"all": [ids], "river": does it run off?}
func joined(id_: String) -> Dictionary:
	var seen := [id_]
	var next := [id_]
	var river := false
	while not next.is_empty():
		var q: String = next.pop_back()
		if basins.has(q):
			river = river or basins[q].sinks
		elif runs[q].d.get("sinks", false):
			river = river or runs[q].front >= runs[q].long
		for o in _beside(q):
			if not o in seen:
				seen.append(o)
				next.append(o)
	return {"all": seen, "river": river}


func _beside(q: String) -> Array:
	var out := []
	for o in runs:
		if o == q or not wet(o):
			continue
		var r: Dictionary = runs[o]
		if r.d.get("from", "") == q and _stands(r.d.get("when", {})) and _fed(r):
			out.append(o)
		elif runs.has(q) and runs[q].d.get("from", "") == o and _stands(runs[q].d.get("when", {})) and _fed(runs[q]):
			out.append(o)
		elif basins.has(q) and o in basins[q].d.get("from", []) and wet(o, r.long - 0.5):
			out.append(o)
	for b in basins:
		if runs.has(q) and (q in basins[b].d.get("from", []) and wet(q, runs[q].long - 0.5) or runs[q].d.get("from", "") == b):
			out.append(b)
	return out


## Which water lies at this place? "": none.
func body(p: Vector3, more := 0.0) -> String:
	for id_ in runs:
		var r: Dictionary = runs[id_]
		var o := _off(r.way, Vector2(p.x, p.z))
		if o.x < r.wide * 0.5 + 0.3 + more and r.level > 0.3 and o.y < r.front and absf(p.y - r.y) < 1.3:
			return id_
	for id_ in basins:
		var b: Dictionary = basins[id_]
		if absf(p.x - b.d.at[0]) < b.d.half[0] + more and absf(p.z - b.d.at[1]) < b.d.half[1] + more and p.y < b.y + maxf(b.high, 0.1) + 0.9 and p.y > b.y - 1.0:
			return id_
	return ""


func water_at(p: Vector3) -> float:
	var q := body(p)
	if q == "":
		return -INF
	return basins[q].y + basins[q].high if basins.has(q) else runs[q].y - FULL


# ------------------------------------------------------------------ the lightning
func gift_spots(what: String) -> Array:
	return locks.filter(func(l): return l.kind == "pillar" and l.charge <= 0.0 and not lv.gifts.roof_over(l.at + Vector3(0, 0.6, 0))).map(func(l): return l.at + Vector3(0, 0.6, 0)) if what == "indra" and not on else []


func gifted(what: String, from: Vector3, _dir: Vector3, _reach: float) -> void:
	if what != "indra":
		return
	for l in locks: # the bronze itself, if nothing stands over it
		if l.kind == "pillar" and Vector2(from.x - l.at.x, from.z - l.at.z).length() < 1.7 and not lv.gifts.roof_over(l.at + Vector3(0, 0.6, 0)):
			_strike(l.d.in, l.at)
			_charge(l)
			return
	var q := body(from, 0.7)
	if q != "":
		_strike(q, from)


func _strike(q: String, at: Vector3) -> void:
	if not wet(q):
		return
	var net := joined(q)
	var c := lv.gifts.col("indra")
	for id_ in net.all:
		(runs[id_] if runs.has(id_) else basins[id_]).glow = 1.0
		_run_along(id_, at, c)
	if net.river:
		lost += 1
		lv.weather.flash() if lv.weather.has_method("flash") else null
		lv.audio.play_at("slam", at, -2.0, 0.6)
	else:
		for l in locks:
			if l.kind == "pillar" and l.d.in in net.all and (basins.has(l.d.in) or wet(l.d.in, _off(runs[l.d.in].way, Vector2(l.at.x, l.at.z)).y)):
				SliceGodFx.stroke(lv, l.at + Vector3(0, 0.4, 0), l.at + Vector3(0, 4.9, 0), 0.24, c, 0.5, 4)
				_charge(l)
	for e in lv.demons.duplicate(): # and everybody who stands in it
		if is_instance_valid(e) and not e.dead and e.visible and Vector2(e.position.x - at.x, e.position.z - at.z).length() > 2.2 + e.radius and body(e.position) in net.all:
			SliceGlory.crackle(lv, e.position + Vector3(0, 0.6, 0), 1.2, 3, c)
			lv.gifts._blow(e, 48.0, at, 1.6, "daze", 34.0)
	var h := lv.hero
	if h.mover.grounded() and body(h.position) in net.all:
		h.invuln = 0.0
		if h.take_hit(minf(float(d.hurts), h.hp - 1.0), at):
			h.knock((h.position - at) * Vector3(1, 0, 1))
			SliceGlory.crackle(lv, h.position + Vector3(0, 0.6, 0), 1.2, 4, c)
			if not _thrown:
				_thrown = true
				lv.hud.toast("The lightning strikes everybody who stands in the water. You too", true)


func _charge(l: Dictionary) -> void:
	if l.charge <= 0.0:
		lv.audio.play_at("ward", l.at, 1.0, 1.4)
	l.charge = float(l.d.get("stay", 12.0))
	lv.audio.play_at("bolt", l.at, -4.0, 1.3)


## Sparks that run through a piece of the net, away from where it was struck.
func _run_along(id_: String, at: Vector3, c: Color) -> void:
	if basins.has(id_):
		var b: Dictionary = basins[id_]
		SliceGlory.live_water(lv, Vector3(b.d.at[0], b.y, b.d.at[1]), minf(b.d.half[0], b.d.half[1]), b.y + b.high, c, 1.3)
		return
	var r: Dictionary = runs[id_]
	var y: float = r.y - FULL + 0.12
	for k in r.way.size() - 1:
		var a := Vector3(r.way[k][0], y, r.way[k][1])
		var b := Vector3(r.way[k + 1][0], y, r.way[k + 1][1])
		var n := maxi(1, ceili(a.distance_to(b) / 2.6))
		for i in n:
			var p := a.lerp(b, float(i) / n)
			var q := a.lerp(b, float(i + 1) / n)
			lv.get_tree().create_timer(p.distance_to(at) / 90.0).timeout.connect(func() -> void:
				if is_instance_valid(lv):
					SliceGodFx.stroke(lv, p, q, 0.2, c, 0.34, 2))
	var l := SliceGlory.shine(lv, Vector3(r.way[0][0], y + 1.0, r.way[0][1]).lerp(Vector3(r.way[-1][0], y + 1.0, r.way[-1][1]), 0.5), Color(0.5, 0.72, 1.0), 6.0, maxf(8.0, r.long * 0.7))
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, 0.9)
	tw.tween_callback(l.queue_free)


# ------------------------------------------------------------------ every frame
func turn(id_: String) -> void:
	var w: Dictionary = wheels[id_]
	w.state = 1 - w.state
	w.goal += 1.0
	lv.audio.play_at("click", w.at, 3.0, 0.45)
	lv.audio.play_at("slam", w.at, -9.0, 0.5)


func tick(dt: float) -> void:
	_flow(dt)
	var h := lv.hero
	if not on and not d.hints.is_empty() and h.position.distance_to(lv.ground(d.at)) < 18.0:
		_here += dt
		if _here > 60.0:
			_hint("slow")
		if lost > 0:
			_hint("lost")
	for id_ in wheels:
		var w: Dictionary = wheels[id_]
		if w.has("cart"):
			w.cart.tick(dt)
			w.state = w.cart.state
			continue
		if h.input_enabled and h.position.distance_to(w.at) < 2.0:
			lv.tip = "[s_interact]  " + str(w.d.get("says", "Turn the sluice"))
			if Input.is_action_just_pressed("s_interact"):
				turn(id_)
	var g := lv.gifts as SlicePowers
	for l in locks:
		if l.kind == "heart" and l.charge <= 0.0 and not on and g and g.bolt_held.on() and Vector2(h.position.x - l.at.x, h.position.z - l.at.z).length() < 2.0 and absf(h.position.y - l.at.y) < 1.5:
			if g.bolt_held.take(l.at + Vector3(0, 1.4, 0)):
				_charge(l)
		if not on:
			l.charge = maxf(0.0, l.charge - dt)
	if not on and not locks.is_empty() and locks.all(func(l): return l.charge > 0.0):
		for l in locks:
			l.charge = 99.0
		finish()
	_draw(dt)


func _hint(which: String) -> void:
	if d.hints.has(which):
		lv.story._say(d.hints[which][0], d.hints[which][1], 5.0)
		d.hints.erase(which)


func _draw(dt: float) -> void:
	var aimed := []
	var g := lv.gifts as SlicePowers
	if g and g.aim.on and g.now() == "indra" and not g._catch:
		var q := body(g.aim.spot, 0.7)
		if q != "":
			aimed = joined(q).all
	for id_ in runs:
		var r: Dictionary = runs[id_]
		r.glow = maxf(0.0, r.glow - dt * 1.1)
		r.hint = move_toward(r.hint, 1.0 if id_ in aimed else 0.0, dt * 6.0)
		r.node.visible = r.level > 0.02
		r.node.position.y = r.y - lerpf(DEEP + 0.03, FULL, r.level)
		_tell(r, r.level, r.front)
		if r.has("board"):
			var open := _stands(r.d.when)
			r.board.position.y = move_toward(r.board.position.y, r.y + (1.35 if open else 0.0), dt * 2.4 if dt > 0.0 else 9.0)
	for id_ in basins:
		var b: Dictionary = basins[id_]
		b.glow = maxf(0.0, b.glow - dt * 1.1)
		b.hint = move_toward(b.hint, 1.0 if id_ in aimed else 0.0, dt * 6.0)
		b.node.position.y = b.y + b.high
		_tell(b, 1.0 if b.high > 0.03 else 0.0, 99.0)
	for id_ in wheels:
		var w: Dictionary = wheels[id_]
		if w.has("cart"):
			_through(id_, w.cart)
			continue
		w.turn = move_toward(w.turn, w.goal, dt * 1.6)
		w.node.rotation.y = w.turn * PI * 0.75
	for i in locks.size():
		var l: Dictionary = locks[i]
		var k := clampf(l.charge / 3.0, 0.0, 1.0) # fades in its last three seconds
		var flick := 0.8 + 0.2 * sin(lv.elapsed * 37.0 + i) * sin(lv.elapsed * 11.0)
		for m in [l.mat] + ([_signs[i]] if i < _signs.size() else []):
			m.emission = Color(0.55, 0.32, 0.10).lerp(Color(0.40, 0.66, 1.0), minf(1.0, k * 3.0))
			m.emission_energy_multiplier = 0.10 + 1.9 * k * flick
		l.light.light_energy = 3.4 * k * flick
		if l.charge > 0.0:
			l.next -= dt
			if l.next <= 0.0:
				l.next = randf_range(0.12, 0.4)
				var top: float = 4.9 if l.kind == "pillar" else 1.8
				var p: Vector3 = l.at + Vector3(randf_range(-0.3, 0.3), randf_range(1.0, top), randf_range(-0.3, 0.3))
				SliceGodFx.stroke(lv, p, p + Vector3(randf_range(-0.7, 0.7), randf_range(-0.6, 0.6), randf_range(-0.7, 0.7)), 0.07, lv.gifts.col("indra"), 0.16, 1)


## The water in a cart is that of the channel it stands in.
func _through(id_: String, c: SliceWaterCart) -> void:
	for q in runs:
		var r: Dictionary = runs[q]
		var from: String = r.d.get("from", "")
		if not int(r.d.get("when", {}).get(id_, -9)) >= 0:
			continue
		var here := int(r.d.when[id_]) == c.state
		if r.has("falls"):
			r.falls.visible = not here and runs.has(from) and wet(from, runs[from].long - 0.5)
		if here:
			c.shows(r.level, r.glow, r.hint)
			return
	c.shows(0.0, 0.0, 0.0)


func _tell(r: Dictionary, level: float, front: float) -> void:
	r.mat.set_shader_parameter("level", level)
	r.mat.set_shader_parameter("front", front)
	r.mat.set_shader_parameter("charge", r.glow * r.glow)
	r.mat.set_shader_parameter("hint", r.hint)


func sign_at() -> Vector3:
	for l in locks:
		if l.charge <= 0.0:
			return l.at + Vector3(0, 4.4 if l.kind == "pillar" else 2.0, 0)
	return lv.ground(d.at)


func again() -> void:
	if not on:
		for l in locks:
			l.charge = 0.0


func memory() -> Dictionary:
	var w := {}
	for id_ in wheels:
		w[id_] = wheels[id_].state
	return {"on": on, "wheels": w}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	for id_ in m.get("wheels", {}):
		if wheels.has(id_):
			wheels[id_].state = int(m.wheels[id_])
			if wheels[id_].has("cart"):
				wheels[id_].cart.goes_to(wheels[id_].state)
	if on:
		for l in locks:
			l.charge = 99.0

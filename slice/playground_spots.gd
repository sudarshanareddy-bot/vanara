class_name SlicePlaygroundSpots
extends Node3D
## Places in the powers playground where a power has something to work on:
## mirrors, a false wall, a black spring and a sun stone (Surya), a bank of smoke,
## a windmill with a gate and a sailing boat (Vayu), two stone plates and a door
## (the twin). Small things to try a power on, not finished puzzles.
## "spots" in the level's file says where each stands.

const VEIL := """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float gone = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = texture(noise, wp.xy * 0.22 + wp.z * 0.13).r;
	float shimmer = smoothstep(0.80, 1.0, sin(wp.y * 2.2 + n * 9.0 - TIME * 1.1)) * 0.07; // whoever looks closely sees that it is not stone
	vec3 c = texture(rock, vec2(wp.x + wp.z, wp.y) * 0.32).rgb * 0.62;
	ALBEDO = c;
	ROUGHNESS = 0.95;
	float edge = smoothstep(0.10, 0.0, n - gone * 1.15 + 0.06) * step(0.001, gone);
	EMISSION = vec3(0.42, 0.22, 0.75) * shimmer + vec3(3.2, 1.7, 0.45) * edge;
	ALPHA = step(gone * 1.15 - 0.06, n) * (gone >= 1.0 ? 0.0 : 1.0);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
"""

const SPRING := """
shader_type spatial;
render_mode depth_draw_opaque;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float clean = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = texture(noise, p * 0.35 + vec2(TIME * 0.03, 0.0)).r;
	float b = texture(noise, p * 0.5 - vec2(0.0, TIME * 0.04)).r;
	float on = smoothstep(clean * 1.5 - 0.35, clean * 1.5, r + (a - 0.5) * 0.4); // it clears from its middle
	float net = 1.0 - smoothstep(0.02, 0.08, abs(a - b));
	vec3 foul = mix(vec3(0.02, 0.012, 0.03), vec3(0.16, 0.05, 0.22), net * 0.8);
	vec3 pure = mix(vec3(0.05, 0.30, 0.34), vec3(0.55, 0.85, 0.85), net * 0.5);
	ALBEDO = mix(pure, foul, on);
	EMISSION = mix(vec3(0.05, 0.22, 0.22), vec3(0.10, 0.02, 0.16) * net, on);
	ROUGHNESS = 0.12;
	ALPHA = smoothstep(1.0, 0.94, r);
}
"""

var lv: SliceLevel
var where := {}
var mirrors: Array = [] ## {at, yaw, node, glow}
var veil := {} ## {node, mat, box, back}
var spring := {} ## {at, mat, clean}
var stone := {} ## {at, node, lit}
var smoke: Array = [] ## {at, node, off, back}
var mill := {} ## {at, wheel, spin, gate, box, up}
var boat := {} ## {node, box, pos, a, b, v, idle}
var plates: Array = [] ## {at, node, low}
var cave: SliceCaveMouth ## the hollow hill near the start
var door := {} ## {node, box, up, held}


func setup(level: SliceLevel) -> void:
	lv = level
	where = lv.plan.d.spots
	_light_things()
	_wind_things()
	_twin_things()
	if where.has("cave"):
		cave = SliceCaveMouth.new()
		add_child(cave)
		cave.build(lv, where.cave)
		for q in where.signs: # [x, z, words, x and z it points to]
			SliceCaveMouth.sign_to(self, lv, [q[0], q[1]], [q[3], q[4]], q[2])


func _paint(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = code
	m.set_shader_parameter("noise", SliceArena._smoke())
	return m


func _solid(c: Color, metal := 0.0, rough := 0.85, shine := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	if shine > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = shine
	return m


func _part(on: Node3D, mesh: Mesh, m: Material, at := Vector3.ZERO, turn := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.position = at
	n.rotation = turn
	on.add_child(n)
	return n


func _box(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b


func _rod(r: float, high: float, top := -1.0, sides := 12) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if top < 0.0 else top
	c.height = high
	c.radial_segments = sides
	c.rings = 1
	return c


func _hub(at: Vector3) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = at
	return n


const WOOD := Color(0.30, 0.19, 0.11)
const ROCK := Color(0.50, 0.46, 0.40)
const BRONZE := Color(0.80, 0.52, 0.20)


# ------------------------------------------------------------------ for the light
func _light_things() -> void:
	for q in where.mirrors: # [x, z, degrees it looks]
		var n := _hub(lv.ground(q))
		_part(n, _rod(0.42, 0.25, 0.34), _solid(ROCK), Vector3(0, 0.12, 0))
		_part(n, _rod(0.07, 1.1), _solid(BRONZE.darkened(0.3), 0.7, 0.4), Vector3(0, 0.6, 0))
		var head := Node3D.new()
		head.position.y = 1.45
		n.add_child(head)
		_part(head, _rod(0.78, 0.08, 0.78, 28), _solid(BRONZE.darkened(0.25), 0.8, 0.35), Vector3(0, 0, -0.03), Vector3(PI / 2, 0, 0))
		var face := _part(head, _rod(0.68, 0.05, 0.68, 28), _solid(Color(1.0, 0.86, 0.55), 1.0, 0.08, 0.12), Vector3(0, 0, 0.03), Vector3(PI / 2, 0, 0))
		for i in 12: # rays round its rim
			var a := TAU * i / 12.0
			_part(head, _rod(0.06, 0.24, 0.0, 4), _solid(BRONZE, 0.8, 0.35), Vector3(sin(a), cos(a), 0) * 0.88, Vector3(0, 0, -a))
		var m := {"at": n.position, "yaw": deg_to_rad(q[2]), "node": head, "face": face.material_override, "glow": 0.0}
		head.rotation.y = m.yaw
		mirrors.append(m)
	var v: Array = where.veil # [x, z, degrees, width]
	var at := lv.ground(v)
	var mat := _paint(VEIL)
	mat.set_shader_parameter("rock", lv._tex("mossy_rock/mossy_rock_diff_1k.jpg"))
	var wall := _hub(at)
	wall.rotation.y = deg_to_rad(v[2])
	for i in int(v[3] / 0.9) + 1: # it looks like fallen rock
		var x := -float(v[3]) * 0.5 + i * 0.9
		var r := _part(wall, SliceBoulders.models()[i % 5], mat, Vector3(x, 0.7 + 0.35 * sin(i * 2.1), 0.2 * cos(i * 1.7)), Vector3(i * 0.7, i * 1.9, i * 0.4))
		r.scale = Vector3(0.95, 1.65 + 0.3 * sin(i * 3.3), 0.9)
		r.set_meta("dressed", true)
	veil = {"node": wall, "mat": mat, "at": at, "yaw": deg_to_rad(v[2]), "wide": float(v[3]), "box": null, "gone": 0.0, "back": 0.0, "goes": false}
	_wall_up()
	var s := lv.ground(where.spring)
	var basin := _hub(s)
	var ring := TorusMesh.new()
	ring.inner_radius = 1.25
	ring.outer_radius = 1.75
	ring.rings = 14
	ring.ring_segments = 5
	_part(basin, ring, _solid(ROCK), Vector3(0, 0.22, 0))
	var pool := PlaneMesh.new()
	pool.size = Vector2(2.9, 2.9)
	var w := _paint(SPRING)
	_part(basin, pool, w, Vector3(0, 0.30, 0)).set_meta("dressed", true)
	spring = {"at": s, "mat": w, "clean": 0.0, "goes": false, "back": 0.0, "puff": 0.0}
	var t := lv.ground(where.sunstone)
	var pillar := _hub(t)
	_part(pillar, _rod(0.55, 0.9, 0.42, 6), _solid(ROCK), Vector3(0, 0.45, 0))
	var gem := SphereMesh.new()
	gem.radius = 0.42
	gem.height = 1.1
	gem.radial_segments = 6
	gem.rings = 2
	var glass := _solid(Color(0.24, 0.14, 0.08), 0.2, 0.15, 0.05)
	var g := _part(pillar, gem, glass, Vector3(0, 1.5, 0))
	var l := SliceGlory.shine(pillar, Vector3(0, 2.0, 0), Color(1.0, 0.75, 0.36), 0.0, 20.0, true)
	stone = {"at": t, "gem": g, "mat": glass, "light": l, "lit": 0.0}


func _wall_up() -> void:
	veil.box = lv.world.add_box(Vector2(veil.at.x, veil.at.z), Vector2(veil.wide * 0.5 + 0.3, 0.55), veil.yaw, veil.at.y - 1.0, veil.at.y + 3.0)
	veil.gone = 0.0
	veil.goes = false
	veil.mat.set_shader_parameter("gone", 0.0)
	veil.node.visible = true


## Is there a mirror in the way of this light? {far, way, who}
func mirror_on(from: Vector3, way: Vector3, far: float, but: Object = null) -> Dictionary:
	var out := {}
	for m in mirrors:
		if m.node == but:
			continue
		var to: Vector3 = (m.at - from) * Vector3(1, 0, 1)
		var along := to.dot(way)
		if along < 0.6 or along > far + 0.8 or along > out.get("far", INF):
			continue
		if (to - way * along).length() < 0.85:
			out = {"far": along, "way": Vector3(sin(m.yaw), 0, cos(m.yaw)), "who": m.node}
	var s: Vector3 = (stone.at - from) * Vector3(1, 0, 1)
	var on := s.dot(way)
	if on > 0.6 and on < minf(far + 0.8, out.get("far", INF)) and (s - way * on).length() < 0.7:
		out = {"far": on, "way": Vector3.ZERO, "who": stone.gem}
	return out


## Does the false wall stop the light here?
func veiled(p: Vector3) -> bool:
	return veil.box != null and p.y < veil.box.y1 and _near_veil(p, 0.6)


func _near_veil(p: Vector3, more: float) -> bool:
	var q := (Vector2(p.x - veil.at.x, p.z - veil.at.z)).rotated(veil.yaw).abs()
	return q.x < veil.wide * 0.5 + 0.3 + more and q.y < 0.55 + more


func lit(path: Array, at: Vector3, r: float) -> void:
	for m in mirrors:
		if path.any(func(p): return Vector2(p.x - m.at.x, p.z - m.at.z).length() < 1.0):
			m.glow = 1.0
	var touches := func(p: Vector3, more: float) -> bool:
		if Vector2(p.x - at.x, p.z - at.z).length() < r + more:
			return true
		for i in path.size() - 1:
			var c := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(path[i].x, path[i].z), Vector2(path[i + 1].x, path[i + 1].z))
			if c.distance_to(Vector2(p.x, p.z)) < 0.9 + more:
				return true
		return false
	if veil.box and not veil.goes and touches.call(veil.at, 1.4):
		veil.goes = true
		lv.audio.play_at("bell", veil.at, 0.0, 0.8)
		lv.hud.toast("The wall was never there")
	if spring.clean < 0.1 and touches.call(spring.at, 0.6):
		spring.goes = true
		lv.audio.play_at("ward", spring.at, -2.0, 1.7)
		lv.hud.toast("The spring runs clear")
	if path.any(func(p): return Vector2(p.x - stone.at.x, p.z - stone.at.z).length() < 1.1) or Vector2(at.x - stone.at.x, at.z - stone.at.z).length() < 1.2:
		if stone.lit <= 0.0:
			lv.audio.play_at("bell", stone.at, 2.0, 1.0)
			lv.hud.toast("The sun stone wakes")
			SliceGlory.dawn_burst(lv, stone.at + Vector3(0, 0.5, 0), 6.0)
		stone.lit = 25.0


func burnt(_at: Vector3, _r: float) -> void:
	pass # thorns, wood and barrels answer by themselves


# ------------------------------------------------------------------ for the wind
func _wind_things() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var fog := SliceFx.billboard_mat(SliceFx.smoke_tex(), false)
	fog.albedo_color = Color(0.13, 0.11, 0.14, 0.86)
	fog.vertex_color_use_as_albedo = false
	for i in 40: # a bank of heavy smoke: [x, z, half as wide, half as deep]
		var s: Array = where.smoke
		var p := Vector3(s[0] + rng.randf_range(-1, 1) * s[2], 0, s[1] + rng.randf_range(-1, 1) * s[3])
		p.y = lv.height_at(p.x, p.z) + rng.randf_range(0.7, 2.6)
		var n := MeshInstance3D.new()
		n.mesh = SliceGlory.quad(rng.randf_range(2.6, 4.2))
		n.material_override = fog
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.set_meta("dressed", true)
		add_child(n)
		n.position = p
		smoke.append({"at": p, "node": n, "v": Vector3.ZERO, "back": 0.0, "k": 1.0, "luck": rng.randf() * TAU})
	var q: Array = where.mill # [x, z, degrees it looks]
	var at := lv.ground(q)
	var tower := _hub(at)
	tower.rotation.y = deg_to_rad(q[2])
	_part(tower, _rod(1.7, 5.2, 1.15, 8), _solid(Color(0.66, 0.56, 0.42)), Vector3(0, 2.6, 0))
	_part(tower, _rod(1.75, 0.35, 1.75, 8), _solid(ROCK), Vector3(0, 0.15, 0))
	_part(tower, _rod(1.55, 1.5, 0.05, 8), _solid(Color(0.42, 0.18, 0.10)), Vector3(0, 5.9, 0))
	_part(tower, _box(0.95, 1.7, 0.2), _solid(WOOD), Vector3(0, 0.95, 1.55))
	_part(tower, _rod(0.14, 1.4), _solid(WOOD), Vector3(0, 4.7, 1.5), Vector3(PI / 2, 0, 0))
	var wheel := Node3D.new()
	wheel.position = Vector3(0, 4.7, 2.15)
	tower.add_child(wheel)
	_part(wheel, _rod(0.3, 0.3), _solid(BRONZE, 0.6, 0.4), Vector3.ZERO, Vector3(PI / 2, 0, 0))
	for i in 4:
		var arm := Node3D.new()
		arm.rotation.z = TAU * i / 4.0
		wheel.add_child(arm)
		_part(arm, _box(0.13, 3.1, 0.1), _solid(WOOD), Vector3(0, 1.6, 0))
		_part(arm, _box(0.95, 2.3, 0.04), _solid([Color(0.86, 0.78, 0.62), Color(0.80, 0.42, 0.16)][i % 2]), Vector3(0.5, 1.9, 0.02), Vector3(0, 0.25, 0))
		for j in 4:
			_part(arm, _box(1.0, 0.05, 0.07), _solid(WOOD), Vector3(0.5, 0.95 + j * 0.62, 0.05), Vector3(0, 0.25, 0))
	lv.world.add_box(Vector2(at.x, at.z), Vector2(1.45, 1.45), tower.rotation.y, at.y - 1.0, at.y + 5.4)
	var g: Array = where.gate # [x, z, degrees, width]: the mill lifts it
	mill = {"at": at, "wheel": wheel, "spin": 0.0, "k": 0.0}
	mill.merge(_portcullis(g))
	var b: Array = where.boat # [from x, z, to x, z]
	_boat(Vector2(b[0], b[1]), Vector2(b[2], b[3]))


## A gate of beams between two posts, that sinks into the ground: {gate, box, y}
func _portcullis(g: Array) -> Dictionary:
	var at := lv.ground(g)
	var frame := _hub(at)
	frame.rotation.y = deg_to_rad(g[2])
	var wide: float = g[3]
	for s in [-1.0, 1.0]:
		_part(frame, _box(0.7, 3.6, 0.8), _solid(ROCK), Vector3(s * (wide * 0.5 + 0.35), 1.6, 0))
		_part(frame, _box(0.9, 0.25, 1.0), _solid(BRONZE, 0.7, 0.4), Vector3(s * (wide * 0.5 + 0.35), 3.45, 0))
		var c := Vector3(s * (wide * 0.5 + 0.35), 0, 0).rotated(Vector3.UP, frame.rotation.y)
		lv.world.add_box(Vector2(at.x + c.x, at.z + c.z), Vector2(0.35, 0.4), frame.rotation.y, at.y - 1.0, at.y + 3.4)
	var gate := Node3D.new()
	frame.add_child(gate)
	for i in int(wide / 0.42) + 1:
		_part(gate, _box(0.16, 2.8, 0.16), _solid(WOOD), Vector3(-wide * 0.5 + 0.1 + i * 0.42, 1.4, 0))
	for y in [0.6, 2.1]:
		_part(gate, _box(wide, 0.18, 0.24), _solid(BRONZE.darkened(0.2), 0.7, 0.4), Vector3(0, y, 0))
	var box: Object = lv.world.add_box(Vector2(at.x, at.z), Vector2(wide * 0.5, 0.25), frame.rotation.y, at.y - 1.0, at.y + 2.8)
	return {"gate": gate, "box": box, "y": at.y, "up": 0.0}


## 0: shut, 1: sunk into the ground.
func _sink(m: Dictionary, to: float, dt: float) -> void:
	m.up = move_toward(m.up, to, dt * (0.7 if to > m.up else 0.25))
	m.gate.position.y = -3.0 * m.up
	m.box.y1 = m.y + 2.8 - 3.0 * m.up


func _boat(a: Vector2, b: Vector2) -> void:
	var n := _hub(Vector3(a.x, SliceCountry.WATER, a.y))
	n.rotation.y = atan2(b.x - a.x, b.y - a.y)
	var hull := _part(n, SliceProps._hull(5.6, 2.1, 0.75), _solid(WOOD.lightened(0.08)), Vector3(0, -0.12, 0), Vector3(0, PI / 2, 0))
	hull.name = "Hull"
	_part(n, _box(1.5, 0.08, 3.6), _solid(Color(0.48, 0.33, 0.20)), Vector3(0, 0.30, 0))
	_part(n, _rod(0.09, 4.4, 0.06), _solid(WOOD), Vector3(0, 2.4, 0.5))
	_part(n, _rod(0.06, 2.7), _solid(WOOD), Vector3(0, 4.0, 0.5), Vector3(0, 0, PI / 2))
	var sail := SurfaceTool.new() # it fills when the wind comes
	sail.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 8
	for j in N + 1:
		for i in N + 1:
			var u := float(i) / N
			var v := float(j) / N
			sail.set_uv(Vector2(u, v))
			sail.add_vertex(Vector3((u - 0.5) * lerpf(2.5, 2.1, v), 4.0 - v * 2.7, 0.0))
	for j in N:
		for i in N:
			var k := j * (N + 1) + i
			for x in [k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1]:
				sail.add_index(x)
	sail.generate_normals()
	var cloth := _paint("shader_type spatial;\nrender_mode cull_disabled;\nuniform sampler2D noise;\nuniform float full = 0.0;\nvoid vertex() {\n\tfloat s = sin(UV.x * 3.1416) * sin(UV.y * 3.1416);\n\tVERTEX.z += s * (0.12 + 0.75 * full) + sin(TIME * (3.0 + full * 6.0) + UV.y * 5.0 + UV.x * 3.0) * 0.05 * (1.0 - UV.y * 0.3);\n}\nvoid fragment() {\n\tfloat stripe = step(0.5, fract(UV.x * 3.5));\n\tALBEDO = mix(vec3(0.72, 0.62, 0.42), vec3(0.66, 0.17, 0.05), stripe) * (0.85 + 0.15 * sin(UV.y * 40.0));\n\tROUGHNESS = 0.95;\n\tBACKLIGHT = ALBEDO * 0.4;\n}")
	var s := _part(n, sail.commit(), cloth, Vector3(0, 0, 0.56))
	s.set_meta("dressed", true)
	var y := SliceCountry.WATER
	var box: Object = lv.world.add_box(a, Vector2(0.8, 2.1), n.rotation.y, y - 0.4, y + 0.36)
	boat = {"node": n, "box": box, "a": a, "b": b, "k": 0.0, "v": 0.0, "idle": 0.0, "sail": cloth, "full": 0.0}


func blown(from: Vector3, dir: Vector3, reach: float, arc: float) -> void:
	var share := func(p: Vector3, wide: float) -> float:
		var to := (p - from) * Vector3(1, 0, 1)
		if to.length() - wide > reach or to.length() > wide + 1.0 and rad_to_deg(dir.angle_to(to)) > arc * 0.5 + 8.0:
			return 0.0
		return 1.0 - 0.4 * clampf(to.length() / reach, 0.0, 1.0)
	for s in smoke:
		var k: float = share.call(s.at, 2.5)
		if k > 0.0:
			var side: Vector3 = (s.at - from) * Vector3(1, 0, 1)
			s.v = (dir * 1.4 + side.normalized() * 0.7) * randf_range(8.0, 13.0) + Vector3.UP * randf_range(0.5, 2.5)
			s.back = 22.0 + randf() * 5.0
	if share.call(mill.at, 2.5) > 0.0:
		mill.spin = 9.0
		lv.audio.play_at("swing2", mill.at, 0.0, 0.35)
	var me: bool = lv.hero.position.distance_to(boat.node.position) < 3.2 and aboard(lv.hero.position)
	if me or share.call(boat.node.position, 2.5) > 0.0: # from the deck too: he blows into his own sail
		var way := Vector3(boat.b.x - boat.a.x, 0, boat.b.y - boat.a.y).normalized()
		boat.v += signf(way.dot(dir) + 0.001) * (7.5 if absf(way.dot(dir)) > 0.3 else 0.0)
		boat.full = 1.0
		boat.idle = 0.0


func aboard(p: Vector3) -> bool:
	var q: Vector2 = boat.box.local(p).abs()
	return q.x < 1.1 and q.y < 2.4 and absf(p.y - boat.box.y1) < 0.7


# ------------------------------------------------------------------ for the twin
func _twin_things() -> void:
	for p in where.plates:
		var at := lv.ground(p)
		var n := _hub(at)
		_part(n, _rod(1.25, 0.12, 1.2, 8), _solid(ROCK.darkened(0.25)), Vector3(0, 0.03, 0))
		var top := _part(n, _rod(0.95, 0.2, 0.9, 8), _solid(BRONZE, 0.6, 0.45, 0.05), Vector3(0, 0.12, 0))
		plates.append({"at": at, "node": top, "low": 0.0, "mat": top.material_override})
	door = _portcullis(where.door)
	door.held = 0.0


func _stood_on(p: Vector3) -> bool:
	var who: Array = [lv.hero.position]
	if is_instance_valid(lv.gifts.twin):
		who.append(lv.gifts.twin.position)
	return who.any(func(q): return Vector2(q.x - p.x, q.z - p.z).length() < 1.15 and absf(q.y - p.y) < 0.8)


# ------------------------------------------------------------------ every frame
func _process(dt: float) -> void:
	if lv == null or lv.mode != "play":
		return
	_tick_light(dt)
	_tick_wind(dt)
	var all := true
	for p in plates:
		var on := _stood_on(p.at)
		if on and p.low < 0.1:
			lv.audio.play_at("click", p.at, 2.0, 0.6)
		p.low = move_toward(p.low, 1.0 if on else 0.0, dt * 5.0)
		p.node.position.y = 0.12 - 0.09 * p.low
		p.mat.emission_energy_multiplier = 0.05 + 1.2 * p.low
		all = all and on
	if all and door.held <= 0.0:
		lv.audio.play_at("slam", lv.ground(where.door), -4.0, 0.6)
	door.held = 6.0 if all else maxf(0.0, door.held - dt)
	_sink(door, 1.0 if door.held > 0.0 else 0.0, dt)


func _tick_light(dt: float) -> void:
	var h := lv.hero
	for m in mirrors:
		m.glow = maxf(0.0, m.glow - dt * 0.35)
		(m.face as StandardMaterial3D).emission_energy_multiplier = 0.12 + 3.0 * m.glow
		m.node.rotation.y = lerp_angle(m.node.rotation.y, m.yaw, 1.0 - exp(-10.0 * dt))
		if h.position.distance_to(m.at) < 2.0:
			lv.tip = "[s_interact]  Turn the mirror"
			if Input.is_action_just_pressed("s_interact"):
				m.yaw = wrapf(m.yaw + PI / 4.0, -PI, PI)
				lv.audio.play_at("click", m.at, 0.0, 0.7)
	if veil.goes:
		veil.gone = minf(1.0, veil.gone + dt * 0.7)
		veil.mat.set_shader_parameter("gone", veil.gone)
		if randf() < dt * 30.0:
			SliceBits.of(lv).throw("glow", 5, veil.at + Vector3(0, 1.2, 0), {"spread": 180.0, "speed": [0.3, 1.5], "round": veil.wide * 0.5, "high": 1.2, "fall": -1.0, "life": [0.6, 1.4], "size": [0.03, 0.07], "colours": [Color(3.0, 1.8, 0.6), Color(1.4, 0.8, 2.6)]})
		if veil.box and veil.gone > 0.55:
			lv.world.boxes.erase(veil.box)
			veil.box = null
		if veil.gone >= 1.0:
			veil.node.visible = false
			veil.goes = false
			veil.back = 25.0
	elif veil.box == null:
		veil.back -= dt
		if veil.back <= 0.0 and not _near_veil(h.position, 3.0):
			_wall_up()
	if spring.goes:
		spring.clean = minf(1.0, spring.clean + dt * 0.8)
		if spring.clean >= 1.0:
			spring.goes = false
			spring.back = 25.0
	elif spring.clean > 0.0:
		spring.back -= dt
		if spring.back <= 0.0:
			spring.clean = maxf(0.0, spring.clean - dt * 0.4)
	spring.mat.set_shader_parameter("clean", spring.clean)
	spring.puff -= dt
	if spring.puff <= 0.0 and h.position.distance_to(spring.at) < 25.0: # foul vapour, or clean light
		spring.puff = 0.35
		if spring.clean < 0.5:
			SliceBits.of(lv).throw("puff", 2, spring.at + Vector3(0, 0.35, 0), {"spread": 30.0, "speed": [0.2, 0.7], "round": 0.8, "fall": -0.5, "drag": 0.8, "life": [1.0, 2.2], "size": [0.2, 0.5], "colours": [Color(0.20, 0.08, 0.26), Color(0.10, 0.05, 0.13)]})
		else:
			SliceBits.of(lv).throw("glow", 4, spring.at + Vector3(0, 0.35, 0), {"spread": 30.0, "speed": [0.3, 1.2], "round": 1.0, "fall": -0.5, "life": [0.8, 1.8], "size": [0.02, 0.05], "colours": [Color(1.4, 2.6, 2.6)]})
	stone.lit = maxf(0.0, stone.lit - dt)
	var k := clampf(stone.lit, 0.0, 1.0)
	stone.gem.rotation.y += dt * (0.2 + 1.5 * k)
	stone.gem.position.y = 1.5 + 0.25 * k + 0.06 * sin(lv.elapsed * 1.6) * k
	stone.mat.albedo_color = Color(0.24, 0.14, 0.08).lerp(Color(1.0, 0.72, 0.30), k)
	stone.mat.emission = Color(1.0, 0.66, 0.25)
	stone.mat.emission_energy_multiplier = 0.03 + 3.2 * k
	stone.light.light_energy = 8.0 * k


func _tick_wind(dt: float) -> void:
	for s in smoke:
		if s.back > 0.0:
			s.back -= dt
			s.node.position += s.v * dt
			s.v *= exp(-1.1 * dt)
			s.k = maxf(0.0, s.k - dt * 1.1)
			if s.back <= 0.0:
				s.node.position = s.at
		else:
			s.k = minf(1.0, s.k + dt * 0.3)
			s.node.position = s.at + Vector3(sin(lv.elapsed * 0.4 + s.luck), 0.3 * sin(lv.elapsed * 0.6 + s.luck * 2.0), cos(lv.elapsed * 0.35 + s.luck)) * 0.45
		s.node.transparency = 1.0 - s.k
		s.node.visible = s.k > 0.01
	mill.spin = move_toward(mill.spin, 0.12, dt * 1.1)
	mill.wheel.rotation.z -= mill.spin * dt
	_sink(mill, 1.0 if mill.spin > 1.0 else 0.0, dt)
	# the boat runs before the wind, and drifts back when nobody is aboard
	var long: float = boat.a.distance_to(boat.b)
	var way: Vector2 = (boat.b - boat.a) / long
	var was: Vector2 = boat.box.c
	var on := aboard(lv.hero.position) and lv.hero.mover.state in ["ground", "air"]
	boat.idle += dt
	if boat.idle > 14.0 and not on:
		boat.v = -2.0 if boat.k > 0.02 else 0.0
	boat.v = move_toward(boat.v, 0.0, dt * 1.3) if absf(boat.v) <= 9.0 else signf(boat.v) * 9.0
	boat.k = clampf(boat.k + boat.v * dt / long, 0.0, 1.0)
	if boat.k <= 0.0 or boat.k >= 1.0:
		boat.v = 0.0
	boat.full = move_toward(boat.full, clampf(absf(boat.v) / 6.0, 0.0, 1.0), dt * 0.8)
	boat.sail.set_shader_parameter("full", boat.full)
	var at: Vector2 = boat.a + way * long * boat.k
	var by := at - was
	boat.box.c = at
	lv.world.moved(boat.box)
	boat.node.position = Vector3(at.x, SliceCountry.WATER + 0.05 * sin(lv.elapsed * 1.4), at.y)
	boat.node.rotation.z = 0.03 * sin(lv.elapsed * 1.1)
	boat.node.rotation.x = -0.02 * boat.v * 0.3
	if on and by.length() > 0.0: # it takes him with it
		var h := lv.hero
		h.mover.pos += Vector3(by.x, 0, by.y)
		h.position += Vector3(by.x, 0, by.y)
	if absf(boat.v) > 1.0 and randf() < dt * 40.0:
		SliceBits.of(lv).throw("drop", 5, boat.node.position + Vector3(way.x, 0.1, way.y) * 2.6 * signf(boat.v), {"spread": 60.0, "speed": [1.0, 3.0], "round": 0.5, "fall": 11.0, "life": [0.3, 0.7], "size": [0.04, 0.1], "colours": [Color(0.86, 0.97, 1.0)]})

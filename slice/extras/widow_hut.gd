extends SliceExtra
## The hut of the fisherman's widow in The Waiting Fires: earthen walls, a deep thatch, nets drying. In the window that
## looks out to sea a lamp burns for a man who never came home; three shells lie beside it.
## "at": the hut, "turn": where its window looks; "after": the step in which Angada pours his oil into the lamp. From
## then on he has Agni's fire. "gives": false: only the hut.
## In the hut's own directions: the window at z = -2.1, whoever stands before it at [0, 0, -3.1].

const HX := 2.6
const HZ := 2.0
const WALL := 2.25
const SILL := Vector3(-0.1, 1.02, -2.12)
const EARTH := """
shader_type spatial;
#include "res://slice/veil_window.gdshaderinc"
uniform sampler2D a : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tint = vec3(1.0);
uniform float swell = 0.05;
varying vec3 p;
varying vec3 q;
varying float up;
uniform float ground = 0.0;
float h(vec3 v) { return fract(sin(dot(v, vec3(41.3, 289.1, 113.7))) * 43758.5); }
float n3(vec3 v) {
	vec3 i = floor(v); vec3 f = fract(v); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z);
}
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 o = vec3(n3(w * 1.6), n3(w * 1.6 + 31.0), n3(w * 1.6 + 67.0)) - 0.5; // by its place alone, so that joints stay closed
	VERTEX += transpose(mat3(MODEL_MATRIX)) * o * swell * 2.0;
	p = w; q = abs(mat3(MODEL_MATRIX) * NORMAL); up = w.y - ground;
}
void fragment() {
	if (veil_open((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, FRAGCOORD.xy)) discard; // it opens before him (veil.gd)
	vec2 u = q.y > 0.6 ? p.xz : q.x > 0.5 ? p.zy : p.xy;
	vec3 c = texture(a, u * 0.55).rgb * tint;
	float low = smoothstep(0.75, 0.1, up + n3(p * 4.0) * 0.4);
	c *= mix(1.0, 0.62, clamp(low, 0.0, 1.0)); // damp has crept up from the ground
	c *= 0.86 + 0.28 * n3(p * 2.2);
	ALBEDO = c;
	NORMAL_MAP = texture(n, u * 0.55).rgb;
	NORMAL_MAP_DEPTH = 0.7;
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
}
"""
const THATCH := """
shader_type spatial;
#include "res://slice/veil_window.gdshaderinc"
render_mode cull_disabled;
varying vec3 p;
float h(vec2 v) { return fract(sin(dot(v, vec2(41.3, 289.1))) * 43758.5); }
float n2(vec2 v) { vec2 i = floor(v); vec2 f = fract(v); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1,0)), f.x), mix(h(i + vec2(0,1)), h(i + vec2(1,1)), f.x), f.y); }
void vertex() { p = VERTEX; }
void fragment() { // UV.x: metres along the eaves, UV.y: 0 at the ridge side of this layer, 1 at its ragged lower edge
	if (veil_open((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, FRAGCOORD.xy)) discard; // it opens before him (veil.gd)
	float straw = n2(vec2(UV.x * 62.0, UV.y * 3.0)) * 0.6 + n2(vec2(UV.x * 27.0 + 9.0, UV.y * 1.6)) * 0.4;
	float rag = 0.86 + 0.14 * n2(vec2(UV.x * 24.0, 2.0)) - 0.10 * h(vec2(floor(UV.x * 90.0), 4.0));
	if (UV.y > rag) discard;
	vec3 c = mix(vec3(0.20, 0.14, 0.075), vec3(0.50, 0.40, 0.23), straw);
	c = mix(c, vec3(0.22, 0.22, 0.16), 0.55 * smoothstep(0.45, 0.8, n2(p.xz * 1.1 + p.y)));
	c *= mix(0.55, 1.0, smoothstep(0.0, 0.35, UV.y)); // under the layer above
	if (!FRONT_FACING) c *= 0.4;
	ALBEDO = c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
	NORMAL_MAP = vec3(0.5 + 0.5 * (straw - 0.5), 0.5, 1.0);
}
"""

var flame: Node3D
var held := []
var _given := false
var _lean := Vector3.ZERO
var _glow: OmniLight3D


func first() -> Dictionary:
	return {"turn": 0.0, "after": "", "gives": true}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 6.5


func shape(w: SliceWorld) -> void: # level ground under it
	var y := w.height(d.at[0], d.at[1])
	for j in range(int(d.at[1]) - 8, int(d.at[1]) + 9):
		for i in range(int(d.at[0]) - 8, int(d.at[0]) + 9):
			var k := 1.0 - smoothstep(4.2, 7.0, Vector2(i - d.at[0], j - d.at[1]).length())
			var at := (j - w.z0) * (w.wide + 1) + i - w.x0
			if i >= w.x0 and j >= w.z0 and i <= w.x0 + w.wide and j <= w.z0 + w.deep:
				w.heights[at] = lerpf(w.heights[at], y, k)


func begin() -> void:
	global_position = lv.ground(d.at)
	rotation.y = deg_to_rad(d.turn)
	var tex := SliceLevel.ENV + "%s/%s_%s_1k.jpg"
	var earth := ShaderMaterial.new()
	earth.shader = Shader.new()
	earth.shader.code = EARTH
	earth.set_shader_parameter("a", load(tex % ["mud_cracked_dry_03", "mud_cracked_dry_03", "diff"]))
	earth.set_shader_parameter("n", load(tex % ["mud_cracked_dry_03", "mud_cracked_dry_03", "nor_gl"]))
	earth.set_shader_parameter("tint", Vector3(0.80, 0.60, 0.45))
	earth.set_shader_parameter("ground", global_position.y)
	const T := 0.32
	# a plinth, four walls; the window and the door are left open
	_block(Vector3(0, -0.15, 0), Vector3(HX * 2 + 1.0, 0.62, HZ * 2 + 1.0), earth)
	_block(Vector3(-(HX + 0.6) * 0.5 - 0.05, WALL * 0.5, -HZ), Vector3(HX - 0.6 + 0.1, WALL, T), earth)
	_block(Vector3((HX + 0.4) * 0.5 + 0.05, WALL * 0.5, -HZ), Vector3(HX - 0.4 + 0.1, WALL, T), earth)
	_block(Vector3(-0.1, 0.5, -HZ), Vector3(1.05, 1.0, T), earth)
	_block(Vector3(-0.1, WALL - 0.17, -HZ), Vector3(1.05, 0.38, T), earth)
	for s in [-1.0, 1.0]:
		_block(Vector3(s * HX, WALL * 0.5, 0), Vector3(T, WALL, HZ * 2 + T), earth)
	_block(Vector3(-1.05, WALL * 0.5, HZ), Vector3(HX * 2 - 2.1, WALL, T), earth)
	_block(Vector3(2.05, WALL * 0.5, HZ), Vector3(1.1, WALL, T), earth)
	_block(Vector3(0.95, WALL - 0.12, HZ), Vector3(1.2, 0.28, T), earth)
	var wood := SliceArsenal._mat(Color(0.30, 0.215, 0.14), 0.95)
	_rod(Vector3(-0.72, 1.005, -HZ - 0.06), Vector3(0.52, 1.005, -HZ - 0.06), 0.05, wood)
	_rod(Vector3(-0.72, 1.92, -HZ - 0.06), Vector3(0.52, 1.92, -HZ - 0.06), 0.045, wood)
	var sill := BoxMesh.new()
	sill.size = Vector3(1.12, 0.05, 0.42)
	_mesh(sill, wood, Vector3(-0.1, 0.995, -HZ - 0.05))
	for x in [-HX - 0.35, HX + 0.35]: # posts that carry the eaves over the front
		_rod(Vector3(x, -0.4, -HZ - 0.95), Vector3(x + 0.03, WALL - 0.02, -HZ - 0.95), 0.07, wood)
	_rod(Vector3(-HX - 0.6, WALL - 0.04, -HZ - 0.95), Vector3(HX + 0.6, WALL - 0.04, -HZ - 0.95), 0.06, wood)
	_roof()
	_nets(wood)
	_lamp()
	# solid: the walls as one, the roof to sit on
	var solid := [[Vector3.ZERO, Vector2(HX + 0.2, HZ + 0.2), -0.5, WALL]]
	for k in [0.2, 0.4, 0.6, 0.8, 1.0]: # the thatch rises in five low steps, so that his feet stand on the straw
		var up := lerpf(4.05, WALL - 0.12, k - 0.1) + 0.06
		solid.append([Vector3.ZERO, Vector2(lerpf(1.15, HX + 0.75, k), (HZ + 1.05) * k), up - 0.45, up])
	for b in solid:
		held.append(lv.world.add_box(Vector2(global_position.x, global_position.z), b[1], global_rotation.y, global_position.y + b[2], global_position.y + b[3]))


func _mesh(m: Mesh, mat: Material, at: Vector3) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	o.mesh = m
	o.material_override = mat
	o.position = at
	o.set_meta("dressed", true)
	add_child(o)
	return o


func _block(at: Vector3, size: Vector3, mat: Material) -> void:
	var b := BoxMesh.new()
	b.size = size
	b.subdivide_width = int(size.x / 0.25)
	b.subdivide_height = int(size.y / 0.25)
	b.subdivide_depth = int(size.z / 0.25)
	_mesh(b, mat, at)


func _rod(a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r * 0.85
	c.bottom_radius = r
	c.height = a.distance_to(b)
	c.radial_segments = 8
	var o := _mesh(c, mat, (a + b) * 0.5)
	o.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))


## Three layers of palm thatch, each hanging over the one below.
func _roof() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ex := HX + 0.75
	var ez := HZ + 1.05
	const TOP := 4.05
	const LOW := WALL - 0.12
	const RIDGE := 1.15 ## half its length
	for layer in 3:
		var k0 := maxf(0.0, layer / 3.0 - 0.04)
		var k1 := (layer + 1) / 3.0 + 0.06
		var out := 0.05 * (2 - layer) + 0.02
		for side in 4:
			var n := 26
			for i in n:
				var q := []
				for c in [[i, k0], [i + 1, k0], [i + 1, k1], [i, k1]]:
					q.append(_slope(side, float(c[0]) / n, c[1], ex, ez, TOP, LOW, RIDGE) + Vector3(0, out, 0))
				var long := (ex if side % 2 == 0 else ez) * 2.0
				var uv := [Vector2(i, 0), Vector2(i + 1, 0), Vector2(i + 1, 1), Vector2(i, 1)]
				var nor: Vector3 = ((q[2] - q[0]) as Vector3).cross(q[1] - q[0]).normalized()
				if nor.y < 0.0:
					nor = -nor
				for v in [0, 1, 2, 0, 2, 3]:
					st.set_normal(nor)
					st.set_tangent(Plane((q[1] - q[0] + (q[2] - q[3]) as Vector3).normalized(), 1.0))
					st.set_uv(Vector2(uv[v].x / n * long + side * 7.0 + layer * 3.0, uv[v].y))
					st.add_vertex(q[v])
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = THATCH
	_mesh(st.commit(), mat, Vector3.ZERO)
	var rope := SliceArsenal._mat(Color(0.34, 0.25, 0.14), 0.95)
	_rod(Vector3(-RIDGE - 0.15, TOP + 0.09, 0), Vector3(RIDGE + 0.15, TOP + 0.09, 0), 0.10, rope)
	for i in 5:
		var x := (i - 2) * 0.52
		_rod(Vector3(x - 0.12, TOP + 0.05, -0.24), Vector3(x + 0.12, TOP + 0.36, 0.05), 0.03, rope)
		_rod(Vector3(x + 0.12, TOP + 0.05, 0.24), Vector3(x - 0.12, TOP + 0.36, -0.05), 0.03, rope)


static func _slope(side: int, u: float, k: float, ex: float, ez: float, top: float, low: float, ridge: float) -> Vector3:
	var s := u * 2.0 - 1.0
	var a: Vector3
	var b: Vector3
	match side:
		0:
			a = Vector3(s * ridge, top, 0)
			b = Vector3(s * ex, low, -ez)
		1:
			a = Vector3(ridge, top, 0)
			b = Vector3(ex, low, s * ez)
		2:
			a = Vector3(-s * ridge, top, 0)
			b = Vector3(-s * ex, low, ez)
		_:
			a = Vector3(-ridge, top, 0)
			b = Vector3(-ex, low, -s * ez)
	return a.lerp(b, k) - Vector3(0, sin(k * PI) * 0.10, 0)


## A net hung up to dry along the left of the front, its floats, two oars, a jar.
func _nets(wood: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_LINES)
	const N := 13
	var at := func(i: int, j: int) -> Vector3:
		return Vector3(-HX - 0.3 + i * 0.13, WALL - 0.08 - j * 0.125 - 0.10 * sin(i * 0.55) * (j / 8.0), -HZ - 0.95 + 0.05 * sin(i * 0.8 + j * 0.4) * (j / 6.0))
	for i in N:
		for j in N:
			for o in [[1, 1], [-1, 1]]:
				var i2: int = i + o[0]
				if i2 >= 0 and i2 < N and j + 1 < N:
					st.add_vertex(at.call(i, j))
					st.add_vertex(at.call(i2, j + 1))
	var line := StandardMaterial3D.new()
	line.albedo_color = Color(0.55, 0.49, 0.38)
	line.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	_mesh(st.commit(), line, Vector3.ZERO)
	for i in 5:
		var s := SphereMesh.new()
		s.radius = 0.055
		s.height = 0.10
		s.radial_segments = 8
		s.rings = 4
		_mesh(s, wood, at.call(i * 3, 12) as Vector3)
	for x in [1.75, 1.98]:
		_rod(Vector3(x, -0.05, -HZ - 0.62), Vector3(x + 0.12, 2.15, -HZ - 0.26), 0.035, wood)
		var blade := SphereMesh.new()
		blade.radius = 0.5
		blade.height = 1.0
		var b := _mesh(blade, wood, Vector3(x + 0.12, 2.0, -HZ - 0.27))
		b.scale = Vector3(0.2, 0.55, 0.05)
	var pot := _mesh(load("res://slice/extras/fires.gd").turned([[0.0, 0.0], [0.2, 0.02], [0.34, 0.26], [0.32, 0.46], [0.17, 0.6], [0.15, 0.68], [0.22, 0.74], [0.17, 0.72], [0.0, 0.66]], 20), SliceArsenal._mat(Color(0.46, 0.22, 0.12), 0.75), Vector3(1.2, 0.14, -HZ - 0.65))
	pot.rotation.y = 0.6


func _lamp() -> void:
	var turned: Callable = load("res://slice/extras/fires.gd").turned
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.52, 0.34, 0.12)
	brass.metallic = 0.8
	brass.roughness = 0.45
	_mesh(turned.call([[0.0, 0.0], [0.075, 0.005], [0.06, 0.025], [0.022, 0.045], [0.02, 0.085], [0.055, 0.105], [0.088, 0.135], [0.095, 0.15], [0.085, 0.146], [0.0, 0.125]], 18), brass, SILL)
	flame = SliceFx.fire(0.11, false)
	flame.position = SILL + Vector3(0, 0.185, 0)
	add_child(flame)
	_glow = OmniLight3D.new()
	_glow.light_color = Color(1.0, 0.60, 0.26)
	_glow.light_energy = 0.8
	_glow.omni_range = 6.0
	_glow.omni_attenuation = 1.2
	_glow.position = SILL + Vector3(0, 0.34, -0.12)
	add_child(_glow)
	var room := _glow.duplicate() as OmniLight3D # the room behind it
	room.position = Vector3(0, 1.5, 0.2)
	room.light_energy = 0.45
	add_child(room)
	for i in 3: # one for each child, or for each year: nobody says it
		var shell := SphereMesh.new()
		shell.radius = 0.045
		shell.height = 0.05
		shell.radial_segments = 9
		shell.rings = 3
		shell.is_hemisphere = true
		var s := _mesh(shell, SliceArsenal._mat([Color(0.62, 0.50, 0.42), Color(0.60, 0.40, 0.33), Color(0.60, 0.57, 0.50)][i], 0.35), SILL + Vector3(0.19 + i * 0.105, 0.0, -0.05 + 0.035 * (i % 2)))
		s.scale = Vector3(1.0, 1.0, 0.78 + 0.1 * i)
		s.rotation.y = i * 1.3


## The flame turns towards whoever stands before it, as somebody turns his head.
func _process(dt: float) -> void:
	if flame == null or lv.hero == null:
		return
	var to := to_local(lv.hero.global_position) - flame.position
	var near := Vector2(to.x, to.z).length() < 2.2
	_lean = _lean.lerp((to * Vector3(1, 0, 1)).normalized() * 0.38 if near else Vector3.ZERO, 1.0 - exp(-dt * 1.6))
	flame.basis = Basis(Quaternion(Vector3.UP, (Vector3.UP + _lean).normalized()))
	_glow.light_energy = 0.8 + 0.12 * sin(Time.get_ticks_msec() * 0.011) + 0.08 * sin(Time.get_ticks_msec() * 0.023)


func tick(_dt: float) -> void:
	if not _given and d.gives and d.after != "" and lv.story.holds(["done:" + d.after]):
		_given = true
		if not "agni" in lv.gifts.have:
			lv.gifts.grant("agni")

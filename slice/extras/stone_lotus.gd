class_name StoneLotus
extends Node3D
## A lotus of stone on a tall stem. In the light of the small sun its petals sink and carry whoever steps on them;
## in the dark it closes. While somebody stands on it, it stays open. Used by small_sun.gd and long_ray.gd.

const CODE := """
shader_type spatial;
render_mode cull_disabled;
uniform float open = 0.0;
uniform float lit = 0.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 spot;
varying float along;
varying float side;
vec3 place(float l, float w, float ang, float ring) {
	float len = 1.62 - ring * 0.40;
	float wide = (0.62 - ring * 0.13) * pow(sin(3.14159 * pow(clamp(l, 0.0, 1.0), 0.72) * 0.97 + 0.06), 0.8);
	float low = mix(0.02, 0.05 + ring * 0.10, step(0.5, ring));
	float a = mix(1.36 + ring * 0.05, low, open);
	float curl = mix(0.42, 0.06, open);
	float t = a + curl * l * 0.5;
	float r = 0.30 - ring * 0.05 + len * l * cos(t);
	float y = len * l * sin(t) + ring * 0.035 - abs(w) * abs(w) * 0.0 + (1.0 - open) * 0.10 * w * w;
	y += mix(0.0, 0.05, open) * (w * w - 0.5) * sin(l * 3.14);
	float x = wide * w;
	// closed, a petal bends round the bud
	r -= (1.0 - open) * x * x * 0.55;
	return vec3(cos(ang) * r - sin(ang) * x, y, sin(ang) * r + cos(ang) * x);
}
void vertex() {
	float l = UV.x; float w = UV.y; float ang = UV2.x; float ring = UV2.y;
	vec3 p = place(l, w, ang, ring);
	vec3 a = place(l + 0.04, w, ang, ring) - place(l - 0.04, w, ang, ring);
	vec3 b = place(l, w + 0.08, ang, ring) - place(l, w - 0.08, ang, ring);
	NORMAL = normalize(cross(b, a));
	VERTEX = p;
	spot = p; along = l; side = w;
}
void fragment() {
	float n = texture(noise, spot.xz * 0.45 + spot.y * 0.3).r;
	vec3 stone = mix(vec3(0.34, 0.30, 0.27), vec3(0.62, 0.56, 0.49), n);
	float rib = 1.0 - smoothstep(0.0, 0.05, abs(abs(side) - 0.42 * (1.0 - along)));
	float vein = 1.0 - smoothstep(0.03, 0.08, abs(side));
	float rim = smoothstep(0.80, 0.93, max(abs(side), along));
	stone *= 1.0 - 0.35 * rib;
	float gold = clamp(rim + vein * step(along, 0.86), 0.0, 1.0);
	ALBEDO = mix(stone, vec3(0.86, 0.58, 0.20), gold * 0.85);
	METALLIC = gold * 0.7;
	ROUGHNESS = mix(0.72, 0.32, gold);
	EMISSION = vec3(1.0, 0.62, 0.18) * gold * lit * 0.9;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
"""
const HALF := 1.5 ## he stands on a square of this half size
static var _mesh: ArrayMesh
static var _shader: Shader
var lv: SliceLevel
var open := 0.0
var held := 0.0 ## seconds somebody stood on it just now
var box: SliceWorld.Box
var strong := false ## the small sun only wakes it a little: it wants the long ray
var _mat: ShaderMaterial
var _lit := 0.0
var _top := 0.0


static func petals() -> ArrayMesh:
	if _mesh:
		return _mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const L := 7
	const W := 6
	for ring in 3:
		for k in 8:
			var ang := (k + ring * 0.5) * TAU / 8.0
			for i in L:
				for j in W:
					for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
						st.set_uv(Vector2((i + c.x) / L, (j + c.y) / W * 2.0 - 1.0))
						st.set_uv2(Vector2(ang, ring))
						st.set_normal(Vector3.UP)
						st.add_vertex(Vector3.ZERO)
	_mesh = st.commit()
	_mesh.custom_aabb = AABB(Vector3(-2, -0.3, -2), Vector3(4, 2.4, 4))
	_shader = Shader.new()
	_shader.code = CODE
	return _mesh


## `at`: where he stands on it; `deep`: metres of stem below.
func setup(level: SliceLevel, at: Vector3, deep: float, turn := 0.0) -> StoneLotus:
	lv = level
	position = at
	rotation.y = turn
	_top = at.y
	var flower := MeshInstance3D.new()
	flower.mesh = petals()
	_mat = ShaderMaterial.new()
	_mat.shader = _shader
	_mat.set_shader_parameter("noise", SliceRakshasa.noise())
	flower.material_override = _mat
	flower.set_meta("dressed", true)
	add_child(flower)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.42, 0.37, 0.32)
	stone.roughness = 0.8
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.80, 0.54, 0.20)
	gold.metallic = 0.75
	gold.roughness = 0.35
	_turned([[0.0, 0.02], [0.44, 0.02], [0.47, -0.02], [0.40, -0.12], [0.30, -0.22]], gold)
	var foot := -deep
	var pts := [[0.30, -0.20], [0.42, -0.34], [0.52, -0.44], [0.34, -0.56], [0.24, -0.75], [0.21, -2.2], [0.27, -2.35], [0.31, -2.45], [0.24, -2.6], [0.23, foot * 0.55], [0.30, foot * 0.55 - 0.1], [0.25, foot * 0.55 - 0.25], [0.32, foot + 1.6], [0.55, foot + 0.9], [0.95, foot + 0.4], [1.1, foot - 0.4]]
	_turned(pts, stone)
	box = lv.world.add_box(Vector2(at.x, at.z), Vector2(HALF, HALF), 0.0, at.y - 0.4, at.y - 0.4)
	_bear()
	return self


## A turned shape: [radius, height] from the top down.
func _turned(pts: Array, m: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 14
	for i in pts.size() - 1:
		for k in N:
			for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
				var a := (k + c.y) * TAU / N
				var q: Array = pts[i + c.x]
				st.add_vertex(Vector3(cos(a) * float(q[0]), q[1], sin(a) * float(q[0])))
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = m
	n.set_meta("dressed", true)
	add_child(n)


func over(p: Vector3) -> bool:
	return absf(p.x - position.x) < HALF + 0.15 and absf(p.z - position.z) < HALF + 0.15 and absf(p.y - _top) < 0.5


func bears() -> bool:
	return open > 0.45


func tick(dt: float, light: bool, near := false) -> void:
	held = maxf(held - dt, 0.0)
	if over(lv.hero.position) and lv.hero.mover.grounded():
		held = 0.25
	var was := open
	open = move_toward(open, 1.0 if light or held > 0.0 else 0.2 + 0.05 * sin(lv.elapsed * 3.0) if near else 0.0, dt * (3.2 if light else 1.3))
	_lit = move_toward(_lit, 1.0 if light else 0.3 if near else 0.0, dt * 2.5)
	if was < 0.45 and open >= 0.45 or was >= 0.45 and open < 0.45:
		lv.audio.play_at("click", global_position, -14.0, 0.6)
	if open != was or _lit > 0.0:
		_mat.set_shader_parameter("open", smoothstep(0.0, 1.0, open))
		_mat.set_shader_parameter("lit", _lit)
	_bear()


## Closed it is a bud no foot finds hold on: he slips off it.
func _bear() -> void:
	box.y1 = _top + 0.04 if bears() else _top - 30.0
	box.y0 = box.y1 - 0.4

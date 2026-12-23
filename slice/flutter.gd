class_name SliceFlutter
extends Node3D
## Butterflies over the flower beds. All of it happens in the shader: each one
## wanders round its flowers, lifts away from Angada as he walks through, and
## is gone where the land is sick.

const CELL := 20.0
const HUES := [Color(0.95, 0.42, 0.03), Color(0.10, 0.36, 0.85), Color(0.92, 0.82, 0.30), Color(0.85, 0.85, 0.80), Color(0.55, 0.12, 0.45)]

const CODE := """
shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "res://slice/mood.gdshaderinc"
global uniform vec3 hero_chest;
varying vec3 hue;
varying float wing;
void vertex() {
	float s = INSTANCE_CUSTOM.a * 6.2831;
	hue = INSTANCE_CUSTOM.rgb;
	vec3 home = MODEL_MATRIX[3].xyz;
	float t = TIME * 0.55 + s * 3.0;
	// now and then it rests on a flower
	float rest = smoothstep(0.55, 0.8, sin(t * 0.37 + s));
	vec3 way = vec3(sin(t * 1.1) + 0.5 * sin(t * 2.3 + s), 0.55 + 0.35 * sin(t * 1.7 + s), cos(t * 0.9 + s) + 0.5 * sin(t * 1.9));
	vec3 far = vec3(cos(t * 1.1) * 1.1 + 1.15 * cos(t * 2.3 + s), 0.0, -sin(t * 0.9 + s) * 0.9 + 0.95 * cos(t * 1.9));
	vec3 at = home + way * mix(vec3(1.3, 0.9, 1.3), vec3(1.3, 0.12, 1.3), rest);
	at.y += sin(TIME * 9.0 + s) * 0.05 * (1.0 - rest);
	vec2 off = at.xz - hero_chest.xz;
	float near = 1.0 - smoothstep(0.6, 2.4, length(off));
	at.xz += normalize(off + vec2(0.001)) * near * 1.3;
	at.y += near * 0.9;
	float beat = TIME * mix(17.0, 2.0, rest * (1.0 - near)) + s * 7.0;
	float a = mix(0.35, 1.25, 0.5 + 0.5 * sin(beat));
	wing = abs(VERTEX.x) * 14.0;
	vec3 v = vec3(sign(VERTEX.x) * cos(a) * abs(VERTEX.x), sin(a) * abs(VERTEX.x), VERTEX.z);
	vec2 f = normalize(far.xz + vec2(0.0001));
	v = vec3(v.x * f.y + v.z * f.x, v.y, -v.x * f.x + v.z * f.y);
	v *= 1.0 - max(smoothstep(0.1, 0.4, blight(home.xz)), max(smoothstep(0.05, 0.3, weather.x), smoothstep(0.2, 0.5, weather.w))); // nor in rain, nor at night
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + v, 1.0)).xyz;
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	ALBEDO = mix(hue, hue * 0.08, smoothstep(0.75, 0.95, wing));
	BACKLIGHT = hue * 0.5;
	ROUGHNESS = 1.0;
}
"""


func build(lv: SliceLevel, beds: PackedVector3Array) -> void:
	var sh := Shader.new()
	sh.code = CODE
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var mesh := _wings(mat)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var cells := {}
	for b in beds:
		cells.get_or_add(Vector2i(floori(b.x / CELL), floori(b.z / CELL)), []).append(b)
	for k in cells:
		var list: Array = cells[k]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = list.size() * 2
		for i in mm.instance_count:
			var at: Vector3 = list[i / 2] + Vector3(rng.randf_range(-0.8, 0.8), 0.25, rng.randf_range(-0.8, 0.8))
			mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.8, 1.25)), at))
			var c: Color = HUES[rng.randi() % HUES.size()]
			c.a = rng.randf()
			mm.set_instance_custom_data(i, c)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.extra_cull_margin = 4.0
		mi.visibility_range_end = 45.0
		add_child(mi)


## Fore and hind wing on each side.
func _wings(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0, 1.0]:
		for t in [[Vector2(0, 0.02), Vector2(0.075, 0.075), Vector2(0.068, 0.0)], [Vector2(0, 0.015), Vector2(0.068, 0.0), Vector2(0, -0.012)],
			[Vector2(0, 0.0), Vector2(0.055, -0.012), Vector2(0.042, -0.06)], [Vector2(0, 0.0), Vector2(0.042, -0.06), Vector2(0, -0.03)]]:
			for v in t:
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(v.x * s, 0, v.y))
	st.set_material(mat)
	return st.commit()

class_name SlicePond
extends Node3D
## Still water in the meadow, knee-deep: lotus on it, rushes round it, rings
## where Angada wades. The basin itself is dug in world.gd (PONDS).

const WATER := """
shader_type spatial;
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
uniform sampler2D ripple : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
global uniform vec3 hero_chest;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	float deep = clamp((VERTEX.z - vp.z / vp.w) / 0.95, 0.0, 1.0);
	vec3 n = mix(texture(ripple, wp.xz * 0.12 + TIME * vec2(0.010, 0.006)).rgb, texture(ripple, wp.xz * 0.27 - TIME * vec2(0.008, 0.013)).rgb, 0.5);
	// rings run out from his legs
	vec2 off = wp.xz - hero_chest.xz;
	float r = length(off);
	float wade = (1.0 - smoothstep(0.3, 2.6, r)) * (1.0 - smoothstep(1.2, 1.7, hero_chest.y - wp.y)) * step(0.0, hero_chest.y - wp.y);
	float ring = sin(r * 13.0 - TIME * 8.0) * wade;
	n.xy += normalize(off + vec2(0.001)) * ring * 0.22;
	float sick = blight(wp.xz);
	float rim = 1.0 - smoothstep(0.02, 0.13, deep);
	vec3 c = mix(vec3(0.045, 0.085, 0.030), vec3(0.006, 0.030, 0.020), deep);
	c = drained(c, sick * 0.8, vec3(0.9, 0.9, 1.0));
	ALBEDO = c + vec3(0.16, 0.18, 0.14) * (rim * 0.35 + max(ring, 0.0) * 0.45);
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 0.35;
	ROUGHNESS = 0.1;
	SPECULAR = 0.28;
	ALPHA = mix(0.35, 0.93, smoothstep(0.0, 0.8, deep));
}
"""

var lv: SliceLevel


func build(level: SliceLevel) -> void:
	lv = level
	var sh := Shader.new()
	sh.code = WATER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var t := NoiseTexture2D.new()
	t.noise = FastNoiseLite.new()
	t.noise.frequency = 0.012
	t.noise.fractal_octaves = 3
	t.seamless = true
	t.as_normal_map = true
	t.bump_strength = 5.0
	mat.set_shader_parameter("ripple", t)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in SliceWorld.PONDS.size():
		var p: Vector4 = SliceWorld.PONDS[i]
		var y: float = lv.world.pond_level[i]
		var mi := MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2.ONE * (p.z * 2.5 + 1.0)
		mi.mesh = q
		mi.material_override = mat
		mi.position = Vector3(p.x, y, p.y)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 60.0
		add_child(mi)
		# lotus in two or three rafts, open water between them
		for raft in 3:
			var a := raft * 2.3 + 0.6
			var mid := Vector2(p.x, p.y) + Vector2(cos(a), sin(a)) * p.z * 0.56
			for k in 5:
				var at := mid + Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * 1.25
				if lv.world.pond_at(at.x, at.y) > 0.7:
					lv._mm_add("k_lotus", Vector3(at.x, y + 0.02, at.y), rng.randf_range(0.55, 0.95), rng.randf() * TAU, true)
		# a few mossy stones at the edge
		for k in 7:
			var a := rng.randf() * TAU
			for step in 60:
				var at := Vector2(p.x, p.y) + Vector2(cos(a), sin(a)) * (p.z * 1.5 - step * 0.1)
				if lv.world.pond_at(at.x, at.y) > -0.42:
					at -= Vector2(cos(a), sin(a)) * -0.15
					lv._mm_add("rock_moss_set_01", Vector3(at.x, lv.height_at(at.x, at.y) - 0.12, at.y), rng.randf_range(0.25, 0.5), rng.randf() * TAU, true)
					break

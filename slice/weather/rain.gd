class_name SliceRain
extends Node3D
## What falls and floats in the air: rain, the small rings where drops strike,
## and fireflies. None of it is simulated: each drop is one thin quad whose
## place is worked out in the shader, so a downpour costs next to nothing.

const DROPS := [900, 1700, 2400] ## low, medium, high
const RINGS := [250, 500, 700]
const FLIES := 220

const LAND := """
uniform sampler2D land : filter_linear, repeat_disable; // heights of the land and the water
uniform vec4 lies; // its corner, its size
global uniform vec3 hero_chest;
uniform float wider = 1.0; // a camera that stands farther back sees more land: the field of drops grows with it
float ground(vec2 p) { return textureLod(land, (p - lies.xy + 0.5) / lies.zw, 0.0).r; }
vec4 luck(float a, float b) { return fract(sin(vec4(a * 12.9 + b * 78.2, a * 39.3 + b * 11.1, a * 73.1 + b * 52.2, a * 93.9 + b * 67.3)) * vec4(43758.5, 22578.1, 19642.3, 31415.9)); }
"""

const FALL := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform, fog_disabled;
//LAND
uniform float much = 0.0;
uniform vec4 tint : source_color = vec4(0.8, 0.88, 0.95, 0.3);
uniform vec2 slant = vec2(0.1, 0.05);
varying float fade;
void vertex() {
	float WIDE = 30.0 * wider;
	const float TALL = 17.0;
	vec4 r = INSTANCE_CUSTOM;
	float fast = mix(17.0, 23.0, r.w);
	// the box goes with him, but every drop falls straight through the world
	vec2 mid = mix(hero_chest.xz, CAMERA_POSITION_WORLD.xz, 0.3);
	float y = hero_chest.y + 13.0 - mod(r.z * TALL + TIME * fast, TALL);
	vec2 at = r.xy * WIDE + slant * (hero_chest.y + 13.0 - y);
	at = mid + mod(at - mid + WIDE * 0.5, WIDE) - WIDE * 0.5;
	vec3 along = normalize(vec3(slant.x, -1.0, slant.y));
	vec3 w = vec3(at.x, y, at.y);
	vec3 side = normalize(cross(along, w - CAMERA_POSITION_WORLD));
	float far = distance(w, CAMERA_POSITION_WORLD);
	w += along * VERTEX.y * mix(0.5, 0.95, r.w) + side * VERTEX.x * 0.0013 * far;
	fade = step(float(INSTANCE_ID), much * float(COUNT)) * step(ground(at) - 0.1, y) * smoothstep(3.0, 6.0, far);
	if (fade < 0.01) w = vec3(0.0, -900.0, 0.0);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
}
void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = tint.a * fade * smoothstep(0.0, 0.5, UV.y) * smoothstep(0.5, 0.2, abs(UV.x - 0.5));
}
"""

const RING := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform;
//LAND
uniform float much = 0.0;
uniform vec4 tint : source_color = vec4(0.8, 0.88, 0.95, 0.3);
varying float age;
void vertex() {
	float beat = TIME * 2.6 + INSTANCE_CUSTOM.x * 7.0;
	age = fract(beat);
	vec4 r = luck(float(INSTANCE_ID), mod(floor(beat), 211.0));
	// a place of the world: the field of them goes with him, each ring stays where its drop struck
	float field = 24.0 * wider;
	vec2 at = r.xy * field;
	at = hero_chest.xz + mod(at - hero_chest.xz + field * 0.5, field) - field * 0.5;
	float size = mix(0.02, 0.085, sqrt(age)) * mix(0.7, 1.3, r.z);
	float y = ground(at);
	// it lies on the slope
	vec3 n = normalize(vec3(y - ground(at + vec2(0.4, 0.0)), 0.4, y - ground(at + vec2(0.0, 0.4))));
	vec3 u = normalize(cross(n, vec3(0.0, 0.0, 1.0)));
	vec3 w = vec3(at.x, y + 0.04, at.y) + (u * VERTEX.x + cross(u, n) * VERTEX.y) * size * 2.0;
	if (float(INSTANCE_ID) > much * float(COUNT)) w = vec3(0.0, -900.0, 0.0);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float ring = smoothstep(0.55, 0.8, d) * smoothstep(1.0, 0.85, d);
	float drop = smoothstep(0.5, 0.0, d) * smoothstep(0.35, 0.0, age);
	ALBEDO = tint.rgb;
	ALPHA = max(ring, drop) * (1.0 - age) * tint.a * 1.5;
}
"""

const GLOW := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform, fog_disabled;
//LAND
uniform float much = 0.0;
varying float lit;
void vertex() {
	float WIDE = 34.0 * wider;
	vec4 r = INSTANCE_CUSTOM;
	float t = TIME * 0.35 + r.w * 40.0;
	vec2 at = r.xy * WIDE + vec2(sin(t * 1.3) + 0.5 * sin(t * 2.9), cos(t) + 0.5 * sin(t * 2.3)) * 1.1;
	at = hero_chest.xz + mod(at - hero_chest.xz + WIDE * 0.5, WIDE) - WIDE * 0.5;
	vec3 w = vec3(at.x, ground(at) + 0.35 + r.z * r.z * 2.6 + 0.25 * sin(t * 2.1), at.y);
	// they light up together in small companies, as fireflies do
	float beat = TIME * mix(0.32, 0.42, floor(r.w * 3.0) * 0.5) + r.w * 0.4 + floor(r.x * 3.0) * 0.33;
	lit = pow(max(sin(beat * 6.2831), 0.0), 3.0) * step(float(INSTANCE_ID), much * float(COUNT));
	lit *= 1.0 - smoothstep(WIDE * 0.36, WIDE * 0.5, max(abs(at.x - hero_chest.x), abs(at.y - hero_chest.z)));
	lit *= smoothstep(4.0, 9.0, distance(w, CAMERA_POSITION_WORLD)); // never a lamp before the lens
	vec3 v = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	v.xy += VERTEX.xy * 0.42;
	if (lit < 0.01) v = vec3(0.0, 0.0, 900.0);
	VERTEX = v;
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float heart = smoothstep(0.2, 0.05, d);
	ALBEDO = vec3(0.62, 1.0, 0.16) * (heart * 2.6 + pow(max(1.0 - d, 0.0), 3.0) * 0.55) * lit;
}
"""

var _mats := {}
var _nodes := {}
var _land: ImageTexture


func build(lv: SliceLevel) -> void:
	var w := lv.world
	var img := Image.create_from_data(w.wide + 1, w.deep + 1, false, Image.FORMAT_RF, _surface(lv).to_byte_array())
	_land = ImageTexture.create_from_image(img)
	var q := SliceLevel.quality
	for one in [["rain", FALL, DROPS[q]], ["rings", RING, RINGS[q]], ["flies", GLOW, FLIES]]:
		var sh := Shader.new()
		sh.code = one[1].replace("//LAND", "const int COUNT = %d;\n" % one[2] + LAND)
		var mat := ShaderMaterial.new()
		mat.shader = sh
		mat.set_shader_parameter("land", _land)
		mat.set_shader_parameter("lies", Vector4(w.x0, w.z0, w.wide + 1, w.deep + 1))
		var mesh := QuadMesh.new()
		mesh.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = one[2]
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		for i in one[2]:
			mm.set_instance_transform(i, Transform3D())
			mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-500, -100, -500), Vector3(1000, 300, 1000)) # it is wherever he is
		mi.visible = false
		add_child(mi)
		_mats[one[0]] = mat
		_nodes[one[0]] = mi


## The land, with water where there is water.
func _surface(lv: SliceLevel) -> PackedFloat32Array:
	var w := lv.world
	var out := w.heights.duplicate()
	for i in out.size():
		out[i] = maxf(out[i], SliceWorld.WATER)
	for k in lv.plan.ponds.size():
		var p: Vector4 = lv.plan.ponds[k]
		var far := ceili(p.z * 1.4)
		for z in range(int(p.y) - far, int(p.y) + far + 1):
			for x in range(int(p.x) - far, int(p.x) + far + 1):
				var i := (z - w.z0) * (w.wide + 1) + x - w.x0
				if x >= w.x0 and x <= w.x0 + w.wide and i >= 0 and i < out.size() and w.pond_at(x, z) > 0.0:
					out[i] = maxf(out[i], w.pond_level[k])
	for x: SliceExtra in lv.extras:
		var q: Rect2 = x.roofs()
		for j in range(maxi(int(q.position.y) - w.z0, 0), mini(int(q.end.y) - w.z0, w.deep) + 1 if q.has_area() else 0):
			for i in range(maxi(int(q.position.x) - w.x0, 0), mini(int(q.end.x) - w.x0, w.wide) + 1):
				var k := j * (w.wide + 1) + i
				out[k] = maxf(out[k], x.covers(w.x0 + i, w.z0 + j))
	return out


## The water has risen, or a roof was built.
func again(lv: SliceLevel) -> void:
	_land.update(Image.create_from_data(lv.world.wide + 1, lv.world.deep + 1, false, Image.FORMAT_RF, _surface(lv).to_byte_array()))


var shut := false ## a scene plays in a room of its own, high above the land: the land's rain and fireflies are not drawn there


func show_rain(now: Dictionary) -> void:
	for pair in [["rain", now.rain], ["rings", now.rain], ["flies", now.fireflies]]:
		_nodes[pair[0]].visible = pair[1] > 0.02 and not shut
		_mats[pair[0]].set_shader_parameter("much", pair[1])
		_mats[pair[0]].set_shader_parameter("wider", maxf(SliceLevel.own_dist, 1.0))
	if now.rain > 0.02:
		var col := Color(0.82, 0.90, 0.97).lerp(Color(0.34, 0.44, 0.68), now.night)
		col.a = 0.42
		_mats.rain.set_shader_parameter("tint", col)
		_mats.rings.set_shader_parameter("tint", col)
		_mats.rain.set_shader_parameter("slant", Vector2(0.8, 0.6) * 0.09 * now.wind)

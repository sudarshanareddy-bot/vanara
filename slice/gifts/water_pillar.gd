class_name SliceWaterPillar
extends Node3D
## A pillar of living water (Saagara, step 3): it turns, foams at its foot and crown, and
## bears what lies on it. rise() moves its top; end() lets it fall back into the sea.

const CODE := """
shader_type spatial;
render_mode blend_mix, cull_back, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float high = 0.1;
uniform float r = 1.6;
varying vec2 q;
varying float lid;
varying vec2 flat_;
void vertex() {
	float u = UV.y; // 0 at its foot, 1 on top
	float a = UV.x * 6.28318;
	float swell = 1.0 + 0.5 * pow(1.0 - u, 5.0) + 0.05 * smoothstep(0.8, 1.0, u);
	float wave = 0.06 * sin(a * 3.0 + u * high * 1.6 - TIME * 5.0) + 0.04 * sin(a * 5.0 - u * high * 2.3 - TIME * 7.0);
	float top = step(1.5, UV2.x); // the lid
	float w = r * (top > 0.5 ? 1.05 : swell + wave) * (top > 0.5 ? UV2.y : 1.0);
	VERTEX = vec3(cos(a) * w, u * high + (top > 0.5 ? 0.10 * sin(TIME * 6.0 + a * 2.0 + UV2.y * 4.0) + 0.12 * (1.0 - UV2.y) : 0.0), sin(a) * w);
	NORMAL = top > 0.5 ? vec3(0.0, 1.0, 0.0) : normalize(vec3(cos(a), 0.15, sin(a)));
	q = vec2(UV.x, u * high / r) + top * vec2(0.0, UV2.y);
	lid = top;
	flat_ = VERTEX.xz;
}
void fragment() {
	float a = texture(noise, vec2(q.x * 3.0 + q.y * 0.22 - TIME * 0.12, q.y * 0.10 - TIME * 0.40)).r;
	float b = texture(noise, vec2(q.x * 7.0 + q.y * 0.40 - TIME * 0.2, q.y * 0.20 - TIME * 0.62 + 0.4)).r;
	if (lid > 0.5) { // seen from above it wells up and runs outward
		float rr = length(flat_) / r;
		a = texture(noise, flat_ * 0.16 * (1.0 - 0.25 * rr) + TIME * 0.05).r;
		b = texture(noise, flat_.yx * 0.30 - TIME * 0.11).r;
	}
	float foam = smoothstep(0.60, 0.80, a * 0.55 + b * 0.55) * 0.8;
	foam = max(foam, smoothstep(0.9, 0.2, q.y * 1.6 + (a - 0.5) * 1.6));
	foam = max(foam, smoothstep(0.55, 0.1, high / r - q.y + (b - 0.5) * 1.2) * (1.0 - lid));
	foam = max(foam, lid * smoothstep(0.75, 1.0, length(flat_) / r + (b - 0.5) * 0.6) * 0.8);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = mix(vec3(0.004, 0.035, 0.055), vec3(0.02, 0.15, 0.18), smoothstep(0.3, 0.7, a));
	ALBEDO = mix(ALBEDO, vec3(0.26, 0.33, 0.35), foam);
	EMISSION = ALBEDO * (0.04 + 0.5 * rim);
	ROUGHNESS = mix(0.06, 0.55, foam);
	SPECULAR = 0.7;
	ALPHA = mix(0.88, 0.97, max(foam, rim));
}
"""

var lv: SliceLevel
var r := 1.6
var top := 0.1 ## metres over its foot, just now
var _want := 0.1
var _speed := 7.0
var _over := false
var _wait := 0.0
var _m: ShaderMaterial
static var _mesh: ArrayMesh


## Where a stone would lie.
func crown() -> Vector3:
	return global_position + Vector3(0, top, 0)


func rise(high: float, speed := 7.0) -> void:
	_want = high
	_speed = speed


func end() -> void:
	_over = true
	_want = 0.0
	_speed = 11.0


func _ready() -> void:
	if _mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		const N := 28
		const V := 16
		var put := func(u: float, v: float, lid: float, share: float) -> void:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(u, v))
			st.set_uv2(Vector2(lid, share))
			st.add_vertex(Vector3(cos(u * TAU), v, sin(u * TAU)))
		for i in N:
			var a := float(i) / N
			var b := float(i + 1) / N
			for j in V:
				var y := float(j) / V
				var z := float(j + 1) / V
				for q in [[a, y], [b, y], [b, z], [a, y], [b, z], [a, z]]:
					put.call(q[0], q[1], 0.0, 1.0)
			for j in 3:
				for q in [[a, j], [b, j], [b, j + 1], [a, j], [b, j + 1], [a, j + 1]]:
					put.call(q[0], 1.0, 2.0, 1.0 - q[1] / 3.0)
		_mesh = st.commit()
	_m = SliceDownpour.mat(CODE)
	_m.set_shader_parameter("noise", SliceArena._smoke())
	_m.set_shader_parameter("r", r)
	var n := SliceGlory.put(self, _mesh, _m)
	n.custom_aabb = AABB(Vector3(-r * 2, -1, -r * 2), Vector3(r * 4, 40, r * 4))
	SliceWonder.splash(lv, global_position, r)


func _process(dt: float) -> void:
	top = move_toward(top, _want, _speed * dt * clampf(absf(_want - top) * 1.6 + 0.12, 0.12, 1.0))
	_m.set_shader_parameter("high", maxf(top, 0.05))
	_wait -= dt
	if _wait <= 0.0:
		_wait = 0.09
		var b := SliceBits.of(lv)
		b.throw("puff", 2, global_position + Vector3(0, 0.15, 0), {"spread": 40.0, "speed": [0.3, 1.0], "ring": r * 1.3, "out": [0.6, 1.8], "fall": 1.0, "drag": 1.5, "life": [0.5, 1.0], "size": [0.3, 0.55], "colours": [Color(0.90, 0.97, 0.98)], "thick": 0.7})
		b.throw("drop", 4, crown(), {"spread": 60.0, "speed": [0.6, 2.2], "ring": r, "out": [0.6, 1.8], "fall": 9.0, "life": [0.6, 1.2], "size": [0.03, 0.08], "long": 0.8, "colours": SliceWonder.FOAM})
	if _over and top < 0.15:
		SliceWonder.splash(lv, global_position, r * 1.3)
		queue_free()

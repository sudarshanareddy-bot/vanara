class_name SliceRiverFog
extends SliceExtra
## Fog that lies on the river in banks. A wind clears what it reaches, and the fog creeps back. A sail takes the wind out
## of the air: whoever blows into it from behind clears nothing beyond it. So one looks from the bow and sails from the mast.
## banks: [[from, to] along the river]. back: seconds until it has closed again.

const PUFF := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise : repeat_enable;
uniform vec3 col : source_color = vec3(0.74, 0.78, 0.77);
uniform vec3 boat = vec3(0.0);
varying float much;
varying float luck;
varying float world_y;
uniform float water = 0.0;
void vertex() {
	luck = INSTANCE_CUSTOM.g;
	vec3 at = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	// nothing hides the boat: none on her, none between her and the eye
	vec2 to = CAMERA_POSITION_WORLD.xz - boat.xz;
	float along = clamp(dot(at.xz - boat.xz, to) / max(dot(to, to), 0.01), 0.0, 1.0);
	float from = length(at.xz - boat.xz - to * along);
	much = INSTANCE_CUSTOM.r * smoothstep(5.0, 13.0, from);
	float eye = length(at - CAMERA_POSITION_WORLD);
	much *= smoothstep(4.0, 13.0, eye);
	mat4 m = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	float s = length(MODEL_MATRIX[0].xyz) * (1.0 + 0.5 * (1.0 - INSTANCE_CUSTOM.r));
	MODELVIEW_MATRIX = VIEW_MATRIX * m * mat4(vec4(s, 0, 0, 0), vec4(0, s * 0.62, 0, 0), vec4(0, 0, s, 0), vec4(0, 0, 0, 1));
	world_y = (INV_VIEW_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).y;
	VERTEX.x += sin(TIME * 0.21 + luck * 40.0) * 0.12;
}
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float n = texture(noise, UV * 0.45 + vec2(luck * 7.0 + TIME * 0.012, luck * 3.0)).r;
	float fine = texture(noise, UV * 1.3 + vec2(luck * 11.0 - TIME * 0.02, luck * 5.0)).r;
	n = mix(n, fine, 0.35);
	float a = smoothstep(1.0, 0.0, length(p) + (n - 0.4) * 1.1);
	a *= smoothstep(1.0, 0.8, length(p)); // the card's own edge never shows
	float d = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	a *= smoothstep(0.0, 2.6, VERTEX.z - v.z / v.w); // it does not end in a line on water and rock
	a *= smoothstep(water - 0.1, water + 1.3, world_y); // nor on the water, which the depth does not know
	ALBEDO = col * (0.80 + 0.26 * n + 0.10 * (1.0 - UV.y));
	ALPHA = a * much * 0.5;
}
"""

var _puffs: Array[Dictionary] = [] ## {p, s, k, t}
var _mm: MultiMesh
var _mat: ShaderMaterial


func first() -> Dictionary:
	return {"banks": [], "back": 9.0}


func begin() -> void:
	global_position = Vector3.ZERO
	var way := SliceRiverWay.of(lv.plan)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for b in d.banks:
		var s := float(b[0])
		while s < float(b[1]):
			var h := way.half(s)
			var l := -h + 0.5
			while l < h:
				# thin and low at both ends of a bank and by the shore, high in the middle
				var deep := minf(smoothstep(-2.0, 12.0, s - float(b[0])), smoothstep(-2.0, 12.0, float(b[1]) - s))
				deep *= 0.55 + 0.45 * smoothstep(h, h - 5.0, absf(l))
				for y in [0.5, 2.1, 3.9]:
					if rng.randf() > deep * 1.25 or y > 0.6 + 4.2 * deep:
						continue
					_puffs.append({"p": way.at(s + rng.randf_range(-2.0, 2.0), l + rng.randf_range(-2.0, 2.0), SliceWorld.WATER + y + rng.randf_range(-0.3, 0.6)), "k": 1.0, "t": 0.0, "size": rng.randf_range(3.4, 6.4)})
				l += 3.0
			s += 3.0
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 2.0
	_mm.mesh = q
	_mm.instance_count = _puffs.size()
	for i in _puffs.size():
		_mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * _puffs[i].size), _puffs[i].p))
		_mm.set_instance_custom_data(i, Color(1.0, rng.randf(), 0, 0))
		_puffs[i].luck = _mm.get_instance_custom_data(i).g
	var n := MultiMeshInstance3D.new()
	n.multimesh = _mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	n.set_meta("hangs", true)
	_mat = ShaderMaterial.new()
	_mat.shader = SliceWind._shader(PUFF)
	_mat.set_shader_parameter("noise", SliceRakshasa.noise())
	_mat.set_shader_parameter("water", SliceWorld.WATER)
	_mat.render_priority = 3 # after the water, or it shows only over rock and shore
	n.material_override = _mat
	add_child(n)


## How thick it is round a place, 0 to 1.
func thick(p: Vector3, r := 4.0) -> float:
	var sum := 0.0
	var n := 0
	for q in _puffs:
		if Vector2(q.p.x - p.x, q.p.z - p.z).length() < r:
			sum += q.k
			n += 1
	return sum / n if n > 0 else 0.0


func tick(dt: float) -> void:
	var w := SliceWind.of(lv)
	var b := SliceRiverBoat.of(lv)
	if w == null or b == null:
		return
	_mat.set_shader_parameter("boat", b.position)
	if _puffs.is_empty() or lv.hero.position.distance_to(_puffs[_puffs.size() / 2].p) > 140.0:
		return
	var blows := w.steady > 0.4 or not w._pulse.is_empty()
	var in_sail := b.sail_takes() # then nothing is left of it beyond the mast
	for i in _puffs.size():
		var q := _puffs[i]
		var was: float = q.k
		if blows and not in_sail and w.at(q.p, 1.5).length() > 0.4:
			q.k = move_toward(q.k, 0.0, dt * 2.2)
			q.t = float(d.back) * (0.7 + 0.6 * q.luck)
		elif q.t > 0.0:
			q.t -= dt
		else:
			q.k = move_toward(q.k, 1.0, dt * 0.35)
		if q.k != was:
			_mm.set_instance_custom_data(i, Color(q.k, q.luck, 0, 0))

class_name SliceWildlife
extends Node3D
## Harmless jungle animals (Mesh2Motion models and clips, CC0).
## dhole: red wild dog of South India. Wanders by the trail, watches the hero,
##        bolts into the trees when he comes close or fights nearby.
## kite:  brahminy kite. Circles over the jungle; may sit on a perch, take off
##        when the hero walks up, and come back once he has gone.

const DIR := "res://slice/assets/wildlife/"
const KINDS := {
	"dhole": {"file": "dhole", "scale": 0.5},
	"kite": {"file": "eagle", "scale": 0.3},
}
const LOOPS := ["idle", "idle-alert", "walk", "run", "sit", "sneak", "glide", "flap"]
const FAR := 45.0 ## beyond this from the hero the animal is hidden and asleep

const WATCH_AT := 8.5
const FLEE_AT := 3.8
const WALK_SPEED := 0.9
const RUN_SPEED := 5.5
const FLY_SPEED := 4.6
const CIRCLE_R := 4.6
const CIRCLE_H := 3.7

static var _mats := {}

var level: Node3D
var kind := ""
var state := ""
var home := Vector3.ZERO
var perch := Vector3.INF ## INF when this kite never lands
var anim: AnimationPlayer
var model: Node3D
var vel := Vector3.ZERO
var facing := 0.0
var _t := 0.0
var _goal := Vector3.ZERO
var _from := Vector3.ZERO
var _orbit := 0.0
var _bank := 0.0
var _rng := RandomNumberGenerator.new()


func setup(lv: Node3D, k: String, at: Vector2, perch_h: float) -> void:
	level = lv
	kind = k
	_rng.seed = hash(at)
	home = Vector3(at.x, level.height_at(at.x, at.y), at.y)
	model = (load(DIR + KINDS[k].file + ".glb") as PackedScene).instantiate()
	model.scale = Vector3.ONE * KINDS[k].scale
	add_child(model)
	paint(model, KINDS[k].file)
	anim = SliceActor._find(model, "AnimationPlayer")
	for c in LOOPS:
		if anim.has_animation(c):
			anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	facing = _rng.randf() * TAU
	_orbit = _rng.randf() * TAU
	position = home
	if k == "dhole":
		_rest()
	elif perch_h >= 0.0:
		perch = home + Vector3(0, perch_h, 0)
		position = perch
		_enter("perched", "idle")
	else:
		position = _orbit_point()
		_enter("circle", "glide")
	anim.seek(_rng.randf() * anim.current_animation_length, true)


## Natural fur and feather colours over the flat-coloured source models.
static func paint(root: Node, file: String) -> void:
	for m in SliceActor._all(root, "MeshInstance3D"):
		if not _mats.has(file):
			var src := m.mesh.surface_get_material(0) as BaseMaterial3D
			var mat := ShaderMaterial.new()
			mat.shader = Shader.new()
			mat.shader.code = _SHADER_HEAD + (_DHOLE if file == "dhole" else _KITE) + _SHADER_TAIL
			mat.set_shader_parameter("tex", src.albedo_texture)
			_mats[file] = mat
		m.material_override = _mats[file]


const _SHADER_HEAD := """
shader_type spatial;
uniform sampler2D tex : filter_nearest; // read as raw colour ids, not as paint
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec3 id = texture(tex, UV).rgb;
	vec2 p = UV2; // resting position: x across, y along the body (head positive)
	vec3 c;
"""
const _DHOLE := """
	float fur = noise(vec2(p.x * 60.0, p.y * 14.0) + UV * 40.0) * 0.6 + noise(UV * 160.0) * 0.4;
	vec3 rust = mix(vec3(0.15, 0.052, 0.018), vec3(0.33, 0.13, 0.045), fur);
	bool cream = id.r > 0.85 && id.b > 0.8;
	bool leg = id.r < 0.4 && id.r > id.g + 0.1;
	bool nose = id.r < 0.2;
	c = rust;
	if (cream) c = mix(vec3(0.42, 0.27, 0.15), vec3(0.62, 0.46, 0.30), fur);
	if (leg) c = rust * 0.55;
	if (nose) c = vec3(0.012);
	// dholes have a dark, bushy tail
	c = mix(c, mix(vec3(0.012, 0.008, 0.006), vec3(0.05, 0.03, 0.02), fur), smoothstep(-0.85, -1.45, p.y));
"""
const _KITE := """
	// barbs run along the wing chord; long feathers show as bands across it
	float barb = noise(vec2(p.x * 26.0, p.y * 5.0));
	float quill = smoothstep(0.35, 0.5, abs(fract(p.x * 4.5 + p.y * 0.8) - 0.5));
	vec3 chestnut = mix(vec3(0.060, 0.024, 0.013), vec3(0.105, 0.043, 0.022), barb) * (1.0 - quill * 0.18);
	bool white = min(id.r, min(id.g, id.b)) > 0.6;
	bool horn = id.r > 0.75 && id.g > 0.4 && id.b < 0.45;
	bool eye = max(id.r, max(id.g, id.b)) < 0.2;
	c = chestnut;
	if (white) c = p.y < -0.2 ? chestnut * 1.15 : mix(vec3(0.50, 0.46, 0.40), vec3(0.72, 0.69, 0.63), noise(p * 40.0));
	if (horn) c = vec3(0.42, 0.30, 0.08);
	if (eye) c = vec3(0.01);
	c = mix(c, vec3(0.018, 0.012, 0.01), smoothstep(2.2, 2.7, abs(p.x)));
"""
const _SHADER_TAIL := """
	ALBEDO = c;
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
}
"""


func _enter(s: String, clip: String, blend := 0.25, speed := 1.0) -> void:
	state = s
	_t = 0.0
	_play(clip, blend, speed)


func _play(clip: String, blend := 0.25, speed := 1.0) -> void:
	if anim.current_animation != clip:
		anim.play(clip, blend, speed)


func _process(dt: float) -> void:
	if level == null or level.hero == null:
		return
	# the title screen looks around arena 1 before the hero appears
	var eye: Vector3 = level.hero.global_position if level.mode != "title" else level.cam.global_position
	var near := Vector2(position.x - eye.x, position.z - eye.z).length() < FAR
	if near != visible:
		visible = near
		anim.active = near
	if near:
		tick(dt)


func tick(dt: float) -> void:
	_t += dt
	if kind == "dhole":
		_tick_dhole(dt)
	else:
		_tick_kite(dt)


func _hero_dist(p: Vector3) -> float:
	if level.mode == "title":
		return INF
	var h: Vector3 = level.hero.global_position
	return Vector2(h.x - p.x, h.z - p.z).length()


# ------------------------------------------------------------------ dhole
func _rest() -> void:
	var clip: String = ["idle", "sit", "scratch-ear", "idle", "sneak"][_rng.randi() % 5]
	if clip == "sneak": # nose down, following a scent
		_wander("sneak")
		return
	_goal.x = _rng.randf_range(3.0, 6.0)
	_enter("rest", clip, 0.4)


func _wander(clip := "walk") -> void:
	for i in 8:
		var p := home + Vector3(_rng.randf_range(-3, 3), 0, _rng.randf_range(-3, 3))
		var d: float = level.shape_dist(Vector2(p.x, p.z))
		if d > -1.5 and d < 2.5 and p.distance_to(position) > 1.2:
			_goal = p
			_enter("wander", clip, 0.3)
			return
	_goal.x = 3.0
	_enter("rest", "idle", 0.4)


func _bolt() -> void:
	## Runs for the trees: away from the hero, never across the trail, and
	## towards the far side of the screen where the player can see it go.
	var h: Vector3 = level.hero.global_position
	var best := -INF
	for i in 16:
		var dir := Vector3(sin(TAU * i / 16.0), 0, cos(TAU * i / 16.0))
		var p := position + dir * 13.0
		var score := dir.dot((position - h).normalized()) * 2.0 + dir.dot(Vector3(1, 0, 1).normalized())
		for k in [4.0, 8.0, 13.0]:
			var q: Vector3 = position + dir * k
			score += clampf(level.shape_dist(Vector2(q.x, q.z)), -4.0, 6.0) * 0.4
			score -= level.corruption_at(q.x, q.z) * 4.0
			score -= absf(level.height_at(q.x, q.z) - position.y) * 1.5
		if score > best:
			best = score
			_goal = p
	_enter("flee", "run", 0.12, 1.1)


func _tick_dhole(dt: float) -> void:
	var d := _hero_dist(position)
	var scared: bool = d < FLEE_AT or (d < 11.0 and level.mode != "title" and level.hero.attacking())
	if scared and state != "flee":
		_bolt()
	match state:
		"rest":
			if d < WATCH_AT:
				_enter("watch", "idle-alert", 0.2)
			elif _t > _goal.x or not anim.is_playing():
				if _rng.randf() < 0.6:
					_wander()
				else:
					_rest()
		"watch":
			_turn(level.hero.global_position - position, dt, 5.0)
			if d > WATCH_AT + 1.5 and _t > 1.0:
				_rest()
		"wander":
			if d < WATCH_AT:
				_enter("watch", "idle-alert", 0.2)
			elif _move(_goal, WALK_SPEED, dt, 4.0) or _t > 9.0:
				_rest()
		"flee":
			if _move(_goal, RUN_SPEED, dt, 9.0) or _t > 4.0:
				_enter("hidden", "idle-alert", 0.3)
		"hidden":
			if _t > 6.0 and _hero_dist(home) > 16.0:
				_goal = home
				_enter("return", "walk", 0.3, 1.6)
		"return":
			if _move(_goal, WALK_SPEED * 1.6, dt, 4.0) or _t > 20.0:
				_rest()
	position.y = level.height_at(position.x, position.z)
	# lean with the slope so the feet stay on the ground uphill
	var f := Vector3(sin(facing), 0, cos(facing)) * 0.4
	var rise: float = level.height_at(position.x + f.x, position.z + f.z) - level.height_at(position.x - f.x, position.z - f.z)
	rotation = Vector3(lerp_angle(rotation.x, -atan2(rise, 0.8), clampf(dt * 8.0, 0, 1)), facing, 0)


func _turn(dir: Vector3, dt: float, rate: float) -> void:
	facing = lerp_angle(facing, atan2(dir.x, dir.z), clampf(dt * rate, 0, 1))


func _move(to: Vector3, speed: float, dt: float, rate: float) -> bool:
	var dir := Vector3(to.x - position.x, 0, to.z - position.z)
	if dir.length() < 0.4:
		return true
	_turn(dir, dt, rate)
	position += Vector3(sin(facing), 0, cos(facing)) * speed * dt
	return false


# ------------------------------------------------------------------ kite
func _orbit_point() -> Vector3:
	return home + Vector3(cos(_orbit) * CIRCLE_R, CIRCLE_H + sin(_orbit * 2.0) * 0.5, sin(_orbit) * CIRCLE_R)


func _tick_kite(dt: float) -> void:
	match state:
		"perched":
			if _hero_dist(perch) < 5.0:
				_from = position
				facing = PI * 0.25
				_enter("takeoff", "take-off", 0.1)
		"takeoff":
			var len := anim.get_animation("take-off").length
			var k := clampf(_t / len, 0, 1)
			var fwd := Vector3(sin(facing), 0, cos(facing))
			position = _from + fwd * k * k * 3.0 + Vector3(0, k * k * 1.2, 0)
			if k >= 1.0:
				vel = fwd * FLY_SPEED
				_orbit = PI * 0.25
				_enter("circle", "flap", 0.15)
		"circle":
			_fly(_orbit_lead(dt), dt)
			var climbing := vel.y > 0.35
			var beat := fmod(_t, 6.0) < 1.6
			_play("flap" if climbing or beat else "glide", 0.35, 0.8)
			if perch != Vector3.INF and _t > 12.0 and _hero_dist(perch) > 13.0:
				_enter("approach", "glide", 0.4)
		"approach":
			_fly(perch + Vector3(0, 0.9, 0), dt)
			if position.distance_to(perch) < 2.0:
				_from = position
				_enter("land", "land", 0.15)
			elif _t > 12.0: # missed it: go round again
				_enter("circle", "glide")
		"land":
			var k := clampf(_t / anim.get_animation("land").length, 0, 1)
			position = _from.lerp(perch, smoothstep(0.0, 0.85, k))
			rotation = Vector3(0, facing, lerpf(rotation.z, 0.0, clampf(dt * 6.0, 0, 1)))
			if k >= 1.0:
				_enter("perched", "idle", 0.2)
	if state in ["perched", "takeoff"]:
		rotation = Vector3(0, facing, 0)


## The circle point a little ahead of the bird, so it banks round smoothly.
func _orbit_lead(dt: float) -> Vector3:
	_orbit += dt * FLY_SPEED / CIRCLE_R
	return _orbit_point()


func _fly(to: Vector3, dt: float) -> void:
	var want := (to - position).normalized() * FLY_SPEED * clampf(position.distance_to(to) / 1.5, 0.75, 1.3)
	vel = vel.lerp(want, clampf(dt * 2.0, 0, 1))
	if vel.length() < 0.1:
		vel = Vector3(sin(facing), 0, cos(facing)) * FLY_SPEED
	position += vel * dt
	position.y = maxf(position.y, level.height_at(position.x, position.z) + 1.5)
	var before := facing
	_turn(vel, dt, 5.0)
	var turn := angle_difference(before, facing) / maxf(dt, 0.001)
	_bank = lerpf(_bank, clampf(-turn * 0.5, -0.6, 0.6), clampf(dt * 3.0, 0, 1))
	rotation = Vector3(-atan2(vel.y, Vector2(vel.x, vel.z).length()) * 0.6, facing, _bank)

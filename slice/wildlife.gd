class_name SliceWildlife
extends Node3D
## Harmless jungle animals: some with a skeleton and clips (dhole and kite from
## Mesh2Motion, the elephant), the others moved by animal.gdshader.
## dhole: red wild dog of South India. Wanders by the trail, watches the hero,
##        bolts into the trees when he comes close or fights nearby.
## kite:  brahminy kite. Circles over the jungle; may sit on a perch, take off
##        when the hero walks up, and come back once he has gone.
## chital, blackbuck: herds that graze, look up, and bolt.
## macaque: runs about in troops and lets the hero come close.
## myna: small flocks on the wing. peacock: shows its fan to the hero.
## elephant: feeds, then walks slowly to its next place, round everything that
##        stands. He can climb on its back; then it waits for him.
## All of them know when rakshasas are on the hunt: birds climb out of sight,
## the rest run, and they come back when it is quiet again.

const DIR := "res://slice/assets/wildlife/"
const KINDS := {
	"dhole": {"file": "dhole", "scale": 0.5},
	"kite": {"file": "eagle", "scale": 0.3},
	"elephant": {"file": "elephant", "scale": 1.35},
	"chital": {"file": "chital", "scale": 1.0, "watch": 10.0, "flee": 6.0, "walk": 0.8, "run": 7.0, "stride": 1.5},
	"blackbuck": {"file": "blackbuck", "scale": 1.0, "watch": 11.0, "flee": 6.5, "walk": 0.8, "run": 7.5, "stride": 1.6},
	"macaque": {"file": "macaque", "scale": 1.0, "watch": 5.5, "flee": 2.4, "walk": 1.1, "run": 5.0, "stride": 0.9},
	"myna": {"file": "myna", "scale": 1.15},
	"peacock": {"file": "peacock", "scale": 1.0},
}
const LOOPS := ["idle", "idle-alert", "walk", "run", "sit", "sneak", "glide", "flap"]
const FAR := 45.0 ## beyond this from the hero the animal is hidden and asleep

const WATCH_AT := 8.5
const FLEE_AT := 3.8
const WALK_SPEED := 0.9
const RUN_SPEED := 5.5
const FLY_SPEED := 4.6
const CIRCLE_R := 11.0
const CIRCLE_H := 6.0

static var _mats := {}
static var _taken: Array = [] ## boughs that have their monkey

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
var cage: Node3D ## it sits in there until somebody breaks it open
var flock := false ## a small bird that feeds on the ground
var high := false ## a monkey that lives up on a wall, a roof or a bough
var limb: SliceWorld.Limb
var _hops := 0
var body: MeshInstance3D ## an animal without a skeleton: moved by its shader
var _gait := 0.0
var _want := Vector2.ZERO ## the gait and the bend of the neck it is changing to
var _graze := 0.0
var _phase := 0.0
var _rng := RandomNumberGenerator.new()


func setup(lv: Node3D, k: String, at: Vector2, perch_h: float) -> void:
	level = lv
	kind = k
	_rng.seed = hash(at)
	home = Vector3(at.x, level.height_at(at.x, at.y), at.y)
	model = (load(DIR + KINDS[k].file + ".glb") as PackedScene).instantiate()
	model.scale = Vector3.ONE * KINDS[k].scale
	flock = k == "myna" and perch_h >= 0.0
	high = k == "macaque" and perch_h != 0.0
	add_child(model)
	facing = _rng.randf() * TAU
	_orbit = _rng.randf() * TAU
	position = home
	if ResourceLoader.exists(DIR + KINDS[k].file + ".body.json"):
		_make_puppet(KINDS[k].file)
		return
	anim = SliceActor._find(model, "AnimationPlayer")
	if k == "elephant":
		_settle_elephant()
		return
	paint(model, KINDS[k].file)
	for c in LOOPS:
		if anim.has_animation(c):
			anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	if k == "kite":
		soften(anim)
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


## The kite's own wing beat goes from straight up to straight down, like a
## cartoon. A real one rows shallowly: each joint is brought towards the glide.
static func soften(a: AnimationPlayer) -> void:
	var flap := a.get_animation("flap")
	if flap.has_meta("soft"):
		return
	flap.set_meta("soft", true)
	var glide := a.get_animation("glide")
	for t in flap.get_track_count():
		if flap.track_get_type(t) != Animation.TYPE_ROTATION_3D or not "wing" in str(flap.track_get_path(t)):
			continue
		var g := glide.find_track(flap.track_get_path(t), Animation.TYPE_ROTATION_3D)
		if g < 0:
			continue
		var level_: Quaternion = glide.rotation_track_interpolate(g, 0.0)
		for i in flap.track_get_key_count(t):
			var q: Quaternion = flap.track_get_key_value(t, i)
			flap.track_set_key_value(t, i, level_.slerp(q, 0.42))


func _make_puppet(file: String) -> void:
	body = SliceActor._all(model, "MeshInstance3D")[0]
	body.material_override = puppet(body, file)
	body.extra_cull_margin = 1.0
	_phase = _rng.randf() * TAU
	if kind == "myna" and flock:
		position = home + Vector3(_rng.randf_range(-1.6, 1.6), 0, _rng.randf_range(-1.6, 1.6))
		position.y = level.height_at(position.x, position.z)
		_goal = Vector3(_rng.randf_range(5.0, 30.0), 0.5, 1.0)
		_enter("peck", "idle")
	elif kind == "myna":
		position = _orbit_point()
		_legs = _rng.randi_range(1, 3)
		_next_leg()
	elif kind == "peacock":
		facing = -PI * 0.75
		state = "show"
		_block = level.world.add_box(Vector2(home.x, home.z), Vector2(0.28, 0.4), facing, home.y - 1.0, home.y + 0.95)
	elif high:
		_settle_up()
	else:
		_rest()


## The cloth of an animal without a skeleton: animal.gdshader with its measures.
static func puppet(of: MeshInstance3D, file: String) -> ShaderMaterial:
	if not _mats.has(file):
		var src := of.mesh.surface_get_material(0) as BaseMaterial3D
		var b: Dictionary = (load(DIR + file + ".body.json") as JSON).data
		var mat := ShaderMaterial.new()
		mat.shader = load("res://slice/animal.gdshader")
		mat.set_shader_parameter("albedo_tex", src.albedo_texture)
		mat.set_shader_parameter("painted", 0.0 if src.albedo_texture else 1.0)
		for p in ["hip", "front", "back", "split", "neck_y", "neck_z"]:
			mat.set_shader_parameter(p, b[p])
		if b.has("nape"):
			mat.set_shader_parameter("nape", Vector2(b.nape[0], b.nape[1]))
		if b.has("splits"):
			mat.set_shader_parameter("splits", Vector2(b.splits[0], b.splits[1]))
			mat.set_shader_parameter("stride", Vector4(b.stride[0], b.stride[1], b.stride[2], b.stride[3]))
			mat.set_shader_parameter("cross_z", b.cross_z)
		mat.set_shader_parameter("wing", 0.045 if file == "myna" else 0.0)
		mat.set_shader_parameter("fan", 1.0 if file == "peacock" else 0.0)
		mat.set_shader_parameter("tint", Color(0.60, 0.70, 0.74) if file == "macaque" else Color(0.32, 0.36, 0.5) if file == "peacock" else Color(0.78, 0.76, 0.74))
		_mats[file] = mat
	return _mats[file]


## A monkey's seat: the bough nearest to its home, or whatever stands there.
func _settle_up() -> void:
	var best := INF
	for c in level.world.limbs.values():
		for l: SliceWorld.Limb in c:
			var mid := l.at(l.length * 0.5)
			var flat := Vector2(l.b.x - l.a.x, l.b.z - l.a.z).length()
			var up: float = mid.y - level.height_at(mid.x, mid.z)
			if flat < 0.4 or absf(l.b.y - l.a.y) > flat * 0.8 or up < 2.0 or up > 8.5 or l in _taken or l.r(l.length * 0.5) < 0.07:
				continue
			var far := Vector2(mid.x - home.x, mid.z - home.z).length()
			if far < minf(best, 12.0):
				best = far
				limb = l
	if limb and level.world.floor_at(home + Vector3(0, 9, 0), 0.0, false).y > home.y + 1.0:
		limb = null # its home is a roof
	if limb:
		_taken.append(limb)
		_orbit = _rng.randf_range(0.25, 0.75) * limb.length
	else:
		home = level.world.floor_at(home + Vector3(0, 9, 0), 0.0, false).y * Vector3.UP + Vector3(home.x, 0, home.z)
		position = home
	facing = _rng.randf() * TAU
	_goal.x = _rng.randf_range(2.0, 7.0)
	_enter("sit", "idle")


## Up there it looks about, and scampers to the other end when he comes near.
func _tick_high(dt: float) -> void:
	var near := _hero_dist(position) < 3.2 and absf(level.hero.global_position.y - position.y) < 2.6
	var scared := near or (_afraid() and state != "run" and _t > 2.0)
	if state == "sit":
		if _hero_dist(position) < 9.0:
			_turn(level.hero.global_position - position, dt, 3.0)
		if scared or _t > _goal.x:
			_goal.x = _rng.randf_range(3.0, 9.0)
			if limb:
				_hops = _rng.randi_range(2, 4) if scared else _rng.randi_range(0, 2)
				_goal.z = limb.length * (_rng.randf_range(0.2, 0.8) if not scared else (0.12 if _orbit > limb.length * 0.5 else 0.88))
				_enter("run", "run" if scared else "walk")
			else:
				_from = position
				for i in 12:
					var a := _rng.randf() * TAU
					var q := home + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(0.6, 1.8)
					var y: float = level.world.floor_at(q + Vector3(0, 0.8, 0), 0.0, false).y
					if absf(y - home.y) < 0.35:
						_from = Vector3(q.x, y, q.z)
						break
				_enter("run", "run" if scared else "walk")
	else:
		var pace := _pace(maxf(_gait, 0.6))
		if limb:
			var step := clampf(_goal.z - _orbit, -pace * dt, pace * dt)
			_orbit += step
			_turn((limb.b - limb.a) * signf(_goal.z - _orbit + step * 0.001), dt, 10.0)
			if absf(_goal.z - _orbit) < 0.05:
				# on along the next bough, while there is one it can run on
				var on: Array = limb.nexts.duplicate() if _orbit > limb.length * 0.5 else ([limb.prev] if limb.prev else [])
				on = on.filter(func(l): return absf(l.dir.y) < 0.85 and l.r(0.0) > 0.06)
				_hops -= 1
				if _hops < 0 or on.is_empty():
					_enter("sit", "idle")
				else:
					var from := limb
					limb = on[_rng.randi() % on.size()]
					_orbit = limb.length if limb == from.prev else 0.0
					_goal.z = limb.length * (0.1 if limb == from.prev else 0.9)
		elif _move(_from, pace, dt, 10.0) or _t > 3.0:
			_enter("sit", "idle")
	if limb:
		var seat: Vector3 = limb.at(_orbit)
		seat.y += limb.r(_orbit) * 0.9
		position = seat if position.distance_to(seat) > 1.5 else position.lerp(seat, clampf(dt * 14.0, 0, 1))
	else:
		position.y = level.world.floor_at(position + Vector3(0, 0.6, 0), 0.0, false).y
	rotation = Vector3(0, facing, 0)


## Its body is a block to stand on, turned with it as it goes.
func _settle_elephant() -> void:
	state = "feed"
	for m: MeshInstance3D in SliceActor._all(model, "MeshInstance3D"):
		var hide_mat := (m.mesh.surface_get_material(0) as BaseMaterial3D).duplicate() as BaseMaterial3D
		hide_mat.albedo_color = Color(0.5, 0.49, 0.48) # wet and dusty, not studio white
		m.material_override = hide_mat
	home = _flat_spot(home)
	position = home
	var size: float = KINDS.elephant.scale
	for c in anim.get_animation_list():
		if c.to_lower().contains("idle"):
			anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
			_idles.append(c)
	facing = _rng.randf_range(-PI, PI)
	rotation.y = facing
	_block = level.world.add_box(Vector2(home.x, home.z), Vector2(0.62, 1.25) * size, facing, home.y - 1.0, home.y + 1.95 * size)
	for c in anim.get_animation_list():
		if c.to_lower().contains("walk"):
			anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
			_walk = c
	anim.play(_idles[0])
	anim.seek(_rng.randf() * 5.0, true)


var _idles: Array = []
var _walk := ""
var _block: SliceWorld.Box
var _path := PackedVector3Array()
var round_trip: Array = [] ## the places it feeds at, x and z
var _leg := 0
const ELEPHANT_PACE := 0.95


func _tick_elephant(dt: float) -> void:
	var h: Vector3 = level.hero.global_position
	var near := _hero_dist(position)
	var ridden: bool = near < 2.6 and h.y > position.y + 1.2
	if state == "feed":
		if _t > 14.0 and _path.is_empty() and not round_trip.is_empty() and not ridden and near > 4.0:
			_leg = (_leg + 1) % round_trip.size()
			var to: Vector2 = round_trip[_leg]
			_path = level.world.way(position, Vector3(to.x, position.y, to.y))
			if not _path.is_empty():
				_t = 0.0
				state = "walk"
				anim.play(_walk, 0.9, ELEPHANT_PACE)
				return
		if _t > 14.0:
			_t = 0.0
			anim.play(_idles[_rng.randi() % _idles.size()], 0.8)
		return
	# on its way; it stops for him, on its back or before its feet
	var ahead := Vector3(sin(facing), 0, cos(facing))
	var blocked: bool = ridden or (near < 4.2 and ahead.dot((h - position).normalized()) > 0.3)
	if blocked:
		if anim.current_animation == _walk:
			anim.play(_idles[0], 0.7)
		return
	if anim.current_animation != _walk:
		anim.play(_walk, 0.7, ELEPHANT_PACE)
	if _path.is_empty():
		_t = 0.0
		state = "feed"
		anim.play(_idles[0], 0.9)
		return
	var to := _path[0]
	var dir := Vector3(to.x - position.x, 0, to.z - position.z)
	if dir.length() < 0.7:
		_path.remove_at(0)
		return
	var off := angle_difference(facing, atan2(dir.x, dir.z))
	facing += clampf(off, -dt * 0.55, dt * 0.55)
	position += Vector3(sin(facing), 0, cos(facing)) * ELEPHANT_PACE * dt * clampf(1.2 - absf(off), 0.25, 1.0)
	# four feet on uneven ground: it stands on the mean of front and back
	var f := Vector3(sin(facing), 0, cos(facing)) * 1.1
	var y1: float = level.height_at(position.x + f.x, position.z + f.z)
	var y2: float = level.height_at(position.x - f.x, position.z - f.z)
	position.y = lerpf(position.y, (y1 + y2) * 0.5, clampf(dt * 5.0, 0, 1))
	rotation = Vector3(lerp_angle(rotation.x, -atan2(y1 - y2, 2.2), clampf(dt * 3.0, 0, 1)), facing, 0)
	var size: float = KINDS.elephant.scale
	_block.c = Vector2(position.x, position.z)
	_block.yaw = facing
	level.world.moved(_block)
	_block.y0 = position.y - 1.0
	_block.y1 = position.y + 1.95 * size


## The nearest level, open ground.
func _flat_spot(at: Vector3) -> Vector3:
	for i in 160:
		var a := i * 2.4
		var p := at + Vector3(cos(a), 0, sin(a)) * sqrt(i) * 0.9
		var ok: bool = level.shape_dist(Vector2(p.x, p.z)) > 1.5
		for q in [Vector2.ZERO, Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2)]:
			ok = ok and level.world.grad(p.x + q.x, p.z + q.y).length() < 0.22
		p.y = level.height_at(p.x, p.z)
		if ok and level.world.collide(p, 1.6).n == Vector3.ZERO:
			return p
	return at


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
	// rows of feathers, each with a pale edge; the long ones at the back of the wing are darker
	vec2 row = vec2(p.x * 7.0, p.y * 9.0);
	row.x += 0.5 * mod(floor(row.y), 2.0);
	vec2 f1 = fract(row) - vec2(0.5, 0.0);
	float scale_ = smoothstep(0.30, 0.42, length(vec2(f1.x, f1.y * 0.7 - 0.05)));
	chestnut *= mix(0.72, 1.45, hash(floor(row))) * mix(1.0, 1.7, scale_ * 0.6);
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


## Comes back to a beaten camp: birds from the sky, the rest out of the trees.
func come_home() -> void:
	if kind in ["kite", "myna"]:
		position.y += 16.0
		return
	if kind == "peacock":
		position.y += 9.0
		model.scale.x = 0.25 * KINDS.peacock.scale
		return
	if kind == "elephant":
		return
	var out: Vector3 = Vector3(home.x, 0, home.z) - level.hero.global_position
	out.y = 0.0
	position = home + (out.normalized() if out.length() > 0.5 else Vector3.RIGHT).rotated(Vector3.UP, _rng.randf_range(-0.9, 0.9)) * 15.0
	_goal = home
	_enter("return", "run", 0.1)


## Behind bars, `side` from the middle of the cage.
func shut_in(c: Node3D, side: Vector3) -> void:
	cage = c
	position = c.position + side
	vel = Vector3.ZERO
	if kind == "myna": # seen through bars from high above
		model.scale *= 1.5
	_enter("caged", "idle-alert")


## It keeps its eye on Angada and turns from one foot to the other.
func _tick_caged(dt: float) -> void:
	_turn((level.hero.global_position - position).rotated(Vector3.UP, 1.2 * sin(_t * 0.7 + _orbit)), dt, 2.5)
	rotation = Vector3(0, facing, 0)


func let_out() -> void:
	cage = null
	if kind == "myna":
		_rise()
	else:
		_bolt(level.hero.global_position, 17.0)


## Rakshasas on the hunt, or the shadow lying over this spot.
func _afraid() -> bool:
	if level.mode == "title" or level.mood == null:
		return false
	return level.mood.hunters_near(position) < 15.0 or (state in ["hidden", "gone"] and level.mood.sick_at(home) > 0.3)


func _enter(s: String, clip: String, blend := 0.25, speed := 1.0) -> void:
	state = s
	_t = 0.0
	_play(clip, blend, speed)


func _play(clip: String, blend := 0.25, speed := 1.0) -> void:
	if anim == null:
		_want = Vector2({"walk": 1.0, "sneak": 0.8, "run": 2.0}.get(clip, 0.0), 1.0 if clip in ["scratch-ear", "sit"] and kind != "macaque" else 0.0)
		return
	if anim.current_animation != clip:
		anim.play(clip, blend, speed)


func _process(dt: float) -> void:
	if level == null or level.hero == null:
		return
	# the title screen looks around arena 1 before the hero appears
	var eye: Vector3 = level.hero.global_position if level.mode != "title" else level.cam.global_position
	var near := Vector2(position.x - eye.x, position.z - eye.z).length() < FAR
	if cage: # a cage the story has not come to yet is not there
		near = near and cage.visible
	if near != visible:
		visible = near
		if anim:
			anim.active = near
	if near:
		if anim: # out of the picture nobody sees him breathe
			var rests: bool = level.unseen(position)
			if rests == anim.active:
				anim.active = not rests
		tick(dt)


func tick(dt: float) -> void:
	_t += dt
	match kind if cage == null else "caged":
		"caged":
			_tick_caged(dt)
		"kite":
			_tick_kite(dt)
		"myna":
			_tick_myna(dt)
		"macaque" when high:
			_tick_high(dt)
		"elephant":
			_tick_elephant(dt)
		"peacock":
			if _afraid(): # folds its fan and flies up into the trees
				state = "gone"
				_t = 0.0
			elif state == "gone" and _t > 8.0:
				state = "show"
			_block.y1 = home.y + 0.95 if position.y < home.y + 0.3 else home.y - 0.5
			if state == "gone":
				model.scale.x = move_toward(model.scale.x, 0.25 * KINDS.peacock.scale, dt * 2.5)
				if position.y < home.y + 14.0 and model.scale.x < 0.4:
					position += Vector3(sin(facing) * 2.0, 5.0, cos(facing) * 2.0) * dt
				model.visible = position.y < home.y + 13.0
			elif position.y > home.y + 0.01: # glides down, then opens its fan
				model.visible = true
				var down := maxf(home.y, position.y - dt * 4.0)
				position = Vector3(lerpf(position.x, home.x, clampf(dt * 1.5, 0, 1)), down, lerpf(position.z, home.z, clampf(dt * 1.5, 0, 1)))
			else:
				model.scale.x = move_toward(model.scale.x, KINDS.peacock.scale, dt * 0.7)
			if level.weather.now.rain > 0.3 and state == "show" and position.y < home.y + 0.1:
				facing += (0.9 + sin(_t * 1.7)) * dt # peacocks dance when it rains
			elif _hero_dist(position) < 9.0:
				_turn(level.hero.global_position - position, dt, 0.8)
			rotation.y = facing
		_:
			_tick_dhole(dt)
	if body:
		_gait = move_toward(_gait, _want.x, dt * 4.0)
		if kind != "myna":
			_graze = move_toward(_graze, _want.y, dt * (0.9 if _want.y > 0.5 else 2.5))
		if kind == "myna": # bursts of quick beats, and short glides between them
			_want.x = 0.0 if state in ["peck", "sit", "caged"] else 1.0
			var beats: bool = vel.y > 0.6 or fmod(_t + _orbit, 1.5) < 1.0 or (state == "down" and position.distance_to(_goal) < 1.6)
			_graze = move_toward(_graze, (1.0 if beats else 0.0) * _want.x, dt * 7.0)
			_phase += dt * lerpf(8.0, 34.0, _graze)
		else:
			var pace: float = _pace(_gait)
			_phase += dt * pace * TAU / (KINDS[kind].get("stride", 1.0) * maxf(_gait, 1.0) * 1.1)
		body.set_instance_shader_parameter("phase", fposmod(_phase, TAU))
		body.set_instance_shader_parameter("gait", _gait)
		body.set_instance_shader_parameter("graze", _graze)


## Metres a second at this gait.
func _pace(g: float) -> float:
	var w: float = KINDS[kind].get("walk", WALK_SPEED)
	return g * w if g < 1.0 else lerpf(w, KINDS[kind].get("run", RUN_SPEED), g - 1.0)


func _hero_dist(p: Vector3) -> float:
	if level.mode == "title":
		return INF
	var h: Vector3 = level.hero.global_position
	return Vector2(h.x - p.x, h.z - p.z).length()


# ------------------------------------------------------------------ dhole
func _rest() -> void:
	var clip: String = ["idle", "sit", "scratch-ear", "idle", "sneak"][_rng.randi() % 5]
	if body and _rng.randf() < 0.6: # most of a herd has its nose in the grass
		clip = "sit"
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


func _bolt(h: Vector3, far := 13.0) -> void:
	## Runs for the trees: away from what scared it, never across the trail, and
	## towards the far side of the screen where the player can see it go.
	h.y = position.y
	var best := -INF
	for i in 16:
		var dir := Vector3(sin(TAU * i / 16.0), 0, cos(TAU * i / 16.0))
		var p := position + dir * far
		var score := dir.dot((position - h).normalized()) * 2.0 + dir.dot(Vector3(1, 0, 1).normalized())
		for k in [4.0, 8.0, 13.0]:
			var q: Vector3 = position + dir * k
			score += clampf(level.shape_dist(Vector2(q.x, q.z)), -4.0, 6.0) * 0.4
			score -= level.corruption_at(q.x, q.z) * level.mood.sick_at(q) * 4.0
			score -= absf(level.height_at(q.x, q.z) - position.y) * 1.5
		if score > best:
			best = score
			_goal = p
	_enter("flee", "run", 0.12, 1.1)


func _tick_dhole(dt: float) -> void:
	var d := _hero_dist(position)
	var watch_at: float = KINDS[kind].get("watch", WATCH_AT)
	var scared: bool = d < KINDS[kind].get("flee", FLEE_AT) or (d < 11.0 and level.mode != "title" and level.hero.attacking())
	var hunted := _afraid()
	if hunted and state != "gone" and not (state == "flee" and _t < 4.0):
		_bolt(level.mood.hunt_at(), 20.0)
	elif scared and state != "flee" and state != "gone":
		_bolt(level.hero.global_position)
	match state:
		"rest":
			if d < watch_at:
				_enter("watch", "idle-alert", 0.2)
			elif _t > _goal.x or (anim and not anim.is_playing()):
				if _rng.randf() < 0.6:
					_wander()
				else:
					_rest()
		"watch":
			_turn(level.hero.global_position - position, dt, 5.0)
			if d > watch_at + 1.5 and _t > 1.0:
				_rest()
		"wander":
			if d < watch_at:
				_enter("watch", "idle-alert", 0.2)
			elif _move(_goal, _pace(1.0), dt, 4.0) or _t > 9.0:
				_rest()
		"flee":
			if _move(_goal, KINDS[kind].get("run", RUN_SPEED), dt, 9.0) or _t > 4.0:
				_enter("hidden", "idle-alert", 0.3)
		"hidden":
			if _t > 6.0 and not _afraid() and (_hero_dist(home) > 16.0 or _t > 14.0):
				_goal = home
				_enter("return", "walk", 0.3, 1.6)
		"return":
			if _move(_goal, _pace(1.0) * 1.6, dt, 4.0) or _t > 20.0:
				_rest()
	position.y = level.height_at(position.x, position.z)
	if state == "wander" or state == "return" or state == "flee":
		var c: Dictionary = level.world.collide(position, 0.35) # round trees and walls, not through them
		position = Vector3(c.p.x, position.y, c.p.z)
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
	var high := CIRCLE_H if level.mode == "play" else 19.0 # out of the picture while people talk
	return home + Vector3(cos(_orbit) * CIRCLE_R, high + sin(_orbit * 2.0) * 0.5, sin(_orbit) * CIRCLE_R)


func _tick_kite(dt: float) -> void:
	if _afraid() and not state in ["gone", "takeoff", "perched"]:
		_enter("gone", "flap", 0.2, 1.3)
	match state:
		"gone": # up and away till it is quiet
			var off: Vector3 = position - level.mood.hunt_at()
			off.y = 0.0
			_fly(position + off.normalized() * 6.0 + Vector3(0, 7.0 if position.y < home.y + 22.0 else 0.0, 0), dt, 1.9)
			if off.length() > 40.0:
				position -= off.normalized() * (off.length() - 40.0)
			if _t > 6.0 and not _afraid():
				_enter("circle", "flap", 0.3)
		"perched":
			if _hero_dist(perch) < 5.0 or _afraid():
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


# ------------------------------------------------------------------ myna
## It spends most of its time sitting: on a bough, or hopping about on the
## ground after insects. Between two seats it flies a few easy legs.
var _legs := 0
var _seat_up := false
var _look := 0.0


func _tick_myna(dt: float) -> void:
	if _afraid() and state != "gone":
		_rise()
		_enter("gone", "flap")
	match state:
		"gone":
			var off: Vector3 = position - level.mood.hunt_at()
			off.y = 0.0
			_fly(position + off.normalized() * 6.0 + Vector3(0, 6.0 if position.y < home.y + 20.0 else 0.0, 0), dt, 1.9, 0.05)
			if off.length() > 40.0:
				position -= off.normalized() * (off.length() - 40.0)
			if _t > 6.0 and not _afraid():
				_legs = 1
				_next_leg()
		"fly":
			_fly(_goal, dt, 1.35, 0.05)
			if position.distance_to(_goal) < 1.5 or _t > 6.0:
				_legs -= 1
				if _legs > 0:
					_next_leg()
				else:
					_choose_seat()
		"down":
			var left := position.distance_to(_goal)
			# comes in from above, slows, and drops the last hand's breadth
			_fly(_goal + Vector3(0, clampf(left - 1.0, 0.0, 2.0) * 0.6, 0), dt, clampf(left * 0.35, 0.35, 1.35), 0.0)
			if left < 0.3 or _t > 14.0:
				if left > 1.0:
					_legs = 1
					_next_leg()
					return
				position = _goal
				_from = Vector3.ZERO
				_look = facing
				_goal.x = _rng.randf_range(6.0, 16.0)
				_goal.y = 0.8
				_goal.z = 0.0
				_enter("sit" if _seat_up else "peck", "idle")
		"sit": # looks about in quick turns
			if _hero_dist(position) < 3.5 and absf(level.hero.global_position.y - position.y) < 4.0 or _t > _goal.x:
				_rise()
				return
			_goal.y -= dt
			if _goal.y < 0.0:
				_goal.y = _rng.randf_range(0.5, 2.4)
				_look = facing + _rng.randf_range(-1.1, 1.1)
			facing = lerp_angle(facing, _look, clampf(dt * 14.0, 0, 1))
			rotation = Vector3(-0.16 + sin(_t * 1.3) * 0.03, facing, 0)
		"peck": # hops, stops, pecks
			if _hero_dist(position) < 5.0 or (_t > _goal.x and _goal.x > 0.0):
				_rise()
				return
			_goal.y -= dt
			_goal.z += dt
			if _goal.y < 0.0:
				_goal.y = _rng.randf_range(0.4, 2.2)
				_goal.z = 0.0
				facing += _rng.randf_range(-1.5, 1.5)
				if Vector2(position.x - home.x, position.z - home.z).length() > 3.0:
					facing = atan2(home.x - position.x, home.z - position.z)
				_from = position
			if _goal.z < 0.22 and _from != Vector3.ZERO:
				position = _from + Vector3(sin(facing), 0, cos(facing)) * _goal.z * 1.4
				position.y = level.height_at(position.x, position.z) + sin(_goal.z / 0.22 * PI) * 0.09
			rotation = Vector3(maxf(0.0, sin(_t * 9.0)) * 0.5 if _goal.z > 0.3 and _goal.y > 0.7 else 0.0, facing, 0)


func _next_leg() -> void:
	var a := _rng.randf() * TAU
	_goal = home + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(6.0, 12.0)
	_goal.y = maxf(level.height_at(_goal.x, _goal.z), home.y) + _rng.randf_range(4.0, 6.5)
	_enter("fly", "flap")


## A bough that is free, or a place on the ground, away from him.
func _choose_seat() -> void:
	_seat_up = false
	if not flock or _rng.randf() < 0.5:
		var best := INF
		const N := 13 # squares side by side round its home, 26 m each way: the whole forest took 27 ms
		for q in N * N:
			for l: SliceWorld.Limb in level.world.near_limbs(home + Vector3(q % N - N / 2, 0, q / N - N / 2) * SliceWorld.CELL):
				var mid := l.at(l.length * 0.6)
				var up: float = mid.y - level.height_at(mid.x, mid.z)
				if up < 2.2 or up > 9.0 or absf(l.dir.y) > 0.6 or l in _taken:
					continue
				var far := Vector2(mid.x - home.x, mid.z - home.z).length() + _rng.randf() * 9.0
				if far < minf(best, 20.0) and _hero_dist(mid) > 5.0:
					best = far
					_goal = mid + Vector3(0, l.r(l.length * 0.6) * 0.95, 0)
					_seat_up = true
	if not _seat_up:
		for i in 14:
			var p := home + Vector3(_rng.randf_range(-3, 3), 0, _rng.randf_range(-3, 3))
			p.y = level.height_at(p.x, p.z)
			if _hero_dist(p) > 7.0 and level.world.collide(p, 0.4).n == Vector3.ZERO:
				_goal = p
				_enter("down", "flap")
				return
		_legs = 2
		_next_leg()
		return
	_enter("down", "flap")


## The flock goes up at once, each its own way.
func _rise() -> void:
	vel = Vector3(sin(facing), 1.4, cos(facing)) * 2.5
	_legs = _rng.randi_range(1, 3)
	_next_leg()


## The circle point a little ahead of the bird, so it banks round smoothly.
func _orbit_lead(dt: float) -> Vector3:
	_orbit += dt * FLY_SPEED / CIRCLE_R
	return _orbit_point()


func _fly(to: Vector3, dt: float, fast := 1.0, low := 1.5) -> void:
	var want := (to - position).normalized() * FLY_SPEED * fast * clampf(position.distance_to(to) / 1.5, 0.75, 1.3)
	vel = vel.lerp(want, clampf(dt * 2.0, 0, 1))
	if vel.length() < 0.1:
		vel = Vector3(sin(facing), 0, cos(facing)) * FLY_SPEED
	position += vel * dt
	position.y = maxf(position.y, level.height_at(position.x, position.z) + low)
	var before := facing
	_turn(vel, dt, 5.0)
	var turn := angle_difference(before, facing) / maxf(dt, 0.001)
	_bank = lerpf(_bank, clampf(-turn * 0.5, -0.6, 0.6), clampf(dt * 3.0, 0, 1))
	rotation = Vector3(-atan2(vel.y, Vector2(vel.x, vel.z).length()) * 0.6, facing, _bank)

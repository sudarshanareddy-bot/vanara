class_name SliceGoldenSign
extends Node3D
## The small golden signs that belong with the Om: a lotus that opens petal by
## petal, a lamp flame whose light wakes a kolam on the ground, a temple bell
## with a soft ripple, a conch that sends a ring of light over the land. Carved
## gold, as large as his chest, calm, a few seconds long, with a light of their
## own. Any level may show one: SliceGoldenSign.appear(lv, "lotus", place).
## They are rare: three in a level at most, each kind once, never in a fight, never over Angada
## or the words on the screen. Pictures from tools/make_signs.py.

const DIR := "res://slice/assets/signs/"
const MOST := 3 ## in one level
const LIFE := {"lotus": 6.2, "flame": 5.0, "bell": 4.6, "conch": 4.8}
const BRIGHT := 3.0
const DAY := 0.16 ## how much of the light is left under the sun
## Degrees from upright, how long, which row. The back row first (its heart, then outwards), then the short row in front.
const PETALS := [[0.0, 1.0, 0], [30.0, 1.0, 1], [-30.0, 1.0, 1], [58.0, 0.96, 2], [-58.0, 0.96, 2], [84.0, 0.9, 3], [-84.0, 0.9, 3], [44.0, 0.62, 1], [-44.0, 0.62, 1], [15.0, 0.66, 0], [-15.0, 0.66, 0]]
## The great puzzle of a level, where its file does not say so itself ("sign": "lotus" on the task).
const GREAT := {"rw_forbidden_hill": "water", "rw_two_doors": "door"}
const GOLD := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D gold : source_color, filter_linear;
uniform float show = 1.0;
uniform float glow = 0.0; // 0: plain gold, 1: full of light
uniform float shade = 1.0;
uniform float rise = 1.0; // it is there from the foot up to here
uniform float sway = 0.0;
void vertex() {
	VERTEX.x += sway * (0.5 - UV.y) * (sin(TIME * 4.3) * 0.6 + sin(TIME * 7.1) * 0.4);
}
void fragment() {
	vec4 g = texture(gold, UV);
	float breath = 0.5 + 0.5 * sin(TIME * 1.5);
	ALBEDO = g.rgb * shade * (1.0 + 0.55 * glow * (0.8 + 0.2 * breath)) + vec3(0.10, 0.05, 0.0) * glow * g.r;
	ALPHA = g.a * show * smoothstep(rise * 1.14, rise * 1.14 - 0.14, 1.0 - UV.y);
}
"""
const HALO := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D halo : filter_linear;
uniform float show = 1.0;
uniform float glow = 0.0;
void fragment() {
	float breath = 0.5 + 0.5 * sin(TIME * 1.5);
	ALBEDO = vec3(1.0, 0.55, 0.12) * (0.9 + 0.5 * glow);
	ALPHA = texture(halo, UV).r * mix(0.30, 0.62, glow) * (0.8 + 0.2 * breath) * show;
}
"""
const RIPPLE := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float grow = 0.0; // 0: at the bell, 1: gone
uniform float seed = 0.0;
void fragment() { // a ring drawn by hand: thicker here, thinner there, with gaps
	vec2 p = UV * 2.0 - 1.0;
	float th = atan(p.y, p.x);
	float r = length(p) + 0.02 * sin(th * 3.0 + seed);
	float wide = 0.022 + 0.012 * sin(th * 2.0 + seed * 1.7);
	float line = exp(-pow((r - mix(0.12, 0.92, grow)) / wide, 2.0));
	float torn = smoothstep(-0.55, 0.1, sin(th * 5.0 + seed * 2.3) + 0.5 * sin(th * 9.0 - seed));
	ALBEDO = vec3(1.0, 0.68, 0.22);
	ALPHA = line * torn * 0.6 * (1.0 - grow) * smoothstep(0.0, 0.12, grow);
}
"""

static var _shaders := {}
static var _mesh: QuadMesh

var kind := "lotus"
var lv: SliceLevel
var dark := 1.0 ## 0 in full daylight, 1 at night or in a cave
var ground := Vector3.INF ## where the kolam or the ring lies
var t := 0.0
var face: Node3D
var light: OmniLight3D
var halo: ShaderMaterial
var parts: Array[Dictionary] = [] ## {mat, node, turn, wait}
var lying: Decal
var _placed := false
var _now := false ## it does not wait for quiet: the conch belongs before the battle
var _waited := 0.0
var _rang := false


# ------------------------------------------------------------------ for levels
## Shows one at `at` (where it floats; give the place of the thing, it rises above it of itself).
## more: ground (Vector3, where its light lies on the land), high (metres above `at`, 2.3).
## Returns null when the level has had its three.
static func appear(level: SliceLevel, what: String, at: Vector3, more := {}) -> SliceGoldenSign:
	var had: int = level.get_meta("golden_signs", 0)
	if not LIFE.has(what) or level.get_meta("golden_" + what, false):
		return null # each kind once in a level
	if what in ["flame", "bell"] and had + _owed(level) >= MOST:
		return null # the small ones leave room for the lotus and the conch that are still to come
	level.set_meta("golden_signs", had + 1)
	level.set_meta("golden_" + what, true)
	var s := SliceGoldenSign.new()
	s.kind = what
	s.lv = level
	s.ground = more.get("ground", at)
	s._now = more.get("now", false)
	s.dark = clampf(float(level.weather.now.get("night", 0.0)) * 1.6, 0.0, 1.0) if level.weather else 0.0
	level.add_child(s)
	s.global_position = at + Vector3(0, more.get("high", 2.3), 0)
	return s


## How many of the two great signs this level will still show: the lotus of its great puzzle, the conch of its biggest battle.
static func _owed(level: SliceLevel) -> int:
	var n := 0
	if not level.get_meta("golden_lotus", false) and level.missions.any(func(m: SliceTask) -> bool: return _great(m)):
		n += 1
	if not level.get_meta("golden_conch", false) and (not level.plan.boss.is_empty() or _biggest(level) != null):
		n += 1
	return n


static func _great(task: SliceTask) -> bool:
	return task.d.get("sign", "") == "lotus" or GREAT.get(task.lv.plan.id, "") == task.id


## The main fight with the most foes, in a level that has no boss.
static func _biggest(level: SliceLevel) -> SliceTask:
	var best: SliceTask = null
	for m: SliceTask in level.missions:
		if m.d.type == "fight" and m.d.main and (best == null or m.d.get("guards", []).size() > best.d.get("guards", []).size()):
			best = m
	return best


## The boss is about to come on: the conch, a breath before the fight.
static func boss(level: SliceLevel) -> void:
	appear(level, "conch", level.hero.position, {"now": true})


## He enters a task: the conch, if this is the biggest battle of a level without a boss.
static func battle(task: SliceTask) -> void:
	if task.lv.plan.boss.is_empty() and task.d.type == "fight" and _biggest(task.lv) == task:
		appear(task.lv, "conch", task.lv.hero.position, {"now": true})


## He has found a high or hidden place that the game counts (a lookout): the bell.
static func found(level: SliceLevel, at: Vector3) -> void:
	appear(level, "bell", at)


## A lamp was lit by his hand: the flame, at the first lamp of a level.
static func lamp(l: SliceLamp) -> void:
	appear(l.lv, "flame", l.position, {"high": 3.4 if l.great else 2.5})


## A task is done: the lotus, if this was the level's great puzzle.
static func solved(task: SliceTask) -> void:
	if _great(task):
		var a: Array = task.d.area
		var him: Vector3 = task.lv.hero.position
		var at: Vector3 = task.lv.ground([a[0], a[1]])
		if absf(at.y - him.y) > 3.0 or at.distance_to(him) > 12.0: # the middle of a well or a hall is not where he stands
			at = him
		appear(task.lv, "lotus", at)


## While the level loads: every picture and shader once, so that the first sign costs no freeze.
static func warm(top: Node) -> void:
	for k: String in LIFE:
		var s := SliceGoldenSign.new()
		s.kind = k
		s.scale = Vector3.ONE * 0.002
		top.add_child(s)
		s.set_process(false)
		s.seek(2.0)
		s.light.light_energy = 0.0


# ------------------------------------------------------------------ made
func _ready() -> void:
	if _mesh == null:
		_mesh = QuadMesh.new()
	face = Node3D.new()
	add_child(face)
	halo = _mat(HALO)
	halo.set_shader_parameter("halo", load(DIR + "halo.png"))
	_quad(halo, {"lotus": 2.1, "flame": 1.3}.get(kind, 1.8), Vector3(0, 0, -0.03))
	match kind:
		"lotus":
			for i in PETALS.size():
				var q: Array = PETALS[i]
				var front: bool = q[1] < 0.8
				var p := _gold("petal", 0.5 * q[1], Vector3(sin(deg_to_rad(q[0])) * -0.05, -0.24, 0.004 * i), Vector3(0, 0.23 * q[1], 0))
				p.turn = deg_to_rad(-q[0])
				p.wait = 0.7 + (3 - q[2]) * 0.36 + (0.5 if front else 0.0) # the outermost first, the heart last
				p.mat.set_shader_parameter("shade", 1.06 if front else 0.84 + 0.05 * (3 - q[2]))
		"flame":
			_gold("flame", 0.6).mat.set_shader_parameter("sway", 0.02)
			_lie("kolam")
		"bell":
			for i in 3:
				var m := _mat(RIPPLE)
				m.set_shader_parameter("seed", i * 2.1)
				parts.append({"mat": m, "node": _quad(m, 3.0, Vector3(0, -0.05, -0.02)), "wait": 0.7 + i * 0.62, "ripple": true})
			_gold("bell", 0.8, Vector3(0, 0.3, 0), Vector3(0, -0.3, 0)) # it hangs by its ring
		"conch":
			_gold("conch", 0.85)
			_lie("ring")
	light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.74, 0.36)
	light.omni_range = 8.5
	light.omni_attenuation = 0.9
	light.light_energy = 0.0
	add_child(light)
	visible = false


func _mat(code: String) -> ShaderMaterial:
	if not _shaders.has(code):
		var s := Shader.new()
		s.code = code
		_shaders[code] = s
	var m := ShaderMaterial.new()
	m.shader = _shaders[code]
	m.render_priority = 4
	return m


## A flat picture `size` metres across, at `at` in the plane that faces the camera; `off` moves the picture away from the point it turns about.
func _quad(m: Material, size: float, at: Vector3, off := Vector3.ZERO) -> MeshInstance3D:
	var q := MeshInstance3D.new()
	q.mesh = _mesh
	q.material_override = m
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.extra_cull_margin = 2.0
	var hold := Node3D.new()
	hold.position = at
	q.position = off
	q.scale = Vector3(size, size, 1)
	hold.add_child(q)
	face.add_child(hold)
	return q


func _gold(picture: String, size: float, at := Vector3.ZERO, off := Vector3.ZERO) -> Dictionary:
	var m := _mat(GOLD)
	m.set_shader_parameter("gold", load(DIR + picture + ".png"))
	var p := {"mat": m, "node": _quad(m, size, at, off).get_parent(), "turn": 0.0, "wait": 0.0}
	parts.append(p)
	return p


## What its light draws on the land: it lies on whatever is there, so it neither floats nor sinks.
func _lie(picture: String) -> void:
	lying = Decal.new()
	lying.texture_emission = load(DIR + picture + ".png")
	lying.emission_energy = 0.0
	lying.albedo_mix = 0.0
	lying.size = Vector3(2, 2.6, 2)
	lying.upper_fade = 0.3
	lying.lower_fade = 0.3
	lying.normal_fade = 0.6 # the land, not the legs of whoever stands on it
	lying.top_level = true
	add_child(lying)


# ------------------------------------------------------------------ its few seconds
func _process(dt: float) -> void:
	if not _placed:
		if lv and not _now and _fight():
			_waited += dt
			if _waited > 20.0: # the moment is over: it gives its place back
				lv.set_meta("golden_signs", maxi(0, int(lv.get_meta("golden_signs", 1)) - 1))
				lv.set_meta("golden_" + kind, false)
				queue_free()
			return
		_place()
	seek(t + dt)
	if t >= LIFE[kind]:
		queue_free()


func _fight() -> bool:
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and not d.unaware() and d.position.distance_to(lv.hero.position) < 16.0:
			return true
	return false


## Once, when it appears: beside him and never on him, clear of the goal at the right and the words above and below.
func _place() -> void:
	_placed = true
	var cam := get_viewport().get_camera_3d()
	if cam == null or lv == null or cam.is_position_behind(global_position):
		return
	var view := get_viewport().get_visible_rect().size
	var deep := (global_position - cam.global_position).dot(-cam.global_basis.z)
	var p := cam.unproject_position(global_position)
	if not Rect2(Vector2.ZERO, view).has_point(p):
		_sound()
		return # out of the picture: it stays with its place and is not dragged into view
	p.x = clampf(p.x, view.x * 0.20, view.x * 0.70)
	p.y = clampf(p.y, view.y * 0.24, view.y * 0.62)
	var him := cam.unproject_position(lv.hero.global_position + Vector3(0, 1.0, 0))
	var clear := view.y * 0.20
	if absf(p.x - him.x) < clear and absf(p.y - him.y) < clear * 1.4:
		p.x = him.x + (clear if p.x >= him.x and him.x + clear < view.x * 0.70 else -clear)
	global_position = cam.project_position(p, deep)
	_sound()


func _sound() -> void:
	match kind:
		"bell":
			lv.audio.tone("bell", -7.0, 0.84)
		"conch":
			lv.audio.play("conch", -9.0, 0.0)


## Sets it to its moment `to` (seconds since it appeared); stills use this too.
func seek(to: float) -> void:
	t = to
	visible = true
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam:
		face.global_basis = cam.global_basis.orthonormalized() * Basis.from_scale(global_basis.get_scale())
	var life: float = LIFE[kind]
	var shown := smoothstep(0.0, 0.7, t) * smoothstep(life, life - 0.9, t)
	var full := 0.0
	match kind:
		"lotus":
			full = smoothstep(3.0, 3.8, t)
			for p in parts:
				var open := ease(clampf((t - p.wait) / 1.15, 0.0, 1.0), -2.2)
				p.node.rotation.z = p.turn * open
				p.node.scale = Vector3.ONE * lerpf(0.78, 1.0, open)
			if full > 0.5 and not _rang and lv:
				_rang = true
				lv.audio.tone("bell", -9.0, 1.5)
		"flame":
			full = smoothstep(0.6, 1.8, t)
			parts[0].mat.set_shader_parameter("rise", smoothstep(0.1, 1.1, t))
			_spread(1.0, 3.2, 3.0, 7.5, 2.4)
		"bell":
			full = smoothstep(0.4, 1.0, t) * smoothstep(life, 2.4, t)
			for p in parts:
				if p.has("ripple"):
					p.mat.set_shader_parameter("grow", clampf((t - p.wait) / 1.7, 0.0, 1.0))
				else:
					p.node.rotation.z = 0.26 * sin((t - 0.5) * 5.2) * exp(-maxf(t - 0.5, 0.0) * 0.75) * smoothstep(0.3, 0.6, t)
		"conch":
			full = smoothstep(0.5, 1.2, t) * smoothstep(life, 3.0, t)
			parts[0].node.scale = Vector3.ONE * lerpf(0.86, 1.0, smoothstep(0.0, 0.9, t))
			_spread(0.8, 3.4, 2.0, 19.0, 2.0)
	for p in parts:
		if not p.has("ripple"):
			p.mat.set_shader_parameter("show", shown)
			p.mat.set_shader_parameter("glow", full)
	halo.set_shader_parameter("show", shown)
	halo.set_shader_parameter("glow", full)
	light.light_energy = shown * BRIGHT * lerpf(DAY, 1.0, dark) * (0.7 + 1.3 * full)


## The picture on the land grows from `small` to `wide` metres between `from` and `till`, and its light comes and goes with it.
func _spread(from: float, till: float, small: float, wide: float, bright: float) -> void:
	var k := clampf((t - from) / (till - from), 0.0, 1.0)
	var across := lerpf(small, wide, ease(k, 0.45))
	lying.size = Vector3(across, 2.6, across)
	lying.global_position = ground if ground.is_finite() else global_position - Vector3(0, 2.3, 0)
	lying.global_basis = Basis.IDENTITY
	lying.emission_energy = bright * smoothstep(0.0, 0.2, k) * smoothstep(LIFE[kind] - 0.4, till - 0.6, t) * lerpf(0.55, 1.0, dark)

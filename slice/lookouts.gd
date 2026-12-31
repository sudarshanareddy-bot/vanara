class_name SliceLookouts
extends Node3D
## High places. When Angada stands on top of a hill and nobody hunts him, the
## camera sinks down behind his shoulder and the whole country lies before him.
## The lookouts a file names ("lookouts") also have a pile of prayer stones on
## them; from there he learns what the far places are called, and they are
## written on the map for good.

const HIGH := 5.5 ## metres above the land before him that open the view
const LIFT := 2.6 ## how far above his head the wide view looks
const PITCH := 11.0
const BACK := 13.5
const STROLL := 3.0 ## metres a second: faster than this he is on his way, not looking
const FAR := 58.0 ## degrees of tilt between the usual camera and the wide view that are too many to fly

var lv: SliceLevel
var list: Array = [] ## {id, name, at, says, shows, seen}
var wide := 0.0 ## 0 the ordinary camera, 1 the wide view
var here := {} ## the lookout he stands on
var _on := 0.0
var _check := 0.0
var _high := false
var _pace := 0.0 ## metres a second over the ground, measured here
var _last := Vector3.INF
var _ys: Array[float] = [] ## how high he stood in the last half second
var _span := 0.0 ## degrees of tilt between the usual camera and the wide view, where he stands now
var _fy: Array[float] = [] ## how high he stood in each of the last frames (0.15 s): a plunge shows here at once
var _held: Array = [] ## camera and focus as they were when the picture began to close: nothing moves while it closes
var _sunk := false ## the land behind him stands above the wide view's camera: he has gone down over an edge
var snap := false ## the picture opens again: the level puts the usual camera straight on him
var _dip := -1.0 ## the picture is closing because he dropped out of the wide view


func setup(level: SliceLevel) -> void:
	lv = level
	var known: Array = lv.progress.hero_part().once
	for q in lv.plan.d.lookouts:
		var l: Dictionary = SlicePlan.filled(q, {"id": "", "name": "", "at": [0, 0], "says": "", "shows": []})
		l.seen = "look:" + l.id in known
		l.pos = lv.world.floor_at(Vector3(l.at[0], lv.height_at(l.at[0], l.at[1]) + 1.0, l.at[1]), 1.0).y
		l.pos = Vector3(l.at[0], l.pos, l.at[1])
		list.append(l)
		_cairn(l)


## Has he stood where one sees this place?
func knows(place: String) -> bool:
	return list.is_empty() or list.any(func(l): return l.seen and place in l.shows)


## Flat stones laid one on another, a saffron cloth round them.
func _cairn(l: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(l.id)
	var at: Vector3 = l.pos + Vector3(0.95, 0, -0.95) # to his right, never before him
	at.y = lv.height_at(at.x, at.z) - 0.1
	var mat := SliceBoulders.material(lv.ground_mask)
	var y := 0.0
	for i in 6:
		var s := 0.44 - i * 0.055
		var mi := MeshInstance3D.new()
		mi.mesh = SliceBoulders.models()[[1, 4, 1, 6, 1, 6][i]]
		mi.scale = Vector3(s, s * 0.42, s)
		mi.position = at + Vector3(rng.randf_range(-0.04, 0.04), y + s * 0.2, rng.randf_range(-0.04, 0.04))
		mi.rotation.y = rng.randf() * TAU
		mi.material_override = mat
		add_child(mi)
		y += s * 0.42
	var pole := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.02
	c.bottom_radius = 0.035
	c.height = 2.6
	pole.mesh = c
	pole.position = at + Vector3(0, 1.3, 0)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.25, 0.16, 0.09)
	pole.material_override = wood
	add_child(pole)
	var cloth := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.orientation = PlaneMesh.FACE_Z
	q.size = Vector2(1.0, 0.5)
	q.subdivide_width = 10
	cloth.mesh = q
	cloth.position = at + Vector3(0, 2.3, 0)
	cloth.rotation.y = -PI * 0.7 # broadside to the camera
	var sm := ShaderMaterial.new()
	sm.shader = Shader.new()
	sm.shader.code = """
shader_type spatial;
render_mode cull_disabled;
global uniform vec4 weather;
void vertex() {
	float k = VERTEX.x + 0.5;
	VERTEX.x = k;
	VERTEX.y *= 1.0 - k * 0.8;
	VERTEX.z += sin(k * 6.0 - TIME * 5.0) * 0.11 * k;
	VERTEX.y += sin(k * 4.0 - TIME * 3.3) * 0.05 * k - k * k * 0.12 / max(weather.z, 0.5);
}
void fragment() { ALBEDO = vec3(0.80, 0.17, 0.015); ROUGHNESS = 0.9; BACKLIGHT = vec3(0.12, 0.03, 0.0); }
"""
	cloth.material_override = sm
	add_child(cloth)


func _calm() -> bool:
	var h := lv.hero
	# A lookout is for standing and looking: it does not open while he runs over a ridge, and gives way when he runs on.
	var slow := _pace < STROLL
	return not h.dead and h.mover.grounded() and slow and not h.crouching and lv.stage != "boss" and lv._live_demons() == 0


## Is the land before him well below his feet?
func _above() -> bool:
	var p := lv.hero.position
	var sum := 0.0
	for far: float in [16.0, 28.0]:
		for side: float in [-0.55, 0.0, 0.55]:
			var d := Vector3(0.7071, 0, 0.7071).rotated(Vector3.UP, side) * far
			sum += maxf(lv.height_at(p.x + d.x, p.z + d.z), SliceWorld.WATER) / 6.0
	# and the camera needs room behind him
	return p.y - sum > HIGH and lv.height_at(p.x - 7.0, p.z - 7.0) < p.y + 0.5


func tick(dt: float) -> float:
	_check -= dt
	if _check <= 0.0:
		_check = 0.15
		var p := lv.hero.position # measured here: whatever carries him counts too
		_pace = Vector2(p.x - _last.x, p.z - _last.z).length() / 0.15 if _last != Vector3.INF else 0.0
		_last = p
		_ys.append(p.y)
		if _ys.size() > 3:
			_ys.pop_front()
		here = {}
		for l in list:
			if Vector2(lv.hero.position.x - l.pos.x, lv.hero.position.z - l.pos.z).length() < 3.6 and lv.hero.position.y > l.pos.y - 1.6:
				here = l
		_high = _calm() and (not here.is_empty() or _above())
		if _high and wide <= 0.0 and _span > FAR: # beside a wall the usual camera looks down steeply: no flight from there
			_high = false
		if _high and not here.is_empty() and wide > 0.55 and not here.seen:
			_learn(here)
	if _dip >= 0.0: # closed for a moment: the usual camera is there when it opens again
		_dip -= dt
		if _dip < 0.0:
			wide = 0.0
			_on = 0.0
			_held = []
			_sunk = false
			snap = true
			lv._aim_tilt = INF
			lv.hud.fade_to(0.0, SliceViews.DIP * 1.6)
		return smoothstep(0.0, 1.0, wide)
	# He jumps or falls from the high place while the camera is still low behind him, or the usual camera waits steeply
	# over a wall: flying there would tilt the picture fast and stone would hide him on the way. A calm camera closes
	# for a moment instead (docs/MAKING-LEVELS.md, "A calm camera", rule 5).
	var drops: bool = not _ys.is_empty() and lv.hero.position.y < _ys[0] - 2.5 # in under half a second: over an edge, not down a slope
	_fy.append(lv.hero.position.y)
	while _fy.size() > maxi(2, int(0.15 / maxf(dt, 0.001))):
		_fy.pop_front()
	drops = drops or lv.hero.position.y < _fy[0] - 1.2 # 8 m/s downwards: no slope he can run gives that
	if SliceViews.calm and wide > 0.12 and (drops or _sunk or not _high and _span > FAR) and lv.hud.fade.color.a < 0.05:
		_dip = SliceViews.DIP
		lv.hud.fade_to(1.0, SliceViews.DIP)
		return smoothstep(0.0, 1.0, wide)
	_on = move_toward(_on, 1.0 if _high else 0.0, dt / (0.6 if _high else 0.15))
	wide = move_toward(wide, 1.0 if _on >= 1.0 else 0.0, dt / (1.9 if _on >= 1.0 else clampf(_span * 1.5 / 31.0, 0.8, 3.0) if SliceViews.calm else 0.7))
	return smoothstep(0.0, 1.0, wide)


## While the picture closes the camera stands still: following a plunge for those few frames tilts it fast.
func hold(pos: Vector3, focus: Vector3) -> Array:
	if _dip < 0.0:
		return []
	if _held.is_empty():
		_held = [pos, focus]
	return _held


## Every frame, before tick(): where the usual camera stands.
func note(usual: Vector3, focus: Vector3) -> void:
	var to := usual - focus - Vector3(0, 1.0, 0)
	_span = absf(rad_to_deg(atan2(to.y, Vector2(to.x, to.z).length())) - PITCH)


func eye(usual: Vector3, focus: Vector3, k: float) -> Vector3:
	var p := deg_to_rad(PITCH)
	var low := focus + Vector3(-0.7071 * cos(p), 0, -0.7071 * cos(p)) * BACK + Vector3(0, 1.0 + BACK * sin(p), 0)
	var land := lv.height_at(low.x, low.z) + 1.2
	_sunk = land > low.y + 0.3 # lifting the camera over it would tilt the picture as fast as he goes down
	low.y = maxf(low.y, land)
	return usual.lerp(low, k)


func _learn(l: Dictionary) -> void:
	l.seen = true
	if lv.progress.going:
		lv.progress.once("look:" + l.id)
	lv.devotion.deed("look", l.id)
	lv.styles.feat("find", "look_" + l.id)
	lv.hud.note("Lookout", l.name, l.says, 6.0)
	if not l.shows.is_empty():
		lv.hud.toast("New names on your map")

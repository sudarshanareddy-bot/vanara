class_name SliceGiant
extends SliceArts
## A giant, too big to fight from below: Kumbhakarna, or the sea beast Makara.
## Angada climbs him: by the legs, or by the hand that his blow leaves on the
## ground. A gold mark shows where; E near it, or a jump against him, is enough,
## from any side and at any moment but the first seconds of a stage, when he is
## on his guard. Then the stick climbs, E holds on when he shakes, and the blows
## land where it hurts. A slip costs height, not the climb. After so many blows
## he throws Angada off and goes over to his next stage.
##
## In the file, besides what lord.gd reads:
##   route    "man", or "beast" for Makara: what his skin is made of (hide.gd)
##   scars    for each stage the place that can be hurt: [part, how far along it, which way it looks]
##   strikes  blows that place takes (a fully drawn one counts for two); one climb is one stage
##   swat     how hard his other hand hits
## Moves: palm (a ring; then the way up is open; "twice": the other hand first),
## trample (steps that follow Angada), stomp, quake, volley, hurl, breath.
##
## What a level may use: the signals foot_comes and foot_fell; sink_in("knee" or "chest",
## secs): the ground swallows him, his hand comes down to hold him up and can be struck
## and climbed; hold_arm(secs): roots or ropes hold his arm down, the way up is open.

signal foot_comes(at: Vector3, left: float) ## where the next step will land, and in how many seconds
signal foot_fell(at: Vector3)

const CLIMB := 2.1 ## metres a second
const STRIDE := 0.62 ## metres that his body goes up with each pull
const REACH := 1.7 ## how near the scar he must be
const SWAT := 1.35
const GRAB := 4.2 ## from his chest to the skin: near enough to leap at it
const HANGS := 1.7 ## seconds he can hang on by one hand while he is shaken
const DRAWN := 0.8 ## seconds until a blow is fully drawn
const WARN := 1.0 ## seconds between his growl and the shaking
const WOUND := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform bool lies = false;
varying vec3 at;
void vertex() { at = lies ? vec3(UV, 0.0) : VERTEX * 2.0; }
void fragment() {
	float r = length(at.xy);
	float bolt = abs(at.x + 0.24 * sin(at.y * 7.0) + 0.1 * sin(at.y * 19.0));
	float crack = smoothstep(0.17, 0.02, bolt) * smoothstep(1.0, 0.5, r);
	float beat = 0.7 + 0.3 * sin(TIME * 5.0);
	ALBEDO = vec3(1.0, 0.5, 0.12) * smoothstep(1.0, 0.0, r) * 0.22 * beat + vec3(1.0, 0.86, 0.5) * crack * 1.6 * beat;
}
"""

const HOLD := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec3 light = vec3(1.0, 0.7, 0.18);
uniform float closes = -1.0; // 0..1: a second ring runs in on the first, and then it falls
uniform bool lies = false;
varying vec3 at;
void vertex() { at = lies ? vec3(UV, 0.0) : VERTEX * 2.0; }
void fragment() {
	// an open hand in a ring
	vec2 p = at.xy * 1.15;
	float r = length(at.xy);
	float hand = smoothstep(0.03, -0.03, length((p - vec2(0.0, -0.22)) / vec2(1.0, 1.05)) - 0.25);
	for (int i = 0; i < 4; i++) {
		float x = (float(i) - 1.5) * 0.135;
		float top = 0.42 - abs(float(i) - 1.6) * 0.07;
		vec2 q = p - vec2(x, clamp(p.y, -0.1, top));
		hand = max(hand, smoothstep(0.03, -0.02, length(q) - 0.055));
	}
	vec2 a = p - vec2(0.2, -0.22);
	vec2 b = vec2(0.2, 0.24);
	hand = max(hand, smoothstep(0.03, -0.02, length(a - b * clamp(dot(a, b) / dot(b, b), 0.0, 1.0)) - 0.06));
	float beat = closes < 0.0 ? 0.72 + 0.28 * sin(TIME * 4.0) : 0.8 + 0.5 * closes;
	float ring = smoothstep(closes < 0.0 ? 0.09 : 0.05, 0.0, abs(r - 0.82));
	if (closes >= 0.0) {
		ring += smoothstep(0.82 * closes + 0.02, 0.82 * closes - 0.1, r) * 0.35 + smoothstep(0.05, 0.0, abs(r - 0.82 * closes));
	}
	ALBEDO = light * (hand * 1.1 + ring * 0.9 + smoothstep(1.0, 0.2, r) * 0.18) * beat;
}
"""

var rider := false
var hide: SliceHide
var at: Array = [] ## where he hangs: [part, t, a]
var _hits := 0
var _shake := 0.0 ## > 0: seconds until he shakes himself; < 0 shaking
var _shakes: Array = [] ## [seconds until it, how long it lasts], one after another
var _open := 0.0
var _slip := 0.0
var _charge := 0.0 ## how long the blow has been drawn
var _power := 0.0
var _stab := -1.0 ## seconds since it was let go
var _swat := -1.0 ## seconds since his hand came up
var _swat_cd := 0.0
var _swat_at: Array = []
var _grips := {}
var _pull := 0.0 ## metres climbed: the beat of his hands and feet
var _pace := 0.0 ## 0 he hangs, 1 he climbs
var _flight := 1.0 ## 0..1: on his way through the air to the skin
var _from := Vector3.ZERO
var _wary := 4.0 ## seconds until the giant forgets to guard his legs
var _asked := 0.0 ## E was pressed a moment ago
var _knock := 0.0 ## seconds he still slides down after a knock
var _dangle := 0.0 ## 0 all fours hold, 1 he hangs by one hand
var _swing := 0.0
var _clear := Vector2.ZERO ## how far his chest and his hips keep off what swells out under them
var _swing_v := 0.0
var _marks: Array = []
var _clock := 0.0
var _down := 0.0 ## 1: he is down, his arm along the ground
var _away := Vector3.BACK
var _up := Vector3.UP
var _body := Vector3.ZERO
var _wound: MeshInstance3D
var _palm_ring: MeshInstance3D
var _steps := 0
var beast: SliceBeast
var _held := false ## his hand is down and can be struck


func _new_look() -> void:
	super()
	if plan.get("route") == "beast":
		beast = level.get_meta("beast") if level and level.has_meta("beast") and is_instance_valid(level.get_meta("beast")) else null
		if beast and beast.get_parent() == level: # made while the level was loading (SliceWarm)
			beast.process_mode = Node.PROCESS_MODE_INHERIT
			beast.visible = true
			beast.reparent(self, false)
		else:
			beast = SliceBeast.new()
			add_child(beast)
		model.visible = false


func tall() -> float:
	return plan.get("tall", 11.0)


const LOOKS := 3.4 ## seconds the freed beast looks at him before it goes under


## The last chain is off: its head comes down to him, it looks, and the sea takes it back.
func _set_free(dt: float) -> void:
	var h: SliceHero = level.hero
	if st_t < LOOKS:
		var near := (position - h.position) * Vector3(1, 0, 1)
		beast.look_at_him(h.position + near.normalized() * near.length() * 0.5 + Vector3(0, 2.4, 0))
	else:
		if st_t - dt < LOOKS:
			level.audio.play_at("roar", position, -4.0, 0.5)
		if beast.position.y > -6.0 and fmod(st_t, 0.22) < dt:
			SliceFx.splash(level, position + Vector3(sin(facing), 0, cos(facing)) * 1.6 + Vector3(randf_range(-2.4, 2.4), 0.3, randf_range(-2.4, 2.4)), 2.6)
		beast.look_at_him(position + Vector3(sin(facing), 0, cos(facing)) * 3.0 + Vector3(0, 2.4, 0))
		beast.position.y -= dt * 9.0 * smoothstep(LOOKS, LOOKS + 0.9, st_t)


func _parting_time() -> float:
	return LOOKS + 1.7 if beast else super()


## How much bigger than the giant these numbers were found with.
func _big() -> float:
	return tall() / 11.0


## Where his hand (or Makara's snout) is: from here he can be climbed.
func _hand() -> Vector3:
	return beast._head.global_position if beast else _joint("DEF-hand.R")


func _every_frame(dt: float) -> void:
	super(dt)
	_open = maxf(0.0, _open - dt)
	_clock += dt
	if beast:
		if state == "held":
			_set_free(dt)
		beast.tick(dt, state, st_t, wind)
	else:
		_lay_arm(dt)
	var h: SliceHero = level.hero
	_sash(h)
	_thin_out(dt)
	if rider:
		_ride(h, dt)
		return
	_wary = maxf(0.0, _wary - dt)
	_asked = 0.5 if h.input_enabled and Input.is_action_just_pressed("s_interact") else maxf(0.0, _asked - dt)
	var open := _may_climb(h)
	_show_marks(h, open)
	if not open:
		return
	var it := _nearest(h.position + Vector3(0, 1.1, 0))
	var far: float = it[1]
	var flies: bool = h.mover.state == "air"
	if far > GRAB:
		return
	level.tip = "[s_interact]  Climb him!"
	var way := (hide.spot(it[0][0], it[0][1], it[0][2]) - h.position) * Vector3(1, 0, 1)
	var stick := h._stick()
	var push := Vector3(-1, 0, 1).normalized() * stick.x + Vector3(1, 0, 1).normalized() * stick.y
	if _asked > 0.0 or h.input_enabled and Input.is_action_pressed("s_interact") or flies and far < 2.4 and push.dot(way.normalized()) > 0.3:
		_mount(h, it[0])


## What of him comes between the eye and Angada gives way, dotted, while he is climbed (poly_body.gdshader).
func _thin_out(dt: float) -> void:
	var low: bool = rider and not beast and (String(at[0]).begins_with("shin") or String(at[0]).begins_with("thigh") or at[0] == "waist") # higher up nothing hangs before the eye, and the hand that comes for him must be seen
	var k := move_toward(_thin, 1.0 if low else 0.0, dt * 4.0)
	if k == 0.0 and _thin == 0.0:
		return
	_thin = k
	if _skins.is_empty():
		for m: MeshInstance3D in skel.find_children("*", "MeshInstance3D", true, false):
			for s in m.get_surface_override_material_count():
				var own := m.get_active_material(s) as ShaderMaterial
				if own and own.shader and own.shader.resource_path.ends_with("poly_body.gdshader") and not own in _skins:
					_skins.append(own)
	for m in _skins:
		m.set_shader_parameter("climber", Vector4(_seen.x, _seen.y, _seen.z, _thin))


var _thin := 0.0
var _seen := Vector3.ZERO
var _skins: Array[ShaderMaterial] = []


## The long front of his dhoti is flung to the other side while someone climbs his legs:
## it must never hang between the eye and Angada.
func _sash(h: SliceHero) -> void:
	if _cloth == null:
		_cloth = skel.get_node_or_null("PolySway") as PolySway
	if _cloth == null:
		return
	var p := model.global_transform.affine_inverse() * h.position
	var low := h.position.y < _joint("DEF-hips").y + 0.6
	_cloth.aside = (-0.95 if p.x > 0.0 else 0.95) if rider and low else 0.0


var _cloth: PolySway


func _may_climb(h: SliceHero) -> bool:
	if h.dead or h.mounted or dead or state in ["dormant", "emerge", "turn", "stunned", "held", "dead", "ridden"] or h.mover.on_climb() or h.mover.state in ["hang", "hoist", "swim"]:
		return false
	return state == "rest" if beast else state == "rest" or _wary <= 0.0


func _hide() -> SliceHide:
	if hide == null:
		hide = SliceHide.of_beast(beast) if beast else SliceHide.of(skel)
	return hide


## The skin nearest to a point: [place, metres].
func _nearest(p: Vector3) -> Array:
	var best := []
	var least := INF
	for part: String in _hide().parts:
		if not beast and (part in ["back", "head", "waist"] or not hide.parts[part].climbs):
			continue
		var f := hide.find(part, p)
		var q := hide.spot(part, f.x, f.y)
		var far := q.distance_to(p)
		# a low place on the leg is as good as a high one: he leaps at it
		if q.y < p.y + 2.6 and far < least:
			least = far
			best = [part, f.x, f.y]
	return [best, least]


## Gold hands on the skin where he can be climbed, one on each leg and on the
## hand that lies on the ground, always on the side that Angada sees.
func _show_marks(h: SliceHero, open: bool) -> void:
	var some: Array = [["head", 2.4]] if beast else [["shin", 0.45], ["shinL", 0.45], ["forearm", 0.7]]
	while _marks.size() < some.size():
		_marks.append(_mark_of(Color(1.0, 0.74, 0.2)))
	var best := Vector3.INF
	for i in some.size():
		var m: MeshInstance3D = _marks[i]
		m.visible = open and (i < 2 or state == "rest")
		if not m.visible:
			continue
		var part: String = some[i][0]
		var d: Dictionary = _hide().parts[part]
		var t: float = some[i][1] if beast else lerpf(d.lo, d.hi, some[i][1])
		var see: Vector3 = level.cam.global_position if level.cam else h.position
		var a := hide.find(part, see).y
		_lay_mark(m, part, t, a, _big())
		var p := hide.spot(part, t, a)
		if p.distance_to(h.position) < best.distance_to(h.position):
			best = p
	level.hud.point_at = best if open and best.distance_to(h.position) > GRAB + 1.5 else Vector3.INF


## The mark is a piece of cloth laid over his skin there, and it rides on the bone.
func _lay_mark(m: MeshInstance3D, part: String, t: float, a: float, size: float) -> void:
	if beast:
		var n := hide.out(part, t, a)
		var x := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
		m.global_transform = Transform3D(Basis(x, n.cross(x), n).scaled(Vector3(1.5, 1.7, 0.2) * size), hide.spot(part, t, a))
		return
	var is_: Array = m.get_meta("lies", ["", 0.0, 0.0, 0.0])
	if is_[0] != part or absf(is_[1] - t) > 0.01 or absf(angle_difference(is_[2], a)) > 0.12 or absf(is_[3] - size) > 0.05:
		m.set_meta("lies", [part, t, a, size])
		m.mesh = _patch(part, t, a, size)
	m.global_transform = hide._frame(part)


func _patch(part: String, t: float, a: float, size: float) -> ArrayMesh:
	var p := hide.spot(part, t, a)
	var n := hide.out(part, t, a)
	var x := Vector3.UP.cross(n).normalized() if absf(n.y) < 0.9 else Vector3.RIGHT
	var y := n.cross(x)
	var into := hide._frame(part).affine_inverse()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 10
	for i in N + 1:
		for j in N + 1:
			var u := Vector2(i, j) / N * 2.0 - Vector2.ONE
			var q := p + (x * u.x * 0.75 + y * u.y * 0.85) * size
			var f := hide.find(part, q)
			var on := hide.spot(part, f.x, f.y) if (into * q).y > hide.parts[part].lo and (into * q).y < hide.parts[part].hi else q
			on = q + (on - q).limit_length(0.8 * size)
			st.set_uv(u)
			st.set_normal((into.basis * n).normalized())
			st.add_vertex(into * (on + n * 0.07))
	for i in N:
		for j in N:
			var k := i * (N + 1) + j
			for c in [k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1]:
				st.add_index(c)
	return st.commit()


# ------------------------------------------------------------------ his arm on the ground
## He goes down on one knee behind his blow, and his palm really lies where it fell.
func _lay_arm(dt: float) -> void:
	var down: bool = state == "rest" or state == "palm" and st_t > wind - 0.2
	_down = move_toward(_down, float(down), dt * (6.0 if down else 1.3))
	if _down <= 0.0:
		return
	var l := SliceLimbs.on(skel)
	var k := smoothstep(0.0, 1.0, _down)
	var up := tall()
	var b := Basis(Vector3.UP, rotation.y)
	l.sink = up * 0.2 * k
	l.bend = 1.0 * k
	l.aim("foot.L", position + b * Vector3(0.11, 0.045, 0.2) * up, k, b * Vector3(0.35, 0.3, 1.0))
	l.aim("foot.R", position + b * Vector3(-0.11, 0.06, -0.3) * up, k, b * Vector3(-0.4, -0.2, 1.0))
	l.aim("hand.R", target_pos + Vector3(0, 0.1, 0), k, b * Vector3(-1.0, 0.7, 0.0), Vector3.UP, (target_pos - position) * Vector3(1, 0, 1), 0.12)
	l.aim("hand.L", position + b * Vector3(0.16, 0.3, 0.3) * up, k, b * Vector3(1.0, 0.2, -0.3))
	l.look_up = 0.5 * k
	if _down < 0.05 and not down:
		l.rest()


## Giants hardly walk: they turn, and take a slow step now and then.
func _on_chase(dt: float, to: Vector3, dist: float) -> void:
	turn_towards(to, dt, 1.6)
	if cd <= 0.0:
		var id := _next if _next != "" else _choose(dist)
		_next = ""
		if id != "":
			_lost_for = 0.0
			begin(id)
			return
		_lost_for += dt
	if dist > float(plan.get("near", 6.0)) * _big() and beast == null:
		position += to.normalized() * speed * dt
		play_clip("walk", 0.4, 0.45)
	else:
		play_clip("idle", 0.5, 0.5)


# ------------------------------------------------------------------ palm: the blow that opens the way
func _go_palm() -> void:
	wind = move.wind / quick * randf_range(0.88, 1.25) # nobody can count along with him
	if _steps > 0:
		wind = 0.95 / quick
	_glint = true
	var h: SliceHero = level.hero
	var to := (h.position + h.vel * Vector3(1, 0, 1) * 0.4 - position) * Vector3(1, 0, 1)
	var arm: float = plan.get("arm", 8.5)
	if beast == null: # no farther than he can lay it down, and never between his own feet
		arm = tall() * 0.6
		to = to.normalized() * maxf(to.length(), tall() * 0.36) if to.length() > 0.1 else forward() * arm
	target_pos = level.world.in_ring(position + to.limit_length(arm), 1.0)
	target_pos.y = level.world.floor_at(target_pos + Vector3(0, 1, 0), 0.0, false).y
	move_name = "palm"
	_set_state("palm")
	_attack_clip("Overhead_Slam")
	_mark("ring", target_pos, 0.0, {"far": move.radius})
	level.audio.play_at("roar", position, 0.0, 0.5)


func _on_palm(dt: float, _to: Vector3, _dist: float) -> void:
	var to := (target_pos - position) * Vector3(1, 0, 1)
	if _warn(dt, to, 5.0):
		_clear_marks()
		level.ground_impact(target_pos, 2.6)
		level.kick(0.8)
		var h: SliceHero = level.hero
		if h.position.distance_to(target_pos) < move.radius:
			_hit_hero(move.dmg, target_pos)
		if _steps == 0 and randf() < float(move.get("twice", 0.0)): # up again at once
			_steps = 1
			stop_action()
			if beast:
				beast.lay(target_pos)
				beast.lift()
			_go_palm()
			return
		_steps = 0
		since = 0
		_wary = 0.0
		_set_state("rest")
		if beast:
			beast.lay(target_pos)
		_tell("climb", "His arm lies on the ground. Climb him!" if beast == null else "Its head is down. Climb its neck!")


func _tell(what: String, words: String) -> void:
	if not arena.told.has(what):
		arena.told[what] = true
		level.hud.toast(words)


func _on_rest(_dt: float, _to: Vector3, _dist: float) -> void:
	if beast == null:
		_hold_clip("Overhead_Slam", 0.92)
	if st_t > move.get("rest", 4.0) and not rider:
		_rise()


## See the heading. True: it took hold.
func sink_in(how := "knee", secs := 5.0) -> bool:
	return _pinned({"knee": 0.13, "chest": 0.4}.get(how, 0.13), secs)


func hold_arm(secs := 6.0) -> bool:
	return _pinned(0.0, secs)


func _pinned(deep: float, secs: float) -> bool:
	if rider or beast or dead or state in ["dormant", "emerge", "turn", "stunned", "held", "rest", "ridden"]:
		return false
	_clear_marks()
	stop_action()
	_steps = 0
	_wary = 0.0
	since = 0
	var to: Vector3 = (level.hero.position - position) * Vector3(1, 0, 1)
	to = to.normalized() if to.length() > 0.3 else forward()
	facing = atan2(to.x, to.z)
	target_pos = level.world.in_ring(position + to * tall() * 0.42, 1.0)
	target_pos.y = level.height_at(target_pos.x, target_pos.z)
	move = {"kind": "held", "rest": secs}
	_deep = deep
	_in_hole = deep > 0.0
	_held = true
	_set_state("rest")
	level.ground_impact(target_pos, 2.0)
	level.kick(0.6)
	return true


func _rise() -> void:
	_held = false
	anim.speed_scale = 1.0
	stop_action()
	if beast:
		beast.lift()
	_over(0.8)


## Near his feet there is no safe place for long.
func _go_stomp() -> void:
	wind = move.wind / quick
	_glint = true
	move_name = "stomp"
	_set_state("stomp")
	_attack_clip("Boss_Stamp")
	_mark("ring", position, 0.0, {"far": move.radius})


func _on_stomp(dt: float, to: Vector3, _dist: float) -> void:
	if _warn(dt, to, 1.0):
		_clear_marks()
		level.ground_impact(position, 2.4)
		var h: SliceHero = level.hero
		if h.position.distance_to(position) < move.radius and h.position.y - position.y < 1.2:
			_hit_hero(move.dmg, position)
		_over(0.9)


## He walks over Angada: one foot after the other comes down where he runs.
func _go_trample() -> void:
	move_name = "trample"
	_steps = int(move.get("steps", 3))
	_set_state("trample")
	_next_foot(1.25)


func _next_foot(w: float) -> void:
	wind = w / quick
	st_t = 0.0
	_glint = true
	var h: SliceHero = level.hero
	var to := (h.position + h.vel * Vector3(1, 0, 1) * 0.3 - position) * Vector3(1, 0, 1)
	target_pos = level.world.in_ring(position + to.limit_length(7.5 * _big()), 1.0)
	target_pos.y = level.world.floor_at(target_pos + Vector3(0, 1, 0), 0.0, false).y
	_attack_clip(own_or("Stamp_R" if _steps % 2 else "Stamp_L", "Boss_Stamp"))
	_mark("ring", target_pos, 0.0, {"far": move.radius})
	foot_comes.emit(target_pos, wind)


func _on_trample(dt: float, _to: Vector3, _dist: float) -> void:
	var to := (target_pos - position) * Vector3(1, 0, 1)
	if to.length() > 1.6:
		position += to.normalized() * minf(to.length() - 1.5, 6.0 * dt)
	if _warn(dt, to, 3.0):
		_clear_marks()
		level.ground_impact(target_pos, 2.2)
		level.kick(0.5)
		var h: SliceHero = level.hero
		if h.position.distance_to(target_pos) < move.radius:
			_hit_hero(move.dmg, target_pos)
		foot_fell.emit(target_pos)
		if state != "trample": # what it met has caught him
			return
		_steps -= 1
		if _steps > 0:
			_next_foot(0.98)
		else:
			_over(0.7)


# ------------------------------------------------------------------ on his back
func _mount(h: SliceHero, where: Array) -> void:
	rider = true
	_count("climb") # what he did to the wound before still counts
	_shakes = [[randf_range(5.0, 6.5), 1.0]]
	_shake = _shakes[0][0]
	_slip = 0.0
	_knock = 0.0
	_dangle = 0.0
	_charge = 0.0
	_stab = -1.0
	_swat = -1.0
	_swat_cd = randf_range(4.0, 6.0)
	_asked = 0.0
	_grips.clear()
	_heading = Vector3.ZERO
	_tilt = INF
	at = hide.outer(where)
	if beast or state == "rest": # an arm on the ground: he starts on its upper side
		for i in 24:
			var q := TAU * i / 24.0
			if hide.out(at[0], at[1], q).y > hide.out(at[0], at[1], at[2]).y:
				at[2] = q
	_up = hide.way(at, _scar()).normalized() if beast or state == "rest" else Vector3.UP
	_away = hide.out(at[0], at[1], at[2])
	for i in 12: # high enough that his feet are off the ground
		if beast or hide.spot(at[0], at[1], at[2]).y > level.height_at(h.position.x, h.position.z) + 1.7 or absf(_away.y) > 0.7:
			break
		at = hide.step(at, Vector3(0, 0.15, 0))
	_body = h.position
	_from = h.position
	_flight = 0.0
	h.mounted = true
	h.crouching = false
	h._end_attack()
	h.stop_action()
	h.dodge_t = 0.0
	h._hands_free(true)
	h.play_clip("Leap_Fly", 0.08)
	level.hud.coach.visible = false
	level.hud.point_at = Vector3.INF
	for m: MeshInstance3D in _marks:
		m.visible = false
	level.audio.play_at("swing1", h.position, -4.0)
	_tell("cling", "Climb anywhere on him. Hold [s_interact] when he shakes")
	_clear_marks()
	_set_state("ridden")
	stop_action()
	anim.speed_scale = 1.0
	if beast:
		beast.lift()


func _count(what: String) -> void: # for the robot player's report
	tally[what] = tally.get(what, 0) + 1


func _joint(b: String) -> Vector3:
	return (skel.global_transform * skel.get_bone_global_pose(skel.find_bone(b))).origin


func _on_ridden(dt: float, to: Vector3, _dist: float) -> void:
	if _shake < 0.0:
		play_clip("Dizzy", 0.25, 1.25)
	else:
		play_clip("idle", 1.1, 0.6)
	turn_towards(to.rotated(Vector3.UP, 0.8), dt, 0.12)
	if beast == null and _down <= 0.0: # his arms stand off from him, as he feels for the small thing on his hide
		var l := SliceLimbs.on(skel)
		var b := Basis(Vector3.UP, rotation.y)
		for s: String in ["L", "R"]:
			if _swat >= 0.0 and s == _free_arm():
				continue
			var out := 1.0 if s == "L" else -1.0
			var feels := sin(_clock * 1.3 + out) * 0.04
			l.aim("hand." + s, position + b * Vector3(out * (0.36 + feels), 0.44 + feels, 0.1 - feels) * tall(), 0.75, b * Vector3(out, -0.2, -0.6))


## Where he may be hurt just now: an old wound that glows (Indra's thunderbolt
## struck Kumbhakarna long ago), or a link of Ravana's chain.
func scar() -> Vector3:
	if hide == null:
		return Vector3.INF
	var s := _scar()
	return hide.spot(s[0], s[1], s[2])


func _scar() -> Array:
	if beast:
		return ["neck", float(SliceBeast.CHAINS[mini(stage, 2)]), PI * 0.5 + [0.0, 0.9, -0.9][mini(stage, 2)]]
	var m: Array = plan.scars[mini(stage, plan.scars.size() - 1)]
	var d: Dictionary = hide.parts[m[0]]
	return hide.outer([m[0], lerpf(d.lo, d.hi, m[1]), hide.angle(m[0], Vector3(m[2][0], m[2][1], m[2][2]))])


func _mark_of(col: Color) -> MeshInstance3D:
	var o := MeshInstance3D.new()
	var b := SphereMesh.new()
	b.radius = 0.5
	b.height = 1.0
	b.radial_segments = 24
	b.rings = 12
	o.mesh = b
	var m := ShaderMaterial.new()
	m.shader = SliceArena._made(WOUND if col.b < 0.15 else HOLD)
	m.set_shader_parameter("lies", beast == null)
	o.material_override = m
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.top_level = true
	add_child(o)
	return o


func _glow() -> void:
	if _wound == null:
		_wound = _mark_of(Color(1.0, 0.5, 0.12))
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.62, 0.2)
		l.omni_range = 4.0
		l.light_energy = 2.0
		_wound.add_child(l)
	_wound.visible = rider
	if not rider:
		return
	var s := _scar()
	_lay_mark(_wound, s[0], s[1], s[2], 1.25)
	var p := hide.spot(s[0], s[1], s[2])
	level.hud.point_at = p if p.distance_to(level.hero.position) > 3.0 else Vector3.INF


func _ride(h: SliceHero, dt: float) -> void:
	if h.dead:
		_off(false)
		return
	_glow()
	var stick := h._stick()
	var holds := Input.is_action_pressed("s_interact")
	var shaking := _shaking(h, dt, holds)
	if not rider:
		return
	var p := hide.spot(at[0], at[1], at[2])
	_away = _away.slerp(hide.out(at[0], at[1], at[2]), clampf(dt * 9.0, 0, 1)).normalized()
	# "up" is up, wherever he hangs. Only where he lies on top of a limb does it
	# stay the way he was already going.
	var sky := Vector3.UP - _away * _away.y
	_up = ((_up - _away * _up.dot(_away)).normalized() * 0.3 + sky * 1.4 * smoothstep(0.25, 0.6, sky.length()))
	_up = (_up - _away * _up.dot(_away)).normalized()
	var right := _up.cross(_away).normalized()
	var near := p.distance_to(scar()) < REACH
	var go := (_up * stick.y + right * stick.x).limit_length(1.0)
	var free := not holds and not shaking and _charge <= 0.0 and _stab < 0.0 and _flight >= 1.0 and _dangle < 0.5
	var moves := free and stick.length() > 0.2
	var low: bool = p.y - level.height_at(h.position.x, h.position.z) < 1.65 and absf(_away.y) < 0.7
	var was_pull := _pull
	_pace = move_toward(_pace, go.length() if moves else 0.0, dt * 6.0)
	if moves:
		if low and stick.y < -0.4: # down again on his own feet
			_step_off()
			return
		# a pull, and a breath while the next hand finds its hold
		var beat := 0.35 + 1.3 * pow(sin(fposmod(_pull / STRIDE, 1.0) * PI), 2.0)
		var by := CLIMB * float(plan.get("climb", 1.0)) * sqrt(_big()) * beat * dt * go.length()
		at = hide.step(at, go.normalized() * by)
		_pull += maxf(by, dt * 0.2)
	if _dangle > 0.3 and not beast: # he slides down before his hand closes again
		if low:
			_step_off()
			return
		at = hide.step(at, Vector3.DOWN * dt * (2.4 if _knock > 0.0 else 0.9))
	_knock = maxf(0.0, _knock - dt)
	p = hide.spot(at[0], at[1], at[2])
	_blows(h, dt, p, near, shaking or holds or _flight < 1.0)
	if not rider:
		return
	_slap(h, dt, p, holds)
	if not rider:
		return
	# his chest lies against the skin, his feet below him; each pull lifts him a
	# little away from it and over towards the hand that holds
	var step_ := fposmod(_pull / STRIDE, 1.0)
	var hand := 1.0 if int(floor(_pull / STRIDE)) % 2 == 0 else -1.0 # which side reaches
	var heave := sin(step_ * PI) * _pace
	var press := (0.23 if holds or shaking else 0.33 + 0.05 * heave) + 0.1 * _dangle
	var breath := sin(_clock * 2.6) * 0.012 * (1.0 - _pace)
	# where his chest or a plate of armour swells out above or below the hold, he
	# leans away from it instead of sinking in
	var round_: Array = [at[0]] + hide.near(at[0])
	var rest := p + _away * press - _up * 0.98
	var high := 0.0
	var foot := 0.0
	for q: Vector3 in [Vector3(0, 1.72, 0.17), Vector3(0.27, 1.42, 0.13), Vector3(-0.27, 1.42, 0.13), Vector3(0, 1.25, 0.2)]:
		high = maxf(high, hide.depth(round_, rest + _up * q.y + right * q.x) + q.z)
	for q: Vector3 in [Vector3(0.2, 0.86, 0.17), Vector3(-0.2, 0.86, 0.17), Vector3(0, 0.55, 0.14)]:
		foot = maxf(foot, hide.depth(round_, rest + _up * q.y + right * q.x) + q.z)
	_clear.x = lerpf(_clear.x, minf(high, 0.75), clampf(dt * 9.0, 0, 1))
	_clear.y = lerpf(_clear.y, minf(foot, 0.75), clampf(dt * 9.0, 0, 1))
	var tip := atan2(_clear.x - _clear.y, 0.8)
	press += _clear.y - tan(tip) * 0.7
	var want := p + _away * (press + breath) - _up * (0.98 - 0.05 * heave + 0.22 * _dangle) - right * hand * 0.07 * heave
	_swing_v += (-_swing * 26.0 - _swing_v * 2.2) * dt
	if shaking:
		_swing_v += sin(_clock * 13.0) * dt * (26.0 if _dangle > 0.3 else 7.0)
	_swing = clampf(_swing + _swing_v * dt, -0.7, 0.7)
	if _flight < 1.0:
		_flight = minf(1.0, _flight + dt / 0.36)
		var k := smoothstep(0.0, 1.0, _flight)
		_body = _from.lerp(want, k) + Vector3.UP * sin(_flight * PI) * 0.45
		if _flight >= 1.0:
			level.audio.play_at("hit1", p, -2.0, 1.1)
			level.kick(0.12)
			SliceFx.burst(level, p, "dust", _away, 0.35)
			_swing_v = 1.6
	else:
		_body = _body.lerp(want, clampf(dt * 16.0, 0, 1))
	h.position = _body
	h.facing = atan2(-_away.x, -_away.z)
	var lean := (-hand * 0.1 * heave + _swing * (0.35 + 0.65 * _dangle))
	var flat := Basis(_up.cross(-_away).normalized(), _up, -_away).orthonormalized()
	# he turns about the hand that holds him
	var off_ := Basis(right, tip)
	var grip := want + off_ * _up * 1.9
	var tilt := Basis(_away, lean)
	h.position = grip + tilt * (h.position - grip) if _flight >= 1.0 else h.position
	h.basis = (tilt * off_ * flat).orthonormalized()
	h.play_clip("Climb_Wall", 0.2, 0.0)
	_hold_on(h, dt, step_, hand, go, holds or shaking)
	_picture(h, p, dt)
	if _shake < WARN:
		level.tip = "Hold [s_interact]  Hold on!"
	elif _swat >= 0.0:
		level.tip = "His hand is coming. Climb away!"
	elif near:
		level.tip = "Hold [s_attack], then let go"
	else:
		level.tip = "Climb to the burning scar" if beast == null else "Climb to the chain"
	if was_pull < _pull and floorf(was_pull / STRIDE) != floorf(_pull / STRIDE):
		level.audio.play_at("step", p + _up * 0.8, -8.0, 0.8)
		SliceFx.burst(level, p + _up * 0.9 + right * hand * 0.25, "dust", _away, 0.12)


## At the foot of him he simply lets go.
func _step_off() -> void:
	_off(false)
	level.hero.mover.vel = _away * 2.5


## He shakes himself: once, or twice, or only after a growl that was a lie.
func _shaking(h: SliceHero, dt: float, holds: bool) -> bool:
	var before := _shake
	_shake -= dt
	if before > WARN and _shake <= WARN:
		level.audio.play_at("growl0", position, 5.0, 0.45)
	if before > 0.0 and _shake <= 0.0:
		level.audio.play_at("roar", position, 2.0, 0.55)
	if _shake < -float(_shakes[0][1]):
		_shakes.pop_front()
		if _shakes.is_empty():
			var calm := randf_range(2.6, 5.2) / quick
			match randi() % (2 + stage):
				0: _shakes = [[calm, 1.0]]
				1: _shakes = [[calm, 0.7], [0.85, 0.9]]
				2: _shakes = [[calm * 0.6, 1.7]]
				_: _shakes = [[calm * 0.7, 0.6], [0.8, 0.6], [1.3, 1.2]]
		_shake = _shakes[0][0]
	if _shake >= 0.0:
		_slip = maxf(0.0, _slip - dt * 2.0)
		_dangle = move_toward(_dangle, 1.0 if _knock > 0.0 else 0.0, dt * (7.0 if _knock > 0.0 else 3.5))
		return false
	level.kick(0.05)
	if holds:
		_dangle = move_toward(_dangle, 1.0 if _knock > 0.0 else 0.0, dt * 5.0)
	else: # first his feet go, then he hangs by one hand, and only then he falls
		_slip += dt
		if _slip > 0.35:
			_dangle = move_toward(_dangle, 1.0, dt * 5.0)
		if _slip > HANGS:
			h.take_hit(8.0, position)
			level.hud.toast("He has thrown you off")
			_count("shaken")
			_off(true)
			return false
	return true


## The blow: the arm goes back while the button is held, and comes down when it
## is let go. Fully drawn it counts for two.
func _blows(h: SliceHero, dt: float, p: Vector3, near: bool, busy: bool) -> void:
	if _stab >= 0.0:
		var before := _stab
		_stab += dt
		if before < 0.13 and _stab >= 0.13:
			_lands(h, p, near)
		if _stab > 0.42:
			_stab = -1.0
			_power = 0.0
		return
	if busy:
		_charge = 0.0
		return
	if _charge > 0.0:
		_charge += dt
		if not Input.is_action_pressed("s_attack"):
			_power = clampf(_charge / DRAWN, 0.0, 1.0)
			_charge = 0.0
			_stab = 0.0 if _power > 0.22 else -1.0
			if _stab == 0.0:
				level.audio.play_at("swing0", p, 0.0, 0.8)
		elif _charge >= DRAWN and _charge - dt < DRAWN:
			level.audio.play("click", 0.0)
			level.spark(h.position + _up * 1.9 + _away * 0.6, 0.8)
	elif Input.is_action_just_pressed("s_attack") and h.input_enabled:
		_charge = dt


func _lands(h: SliceHero, p: Vector3, near: bool) -> void:
	var to := p + _up * 0.45
	level.audio.play_at("hit%d" % (_hits % 3), p, 4.0, 0.6)
	level.kick(0.25 + 0.4 * _power)
	level.hitstop(0.07 + 0.1 * _power)
	if not near:
		SliceFx.burst(level, to, "dust", _away, 0.7)
		_tell("astray", "His skin is like rock here. Strike where he was wounded before" if beast == null else "Its scales are like rock. Strike the chain")
		return
	_hits += 2 if _power >= 1.0 else 1
	level.spark(to, 1.6 + _power * 1.6)
	SliceFx.burst(level, to, "ichor" if plan.get("bleeds", true) else "sparks", _away, 1.0 + _power)
	SliceFx.burst(level, to, "gold", _away, 0.8)
	level.audio.play_at("roar", position, 1.0, 0.6)
	flash(0.45)
	if _power >= 1.0:
		_shakes.push_front([1.0, 0.8]) # he feels it, and shakes himself
		_shake = 1.0
	var least: float = plan.stages[stage + 1].from if stage + 1 < plan.stages.size() else 0.0
	var from: float = plan.stages[stage].from
	hp = max_hp * lerpf(from, least, minf(1.0, float(_hits) / float(plan.strikes))) + 0.01
	if _hits >= int(plan.strikes):
		_hits = 0
		hp = max_hp * least
		level.slow_motion(0.35, 0.7)
		if beast:
			beast.freed = stage + 1
		_off(true)
		h.invuln = maxf(h.invuln, 2.0)
		if stage + 1 >= plan.stages.size():
			_to_his_knees()
		else:
			_turn_stage()
			_wary = 7.0


## His other hand comes for him, like a man's hand for a fly.
func _slap(h: SliceHero, dt: float, p: Vector3, holds: bool) -> void:
	if beast:
		return
	var l := SliceLimbs.on(skel)
	var arm_ := _free_arm()
	if _swat < 0.0:
		_swat_cd -= dt
		if _swat_cd > 0.0 or _shake < 1.6 or _dangle > 0.0 or _down > 0.0 or stage == 0 and _hits == 0 and at[0] in ["shin", "shinL", "thigh", "thighL", "forearm", "hand"]:
			return
		var from := _joint("DEF-upper_arm." + arm_)
		var arm := from.distance_to(_joint("DEF-forearm." + arm_)) + _joint("DEF-forearm." + arm_).distance_to(_joint("DEF-hand." + arm_))
		if from.distance_to(p) > arm * 1.05:
			_swat_cd = 0.6
			return
		_swat = 0.0
		_swat_at = at.duplicate()
		level.audio.play_at("growl0", position, 3.0, 0.6)
	_swat += dt
	var q := hide.spot(_swat_at[0], _swat_at[1], _swat_at[2])
	var n := hide.out(_swat_at[0], _swat_at[1], _swat_at[2])
	var wait := 1.6 / quick
	_ring(_swat / wait)
	var off := lerpf(3.4, 2.2, smoothstep(0.0, wait * 0.8, _swat)) if _swat < wait - 0.14 else 0.35
	l.aim("hand." + arm_, q + n * off * _big(), 1.0, Vector3.ZERO, n, _joint("DEF-hand." + arm_) - _joint("DEF-forearm." + arm_), 0.15)
	if _swat >= wait and _swat - dt < wait:
		level.audio.play_at("slam", q, 2.0, 0.8)
		SliceFx.burst(level, q, "dust", n, 1.2)
		level.kick(0.6)
		if p.distance_to(q) < SWAT:
			h.take_hit(float(plan.get("swat", 18.0)), q + n)
			_count("swatted")
			if not holds:
				if _dangle > 0.3: # he hung by one hand already
					level.hud.toast("His hand has struck you down")
					_end_slap()
					_off(true)
					return
				_knock = 0.7
				_swing_v = 5.0
	if _swat > wait + 0.45:
		_end_slap()


## The arm that Angada does not hang on.
func _free_arm() -> String:
	return "R" if at[0] in ["armL", "forearmL", "handL"] else "L"


func _end_slap() -> void:
	_swat = -1.0
	_swat_cd = randf_range(4.5, 7.5) / quick
	if _palm_ring:
		_palm_ring.visible = false


## Where it will fall: the red shape of his hand on his own skin.
func _ring(k: float) -> void:
	if _palm_ring == null:
		_palm_ring = _mark_of(Color(1.0, 0.7, 0.2))
		(_palm_ring.material_override as ShaderMaterial).set_shader_parameter("light", Vector3(1.6, 0.16, 0.05))
	_palm_ring.visible = k < 1.0
	(_palm_ring.material_override as ShaderMaterial).set_shader_parameter("closes", clampf(k, 0.0, 1.0))
	_lay_mark(_palm_ring, _swat_at[0], _swat_at[1], _swat_at[2], SWAT * 1.7)


## Hand over hand. A hand or a foot that holds stays on its place on the skin,
## whatever his body does, until it is its turn: the right hand goes with the
## left foot, then the left hand with the right foot. Each one lets go, swings
## out, and closes on the next hold before the body follows.
func _hold_on(h: SliceHero, dt: float, step_: float, side_: float, go: Vector3, tight: bool) -> void:
	var l := SliceLimbs.on(h.skel)
	l.flat_feet = false
	var right := _up.cross(_away).normalized()
	var home := {"hand.L": [-0.27, 0.98], "hand.R": [0.27, 0.8], "foot.L": [-0.22, -0.66], "foot.R": [0.25, -0.5]}
	var climbs := _pace > 0.15
	for limb: String in home:
		if limb == "hand.R" and (_charge > 0.0 or _stab >= 0.0):
			_grips.erase(limb)
			continue
		var out := 1.0 if limb.ends_with(".R") else -1.0
		var foot := limb.begins_with("foot")
		var x: float = home[limb][0]
		var y: float = home[limb][1]
		if climbs: # on the move left and right are alike
			y = 0.86 if not foot else -0.6
			x = signf(x) * (0.3 if foot else 0.27)
		if tight: # knees up and wide, soles set against him
			y = y - 0.1 if not foot else y + 0.24
			x *= 0.8 if not foot else 1.75
		var rest := _body + _up * (0.98 + y) + right * x
		if _dangle > 0.35 and limb != "hand.L": # only one hand is left to him
			_grips.erase(limb)
			var sway := sin(_clock * 7.0 + (1.7 if foot else 0.0) + out) * 0.16
			if foot:
				l.aim(limb, _body + _up * (0.1 + 0.05 * out) + right * (0.13 * out - _swing * 0.8 + sway * 0.6) + _away * (0.18 + 0.1 * sway), _dangle, right * out * 0.3 - _away * 0.9)
			else:
				l.aim(limb, _body + _up * (1.25 + sway) + right * (0.62 - _swing * 0.5) + _away * 0.42, _dangle, right + _away)
			continue
		if not _grips.has(limb):
			_grips[limb] = {"at": _near_skin(rest), "from": rest, "t": 1.0}
		var g: Dictionary = _grips[limb]
		var held := hide.spot(g.at[0], g.at[1], g.at[2])
		var turn := climbs and (side_ == out) != foot
		if g.t >= 1.0 and (turn and step_ < 0.5 and held.distance_to(rest + go * STRIDE * 0.62) > 0.3 or held.distance_to(rest) > (0.8 if climbs else 0.34)):
			g.from = held
			g.at = _near_skin(rest + go * (STRIDE * 0.62 if climbs else 0.0))
			g.t = 0.0
		g.t = minf(1.0, g.t + dt / (0.16 if climbs else 0.22))
		var n := hide.out(g.at[0], g.at[1], g.at[2])
		var there := hide.spot(g.at[0], g.at[1], g.at[2])
		var lift := 0.0
		if g.t < 1.0:
			lift = sin(g.t * PI)
			there = (g.from as Vector3).lerp(there, smoothstep(0.0, 1.0, g.t)) + _away * (0.16 if foot else 0.2) * lift
		var points := _up * 1.0 + right * out * (0.5 if foot else -0.15)
		var bends := right * out * (1.0 if foot else 0.85) + _away * (0.75 if foot else 0.45) - _up * (0.0 if foot else 0.55)
		l.aim(limb, there + n * 0.01, 1.0, bends, n, points, lerpf(0.62, 0.15, lift))
	var heave := sin(step_ * PI) * _pace
	l.bend = 0.16 if tight else 0.03 - 0.08 * heave
	l.look_up = -0.25 if tight and _dangle < 0.3 else 0.4 if _pace > 0.1 or _dangle > 0.3 else 0.22
	if _charge > 0.0 or _stab >= 0.0:
		h._hands_free(false)
		var k := clampf(_charge / DRAWN, 0.0, 1.0) if _charge > 0.0 else 1.0
		var back := _body + _up * lerpf(1.7, 2.2, k) + right * lerpf(0.35, 0.55, k) + _away * lerpf(0.3, 0.75, k)
		var hit := _body + _up * 1.55 + right * 0.12 - _away * 0.12
		var hand := back
		if _stab >= 0.0:
			hand = back.lerp(hit, smoothstep(0.02, 0.13, _stab)) if _stab < 0.25 else hit.lerp(back, smoothstep(0.25, 0.42, _stab) * 0.4)
			l.bend = 0.3 * smoothstep(0.0, 0.13, _stab)
			l.twist = lerpf(-0.5, 0.35, smoothstep(0.0, 0.13, _stab))
		else:
			l.twist = -0.5 * k
			l.bend = -0.22 * k
		l.aim("hand.R", hand, 1.0, right + _away * 0.6)
	else:
		l.twist = side_ * 0.2 * heave
		h._hands_free(true)


func _near_skin(p: Vector3) -> Array:
	var f := hide.find(at[0], p)
	var here := [at[0], f.x, f.y]
	var other := hide.next_to(hide.near(at[0]), p)
	if not other.is_empty() and hide.spot(other[0], other[1], other[2]).distance_to(p) < hide.spot(here[0], here[1], here[2]).distance_to(p) - 0.12:
		return hide.outer(other)
	return hide.outer(here)


## The stick, as a player who knows the way would push it: for the robots.
func guide() -> Vector2:
	var d := hide.way(at, _scar())
	var v := Vector2(d.dot(_up.cross(_away).normalized()), d.dot(_up))
	return v.normalized() if v.length() > 0.02 else Vector2.ZERO


## Close behind him: he is always in the picture, and so is the way up.
func _picture(h: SliceHero, p: Vector3, dt: float) -> void:
	var see := p + _up * 1.0
	_seek -= dt
	if _seek <= 0.0: # his arms and his belly may come between: then from another side
		_seek = 0.12
		var best := _side
		var least := INF
		for side: Vector2 in [Vector2(0, 0), Vector2(0.6, 0), Vector2(-0.6, 0), Vector2(1.15, 0.1), Vector2(-1.15, 0.1), Vector2(0, 0.9), Vector2(0.7, 0.8), Vector2(-0.7, 0.8)]:
			var hides := _in_the_way(see, _eye_at(p, side))
			var cost := hides * 3.0 + (1.2 if hides > 0.0 else 0.0) + side.length() * 0.5 + side.distance_to(_side) * 0.45
			if cost < least:
				least = cost
				best = side
		_side = best
	_turned = _turned.lerp(_side, clampf(dt * 3.5, 0, 1))
	_seen = p + _up * 0.9
	if h.hp > 0.0:
		level.frame_shot(_level_eye(_eye_at(p, _turned), see, dt), see, 58.0, clampf(dt * 5.0, 0, 1), 3.2)


const TURNS := 1.5 ## radians a second at most: a calm picture (it was 2.6, up to 175 degrees a second with what follows)
var _heading := Vector3.ZERO ## from him to the eye, flat
var _tilt := INF


## Under his belly or on top of his shoulder "away from the skin" is straight
## down or up. The eye never goes there, or the picture would turn over: it
## stays at the side it came from and comes round no faster than a man turns.
func _level_eye(eye_: Vector3, see: Vector3, dt: float) -> Vector3:
	var to := eye_ - see
	var flat := to * Vector3(1, 0, 1)
	if _heading == Vector3.ZERO:
		_heading = flat.normalized() if flat.length() > 0.1 else Vector3.BACK
	elif flat.length() > 1.4:
		var by := _heading.signed_angle_to(flat, Vector3.UP)
		_heading = _heading.rotated(Vector3.UP, clampf(by, -dt * TURNS, dt * TURNS)).normalized()
	var wide := maxf(flat.length(), to.length() * 0.66)
	var tilt := atan(clampf(to.y / wide, -0.85, 1.1))
	_tilt = tilt if _tilt == INF else move_toward(_tilt, tilt, dt * TURNS * 0.8)
	var out_ := see + _heading * wide + Vector3(0, tan(_tilt) * wide, 0)
	out_.y = maxf(out_.y, level.height_at(out_.x, out_.z) + 0.7)
	return out_


var _seek := 0.0
var _side := Vector2.ZERO ## round him and over him, radians
var _turned := Vector2.ZERO


func _eye_at(p: Vector3, side: Vector2) -> Vector3:
	var right := _up.cross(_away).normalized()
	var back := _away.rotated(_up, side.x).rotated(right, -side.y)
	var from := p + back * 5.2 * sqrt(_big()) - _up * 1.9 * (1.0 - side.y) + Vector3(0, 0.7, 0)
	from.y = maxf(from.y, level.height_at(from.x, from.z) + 0.7)
	return from


## How much of him lies between two points: 0 nothing.
func _in_the_way(a: Vector3, b: Vector3) -> float:
	if beast:
		return 0.0
	var n := 0
	for i in range(2, 15):
		var q := a.lerp(b, i / 14.0)
		for part: String in hide.parts:
			if hide.holds(part, q, 0.25):
				n += 1
				break
	return n / 13.0


func _off(thrown: bool) -> void:
	rider = false
	var h: SliceHero = level.hero
	h.mounted = false
	h._hands_free(false)
	level.hud.coach.visible = true
	var l := SliceLimbs.on(h.skel)
	l.rest()
	l.flat_feet = true
	h.rotation = Vector3(0, h.facing, 0)
	_end_slap()
	level.hud.point_at = Vector3.INF
	if _wound:
		_wound.visible = false
	h.position += _away * 0.6
	var away := (h.position - position) * Vector3(1, 0, 1)
	away = away.normalized() if away.length() > 0.2 else forward()
	h.mover.pos = h.position
	h.mover._go("air")
	h.mover.vel = away * 7.0 + Vector3(0, 4, 0)
	h.mover.lift = 1.2
	h.mover.plunging = false
	h._shown = h.position
	h.invuln = maxf(h.invuln, 1.2) if thrown else h.invuln
	if not state in ["turn", "stunned", "held", "dead"]:
		_set_state("chase")
		cd = 1.6
	_wary = 0.8 # a slip: he may leap at him again at once


## From below his hide is too thick.
func _share(from: Vector3, _power: float, _effect: String, _wear: float) -> float:
	return 1.0 if _hand_struck(from) else 0.0


## His hand on the ground is a body of its own, about a metre round.
func met_at(from: Vector3) -> Vector3:
	if beast or not _held or state != "rest" or _flat_far(from, target_pos) - 1.0 > _flat_far(from, position) - radius:
		return position
	var on := (target_pos - from) * Vector3(1, 0, 1)
	return target_pos + (on.normalized() if on.length() > 0.2 else forward()) * (radius - 1.0)


func _hand_struck(from: Vector3) -> bool:
	return _held and state == "rest" and _flat_far(from, target_pos) < 3.6


func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if state == "stunned" or _hand_struck(from):
		strain = 0.0
		return super(amount, from, power, effect, wear)
	_vain += 1
	if _vain in [4, 15, 40]:
		level.hud.toast(plan.get("hint", "From the ground no blow can wound him. When he strikes the earth, climb"))


func on_gift(_what: String, _from: Vector3, _dir: Vector3, _reach: float) -> void:
	pass


func _exit_tree() -> void:
	super()
	if is_instance_valid(level):
		level.hud.point_at = Vector3.INF
	if rider and is_instance_valid(level.hero):
		level.hero.mounted = false
		level.hud.point_at = Vector3.INF

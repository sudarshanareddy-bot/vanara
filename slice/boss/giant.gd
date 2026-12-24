class_name SliceGiant
extends SliceLord
## A giant, too big to fight from below: Kumbhakarna, or the sea beast Makara.
## His blow leaves his hand (or his head) on the ground for a moment. Then
## Angada climbs him (E, then the stick), holds on when he shakes (E), and
## strikes where it hurts. After so many blows he is thrown off, and the giant
## goes over to his next stage.
##
## In the file, besides what lord.gd reads:
##   route    "man", or "beast" for Makara: what his skin is made of (hide.gd)
##   scars    for each stage the place that can be hurt: [part, how far along it, which way it looks]
##   strikes  blows that place takes (a fully drawn one counts for two); one climb is one stage
##   swat     how hard his other hand hits
## Moves: palm (a ring; then the way up is open; "twice": the other hand first),
## trample (steps that follow Angada), stomp, quake, volley, hurl, breath.

const CLIMB := 2.7 ## metres a second
const REACH := 1.5 ## how near the scar he must be
const SWAT := 1.35
const DRAWN := 0.8 ## seconds until a blow is fully drawn
const WARN := 0.65 ## seconds between his growl and the shaking
const WOUND := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
varying vec3 at;
void vertex() { at = VERTEX * 2.0; }
void fragment() {
	float r = length(at.xy);
	float bolt = abs(at.x + 0.24 * sin(at.y * 7.0) + 0.1 * sin(at.y * 19.0));
	float crack = smoothstep(0.17, 0.02, bolt) * smoothstep(1.0, 0.5, r);
	float beat = 0.7 + 0.3 * sin(TIME * 5.0);
	ALBEDO = vec3(1.0, 0.5, 0.12) * smoothstep(1.0, 0.0, r) * 0.22 * beat + vec3(1.0, 0.86, 0.5) * crack * 1.6 * beat;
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
var _away := Vector3.BACK
var _up := Vector3.UP
var _body := Vector3.ZERO
var _wound: MeshInstance3D
var _palm_ring: MeshInstance3D
var _steps := 0
var beast: SliceBeast


func _new_look() -> void:
	super()
	if plan.get("route") == "beast":
		beast = SliceBeast.new()
		add_child(beast)
		model.visible = false


func tall() -> float:
	return plan.get("tall", 11.0)


## Where his hand (or Makara's snout) is: from here he can be climbed.
func _hand() -> Vector3:
	return beast._head.global_position if beast else _joint("DEF-hand.R")


func _every_frame(dt: float) -> void:
	super(dt)
	_open = maxf(0.0, _open - dt)
	if beast:
		beast.tick(dt, state, st_t, wind)
	var h: SliceHero = level.hero
	if rider:
		_ride(h, dt)
	elif state == "rest" and _near_hand(h) and not h.dead:
		level.tip = "[s_interact]  Climb him!"
		if Input.is_action_just_pressed("s_interact") and h.input_enabled:
			_mount(h)


func _near_hand(h: SliceHero) -> bool:
	var at := _hand()
	return Vector2(h.position.x - at.x, h.position.z - at.z).length() < plan.get("grab", 3.4) and absf(h.position.y - position.y) < 3.5


## Giants hardly walk: they turn, and take a slow step now and then.
func _on_chase(dt: float, to: Vector3, dist: float) -> void:
	turn_towards(to, dt, 1.6)
	if cd <= 0.0:
		var id := _next if _next != "" else _choose(dist)
		_next = ""
		if id != "":
			begin(id)
			return
	if dist > plan.get("near", 6.0) and beast == null:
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
	target_pos = level.world.in_ring(position + to.limit_length(plan.get("arm", 8.5)), 1.0)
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


func _rise() -> void:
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
	_attack_clip("Kick_Front")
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
	target_pos = level.world.in_ring(position + to.limit_length(7.5), 1.0)
	target_pos.y = level.world.floor_at(target_pos + Vector3(0, 1, 0), 0.0, false).y
	_attack_clip("Kick_Front")
	_mark("ring", target_pos, 0.0, {"far": move.radius})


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
		_steps -= 1
		if _steps > 0:
			_next_foot(0.98)
		else:
			_over(0.7)


# ------------------------------------------------------------------ on his back
func _mount(h: SliceHero) -> void:
	rider = true
	_count("climb") # what he did to the wound before still counts
	_shakes = [[randf_range(3.4, 4.4), 1.0]]
	_shake = _shakes[0][0]
	_slip = 0.0
	_charge = 0.0
	_stab = -1.0
	_swat = -1.0
	_swat_cd = randf_range(3.0, 4.5)
	_grips.clear()
	if hide == null:
		hide = SliceHide.of_beast(beast) if beast else SliceHide.of(skel)
	var part := "head" if beast else "forearm"
	var f := hide.find(part, h.position + Vector3(0, 1.0, 0))
	# he starts on the upper side, wherever it is just now
	var best := f.y
	for i in 24:
		var q := TAU * i / 24.0
		if hide.out(part, f.x, q).y > hide.out(part, f.x, best).y:
			best = q
	at = [part, f.x, best]
	_up = (hide.spot("neck", 18.0, PI * 0.5) if beast else _joint("DEF-upper_arm.R")) - hide.spot(part, f.x, best)
	_away = hide.out(part, f.x, best)
	_body = h.position
	h.mounted = true
	h.crouching = false
	h._end_attack()
	h.stop_action()
	h.dodge_t = 0.0
	h._hands_free(true)
	level.hud.coach.visible = false
	level.audio.play("click", -4.0)
	_tell("cling", "Climb anywhere on him. Hold [s_interact] when he shakes")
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
	return [m[0], lerpf(d.lo, d.hi, m[1]), hide.angle(m[0], Vector3(m[2][0], m[2][1], m[2][2]))]


func _glow() -> void:
	if _wound == null:
		_wound = MeshInstance3D.new()
		var b := SphereMesh.new()
		b.radius = 0.5
		b.height = 1.0
		_wound.mesh = b
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = WOUND
		_wound.material_override = m
		_wound.top_level = true
		add_child(_wound)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.62, 0.2)
		l.omni_range = 4.0
		l.light_energy = 2.0
		_wound.add_child(l)
	_wound.visible = rider
	if not rider:
		return
	var s := _scar()
	var p := hide.spot(s[0], s[1], s[2])
	var n := hide.out(s[0], s[1], s[2])
	var x := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
	_wound.global_transform = Transform3D(Basis(x, n.cross(x), n).scaled(Vector3(1.5, 1.7, 0.2)), p)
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
	var free := not holds and not shaking and _charge <= 0.0 and _stab < 0.0
	if free and stick.length() > 0.2:
		at = hide.step(at, go * CLIMB * float(plan.get("climb", 1.0)) * dt)
	p = hide.spot(at[0], at[1], at[2])
	_blows(h, dt, p, near, shaking or holds)
	if not rider:
		return
	_slap(h, dt, p, holds)
	if not rider:
		return
	# his chest lies against the skin, his feet below him
	var press := 0.32 if not holds else 0.24
	var want := p + _away * press - _up * 0.95
	_body = _body.lerp(want, clampf(dt * 14.0, 0, 1))
	h.position = _body
	h.facing = atan2(-_away.x, -_away.z)
	h.basis = Basis(_up.cross(-_away).normalized(), _up, -_away).orthonormalized()
	h.play_clip("Climb_Wall", 0.2, 0.0)
	_hold_on(h, dt, stick.length() > 0.2 and free, go, holds or shaking)
	_picture(h, p, dt)
	if _shake < WARN:
		level.tip = "Hold [s_interact]  Hold on!"
	elif _swat >= 0.0:
		level.tip = "His hand is coming. Climb away!"
	elif near:
		level.tip = "Hold [s_attack], then let go"
	else:
		level.tip = "Climb to the burning scar" if beast == null else "Climb to the chain"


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
		_slip = maxf(0.0, _slip - dt)
		return false
	level.kick(0.05)
	if not holds:
		_slip += dt
		if _slip > 0.4:
			h.take_hit(10.0, position)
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


## His other hand comes for him, like a man's hand for a fly.
func _slap(h: SliceHero, dt: float, p: Vector3, holds: bool) -> void:
	if beast:
		return
	var l := SliceLimbs.on(skel)
	if _swat < 0.0:
		_swat_cd -= dt
		if _swat_cd > 0.0 or _shake < 1.6 or stage == 0 and _hits == 0 and at[0] != "arm":
			return
		var from := _joint("DEF-upper_arm.L")
		var arm := from.distance_to(_joint("DEF-forearm.L")) + _joint("DEF-forearm.L").distance_to(_joint("DEF-hand.L"))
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
	_ring(q, n, _swat / wait)
	var off := lerpf(3.4, 2.2, smoothstep(0.0, wait * 0.8, _swat)) if _swat < wait - 0.14 else 0.35
	l.aim("hand.L", q + n * off, 1.0)
	if _swat >= wait and _swat - dt < wait:
		level.audio.play_at("slam", q, 2.0, 0.8)
		SliceFx.burst(level, q, "dust", n, 1.2)
		level.kick(0.6)
		if p.distance_to(q) < SWAT:
			h.take_hit(float(plan.get("swat", 18.0)), q + n)
			_count("swatted")
			if not holds:
				level.hud.toast("His hand has struck you down")
				_end_slap()
				_off(true)
				return
	if _swat > wait + 0.45:
		_end_slap()


func _end_slap() -> void:
	_swat = -1.0
	_swat_cd = randf_range(4.5, 7.5) / quick
	if _palm_ring:
		_palm_ring.visible = false


func _ring(q: Vector3, n: Vector3, k: float) -> void:
	if _palm_ring == null:
		_palm_ring = MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.9
		t.outer_radius = 1.0
		_palm_ring.mesh = t
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.16, 0.06)
		m.no_depth_test = true
		_palm_ring.material_override = m
		_palm_ring.top_level = true
		add_child(_palm_ring)
	_palm_ring.visible = k < 1.0
	var x := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
	_palm_ring.global_transform = Transform3D(Basis(x, n, x.cross(n)).scaled(Vector3.ONE * lerpf(SWAT * 1.9, SWAT, clampf(k, 0, 1))), q + n * 0.1)


## Hand over hand: each hand and foot keeps its own hold on the skin until his
## body has moved on, then it lets go and takes the next one.
func _hold_on(h: SliceHero, dt: float, moves: bool, go: Vector3, tight: bool) -> void:
	var l := SliceLimbs.on(h.skel)
	l.flat_feet = false
	var right := _up.cross(_away).normalized()
	var home := {"hand.L": [-0.3, 1.0], "hand.R": [0.3, 0.86], "foot.L": [-0.24, -0.62], "foot.R": [0.24, -0.5]}
	var busy := 0
	for g: Dictionary in _grips.values():
		busy += int(g.t < 1.0)
	for limb: String in home:
		if limb == "hand.R" and (_charge > 0.0 or _stab >= 0.0):
			_grips.erase(limb)
			continue
		var want: Vector3 = _body + _up * 0.95 + right * home[limb][0] + _up * home[limb][1]
		if moves:
			want += go * 0.26
		if not _grips.has(limb):
			_grips[limb] = {"at": _near_skin(want), "from": want, "t": 1.0}
		var g: Dictionary = _grips[limb]
		var held := hide.spot(g.at[0], g.at[1], g.at[2])
		if g.t >= 1.0 and held.distance_to(want) > (0.42 if moves else 0.6) and (busy < 1 or held.distance_to(want) > 0.85):
			g.from = held
			g.at = _near_skin(want)
			g.t = 0.0
			busy += 1
		g.t = minf(1.0, g.t + dt / 0.17)
		var there := hide.spot(g.at[0], g.at[1], g.at[2]) + _away * 0.05
		if g.t < 1.0:
			there = (g.from as Vector3).lerp(there, smoothstep(0.0, 1.0, g.t)) + _away * 0.22 * sin(g.t * PI)
			if g.t > 0.8 and g.t - dt / 0.17 <= 0.8 and limb.begins_with("hand"):
				level.audio.play_at("step", there, -8.0, 0.8)
		var side: float = -1.0 if limb.ends_with(".L") else 1.0
		l.aim(limb, there, 1.0, right * side * 0.8 + _away * (0.5 if limb.begins_with("hand") else 0.9) - _up * 0.3)
	l.bend = 0.12 if tight else 0.0
	l.look_up = 0.35 if not tight else -0.2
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
		l.twist = 0.0
		h._hands_free(true)


func _near_skin(p: Vector3) -> Array:
	var f := hide.find(at[0], p)
	var best := [at[0], f.x, f.y]
	for other: String in [hide.parts[at[0]].low, hide.parts[at[0]].high]:
		if other != "":
			var o := hide.find(other, p)
			if hide.spot(other, o.x, o.y).distance_to(p) < hide.spot(best[0], best[1], best[2]).distance_to(p) - 0.12:
				best = [other, o.x, o.y]
	return best


## The stick, as a player who knows the way would push it: for the robots.
func guide() -> Vector2:
	var s := _scar()
	var p := hide.spot(at[0], at[1], at[2])
	var to := scar()
	if beast == null and at[0] in ["forearm", "arm", "hand"] and s[0] != at[0]:
		to = _joint("DEF-upper_arm.R" if at[0] != "arm" else "DEF-spine.003")
		if at[0] == "arm":
			to = _joint("DEF-upper_arm.R") + Vector3(0, 2.0, 0)
	elif beast == null and at[0] == "back" and s[0] == "head":
		to = _joint("DEF-head")
	var d := to - p
	var v := Vector2(d.dot(_up.cross(_away).normalized()), d.dot(_up))
	return v.normalized() if v.length() > 0.3 else Vector2.ZERO


## Close behind him: he is always in the picture, and so is the way up.
func _picture(h: SliceHero, p: Vector3, dt: float) -> void:
	var from := p + _away * 4.9 - _up * 2.1 + Vector3(0, 0.7, 0)
	from.y = maxf(from.y, level.height_at(from.x, from.z) + 0.7)
	var see := p + _up * 1.0
	if h.hp > 0.0:
		level.frame_shot(from, see, 58.0, clampf(dt * 5.0, 0, 1), 1.8)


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


## From below his hide is too thick.
func _share(_from: Vector3, _power: float, _effect: String, _wear: float) -> float:
	return 0.0


func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if state == "stunned":
		return super(amount, from, power, effect, wear)
	_vain += 1
	if _vain in [4, 15, 40]:
		level.hud.toast(plan.get("hint", "From the ground no blow can wound him. When he strikes the earth, climb"))


func on_gift(_what: String, _from: Vector3, _dir: Vector3, _reach: float) -> void:
	pass


func _exit_tree() -> void:
	if rider and is_instance_valid(level.hero):
		level.hero.mounted = false
		level.hud.point_at = Vector3.INF

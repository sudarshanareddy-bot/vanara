extends SliceExtra
## People at work: villagers, pilgrims, keepers who have something to do and go on doing it, whether Angada looks or not.
## Nobody stands about like a post (Reddy, 2 January: "pay attention to NPCs and the surroundings and what they are doing").
##   "people": [{"who": card or crowd look, "tint", "at": [x, z], "yaw": degrees, "when": [facts], "size": 1.0, "has": what he holds, "hand": "R",
##               "does": [{"clip", "secs": [least, most], "yaw", "rate": 1.0, "sound": [name, every seconds, pitch], "bits": "water" | "dust" | "chips"},
##                        {"go": [x, z], "run": true}, {"home": true}, {"say": words}],
##               "sees": clip or gesture kind for the moment Angada comes near ("" none), "once": true (stays at the last thing)}]
## Clips: everybody's (slice/anim_lib.gd: Farm_Watering, Farm_Harvest, TreeChopping, Fixing_Kneeling, ...) and his own manner's
## (slice/anim/shared.gd, festive.gd: Wounded, Sit, Knees_Pray, Load_Walk, Clap, ...). A clip he has not is passed over.

const SEES := 34.0 ## metres: farther off nobody is there
const WALKS := 1.25
const RUNS := 3.3

var folk: Array = []


func first() -> Dictionary:
	return {"people": []}


func keeps_clear(x: float, z: float) -> bool:
	for p in d.people:
		if Vector2(p.at[0] - x, p.at[1] - z).length() < 1.6:
			return true
		for s in p.does:
			if s.has("go") and Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(p.at[0], p.at[1]), Vector2(s.go[0], s.go[1])).distance_to(Vector2(x, z)) < 1.4:
				return true
	return false


func no_trees(x: float, z: float) -> bool:
	return keeps_clear(x, z)


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	for p in d.people:
		folk.append({"d": SlicePlan.filled(p, {"who": "", "tint": "ffffff", "yaw": 0.0, "when": [], "size": 1.0, "has": "", "hand": "R", "sees": "Hear", "once": false}),
			"f": null, "i": -1, "left": 0.0, "met": false, "beat": 0.0, "said": {}})


func tick(dt: float) -> void:
	for m in folk:
		var q: Dictionary = m.d
		var f: SliceVanara = m.f if is_instance_valid(m.f) else null
		var at := Vector2(q.at[0], q.at[1]) if f == null else Vector2(f.position.x, f.position.z)
		var near := at.distance_to(Vector2(lv.hero.position.x, lv.hero.position.z))
		if not lv.story.holds(q.when) or near > SEES + (4.0 if f else 0.0):
			# nobody is taken away before his eyes
			if f and (near > SEES or not lv.cam.is_position_in_frustum(f.position + Vector3.UP)):
				f.queue_free()
				m.f = null
				m.i = -1
			continue
		if f == null:
			f = _born(m)
		_do(m, f, near, dt)


func _born(m: Dictionary) -> SliceVanara:
	var q: Dictionary = m.d
	var f := SliceVanara.new()
	var look: String = q.who if SliceVanara.LOOKS.has(q.who) else "runner"
	var card: String = q.who
	if look == card and PolyGame.of_crowd(look, q.tint, folk.find(m)) != "":
		card = PolyGame.of_crowd(look, q.tint, folk.find(m))
	f.set_meta("who", card)
	add_child(f)
	f.setup(look, Color(q.tint))
	f.scale = Vector3.ONE * float(q.size)
	f.position = _floor(Vector3(q.at[0], 0, q.at[1]))
	f.rotation.y = deg_to_rad(q.yaw)
	f.facing = f.rotation.y
	if q.has != "":
		var o: Node3D = SliceStageThings.make(q.has) if q.has in ["campfire", "clay_lamp", "oil_jug", "garland_held", "cup"] else PolyArms.make(q.has)
		SliceRakshasa.hold(f.skel, o, q.hand, 1.0)
	m.f = f
	m.i = -1
	_next(m, f)
	m.left *= randf() # not all at once
	return f


func _floor(p: Vector3) -> Vector3:
	return Vector3(p.x, lv.height_at(p.x, p.z), p.z)


func _next(m: Dictionary, f: SliceVanara) -> void:
	var does: Array = m.d.does
	if m.d.once and m.i >= does.size() - 1:
		m.left = 99.0
		return
	m.i = (m.i + 1) % does.size()
	var s: Dictionary = does[m.i]
	m.beat = 0.0
	if s.has("say"):
		m.left = 0.1
		if not m.said.has(m.i) and f.position.distance_to(lv.hero.position) < 11.0 and lv.stage == "roam":
			m.said[m.i] = true
			lv.hud.toast(s.say)
	elif s.has("go") or s.has("home"):
		m.left = 30.0
	else:
		var secs: Array = s.get("secs", [5.0, 9.0])
		m.left = randf_range(secs[0], secs[1])
		f.stop_action()


func _do(m: Dictionary, f: SliceVanara, near: float, dt: float) -> void:
	var s: Dictionary = m.d.does[m.i]
	m.left -= dt
	var fight: bool = lv.demons.any(func(e): return is_instance_valid(e) and not e.dead and e.visible and not e.unaware() and e.position.distance_to(f.position) < 9.0)
	if fight and not s.get("clip", "").begins_with("Wounded"): # he keeps his head down until it is over
		f.stop_action()
		f.play_clip("Crouch_Idle", 0.3)
		f.eyes.at = lv.hero.position + Vector3.UP * 1.5
		return
	f.eyes.at = lv.hero.position + Vector3(0, 1.5, 0) if near < 7.5 else Vector3.INF
	if s.has("go") or s.has("home"):
		var to: Array = s.get("go", m.d.at)
		var way := (Vector3(to[0], 0, to[1]) - f.position) * Vector3(1, 0, 1)
		if way.length() < 0.25 or m.left <= 0.0:
			_next(m, f)
			return
		var want := atan2(way.x, way.z)
		f.facing = lerp_angle(f.facing, want, 1.0 - exp(-7.0 * dt))
		f.rotation.y = f.facing
		if absf(angle_difference(f.facing, want)) > 0.9: # he turns first, then he goes
			f.play_clip("Idle", 0.25)
			return
		var run: bool = s.get("run", false)
		var pace := (RUNS if run else WALKS) * float(m.d.size)
		if near < 1.3 and way.normalized().dot((lv.hero.position - f.position).normalized()) > 0.4: # Angada stands in his way: he waits
			f.play_clip("Idle", 0.25)
			return
		f.position = _floor(f.position + way.normalized() * minf(pace * dt, way.length()))
		var clip: String = s.get("clip", "Jog_Fwd" if run else "Walk")
		f.stop_action()
		f.play_clip(clip, 0.25, f.stride_rate("Jog_Fwd" if run else "Walk", pace))
		return
	if s.has("yaw"):
		f.facing = lerp_angle(f.facing, deg_to_rad(s.yaw), 1.0 - exp(-5.0 * dt))
		f.rotation.y = f.facing
	# who has his hands free looks up when the prince comes, once
	if near < 5.0 and not m.met and m.d.sees != "":
		m.met = true
		if s.get("clip", "Idle") == "Idle":
			f.gesture(m.d.sees)
	var c: String = s.get("clip", "Idle")
	if f.anim and f.anim.has_animation(c):
		f.play_clip(c, 0.35, s.get("rate", 1.0))
	else:
		f.play_clip("Idle", 0.35)
	m.beat -= dt
	if m.beat <= 0.0 and s.has("sound"):
		m.beat = float(s.sound[1]) * randf_range(0.9, 1.1)
		lv.audio.play_at(s.sound[0], f.position, -12.0, s.sound[2] if s.sound.size() > 2 else 1.0)
	elif m.beat <= 0.0:
		m.beat = 1.3
	else:
		if m.left <= 0.0:
			_next(m, f)
		return
	if near < 22.0 and s.has("bits"):
		var hand := f.skel.global_transform * f.skel.get_bone_global_pose(f.skel.find_bone("DEF-hand.R")).origin
		match s.bits:
			"water": SliceFx.splash(lv, _floor(f.position + Vector3(sin(f.facing), 0, cos(f.facing)) * 1.1) + Vector3.UP * 0.05, 0.5)
			"chips": SliceFx.burst(lv, hand, "dust", Vector3.UP, 0.35)
			"dust": SliceFx.burst(lv, _floor(hand), "dust", Vector3.UP, 0.25)
	if m.left <= 0.0:
		_next(m, f)

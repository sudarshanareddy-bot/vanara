class_name SliceAlike
extends SliceTask
## The step "alike": several look the same and one is real. Whoever looks well
## can tell: a made-up one throws no shadow ("shadow"), has smoke at the feet
## ("smoke"), or never looks at him ("eyes"). "shy" is the other way round: the one he
## looks for is the only one who will not look at him. Surya's beam and Indra's light
## burn the false ones away. Greeting a false one wakes rakshasas.
## rounds: [{"at": [[x, z], ...], "sign": "shadow", "foes": [[kind, x, z], ...]}]
## who: the one of the book of characters they all look like.
## look: runner, chapala, hanuman, jambavan, or a name from props.gd (plate, chest).

var round_ := 0
var _figs: Array = [] ## {node, real, at}
var _rest := 0.0
var _looked := 0.0 ## how long he has been looking at them
const CLUE := {"shadow": "Only the real one throws a shadow", "smoke": "Smoke rises at the feet of the false ones", "eyes": "Only the real one looks at you", "shy": "The false one will not look at you"}


func first() -> Dictionary:
	return {"goal": "Find the real one", "rounds": [], "look": "runner", "tint": "ffffff", "verb": "Take the hand of this one", "right": "This one is real", "wrong": "Smoke and lies!"}


func start() -> void:
	super()
	round_ = 0
	_clear()


func _clear() -> void:
	for f in _figs:
		if is_instance_valid(f.node):
			f.node.queue_free()
	_figs.clear()


func _lay() -> void:
	_clear()
	var r: Dictionary = d.rounds[round_]
	var pick: int = randi() % r.at.size()
	for i in r.at.size():
		var n: Node3D
		var at := _at(r.at[i])
		if d.look in SliceVanara.LOOKS:
			var v := SliceVanara.new()
			v.set_meta("who", d.get("who", ""))
			add_child(v)
			v.setup(d.look, Color(d.tint))
			n = v
		else:
			n = SliceProps.make(d.look, true)
			add_child(n)
		n.position = at
		n.rotation.y = randf() * TAU if n is SliceVanara else 0.0
		if i != pick:
			match r.get("sign", "shadow"):
				"shadow":
					for m in SliceActor._all(n, "MeshInstance3D"):
						m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				"smoke":
					var s := smoke()
					s.position.y = 0.15
					n.add_child(s)
		_figs.append({"node": n, "real": i == pick, "at": at})


static func smoke() -> GPUParticles3D:
	return SliceFx.particles(14, 1.6, 0.5, SliceFx.billboard_mat(SliceFx.smoke_tex(), false, Color(0.1, 0.06, 0.12, 0.5)), _wisps())


static func _wisps() -> ParticleProcessMaterial:
	var p := ParticleProcessMaterial.new()
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.35
	p.direction = Vector3.UP
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.45
	p.gravity = Vector3.ZERO
	return p


func goals() -> Array:
	if done or waits():
		return []
	if entered and not foes().is_empty(): # whom a wrong choice has called: they come first
		return foes().map(func(g): return g.position).slice(0, 2)
	return [_at(d.area)] if not entered or _figs.is_empty() else []


func tick(dt: float) -> bool:
	if done:
		return false
	var h := lv.hero
	if not entered:
		if area_dist(h.position) > 0.0:
			if d.main:
				lv.hud.objective(d.goal)
			return d.main
		_enter()
	_rest -= dt
	if _figs.is_empty() and _rest <= 0.0 and foes().is_empty():
		_lay()
	var best := {}
	for f in _figs:
		if not is_instance_valid(f.node):
			continue
		var n: Node3D = f.node
		if n is SliceVanara:
			n.play_clip("Idle", 0.3)
			var sign_: String = d.rounds[round_].get("sign", "shadow")
			var looks: bool = f.real if sign_ == "eyes" else not f.real if sign_ == "shy" else true
			n.eyes.at = h.position + Vector3(0, 1.5, 0) if looks and n.position.distance_to(h.position) < 9.0 else Vector3.INF
			if n.position.distance_to(h.position) < 9.0: # his eyes are too small to see from up here: he turns with them
				var to := h.position - n.position
				var yaw := atan2(to.x, to.z) + (0.0 if looks else PI)
				n.rotation.y = lerp_angle(n.rotation.y, yaw, minf(1.0, dt * 3.0))
		if n.position.distance_to(h.position) < 2.3 and (best.is_empty() or n.position.distance_to(h.position) < best.node.position.distance_to(h.position)):
			best = f
	if not best.is_empty() and foes().is_empty() and h.mover.grounded():
		if _held(d.verb, best.node.position, dt, 0.8): # beside one of them the button counts, not the hint
			choose(best)
	elif not _figs.is_empty() and foes().is_empty(): # after a while, or a mistake, what to look for
		_looked += dt
		if _looked > 12.0:
			lv.tip = CLUE.get(d.rounds[round_].get("sign", "shadow"), "")
	lv.hud.objective("%s    %d / %d" % [d.goal, round_, d.rounds.size()] if foes().is_empty() else "Defeat them first")
	return true


func choose(f: Dictionary) -> void:
	if f.real:
		round_ += 1
		SliceFx.burst(lv, f.at + Vector3(0, 1.2, 0), "gold", Vector3.UP, 1.2)
		lv.audio.play("bell", -6.0)
		if round_ >= d.rounds.size():
			for g in _figs:
				if not g.real:
					_burst(g)
			_figs.clear()
			_finish()
			return
		lv.hud.toast(d.right)
	else:
		lv.hud.toast(d.wrong)
		_looked = 20.0
		lv.audio.play_at("roar", f.at, -8.0, 1.3)
		_send_wave(d.rounds[round_].get("foes", [["warrior", f.at.x, f.at.z]]))
	for g in _figs:
		_burst(g)
	_figs.clear()
	_rest = 1.2


func _burst(f: Dictionary) -> void:
	if is_instance_valid(f.node):
		SliceFx.burst(lv, f.node.position + Vector3(0, 1.0, 0), "gold" if f.real else "ash", Vector3.UP, 1.2)
		f.node.queue_free()


## All of them: which one is real, he has to see for himself.
func gift_spots(what: String) -> Array:
	return _figs.map(func(f): return f.at) if what in ["surya", "indra"] else []


func gifted(what: String, from: Vector3, dir: Vector3, reach: float) -> void:
	if not what in ["surya", "indra"]:
		return
	for f in _figs.duplicate():
		var to: Vector3 = (f.at - from) * Vector3(1, 0, 1)
		if not f.real and to.length() < reach and (to.length() < 1.5 or to.normalized().dot(dir) > 0.8):
			_burst(f)
			_figs.erase(f)


func _finish() -> void:
	super()
	_send_away(foes())


func reset() -> void:
	super()
	_send_away(foes())
	_clear()
	_rest = 0.5


func memory() -> Dictionary:
	var m := super()
	m.round = round_
	return m


func recall(s: Dictionary) -> void:
	super(s)
	round_ = clampi(int(s.get("round", 0)), 0, maxi(d.rounds.size() - 1, 0))

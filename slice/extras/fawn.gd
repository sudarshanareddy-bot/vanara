extends SliceExtra
## A find: a fawn has crept into the hollow under a tree's roots, and its mother will not leave the shrine without it.
## No sign points to it; she looks that way, runs a few steps and comes back. "at": the hollow, "doe": [x, z] where she waits.
## He touches it, it gets up and runs to her, and both go into the forest. "gives": as in extras/find.gd.

var _doe: SliceWildlife
var _fawn: SliceWildlife
var _t := 0.0
var _runs := false


func first() -> Dictionary:
	return {"doe": [0, 0], "yaw": 0.0, "says": "", "gives": {"petals": 1}, "when": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 2.6


func begin() -> void:
	position = lv.ground(d.at)
	rotation.y = deg_to_rad(d.yaw)
	var m := SliceMason.new() # an old stump, its roots arched over a hollow that opens to -z
	for i in 7:
		var a := deg_to_rad(-62.0 + i * 50.7) if i < 7 else 0.0
		var out := Vector3(sin(a), 0, cos(a))
		if out.z < -0.75:
			continue
		m.bar("wood", out * 0.35 + Vector3(0, 1.35, 0), out * 0.95 + Vector3(0, 0.85, 0), 0.2, 7)
		m.bar("wood", out * 0.95 + Vector3(0, 0.88, 0), out * 1.45 + Vector3(0, -0.25, 0), 0.17, 7)
	m.turned("wood", Vector3(0, 1.0, 0), [[0.0, 0.0], [0.62, 0.0], [0.55, 0.3], [0.5, 0.9], [0.42, 1.15], [0.2, 1.0], [0.0, 1.0]], 9)
	m.put(self)
	lv.world.add_box(Vector2(position.x, position.z), Vector2(0.35, 0.35), rotation.y, position.y - 0.2, position.y + 2.0)
	if on:
		return
	_doe = lv._animal({"kind": "chital", "at": d.doe})
	_fawn = lv._animal({"kind": "chital", "at": d.at})
	_fawn.model.scale *= 0.5
	_fawn.shut_in(self, Vector3.ZERO)
	_doe.shut_in(self, lv.ground(d.doe) - position)


func tick(dt: float) -> void:
	if on or _fawn == null:
		return
	_t += dt
	var h := lv.hero
	if _runs:
		var to := _doe.position - _fawn.position
		_fawn.cage = null
		if to.length() < 1.6 or _t > 9.0:
			_doe.let_out()
			_fawn.let_out()
			lv.devotion.keep(d.gives)
			finish()
			return
		var step := to.normalized() * minf(to.length(), 6.0 * dt)
		_fawn.position += step
		_fawn.position.y = lv.height_at(_fawn.position.x, _fawn.position.z)
		_fawn.facing = atan2(to.x, to.z)
		_fawn.rotation.y = _fawn.facing
		return
	if h.position.distance_to(position) < 2.4:
		lv.tip = "[s_interact]  Coax it out"
		if Input.is_action_just_pressed("s_interact"):
			_runs = true
			_t = 0.0
			_fawn._enter("return", "run", 0.1)
			_fawn.set_process(false)
			if d.says != "":
				lv.hud.say("Angada", d.says, 3.5, h)


func memory() -> Dictionary:
	return {"on": on}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	if on and _fawn:
		_fawn.visible = false
		_doe.visible = false

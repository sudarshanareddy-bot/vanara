extends SliceExtra
## Fires that answer from hill to hill, far away, one after the other (The First Lamp of Harvest).
## "fires": [[x, z, metres above the plain, seconds after the facts in "when" hold], ...]; the last one is the one that matters.
## "tells": one quiet line when the first is seen. Done when the last one burns ("extra:<id>").

var _lights: Array = [] ## {node, at: seconds, k}
var _t := -1.0


func first() -> Dictionary:
	return {"fires": [], "when": [], "tells": ""}


## Nothing tall stands between him and the hills.
func no_trees(x: float, z: float) -> bool:
	var to := Vector2(x - d.at[0], z - d.at[1])
	var turns: Array = d.fires.map(func(f): return atan2(f[0] - d.at[0], f[1] - d.at[1]))
	var a := atan2(to.x, to.y)
	return to.length() < 110.0 and a > turns.min() - 0.2 and a < turns.max() + 0.2



func keeps_clear(x: float, z: float) -> bool:
	return no_trees(x, z)


## Nor at the land's end.
func sees_over(x: float, z: float) -> bool:
	return no_trees(x, z)


func begin() -> void:
	var here: Vector3 = lv.ground(d.at)
	for f in d.fires:
		var p := Vector3(f[0], maxf(float(f[2]), lv.world.country.lie(f[0], f[1]) + 5.0), f[1])
		for i in range(4, 50): # no nearer rise hides it
			var q := here.lerp(p, i / 50.0)
			p.y = maxf(p.y, here.y + 2.0 + (lv.world.country.lie(q.x, q.z) + 10.5 - here.y - 2.0) * 50.0 / i)
		var far := p.distance_to(here)
		var n := Node3D.new()
		add_child(n)
		n.global_position = p
		for q in [[SliceFx.halo(), Color(1.0, 0.55, 0.18, 0.55), 0.075], [SliceFx.soft_dot(), Color(1.0, 0.86, 0.55, 1.0), 0.016]]:
			var m := MeshInstance3D.new()
			var quad := QuadMesh.new()
			quad.size = Vector2.ONE * far * q[2]
			m.mesh = quad
			var mat: StandardMaterial3D = SliceFx.billboard_mat(q[0], true, q[1])
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			mat.disable_fog = true
			m.material_override = mat
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.extra_cull_margin = 16384.0
			n.add_child(m)
		n.visible = false
		n.scale = Vector3.ONE * 0.01
		_lights.append({"node": n, "at": float(f[3]), "k": 0.0})


func offers() -> String:
	return "fires answer" if _t >= 0.0 and not on else ""


## Not tick(): that rests while a scene plays, and it is in a scene that they answer.
func _process(dt: float) -> void:
	if lv.mode != "play" or _lights.is_empty():
		return
	if _t < 0.0:
		if lv.story != null and not lv.story.holds(d.when):
			return
		_t = 0.0
		if d.tells != "":
			lv.hud.toast(d.tells)
	_t += dt
	for l: Dictionary in _lights:
		if _t < l.at:
			continue
		l.node.visible = true
		l.k = minf(1.0, l.k + dt / 2.5)
		l.node.scale = Vector3.ONE * l.k * (0.92 + 0.08 * sin(_t * 9.0 + l.at))
	if not on and not _lights.is_empty() and _lights[-1].k >= 1.0:
		finish()


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		_t = 1000.0

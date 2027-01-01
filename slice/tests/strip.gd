extends Node
## The word "strip" beside any robot (best part=honest): a picture of what the player sees every ten seconds of play, screen signs and all, and a line of facts for each. The reviewer's eyes: docs/QA.md, tools/strip.sh.
##   every=<seconds of play between two pictures, 10>  pics: scenes play in full, each of their pictures is taken once  max=<pictures, 90>

var lv: SliceLevel
var every := 10.0
var most := 90
var out := ""
var draws := false
var _t := 0.0
var _next := 3.0
var _n := 0
var _busy := false
var _seen := {}


static func on(level: SliceLevel) -> void:
	var s: Node = load("res://slice/tests/strip.gd").new()
	s.lv = level
	level.get_tree().root.add_child.call_deferred(s)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("every="):
			every = float(a.substr(6))
		elif a.begins_with("max="):
			most = int(a.substr(4))
	draws = DisplayServer.get_name() != "headless"
	out = "res://shots/strip/%s" % lv.plan.id
	DirAccess.make_dir_recursive_absolute(out)
	_rest()


## Between two pictures nothing is drawn: that is most of the time.
func _rest() -> void:
	if draws:
		get_viewport().disable_3d = true
		RenderingServer.render_loop_enabled = false


func _process(dt: float) -> void:
	if not is_instance_valid(lv) or _busy or lv.mode != "play" and not lv.in_scene():
		return
	_t += dt
	var key := ""
	if lv.in_scene() and lv.played and lv.played._i >= 0 and lv.played._i < lv.played.d.shots.size():
		key = "%s#%d" % [lv.played.get_instance_id(), lv.played._i]
		if "pics" in OS.get_cmdline_user_args():
			if _seen.has(key) or lv.played._t < float(lv.played.d.shots[lv.played._i].secs) * 0.6:
				return
			_seen[key] = true
			return _take("scene")
	if _t >= _next:
		_next = _t + every
		_take("scene" if key != "" else "boss" if lv.stage == "boss" else "play")


func _take(what: String) -> void:
	_n += 1
	if _n > most:
		print("STRIP full")
		return get_tree().quit()
	_busy = true
	var cam := lv.cam
	var foes := lv.demons.filter(func(f: Variant) -> bool: return is_instance_valid(f) and not f.dead and f.visible)
	var friends: Array = lv.allies.bodies() if lv.allies else []
	var inside := func(b: Variant) -> bool: return is_instance_valid(b) and cam.is_position_in_frustum(b.position + Vector3.UP)
	var near := foes.filter(func(f: Variant) -> bool: return f.position.distance_to(lv.hero.position) < 16.0)
	var goal := "-"
	var off := "-"
	for o in lv.objectives.list:
		if o.on and not o.at.is_empty():
			goal = "%d m" % roundi(o.at[0].distance_to(lv.hero.position))
			off = "in view" if cam.is_position_in_frustum(o.at[0]) else "off screen"
			break
	# does the sign on the screen lie the same way from him as on the small map?
	var turned := "-"
	for o in lv.objectives.list:
		if o.on and not o.at.is_empty() and o.at[0].distance_to(lv.hero.position) > 6.0:
			var way: Vector3 = (o.at[0] - lv.hero.position) * Vector3(1, 0, 1)
			var b := cam.global_basis
			var seen := Vector2(way.dot(b.x), way.dot((b.z * Vector3(1, 0, 1)).normalized()))
			turned = "%d deg" % roundi(rad_to_deg(absf(seen.angle_to(lv.hud.chart.to_screen(way.x, way.z)))))
			break
	var step := "-"
	for m in lv.missions:
		if not m.done:
			step = m.id
			break
	print("STRIP %02d | %4.0f s | %s | step %s | task: %s | tip: %s | mark %s %s, map turned %s | foes near %d, seen %d of %d | friends seen %d of %d" % [_n, _t, what, step, lv.hud._task, lv.tip, goal, off, turned, near.size(), foes.filter(inside).size(), foes.size(), friends.filter(inside).size(), friends.size()])
	if draws:
		get_viewport().scaling_3d_scale = 0.5 # the land at half size, the signs sharp: three times as quick without a graphics card
		get_viewport().disable_3d = false
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%02d_%s.jpg" % [out, _n, what], 0.88)
		_rest()
	_busy = false

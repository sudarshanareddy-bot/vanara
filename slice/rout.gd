class_name SliceRout
extends Node3D
## A host that runs, and the giant it runs from. In a level's file:
##   "looms": {"who": "kumbhakarna", "at": [[[facts], [x, z]], ...], "face": [x, z]}
##            he stands far off, dark in the haze; the last place whose facts hold is where he walks to,
##            and every step of his is felt in the ground
##   "rout":  {"when": [facts], "turned": [facts], "way": [x, z], "n": 7}
##            so many vanaras at a time run past the hero along `way`; once `turned` holds, the other way
## Both are only seen: they hit nothing, block nobody, and rest while a scene plays.

const STRIDE := 1.35 ## metres a second at which the feet of a man of 1.8 m do not slide in "Walk"
const HASTE := 5.2 ## metres a second of those who run
const AHEAD := 27.0
const BEHIND := 17.0

var lv: SliceLevel
var giant: SliceVanara
var _tall := 1.0 ## how many men high he is
var _low := "" ## the foot that stands
var _runners: Array = [] ## {node, side, fast}
var _wait := 0.0


func setup(level: SliceLevel) -> void:
	lv = level
	var g: Dictionary = lv.plan.d.looms
	if not g.is_empty():
		giant = SliceVanara.new()
		giant.set_meta("who", g.who)
		giant.wakeful = true
		add_child(giant)
		giant.setup(g.who)
		_tall = giant.model.scale.y
		giant.position = _place(g.at[0][1])
		_face(1.0)
	for i in int(lv.plan.d.rout.get("n", 0)):
		var v := SliceVanara.new()
		v.set_meta("who", PolyGame.of_crowd("runner", "", i))
		add_child(v)
		v.setup("runner", [Color("ffffff"), Color("e0c8a8"), Color("c8c0b8")][i % 3])
		v.visible = false
		v.process_mode = Node.PROCESS_MODE_DISABLED
		_runners.append({"node": v, "side": 0.0, "fast": 1.0})


func _place(at: Array) -> Vector3:
	return lv.ground(at) + Vector3(0, at[2] if at.size() > 2 else 0.0, 0) # a third number: he stands higher there, behind a wall that hides his feet


func _face(k: float) -> void:
	var f: Array = lv.plan.d.looms.face
	giant.rotation.y = lerp_angle(giant.rotation.y, atan2(f[0] - giant.position.x, f[1] - giant.position.z), k)


func hush(quiet: bool) -> void:
	visible = not quiet


func tick(dt: float) -> void:
	visible = lv.stage != "won"
	if giant:
		_loom(dt)
	_run(dt)


func _loom(dt: float) -> void:
	var to := giant.position
	for p in lv.plan.d.looms.at:
		if lv.story.holds(p[0]):
			to = _place(p[1])
	var way := (to - giant.position) * Vector3(1, 0, 1)
	if way.length() < 0.3:
		giant.play_clip("Idle", 0.8, 0.5)
		_face(minf(dt, 1.0))
		return
	var speed := 2.6
	giant.position += way.normalized() * minf(speed * dt, way.length())
	giant.position.y = move_toward(giant.position.y, to.y, dt * 0.6)
	giant.rotation.y = lerp_angle(giant.rotation.y, atan2(way.x, way.z), minf(dt, 1.0))
	giant.play_clip("Walk", 0.8, speed / (STRIDE * _tall))
	# the foot that is now the lower one has just come down
	var l := _foot("L")
	var r := _foot("R")
	if absf(l.y - r.y) < 0.02 * _tall:
		return
	var low := "L" if l.y < r.y else "R"
	if low != _low:
		_low = low
		var at := l if low == "L" else r
		var far := at.distance_to(lv.hero.position)
		lv.kick(clampf(7.0 / maxf(far, 10.0), 0.05, 0.4))
		lv.audio.play("slam", -8.0 - far * 0.12, 0.7)
		SliceFx.burst(lv, Vector3(at.x, giant.position.y + 0.2, at.z), "dust", Vector3.UP, 3.0)


func _foot(side: String) -> Vector3:
	return giant.skel.global_transform * giant.skel.get_bone_global_pose(giant.skel.find_bone("DEF-foot." + side)).origin


func _run(dt: float) -> void:
	if _runners.is_empty():
		return
	var d: Dictionary = lv.plan.d.rout
	var go := Vector3(d.way[0], 0, d.way[1]).normalized() * (-1.0 if lv.story.holds(d.turned) else 1.0)
	var runs: bool = lv.story.holds(d.when) and lv.story.talk.is_empty()
	var side := Vector3(go.z, 0, -go.x)
	var h := lv.hero.position
	_wait -= dt
	for r in _runners:
		var v: SliceVanara = r.node
		if not v.visible:
			if runs and _wait <= 0.0:
				_wait = randf_range(0.25, 0.9)
				r.side = randf_range(3.2, 10.0) * (1.0 if randf() < 0.5 else -1.0)
				r.fast = randf_range(0.9, 1.15)
				v.position = h - go * AHEAD + side * r.side
				v.visible = true
				v.process_mode = Node.PROCESS_MODE_INHERIT
				v.play_clip("Jog_Fwd", 0.0, HASTE * r.fast / v.stride)
				v.anim.seek(randf(), true)
			continue
		var on := (v.position - h).dot(go)
		var off := (v.position - h).dot(side)
		var away := 0.0
		if absf(off) < 2.4 and on > -7.0 and on < 1.0: # round him, not through him
			away = 2.6 * (1.0 if off >= 0.0 else -1.0)
		var step := (go * HASTE * float(r.fast) + side * away) * dt
		var was := v.position
		v.position = lv.world.collide(was + step, 0.4).p
		v.position.y = lv.height_at(v.position.x, v.position.z)
		var went := v.position - was
		if went.length_squared() > 0.0001:
			v.rotation.y = lerp_angle(v.rotation.y, atan2(went.x, went.z), minf(dt * 8.0, 1.0))
		if on > BEHIND or on < -AHEAD - 12.0:
			v.visible = false
			v.process_mode = Node.PROCESS_MODE_DISABLED

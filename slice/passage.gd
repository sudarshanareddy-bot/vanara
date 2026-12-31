class_name SlicePassage
extends Node
## The one way into every level and the one way out. In: the picture opens from black while
## Angada walks the last steps to where the level begins; the buttons are his from the first
## moment, and whoever moves the stick takes over at once. Out: the closing words and the Om,
## he walks on, the picture closes once, and only then the game goes on (slice_main.gd).
## A level's file may say "passage": {"in": [x, z], "out": [x, z], "walk": false}: where he
## comes from and where he goes to. Without it he comes from the side away from his first
## goal and leaves the way he was going. Where the ground gives him no room he stands.

static var walks := true ## checks begin on the level's own spot, at once

const PACE := 0.45 ## of his run: a walk
const IN := 6.0 ## metres he walks in
const OUT := 7.0

var lv: SliceLevel
var _to := Vector3.INF ## where the walk in ends
var _way := Vector3.ZERO ## the walk out
var _t := 0.0
var left := false ## the way out has begun
var dark := false ## a closing scene has closed the picture already: only the words are left to say
var played := 0.0 ## seconds of play since this start: no pause, no menu, no loading
var _written := true


static func of(level: SliceLevel) -> SlicePassage:
	if not is_instance_valid(level.passage):
		level.passage = SlicePassage.new()
		level.passage.lv = level
		level.add_child(level.passage)
	return level.passage


## Play begins, at the start or at a lamp: the clock runs from here.
func begin() -> void:
	tell("left") # whoever starts again without ending
	played = 0.0
	_written = false
	left = false
	dark = false


## One line for this stretch of play in "playing_time.csv" beside the folder "feedback":
## when, level, name, minutes, finished or left, difficulty. Nothing is sent anywhere.
func tell(how: String) -> void:
	if _written or played < 5.0 or SliceDesk.on:
		_written = true
		return
	_written = true
	var path := SliceNotes.folder().get_base_dir().path_join("playing_time.csv")
	var line := "%s,%s,\"%s\",%.1f,%s,%s" % [Time.get_datetime_string_from_system(false, true), lv.plan.id, lv.plan.title, played / 60.0, how, ["easy", "normal", "hard"][clampi(SliceDifficulty.level, 0, 2)]]
	SliceScribe.later("time " + line, func():
		var fresh := not FileAccess.file_exists(path)
		var f := FileAccess.open(path, FileAccess.READ_WRITE if not fresh else FileAccess.WRITE)
		if f == null:
			return
		f.seek_end()
		if fresh:
			f.store_line("when,level,name,minutes played,finished or left,difficulty")
		f.store_line(line)
		f.close())


## The level begins at its start: he is put a few steps back and walks in.
func arrive() -> void:
	_way = Vector3.ZERO
	_to = Vector3.INF
	var h := lv.hero
	h.led = Vector3.ZERO
	var d: Dictionary = lv.plan.d.passage
	if not walks or not d.get("walk", true):
		return
	var start: Vector3 = h.position
	for m in lv.missions: # a scene that begins where he stands tells his coming itself
		var ar: Variant = m.d.get("area", null)
		if m.d.get("type", "") == "scene" and ar is Array and ar.size() >= 3 and Vector2(float(ar[0]) - start.x, float(ar[1]) - start.z).length() < float(ar[2]) + IN:
			return
	var from := Vector3.INF
	if d.has("in"):
		from = lv.ground(d["in"])
	else:
		var back := -_ahead(start)
		for turn in [0.0, 0.5, -0.5, 1.0, -1.0]:
			var len_ := _room(start, back.rotated(Vector3.UP, turn), IN)
			if len_ >= 2.5:
				from = start + back.rotated(Vector3.UP, turn) * len_
				break
	if from == Vector3.INF:
		return
	from.y = lv.height_at(from.x, from.z)
	h.position = from
	h.mover.place(from)
	h.mover.face = _flat(start - from).normalized()
	_to = start
	_t = 0.0
	lv.snap_camera()
	lv.cam_dist = lv.usual_dist() * 0.82 # it draws back a little as he comes: the only move of the picture


## The last goal is done. Tells it, lets him walk on, closes the picture and says so.
func depart() -> void:
	if left:
		return
	left = true
	_to = Vector3.INF
	var h := lv.hero
	var end: Dictionary = lv.plan.d.ending
	lv.hud.story("", end.get("title", lv.plan.title), end.get("text", ""))
	lv.audio.score.om()
	if dark or lv.hud.fade.color.a > 0.5:
		h.input_enabled = false
		lv.hud.set_play_visible(false)
		await _wait(3.4) # the words are read, on black
		lv.hud.fade.color.a = 1.0
		return _over()
	await _wait(0.8) # a blow or a leap comes to its end
	if not is_instance_valid(h):
		return
	h.input_enabled = false # the level is over: nothing he does now could count
	lv.hud.set_play_visible(false) # health, map and buttons go; the words stay
	var d: Dictionary = lv.plan.d.passage
	if walks and d.get("walk", true) and not lv.in_scene() and h.mover.grounded():
		if d.has("out"):
			_way = _flat(lv.ground(d["out"]) - h.position).normalized()
		else:
			var on := _flat(h.position - lv.plan.start)
			on = on.normalized() if on.length() > 3.0 else _flat(h.mover.face).normalized()
			for turn in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9, PI]:
				if _room(h.position, on.rotated(Vector3.UP, turn), OUT) >= OUT - 0.1:
					_way = on.rotated(Vector3.UP, turn)
					break
	await _wait(2.6) # the words are read
	await lv.hud.fade_to(1.0, 1.6).finished
	_over()


func _over() -> void:
	_way = Vector3.ZERO
	var h := lv.hero
	h.led = Vector3.ZERO
	tell("finished")
	lv.mode = "done"
	lv.finished.emit({"time": lv.elapsed, "kills": h.kills, "deaths": h.deaths})


func _process(dt: float) -> void:
	if lv == null or not is_instance_valid(lv.hero):
		return
	var h := lv.hero
	if lv.mode == "play" and not _written:
		played += dt
	if _to != Vector3.INF:
		_t += dt
		var gap := _flat(_to - h.position)
		if gap.length() < 0.4 or _t > 3.2 or lv.mode != "play" or lv.in_scene() or h.dead or _t > 0.3 and _asked():
			_to = Vector3.INF
			h.led = Vector3.ZERO
		else:
			h.led = gap.normalized() * PACE
	elif _way != Vector3.ZERO:
		h.led = _way * PACE if _room(h.position, _way, 1.2) >= 1.1 else Vector3.ZERO


## The player wants him: the stick or any of his moves.
func _asked() -> bool:
	if Input.get_vector("s_left", "s_right", "s_up", "s_down").length() > 0.35:
		return true
	return ["s_attack", "s_heavy", "s_jump", "s_dodge"].any(func(a): return InputMap.has_action(a) and Input.is_action_pressed(a))


## Towards the first thing the level asks of him.
func _ahead(start: Vector3) -> Vector3:
	var goals := []
	for m in lv.missions:
		if m.d.get("main", true):
			goals.append(m.d.get("entry", m.d.get("at", null)))
	if not lv.plan.boss.is_empty():
		goals.append([lv.plan.boss_at.x, lv.plan.boss_at.z])
	for g in goals:
		if g is Array and g.size() >= 2:
			var way := Vector3(float(g[0]) - start.x, 0, float(g[1]) - start.z)
			if way.length() > 2.0:
				return way.normalized()
	return _flat(lv.hero.mover.face).normalized() if _flat(lv.hero.mover.face).length() > 0.1 else Vector3.BACK


## How many metres of walkable ground lie this way: no wall, no step, no drop, no deep water.
func _room(from: Vector3, way: Vector3, far: float) -> float:
	var y := lv.height_at(from.x, from.z)
	var s := 0.5
	while s <= far + 0.01:
		var p := from + way * s
		var gy: float = lv.height_at(p.x, p.z)
		if absf(gy - y) > 0.3 or _off_land(p, gy) or lv.world.collide(Vector3(p.x, gy + 0.9, p.z), 0.45).n != Vector3.ZERO:
			return s - 0.5
		y = gy
		s += 0.5
	return far


func _off_land(p: Vector3, gy: float) -> bool:
	var m: Vector2 = lv.plan.middle
	var half: Vector2 = lv.plan.half
	return absf(p.x - m.x) > half.x - 1.0 or absf(p.z - m.y) > half.y - 1.0 or lv.world.water_over(Vector3(p.x, gy, p.z)) > 0.25


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)


func _wait(secs: float) -> void:
	await get_tree().create_timer(secs, false, false, true).timeout

extends SliceExtra
## The night watch in Sita's grove (The Waiting Fires): women with lamps walk between the trees, others sleep in the
## grass. Hanuman, no bigger than a cat, comes from crown to crown. Who sits quite still among the leaves is not seen, even
## with a lamp beneath him; who leaps while a lamp is near is seen; on the ground the sleepers wake. Seen: he is back on his last safe tree.
##   "at": the middle of the garden.  Places are [x, z] from there.
##   "beats":  [{"way": [[x, z], ...], "ring": true (round and round), "speed": 1.4, "from": metres along it}]
##   "posts":  [[x, z, look x, look z], ...]: awake, with a lamp, and they stay
##   "asleep": [[x, z], ...]     "goal": [x, z] and "goal_far": metres: sitting there he has done it (on)
##   "when":   facts from which on it is watched (all of them)
const NEAR := 7.0 ## so far a lamp shows him if he leaps
const NOTICE := 0.28 ## seconds of it until she is sure
const HALF := 33.0 ## of the garden

var _women: Array = []
var _safe: SliceWorld.Perch
var _seen := 0.0
var _back := -1.0
var _told := -99.0
var _who := 0


func first() -> Dictionary:
	return {"beats": [], "posts": [], "asleep": [], "goal": [0, 0], "goal_far": 4.0, "when": []}


func begin() -> void:
	global_position = lv.ground(d.at)
	for b: Dictionary in d.beats:
		var way: Array = b.way.duplicate()
		if b.get("ring", false):
			way.append(way[0])
		var long := 0.0
		for i in way.size() - 1:
			long += Vector2(way[i][0], way[i][1]).distance_to(Vector2(way[i + 1][0], way[i + 1][1]))
		_women.append({"fig": _woman("Walk"), "way": way, "ring": b.get("ring", false), "long": long, "s": float(b.get("from", 0.0)), "speed": b.get("speed", 1.35), "back": false, "waits": 0.0, "up": 0.0})
	for p: Array in d.posts:
		var f := _woman("Idle")
		_women.append({"fig": f, "speed": 0.0, "up": 0.0, "waits": 0.0})
		f.position = _up(Vector2(p[0], p[1]))
		f.rotation.y = atan2(p[2] - p[0], p[3] - p[1])
	for p: Array in d.asleep:
		var f := _body()
		f.position = _up(Vector2(p[0], p[1]))
		f.rotation.y = p[0] * 1.7 + p[1]
		f.play_clip("Sit_Low_Stay", 0.0)
		f._now_and_then = INF
	for w: Dictionary in _women:
		_go(w, 0.0)


func _up(p: Vector2) -> Vector3:
	return Vector3(p.x, lv.height_at(d.at[0] + p.x, d.at[1] + p.y) - global_position.y, p.y)


func _body() -> SliceVanara:
	var f := SliceVanara.new()
	add_child(f)
	f.set_meta("who", ["woman2", "woman3"][_who % 2])
	_who += 1
	f.setup("lady", Color.WHITE)
	return f


func _woman(clip: String) -> SliceVanara:
	var f := _body()
	f.play_clip(clip, 0.0)
	f._now_and_then = INF
	var att := BoneAttachment3D.new()
	att.bone_name = "DEF-hand.R"
	f.skel.add_child(att)
	var hang := Node3D.new() # a lamp on three chains; it stays upright whatever her hand does
	hang.top_level = true
	f.add_child(hang)
	var bronze := SliceArsenal._mat(Color(0.45, 0.28, 0.12), 0.45, 0.7)
	SliceArsenal._lathe(hang, [[0.0, -0.40], [0.05, -0.39], [0.10, -0.34], [0.11, -0.31], [0.095, -0.31], [0.0, -0.345]], bronze, 14)
	for i in 3:
		var a := TAU * i / 3
		SliceTask._rod(Vector3(cos(a) * 0.10, -0.31, sin(a) * 0.10), Vector3(0, 0.0, 0), 0.004, bronze, hang)
	SliceArsenal._lathe(hang, [[0.0, -0.335], [0.022, -0.31], [0.026, -0.285], [0.012, -0.235], [0.0, -0.19]], SlicePalace._flame(), 8)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.62, 0.30)
	l.light_energy = 3.0
	l.omni_range = NEAR + 2.0
	l.omni_attenuation = 1.0
	l.position.y = -0.2
	hang.add_child(l)
	f.set_meta("lamp", hang)
	f.set_meta("hand", att)
	f.set_meta("light", l)
	return f


func _lamp(w: Dictionary) -> Vector3:
	return (w.fig.get_meta("lamp") as Node3D).global_position


func _go(w: Dictionary, dt: float) -> void:
	var f: SliceVanara = w.fig
	if w.speed > 0.0 and w.waits <= 0.0 and w.up <= 0.0:
		w.s += dt * w.speed * (-1.0 if w.back else 1.0)
		if w.ring:
			w.s = fposmod(w.s, w.long)
		elif w.s >= w.long or w.s <= 0.0 and w.back:
			w.s = clampf(w.s, 0.0, w.long)
			w.back = not w.back
			w.waits = 2.6
		var s: float = w.s
		for i in w.way.size() - 1:
			var a := Vector2(w.way[i][0], w.way[i][1])
			var b := Vector2(w.way[i + 1][0], w.way[i + 1][1])
			var l := a.distance_to(b)
			if s <= l or i == w.way.size() - 2:
				f.position = _up(a.lerp(b, clampf(s / l, 0.0, 1.0)))
				var to := (b - a) * (-1.0 if w.back else 1.0)
				f.rotation.y = lerp_angle(f.rotation.y, atan2(to.x, to.y), 1.0 if dt == 0.0 else 1.0 - exp(-dt * 4.0))
				break
			s -= l
		f.play_clip("Walk", 0.3, w.speed / 1.4)
	else:
		w.waits = maxf(0.0, w.waits - dt)
		f.play_clip("Idle", 0.4)
	# her hand stays before her, at her side
	var hand: Vector3 = (f.get_meta("hand") as Node3D).global_position
	var lamp: Node3D = f.get_meta("lamp")
	lamp.global_position = hand + Vector3.UP * (0.02 + 0.5 * w.up)


func _process(dt: float) -> void: # they walk on while the story speaks
	for w: Dictionary in _women:
		var was: float = w.up
		w.up = move_toward(w.up, 1.0 if _seen > 0.0 and w.get("sees", false) else 0.0, dt * (4.0 if _seen > 0.0 else 0.8))
		if was != w.up:
			(w.fig.get_meta("light") as OmniLight3D).light_energy = 3.0 + 2.5 * float(w.up)
		_go(w, dt)


func watching() -> bool:
	return not on and (d.when.is_empty() or lv.story.holds(d.when))


func tick(dt: float) -> void:
	if not watching():
		return
	var h := lv.hero
	var m := h.mover
	if _back >= 0.0:
		_back += dt
		if _back > 0.5:
			_back = -1.0
			_seen = 0.0
			if _safe:
				_sit(_safe)
			lv.snap_camera()
			lv.hud.fade_to(0.0, 0.4)
		return
	var p := h.position - global_position
	var inside := absf(p.x) < HALF and absf(p.z) < HALF
	var sits := m.perch != null and m.state == "ground"
	if sits and inside:
		_seen = maxf(0.0, _seen - dt * 0.5)
		_safe = m.perch
		if Vector2(p.x - d.goal[0], p.z - d.goal[1]).length() < d.goal_far:
			on = true
			return
	elif inside:
		var by: Dictionary = {}
		for w: Dictionary in _women:
			w.sees = Vector2(_lamp(w).x - h.position.x, _lamp(w).z - h.position.z).length() < NEAR
			if w.sees:
				by = w
		if not by.is_empty():
			_seen += dt
		var low := p.y < 2.6 and m.state == "ground"
		if low:
			_seen += dt * 0.5
		if _seen > NOTICE:
			_caught(by, low and by.is_empty())
	# the line at the top of the screen
	if inside:
		var near := false
		for w: Dictionary in _women:
			near = near or w.speed > 0.0 and Vector2(_lamp(w).x - h.position.x, _lamp(w).z - h.position.z).length() < NEAR
		if near and sits:
			lv.tip = "Sit still until the lamp has gone by"


func _caught(by: Dictionary, woke: bool) -> void:
	_back = 0.0
	lv.audio.play("click", -6.0, 0.5)
	lv.hud.fade_to(1.0, 0.45)
	if lv.elapsed - _told > 6.0:
		_told = lv.elapsed
		lv.hud.say("One of the guards", "Who's there? In the grass!" if woke else ["Something moved up there.", "Did you see that? In the leaves.", "Hold the lamp up. There!"][randi() % 3], 3.0)


func _sit(p: SliceWorld.Perch) -> void:
	var m := lv.hero.mover
	m.place(p.top)
	m.perch = p
	m.floor_kind = "perch"
	m.state = "ground"
	lv.hero.position = p.top
	lv.hero.vel = Vector3.ZERO


func again() -> void:
	_seen = 0.0
	_back = -1.0


## Is it safe to leap from here to there now? For the robot: it looks where the lamps will be while he is in the air.
func clear(a: Vector3, b: Vector3) -> bool:
	for w: Dictionary in _women:
		var l := _lamp(w)
		for k in [0.0, 0.33, 0.66, 1.0]:
			var q := a.lerp(b, k)
			if Vector2(q.x - l.x, q.z - l.z).length() < NEAR + 1.0:
				return false
	return true


func robot(w: Object, m: SliceTask) -> bool:
	if not m.id in d.get("opens", []):
		return false
	await load("res://slice/tests/grove_robot.gd").new().path(w, self, d.get("way", []))
	return true

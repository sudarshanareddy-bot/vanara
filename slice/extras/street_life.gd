extends SliceExtra
## A street full of people who have something to be glad about. Nobody here counts, asks for or needs anything.
## "people": [{"who": body, "at": [x, z] or [x, height above the ground, z], "face": [x, z] or degrees, "clip": "Clap", "holds": thing (HELD),
##            "way": [[x, z], ...] he strolls there and back, "pace": m/s, "size": 1.0, "when": [facts], "lights": true: he lights the dark lamps near him,
##            "does": sweet, tail, dance (what E does beside him), "says": his words then}]
##   All clips with a beat run on one clock, so that a street claps, drums and dances together (slice/anim/festive.gd).
## "chats": [{"at": [x, z], "near": 8, "when": [facts], "lines": [[who, words, seconds], ...]}]   heard once, when he comes by; who = "who" of one of the people
## "leads": [{"id", "who": [two bodies], "way": [[x, z], ...], "when": [facts], "lines": [[metres along the way, who, words, seconds], ...]}]
##   they go ahead of him, wait when he falls behind, and speak where the line stands
## "rest": {"at": [x, z, r], "yaw", "when": [facts], "tip": "Sit down by the water"}   he sits down, and the night goes by
##         "ends": true: no night; he sits as long as the player likes ("up": what the button then says), it grows dark, and that is the end of this part

const LOOKS := 46.0 ## metres: nearer, they are there
const MOST := 26 ## so many at once

var _all: Array[Dictionary] = []
var _chats: Array = []
var _leads: Array[Dictionary] = []
var _clock := 0.0
var _busy := {} ## what he is doing with one of them just now
var _due := 0.0
var _quiet := 0.0
var _dark: ColorRect
var _rests := -1.0
var _up := -1.0 ## seconds since he has had enough of sitting ("ends")
var _lamps: SliceExtra
var _hidden := false


func first() -> Dictionary:
	return {"people": [], "chats": [], "leads": [], "rest": {}}


func begin() -> void:
	for p in d.people:
		_all.append({"d": p, "node": null, "i": 1, "to": 1, "wait": randf() * 3.0, "met": false, "lamp": -1, "at": _spot(p.at), "k": hash([p.at, p.who]) % 97 * 0.1})
	for c in d.chats:
		_chats.append({"d": c, "i": -1, "t": 0.0})
	for l in d.leads:
		var g := {"d": l, "gone": 0.0, "on": false, "said": 0, "folk": [], "long": 0.0}
		for i in range(1, l.way.size()):
			g.long += Vector2(l.way[i][0] - l.way[i - 1][0], l.way[i][1] - l.way[i - 1][1]).length()
		for i in l.who.size():
			g.folk.append({"d": {"who": l.who[i], "at": l.way[0], "clip": "Idle", "when": l.get("when", [])}, "node": null, "at": _spot(l.way[0]), "k": i, "i": 1, "to": 1, "wait": 0.0, "met": true, "lamp": -1})
			_all.append(g.folk[-1])
		_leads.append(g)
	for x in lv.extras:
		if x.has_method("nearest"):
			_lamps = x


## On whatever stone lies there: a step, a floor, the street.
func _spot(at: Array) -> Vector3:
	var x: float = at[0]
	var z: float = at[-1]
	var from: float = lv.height_at(x, z) + (float(at[1]) if at.size() > 2 else 0.0)
	return Vector3(x, lv.world.floor_at(Vector3(x, from + 0.3, z), 0.6, false).get("y", from), z)


func _come(p: Dictionary) -> void:
	var n := SliceVanara.new()
	var who: String = p.d.who
	if not SliceCharacters.of(who).is_empty() or who != "child_human":
		n.set_meta("who", who)
	else:
		n.set_meta("who", "child")
	add_child(n)
	n.setup("runner")
	n.scale = Vector3.ONE * float(p.d.get("size", 1.0))
	n.global_position = p.at
	n.rotation.y = _faces(p)
	p.node = n
	if p.d.has("holds"):
		var t := SliceStageThings.make(p.d.holds)
		n.model.add_child(t)
		t.name = "Held"
	_go_on(p, 0.0)


func _faces(p: Dictionary) -> float:
	var f: Variant = p.d.get("face", 0.0)
	return atan2(f[0] - p.at.x, f[1] - p.at.z) if f is Array else deg_to_rad(float(f))


## The clip he is at when nothing else happens, in step with everybody else's.
func _go_on(p: Dictionary, blend := 0.3) -> void:
	var n: SliceVanara = p.node
	var clip: String = p.d.get("clip", "Idle")
	if not n.anim.has_animation(clip):
		clip = "Idle"
	n.play_clip(clip, blend)
	if clip in ["Clap", "Dance", "Drum", "Flute"] and n.anim.current_animation != "":
		n.anim.seek(fposmod(_clock, n.anim.current_animation_length), true)


func _process(dt: float) -> void:
	_clock += dt
	if _dark:
		_night(dt)
	if not lv.story or not lv.hero:
		return
	var hidden: bool = is_instance_valid(lv.played) and lv.played.on # a scene brings its own people
	if hidden != _hidden: # those who stand where it is played make room
		_hidden = hidden
		for p in _all:
			if p.node:
				p.node.visible = not hidden or not _in_the_way(p.node.global_position)
	_due -= dt
	if _due <= 0.0:
		_due = 0.15
		_who_is_near()
	if hidden:
		_hold()
		return
	for p in _all:
		if p.node:
			_live(p, dt)
	_hold()


## Everybody who should be here is here (pictures).
func settle() -> void:
	for i in MOST + 2:
		_who_is_near()


func tell() -> String:
	return "people: %s" % [_all.filter(func(p): return p.node).map(func(p): return "%s %s" % [p.d.who, p.node.anim.current_animation])]


func _who_is_near() -> void:
	var here := lv.hero.position
	var there := _all.filter(func(p): return lv.story.holds(p.d.get("when", [])))
	there.sort_custom(func(a, b): return a.at.distance_squared_to(here) < b.at.distance_squared_to(here))
	var n := 0
	for p in there:
		var far: float = p.at.distance_to(here)
		if far < LOOKS and n < MOST:
			n += 1
			if p.node == null:
				_come(p)
				return # one body in a picture: no jerk
		elif p.node and (far > LOOKS + 6.0 or n >= MOST + 2):
			p.node.queue_free()
			p.node = null
	for p in _all:
		if p.node and not p in there:
			p.node.queue_free()
			p.node = null


## Does he stand where a great moment is being played?
func _in_the_way(p: Vector3) -> bool:
	return Vector2(p.x - lv.played._mid.x, p.z - lv.played._mid.z).length() < float(lv.played.d.get("room", 5.0))


func _live(p: Dictionary, dt: float) -> void:
	var n: SliceVanara = p.node
	var h := lv.hero
	var off := n.global_position.distance_to(h.position)
	if _busy.get("p") == p:
		return
	if p.get("led", false): # _lead moves them
		return
	if p.d.get("lights", false) and _lamps and _light(p, dt):
		return
	if p.d.has("way"):
		if p.wait > 0.0:
			p.wait -= dt
			n.play_clip("Idle", 0.3)
			return
		var way: Array = p.d.way
		var ahead := h.position - n.global_position
		if off < 1.5 and ahead.dot(n.global_basis.z) > 0.0: # he lets him pass, and looks at him
			n.play_clip("Idle", 0.3)
			n.eyes.at = h.position + Vector3(0, 1.6, 0)
			return
		if _step(p, _spot(way[p.i]), p.d.get("pace", 1.1), dt):
			if p.i + p.to < 0 or p.i + p.to >= way.size():
				p.to = -p.to
				p.wait = 2.0 + fmod(p.k, 5.0)
			p.i = clampi(p.i + p.to, 0, way.size() - 1)
	n.eyes.at = h.position + Vector3(0, 1.6, 0) if off < 6.0 and p.d.get("clip", "Idle") in ["Idle", "Clap", "Bench", "Sit", "Give"] else Vector3.INF


## One step of the way there; true: he has come.
func _step(p: Dictionary, to: Vector3, pace: float, dt: float, close := 0.12) -> bool:
	var n: SliceVanara = p.node
	var way := to - n.global_position
	way.y = 0.0
	if way.length() < close:
		return true
	n.rotation.y = lerp_angle(n.rotation.y, atan2(way.x, way.z), clampf(dt * 5.0, 0.0, 1.0))
	var on := n.global_position + way.normalized() * minf(pace * dt, way.length())
	on.y = lv.world.floor_at(on + Vector3(0, 0.35, 0), 0.6, false).get("y", on.y)
	n.global_position = Vector3(on.x, lerpf(n.global_position.y, on.y, clampf(dt * 12.0, 0.0, 1.0)), on.z)
	p.at = n.global_position
	var key := "Jog_Fwd" if pace > 2.2 else "Walk"
	n.play_clip(key, 0.25, n.stride_rate(key, pace))
	return false


## A child goes to the nearest dark lamp and lights it, then to the next; not to the one he is walking up to.
func _light(p: Dictionary, dt: float) -> bool:
	var n: SliceVanara = p.node
	if not _lamps.burns() or n.action != "":
		return n.action != ""
	if p.wait > 0.0:
		p.wait -= dt
		n.play_clip("Idle", 0.3)
		return true
	if p.lamp < 0:
		var taken := _all.map(func(q): return q.lamp)
		taken.append(_lamps.nearest(lv.hero.position, 6.0))
		p.lamp = _lamps.nearest(_spot(p.d.at), 16.0, taken)
		if p.lamp < 0:
			return false
	if _lamps.is_lit(p.lamp):
		p.lamp = -1
		return true
	var at: Vector3 = _lamps.place(p.lamp)
	if _step(p, at, 2.6 if n.global_position.distance_to(at) > 5.0 else 1.2, dt, 0.48):
		n.rotation.y = atan2(at.x - n.global_position.x, at.z - n.global_position.z)
		_lamps.light(p.lamp, n.play_action("Light_Low", 1.0, 0.25) * 0.4, false)
		p.lamp = -1
		p.wait = 3.0 + fmod(_clock * 7.0, 5.0)
	return true


# ------------------------------------------------------------------ what one may do
func tick(dt: float) -> void:
	_quiet -= dt
	var h := lv.hero
	_talks(dt)
	for g in _leads:
		_lead(g, dt)
	if not _busy.is_empty():
		_busy.t -= dt
		if _busy.t <= 0.0:
			var p: Dictionary = _busy.p
			_busy = {}
			h.input_enabled = true
			h.stop_action()
			if p.node:
				p.wait = 1.0
				_go_on(p)
		return
	if not h.input_enabled or lv.tip != "" or not h.mover.grounded() or h.action != "":
		return
	var r: Dictionary = d.rest
	if not r.is_empty() and not on and lv.story.holds(r.get("when", [])) and Vector2(h.position.x - r.at[0], h.position.z - r.at[1]).length() < r.at[2]:
		lv.tip = "[s_interact]  " + str(r.tip)
		if Input.is_action_just_pressed("s_interact"):
			_sit_down()
		return
	for p in _all:
		if not p.node or not p.d.has("does") or p.met and p.d.does != "dance":
			continue
		var off: float = p.node.global_position.distance_to(h.position)
		if off > (3.4 if p.d.does == "dance" else 2.0):
			continue
		lv.tip = "[s_interact]  " + {"sweet": "Take one", "tail": "Let the child touch it", "dance": "Dance with them"}[p.d.does]
		if p.d.does == "tail" and not p.has("asked"):
			p.asked = true
			_say(p, p.d.get("asks", ""), 3.5)
		if Input.is_action_just_pressed("s_interact"):
			_do(p)
		return


func _do(p: Dictionary) -> void:
	var h := lv.hero
	var n: SliceVanara = p.node
	p.met = true
	h.input_enabled = false
	h.mover.vel = Vector3.ZERO
	match p.d.does:
		"sweet":
			h.turn_towards(n.global_position - h.position, 1.0, 30.0)
			n.rotation.y = atan2(h.position.x - n.global_position.x, h.position.z - n.global_position.z)
			_busy = {"p": p, "t": _act(h, ["Take_Out", "PickUp_Table"], 1.0) + 0.3}
		"tail": # he stands still and looks over his shoulder; small hands behind him
			var back := -h.global_basis.z.normalized()
			n.global_position = _spot([h.position.x + back.x * 0.62, h.position.z + back.z * 0.62])
			n.rotation.y = atan2(-back.x, -back.z)
			p.at = n.global_position
			n.play_clip("Tug", 0.3)
			_busy = {"p": p, "t": 4.2}
		"dance":
			_act(h, ["Dance"], 1.0)
			h.action_left = 7.2 # twelve beats
			_busy = {"p": p, "t": 7.2}
			h.anim.seek(fposmod(_clock, h.anim.current_animation_length), true)
	_say(p, p.d.get("says", ""), 3.8)


## His own way of doing it comes first: the player's body carries only the clips it needs in play, the rest is fetched here.
func _act(h: SliceHero, clips: Array, speed: float) -> float:
	if not h.anim.has_animation_library("own"):
		var file: String = SliceManners.DIR + h.me.who + ".res"
		h.anim.add_animation_library("own", load(file) if ResourceLoader.exists(file) else AnimationLibrary.new())
	for c in clips:
		for n in ["own/" + c, c]:
			if h.anim.has_animation(n):
				return h.play_action(n, speed, 0.25)
	return 1.0


func _say(p: Dictionary, words: String, secs: float) -> void:
	if words != "":
		lv.hud.say(p.d.get("name", "Child" if p.d.who.begins_with("child") else ""), words, secs, p.node)
		_quiet = secs + 0.8


func _by_name(who: String) -> Node3D:
	for p in _all:
		if p.node and p.d.who == who:
			return p.node
	return null


func _talks(dt: float) -> void:
	for c in _chats:
		if c.i >= c.d.lines.size():
			continue
		if c.i < 0:
			if _quiet > 0.0 or not lv.story.holds(c.d.get("when", [])) or Vector2(lv.hero.position.x - c.d.at[0], lv.hero.position.z - c.d.at[1]).length() > c.d.get("near", 8.0):
				continue
			c.i = 0
			c.t = 0.0
		c.t -= dt
		_quiet = 1.0
		if c.t <= 0.0:
			var l: Array = c.d.lines[c.i]
			var by := _by_name(l[0])
			lv.hud.say(l[0].trim_suffix("_lame"), l[1], l[2], by)
			if by:
				(by as SliceVanara).gesture("Talk")
			c.t = l[2] + 0.4
			c.i += 1
			_quiet = c.t + 1.0
		return


func _lead(g: Dictionary, dt: float) -> void:
	if not lv.story.holds(g.d.get("when", [])) or g.folk.any(func(p): return p.node == null):
		return
	var a: Dictionary = g.folk[0]
	var far := (a.node as Node3D).global_position.distance_to(lv.hero.position)
	if not g.on:
		g.on = far < 9.0
		return
	var goes: bool = far < 7.5 and g.gone < g.long
	if goes:
		g.gone = minf(g.gone + 1.25 * dt, g.long)
	for i in g.folk.size():
		var p: Dictionary = g.folk[i]
		p.led = true
		var spot := _along(g.d.way, g.gone)
		var side := Vector2(-spot[1].y, spot[1].x) * (0.62 * (1.0 if i % 2 else -1.0))
		var to := _spot([spot[0].x + side.x, spot[0].y + side.y])
		if _step(p, to, 1.35, dt, 0.10 if goes else 0.2):
			p.node.play_clip("Idle", 0.35)
	if g.said < g.d.lines.size() and g.gone >= g.d.lines[g.said][0] and _quiet <= 0.0:
		var l: Array = g.d.lines[g.said]
		g.said += 1
		_quiet = l[3] + 0.3
		lv.hud.say(l[1].trim_suffix("_lame"), l[2], l[3], _by_name(l[1]))


## [the place so many metres along a way, which way it goes there]
func _along(way: Array, gone: float) -> Array:
	for i in range(1, way.size()):
		var a := Vector2(way[i - 1][0], way[i - 1][1])
		var b := Vector2(way[i][0], way[i][1])
		var n := a.distance_to(b)
		if gone <= n or i == way.size() - 1:
			return [a.lerp(b, clampf(gone / n, 0.0, 1.0)), (b - a).normalized()]
		gone -= n
	return []


## A thing that is held out lies in both hands.
func _hold() -> void:
	for p in _all:
		if not p.node or not p.d.has("holds"):
			continue
		var t := (p.node as SliceVanara).model.get_node_or_null("Held") as Node3D
		var sk: Skeleton3D = p.node.skel
		if t and sk:
			var l := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("DEF-hand.L")).origin
			var r := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("DEF-hand.R")).origin
			var f := (p.node as Node3D).global_basis.z.normalized()
			t.global_transform = Transform3D(Basis(Vector3.UP, p.node.global_rotation.y), (l + r) * 0.5 + f * 0.10 + Vector3(0, 0.035, 0))


# ------------------------------------------------------------------ the night goes by
func _sit_down() -> void:
	var h := lv.hero
	h.input_enabled = false
	h.mover.vel = Vector3.ZERO
	h.rotation.y = deg_to_rad(float(d.rest.get("yaw", h.rotation_degrees.y)))
	_act(h, ["Sit_Down"], 1.0)
	_rests = 0.0
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	_dark = ColorRect.new()
	_dark.color = Color(0, 0, 0, 0)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_dark)


func _night(dt: float) -> void:
	if d.rest.get("ends", false):
		return _stays(dt)
	var was := _rests
	_rests += dt
	var h := lv.hero
	if h.action == "" and _rests < 8.0:
		_act(h, ["Sit"], 1.0)
	_dark.color.a = smoothstep(4.5, 7.5, _rests) * (1.0 - smoothstep(9.5, 11.5, _rests))
	if was < 8.0 and _rests >= 8.0: # it is dark now
		finish()
		h.stop_action()
		lv.weather.show_now.call_deferred("morning", "clear")
	if was < 9.5 and _rests >= 9.5:
		if not (is_instance_valid(lv.played) and lv.played.on):
			h.input_enabled = true
	if _rests > 11.5:
		_dark.get_parent().queue_free()
		_dark = null


## He sits, and nothing hurries him; the button, and it grows dark.
func _stays(dt: float) -> void:
	if on:
		return
	_rests += dt
	var h := lv.hero
	if h.action == "":
		_act(h, ["Sit"], 1.0)
	if _up < 0.0:
		if _rests > 5.0:
			lv.tip = "[s_interact]  " + str(d.rest.get("up", "Go on"))
			if Input.is_action_just_pressed("s_interact"):
				_up = 0.0
		return
	_up += dt
	lv.hud.fade.color = Color(0, 0, 0, smoothstep(0.0, 2.2, _up))
	if _up > 2.4:
		finish()


## Where the goal's sign stands: the place to sit down.
func sign_at() -> Vector3:
	return lv.ground([d.rest.at[0], d.rest.at[1]]) + Vector3(0, 1.4, 0) if not d.rest.is_empty() else position


## People who stand about keep their place; he goes round them (level.gd).
func standing() -> Array:
	return _all.filter(func(p): return p.node and _busy.get("p") != p).map(func(p): return p.node)


func memory() -> Dictionary:
	return {"on": on, "met": range(_all.size()).filter(func(i): return _all[i].met), "heard": _chats.map(func(c): return c.i >= 0)}


func recall(m: Dictionary) -> void:
	super(m)
	for i in m.get("met", []):
		if int(i) < _all.size():
			_all[int(i)].met = true
	for i in mini(m.get("heard", []).size(), _chats.size()):
		if m.heard[i]:
			_chats[i].i = 999

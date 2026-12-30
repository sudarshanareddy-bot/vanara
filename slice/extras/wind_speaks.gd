extends SliceExtra
## Vayu speaks: no figure and no altar, only leaves that turn on the open ground, and a voice that begins at one ear and
## ends at the other. He may walk about while they talk; then he holds out his open hand, and the power (or its next step) is his.
##   when: [facts]. r: how near he must come. lines: [[who, words, seconds], ...]; "hand" alone in a line: here he opens it.
##   gives: true, the power itself is new. step: how far it has grown now. verb: what the hint says. "after": the last words.

const TURN := 0.55 ## the leaves go round him slowly
var _i := -1
var _t := 0.0
var _held := 0.0
var _open := false
var _mouth: Node3D
var _breath := 0.0
var _round := 0.0
var _said_who := ""


func first() -> Dictionary:
	return {"when": [], "r": 5.0, "lines": [], "gives": false, "step": 1, "verb": "Open your hand", "power": "vayu", "opens": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < d.r


func begin() -> void:
	_mouth = Node3D.new()
	_mouth.top_level = true
	add_child(_mouth)


func sign_at() -> Vector3:
	return lv.ground(d.at)


func tick(dt: float) -> void:
	if on:
		return
	var at := lv.ground(d.at)
	var h := lv.hero
	if not lv.story.holds(d.when) or lv.in_scene():
		return
	_breath -= dt
	_round += dt
	var near: bool = h.position.distance_to(at) < d.r + (3.0 if _i >= 0 else 0.0)
	_leaves(h.position if _i >= 0 else at, dt)
	if not near or not h.mover.grounded() and _i < 0:
		return
	# his voice goes round him, never from one place
	_mouth.global_position = h.position + Vector3(cos(_round * TURN * 2.0) * 1.3, 2.0, sin(_round * TURN * 2.0) * 1.3)
	_t -= dt
	if _i >= d.lines.size():
		if _t <= 0.0:
			finish()
		return
	if _i >= 0 and d.lines[_i][0] == "hand" and not _open:
		_hand(h, dt)
		return
	if _t > 0.0:
		return
	_i += 1
	if _i >= d.lines.size():
		_t = 0.8
		return
	var l: Array = d.lines[_i]
	if l[0] == "hand":
		return
	_t = float(l[2]) + 0.35
	var him: bool = l[0] == "vayu"
	lv.hud.say("Vayu" if him else "Angada", l[1], l[2], _mouth if him else h)
	if him:
		lv.audio.play_at("swing0", _mouth.global_position, -6.0, 0.45)


func _hand(h: SliceHero, dt: float) -> void:
	lv.tip = "Hold [s_interact]  " + d.verb
	if Input.is_action_pressed("s_interact") and h.input_enabled:
		_held += dt
		lv.hud.hold(_held / 1.4)
		_breath -= dt * 3.0
		if _held >= 1.4:
			lv.hud.hold(0.0)
			_open = true
			_t = 0.6
			_give(h)
	elif _held > 0.0:
		_held = 0.0
		lv.hud.hold(0.0)


func _give(h: SliceHero) -> void:
	h.play_action("Spell_Simple_Shoot" if h.anim.has_animation("Spell_Simple_Shoot") else "Interact", 0.8)
	if d.gives:
		lv.gifts.grant("vayu")
	lv.gifts.grow("vayu", int(d.step))
	lv.weather.gust = 3.2
	lv.audio.play_at("swing2", h.position, 2.0, 0.35)
	SliceBits.of(lv).wave(h.position + Vector3(0, 0.15, 0), 5.0, Color(0.85, 1.0, 0.94, 0.7), 0.9)
	for i in 5:
		SliceBits.of(lv).throw("leaf", 16, h.position + Vector3(0, 0.3 + i * 0.4, 0), {"ring": 0.8 + i * 0.25, "dir": Vector3.UP, "spread": 70.0, "speed": [2.0, 5.0], "out": [1.0, 3.0], "fall": 1.2, "drag": 1.0, "life": [1.6, 3.0], "size": [0.09, 0.17], "colours": GREENS})


const GREENS: Array[Color] = [Color("7fae4a"), Color("b9c25a"), Color("d9b24c"), Color("5f9443")]


## Leaves stand up from the ground and go round, closer the further the talk has come.
func _leaves(p: Vector3, _dt: float) -> void:
	if _breath > 0.0:
		return
	_breath = 0.09
	var r := lerpf(2.6, 1.2, clampf(float(maxi(_i, 0)) / maxf(1.0, d.lines.size()), 0.0, 1.0))
	var a := _round * 2.4
	for k in 2:
		var q := p + Vector3(cos(a + k * PI) * r, 0.0, sin(a + k * PI) * r)
		q.y = lv.world.floor_at(q + Vector3(0, 1.2, 0), 1.6, true).y + 0.25
		var go := Vector3(-sin(a + k * PI), 0.35, cos(a + k * PI))
		SliceBits.of(lv).throw("leaf", 2, q, {"dir": go, "spread": 12.0, "speed": [2.4, 3.6], "round": 0.25, "fall": 0.3, "drag": 0.7, "life": [0.9, 1.6], "size": [0.07, 0.14], "colours": GREENS})


func again() -> void:
	if not on:
		_i = -1
		_held = 0.0
		_open = false


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		if d.gives:
			lv.gifts.grant("vayu", false)
		lv.gifts.grow("vayu", int(d.step))

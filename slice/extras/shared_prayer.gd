extends SliceExtra
## The shared prayer before the bridge (ours; Reddy's wish): on the third evening Angada sits down in the sand behind Rama and folds
## his hands. His companions sit down beside him one after the other, then the whole beach. He keeps the button down; if he lets go
## nothing is lost, they wait for him. Rama does not move. Nothing is said until it is over.
## "at": his place; "faces" degrees; "when" facts; "friends" [[id, dx, dz], ...]; "host" [[x, z], ...]; "secs".

var _k := 0.0
var _down := 0.0
var _crowd: Array = [] ## {v, k: from when he sits, base}
var _built := false
var _bell := 0


func first() -> Dictionary:
	return {"when": [], "friends": [], "host": [], "secs": 15.0, "faces": 0.0}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 5.0


func sign_at() -> Vector3:
	return lv.ground(d.at) + Vector3(0, 1.4, 0)


func _build() -> void:
	_built = true
	global_transform = Transform3D.IDENTITY
	var people := SliceStory.read("people")
	for i in d.friends.size():
		var f: Array = d.friends[i]
		var p: Dictionary = people.get("laghu" if f[0] == "laghu_lame" else f[0], {})
		_add(f[0], p.get("look", "runner"), Color(p.tint) if p.get("tint") else Color.WHITE, [d.at[0] + f[1], d.at[1] + f[2]], 0.10 + 0.45 * i / d.friends.size())
	for i in d.host.size():
		var tint_: String = ["b89060", "c8a878", "a87850", "d0b890"][i % 4]
		_add(PolyGame.of_crowd("runner", tint_, i), "runner", Color(tint_), d.host[i], 0.55 + 0.37 * i / d.host.size())


func _add(who: String, look: String, tint_: Color, p: Array, k: float) -> void:
	var v := SliceVanara.new()
	v.set_meta("who", who)
	add_child(v)
	v.setup(look, tint_)
	v._now_and_then = INF
	v.position = lv.ground(p)
	v.rotation.y = deg_to_rad(d.faces)
	v.play_clip("Idle", 0.0)
	v.anim.seek(fmod(k * 37.0, 5.0), true)
	_crowd.append({"v": v, "k": k, "sat": false})


func tick(dt: float) -> void:
	if on or not lv.story.holds(d.when):
		return
	if not _built:
		_build()
	var h := lv.hero
	var g := lv.ground(d.at)
	var still: bool = h.input_enabled and h.mover.grounded() and h._stick().length() < 0.3
	if not lv.guide.spot(g, 1.5, "Sit down here", true):
		_rise(h)
		return
	lv.guide.hold("s_interact", "Fold your hands and pray", _k)
	if Input.is_action_pressed("s_interact") and still:
		if _down <= 0.0:
			lv.call_off()
			h._hands_free(true)
			h.play_action("Knees_Pray", 1.0, 0.5)
		_down += dt
		h.action_left = 1.0
		h.turn_towards(Vector3(sin(deg_to_rad(d.faces)), 0, cos(deg_to_rad(d.faces))), dt, 5.0)
		_k = minf(_k + dt / float(d.secs), 1.0)
	else:
		_rise(h)
	for q in _crowd:
		if not q.sat and _k >= q.k:
			q.sat = true
			q.v.play_clip("Sit_Down" if q.v.anim.has_animation("Sit_Down") else "Knees_Pray", 0.4)
	if _k * 4.0 > _bell + 1:
		_bell += 1
		lv.audio.play("bell", -20.0, 0.0)
	if _k >= 1.0:
		_rise(h)
		finish()


func _rise(h: SliceHero) -> void:
	if _down > 0.0:
		_down = 0.0
		h.stop_action()
		h._hands_free(false)


func recall(m: Dictionary) -> void:
	super(m)
	_k = 0.0
	_bell = 0
	_down = 0.0
	for q in _crowd:
		q.v.queue_free()
	_crowd.clear()
	_built = false

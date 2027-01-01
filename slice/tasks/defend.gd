class_name SliceDefend
extends SliceTask
## The task "defend": keep a thing whole while waves of rakshasas come for it.
## It begins when he is ready (E at the thing). what: "lamp" (a tall brass
## lamp), "campfire", "banner" (Rama's standard: it lies on the ground until he
## plants it), "hut" (nothing is built: put a hut there) or "stone".
## waves: [[[kind, x, z], ...], ...]. The next one comes when the last is
## beaten, or after `every` seconds. If the thing breaks, he may begin again.

var ward: SliceWard
var _wave := -1 ## -1 not begun
var _wave_t := 0.0
var _all: Array = []
var _warned := 1.0
var _again := false ## he fell while it went on


func first() -> Dictionary:
	return {"goal": "Defend the lamp", "at": [0, 0], "what": "lamp", "name": "The lamp", "hp": 260.0, "waves": [], "every": 28.0,
		"begin": "Light the lamp", "lost": "The lamp has gone out. Light it again when you are ready"}


func build() -> void:
	super()
	ward = SliceWard.new().setup(d.hp, 0.9)
	add_child(ward)
	ward.position = _at(d.at)
	ward.struck.connect(_on_struck)
	ward.fell.connect(_lost)
	if d.what == "lamp":
		_lamp()
	elif d.what == "stone":
		ward.add_child(SliceProps.make("rock"))
	elif d.what == "campfire":
		ward.add_child(SliceProps.make("campfire"))
		_flame = SliceFx.fire(1.5, true)
		_flame.position.y = 0.35
		_flame.visible = false
		ward.add_child(_flame)
	elif d.what == "banner":
		_banner = SliceBanner.make("rama", 1.35)
		ward.add_child(_banner)
		for i in 7: # the stones that hold it
			var s := MeshInstance3D.new()
			s.mesh = SliceBoulders.models()[i % 3]
			s.scale = Vector3.ONE * (0.2 + 0.05 * sin(i * 2.7))
			s.position = Vector3(cos(TAU * i / 7.0) * 0.3, 0.02, sin(TAU * i / 7.0) * 0.3)
			s.rotation.y = i * 1.7
			s.material_override = _mat(SliceProps.STONE.darkened(0.25), 0.95)
			ward.add_child(s)
		_raise(false, 0.0)
	if d.what != "hut":
		var y := ward.position.y
		lv.world.add_box(Vector2(ward.position.x, ward.position.z), Vector2(0.5, 0.5), 0.0, y - 0.3, y + 1.9)


var _flame: Node3D
var _banner: SliceBanner


## The standard goes up, or falls.
func _raise(up: bool, secs := 0.45) -> void:
	if _banner == null:
		return
	var to := Vector3(0, 0.5, 0) if up else Vector3(0, 0.5, -1.45)
	if secs <= 0.0:
		_banner.rotation = to
		return
	var t := create_tween()
	t.tween_property(_banner, "rotation", to, secs).set_trans(Tween.TRANS_BACK if up else Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_callback(func():
		SliceFx.burst(lv, ward.position + Vector3(0, 0.2, 0), "dust", Vector3.UP, 1.0)
		lv.kick(0.25)).set_delay(secs * 0.4)


## A tall oil lamp of brass on a stepped foot, five wicks round its bowl.
func _lamp() -> void:
	var brass := _mat(Color(0.86, 0.58, 0.2), 0.32)
	brass.metallic = 0.75
	for q in [[0.55, 0.62, 0.14, 0.07], [0.36, 0.48, 0.12, 0.2], [0.07, 0.11, 1.15, 0.8], [0.16, 0.1, 0.12, 0.95], [0.46, 0.14, 0.16, 1.46], [0.03, 0.12, 0.3, 1.68]]:
		var m := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = q[0]
		c.bottom_radius = q[1]
		c.height = q[2]
		m.mesh = c
		m.material_override = brass
		m.position.y = q[3]
		ward.add_child(m)
	_flame = Node3D.new()
	_flame.position.y = 1.56
	_flame.visible = false
	ward.add_child(_flame)
	for i in 5:
		var f := SliceFx.fire(0.16, i == 0)
		f.position = Vector3(cos(TAU * i / 5.0), 0, sin(TAU * i / 5.0)) * 0.38
		_flame.add_child(f)


func goals() -> Array:
	return [] if done or waits() else [ward.position]


func on() -> bool:
	return _wave >= 0


func tick(dt: float) -> bool:
	if done:
		return false
	var h := lv.hero
	var near := h.position.distance_to(ward.position)
	if not entered and near < 9.0:
		_enter()
	if not on():
		if _again and near < 14.0 and h.input_enabled and h.mover.grounded(): # he fell in the middle of it: it goes on by itself
			begin()
			return true
		if near < 2.6 and h.mover.grounded():
			lv.tip = "[s_interact]  " + d.begin
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				begin()
		if near > 16.0 and not d.main:
			return false
		lv.hud.objective(d.begin) # that is what has to be done now
		return true
	_wave_t -= dt
	var left := foes().size()
	if left == 0 and _wave_t > 2.0:
		_wave_t = 2.0 # a breath between waves
	if _wave_t <= 0.0:
		if _wave < d.waves.size():
			_next_wave()
		elif left == 0:
			_finish()
			return false
	lv.hud.objective("%s    Wave %d / %d    %s %d%%" % [d.goal, clampi(_wave, 1, d.waves.size()), d.waves.size(), d.name, ceili(100.0 * ward.hp / ward.max_hp)])
	return true


func begin() -> void:
	_again = false
	ward.mend()
	_warned = 1.0
	_wave = 0
	_wave_t = 2.5
	if _flame:
		_flame.visible = true
	_raise(true)
	lv.audio.play("hit1" if _banner else "ignite", -4.0)
	lv.audio.play("wardrum", -8.0)
	lv.hud.toast("They have seen %s. Here they come!" % ("the banner" if _banner else "the light" if _flame else "you"))


func _next_wave() -> void:
	_all.append_array(_send_wave(d.waves[_wave], ward))
	_wave += 1
	_wave_t = d.every if _wave < d.waves.size() else 0.0
	lv.audio.play("wardrum", -6.0)


func _on_struck(share: float) -> void:
	lv.audio.play_at("hit%d" % (randi() % 3), ward.position + Vector3(0, 1, 0), -4.0, 0.7)
	SliceFx.burst(lv, ward.position + Vector3(0, 1.2, 0), "dust", Vector3.UP, 0.6)
	if share < 0.35 and _warned >= 0.35:
		lv.hud.toast("%s cannot take much more!" % d.name)
	_warned = share


func _lost() -> void:
	lv.hud.toast(d.lost)
	lv.audio.tone("death", -6.0, 0.6)
	_call_off()


func _call_off() -> void:
	_send_away(_all)
	_all.clear()
	_wave = -1
	_raise(false)
	if _flame:
		_flame.visible = false


func _finish() -> void:
	super()
	ward.mend()


func reset() -> void:
	super()
	if not done:
		_again = on() or _again
		_call_off()


func recall(s: Dictionary) -> void:
	super(s)
	if done:
		_raise(true, 0.0)
		if _flame:
			_flame.visible = true


func at_once() -> int:
	return 3

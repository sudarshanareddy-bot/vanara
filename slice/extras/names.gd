extends SliceExtra
## A stone near the water with the names of its builders scratched where nobody will ever look. There is room for one more.
## "at" [x, z], "yaw": which way its written side looks; "says": his words when he has written; "gives" as in find.gd.

const NAMES := ["नल", "नील", "लघु", "चपला", "जाम्बवान", "सुषेण", "गवाक्ष", "मैन्द", "द्विविद", "पनस", "गज", "केसरी"]
var _new: Label3D
var _k := -1.0


func first() -> Dictionary:
	return {"yaw": 180.0, "says": "", "gives": {}, "size": [3.0, 2.3, 1.7]}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 3.0


func begin() -> void:
	position = lv.ground(d.at)
	rotation.y = deg_to_rad(d.yaw)
	var s := SliceRealm.vec(d.size)
	var n := MeshInstance3D.new()
	n.mesh = SliceCauseway._block()
	n.scale = s
	n.material_override = SliceCauseway.stone(lv)
	n.position.y = s.y * 0.5 - 0.45
	n.set_meta("dressed", true)
	add_child(n)
	lv.world.add_box(Vector2(position.x, position.z), Vector2(s.x, s.z) * 0.48, rotation.y, position.y - 1.0, position.y + s.y - 0.45)
	for i in NAMES.size():
		_write(NAMES[i], Vector3((i % 3 - 1) * 0.76 + 0.07 * sin(i * 2.1), 1.36 - 0.29 * (i / 3) + 0.04 * sin(i * 3.3), s.z * 0.5 + 0.012), 0.10 * sin(i * 1.7), Color(0.80, 0.76, 0.68))
	_new = _write("वाली", Vector3(0.02, 0.22, s.z * 0.5 + 0.012), -0.03, Color(0.97, 0.94, 0.86))
	_new.visible = false


func _write(what: String, at: Vector3, lean: float, c: Color) -> Label3D:
	var l := Label3D.new()
	l.text = what
	l.font = load("res://slice/assets/fonts/Eczar.ttf")
	l.font_size = 64
	l.pixel_size = 0.0033
	l.outline_size = 0
	l.modulate = c
	l.shaded = true
	l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	l.position = at
	l.rotation.z = lean
	add_child(l)
	return l


func tick(dt: float) -> void:
	if _k >= 0.0:
		_k += dt
		if _k > 0.9 and not _new.visible:
			_new.visible = true
			lv.audio.play("bell", -10.0, 0.0)
			lv.hud.say("Angada", d.says, 7.0, lv.hero)
			if not d.gives.is_empty():
				lv.devotion.keep(d.gives)
			_k = -1.0
		elif fmod(_k, 0.3) < dt:
			SliceFx.burst(lv, _new.global_position, "dust", global_basis.z, 0.25)
	if on:
		return
	var to: Vector3 = global_position + global_basis.z * 1.6
	if lv.hero.position.distance_to(to) < 1.9 and lv.hero.mover.grounded():
		lv.tip = "[s_interact]  Write"
		if Input.is_action_just_pressed("s_interact"):
			finish()
			_k = 0.0


func recall(m: Dictionary) -> void:
	super(m)
	_new.visible = on
	_k = -1.0

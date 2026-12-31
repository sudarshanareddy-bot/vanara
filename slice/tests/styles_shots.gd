extends "res://slice/tests/fight_shots.gd"
## Films the learned moves (slice/styles) through the real buttons.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-styles scene=lights,whirl,shock,treelight,rain,vine,wave quick every=6 size=640x360


func _ready() -> void:
	lv = get_parent().level
	super()


func _three(far := 8.0) -> void:
	await _spot()
	var way := h.forward()
	for side in [0.0, 1.8, -1.8]:
		foe = _foe(h.position + way * far + way.cross(Vector3.UP) * side)
	foe = null


func _know(ids: Array) -> void:
	lv.styles.d = SliceStyles.SHAPE.duplicate(true)
	lv.styles.d.known = ids
	if not lv.devotion.has("shield"):
		lv.devotion.d.powers.append("shield")


func _lights() -> void:
	_know(["b_lights", "b_circle"])
	await _three()
	h.bhakti = 100.0
	await _press("s_shield")
	await _press("s_power", 40)
	await _wait(0.5)


func _whirl() -> void:
	_know(["v_whirl"])
	await _three(2.4)
	await _press("s_attack")
	await _press("s_heavy", 50)
	await _wait(0.4)


func _shock() -> void:
	_know(["v_shock"])
	await _three(7.0)
	await _press("s_heavy", 40)
	await _wait(0.9)


func _treelight() -> void:
	_know(["b_tree"])
	await _three(7.0)
	h.bhakti = 100.0
	await _press("s_shield")
	await _press("s_heavy", 40)
	await _wait(1.0)


func _rain() -> void:
	lv.devotion.shield.lower()
	_know(["d_release", "d_rain"])
	await _three()
	SliceMoves.ORDER = ["gada", "spear", "sling", "bow"]
	h.equip("bow")
	await _wait(0.4)
	var ev := InputEventAction.new()
	ev.action = "s_heavy"
	ev.pressed = true
	Input.parse_input_event(ev)
	await _wait(1.6)
	await _press("s_attack")
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await _wait(1.8)


func _vine() -> void:
	_know(["d_vine"])
	await _three()
	h.equip("spear")
	await _wait(0.4)
	await _press("s_heavy")
	await _wait(1.5)


func _wave() -> void:
	_know(["b_gather"])
	await _three()
	h.bhakti = 60.0
	await _press("s_power")
	await _wait(1.0)

extends SliceExtra
## Laghu's hill (chapter 10, Rama and Ravana): he stands up there with two cloths on poles and watches over the field.
## Once so few foes of the step `fight` are left (`few`), the hill burns: smoke stands over it and the cloths cannot be seen.
## "gone": facts from which on he is no longer there himself.

var _cloths: Array[Node3D] = []
var _boy: SliceVanara
var _smoke: Array[Node3D] = []
var _t := 0.0


func first() -> Dictionary:
	return {"fight": "", "few": 7, "gone": [], "says": "Smoke over Laghu's hill. You cannot see his cloths any more", "over": []}


func begin() -> void:
	for i in 2:
		var b := SliceBanner.make("rama", 1.15)
		add_child(b)
		b.global_position = _ground(Vector3(d.at[0] + (i * 2 - 1) * 2.2, 0, d.at[1] + 0.6))
		_cloths.append(b)
	_boy = SliceVanara.new()
	_boy.set_meta("who", "laghu_lame")
	add_child(_boy)
	_boy.setup("chapala")
	_boy.global_position = _ground(Vector3(d.at[0], 0, d.at[1]))
	_boy.play_clip("Idle")


func _ground(p: Vector3) -> Vector3:
	p.y = lv.height_at(p.x, p.z)
	return p


func tick(dt: float) -> void:
	_t += dt
	if _boy.visible:
		var to: Vector3 = lv.hero.position - _boy.global_position
		_boy.global_rotation.y = lerp_angle(_boy.global_rotation.y, atan2(to.x, to.z), minf(dt * 2.0, 1.0))
		if on or lv.story.holds(d.gone):
			_boy.visible = false
	if not on and d.fight != "":
		for m in lv.missions:
			if m.id == d.fight and m.entered and not m.done:
				var left := lv.demons.filter(func(e): return is_instance_valid(e) and not e.dead and e.group == m.id).size()
				if left > 0 and left <= int(d.few) and _t > 3.0 and m._came >= m.d.more.size():
					lv.hud.toast(d.says, true)
					finish()
			elif m.id == d.fight and m.done:
				finish()
	if on and _smoke.is_empty():
		_burn()


func _burn() -> void:
	for q in [[-3.4, 1.0, 1.5], [0.4, -1.8, 1.9], [3.6, 1.8, 1.4]]:
		var f := SliceFx.fire(q[2], q[0] == 0.4)
		add_child(f)
		f.global_position = _ground(Vector3(d.at[0] + q[0], 0, d.at[1] + q[1]))
		_smoke.append(f)
	var pm := ParticleProcessMaterial.new() # one broad column over the hill, seen from the gate
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(4.0, 0.4, 3.0)
	pm.direction = Vector3(0.25, 1, 0)
	pm.spread = 14.0
	pm.initial_velocity_min = 1.6
	pm.initial_velocity_max = 2.8
	pm.gravity = Vector3(0.25, 0.2, 0)
	pm.scale_min = 0.7
	pm.scale_max = 1.5
	pm.color = Color(0.13, 0.115, 0.11, 0.75)
	var s := SliceFx.particles(46, 7.0, 4.2, SliceFx.billboard_mat(SliceFx.smoke_tex(), false), pm)
	add_child(s)
	s.global_position = _ground(Vector3(d.at[0], 0, d.at[1])) + Vector3(0, 1.2, 0)
	_smoke.append(s)
	for c in _cloths:
		c.visible = false

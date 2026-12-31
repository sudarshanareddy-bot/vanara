extends SliceExtra
## Hanuman runs over the roofs of Lanka with his tail on fire (The Waiting Fires). Where he sets foot on one of Ravana's
## own roofs, his tail lights it; from the houses where people call for help he turns away, or he is put back.
##   "roofs": id of the extra "roofs" (slice/extras/roofs.gd) whose roofs these are
##   "burns": [ids]: armouries, watch towers, boat sheds; all of them alight: on      "spares": [ids]: people live there
##   "after": the step from which on his tail burns
const HELP := ["Help! We have children up here!", "Please, not our house!", "Somebody! We can't get down!"]

var alight := {}
var _roofs: SliceRoofs
var _tail: Node3D
var _light: OmniLight3D
var _back := -1.0
var _last := "" ## the roof he stood on before
var _told := -99.0
var _called := {}
var _glow: Array = []


func first() -> Dictionary:
	return {"roofs": "roofs", "burns": [], "spares": [], "after": ""}


func begin() -> void:
	for x in lv.extras:
		if x is SliceRoofs and x.id == d.roofs:
			_roofs = x
	_tail = Node3D.new()
	add_child(_tail)
	_tail.top_level = true
	_tail.add_child(SliceFx.fire(0.34, false))
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.56, 0.2)
	_light.light_energy = 2.6
	_light.omni_range = 9.0
	_tail.add_child(_light)
	_tail.visible = false
	for id_: String in d.burns: # Ravana's red banner on a pole: this one is his
		_banner(_roofs.tops[id_], _half(id_))
	for id_: String in d.spares:
		_people(_roofs.tops[id_])


func _half(id_: String) -> Array:
	for r: Dictionary in _roofs.d.roofs:
		if r.id == id_:
			return r.half
	return [4, 4]


func _banner(top: Vector3, half: Array) -> void:
	for s in [-1.0, 1.0]:
		var at := top + Vector3(s * (float(half[0]) - 0.7), 0, float(half[1]) - 0.7)
		SliceTask._rod(at, at + Vector3(0, 3.6, 0), 0.05, SliceArsenal._mat(Color(0.75, 0.55, 0.2), 0.4, 0.8), self)
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.75, 2.1)
		q.subdivide_depth = 6
		m.mesh = q
		var mat := SliceArsenal._mat(Color(0.50, 0.035, 0.03), 0.8)
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.material_override = mat
		m.position = at + Vector3(-s * 0.42, 2.45, 0)
		m.set_meta("hangs", true)
		add_child(m)


## A family on the roof with a lamp: he sees them from far away.
func _people(top: Vector3) -> void:
	for q: Array in [["woman1", "lady", Vector3(-0.8, 0, 0.6)], ["citizen1", "prince", Vector3(0.9, 0, 0.4)]]:
		var f := SliceVanara.new()
		add_child(f)
		f.set_meta("who", q[0])
		f.setup(q[1], Color.WHITE)
		f.position = top + q[2]
		f.rotation.y = PI
		f.play_clip("Wave" if q[0] == "woman1" else "Startle", 0.0)
		f._now_and_then = INF
		f.set_meta("folk", true)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.75, 0.45)
	l.light_energy = 2.2
	l.omni_range = 7.0
	l.position = top + Vector3(0, 1.6, -0.6)
	add_child(l)


func burning() -> bool:
	return d.after == "" or lv.story.holds(["done:" + d.after])


## Where his tail ends.
static func _end(h: SliceActor) -> Vector3:
	var sk := h.skel
	var last := -1
	for i in sk.get_bone_count():
		if sk.get_bone_name(i).begins_with("tail"):
			last = i
	return sk.global_transform * sk.get_bone_global_pose(last).origin if last >= 0 else h.global_position + h.basis * Vector3(0, 1.2, -0.9)


func tick(dt: float) -> void:
	var h := lv.hero
	_tail.visible = burning() and h.visible
	if not _tail.visible:
		return
	var t := Time.get_ticks_msec() * 0.001
	_tail.global_position = _end(h) + Vector3(0, 0.02, 0)
	_light.light_energy = 2.6 + 0.5 * sin(t * 13.0) * sin(t * 7.0)
	if _back >= 0.0:
		_back += dt
		if _back > 0.7:
			_back = -1.0
			var to: Vector3 = _roofs.tops.get(_last, _roofs.tops.values()[0])
			h.mover.place(to)
			h.position = to
			h.vel = Vector3.ZERO
			_roofs._safe = to
			lv.snap_camera()
			lv.hud.fade_to(0.0, 0.4)
		return
	for id_: String in d.spares:
		if not _called.has(id_) and h.position.distance_to(_roofs.tops[id_]) < 20.0:
			_called[id_] = true
			if lv.elapsed - _told > 7.0:
				_told = lv.elapsed
				lv.hud.say("From a roof", HELP[_called.size() % HELP.size()], 3.5)
	if _last == "": # he begins on the first roof
		_last = _roofs.tops.keys()[0]
		if h.position.y < _roofs.tops[_last].y - 1.0:
			_back = 0.6
			return
	if h.mover.grounded():
		var on_ := _roofs.roof_at(h.position)
		if on_ in d.spares:
			_back = 0.0
			lv.hud.fade_to(1.0, 0.6)
			lv.hud.say("Hanuman", "Not this house. There are people in it.", 3.5)
		elif on_ != "":
			_last = on_
			if on_ in d.burns and not alight.has(on_):
				_burn(on_)
	for g in _glow:
		g[0].light_energy = move_toward(g[0].light_energy, g[1], dt * 3.0) + sin(t * 9.0 + g[1]) * 0.04


func _burn(id_: String) -> void:
	alight[id_] = true
	var top: Vector3 = _roofs.tops[id_]
	var half := _half(id_)
	# along the far edges and the sides, so that he can still run across
	for q in [[-0.86, 0.82, 1.5], [0.86, 0.82, 1.3], [-0.9, -0.2, 1.0], [0.9, 0.1, 1.15]]:
		var f := SliceFx.fire(q[2], false)
		f.position = top + Vector3(q[0] * half[0], 0, q[1] * half[1])
		add_child(f)
	for s in 3: # and out of the windows below
		var f := SliceFx.fire(0.9, false)
		f.position = top + Vector3((s - 1) * half[0] * 0.6, -3.4, -float(half[1]) - 0.35)
		add_child(f)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.45, 0.14)
	l.light_energy = 0.0
	l.omni_range = 24.0
	l.position = top + Vector3(0, 3.0, 0)
	add_child(l)
	_glow.append([l, 5.0])
	SliceBits.of(lv).throw("puff", 6, top + Vector3(0, 0.5, 0), {})
	if d.burns.all(func(q): return alight.has(q)):
		on = true


func again() -> void:
	_back = -1.0


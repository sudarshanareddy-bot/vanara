class_name SliceSoles
extends SliceLimbs
## Sets both soles on what is drawn under them, whatever clip plays: one foot
## higher than the other on stairs, slopes and stones, the hips as low as the
## lower foot asks for, the foot turned with the ground. Only the picture
## changes; where he stands for the game stays as it is.

const STEP := 0.36 ## higher than this is not stepped on by just standing there
const MOST := 0.3 ## how far one foot may be from the other (of a man's size)

var who: SliceActor
var drawn: SliceDrawn
var _off := [0.0, 0.0] ## metres each foot is moved up
var _tip := [0.0, 0.0] ## radians each foot is turned up at the toes
var _w := 0.0
var _on := false
var _n := 0
var _y := [0.0, 0.0] ## where each foot is wanted: looked up in every other picture, followed in each
var _t := [0.0, 0.0]


static func give(a: SliceActor, d: SliceDrawn) -> void:
	if a.skel.find_bone("DEF-foot.L") < 0 or a.skel.find_bone("DEF-toe.L") < 0:
		return
	var s := SliceSoles.new()
	s.name = "Soles"
	s.who = a
	s.drawn = d
	a.skel.add_child(s)
	var last := a.skel.get_node_or_null("Limbs") # hands and feet that hold something come after it
	if last:
		a.skel.move_child(s, last.get_index())


## Where a sole touches the ground it is dark: two soft marks that come and go with the feet.
var _marks: Array[MeshInstance3D] = []
static var _mark: PlaneMesh


func _press() -> void:
	var near := who.is_visible_in_tree() and not who.dead and who.global_position.distance_to(drawn.lv.hero.global_position) < 24.0
	if _marks.is_empty():
		if not near:
			return
		if _mark == null:
			_mark = PlaneMesh.new()
			var skin := ShaderMaterial.new()
			skin.shader = load("res://slice/sole_mark.gdshader")
			_mark.material = skin
			_mark.size = Vector2(0.34, 0.54)
		for i in 2:
			var m := MeshInstance3D.new()
			m.mesh = _mark
			m.top_level = true
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.set_meta("dressed", true)
			who.add_child(m)
			_marks.append(m)
	var sk := get_skeleton()
	var out := sk.global_transform
	var size := out.basis.y.length()
	for i in 2:
		var m := _marks[i]
		m.visible = near
		if not near:
			continue
		var s_: String = ["L", "R"][i]
		var ankle := out * sk.get_bone_global_pose(sk.find_bone("DEF-foot." + s_)).origin
		var toe := out * sk.get_bone_global_pose(sk.find_bone("DEF-toe." + s_)).origin
		var way := (toe - ankle) * Vector3(1, 0, 1)
		var mid := ankle.lerp(toe, 0.75)
		var y := drawn.top(mid.x, mid.z, who.global_position.y)
		var high := minf(ankle.y - 0.085 * size, toe.y - 0.02 * size) - y
		var much := 0.0 if y == INF or way.length() < 0.02 else 1.0 - smoothstep(0.02, 0.16, high / size)
		m.visible = much > 0.02
		if not m.visible:
			continue
		var b := Basis.looking_at(way.normalized(), Vector3.UP) * Basis(Vector3.RIGHT, _tip[i] * _w)
		m.global_transform = Transform3D(b.scaled_local(Vector3.ONE * size), Vector3(mid.x, y + 0.01, mid.z))
		m.set_instance_shader_parameter("press", much)


func _process_modification_with_delta(dt: float) -> void:
	if get_skeleton() == null or not is_instance_valid(who) or not who.is_inside_tree() or not is_instance_valid(drawn):
		return
	_set_down(dt)
	_press()


func _set_down(dt: float) -> void:
	var sk := get_skeleton()
	if sk == null or not is_instance_valid(who) or not who.is_inside_tree() or not is_instance_valid(drawn):
		return
	var lv := drawn.lv
	var o := who.global_position
	_n += 1
	if _n % 3 == 1:
		var f := lv.world.floor_at(o, 0.1)
		_on = not who.dead and f.limb == null and absf(f.y - o.y) < 0.08 and o.distance_to(lv.hero.global_position) < SliceDrawn.FAR
	if SliceTrialAngada.clean and who is SliceHero and SliceTrialAngada.LIES.any(func(x: String) -> bool: return String(who._clip).begins_with(x)):
		_on = false # he rolls, sits, hangs: his soles are not what carries him
		_n = 0
	_w = move_toward(_w, 1.0 if _on else 0.0, dt * 7.0)
	if _w <= 0.0:
		_off = [0.0, 0.0]
		_tip = [0.0, 0.0]
		return
	var out := sk.global_transform
	var into := out.affine_inverse()
	var size := out.basis.y.length()
	var up := (into.basis * Vector3.UP).normalized()
	var was: Array[Vector3] = []
	var sides := ["L", "R"]
	for i in 2:
		var ankle := out * sk.get_bone_global_pose(sk.find_bone("DEF-foot." + sides[i])).origin
		was.append(ankle)
		if (_n + i) % 2 == 0 and not who is SliceHero:
			_off[i] = lerpf(_off[i], _y[i], 1.0 - exp(-dt * 16.0))
			_tip[i] = lerpf(_tip[i], _t[i], 1.0 - exp(-dt * 14.0))
			continue
		var toe := out * sk.get_bone_global_pose(sk.find_bone("DEF-toe." + sides[i])).origin
		var y := 0.0
		var tip := 0.0
		var h := drawn.top(ankle.x, ankle.z, o.y)
		var t := drawn.top(toe.x, toe.z, o.y)
		if h != INF or t != INF:
			if h == INF:
				h = t
			if t == INF:
				t = h
			y = (h + t) * 0.5 - o.y
			var long := Vector2(toe.x - ankle.x, toe.z - ankle.z).length()
			var low := 1.0 - clampf((ankle.y - o.y) / size - 0.12, 0.0, 0.2) * 5.0 # a foot in the air is not turned
			tip = clampf(atan2(t - h, maxf(long, 0.05)), -0.6, 0.6) * low
			if absf(t - h) > 0.25: # over an edge: the sole stays level on the higher side
				y = maxf(h, t) - o.y
				tip = 0.0
		if y > STEP * size: # an altar or a wall beside him is no step: that foot stays on his own ground
			y = 0.0
			tip = 0.0
		_y[i] = y
		_t[i] = tip
		_off[i] = lerpf(_off[i], y, 1.0 - exp(-dt * 16.0))
		_tip[i] = lerpf(_tip[i], tip, 1.0 - exp(-dt * 14.0))
	var hips: float = maxf(minf(_off[0], _off[1]), maxf(_off[0], _off[1]) - MOST * size)
	var clip := String(who._clip).trim_prefix("Arms_")
	if clip.begins_with("Bench") or clip.begins_with("Sit"): # the seat carries him, not his feet: at an edge they hang, and he does not sink after them
		hips = 0.0 if clip.begins_with("Bench") else clampf(drawn.top(o.x, o.z, o.y) - o.y if drawn.top(o.x, o.z, o.y) != INF else 0.0, -0.3, 0.3)
		for i in 2:
			_off[i] = clampf(_off[i], hips - 0.12, hips + 0.3)
	if absf(_off[0]) + absf(_off[1]) + absf(_tip[0]) + absf(_tip[1]) < 0.02:
		return
	var b := sk.find_bone("DEF-hips")
	var g := sk.get_bone_global_pose(b)
	g.origin = into * (out * g.origin + Vector3.UP * hips * _w)
	sk.set_bone_global_pose(b, g)
	for i in 2:
		var lift: float = (_off[i] if clip.begins_with("Bench") or clip.begins_with("Sit") else maxf(_off[i], hips)) * _w
		_reach(sk, CHAINS["foot." + sides[i]], into * (was[i] + Vector3.UP * lift), 1.0, Vector3.ZERO, true, up)
		if absf(_tip[i]) > 0.01:
			var f := sk.find_bone("DEF-foot." + sides[i])
			var toe := out * sk.get_bone_global_pose(sk.find_bone("DEF-toe." + sides[i])).origin
			var way := (toe - was[i] - Vector3.UP * lift) * Vector3(1, 0, 1)
			if way.length() > 0.02:
				_turn(sk, f, Quaternion((into.basis * way.normalized().cross(Vector3.UP)).normalized(), _tip[i] * _w))

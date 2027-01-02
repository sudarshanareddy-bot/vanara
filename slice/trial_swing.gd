class_name SliceTrialSwing
extends SkeletonModifier3D
## Hair, beard, knot, beads and tassels of the new Angada hang, trail behind him and move in the same wind as
## the plants (the sums of wind.gdshaderinc), and never turn further than his limits file allows.

const WAY := Vector2(0.80, 0.60) ## wind.gdshaderinc WIND_WAY
## degrees: [away from the body, towards it, sideways], stiffness, drag
const KINDS := {"swing_hair": [25.0, 4.0, 22.0, 60.0, 6.0], "swing_beard": [10.0, 3.0, 10.0, 110.0, 10.0], "swing_knot": [8.0, 8.0, 8.0, 160.0, 12.0],
	"swing_neck": [20.0, 0.0, 6.0, 110.0, 11.0], "swing_tassel": [40.0, 0.0, 20.0, 60.0, 6.0]}

static var most := {} ## kind: the largest turn so far, in degrees
var _bones := [] # {i, along (rest, own axes), out, side, kind, k, at, v}
var _t := 0.0
var _was := Vector3.INF
var _vel := Vector3.ZERO


static func give(sk: Skeleton3D) -> void:
	var m := SliceTrialSwing.new()
	m.name = "Swing"
	var head := sk.get_bone_global_rest(sk.find_bone("DEF-head")).origin
	for i in sk.get_bone_count():
		var n := String(sk.get_bone_name(i))
		if not n.begins_with("swing_"):
			continue
		var next := sk.find_bone(n.left(-2) + "%02d" % (int(n.right(2)) + 1))
		var here := sk.get_bone_global_rest(i).origin
		var along := Vector3.UP if n.begins_with("swing_knot") else Vector3.DOWN
		if next >= 0:
			along = (sk.get_bone_global_rest(next).origin - here).normalized()
		elif not n.ends_with(".01"):
			along = (here - sk.get_bone_global_rest(sk.get_bone_parent(i)).origin).normalized()
		var out := (here - head) * Vector3(1, 0, 1)
		out = (out - along * out.dot(along)).normalized() if out.length() > 0.01 else Vector3.BACK
		m._bones.append({"i": i, "along": along, "out": out, "side": along.cross(out).normalized(), "kind": n.left(n.find("_", 6)), "k": int(n.right(2)), "at": Vector2.ZERO, "v": Vector2.ZERO})
	sk.add_child(m)


func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton()
	_t += dt
	var here := sk.global_position
	if _was != Vector3.INF and dt > 0.0:
		_vel = _vel.lerp(((here - _was) / dt).limit_length(14.0), clampf(dt * 12.0, 0.0, 1.0))
	_was = here
	var lv: Node = sk.get_meta("level") if sk.has_meta("level") else null
	var force: float = 0.5 + 0.5 * (lv.weather.now.wind + lv.weather.gust if lv else 1.0)
	var gust := _gust(Vector2(here.x, here.z))
	for b in _bones:
		var kind: Array = KINDS[b.kind]
		var up := sk.get_bone_global_pose(sk.get_bone_parent(b.i))
		# the parent's place now, in the world, turned from how it stood at rest
		var now := (sk.global_transform.basis.orthonormalized() * up.basis.orthonormalized() * sk.get_bone_global_rest(sk.get_bone_parent(b.i)).basis.orthonormalized().inverse())
		var flutter := sin(_t * 5.3 + b.i * 1.7 + b.k) * 0.35 + sin(_t * 2.1 + b.i) * 0.35
		var air := Vector3(WAY.x, 0, WAY.y) * (0.35 + 1.5 * gust + 0.5 * flutter * (0.4 + gust)) * force - _vel * 0.28
		air += Vector3(-WAY.y, 0, WAY.x) * flutter * 0.35 * force
		var pull := air + (Vector3.DOWN * 2.2 if b.kind != "swing_knot" else Vector3.ZERO)
		var own := now.inverse() * pull # only what goes across the lock turns it
		var want := Vector2(own.dot(b.out), own.dot(b.side)) * 0.16
		if b.kind != "swing_knot": # hanging straight down with the head upright is how he was made
			var rest: Vector3 = Vector3.DOWN * 2.2
			want -= Vector2(rest.dot(b.out), rest.dot(b.side)) * 0.16
		var left := minf(dt, 0.1)
		while left > 0.0:
			var h := minf(left, 1.0 / 120.0)
			left -= h
			b.v += ((want - b.at) * float(kind[3]) - b.v * float(kind[4])) * h
			b.at += b.v * h
		var hard := Vector2(clampf(b.at.x, -deg_to_rad(kind[1]), deg_to_rad(kind[0])), clampf(b.at.y, -deg_to_rad(kind[2]), deg_to_rad(kind[2])))
		if hard != b.at:
			b.at = hard
			b.v *= 0.5
		var turn := Basis((b.along as Vector3).cross(b.out).normalized(), b.at.x) * Basis((b.along as Vector3).cross(b.side).normalized(), b.at.y)
		most[b.kind] = maxf(most.get(b.kind, 0.0), rad_to_deg(Vector2(b.at).length()))
		# turned in the axes of the whole body at rest, then carried to where the bone is now
		var above := sk.get_bone_global_rest(sk.get_bone_parent(b.i)).basis.orthonormalized()
		sk.set_bone_pose_rotation(b.i, (above.inverse() * turn * sk.get_bone_global_rest(b.i).basis.orthonormalized()).get_rotation_quaternion())


func _gust(p: Vector2) -> float: # gust_at() of wind.gdshaderinc
	var along := p.dot(WAY)
	var across := p.dot(Vector2(-WAY.y, WAY.x))
	var front := sin(along * 0.18 - _t * 1.25 + 1.4 * sin(across * 0.13 + _t * 0.21))
	return smoothstep(-0.35, 1.0, front) * (0.75 + 0.25 * sin(_t * 0.37 + across * 0.05))

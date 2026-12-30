class_name SliceRiverWay
extends RefCounted
## The first river of a level ("lines", "do": "river") as a road for a boat: s = metres down it from its first point,
## l = metres to the right of its middle. Whatever stands on, in or beside the river is placed by s and l.

var pts: PackedVector3Array ## x, z, half the width
var far := PackedFloat32Array() ## metres from the start to each of them

static var _last: SliceRiverWay
static var _of := 0


static func of(plan: SlicePlan) -> SliceRiverWay:
	for q in plan.d.lines:
		if q.get("do", "") == "river":
			var key := hash([q.way, q.wide])
			if _last == null or _of != key:
				_last = SliceRiverWay.new()
				_last.pts = SliceLines.curve(q)
				_last.far.append(0.0)
				for i in range(1, _last.pts.size()):
					_last.far.append(_last.far[-1] + Vector2(_last.pts[i].x - _last.pts[i - 1].x, _last.pts[i].y - _last.pts[i - 1].y).length())
				_of = key
			return _last
	return null


func long() -> float:
	return far[-1]


func _raw(s: float) -> Vector3:
	s = clampf(s, 0.0, far[-1])
	var i := clampi(far.bsearch(s) - 1, 0, pts.size() - 2)
	return pts[i].lerp(pts[i + 1], (s - far[i]) / maxf(far[i + 1] - far[i], 0.001))


func half(s: float) -> float:
	return _raw(s).z


## Which way the river goes there: a unit vector, evened out over ten metres.
func ahead(s: float) -> Vector3:
	var a := _raw(s - 6.0)
	var b := _raw(s + 6.0)
	return Vector3(b.x - a.x, 0, b.y - a.y).normalized()


func yaw(s: float) -> float:
	var a := ahead(s)
	return atan2(a.x, a.z)


func right(s: float) -> Vector3:
	return ahead(s).cross(Vector3.UP)


func at(s: float, l := 0.0, y := 0.0) -> Vector3:
	var m := _raw(s)
	return Vector3(m.x, y, m.y) + right(s) * l

extends SliceExtra
## A bridge that stands upright by its own counterweight. The rope of a wind wheel (`by`) draws it down, and it stays down
## for as long as the wheel turns. While somebody heavy is on it, it stays down too: nobody is ever thrown off.
## at: its hinge, to: where its other end comes to lie. It is "on" while one can walk over it.

const HALF := 1.5
var k := 0.0 ## 0 upright, 1 down
var load := 0 ## how many are on it (bears.gd says so)
var _a := Vector3.ZERO
var _b := Vector3.ZERO
var _deck: Node3D
var _box: SliceWorld.Box
var _wall: SliceWorld.Box
var _ropes: Array[Node3D] = []
var _was := 0.0


func first() -> Dictionary:
	return {"to": [0, 10], "by": ""}


func keeps_clear(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	return Geometry2D.get_closest_point_to_segment(p, Vector2(d.at[0], d.at[1]), Vector2(d.to[0], d.to[1])).distance_to(p) < 4.0


func begin() -> void:
	_a = lv.ground(d.at)
	_b = lv.ground(d.to)
	var flat := (_b - _a) * Vector3(1, 0, 1)
	var long := flat.length() + 1.2
	rotation.y = atan2(flat.x, flat.z)
	var s := SliceCarved.stone(lv)
	for x in [-1.0, 1.0]: # its two gate posts
		var post := Vector3(x * (HALF + 0.75), 0, -0.2)
		SliceCarved.put(self, SliceCarved.foot(0.62, 0.9), s, post)
		SliceCarved.put(self, SliceCarved.turned([[0.40, 0.9], [0.40, 2.2], [0.50, 2.3, 0.5], [0.50, 2.5, 0.5], [0.38, 2.6], [0.38, 3.7], [0.56, 3.9], [0.60, 4.1], [0.40, 4.2], [0.30, 4.45], [0.34, 4.55, 1.0], [0.12, 4.75, 1.0], [0.0, 5.0, 1.0]], 8), s, post)
		var c := Vector2(_a.x, _a.z) + Vector2(post.x, post.z).rotated(-rotation.y)
		lv.world.add_box(c, Vector2(0.55, 0.55), rotation.y, _a.y - 1.0, _a.y + 4.1)
	_deck = Node3D.new()
	add_child(_deck)
	var n := int(long / 0.62)
	for i in n: # planks, no two quite alike
		var luck := fposmod(sin(i * 12.9) * 43.7, 1.0)
		SliceCarved.put(_deck, SliceCarved.box(HALF * 2.0 + luck * 0.24, 0.13, 0.55), SliceCarved.wood(Color(0.50, 0.36, 0.24).lightened(luck * 0.12)), Vector3((luck - 0.5) * 0.12, 0, (i + 0.5) * long / n), Vector3(0, (luck - 0.5) * 0.05, 0))
	for x in [-1.1, 1.1]:
		SliceCarved.put(_deck, SliceCarved.box(0.22, 0.26, long), SliceCarved.wood(Color(0.38, 0.27, 0.18)), Vector3(x, -0.18, long * 0.5))
	for x in [-HALF, HALF]:
		SliceCarved.put(_deck, SliceCarved.turned([[0.0, -0.1], [0.12, 0.0], [0.14, 0.2], [0.0, 0.42]], 10), SliceCarved.bronze(), Vector3(x, 0.0, long - 0.3))
	_deck.set_meta("long", long)
	var mid := (_a + _b) * 0.5
	_box = lv.world.add_box(Vector2(mid.x, mid.z), Vector2(HALF, long * 0.5), rotation.y, -900.0, -899.0)
	_wall = lv.world.add_box(Vector2(_a.x, _a.z), Vector2(HALF, 0.25), rotation.y, _a.y, _a.y + long)
	for i in 2:
		_ropes.append(SliceCarved.rope(self, 0.045))
	_pose()


func _wheel() -> SliceExtra:
	for x in lv.extras:
		if x.id == d.by:
			return x
	return null


func _pose() -> void:
	var down := smoothstep(0.0, 1.0, k)
	var slope := atan2(_b.y - _a.y, Vector2(_b.x - _a.x, _b.z - _a.z).length())
	_deck.rotation.x = lerpf(deg_to_rad(-84.0), -slope, down)
	var long: float = _deck.get_meta("long")
	for i in 2:
		var x: float = [-HALF, HALF][i]
		SliceCarved.lay_rope(_ropes[i], global_transform * Vector3(x * 1.45, 3.9, -0.2), _deck.global_transform * Vector3(x, 0.1, long * 0.86))
	var lies := k > 0.93
	_box.y1 = minf(_a.y, _b.y) + 0.07 if lies else -899.0
	_box.y0 = _box.y1 - 0.4
	_wall.y1 = _a.y + (long * (1.0 - k) if k < 0.7 else -0.2)


## Is it safe to set foot on it now? Nobody starts when the wheel is about to stand still.
func open() -> bool:
	var w := _wheel()
	return k > 0.96 and w != null and (w._left > 2.2 or w.turn > 0.9)


func tick(dt: float) -> void:
	var w := _wheel()
	var h := lv.hero
	var on_it := false
	if _box.y1 > -800.0:
		var q := _box.local(h.position).abs()
		on_it = q.x < _box.h.x and q.y < _box.h.y and absf(h.position.y - _box.y1) < 0.5
	var want := 1.0 if w and w.on or load > 0 else 0.0
	_was = k
	k = move_toward(k, want, dt * (1.1 if want > 0.5 else 0.32))
	if on_it and k < 0.93 and _was >= 0.93: # it lifts him off gently, towards the nearer side
		var ahead := Vector3(sin(rotation.y), 0, cos(rotation.y))
		var far := (h.position - _a).dot(ahead) > _a.distance_to(_b) * 0.5
		h.mover.let_go() if h.mover.on_climb() else h.mover.shove(ahead * (5.5 if far else -5.5))
	if k >= 1.0 and _was < 1.0:
		lv.kick(0.2)
		lv.audio.play_at("slam", _b, -2.0, 0.8)
		SliceBits.of(lv).throw("puff", 14, _b + Vector3(0, 0.1, 0), {"dir": Vector3.UP, "spread": 80.0, "speed": [1.0, 3.0], "out": [0.8, 2.2], "drag": 2.2, "life": [0.6, 1.2], "size": [0.2, 0.5], "colours": SliceFx.earth_at(lv, _b)})
	on = k > 0.96
	_pose()


func recall(_m: Dictionary) -> void:
	on = false


func sign_at() -> Vector3:
	return (_a + _b) * 0.5 + Vector3(0, 2.0, 0)

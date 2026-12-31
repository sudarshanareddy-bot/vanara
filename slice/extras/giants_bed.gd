class_name SliceGiantsBed
extends SliceExtra
## The bed of the sleeping asura: the place of his fight, pressed into the ground by his own weight. It has his shape (trunk,
## head, two arms, two legs), "at": the middle of his trunk, his head towards +z. Two thirds through the fight the dead river
## under it breaks open and fills it, ankle deep: from then on the ground there is always soft (boss/asura.gd asks soft_at).
## Stands before the sleeper among the extras: it needs the land as it is without him.

const DEEP := 0.75
const PARTS := [[0, -4, 0, 7, 5.4], [0, 14, 0, 15, 3.0], [-5, 7, -12, 0, 2.0], [5, 7, 13, 10, 2.0], [-2.6, -7, -6, -16, 2.5], [2.6, -7, 5, -17, 2.5]] ## [x, z, x, z, half as wide]

var water := 0.0
var _pools: Array = []
var _looks := 0.0 ## seconds the picture has stayed on the fallen one


func first() -> Dictionary:
	return {"at": [0, 0]}


## Metres outside his outline, negative inside.
func off(x: float, z: float) -> float:
	var p := Vector2(x - float(d.at[0]), z - float(d.at[1]))
	var best := INF
	for q in PARTS:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(q[0], q[1]), Vector2(q[2], q[3]))) - float(q[4]))
	return best


func shape(w: SliceWorld) -> void:
	for j in w.deep + 1:
		for i in w.wide + 1:
			var o := off(w.x0 + i, w.z0 + j)
			if o < 4.0:
				w.heights[j * (w.wide + 1) + i] += 0.45 * smoothstep(-0.2, 1.2, o) * (1.0 - smoothstep(1.4, 3.8, o)) - DEEP * (1.0 - smoothstep(-1.6, 0.4, o))


func no_grass(x: float, z: float) -> bool:
	return off(x, z) < 1.0


func begin() -> void:
	var p := SliceWaterWork.pool(lv, lv.ground(d.at), 21.0, -DEEP - 0.3, -0.22)
	p.position = Vector3(d.at[0], -DEEP - 0.3, d.at[1])
	p.visible = false
	_pools.append(p)


## Here the ground stays soft by itself.
func soft_at(p: Vector3) -> bool:
	return water > 0.5 and off(p.x, p.z) < 0.6


func tick(dt: float) -> void:
	var on_: bool = is_instance_valid(lv.boss) and not lv.boss.dead and lv.stage == "boss" and lv.boss.stage >= 2
	if on_ and water == 0.0:
		lv.kick(0.7)
		lv.audio.play_at("slam", lv.ground(d.at), 0.0, 0.6)
		for q in PARTS:
			var at := lv.ground([float(d.at[0]) + q[2], float(d.at[1]) + q[3]])
			SliceFx.splash(lv, at + Vector3(0, 0.3, 0), 3.0)
			SliceLife.of(lv).wake(at, 5.0)
	if lv.in_scene() and "boss" in lv.camps_broken:
		_looks = 9.0
	elif "boss" in lv.camps_broken and _looks < 5.0: # he falls: seen from where the scene that follows begins
		_looks += dt
		lv.frame_shot(lv.ground(d.at) + Vector3(13.0, 4.2, -13.0), lv.ground(d.at) + Vector3(0, 2.4, 0), 46.0, 1.0, 99.0)
	water = move_toward(water, 1.0 if on_ else 0.0, dt * (0.35 if on_ else 0.4))
	for p: SliceWaterWork.Pool in _pools:
		p.visible = water > 0.02
		p.position.y = lerpf(p.low, p.high, smoothstep(0.0, 1.0, water))


func recall(m: Dictionary) -> void:
	super(m)
	_looks = 9.0


func report() -> String:
	return "water in his bed %.2f" % water

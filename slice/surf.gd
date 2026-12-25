class_name SliceSurf
extends Node
## The sea breaks on the rocks that stand in it ("stacks" in the level's file):
## now here, now there, where he is near enough to see it. The swell comes from -x.

const NEAR := 26.0

var lv: SliceLevel
var _wait := 0.0


func _init(level: SliceLevel) -> void:
	lv = level


func _process(dt: float) -> void:
	_wait -= dt
	if _wait > 0.0 or lv.hero == null:
		return
	_wait = randf_range(0.35, 0.9)
	var h := lv.hero.position
	var close: Array = lv.plan.d.stacks.filter(func(b): return Vector2(b[0] - h.x, b[1] - h.z).length() < NEAR)
	if close.is_empty():
		return
	var b: Array = close.pick_random()
	var a := PI + randf_range(-0.9, 0.9)
	var out := Vector2.from_angle(a)
	var r := float(b[2])
	while r < 7.0 and lv.world.height(b[0] + out.x * r, b[1] + out.y * r) > SliceCountry.WATER:
		r += 0.3
	SliceFx.splash(lv, Vector3(b[0] + out.x * r, SliceCountry.WATER + 0.05, b[1] + out.y * r), randf_range(0.7, 1.7))

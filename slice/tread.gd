class_name SliceTread
extends RefCounted
## What the ground does under someone's feet: dust on the trail, torn blades in
## the grass, mud by the water, rings and spray in it, and dark wet prints for a
## while after. A foot counts as set down when the bone itself comes down, so
## that it always fits the running clip.

const DRY_AFTER := 7.0 ## seconds until his feet are dry again

var level: SliceLevel
var sk: Skeleton3D
var size := 1.0 ## of the man: 1 is Angada
var wet := 0.0 ## 1: just out of the water
var depth := 0.0 ## how deep he stands in it, metres
var _foot := [-1, -1]
var _down := [true, true]
var _t := 0.0
var _drip := 0.0
var _was_deep := false


func setup(lv: SliceLevel, skel: Skeleton3D, how_big := 1.0) -> void:
	level = lv
	sk = skel
	size = how_big
	_foot = [sk.find_bone("DEF-foot.L"), sk.find_bone("DEF-foot.R")]


## Once a frame. moving: metres a second along the ground.
func tick(dt: float, at: Vector3, way: Vector3, on_ground: bool, swims: bool) -> void:
	var speed := Vector2(way.x, way.z).length()
	depth = level.world.water_over(at) if on_ground or swims else 0.0
	_t -= dt
	var b := SliceBits.of(level)
	if depth > 0.03 or swims:
		wet = 1.0
		if _t <= 0.0: # rings run out from his legs, faster when he moves
			_t = lerpf(0.9, 0.22, clampf(speed / 3.0, 0.0, 1.0))
			var top := Vector3(at.x, SliceWorld.WATER + 0.015, at.z)
			b.ripple(top, (0.8 + minf(speed, 4.0) * 0.28) * size)
			if speed > 1.0:
				var ahead := way.normalized()
				b.throw("drop", int((5.0 if not swims else 9.0) * size), top + ahead * 0.28 * size, {"dir": ahead + Vector3.UP * 1.3, "spread": 45.0, "speed": [0.8, 1.2 + speed * 0.5], "fall": 11.0, "drag": 0.4, "round": 0.2 * size,
					"life": [0.25, 0.5], "size": [0.035, 0.075], "long": 0.6, "floor": top.y, "colours": [Color(0.86, 0.95, 0.97), Color(0.66, 0.86, 0.92)]})
				b.throw("puff", 3, top - ahead * 0.1, {"dir": -ahead, "spread": 60.0, "speed": [0.2, 0.7], "round": 0.22 * size, "fall": 0.3, "drag": 1.5, "life": [0.35, 0.7], "size": [0.09, 0.2], "floor": top.y, "colours": [Color(0.88, 0.96, 0.97)]})
	elif wet > 0.0:
		wet = maxf(0.0, wet - dt / DRY_AFTER)
		_drip -= dt
		if _drip <= 0.0 and wet > 0.25:
			_drip = lerpf(0.4, 0.07, wet)
			b.throw("drop", 1, at + Vector3(0, 0.55 * size, 0), {"dir": Vector3.DOWN, "spread": 20.0, "speed": [0.1, 0.4], "round": 0.2 * size, "high": 0.5 * size, "fall": 9.0, "life": [0.35, 0.5], "size": [0.03, 0.05], "long": 0.8, "floor": at.y,
				"colours": [Color(0.8, 0.92, 0.95)]})
	if swims or not on_ground:
		_down = [true, true]
		return
	for i in 2:
		if _foot[i] < 0:
			continue
		var p := sk.global_transform * sk.get_bone_global_pose(_foot[i]).origin
		var high := (p.y - at.y) / size
		if _down[i] and high > 0.21:
			_down[i] = false
			if depth > 0.08: # drops run off the foot he lifts
				b.throw("drop", 4, Vector3(p.x, SliceWorld.WATER, p.z), {"spread": 25.0, "speed": [0.8, 2.0], "fall": 10.0, "life": [0.25, 0.4], "size": [0.03, 0.06], "floor": SliceWorld.WATER, "colours": [Color(0.86, 0.95, 0.97)]})
		elif not _down[i] and high < 0.165:
			_down[i] = true
			if speed > 0.6:
				step(level, Vector3(p.x, at.y, p.z), way, clampf(speed / 5.6, 0.25, 1.4) * size, wet, i)


## One foot comes down. hard: 1 at a run.
static func step(lv: SliceLevel, p: Vector3, way: Vector3, hard: float, damp := 0.0, side := 0) -> void:
	var b := SliceBits.of(lv)
	var back := -way.normalized() * Vector3(1, 0, 1)
	var under: float = lv.world.water_over(p)
	if under > 0.02:
		var top := Vector3(p.x, SliceWorld.WATER + 0.02, p.z)
		b.ripple(top, 0.45 + 0.4 * hard, 0.6)
		b.throw("drop", int(4 + 9 * hard), top, {"spread": 34.0, "speed": [1.0, 1.4 + 2.6 * hard], "out": [0.3, 0.6 + hard], "fall": 12.0, "drag": 0.4, "life": [0.25, 0.55], "size": [0.035, 0.09], "long": 0.7, "floor": top.y,
			"colours": [Color(0.88, 0.96, 0.98), Color(0.62, 0.84, 0.9)]})
		lv.audio.play_at("step", p, -10.0, 1.6)
		return
	var kind := ground(lv, p)
	var earth: Array = EARTH[kind]
	var n := int(4.0 + 6.0 * hard)
	if damp < 0.4 and kind != "stone" and kind != "mud":
		b.throw("puff", n if kind != "grass" else int(2 + 2 * hard), p + Vector3(0, 0.04, 0), {"dir": back + Vector3.UP * 0.7, "spread": 50.0, "speed": [0.3, 0.6 + 1.2 * hard], "round": 0.1, "fall": -0.3, "drag": 2.4, "life": [0.35, 0.75], "size": [0.08, 0.12 + 0.12 * hard], "spin": 0.4,
			"colours": dust(earth)})
	match kind:
		"grass":
			b.throw("leaf", int(2.0 + 5.0 * hard), p + Vector3(0, 0.08, 0), {"dir": back * 0.7 + Vector3.UP, "spread": 50.0, "speed": [0.8, 1.0 + 1.8 * hard], "round": 0.12, "fall": 6.0, "drag": 1.6, "life": [0.45, 0.9], "size": [0.09, 0.17], "spin": 1.6, "floor": p.y + 0.02,
				"colours": [Color(0.36, 0.56, 0.14), Color(0.24, 0.42, 0.10), Color(0.5, 0.58, 0.2)]})
		"mud":
			b.throw("drop", int(3 + 6 * hard), p + Vector3(0, 0.03, 0), {"dir": back + Vector3.UP * 1.2, "spread": 50.0, "speed": [0.8, 1.0 + 2.0 * hard], "fall": 12.0, "life": [0.3, 0.55], "size": [0.04, 0.09], "long": 0.4, "floor": p.y, "colours": earth})
		"stone":
			b.throw("shard", int(2 * hard), p + Vector3(0, 0.03, 0), {"dir": back + Vector3.UP, "spread": 50.0, "speed": [0.6, 1.8], "fall": 12.0, "life": [0.3, 0.5], "size": [0.02, 0.045], "floor": p.y, "colours": earth})
		"trail", "sand", "ash":
			b.throw("shard", int(1.5 + 3.0 * hard), p + Vector3(0, 0.03, 0), {"dir": back + Vector3.UP * 0.9, "spread": 40.0, "speed": [0.8, 1.0 + 1.8 * hard], "fall": 13.0, "life": [0.3, 0.55], "size": [0.03, 0.075], "spin": 3.0, "floor": p.y, "colours": [earth[1].darkened(0.3)]})
	if damp > 0.12 or kind in ["mud", "sand"]:
		b.mark(p, way, side, 0.5 * maxf(damp, 0.5 if kind in ["mud", "sand"] else 0.0), lv.world)


## Dust in the air is paler than the ground it came from: the sun shines through it.
static func dust(earth: Array) -> Array:
	return earth.map(func(c: Color): return c.lerp(Color(1.0, 0.93, 0.82), 0.2 if c.get_luminance() < 0.35 else 0.42))


const EARTH := {
	"trail": [Color(0.76, 0.56, 0.42), Color(0.66, 0.46, 0.33), Color(0.82, 0.65, 0.50)],
	"grass": [Color(0.66, 0.64, 0.42), Color(0.56, 0.55, 0.34)],
	"mud": [Color(0.27, 0.19, 0.12), Color(0.20, 0.14, 0.09)],
	"stone": [Color(0.62, 0.60, 0.55), Color(0.50, 0.48, 0.44)],
	"sand": [Color(0.82, 0.72, 0.52), Color(0.72, 0.60, 0.42)],
	"ash": [Color(0.58, 0.51, 0.45), Color(0.45, 0.39, 0.35), Color(0.65, 0.57, 0.51)], # as the scorched ground is painted, not black
}


## What lies there: trail, grass, mud, stone, sand or ash.
static func ground(lv: SliceLevel, p: Vector3) -> String:
	var w := lv.world
	if w.stony_at(p.x, p.z) or p.y > w.height(p.x, p.z) + 0.3:
		return "stone"
	if lv.corruption_at(p.x, p.z) > 0.5:
		return "ash"
	if p.y < SliceWorld.WATER + 0.35 or lv.weather.now.rain > 0.3:
		return "sand" if lv.plan.realm.sand > -50.0 else "mud"
	if lv.plan.realm.sand > -50.0 and p.y < lv.plan.realm.sand + 0.2:
		return "sand"
	return "grass" if lv.shape_dist(Vector2(p.x, p.z)) > -0.4 else "trail"

extends SliceExtra
## The open sea takes nobody anywhere: who goes in deeper than his chest is lifted by a wave and set down where he last
## stood dry, unhurt, a second later. "deep": metres of water over the ground. "until": facts that end it.

var _safe := Vector3.INF
var _in := 0.0
var _hold := 0.0


func first() -> Dictionary:
	return {"deep": 1.5, "until": []}


func tick(dt: float) -> void:
	var h := lv.hero
	var m: SliceMover = h.mover
	if not d.until.is_empty() and lv.story.holds(d.until):
		return
	var deep := SliceCountry.WATER - h.position.y
	if m.grounded() and deep < 0.1:
		_hold += dt
		if _hold > 0.25 and lv.world.floor_at(h.position + Vector3(0, 0.3, 0), 0.3, false).y > SliceCountry.WATER:
			_safe = h.position
	else:
		_hold = 0.0
	if deep < float(d.deep) or _safe == Vector3.INF:
		_in = 0.0
		return
	if _in == 0.0:
		SliceFx.splash(lv, Vector3(h.position.x, SliceCountry.WATER, h.position.z), 2.2)
		lv.audio.play_at("splash", h.position, 0.0, 0.8)
	_in += dt
	if _in > 0.45:
		_in = 0.0
		var at := Vector3(h.position.x, SliceCountry.WATER, h.position.z)
		SliceGlory.wash(lv, at, ((_safe - at) * Vector3(1, 0, 1)).normalized(), 5.0, minf(at.distance_to(_safe), 14.0))
		lv.stand_at(_safe)

extends SliceExtra
## The open sea takes nobody anywhere: who swims out farther than "far" metres from where he last stood dry is lifted by
## a wave and set down there again, unhurt, within a second. "until": facts that end it.

var _safe := Vector3.INF
var _in := 0.0
var _hold := 0.0
var _lost := 0.0
var _last := Vector3.INF


func first() -> Dictionary:
	return {"far": 7.0, "until": []}


func tick(dt: float) -> void:
	var h := lv.hero
	var m: SliceMover = h.mover
	if not d.until.is_empty() and lv.story.holds(d.until):
		return
	if _last != Vector3.INF and _last.distance_to(h.position) > 5.0: # a scene or a lamp has set him somewhere else: what was his dry place counts no more
		_safe = Vector3.INF
	_last = h.position
	if lv.extras.any(func(x): return x.has_method("holds_sea") and x.holds_sea()):
		return
	var deep := SliceCountry.WATER - h.position.y
	if m.grounded() and deep < 0.1:
		_hold += dt
		if _hold > 0.25 and lv.world.floor_at(h.position + Vector3(0, 0.3, 0), 0.3, false).y > SliceCountry.WATER:
			_safe = h.position
	else:
		_hold = 0.0
	var swims := m.state == "swim" or deep > 1.6
	_lost = _lost + dt if swims and _safe == Vector3.INF else 0.0
	if _lost > 3.0: # set down in the water, and never on dry land since: back to the last lamp
		_safe = lv.checkpoint
	if not swims or _safe == Vector3.INF or Vector2(h.position.x - _safe.x, h.position.z - _safe.z).length() < float(d.far):
		_in = 0.0
		return
	if _in == 0.0:
		SliceFx.splash(lv, Vector3(h.position.x, SliceCountry.WATER, h.position.z), 2.2)
		lv.audio.play_at("slam", h.position, -4.0, 1.5)
	_in += dt
	if _in > 0.45:
		_in = 0.0
		var at := Vector3(h.position.x, SliceCountry.WATER, h.position.z)
		SliceGlory.wash(lv, at, ((_safe - at) * Vector3(1, 0, 1)).normalized(), 5.0, minf(at.distance_to(_safe), 14.0))
		lv.stand_at(_safe)

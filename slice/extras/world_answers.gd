extends SliceExtra
## The world answers a victory: one line in a level's file, and when its facts hold the land itself shows that he has won.
## He keeps his hands free all the while, and the camera stays as it is.
##   {"do": "world_answers", "id", "kind": "rain_returns", "when": ["done:<step>"], "r": how far life runs out from his feet}
## "rain_returns": a breath of stillness, the first heavy drops one by one, each a dark spot on the cracked earth; thunder; then the
## rain comes down and green spreads from where he stands. The level's "sky" must turn to rain with the same step ("changes").

const STILL := 0.9 ## seconds before the first drop
const DROPS := 16
const OPENS := 4.2 ## then the sky opens
const ENDS := 16.0

var _t := -1.0
var _fell := 0
var _at := Vector3.ZERO
var _rng := RandomNumberGenerator.new()


func first() -> Dictionary:
	return {"kind": "rain_returns", "when": [], "r": 24.0}


func tick(dt: float) -> void:
	if on and _t < 0.0:
		return
	if _t < 0.0:
		if not lv.story.holds(d.when):
			return
		on = true
		if lv.elapsed < 1.0: # won in an earlier sitting: it has long since happened
			SliceLife.of(lv).wake(lv.hero.position, d.r)
			return
		_t = 0.0
		_at = lv.hero.position
	var was := _t
	_t += dt
	_rain_returns(was, dt)
	if _t > ENDS:
		_t = -1.0


func _rain_returns(was: float, dt: float) -> void:
	# the drops come slowly at first, then faster and faster
	while _fell < DROPS and _t > STILL + (OPENS - STILL) * sqrt(float(_fell) / DROPS):
		_drop(_fell)
		_fell += 1
	if was < OPENS and _t >= OPENS:
		_at = lv.hero.position
		lv.weather.flash()
		lv.audio.tone("thunder", -7.0, 0.5)
		SliceLife.of(lv).wake(_at, d.r)
		lv.mood.joy = 1.0
	# the sky waits for the first drops, and then opens in a few seconds instead of its slow quarter of a minute
	if lv.weather._k < 1.0 and lv.weather.hold.is_empty():
		if _t < OPENS:
			lv.weather._k = minf(lv.weather._k, 0.22)
		else:
			lv.weather._k = minf(1.0, lv.weather._k + dt * 0.14)


func _drop(i: int) -> void:
	var a := i * 2.4 + _rng.randf_range(-0.4, 0.4)
	var far := 1.3 + 5.2 * sqrt(float(i) / DROPS)
	var h := lv.hero.position
	var p := lv.ground([h.x + cos(a) * far, h.z + sin(a) * far])
	SliceWonder.splash(lv, p + Vector3(0, 0.05, 0), 0.42)
	SliceGround.spread(lv, p, _rng.randf_range(0.7, 1.3), Color(0.055, 0.04, 0.03), 0.35, 9.0, 0.75)
	lv.audio.play_at("splash", p, -4.0, _rng.randf_range(1.5, 1.9))


func memory() -> Dictionary:
	return {"on": on}


func recall(m: Dictionary) -> void:
	super(m)
	if on: # the green of it is kept in the map of life, or comes back here
		SliceLife.of(lv).wake(lv.ground([d.at[0], d.at[1]]) if d.has("at") else lv.hero.position, d.r)

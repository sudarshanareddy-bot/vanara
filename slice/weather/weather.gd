class_name SliceWeather
extends Node3D
## The sky over a level: the hour of the day and the weather, and how one turns
## into the next while he plays. A level asks for them in its file:
##   "sky": {"time": "day", "weather": "clear", "changes": [
##       {"at": "watchers", "weather": "rain"},      while that step is under way
##       {"after": "a2", "time": "evening"}]}        once that camp or step is over
## Every change that holds is laid over the ones before it, so a later line
## wins, and a line without "time" leaves the hour alone. What the sky is
## follows from what has been done; a saved journey needs no word about it.
##
## The hours and weathers themselves are data: skies.json. SliceMood mixes the
## light made here with the shadow of the rakshasas; the shaders learn of rain,
## wet, wind and night from one global, `weather` (mood.gdshaderinc).

const BOOK := "res://slice/weather/skies.json"
const TURN := 16.0 ## seconds one sky takes to become the next
const EDGE := 1 << 13 ## the layer of those whom the moon picks out at night
const DRY := 45.0 ## and how long the ground stays wet after rain

static var book := {}
static var flashes := true ## the player's own wish (options): lightning lights up the land

var lv: SliceLevel
var time := ""
var weather := ""
var now := {} ## the sky as it is this moment: numbers and colours, see _mix()
var seen := 1.0 ## how far rakshasas see Angada where he stands, 1 = as by day
var bright := 0.0 ## how much firelight falls on him
var wet := 0.0
var _edge: DirectionalLight3D
var _from := {}
var _to := {}
var _k := 1.0
var _said := {}
var _say := ""
var _sun: DirectionalLight3D
var _bolt: DirectionalLight3D
var _bolt_t := 7.0
var _flash := -1.0
var _look_t := 0.0
var _air: SliceRain
var _dome: SliceDome
var _halo := -1.0
var gust := 0.0 ## a wind that a god sends, on top of the weather's own
static var casters := 3 ## how many fires throw shadows at once: the nearest ones (Low 1, Medium 3, High 5; level.gd)
const SHADE_FAR := 42.0 ## and none farther from him than this


# ------------------------------------------------------------------ the book
static func read() -> Dictionary:
	if book.is_empty():
		book = (load(BOOK) as JSON).data
	return book


static func _col(a: Array) -> Color:
	return Color(a[0], a[1], a[2])


## One hour under one weather, as plain numbers and colours.
static func sky(time_: String, weather_: String) -> Dictionary:
	read()
	var t: Dictionary = book.times.get(time_, book.times.day)
	var w: Dictionary = book.weathers.get(weather_, book.weathers.clear)
	var sun := _col(t.sun)
	var grey := Color(0.86, 0.92, 1.0) * sun.get_luminance()
	grey.a = 1.0
	var fog := _col(t.fog)
	var dull := Color(0.80, 0.88, 0.92) * fog.get_luminance() # clouds take the colour out of the air
	dull.a = 1.0
	var pale := Color(0.92, 0.98, 1.0) * _col(t.mist_col).get_luminance()
	pale.a = 1.0
	var shade := _col(t.shade)
	var even := Color(0.94, 1.02, 1.06) * shade.get_luminance()
	even.a = 1.0
	var top := _col(t.top)
	var lead: Color = Color(0.86, 0.96, 1.08) * top.get_luminance() * (0.85 - 0.3 * w.storm)
	lead.a = 1.0
	return {
		"dome": maxf(t.dome, minf(w.soft * 1.7, 1.0)), "top": top.lerp(lead, minf(w.soft * 1.2, 1.0)), "cloud": w.soft - float(t.get("bare", 0.0)), # bare: a sky swept clean
		"sun": sun.lerp(grey, w.soft), "power": t.power * w.sun, "high": float(t.high), "from": float(t.from),
		"sky": t.sky * w.sky, "own": lerpf(t.own, maxf(t.own, 0.35), w.soft), "shade": shade.lerp(even, w.soft * 0.6), "back": t.back * lerpf(1.0, 0.8, w.soft),
		"fog": fog.lerp(dull, w.soft), "fog_thick": t.fog_thick + w.haze, "mist": t.mist + w.mist, "mist_col": _col(t.mist_col).lerp(pale, w.soft),
		"colour": t.colour + w.colour, "contrast": t.contrast,
		"night": t.night, "stars": t.get("stars", t.night), "dark": t.sight, "sight": w.sight, "hear": w.hear,
		"east": _col(t.get("east", [0.0, 0.0, 0.0])) * (1.0 - 0.5 * w.soft), # where the sun comes up, before it is there
		"rain": w.rain, "wet": w.wet, "wind": w.wind, "low_mist": w.low_mist, "storm": w.storm,
		"petals": t.petals * w.petals, "pollen": t.pollen * w.petals, "fireflies": t.fireflies * w.fireflies, "halo": t.halo, "roof": t.get("roof", 0.0),
	}


static func _mix(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var out := {}
	for key in b:
		out[key] = a[key].lerp(b[key], k) if b[key] is Color else lerpf(a[key], b[key], k)
	return out


# ------------------------------------------------------------------ building
func setup(level: SliceLevel) -> void:
	lv = level
	wish = lv.plan.d.sky.get("own", {})
	_sun = lv.get_node("Sun")
	_bolt = DirectionalLight3D.new()
	_bolt.light_color = Color(0.78, 0.86, 1.0)
	_bolt.rotation_degrees = Vector3(-62, 80, 0)
	_bolt.visible = false
	_bolt.light_volumetric_fog_energy = 0.3
	add_child(_bolt)
	_edge = DirectionalLight3D.new() # moonlight on the edges of rakshasas, and on nothing else: they are found in the dark, and it stays dark
	_edge.light_cull_mask = EDGE
	_edge.light_color = Color(0.62, 0.78, 1.0)
	_edge.light_specular = 0.8
	_edge.light_volumetric_fog_energy = 0.0
	_edge.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_edge.visible = false
	add_child(_edge)
	_dome = SliceDome.new()
	add_child(_dome)
	_dome.stand_in(lv.world.country)
	_air = SliceRain.new()
	add_child(_air)
	_air.build(lv)
	if lv.mode != "edit": # the editor works by daylight
		show_now(lv.plan.d.sky.time, lv.plan.d.sky.weather)
	else:
		show_now("day", "clear")


## The look of the light in the polygon world (Reddy, 1 January: as in the pictures Angada was made in). "on" false: the older,
## brighter one. Numbers by day: sun, the sky's share, how white the sun, how cool the shade; "night" lifts every dark hour instead.
static var look := {"on": true, "exposure": 1.18, "sun": 3.1, "white": 0.25, "ambient": 0.5, "own": 0.75, "cool": 0.5, "back": 1.0, "night": 1.4,
	"fog": 0.45, "mist": 0.4, "contrast": 1.1, "colour": 1.12, "rim": 0.0, "line": 0.9, "fire": 2.6, "lamp": 0.7}


## The air of this land laid over the sky.
func _own(s: Dictionary) -> Dictionary:
	var r := lv.plan.realm
	var air := SliceRealm.col(r.air)
	s.colour *= r.colour
	s.power *= r.sun
	s.fog_thick += r.haze
	s.fog *= air
	s.shade *= air
	if PolyGame.on and look.on: # the light Angada was made in: no push of contrast or colour, so skin, gold and leaf keep their own
		var day: float = 1.0 - smoothstep(0.1, 0.6, s.night)
		var clear: float = 1.0 - s.rain * 0.4
		var strong: float = look.sun * lerpf(1.0, s.power / 2.1, 0.6) * clear
		s.power = lerpf(s.power * look.night, strong, day)
		s.sun = s.sun.lerp(Color(1.0, 0.97, 0.93), look.white * day)
		s.sky = lerpf(s.sky * look.night, look.ambient, day)
		s.own = lerpf(s.own, look.own, day)
		s.shade = s.shade.lerp(Color(0.66, 0.78, 1.0), look.cool * day)
		s.back = lerpf(s.back * look.night, s.back * look.back, day)
		s.fog_thick *= look.fog
		s.mist *= look.mist
		s.contrast = lerpf(1.0, s.contrast, 0.2) * look.contrast
		s.colour = lerpf(1.0, s.colour, 0.2) * look.colour
	elif PolyGame.on: # plain planes of colour drink the light: less amber and less haze, so that every hue stays itself
		var white: float = 0.15 * (1.0 - s.night)
		# more from the sun and less from the sky: light and shade part, and the land gets depth. Shade is cool, never black
		var open: float = (1.0 - s.night) * (1.0 - s.rain * 0.7)
		s.power *= 1.0 + 0.7 * open
		s.sky *= 1.0 - 0.3 * open
		s.shade = s.shade.lerp(Color(0.56, 0.70, 1.0), 0.35 * open)
		s.own = lerpf(s.own, maxf(s.own, 0.35), open)
		s.sun = s.sun.lerp(Color(1.0, 0.93, 0.84), white)
		s.fog = s.fog.lerp(Color(0.80, 0.84, 0.90), white)
		s.mist_col = s.mist_col.lerp(Color(0.92, 0.94, 0.97), white)
		s.fog_thick *= 0.45
		s.mist *= 0.4
		s.contrast = maxf(s.contrast, 1.08) + 0.05
		s.colour = lerpf(s.colour, 1.1, 0.6)
	return s


## This sky at once, without a change to be seen.
func show_now(time_: String, weather_: String) -> void:
	time = time_
	weather = weather_
	_to = _sky_here(time, weather)
	_from = _to
	_k = 1.0
	now = _to
	wet = now.wet
	_turn_sun(_to)
	_send()
	if lv.mood and lv.mood.lv:
		lv.mood.show_air(lv.mood.air, lv.mood.joy)
	else:
		SliceMood.light(lv.env, _sun, now, 0.0, 0.0)


var wish := {} ## what this level changes in every sky (its file's "sky", "own"): see surround.gd


## One hour under one weather in this level.
func _sky_here(time_: String, weather_: String) -> Dictionary:
	var s := sky(time_, weather_)
	if wish.is_empty():
		return _own(s)
	return SliceSurround.change(_own(_mix(sky(time_, "clear"), s, float(wish.get("strength", 1.0)))), wish)


var hold := [] ## [time, weather, seconds]: a scene has its own sky (theatre/scene.gd)


## Lets it come over the land.
func become(time_: String, weather_: String) -> void:
	if time_ == time and weather_ == weather:
		return
	for pair in [[time_, time, "times"], [weather_, weather, "weathers"]]:
		var line: String = book[pair[2]].get(pair[0], {}).get("says", "")
		if pair[0] != pair[1] and line != "" and hold.is_empty() and not _said.has(pair[0]):
			_said[pair[0]] = true
			_say = line
	time = time_
	weather = weather_
	_from = now
	_to = _sky_here(time, weather)
	_k = 0.0


## The sky that belongs to what has been done so far: [time, weather].
func due() -> Array:
	var s: Dictionary = lv.plan.d.sky
	var out := [s.time, s.weather]
	for c in s.changes:
		if _holds(c):
			out[0] = c.get("time", "") if c.get("time", "") != "" else out[0]
			out[1] = c.get("weather", "") if c.get("weather", "") != "" else out[1]
	return out


func _holds(c: Dictionary) -> bool:
	if c.get("after", "") != "":
		return lv.stage == "won" if c.after == "boss" else lv.is_done(c.after)
	var at: String = c.get("at", "")
	if at == "boss":
		return lv.stage == "boss"
	var m := lv._mission(at)
	return m != null and m.entered and not m.done


# ------------------------------------------------------------------ each frame
func tick(dt: float) -> void:
	var want := due() if hold.is_empty() else hold
	if want[0] != time or want[1] != weather:
		if lv.elapsed < 1.0: # a journey that goes on, or begins farther along
			show_now(want[0], want[1])
		else:
			become(want[0], want[1])
	if _k < 1.0:
		_k = minf(1.0, _k + dt / (TURN if hold.is_empty() else hold[2]))
		now = _mix(_from, _to, smoothstep(0.0, 1.0, _k))
		_swing()
		if _k > 0.45 and _say != "":
			if not lv.plan.peace(): # they are hints for hiding
				lv.hud.toast(_say)
			_say = ""
	# rain wets the ground quickly; it dries slowly
	wet = move_toward(wet, now.wet, dt / (8.0 if now.wet > wet else DRY))
	_storm(dt)
	_look_t -= dt
	if _look_t <= 0.0:
		_look_t = 0.12
		bright = _light_on(lv.hero.global_position)
		_shade_fires(lv.hero.global_position)
	seen = now.sight * lerpf(now.dark, 1.0, bright)
	if lv.hero.halo:
		if _halo < 0.0:
			_halo = lv.hero.halo.light_energy
		lv.hero.halo.light_energy = _halo * now.halo
	_send()


## The sun goes down and the moon comes up: the light fades, turns while it is
## faint, and grows again, so that no shadow is seen to sweep over the land.
func _swing() -> void:
	var far := absf(_from.high - _to.high) + absf(angle_difference(deg_to_rad(_from.from), deg_to_rad(_to.from))) * 57.3
	if far < 1.0:
		return
	now.power *= smoothstep(0.02, 0.4, absf(_k - 0.5))
	var side: Dictionary = _from if _k < 0.5 else _to
	now.high = side.high
	now.from = side.from
	_turn_sun(side)


func _turn_sun(s: Dictionary) -> void:
	_sun.rotation_degrees = Vector3(-s.high, s.from, 0)


## Lightning: two or three soft beats, never a hard white screen.
func _storm(dt: float) -> void:
	_flash -= dt
	if now.storm > 0.5 and flashes:
		_bolt_t -= dt
		if _bolt_t <= 0.0:
			_bolt_t = randf_range(9.0, 19.0)
			_flash = 0.75
			_bolt.rotation_degrees.y = randf() * 360.0
	_bolt.visible = _flash > 0.0
	if _bolt.visible:
		var t := 0.75 - _flash
		_bolt.light_energy = 1.7 * (exp(-pow((t - 0.10) / 0.06, 2.0)) * 0.7 + exp(-pow((t - 0.36) / 0.12, 2.0)))


## Lightning far off, now: the whole land is seen for a moment, and the next one of the sky's own waits.
func flash() -> void:
	_bolt_t = randf_range(9.0, 19.0)
	if flashes:
		_flash = 0.75
		_bolt.rotation_degrees.y = randf() * 360.0


## Fires and lamps that shine on this spot, 0 to 1.
func _light_on(p: Vector3) -> float:
	if now.dark > 0.99:
		return 0.0
	var sum := 0.0
	for l: OmniLight3D in get_tree().get_nodes_in_group("firelight"):
		if l.is_visible_in_tree():
			var far := l.global_position.distance_to(p + Vector3(0, 1, 0))
			sum += (1.0 - smoothstep(l.omni_range * 0.35, l.omni_range * 0.95, far)) * minf(l.light_energy, 1.0)
	return minf(sum, 1.0)


## The nearest few fires throw shadows; the rest only shine. By day only those
## that were made to (a camp's great fire), at night every flame may.
func _shade_fires(p: Vector3) -> void:
	var near := []
	for l in get_tree().get_nodes_in_group("firelight"):
		if l is FlickerLight:
			l.shade = false
			var far: float = l.global_position.distance_to(p)
			if far < SHADE_FAR and l.is_visible_in_tree() and (l.by_day or now.night > 0.5):
				near.append([far - l.omni_range * 0.5 - (1.5 if l.shadow_enabled else 0.0), l]) # a great fire first, and no changing to and fro
	near.sort_custom(func(a, b): return a[0] < b[0])
	for i in mini(casters, near.size()):
		near[i][1].shade = not near[i][1].has_meta("no_shade") # two of three bonfires only shine: the great one throws the shadows


## Everything he wears and holds, once.
static func moonlit(body: Node) -> void:
	for m in SliceActor._all(body, "MeshInstance3D"):
		m.layers |= EDGE


var _his_edge := -1.0
var _his: Array = []
var _his_lamp: OmniLight3D


## In the dark the fires and the moon draw a line round Angada: warm on one side, cool on the other.
func _his_line(much: float) -> void:
	if not PolyGame.on or not look.on or lv.hero == null:
		return
	if _his_lamp == null:
		for l in lv.hero.get_children():
			if l.has_meta("his_light"):
				_his_lamp = l
	if _his_lamp: # by day from above; in the dark from the side of the picture, low, as if from a fire
		var side: Vector3 = -lv.cam.global_basis.x * 2.0 + Vector3(lv.cam.global_basis.z.x, 0, lv.cam.global_basis.z.z) * 1.3 + Vector3.UP * 1.9
		_his_lamp.global_position = lv.hero.global_position + Vector3(0, 3.3, 0).lerp(side, much)
		_his_lamp.light_energy = lerpf(look.lamp, look.fire, much)
		_his_lamp.light_color = Color(1.0, 0.90, 0.70).lerp(Color(1.0, 0.72, 0.42), much)
	if absf(much - _his_edge) < 0.02:
		return
	if _his.is_empty():
		for m in SliceActor._all(lv.hero, "MeshInstance3D"):
			if m.layers & PolyAngada.HIS_OWN:
				for i in m.mesh.get_surface_count():
					if m.get_surface_override_material(i) is StandardMaterial3D:
						_his.append(m.get_surface_override_material(i))
	_his_edge = much
	for m: StandardMaterial3D in _his:
		m.rim_enabled = much > 0.01 or look.rim > 0.0
		m.rim = maxf(look.rim, much * look.line)
		m.rim_tint = 0.45


func _send() -> void:
	var much := smoothstep(0.35, 1.0, now.night)
	_his_line(much)
	_edge.visible = much > 0.0
	if _edge.visible: # from beyond them, high, and a little from the side
		_edge.light_energy = 2.6 * much
		_edge.global_rotation = Vector3(deg_to_rad(-38.0), lv.cam.global_rotation.y + PI - 0.5, 0.0)
	FlickerLight.deep = clampf((now.halo - 2.0) / 3.0, 0.0, 1.0) if now.night > 0.8 else 0.0
	FlickerLight.night = smoothstep(0.5, 1.0, now.night) * (1.0 - FlickerLight.deep) # under the earth "deep" already does it
	RenderingServer.global_shader_parameter_set("weather", Vector4(now.rain, wet, now.wind + gust, now.night))
	if lv.plan.realm.dry > 0.0 or lv.plan.d.town: # no fireflies in a dead land or a street
		var bare := now.duplicate()
		bare.fireflies = 0.0
		_air.show_rain(bare)
	else:
		_air.show_rain(now)
	_dome.show_sky(now)

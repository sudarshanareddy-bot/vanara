class_name SliceSurround
extends RefCounted
## The surroundings of one level, as set in the level builder: what it changes in every sky ("own" under "sky" in its
## file) and how withered its land is (written into "land_look", in the words of realms.json). The hours and weathers
## themselves are the game's own, weather/skies.json.

## [key, what it says, as usual, least, most]
const SLIDERS := [["strength", "How strong the weather is", 1.0, 0.1, 1.0], ["mist", "More mist", 0.0, 0.0, 1.0], ["wind", "Wind", 1.0, 0.0, 3.0],
	["light", "Strength of the light", 1.0, 0.4, 1.8], ["warm", "Light: colder or warmer", 0.0, -1.0, 1.0], ["colour", "Strength of the colours", 1.0, 0.4, 1.4],
	["wither", "Withered land, as where rakshasas rule", 0.0, 0.0, 1.0]]
## [name, hour, weather, own]
const READY := [["Clear day", "day", "clear", {}], ["Monsoon morning", "morning", "rain", {"mist": 0.25, "strength": 0.8}], ["Monsoon storm", "evening", "monsoon", {}],
	["Misty dawn", "first_light", "mist", {"mist": 0.2}], ["Golden evening", "evening", "clear", {"warm": 0.4}], ["Moonlit night", "night", "clear", {"light": 1.15}],
	["Rainy night", "night", "rain", {}], ["Scorched land", "dusk", "clouds", {"warm": 0.4, "wither": 0.8, "mist": 0.15}]]
const DEAD := {"low_a": [0.15, 0.14, 0.12], "low_b": [0.25, 0.235, 0.2], "leaf": [0.62, 0.5, 0.42], "colour": 0.62, "haze": 0.006, "air": [0.8, 0.84, 0.86], "thin": 0.5, "dead": 1.0, "grass": 0.3}


## What a slider stands at when nothing was set.
static func usual(key: String) -> float:
	for q in SLIDERS:
		if q[0] == key:
			return q[2]
	return 0.0


## Only what is not as usual goes into the file.
static func lean(own: Dictionary) -> Dictionary:
	var out := {}
	for q in SLIDERS:
		if absf(float(own.get(q[0], q[2])) - q[2]) > 0.001:
			out[q[0]] = own[q[0]]
	return out


## A finished sky (weather.gd), changed as this level wishes.
static func change(s: Dictionary, own: Dictionary) -> Dictionary:
	var mist: float = own.get("mist", 0.0)
	s.fog_thick += mist * 0.012
	s.mist += mist * 0.012
	s.low_mist = maxf(s.low_mist, mist)
	s.sight *= 1.0 - 0.38 * mist # who stands in it is seen late, as in the weather "mist"
	s.wind *= float(own.get("wind", 1.0))
	var light: float = own.get("light", 1.0)
	s.power *= light
	s.sky *= lerpf(1.0, light, 0.6) * float(own.get("shade", 1.0)) # "shade": how bright it is where the sun does not reach
	var warm: float = own.get("warm", 0.0)
	var to := Color(1.0, 0.66, 0.36) if warm > 0.0 else Color(0.62, 0.80, 1.0)
	for k in ["sun", "fog", "mist_col", "shade"]:
		var c: Color = s[k]
		var tinted := Color(c.r * to.r, c.g * to.g, c.b * to.b)
		tinted *= c.get_luminance() / maxf(tinted.get_luminance(), 0.001) # another colour, the same brightness
		tinted.a = c.a
		s[k] = c.lerp(tinted, absf(warm) * (0.9 if k == "sun" else 0.45))
	s.colour *= float(own.get("colour", 1.0))
	return s


const SEA := {"water": "sea", "level": -1.9, "bed": -7.0, "deep": [0.01, 0.055, 0.085], "shallow": [0.05, 0.2, 0.2]}


## Gives the level a sea: beach, cliff, isle (all round), or none. The kind of land stays as it is.
static func sea(d: Dictionary, kind: String) -> void:
	var look: Dictionary = d.get("land_look", {})
	var side: String = look.get("side", "-x")
	for k in SEA.keys() + ["sand", "cliff", "side"]:
		look.erase(k)
	if kind != "none":
		look.merge(SEA.duplicate(true), true)
		look.water = "isle" if kind == "isle" else "sea"
		look.bed = -8.0 if kind == "isle" else -7.0
		look.cliff = kind == "cliff"
		look.sand = -99.0 if kind == "cliff" else 0.35
		look.side = side
	elif SliceRealm.of(d.realm).water in ["sea", "isle"]: # this kind of land has one of its own
		look.merge({"water": "river", "level": -8.0, "bed": -12.5, "sand": -99.0}, true)
	d.land_look = look
	if look.is_empty():
		d.erase("land_look")


## Writes how withered the land is into the level's "land_look".
static func wither(d: Dictionary) -> void:
	var v: float = d.sky.get("own", {}).get("wither", 0.0)
	var look: Dictionary = d.get("land_look", {})
	for k in DEAD.keys() + ["dry"]:
		look.erase(k)
	if v > 0.0:
		var r := SliceRealm.of(d.realm)
		for k in DEAD:
			if DEAD[k] is Array:
				look[k] = range(3).map(func(i): return snappedf(lerpf(r[k][i], DEAD[k][i], v), 0.001))
			else:
				look[k] = snappedf(lerpf(r[k], DEAD[k], v), 0.001)
		if v > 0.6: # nothing flowers any more
			look.dry = 1.0
	if look.is_empty():
		d.erase("land_look")
	else:
		d.land_look = look


## Takes one of the ready-made ones. What was said about changes along the way stays.
static func take(d: Dictionary, ready: Array) -> void:
	d.sky.time = ready[1]
	d.sky.weather = ready[2]
	d.sky.own = ready[3].duplicate()
	wither(d)


## For the summary that Claude reads.
static func in_words(d: Dictionary) -> String:
	var out := ""
	var own: Dictionary = d.sky.get("own", {})
	for q in SLIDERS:
		if own.has(q[0]):
			out += "- %s: %s (usual %s)\n" % [q[1], own[q[0]], q[2]]
	for c in d.sky.changes:
		out += "- The sky changes: %s\n" % JSON.stringify(c)
	return out

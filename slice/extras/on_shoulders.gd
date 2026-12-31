extends SliceExtra
## Angada carries Lakshmana over the bridge on his shoulders, and Hanuman carries Rama far ahead of them (The Far Shore).
## They talk; between the words the sea comes over the stones: whoever stands still then is not moved by it.
##   "from", "to": z along the bridge, "x"; "ahead": metres to Hanuman; "when" facts; "waves" [z, ...] where one breaks over the bridge;
##   "lines" [[who, words], ...], spread over the way. Done at "to".

const PACE := 0.36 ## of his run
const SLOW := 0.20 ## while Lakshmana tells the hardest part
const WARN := 1.7
const FALL := 1.3

var rider: SliceVanara
var bearer: SliceVanara ## Hanuman
var lord: SliceVanara ## Rama
var _rule := {}
var _up := false
var _said := 0
var _rest := 1.2
var _wave := {} ## {z, t, node}
var _n := 0
var _moved := Vector3.ZERO
var _told := false


func first() -> Dictionary:
	return {"x": 0.0, "from": 0.0, "to": 60.0, "ahead": 17.0, "when": [], "waves": [], "lines": [], "slow": [99, 99], "why": "Lakshmana sits on his shoulders"}


func begin() -> void:
	global_transform = Transform3D.IDENTITY


func _make(who: String) -> SliceVanara:
	var p: Dictionary = SliceStory.read("people")[who]
	var v := SliceVanara.new()
	v.set_meta("who", who)
	lv.add_child(v)
	v.setup(p.look, Color(p.get("tint", "ffffff")))
	return v


## The rider's hips on the shoulders, his legs in front of the chest.
static func seat(v: SliceVanara, sk: Skeleton3D, facing: float) -> void:
	v.set_meta("hangs", true) # he is borne: the check for feet lets him be
	v.play_clip("Bench", 0.0)
	var turn := Basis(Vector3.UP, facing)
	var neck: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("DEF-spine.003")).origin
	v.rotation = Vector3(0, facing, 0)
	var hips: Vector3 = v.skel.global_transform * v.skel.get_bone_global_pose(v.skel.find_bone("DEF-hips")).origin - v.global_position
	v.global_position = neck + turn * Vector3(0, 0.21, -0.06) - hips


func _mount() -> void:
	_up = true
	rider = _make("lakshmana")
	bearer = _make("hanuman")
	lord = _make("rama")
	bearer.position = Vector3(d.x + 2.6, _floor(lv.hero.position.z + d.ahead), lv.hero.position.z + d.ahead)
	var h := lv.hero
	h.crouching = false
	h.stop_action()
	h.bears = self
	h.mover.careful = true
	_rule = SlicePlan.filled({"off": ["jump", "double", "climb", "trees", "dash", "strike", "power"], "why": d.why}, SliceLimits.FIRST)
	lv.limits._rules.append(_rule)


func _floor(z: float) -> float:
	return lv.world.floor_at(Vector3(d.x, SliceCountry.WATER + 3.0, z), 0.0, false).y


func _down() -> void:
	if not _up:
		return
	_up = false
	var h := lv.hero
	h.bears = null
	h.mover.careful = false
	lv.limits._rules.erase(_rule)
	for v in [rider, bearer, lord]:
		if is_instance_valid(v):
			v.queue_free()
	if not _wave.is_empty() and is_instance_valid(_wave.node):
		_wave.node.queue_free()
	_wave = {}


## His share of the usual run (hero.gd asks).
func pace() -> float:
	return SLOW if _said > int(d.slow[0]) and _said <= int(d.slow[1]) else PACE


## The hero asks this of whoever he bears (bearer.gd).
func put_down(_fell := false) -> void:
	pass


func sign_at() -> Vector3:
	return Vector3(d.x, _floor(d.to) + 1.5, d.to)


func offers() -> String:
	return "carry Lakshmana" if _up else ""


func tick(dt: float) -> void:
	if on or not lv.story.holds(d.when):
		return
	if not _up:
		_mount()
	var h := lv.hero
	seat(rider, h.skel, h.facing)
	var share := clampf((h.position.z - d.from) / (d.to - d.from), 0.0, 1.0)
	# Hanuman keeps his distance, and is lost in the mist at the end
	var goal: float = h.position.z + d.ahead + 6.0 * share
	var v := clampf((goal - bearer.position.z) * 1.2, 0.0, 3.4)
	bearer.position.z += v * dt
	bearer.position.y = _floor(bearer.position.z) if bearer.position.z < d.to + 14.0 else bearer.position.y
	bearer.rotation.y = 0.0
	bearer.play_clip("Walk" if v > 0.25 else "Idle", 0.3, clampf(v / 1.4, 0.6, 1.7) if v > 0.25 else 1.0)
	if bearer.position.z > d.to + 13.0:
		bearer.visible = false
		lord.visible = false
	seat(lord, bearer.skel, 0.0)
	_talk(dt, share)
	_sea(dt)
	if lv.guide:
		lv.guide.steps(["Walk on with Lakshmana", "When the sea comes over the stones: stand still"], 1 if not _wave.is_empty() else 0)
	if h.position.z > d.to - 2.5 and _said >= d.lines.size() and _rest <= 0.0:
		_down()
		finish()


func _talk(dt: float, share: float) -> void:
	_rest -= dt
	if _rest > 0.0 or _said >= d.lines.size() or not _wave.is_empty():
		return
	var l: Array = d.lines[_said]
	if share < 0.94 * _said / d.lines.size() - 0.03:
		return
	_said += 1
	_rest = 1.7 + 0.052 * (l[1] as String).length()
	lv.hud.say({"angada": "Angada", "lakshmana": "Lakshmana"}[l[0]], l[1], _rest + 0.3, lv.hero if l[0] == "angada" else rider)


# ------------------------------------------------------------------ the sea comes over the stones
func _sea(dt: float) -> void:
	var h := lv.hero
	if _wave.is_empty():
		if _n < d.waves.size() and h.position.z > d.waves[_n]:
			_n += 1
			_wave = {"t": 0.0, "side": 1.0 if _n % 2 else -1.0, "z": h.position.z, "hit": false}
			lv.audio.play_at("wind", h.position, -4.0, 0.6)
			lv.hud.toast("A wave! Stand still until it has gone over")
		return
	_wave.t += dt
	var t: float = _wave.t
	if t >= WARN and not _wave.hit:
		_wave.hit = true
		for i in 5:
			SliceFx.splash(lv, Vector3(d.x + _wave.side * 3.4, SliceWorld.WATER + 0.5, h.position.z - 3.0 + i * 1.5), 2.6)
		lv.audio.play_at("slam", h.position, -4.0, 0.7)
	if t > WARN and t < WARN + FALL:
		var goes := Vector2(h.position.x - _moved.x, h.position.z - _moved.z).length() / maxf(dt, 0.001)
		if goes > 0.7: # his foot slips, and they are pushed across the stones; nobody falls
			h.mover.shove(Vector3(-_wave.side * 1.5 * dt, 0, -1.6 * dt) if absf(h.position.x - d.x) < 2.2 else Vector3(0, 0, -1.6 * dt))
			if not _told:
				_told = true
				lv.hud.say("Lakshmana", "Stand still while it goes over us.", 2.6, rider)
	if t > WARN + FALL:
		_wave = {}
	_moved = h.position


func again() -> void:
	_down()
	_said = 0
	_n = 0
	_rest = 1.2


func solved() -> void:
	_down()


func recall(m: Dictionary) -> void:
	super(m)
	_down()
	if not on:
		_said = 0
		_n = 0

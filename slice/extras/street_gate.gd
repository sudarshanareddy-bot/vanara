extends SliceExtra
## A gate between two parts of the city. Its grating rises, slowly, only while somebody stands on the bronze lotus
## behind it, and sinks when nobody does. Angada gets over the wall; whoever he leads does not. While he stands there,
## those who come from the side lanes go for her: he leaves the twin with her, and changes places.
##   {"do": "street_gate", "id", "at", "yaw": where the street goes on, "wide", "secs": until it is open, "waves": [[share, [[kind, x, z], ...]], ...]}

const TALL := 4.4

var yaw := 0.0
var k := 0.0
var _grate: Node3D
var _box: SliceWorld.Box
var _lotus: Node3D
var _light: OmniLight3D
var _said := 0.0
var _sent := 0
var _was := false
var _creak := 0.0


func first() -> Dictionary:
	return {"yaw": 0.0, "wide": 14.0, "door": 3.6, "secs": 11.0, "waves": [], "ask": "I can't climb over that! Can you open it from the other side?", "run": "It's open! Come on, quickly!"}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < float(d.wide) * 0.5 + 3.0


func shape(w: SliceWorld) -> void:
	preload("res://slice/extras/fallen_beam.gd").level_ground(w, d.at, float(d.wide) * 0.5)


func out(v: Vector3) -> Vector3:
	return position + v.rotated(Vector3.UP, yaw)


## Its carved wall is the one place in the shaking streets that he can climb: only so does he get to the lotus.
func rock_holds(p: Vector3) -> int:
	var q := (p - position).rotated(Vector3.UP, -yaw)
	return 1 if absf(q.x) < float(d.wide) * 0.5 + 0.5 and absf(q.z) < 2.4 else 0


func plate() -> Vector3:
	return out(Vector3(0, 0, 6.2))


func begin() -> void:
	yaw = deg_to_rad(float(d.yaw))
	rotation.y = yaw
	var half: float = d.door * 0.5
	var long: float = (float(d.wide) - float(d.door)) * 0.5
	var m := SliceMason.new()
	for s in [-1.0, 1.0]:
		var mid: float = s * (half + long * 0.5)
		m.box("deep", Vector3(mid, -0.8, 0), Vector3(long + 0.3, 1.3, 1.7))
		m.box("stone", Vector3(mid, 0.5, 0), Vector3(long, TALL - 1.0, 1.2))
		m.eave(Vector3(mid, TALL - 0.5, 0), long + 0.2, 1.3)
		for f in [-1.0, 1.0]:
			for i in 3:
				m.pillar(Vector3(s * (half + 0.35 + i * (long - 0.7) / 2.0), 0.5, f * 0.72), TALL - 1.0, 0.19, "pale")
			for i in 2:
				m.at = Transform3D(Basis(Vector3.RIGHT, f * PI / 2), Vector3(s * (half + 0.35 + (i + 0.5) * (long - 0.7) / 2.0), 2.3, f * 0.6))
				m.lotus("gold", Vector3.ZERO, 0.5, 12, "bronze")
				m.at = Transform3D()
		var c := out(Vector3(mid, 0, 0))
		lv.world.add_box(Vector2(c.x, c.z), Vector2(long * 0.5, 0.75), yaw, position.y - 0.8, position.y + TALL)
	m.box("stone", Vector3(0, TALL - 0.5, 0), Vector3(float(d.door) + 0.5, 0.7, 1.2)) # over the door
	m.eave(Vector3(0, TALL + 0.2, 0), float(d.door) + 0.9, 1.5)
	m.tower(Vector3(0, TALL + 0.75, 0), float(d.door) + 0.2, 1.3, 2)
	m.put(self)
	var over := out(Vector3.ZERO)
	lv.world.add_box(Vector2(over.x, over.z), Vector2(half + 0.2, 0.7), yaw, position.y + TALL - 0.5, position.y + TALL + 1.4)
	_grate = Node3D.new()
	add_child(_grate)
	for i in 8:
		m.bar("bronze", Vector3(lerpf(-half + 0.1, half - 0.1, i / 7.0), 0.0, 0), Vector3(lerpf(-half + 0.1, half - 0.1, i / 7.0), TALL - 0.55, 0), 0.05)
	for i in 5:
		m.box("bronze", Vector3(0, 0.25 + i * 0.86, 0), Vector3(float(d.door), 0.09, 0.12))
	m.put(_grate)
	_box = lv.world.add_box(Vector2(over.x, over.z), Vector2(half, 0.2), yaw, position.y - 0.3, position.y + TALL - 0.5)
	m.at = Transform3D(Basis(), Vector3(0, 0, 6.2))
	m.turned("deep", Vector3.ZERO, [[1.65, -0.3], [1.65, 0.05], [1.3, 0.09], [1.3, -0.05], [0.0, -0.05]], 16)
	m.at = Transform3D()
	m.put(self)
	_lotus = Node3D.new()
	add_child(_lotus)
	m.turned("bronze", Vector3.ZERO, [[1.2, -0.12], [1.22, 0.02], [1.1, 0.06], [0.0, 0.06]], 24)
	m.lotus("gold", Vector3(0, 0.05, 0), 0.95, 12, "bronze")
	m.put(_lotus)
	_lotus.position = Vector3(0, 0.14, 6.2)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.75, 0.35)
	_light.omni_range = 6.0
	add_child(_light)
	_light.position = Vector3(0, 1.4, 6.2)


func _on_it(p: Vector3) -> bool:
	return Vector2(p.x - plate().x, p.z - plate().z).length() < 1.3 and absf(p.y - position.y) < 0.9


func pressed() -> bool:
	return _on_it(lv.hero.position) or is_instance_valid(lv.gifts.twin) and _on_it(lv.gifts.twin.position)


func tick(dt: float) -> void:
	_said = maxf(_said - dt, 0.0)
	var twin := lv.gifts.twin
	if is_instance_valid(twin) and _on_it(twin.position) and not on:
		lv.gifts.set("_twin_t", maxf(float(lv.gifts.get("_twin_t")), 9.0))
		lv.gifts.set("_twin_foe", null)
	var by := pressed()
	if by and not _was:
		lv.audio.play_at("click", plate(), 3.0, 0.55)
		SliceBits.of(lv).wave(plate() + Vector3(0, 0.15, 0), 2.6, Color(2.2, 1.5, 0.6), 0.5, true)
	_was = by
	_lotus.position.y = move_toward(_lotus.position.y, 0.02 if by or on else 0.14, dt * 0.6)
	if not on:
		k = move_toward(k, 1.0 if by else 0.0, dt / float(d.secs) * (1.0 if by else 0.7))
		_creak -= dt
		if by and _creak <= 0.0:
			_creak = 0.8
			lv.audio.play_at("slam", position, -9.0, 0.45)
		if by:
			lv.tip = "The gate is rising. Stay on the lotus" if _on_it(lv.hero.position) else ""
		if k >= 1.0:
			lv.kick(0.3)
			lv.audio.play_at("slam", position, 1.0, 0.5)
			finish()
	_grate.position.y = 3.5 * k
	if (k > 0.98) != (_box.y0 > position.y + 1.0):
		_box.y0 = position.y + (3.3 if k > 0.98 else -0.3)
		lv.world.moved(_box)
	_light.light_energy = 0.0 if on else 2.4 if by else 0.9 + 0.4 * sin(lv.elapsed * 3.0)


func leads(e: SliceEscort, _dt: float) -> bool:
	if on and (e.foes().is_empty() or _sent >= d.waves.size()):
		return false
	while _sent < d.waves.size() and k >= float(d.waves[_sent][0]):
		_sent += 1
		e.sends(d.waves[_sent - 1][1])
	e.who.play_clip("Idle", 0.3)
	if _said <= 0.0 and k < 0.02:
		_said = 14.0
		lv.hud.say(e.d.name, d.ask, 4.0, e.who)
	return true


## While she is attacked she is not led; the waves come all the same.
func holds_on(e: SliceEscort, _dt: float) -> bool:
	while _sent < d.waves.size() and k >= float(d.waves[_sent][0]):
		_sent += 1
		e.sends(d.waves[_sent - 1][1])
	return false


func again() -> void:
	if not on:
		_sent = 0


func sign_at() -> Vector3:
	return plate() + Vector3(0, 1.6, 0)


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		k = 1.0
		_sent = d.waves.size()

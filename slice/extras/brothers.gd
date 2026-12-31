extends SliceExtra
## Vali and Sugriva fight on the crag above the gate, seen from every street of the city: fists, a tree torn out, rocks
## that fly far over the roofs. From far off they are drawn larger, as sons of gods, and shrink to their own size as he comes near.
##   {"do": "brothers", "id", "at": [x, z] the flat top, "face": [x, z] where they are seen from, "until": facts with which they come down from there}

const ROUND := 17.0 ## seconds of the fight, over and over
## when, who strikes, clip, what the other does, how strong
const BLOWS := [[1.2, 0, "Punch_Cross", "Hit_Chest", 0.35], [2.1, 1, "Punch_Cross", "Hit_Head", 0.3], [3.0, 0, "Melee_Hook", "Hit_Knockback", 0.6], [6.6, 1, "Punch_Cross", "Hit_Chest", 0.35],
	[7.5, 0, "Kick_Front", "Hit_Knockback", 0.7], [13.4, 0, "Punch_Cross", "Hit_Chest", 0.35], [14.2, 0, "Melee_Hook", "Hit_Head", 0.5], [15.2, 1, "Punch_Cross", "Hit_Chest", 0.4]]
const THROW := 10.2 ## one tears a rock out and flings it

var _who: Array[SliceVanara] = []
var _t := 0.0
var _was := 0.0
var _side := Vector3.RIGHT
var _gone := -1.0
var _stone: Node3D
var _light: OmniLight3D


func first() -> Dictionary:
	return {"face": [0, 0], "until": [], "rocks": true}


func begin() -> void:
	var to := Vector3(d.face[0] - d.at[0], 0, d.face[1] - d.at[1]).normalized()
	_side = to.cross(Vector3.UP)
	for q in [["vali", "king", "fff0cc"], ["sugriva_exile", "king", "f2d2a4"]]:
		var v := SliceVanara.new()
		add_child(v)
		v.set_meta("who", q[0])
		v.setup(q[1], Color(q[2]))
		v.near(true)
		_who.append(v)
	_stone = SliceProps.make("stone")
	add_child(_stone)
	_stone.visible = false
	_light = OmniLight3D.new() # the evening on them, so that they stand out against the sky
	_light.light_color = Color(1.0, 0.62, 0.32)
	_light.omni_range = 16.0
	_light.light_energy = 2.2
	add_child(_light)
	_light.position = to * 7.0 + Vector3(0, 4.0, 0)
	_light.shadow_enabled = false


func _size() -> float:
	return clampf(lv.hero.position.distance_to(position) / 48.0, 1.07, 2.6)


## Where each of them stands: they circle, close in, and are thrown apart.
func _spot(i: int, t: float) -> Vector3:
	var a := sin(t * TAU / ROUND) * 0.7
	var gap := 1.05 + 1.5 * (smoothstep(3.2, 3.9, t) - smoothstep(5.0, 6.3, t)) + 2.4 * (smoothstep(7.7, 8.3, t) - smoothstep(11.6, 13.1, t))
	var dir := _side.rotated(Vector3.UP, a)
	return position + dir * (gap if i == 0 else -gap) * 0.5 * _size() * 1.25


func tick(dt: float) -> void:
	if on:
		return
	if _gone >= 0.0: # they have gone down behind the wall, and the fight goes on there unseen
		_gone += dt
		return
	if not d.until.is_empty() and lv.story.holds(d.until):
		_leave()
		return
	_was = _t
	_t += dt
	if _t >= ROUND:
		_t -= ROUND
		_was = -0.001
	var far := lv.hero.position.distance_to(position)
	var size := _size()
	for i in 2:
		var v := _who[i]
		var before := v.position
		var p := _spot(i, _t)
		p.y = lv.world.floor_at(Vector3(p.x, position.y + 3.0, p.z), 0.0, false).y
		v.global_position = p
		var other := _spot(1 - i, _t)
		v.facing = atan2(other.x - p.x, other.z - p.z)
		v.rotation.y = v.facing
		v.scale = Vector3.ONE * size
		if v.action == "":
			var pace := (v.position - before).length() / maxf(dt, 0.001) / size
			v.play_clip("Walk" if pace > 0.35 else "Idle", 0.2, clampf(pace / 1.4, 0.7, 1.8) if pace > 0.35 else 1.0)
		v.tick_common(dt)
	for b in BLOWS:
		if _was < b[0] and _t >= b[0]:
			_play(_who[b[1]], b[2], 1.0)
			var hit: SliceVanara = _who[1 - b[1]]
			var strong: float = b[4]
			get_tree().create_timer(0.22, false).timeout.connect(func():
				if is_instance_valid(hit) and not on and _gone < 0.0:
					_play(hit, b[3], 1.0)
					SliceBits.of(lv).star(hit.global_position + Vector3(0, 1.3 * size, 0), strong * 2.2 * size, Color(2.6, 1.8, 0.8), 0.12)
					SliceFx.burst(lv, hit.global_position + Vector3(0, 0.3, 0), "dust", Vector3.UP, strong * 2.0 * size)
					lv.audio.play_at("slam", lv.hero.position.lerp(position, 0.12), -16.0 + 14.0 * strong, 0.55)
					if strong > 0.45:
						lv.kick(0.10 + 0.08 * strong))
	_throws(far, size)


func _play(v: SliceVanara, clip: String, rate: float) -> void:
	if v.anim.has_animation(clip):
		v.play_action(clip, rate, 0.08)


## A rock torn out of the crag flies over the city and comes down behind the roofs.
func _throws(_far: float, size: float) -> void:
	if not d.rocks:
		return
	if _was < THROW - 0.9 and _t >= THROW - 0.9:
		_play(_who[0], "Throw", 0.9)
		lv.audio.play_at("roar", lv.hero.position.lerp(position, 0.2), -12.0, 0.7)
	var k := (_t - THROW) / 2.6
	_stone.visible = k >= 0.0 and k < 1.0
	if k >= 0.0 and k < 1.0:
		var from := _who[0].global_position + Vector3(0, 2.1 * size, 0)
		var to := lv.hero.position + _side * (34.0 if fmod(lv.elapsed, 34.0) < 17.0 else -34.0) + Vector3(0, -6.0, 0)
		_stone.global_position = from.lerp(to, k) + Vector3(0, 46.0 * k * (1.0 - k), 0)
		_stone.scale = Vector3.ONE * 1.6
		_stone.rotation = Vector3(k * 9.0, k * 4.0, 0)
	if (_was - THROW) / 2.6 < 1.0 and k >= 1.0:
		lv.audio.play_at("slam", lv.hero.position + _side * 20.0, -5.0, 0.4)
		lv.kick(0.22)


func _leave() -> void:
	_gone = 0.0
	_stone.visible = false
	for v in _who:
		v.visible = false
	_light.visible = false


func recall(m: Dictionary) -> void:
	super(m)
	if not d.until.is_empty() and lv.story.holds(d.until):
		_leave()

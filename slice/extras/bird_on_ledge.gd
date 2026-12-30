extends SliceExtra
## Somebody who sits high up and is seen from below, long before one can speak with him.
##   "look", "size", "tint", "yaw"; "still": clip he is held in at its first picture; "when", "until": facts

var f: SliceVanara


func first() -> Dictionary:
	return {"who": "sampati", "look": "vulture", "tint": "9a8f88", "size": 1.5, "yaw": 180.0, "still": "grow", "when": [], "until": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(d.at[0] - x, d.at[1] - z).length() < 4.0


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	f = SliceVanara.new()
	f.set_meta("who", d.who)
	add_child(f)
	f.setup(d.look, Color(d.tint))
	f.scale = Vector3.ONE * float(d.size)
	f.position = lv.ground(d.at)
	f.rotation.y = deg_to_rad(d.yaw)
	f.facing = f.rotation.y
	hold_still(f, d.still)


## The first picture of a clip, and no more: the bird whose wings are burned.
static func hold_still(g: SliceVanara, clip: String) -> void:
	if g.anim == null or not g.anim.has_animation(clip) or (g.anim.assigned_animation == clip and not g.anim.is_playing()):
		return
	g.anim.play(clip, 0.0, 0.0)
	g.anim.seek(0.0, true)
	g.anim.pause()


func _process(_dt: float) -> void:
	if f and lv and lv.story:
		f.visible = lv.story.holds(d.when) and (d.until.is_empty() or not lv.story.holds(d.until)) and not (lv.in_scene() and lv.hero.position.distance_to(f.position) < 16.0)

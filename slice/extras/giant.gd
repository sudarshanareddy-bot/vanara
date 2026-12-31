extends SliceExtra
## Somebody in his great size stands on a mountain top, seen from the whole land, and the rock gives under his feet.
##   "who", "size", "yaw", "clip"; "when", "until": facts; "quakes": facts while the mountain shakes, every "every" seconds

var f: SliceVanara
var _next := 5.0


func first() -> Dictionary:
	return {"who": "hanuman", "size": 5.0, "yaw": 90.0, "clip": "Idle", "when": [], "until": [], "quakes": [], "every": 9.0}


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	f = SliceVanara.new()
	f.set_meta("who", d.who)
	add_child(f)
	f.setup(d.who, Color.WHITE)
	f.scale = Vector3.ONE * float(d.size)
	f.position = lv.ground(d.at)
	f.rotation.y = deg_to_rad(d.yaw)
	f.facing = f.rotation.y
	f.visible = false


func _process(_dt: float) -> void:
	if f and lv and lv.story: # the scenes up there have a figure of their own
		f.visible = lv.story.holds(d.when) and (d.until.is_empty() or not lv.story.holds(d.until)) and not (lv.in_scene() and lv.hero.position.distance_to(f.position) < 40.0)


func tick(dt: float) -> void:
	if not f.visible:
		return
	f.play_clip(d.clip, 0.4, 0.6) # great limbs move slowly
	if d.quakes.is_empty() or not lv.story.holds(d.quakes):
		return
	_next -= dt
	if _next > 0.0:
		return
	_next = float(d.every) * randf_range(0.8, 1.25)
	lv.kick(0.35)
	lv.audio.play("slam", -8.0)
	var h := lv.hero.position
	for i in 5: # stones come loose round about
		var p := h + Vector3(randf_range(-11, 11), 0, randf_range(-11, 11))
		p.y = lv.height_at(p.x, p.z) + 0.2
		SliceFx.burst(lv, p, "dust", Vector3.UP, randf_range(0.8, 1.6))

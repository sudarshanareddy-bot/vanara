extends SliceExtra
## Somebody flees over the roofs and is never caught: he keeps his lead, waits at every edge until Angada is near, looks
## back, and runs on. It ends where he has no way out.
##   "who": whose body, "way": [[x, z, kind], ...] kind 1: he leaps there; else he runs, "from": facts that set him off,
##   "holds": {"<number of a point>": [facts]} there he waits until they are true,
##   "cuts": [{"at": [x, z, r], "before": number of a point, "says"}]: whoever is there before him cuts him off, and he drops what heals

const LEAD := 6.0
const LOST := 15.0

var runner: SliceVanara
var leg := 0
var _wait := 0.0
var _done_cuts: Array = []
var _off := false


func first() -> Dictionary:
	return {"who": "worker1", "way": [], "from": [], "holds": {}, "cuts": [], "goal": ""}


func begin() -> void:
	runner = SliceVanara.new()
	runner.set_meta("who", d.who)
	add_child(runner)
	runner.setup("runner")
	runner.global_position = _spot(0)
	runner.visible = false


func _spot(i: int) -> Vector3:
	var q: Array = d.way[i]
	return Vector3(q[0], lv.world.floor_at(Vector3(q[0], 60.0, q[1]), 0.0, false).y, q[1])


func tick(dt: float) -> void:
	if on or not lv.story.holds(d.from):
		return
	var h := lv.hero
	if not _off:
		_off = true
		runner.visible = true
		runner.global_position = _spot(leg)
	var far := Vector2(h.position.x - runner.global_position.x, h.position.z - runner.global_position.z).length()
	_cut_off()
	if runner.leaping():
		return
	if _wait > 0.0:
		_wait -= dt
		return
	if leg >= d.way.size() - 1:
		_look(h.position, dt)
		runner.play_clip("Idle", 0.3)
		if far < 11.0 and absf(h.position.y - runner.global_position.y) < 2.5:
			runner.visible = false
			finish()
		return
	var next := _spot(leg + 1)
	var stays: bool = d.holds.has(str(leg)) and not lv.story.holds(d.holds[str(leg)])
	if stays or far > (LOST if _kind(leg + 1) == 1 else LOST + 6.0): # he waits, looks back
		_look(h.position, dt)
		runner.play_clip("Idle", 0.25)
		return
	if _kind(leg + 1) == 1 and leg >= 0 and runner.global_position.distance_to(_spot(leg)) < 0.4:
		if far > LEAD + 2.0:
			_look(h.position, dt)
			runner.play_clip("Idle", 0.25)
			return
		var there := next
		leg += 1
		runner.leap(there, 0.0, clampf(runner.global_position.distance_to(there) / 10.0, 0.55, 1.0))
		lv.audio.play_at("swing0", runner.global_position, -6.0, 1.2)
		return
	var to := (next - runner.global_position) * Vector3(1, 0, 1)
	if to.length() < 0.3:
		leg += 1
		runner.global_position = next
		return
	var pace := clampf(remap(far, 3.0, 13.0, 9.0, 4.6), 4.6, 9.0)
	_look(next, dt * 2.0)
	var p := runner.global_position + to.normalized() * minf(pace * dt, to.length())
	p.y = lv.world.floor_at(p + Vector3(0, 1.2, 0), 0.4, false).y
	runner.global_position = p
	runner.play_clip("Jog_Fwd", 0.2, pace / 4.6)


func _kind(i: int) -> int:
	return int(d.way[i][2]) if d.way[i].size() > 2 else 0


func _look(at: Vector3, dt: float) -> void:
	var to := at - runner.global_position
	if Vector2(to.x, to.z).length() > 0.2:
		runner.rotation.y = lerp_angle(runner.rotation.y, atan2(to.x, to.z), clampf(dt * 8.0, 0, 1))
		runner.facing = runner.rotation.y


func _cut_off() -> void:
	var p := lv.hero.position
	for i in d.cuts.size():
		var c: Dictionary = d.cuts[i]
		if i in _done_cuts:
			continue
		if leg >= int(c.before):
			_done_cuts.append(i)
		elif Vector2(p.x - c.at[0], p.z - c.at[1]).length() < c.at[2] and lv.hero.mover.grounded() and p.y > lv.height_at(p.x, p.z) + 2.0:
			_done_cuts.append(i)
			_wait = 1.2
			runner.play_action("Hit_Chest")
			lv.hero.heal_left += 40.0
			SliceFx.burst(lv, p + Vector3(0, 1, 0), "gold", Vector3.UP, 0.6)
			lv.audio.play("bell", -8.0)
			lv.hud.toast(c.says)


func sign_at() -> Vector3:
	return runner.global_position if runner else super()


## He fell: the other waits for him where he lost him.
func again() -> void:
	_wait = 0.0


func memory() -> Dictionary:
	return super().merged({"leg": leg})


func recall(m: Dictionary) -> void:
	super(m)
	leg = int(m.get("leg", 0))
	if on:
		runner.visible = false

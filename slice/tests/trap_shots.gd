extends "res://slice/tests/fight_shots.gd"
## Films lifting, carrying, throwing and every trap, through the real buttons.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-traps scene=lift,throw,bodies,pit,snare,netted,log,darts,fire,rocks,own,bait [what=stone,log] [quick|near|clip] [every=4] [size=640x360]
## "sign": only how each trap of the level looks before anyone has touched it.

const OPEN := Vector3(1, 0, 31) ## the first camp, once it is empty
const A := Vector3(-8, 0, 4) ## open ground, away from the talk at the start


func _kinds(all: Array) -> Array:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("what="):
			return Array(a.substr(5).split(","))
	return all


func _here(at := A) -> void:
	await _spot(lv.ground([at.x, at.z]))
	h.invuln = 0.0


func _lift() -> void:
	for kind_ in _kinds(["stone", "boulder", "log", "pot", "firepot"]):
		await _here()
		h.facing = PI * 0.9
		lv.loose.lay(kind_, lv.ground([A.x + sin(h.facing), A.z + cos(h.facing)]))
		print("lift %s from frame %d" % [kind_, n])
		await _wait(0.2)
		await _press("s_interact")
		await _wait(1.0)
		await _hold(Vector3(-0.3, 0, -1).normalized(), 0.8)
		await _press("s_interact")
		await _wait(0.4)


func _throw() -> void:
	_no_traps()
	for kind_ in _kinds(["stone", "boulder", "log", "pot", "firepot"]):
		await _here(OPEN)
		var to := Vector3(1, 0, 1).normalized()
		h.facing = atan2(to.x, to.z)
		lv.loose.lay(kind_, h.position + to)
		_foe(lv.ground([OPEN.x + 5.0, OPEN.z + 5.0]), 90.0)
		_foe(lv.ground([OPEN.x + 6.4, OPEN.z + 4.6]), 90.0)
		print("throw %s from frame %d" % [kind_, n])
		await _press("s_interact")
		await _wait(1.0)
		await _press("s_attack")
		await _wait(1.6)


## What an earlier scene has laid would be in the way.
func _no_traps() -> void:
	for tr in lv.traps.all.duplicate():
		if tr.mine or tr.id == "snare8":
			lv.traps.all.erase(tr)
			tr.queue_free()


func _bodies() -> void:
	_no_traps()
	await _here(OPEN)
	var d := _foe(h.position + Vector3(0, 0, 1.2), 50.0)
	d.state = "guard"
	d.facing = 0.0
	d._goal_yaw = 0.0
	h.facing = 0.0
	h.crouch(true)
	await _wait(0.2)
	await _press("s_interact")
	await _wait(2.6)
	print("lies from frame ", n, " tip ", lv.tip)
	h.mover.place(d.position + Vector3(0.9, 0, -0.6))
	h.position = h.mover.pos
	await _press("s_interact")
	await _wait(1.0)
	print("carried from frame ", n)
	await _hold(Vector3(1, 0, 0.2).normalized(), 1.2)
	await _press("s_attack")
	await _wait(1.4)


func _trap(kind_: String) -> SliceTrap:
	lv.traps.clear()
	return lv.traps.all.filter(func(q): return q.d.kind == kind_ and q.state == "set")[0]


func _sign() -> void:
	for tr in lv.traps.all:
		_clear()
		await _here(tr.at + Vector3(-2.2, 0, -3.0))
		h.crouch(true)
		h.facing = 0.6
		await _wait(1.2)
		print(tr.id, " to frame ", n)


func _pit() -> void:
	var tr := _trap("pit")
	await _here(tr.at + Vector3(0, 0, -4.5))
	await _hold(Vector3(0, 0, 1), 0.8)
	await _wait(1.0)
	await _press("s_jump", 1, Vector3(0, 0, -1))
	await _wait(0.35)
	await _press("s_jump", 1, Vector3(0, 0, -1))
	await _hold(Vector3(0, 0, -1), 0.9)
	print("knocked in from ", n)
	foe = _foe(tr.at + Vector3(0, 0, -2.2), 60.0)
	h.facing = 0.0
	await _wait(0.3)
	foe.take_hit(3.0, h.position, 2.2, "down")
	await _wait(1.6)


func _snare() -> void:
	var tr := _trap("snare")
	await _here(tr.at + Vector3(0, 0, -3))
	await _hold(Vector3(0, 0, 1), 0.5)
	await _wait(0.8)
	for i in 7:
		await _press("s_interact")
		await _wait(0.12)
	await _wait(0.8)


func _netted() -> void:
	lv.traps.clear()
	await _here(OPEN + Vector3(0.6, 0, 3.6))
	var tr: SliceTrap = lv.traps.add({"kind": "snare", "at": [OPEN.x, OPEN.z]}, "snare8")
	h.facing = PI
	var d := _foe(tr.at + Vector3(0, 0, -3.0), 90.0)
	d.cd = 999.0
	await _wait(2.6)
	await _press("s_attack")
	await _wait(1.0)


func _log() -> void:
	var tr := _trap("log")
	await _here(tr.at + Vector3(0.6, 0, -1.6))
	await _hold(Vector3(-0.12, 0, 1).normalized(), 0.5)
	await _wait(0.5)
	await _press("s_jump")
	await _wait(1.4)


func _darts() -> void:
	var tr := _trap("darts")
	await _here(tr.pad + Vector3(2.6, 0, -2.2))
	await _hold(Vector3(-0.76, 0, 0.64), 0.65)
	await _wait(1.6)


func _fire() -> void:
	var tr := _trap("fire")
	await _here(tr.at + Vector3(-3.5, 0, -2.6))
	tr._c = 1.5
	await _wait(3.6)
	await _press("s_jump", 1, Vector3(0, 0, 1))
	await _hold(Vector3(0, 0, 1), 0.7)
	await _wait(0.5)


func _rocks() -> void:
	var tr := _trap("rocks")
	await _here(tr.peg + Vector3(0.6, 0, -0.7))
	var d := _foe(tr.at, 100.0)
	d.state = "guard"
	h.facing = -0.8
	h.crouch(true)
	await _wait(0.6)
	print("tip ", lv.tip)
	await _press("s_interact", 14)
	await _wait(1.6)


func _own() -> void:
	for id in _kinds(["vine_snare", "bamboo_spikes", "rockfall"]):
		_no_traps()
		await _here(OPEN)
		lv.bag.d.traps[id] = 1
		lv.bag.d.trap = id
		h.facing = 0.8
		print("%s from frame %d" % [id, n])
		await _press("s_trap")
		await _wait(1.4)
		await _hold(Vector3(-1, 0, -1).normalized(), 0.6)
		var tr: SliceTrap = lv.traps.all.back()
		var d := _foe(tr.at + Vector3(3, 0, 3), 120.0)
		d.facing = -2.3
		await _wait(2.2)


func _bait() -> void:
	_no_traps()
	await _here(OPEN)
	lv.bag.d.traps.mango_bait = 1
	lv.bag.d.trap = "mango_bait"
	await _press("s_trap")
	await _wait(1.2)
	var tr: SliceTrap = lv.traps.all.back()
	await _here(tr.at + Vector3(-6, 0, -3))
	h.crouch(true)
	var d := _foe(tr.at + Vector3(3.6, 0, 3.6), 60.0)
	d.state = "guard"
	d.home = d.position
	await _wait(7.0)

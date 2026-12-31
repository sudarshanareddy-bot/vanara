class_name SliceFaceTaker
extends SliceArts
## Vajradamshtra, who takes one face after another (The Stealer of Faces). Every face fights as its owner does and is beaten
## in its own way; in the end he has none left, and there is only the diamond. His ground: extras/mirror_shrine.gd.
##   move "mask"   {"wears": {poly, right, tall}, "says"}: he draws a face over his own like a cloth. {} = his own
##   move "fires"  (hurl): what falls on dry stone goes on burning ("stays" seconds), what falls into water dies. Stand in the water,
##                 and the steam blinds him
##   move "copies" with "glint": only the real one has light at his feet, where the water shows what he is
##   stage "cracks": his skin is diamond; a blow parried cracks it, "times" of them break it

var yard: SliceMirrorShrine
var _burning: Array = [] ## {node, at, t}
var _wet := 0 ## fires of this throw that went out
var _bite_t := 0.0
var _cracked := 0


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super.prepare(p, a, from_stage)
	for x in level.extras:
		if x is SliceMirrorShrine:
			yard = x
	if yard:
		yard.flood(from_stage >= 2, 0.1)
	if level.story.holds(["extra:wrong_laghu"]) and from_stage == 0: # he has struck first, and it has made him bold
		quick *= 1.14
	if level.story.holds(["extra:charm"]):
		_n_less = 2


var _n_less := 0 ## whoever has found Chapala's charm knows at once that some of them can't be her


func _clean() -> void:
	super()
	for f in _burning:
		if is_instance_valid(f.node):
			f.node.queue_free()
	_burning.clear()


func _every_frame(dt: float) -> void:
	super(dt)
	_bite_t -= dt
	for f in _burning.duplicate():
		f.t -= dt
		if f.t <= 0.0 or yard and yard.wet(f.at):
			_burning.erase(f)
			f.node.queue_free()
		elif _bite_t <= 0.0 and level.hero.mover.grounded() and _flat_far(level.hero.position, f.at) < 1.3:
			_bite_t = 0.8
			level.hero.take_hit(5.0, f.at)
	if state == "among" and move.has("glint") and fmod(st_t, 0.09) < dt:
		SliceBits.of(level).throw("glow", 3, position + Vector3(0, 0.12, 0), {"spread": 70.0, "speed": [0.3, 1.5], "round": 0.6, "high": 0.2, "fall": -0.5, "life": [0.4, 0.9], "size": [0.06, 0.15], "colours": [Color(1.2, 2.0, 3.2), Color(2.4, 2.6, 3.0)]})


# ------------------------------------------------------------------ a new face
func _go_mask() -> void:
	move_name = "mask"
	_struck = false
	_set_state("mask")
	play_action("Boss_Cast", 1.2, 0.12)
	level.audio.play_at("growl0", position, -4.0, 1.7)


func _on_mask(dt: float, to: Vector3, _dist: float) -> void:
	turn_towards(to, dt, 6.0)
	if st_t > 0.55 and not _struck:
		_struck = true
		stop_action()
		_wear(move.get("wears", {}))
		SliceDread.veil(level, position, tall() * 0.9, Color(0.7, 0.9, 1.3), 0.7)
		if move.has("says"):
			level.hud.toast(move.says)
		play_clip("idle", 0.0)
	if st_t > 1.1:
		_over(0.2)


# ------------------------------------------------------------------ Nila's fires
func _go_fires() -> void:
	_wet = 0
	_go_hurl()


func _drop(at: Vector3, what: String, r: float, much: float, secs: float, from: Vector3) -> void:
	super(at, what, r, much, secs, from)
	if what == "fire":
		_things[-1]["left"] = true


func _fly_things(dt: float) -> void:
	var due: Array = _things.filter(func(q): return q.has("left") and q.t + dt >= q.secs)
	for q in due:
		if yard and yard.wet(q.to): # it hisses, and is gone
			_things.erase(q)
			q.mark.fade()
			q.node.queue_free()
			_wet += 1
			yard.steam(q.to)
			if _wet >= 2 and state in ["hurl", "recover", "chase"]:
				_put_down()
				level.hud.toast("His fires die in the water, and the steam blinds him! Strike")
				open_up(3.2, "steam")
		elif move.has("stays") or not yard:
			var n := SliceFx.fire(0.9, false)
			level.add_child(n)
			n.position = q.to
			_burning.append({"node": n, "at": q.to, "t": float(plan.moves.fires.get("stays", 6.0))})
	super(dt)


# ------------------------------------------------------------------ halfway: he breaks the old wall, and the water comes
func _turn_stage() -> void:
	super()
	_clean()
	if stage == 2 and yard:
		yard.flood(true, 2.6)
	_cracked = 0


# ------------------------------------------------------------------ many Chapalas
func _go_copies() -> void:
	move = move.duplicate()
	move.count = maxi(2, int(move.count) - _n_less)
	super()


# ------------------------------------------------------------------ the diamond
func turned_aside(clean: bool, from: Vector3) -> void:
	super(clean, from)
	if guard.is_empty() or not "parry" in guard.by or broken > 0.0:
		return
	_cracked += 2 if clean else 1
	SliceBits.of(level).throw("shard", 26, position + Vector3(0, tall() * 0.6, 0), {"spread": 90.0, "speed": [2.0, 6.0], "round": 0.5, "fall": 12.0, "life": [0.5, 1.1], "size": [0.07, 0.2], "spin": 2.0, "colours": [Color(0.7, 0.9, 1.3), Color(1.4, 1.6, 2.0)]})
	level.audio.play_at("bell", position, 0.0, 1.9)
	if _cracked >= int(guard.get("cracks", 4)):
		_cracked = 0
		break_guard()
		open_up(2.6, "guard")
	else:
		level.hud.toast("The diamond cracks where you turned his blade")

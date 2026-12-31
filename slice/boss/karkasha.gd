class_name SliceKarkasha
extends SliceArts
## Karkasha, who leads the hunters: a man, and everything he does a man can do. His question: where will he come from?
## He throws a clay pot of wet leaves and pitch before his feet, and the smoke hides him while he runs round behind
## Angada ("step"). He catches him with a rope ("pull"), and throws burning pitch ("coals"). Half way he sets his axe alight.
## He gets away in the end, in the smoke of his last pots. The second fight with him, in the dark yard, is slice/boss/vikarala.gd
## (file karkasha2). Numbers: tools/levels/bosses.py.

const THROW := 0.62 ## seconds from his arm going up until the pot bursts

var _pot := -1.0


func _vanish() -> void:
	if _pot >= 0.0:
		return
	_pot = 0.0
	_clear_marks()
	_glint = false
	_set_state("pots")
	_attack_clip("Boss_Throw")
	_once("pot", "A smoke pot! He'll come out of it behind you")


func _on_pots(dt: float, to: Vector3, _dist: float) -> void:
	turn_towards(to, dt, 8.0)
	_pot += dt
	if _pot < THROW:
		return
	level.audio.play_at("impact", position, -4.0, 1.5)
	SliceFx.burst(level, position + forward() * 0.8 + Vector3(0, 0.2, 0), "stones", Vector3.UP, 0.4) # the shards
	super._vanish()
	_pot = -1.0
	_puff(2.6)
	for p in _false: # it drifts all over the place: that is what he runs through
		SliceFx.burst(level, p + Vector3(0, 0.6, 0), "smoke", Vector3.UP, 1.8)


func _axe_burns() -> bool:
	return true

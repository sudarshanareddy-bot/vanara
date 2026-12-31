class_name SliceCharioteer
extends SliceArts
## Indrajit before the gate: nobody has ever made him set foot on the ground. He fights from the chariot to the end.
## His arrows sent back, blows on the wheels, or a stone in his way break it. Once: a wheel cracks, the horses shy, and he
## drives harder. Twice: the chariot is matchwood and the fight is over (his end is "smoke").

var _cracked := false


func _thrown_down() -> void:
	_clear_marks()
	if not _cracked:
		_cracked = true
		stage = mini(stage + 1, plan.stages.size() - 1)
		hp = max_hp * float(plan.stages[stage].from)
		quick = float(plan.stages[stage].get("quick", 1.0))
		_wheel = float(move.get("wheel", 6))
		level.kick(0.7)
		level.ground_impact(position, 1.6)
		level.hud.toast(plan.stages[stage].get("says", "The wheel is cracked!"), true)
		open_up(move.get("open", 3.4), "fall")
		return
	var at := chariot.global_position
	chariot.queue_free()
	chariot = null
	var w := SliceProps.make("wreck")
	level.add_child(w)
	w.global_position = Vector3(at.x, level.height_at(at.x, at.z), at.z)
	w.rotation.y = facing
	level.ground_impact(at, 2.4)
	level.kick(0.9)
	SliceBits.of(level).throw("shard", 80, at + Vector3(0, 1.0, 0), {"spread": 90.0, "speed": [3.0, 9.0], "fall": 14.0, "life": [0.9, 1.7], "size": [0.1, 0.4], "spin": 3.0, "colours": [Color(0.2, 0.11, 0.06), Color(0.62, 0.32, 0.12)]})
	position = level.world.collide(position - forward() * 2.4, radius).p
	_to_his_knees()

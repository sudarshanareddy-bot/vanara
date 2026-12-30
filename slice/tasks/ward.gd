class_name SliceWard
extends Node3D
## Something rakshasas want to break or somebody they want to hurt: a lamp to
## defend, a villager on the road. They go for it unless Angada stands in
## their way (demon.gd `prey`).

signal struck(share: float)
signal fell

var hp := 100.0
var max_hp := 100.0
var radius := 0.6
var down := false
var last_hit := -99.0 ## seconds, for the bar at its foot (hud.gd)
var spared := false ## a child: nobody strikes at him, and no arrow finds him
var tells := true ## whoever goes for this knows where Angada is, too


func setup(health: float, wide: float) -> SliceWard:
	max_hp = health
	hp = health
	radius = wide
	return self


func hit(dmg: float) -> void:
	if down:
		return
	hp = maxf(hp - dmg, 0.0)
	last_hit = Time.get_ticks_msec() / 1000.0
	struck.emit(hp / max_hp)
	if hp <= 0.0:
		down = true
		fell.emit()


func mend(share := 1.0) -> void:
	hp = minf(max_hp, maxf(hp, 0.0) + max_hp * share)
	down = false

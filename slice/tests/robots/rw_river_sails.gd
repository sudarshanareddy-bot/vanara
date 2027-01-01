extends RefCounted
## The River of Sails for the honest robot, only as far as the boat: he speaks with the boatwoman from the quay, as a player does.

const STEPS := ["t_boat"]

var walker: Variant
var t: Node
var lv: SliceLevel
var h: SliceHero


func solve(_w: Variant, m: SliceTask) -> void:
	await walker._go(Vector3(-17.66, 0, -0.96), 1.0)
	var until := lv.elapsed + 30.0
	while not m.done and lv.elapsed < until:
		await walker._press("s_interact")
		await t._frames(6)

class_name SliceKid
extends Node3D
## A child of the vanaras who has to be carried: he stands and shivers where he
## waits, and sits on the arms of the one who carries him.

const SEAT := 0.30 ## how high he sits above his heels

static var _made := 0

var who: SliceVanara
var _nth := 0


func _ready() -> void:
	_nth = _made
	_made += 1
	who = SliceVanara.new()
	who.set_meta("who", "child")
	add_child(who)
	who.setup("runner", [Color("e0c8a8"), Color("c8a080"), Color("ffffff")][_nth % 3])
	who.scale = Vector3.ONE * [1.0, 0.88, 0.94][_nth % 3]
	who.anim.seek(_nth * 0.7, true)


func carried(yes: bool) -> void:
	if who == null:
		return
	who.play_clip("Sitting_Idle" if yes else "Idle", 0.25)
	who.position.y = -SEAT if yes else -0.11 # the thing he counts as lies a little above the ground
	who.rotation.y = PI * 0.62 if yes else 0.0 # sideways, his shoulder against the chest that holds him

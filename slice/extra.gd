class_name SliceExtra
extends Node3D
## A mechanic that only one level needs, in a file of its own: slice/extras/<name>.gd extends this one. The level's
## file names it: "extras": [{"do": "<name>", "id": "...", "at": [x, z], ...}]. So nobody edits level.gd for one level.
## An extra with an id can open pieces and "solve" steps like any puzzle piece: "opens": [names], then set on = true.

var lv: SliceLevel
var d := {} ## its lines in the level's file
var id := ""
var on := false ## has it done its part? Gates, doors and "solve" steps ask this


## What the file may leave out.
func first() -> Dictionary:
	return {}


## Everything is there, Angada too. Build it here; lv.world.add_box, add_limb and add_perch make it solid.
func begin() -> void:
	pass


## Every frame while the game runs; not while the story speaks.
func tick(_dt: float) -> void:
	pass


## He was set back to a lamp or the level goes on from a save: what is done stays done, the rest starts anew.
func again() -> void:
	pass


## Where the sign over the goal hovers while something still waits for this.
func sign_at() -> Vector3:
	return global_position


static func make(level: SliceLevel, q: Dictionary) -> SliceExtra:
	var path := "res://slice/extras/%s.gd" % q.get("do", "")
	if not ResourceLoader.exists(path):
		push_error("No extra called '%s' in slice/extras" % q.get("do", ""))
		return null
	var x: SliceExtra = load(path).new()
	x.lv = level
	x.d = SlicePlan.filled(q, SlicePlan.filled(x.first(), {"id": "", "at": [0, 0], "opens": []}))
	x.id = x.d.id
	x.name = "Extra_%s_%s" % [q.do, x.id]
	return x

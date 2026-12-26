class_name SliceRehearsal
extends Node3D
## Before the level begins, everybody who will appear in it has been made once and
## drawn once, too small to be seen, so that nobody's first entrance holds the
## picture up. Then these copies go.

const TINY := 0.0008

var lv: SliceLevel
var _kinds := {}
var _looks := {}
var _alike := {} ## who stands there under another's look: {name: look}
var _drawn := 0


static func of(level: SliceLevel) -> void:
	SliceWarm._held.clear() # the last level's
	var r := SliceRehearsal.new()
	r.lv = level
	r.name = "Rehearsal"
	level.add_child(r)
	r._gather(level.plan.d)
	r._make()


## Everyone named anywhere in the level's file: guards, waves, passers-by, the casts of its scenes.
func _gather(q: Variant) -> void:
	if q is Array:
		for x in q:
			_gather(x)
	elif q is Dictionary:
		for k in q:
			var v: Variant = q[k]
			if k == "kind" and v is String:
				_kind(v)
			elif k == "kinds" and v is Array:
				for w in v:
					if w is String:
						_kind(w)
			elif k == "look" and v is String:
				_looks[v] = q.get("tint", "ffffff")
				if q.get("who", "") is String and q.get("who", "") != "":
					_alike[q.who] = v
			elif k == "cast" and v is Dictionary:
				for id in v:
					if not v[id].has("look") and id != "angada":
						_looks[id] = v[id].get("tint", "ffffff")
			_gather(v)


func _kind(word: String) -> void:
	var k := SlicePlan.rakshasa(word)
	if SlicePlan.RAKSHASAS.has(word) or k in SlicePlan.RAKSHASAS.values():
		_kinds[k] = true


func _make() -> void:
	for k in _kinds:
		var d := SliceDemon.new()
		add_child(d)
		d.setup(lv, k)
		d.visible = true
		d.process_mode = Node.PROCESS_MODE_DISABLED
	for look in _looks:
		var n: Node3D = null
		if look.begins_with("chariot:"):
			n = SliceChariot.new(look.get_slice(":", 1))
			add_child(n)
		elif look.begins_with("prop:"):
			n = SliceProps.make(look.get_slice(":", 1))
			add_child(n)
		elif SliceVanara.LOOKS.has(look):
			var v := SliceVanara.new()
			add_child(v)
			v.setup(look, Color(_looks[look]))
			n = v
		elif look in ["arrow", "lamp", "armlet", "peak"]:
			var stage := SliceScene.new()
			add_child(stage.call("_" + look))
			stage.free()
	for who in _alike:
		if SliceVanara.LOOKS.has(_alike[who]):
			var v := SliceVanara.new()
			v.set_meta("who", who)
			add_child(v)
			v.setup(_alike[who], Color(_looks[_alike[who]]))
	scale = Vector3.ONE * TINY


func _process(_dt: float) -> void:
	if lv.cam == null:
		return
	global_transform = Transform3D(Basis().scaled(Vector3.ONE * TINY), lv.cam.global_position - lv.cam.global_basis.z * 1.5)
	_drawn += 1
	if _drawn > 8:
		SliceWarm.hold(self)
		queue_free()

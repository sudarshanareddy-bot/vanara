class_name PolySecondHand
extends SliceLimbs
## Brings Angada's left fist onto the shaft in two-handed blows. The blows were made for the arms
## of his first body; arms of another length end a little beside the weapon.

const NEAR := 0.16 ## metres from the shaft: closer than this the fist goes onto it
const FAR := 0.28 ## and from here on it is left alone: a blow with one hand
const SHAFT := {"gada": [-0.27, 0.33], "spear": [-0.85, 0.85], "hammer": [-0.4, 0.5], "club": [-0.25, 0.2]} ## where it can be held, from the right fist

var hero: SliceHero
var gap := 0.0 ## how far beside it the fist was, for checks
var _closed := false


static func give(h: SliceHero) -> void:
	var m := PolySecondHand.new()
	m.name = "SecondHand"
	m.hero = h
	h.skel.add_child(m)


func _process_modification_with_delta(_dt: float) -> void:
	gap = 0.0
	var fingers := get_skeleton().get_node_or_null("PolyFingers") as PolyFingers
	if fingers and _closed:
		fingers.ask.L = ""
	_closed = false
	var a := hero.arsenal
	if not hero.attacking() or not SHAFT.has(a.held) or a._hands_free:
		return
	var sk := get_skeleton()
	var shaft := sk.get_bone_global_pose(sk.find_bone("DEF-hand.R")) * a.grip * (a.models[a.held].get_meta("hold", Transform3D()) as Transform3D)
	var wrist := sk.get_bone_global_pose(sk.find_bone("DEF-hand.L"))
	var fist := wrist * a.left.position
	var along := shaft.basis.y.normalized()
	var ends: Array = SHAFT[a.held]
	var at := shaft.origin + along * clampf((fist - shaft.origin).dot(along), ends[0], ends[1])
	gap = fist.distance_to(at)
	var k := 1.0 - smoothstep(NEAR, FAR, gap)
	if k > 0.0:
		if fingers and k > 0.5: # and closes round it
			fingers.ask.L = "grip"
			_closed = true
		_reach(sk, CHAINS["hand.L"], wrist.origin + at - fist, k, Vector3.ZERO, true, Vector3.UP)

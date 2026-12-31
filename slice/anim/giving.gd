class_name SliceGiving
extends RefCounted
## Things done with both hands in the great scenes: an armlet is fastened, a garland goes from neck to neck,
## a cloth is unwrapped, a rope is hauled, a ring is drawn from a finger. Made like slice/anim/shared.gd,
## from each one's own way of standing; WHO says who has which. Hands that touch somebody else are set by
## the scene ("hands": "fasten:", "neck:", "shoulders:", "hand:", slice/theatre/scene.gd).
##   Fasten_Out > Fasten > Fasten_Back        both hands at the upper arm of one who stands before him
##   Garland_Off > Garland_Hold               from his own neck, over his head, before him
##   Garland_On, Garland_On_Low (he kneels)   from there over the other's head and down on his shoulders; the hands let go at 1.9 s times his "slow"
##   Shoulders_Out > Shoulders > Shoulders_Back    both hands on somebody's shoulders
##   Step_In                                  first the left foot into a sandal, then the right one
##   Hand_Out > Hand > Hand_Back              his right hand goes to the hand of one who stands beside him
##   Uncover     the cloth is drawn off what stands before him      Unwrap    what lies in the left hand, the right one opens the cloth
##   Weigh, Stroke      a very small mace in the right hand         Measure_Out > Measure > Measure_Back   a flat hand on the head of one who stands
##   Scratch     a line in the rock at the height of a head          Strap     he pulls at a strap that is tight already
##   Haul        a rope, hand over hand      Tear    he tears a garland off      Shake   he shakes one who lies before him by the shoulder
##   Ring_Off > Ring_Hold       Ring_Low   he puts it into the hands of one who kneels       Knees_Brow > Knees_Brow_Stay    what he holds lies against his forehead
##   Open_Hand > Open_Hand_Stay     a fist before him, and it opens      Mace_Up > Mace_Up_Stay     the mace to the sky
##   Sit_Lay     sitting, she lays something small on the ground     Sit_Eat     a piece of bread
##   Loll > Loll_Talk, Loll_Down > Loll_Sleep, Loll_Up > Loll_Sat    half lying on thing "couch", a cup in the right hand; he lies down; he wakes and sits up (stand 0.2 m high)
##   Cup_Take > Cup_Hold, Cup_Down     he bends to the sleeper, takes the cup, sets it on the floor
##   Palm > Palm_Stay   a flat hand held out into the rain     Clap_Once    two hands, one clap
##   Doze > Doze_Wake > Doze_Sit, Doze_Up    the old bear sits against a rock, both hands on his staff, asleep; he looks up; he gets up by his staff
##   Spear_Draw > Spear_Hold > (Spear_Break) > Spear_Apart    on his knees he draws a spear out of what lies before him, holds it across, breaks it
##   Mask_Take > Mask_Off > Mask_Hold    both hands take a mask from the face of one as tall as he; he holds it before him      Kneel_Set   he kneels already and lays it down
##   Knot        a knot in a cord round his own left wrist
##   Cover_Eyes > Cover_Eyes_Stay, Eyes_Free     both hands over his eyes; they come away      Drink    out of both hands      Look_Up
##   Grief       standing beside the dead: feet close, one hand over the other, low, the head down (Grief_Stay: from the start)
##   Tip_Back    a pack that is too heavy nearly pulls him over      Veena   sitting, with the instrument across the lap

const WHO := {
	"rama": ["Fasten", "Garland", "Shoulders", "Step_In", "Ring", "Spear", "Open_Hand"],
	"mainda": ["Loll", "Cover_Eyes", "Eyes_Free"],
	"nila": ["Cover_Eyes", "Eyes_Free"],
	"chapala": ["Cover_Eyes", "Eyes_Free", "Grief"],
	"sita": ["Garland", "Sit_Lay", "Sit_Eat"],
	"tara": ["Hand", "Uncover", "Veena", "Grief"],
	"sugriva": ["Unwrap", "Strap", "Tear", "Haul", "Scratch", "Measure", "Loll", "Grief"],
	"shuka": ["Palm", "Bench_Palm", "Clap_Once"],
	"angada": ["Knot", "Cup", "Kneel_Lay", "Palm", "Weigh", "Stroke", "Measure", "Scratch", "Haul", "Shake", "Open_Hand", "Mace_Up", "Unwrap", "Hand", "Mask", "Kneel_Set", "Kneel_Keep", "Loll", "Sit_Eat", "Cover_Eyes", "Eyes_Free", "Grief"],
	"hanuman": ["Knees_Brow", "Haul", "Sit_Eat", "Drink", "Cover_Eyes", "Eyes_Free"],
	"jambavan": ["Doze", "Cover_Eyes", "Eyes_Free"],
	"laghu": ["Tip_Back", "Knot", "Drink"],
	"sushena": ["Look_Up"],
	"laghu_lame": ["Tip_Back", "Haul", "Sit_Eat", "Drink", "Look_Up", "Cover_Eyes", "Eyes_Free"],
	"lakshmana": ["Shoulders"],
}


static func _o(a: Dictionary, b: Dictionary) -> Dictionary:
	return a.merged(b, true)


static func of(who: String, stand: Dictionary, all_do: Dictionary, how := {}) -> Dictionary:
	if not WHO.has(who):
		return {}
	var h: Dictionary = SliceShared.PLAIN.merged(how, true)
	var s: float = h.slow
	var rest := SliceShared._whole(stand)
	var c := {}
	# ---- grief: nothing proud in it, no hand on a hip
	var grief := {"hip": [0.0, -0.035, 0.0], "hr": [0, 3, 0], "cr": [0, 12, 0], "look": [0, 26, 0], "rh": [-0.05, -0.49, 0.24], "lh": [0.045, -0.465, 0.255],
		"ra": [0.6, -0.75, 0.2, 0.1, 0.0, -1.0, 1], "la": [-0.6, -0.75, 0.2, -0.1, 0.0, -1.0, 1], "re": [-0.9, -0.1, -0.4], "le": [0.9, -0.1, -0.4],
		"rf": [-0.11, 0.0, -10, 0, 0], "lf": [0.11, 0.02, 12, 0, 0], "rk": [-0.1, 0, 1], "lk": [0.1, 0, 1]}
	c["Grief"] = {"then": "Grief_Stay", "at": [[0.0, rest], [1.6 * s, _o(rest, grief)]]}
	c["Grief_Stay"] = {"loop": 8.4, "at": [[0.0, _o(rest, grief)], [4.2, _o(rest, _o(grief, {"look": [0, 29, 0], "cr": [0, 14, 0]}))]]}
	# ---- an armlet: the fingers have something to do, the hands stay
	var fasten := {"cr": [-6, 5, 0], "hr": [-2, 3, 0], "look": [-14, 15, 0], "rh": [-0.20, -0.13, 0.45], "lh": [0.02, -0.13, 0.47], "ra": [0.55, 0.25, 0.9, 0.9, 0.0, -0.5, 1], "la": [-0.55, 0.25, 0.9, -0.9, 0.0, -0.5, 1], "op": [0.45, 0.45], "re": [-1.0, -0.5, -0.1], "le": [1.0, -0.5, -0.1]}
	SliceShared._ways(c, "Fasten", ["Out", "", "Back"], rest, _o(rest, fasten), 1.0 * s, 1.0 * s, 4.0, [[0.5, {"rh": [-0.24, -0.26, 0.38], "lh": [0.16, -0.26, 0.38], "look": [-4, 12, 0]}]])
	c["Fasten"] = {"loop": 3.6, "at": [[0.0, _o(rest, fasten)], [0.9, _o(rest, _o(fasten, {"op": [0.25, 0.5], "look": [-15, 17, 1]}))], [1.8, _o(rest, _o(fasten, {"op": [0.5, 0.25]}))], [2.7, _o(rest, _o(fasten, {"op": [0.3, 0.3], "look": [-13, 16, -1]}))]]}
	# ---- a garland
	var hold := {"cr": [0, 3, 0], "look": [0, 12, 0], "rh": [-0.13, -0.16, 0.42], "lh": [0.13, -0.16, 0.42], "ra": [0.25, 0.25, 0.9, 0.5, 0.8, 0.0, 1], "la": [-0.25, 0.25, 0.9, -0.5, 0.8, 0.0, 1], "op": [0.45, 0.45], "re": [-0.9, -0.7, -0.2], "le": [0.9, -0.7, -0.2]}
	var up := {"rh": [-0.17, 0.40, 0.20], "lh": [0.17, 0.40, 0.20], "ra": [0.25, 0.9, 0.2, 0.8, 0.0, -0.4, 1], "la": [-0.25, 0.9, 0.2, -0.8, 0.0, -0.4, 1], "op": [0.35, 0.35], "re": [-1, 0, 0.2], "le": [1, 0, 0.2]}
	c["Garland_Off"] = {"then": "Garland_Hold", "at": [[0.0, rest],
		[0.9 * s, _o(rest, {"cr": [0, 5, 0], "look": [0, 15, 0], "rh": [-0.14, 0.02, 0.20], "lh": [0.14, 0.02, 0.20], "ra": [0.3, 0.85, 0.1, 0.7, 0.0, -0.8, 1], "la": [-0.3, 0.85, 0.1, -0.7, 0.0, -0.8, 1], "op": [0.4, 0.4], "re": [-1.0, -0.5, 0.0], "le": [1.0, -0.5, 0.0]})],
		[1.7 * s, _o(rest, _o(up, {"cr": [0, 9, 0], "look": [0, 26, 0]}))], [2.7 * s, _o(rest, hold)]]}
	c["Garland_Hold"] = SliceShared._loop(_o(rest, hold), 6.0)
	c["Garland_On"] = {"then": "Idle", "at": [[0.0, _o(rest, hold)],
		[1.0 * s, _o(rest, _o(up, {"cr": [0, 4, 0], "look": [0, 0, 0], "rh": [-0.18, 0.36, 0.46], "lh": [0.18, 0.36, 0.46]}))],
		[1.7 * s, _o(rest, _o(up, {"cr": [0, 6, 0], "look": [0, 4, 0], "rh": [-0.19, 0.05, 0.50], "lh": [0.19, 0.05, 0.50], "ra": [0.2, 0.2, 1.0, 0.7, -0.6, 0.0, 1], "la": [-0.2, 0.2, 1.0, -0.7, -0.6, 0.0, 1], "re": [-1, -0.4, 0], "le": [1, -0.4, 0]}))],
		[2.4 * s, _o(rest, {"cr": [0, 5, 0], "look": [0, 5, 0], "rh": [-0.20, 0.0, 0.48], "lh": [0.20, 0.0, 0.48], "ra": [0.2, 0.1, 1.0, 0.7, -0.6, 0.0, 1], "la": [-0.2, 0.1, 1.0, -0.7, -0.6, 0.0, 1], "op": [0.8, 0.8], "re": [-1, -0.5, 0], "le": [1, -0.5, 0]})],
		[3.5 * s, rest]]}
	c["Garland_On_Low"] = {"then": "Idle", "at": [[0.0, _o(rest, hold)],
		[1.0 * s, _o(rest, _o(up, {"cr": [0, 7, 0], "hr": [0, 5, 0], "look": [0, 22, 0], "rh": [-0.18, 0.12, 0.48], "lh": [0.18, 0.12, 0.48], "ra": [0.2, 0.3, 1.0, 0.8, -0.3, 0.0, 1], "la": [-0.2, 0.3, 1.0, -0.8, -0.3, 0.0, 1]}))],
		[1.8 * s, _o(rest, {"hip": [0.0, -0.05, -0.04], "cr": [0, 13, 0], "hr": [0, 11, 0], "look": [0, 27, 0], "rh": [-0.18, -0.22, 0.48], "lh": [0.18, -0.22, 0.48], "ra": [0.2, -0.3, 1.0, 0.8, -0.5, 0.0, 1], "la": [-0.2, -0.3, 1.0, -0.8, -0.5, 0.0, 1], "op": [0.5, 0.5], "re": [-1, -0.2, 0], "le": [1, -0.2, 0]})],
		[2.5 * s, _o(rest, {"cr": [0, 9, 0], "hr": [0, 6, 0], "look": [0, 28, 0], "rh": [-0.21, -0.20, 0.44], "lh": [0.21, -0.20, 0.44], "ra": [0.1, -0.2, 1.0, 0.8, -0.4, 0.0, 1], "la": [-0.1, -0.2, 1.0, -0.8, -0.4, 0.0, 1], "op": [0.85, 0.85]})],
		[3.7 * s, rest]]}
	# ---- his hands on somebody
	var both := {"cr": [0, 4, 0], "hr": [0, 2, 0], "look": [0, 5, 0], "rh": [-0.19, -0.03, 0.50], "lh": [0.19, -0.03, 0.50], "ra": [0.05, -0.05, 1.0, 0.1, -1.0, -0.1, 1], "la": [-0.05, -0.05, 1.0, -0.1, -1.0, -0.1, 1], "op": [0.7, 0.7], "re": [-0.9, -0.6, -0.1], "le": [0.9, -0.6, -0.1]}
	SliceShared._ways(c, "Shoulders", ["Out", "", "Back"], rest, _o(rest, both), 0.9 * s, 1.0 * s, 6.0, [[0.5, {"rh": [-0.24, -0.16, 0.42], "lh": [0.24, -0.16, 0.42]}]])
	var hand := {"cr": [-5, 2, 0], "look": [-14, 9, 3], "rh": [-0.33, -0.44, 0.24], "ra": [-0.35, -0.45, 0.8, 0.5, 0.5, 0.3, 1], "op": [0.55, rest.op[1]], "re": [-0.7, -0.4, -0.6]}
	SliceShared._ways(c, "Hand", ["Out", "", "Back"], rest, _o(rest, hand), 1.0 * s, 1.0 * s, 7.0, [])
	var flat := {"cr": [6, 0, 0], "look": [0, -5, 0], "rh": [-0.15, 0.27, 0.47], "ra": [0.05, -0.05, 1.0, 0.0, -1.0, -0.05, 1], "op": [1.0, rest.op[1]], "re": [-1.0, -0.4, 0.0]}
	SliceShared._ways(c, "Measure", ["Out", "", "Back"], rest, _o(rest, flat), 1.0 * s, 0.9 * s, 5.0, [[0.6, {"rh": [-0.22, 0.20, 0.38], "look": [0, -3, 0]}]])
	var line := {"cr": [6, 0, 0], "look": [0, -6, 0], "rh": [-0.14, 0.24, 0.45], "ra": [0.1, 0.5, 1.0, 0.8, -0.4, 0.0, 1], "op": [0.2, rest.op[1]], "re": [-1.0, -0.4, 0.0]}
	c["Scratch"] = SliceShared._way(rest, 4.0 * s, [[0.8 * s, line], [1.15 * s, _o(line, {"rh": [-0.04, 0.24, 0.46]})], [1.5 * s, _o(line, {"rh": [-0.14, 0.24, 0.45]})], [1.85 * s, _o(line, {"rh": [-0.03, 0.24, 0.46]})], [2.5 * s, _o(line, {"rh": [-0.20, 0.16, 0.38], "look": [0, -7, 3]})]])
	# ---- into two sandals: the weight goes over first, then the foot is lifted
	var a: Array = rest.lf
	var b: Array = rest.rf
	c["Step_In"] = {"then": "Idle", "at": [[0.0, _o(rest, {"look": [0, 16, 0]})],
		[0.9 * s, _o(rest, {"hip": [-0.07, -0.035, 0.0], "hr": [0, 1, 2], "cr": [0, 3, -3], "look": [2, 22, 0], "lf": [a[0], a[1], a[2] * 0.4, 0.0, 8]})],
		[1.35 * s, _o(rest, {"hip": [-0.075, -0.04, 0.01], "hr": [0, 1, 2], "cr": [0, 4, -3], "look": [3, 24, 0], "lf": [0.12, 0.07, 6, 0.09, 6]})],
		[1.9 * s, _o(rest, {"hip": [-0.05, -0.035, 0.03], "cr": [0, 4, 0], "look": [2, 23, 0], "lf": [0.12, 0.13, 6, 0.022, 0]})],
		[2.6 * s, _o(rest, {"hip": [0.07, -0.04, 0.07], "hr": [0, 1, -2], "cr": [0, 4, 3], "look": [-3, 23, 0], "lf": [0.12, 0.13, 6, 0.022, 0], "rf": [b[0], b[1], b[2] * 0.4, 0.0, 14]})],
		[3.05 * s, _o(rest, {"hip": [0.075, -0.04, 0.09], "hr": [0, 1, -2], "cr": [0, 4, 3], "look": [-3, 23, 0], "lf": [0.12, 0.13, 6, 0.022, 0], "rf": [-0.12, 0.08, -6, 0.09, 6]})],
		[3.6 * s, _o(rest, {"hip": [0.0, -0.03, 0.12], "cr": [0, 3, 0], "look": [0, 20, 0], "lf": [0.12, 0.13, 6, 0.022, 0], "rf": [-0.12, 0.13, -6, 0.022, 0]})],
		[4.6 * s, _o(rest, {"hip": [0.0, -0.03, 0.12], "look": [0, 14, 0], "lf": [0.12, 0.13, 6, 0.022, 0], "rf": [-0.12, 0.13, -6, 0.022, 0]})]]}
	# ---- cloth
	c["Uncover"] = SliceShared._way(rest, 4.4 * s, [
		[1.0 * s, {"hr": [0, 6, 0], "cr": [4, 8, 0], "look": [0, 20, 0], "rh": [-0.10, -0.16, 0.48], "ra": [0.1, -0.6, 0.8, 0.2, -0.7, -0.6, 1], "op": [0.7, rest.op[1]], "re": [-1.0, -0.3, -0.1]}],
		[1.4 * s, {"hr": [0, 6, 0], "cr": [4, 8, 0], "look": [0, 21, 0], "rh": [-0.10, -0.16, 0.48], "ra": [0.1, -0.6, 0.8, 0.2, -0.7, -0.6, 1], "op": [0.15, rest.op[1]], "re": [-1.0, -0.3, -0.1]}],
		[2.4 * s, {"cr": [-10, 2, 0], "look": [2, 16, 0], "rh": [-0.32, 0.02, 0.40], "ra": [0.0, -0.4, 0.9, 0.3, -0.9, -0.3, 1], "op": [0.15, rest.op[1]], "re": [-1.0, -0.4, 0.0]}],
		[3.4 * s, {"cr": [-4, 2, 0], "look": [2, 20, 0], "rh": [-0.36, -0.40, 0.18], "op": [0.2, rest.op[1]]}]])
	var palm := {"cr": [0, 4, 0], "look": [4, 24, 0], "lh": [0.07, -0.24, 0.36], "la": [-0.45, 0.05, 0.9, -0.1, 1.0, 0.0, 1], "op": [0.5, 0.75], "le": [0.9, -0.6, -0.3], "re": [-0.9, -0.6, -0.2]}
	var pinch := [-0.1, -0.5, 0.9, 0.5, -0.8, -0.3, 1]
	c["Unwrap"] = {"then": "Unwrap_Stay", "at": [[0.0, _o(rest, _o(palm, {"rh": [-0.10, -0.24, 0.36], "ra": [0.45, 0.05, 0.9, 0.1, 1.0, 0.0, 1]}))],
		[0.7 * s, _o(rest, _o(palm, {"rh": [0.02, -0.12, 0.40], "ra": pinch, "op": [0.2, 0.75]}))], [1.3 * s, _o(rest, _o(palm, {"rh": [-0.18, -0.12, 0.40], "ra": pinch, "op": [0.2, 0.75]}))], [1.6 * s, _o(rest, _o(palm, {"rh": [-0.17, -0.26, 0.38], "ra": pinch}))],
		[2.1 * s, _o(rest, _o(palm, {"rh": [0.04, -0.12, 0.35], "ra": pinch, "op": [0.2, 0.75]}))], [2.7 * s, _o(rest, _o(palm, {"rh": [-0.05, -0.12, 0.47], "ra": pinch, "op": [0.2, 0.75]}))], [3.3 * s, _o(rest, _o(palm, {"rh": [-0.14, -0.25, 0.38], "ra": [0.4, 0.05, 0.9, 0.1, 1.0, 0.0, 1]}))]]}
	c["Unwrap_Stay"] = SliceShared._loop(c.Unwrap.at[-1][1], 5.0)
	var pull := {"hip": [0.0, -0.10, -0.05], "hr": [0, 24, 0], "cr": [0, 20, 0], "look": [0, 30, 0], "rh": [-0.10, -0.34, 0.42], "lh": [0.10, -0.38, 0.42], "ra": [0.2, -0.7, 0.7, 0.8, 0.0, -0.3, 1], "la": [-0.2, -0.7, 0.7, -0.8, 0.0, -0.3, 1], "op": [0.1, 0.1], "re": [-0.9, 0.2, -0.3], "le": [0.9, 0.2, -0.3]}
	c["Strap"] = {"loop": 4.4, "at": [[0.0, _o(rest, pull)], [0.6, _o(rest, _o(pull, {"rh": [-0.14, -0.22, 0.38], "cr": [-3, 17, 0]}))], [1.1, _o(rest, pull)], [1.7, _o(rest, _o(pull, {"rh": [-0.14, -0.21, 0.38], "cr": [-3, 17, 0]}))], [2.4, _o(rest, _o(pull, {"look": [-26, 10, 4]}))], [3.4, _o(rest, _o(pull, {"look": [-24, 11, 4]}))]]}
	# ---- a mace for a child
	var toy := {"rh": [-0.20, -0.25, 0.38], "ra": [0.45, 0.1, 0.9, 0.1, 1.0, 0.0, 1], "op": [0.15, rest.op[1]], "re": [-0.8, -0.8, -0.2], "look": [-6, 20, 0], "cr": [3, 4, 0]}
	c["Weigh"] = SliceShared._way(_o(rest, toy), 3.6, [[0.5, {"rh": [-0.20, -0.18, 0.38]}], [0.9, {"rh": [-0.20, -0.27, 0.38]}], [1.4, {"rh": [-0.20, -0.19, 0.38], "look": [-6, 18, 3]}], [1.9, {"rh": [-0.20, -0.26, 0.38]}]])
	c["Stroke"] = SliceShared._way(_o(rest, toy), 2.6, [[0.6, {"cr": [-8, 2, 0], "look": [0, 8, 0], "rh": [-0.30, -0.02, 0.28], "ra": [0.5, 0.8, 0.2, 0.6, 0.0, -0.4, 1]}], [0.85, {"cr": [8, 6, 0], "look": [0, 12, 0], "rh": [-0.12, -0.22, 0.46], "ra": [0.6, 0.0, 0.9, 0.4, -0.2, -0.6, 1]}], [1.4, {"cr": [6, 5, 0], "look": [0, 14, 0], "rh": [-0.13, -0.25, 0.44], "ra": [0.6, 0.0, 0.9, 0.4, 0.2, -0.6, 1]}]])
	# ---- hand over hand; his whole weight goes back with it
	var rope := {"hip": [0.0, -0.16, -0.02], "hr": [0, 4, 0], "cr": [0, 6, 0], "look": [0, 0, 0], "lf": [0.15, 0.30, 8, 0, 0], "rf": [-0.17, -0.26, -36, 0, 12], "op": [0.0, 0.0], "re": [-0.9, -0.5, -0.4], "le": [0.9, -0.5, -0.4], "ra": [0.6, 0.1, 0.8, 0.0, -1.0, 0.0, 1], "la": [-0.6, 0.1, 0.8, 0.0, 1.0, 0.0, 1]}
	c["Haul"] = {"loop": 3.0, "at": [[0.0, _o(rest, _o(rope, {"cr": [16, 9, 0], "rh": [-0.06, -0.20, 0.55], "lh": [0.06, -0.26, 0.30]}))], [0.95, _o(rest, _o(rope, {"hip": [0.0, -0.20, -0.15], "hr": [0, -6, 0], "cr": [-14, -4, 0], "look": [0, 4, 0], "rh": [-0.08, -0.26, 0.28], "lh": [0.04, -0.24, 0.34]}))],
		[1.5, _o(rest, _o(rope, {"cr": [-16, 9, 0], "rh": [-0.08, -0.26, 0.30], "lh": [0.06, -0.20, 0.55]}))], [2.45, _o(rest, _o(rope, {"hip": [0.0, -0.20, -0.15], "hr": [0, -6, 0], "cr": [14, -4, 0], "look": [0, 4, 0], "rh": [-0.04, -0.24, 0.34], "lh": [0.08, -0.26, 0.28]}))]]}
	c["Haul_Held"] = SliceShared._loop(c.Haul.at[1][1], 2.4)
	c["Tear"] = SliceShared._way(rest, 4.2, [
		[0.5, {"cr": [0, 6, 0], "look": [0, 16, 0], "rh": [-0.07, -0.20, 0.27], "lh": [0.07, -0.20, 0.27], "ra": [0.7, 0.3, 0.1, 0.0, 0.0, -1.0, 1], "la": [-0.7, 0.3, 0.1, 0.0, 0.0, -1.0, 1], "op": [0.1, 0.1], "re": [-1, -0.4, 0], "le": [1, -0.4, 0]}],
		[0.8, {"cr": [0, 9, 0], "look": [0, 18, 0], "rh": [-0.06, -0.19, 0.26], "lh": [0.06, -0.19, 0.26], "ra": [0.7, 0.3, 0.1, 0.0, 0.0, -1.0, 1], "la": [-0.7, 0.3, 0.1, 0.0, 0.0, -1.0, 1], "op": [0.0, 0.0], "re": [-1, -0.4, 0], "le": [1, -0.4, 0]}],
		[1.1, {"cr": [0, 1, 0], "look": [0, 12, 0], "rh": [-0.30, -0.26, 0.40], "lh": [0.28, -0.30, 0.38], "op": [0.0, 0.0], "re": [-0.9, -0.5, -0.2], "le": [0.9, -0.5, -0.2]}],
		[2.0, {"cr": [0, 6, 0], "look": [0, 26, 0], "rh": [-0.33, -0.48, 0.24], "lh": [0.32, -0.50, 0.22], "op": [0.1, 0.1]}], [2.6, {"cr": [0, 6, 0], "look": [0, 25, 0], "rh": [-0.33, -0.52, 0.20], "lh": [0.32, -0.54, 0.18], "op": [0.9, 0.9]}]])
	var low := {"hip": [0.0, -0.30, -0.10], "hr": [0, 24, 0], "cr": [10, 20, 0], "look": [0, 36, 0], "lf": [0.14, 0.26, 8, 0, 0], "rf": [-0.14, -0.16, -10, 0, 30], "rh": [-0.10, -0.30, 0.48], "ra": [0.1, -0.6, 0.9, 0.1, -0.9, -0.5, 1], "op": [0.5, 0.6], "re": [-1.0, -0.2, -0.1]}
	c["Shake"] = SliceShared._way(rest, 5.0, [[1.0, low], [1.35, _o(low, {"rh": [-0.06, -0.33, 0.50], "cr": [14, 21, 0]})], [1.65, low], [1.95, _o(low, {"rh": [-0.06, -0.33, 0.50], "cr": [14, 21, 0]})], [2.3, low], [3.6, _o(low, {"rh": [-0.18, -0.36, 0.40], "look": [0, 32, 4]})]])
	# ---- the ring
	var ring := {"cr": [0, 3, 0], "look": [2, 24, 0], "lh": [0.03, -0.20, 0.35], "la": [-0.75, 0.25, 0.6, 0.0, -0.9, -0.3, 1], "op": [0.3, 0.75], "le": [0.9, -0.6, -0.2], "re": [-0.9, -0.6, -0.2]}
	c["Ring_Off"] = {"then": "Ring_Hold", "at": [[0.0, rest], [1.2 * s, _o(rest, _o(ring, {"rh": [-0.045, -0.17, 0.37], "ra": [0.75, 0.1, 0.5, 0.2, -0.7, -0.6, 1]}))], [1.7 * s, _o(rest, _o(ring, {"rh": [-0.05, -0.17, 0.375], "ra": [0.75, 0.1, 0.5, 0.2, -0.7, -0.6, 1], "op": [0.15, 0.7]}))],
		[2.5 * s, _o(rest, _o(ring, {"rh": [-0.15, -0.17, 0.39], "ra": [0.55, 0.3, 0.7, 0.6, 0.4, -0.3, 1], "op": [0.2, 0.7]}))], [3.2 * s, _o(rest, {"cr": [2, 4, 0], "look": [0, 14, 0], "rh": [-0.16, -0.19, 0.42], "ra": [0.2, 0.2, 1.0, 0.4, 0.9, 0.0, 1], "op": [0.35, rest.op[1]], "re": [-0.8, -0.8, -0.2]})]]}
	c["Ring_Hold"] = SliceShared._loop(c.Ring_Off.at[-1][1], 6.0)
	var lays := _o(rest, {"hip": [0.0, -0.06, -0.06], "hr": [0, 14, 0], "cr": [6, 14, 0], "look": [0, 30, 0], "rh": [-0.09, -0.29, 0.47], "ra": [0.1, -0.3, 1.0, 0.2, -0.9, -0.2, 1], "op": [0.4, rest.op[1]], "re": [-0.9, -0.5, -0.1]})
	c["Ring_Low"] = {"then": "Ring_Low_Stay", "at": [[0.0, c.Ring_Off.at[-1][1]], [1.4 * s, lays]]}
	c["Ring_Low_Stay"] = SliceShared._loop(lays, 6.0)
	if all_do.has("Knees_Hold"):
		var on: Dictionary = all_do["Knees_Hold"].at[0][1]
		var brow := _o(on, {"cr": [0, 9, 0], "look": [0, 24, 0], "rh": [-0.045, 0.035, 0.27], "lh": [0.045, 0.035, 0.27], "ra": [0.35, 0.9, 0.0, 0.2, 0.0, -1.0, 1], "la": [-0.35, 0.9, 0.0, -0.2, 0.0, -1.0, 1], "op": [0.65, 0.65], "re": [-1.0, -0.8, 0.0], "le": [1.0, -0.8, 0.0]})
		c["Knees_Brow"] = {"then": "Knees_Brow_Stay", "at": [[0.0, on], [1.6 * s, brow]]}
		c["Knees_Brow_Stay"] = SliceShared._loop(brow, 6.0)
	if all_do.has("Knees_Hold"):
		# ---- the spear: his right hand over the left on the shaft, his back does the work
		var up_: Dictionary = SliceShared._o(all_do["Knees_Hold"].at[0][1], {"free": [0.0], "op": [0.0, 0.0], "on": [1.0, -0.26]})
		var grips := _o(up_, {"cr": [0, 12, 0], "hr": [0, 8, 0], "look": [0, 24, 0], "rh": [-0.02, -0.10, 0.46], "rw": [0.0, 1.0, 0.04], "re": [-1.0, -0.3, 0.0], "le": [1.0, -0.3, 0.0]})
		var out_ := _o(up_, {"cr": [0, -4, 0], "hr": [0, 0, 0], "look": [0, 14, 0], "rh": [-0.04, 0.08, 0.44], "rw": [0.0, 1.0, 0.04], "re": [-1.0, 0.0, 0.0], "le": [1.0, 0.0, 0.0]})
		var across := _o(up_, {"cr": [0, 6, 0], "look": [0, 20, 0], "rh": [-0.24, -0.16, 0.40], "rw": [1.0, 0.0, 0.0], "on": [1.0, 0.48], "re": [-0.9, -0.5, 0.0], "le": [0.9, -0.5, 0.0]})
		var apart := _o(up_, {"cr": [0, 10, 0], "hr": [0, 4, 0], "look": [0, 24, 0], "rh": [-0.32, -0.26, 0.34], "rw": [0.75, -0.6, 0.2], "on": [0.0, 0.0], "lh": [0.32, -0.26, 0.34], "lw": [0.75, 0.6, -0.2, 1.0, 1.0], "re": [-1.0, 0.2, 0.0], "le": [1.0, 0.2, 0.0]})
		c["Spear_Grip"] = SliceShared._loop(grips, 5.0)
		c["Spear_Draw"] = {"then": "Spear_Hold", "at": [[0.0, grips], [0.7, _o(grips, {"cr": [0, 15, 0], "rh": [-0.02, -0.12, 0.46]})], [2.0, _o(out_, {"rh": [-0.03, 0.0, 0.45]})], [2.6, out_], [3.8, across]]}
		c["Spear_Hold"] = SliceShared._loop(across, 5.0)
		c["Spear_Break"] = {"then": "Spear_Apart", "at": [[0.0, across], [0.5, _o(across, {"rh": [-0.24, -0.06, 0.38], "cr": [0, 0, 0]})], [0.72, apart], [1.6, apart]]}
		c["Spear_Apart"] = SliceShared._loop(apart, 5.0)
	# ---- a mask is taken from somebody's face
	var on_it := {"cr": [0, 0, 0], "look": [0, 0, 0], "rh": [-0.17, 0.17, 0.52], "lh": [0.17, 0.17, 0.52], "ra": [0.1, 0.4, 1.0, 0.95, 0.0, 0.0, 1], "la": [-0.1, 0.4, 1.0, -0.95, 0.0, 0.0, 1], "op": [0.4, 0.4], "re": [-0.9, -0.7, -0.1], "le": [0.9, -0.7, -0.1]}
	var keeps := _o(on_it, {"cr": [0, 7, 0], "look": [0, 26, 0], "rh": [-0.17, -0.22, 0.38], "lh": [0.17, -0.22, 0.38], "ra": [0.1, 0.1, 1.0, 0.9, 0.3, 0.0, 1], "la": [-0.1, 0.1, 1.0, -0.9, 0.3, 0.0, 1]})
	c["Mask_Take"] = {"then": "Mask_On", "at": [[0.0, rest], [1.1, _o(rest, _o(on_it, {"rh": [-0.24, 0.02, 0.40], "lh": [0.24, 0.02, 0.40]}))], [2.0, _o(rest, on_it)]]}
	c["Mask_On"] = SliceShared._loop(_o(rest, on_it), 5.0)
	c["Mask_Off"] = {"then": "Mask_Hold", "at": [[0.0, _o(rest, on_it)], [0.8, _o(rest, _o(on_it, {"rh": [-0.17, 0.20, 0.44], "lh": [0.17, 0.20, 0.44]}))], [2.6, _o(rest, keeps)]]}
	c["Mask_Hold"] = SliceShared._loop(_o(rest, keeps), 6.0)
	if all_do.has("Kneel"):
		var down: Dictionary = all_do["Kneel"].at[0][1]
		var has_ := _o(down, _o(keeps, {"rh": [-0.16, -0.28, 0.36], "lh": [0.16, -0.28, 0.36]}))
		var sets := _o(has_, {"hr": [0, 24, 0], "cr": [0, 24, 0], "look": [0, 30, 0], "rh": [-0.16, -0.34, 0.50], "lh": [0.16, -0.34, 0.50]})
		c["Kneel_Keep"] = SliceShared._loop(has_, 5.0)
		c["Kneel_Set"] = {"then": "Kneel", "at": [[0.0, has_], [1.6, sets], [2.2, _o(sets, {"op": [0.8, 0.8]})], [3.6, down]]}
	# ---- what the gods ask of him
	var fist := {"cr": [6, 1, 0], "look": [0, 9, 0], "rh": [-0.20, -0.16, 0.47], "ra": [0.05, 0.15, 1.0, 0.1, -1.0, 0.0, 1], "op": [0.0, rest.op[1]], "re": [-0.8, -0.8, -0.2]}
	var open := _o(fist, {"rh": [-0.22, -0.13, 0.48], "ra": [-0.1, 0.1, 1.0, 0.1, 1.0, 0.0, 1], "op": [1.0, rest.op[1]], "look": [0, 4, 0]})
	c["Open_Hand"] = {"then": "Open_Hand_Stay", "at": [[0.0, rest], [0.8, _o(rest, fist)], [2.0, _o(rest, _o(fist, {"look": [0, 13, 0]}))], [2.8, _o(rest, open)]]}
	c["Open_Hand_Stay"] = SliceShared._loop(_o(rest, open), 6.0)
	var mace := {"free": [0.0], "op": [0.0, 0.4], "rh": [-0.34, -0.50, 0.14], "rw": [-0.15, 0.35, 0.9], "re": [-0.7, 0.0, -0.7]}
	var high := {"free": [0.0], "op": [0.0, 0.7], "cr": [4, -10, 0], "hr": [0, -3, 0], "look": [0, -26, 0], "rh": [-0.24, 0.56, 0.12], "rw": [0.05, 1.0, 0.05], "re": [-0.8, 0.0, 0.4], "lh": [0.36, -0.50, 0.12]}
	c["Mace_Up"] = {"then": "Mace_Up_Stay", "at": [[0.0, SliceShared._whole(rest, mace)], [0.8, SliceShared._whole(rest, _o(mace, {"look": [0, -14, 0], "rh": [-0.38, 0.05, 0.28], "rw": [-0.1, 0.9, 0.4]}))], [1.7, SliceShared._whole(rest, high)]]}
	c["Mace_Up_Stay"] = SliceShared._loop(SliceShared._whole(rest, high), 4.0)
	# ---- sitting
	if all_do.has("Sit"):
		var seat: Dictionary = all_do["Sit"].at[0][1]
		c["Sit_Lay"] = SliceShared._way(seat, 4.6 * s, [[1.0 * s, {"hr": [-8, 16, 0], "cr": [10, 20, 0], "look": [0, 26, 0], "rh": [-0.16, -0.40, 0.46], "ra": [0.1, -0.7, 0.7, 0.0, -0.7, -0.7, 1], "op": [0.3, 0.6], "re": [-0.9, 0.0, -0.3]}], [1.9 * s, {"hr": [-8, 17, 0], "cr": [10, 21, 0], "look": [0, 26, 0], "rh": [-0.10, -0.40, 0.47], "ra": [0.1, -0.7, 0.7, 0.0, -0.7, -0.7, 1], "op": [0.7, 0.6], "re": [-0.9, 0.0, -0.3]}]])
		var bite := {"rh": [-0.045, 0.01, 0.20], "ra": [0.5, 0.75, 0.0, 0.1, 0.1, -1.0, 1], "op": [0.35, 0.6], "re": [-0.9, -0.8, 0.0], "look": [0, 10, 0]}
		c["Sit_Eat"] = SliceShared._way(seat, 5.0 * s, [[1.1 * s, {"cr": [6, 14, 0], "look": [0, 24, 0], "rh": [-0.18, -0.42, 0.40], "ra": [0.0, -0.6, 0.8, 0.0, -0.8, -0.5, 1], "op": [0.6, 0.6]}], [1.5 * s, {"cr": [6, 14, 0], "look": [0, 24, 0], "rh": [-0.18, -0.42, 0.40], "ra": [0.0, -0.6, 0.8, 0.0, -0.8, -0.5, 1], "op": [0.25, 0.6]}], [2.8 * s, bite], [3.3 * s, bite]])
		var play := _o(seat, {"cr": [6, 7, -4], "look": [16, 20, 4], "lh": [0.33, -0.12, 0.27], "la": [-0.5, 0.75, 0.1, -0.3, 0.0, -1.0, 1], "le": [0.9, -0.6, -0.2], "rh": [-0.17, -0.36, 0.30], "ra": [0.5, -0.7, 0.4, 0.2, -0.3, -0.9, 1], "re": [-1.0, -0.2, 0.0], "op": [0.55, 0.45]})
		var beat := []
		for i in 8:
			beat.append([0.6 * i, _o(play, {"op": [0.35 if i % 2 == 0 else 0.7, 0.35 + 0.1 * (i % 3)], "rh": [-0.17 + 0.012 * (i % 2), -0.36 - 0.02 * (i % 2), 0.30], "lh": [0.33 - 0.02 * [0, 0, 1, 2, 3, 2, 1, 1][i], -0.12 - 0.03 * [0, 0, 1, 2, 3, 2, 1, 1][i], 0.27], "look": [16 - 3 * [0, 0, 0, 1, 2, 2, 1, 0][i], 20, 4 - [0, 0, 1, 2, 2, 1, 0, 0][i]], "cr": [6, 7 + [0, 0, 1, 1, 2, 1, 1, 0][i], -4]})])
		c["Veena"] = {"loop": 4.8, "prop": "veena", "at": beat}
	# ---- on cushions, at his ease
	var loll := SliceShared._whole(rest, {"hip": [0.0, -0.78, -0.04], "hr": [0, -14, 20], "cr": [0, 12, -4], "look": [0, 8, -4], "lt": [1.0], "rt": [0.0], "lf": [-0.10, 0.34, 0, 0.075, 0], "rf": [-0.24, 0.34, -16, 0, 0], "lk": [1.0, 0.10, 0.4], "rk": [-0.35, 1.0, 0.35],
		"rh": [-0.24, -0.26, 0.42], "ra": [0.35, 0.15, 1.0, 0.9, 0.1, 0.0, 1], "lh": [0.36, -0.36, 0.26], "la": [-0.35, -0.1, 0.9, 0.0, -1.0, 0.0, 1], "op": [0.35, 0.6], "re": [-0.9, -0.6, -0.1], "le": [0.9, -0.5, -0.4]}, true)
	c["Loll"] = {"loop": 7.0, "at": [[0.0, loll], [3.0, _o(loll, {"look": [5, 10, -2]})], [5.0, _o(loll, {"look": [-3, 6, -5], "cr": [0, 13, -5]})]]}
	c["Loll_Talk"] = SliceShared._way(loll, 4.4, [[0.8, {"rh": [-0.34, -0.12, 0.42], "cr": [-4, 9, -5], "look": [0, 2, -6]}], [1.9, {"rh": [-0.42, -0.14, 0.38], "cr": [-7, 9, -5], "look": [-4, 4, -4]}], [3.0, {"rh": [-0.30, -0.20, 0.42], "look": [2, 7, -5]}]])
	var sleeps := _o(loll, {"hip": [-0.10, -0.76, -0.04], "hr": [0, 0, 66], "cr": [0, 8, 6], "look": [0, 14, 12], "rh": [-0.06, -0.40, 0.34], "ra": [0.5, -0.4, 0.8, 0.8, 0.2, 0.1, 1], "lh": [0.08, 0.06, 0.32], "la": [-0.5, 0.6, 0.4, 0.0, 0.0, -1.0, 1], "op": [0.4, 0.8], "le": [0.4, -0.8, 0.4], "rf": [-0.20, 0.42, -16, 0, 0], "rk": [-0.25, 1.0, 0.5]})
	c["Loll_Down"] = {"then": "Loll_Sleep", "at": [[0.0, loll], [0.9, _o(loll, {"look": [6, 26, 4], "cr": [4, 14, 2], "hr": [0, -8, 30]})], [2.4, _o(sleeps, {"look": [0, 12, 8]})], [3.4, sleeps]]}
	c["Loll_Sleep"] = {"loop": 5.0, "at": [[0.0, sleeps], [2.2, _o(sleeps, {"cr": [0, 7, 8]})]]}
	var sat := _o(loll, {"hip": [0.0, -0.78, 0.0], "hr": [0, -2, 0], "cr": [0, 14, 0], "look": [0, 10, 0], "rh": [-0.22, -0.44, 0.36], "ra": [0.1, -0.5, 0.9, 0.0, -1.0, -0.2, 1], "op": [0.6, 0.6], "lh": [0.38, -0.50, 0.04], "la": [0.2, -0.4, 0.8, 0.0, -1.0, 0.0, 1], "le": [0.9, 0.0, -0.6]})
	c["Loll_Up"] = {"then": "Loll_Sat", "at": [[0.0, sleeps], [0.8, _o(sleeps, {"look": [0, 2, 6]})], [2.0, _o(sat, {"hr": [0, 4, 14], "look": [0, 16, 0]})], [2.9, sat]]}
	c["Loll_Sat"] = SliceShared._loop(sat, 6.0)
	c["Loll_Rise"] = {"then": "Idle", "at": [[0.0, _o(rest, {"hip": [0.0, -0.58, -0.22], "hr": [0, 8, 0], "cr": [0, 14, 0], "look": [0, 10, 0], "lf": [0.15, 0.24, 8, 0, 0], "rf": [-0.17, 0.12, -10, 0, 0], "rh": [-0.24, -0.40, 0.34], "lh": [0.24, -0.40, 0.34], "op": [0.6, 0.6]})],
		[0.9, _o(rest, {"hip": [0.0, -0.36, 0.0], "hr": [0, 26, 0], "cr": [0, 14, 0], "look": [0, 6, 0], "lf": [0.15, 0.24, 8, 0, 0], "rf": [-0.17, 0.10, -10, 0, 0], "op": [0.6, 0.6]})], [1.9, rest]]}
	# ---- the cup of one who has fallen asleep
	var reach := {"hip": [0.0, -0.22, -0.08], "hr": [0, 24, 0], "cr": [8, 18, 0], "look": [0, 34, 0], "lf": [0.14, 0.24, 8, 0, 0], "rf": [-0.14, -0.16, -10, 0, 26], "rh": [-0.08, -0.32, 0.48], "ra": [0.2, -0.5, 0.9, 0.9, 0.2, 0.0, 1], "op": [0.7, 0.6], "re": [-1.0, -0.2, -0.1]}
	var has := {"look": [0, 22, 0], "cr": [0, 6, 0], "rh": [-0.14, -0.24, 0.34], "ra": [0.35, 0.15, 1.0, 0.9, 0.1, 0.0, 1], "op": [0.3, rest.op[1]], "re": [-0.9, -0.7, -0.2]}
	c["Cup_Take"] = {"then": "Cup_Hold", "at": [[0.0, rest], [1.2, _o(rest, reach)], [1.6, _o(rest, _o(reach, {"op": [0.3, 0.6]}))], [2.8, _o(rest, has)]]}
	c["Cup_Hold"] = SliceShared._loop(_o(rest, has), 5.0)
	var floor_ := {"hip": [0.0, -0.46, -0.08], "hr": [0, 26, 0], "cr": [6, 22, 0], "look": [0, 34, 0], "lf": [0.14, 0.26, 8, 0, 0], "rf": [-0.14, -0.28, -8, 0, 58], "rh": [-0.10, -0.50, 0.40], "ra": [0.2, -0.3, 1.0, 0.9, 0.2, 0.0, 1], "op": [0.3, 0.6], "re": [-1.0, 0.0, -0.1]}
	c["Cup_Down"] = {"then": "Idle", "at": [[0.0, _o(rest, has)], [1.5, _o(rest, floor_)], [2.0, _o(rest, _o(floor_, {"op": [0.8, 0.6]}))], [3.4, rest]]}
	if all_do.has("Kneel"):
		var knee: Dictionary = all_do["Kneel"].at[0][1]
		var lays_ := {"hr": [0, 22, 0], "cr": [10, 22, 0], "look": [0, 30, 0], "rh": [-0.12, -0.34, 0.50], "op": [0.1, 0.6], "re": [-1.0, -0.2, -0.1]}
		c["Kneel_Lay"] = {"then": "Kneel", "at": [[0.0, knee], [1.2, _o(knee, lays_)], [1.5, _o(knee, _o(lays_, {"op": [0.7, 0.6]}))], [2.8, knee]]}
	# ---- the rain on his hand; a clap
	var flat_ := {"cr": [8, 4, 0], "hr": [0, 2, 0], "look": [-8, 16, 0], "lh": [0.20, -0.12, 0.48], "la": [0.0, 0.05, 1.0, -0.1, 1.0, 0.0, 1], "op": [rest.op[0], 0.9], "le": [0.8, -0.9, -0.1]}
	c["Palm"] = {"then": "Palm_Stay", "at": [[0.0, rest], [1.2, _o(rest, flat_)]]}
	if all_do.has("Bench"):
		c["Bench_Palm"] = SliceShared._way(all_do["Bench"].at[0][1], 4.4, [[1.1, _o(flat_, {"cr": [0, 10, 0]})], [3.4, _o(flat_, {"cr": [0, 10, 0], "look": [-6, 20, 0]})]])
	c["Palm_Stay"] = SliceShared._loop(_o(rest, flat_), 5.0)
	var claps := {"cr": [0, 4, 0], "look": [0, -4, 0], "rh": [-0.03, 0.04, 0.36], "lh": [0.03, 0.04, 0.36], "ra": [0.2, 0.9, 0.3, 1, 0, 0, 1], "la": [-0.2, 0.9, 0.3, -1, 0, 0, 1], "op": [0.9, 0.9], "free": [1.0], "re": [-1.0, -0.6, 0.0], "le": [1.0, -0.6, 0.0]}
	c["Clap_Once"] = SliceShared._way(rest, 1.8, [[0.5, _o(claps, {"rh": [-0.24, 0.06, 0.32], "lh": [0.24, 0.06, 0.32]})], [0.65, claps], [0.9, claps]])
	# ---- asleep over his staff
	var doze := SliceShared._whole(rest, {"hip": [0.0, -0.78, 0.0], "hr": [0, -12, 0], "cr": [0, 20, 0], "look": [4, 42, 6], "lf": [0.20, 0.62, 16, 0.14, -60], "rf": [-0.24, 0.40, -18, 0, 0], "lk": [0.5, 1.0, 0.2], "rk": [-0.5, 1.0, 0.3],
		"rh": [-0.24, 0.74, 0.42, 3.0], "rw": [0.02, 1.0, 0.0, 1.0], "lh": [-0.20, 0.60, 0.44, 3.0], "la": [-0.9, 0.1, 0.4, 0.2, 0.1, 1.0, 1], "op": [0.0, 0.2], "re": [-0.9, -0.5, 0.0], "le": [0.8, -0.6, 0.0]})
	var wakes := _o(doze, {"look": [0, -14, 0], "cr": [0, 12, 0]})
	c["Doze"] = {"loop": 6.4, "at": [[0.0, doze], [2.8, _o(doze, {"cr": [0, 16, 0], "look": [4, 38, 6]})]]}
	c["Doze_Wake"] = {"then": "Doze_Sit", "at": [[0.0, doze], [0.9, _o(doze, {"look": [2, 20, 3]})], [1.8, wakes]]}
	c["Doze_Sit"] = {"loop": 7.0, "at": [[0.0, wakes], [3.4, _o(wakes, {"look": [-4, -10, 3]})]]}
	c["Doze_Up"] = {"then": "Idle", "at": [[0.0, wakes], [1.0, _o(wakes, {"hip": [0.0, -0.62, 0.10], "hr": [0, 22, 0], "cr": [0, 24, 0], "look": [0, 10, 0], "lf": [0.18, 0.22, 10, 0, 0], "rf": [-0.20, 0.26, -14, 0, 0], "rh": [-0.16, 1.05, 0.52, 3.0], "lh": [-0.12, 0.92, 0.54, 3.0]})],
		[2.4, _o(wakes, {"hip": [0.0, -0.26, 0.06], "hr": [0, 20, 0], "cr": [0, 22, 0], "look": [0, 12, 0], "lf": [0.16, 0.18, 10, 0, 0], "rf": [-0.18, 0.06, -20, 0, 0], "rh": [-0.24, 1.20, 0.46, 3.0], "lh": [-0.20, 1.06, 0.48, 3.0]})], [3.8, rest]]}
	var ties := {"cr": [0, 6, 0], "look": [4, 28, 0], "lh": [0.05, -0.20, 0.32], "la": [-0.8, 0.2, 0.6, 0.0, 1.0, 0.2, 1], "op": [0.25, 0.7], "le": [0.9, -0.6, -0.2], "rh": [0.00, -0.12, 0.34], "ra": [0.6, -0.5, 0.5, 0.2, -0.5, -0.8, 1], "re": [-0.9, -0.6, -0.2]}
	c["Knot"] = {"loop": 2.6, "at": [[0.0, _o(rest, ties)], [0.7, _o(rest, _o(ties, {"rh": [-0.04, -0.07, 0.36]}))], [1.2, _o(rest, _o(ties, {"rh": [0.03, -0.13, 0.33]}))], [1.8, _o(rest, _o(ties, {"rh": [-0.06, -0.10, 0.36], "look": [4, 26, 3]}))]]}
	# ---- a pack that is bigger than he is
	var carry := {"rh": [-0.16, -0.12, 0.20], "lh": [0.16, -0.12, 0.20], "ra": [0.5, 0.3, 0.0, 0.0, 0.0, -1.0, 1], "la": [-0.5, 0.3, 0.0, 0.0, 0.0, -1.0, 1], "op": [0.1, 0.1], "re": [-1.0, -0.6, 0.0], "le": [1.0, -0.6, 0.0], "cr": [0, 12, 0], "hr": [0, 6, 0], "look": [0, -8, 0]}
	c["Tip_Back"] = SliceShared._way(_o(rest, carry), 3.4, [[0.45, {"cr": [0, -10, 0], "hr": [0, -9, 0], "hip": [0.0, -0.09, -0.09], "look": [0, 12, 0], "rf": [-0.15, -0.22, -20, 0, 8]}], [0.9, {"cr": [3, -8, 3], "hr": [0, -6, 0], "hip": [0.02, -0.12, -0.11], "look": [0, 8, 0], "rf": [-0.15, -0.22, -20, 0, 0]}], [1.6, {"cr": [0, 18, 0], "hr": [0, 9, 0], "hip": [0.0, -0.07, 0.02], "rf": [-0.15, -0.22, -20, 0, 10]}]])
	c["Load_Stand"] = SliceShared._loop(_o(rest, carry), 5.0)
	# ---- both hands lie over the eyes; they come away, and he blinks into the light
	var dark := {"rh": [-0.10, 0.13, 0.27], "lh": [0.10, 0.13, 0.27], "ra": [0.55, 0.85, 0.0, 0.15, 0.0, -1.0, 1], "la": [-0.55, 0.85, 0.0, -0.15, 0.0, -1.0, 1], "op": [0.85, 0.85], "re": [-0.9, -0.7, 0.2], "le": [0.9, -0.7, 0.2], "look": [0, 12, 0], "cr": [0, 6, 0]}
	c["Cover_Eyes"] = {"then": "Cover_Eyes_Stay", "at": [[0.0, rest], [1.0 * s, _o(rest, dark)]]}
	c["Cover_Eyes_Stay"] = SliceShared._loop(_o(rest, dark), 6.0)
	c["Eyes_Free"] = {"then": "Idle", "at": [[0.0, _o(rest, dark)], [0.8 * s, _o(rest, dark)], [1.7 * s, _o(rest, _o(dark, {"rh": [-0.17, 0.02, 0.36], "lh": [0.17, 0.02, 0.36], "look": [0, 2, 0], "cr": [0, 0, 0]}))], [2.9 * s, rest]]}
	# ---- he bends to the water, drinks out of both hands, and stands
	var scoop := {"rh": [-0.05, -0.36, 0.40], "lh": [0.05, -0.36, 0.40], "ra": [0.35, 0.1, 0.9, 0.5, 0.9, 0, 1], "la": [-0.35, 0.1, 0.9, -0.5, 0.9, 0, 1], "op": [0.6, 0.6], "re": [-0.8, -0.9, 0], "le": [0.8, -0.9, 0], "hip": [0.0, -0.40, -0.10], "hr": [0, 34, 0], "cr": [0, 26, 0], "look": [0, 40, 0], "rf": [-0.17, 0.10, -10, 0, 0], "lf": [0.17, -0.14, 14, 0, 10]}
	c["Drink"] = SliceShared._way(rest, 6.0, [[1.0, scoop], [1.5, _o(scoop, {"rh": [-0.05, -0.40, 0.40], "lh": [0.05, -0.40, 0.40]})], [2.6, _o(scoop, {"hip": [0.0, -0.05, 0.0], "hr": [0, 4, 0], "cr": [0, 3, 0], "look": [0, 2, 0], "rh": [-0.05, 0.02, 0.26], "lh": [0.05, 0.02, 0.26], "ra": [0.4, 0.6, 0.5, 0.5, 0.5, -0.7, 1], "la": [-0.4, 0.6, 0.5, -0.5, 0.5, -0.7, 1]})], [3.8, _o(scoop, {"hip": [0.0, -0.05, 0.0], "hr": [0, 2, 0], "cr": [0, -2, 0], "look": [0, -8, 0], "rh": [-0.05, 0.02, 0.26], "lh": [0.05, 0.02, 0.26], "ra": [0.4, 0.6, 0.5, 0.5, 0.5, -0.7, 1], "la": [-0.4, 0.6, 0.5, -0.5, 0.5, -0.7, 1]})]])
	c["Look_Up"] = {"loop": 6.0, "at": [[0.0, _o(rest, {"look": [0, -28, 0], "cr": [0, -6, 0]})], [3.0, _o(rest, {"look": [5, -33, 4], "cr": [0, -8, 0]})]]}
	var mine := {}
	for n in c:
		if SliceManners.STICKS.has(who) and not n.begins_with("Doze") and n != "Look_Up": # his stick lies on the ground meanwhile
			c[n]["bare"] = true
		if WHO[who].any(func(w): return n.begins_with(w) or (w == "Tip_Back" and n == "Load_Stand")):
			mine[n] = c[n]
	return mine

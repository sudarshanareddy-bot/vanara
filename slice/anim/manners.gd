class_name SliceManners
extends RefCounted
## How each of them moves, so that one knows who it is from afar: his way to stand, walk, run,
## speak with his hands, listen, wait for a blow and give one. Moments for slice/anim/forge.gd,
## walks from slice/anim/gait.gd.
##   godot --headless -s res://tools/forge_manners.gd [-- hanuman,jambavan]     writes slice/assets/anim/manners/<who>.res
## Everybody after the first four has a file of his own, slice/anim/people/<who>.gd, found by its name:
##   static func clips() -> Dictionary    as _hanuman() below     const LIFE := {...}     const BLOWS := {...} (as below, for one)
## A clip with the name of a common one ("Idle", "Walk", "Jog_Fwd", "Gada_Ready") takes its place for
## him wherever the game plays it. The others:
##   Idle_1, 2, 3   what he does now and then while he stands      Talk_1.. with a line, Talk_Ask, Talk_Loud with ? and !
##   Hear_1, 2      while somebody else speaks                     Arms_Idle  standing with his weapon
##   Arms_<name>    any of them with his weapon in his hand (the princes with the bow: SliceShared.with_bow)
## const TEMPER := {"slow": 1.2, ...}: how he does the movements that all share, see slice/anim/shared.gd.

const HOLDS := {"jambavan": "sapling"} ## what he never puts down, not even to talk
const STICKS := {"laghu_lame": ["L", "cane"], "elder": ["R", "cane"], "dadhimukha": ["R", "goad"]} ## who has a stick, in which hand, and which
const DOWN := ["Hold", "Sit", "Bench", "Knee", "Feet", "Hug", "Wounded", "Give", "Take", "Heart", "Namaste", "Lift", "Bow_Hands"] ## what they can't do with it in the hand
## People of the crowd share a few ways of moving; "_2" is the same with left and right changed, so that neighbours are no doubles.
const SETS := {"sugriva_exile": "sugriva", "svayamprabha": "woman_2", "ocean": "guard", "r_courtier": "guard", "rama_king": "rama", "citizen1": "young", "citizen2": "young_2", "citizen3": "young", "scout": "young_2", "messenger": "young", "hillman1": "young", "hillman2": "young_2", "honey": "young_2",
	"worker1": "young", "worker2": "young_2", "worker3": "young", "woman1": "woman", "woman2": "woman_2", "woman3": "woman", "maid1": "woman_2", "maid2": "woman", "mother": "woman_2",
	"child_human": "child", "hermit": "elder", "pilgrim": "elder", "soldier": "guard", "vibhishana": "guard"}
const DIR := "res://slice/assets/anim/manners/"
const PEOPLE := "res://slice/anim/people/"

static var _files := {}


## His own file, null if he has none.
static func file_of(who: String) -> GDScript:
	if not _files.has(who):
		_files[who] = load(PEOPLE + who + ".gd") if who != "" and ResourceLoader.exists(PEOPLE + who + ".gd") else null
	return _files[who]

static var lame := false ## Laghu limps: from chapter 6 on, or once hurt() was called


## Whose way of moving somebody has: `who` as the story calls him, `card` as his body's card is called.
static func called(who: String, card: String) -> String:
	if lame and "laghu" in [who, card]:
		return "laghu_lame"
	return who if file_of(who) else String(SETS.get(card, card))


## From now on Laghu limps; `v`: he himself, if he is standing there.
static func hurt(v: SliceVanara = null) -> void:
	lame = true
	if v and v.anim:
		v.take_manner(called("laghu", "laghu"))


static var _libs := {}
static var off := "old" in OS.get_cmdline_user_args() or "old-manners" in OS.get_cmdline_user_args() ## to compare


## The common clips with his own in their places, or null if he has none of his own.
## Without `common`: only if somebody has asked before.
static func library(who: String, common: AnimationLibrary) -> AnimationLibrary:
	if _libs.has(who):
		return _libs[who]
	if off or common == null or not ResourceLoader.exists(DIR + who + ".res"):
		return null
	var out := AnimationLibrary.new()
	var own: AnimationLibrary = load(DIR + who + ".res")
	for n in common.get_animation_list():
		if not own.has_animation(n):
			out.add_animation(n, common.get_animation(n))
	for n in own.get_animation_list():
		out.add_animation(n, own.get_animation(n))
	_libs[who] = out
	return out


## The player walks and fights in the clips of the game; for a scene he gets what only his own manners have besides (sit, kneel, give, speak).
static func lend(h: SliceHero) -> void:
	if off or h.anim.has_meta("lent") or not ResourceLoader.exists(DIR + h.me.who + ".res"):
		return
	h.anim.set_meta("lent", true)
	var all: AnimationLibrary = h.anim.get_animation_library("").duplicate()
	var own: AnimationLibrary = load(DIR + h.me.who + ".res")
	for n in own.get_animation_list():
		if not all.has_animation(n):
			all.add_animation(n, own.get_animation(n))
	h.anim.remove_animation_library("")
	h.anim.add_animation_library("", all)


## A blow of his own in place of the common one of that name ("" if he has none).
static func blow(who: String, id: String) -> Dictionary:
	if off:
		return {}
	var f := file_of(who)
	return (f.get_script_constant_map().get("BLOWS", {}) if f else BLOWS.get(who, {})).get(id, {})


# like SliceMoves.M: from, hit, to are seconds in the clip
const BLOWS := {
	"hanuman": {
		"g1": {"clip": "Blow_1", "from": 0.0, "hit": 0.42, "to": 1.05, "snap": 1.25, "dmg": 17.0, "power": 1.2, "sound": "swing1"},
		"g2": {"clip": "Blow_2", "from": 0.0, "hit": 0.40, "to": 1.05, "snap": 1.25, "dmg": 19.0, "power": 1.2, "sound": "swing1"},
		"g3": {"clip": "Blow_1", "from": 0.0, "hit": 0.42, "to": 1.05, "snap": 1.25, "dmg": 17.0, "power": 1.2, "sound": "swing1"},
		"g4": {"clip": "Blow_3", "from": 0.0, "hit": 0.74, "to": 1.60, "snap": 1.25, "dmg": 34.0, "power": 1.8, "sound": "swing2"}},
	"jambavan": {
		"s2": {"clip": "Blow_1", "from": 0.0, "hit": 0.62, "to": 1.45, "snap": 1.25, "dmg": 20.0, "power": 1.2, "sound": "swing1"},
		"g_launch": {"clip": "Blow_2", "from": 0.0, "hit": 0.46, "to": 1.25, "snap": 1.25, "dmg": 22.0, "power": 1.0, "sound": "swing2"},
		"s1": {"clip": "Blow_1", "from": 0.0, "hit": 0.62, "to": 1.45, "snap": 1.25, "dmg": 20.0, "power": 1.2, "sound": "swing1"},
		"g4": {"clip": "Blow_3", "from": 0.0, "hit": 0.86, "to": 1.90, "snap": 1.25, "dmg": 34.0, "power": 1.8, "sound": "swing2"}},
}


## The body his movements are made on (BODY in his file, or the one with his name).
static func body_of(who: String) -> String:
	return file_of(who).get_script_constant_map().get("BODY", who) if file_of(who) else who


static func all() -> Array:
	var out := ["hanuman", "jambavan", "vali", "angada"]
	for f in DirAccess.get_files_at(PEOPLE) if DirAccess.dir_exists_absolute(PEOPLE) else PackedStringArray():
		if f.ends_with(".gd"):
			out.append(f.trim_suffix(".gd"))
	return out


## His own clips, and beneath them the movements that everybody shares (slice/anim/shared.gd).
static func of(who: String) -> Dictionary:
	var own := {}
	match who:
		"hanuman": own = _hanuman()
		"jambavan": own = _jambavan()
		"vali", "angada": own = SliceStagings.of(who)
		_: own = file_of(who).clips() if file_of(who) else {}
	if not own.has("Idle") or who.begins_with("r_") and not who in ["r_mother", "r_shuka", "r_general"]:
		var shares: Array = file_of(who).get_script_constant_map().get("SHARES", []) if own.has("Idle") else []
		if not shares.is_empty(): # one of them has a great scene: these he does with empty hands
			var bare: Dictionary = own.Idle.at[0][1].duplicate()
			for c in ["rw", "lw", "free"]:
				bare.erase(c)
			bare.merge({"free": [1.0], "op": [0.5, 0.5], "rh": [-0.36, -0.58, 0.12], "lh": [0.36, -0.58, 0.12]}, true)
			var can := SliceShared.of(bare, file_of(who).get_script_constant_map().get("TEMPER", {}))
			for n in can:
				if n in shares and not own.has(n):
					own[n] = can[n]
		return own # (those who only fight need no manners at table)
	own.merge(SliceWaterStagings.of(who, own.Idle.at[0][1]), true)
	if who == "angada":
		var planted := SliceWaterStagings._laghu(own.Idle.at[0][1]) # "Then hit me.": his feet stand where he put them
		own.merge({"Stands": planted.Stands, "Stance": planted.Stance})
		var behind := [] # two slow steps back, his eyes in front of him
		for i in range(own.Walk.at.size() - 1, -1, -1):
			behind.append([own.Walk.loop - own.Walk.at[i][0], own.Walk.at[i][1]])
		own["Back"] = {"loop": own.Walk.loop, "at": behind}
	var temper: Dictionary = file_of(who).get_script_constant_map().get("TEMPER", {}) if file_of(who) else {}
	var stand: Dictionary = own.Idle.at[0][1]
	var all_do := SliceShared.of(stand, {"staff": who == "jambavan", "palm": palm(who)}.merged(temper, true))
	if STICKS.has(who): # for some things he lays the stick down (slice/vanara.gd)
		var bare := _empty(who, stand)
		var without := SliceShared.of(bare, temper)
		for n in without:
			if DOWN.any(func(d): return n.begins_with(d)):
				without[n]["bare"] = true
				all_do[n] = without[n]
	var feast := SliceFestive.of(who, stand if not STICKS.has(who) else _empty(who, stand), temper)
	for n in feast:
		if STICKS.has(who):
			feast[n]["bare"] = true
	feast.merge(SliceFestive.small(who, stand, {"staff": who == "jambavan"}.merged(temper, true)))
	var gives := SliceGiving.of(who, stand if not STICKS.has(who) else _empty(who, stand), all_do, temper)
	return all_do.merged(feast, true).merged(gives, true).merged(own, true)


## How he stands when his stick lies on the ground.
static func _empty(who: String, stand: Dictionary) -> Dictionary:
	var bare := stand.duplicate()
	for c in ["rw", "lw", "free"]:
		bare.erase(c)
	var left: bool = STICKS[who][0] == "L"
	bare.merge({"free": [1.0], "op": [0.5, 0.5], "lh" if left else "rh": [0.31 if left else -0.31, -0.62, 0.08]}, true)
	return bare


## How he breathes and keeps his balance.
static func life(who: String) -> Dictionary:
	if file_of(who):
		return file_of(who).get_script_constant_map().get("LIFE", {})
	return {
		"hanuman": {"breath": 3.0, "deep": 1.0, "sway": 6.0, "wide": 0.010},
		"jambavan": {"breath": 4.0, "deep": 1.7, "sway": 8.0, "wide": 0.020},
		"vali": {"breath": 4.2, "deep": 1.5, "sway": 9.0, "wide": 0.010},
		"angada": {"breath": 2.7, "deep": 1.2, "sway": 6.0, "wide": 0.010},
	}.get(who, {})


static func _over(a: Dictionary, b: Dictionary) -> Dictionary:
	return a.merged(b, true)


## Something he does from his way of standing and back to it: [[seconds, changes], ...].
static func _from(stand: Dictionary, secs: float, steps: Array) -> Dictionary:
	var first := stand.duplicate()
	var last := stand.duplicate()
	for m in steps: # a hand that was turned must come back, too
		for c in m[1]:
			if stand.has(c):
				continue
			var v: Array = SliceForge.REST[c].duplicate()
			if c in ["ra", "la"]:
				v = m[1][c].slice(0, 6) + [0.0]
			if not first.has(c):
				first[c] = v
			last[c] = v
	return {"at": [[0.0, first]] + steps.map(func(m): return [m[0], _over(stand, m[1])]) + [[secs, last]]}


# ------------------------------------------------------------------ Hanuman
## How much further apart his joined hands stay than Rama's, because his palms are thicker: read from
## the middle of his fist ("held" in his card); nobody without that number keeps a distance of his own.
static func palm(who: String) -> float:
	var h: Dictionary = SliceCharacters.card(who).get("held", {})
	return clampf((-float(h.L[1]) - 0.074) * 0.6, 0.0, 0.03) if h.has("L") else 0.0


## The strongest of them all, and the humblest. Light on his feet, chest open, every step a
## little spring; when he speaks his hand goes to his heart, and before Rama's name he bows.
static func _hanuman() -> Dictionary:
	var stand := {"hip": [-0.025, -0.035, 0.0], "hr": [-6, 1, -2], "cr": [4, -3, 3], "look": [3, 1], "free": [1.0], "op": [0.55, 0.6],
		"rh": [-0.335, -0.595, 0.09], "lh": [0.35, -0.58, 0.07], "re": [-0.45, -0.1, -0.9], "le": [0.45, -0.1, -0.9],
		"rf": [-0.15, -0.03, -20, 0, 0], "lf": [0.17, 0.10, 26, 0, 0], "rk": [-0.25, 0, 1], "lk": [0.3, 0, 1]}
	var heart := {"rh": [-0.03, -0.17, 0.27], "ra": [0.90, 0.42, 0.10, -0.1, 0.05, -1.0, 1.0], "op": [0.9, 0.6], "re": [-1.0, -0.55, 0.25]}
	var joined := {"rh": [-0.032 - palm("hanuman"), -0.12, 0.34], "lh": [0.032 + palm("hanuman"), -0.12, 0.34], "ra": [0.0, 0.94, 0.34, 1, 0, 0, 1], "la": [0.0, 0.94, 0.34, -1, 0, 0, 1], "op": [1, 1],
		"re": [-1.0, -0.6, 0.0], "le": [1.0, -0.6, 0.0]}
	# the mace lies on his right shoulder
	var armed := _over(stand, {"free": [0.0], "op": [0, 0.6], "rh": [-0.27, -0.20, 0.27], "rw": [-0.10, 0.62, -0.78], "re": [-0.8, -0.8, 0.0]})
	var ready := {"hip": [0.0, -0.17, 0.0], "hr": [-24, 9, 2], "cr": [-8, 9, 0], "look": [2, 3], "free": [0.0], "op": [0, 0.35],
		"rh": [-0.46, -0.14, 0.14], "rw": [-0.60, 0.72, -0.10], "lh": [0.24, -0.16, 0.44], "la": [0.1, 0.75, 0.6, -0.75, -0.2, 0.6, 0.8], "re": [-0.9, -0.5, -0.3], "le": [0.9, -0.6, 0.0],
		"lf": [0.17, 0.28, 8, 0, 0], "rf": [-0.20, -0.22, -44, 0, 12], "lk": [0.35, 0, 1], "rk": [-0.5, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 6.0, "at": [[0.0, stand], [2.6, _over(stand, {"look": [8, 0], "rh": [-0.335, -0.585, 0.10]})], [4.2, _over(stand, {"look": [-4, 2]})]]}
	# his hand on his heart, the eyes down: he thinks of Rama
	c["Idle_1"] = _from(stand, 4.6, [
		[0.75, _over(heart, {"look": [0, 6], "cr": [2, 0, 2]})],
		[1.5, _over(heart, {"look": [-2, 24], "cr": [0, 8, 0], "hr": [-3, 4, 0], "lh": [0.35, -0.50, 0.14]})],
		[2.9, _over(heart, {"look": [-2, 25], "cr": [0, 9, 0], "hr": [-3, 4, 0], "lh": [0.35, -0.50, 0.14]})],
		[3.6, _over(heart, {"look": [4, -8], "cr": [2, -7, 1], "rh": [-0.06, -0.20, 0.30]})]])
	# up on his toes, a hand over his eyes: is there something?
	c["Idle_2"] = _from(stand, 4.4, [
		[0.5, {"hip": [0.0, -0.09, 0.0], "cr": [-4, 7, 0], "hr": [0, 6, 0], "look": [-10, 8], "lh": [0.34, -0.38, 0.2]}],
		[0.95, {"hip": [0.0, 0.035, 0.03], "hr": [10, 3, 0], "cr": [10, -2, 0], "look": [38, -6], "lh": [0.13, 0.185, 0.30], "la": [-0.90, 0.25, 0.25, 0.1, -0.85, 0.35, 1], "op": [0.5, 1.0], "le": [1.0, -0.1, 0.1], "rf": [-0.15, -0.03, -14, 0, 24], "lf": [0.17, 0.10, 26, 0, 26]}],
		[2.0, {"hip": [0.0, 0.035, 0.03], "hr": [-2, 3, 0], "cr": [0, -2, 0], "look": [2, -7], "lh": [0.13, 0.185, 0.30], "la": [-0.90, 0.25, 0.25, 0.1, -0.85, 0.35, 1], "op": [0.5, 1.0], "le": [1.0, -0.1, 0.1], "rf": [-0.15, -0.03, -14, 0, 24], "lf": [0.17, 0.10, 26, 0, 26]}],
		[2.9, {"hip": [0.0, 0.03, 0.03], "hr": [-14, 3, 0], "cr": [-12, -2, 0], "look": [-42, -5], "lh": [0.13, 0.185, 0.30], "la": [-0.90, 0.25, 0.25, 0.1, -0.85, 0.35, 1], "op": [0.5, 1.0], "le": [1.0, -0.1, 0.1], "rf": [-0.15, -0.03, -14, 0, 22], "lf": [0.17, 0.10, 26, 0, 24]}],
		[3.5, {"hip": [0, -0.07, 0], "look": [-10, 4], "lh": [0.36, -0.30, 0.24]}]])
	# rolls his great shoulders
	c["Idle_3"] = _from(stand, 3.2, [
		[0.6, {"cr": [2, 6, 0], "look": [2, 8], "rh": [-0.40, -0.40, 0.20], "lh": [0.42, -0.38, 0.18]}],
		[1.3, {"cr": [4, -13, 2], "hr": [-4, -2, -1], "look": [3, -9], "rh": [-0.54, -0.34, -0.10], "lh": [0.56, -0.32, -0.12], "op": [0, 0]}],
		[2.0, {"cr": [4, -8, 2], "look": [3, -2], "rh": [-0.42, -0.50, -0.02], "lh": [0.44, -0.48, -0.04], "op": [0.1, 0.1]}]])
	c["Arms_Idle"] = {"loop": 6.0, "at": [[0.0, armed], [2.6, _over(armed, {"look": [10, 0], "rh": [-0.27, -0.19, 0.27]})], [4.2, _over(armed, {"look": [-6, 2]})]]}
	# ---- speaking
	# from the heart, then given with an open hand
	c["Talk_1"] = _from(stand, 3.6, [
		[0.55, _over(heart, {"look": [0, 6], "cr": [2, 3, 1]})],
		[1.25, _over(heart, {"look": [0, 10], "cr": [0, 6, 0]})],
		[1.85, {"rh": [-0.22, -0.06, 0.52], "ra": [0.10, 0.18, 1.0, 0.25, 1.0, -0.1, 1], "op": [0.95, 0.6], "re": [-0.8, -0.8, -0.2], "cr": [8, 4, 1], "look": [0, -1]}],
		[2.7, {"rh": [-0.25, -0.10, 0.50], "ra": [0.05, 0.10, 1.0, 0.25, 1.0, -0.1, 1], "op": [0.95, 0.6], "re": [-0.8, -0.8, -0.2], "cr": [7, 3, 1], "look": [0, 3]}]])
	# both hands show how great it is
	c["Talk_2"] = _from(stand, 3.4, [
		[0.45, {"rh": [-0.16, -0.26, 0.36], "lh": [0.16, -0.26, 0.36], "ra": [0.5, 0.2, 0.9, 0.9, 0.3, -0.4, 0.8], "la": [-0.5, 0.2, 0.9, -0.9, 0.3, -0.4, 0.8], "op": [0.9, 0.9], "cr": [2, 5, 0], "look": [0, 5]}],
		[1.0, {"rh": [-0.52, -0.06, 0.34], "lh": [0.52, -0.06, 0.34], "ra": [-0.35, 0.45, 0.8, 0.8, 0.5, 0.3, 1], "la": [0.35, 0.45, 0.8, -0.8, 0.5, 0.3, 1], "op": [1, 1], "cr": [2, -7, 0], "look": [0, -6], "hip": [0, -0.02, 0.02]}],
		[2.0, {"rh": [-0.48, -0.12, 0.38], "lh": [0.48, -0.12, 0.38], "ra": [-0.25, 0.35, 0.9, 0.8, 0.5, 0.3, 1], "la": [0.25, 0.35, 0.9, -0.8, 0.5, 0.3, 1], "op": [1, 1], "cr": [2, -3, 0], "look": [0, 0]}]])
	# joined hands, a bow: my lord
	c["Talk_3"] = _from(stand, 3.8, [
		[0.6, _over(joined, {"look": [0, 6], "cr": [0, 3, 0], "hr": [0, 2, 0]})],
		[1.3, _over(joined, {"look": [0, 32], "cr": [0, 17, 0], "hr": [0, 12, 0], "hip": [0, -0.06, -0.05]})],
		[2.1, _over(joined, {"look": [0, 30], "cr": [0, 16, 0], "hr": [0, 11, 0], "hip": [0, -0.06, -0.05]})],
		[2.9, _over(joined, {"look": [0, 0], "cr": [0, 0, 0], "hr": [0, 2, 0]})]])
	c["Talk_Ask"] = _from(stand, 2.8, [
		[0.5, {"look": [6, -4], "cr": [6, 4, 5], "lh": [0.32, -0.08, 0.46], "la": [0.25, 0.1, 1.0, -0.2, 1.0, -0.1, 1], "op": [0.5, 0.95]}],
		[1.7, {"look": [-3, 0], "cr": [4, 5, -2], "lh": [0.35, -0.11, 0.45], "la": [0.35, 0.05, 1.0, -0.2, 1.0, -0.1, 1], "op": [0.5, 0.95]}]])
	# the fist into the palm, and up to the sky
	c["Talk_Loud"] = _from(stand, 3.0, [
		[0.35, {"rh": [-0.42, -0.06, 0.20], "lh": [0.10, -0.24, 0.38], "la": [-0.7, 0.2, 0.6, -0.5, 0.2, -0.8, 1], "op": [0, 0.95], "cr": [-12, -4, 2], "look": [0, -2]}],
		[0.52, {"rh": [-0.02, -0.22, 0.36], "rw": [0, 1, 0], "lh": [0.07, -0.24, 0.40], "la": [-0.7, 0.2, 0.6, -0.5, 0.2, -0.8, 1], "op": [0, 0.95], "cr": [8, 7, 0], "look": [0, 5], "hip": [0, -0.06, 0.03]}],
		[0.95, {"rh": [-0.03, -0.23, 0.35], "lh": [0.07, -0.25, 0.39], "la": [-0.7, 0.2, 0.6, -0.5, 0.2, -0.8, 1], "op": [0, 0.95], "cr": [6, 6, 0], "look": [0, 3]}],
		[1.35, {"rh": [-0.34, 0.42, 0.26], "ra": [0, 1, 0.1, 0.9, 0, 0.5, 0.5], "op": [0, 0.5], "re": [-1, 0, 0.2], "cr": [-6, -10, 3], "look": [-4, -14], "hip": [-0.02, 0.0, 0.02]}],
		[2.1, {"rh": [-0.35, 0.40, 0.25], "ra": [0, 1, 0.1, 0.9, 0, 0.5, 0.5], "op": [0, 0.5], "re": [-1, 0, 0.2], "cr": [-5, -8, 3], "look": [-3, -10], "hip": [-0.02, 0.0, 0.02]}]])
	# ---- listening: he bends to who speaks, and nods
	c["Hear_1"] = _from(stand, 2.8, [
		[0.6, {"cr": [2, 7, 4], "look": [3, 6], "hr": [-3, 4, 0]}], [1.0, {"cr": [2, 8, 4], "look": [3, 13], "hr": [-3, 4, 0]}],
		[1.4, {"cr": [2, 7, 4], "look": [3, 4], "hr": [-3, 4, 0]}], [1.8, {"cr": [2, 7, 4], "look": [3, 10], "hr": [-3, 4, 0]}]])
	c["Hear_2"] = _from(stand, 3.4, [
		[0.7, _over(heart, {"look": [0, 4], "cr": [2, 3, 0]})], [2.3, _over(heart, {"look": [0, 12], "cr": [2, 6, 0]})]])
	# ---- on his feet: he hardly touches the ground
	var walk := {"pace": 1.55, "round": 0.98, "carry": 0.60, "wide": 0.085, "out": 10.0, "lift": 0.09, "kick": 30.0, "push": 50.0, "low": 0.03, "bob": 0.026, "roll": 0.016,
		"twist": 8.0, "chest": 8.0, "tilt": 2.5, "lean": 2.0, "bend": -3.0, "nod": 0.0, "arm": [0.335, -0.575, 0.05, 0.22, 0.08], "re": [-0.35, -0.1, -0.95], "le": [0.35, -0.1, -0.95], "op": [0.4, 0.4]}
	c["Walk"] = SliceGait.make(walk)
	c["Walk_Formal"] = c["Walk"]
	c["Arms_Walk"] = SliceGait.make(_over(walk, {"with": {"free": [0.0], "op": [0, 0.4], "rw": [-0.10, 0.62, -0.78], "re": [-0.8, -0.8, 0.0],
		"rh": func(u: float) -> Array: return [-0.27, -0.20 + 0.010 * sin(2.0 * TAU * (u - 0.1)), 0.27]}}))
	var run := {"pace": 6.2, "round": 0.70, "carry": 0.28, "front": 0.34, "wide": 0.07, "out": 4.0, "lift": 0.30, "kick": 95.0, "strike": 4.0, "push": 62.0, "low": 0.07, "bob": 0.060, "roll": 0.010,
		"twist": 14.0, "chest": 13.0, "tilt": 3.0, "lean": 15.0, "bend": 6.0, "nod": 2.0, "late": 0.03, "arm": [0.34, -0.26, 0.10, 0.36, 0.14], "re": [-0.7, -0.3, -0.9], "le": [0.7, -0.3, -0.9], "op": [0, 0.3]}
	c["Jog_Fwd"] = SliceGait.make(run)
	# the mace trails behind him, low, ready to come round
	c["Arms_Run"] = SliceGait.make(_over(run, {"with": {"free": [0.0], "op": [0, 0.3], "re": [-0.8, 0.1, -0.6],
		"rw": func(u: float) -> Array: return [-0.42, -0.10 + 0.10 * sin(2.0 * TAU * u), -0.90],
		"rh": func(u: float) -> Array: return [-0.46, -0.36 + 0.03 * sin(2.0 * TAU * (u - 0.1)), -0.10 + 0.10 * cos(TAU * (u - 0.03))]}}))
	# ---- fighting: low, on springs, a free hand that measures the distance
	c["Gada_Ready"] = {"loop": 1.3, "at": [[0.0, ready], [0.65, _over(ready, {"hip": [0.02, -0.125, 0.02], "cr": [-12, 6, 0], "rh": [-0.47, -0.10, 0.13], "lh": [0.25, -0.12, 0.45], "rf": [-0.20, -0.22, -44, 0, 20]})]]}
	# he throws himself round with it: one great sweep from the right, his whole weight behind
	c["Blow_1"] = {"hit": 0.42, "at": [
		[0.00, ready],
		[0.20, _over(ready, {"hip": [-0.10, -0.23, -0.12], "hr": [-52, 6, 6], "cr": [-40, 2, 5], "look": [12, 3], "rh": [-0.42, 0.10, -0.12], "rw": [-0.78, 0.58, -0.30], "lh": [0.10, -0.06, 0.46], "lf": [0.16, 0.20, 0, 0.10, 10]})],
		[0.33, _over(ready, {"hip": [0.02, -0.22, 0.12], "hr": [-6, 14, 0], "cr": [-22, 10, 0], "rh": [-0.52, 0.0, 0.14], "rw": [-0.95, 0.20, -0.30], "lh": [0.34, -0.16, 0.24], "lf": [0.18, 0.56, 14, 0, -8], "rf": [-0.20, -0.22, -30, 0, 34], "la": [0, 0.5, 0.8, -1, 0, 0, 0]})],
		[0.42, _over(ready, {"hip": [0.08, -0.24, 0.26], "hr": [30, 18, -4], "cr": [14, 14, -4], "rh": [-0.20, -0.10, 0.55], "rw": [-0.45, 0.02, 0.95], "lh": [0.44, -0.24, -0.02], "lf": [0.18, 0.56, 14, 0, 0], "rf": [-0.18, -0.20, 0, 0, 52], "la": [0, 0.5, 0.8, -1, 0, 0, 0]})],
		[0.53, _over(ready, {"hip": [0.10, -0.23, 0.29], "hr": [54, 17, -6], "cr": [46, 12, -8], "look": [-6, 4], "rh": [0.26, -0.10, 0.44], "rw": [0.95, 0.10, 0.20], "lh": [0.46, -0.20, -0.22], "lf": [0.18, 0.56, 14, 0, 0], "rf": [-0.16, -0.10, 20, 0, 60], "la": [0, 0.5, 0.8, -1, 0, 0, 0]})],
		[0.68, _over(ready, {"hip": [0.10, -0.20, 0.28], "hr": [56, 14, -5], "cr": [52, 8, -8], "look": [-4, 4], "rh": [0.32, 0.0, 0.26], "rw": [0.70, 0.45, -0.55], "lh": [0.44, -0.22, -0.18], "lf": [0.18, 0.56, 14, 0, 0], "rf": [-0.16, -0.10, 20, 0, 56], "la": [0, 0.5, 0.8, -1, 0, 0, 0]})],
		[1.05, _over(ready, {"hip": [0, -0.16, 0.14], "lf": [0.17, 0.42, 8, 0, 0], "rf": [-0.20, -0.08, -44, 0, 12]})]]}
	# and back, rising from the left hip over his head
	c["Blow_2"] = {"hit": 0.40, "at": [
		[0.00, ready],
		[0.18, _over(ready, {"hip": [0.08, -0.28, 0.02], "hr": [30, 14, -4], "cr": [48, 14, -6], "look": [-14, 4], "rh": [0.22, -0.30, 0.34], "rw": [0.75, -0.35, -0.50], "lh": [0.34, -0.20, 0.20], "la": [0, 0.5, 0.8, -1, 0, 0, 0]})],
		[0.31, _over(ready, {"hip": [0.02, -0.18, 0.14], "hr": [8, 6, 0], "cr": [18, 4, 0], "rh": [0.12, -0.24, 0.50], "rw": [0.85, -0.10, 0.50], "lh": [0.44, -0.10, 0.10], "rf": [-0.18, 0.18, -20, 0.12, 20], "la": [0, 0.5, 0.8, -1, 0, 0, 0]})],
		[0.40, _over(ready, {"hip": [-0.04, -0.06, 0.24], "hr": [-14, 0, 2], "cr": [-10, -6, 3], "rh": [-0.14, 0.04, 0.56], "rw": [0.15, 0.42, 0.92], "lh": [0.48, -0.10, -0.06], "rf": [-0.18, 0.42, -20, 0, 0], "lf": [0.17, 0.16, 26, 0, 24], "la": [0, 0.5, 0.8, -1, 0, 0, 0]})],
		[0.54, _over(ready, {"hip": [-0.06, 0.0, 0.26], "hr": [-36, -4, 4], "cr": [-36, -14, 6], "look": [4, -4], "rh": [-0.42, 0.40, 0.20], "rw": [-0.60, 0.78, -0.20], "lh": [0.44, -0.18, 0.10], "rf": [-0.18, 0.42, -20, 0, 0], "lf": [0.17, 0.16, 30, 0, 44], "la": [0, 0.5, 0.8, -1, 0, 0, 0]})],
		[0.70, _over(ready, {"hip": [-0.05, -0.05, 0.24], "hr": [-36, 0, 4], "cr": [-32, -8, 5], "rh": [-0.46, 0.30, 0.06], "rw": [-0.40, 0.65, -0.65], "rf": [-0.18, 0.42, -20, 0, 0], "lf": [0.17, 0.20, 30, 0, 36]})],
		[1.05, _over(ready, {"hip": [0, -0.16, 0.16], "lf": [0.17, 0.44, 8, 0, 0], "rf": [-0.20, -0.06, -44, 0, 12]})]]}
	# he springs up, gathers himself in the air and comes down like a mountain
	c["Blow_3"] = {"hit": 0.74, "at": [
		[0.00, ready],
		[0.20, _over(ready, {"hip": [0, -0.38, -0.06], "hr": [-10, 26, 0], "cr": [-10, 18, 0], "look": [0, -8], "rh": [-0.42, -0.38, -0.10], "rw": [-0.35, -0.20, -0.9], "lh": [0.44, -0.40, -0.10], "la": [0, 0.5, 0.8, -1, 0, 0, 0], "lf": [0.17, 0.14, 10, 0, 8], "rf": [-0.18, -0.10, -20, 0, 20]})],
		[0.36, _over(ready, {"hip": [0, 0.42, 0.10], "hr": [0, -4, 0], "cr": [0, -18, 0], "look": [0, 14], "rh": [-0.10, 0.44, 0.20], "rw": [0.05, 0.55, -0.80], "lh": [0.10, 0.36, 0.24], "on": [1, -0.17], "lf": [0.14, 0.06, 6, 0.30, 50], "rf": [-0.15, -0.20, -10, 0.46, 80]})],
		[0.54, _over(ready, {"hip": [0, 0.62, 0.16], "hr": [0, -8, 0], "cr": [0, -26, 0], "look": [0, 26], "rh": [-0.05, 0.50, 0.04], "rw": [0, -0.10, -1.0], "on": [1, -0.17], "lf": [0.16, 0.16, 6, 0.72, 40], "rf": [-0.17, -0.14, -10, 0.80, 80], "lk": [0.4, 0, 1], "rk": [-0.4, 0, 1]})],
		[0.67, _over(ready, {"hip": [0, 0.20, 0.22], "hr": [0, 18, 0], "cr": [0, 4, 0], "look": [0, 26], "rh": [-0.05, 0.40, 0.42], "rw": [0, 0.90, 0.10], "on": [1, -0.17], "lf": [0.20, 0.44, 12, 0.18, 0], "rf": [-0.20, -0.02, -16, 0.16, 40]})],
		[0.74, _over(ready, {"hip": [0, -0.40, 0.24], "hr": [0, 34, 0], "cr": [0, 32, 0], "look": [0, 24], "rh": [-0.05, -0.14, 0.56], "rw": [0, 0.80, 0.90], "on": [1, -0.17], "lf": [0.22, 0.56, 16, 0, 0], "rf": [-0.22, -0.10, -20, 0, 44]})],
		[0.84, _over(ready, {"hip": [0, -0.46, 0.24], "hr": [0, 37, 0], "cr": [0, 37, 0], "look": [0, 20], "rh": [-0.05, -0.18, 0.54], "rw": [0, 1.0, 0.85], "on": [1, -0.17], "lf": [0.22, 0.56, 16, 0, 0], "rf": [-0.22, -0.10, -20, 0, 44]})],
		[1.12, _over(ready, {"hip": [0, -0.42, 0.24], "hr": [0, 34, 0], "cr": [0, 30, 0], "look": [0, 2], "rh": [-0.06, -0.17, 0.53], "rw": [0, 0.9, 0.9], "on": [1, -0.17], "lf": [0.22, 0.56, 16, 0, 0], "rf": [-0.22, -0.10, -20, 0, 40]})],
		[1.60, _over(ready, {"hip": [0, -0.16, 0.14], "lf": [0.17, 0.42, 8, 0, 0], "rf": [-0.20, -0.08, -44, 0, 12]})]]}
	# ---- the leap over the sea. In the air his body is laid forward by the flight itself (extras/great_leap.gd):
	# here he is upright, stretched, one arm ahead over his head, the other back along his side, one knee drawn up
	var soar := {"hip": [0.0, 0.07, 0.0], "hr": [6, 4, 0], "cr": [-12, 6, 0], "look": [0, -42], "free": [1.0], "op": [0.75, 0.55],
		"rh": [-0.13, 0.60, 0.16], "ra": [0.0, 1.0, 0.1, 0.9, 0.0, 0.2, 1], "re": [-1.0, 0.1, 0.1], "lh": [0.36, -0.52, -0.16], "le": [0.7, -0.1, -0.7],
		"lf": [0.09, -0.10, 4, 0.05, 58], "rf": [-0.12, -0.16, -4, 0.36, 66], "lk": [0.15, 0, 1], "rk": [-0.25, 0, 1]}
	c["Soar"] = {"loop": 3.2, "at": [[0.0, soar], [1.1, _over(soar, {"cr": [-10, 8, 2], "lh": [0.39, -0.48, -0.20], "rf": [-0.12, -0.18, -4, 0.33, 68]})], [2.2, _over(soar, {"cr": [-14, 3, -2], "rh": [-0.10, 0.62, 0.14], "lf": [0.09, -0.12, 4, 0.08, 60]})]]}
	# deep down, both hands flat on the rock before him: the mountain feels it
	var press := {"hip": [0.0, -0.46, -0.12], "hr": [0, 34, 0], "cr": [0, 20, 0], "look": [0, -34], "free": [1.0], "op": [1, 1],
		"rh": [-0.24, -0.60, 0.46], "lh": [0.24, -0.60, 0.46], "ra": [0.1, -0.35, 0.9, 0.0, -0.9, -0.4, 1], "la": [-0.1, -0.35, 0.9, 0.0, -0.9, -0.4, 1], "re": [-0.9, 0.1, -0.4], "le": [0.9, 0.1, -0.4],
		"lf": [0.20, 0.10, 14, 0, 6], "rf": [-0.20, -0.26, -14, 0, 34], "lk": [0.5, 0, 1], "rk": [-0.5, 0, 1]}
	c["Soar_Press"] = {"loop": 2.4, "at": [[0.0, press], [1.2, _over(press, {"hip": [0.0, -0.49, -0.13], "cr": [0, 23, 0]})]]}
	# his hand goes down to the mountain that offers him rest
	c["Soar_Touch"] = {"loop": 2.0, "at": [[0.0, _over(soar, {"lh": [0.34, 0.12, 0.58], "la": [0.0, 0.5, 0.9, 0.0, -0.9, 0.5, 1], "le": [0.9, -0.2, 0.0], "op": [0.75, 1.0], "look": [22, -22]})]]}
	# he stands in the air before her, his hands joined
	var air := _over(joined, {"hip": [0, 0.0, 0.0], "hr": [0, 4, 0], "look": [0, -8], "free": [1.0], "lf": [0.09, -0.06, 6, 0.04, 50], "rf": [-0.10, -0.12, -6, 0.22, 58], "lk": [0.2, 0, 1], "rk": [-0.25, 0, 1]})
	c["Soar_Hover"] = {"loop": 4.0, "at": [[0.0, air], [2.0, _over(air, {"hip": [0, 0.03, 0.0], "cr": [0, 3, 0]})]]}
	# both arms under a mountain: he strains against it, and then bears it over his head
	var under := {"hip": [0.0, -0.30, -0.04], "cr": [-6, 0, 0], "look": [0, 26], "lh": [0.34, 0.24, 0.40], "rh": [-0.34, 0.24, 0.40], "la": [0.0, 1.0, 0.1, 0.0, 0.0, 1.0, 1], "ra": [0.0, 1.0, 0.1, 0.0, 0.0, 1.0, 1], "le": [0.9, -0.4, 0.0], "re": [-0.9, -0.4, 0.0]}
	c["Mountain_Strain"] = {"loop": 1.3, "at": [[0.0, _over(press, under)], [0.65, _over(press, _over(under, {"hip": [0.0, -0.26, -0.02], "cr": [-9, 2, 0]}))]]}
	c["Mountain_Bear"] = {"loop": 3.0, "at": [[0.0, _over(air, _over(under, {"hip": [0, 0.0, 0.0], "lh": [0.30, 0.56, 0.10], "rh": [-0.30, 0.56, 0.10]}))], [1.5, _over(air, _over(under, {"hip": [0, 0.03, 0.0], "cr": [-3, 0, 0], "lh": [0.30, 0.55, 0.12], "rh": [-0.30, 0.55, 0.12]}))]]}
	# he flies with the whole mountain on his right palm, high beside his head; his face is free and looks where he is going
	var palm := _over(soar, {"cr": [4, 2, 5], "look": [4, -6, 0], "op": [1.0, 0.55], "rh": [-0.36, 0.56, 0.04], "ra": [-0.8, 0.0, -0.5, 0.0, 1.0, 0.0, 1], "re": [-0.9, -0.5, 0.1]})
	c["Mountain_Palm"] = {"loop": 3.2, "at": [[0.0, palm], [1.6, _over(palm, {"hip": [0.0, 0.05, 0.0], "rh": [-0.36, 0.57, 0.04], "lh": [0.39, -0.48, -0.20], "rf": [-0.12, -0.18, -4, 0.33, 68], "lf": [0.09, -0.12, 4, 0.08, 60]})]]}
	return c


# ------------------------------------------------------------------ Jambavan
## The oldest of them all. He carries his weight low and lets the staff help; nothing he does
## is quick until it has to be. He shakes his head at the young, and laughs with his belly.
const FOOT := 1.05 ## of his staff, from the fist to its end

## The staff stands on the ground at (x, z) and his fist holds it at `fist` (from between the shoulders, not turning with the chest).
static func _staff(x: float, z: float, fist: Vector2) -> Dictionary:
	var foot := Vector3(x, 0, z)
	var low := Vector3(fist.x, 0, fist.y)
	var off := low - foot
	var up := sqrt(maxf(0.1, FOOT * FOOT - off.length_squared()))
	return {"rh": [fist.x, up - 1.571 + 0.02, fist.y - 0.058, 2.0], "rw": [off.x, up, off.z, 1.0]}


static func _jambavan() -> Dictionary:
	var stand := _over(_staff(-0.52, 0.34, Vector2(-0.53, 0.37)), {"hip": [-0.045, -0.055, 0.0], "hr": [-5, 5, -3], "cr": [-3, 9, 4], "look": [2, 2], "free": [0.0], "op": [0, 0.6],
		"lh": [0.47, -0.52, 0.16], "re": [-0.8, -0.7, -0.4], "le": [0.9, -0.1, -0.7],
		"rf": [-0.19, 0.0, -18, 0, 0], "lf": [0.21, 0.06, 26, 0, 0], "rk": [-0.25, 0, 1], "lk": [0.3, 0, 1]})
	var ready := {"hip": [0.0, -0.17, -0.02], "hr": [-30, 10, 0], "cr": [-14, 12, 0], "look": [0, 4], "free": [0.0],
		"rh": [-0.40, -0.38, 0.20], "rw": [1.0, 0.45, 0.20], "on": [1, 0.42], "lh": [0.2, -0.2, 0.4], "re": [-0.9, -0.5, -0.4], "le": [0.9, -0.7, 0.1],
		"lf": [0.22, 0.26, 10, 0, 0], "rf": [-0.24, -0.20, -46, 0, 0], "lk": [0.4, 0, 1], "rk": [-0.5, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 8.0, "at": [[0.0, stand], [2.4, _over(stand, {"look": [10, 3]})], [4.0, _over(stand, {"hip": [0.02, -0.06, 0.0], "hr": [-3, 5, 2], "cr": [-3, 10, -2], "look": [4, 4]})], [6.0, _over(stand, {"hip": [0.02, -0.06, 0.0], "hr": [-3, 5, 2], "cr": [-3, 10, -2], "look": [-8, 2]})]]}
	c["Arms_Idle"] = c["Idle"]
	# strokes his beard and thinks
	c["Idle_1"] = _from(stand, 5.4, [
		[0.9, {"lh": [0.06, -0.04, 0.44], "la": [-0.45, 0.85, 0.25, -0.1, 0.25, -1.0, 1], "op": [0, 0.55], "le": [0.9, -0.8, 0.2], "look": [6, 8], "cr": [-1, 10, 2]}],
		[1.7, {"lh": [0.05, -0.17, 0.46], "la": [-0.45, 0.75, 0.25, -0.1, 0.35, -1.0, 1], "op": [0, 0.35], "le": [0.9, -0.8, 0.2], "look": [6, 5], "cr": [-1, 9, 2]}],
		[2.5, {"lh": [0.06, -0.04, 0.44], "la": [-0.45, 0.85, 0.25, -0.1, 0.25, -1.0, 1], "op": [0, 0.55], "le": [0.9, -0.8, 0.2], "look": [12, 2], "cr": [0, 8, 2]}],
		[3.4, {"lh": [0.05, -0.18, 0.46], "la": [-0.45, 0.75, 0.25, -0.1, 0.35, -1.0, 1], "op": [0, 0.35], "le": [0.9, -0.8, 0.2], "look": [12, 4], "cr": [0, 9, 2]}],
		[4.3, {"lh": [0.34, -0.36, 0.34], "look": [4, 4]}]])
	# a hand in the small of his back, and up straight with a groan
	c["Idle_2"] = _from(stand, 4.8, [
		[0.8, {"lh": [0.36, -0.46, -0.10], "la": [-0.5, -0.75, -0.2, -0.1, 0, 1, 0.9], "op": [0, 0.8], "le": [0.9, 0, -0.9], "cr": [-3, 13, 2], "look": [0, 10]}],
		[1.8, {"lh": [0.33, -0.47, -0.15], "la": [-0.5, -0.75, -0.2, -0.1, 0, 1, 0.9], "op": [0, 0.8], "le": [0.9, 0, -0.9], "hip": [-0.02, -0.02, 0.05], "hr": [-3, -5, 0], "cr": [-3, -13, 2], "look": [0, -18]}],
		[2.8, {"lh": [0.33, -0.47, -0.15], "la": [-0.5, -0.75, -0.2, -0.1, 0, 1, 0.9], "op": [0, 0.8], "le": [0.9, 0, -0.9], "hip": [-0.02, -0.02, 0.05], "hr": [-3, -5, 0], "cr": [-3, -12, -3], "look": [-10, -14]}],
		[3.6, {"lh": [0.44, -0.44, 0.02], "cr": [-3, 13, 3], "look": [-4, 12], "hip": [-0.04, -0.07, 0.0]}]])
	# smells the air, as a bear does
	c["Idle_3"] = _from(stand, 4.0, [
		[0.7, {"cr": [6, 2, 3], "look": [18, -14]}], [1.0, {"cr": [7, 1, 3], "look": [21, -19]}], [1.25, {"cr": [7, 2, 3], "look": [23, -14]}], [1.5, {"cr": [7, 1, 3], "look": [26, -20]}],
		[2.3, {"cr": [-10, 3, 3], "look": [-18, -12]}], [2.6, {"cr": [-10, 2, 3], "look": [-22, -18]}], [2.9, {"cr": [-10, 3, 3], "look": [-23, -10]}]])
	# ---- speaking: the free hand tells it, slowly
	c["Talk_1"] = _from(stand, 4.2, [
		[0.7, {"lh": [0.24, -0.08, 0.48], "la": [-0.2, 0.15, 1.0, 0.0, 1.0, -0.2, 1], "op": [0, 0.8], "cr": [-6, 10, 3], "look": [0, 5]}],
		[1.7, {"lh": [0.58, 0.03, 0.40], "la": [0.55, 0.2, 0.8, -0.1, 1.0, -0.1, 1], "op": [0, 0.9], "cr": [6, 7, 4], "look": [5, 0]}],
		[2.6, {"lh": [0.57, -0.02, 0.40], "la": [0.60, 0.05, 0.8, -0.1, 1.0, -0.1, 1], "op": [0, 0.9], "cr": [5, 9, 4], "look": [2, 7]}],
		[3.4, {"lh": [0.50, -0.34, 0.30], "look": [2, 2]}]])
	# one finger's worth of advice: the hand up, twice down
	c["Talk_2"] = _from(stand, 3.8, [
		[0.6, {"lh": [0.30, 0.02, 0.42], "la": [-0.05, 1.0, 0.15, -0.6, 0, 0.8, 1], "op": [0, 0.6], "le": [0.9, -0.8, 0], "cr": [-4, 7, 3], "look": [0, -3]}],
		[0.95, {"lh": [0.28, -0.09, 0.50], "la": [-0.05, 0.75, 0.7, -0.6, -0.4, 0.7, 1], "op": [0, 0.6], "le": [0.9, -0.8, 0], "cr": [-2, 12, 3], "look": [0, 7]}],
		[1.35, {"lh": [0.30, 0.03, 0.42], "la": [-0.05, 1.0, 0.15, -0.6, 0, 0.8, 1], "op": [0, 0.6], "le": [0.9, -0.8, 0], "cr": [-4, 7, 3], "look": [2, -2]}],
		[1.7, {"lh": [0.28, -0.10, 0.51], "la": [-0.05, 0.75, 0.7, -0.6, -0.4, 0.7, 1], "op": [0, 0.6], "le": [0.9, -0.8, 0], "cr": [-2, 13, 3], "look": [0, 8]}],
		[2.6, {"lh": [0.32, -0.12, 0.46], "la": [-0.05, 0.85, 0.5, -0.6, -0.2, 0.7, 1], "op": [0, 0.6], "le": [0.9, -0.8, 0], "cr": [-3, 9, 3], "look": [0, 3]}]])
	# shakes his head: ah, the young
	c["Talk_3"] = _from(stand, 3.8, [
		[0.6, {"look": [16, 10], "cr": [2, 12, 5], "lh": [0.46, -0.30, 0.34]}], [1.1, {"look": [-14, 12], "cr": [-3, 12, 3], "lh": [0.46, -0.12, 0.42], "la": [0.3, -0.1, 1, 0, 1, 0, 0.7]}],
		[1.6, {"look": [13, 11], "cr": [1, 12, 5], "lh": [0.48, -0.09, 0.42], "la": [0.3, -0.1, 1, 0, 1, 0, 0.9]}], [2.1, {"look": [-8, 9], "cr": [-2, 11, 3], "lh": [0.48, -0.13, 0.41], "la": [0.3, -0.1, 1, 0, 1, 0, 0.8]}], [2.8, {"look": [2, 0], "cr": [-1, 6, 4]}]])
	c["Talk_Ask"] = _from(stand, 3.4, [
		[0.7, _over(_staff(-0.52, 0.34, Vector2(-0.51, 0.47)), {"hr": [-5, 9, -2], "cr": [2, 15, 7], "look": [8, -2], "lh": [0.44, -0.06, 0.45], "la": [0.3, 0.1, 1, -0.1, 1, 0, 1], "op": [0, 0.9]})],
		[2.2, _over(_staff(-0.52, 0.34, Vector2(-0.51, 0.48)), {"hr": [-5, 10, -2], "cr": [2, 16, 9], "look": [5, 1], "lh": [0.47, -0.08, 0.45], "la": [0.35, 0.05, 1, -0.1, 1, 0, 1], "op": [0, 0.9]})]])
	# lifts the staff and sets it down hard
	c["Talk_Loud"] = _from(stand, 3.0, [
		[0.45, {"rh": [-0.53, -0.36, 0.31, 2], "rw": [-0.03, 1.0, 0.03, 1], "cr": [-8, -2, 2], "look": [0, -6], "hip": [-0.03, -0.02, 0.0], "lh": [0.50, -0.34, 0.24], "op": [0, 0]}],
		[0.66, {"cr": [0, 15, 4], "look": [0, 5], "hip": [-0.03, -0.11, 0.02], "lh": [0.50, -0.30, 0.34], "op": [0, 0]}],
		[1.3, {"cr": [-1, 10, 4], "look": [0, 0], "hip": [-0.03, -0.07, 0.01], "lh": [0.56, -0.16, 0.34], "la": [0.4, 0.4, 0.8, -0.6, 0.6, 0.4, 0.9], "op": [0, 0.9]}],
		[2.0, {"cr": [-1, 9, 4], "look": [0, 1], "lh": [0.55, -0.20, 0.34], "la": [0.4, 0.3, 0.8, -0.6, 0.6, 0.4, 0.9], "op": [0, 0.9]}]])
	c["Hear_1"] = _from(stand, 3.6, [
		[0.8, {"cr": [1, 11, 8], "look": [8, 4]}], [1.4, {"cr": [1, 12, 8], "look": [8, 13]}], [2.0, {"cr": [1, 11, 8], "look": [8, 3]}], [2.6, {"cr": [1, 12, 8], "look": [7, 9]}]])
	c["Hear_2"] = c["Idle_1"]
	# ---- walking: from one foot to the other, and the staff goes with the left one
	var walk := {"pace": 1.35, "round": 1.34, "carry": 0.66, "wide": 0.155, "out": 16.0, "lift": 0.065, "kick": 14.0, "strike": 12.0, "push": 30.0, "low": 0.055, "bob": 0.020, "roll": 0.058,
		"twist": 8.0, "chest": 4.0, "tilt": 5.0, "lean": 6.0, "bend": 9.0, "nod": 4.0, "late": 0.07, "arm": [0.50, -0.50, 0.10, 0.17, 0.05], "op": [0, 0.6]}
	var carried := func(u: float) -> Dictionary: # planted before him with the left foot, passed, lifted, brought forward
		var k := fposmod(u, 1.0)
		var step: float = 1.35 * 1.34
		if k < 0.48:
			var z: float = 0.66 - step * k
			return _staff(-0.54, z, Vector2(-0.52, 0.44 - 0.40 * k / 0.48))
		var s := smoothstep(0.0, 1.0, (k - 0.48) / 0.52)
		var a := _staff(-0.54, 0.66 - step * 0.48, Vector2(-0.52, 0.04))
		var b := _staff(-0.54, 0.66, Vector2(-0.52, 0.44))
		var out := {}
		for c_ in ["rh", "rw"]:
			var v := []
			for i in 4:
				v.append(lerpf(a[c_][i], b[c_][i], s))
			out[c_] = v
		out.rh[1] += 0.13 * sin(PI * s)
		return out
	c["Walk"] = SliceGait.make(_over(walk, {"with": {"free": [0.0], "re": [-0.8, -0.7, -0.4], "rh": func(u: float) -> Array: return carried.call(u).rh, "rw": func(u: float) -> Array: return carried.call(u).rw}}))
	c["Walk_Formal"] = c["Walk"]
	# running: a bear's rolling charge, the staff across him in both hands
	c["Jog_Fwd"] = SliceGait.make({"pace": 5.2, "round": 0.78, "carry": 0.34, "front": 0.38, "wide": 0.13, "out": 10.0, "lift": 0.20, "kick": 62.0, "strike": 6.0, "push": 50.0, "low": 0.12, "bob": 0.050, "roll": 0.035,
		"twist": 12.0, "chest": 10.0, "tilt": 6.0, "lean": 19.0, "bend": 14.0, "nod": 0.0, "late": 0.06, "with": {"free": [0.0], "op": [0, 0], "on": [1, 0.55], "re": [-0.9, -0.3, -0.5], "le": [0.9, -0.5, -0.2],
			"rw": func(u: float) -> Array: return [0.92, 0.30 + 0.12 * cos(TAU * (u - 0.1)), 0.22],
			"rh": func(u: float) -> Array: return [-0.36, -0.36 + 0.04 * sin(2.0 * TAU * (u - 0.1)), 0.36 + 0.08 * cos(TAU * (u - 0.06))]}})
	# ---- fighting: he waits like a wall, the staff before him
	c["Spear_Ready"] = {"loop": 2.4, "at": [[0.0, ready], [1.2, _over(ready, {"hip": [0.03, -0.20, 0.0], "cr": [-17, 9, 2], "rh": [-0.43, -0.31, 0.14], "look": [0, 6]})]]}
	# the whole sapling round, from behind his right shoulder
	c["Blow_1"] = {"hit": 0.62, "at": [
		[0.00, ready],
		[0.34, _over(ready, {"hip": [-0.13, -0.20, -0.14], "hr": [-34, 4, 8], "cr": [-32, 0, 6], "look": [10, 3], "rh": [-0.34, 0.0, 0.10], "rw": [-0.62, 0.62, -0.32], "on": [1, -0.40], "lf": [0.20, 0.24, 6, 0.06, 0]})],
		[0.44, _over(ready, {"hip": [-0.12, -0.21, -0.12], "hr": [-38, 5, 8], "cr": [-36, 0, 6], "look": [10, 3], "rh": [-0.36, 0.02, 0.06], "rw": [-0.66, 0.52, -0.36], "on": [1, -0.40], "lf": [0.21, 0.36, 8, 0.08, -10]})],
		[0.55, _over(ready, {"hip": [0.02, -0.24, 0.12], "hr": [-8, 14, 0], "cr": [-22, 10, 0], "rh": [-0.40, -0.14, 0.26], "rw": [-0.92, 0.12, 0.05], "on": [1, -0.40], "lf": [0.23, 0.52, 14, 0, 0], "rf": [-0.24, -0.20, -30, 0, 20]})],
		[0.62, _over(ready, {"hip": [0.09, -0.25, 0.20], "hr": [22, 18, -4], "cr": [8, 15, -5], "rh": [-0.18, -0.20, 0.52], "rw": [-0.42, 0.02, 0.95], "on": [1, -0.40], "lf": [0.23, 0.52, 14, 0, 0], "rf": [-0.24, -0.20, -14, 0, 36]})],
		[0.76, _over(ready, {"hip": [0.13, -0.23, 0.22], "hr": [48, 16, -7], "cr": [40, 13, -9], "look": [-4, 5], "rh": [0.16, -0.18, 0.46], "rw": [0.92, 0.05, 0.35], "on": [1, -0.40], "lf": [0.23, 0.52, 14, 0, 0], "rf": [-0.24, -0.18, 0, 0, 44]})],
		[0.95, _over(ready, {"hip": [0.13, -0.21, 0.21], "hr": [50, 14, -6], "cr": [44, 12, -8], "look": [-4, 5], "rh": [0.20, -0.14, 0.40], "rw": [0.95, 0.20, -0.05], "on": [1, -0.40], "lf": [0.23, 0.52, 14, 0, 0], "rf": [-0.24, -0.18, 0, 0, 40]})],
		[1.45, _over(ready, {"hip": [0, -0.17, 0.10], "lf": [0.22, 0.38, 10, 0, 0], "rf": [-0.24, -0.08, -46, 0, 0]})]]}
	# the bear in him: the left paw, from below, with his shoulder and all his weight
	c["Blow_2"] = {"hit": 0.46, "at": [
		[0.00, ready],
		[0.24, _over(ready, {"hip": [0.10, -0.32, -0.06], "hr": [26, 16, -6], "cr": [34, 16, -8], "look": [-18, 2], "on": [0, 0.42], "op": [0, 0.7], "rh": [-0.46, -0.40, 0.14], "rw": [-0.20, 0.80, -0.45], "lh": [0.62, -0.40, -0.26], "la": [0.5, -0.6, -0.4, -0.5, 0.2, 0.8, 0.8]})],
		[0.38, _over(ready, {"hip": [0.02, -0.24, 0.16], "hr": [-6, 12, 0], "cr": [4, 10, 0], "on": [0, 0.42], "op": [0, 0.7], "rh": [-0.48, -0.36, 0.0], "rw": [-0.25, 0.80, -0.50], "lh": [0.62, -0.18, 0.28], "la": [0.55, 0.1, 0.8, -0.8, 0.2, 0.5, 1], "lf": [0.22, 0.50, 4, 0.06, 0]})],
		[0.46, _over(ready, {"hip": [-0.06, -0.14, 0.28], "hr": [-28, 6, 4], "cr": [-20, 4, 5], "on": [0, 0.42], "op": [0, 0.7], "rh": [-0.50, -0.34, -0.10], "rw": [-0.30, 0.80, -0.50], "lh": [0.26, 0.04, 0.60], "la": [-0.25, 0.75, 0.6, -0.9, -0.1, 0.2, 1], "lf": [0.21, 0.58, -4, 0, 0], "rf": [-0.24, -0.18, -46, 0, 24]})],
		[0.62, _over(ready, {"hip": [-0.09, -0.10, 0.30], "hr": [-46, 2, 6], "cr": [-40, -4, 8], "look": [10, 0], "on": [0, 0.42], "op": [0, 0.7], "rh": [-0.50, -0.34, -0.14], "rw": [-0.30, 0.80, -0.50], "lh": [-0.10, 0.0, 0.50], "la": [-0.85, 0.3, 0.3, -0.2, 0, -1, 1], "lf": [0.21, 0.58, -8, 0, 0], "rf": [-0.24, -0.18, -46, 0, 32]})],
		[0.80, _over(ready, {"hip": [-0.07, -0.13, 0.27], "hr": [-44, 5, 5], "cr": [-32, 2, 6], "on": [0, 0.42], "op": [0, 0.5], "rh": [-0.48, -0.34, -0.06], "rw": [-0.15, 0.80, -0.20], "lh": [-0.02, -0.08, 0.48], "la": [-0.8, 0.4, 0.4, -0.2, 0, -1, 0.7], "lf": [0.21, 0.58, 0, 0, 0], "rf": [-0.24, -0.16, -46, 0, 24]})],
		[1.25, _over(ready, {"hip": [0, -0.17, 0.12], "lf": [0.22, 0.38, 10, 0, 0], "rf": [-0.24, -0.08, -46, 0, 0]})]]}
	# both hands, high, he holds it there as long as he likes, and then the tree falls
	c["Blow_3"] = {"hit": 0.86, "at": [
		[0.00, ready],
		[0.38, _over(ready, {"hip": [0, 0.0, -0.08], "hr": [-10, -8, 0], "cr": [-8, -16, 0], "look": [0, -4], "rh": [-0.16, 0.42, 0.18], "rw": [0.05, 0.85, -0.50], "on": [1, -0.40], "lf": [0.20, 0.30, 8, 0.16, 0]})],
		[0.66, _over(ready, {"hip": [0, 0.03, -0.06], "hr": [-8, -10, 0], "cr": [-6, -22, 0], "look": [0, 0], "rh": [-0.14, 0.46, 0.10], "rw": [0.03, 0.60, -0.80], "on": [1, -0.40], "lf": [0.20, 0.44, 8, 0.22, -6]})],
		[0.78, _over(ready, {"hip": [0, -0.12, 0.14], "hr": [-2, 14, 0], "cr": [-2, 6, 0], "look": [0, 12], "rh": [-0.10, 0.34, 0.44], "rw": [0, 0.90, 0.45], "on": [1, -0.40], "lf": [0.23, 0.58, 12, 0, 0], "rf": [-0.24, -0.20, -36, 0, 20]})],
		[0.86, _over(ready, {"hip": [0, -0.36, 0.22], "hr": [0, 30, 0], "cr": [0, 30, 0], "look": [0, 24], "rh": [-0.08, -0.06, 0.58], "rw": [0, 0.30, 1.0], "on": [1, -0.40], "lf": [0.23, 0.58, 12, 0, 0], "rf": [-0.25, -0.22, -30, 0, 40]})],
		[0.98, _over(ready, {"hip": [0, -0.42, 0.22], "hr": [0, 33, 0], "cr": [0, 35, 0], "look": [0, 22], "rh": [-0.08, -0.12, 0.57], "rw": [0, 0.42, 1.0], "on": [1, -0.40], "lf": [0.23, 0.58, 12, 0, 0], "rf": [-0.25, -0.22, -30, 0, 42]})],
		[1.32, _over(ready, {"hip": [0, -0.38, 0.21], "hr": [0, 30, 0], "cr": [0, 28, 0], "look": [0, 6], "rh": [-0.09, -0.12, 0.56], "rw": [0, 0.50, 1.0], "on": [1, -0.40], "lf": [0.23, 0.58, 12, 0, 0], "rf": [-0.25, -0.22, -30, 0, 36]})],
		[1.90, _over(ready, {"hip": [0, -0.17, 0.12], "lf": [0.22, 0.38, 10, 0, 0], "rf": [-0.24, -0.08, -46, 0, 0]})]]}
	return c

class_name SliceDifficulty
extends RefCounted
## Easy, normal, hard: chosen in Settings, changeable at any moment, also in the middle of a fight.
##   parry  seconds before a blow in which the button still turns it aside; the weapon flashes just inside it
##   clean  pressed this shortly before the blow: a clean one, open to a finisher
##   late   seconds after the blow in which a press still counts
##   block  what is left of a blow while he holds the button
##   hurts  how hard they hit him;  endure  how much they take

const KINDS := [
	{"name": "Easy", "parry": 0.75, "clean": 0.45, "late": 0.15, "block": 0.1, "hurts": 0.6, "endure": 0.8},
	{"name": "Normal", "parry": 0.5, "clean": 0.25, "late": 0.1, "block": 0.25, "hurts": 1.0, "endure": 1.0},
	{"name": "Hard", "parry": 0.28, "clean": 0.12, "late": 0.0, "block": 0.5, "hurts": 1.4, "endure": 1.3},
]

static var level := 1


static func of(what: String) -> float:
	return KINDS[level][what]

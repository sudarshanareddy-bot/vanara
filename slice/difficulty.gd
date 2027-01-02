class_name SliceDifficulty
extends RefCounted
## Easy, normal, hard, and how tight the parry is: chosen in Settings, changeable at any moment, also in the middle of a fight.
##   timing  where "Parry timing" goes when this difficulty is chosen (TIMING below); the player may move it afterwards
##   block   what is left of a blow while he holds the button
##   hurts   how hard they hit him;  endure  how much they take
## Ordinary enemies only (SliceRanks.MANY), on top of that, at the first and the last chapter:
##   many_hurts, many_endure  the same two; on Normal he falls to three or four light blows, or one or two heavy ones
##   crowd    how many of them may strike at once: [least, most]
##   rest     how long one waits between two blows, as a share of what he waits on Easy
##   carries  share of his windup after which a light blow no longer stops him (1: it always does)
## Measured with the robots of part=trial: who only hammers the button must get into trouble on Normal, never on Easy.

const KINDS := [
	{"name": "Easy", "timing": 1, "block": 0.1, "hurts": 0.6, "endure": 0.8, "many_hurts": [1.0, 1.0], "many_endure": [1.0, 1.0], "crowd": [2, 3], "rest": 1.0, "carries": 1.0},
	{"name": "Normal", "timing": 5, "block": 0.25, "hurts": 1.0, "endure": 1.0, "many_hurts": [2.4, 1.9], "many_endure": [1.7, 1.2], "crowd": [3, 4], "rest": 0.6, "carries": 0.45}, # Reddy's own number goes here
	{"name": "Hard", "timing": 7, "block": 0.5, "hurts": 1.4, "endure": 1.3, "many_hurts": [2.4, 1.9], "many_endure": [1.7, 1.2], "crowd": [3, 4], "rest": 0.6, "carries": 0.3},
]

## "Parry timing", 1 (easy) to 10 (very hard). 3 is what Normal was until 31 December.
##   parry  seconds before a blow in which the button still turns it aside; the weapon flashes just inside it
##   clean  pressed this shortly before the blow: a clean one, open to a finisher
##   late   seconds after the blow in which a press still counts
##   empty  seconds after a press that met nothing in which the next one only blocks: hammering the button is no parry
const TIMING := [
	{"parry": 0.75, "clean": 0.45, "late": 0.15, "empty": 0.0},
	{"parry": 0.62, "clean": 0.34, "late": 0.125, "empty": 0.1},
	{"parry": 0.5, "clean": 0.25, "late": 0.1, "empty": 0.2},
	{"parry": 0.44, "clean": 0.215, "late": 0.075, "empty": 0.25},
	{"parry": 0.38, "clean": 0.18, "late": 0.05, "empty": 0.3},
	{"parry": 0.33, "clean": 0.15, "late": 0.025, "empty": 0.3},
	{"parry": 0.28, "clean": 0.12, "late": 0.0, "empty": 0.3},
	{"parry": 0.24, "clean": 0.1, "late": 0.0, "empty": 0.3},
	{"parry": 0.2, "clean": 0.085, "late": 0.0, "empty": 0.3},
	{"parry": 0.16, "clean": 0.07, "late": 0.0, "empty": 0.3},
]

static var level := 1:
	set(v):
		level = v
		timing = KINDS[v].timing
static var timing: int = KINDS[1].timing ## 1 to 10


static func of(what: String) -> float:
	return TIMING[timing - 1][what] if TIMING[0].has(what) else KINDS[level][what]
